// 회화 조연 이름표(사용자 12-25): 역할 낱말로만 적힌 조연이 없고, 화면 언어마다 한글이 남지 않는다.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/ui_lang.dart';
import 'package:indo_universe/services/learner_prefs.dart';

void main() {
  final names = <String>{
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/R\d/.*\.json$').hasMatch(f.path)))
      ...((json.decode(f.readAsStringSync()) as Map)['speakers'] as Map).values.cast<String>().where((n) => !n.contains('{')),
  };
  tearDown(() => UiLang.setForTest('ko', const {}));

  test('역할 낱말이 이름표로 남지 않는다', () {
    const roles = {'Kasir', 'Pelayan', 'Petugas', 'Sopir', 'Pedagang', 'Rekan kerja', 'Turis', 'Bapak', 'Apoteker', 'Pemilik toko'};
    expect(names, isNotEmpty);
    expect(names.intersection(roles), isEmpty);
  });

  test('이름표는 한국어 화면에서 한글, 다른 언어에서 한글 없음', () {
    final han = RegExp('[가-힣]');
    UiLang.setForTest('ko', const {});
    for (final n in names) {
      expect(han.hasMatch(LearnerPrefs.koName(n)), isTrue, reason: n);
    }
    for (final f in Directory('assets/data/i18n').listSync().whereType<File>()) {
      final code = f.uri.pathSegments.last.split('.').first;
      UiLang.setForTest(code, ((json.decode(f.readAsStringSync()) as Map)['s'] as Map).cast<String, String>());
      final local = {'ja', 'th', 'hi', 'kk', 'mn'}.contains(code);
      for (final n in names) {
        final l = LearnerPrefs.koName(n);
        expect(han.hasMatch(l), isFalse, reason: '$code $n');
        expect(RegExp('[A-Za-z]').hasMatch(l), !local, reason: '$code $n → $l');
      }
    }
  });
}
