import '../core/l10n.dart';
import '../core/ui_lang.dart';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';
import '../core/prefs.dart';
import '../services/curriculum_service.dart';
import '../services/dialogue_service.dart';
import '../services/learner_prefs.dart';

import '../core/theme.dart';
import '../services/tts_service.dart';
import '../widgets/affix_text.dart';
import '../widgets/indo_decor.dart';

/// 복습 카드 한 장 — 지금 쓰는 회화(DialogueService)의 한 줄.
class _Card {
  final Dialogue d;
  final DialogueTurn t;
  _Card(this.d, this.t);
  String get key => '${d.id}#${t.num}';
}

/// 문장 플래시카드 — 한국어 먼저 → 탭하면 배우는 말 공개 → 3단계 평가.
/// 카드는 통과한 회화(커리큘럼 기록)의 문장에서 뽑는다 — 없으면 마지막으로 연 편, 그것도 없으면 첫 무료 편.
/// 평가는 기기에 저장하고 「다시」「어려움」을 받은 문장을 다음 복습에 먼저 낸다(외부 리뷰 12-13 — 옛 L1 문장 무작위·평가 미저장이던 것).
class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({super.key});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  static const _kGrades = 'flash_grades_v1';
  List<_Card> _cards = [];
  Map<String, int> _grades = {};
  int _i = 0;
  bool _revealed = false;
  bool _loading = true;
  int _good = 0, _hard = 0, _again = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final ds = DialogueService.instance;
    await ds.ensureLoaded();
    await CurriculumService.instance.ensureLoaded();
    final p = await Prefs.getInstance();
    try {
      _grades = (jsonDecode(p.getString(_kGrades) ?? '{}') as Map).map((k, v) => MapEntry('$k', (v as num).toInt()));
    } catch (_) {
      _grades = {};
    }
    final passed = CurriculumService.instance.state.passedDialogues.toSet();
    var ds0 = ds.all.where((d) => passed.contains(d.id)).toList();
    if (ds0.isEmpty) ds0 = ds.all.where((d) => d.id == ds.lastOpenedId).toList();
    if (ds0.isEmpty) ds0 = ds.all.where((d) => d.free).take(1).toList();
    final pool = [for (final d in ds0) for (final t in d.turns) if (t.tl.isNotEmpty && t.ko.isNotEmpty) _Card(d, t)];
    pool.shuffle(Random());
    // 다시(0)·어려움(1) 받은 문장 먼저, 그다음 처음 보는 문장, 잘함(2)은 맨 뒤
    int rank(_Card c) => switch (_grades[c.key]) { 0 => 0, 1 => 1, null => 2, _ => 3 };
    pool.sort((a, b) => rank(a).compareTo(rank(b)));
    if (!mounted) return;
    setState(() {
      _cards = pool.take(20).toList();
      _loading = false;
    });
  }

  void _grade(int g) {
    _grades[_cards[_i].key] = g;
    Prefs.getInstance().then((p) => p.setString(_kGrades, jsonEncode(_grades)));
    setState(() {
      if (g == 0) _again++;
      if (g == 1) _hard++;
      if (g == 2) _good++;
      _revealed = false;
      _i++;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(appBar: AppBar(title: const Text('복습')), body: const Center(child: CircularProgressIndicator()));
    }
    if (_cards.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('복습')),
        body: const Center(child: Text('복습할 문장이 없습니다.')),
      );
    }
    if (_i >= _cards.length) {
      return Scaffold(
        backgroundColor: AppColors.gading,
        appBar: AppBar(title: const Text('복습 완료')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BadgeStamp(text: 'OK', size: 72, color: AppColors.laut),
              const SizedBox(height: 16),
              Text('${_cards.length}장  ·  잘함 $_good / 어려움 $_hard / 다시 $_again',
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => setState(() {
                  _i = 0;
                  _good = _hard = _again = 0;
                  _loading = true;
                  _load();
                }),
                child: const Text('다시 섞기'),
              ),
            ],
          ),
        ),
      );
    }
    final card = _cards[_i];
    final t = card.d.view(card.t);
    return Scaffold(
      backgroundColor: AppColors.gading,
      appBar: AppBar(title: Text('복습  ${_i + 1}/${_cards.length}')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _revealed = true),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.emas, width: 1.2),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(UiLang.tr(DialogueService.levelKo[card.d.region] ?? card.d.title),
                          style: const TextStyle(fontSize: 11, color: AppColors.kayuLight, letterSpacing: 1)),
                      const SizedBox(height: 16),
                      Text(LearnerPrefs.fill(t.ko, ko: true),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.kayu)),
                      const SizedBox(height: 24),
                      if (_revealed) ...[
                        AffixText(LearnerPrefs.fill(t.tl), fontSize: 22),
                        const SizedBox(height: 12),
                        IconButton.filled(
                          onPressed: () => TtsService.instance.speak(LearnerPrefs.fill(t.tl)),
                          icon: const Icon(Icons.volume_up),
                        ),
                        if (t.note.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(tr(t.note), textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 12, color: AppColors.kayuLight)),
                          ),
                      ] else
                        const Text('탭하여 정답 보기', style: TextStyle(color: AppColors.kayuLight)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(
                  onPressed: _i > 0 ? () => setState(() { _i--; _revealed = false; }) : null,
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(child: _gradeBtn('다시', AppColors.merah, () => _grade(0))),
                const SizedBox(width: 8),
                Expanded(child: _gradeBtn('어려움', AppColors.emasDeep, () => _grade(1))),
                const SizedBox(width: 8),
                Expanded(child: _gradeBtn('잘함', AppColors.laut, () => _grade(2))),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _gradeBtn(String label, Color c, VoidCallback onTap) => FilledButton(
        style: FilledButton.styleFrom(backgroundColor: c),
        onPressed: _revealed ? onTap : null,
        child: Text(label),
      );
}
