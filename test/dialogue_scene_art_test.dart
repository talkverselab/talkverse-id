import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/services/dialogue_service.dart';

/// 장면 그림은 대사 차례대로 나오고, 성별을 바꾼 판(swap)에는 상대역 성별이 다른 그림이 나오지 않는다(2026-12-26).
void main() {
  final eps = [
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/R[0-4]/.+\.json$').hasMatch(f.path)))
      json.decode(f.readAsStringSync()) as Map<String, dynamic>,
  ];

  test('턴의 그림은 그 편의 컷이고 뒤로 돌아가지 않는다', () {
    final bad = <String>[];
    var linked = 0;
    for (final d in eps) {
      var last = 0;
      for (final t in (d['turns'] as List).cast<Map<String, dynamic>>()) {
        final art = t['art'] as String?;
        if (art == null) continue;
        final m = RegExp(r'^assets/images/scenes/(.+)_([1-4])\.jpg$').firstMatch(art);
        if (m == null || m[1] != d['id'] || int.parse(m[2]!) < last) bad.add('${d['id']} ${t['num']} $art');
        if (m != null) last = int.parse(m[2]!);
      }
      if (last > 0) linked++;
    }
    expect(bad, isEmpty);
    expect(linked, greaterThan(170));
  });

  test('상대역을 바꾼 판에는 원래 상대역이 그려진 그림이 없고, 대사는 그대로 있다', () {
    for (final d in eps.where((d) => d['swap'] != null)) {
      final m = applySwap(d, (d['swap'] as Map)['for'] as String);
      for (final t in (m['turns'] as List).cast<Map<String, dynamic>>()) {
        expect(t['art'], isNull, reason: '${d['id']} ${t['num']}');
        expect(t['id'], isNotEmpty, reason: '${d['id']} ${t['num']}');
      }
    }
  });
}
