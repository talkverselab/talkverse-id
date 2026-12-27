import '../../core/lang.dart';
import 'dart:convert';
import '../../core/embed_env.dart';

import 'package:csv/csv.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/prefs.dart';

import '../../core/constants.dart';
import 'app_database.dart';

/// assets/data → SQLite 시딩.
/// 번들 `assets/data/version.json` 의 `db`(업데이트 번호)와 저장된 번호가 다르면 어근·접사·빈도 단어를 다시 채운다
/// (사용자 지시 2026-11-04, 일본어앱과 같은 규칙 — 데이터를 바꾸면 version.json 의 번호만 올린다. 옛 `db_seeded_v2`·`db_roots_words_v3` 키는 더 쓰지 않음).
/// 옛 L1 턴(`Turns`)도 함께 다시 채우고, 턴 id 에 걸린 학습 기록(`UserProgress`)은 새 id 에 되붙인다(사용자 결정 2026-12-26).
class SeedLoader {
  static const _kDbVersion = 'db_version';

  final AppDatabase db;
  SeedLoader(this.db);

  Future<void> seedIfNeeded() async {
    final prefs = await Prefs.getInstance();
    final bundled = await bundledVersion();
    if (prefs.getInt(_kDbVersion) == bundled) return;
    await _seedRoots();
    await _seedConvWords();
    await _seedAffixes();
    await db.delete(db.words).go();
    await _seedWords();
    await _seedTurns();
    await prefs.setInt(_kDbVersion, bundled);
  }

  static Future<int> bundledVersion() async {
    try {
      final j = json.decode(await rootBundle.loadString(assetPath('assets/data/version.json'))) as Map<String, dynamic>;
      return (j['db'] as num).toInt();
    } catch (_) {
      return 0;
    }
  }

  /// 회화 낱말(문장 레마 칩이 뜻을 보이게 — uk 세션 제작 2026-11-04). phase 가 없어 「어근 core」 목록엔 안 나온다.
  Future<void> _seedConvWords() async {
    try {
      final data = json.decode(await rootBundle.loadString(assetPath('assets/data/roots/kata_conv.json'))) as Map<String, dynamic>;
      final batch = <Insertable<RootRow>>[
        for (final r in (data['roots'] as List? ?? const []))
          RootsCompanion.insert(root: (r as Map)['root'] as String, pos: Value(r['pos'] as String?), meaningKo: Value(r['ko'] as String?)),
      ];
      if (batch.isNotEmpty) await db.batch((b) => b.insertAllOnConflictUpdate(db.roots, batch));
    } catch (_) {}
  }

  Future<void> _seedRoots() async {
    final Map<String, dynamic> data;
    try {
      final raw =
          await rootBundle.loadString(assetPath('assets/data/roots/kata_dasar_core.json'));
      data = json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final items = (data['roots'] as List?) ?? [];
    final batch = <Insertable<RootRow>>[];
    for (final r in items) {
      final m = r as Map<String, dynamic>;
      batch.add(RootsCompanion.insert(
        root: m['root'] as String,
        rank: Value(m['rank'] as int?),
        freq: Value(m['freq'] as int?),
        pos: Value(m['pos'] as String?),
        phase: Value(m['phase'] as int?),
        meaningKo: Value(m['ko'] as String?),
        msForm: Value(m['ms'] as String?),
        familyJson:
            Value(m['family'] != null ? json.encode(m['family']) : null),
      ));
    }
    if (batch.isNotEmpty) {
      await db.batch((b) => b.insertAllOnConflictUpdate(db.roots, batch));
    }
  }

  Future<void> _seedAffixes() async {
    final Map<String, dynamic> data;
    try {
      final raw =
          await rootBundle.loadString(assetPath('assets/data/grammar/affixes.json'));
      data = json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final items = (data['affixes'] as List?) ?? [];
    final batch = <Insertable<AffixRow>>[];
    for (final a in items) {
      final m = a as Map<String, dynamic>;
      batch.add(AffixesCompanion.insert(
        form: m['form'] as String,
        kind: m['kind'] as String,
        position: m['position'] as String,
        meaningKo: Value(m['ko'] as String?),
        allomorphs: Value((m['allomorphs'] as List?)?.join(',')),
        examplesJson:
            Value(m['examples'] != null ? json.encode(m['examples']) : null),
      ));
    }
    if (batch.isNotEmpty) {
      await db.delete(db.affixes).go();
      await db.batch((b) => b.insertAll(db.affixes, batch));
    }
  }

  Future<void> _seedWords() async {
    final String raw;
    try {
      raw = await rootBundle.loadString(assetPath('assets/data/freq/lang_${Lang.code}_cliff2000.csv'));
    } catch (_) {
      return;
    }
    final rows = const CsvToListConverter(eol: '\n').convert(raw);
    final batch = <Insertable<WordRow>>[];
    for (var i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.length < 5 || (row.length > 7 && '${row[7]}' == 'hidden')) continue; // R5 숨김 낱말(2026-11-22)
      batch.add(WordsCompanion.insert(
        rank: Value(int.tryParse('${row[0]}') ?? 0),
        word: '${row[1]}',
        freq: Value(double.tryParse('${row[2]}')),
        cumPct: Value(double.tryParse('${row[3]}')),
        region: Value('${row[4]}'),
        root: Value(
            row.length > 5 && '${row[5]}'.isNotEmpty ? '${row[5]}' : null),
      ));
    }
    if (batch.isNotEmpty) {
      await db.batch((b) => b.insertAllOnConflictUpdate(db.words, batch));
    }
  }

  /// L1~L3 전체 턴 시딩. L1은 'episodes', L2/L3은 'dialogues' 키 사용 (zh 와 동일).
  Future<void> _seedTurns() async {
    final batch = <Insertable<TurnRow>>[];
    for (final level in Levels.all) {
      final Map<String, dynamic> data;
      try {
        final raw =
            await rootBundle.loadString(assetPath('assets/data/dialogues/id/$level.json'));
        data = json.decode(raw) as Map<String, dynamic>;
      } catch (_) {
        continue;
      }
      final units =
          (data['episodes'] as List?) ?? (data['dialogues'] as List?) ?? [];
      for (final ep in units) {
        final epMap = ep as Map<String, dynamic>;
        final epId = epMap['id'] as String?;
        final turns = (epMap['turns'] as List?) ?? [];
        for (final t in turns) {
          final m = t as Map<String, dynamic>;
          batch.add(TurnsCompanion.insert(
            level: level,
            variant: const Value('id'),
            episodeId: Value(epId),
            num: m['num'] as int,
            speaker: m['speaker'] as String,
            body: m['id'] as String,
            ms: Value(m['ms'] as String?),
            ko: Value(m['ko'] as String?),
            gloss: Value(m['gloss'] as String?),
            note: Value(m['note'] as String?),
            tagsJson: Value(m['tags'] != null ? json.encode(m['tags']) : null),
          ));
        }
      }
    }
    if (batch.isNotEmpty) {
      // turnId 가 새로 발급되므로 학습 기록은 (단계·편·턴 번호)로 기억했다가 새 turnId 에 되붙인다.
      // 한 트랜잭션이라 중간에 앱이 꺼져도 턴과 기록이 옛 상태 그대로 남는다.
      await db.transaction(() async {
        final saved = await _snapshotProgress();
        await db.delete(db.userProgress).go();
        await db.delete(db.turns).go();
        await db.batch((b) => b.insertAll(db.turns, batch));
        await _restoreProgress(saved);
      });
    }
  }

  static (String, String?, int) _turnKey(TurnRow t) => (t.level, t.episodeId, t.num);

  Future<Map<(String, String?, int), UserProgressRow>> _snapshotProgress() async {
    final byId = {for (final t in await db.select(db.turns).get()) t.id: t};
    return {
      for (final p in await db.select(db.userProgress).get())
        if (byId[p.turnId] case final t?) _turnKey(t): p,
    };
  }

  /// 없어진 턴의 기록만 버린다.
  Future<void> _restoreProgress(Map<(String, String?, int), UserProgressRow> saved) async {
    if (saved.isEmpty) return;
    final rows = [
      for (final t in await db.select(db.turns).get())
        if (saved[_turnKey(t)] case final p?) p.copyWith(turnId: t.id),
    ];
    await db.batch((b) => b.insertAll(db.userProgress, rows));
  }

  Future<int> turnCount() => db.turns.count().getSingle();
  Future<int> rootCount() => db.roots.count().getSingle();
  Future<int> wordCount() => db.words.count().getSingle();
}
