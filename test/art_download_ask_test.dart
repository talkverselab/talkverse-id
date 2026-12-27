import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/lang.dart';
import 'package:indo_universe/core/ui_lang.dart';
import 'package:indo_universe/screens/sync_screen.dart';
import 'package:indo_universe/services/content_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 모든 주소를 이 컴퓨터의 시험 서버로 돌린다.
class _Local extends HttpOverrides {
  final int port;
  _Local(this.port);
  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(super.createHttpClient(context), port);
}

class _Client implements HttpClient {
  final HttpClient real;
  final int port;
  _Client(this.real, this.port);
  @override
  Future<HttpClientRequest> getUrl(Uri url) => real.getUrl(Uri.parse('http://127.0.0.1:$port${url.path}'));
  @override
  void close({bool force = false}) => real.close(force: force);
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// 그림은 묻기 전에 받지 않고, 「나중에」는 정말 멈추며 다시 묻지 않고, 설정에서 이어 받는다(12-25).
void main() {
  testWidgets('묻기 전 0개 → 나중에 0개·다시 안 물음 → 설정에서 받기', (t) async {
    final dir = Directory.systemTemp.createTempSync('art_ask');
    addTearDown(() => dir.deleteSync(recursive: true));
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    SharedPreferences.setMockInitialValues({});
    UiLang.setForTest('ko', const {});
    var files = 0;
    late HttpServer server;
    await t.runAsync(() async {
      server = await HttpServer.bind('127.0.0.1', 0);
      server.listen((r) async {
        final p = r.uri.path;
        if (p.endsWith('/manifest')) {
          final words = p == '/art/${Lang.code}/manifest';
          r.response.write(json.encode({
            'items': [
              if (words) for (var i = 0; i < 30; i++) {'key_512': '${Lang.code}/512/$i.webp?v=a'},
              if (p.contains('/audio/'))
                for (var i = 1; i <= 5; i++)
                  for (final v in ['m', 'f']) {'episode': 'ep', 'turn': i, 'voice': v, 'key': 'audio/${Lang.code}/ep/${i}_$v.mp4?v=a', 'ms': 1},
            ],
          }));
        } else if (p.contains('/script/')) {
          r.response.statusCode = 404; // 원고 서버는 이 시험과 상관없다
        } else {
          files++;
          await Future<void>.delayed(const Duration(milliseconds: 20));
          r.response.write('x');
        }
        r.response.close();
      });
    });
    HttpOverrides.global = _Local(server.port);
    addTearDown(() {
      HttpOverrides.global = null;
      server.close(force: true);
    });
    final sync = ContentSync.instance;
    Future<void> pause() async {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
      await t.pump();
    }

    expect(await t.runAsync(sync.init), isTrue);
    expect(sync.estimate.$1, 35); // 그림 30 + 내 성별 음성 5
    await t.pumpWidget(const MaterialApp(home: SyncScreen(next: Scaffold(key: ValueKey('home')))));
    await pause();
    expect(find.text('지금 받기'), findsOneWidget);
    expect(find.textContaining('와이파이'), findsOneWidget);
    expect(files, 0);

    await t.tap(find.text('나중에'));
    await t.pumpAndSettle();
    await pause();
    expect(find.byKey(const ValueKey('home')), findsOneWidget);
    expect(files, 0);
    expect(await t.runAsync(sync.init), isFalse); // 다음에 켤 때 다시 묻지 않는다

    // 받기·멈춤을 빨리 번갈아 눌러도 마지막이 멈춤이면 멈춰 있다
    await t.runAsync(() async {
      sync.download().ignore();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      sync.later().ignore();
      sync.download().ignore();
      sync.later().ignore();
      await Future<void>.delayed(const Duration(milliseconds: 1000));
    });
    expect(sync.progress.value.running, isFalse);
    expect(files, lessThan(15));
    final left = sync.estimate.$1;
    expect(left, greaterThan(20));

    // 설정에서 연 같은 화면 — 남은 것만 이어 받는다
    await t.pumpWidget(const MaterialApp(key: ValueKey('settings'), home: SyncScreen()));
    expect(find.textContaining('$left개'), findsOneWidget);
    await t.runAsync(() async {
      await t.tap(find.text('지금 받기'));
      await Future<void>.delayed(const Duration(milliseconds: 1500));
    });
    await t.pump();
    expect(files, 35);
    expect(sync.estimate.$1, 0);

    // 성별을 바꾸면 받을 음성이 5개 생기지만 켤 때 다시 묻지 않는다
    expect(await t.runAsync(() => sync.init(female: true)), isFalse);
    expect(sync.estimate.$1, 5);
  });

  testWidgets('좁은 화면·긴 언어(독일어)에서도 넘치지 않는다', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final j = json.decode(File('assets/data/i18n/de.json').readAsStringSync()) as Map<String, dynamic>;
    UiLang.setForTest('de', (j['s'] as Map).cast<String, String>());
    addTearDown(() => UiLang.setForTest('ko', const {}));
    await t.pumpWidget(const MaterialApp(home: SyncScreen(next: SizedBox())));
    expect(find.text('Später'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
