import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/ui_lang.dart';
import 'package:indo_universe/screens/dialogue_screen.dart';
import 'package:indo_universe/services/dialogue_service.dart';
import 'package:indo_universe/services/script_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 서버 원고가 목록을 연 뒤에 와도 열린 목록에 바로 보인다(12-25).
void main() {
  testWidgets('늦게 온 원고가 열려 있는 목록에 보인다', (t) async {
    SharedPreferences.setMockInitialValues({});
    UiLang.setForTest('ko', const {});
    const rel = 'dialogues/R0/friends/r0_friends_a1.json';
    final j = json.decode(File('assets/data/$rel').readAsStringSync()) as Map<String, dynamic>;
    final text = json.encode({...j, 'title': '늦게 온 제목'});
    final gate = Completer<void>();
    ScriptSync.instance = ScriptSync.forTest(
      dir: Directory.systemTemp.createTempSync('late'),
      baseline: const {'rev': 1, 'files': {rel: 'old'}},
      fetch: (u) async {
        await gate.future;
        return u.endsWith('/index.json') ? json.encode({'rev': 2, 'files': {rel: sha1.convert(utf8.encode(text)).toString().substring(0, 12)}}) : text;
      },
    );
    await t.runAsync(() => DialogueService.instance.ensureLoaded());
    await t.pumpWidget(const MaterialApp(home: DialogueListScreen(region: 'R0', island: 'friends')));
    expect(find.text(j['title'] as String), findsOneWidget);
    expect(find.text('늦게 온 제목'), findsNothing);
    final before = DialogueService.instance.revision.value;
    await t.runAsync(() async {
      gate.complete();
      for (var i = 0; i < 200 && DialogueService.instance.revision.value == before; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await t.pump();
    expect(find.text('늦게 온 제목'), findsOneWidget);
  });
}
