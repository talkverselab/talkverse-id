import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/lang.dart';

/// 다른 언어 앱에서 빌려 쓰는 낱말 그림 — 철자가 같아도 뜻이 다른 낱말에는 붙이지 않는다(2026-12-27).
void main() {
  test('빌려 쓸 낱말 표', () {
    final m = (json.decode(File('assets/data/freq/art_borrow.json').readAsStringSync()) as Map).cast<String, String>();
    expect(m.length, greaterThan(900));
    const wrong = ['kereta', 'pusing', 'senang', 'sulit', 'bilang', 'pekan', 'gang', 'ban', 'pelan', 'lewat', 'tewas', 'korban', 'isu', 'nak', 'tu', 'awal', 'kakak', 'kak', 'presiden', 'gua', 'negeri'];
    expect(wrong.where(m.containsKey), isEmpty);
    expect(m.entries.every((e) => e.key == e.key.toLowerCase() && e.value.isNotEmpty), isTrue);
  }, skip: Lang.borrowArt == null);
}
