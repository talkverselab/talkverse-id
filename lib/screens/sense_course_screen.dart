import '../core/lang.dart';
import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';
import '../services/script_sync.dart';
import '../services/usage.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../data/entitlement.dart';
import '../services/curriculum_service.dart';
import '../widgets/lock.dart';
import '../services/tts_service.dart';
import 'affix_screen.dart';
import 'loanword_screen.dart';

/// 언어감각 익히기 — 일본어앱 빌드 96~112 와 같은 화면(2026-11-18 이식). L1~L10, 급마다 외울 대화 1회 + 참고.
/// 회차 = 문법 짧은 설명(points.tip) → 감 익히는 문장(points.sentences). 데이터 `assets/data/grammar/sense_course.json`.
/// 내용은 간단하게 시작해 차차 늘린다 — 회차를 늘리려면 JSON 에 lessons 만 더하면 된다.
const _kDoneKey = 'sense_course_done';
const _kAsset = 'assets/data/grammar/sense_course.json';

/// 화면 이름 S1~S10(S = Session, VI_STANDARD §2) — 내부 id·page id·영상 주소는 L<n> 그대로.
String senseLabel(String id) => id.replaceFirst(RegExp(r'^L(?=\d)'), 'S');

/// 화면에 보이는 세션 번호 = 원고에 놓인 차례(1부터). 서버 원고에서 차례를 바꾸거나 새 세션을 끼워도 번호가 차례대로 붙는다(12-03).
String sensePos(Map<String, dynamic> d, Map<String, dynamic> lv) {
  final i = SenseCourse.levels(d).indexWhere((e) => e['id'] == lv['id']);
  return i < 0 ? senseLabel('${lv['id']}') : 'S${i + 1}';
}

class SenseCourse {
  static Map<String, dynamic>? _cache;
  static Future<Map<String, dynamic>> load() async =>
      // loadString 은 큰 파일을 다른 isolate 에서 풀어 위젯 테스트가 멈춘다 — 바이트로 읽어 여기서 푼다.
      _cache ??= json.decode(await ScriptSync.instance.load(_kAsset.substring('assets/data/'.length))) as Map<String, dynamic>;

  static Future<Set<String>> done() async => ((await Prefs.getInstance()).getStringList(_kDoneKey) ?? const []).toSet();

  static Future<void> markDone(String id) async {
    final p = await Prefs.getInstance();
    final s = (p.getStringList(_kDoneKey) ?? <String>[]).toSet()..add(id);
    await p.setStringList(_kDoneKey, s.toList());
  }

  /// 원고가 서버 판으로 바뀌면 다음에 열 때 다시 읽는다(스텝 목록·제목·순서·문장 모두 데이터 — 사용자 지시 2026-11-23 「DB업데이트 하면서 업뎃」).
  static void clearCache() => _cache = null;

  /// 보일 스텝(급): 회차가 하나도 없는 스텝은 숨긴다 — 서버 원고에 내용이 생기면 저절로 나타난다(2026-11-23).
  static List<Map<String, dynamic>> levels(Map<String, dynamic> d) =>
      [for (final lv in ((d['levels'] as List?) ?? const []).cast<Map<String, dynamic>>()) if (((lv['lessons'] as List?) ?? const []).isNotEmpty) lv];

  /// 이용권 없이 열리는 급 수를 넘은 급의 회차인가(참고·다른 메뉴 단추는 늘 열림 — PAYWALL_SPEC 2026-11-23).
  static bool locked(Map<String, dynamic> d, Map<String, dynamic> lv, Map<String, dynamic> ls) =>
      !Entitlement.premium && ls['open'] == null && ls['kind'] != 'ref' && levels(d).indexOf(lv) >= CurriculumService.instance.freeSenseLevels;

  /// 모든 회차를 순서대로 (레벨, 회차) 쌍으로.
  static List<(Map<String, dynamic>, Map<String, dynamic>)> flat(Map<String, dynamic> d) => [
        for (final lv in levels(d))
          for (final ls in (lv['lessons'] as List).cast<Map<String, dynamic>>()) (lv, ls),
      ];
}

class SenseCourseScreen extends StatefulWidget {
  const SenseCourseScreen({super.key});

  @override
  State<SenseCourseScreen> createState() => _SenseCourseScreenState();
}

class _SenseCourseScreenState extends State<SenseCourseScreen> {
  Map<String, dynamic>? _data;
  Set<String> _done = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await CurriculumService.instance.ensureLoaded(); // freeSenseLevels(서버 값)
    final d = await SenseCourse.load();
    final done = await SenseCourse.done();
    if (!mounted) return;
    setState(() {
      _data = d;
      _done = done;
    });
  }

  bool _locked(Map<String, dynamic> lv, Map<String, dynamic> ls) => SenseCourse.locked(_data!, lv, ls);

  Future<void> _open(int index) async {
    final (lv0, ls) = SenseCourse.flat(_data!)[index];
    if (!await unlockOrPay(context, _locked(lv0, ls)) || !mounted) return;
    if (ls['open'] == 'affix') {
      await openPane(context, (_) => const AffixScreen()); // 참고 = 접사 체계 화면
      return;
    }
    if (ls['open'] == 'loanword') {
      await openPane(context, (_) => const LoanwordScreen());
      return;
    }
    await openFull(context, (_) => SenseLessonScreen(index: index));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final d = _data;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('언어감각 익히기'))),
      body: d == null ? const Center(child: CircularProgressIndicator()) : _body(d),
    );
  }

  Widget _body(Map<String, dynamic> d) {
    final all = SenseCourse.flat(d);
    bool isRef(Map<String, dynamic> l) => l['kind'] == 'ref';
    final next = all.indexWhere((e) => !isRef(e.$2) && !_done.contains(e.$2['id']));
    final real = all.where((e) => !isRef(e.$2)).toList();
    final children = <Widget>[
      Text(tr('영상을 보고, 대화를 통째로 외워요. 규칙은 참고에만 있어요.'),
          style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
      const SizedBox(height: 4),
      Text(trf('{0}/{1}회 마침', [real.where((e) => _done.contains(e.$2['id'])).length, real.length]),
          style: const TextStyle(fontSize: 12, color: AppColors.muted)),
    ];
    var i = 0;
    for (final lv in SenseCourse.levels(d)) {
      children.add(Padding(
        padding: const EdgeInsets.fromLTRB(2, 18, 2, 8),
        child: Text('${sensePos(d, lv)}  ${UiLang.tr('${lv['title']}')}', // 머리를 붙여 그리면 번역을 못 찾는다(uk 12-10 영어 화면)
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.sumi)),
      ));
      var n = 1;
      for (final ls in (lv['lessons'] as List).cast<Map<String, dynamic>>()) {
        final idx = i;
        final isDone = _done.contains(ls['id']);
        final isNext = idx == next;
        if (ls['open'] != null) {
          // 다른 메뉴로 가는 버튼(회차 아님)
          children.add(Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton.icon(
              key: ValueKey('sense-${ls['id']}'),
              style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ai, side: const BorderSide(color: AppColors.ai), minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              onPressed: () => _open(idx),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: Text(tr(ls['title'] as String), style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
          ));
          i++;
          continue;
        }
        children.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: isNext ? AppColors.washiDeep : AppColors.washi,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: isNext ? AppColors.ai : AppColors.line, width: isNext ? 1.4 : 1),
            ),
            child: InkWell(
              key: ValueKey('sense-${ls['id']}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => _open(idx),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(children: [
                  SizedBox(
                    width: 44,
                    child: FittedBox( // 영어 「Session 1」·「Reference」가 44폭에서 두 줄로 끊겼다(12-10 영어 화면)
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(isRef(ls) ? tr('참고') : trf('{0}회', [n]), maxLines: 1,
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ai)),
                    ),
                  ),
                  Expanded(
                    child: Text(tr(ls['title'] as String),
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.sumi)),
                  ),
                  if (_locked(lv, ls))
                    const LockIcon()
                  else if (isDone)
                    const Icon(Icons.check_circle, color: AppColors.matcha, size: 20)
                  else if (isNext)
                    Text(tr('다음'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ai)),
                ]),
              ),
            ),
          ),
        ));
        i++;
        if (!isRef(ls)) n++;
      }
    }
    return ListView(padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)), children: children);
  }
}

/// 한 회차 — 문법 설명 → 문장. 아래 「마침 · 다음 회」 버튼.
class SenseLessonScreen extends StatefulWidget {
  final int index;
  const SenseLessonScreen({super.key, required this.index});

  @override
  State<SenseLessonScreen> createState() => _SenseLessonScreenState();
}

class _SenseLessonScreenState extends State<SenseLessonScreen> {
  Map<String, dynamic>? _data;
  List<(Map<String, dynamic>, Map<String, dynamic>)>? _all;

  @override
  void initState() {
    super.initState();
    SenseCourse.load().then((d) {
      if (!mounted) return;
      final all = SenseCourse.flat(d);
      setState(() {
        _data = d;
        _all = all;
      });
      if (widget.index < all.length) Usage.sense('${all[widget.index].$2['id']}'); // 열람 기록 — 잠긴 회차는 여기 오지 않는다
    });
  }

  Future<void> _finish() async {
    final all = _all!;
    if (all[widget.index].$2['kind'] == 'ref') {
      Navigator.of(context).pop(); // 참고는 기록하지 않는다
      return;
    }
    await SenseCourse.markDone(all[widget.index].$2['id'] as String);
    if (!mounted) return;
    var nextIdx = widget.index + 1;
    while (nextIdx < all.length && all[nextIdx].$2['kind'] == 'ref') {
      nextIdx++;
    }
    if (nextIdx < all.length) {
      // 다음 회가 잠긴 급이면 결제 화면(목록에서 여는 것과 같은 기준, 12-01)
      if (!await unlockOrPay(context, SenseCourse.locked(_data!, all[nextIdx].$1, all[nextIdx].$2)) || !mounted) return;
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => SenseLessonScreen(index: nextIdx)));
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    if (all == null) {
      return const Scaffold(backgroundColor: AppColors.washi, body: Center(child: CircularProgressIndicator()));
    }
    final (lv, ls) = all[widget.index];
    final lessons = (lv['lessons'] as List);
    final isRef = ls['kind'] == 'ref';
    final n = lessons.take(lessons.indexOf(ls) + 1).where((l) => (l as Map)['kind'] != 'ref').length;
    final points = ((ls['points'] as List?) ?? const []).cast<Map<String, dynamic>>();
    final memorize = ls['kind'] == 'memorize';
    final last = !all.skip(widget.index + 1).any((e) => e.$2['kind'] != 'ref');
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        title: Text('${_data == null ? senseLabel('${lv['id']}') : sensePos(_data!, lv)} · ${isRef ? tr('참고') : trf('{0}회', [n])}  ${UiLang.tr('${ls['title']}')}', overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: memorize ? [_Memorize(lesson: ls)] : [for (final p in points) _Point(point: p)],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset(context)),
        child: FilledButton(
          key: const ValueKey('sense-finish'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.ai, minimumSize: const Size.fromHeight(48)),
          onPressed: _finish,
          child: Text(isRef ? tr('닫기') : (last ? tr('마침') : tr('마침 · 다음 회'))),
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  final Map<String, dynamic> point;
  const _Point({required this.point});

  @override
  Widget build(BuildContext context) {
    final sentences = (point['sentences'] as List).cast<Map<String, dynamic>>();
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.washi,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.line),
        boxShadow: kCardShadow,
      ),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(tr(point['head'] as String),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.ai)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(8)),
          child: Text('💡 ${UiLang.tr('${point['tip'] ?? ''}')}', style: const TextStyle(fontSize: 13, color: AppColors.sumi, height: 1.45)),
        ),
        const SizedBox(height: 6),
        for (final s in sentences)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SelectableText(
                    s['id'] as String,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.35),
                  ),
                  Text(tr(s['ko'] as String),
                      style: const TextStyle(fontSize: 13, color: AppColors.ai, fontWeight: FontWeight.w600)),
                ]),
              ),
              IconButton(
                tooltip: tr('듣기'),
                icon: const Icon(Icons.volume_up, color: AppColors.beni, size: 22),
                onPressed: () => TtsService.instance.speak(s['id'] as String),
              ),
            ]),
          ),
      ]),
    );
  }
}

/// 「외울 대화」 회차 — 영상 → 안내 한 줄 → 문장만(규칙 설명은 아래 각주에만).
/// 문장 표시 `{글자|번호}` = 견줄 자리. 같은 번호는 배우는 말·한국어에서 같은 색(일본어앱과 같은 규칙).
const _kMarkColors = [
  Color(0xFFD83A3A), Color(0xFF2F6FDB), Color(0xFF1E9E5A), Color(0xFFE08A00), Color(0xFF8E44AD),
  Color(0xFF00897B), Color(0xFFC2185B), Color(0xFF5D4037), Color(0xFF3949AB), Color(0xFF7CB342),
];

final _kMark = RegExp(r'\{([^|}]+)\|(\d+)\}');

/// 표시 없앤 본문(듣기용).
String plainMarked(String s) => s.replaceAllMapped(_kMark, (m) => m.group(1)!);

List<InlineSpan> markedSpans(String s, TextStyle base) {
  final out = <InlineSpan>[];
  var i = 0;
  for (final m in _kMark.allMatches(s)) {
    if (m.start > i) out.add(TextSpan(text: s.substring(i, m.start)));
    final c = _kMarkColors[(int.parse(m.group(2)!) - 1) % _kMarkColors.length];
    out.add(TextSpan(
        text: m.group(1),
        style: TextStyle(color: c, fontWeight: FontWeight.w900, decoration: TextDecoration.underline, decorationColor: c.withValues(alpha: 0.5), decorationThickness: 2)));
    i = m.end;
  }
  if (i < s.length) out.add(TextSpan(text: s.substring(i)));
  return out;
}

class _Memorize extends StatelessWidget {
  final Map<String, dynamic> lesson;
  const _Memorize({required this.lesson});

  @override
  Widget build(BuildContext context) {
    final sentences = (lesson['sentences'] as List).cast<Map<String, dynamic>>();
    final video = (lesson['video'] as String?) ?? '';
    const jaStyle = TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.sumi, height: 1.45);
    const koStyle = TextStyle(fontSize: 14, color: AppColors.sumi, height: 1.45);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // 영상이 있는 회차만 칸을 보인다 — 빈 「영상 준비 중」 자리표시는 심사에서 미완성으로 보임(2026-11-22 uk 심사 정리)
      // 영상 자리 = 원고의 video(서버 파일 이름 「sense_L3」 또는 전체 주소)가 먼저, 없으면 회차 id 에서(sense_L<급>.mp4).
      // 서버에 올리기만 하면 새 빌드 없이 보이고, 없으면 칸째 숨긴다(심사 2.1 — 빈 자리표시 금지).
      ServerLessonVideo(key: ValueKey('sense-video-${lesson['id']}-$video'), lessonId: '${lesson['id'] ?? ''}', video: video),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(10)),
        child: Text('💡 ${UiLang.tr('${lesson['note'] ?? ''}')}', style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.sumi, height: 1.45)),
      ),
      const SizedBox(height: 6),
      for (var i = 0; i < sentences.length; i++)
        Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          decoration: BoxDecoration(color: AppColors.washi, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line), boxShadow: kCardShadow),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${i + 1}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ai)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (sentences[i]['who'] != null) Text(tr(sentences[i]['who'] as String), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.sumiLight)),
                Text.rich(TextSpan(style: jaStyle, children: markedSpans(sentences[i]['id'] as String, jaStyle))),
                const SizedBox(height: 4),
                Text.rich(TextSpan(style: koStyle, children: markedSpans(tr(sentences[i]['ko'] as String), koStyle))),
              ]),
            ),
            IconButton(
              tooltip: tr('듣기'),
              icon: const Icon(Icons.volume_up, color: AppColors.beni, size: 22),
              onPressed: () => TtsService.instance.speak(plainMarked(sentences[i]['id'] as String)),
            ),
          ]),
        ),
      if ((lesson['footnotes'] as List?)?.isNotEmpty ?? false) ...[
        const SizedBox(height: 16),
        Text(tr('한국어와 다른 곳만 잠깐'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: AppColors.sumiLight)),
        const SizedBox(height: 4),
        for (final f in (lesson['footnotes'] as List).cast<String>())
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text('· ${tr(f)}', style: const TextStyle(fontSize: 11.5, color: AppColors.sumiLight, height: 1.45)),
          ),
      ],
      if (lesson['link'] == 'loanword') ...[
        const SizedBox(height: 16),
        OutlinedButton.icon(
          key: const ValueKey('memorize-link'),
          style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.ai, side: const BorderSide(color: AppColors.ai), minimumSize: const Size.fromHeight(46), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          onPressed: () => openPane(context, (_) => const LoanwordScreen()),
          icon: const Icon(Icons.open_in_new, size: 18),
          label: Text(tr('외국어 단어 익히기 메뉴 열기'), style: const TextStyle(fontWeight: FontWeight.w800)),
        ),
      ],
    ]);
  }
}

/// 서버의 정해진 자리(`video/<코드>/sense_L<급>.mp4`)에 영상이 있으면 보여 준다 — 없으면 아무것도 안 그린다.
class ServerLessonVideo extends StatefulWidget {
  final String lessonId; // 'L3-talk'
  final String video; // 원고의 video — 서버 파일 이름 또는 전체 주소(비면 id 에서)
  const ServerLessonVideo({super.key, required this.lessonId, this.video = ''});

  static const root = 'https://auth.talkverse.uk/art/video/${Lang.code}/';

  /// 테스트에서 갈아 끼우는 확인 함수 — 주소를 주면 (있음, 지문).
  static Future<(bool, String)> Function(String url) probe = _head;

  static Future<(bool, String)> _head(String u) async {
    // 서버가 영상을 오래 캐시하게 내려 주므로, 물어볼 때는 시각을 붙여 캐시를 피한다.
    final r = await http.head(Uri.parse('$u?t=${DateTime.now().millisecondsSinceEpoch ~/ 60000}')).timeout(const Duration(seconds: 6));
    return (r.statusCode == 200, (r.headers['etag'] ?? r.headers['content-length'] ?? '').replaceAll(RegExp(r'[^A-Za-z0-9]'), ''));
  }

  static String? urlFor(String lessonId, [String video = '']) {
    if (video.startsWith('http')) return video;
    if (video.isNotEmpty) return '$root${video.endsWith('.mp4') ? video : '$video.mp4'}';
    final m = RegExp(r'^L(\d+)-talk$').firstMatch(lessonId);
    return m == null ? null : '${root}sense_L${m.group(1)}.mp4';
  }

  /// 재생 주소에 파일 지문을 붙인다 — 영상을 바꿔 올리면 주소가 달라져 옛 영상이 남지 않는다.
  static String stamped(String url, String tag) => tag.isEmpty ? url : '$url?v=${tag.length > 12 ? tag.substring(0, 12) : tag}';

  @override
  State<ServerLessonVideo> createState() => _ServerLessonVideoState();
}

class _ServerLessonVideoState extends State<ServerLessonVideo> {
  String? _url;

  @override
  void initState() {
    super.initState();
    final base = ServerLessonVideo.urlFor(widget.lessonId, widget.video);
    if (base == null) return;
    () async {
      try {
        final (ok, tag) = await ServerLessonVideo.probe(base);
        if (ok && mounted) setState(() => _url = ServerLessonVideo.stamped(base, tag));
      } catch (_) {}
    }();
  }

  @override
  Widget build(BuildContext context) {
    final url = _url;
    if (url == null) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      LessonVideo(url: url),
      // 영상은 한국어판뿐 — 다른 화면 언어에서는 한 줄로 알린다(uk 12-10, it 본보기)
      if (UiLang.code != 'ko') Padding(padding: const EdgeInsets.only(top: 4), child: Text(UiLang.tr('영상은 한국어로 나옵니다'), style: const TextStyle(fontSize: 11.5, color: AppColors.sumiLight))),
    ]));
  }
}

/// 회차 영상 — 주소가 비었으면 「영상 준비 중」 칸, 있으면 서버에서 바로 틀기(앱에 넣지 않는다). 탭 = 재생/멈춤.
class LessonVideo extends StatefulWidget {
  final String url;
  const LessonVideo({super.key, required this.url});
  @override
  State<LessonVideo> createState() => _LessonVideoState();
}

class _LessonVideoState extends State<LessonVideo> with WidgetsBindingObserver {
  VideoPlayerController? _c;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.url.isEmpty) return;
    WidgetsBinding.instance.addObserver(this);
    final c = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _c = c;
    c.initialize().then((_) {
      if (mounted) setState(() {});
    }).catchError((Object e) {
      debugPrint('LessonVideo: $e');
      if (mounted) setState(() => _failed = true);
    });
    c.addListener(() {
      if (mounted) setState(() {});
    });
  }

  // 앱이 뒤로 가면 영상을 멈춘다(외부 리뷰 12-13)
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) _c?.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _c?.dispose();
    super.dispose();
  }

  Widget _box(Widget child) => Container(
        key: const ValueKey('memorize-video'),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line)),
        alignment: Alignment.center,
        child: child,
      );

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null || _failed) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: _box(Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🎬', style: TextStyle(fontSize: 36)),
          const SizedBox(height: 6),
          Text(_failed ? tr('영상을 불러오지 못했어요') : tr('영상 준비 중'), style: const TextStyle(fontSize: 12, color: AppColors.sumiLight)),
        ])),
      );
    }
    final v = c.value;
    if (!v.isInitialized) return AspectRatio(aspectRatio: 16 / 9, child: _box(const CircularProgressIndicator()));
    return AspectRatio(
      aspectRatio: v.aspectRatio,
      child: GestureDetector(
        onTap: () {
          if (v.position >= v.duration) c.seekTo(Duration.zero);
          v.isPlaying ? c.pause() : c.play();
        },
        child: _box(Stack(fit: StackFit.expand, children: [
          VideoPlayer(c),
          if (!v.isPlaying) const Center(child: Icon(Icons.play_circle_fill, size: 64, color: Colors.white70)),
          Align(alignment: Alignment.bottomCenter, child: VideoProgressIndicator(c, allowScrubbing: true)),
        ])),
      ),
    );
  }
}
