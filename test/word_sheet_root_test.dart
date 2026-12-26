import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/services/affix_util.dart';

/// 회화에서 낱말을 누르면 나오는 창의 어근 = 칩의 어근(12-26: berapa(얼마)가 apa(무엇)로, 한 글자 「B」는 오류).
void main() {
  setUpAll(() {
    final roots = (json.decode(File('assets/data/roots/kata_dasar_core.json').readAsStringSync()) as Map)['roots'] as List;
    AffixUtil.setKnownRoots(roots.map((r) => r['root'] as String));
  });

  test('회화 문장 전부 — 나누다 멈추지 않고, 칩의 어근을 그대로 쓰며, 칩의 낱말이 문장에 있다', () {
    final bad = <String>[];
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final d = json.decode(f.readAsStringSync()) as Map;
      if (d['turns'] is! List) continue;
      for (final t in [...d['turns'] as List, ...(((d['swap'] as Map?)?['turns'] as Map?)?.values ?? const [])]) {
        if (t['id'] == null) continue; // 그림만 비운 줄(swap 의 art: null)
        AffixUtil.parseSentence(t['id'] as String);
        for (final l in (t['lemmas'] as List? ?? const [])) {
          if (!(t['id'] as String).contains(l[0] as String)) bad.add('문장에 없음 ${l[0]}: ${t['id']}');
          final p = AffixUtil.parse(l[0] as String, root: l[1] as String);
          if (p.root != l[1]) bad.add('${l[0]} → ${p.root}, 칩 ${l[1]}');
        }
      }
    }
    expect(bad, isEmpty);
  });

  test('기능어·한 글자는 쪼개지 않는다', () {
    for (final w in ['berapa', 'selalu', 'terlalu', 'tetapi', 'mengapa', 'B']) {
      expect(AffixUtil.parse(w).hasAffix, isFalse, reason: w);
    }
    expect(AffixUtil.parse('membaca').root, 'baca');
  });
}
