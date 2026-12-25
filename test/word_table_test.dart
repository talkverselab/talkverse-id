import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter_test/flutter_test.dart';

/// 단어 카드에 욕설·분석 기호·뜻 없는 낱말이 나오지 않고, 한국어 풀이가 같은 다른 낱말의 번역이 섞이지 않아야 한다(2026-12-26).
void main() {
  final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false)
      .convert(File('assets/data/freq/lang_id_cliff2000.csv').readAsStringSync())
      .skip(1)
      .where((r) => r.length >= 8 && r[7] != 'hidden')
      .toList();

  test('거친 말·분석 기호는 카드에 없고, 보이는 낱말은 모두 뜻이 있다', () {
    final words = {for (final r in rows) '${r[1]}'};
    const out = {'RED', 'bangsat', 'goblok', 'berengsek', 'sarap', 'mampus', 'banci', 'bego', 'perkosa', 'bajing', 'maria', 'asa', 'meni'};
    expect(words.intersection(out), isEmpty);
    expect([for (final r in rows) if ('${r[6]}'.trim().isEmpty) r[1]], isEmpty);
  });

  test('보이는 뜻은 20개 언어에 모두 있고, 같은 풀이를 쓰는 낱말은 따로 옮겨져 있다', () {
    for (final f in Directory('assets/data/i18n_content').listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final name = f.uri.pathSegments.last;
      final s = (json.decode(f.readAsStringSync()) as Map)['s'] as Map;
      final ui = (json.decode(File('assets/data/i18n/$name').readAsStringSync()) as Map)['s'] as Map;
      expect([for (final r in rows) if (s['${r[1]}|${r[6]}'] == null && s[r[6]] == null && ui[r[6]] == null) r[1]], isEmpty, reason: name);
      for (final k in ['kapal|배', 'perut|배', 'kain|천', 'ribu|천', 'pahit|쓰다', 'kutu|이', 'gigi|이']) {
        expect(s[k], isNotNull, reason: '$name $k');
      }
      expect(s['kapal|배'], isNot(s['perut|배']), reason: name);
      expect(s['kain|천'], isNot(s['ribu|천']), reason: name);
    }
  });

  test('번역 끝에 「| 인도네시아어 원문」이 붙어 있지 않다', () {
    for (final f in Directory('assets/data/i18n_content').listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final s = (json.decode(f.readAsStringSync()) as Map)['s'] as Map;
      expect([for (final e in s.entries) if ('${e.value}'.contains('|') && !'${e.key}'.contains('|')) e.key], isEmpty, reason: f.path);
    }
  });
}
