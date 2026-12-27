import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/embed_env.dart';
import 'package:indo_universe/core/prefs.dart';
import 'package:indo_universe/screens/l0_course_screen.dart';
import 'package:indo_universe/widgets/l0_map.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> settle(WidgetTester t, Finder until) async {
  for (var i = 0; i < 100 && until.evaluate().isEmpty; i++) {
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await t.pump();
  }
  await t.pump(const Duration(milliseconds: 300));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await (await Prefs.getInstance()).clear(); // Prefs 는 인스턴스를 붙잡고 있어 앞 테스트 기록을 비운다
    L0Data.clearCache(); // 앞 테스트의 가짜 시계에서 만든 Future 를 다시 쓰지 않게
  });

  test('원고: 200문장, sid·문장 겹침 없음, 독음·뜻 다 있음', () {
    final all = L0Data.parse(File('assets/data/sentences/id_l0_sentences.json').readAsStringSync());
    expect(all.length, 200);
    expect({for (final s in all) s.sid}.length, 200);
    expect({for (final s in all) s.id}.length, 200);
    expect(all.where((s) => s.rd.isEmpty || s.ko.isEmpty), isEmpty);
  });

  test('상황 묶음: 모든 sid 가 꼭 한 번, 장소는 지도에 있는 것, 열람 기록 화면은 묶음 수만큼 무료', () {
    final all = L0Data.parse(File('assets/data/sentences/id_l0_sentences.json').readAsStringSync());
    final table = L0Data.parseBundles(File('assets/data/sentences/id_l0_bundles.json').readAsStringSync());
    final places = {for (final p in L0Place.parse(File('assets/data/map_places.json').readAsStringSync())) p.id};
    final ids = [for (final b in table) ...b.ids];
    expect(ids.length, 200);
    expect(ids.toSet(), {for (final s in all) s.sid});
    expect({for (final b in table) b.id}.length, table.length);
    for (final b in table) {
      expect(places, contains(b.place), reason: b.id);
      expect(b.title, isNotEmpty);
      expect(b.ids.length, inInclusiveRange(6, 14), reason: b.id);
    }
    // 장소 id·자리는 한국어앱과 같아야 한다(그림 지도의 건물 자리, uk L0_MAP_GUIDE)
    expect(places, {'home', 'store', 'cafe', 'office', 'school', 'subway', 'restaurant', 'hospital', 'park', 'bus'});
    final arranged = L0Data.arrange(all, table);
    expect(arranged.length, 200);
    expect(L0Data.dayCount(arranged), table.length);
    expect(L0Data.day(arranged, 1).map((x) => x.sid), table.first.ids);
    expect(L0Data.before(arranged, 3).length, table[0].ids.length + table[1].ids.length);
    final cat = {for (final p in (json.decode(File('tool/usage_catalog.json').readAsStringSync()) as Map)['pages'] as List) p['page']: p['tier']};
    for (var d = 1; d <= table.length; d++) {
      expect(cat['l0/day$d'], 'free');
    }
    expect(cat['l0/day${table.length + 1}'], isNull);
  });

  test('옛 일차 기록 → 묶음 기록(한 번만)', () async {
    await (await Prefs.getInstance()).setStringList('l0_days_done', ['1']); // 옛 1일차 = 파일의 s001~s020
    final all = L0Data.parse(File('assets/data/sentences/id_l0_sentences.json').readAsStringSync());
    const table = [
      L0Bundle('a', 'A', 'park', ['s001', 's002']),
      L0Bundle('b', 'B', 'cafe', ['s003', 's021']),
    ];
    await L0Data.migrate(all, table);
    expect(await L0Data.done(), {'a'});
    await L0Data.markDone('b');
    await L0Data.migrate(all, table); // 두 번째는 아무것도 바꾸지 않음
    expect(await L0Data.done(), {'a', 'b'});
  });

  test('달성률 문구는 칭찬만', () {
    for (final p in [0, 30, 60, 100]) {
      expect(L0Data.praise(p), isNot(contains('부족')));
    }
  });

  for (final w in const [320.0, 900.0]) {
    testWidgets('목록 폭 $w — 지도와 묶음 전부, 넘침 없음', (t) async {
      t.view.physicalSize = Size(w, 6000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const MaterialApp(home: L0CourseScreen()));
      await settle(t, find.byKey(const ValueKey('l0-day1')));
      expect(t.takeException(), isNull);
      expect(find.byKey(const ValueKey('l0-map')), findsOneWidget);
      for (var d = 1; d <= L0Data.bundles.length; d++) {
        expect(find.byKey(ValueKey('l0-day$d')), findsOneWidget);
      }
      expect(find.text('첫 인사'), findsWidgets);
    });
  }

  for (final w in const [320.0, 400.0, 720.0, 1000.0]) {
    testWidgets('지도 폭 $w — 핀 44pt 이상, 핀·이름표가 서로 겹치지 않음', (t) async {
      t.view.physicalSize = Size(w, 2000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final places = L0Place.parse(File('assets/data/map_places.json').readAsStringSync());
      await t.pumpWidget(MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: L0PlaceMap(places: places, done: const {'park': 1}, total: {for (final p in places) p.id: 2}, onTap: (_) {}),
          ),
        ),
      ));
      await t.pump();
      expect(t.takeException(), isNull);
      final rects = <String, Rect>{};
      for (final p in places) {
        final dot = t.getRect(find.byKey(ValueKey('l0-pin-dot-${p.id}')));
        expect(dot.width, greaterThanOrEqualTo(44 - 1e-6), reason: p.id);
        rects['dot ${p.id}'] = dot;
        rects['label ${p.id}'] = t.getRect(find.byKey(ValueKey('l0-pin-label-${p.id}')));
        expect(t.getSize(find.byKey(ValueKey('l0-pin-${p.id}'))).width, greaterThanOrEqualTo(44 - 1e-6), reason: p.id);
      }
      // 좁은 화면에서는 그림 지도가 옆으로 밀린다(최소 폭) — 그림 전체(Stack) 안에 들어오는지 본다
      final map = t.getRect(find.descendant(of: find.byType(L0PlaceMap), matching: find.byType(Stack)).first);
      final keys = rects.keys.toList();
      for (var i = 0; i < keys.length; i++) {
        expect(map.inflate(0.5).contains(rects[keys[i]]!.topLeft) && map.inflate(0.5).contains(rects[keys[i]]!.bottomRight), isTrue, reason: '${keys[i]} 지도 밖');
        for (var j = i + 1; j < keys.length; j++) {
          final o = rects[keys[i]]!.deflate(0.5).intersect(rects[keys[j]]!.deflate(0.5));
          expect(o.width > 0 && o.height > 0, isFalse, reason: '${keys[i]} ↔ ${keys[j]} 겹침');
        }
      }
    });
  }

  testWidgets('핀을 누르면 그 장소의 묶음이 펼쳐짐', (t) async {
    t.view.physicalSize = const Size(400, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: L0CourseScreen()));
    await settle(t, find.byKey(const ValueKey('l0-pin-park')));
    await t.tap(find.byKey(const ValueKey('l0-pin-park')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('l0-place-sheet')), findsOneWidget);
    expect(find.byKey(const ValueKey('l0-sheet-day1')), findsOneWidget); // 첫 인사 = 공원
    expect(find.byKey(ValueKey('l0-sheet-day${L0Data.bundles.length}')), findsOneWidget); // 마지막 묶음도 공원
    expect(find.byKey(const ValueKey('l0-sheet-day2')), findsNothing);
  });

  testWidgets('첫 묶음: 새 문장 → 마침이 묶음 id 로 기록됨', (t) async {
    t.view.physicalSize = const Size(400, 6000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: L0DayScreen(day: 1)));
    await settle(t, find.byKey(const ValueKey('l0-s001')));
    for (final sid in L0Data.bundles.first.ids) {
      expect(find.byKey(ValueKey('l0-$sid')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('l0-card')), findsNothing); // 첫 묶음은 복습 없음
    await t.tap(find.byKey(const ValueKey('l0-finish')));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    expect(await t.runAsync(L0Data.done), {L0Data.bundles.first.id});
  });

  testWidgets('둘째 묶음: 누적 복습이 먼저 → 달성률 → 새 문장', (t) async {
    t.view.physicalSize = const Size(400, 6000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const MaterialApp(home: L0DayScreen(day: 2)));
    await settle(t, find.byKey(const ValueKey('l0-card')));
    final second = L0Data.bundles[1];
    expect(find.byKey(ValueKey('l0-${second.ids.first}')), findsNothing);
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
    expect(find.byKey(ValueKey('l0-${second.ids.first}')), findsOneWidget);
    expect((await t.runAsync(L0Data.rates))![second.id], 50);
  });

  testWidgets('통합 앱에서는 지도 그림을 패키지 자리에서 읽는다', (t) async {
    embedded = true;
    addTearDown(() => embedded = false);
    await t.pumpWidget(MaterialApp(home: Scaffold(body: L0PlaceMap(places: const [], done: const {}, total: const {}, onTap: (_) {}))));
    final img = t.widget<Image>(find.byType(Image)).image as AssetImage;
    expect(img.assetName, 'packages/indo_universe/assets/images/map/l0_town.jpg');
  });
}
