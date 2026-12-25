import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:indo_universe/core/prefs.dart';
import 'package:indo_universe/data/db/app_database.dart';
import 'package:indo_universe/data/db/seed_loader.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 자료 번호(version.json 의 db)가 바뀌어 다시 채워도 학습 기록이 그대로 남아야 한다(사용자 결정 2026-12-26).
/// id 는 옛 회화 턴을 비어 있을 때만 넣으므로 턴 id 가 바뀌지 않는다 — 턴을 다시 넣게 고치면 기록을 옮겨 붙여야 이 시험이 통과한다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('다시 채워도 문장·어근 학습 기록이 그대로 남는다', () async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final seed = SeedLoader(db);
    await seed.seedIfNeeded();

    final turns = await db.select(db.turns).get();
    expect(turns, isNotEmpty);
    final t = turns[3];
    final root = (await db.select(db.roots).get()).first.root;
    final words = await seed.wordCount();
    final when = DateTime(2026, 11, 1);
    await db.into(db.userProgress).insert(UserProgressCompanion.insert(
          turnId: Value(t.id),
          learned: const Value(true),
          favorite: const Value(true),
          lastReviewed: Value(when),
          reviewCount: const Value(5),
        ));
    await db.into(db.rootProgress).insert(RootProgressCompanion.insert(root: root, known: const Value(true), exposureCount: const Value(2)));

    // 번호가 달라진 상황 — 낱말표를 비워 두어 정말 다시 채웠는지도 본다
    await (await Prefs.getInstance()).setInt('db_version', -1);
    await db.delete(db.words).go();
    await seed.seedIfNeeded();
    expect(await seed.wordCount(), words);

    final after = await db.select(db.turns).get();
    expect(after.length, turns.length);
    final same = after.singleWhere((r) => r.level == t.level && r.episodeId == t.episodeId && r.num == t.num);
    final p = (await db.select(db.userProgress).get()).single;
    expect(p.turnId, same.id);
    expect(p.learned, isTrue);
    expect(p.favorite, isTrue);
    expect(p.reviewCount, 5);
    expect(p.lastReviewed, when);
    final r = (await db.select(db.rootProgress).get()).single;
    expect((r.root, r.known, r.exposureCount), (root, true, 2));
  });
}
