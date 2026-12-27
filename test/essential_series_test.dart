// 토크버스 필수 회화(uk 12-14): 서버 원고에서 series 를 빼면 그 편이 맨 위 줄에서 내려가 주제 줄로 간다.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/services/dialogue_service.dart';
import 'package:indo_universe/services/script_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

String sha(String s) => sha1.convert(utf8.encode(s)).toString().substring(0, 12);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('series 가 빠진 서버 판이면 필수 줄에서 빠진다', () async {
    SharedPreferences.setMockInitialValues({});
    final base = json.decode(File('assets/data/script_rev.json').readAsStringSync()) as Map<String, dynamic>;
    final rel = (base['files'] as Map).keys.cast<String>().firstWhere((k) => k.endsWith('/tv_01.json'));
    final ep = json.decode(File('assets/data/$rel').readAsStringSync()) as Map<String, dynamic>..remove('series');
    final body = json.encode(ep);
    final files = Map<String, dynamic>.from(base['files'] as Map)..[rel] = sha(body);
    final dir = Directory.systemTemp.createTempSync('essential');
    addTearDown(() => dir.deleteSync(recursive: true));
    ScriptSync.instance = ScriptSync.forTest(
      dir: dir,
      baseline: base,
      fetch: (url) async => url.endsWith('/index.json') ? json.encode({'rev': (base['rev'] as int) + 1, 'files': files}) : (url.contains(rel) ? body : null),
    );
    expect(await ScriptSync.instance.refresh(), isTrue);
    final svc = DialogueService.instance;
    await svc.ensureLoaded();
    expect(svc.essentials.map((d) => d.id), [for (var i = 2; i <= 10; i++) 'tv_${'$i'.padLeft(2, '0')}']);
    expect(svc.byId('tv_01')!.essential, isFalse);
    expect(svc.list(region: 'R1', island: ep['island'] as String).any((d) => d.id == 'tv_01'), isTrue);
  });
}
