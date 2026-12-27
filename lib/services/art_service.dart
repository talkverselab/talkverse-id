import '../core/lang.dart';
import 'dart:async';
import '../core/embed_env.dart';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:flutter/widgets.dart';
import '../core/prefs.dart';

import 'content_sync.dart';
import 'learner_prefs.dart';

/// 단어 그림(talkverse.uk 공용 그림 저장소) — 2026-11-03.
///
/// talkverse.uk 세션이 Cloudflare 에 올린 공개 API(인증 없음) — 일본어앱에서 옮김(2026-11-02).
/// - 목록 `GET https://auth.talkverse.uk/art/<코드>/manifest?level=R1` (level 생략 = 전체)
///   → `{lang, level, count, base, items:[{id, rank, level, word, reading, ko, en, pos, key_1024, key_512}]}`
/// - 그림 = `base + key` (512·1024 webp, 1년 캐시). 
/// - [Lang.borrowArt] 가 있으면 그 언어의 그림도 빌려 쓴다. 철자가 같아도 뜻이 다른 말이 있어(kereta = 말레이어 자동차, 인도네시아어 기차)
///   `assets/data/freq/art_borrow.json` {이 말의 낱말: 그 말의 낱말} 에 적은 것만 보인다. 이 언어의 그림이 있으면 그것이 먼저다.
/// 매니페스트는 Prefs 에 하루 캐시하고, 없으면 그림 없이 카드가 그대로 나온다(실패해도 화면은 멀쩡해야 한다).
/// 그림 주소 → 위젯. 장면 컷(앱에 넣은 `assets/` 또는 저장소 `/scene/`)은 칸을 꽉 채우고, 단어 그림은 잘리지 않게 [fit].
Widget artImage(String url, {BoxFit fit = BoxFit.contain, required Widget Function() fallback}) => url.startsWith('assets/')
    ? Image.asset(assetPath(url), fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback())
    : Image(image: artProvider(url), fit: url.contains('/scene/') ? BoxFit.cover : fit, errorBuilder: (_, _, _) => fallback()); // 기기에 받아 둔 그림 우선(ContentSync, 2026-11-04)

/// `art` 가 없는 줄은 **일부러 비운 것**이다(그림이 대사와 어긋나는 줄, 상대역 성별을 바꾼 판) — 편 번호로 짐작해 채우지 않는다.
/// 턴의 `art`(앱 에셋 경로) → 실제로 보여 줄 컷. 그림 저장소에 올라온 컷을 먼저 쓰고(2026-11-05), 없거나 오프라인 첫 실행이면 앱에 넣어 둔 컷.
/// 프로필 성별이 여자면 여자판(`<편id>_f`)을 먼저, 없으면 기본 컷 — 일본어앱과 같은 규칙.
/// 원고의 `art` → (편, 컷 번호, 확장자). 장면 그림이 아니면 null.
(String, int, String)? sceneCut(String? art) {
  final m = art == null ? null : RegExp(r'^assets/images/scenes/(.+)_(\d+)\.(jpg|webp|png)$').firstMatch(art);
  return m == null ? null : (m[1]!, int.parse(m[2]!), m[3]!);
}

Set<String>? _assetSet;
Future<String> sceneVariant(String path) async {
  final cut = sceneCut(path);
  if (cut == null) return path;
  final (ep, n, ext) = cut;
  final sync = ContentSync.instance;
  String? server(String id) {
    final k = sync.sceneIndex[id]?[n];
    return k == null ? null : '${sync.base}/$k';
  }

  if (LearnerPrefs.isFemale) {
    final f = server('${ep}_f');
    if (f != null) return f;
    _assetSet ??= (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().map(stripAssetPrefix).toSet();
    final local = 'assets/images/scenes/${ep}_f_$n.$ext';
    if (_assetSet!.contains(local)) return local;
  }
  return server(ep) ?? path;
}

class ArtService {
  ArtService._();
  static final ArtService instance = ArtService._();

  static String manifestUrl(String lang) => 'https://auth.talkverse.uk/art/$lang/manifest';
  // 이 언어 것은 옛 이름 그대로(두 앱 모두 art_manifest_id_v1 — 저장 자리는 앱마다 따로), 빌린 것은 끝에 언어를 붙인다
  static String _prefKey(String lang) => lang == Lang.code ? 'art_manifest_id_v1' : 'art_manifest_id_v1_$lang';
  static String _prefAt(String lang) => lang == Lang.code ? 'art_manifest_id_at' : 'art_manifest_id_at_$lang';
  static const _ttl = Duration(hours: 24);

  String _base = '';
  final Map<String, String> _byWord = {}; // word → key_512
  Future<void>? _loading;
  bool get isLoaded => _byWord.isNotEmpty;

  /// 단어(표제어)가 정확히 맞는 512px 그림 주소. 없으면 null.
  /// 순위로는 찾지 않는다 — 그림 목록의 순위가 단어표와 달라 엉뚱한 그림이 붙는다(sarap → langkah, 사용자 12-26).
  Future<String?> urlFor(String word) async {
    await _ensure();
    final key = _byWord[word];
    if (key == null || _base.isEmpty) return null;
    return _base.endsWith('/') ? '$_base$key' : '$_base/$key';
  }

  /// 사람·도시 이름으로도 쓰는 그림 낱말(여신 dewi·공주 putri·불운하다 malang) — 대문자로 적힌 Dewi·Malang 에는 붙이지 않는다(12-26).
  static const _alsoNames = {'dewi', 'putri', 'malang'};

  /// 문장 안에 들어 있는 그림 단어 중 가장 긴 것의 그림. 핵심 단어에 그림이 없을 때의 보조.
  Future<MapEntry<String, String>?> urlInText(String text) async {
    await _ensure();
    if (_base.isEmpty || text.isEmpty) return null;
    String? best;
    final words = text.toLowerCase().split(RegExp(r"[^a-z0-9'-]+")).toSet(); // 라틴 문자 — 낱말 단위로(di 가 dia 에 걸리지 않게)
    for (final w in _byWord.keys) {
      if (w.length < 2 || !words.contains(w.toLowerCase())) continue;
      if (_alsoNames.contains(w) && !RegExp('\\b$w\\b').hasMatch(text)) continue; // 대문자로만 나오면 이름이다
      if (best == null || w.length > best.length) best = w;
    }
    if (best == null) return null;
    final key = _byWord[best]!;
    return MapEntry(best, _base.endsWith('/') ? '$_base$key' : '$_base/$key');
  }

  /// 로드 없이 즉시 조회(이미 받아 둔 경우만).
  String? urlForSync(String word) {
    final key = _byWord[word];
    if (key == null || _base.isEmpty) return null;
    return _base.endsWith('/') ? '$_base$key' : '$_base/$key';
  }

  Future<void> _ensure() => _loading ??= _load();

  Future<void> _load() async {
    final own = await _items(Lang.code);
    if (own != null) _apply(own);
    const from = Lang.borrowArt;
    if (from == null) return;
    final map = await borrowed();
    final body = map.isEmpty ? null : await _items(from);
    if (body != null) _apply(body, map: map);
  }

  /// 빌려 쓸 낱말 표 {이 말의 낱말: 그림이 있는 말의 낱말}.
  static Future<Map<String, String>> borrowed() async {
    if (Lang.borrowArt == null) return const {};
    try {
      return (json.decode(await rootBundle.loadString(assetPath('assets/data/freq/art_borrow.json'))) as Map).cast<String, String>();
    } catch (e) {
      debugPrint('ArtService: 빌려 쓸 낱말 표를 읽지 못함 $e');
      return const {};
    }
  }

  /// [lang] 의 그림 목록 — 하루 안에 받아 둔 것이 있으면 그것, 아니면 서버에서. 못 받으면 오래된 것이라도, 그것도 없으면 null.
  Future<String?> _items(String lang) async {
    final prefs = await Prefs.getInstance();
    final at = prefs.getInt(_prefAt(lang)) ?? 0;
    final cached = prefs.getString(_prefKey(lang));
    if (cached != null && DateTime.now().millisecondsSinceEpoch - at < _ttl.inMilliseconds) return cached;
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      try {
        final res = await (await client.getUrl(Uri.parse(manifestUrl(lang)))).close().timeout(const Duration(seconds: 12));
        if (res.statusCode == 200) {
          final body = await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 15));
          if (((json.decode(body) as Map)['items'] as List?)?.isNotEmpty ?? false) {
            await prefs.setString(_prefKey(lang), body);
            await prefs.setInt(_prefAt(lang), DateTime.now().millisecondsSinceEpoch);
            return body;
          }
        }
      } finally {
        client.close();
      }
    } catch (e) {
      debugPrint('ArtService: manifest 실패 $e');
    }
    return cached;
  }

  /// 시험용 — 그림 목록을 바로 넣는다([map] 이 있으면 빌린 그림으로).
  @visibleForTesting
  void setForTest(String manifest, {Map<String, String>? map}) {
    _byWord.clear();
    _apply(manifest, map: map);
    _loading = Future.value();
  }

  void _apply(String body, {Map<String, String>? map}) {
    try {
      final j = json.decode(body) as Map<String, dynamic>;
      final base = j['base'] as String? ?? '';
      final keys = <String, String>{};
      for (final it in j['items'] as List<dynamic>? ?? const []) {
        final m = it as Map<String, dynamic>;
        final key = m['key_512'] as String? ?? m['key_1024'] as String?;
        final w = m['word'] as String?;
        if (key != null && w != null && w.isNotEmpty) keys[w] = key;
      }
      if (base.isEmpty || keys.isEmpty) return;
      _base = base;
      if (map == null) {
        _byWord.addAll(keys);
      } else {
        map.forEach((mine, theirs) {
          if (keys[theirs] case final k?) _byWord.putIfAbsent(mine, () => k);
        });
      }
    } catch (e) {
      debugPrint('ArtService: manifest 파싱 실패 $e');
    }
  }
}
