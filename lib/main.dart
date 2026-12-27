import 'package:flutter/material.dart';

import 'embed.dart';

export 'embed.dart';

/// 단독 앱. 초기화와 앱 위젯은 lib/embed.dart — 통합 앱(Talkverse)도 같은 두 함수를 쓴다.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BootScreen()); // 빈 로고에 멈춰 보이지 않게 준비보다 먼저 그린다(12-25)
  await embedInit(standalone: true);
  runApp(embedApp());
}
