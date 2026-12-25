import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 회화를 고쳐 쓴 뒤 옛 표현이 남지 않게(12-26): 완주 화면의 핵심 표현과 표현 메모가 그 편의 문장에 있어야 한다.
void main() {
  String norm(String s) => ' ${s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]+'), ' ').split(' ').where((w) => w.isNotEmpty).join(' ')} ';
  test('핵심 표현·표현 메모는 지금 문장에 있다', () {
    final bad = <String>[];
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final d = json.decode(f.readAsStringSync()) as Map;
      if (d['turns'] is! List) continue;
      final lines = [for (final t in d['turns'] as List) norm(t['id'] as String)];
      for (final e in [...(d['expressions'] as List? ?? const []), for (final n in (d['expression_notes'] as List? ?? const [])) n['id']]) {
        // 「/」「…」로 나뉜 조각은 따로 본다. 낱말이 이 차례로 한 줄에 있으면 된다(사이에 다른 말이 끼어도 됨).
        for (final part in '$e'.replaceAll(RegExp(r'\([^)]*\)'), '').split(RegExp(r'[/…~+]|\.\.\.'))) {
          final w = norm(part).trim();
          if (w.isEmpty) continue;
          final re = RegExp(' ${w.split(' ').join(' (?:.* )?')} ');
          if (!lines.any(re.hasMatch)) bad.add('${d['id']}: $e');
        }
      }
    }
    expect(bad, isEmpty);
  });
}
