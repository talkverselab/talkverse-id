// 심사 준비 화면 찍기(12-08) — 실행: python3 tools/pane_shots.py <UDID> <출력폴더> integration_test/review_shots_test.dart
// 화면을 하나씩 열어 SHOT:<이름> 을 찍는다. 한 화면이 실패해도 다음 화면으로 넘어간다.
// ignore_for_file: avoid_print
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/ui_lang.dart';
import 'package:indo_universe/main.dart';
import 'package:indo_universe/screens/about_screen.dart';
import 'package:indo_universe/screens/affix_screen.dart';
import 'package:indo_universe/screens/alphabet_screen.dart';
import 'package:indo_universe/screens/curriculum_screen.dart';
import 'package:indo_universe/screens/dialogue_card_screen.dart';
import 'package:indo_universe/screens/dialogue_screen.dart';
import 'package:indo_universe/screens/flashcard_screen.dart';
import 'package:indo_universe/screens/l0_course_screen.dart';
import 'package:indo_universe/screens/loanword_screen.dart';
import 'package:indo_universe/screens/login_screen.dart';
import 'package:indo_universe/screens/paywall_screen.dart';
import 'package:indo_universe/screens/roots_screen.dart';
import 'package:indo_universe/screens/sense_course_screen.dart';
import 'package:indo_universe/screens/ui_lang_select_screen.dart';
import 'package:indo_universe/screens/variants_screen.dart';
import 'package:indo_universe/screens/word_freq_screen.dart';
import 'package:indo_universe/services/dialogue_service.dart';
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

  Future<void> open(WidgetTester t, String name, Widget Function() b, {Future<void> Function()? then}) async {
    try {
      nav(t).push(MaterialPageRoute<void>(builder: (_) => b()));
      await shot(t, name);
      if (then != null) await then();
    } catch (e) {
      print('NOTE:$name 실패 $e');
    }
    try {
      nav(t).popUntil((r) => r.isFirst);
      await wait(t, 600);
    } catch (_) {}
  }

  Future<void> tab(WidgetTester t, String label, String name) async {
    try {
      final rail = find.byType(NavigationRail).evaluate().isNotEmpty;
      await t.tap(find.descendant(of: find.byType(rail ? NavigationRail : NavigationBar), matching: find.text(label)).first);
      await shot(t, name);
    } catch (e) {
      print('NOTE:$name 실패 $e');
    }
  }

  testWidgets('review shots', timeout: const Timeout(Duration(minutes: 20)), (t) async {
    await embedInit(standalone: true);
    await t.pumpWidget(embedApp());
    await wait(t, 2500);
    final later = find.textContaining('나중에');
    if (later.evaluate().isNotEmpty) {
      print('SHOT:00_sync_ko');
      await wait(t, 1500);
      await t.tap(later.first);
      await wait(t, 2000);
    }
    if (find.byType(UiLangSelectScreen).evaluate().isNotEmpty) await shot(t, '01_first_uilang_ko');
    await UiLang.set('ko');
    // 화면 언어 고르기 문은 값이 그대로면 다시 그려지지 않는다 — 앱을 한 번 내렸다 올린다.
    // 다시 올리면 내려받기 화면이 또 나오므로 「나중에」를 한 번 더 눌러 홈까지 간다.
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(embedApp());
    for (var i = 0; i < 6 && find.byType(NavigationBar).evaluate().isEmpty && find.byType(NavigationRail).evaluate().isEmpty; i++) {
      await wait(t, 2000);
      final again = find.textContaining('나중에');
      if (again.evaluate().isNotEmpty) await t.tap(again.first);
    }
    await wait(t, 2000);
    if (find.byType(NavigationBar).evaluate().isEmpty && find.byType(NavigationRail).evaluate().isEmpty) print('NOTE:홈까지 못 감');
    await DialogueService.instance.ensureLoaded();
    final ds = DialogueService.instance;
    final oldEp = ds.byId('r1_friends_a1'), newEp = ds.byId('l1_01'), locked = ds.byId('r2_culture_a1');
    print('NOTE:편 ${oldEp?.title} / ${newEp?.title} / ${locked?.title}');

    await tab(t, '홈', '02_home_ko');
    await tab(t, '학습', '03_learn_ko');
    try {
      await t.drag(find.byType(Scrollable).last, const Offset(0, -600));
      await shot(t, '04_learn_more_ko');
    } catch (_) {}
    await tab(t, '진행', '05_progress_ko');
    await tab(t, '프로필', '06_profile_ko');
    try {
      await t.drag(find.byType(Scrollable).last, const Offset(0, -700));
      await shot(t, '07_profile_settings_ko');
    } catch (_) {}
    await tab(t, '홈', '02_home_ko');

    await open(t, '08_l0_course_ko', () => const L0CourseScreen());
    await open(t, '09_l0_day1_ko', () => const L0DayScreen(day: 1));
    await open(t, '10_dialogue_home_ko', () => const DialogueHomeScreen());
    await open(t, '11_dialogue_list_ko', () => const DialogueListScreen(region: 'R1', island: 'friends'));
    if (oldEp != null) {
      await open(t, '12_dialogue_old_ko', () => DialogueScreen(dialogue: oldEp));
      await open(t, '13_dialogue_old_card_ko', () => DialogueCardScreen(dialogue: oldEp));
    }
    if (newEp != null) await open(t, '14_dialogue_new_ko', () => DialogueScreen(dialogue: newEp));
    await open(t, '15_words_ko', () => const WordFreqScreen(), then: () async {
      final tiles = find.byType(InkWell);
      if (tiles.evaluate().length > 3) {
        await t.tap(tiles.at(3), warnIfMissed: false);
        await shot(t, '16_words_unit_ko');
      }
    });
    await open(t, '17_alphabet_ko', () => const AlphabetScreen());
    await open(t, '18_sense_course_ko', () => const SenseCourseScreen());
    await open(t, '19_sense_lesson_ko', () => const SenseLessonScreen(index: 0));
    await open(t, '20_affix_ko', () => const AffixScreen());
    await open(t, '21_roots_ko', () => const RootsScreen());
    await open(t, '22_loanword_ko', () => const LoanwordScreen());
    await open(t, '23_variants_ko', () => const VariantsScreen());
    await open(t, '24_flashcard_ko', () => const FlashcardScreen());
    await open(t, '25_curriculum_ko', () => const CurriculumScreen());
    await open(t, '26_about_ko', () => const AboutScreen());
    await open(t, '27_uilang_ko', () => const UiLangSelectScreen());
    try {
      PaywallScreen.show(nav(t).overlay!.context); // 앱에서처럼 아래에서 올라오는 창으로 연다
      await shot(t, '28_paywall_ko');
      nav(t).popUntil((r) => r.isFirst);
      await wait(t, 600);
    } catch (e) {
      print('NOTE:28_paywall_ko 실패 $e');
    }
    if (locked != null) await open(t, '29_locked_ko', () => DialogueScreen(dialogue: locked));
    await open(t, '30_login_ko', () => const LoginScreen());

    await UiLang.set('en');
    await wait(t, 3000);
    await tab(t, 'Home', '31_home_en');
    if (find.text('Home').evaluate().isEmpty) await shot(t, '31_home_en');
    await open(t, '32_dialogue_home_en', () => const DialogueHomeScreen());
    if (oldEp != null) await open(t, '33_dialogue_old_en', () => DialogueScreen(dialogue: oldEp));
    if (newEp != null) await open(t, '34_dialogue_new_en', () => DialogueScreen(dialogue: newEp));
    await open(t, '35_words_en', () => const WordFreqScreen());
    try {
      PaywallScreen.show(nav(t).overlay!.context); // 앱에서처럼 아래에서 올라오는 창으로 연다
      await shot(t, '36_paywall_en');
      nav(t).popUntil((r) => r.isFirst);
      await wait(t, 600);
    } catch (e) {
      print('NOTE:36_paywall_en 실패 $e');
    }
    if (locked != null) await open(t, '37_locked_en', () => DialogueScreen(dialogue: locked));
    await open(t, '38_l0_day1_en', () => const L0DayScreen(day: 1));
    await UiLang.set('ko');
    await wait(t, 1000);
    t.takeException();
  });
}
