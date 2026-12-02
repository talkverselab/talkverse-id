import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/screens/l0_course_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> settle(WidgetTester t, Finder until) async {
  for (var i = 0; i < 100 && until.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump();
  }
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    L0Data.clearCache(); // 앞 테스트의 가짜 시계에서 만든 Future 를 다시 쓰지 않게
  });

  test('원고: 200문장, 하루 20문장 × 10일, sid·문장 겹침 없음, 독음·뜻 다 있음', () {
    final all = L0Data.parse(File('assets/data/sentences/id_l0_sentences.json').readAsStringSync());
    expect(all.length, 200);
    expect(L0Data.dayCount(all), 10);
    expect({for (final s in all) s.sid}.length, 200);
    expect({for (final s in all) s.id}.length, 200);
    expect(all.where((s) => s.rd.isEmpty || s.ko.isEmpty), isEmpty);
    expect(L0Data.day(all, 10).length, 20);
    expect(L0Data.before(all, 3).length, 40);
    final cat = {for (final p in (json.decode(File('tool/usage_catalog.json').readAsStringSync()) as Map)['pages'] as List) p['page']: p['tier']};
    for (var d = 1; d <= 10; d++) {
      expect(cat['l0/day$d'], 'free');
    }
  });

  test('달성률 문구는 칭찬만', () {
    for (final p in [0, 30, 60, 100]) {
      expect(L0Data.praise(p), isNot(contains('부족')));
    }
  });

  for (final w in const [320.0, 900.0]) {
    testWidgets('목록 폭 $w — 10일, 넘침 없음', (t) async {
      t.view.physicalSize = Size(w, 3000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const MaterialApp(home: L0CourseScreen()));
      await settle(t, find.byKey(const ValueKey('l0-day1')));
      expect(t.takeException(), isNull);
      for (var d = 1; d <= 10; d++) {
        expect(find.byKey(ValueKey('l0-day$d')), findsOneWidget);
      }
    });
  }

  testWidgets('1일차: 새 문장 20개 → 마침이 기록됨', (t) async {
    t.view.physicalSize = const Size(400, 6000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: L0DayScreen(day: 1)));
    await settle(t, find.byKey(const ValueKey('l0-s001')));
    expect(find.byKey(const ValueKey('l0-s020')), findsOneWidget);
    expect(find.byKey(const ValueKey('l0-card')), findsNothing); // 1일차는 복습 없음
    await t.tap(find.byKey(const ValueKey('l0-finish')));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    expect(await t.runAsync(L0Data.done), {1});
  });

  testWidgets('2일차: 누적 복습이 먼저 → 달성률 → 새 문장', (t) async {
    t.view.physicalSize = const Size(400, 6000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: L0DayScreen(day: 2)));
    await settle(t, find.byKey(const ValueKey('l0-card')));
    expect(find.byKey(const ValueKey('l0-s021')), findsNothing);
    await t.tap(find.byKey(const ValueKey('l0-card')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('l0-known')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('l0-card')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('l0-again')));
    await t.pump();
    await t.tap(find.byKey(const ValueKey('l0-rate')));
    await settle(t, find.byKey(const ValueKey('l0-result')));
    expect(find.text('누적 복습 달성률 50%'), findsOneWidget);
    expect(find.byKey(const ValueKey('l0-s021')), findsOneWidget);
    expect((await t.runAsync(L0Data.rates))![2], 50);
  });
}
