import '../core/lang.dart';
import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/script_sync.dart';
import '../services/dialogue_audio.dart';
import '../services/usage.dart';
import '../widgets/l0_map.dart';

/// L0 자주 쓰는 문장 — 200문장(사용자 2026-12-02, 베트남어앱 「L0 자주 쓰는 문장」 과정이 본보기).
/// 12-13(uk L0_MAP_GUIDE): 하루 20문장 대신 12문장 안팎의 **상황 묶음**(첫 인사·가게에서·식당에서…)으로 나누고, 묶음을 **동네 지도의 장소 핀**에 건다(본보기 = 한국어앱).
/// 둘째 묶음부터 **맨 위에 누적 복습**(앞 묶음까지 배운 문장 플래시카드: 뜻을 보고 말해 본 뒤 뒤집고, 아는 문장만 체크).
/// 달성률 = 복습한 문장 가운데 체크한 문장의 비율 — 낮아도 그대로 보여 주고 칭찬만 한다. 「달성률 보기」로 언제든 끝낸다.
/// 자료 `assets/data/sentences/id_l0_sentences.json`(문장) + `id_l0_bundles.json`(묶음 표) + `assets/data/map_places.json`(장소) — 서버 원고로 덮어쓸 수 있음.
/// 소리 = 서버 음성 목록의 `l0_` 줄을 문장 글자로 찾아 녹음, 없으면 기기 TTS. 무료. 열람 기록 page id = `l0/day<묶음 차례>`.
class L0Item {
  final String sid, id, rd, ko;
  const L0Item(this.sid, this.id, this.rd, this.ko);
}

/// 상황 묶음 — 문장 번호(sid) 목록 + 동네 지도 장소 id.
class L0Bundle {
  final String id, title, place;
  final List<String> ids;
  const L0Bundle(this.id, this.title, this.place, this.ids);
}

class L0Data {
  /// 묶음 표가 없을 때 이만큼씩 나눈다.
  static const perDay = 12;
  static const _rel = 'sentences/id_l0_sentences.json', _bundleRel = 'sentences/id_l0_bundles.json';
  static const _kDone = 'l0_bundles_done', _kRate = 'l0_bundle_rate', _kMigrated = 'l0_bundle_mig';

  /// 옛 「하루 20문장」 기록(일차 번호) — 지우지 않고 처음 한 번 [migrate] 가 묶음 기록으로 옮긴다.
  static const _kOldDone = 'l0_days_done', oldPerDay = 20;

  /// 지금 쓰는 묶음 차례(load·arrange 가 채운다). n번째 묶음 = bundles[n-1].
  static List<L0Bundle> bundles = const [];
  static List<int> _sizes = const [];
  static Future<List<L0Item>>? _f;

  /// 문장을 묶음 차례로 늘어놓아 돌려준다(묶음 표도 함께 읽는다).
  static Future<List<L0Item>> load() => _f ??= () async {
        final file = parse(await ScriptSync.instance.load(_rel));
        var table = const <L0Bundle>[];
        try {
          table = parseBundles(await ScriptSync.instance.load(_bundleRel));
        } catch (_) {}
        final out = arrange(file, table);
        try {
          await migrate(file, bundles);
        } catch (_) {}
        return out;
      }();

  static void clearCache() {
    _f = null;
    L0Place.clear();
  }

  /// 문장 파일 차례 그대로.
  static List<L0Item> parse(String raw) => [
        for (final x in (jsonDecode(raw) as Map<String, dynamic>)['sentences'] as List)
          L0Item(x['sid'] as String, x['id'] as String, x['rd'] as String? ?? '', x['ko'] as String? ?? ''),
      ];

  static List<L0Bundle> parseBundles(String raw) => [
        for (final s in ((jsonDecode(raw) as Map<String, dynamic>)['sets'] as List).cast<Map<String, dynamic>>())
          L0Bundle(s['id'] as String, s['title'] as String? ?? '', s['place'] as String? ?? '', (s['ids'] as List).cast<String>()),
      ];

  /// 문장을 묶음 차례로 다시 늘어놓고 [bundles] 를 정한다. 표에 없는 문장은 맨 뒤 묶음에 붙인다.
  /// 표가 없으면 파일 차례대로 [perDay] 개씩 「n묶음」.
  static List<L0Item> arrange(List<L0Item> all, List<L0Bundle> table) {
    final by = {for (final x in all) x.sid: x};
    final out = <L0Item>[], kept = <L0Bundle>[];
    for (final t in table) {
      final part = [for (final id in t.ids) ?by.remove(id)];
      if (part.isEmpty) continue;
      out.addAll(part);
      kept.add(L0Bundle(t.id, t.title, t.place, [for (final x in part) x.sid]));
    }
    if (kept.isEmpty) {
      bundles = [
        for (var d = 1; d <= (all.length / perDay).ceil(); d++) L0Bundle('part$d', '', '', [for (final x in all.skip((d - 1) * perDay).take(perDay)) x.sid]),
      ];
      _sizes = [for (final b in bundles) b.ids.length];
      return all;
    }
    if (by.isNotEmpty) {
      final last = kept.removeLast();
      kept.add(L0Bundle(last.id, last.title, last.place, [...last.ids, ...by.keys]));
      out.addAll(by.values);
    }
    bundles = kept;
    _sizes = [for (final b in kept) b.ids.length];
    return out;
  }

  static int _start(int n) => _sizes.take(n - 1).fold<int>(0, (a, b) => a + b);

  /// 묶음 수(n = 1…dayCount). 이름은 옛 「일차」 때 그대로 둔다.
  static int dayCount(List<L0Item> all) => _sizes.length;
  static L0Bundle? bundleOf(int n) => n >= 1 && n <= bundles.length ? bundles[n - 1] : null;

  /// 묶음 이름(상황, 화면 언어로). 표가 없으면 「n묶음」.
  static String titleOf(int n) {
    final t = bundleOf(n)?.title ?? '';
    return t.isEmpty ? trf('{0}묶음', [n]) : tr(t);
  }

  /// n번째 묶음의 새 문장 / 앞 묶음까지의 문장(누적 복습).
  static List<L0Item> day(List<L0Item> all, int d) => d < 1 || d > _sizes.length ? const [] : all.skip(_start(d)).take(_sizes[d - 1]).toList();
  static List<L0Item> before(List<L0Item> all, int d) => all.take(_start(d.clamp(1, _sizes.length + 1))).toList();

  /// 끝낸 묶음(묶음 id).
  static Future<Set<String>> done() async => ((await Prefs.getInstance()).getStringList(_kDone) ?? const []).toSet();

  static Future<void> markDone(String bundle) async {
    final p = await Prefs.getInstance();
    await p.setStringList(_kDone, ((p.getStringList(_kDone) ?? <String>[]).toSet()..add(bundle)).toList());
  }

  /// 옛 일차 기록 → 묶음 기록(한 번만). 묶음 문장이 모두 옛날에 끝낸 일차(파일 차례 20개씩) 안에 있으면 끝낸 묶음.
  /// 옛 날짜별 달성률(`l0_review_rate`)은 묶음과 범위가 달라 옮기지 않고 그대로 둔다(새 묶음 기록부터 다시 쌓임).
  static Future<void> migrate(List<L0Item> fileOrder, List<L0Bundle> table) async {
    final p = await Prefs.getInstance();
    if (p.getBool(_kMigrated) ?? false) return;
    if (table.isEmpty) return;
    final oldDays = (p.getStringList(_kOldDone) ?? const []).map(int.tryParse).whereType<int>().toSet();
    if (oldDays.isNotEmpty) {
      final idx = {for (final (i, x) in fileOrder.indexed) x.sid: i};
      bool seen(String sid) => idx[sid] != null && oldDays.contains(idx[sid]! ~/ oldPerDay + 1);
      final done = {...?p.getStringList(_kDone)};
      for (final b in table) {
        if (b.ids.isNotEmpty && b.ids.every(seen)) done.add(b.id);
      }
      await p.setStringList(_kDone, done.toList());
    }
    await p.setBool(_kMigrated, true);
  }

  /// 묶음 누적 복습의 달성률(%) — 묶음마다 마지막 값(묶음 id → %).
  static Future<Map<String, int>> rates() async {
    final m = <String, int>{};
    for (final s in (await Prefs.getInstance()).getStringList(_kRate) ?? const <String>[]) {
      final i = s.lastIndexOf(':');
      if (i > 0 && int.tryParse(s.substring(i + 1)) != null) m[s.substring(0, i)] = int.parse(s.substring(i + 1));
    }
    return m;
  }

  static Future<void> saveRate(String bundle, int pct) async {
    final m = await rates()..[bundle] = pct;
    await (await Prefs.getInstance()).setStringList(_kRate, [for (final e in m.entries) '${e.key}:${e.value}']);
  }

  /// 칭찬만 한다(낮아도 나무라지 않음).
  static String praise(int pct) => pct >= 90
      ? '거의 다 기억하고 있어요. 대단해요!'
      : pct >= 60
          ? '절반 넘게 기억하고 있어요. 잘하고 있어요!'
          : '여기까지 온 것만으로도 잘하고 있어요. 다시 보면 더 늘어요!';
}

/// 읽어 주기(녹음이 있으면 녹음, 없으면 기기 TTS) — 실패해도(소리 장치 없음 등) 화면은 그대로.
void _say(String text) => speakSentence(text).catchError((_) {});

/// 첫 화면 — 안내, 동네 지도(장소 핀 = 상황 묶음), 묶음 목록(위에서부터 차례로).
class L0CourseScreen extends StatefulWidget {
  const L0CourseScreen({super.key});
  @override
  State<L0CourseScreen> createState() => _L0CourseScreenState();
}

class _L0CourseScreenState extends State<L0CourseScreen> {
  List<L0Item>? _all;
  List<L0Place> _places = const [];
  Set<String> _done = {};
  Map<String, int> _rates = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await L0Data.load();
    final places = await L0Place.load();
    final done = await L0Data.done();
    final rates = await L0Data.rates();
    if (!mounted) return;
    setState(() {
      _all = all;
      _places = places;
      _done = done;
      _rates = rates;
    });
  }

  bool _isDone(int n) => _done.contains(L0Data.bundleOf(n)?.id);

  Future<void> _open(int n, {VoidCallback? before}) async {
    before?.call();
    await openFull(context, (_) => L0DayScreen(day: n));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('L0 자주 쓰는 문장'))),
      body: all == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)), children: [
              Text(tr('${Lang.nation} 사람들이 정말 많이 쓰는 문장을 상황별 묶음으로 익혀요. 둘째 묶음부터는 앞 묶음까지 배운 문장을 먼저 복습해요.'),
                  style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
              const SizedBox(height: 4),
              Text(trf('{0}/{1}묶음 마침 · 문장 {2}개', [List.generate(L0Data.dayCount(all), (i) => i + 1).where(_isDone).length, L0Data.dayCount(all), all.length]),
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              if (_places.isNotEmpty && L0Data.bundles.any((b) => b.place.isNotEmpty)) ...[
                const SizedBox(height: 12),
                _map(all),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                  child: Text(tr('장소를 누르면 그곳의 상황이 펼쳐져요'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ),
              ],
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                child: Text(tr('상황 목록 · 위에서부터 차례로'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5, fontWeight: FontWeight.w700)),
              ),
              for (var d = 1; d <= L0Data.dayCount(all); d++) _dayTile(all, d),
            ]),
    );
  }

  /// 동네 지도 — 장소 핀 = 그곳의 상황 묶음들. 핀 위 숫자 = 끝낸 묶음 / 묶음 수.
  Widget _map(List<L0Item> all) {
    final at = <String, List<int>>{};
    for (var n = 1; n <= L0Data.bundles.length; n++) {
      (at[L0Data.bundles[n - 1].place] ??= []).add(n);
    }
    final places = [for (final p in _places) if (at.containsKey(p.id)) p];
    return L0PlaceMap(
      key: const ValueKey('l0-map'),
      places: places,
      total: {for (final p in places) p.id: at[p.id]!.length},
      done: {for (final p in places) p.id: at[p.id]!.where(_isDone).length},
      onTap: (p) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        backgroundColor: AppColors.washi,
        builder: (sheet) => SafeArea(
          child: ListView(key: const ValueKey('l0-place-sheet'), shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                Text(p.emoji, style: const TextStyle(fontSize: 26)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(trf('{0} · 상황 {1}개', [UiLang.trUi(p.name), at[p.id]!.length]), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.sumi)),
                ),
              ]),
            ),
            for (final n in at[p.id]!) _dayTile(all, n, before: () => Navigator.pop(sheet)),
          ]),
        ),
      ),
    );
  }

  Widget _dayTile(List<L0Item> all, int d, {VoidCallback? before}) {
    final items = L0Data.day(all, d);
    final isDone = _isDone(d);
    final isNext = !isDone && List.generate(d - 1, (i) => i + 1).every(_isDone);
    final rate = _rates[L0Data.bundleOf(d)?.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isNext ? AppColors.washiDeep : AppColors.washi,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isNext ? AppColors.ai : AppColors.line, width: isNext ? 1.4 : 1)),
        child: InkWell(
          key: ValueKey(before == null ? 'l0-day$d' : 'l0-sheet-day$d'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => _open(d, before: before),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(children: [
              SizedBox(width: 30, child: Text('$d', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ai))),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(L0Data.titleOf(d), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.sumi)),
                  if (items.isNotEmpty) Text(items.first.id, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
                  Text(
                      d == 1
                          ? trf('새 문장 {0}개', [items.length])
                          : trf('누적 복습 {0}문장 + 새 문장 {1}개{2}', [L0Data.before(all, d).length, items.length, rate == null ? '' : trf(' · 달성률 {0}%', [rate])]),
                      style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                ]),
              ),
              if (isDone)
                const Icon(Icons.check_circle, color: AppColors.matcha, size: 20)
              else if (isNext)
                Text(tr('다음'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ai)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 묶음 하나 — (둘째 묶음부터) 누적 복습 → 달성률 → 이 묶음의 새 문장. [day] = 묶음 차례(1부터).
class L0DayScreen extends StatefulWidget {
  final int day;
  const L0DayScreen({super.key, required this.day});
  @override
  State<L0DayScreen> createState() => _L0DayScreenState();
}

class _L0DayScreenState extends State<L0DayScreen> {
  List<L0Item>? _all;
  late bool _reviewing = widget.day > 1; // 둘째 묶음부터 복습이 먼저
  int? _rate; // 복습을 끝낸 뒤 달성률
  List<L0Item> _deck = [];
  final Set<String> _known = {};
  int _seen = 0, _i = 0;
  bool _flipped = false;

  @override
  void initState() {
    super.initState();
    Usage.l0(widget.day);
    L0Data.load().then((all) {
      if (!mounted) return;
      setState(() {
        _all = all;
        _deck = L0Data.before(all, widget.day)..shuffle();
        if (_deck.isEmpty) _reviewing = false;
      });
    });
  }

  @override
  void dispose() {
    DialogueAudio.instance.stop().catchError((_) {});
    super.dispose();
  }

  void _flip() {
    setState(() => _flipped = true);
    _say(_deck[_i].id);
  }

  void _next(bool known) {
    if (known) _known.add(_deck[_i].sid);
    _seen = _i + 1;
    if (_i + 1 >= _deck.length) {
      _endReview();
      return;
    }
    setState(() {
      _i++;
      _flipped = false;
    });
  }

  Future<void> _endReview() async {
    final pct = _seen == 0 ? 0 : (_known.length * 100 / _seen).round();
    final b = L0Data.bundleOf(widget.day);
    if (_seen > 0 && b != null) await L0Data.saveRate(b.id, pct);
    if (!mounted) return;
    setState(() {
      _reviewing = false;
      _rate = _seen == 0 ? null : pct;
    });
  }

  Future<void> _finish() async {
    final b = L0Data.bundleOf(widget.day);
    if (b != null) await L0Data.markDone(b.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(all == null ? tr('L0 자주 쓰는 문장') : _reviewing ? trf('{0} · 누적 복습', [L0Data.titleOf(widget.day)]) : trf('{0} · 새 문장', [L0Data.titleOf(widget.day)]))),
      body: all == null ? const Center(child: CircularProgressIndicator()) : (_reviewing ? _review() : _today(all)),
      bottomNavigationBar: all == null
          ? null
          : Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 16 + bottomInset(context)),
              child: _reviewing
                  ? OutlinedButton(
                      key: const ValueKey('l0-rate'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48), foregroundColor: AppColors.ai, side: const BorderSide(color: AppColors.ai)),
                      onPressed: _endReview,
                      child: Text(tr('달성률 보기'), style: const TextStyle(fontWeight: FontWeight.w800)),
                    )
                  : FilledButton(
                      key: const ValueKey('l0-finish'),
                      style: FilledButton.styleFrom(backgroundColor: AppColors.ai, minimumSize: const Size.fromHeight(48)),
                      onPressed: _finish,
                      child: Text(tr('이 묶음 마침'), style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
            ),
    );
  }

  Widget _review() {
    final it = _deck[_i];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(trf('{0}/{1} · 아는 문장 {2}개', [_i + 1, _deck.length, _known.length]), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 4),
        Text(tr('뜻을 보고 ${Lang.ko}로 말해 본 뒤 카드를 뒤집어요.'), style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
        const SizedBox(height: 12),
        Expanded(
          child: Material(
            color: AppColors.washiDeep,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.line)),
            child: InkWell(
              key: const ValueKey('l0-card'),
              borderRadius: BorderRadius.circular(16),
              onTap: _flipped ? () => _say(it.id) : _flip,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(it.ko, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.sumi)),
                    if (_flipped) ...[
                      const SizedBox(height: 18),
                      Text(it.id, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.ai)),
                      const SizedBox(height: 6),
                      if (UiLang.code == 'ko') Text(it.rd, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                    ] else ...[
                      const SizedBox(height: 18),
                      Text(tr('눌러서 뒤집기'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    ],
                  ]),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_flipped)
          Row(children: [
            Expanded(
              child: OutlinedButton(
                key: const ValueKey('l0-again'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                onPressed: () => _next(false),
                child: Text(tr('다음에 다시')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton(
                key: const ValueKey('l0-known'),
                style: FilledButton.styleFrom(backgroundColor: AppColors.matcha, minimumSize: const Size.fromHeight(48)),
                onPressed: () => _next(true),
                child: Text(tr('알아요'), style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ),
          ])
        else
          const SizedBox(height: 48),
      ]),
    );
  }

  Widget _today(List<L0Item> all) {
    final items = L0Data.day(all, widget.day);
    return ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 16), children: [
      if (_rate != null)
        Container(
          key: const ValueKey('l0-result'),
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(trf('누적 복습 달성률 {0}%', [_rate]), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.sumi)),
            Text(trf('복습한 {0}문장 가운데 {1}문장을 알고 있어요.', [_seen, _known.length]), style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
            const SizedBox(height: 4),
            Text(tr(L0Data.praise(_rate!)), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.matcha)),
          ]),
        ),
      Text(tr('새 문장 — 눌러서 듣고 따라 말해요.'), style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
      const SizedBox(height: 8),
      for (var n = 0; n < items.length; n++)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Material(
            color: AppColors.washi,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
            child: InkWell(
              key: ValueKey('l0-${items[n].sid}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => _say(items[n].id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 28, child: Text('${n + 1}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ai))),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(items[n].id, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                      if (UiLang.code == 'ko') Text(items[n].rd, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
                      const SizedBox(height: 2),
                      Text(items[n].ko, style: const TextStyle(fontSize: 14, color: AppColors.sumiLight)),
                    ]),
                  ),
                  const Icon(Icons.volume_up_outlined, size: 18, color: AppColors.muted),
                ]),
              ),
            ),
          ),
        ),
    ]);
  }
}
