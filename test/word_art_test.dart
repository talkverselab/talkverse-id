import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/services/art_service.dart';

void main() {
  test('낱말 그림 — 낱말이 정확히 맞을 때만, 순위가 같은 다른 낱말의 그림을 붙이지 않는다', () async {
    final art = ArtService.instance
      ..setForTest(json.encode({
        'base': 'https://x/art/',
        'items': [
          {'word': 'langkah', 'rank': 1, 'key_512': 'l.webp'},
        ],
      }));
    expect(await art.urlFor('langkah'), 'https://x/art/l.webp');
    expect(await art.urlFor('sarap'), isNull);
    expect(art.urlForSync('sarap'), isNull);
  });

  test('대사에서 찾을 때 — 도시 Malang·이름 Dewi 에 불운·여신 그림을 붙이지 않는다', () async {
    final art = ArtService.instance
      ..setForTest(json.encode({
        'base': 'https://x/art/',
        'items': [
          {'word': 'malang', 'key_512': 'm.webp'},
          {'word': 'bus', 'key_512': 'b.webp'},
        ],
      }));
    expect((await art.urlInText('Lho, saya juga naik bus pagi ke Malang besok.'))?.key, 'bus');
    expect((await art.urlInText('Aduh, malang sekali.'))?.key, 'malang');
    expect((await art.urlInText('Bus ini penuh.'))?.key, 'bus');
  });

  test('단어표 — 화면에 나오는 낱말에 사람 이름이 없다', () {
    final rows = const CsvToListConverter(eol: '\n').convert(File('assets/data/freq/lang_id_cliff2000.csv').readAsStringSync()).skip(1);
    final shown = [for (final r in rows) if (r[7] != 'hidden') r];
    expect(shown.length, greaterThan(1600));
    expect(shown.where((r) => '${r[6]}'.contains('(이름)') || r[1] == 'maria'), isEmpty);
  });
}
