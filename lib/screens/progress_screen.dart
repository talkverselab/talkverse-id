import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';
import '../main.dart';
import '../services/memo_service.dart';
import '../widgets/achievement_desk.dart';

/// 진행 탭 — 성과 데스크 + 어근 / 메모 요약.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _rootsTotal = 0, _rootsKnown = 0;
  int _memos = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final roots = await appDb.roots.count().getSingle();
    final known = await rootRepo.knownRoots();
    final memos = await MemoService.instance.count();
    if (!mounted) return;
    setState(() {
      _rootsTotal = roots;
      _rootsKnown = known.length;
      _memos = memos;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                      // 「회화 턴」 숫자·편별 막대는 지금 회화 화면이 올리지 않아 늘 0 이라 뺐다(외부 리뷰 12-13)
                      Expanded(child: _Stat('어근', _rootsKnown, _rootsTotal, AppColors.sogan)),
                      const SizedBox(width: 8),
                      Expanded(child: _Stat('메모', _memos, null, AppColors.laut)),
                    ],
                  ),
                  const SizedBox(height: 16),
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
