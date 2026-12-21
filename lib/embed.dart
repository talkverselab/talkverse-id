import 'package:flutter/material.dart';
import 'services/dialogue_service.dart';
import 'screens/l0_course_screen.dart';
import 'screens/sense_course_screen.dart';

import 'core/constants.dart';
import 'core/embed_env.dart';
import 'core/platform.dart';
import 'core/theme.dart';
import 'core/ui_lang.dart';
import 'screens/ui_lang_select_screen.dart';
import 'data/account.dart';
import 'data/db/app_database.dart';
import 'data/db/seed_loader.dart';
import 'data/entitlement.dart';
import 'data/purchase.dart';
import 'data/repositories/dialogue_repository.dart';
import 'data/repositories/root_repository.dart';
import 'screens/main_screen.dart';
import 'screens/sync_screen.dart';
import 'services/achievement_service.dart';
import 'services/content_sync.dart';
import 'services/learner_prefs.dart';
import 'services/script_sync.dart';
import 'services/usage.dart';

export 'core/embed_env.dart' show embedded;

/// 통합 앱(Talkverse) 연결점 — 2026-11-09 EMBED_GUIDE(일본어앱 lib/embed.dart 와 같은 틀).
/// 단독 앱 `main()`: `await embedInit(standalone: true)` → `runApp(embedApp())`.
/// 통합 앱: `await embedInit()` → 이 언어 화면을 열 때 `embedApp(onSwitchLanguage: …)`.

late final AppDatabase appDb;
late final DialogueRepository dialogueRepo;
late final RootRepository rootRepo;
bool _inited = false;
bool _syncFirst = false;

/// 「다른 언어 배우기」 — 통합 앱이 넘긴 콜백(없으면 메뉴를 안 보인다).
VoidCallback? switchLanguage;

/// 초기화 전부(화면 방향·runApp 제외). 여러 번 불러도 한 번만 한다.
Future<void> embedInit({bool standalone = false}) async {
  if (_inited) return;
  _inited = true;
  embedded = !standalone;
  WidgetsFlutterBinding.ensureInitialized();
  appDb = AppDatabase();
  await SeedLoader(appDb).seedIfNeeded();
  dialogueRepo = DialogueRepository(appDb);
  rootRepo = RootRepository(appDb);
  await rootRepo.primeAffixUtil();
  await Entitlement.load();
  await LearnerPrefs.load();
  await AchievementService.instance.load();
  Usage.init().ignore(); // 화면 열람 기록(환불 규정의 열람률) — 실패해도 앱에는 영향 없음
  Account.load(); // 저장된 로그인 표시 + 뒤에서 토큰 갱신(기다리지 않음)
  Purchase.ownStream = standalone; // 통합 앱이면 결제 스트림은 공용 결제가 넘겨준다
  // 가격·상품 ID = Talkverse 공통(~/talkverse/PRICING.md, 사용자 확정 2026-11-09). 앱 할인가(30%) / 앱 정가. 스토어 등록은 사용자(docs/STORE_PRODUCTS.md).
  Purchase.configure(Entitlement.lang, const [
    Plan('lang_id_1m', 1, 3900, listKrw: 5500),
    Plan('lang_id_3m', 3, 9000, listKrw: 12900),
    Plan('lang_id_1y', 12, 19900, listKrw: 28500),
    Plan('lang_id_life', 0, 65000, listKrw: 92900),
    Plan('all_1y', 12, 79000, listKrw: 112900, bundle: true),
    Plan('all_life', 0, 329000, bundle: true), // 종합 평생은 할인 없음 — 정가 표시를 하지 않는다
  ]);
  // 회화 원고는 켤 때마다 무조건 서버 판을 확인해 받는다 — 그림·음성 내려받기(선택·「나중에」)와 따로(일본어앱 빌드 113·114, 사용자 지시 2026-11-18).
  // 느린 망에서는 startupWait 까지만 기다리고 앱을 연다(받기는 뒤에서 이어지고, 끝나면 회화 목록을 다시 읽는다).
  DialogueService.onScriptChanged = () {
    SenseCourse.clearCache();
    L0Data.clearCache();
  }; // 서버 원고가 바뀌면 문법(언어감각) 과정도 다시 읽는다(2026-11-23)
  try {
    await ScriptSync.instance.refresh().timeout(ScriptSync.startupWait);
  } catch (_) {}
  await UiLang.init(); // 화면 언어(설명 언어) — 번역 묶음은 서버 원고로도 받는다(12-03)
  // 그림(단어 그림·장면 컷)·회화 음성 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작(사용자 지시 2026-11-04)
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  final large = view.physicalSize.shortestSide / view.devicePixelRatio >= 600;
  // 그림 목록 확인은 10초까지만 — 느린 망·오류로 시작 화면에 멈추지 않게(외부 리뷰 12-13, kk 앱 방식)
  try {
    _syncFirst = await ContentSync.instance.init(large: large, female: LearnerPrefs.isFemale).timeout(const Duration(seconds: 10));
  } catch (_) {
    _syncFirst = false;
  }
}

/// runApp 에 넘기는 위젯(통합 앱은 이 언어 화면으로). [onSwitchLanguage] 가 있으면 프로필 → 설정 맨 위에 「다른 언어 배우기」.
Widget embedApp({VoidCallback? onSwitchLanguage}) {
  switchLanguage = onSwitchLanguage;
  return IndoUniverseApp(syncFirst: _syncFirst);
}

class IndoUniverseApp extends StatelessWidget {
  final bool syncFirst;
  const IndoUniverseApp({super.key, this.syncFirst = false});

  @override
  Widget build(BuildContext context) {
    // 화면 언어가 바뀌면 앱을 처음부터 다시 그린다 — const 화면까지 새 언어로 나오게(12-03)
    return ValueListenableBuilder<String>(
      valueListenable: UiLang.notifier,
      builder: (context, lang, _) => MaterialApp(
        key: ValueKey('app-$lang-${UiLang.chosen}'),
        title: AppInfo.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.light,
        // 아랍어·페르시아어 화면은 오른쪽에서 왼쪽으로(12-13) — 대화상자·메뉴도 이 아래라 함께 바뀐다
        builder: (c, child) => Directionality(
          textDirection: UiLang.isRtl(lang) ? TextDirection.rtl : TextDirection.ltr,
          child: Builder(builder: (c) => avoidDisplayFeatures(c, child ?? const SizedBox.shrink())), // 듀오 옆 상태 표시줄·경첩 비키기(외부 리뷰 12-13)
        ),
        home: syncFirst && !SyncScreen.passed ? const SyncScreen(next: _FirstLang()) : const _FirstLang(),
      ),
    );
  }
}

/// 처음 켰을 때 한 번 화면 언어를 고른다(이 앱은 로그인 없이 시작하므로 첫 화면에서). 그 뒤에는 프로필 → 설정에서 바꾼다.
class _FirstLang extends StatefulWidget {
  const _FirstLang();
  @override
  State<_FirstLang> createState() => _FirstLangState();
}

class _FirstLangState extends State<_FirstLang> {
  @override
  Widget build(BuildContext context) => UiLang.chosen ? const MainScreen() : UiLangSelectScreen(onDone: () => setState(() {}));
}
