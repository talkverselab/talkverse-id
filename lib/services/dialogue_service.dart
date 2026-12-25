import 'dart:convert';
import '../core/embed_env.dart';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import '../core/prefs.dart';

import 'content_sync.dart';
import 'dialogue_audio.dart' show sameLine;
import 'learner_prefs.dart';
import 'script_sync.dart';

/// 회화 리더(일본어앱 시안 02 「만화책 읽기형」)용 회화 모델 — 2026-11-02, 일본어앱 `dialogue_service.dart` 를 옮김.
///
/// 지금 데이터는 옛 `assets/data/dialogues/id/L1.json`(ep1·ep2, 각 40턴) 하나뿐이라 그것을 그대로 읽어 이 모양으로 바꾼다.
/// 회화 콘텐츠는 바꾸지 않는다(사용자 지시 2026-11-02 "회화는 아직 하지마") — 새 구조(R0~R4·주제별 편 파일)는 회화 작성이 풀리면.
/// 칸: tl = 인도네시아어, gloss = 단어별 뜻, rd = 한글 독음(아직 없음), ko = 한국어.
/// 문장 내용어 한 개: 표면형(문장 속 모양)·어근(kata dasar)·읽기(인도네시아어는 비움) — 단어장 연결(2026-11-04, tools/add_lemmas.py).
class Lemma {
  final String surface, base, reading;
  const Lemma(this.surface, this.base, this.reading);
}

class DialogueTurn {
  final int num;
  final String speaker; // A·B
  final String tl;
  final String gloss;
  final String rd;
  final String ko;
  final String note;
  final List<String> tags;
  final String? art; // 장면 그림 URL(나중에 채움)
  final List<Lemma> lemmas; // 문장 내용어 — 레마 칩 → 어근 사전(2026-11-04)
  const DialogueTurn({
    required this.num,
    required this.speaker,
    required this.tl,
    required this.gloss,
    required this.rd,
    required this.ko,
    required this.note,
    required this.tags,
    this.art,
    this.lemmas = const [],
  });

  factory DialogueTurn.fromL1(Map<String, dynamic> j) => DialogueTurn(
        num: j['num'] as int? ?? 0,
        speaker: j['speaker'] as String? ?? 'A',
        tl: j['id'] as String? ?? '',
        gloss: j['gloss'] as String? ?? '',
        rd: j['rd'] as String? ?? '',
        ko: j['ko'] as String? ?? '',
        note: j['note'] as String? ?? '',
        tags: (j['tags'] as List?)?.cast<String>() ?? const [],
        art: j['art'] as String?,
        lemmas: [for (final l in (j['lemmas'] as List? ?? const [])) if (l is List && l.length >= 2) Lemma('${l[0]}', '${l[1]}', l.length > 2 ? '${l[2]}' : '')],
      );

  /// 음성이 읽는 본문으로 바꾼 턴(나머지 칸은 그대로).
  DialogueTurn withText({required String tl, required String rd, required String ko}) => DialogueTurn(
        num: num, speaker: speaker, tl: tl, gloss: gloss, rd: rd, ko: ko, note: note, tags: tags, art: art, lemmas: lemmas);

  /// 문장에서 단어장과 이어지는 낱말(소문자 표면형) — 밑줄 색으로 표시.
  Set<String> get lemmaSurfaces => {for (final l in lemmas) l.surface.toLowerCase()};

  /// 그림 조회용 핵심 단어 후보: gloss 의 표제어(`kata=뜻`).
  List<String> get pictureWords => [
        for (final m in RegExp(r"([A-Za-z][A-Za-z'-]*)=").allMatches(gloss)) m.group(1)!,
      ];
}

class Dialogue {
  final String id;
  final String region; // 지금은 옛 레벨 이름(L1) 그대로 — R 재태그는 회화 작업 때
  final String island; // 주제
  final String title;
  final String emoji;
  final String scene;
  final Map<String, String> speakers;
  final Map<String, String> genders;
  final List<String> expressions;
  final List<DialogueTurn> turns;
  final String? art;

  /// 이용권 없이 열리는 편(편 파일의 `free`) — L0 전부 · L1 절반 · L2~L4 다섯 편씩. 서버 원고로 바꿀 수 있다(12-03).
  final bool free;
  /// 묶음 이름(편 파일의 `series`, 서버 원고) — 값이 있으면 「토크버스 필수 회화」로 회화 목록 맨 위 줄에 「★ 필수」 뱃지와 함께(uk 12-14).
  /// 편 id 를 코드에 박지 않는다 — 서버 원고에서 태그를 달거나 빼면 빌드 없이 바뀐다.
  final String series;
  bool get essential => series.isNotEmpty;

  /// 학습자 성별에 맞춰 상대역을 바꾼 판인가(편 파일의 `swap`, [applySwap]).
  final bool swapped;

  /// 음성 목록에서 이 화자의 줄을 찾을 편 id — 바꾼 상대역의 녹음은 `<편 id>_swap`(원래 상대의 목소리를 쓰지 않게).
  String audioId(String sp) => swapped && sp != 'A' ? '${id}_swap' : id;
  const Dialogue({
    required this.id,
    required this.region,
    required this.island,
    required this.title,
    required this.emoji,
    required this.scene,
    required this.speakers,
    required this.genders,
    required this.expressions,
    required this.turns,
    this.art,
    this.free = false,
    this.series = '',
    this.swapped = false,
  });

  /// 화면에 보일 턴: 이름 자리가 있고 생성 음성이 있으면 그 음성이 읽는 본문(이름이 들어간 글) — 듣는 말과 글이 같아야 한다.
  /// 원고를 고쳐 녹음과 달라진 줄은 **원고**를 보인다(옛 녹음의 글이 고친 대사를 가리지 않게, 2026-12-25). 소리는 speakTurn 이 기기 음성으로.
  DialogueTurn view(DialogueTurn t) {
    if (!t.tl.contains('{')) return t;
    final l = ContentSync.instance.audioIndex[audioId(t.speaker)]?[t.num]?[LearnerPrefs.isFemale ? 'f' : 'm'];
    if (l == null || l.text.isEmpty || !sameLine(l.text, t.tl)) return t;
    return t.withText(tl: l.text, rd: l.rd, ko: l.ko);
  }

  /// 화면에 보일 장면 설명 — 원고의 「A」(학습자)를 이름(없으면 「나」)으로(일본어앱 빌드 111, 2026-11-18).
  String get sceneShown => scene.replaceAllMapped(RegExp(r'(?<![A-Za-z])A(?![A-Za-z]) ?(?=[가-힣])'), (_) => speakerName('A'));

  /// 화자 표시 이름. `{name}` 자리는 학습자 이름(없으면 Alex·Stella).
  String speakerName(String sp) {
    final raw = speakers[sp] ?? sp;
    if (raw.contains('{name}')) return LearnerPrefs.koName(LearnerPrefs.displayName);
    return LearnerPrefs.koName(raw.replaceAll(RegExp(r'[{}]'), ''));
  }

  /// 목소리 성별 — 지금 회화는 화자 이름·성별이 정해진 이야기(A Mark 남 · B Sari 여)라 데이터의 성별을 따른다.
  String voiceGender(String sp) => genders[sp] ?? LearnerPrefs.voiceGender(sp);
}

/// 편 파일의 `swap` 을 얹는다 — 학습자 성별이 `swap.for` 와 같으면 상대역 이름·성별과 그에 딸린 글을 바꾼 판으로(사용자 2026-12-25: 연애 상대는 학습자와 다른 성별).
/// `{"for": "female", "speakers": {"B": "Amir"}, "genders": {"B": "male"}, "title"?, "scene"?, "turns": {"1": {"id", "rd", "ko", "note"?, "lemmas"?}}}` — 턴 번호는 그대로.
Map<String, dynamic> applySwap(Map<String, dynamic> m, String gender) {
  final sw = m['swap'];
  if (sw is! Map || sw['for'] != gender) return m;
  final turns = (sw['turns'] as Map?) ?? const {};
  return {
    ...m,
    for (final k in const ['title', 'scene']) if (sw[k] is String) k: sw[k],
    for (final k in const ['speakers', 'genders']) if (sw[k] is Map) k: {...?(m[k] as Map?), ...(sw[k] as Map)},
    'turns': [
      for (final t in (m['turns'] as List? ?? const [])) {...(t as Map<String, dynamic>), ...?(turns['${t['num']}'] as Map?)?.cast<String, dynamic>()},
    ],
    'swapped': true,
  };
}

class DialogueService {
  DialogueService._();
  static final DialogueService instance = DialogueService._();

  static const islands = ['survival', 'friends', 'love', 'life', 'travel', 'culture', 'work', 'study'];
  static const islandKo = {
    'survival': '서바이벌',
    'friends': '친구',
    'love': '사랑',
    'life': '생활',
    'travel': '여행',
    'culture': '문화',
    'work': '일',
    'study': '학업',
  };
  static const islandEmoji = {
    'survival': '🆘',
    'friends': '🤝',
    'love': '💘',
    'life': '🏠',
    'travel': '✈️',
    'culture': '🎬',
    'work': '💼',
    'study': '🎓',
  };
  /// 회화 레벨 순서(커리큘럼 레벨 고르기, 2026-11-22).
  static const levels = ['R0', 'R1', 'R2', 'R3', 'R4', 'R5'];
  static const levelKo = {'L1': '이야기', 'R0': '왕초보', 'R1': '초보', 'R2': '중급', 'R3': '고급', 'R4': '최상급'};
  static const _prefLast = 'dialogue_last';

  final List<Dialogue> _all = [];
  String? _lastOpened;
  String? get lastOpenedId => _lastOpened;
  Future<void> setLastOpened(String id) async {
    _lastOpened = id;
    (await Prefs.getInstance()).setString(_prefLast, id);
  }

  /// 여러 화면이 동시에 불러도 한 번만 읽는다(넓은 화면에서 홈·회화 홈이 함께 떠 편이 두 번 채워지던 문제).
  Future<void> ensureLoaded() => _loading ??= _load();
  Future<void>? _loading;

  Future<void> _load() async {
    _lastOpened = (await Prefs.getInstance()).getString(_prefLast);
    await ScriptSync.instance.init();
    final before = ScriptSync.instance.rev;
    await _readAll();
    LearnerPrefs.gender.addListener(() => _readAll().then((_) => revision.value++)); // 상대역이 학습자 성별을 따른다
    // 서버에 더 새 원고가 있으면 뒤에서 받아 다시 읽는다(없거나 실패하면 그대로) — 일본어앱 빌드 113·114 와 같은 방식(2026-11-18)
    ScriptSync.instance.refresh().then((changed) async {
      if (!changed && ScriptSync.instance.rev == before) return; // 읽는 사이에 받기가 끝났을 수도 있다
      await _readAll();
      onScriptChanged?.call(); // 문법(언어감각) 등 다른 원고 캐시도 비운다
      revision.value++;
    });
  }

  /// 서버 원고가 바뀌었을 때 부를 것(언어감각 과정 캐시 비우기 — main 에서 붙임, 2026-11-23).
  static void Function()? onScriptChanged;

  /// 원고가 서버 판으로 바뀌어 다시 읽힐 때마다 오른다.
  final ValueNotifier<int> revision = ValueNotifier(0);

  /// 앱 안 편 + 서버에서 받은 새 편을 읽는다. 각 파일은 덮어쓴 판이 있으면 그것([ScriptSync]).
  Future<void> _readAll() async {
    final sync = ScriptSync.instance;
    await sync.init();
    final next = <Dialogue>[];
    const legacy = 'dialogues/id/L1.json';
    if (!sync.removed.contains(legacy)) {
      try {
        final j = json.decode(await sync.load(legacy)) as Map<String, dynamic>;
        final chars = (j['characters'] as Map<String, dynamic>? ?? const {});
        final names = chars.map((k, v) => MapEntry(k, ((v as Map)['name'] ?? k).toString()));
        final genders = chars.map((k, v) => MapEntry(k, ((v as Map)['gender'] ?? 'female').toString()));
        final level = j['level'] as String? ?? 'L1';
        for (final e in (j['episodes'] as List? ?? const [])) {
          final m = e as Map<String, dynamic>;
          final turns = ((m['turns'] as List?) ?? const []).map((t) => DialogueTurn.fromL1(t as Map<String, dynamic>)).toList();
          if (turns.isEmpty) continue;
          next.add(Dialogue(
            id: '${level}_${m['id']}',
            region: level,
            free: true, // 옛 이야기는 그대로 무료
            island: 'love', // 옛 L1 = 언어교류앱에서 시작하는 연애 이야기(원칙: 기존 연애 서사는 love 주제)
            title: m['title'] as String? ?? m['id'] as String,
            emoji: m['emoji'] as String? ?? '💬',
            scene: m['scenario'] as String? ?? '',
            speakers: names,
            genders: genders,
            expressions: const [],
            turns: turns,
          ));
        }
      } catch (_) {}
    }
    next.addAll(await _readNew(sync));
    _all
      ..clear()
      ..addAll(next);
  }

  /// 고정 인물(data/review/uxui/CHARACTERS.md) 목소리 성별. A = 학습자 프로필.
  static const _voice = {'Ayu': 'female', 'Raka': 'male', 'Bu Sri': 'female', 'Pak Darto': 'male', 'Nadia': 'female', 'Dimas': 'male',
    'Eka': 'male', 'Rizky': 'male', 'Pak Agus': 'male', 'Pak Yanto': 'male', 'Pak Hendra': 'male', 'Pak Wahyu': 'male', 'Pak Hadi': 'male', 'Pak Budi': 'male'};

  /// 새 회화(일본어앱 구조): assets/data/dialogues/R<레벨>/<주제>/<편id>.json — 2026-11-03.
  /// 편 목록 = 앱 안 편 + 서버에서 받은 새 편 − 서버 판에서 빠진 편.
  Future<List<Dialogue>> _readNew(ScriptSync sync) async {
    final out = <Dialogue>[];
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final pat = RegExp(r'^assets/data/dialogues/R[0-4]/[^/]+/[^/]+\.json$');
    final rels = <String>{
      for (final p in manifest.listAssets().map(stripAssetPrefix).where(pat.hasMatch)) p.substring('assets/data/'.length),
      ...sync.added.where((p) => pat.hasMatch('assets/data/$p')),
    }..removeAll(sync.removed);
    for (final rel in rels.toList()..sort()) {
      try {
        final m = applySwap(json.decode(await sync.load(rel)) as Map<String, dynamic>, LearnerPrefs.gender.value);
        final turns = ((m['turns'] as List?) ?? const []).map((t) => DialogueTurn.fromL1(t as Map<String, dynamic>)).toList();
        if (turns.isEmpty) continue;
        final sp = ((m['speakers'] as Map?) ?? const {}).map((k, v) => MapEntry(k.toString(), v.toString()));
        out.add(Dialogue(
          id: m['id'] as String,
          region: m['region'] as String? ?? 'R1',
          free: m['free'] == true,
          series: m['series'] as String? ?? '',
          swapped: m['swapped'] == true,
          island: m['island'] as String? ?? 'life',
          title: m['title'] as String? ?? '',
          emoji: m['emoji'] as String? ?? '💬',
          scene: m['scene'] as String? ?? '',
          speakers: sp,
          genders: {
            for (final e in sp.entries)
              if (_voice.containsKey(e.value)) e.key: _voice[e.value]!,
            // 편 파일이 정한 성별(점원·기사처럼 고정 인물이 아닌 상대)
            for (final e in ((m['genders'] as Map?) ?? const {}).entries) e.key.toString(): e.value.toString(),
          },
          expressions: (m['expressions'] as List?)?.cast<String>() ?? const [],
          turns: turns,
        ));
      } catch (_) {}
    }
    return out;
  }

  Dialogue? byId(String id) => _all.where((d) => d.id == id).firstOrNull;
  List<Dialogue> get all => List.unmodifiable(_all);
  /// 레벨 순서: R0~R4 먼저, 옛 이야기(L1)는 뒤.
  List<String> get regions {
    final r = _all.map((d) => d.region).toSet().toList();
    r.sort((a, b) => (a.startsWith('R') ? a : 'Z$a').compareTo(b.startsWith('R') ? b : 'Z$b'));
    return r;
  }

  List<Dialogue> list({String? region, String? island}) =>
      _all.where((d) => (region == null || d.region == region) && (island == null || d.island == island)).toList();

  List<String> islandsOf(String region) {
    final has = _all.where((d) => d.region == region).map((d) => d.island).toSet();
    return islands.where(has.contains).toList();
  }

  /// 「토크버스 필수 회화」 편 — 편 id 순.
  List<Dialogue> get essentials => _all.where((d) => d.essential).toList()..sort((a, b) => a.id.compareTo(b.id));

  int count(String region) => _all.where((d) => d.region == region).length;
}
