// 영어 화면 홈 한 장 — 아래 탭 이름 번역·연속 「1 day」 확인용(uk 리뷰 2차 12-10).
// 사용: python3 tools/pane_shots.py <UDID> <폴더> integration_test/en_home_shot_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/ui_lang.dart';
import 'package:indo_universe/main.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('en home shot', (t) async {
    await embedInit(standalone: true);
    await UiLang.set('en');
    await t.pumpWidget(embedApp());
    for (var i = 0; i < 8 && find.byType(NavigationBar).evaluate().isEmpty && find.byType(NavigationRail).evaluate().isEmpty; i++) {
      await wait(t, 2000);
      final later = find.textContaining('Later');
      if (later.evaluate().isNotEmpty) await t.tap(later.first);
    }
    await wait(t, 3000);
    print('SHOT:31_home_en');
    await wait(t, 1500);
  });
}
