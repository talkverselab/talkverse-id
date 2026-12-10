// 영어 화면 네 곳 확인(uk 12-10, ~/talkverse/READY/EN_SCREEN_CHECK.md) — 언어감각·어근/접사·커리큘럼·글자 소리.
// 사용: python3 tools/pane_shots.py <UDID> <폴더> integration_test/en_check_test.dart
// ignore_for_file: avoid_print
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/ui_lang.dart';
import 'package:indo_universe/main.dart';
import 'package:indo_universe/screens/affix_screen.dart';
import 'package:indo_universe/screens/alphabet_screen.dart';
import 'package:indo_universe/screens/curriculum_screen.dart';
import 'package:indo_universe/screens/roots_screen.dart';
import 'package:indo_universe/screens/sense_course_screen.dart';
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

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 2500);
    final e = t.takeException();
    if (e != null) print('NOTE:$name 예외 $e');
    print('SHOT:$name');
    await wait(t, 2000);
  }

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);

  Future<void> step(String name, Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      print('NOTE:$name 실패 $e');
    }
  }

  Future<void> home(WidgetTester t) async {
    try {
      nav(t).popUntil((r) => r.isFirst);
      await wait(t, 600);
    } catch (_) {}
  }

  testWidgets('en check', (t) async {
    await embedInit(standalone: true);
    await UiLang.set('en');
    await t.pumpWidget(embedApp());
    for (var i = 0; i < 8 && find.byType(NavigationBar).evaluate().isEmpty && find.byType(NavigationRail).evaluate().isEmpty; i++) {
      await wait(t, 2000);
      final later = find.textContaining('Later');
      if (later.evaluate().isNotEmpty) await t.tap(later.first);
    }
    await wait(t, 2000);

    // 1. 언어감각 — 목록 + 첫 회차
    await step('sense', () async {
      nav(t).push(MaterialPageRoute<void>(builder: (_) => const SenseCourseScreen()));
      await shot(t, 'en1_sense_list');
      await t.tap(find.textContaining('Learning meN-').last);
      await shot(t, 'en2_sense_lesson');
      await t.drag(find.byType(Scrollable).last, const Offset(0, -500));
      await shot(t, 'en3_sense_lesson_more');
    });
    await home(t);

    // 2. 어근·접사 — 어근 목록(첫 항목 펼침) + 접사 사전
    await step('roots', () async {
      nav(t).push(MaterialPageRoute<void>(builder: (_) => const RootsScreen()));
      await wait(t, 1500);
      await t.tap(find.byType(ExpansionTile).first);
      await shot(t, 'en4_roots');
    });
    await home(t);
    await step('affix', () async {
      nav(t).push(MaterialPageRoute<void>(builder: (_) => const AffixScreen()));
      await wait(t, 1500);
      await t.drag(find.byType(Scrollable).last, const Offset(0, -350));
      await wait(t, 800);
      final tiles = find.byType(ExpansionTile);
      if (tiles.evaluate().isNotEmpty) await t.tap(tiles.first);
      await shot(t, 'en5_affix');
    });
    await home(t);

    // 3. 커리큘럼
    await step('curriculum', () async {
      nav(t).push(MaterialPageRoute<void>(builder: (_) => const CurriculumScreen()));
      await shot(t, 'en6_curriculum');
    });
    await home(t);

    // 4. 글자·소리 — 알파벳 + 모음 a 시트(모음 그림) + 자음 시트
    await step('alphabet', () async {
      nav(t).push(MaterialPageRoute<void>(builder: (_) => const AlphabetScreen()));
      await shot(t, 'en7_alphabet');
      await t.tap(find.text('a').first);
      await wait(t, 1500);
      await t.drag(find.byType(Scrollable).last, const Offset(0, -300));
      await shot(t, 'en8_letter_sheet');
    });
    await home(t);
  });
}
