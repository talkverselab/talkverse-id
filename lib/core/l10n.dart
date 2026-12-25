import 'ui_lang.dart';

/// 화면 문구 — 원문은 한국어, 고른 화면 언어의 번역 묶음(`i18n/<코드>.json`)에 있으면 그 말로(12-03, lib/core/ui_lang.dart).
String tr(String ko) => UiLang.tr(ko);

/// `{0}`·`{1}` … 자리를 채운다 — 틀을 먼저 옮기고 채운다(번역 틀에도 같은 자리표가 있다).
String trf(String ko, List<Object?> args) {
  var s = UiLang.tr(ko);
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  // 영어 화면: 「1 episodes」 → 「1 episode」(번역 원고는 복수 한 가지라 1 일 때만, uk 12-10 영어 화면 확인·it 본보기)
  if (UiLang.code == 'en') s = s.replaceAllMapped(_enOne, (m) => '1 ${m[1]}');
  return s;
}

final _enOne = RegExp(r'(?<![\d.,/])\b1 (episode|session|day|item|sentence|word|question|line|card|lesson|pattern|example|level|root|affix|letter|file)s\b');
