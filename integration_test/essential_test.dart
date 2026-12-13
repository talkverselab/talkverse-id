// 토크버스 필수 회화(uk 12-14) — 회화 목록 맨 위 줄·「★ 필수」 뱃지 한 장(한국어 화면).
// 사용: python3 tools/pane_shots.py <UDID> <폴더> integration_test/essential_test.dart
// ignore_for_file: avoid_print
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/ui_lang.dart';
import 'package:indo_universe/main.dart';
import 'package:indo_universe/screens/dialogue_screen.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  testWidgets('essential row', (t) async {
    await embedInit(standalone: true);
    await UiLang.set('ko');
    await t.pumpWidget(embedApp());
    for (var i = 0; i < 8 && find.byType(NavigationBar).evaluate().isEmpty && find.byType(NavigationRail).evaluate().isEmpty; i++) {
      await wait(t, 2000);
      final later = find.textContaining('나중에');
      if (later.evaluate().isNotEmpty) await t.tap(later.first);
    }
    await wait(t, 2000);
    t.state<NavigatorState>(find.byType(Navigator).first).push(MaterialPageRoute<void>(builder: (_) => const DialogueHomeScreen()));
    await wait(t, 3000);
    // 오늘의 컷 아래 필수 줄이 보이게 조금 내린다
    await t.drag(find.byType(Scrollable).last, const Offset(0, -330));
    await wait(t, 2500);
    print('NOTE:essential ${find.byKey(const ValueKey('essential-tv_01')).evaluate().length}');
    print('SHOT:tv_essential_row');
    await wait(t, 2000);
  });
}
