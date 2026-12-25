import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/screens/sync_screen.dart';
import 'package:indo_universe/services/content_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 첫 실행 내려받기 화면 — 누르기 전에는 받지 않고, 「나중에」는 받지 않고 넘어간다(uk 12-25).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory.systemTemp.createTempSync('sync');
  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    SharedPreferences.setMockInitialValues({});
  });
  final sync = ContentSync.instance;
  setUp(() {
    SyncScreen.passed = false;
    sync.setWantedForTest({'scene/id/a/cut1_584.webp': 'x', 'audio/id/a/01_m.mp4': 'x', 'id/512/1.webp': '0'});
  });
  tearDown(() => sync.setWantedForTest({}));

  testWidgets('묻는 화면에서는 받지 않는다 → 나중에 = 받지 않고 다음 화면, 표시를 남긴다', (t) async {
    await t.pumpWidget(const MaterialApp(home: SyncScreen(next: Scaffold(key: ValueKey('next')))));
    await t.pump(const Duration(seconds: 5));
    expect(find.textContaining('그림·음성 3개 · 약 1MB', findRichText: true), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(sync.progress.value.running, isFalse);
    expect(sync.progress.value.phase, 'idle');
    await t.runAsync(() async {
      await t.tap(find.byType(OutlinedButton));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('next')), findsOneWidget);
    expect(sync.progress.value.phase, 'idle');
    expect(SyncScreen.passed, isTrue);
    final p = await SharedPreferences.getInstance();
    expect(p.getKeys().any((k) => k.endsWith('art_later_v1')), isTrue);
  });

  testWidgets('설정에서 연 화면: 나중에 = 닫힘', (t) async {
    await t.pumpWidget(MaterialApp(home: Builder(builder: (c) => TextButton(onPressed: () => Navigator.of(c).push(MaterialPageRoute<void>(builder: (_) => const SyncScreen())), child: const SizedBox(width: 50, height: 50)))));
    await t.tap(find.byType(TextButton));
    await t.pumpAndSettle();
    expect(find.byType(SyncScreen), findsOneWidget);
    await t.tap(find.byType(OutlinedButton));
    await t.pumpAndSettle();
    expect(find.byType(SyncScreen), findsNothing);
  });

  test('「나중에」는 받기를 정말 멈춘다 — 줄 서 있던 파일을 더 받지 않는다', () async {
    final http = _Blocked();
    await HttpOverrides.runWithHttpOverrides(() async {
      await sync.init(); // 폴더만 준비(목록은 못 받음)
      sync.setWantedForTest({for (var i = 0; i < 500; i++) 'id/512/$i.webp': '0'});
      http.count = 0;
      final run = sync.download();
      while (http.count == 0) {
        await Future<void>.delayed(Duration.zero);
      }
      await sync.later();
      await run;
      expect(http.count, inInclusiveRange(1, 100));
      final stopped = http.count;
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect(http.count, stopped);
      expect(sync.estimate.$1, 500);
    }, http);
  });

  test('받기·멈춤을 빨리 번갈아도 마지막에 누른 대로 된다', () async {
    final http = _Blocked();
    await HttpOverrides.runWithHttpOverrides(() async {
      sync.setWantedForTest({for (var i = 0; i < 500; i++) 'id/512/$i.webp': '0'});
      // 받기 → 멈춤 → 받기 → 멈춤: 두 번째 받기는 시작하지 않는다
      final a = sync.download();
      sync.cancel();
      final b = sync.download();
      sync.cancel();
      await Future.wait([a, b]);
      expect(http.count, lessThan(100));
      // 받기 → 멈춤 → 받기: 두 번째가 끝까지 돌고, 앞 받기가 끝났다고 먼저 끝나지 않는다
      http.count = 0;
      final c = sync.download();
      sync.cancel();
      final d = sync.download();
      await c;
      expect(http.count, lessThan(100));
      await d;
      expect(http.count, greaterThanOrEqualTo(500));
    }, http);
  });

  test('그림 버전은 성별과 상관없다 — 성별을 바꿔도 다시 묻지 않는다', () {
    String body(String v) => json.encode({
          'items': [
            for (final g in ['m', 'f']) {'episode': 'e', 'turn': 1, 'voice': g, 'key': 'audio/id/e/01_$g.mp4?v=$v'},
          ],
        });
    final m = sync.versionForTest(body('1'), female: false), f = sync.versionForTest(body('1'), female: true);
    expect(m, f);
    expect(m.$2, 1);
    expect(sync.versionForTest(body('2'), female: false).$1, isNot(m.$1));
    sync.audioIndex = {};
  });

  test('내려받기 화면 문구가 20개 언어에 모두 있다', () {
    final src = File('lib/screens/sync_screen.dart').readAsStringSync();
    final keys = RegExp(r"trf?\('([^']+)'").allMatches(src).map((m) => m[1]!).toSet()..remove('인도네시아어유니버스');
    expect(keys.length, greaterThanOrEqualTo(12));
    final files = Directory('assets/data/i18n').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList();
    expect(files.length, 20);
    for (final f in files) {
      final s = (json.decode(f.readAsStringSync()) as Map)['s'] as Map;
      for (final k in keys) {
        expect(s[k], isNotNull, reason: '${f.path} $k');
      }
    }
  });
}

/// 네트워크를 막고 몇 번 받으려 했는지만 센다.
class _Blocked extends HttpOverrides {
  int count = 0;
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    count++;
    throw const SocketException('막음');
  }
}
