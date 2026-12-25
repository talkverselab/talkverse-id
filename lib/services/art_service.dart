import 'dart:async';
import '../core/embed_env.dart';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:flutter/widgets.dart';
import '../core/prefs.dart';

import 'content_sync.dart';
import 'learner_prefs.dart';

/// 단어 그림(talkverse.uk 공용 그림 저장소) — 2026-11-03.
///
/// talkverse.uk 세션이 Cloudflare 에 올린 공개 API(인증 없음) — 일본어앱에서 옮김(2026-11-02). 인도네시아어 세트는 아직 0장:
/// - 목록 `GET https://auth.talkverse.uk/art/id/manifest?level=R1` (level 생략 = 전체)
///   → `{lang, level, count, base, items:[{id, rank, level, word, reading, ko, en, pos, key_1024, key_512}]}`
/// - 그림 = `base + key` (512·1024 webp, 1년 캐시). 
/// 매니페스트는 Prefs 에 하루 캐시하고, 없으면 그림 없이 카드가 그대로 나온다(실패해도 화면은 멀쩡해야 한다).
/// 그림 주소 → 위젯. 장면 컷(앱에 넣은 `assets/` 또는 저장소 `/scene/`)은 칸을 꽉 채우고, 단어 그림은 잘리지 않게 [fit].
Widget artImage(String url, {BoxFit fit = BoxFit.contain, required Widget Function() fallback}) => url.startsWith('assets/')
    ? Image.asset(assetPath(url), fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback())
    : Image(image: artProvider(url), fit: url.contains('/scene/') ? BoxFit.cover : fit, errorBuilder: (_, _, _) => fallback()); // 기기에 받아 둔 그림 우선(ContentSync, 2026-11-04)

/// 턴의 `art`(앱 에셋 경로) → 실제로 보여 줄 컷. 그림 저장소에 올라온 컷을 먼저 쓰고(2026-11-05), 없거나 오프라인 첫 실행이면 앱에 넣어 둔 컷.
/// 프로필 성별이 여자면 여자판(`<편id>_f`)을 먼저, 없으면 기본 컷 — 일본어앱과 같은 규칙.
Set<String>? _assetSet;
Future<String> sceneVariant(String path) async {
  final m = RegExp(r'^assets/images/scenes/(.+)_(\d+)\.(jpg|webp|png)$').firstMatch(path);
  if (m == null) return path;
  final ep = m[1]!, n = int.parse(m[2]!);
  final sync = ContentSync.instance;
  String? server(String id) {
    final k = sync.sceneIndex[id]?[n];
    return k == null ? null : '${sync.base}/$k';
  }

  if (LearnerPrefs.isFemale) {
    final f = server('${ep}_f');
    if (f != null) return f;
    _assetSet ??= (await AssetManifest.loadFromAssetBundle(rootBundle)).listAssets().map(stripAssetPrefix).toSet();
    final local = 'assets/images/scenes/${ep}_f_$n.${m[3]}';
    if (_assetSet!.contains(local)) return local;
  }
  return server(ep) ?? path;
}

class ArtService {
  ArtService._();
  static final ArtService instance = ArtService._();

  static const manifestUrl = 'https://auth.talkverse.uk/art/id/manifest';
  static const _prefKey = 'art_manifest_id_v1';
  static const _prefAt = 'art_manifest_id_at';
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
    final prefs = await Prefs.getInstance();
    final at = prefs.getInt(_prefAt) ?? 0;
    final cached = prefs.getString(_prefKey);
    final fresh = DateTime.now().millisecondsSinceEpoch - at < _ttl.inMilliseconds;
    if (cached != null && fresh && _apply(cached)) return;
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      final req = await client.getUrl(Uri.parse(manifestUrl));
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        if (_apply(body)) {
          await prefs.setString(_prefKey, body);
          await prefs.setInt(_prefAt, DateTime.now().millisecondsSinceEpoch);
          client.close();
          return;
        }
      }
      client.close();
    } catch (e) {
      debugPrint('ArtService: manifest 실패 $e');
    }
    if (cached != null) _apply(cached); // 오래된 캐시라도 쓴다
  }

  /// 시험용 — 그림 목록을 바로 넣는다.
  @visibleForTesting
  void setForTest(String manifest) {
    _apply(manifest);
    _loading = Future.value();
  }

  bool _apply(String body) {
    try {
      final j = json.decode(body) as Map<String, dynamic>;
      final base = j['base'] as String? ?? '';
      final items = j['items'] as List<dynamic>? ?? const [];
      if (base.isEmpty || items.isEmpty) return false;
      _base = base;
      _byWord.clear();
      for (final it in items) {
        final m = it as Map<String, dynamic>;
        final key = m['key_512'] as String? ?? m['key_1024'] as String?;
        if (key == null) continue;
        final w = m['word'] as String?;
        if (w != null && w.isNotEmpty) _byWord[w] = key;
      }
      return _byWord.isNotEmpty;
    } catch (e) {
      debugPrint('ArtService: manifest 파싱 실패 $e');
      return false;
    }
  }
}
