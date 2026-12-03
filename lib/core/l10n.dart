import 'ui_lang.dart';

/// 화면 문구 — 원문은 한국어, 고른 화면 언어의 번역 묶음(`i18n/<코드>.json`)에 있으면 그 말로(12-03, lib/core/ui_lang.dart).
String tr(String ko) => UiLang.tr(ko);

/// `{0}`·`{1}` … 자리를 채운다 — 틀을 먼저 옮기고 채운다(번역 틀에도 같은 자리표가 있다).
String trf(String ko, List<Object?> args) {
  var s = UiLang.tr(ko);
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  return s;
}
