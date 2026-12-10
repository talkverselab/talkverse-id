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

/// L0 자주 쓰는 문장 — 200문장, 하루 20문장 × 10일(사용자 2026-12-02, 베트남어앱 「L0 자주 쓰는 문장」 과정이 본보기).
/// 2일차부터 **맨 위에 누적 복습**(전날까지 배운 문장 플래시카드: 뜻을 보고 말해 본 뒤 뒤집고, 아는 문장만 체크).
/// 달성률 = 복습한 문장 가운데 체크한 문장의 비율 — 낮아도 그대로 보여 주고 칭찬만 한다. 「달성률 보기」로 언제든 끝낸다.
/// 원고 `assets/data/sentences/id_l0_sentences.json`(서버 원고로 덮어쓸 수 있음). 소리 = 서버 음성 목록의 `l0_` 줄을 문장 글자로 찾아 녹음, 없으면 기기 TTS. 무료.
class L0Item {
  final String sid, id, rd, ko;
  const L0Item(this.sid, this.id, this.rd, this.ko);
}

class L0Data {
  static const perDay = 20;
  static const _rel = 'sentences/id_l0_sentences.json';
  static const _kDone = 'l0_days_done', _kRate = 'l0_review_rate';
  static Future<List<L0Item>>? _f;

  static Future<List<L0Item>> load() => _f ??= ScriptSync.instance.load(_rel).then(parse);
  static void clearCache() => _f = null;

  static List<L0Item> parse(String raw) => [
        for (final x in (jsonDecode(raw) as Map<String, dynamic>)['sentences'] as List)
          L0Item(x['sid'] as String, x['id'] as String, x['rd'] as String? ?? '', x['ko'] as String? ?? ''),
      ];

  static int dayCount(List<L0Item> all) => (all.length / perDay).ceil();
  static List<L0Item> day(List<L0Item> all, int d) => all.skip((d - 1) * perDay).take(perDay).toList();
  static List<L0Item> before(List<L0Item> all, int d) => all.take((d - 1) * perDay).toList();

  static Future<Set<int>> done() async =>
      ((await Prefs.getInstance()).getStringList(_kDone) ?? const []).map(int.tryParse).whereType<int>().toSet();

  static Future<void> markDone(int d) async {
    final p = await Prefs.getInstance();
    await p.setStringList(_kDone, ((p.getStringList(_kDone) ?? <String>[]).toSet()..add('$d')).toList());
  }

  /// 그날 누적 복습의 달성률(%) — 날마다 마지막 값.
  static Future<Map<int, int>> rates() async {
    final m = <int, int>{};
    for (final s in (await Prefs.getInstance()).getStringList(_kRate) ?? const <String>[]) {
      final a = s.split(':');
      if (a.length == 2 && int.tryParse(a[0]) != null && int.tryParse(a[1]) != null) m[int.parse(a[0])] = int.parse(a[1]);
    }
    return m;
  }

  static Future<void> saveRate(int d, int pct) async {
    final m = await rates()..[d] = pct;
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

/// 날짜 목록.
class L0CourseScreen extends StatefulWidget {
  const L0CourseScreen({super.key});
  @override
  State<L0CourseScreen> createState() => _L0CourseScreenState();
}

class _L0CourseScreenState extends State<L0CourseScreen> {
  List<L0Item>? _all;
  Set<int> _done = {};
  Map<int, int> _rates = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await L0Data.load();
    final done = await L0Data.done();
    final rates = await L0Data.rates();
    if (!mounted) return;
    setState(() {
      _all = all;
      _done = done;
      _rates = rates;
    });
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
              Text(tr('인도네시아 사람들이 정말 많이 쓰는 문장을 하루 20개씩 익혀요. 둘째 날부터는 전날까지 배운 문장을 먼저 복습해요.'),
                  style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
              const SizedBox(height: 4),
              Text(trf('{0}/{1}일 마침 · 문장 {2}개', [_done.length, L0Data.dayCount(all), all.length]), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              const SizedBox(height: 12),
              for (var d = 1; d <= L0Data.dayCount(all); d++) _dayTile(all, d),
            ]),
    );
  }

  Widget _dayTile(List<L0Item> all, int d) {
    final items = L0Data.day(all, d);
    final isDone = _done.contains(d);
    final isNext = !isDone && List.generate(d - 1, (i) => i + 1).every(_done.contains);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: isNext ? AppColors.washiDeep : AppColors.washi,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isNext ? AppColors.ai : AppColors.line, width: isNext ? 1.4 : 1)),
        child: InkWell(
          key: ValueKey('l0-day$d'),
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            await openFull(context, (_) => L0DayScreen(day: d));
            _load();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(children: [
              SizedBox(width: 52, child: Text(trf('{0}일차', [d]), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ai))),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(items.first.id, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.sumi)),
                  Text(
                      d == 1
                          ? trf('새 문장 {0}개', [items.length])
                          : trf('누적 복습 {0}문장 + 새 문장 {1}개{2}', [(d - 1) * L0Data.perDay, items.length, _rates[d] == null ? '' : trf(' · 달성률 {0}%', [_rates[d]])]),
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

/// 하루치 — (2일차부터) 누적 복습 → 달성률 → 오늘의 새 문장.
class L0DayScreen extends StatefulWidget {
  final int day;
  const L0DayScreen({super.key, required this.day});
  @override
  State<L0DayScreen> createState() => _L0DayScreenState();
}

class _L0DayScreenState extends State<L0DayScreen> {
  List<L0Item>? _all;
  late bool _reviewing = widget.day > 1; // 2일차부터 복습이 먼저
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
    if (_seen > 0) await L0Data.saveRate(widget.day, pct);
    if (!mounted) return;
    setState(() {
      _reviewing = false;
      _rate = _seen == 0 ? null : pct;
    });
  }

  Future<void> _finish() async {
    await L0Data.markDone(widget.day);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(_reviewing ? trf('{0}일차 · 누적 복습', [widget.day]) : trf('{0}일차 · 새 문장', [widget.day]))),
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
                      child: Text(tr('오늘 문장 마침'), style: const TextStyle(fontWeight: FontWeight.w800)),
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
        Text(tr('뜻을 보고 인도네시아어로 말해 본 뒤 카드를 뒤집어요.'), style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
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
      Text(tr('오늘의 새 문장 — 눌러서 듣고 따라 말해요.'), style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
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
