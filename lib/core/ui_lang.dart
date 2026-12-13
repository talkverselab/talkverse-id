import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../services/script_sync.dart';
import 'embed_env.dart';
import 'prefs.dart';

/// 화면 언어(설명 언어) — 출시 43개국에서 쓰는 말 가운데 고른다(사용자 지시 2026-12-03).
/// + 12-13 추가 8개(간체 중국어·러시아어·튀르키예어·폴란드어·헝가리어·그리스어·아랍어·페르시아어) = 한국어 포함 29개.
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
    ('ms', 'Bahasa Melayu', '말레이어'),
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
    ('zh-Hans', '简体中文', '중국어 간체'),
    ('ru', 'Русский', '러시아어'),
    ('tr', 'Türkçe', '튀르키예어'),
    ('pl', 'Polski', '폴란드어'),
    ('hu', 'Magyar', '헝가리어'),
    ('el', 'Ελληνικά', '그리스어'),
    ('ar', 'العربية', '아랍어'),
    ('fa', 'فارسی', '페르시아어'),
  ];

  /// 오른쪽에서 왼쪽으로 쓰는 말(아랍어·페르시아어) — 앱 틀(embed.dart)이 화면 전체를 RTL 로 그린다.
  static bool isRtl(String c) => c == 'ar' || c == 'fa';
  static bool get rtl => isRtl(code);

  static String code = 'ko';
  static bool chosen = false;

  /// 바뀌면 앱 전체를 다시 그린다(embed.dart 의 앱이 듣는다).
  static final ValueNotifier<String> notifier = ValueNotifier<String>('ko');

  static const _key = 'ui_lang';
  static Map<String, String> _s = const {};
  static List<(RegExp, String)> _t = const [];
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
    'zh-Hans': ['一', '二', '三', '四', '五', '六', '日'],
    'ru': ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'],
    'tr': ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
    'pl': ['Pn', 'Wt', 'Śr', 'Cz', 'Pt', 'So', 'Nd'],
    'hu': ['H', 'K', 'Sze', 'Cs', 'P', 'Szo', 'V'],
    'el': ['Δε', 'Τρ', 'Τε', 'Πε', 'Πα', 'Σα', 'Κυ'],
    'ar': ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح'],
    'fa': ['د', 'س', 'چ', 'پ', 'ج', 'ش', 'ی'],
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
    var c = p.getString(_key);
    if (c == 'zh') c = 'zh-Hans'; // 옛 「中文」(간체) 저장값 → 간체(12-13)
    chosen = c != null;
    if (c != null && langs.any((l) => l.$1 == c)) {
      code = c;
      await _load();
    }
    notifier.value = code;
  }

  /// 기기 언어에서 짐작한 첫 제안.
  static String guess() {
    final l = PlatformDispatcher.instance.locale;
    final c = switch (l.languageCode) {
      // 중국어: 간체(글자 표시 Hans, 또는 본토·싱가포르·말레이시아) / 그 밖은 번체(대만·홍콩·마카오)
      'zh' => (l.scriptCode == 'Hans' || (l.scriptCode == null && const {'CN', 'SG', 'MY'}.contains(l.countryCode))) ? 'zh-Hans' : 'zh-Hant',
      'tl' => 'fil',
      final x => x,
    };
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

  /// 테스트용 — 번역 표를 바로 넣는다.
  @visibleForTesting
  static void setForTest(String c, Map<String, String> s) {
    code = c;
    _s = s;
    _t = const [];
    _memo.clear();
  }

  static Future<void> _load0({bool fetch = true}) async {
    _memo.clear();
    _s = const {};
    _t = const [];
    if (code == 'ko') return;
    final s = <String, String>{};
    final t = <(RegExp, String)>[];
    // 화면 문구 묶음(앱 안 + 서버 원고) → 학습 자료 뜻풀이 묶음(기기에 받아 둔 것, 고른 언어 것만)
    final texts = <String>[];
    try {
      texts.add(await ScriptSync.instance.load('i18n/$code.json'));
    } catch (_) {}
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
    _content = content;
    for (final text in texts) {
      try {
        final j = json.decode(text) as Map<String, dynamic>;
        (j['s'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
          if (v is String && v.isNotEmpty) s[k] = v;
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
    _s = s;
    _t = t;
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
        Uri.parse('https://auth.talkverse.uk/art/script/id/i18n_content/$c.json'),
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

  /// 한국어 문장을 고른 화면 언어로. 표에 없으면 그대로.
  static String? gloss(String key) => _s[key];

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
    } else {
      for (final (re, tpl) in _t) {
        final mm = re.firstMatch(ko);
        if (mm == null) continue;
        out = tpl.replaceAllMapped(RegExp('\u0001(\\d+)\u0002'), (x) => tr(mm.group(int.parse(x[1]!) + 1) ?? ''));
        break;
      }
    }
    if (_memo.length > 4000) _memo.clear();
    return _memo[ko] = out;
  }
}

/// 낱말 뜻 — 화면 문구와 한국어가 같은 뜻(시=시간/시(詩) 등)은 「낱말|뜻」 열쇠를 먼저 본다.
String glossTr(String word, String ko) {
  if (UiLang.code == 'ko' || ko.isEmpty) return ko;
  return UiLang.gloss('$word|$ko') ?? UiLang.tr(ko);
}

/// 「A → B」 화살표 — 오른쪽에서 왼쪽으로 쓰는 화면(아랍어·페르시아어)에서는 차례가 거꾸로 그려지므로 ←(12-13).
String get arrowFwd => UiLang.rtl ? '←' : '→';

extension UiLangString on String {
  /// 화면 언어로 옮긴 문장.
  String get tr => UiLang.tr(this);
}
