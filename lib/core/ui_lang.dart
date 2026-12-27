import 'lang.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../services/script_sync.dart';
import 'embed_env.dart';
import 'prefs.dart';

/// 화면 언어(설명 언어) — 출시 43개국에서 쓰는 말 가운데 고른다(사용자 지시 2026-12-03).
/// 처음 로그인할 때 고르고 프로필에서 바꾼다. 원문은 한국어이고, 번역 묶음 `i18n/<코드>.json` 이
/// 「한국어 문장 → 그 언어 문장」 표다. 묶음은 서버 원고(ScriptSync)로도 받아 빌드 없이 고칠 수 있다.
/// 묶음에 없는 문장은 한국어 그대로 나온다.
class UiLang {
  UiLang._();

  /// (코드, 그 언어로 쓴 이름, 한국어 이름)
  static const langs = <(String, String, String)>[
    ('ko', '한국어', '한국어'),
    ('en', 'English', '영어'),
    ('ja', '日本語', '일본어'),
    ('zh-Hant', '繁體中文', '중국어 번체'),
    ('th', 'ไทย', '태국어'),
    ('vi', 'Tiếng Việt', '베트남어'),
    if (Lang.code != 'id') ('id', 'Bahasa Indonesia', '인도네시아어'), // 배우는 말은 고르기에 넣지 않는다
    if (Lang.code != 'ms') ('ms', 'Bahasa Melayu', '말레이어'),
    ('fil', 'Filipino', '필리핀어'),
    ('my', 'မြန်မာ', '미얀마어'),
    ('km', 'ខ្មែរ', '크메르어'),
    ('lo', 'ລາວ', '라오어'),
    ('hi', 'हिन्दी', '힌디어'),
    ('uz', 'Oʻzbekcha', '우즈베크어'),
    ('kk', 'Қазақша', '카자흐어'),
    ('mn', 'Монгол', '몽골어'),
    ('es', 'Español', '스페인어'),
    ('pt', 'Português', '포르투갈어'),
    ('de', 'Deutsch', '독일어'),
    ('fr', 'Français', '프랑스어'),
    ('it', 'Italiano', '이탈리아어'),
    ('nl', 'Nederlands', '네덜란드어'),
  ];

  static String code = 'ko';
  static bool chosen = false;

  /// 바뀌면 앱 전체를 다시 그린다(embed.dart 의 앱이 듣는다).
  static final ValueNotifier<String> notifier = ValueNotifier<String>('ko');

  static const _key = 'ui_lang';
  static Map<String, String> _s = const {};
  static Map<String, String> _ui = const {}; // 화면 문구 묶음에만 있는 번역(뜻풀이에 덮이기 전) — [trUi]
  static List<(RegExp, String)> _t = const [];
  static Map<String, String> _c = const {}; // 화면 문구와 한국어가 겹치는 낱말 뜻(「저」= Low / I, 「금」= Fri / gold)
  static final _lead0 = RegExp(r'^([^\p{L}\p{N}「(\[<]+\s)(.+)$', unicode: true, dotAll: true);
  static final _lead = RegExp(r'^([^\p{L}\p{N}]+)(\p{L}[\s\S]*)$', unicode: true);
  static final Map<String, String> _memo = {};
  static final _hangul = RegExp('[가-힣]');

  /// 요일 줄임(월~일) — 한 글자 한국어는 다른 뜻(금 = gold, 일 = work)과 겹쳐 번역 표로 옮길 수 없어 따로 둔다.
  static const _week = <String, List<String>>{
    'ko': ['월', '화', '수', '목', '금', '토', '일'],
    'en': ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
    'ja': ['月', '火', '水', '木', '金', '土', '日'],
    'zh-Hant': ['一', '二', '三', '四', '五', '六', '日'],
    'th': ['จ', 'อ', 'พ', 'พฤ', 'ศ', 'ส', 'อา'],
    'vi': ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'],
    'ms': ['Is', 'Se', 'Ra', 'Kh', 'Ju', 'Sa', 'Ah'],
    'id': ['Sn', 'Sl', 'Rb', 'Km', 'Jm', 'Sb', 'Mg'],
    'fil': ['Lu', 'Ma', 'Mi', 'Hu', 'Bi', 'Sa', 'Li'],
    'my': ['လာ', 'ဂါ', 'ဟူး', 'တေး', 'ကြာ', 'နေ', 'နွေ'],
    'km': ['ច', 'អ', 'ព', 'ព្រ', 'សុ', 'ស', 'អា'],
    'lo': ['ຈ', 'ອ', 'ພ', 'ພຫ', 'ສຸ', 'ສ', 'ອາ'],
    'hi': ['सो', 'मं', 'बु', 'गु', 'शु', 'श', 'र'],
    'uz': ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'],
    'kk': ['Дс', 'Сс', 'Ср', 'Бс', 'Жм', 'Сб', 'Жс'],
    'mn': ['Да', 'Мя', 'Лх', 'Пү', 'Ба', 'Бя', 'Ня'],
    'es': ['L', 'M', 'X', 'J', 'V', 'S', 'D'],
    'pt': ['S', 'T', 'Q', 'Q', 'S', 'S', 'D'],
    'de': ['Mo', 'Di', 'Mi', 'Do', 'Fr', 'Sa', 'So'],
    'fr': ['L', 'M', 'M', 'J', 'V', 'S', 'D'],
    'it': ['L', 'M', 'M', 'G', 'V', 'S', 'D'],
    'nl': ['Ma', 'Di', 'Wo', 'Do', 'Vr', 'Za', 'Zo'],
  };
  static List<String> get weekdays => _week[code] ?? _week['en']!;

  static String nameOf(String c) => langs.firstWhere((l) => l.$1 == c, orElse: () => langs.first).$2;

  /// 고를 수 있는 언어 — 번역 묶음이 앱 안이나 서버 원고에 있는 것만(한국어는 늘). 번역이 끝난 언어부터 차례로 보인다.
  static List<(String, String, String)> available = [langs.first];

  static Future<void> _scan() async {
    final out = [langs.first];
    for (final l in langs.skip(1)) {
      try {
        if ((await ScriptSync.instance.load('i18n/${l.$1}.json')).length > 20) out.add(l);
      } catch (_) {}
    }
    available = out;
  }

  static Future<void> init() async {
    await _scan();
    final p = await Prefs.getInstance();
    final c = p.getString(_key);
    chosen = c != null;
    // 아직 안 골랐으면 기기 언어로 짐작해 둔다 — 첫 실행의 내려받기 화면이 언어 고르기보다 먼저 나온다(12-25).
    // chosen 은 false 그대로라 고르기 화면은 나온다.
    final use = c ?? guess();
    if (langs.any((l) => l.$1 == use)) {
      code = use;
      await _load();
    }
    notifier.value = code;
  }

  /// 기기 언어에서 짐작한 첫 제안.
  static String guess([Locale? device]) {
    final l = device ?? PlatformDispatcher.instance.locale;
    final c = l.languageCode == 'zh' ? 'zh-Hant' : l.languageCode == 'tl' ? 'fil' : l.languageCode;
    if (available.any((x) => x.$1 == c)) return c;
    return available.any((x) => x.$1 == 'en') ? 'en' : 'ko';
  }

  static Future<void> set(String c) async {
    code = c;
    chosen = true;
    final p = await Prefs.getInstance();
    await p.setString(_key, c);
    await _load();
    notifier.value = c;
  }

  static Future<void> _load() => _load0();

  /// 서버 원고를 새로 받은 뒤 번역 묶음을 다시 읽는다(새로 생긴 언어도).
  static Future<void> reload() async {
    await _scan();
    await _load0(fetch: false);
  }

  /// 지금 표가 어느 언어 것인지 — 같은 언어를 다시 읽는 동안에는 있던 표를 그대로 둔다(잠깐 한국어로 보이지 않게).
  static String? _tableOf;

  /// 테스트용 — 번역 표를 바로 넣는다.
  @visibleForTesting
  static void setForTest(String c, Map<String, String> s) {
    code = c;
    _tableOf = c;
    _s = s;
    _t = const [];
    _c = const {};
    _memo.clear();
  }

  static Future<void> _load0({bool fetch = true}) async {
    final want = code;
    final cw = <String, String>{};
    if (want == 'ko') {
      _memo.clear();
      _s = const {};
      _ui = const {};
      _t = const [];
      _c = const {};
      _tableOf = want;
      return;
    }
    if (_tableOf != want) {
      _memo.clear();
      _s = const {};
      _ui = const {};
      _t = const [];
      _c = const {};
      _tableOf = want;
    }
    final s = <String, String>{};
    // 문장은 나중 묶음이 이기지만 틀은 먼저 맞는 것을 쓴다 → 묶음마다 모아 화면 문구 → 고른 언어 → 영어 차례로 잇는다(12-26)
    final ts = <List<(RegExp, String)>>[];
    // 화면 문구 묶음(앱 안 + 서버 원고) → 학습 자료 뜻풀이 묶음(기기에 받아 둔 것, 고른 언어 것만)
    final texts = <String>[];
    try {
      texts.add(await ScriptSync.instance.load('i18n/$code.json'));
    } catch (_) {}
    final uiCount = texts.length; // 화면 문구 묶음을 읽었으면 1
    // 뜻풀이 묶음: 고른 언어 것이 아직 없으면 영어 뜻풀이라도 — 그 위에 고른 언어 것을 얹는다(앱 안·서버 원고 → 기기에 받아 둔 것)
    var content = false;
    for (final c in {'en', code}) {
      try {
        texts.add(await ScriptSync.instance.load('i18n_content/$c.json'));
        content = true;
      } catch (_) {}
      try {
        final f = await _contentFile(c);
        if (f.existsSync()) {
          texts.add(await f.readAsString());
          content = true;
        }
      } catch (_) {}
    }
    final ui = <String, String>{};
    for (final (i, text) in texts.indexed) {
      final t = <(RegExp, String)>[];
      ts.add(t);
      try {
        final j = json.decode(text) as Map<String, dynamic>;
        if (i < uiCount) {
          (j['s'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
            if (v is String && v.isNotEmpty) ui[k] = v;
          });
        }
        (j['s'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
          if (v is String && v.isNotEmpty) s[k] = v;
        });
        (j['c'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
          if (v is String && v.isNotEmpty) cw[k] = v;
        });
        for (final e in (j['t'] as List? ?? const [])) {
          final ko = e[0] as String, tr = e[1] as String;
          if (tr.isEmpty) continue;
          // 「{0}편 남음」 → ^(.+?)편 남음$
          final parts = ko.split(RegExp(r'\{\d+\}'));
          final order = RegExp(r'\{(\d+)\}').allMatches(ko).map((m) => m[1]!).toList();
          final re = RegExp('^${parts.map(RegExp.escape).join('(.+?)')}\$', dotAll: true);
          var out = tr;
          for (var i = 0; i < order.length; i++) {
            out = out.replaceAll('{${order[i]}}', '\u0001$i\u0002');
          }
          t.add((re, out));
        }
      } catch (_) {/* 묶음이 없으면 한국어 그대로 */}
    }
    if (code != want) return; // 읽는 사이에 언어를 바꿨다 — 새 언어 것을 덮지 않는다
    // 다 읽은 뒤에 한 번에 바꾼다 — 뒤에서 다시 읽는 동안 화면이 한국어로 보이지 않게
    _memo.clear();
    _content = content;
    _s = s;
    _ui = ui;
    _t = [for (final x in ts.take(uiCount)) ...x, for (final x in ts.skip(uiCount).toList().reversed) ...x];
    _c = cw;
    if (fetch) {
      if (code != 'en') _fetchContent('en').ignore();
      _fetchContent(code).ignore();
    }
  }

  /// 학습 자료 뜻풀이 묶음 — 언어마다 크므로(수만 문장) 고른 언어 것만, 서버 자리
  /// `script/<앱>/i18n_content/<코드>.json` 에서 받는다. 서버 파일이 바뀌면(ETag) 다시 받아 다음 화면부터 쓴다.
  static Future<File> _contentFile(String c) async =>
      File('${await dataDir()}/i18n_content_$c.json');

  static Future<void> _fetchContent(String c) async {
    try {
      final p = await Prefs.getInstance();
      final tagKey = 'i18n_content_etag_$c';
      final f = await _contentFile(c);
      final r = await http.get(
        Uri.parse('https://auth.talkverse.uk/art/script/${Lang.code}/i18n_content/$c.json'),
        headers: {if (f.existsSync() && p.getString(tagKey) != null) 'If-None-Match': p.getString(tagKey)!},
      ).timeout(const Duration(seconds: 40));
      if (r.statusCode != 200) return;
      json.decode(utf8.decode(r.bodyBytes)); // 깨진 것은 쓰지 않는다
      await f.writeAsBytes(r.bodyBytes, flush: true);
      final tag = r.headers['etag'];
      if (tag != null) await p.setString(tagKey, tag);
      if (c == code || (c == 'en' && code != 'ko')) await _load0(fetch: false);
    } catch (_) {/* 없거나 끊기면 다음에 */}
  }

  static bool _content = false;
  static final _readingOnly = RegExp(r'''^[가-힣ㄱ-ㅎㅏ-ㅣ\s\d.,!?~…"'“”‘’()\-·/:]+$''');

  /// 화면에 그릴 글 — 번역하고, 번역 언어에서 한글만으로 된 글(한글 독음 등 번역이 없는 것)은 그리지 않는다.
  /// 뜻풀이 묶음이 없을 때는 숨기지 않는다(빈 화면이 되지 않게).
  static String show(String ko) {
    final out = tr(ko);
    if (code != 'ko' && _content && out == ko && _hangul.hasMatch(ko) && _readingOnly.hasMatch(ko)) return '';
    return out;
  }

  /// 번역 표에 [key] 그대로 있는 글(없으면 null).
  static String? gloss(String key) => _s[key];

  /// 한국어 문장을 고른 화면 언어로. 표에 없으면 그대로.
  static String tr(String ko) {
    if (code == 'ko' || ko.isEmpty || !_hangul.hasMatch(ko)) return ko;
    final hit = _s[ko];
    if (hit != null) return hit;
    final m = _memo[ko];
    if (m != null) return m;
    var out = ko;
    final trimmed = ko.trim();
    final h2 = trimmed.length != ko.length ? _s[trimmed] : null;
    if (h2 != null) {
      out = ko.replaceFirst(trimmed, h2);
    } else if (_lead0.firstMatch(trimmed) case final l? when _s[l[2]!] != null) {
      // 「💡 메모」 — 뒤 글이 통째로 표에 있으면 틀(「{0}어」)보다 먼저 쓴다. 틀에 먼저 걸리면 「드디 Wörter」처럼 깨진다(12-26)
      out = ko.replaceFirst(trimmed, '${l[1]}${_s[l[2]!]}');
    } else {
      for (final (re, tpl) in _t) {
        final mm = re.firstMatch(ko);
        if (mm == null) continue;
        out = tpl.replaceAllMapped(RegExp('\u0001(\\d+)\u0002'), (x) => tr(mm.group(int.parse(x[1]!) + 1) ?? ''));
        break;
      }
    }
    // 「💡 baru = 새로운」「☕ 수업 끝나고」처럼 앞에 그림 글자·기호가 붙은 내용 — 앞을 떼고 뒤만 옮긴다
    if (identical(out, ko)) {
      final pm = _lead.firstMatch(trimmed);
      if (pm != null) {
        final rest = tr(pm[2]!);
        if (rest != pm[2]) out = ko.replaceFirst(trimmed, '${pm[1]}$rest');
      }
    }
    if (_memo.length > 4000) _memo.clear();
    return _memo[ko] = out;
  }

  /// 화면 문구 우선 — 낱말 뜻풀이(「학교」= school 같은 소문자 뜻)가 같은 한국어의 화면 문구를 덮지 않게(지도 장소 이름 등).
  static String trUi(String ko) => code == 'ko' ? ko : (_ui[ko] ?? tr(ko));

  /// 낱말 뜻(학습 자료)을 고른 화면 언어로 — 같은 한국어가 화면 문구에도 있으면 학습 자료 쪽 번역을 쓴다.
  static String trWord(String ko) => code == 'ko' ? ko : (_c[ko] ?? tr(ko));

  /// 테스트용 — 겹친 낱말 뜻 표를 넣는다.
  @visibleForTesting
  static void setWordsForTest(Map<String, String> c) => _c = c;
}

/// 낱말 뜻 — 한국어가 겹치는 뜻(시=시간/시(詩), 저=Low/I)을 가르는 열쇠를 먼저 본다.
/// 묶음의 꼴이 둘이다: 인도네시아어 묶음은 「낱말|뜻」 열쇠, 말레이어 묶음은 `c` 표. 깔린 앱이 읽으므로 두 꼴을 다 읽는다.
String glossTr(String word, String ko) {
  if (UiLang.code == 'ko' || ko.isEmpty) return ko;
  return UiLang.gloss('$word|$ko') ?? UiLang.trWord(ko);
}

extension UiLangString on String {
  /// 화면 언어로 옮긴 문장.
  String get tr => UiLang.tr(this);
}
