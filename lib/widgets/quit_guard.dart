import 'package:flutter/material.dart' hide Text;

import '../core/tr_text.dart';

/// 푸는 중인 퀴즈·시험에서 뒤로 가기(안드로이드 뒤로 단추·아이폰 쓸어 넘기기·앱바 ←)를 누르면 한 번 묻는다(외부 리뷰 12-13).
/// [active] 가 false(시작 전·끝난 뒤)면 그대로 나간다.
class QuitGuard extends StatelessWidget {
  final bool active;
  final Widget child;
  const QuitGuard({super.key, required this.active, required this.child});

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !active,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final quit = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text('그만둘까요?'),
              content: const Text('지금까지 푼 답은 저장되지 않아요.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('계속 풀기')),
                TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('그만두기')),
              ],
            ),
          );
          if (quit == true && context.mounted) Navigator.of(context).pop();
        },
        child: child,
      );
}
