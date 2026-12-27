import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/ui_lang.dart';
import 'package:indo_universe/core/lang.dart';
import 'package:indo_universe/embed.dart';
import 'package:indo_universe/screens/sync_screen.dart';
import 'package:indo_universe/screens/ui_lang_select_screen.dart';
import 'package:indo_universe/services/script_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 켤 때 서버 확인·낱말 저장을 기다리지 않고 시작 화면부터 그린다(12-25, 전 언어앱 공통).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory.systemTemp.createTempSync('startup');
  setUpAll(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path));

  testWidgets('시작 일이 끝나기 전에는 시작 화면, 끝나면 다음 화면', (t) async {
    UiLang.chosen = false;
    final st = ValueNotifier<bool?>(null);
    await t.pumpWidget(IndoUniverseApp(startup: st));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(UiLangSelectScreen), findsNothing);
    st.value = false;
    await t.pump();
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(UiLangSelectScreen), findsOneWidget);
  });

  testWidgets('통합 앱(embedded): 서버가 끝내 답하지 않아도 embedInit 은 바로 끝나고, 시작 화면을 거쳐 앱이 열린다', (t) async {
    SharedPreferences.setMockInitialValues({});
    final never = Completer<String?>();
    ScriptSync.instance = ScriptSync.forTest(dir: Directory('${dir.path}/script'), fetch: (_) => never.future, baseline: const {'rev': 1, 'files': {}});
    await t.runAsync(() async {
      final w = Stopwatch()..start();
      await embedInit();
      expect(w.elapsed, lessThan(const Duration(seconds: 2)));
    });
    expect(embedded, isTrue);
    await t.pumpWidget(embedApp(onSwitchLanguage: () {}));
    expect(find.text(Lang.native), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await t.runAsync(() => Future<void>.delayed(ScriptSync.startupWait + const Duration(seconds: 4)));
    await t.pump();
    await t.pump();
    expect(find.text(Lang.native), findsNothing);
    expect(find.byType(UiLangSelectScreen).evaluate().isNotEmpty || find.byType(SyncScreen).evaluate().isNotEmpty, isTrue);
    embedded = false;
  });

  test('기다리는 한도', () {
    expect(ScriptSync.startupWait, const Duration(seconds: 3));
    expect(artWait, lessThanOrEqualTo(const Duration(seconds: 5)));
  });
}
