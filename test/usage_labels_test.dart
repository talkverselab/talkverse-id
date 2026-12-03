import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/screens/sense_course_screen.dart';
import 'package:indo_universe/screens/word_freq_screen.dart';
import 'package:indo_universe/services/curriculum_service.dart';
import 'package:indo_universe/services/usage.dart';

void main() {
  test('L0 단추는 옛 두 구간을 함께 보인다', () {
    expect([for (final r in ['R1', 'R2', 'R3']) inCliffFilter('R1', r)], [true, true, false]);
    expect(inCliffFilter('R2', 'R2'), isTrue);
  });

  test('화면 이름: 절벽 구간 L0·L1·L2·L3(옛 L0A·L0B 는 L0 하나), 언어감각 S1~S10(내부 키는 그대로)', () {
    expect([for (final r in ['R1', 'R2', 'R3', 'R4', 'R5', 'C']) cliffLabel(r)], ['L0', 'L0', 'L1', 'L2', 'L3', 'C']);
    expect([senseLabel('L1'), senseLabel('L10')], ['S1', 'S10']);
  });

  test('결제 화면 한 줄·열람 기록 언어', () {
    expect(Usage.storeRefundLine, '환불 심사 때 이용 기록이 스토어에 제공될 수 있습니다.');
    expect(Usage.lang, 'id');
  });

  test('언어감각: S5 까지 열리고 S6 부터 잠김', () {
    final d = json.decode(File('assets/data/grammar/sense_course.json').readAsStringSync()) as Map<String, dynamic>;
    CurriculumService.instance.freeSenseLevels = 5;
    for (final (lv, ls) in SenseCourse.flat(d)) {
      final n = int.parse((lv['id'] as String).substring(1));
      expect(SenseCourse.locked(d, lv, ls), n > 5 && ls['open'] == null && ls['kind'] != 'ref', reason: '${ls['id']}');
    }
  });

  test('화면 목록(tool/usage_catalog.json)이 지금 원고·무료 범위와 같다', () {
    final pages = {for (final p in (json.decode(File('tool/usage_catalog.json').readAsStringSync()) as Map)['pages'] as List) p['page'] as String: p['tier']};
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/R\d/.*\.json$').hasMatch(f.path))) {
      expect(pages, contains((json.decode(f.readAsStringSync()) as Map)['id']));
    }
    expect(pages['sense/L5-talk'], 'free');
    expect(pages['sense/L6-talk'], 'pro');
  });
}
