import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:indo_universe/core/l10n.dart';
import 'package:indo_universe/core/prefs.dart';
import 'package:indo_universe/core/ui_lang.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory.systemTemp.createTempSync('ui_lang_first');
  setUpAll(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path));
  tearDownAll(() => dir.deleteSync(recursive: true));

  test('첫 실행 — 고른 값이 없으면 기기 언어로 짐작하고 고르기 화면은 그대로 나온다', () async {
    SharedPreferences.setMockInitialValues({});
    await UiLang.init();
    expect(UiLang.guess(), 'en'); // 시험 기기 = en_US
    expect(UiLang.code, 'en');
    expect(UiLang.notifier.value, 'en');
    expect(UiLang.chosen, isFalse);
    for (final s in [
      '인도네시아어유니버스',
      '그림·음성 내려받기',
      '한 번만 받아 두면 그림과 음성이 바로 나옵니다.',
      '나중에 — 앱 먼저 열기(뒤에서 계속 받음)',
      '언어를 골라 주세요',
    ]) {
      expect(UiLang.tr(s), isNot(matches(RegExp('[가-힣]'))), reason: s);
    }
    expect(trf('그림·음성 {0}개 · 약 {1}MB', [120, 45]), isNot(matches(RegExp('[가-힣]'))));
  });

  test('고른 값이 있으면 기기 언어와 상관없이 그것을 쓴다', () async {
    await (await Prefs.getInstance()).setString('ui_lang', 'ko');
    await UiLang.init();
    expect(UiLang.code, 'ko');
    expect(UiLang.chosen, isTrue);
  });

  test('기기 언어 짐작 — 한국어는 한국어, 없는 말은 영어', () {
    expect(UiLang.guess(const Locale('ko', 'KR')), 'ko');
    expect(UiLang.guess(const Locale('ja', 'JP')), 'ja');
    expect(UiLang.guess(const Locale('zh', 'TW')), 'zh-Hant');
    expect(UiLang.guess(const Locale('tl', 'PH')), 'fil');
    expect(UiLang.guess(const Locale('sv', 'SE')), 'en');
  });

  test('이름이 든 문장 틀은 고른 언어로 나온다(영어 뜻풀이가 먼저 걸리지 않게)', () async {
    List<List<String>> tpl(String c) => [
          for (final e in (json.decode(File('assets/data/i18n_content/$c.json').readAsStringSync()) as Map)['t'] as List) [e[0] as String, e[1] as String],
        ];
    final wrong = <String>[];
    for (final l in UiLang.langs.skip(1)) {
      await UiLang.set(l.$1);
      for (final e in tpl(l.$1)) {
        final got = UiLang.tr(e[0].replaceAll('{0}', 'Stella'));
        if (got != e[1].replaceAll('{0}', 'Stella')) wrong.add('${l.$1}: ${e[0]} → $got');
      }
    }
    expect(wrong, isEmpty, reason: '${wrong.length}개');
  });
}
