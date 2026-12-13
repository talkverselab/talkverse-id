import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/l10n.dart';
import 'package:indo_universe/core/ui_lang.dart';

void main() {
  tearDown(() => UiLang.setForTest('ko', const {}));
  test('한국어일 때는 그대로', () {
    expect(UiLang.tr('저장'), '저장');
    expect(trf('{0}편 남음', [3]), '3편 남음');
  });
  test('한글이 없으면 그대로', () {
    UiLang.setForTest('en', const {'저장': 'Save'});
    expect('Selamat pagi'.tr, 'Selamat pagi');
    expect(tr('저장'), 'Save');
  });
  test('틀은 옮긴 뒤 자리를 채운다', () {
    UiLang.setForTest('en', const {'{0}편 남음': '{0} episodes left'});
    expect(trf('{0}편 남음', [3]), '3 episodes left');
  });
  test('화살표는 RTL 화면에서 ←', () {
    UiLang.setForTest('ar', const {});
    expect(arrowFwd, '←');
    UiLang.setForTest('en', const {});
    expect(arrowFwd, '→');
  });
  test('가르치는 말(인도네시아어)은 목록에 없고 베트남어가 있다', () {
    final codes = [for (final l in UiLang.langs) l.$1];
    expect(codes.contains('id'), isFalse);
    expect(codes.contains('vi'), isTrue);
    expect(codes.length, 29);
    expect(codes.sublist(21), ['zh-Hans', 'ru', 'tr', 'pl', 'hu', 'el', 'ar', 'fa']);
    expect(codes.first, 'ko');
    expect([for (final c in codes) if (UiLang.isRtl(c)) c], ['ar', 'fa']);
  });
}
