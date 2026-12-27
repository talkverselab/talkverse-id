import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../services/curriculum_service.dart';
import '../services/dialogue_service.dart';
import '../core/theme.dart';
import '../main.dart';
import '../services/memo_service.dart';
import '../widgets/achievement_desk.dart';
import '../widgets/indo_decor.dart';

/// 진행 탭 — 통과한 회화 / 어근 / 메모 실데이터 요약.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _dlgTotal = 0, _dlgPassed = 0;
  int _rootsTotal = 0, _rootsKnown = 0;
  int _memos = 0;
  Map<String, (int, int)> _byLevel = {}; // 회화 단계 → (통과, 전체)
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// 회화 숫자는 지금 쓰는 회화와 커리큘럼 통과 기록에서 센다(외부 리뷰 12-13 — 옛 회화 턴 기록은 오르지 않던 것).
  Future<void> _load() async {
    final ds = DialogueService.instance;
    await ds.ensureLoaded();
    await CurriculumService.instance.ensureLoaded();
    final passed = CurriculumService.instance.state.passedDialogues.toSet();
    final byLevel = <String, (int, int)>{};
    for (final d in ds.all) {
      final c = byLevel[d.region] ?? (0, 0);
      byLevel[d.region] = (c.$1 + (passed.contains(d.id) ? 1 : 0), c.$2 + 1);
    }
    final roots = await appDb.roots.count().getSingle();
    final known = await rootRepo.knownRoots();
    final memos = await MemoService.instance.count();
    if (!mounted) return;
    setState(() {
      _byLevel = byLevel;
      _dlgTotal = ds.all.length;
      _dlgPassed = ds.all.where((d) => passed.contains(d.id)).length;
      _rootsTotal = roots;
      _rootsKnown = known.length;
      _memos = memos;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final levels = [for (final l in DialogueService.levels) if (_byLevel.containsKey(l)) l];
    return Scaffold(
      backgroundColor: AppColors.gading,
      appBar: AppBar(title: const Text('진행')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  // 성과 데스크(일본어앱 시안 02 §5) — 편 완주·그림 카드. 큰 숫자 대신 문장.
                  const AchievementDesk(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _Stat('통과한 회화', _dlgPassed, _dlgTotal, AppColors.merah)),
                      const SizedBox(width: 8),
                      Expanded(child: _Stat('어근', _rootsKnown, _rootsTotal, AppColors.sogan)),
                      const SizedBox(width: 8),
                      Expanded(child: _Stat('메모', _memos, null, AppColors.laut)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (levels.isNotEmpty)
                    IndoCard(
                      title: '회화',
                      child: Column(
                        children: [
                          for (final l in levels)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 90,
                                    child: Text(DialogueService.levelKo[l] ?? l,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                  ),
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: _byLevel[l]!.$2 == 0 ? 0 : _byLevel[l]!.$1 / _byLevel[l]!.$2,
                                        minHeight: 8,
                                        backgroundColor: AppColors.gadingDeep,
                                        color: AppColors.merah,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text('${_byLevel[l]!.$1}/${_byLevel[l]!.$2}',
                                      style: const TextStyle(fontSize: 11, color: AppColors.kayuLight)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final int? total;
  final Color color;
  const _Stat(this.label, this.value, this.total, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.emas.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.kayuLight, letterSpacing: 1)),
          const SizedBox(height: 4),
          // 칸이 좁아도(아이패드 왼쪽 칸) 한 줄로 — 줄어들게
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              total == null ? '$value' : '$value / $total',
              maxLines: 1,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color),
            ),
          ),
        ],
      ),
    );
  }
}
