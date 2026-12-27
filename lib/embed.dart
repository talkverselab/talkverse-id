import 'dart:async';
import 'core/lang.dart';
import 'package:flutter/foundation.dart';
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
import 'services/audio_service.dart';
import 'services/dialogue_audio.dart';
import 'services/tts_service.dart';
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

/// 켤 때 할 일의 결과 — null 이면 아직 하는 중(시작 화면), 끝나면 내려받기 화면을 띄울지.
ValueNotifier<bool?> _startup = ValueNotifier(null);
Completer<void> _startupDone = Completer();

/// 켤 때 할 일이 끝나면 끝난다(기기 시험이 화면을 바로 띄울 때 기다리는 자리).
Future<void> get startupDone => _startupDone.future;

/// 그림 목록 확인을 기다리는 한도 — 넘으면 이번에는 내려받기 화면 없이 연다(그림은 네트워크로 바로 보인다).
const artWait = Duration(seconds: 5);

/// 「다른 언어 배우기」 — 통합 앱이 넘긴 콜백(없으면 메뉴를 안 보인다).
VoidCallback? switchLanguage;

/// 초기화 전부(화면 방향·runApp 제외). 여러 번 불러도 한 번만 한다.
Future<void> embedInit({bool standalone = false}) async {
  if (_inited) return;
  _inited = true;
  embedded = !standalone;
  WidgetsFlutterBinding.ensureInitialized();
  appDb = AppDatabase();
  dialogueRepo = DialogueRepository(appDb);
  rootRepo = RootRepository(appDb);
  await Entitlement.load();
  await LearnerPrefs.load();
  await AchievementService.instance.load();
  Usage.init().ignore(); // 화면 열람 기록(환불 규정의 열람률) — 실패해도 앱에는 영향 없음
  WidgetsBinding.instance.addObserver(_StopSoundOnPause());
  Account.load(); // 저장된 로그인 표시 + 뒤에서 토큰 갱신(기다리지 않음)
  Purchase.ownStream = standalone; // 통합 앱이면 결제 스트림은 공용 결제가 넘겨준다
  // 가격·상품 ID = Talkverse 공통(~/talkverse/PRICING.md, 사용자 확정 2026-11-09). 앱 할인가(30%) / 앱 정가. 스토어 등록은 사용자(docs/STORE_PRODUCTS.md).
  Purchase.configure(Entitlement.lang, const [
    Plan('lang_${Lang.code}_1m', 1, 3900, listKrw: 5500),
    Plan('lang_${Lang.code}_3m', 3, 9000, listKrw: 12900),
    Plan('lang_${Lang.code}_1y', 12, 19900, listKrw: 28500),
    Plan('lang_${Lang.code}_life', 0, Lang.lifetimeKrw, listKrw: Lang.lifetimeListKrw),
    Plan('all_1y', 12, 79000, listKrw: 112900, bundle: true),
    Plan('all_life', 0, 329000, bundle: true), // 종합 평생은 할인 없음 — 정가 표시를 하지 않는다
  ]);
  DialogueService.onScriptChanged = () {
    SenseCourse.clearCache();
    L0Data.clearCache();
  }; // 서버 원고가 바뀌면 문법(언어감각) 과정도 다시 읽는다(2026-11-23)
  final startup = _startup = ValueNotifier<bool?>(null);
  final done = _startupDone = Completer<void>();
  _startupWork().then((v) => startup.value = v).whenComplete(done.complete); // 기다리지 않는다 — 시작 화면을 먼저 그린다(12-25)
}

/// 시간이 걸리는 시작 일 셋(낱말 저장 · 서버 원고와 번역 · 그림 목록)을 시작 화면 뒤에서 함께 한다. 하나가 실패해도 앱은 열린다.
Future<bool> _startupWork() async {
  Future<void> seed() async {
    try {
      await SeedLoader(appDb).seedIfNeeded();
      await rootRepo.primeAffixUtil();
    } catch (e) {
      debugPrint('embedInit: 낱말 저장 실패 $e');
    }
  }

  // 회화 원고는 켤 때마다 무조건 서버 판을 확인해 받는다 — 그림·음성 내려받기(선택·「나중에」)와 따로(일본어앱 빌드 113·114, 사용자 지시 2026-11-18).
  // startupWait 까지만 기다리고 앱을 연다. 받기는 뒤에서 이어지고, 끝나면 회화 목록과 번역 묶음을 다시 읽는다.
  Future<void> script() async {
    var late = false;
    final got = ScriptSync.instance.refresh().then((changed) async {
      if (!changed || !late) return;
      await UiLang.reload();
      DialogueService.instance.revision.value++; // 열려 있는 목록을 새 번역으로 다시 그린다
    }).catchError((Object _) {});
    await got.timeout(ScriptSync.startupWait, onTimeout: () {});
    late = true;
    try {
      await UiLang.init(); // 화면 언어(설명 언어) — 번역 묶음은 서버 원고로도 받는다(12-03)
    } catch (e) {
      debugPrint('embedInit: 화면 언어 읽기 실패 $e');
    }
  }

  // 그림(단어 그림·장면 컷)·회화 음성 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작(사용자 지시 2026-11-04)
  Future<bool> art() async {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    final large = view.physicalSize.shortestSide / view.devicePixelRatio >= 600;
    try {
      return await ContentSync.instance.init(large: large, female: LearnerPrefs.isFemale).timeout(artWait);
    } catch (_) {
      return false;
    }
  }

  final (_, _, syncFirst) = await (seed(), script(), art()).wait;
  return syncFirst;
}

/// runApp 에 넘기는 위젯(통합 앱은 이 언어 화면으로). [onSwitchLanguage] 가 있으면 프로필 → 설정 맨 위에 「다른 언어 배우기」.
Widget embedApp({VoidCallback? onSwitchLanguage}) {
  switchLanguage = onSwitchLanguage;
  return IndoUniverseApp(startup: _startup);
}

class IndoUniverseApp extends StatelessWidget {
  /// 켤 때 할 일의 결과(null = 하는 중 → 시작 화면, 끝나면 내려받기 화면을 띄울지).
  final ValueListenable<bool?> startup;
  const IndoUniverseApp({super.key, required this.startup});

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
        builder: (c, child) => avoidDisplayFeatures(c, child ?? const SizedBox.shrink()), // 듀오 옆 상태 표시줄·경첩 비키기(외부 리뷰 12-13)
        home: ValueListenableBuilder<bool?>(
          valueListenable: startup,
          builder: (_, sync, _) => sync == null
              ? const BootScreen()
              : sync && !SyncScreen.passed
                  ? const SyncScreen(next: _FirstLang())
                  : const _FirstLang(),
        ),
      ),
    );
  }
}

/// 켜자마자 보이는 시작 화면 — `main()` 이 준비보다 먼저 그리고, 켤 때 할 일을 하는 동안에도 보인다.
/// 화면 언어를 아직 모르므로 글자는 배우는 언어 이름만.
class BootScreen extends StatelessWidget {
  const BootScreen({super.key});
  @override
  Widget build(BuildContext context) => const Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: AppColors.washi,
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(Lang.native, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.sumi, decoration: TextDecoration.none)),
              SizedBox(height: 24),
              SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.muted)),
            ]),
          ),
        ),
      );
}

/// 앱이 뒤로 갈 때(홈 버튼·다른 앱) 회화 음성·TTS·효과음을 멈춘다(외부 리뷰 12-13). 영상은 LessonVideo 가 스스로 멈춘다.
class _StopSoundOnPause with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.paused && state != AppLifecycleState.hidden) return;
    DialogueAudio.instance.stop().ignore();
    TtsService.instance.stop().ignore();
    AudioService.instance.stop().ignore();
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
