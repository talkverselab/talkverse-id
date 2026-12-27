import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 인도네시아어앱과 말레이어앱은 같은 코드를 쓴다 — `lib` 에서 다른 파일은 `core/lang.dart` 하나뿐(2026-12-27, tools/sync_ms.py).
/// 두 저장소가 나란히 있을 때만 본다(CI 에서는 건너뜀).
void main() {
  Map<String, String> read(String root) => {
        for (final f in Directory('$root/lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')))
          f.path.substring('$root/lib/'.length): f.readAsStringSync(),
      };
  final there = Directory('../id/lib').existsSync() && Directory('../ms/lib').existsSync();

  test('언어 값 파일 말고는 두 앱의 lib 가 글자까지 같다', () {
    final a = read('../id'), b = read('../ms');
    expect(a.keys.toSet().difference(b.keys.toSet()), isEmpty, reason: '말레이어에 없음');
    expect(b.keys.toSet().difference(a.keys.toSet()), isEmpty, reason: '인도네시아어에 없음');
    expect([for (final k in a.keys) if (k != 'core/lang.dart' && a[k] != b[k]) k], isEmpty, reason: '인도네시아어 쪽에서 고친 뒤 tools/sync_ms.py');
  }, skip: !there);

  test('언어 값 파일의 칸은 두 앱이 같다', () {
    List<String> names(String root) => [
          for (final m in RegExp(r'^  static const (?:[A-Za-z?<>, ]+ )?(\w+) =', multiLine: true).allMatches(File('$root/lib/core/lang.dart').readAsStringSync())) m[1]!,
        ];
    expect(names('../id'), names('../ms'));
    expect(names('../id').length, greaterThan(25));
  }, skip: !there);
}
