import 'dialogue_service.dart';
import 'art_service.dart';
import '../core/lang.dart';
import 'dart:async';
import '../core/embed_env.dart';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';
import '../core/prefs.dart';

/// 그림(장면 컷·단어 그림) 기기 내려받기 + 버전 관리 — 사용자 지시 2026-11-04
/// "앱 시작할 때 로딩하면서 다운로드 받고, 업데이트 번호가 다르면 갱신".
///
/// - 시작 때 매니페스트 둘(단어 그림 `/art/<코드>/manifest`, 장면 컷 `/art/<코드>/scene/manifest`)을 받아
///   기기에 맞는 크기(폰 584·512, 태블릿 1168·512)의 파일 목록을 만들고, 그 목록의 `?v=` 해시로 **그림 버전**을 계산한다.
/// - 저장된 버전과 다르면(처음 설치 포함) `SyncScreen` 이 개수·크기를 보여 주고 먼저 묻는다 — 누르기 전에는 받지 않는다(12-25). 바뀐 파일만 받는다(같은 `?v=` 는 건너뜀).
///   「나중에」면 받지 않고 다음에 켤 때도 다시 묻지 않는다(프로필 · 설정에서 이어 받기) — 아직 없는 그림·음성은 네트워크로 바로 나온다.
/// - 파일은 앱 지원 폴더 `art/<키>` 에 두고, 색인 `art/index.json`(키 → v) 으로 관리한다.
/// - 회화 음성(mp4, `/art/<코드>/audio/manifest`)도 같은 목록·버전에 들어가 같은 폴더에 받는다(2026-11-07, 일본어앱과 같음). 재생은 `DialogueAudio`.
/// - 그림을 그리는 쪽은 `artProvider(url)` 로 — 기기에 있으면 파일, 없으면 네트워크.
/// - 장면 컷은 그림 저장소에 있고(2026-11-05) `sceneVariant` 가 [sceneIndex] 로 찾는다. 앱에 넣어 둔 `assets/images/scenes/` 는 오프라인 첫 실행용 예비.
/// - 회화·단어 DB 버전은 번들 `assets/data/version.json` 의 `db` 번호(SeedLoader 가 비교).
class SyncProgress {
  final String phase; // idle | manifest | download | done | offline
  final int done, total;
  final bool running;
  const SyncProgress(this.phase, this.done, this.total, this.running);
  double get ratio => total == 0 ? 0 : done / total;
}

/// 회화 음성 한 줄 = 편·턴·판(m 남성판 / f 여성판). 모든 턴에 두 판이 다 있고, 그 음성이 읽는 본문 넷도 항상 들어 있다.
/// key 는 `?v=` 포함. text = 배우는 말 본문, reading = 빈 값, rd = 한글 독음, ko = 한국어 뜻.
class AudioLine {
  final String key;
  final int ms;
  final String text, reading, rd, ko;
  const AudioLine(this.key, this.ms, this.text, this.reading, this.rd, this.ko);
}

class ContentSync {
  ContentSync._();
  static final ContentSync instance = ContentSync._();

  static const _art = 'https://auth.talkverse.uk/art';
  static const wordsManifestUrl = '$_art/${Lang.code}/manifest';
  static const sceneManifestUrl = '$_art/${Lang.code}/scene/manifest';
  /// 회화 음성: `GET …/art/<코드>/audio/manifest` → items[{episode,turn,voice(m·f),key,ms,text,reading,rd,ko}], 파일 = base+key(mp4).
  /// 아직 없거나 실패해도 그림 동기화는 그대로 간다.
  static const audioManifestUrl = '$_art/${Lang.code}/audio/manifest'; // 음성은 언어끼리 빌려 쓰지 않는다
  static const _prefAudio = 'art_audio_manifest_v1';
  static const _prefVersion = 'art_version_v1';
  static const _prefScene = 'art_scene_manifest_v1';
  static const _prefLater = 'art_later_v1'; // 「나중에」를 고름 — 다 받으면 지운다
  static const _prefLaterOld = 'art_download_later'; // 말레이어앱 빌드 14 까지 쓰던 이름(참·거짓) — 읽기만 한다
  static const _prefBorrowScene = 'art_scene_manifest_borrow_v1';
  static const _concurrency = 6;

  final ValueNotifier<SyncProgress> progress = ValueNotifier(const SyncProgress('idle', 0, 0, false));
  Directory? _dir;
  final Map<String, String> _index = {}; // 키(?v 뺀 것) → v
  final Map<String, String> _wanted = {}; // 키 → v (이번 버전 목록)
  String _base = 'https://auth.talkverse.uk/art';
  String? _wantedVersion;
  bool _large = false;
  bool _female = false;
  Map<String, Map<int, String>> sceneIndex = {}; // 편id → {컷 → 키(?v 포함)} — ArtService 가 네트워크 전에 본다
  Map<String, Map<int, Map<String, AudioLine>>> audioIndex = {}; // 편id → {턴 → {m|f → 음성}}
  String get base => _base;

  /// 시작 때 한 번. 색인을 읽고 매니페스트를 받아 "받을 게 있는지"를 돌려준다(오프라인이면 false).
  Future<bool> init({bool large = false, bool female = false}) async {
    _large = large;
    _female = female;
    try {
      _dir = Directory('${await dataDir()}/art'); // 이 언어 전용 폴더(Application Support/id) — 통합 앱에서 다른 언어와 겹치지 않게
      if (!await _dir!.exists()) await _dir!.create(recursive: true);
      final f = File('${_dir!.path}/index.json');
      if (await f.exists()) _index.addAll((json.decode(await f.readAsString()) as Map).cast<String, String>());
    } catch (e) {
      debugPrint('ContentSync: 색인 읽기 실패 $e');
    }
    final prefs = await Prefs.getInstance();
    // 저장된 장면 매니페스트가 있으면 먼저 색인으로(오프라인 대비)
    final cachedScene = prefs.getString(_prefScene);
    if (cachedScene != null) _applyScene(cachedScene);
    final cachedBorrow = Lang.borrowArt == null ? null : prefs.getString(_prefBorrowScene);
    if (cachedBorrow != null) _applyScene(cachedBorrow, borrowed: true);
    final cachedAudio = prefs.getString(_prefAudio);
    if (cachedAudio != null) _applyAudio(cachedAudio);
    progress.value = const SyncProgress('manifest', 0, 0, true);
    final ok = await _fetchManifests(prefs);
    if (!ok) {
      progress.value = const SyncProgress('offline', 0, 0, false);
      return false;
    }
    final missing = _wanted.entries.where((e) => _index[e.key] != e.value).length;
    final stored = prefs.getString(_prefVersion);
    final need = missing > 0 && stored != _wantedVersion;
    progress.value = SyncProgress(need ? 'download' : 'done', _wanted.length - missing, _wanted.length, false);
    if (!need && stored != _wantedVersion) await prefs.setString(_prefVersion, _wantedVersion!);
    return need && prefs.getString(_prefLater) == null && prefs.getBool(_prefLaterOld) != true;
  }

  /// 「나중에」·「그만 받고 앱 열기」 — 받기를 멈추고, 다음에 켤 때 내려받기 화면을 띄우지 않는다.
  Future<void> later() async {
    cancel();
    await (await Prefs.getInstance()).setString(_prefLater, '1');
  }

  Future<bool> _fetchManifests(Prefs prefs) async {
    try {
      // 셋을 함께 받는다(차례로 받으면 그만큼 시작이 늦다)
      final audio = _get(audioManifestUrl).then<String?>((v) => v, onError: (Object _) => null);
      final (w, s) = await (_get(wordsManifestUrl), _get(sceneManifestUrl)).wait;
      if (w == null || s == null) return false;
      _wanted.clear();
      final wj = json.decode(w) as Map<String, dynamic>;
      _base = (wj['base'] as String? ?? _base).replaceAll(RegExp(r'/$'), '');
      for (final it in (wj['items'] as List? ?? const [])) {
        final k = (it as Map)['key_512'] as String?;
        if (k != null) _put(k);
      }
      _applyScene(s);
      await prefs.setString(_prefScene, s);
      await _fetchBorrowed(prefs);
      try {
        final a = await audio;
        if (a != null && _applyAudio(a)) {
          await prefs.setString(_prefAudio, a);
        } else {
          final old = prefs.getString(_prefAudio);
          if (old != null) _applyAudio(old); // _wanted 를 비웠으니 저장본으로 다시 채운다
        }
      } catch (e) {
        debugPrint('ContentSync: 음성 매니페스트 없음 $e');
      }
      _wantedVersion = _versionOf();
      return true;
    } catch (e) {
      debugPrint('ContentSync: 매니페스트 실패 $e');
      return false;
    }
  }

  /// 빌려 쓰는 그림([Lang.borrowArt]) — 낱말은 표에 적은 것만, 장면은 이 앱 원고의 `art` 가 가리키는 편만 받는다. 실패해도 이 언어 것은 그대로 간다.
  Future<void> _fetchBorrowed(Prefs prefs) async {
    const from = Lang.borrowArt;
    if (from == null) return;
    try {
      final words = (await ArtService.borrowed()).values.toSet();
      final (w, s) = await (_get('$_art/$from/manifest'), _get('$_art/$from/scene/manifest')).wait;
      for (final it in w == null ? const [] : (json.decode(w) as Map)['items'] as List? ?? const []) {
        final k = (it as Map)['key_512'] as String?;
        if (k != null && words.contains(it['word'])) _put(k);
      }
      final scene = s ?? prefs.getString(_prefBorrowScene);
      if (scene == null) return;
      await DialogueService.instance.ensureLoaded();
      _applyScene(scene, borrowed: true);
      if (s != null) await prefs.setString(_prefBorrowScene, s);
    } catch (e) {
      debugPrint('ContentSync: 빌려 쓸 그림 목록 실패 $e');
    }
  }

  /// 이 앱 원고가 쓰는 장면 편(여자판 포함).
  static Set<String> get _usedScenes => {
        for (final d in DialogueService.instance.all)
          for (final t in d.turns)
            if (sceneCut(t.art) case final c?) ...{c.$1, '${c.$1}_f'},
      };

  /// 그림 버전 — 음성은 두 성별 판을 모두 넣어 센다. 다 받은 뒤 성별을 바꿔도 켤 때 다시 묻지 않게(12-25; 그 판은 주소로 바로 재생되고 설정에서 받을 수 있다).
  String _versionOf() {
    final keys = [
      for (final e in _wanted.entries)
        if (!e.key.startsWith('audio/')) '${e.key}@${e.value}',
      for (final ep in audioIndex.values)
        for (final t in ep.values)
          for (final l in t.values) l.key,
    ]..sort();
    return sha1.convert(utf8.encode(keys.join('\n'))).toString().substring(0, 16);
  }

  /// 테스트용 — 음성 목록을 넣었을 때의 (그림 버전, 받을 파일 수).
  @visibleForTesting
  (String, int) versionForTest(String audioBody, {required bool female}) {
    _female = female;
    _wanted.clear();
    _applyAudio(audioBody);
    return (_versionOf(), _wanted.length);
  }

  /// [borrowed] = 다른 언어의 장면 — 이 언어의 같은 편이 있으면 덮지 않고, 원고가 쓰는 편만 받을 목록에 넣는다.
  void _applyScene(String body, {bool borrowed = false}) {
    try {
      final used = borrowed ? _usedScenes : null;
      final sj = json.decode(body) as Map<String, dynamic>;
      _base = (sj['base'] as String? ?? _base).replaceAll(RegExp(r'/$'), '');
      final idx = <String, Map<int, String>>{};
      for (final it in (sj['items'] as List? ?? const [])) {
        final m = it as Map<String, dynamic>;
        final k = (_large ? m['key_1168'] : m['key_584']) as String? ?? m['key_1168'] as String?;
        final ep = m['episode'] as String?;
        final cut = m['cut'];
        if (k == null || ep == null || cut is! int) continue;
        idx.putIfAbsent(ep, () => {})[cut] = k;
        if (used == null || (used.contains(ep) && !sceneIndex.containsKey(ep))) _put(k);
      }
      sceneIndex = borrowed ? {...idx, ...sceneIndex} : idx;
    } catch (e) {
      debugPrint('ContentSync: 장면 매니페스트 해석 실패 $e');
    }
  }

  /// 음성 매니페스트 → 색인 + 받을 목록(학습자 성별 판만 내려받는다 — 다른 판은 주소로 바로 재생).
  bool _applyAudio(String body) {
    try {
      final aj = json.decode(body) as Map<String, dynamic>;
      final items = aj['items'] as List? ?? const [];
      final mine = _female ? 'f' : 'm';
      final idx = <String, Map<int, Map<String, AudioLine>>>{};
      for (final it in items) {
        final m = it as Map<String, dynamic>;
        final ep = m['episode'] as String?, k = m['key'] as String?, voice = m['voice'] as String?;
        final turn = m['turn'];
        if (ep == null || k == null || voice == null || turn is! int) continue;
        String s(String f) => m[f] is String ? m[f] as String : '';
        idx.putIfAbsent(ep, () => {}).putIfAbsent(turn, () => {})[voice] =
            AudioLine(k, (m['ms'] as num?)?.toInt() ?? 0, s('text'), s('reading'), s('rd'), s('ko'));
        if (voice == mine) _put(k);
      }
      audioIndex = idx;
      return true;
    } catch (e) {
      debugPrint('ContentSync: 음성 매니페스트 해석 실패 $e');
      return false;
    }
  }

  void _put(String keyWithV) {
    final i = keyWithV.indexOf('?v=');
    final key = i < 0 ? keyWithV : keyWithV.substring(0, i);
    final v = i < 0 ? '0' : keyWithV.substring(i + 3);
    _wanted[key] = v;
  }

  /// 모자란 파일을 내려받는다(여러 번 불러도 한 번만 돈다). 끝나면 버전을 저장.
  Future<void>? _running;
  int _stops = 0; // 멈춘 횟수 — 시작할 때의 수와 달라졌으면 그 받기는 멈춘 것이다
  int _runStops = 0; // 지금 도는 받기가 시작할 때의 [_stops]
  Future<void> download() async {
    final asked = _stops;
    // 멈추는 중(받던 파일을 마저 끝내는 중)이면 그것이 끝난 뒤 새로 시작한다
    while (_running != null && _runStops != _stops) {
      await _running;
    }
    if (asked != _stops) return; // 기다리는 사이에 또 멈췄다 — 시작하지 않는다(12-25)
    _runStops = asked;
    await (_running ??= _download(asked).whenComplete(() => _running = null));
  }

  Future<void> _download(int asked) async {
    final todo = _wanted.entries.where((e) => _index[e.key] != e.value).toList();
    var done = _wanted.length - todo.length;
    progress.value = SyncProgress('download', done, _wanted.length, true);
    final q = List.of(todo);
    var since = 0;
    Future<void> worker() async {
      while (q.isNotEmpty && asked == _stops) {
        final e = q.removeAt(0);
        if (await _fetchFile(e.key, e.value)) {
          _index[e.key] = e.value;
          since++;
        }
        done++;
        progress.value = SyncProgress('download', done, _wanted.length, true);
        if (since >= 20) {
          since = 0;
          await _saveIndex();
        }
      }
    }
    await Future.wait([for (var i = 0; i < _concurrency; i++) worker()]);
    await _saveIndex();
    final left = _wanted.entries.where((e) => _index[e.key] != e.value).length;
    if (left == 0 && _wantedVersion != null) {
      final prefs = await Prefs.getInstance();
      await prefs.setString(_prefVersion, _wantedVersion!);
      await prefs.remove(_prefLater);
      await prefs.remove(_prefLaterOld);
    }
    progress.value = SyncProgress(left == 0 ? 'done' : 'download', _wanted.length - left, _wanted.length, false);
  }

  void cancel() => _stops++;

  Future<bool> _fetchFile(String key, String v) async {
    try {
      final f = File('${_dir!.path}/$key');
      await f.parent.create(recursive: true);
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
      try {
        final req = await client.getUrl(Uri.parse('$_base/$key${v == '0' ? '' : '?v=$v'}'));
        req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-${Lang.code}/0.1');
        final res = await req.close().timeout(const Duration(seconds: 40));
        if (res.statusCode != 200) return false;
        final tmp = File('${f.path}.part');
        final sink = tmp.openWrite();
        await res.pipe(sink).timeout(const Duration(seconds: 90)); // 본문이 멎어도 끝없이 기다리지 않는다
        await tmp.rename(f.path);
        return true;
      } finally {
        client.close(force: true);
      }
    } catch (e) {
      debugPrint('ContentSync: 받기 실패 $key $e');
      return false;
    }
  }

  Future<void> _saveIndex() async {
    try {
      await File('${_dir!.path}/index.json').writeAsString(json.encode(_index), flush: true);
    } catch (_) {}
  }

  /// 그림 주소(또는 키) → 기기 파일이 있으면 FileImage, 없으면 NetworkImage.
  ImageProvider provider(String url) {
    final f = localFile(url);
    return f != null ? FileImage(f) : NetworkImage(url);
  }

  File? localFile(String url) {
    if (_dir == null) return null;
    var key = url;
    if (key.startsWith(_base)) key = key.substring(_base.length);
    final i = key.indexOf('?v=');
    final v = i < 0 ? '0' : key.substring(i + 3);
    if (i >= 0) key = key.substring(0, i);
    key = key.replaceFirst(RegExp(r'^/'), '');
    if (_index[key] != v) return null;
    final f = File('${_dir!.path}/$key');
    return f.existsSync() ? f : null;
  }

  Future<String?> _get(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-${Lang.code}/0.1');
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return null;
      return await res.transform(utf8.decoder).join().timeout(const Duration(seconds: 15));
    } finally {
      client.close(force: true);
    }
  }

  /// 아직 받지 않은 파일 수·대략 크기(MB) — 묻는 화면·설정 안내용. 다 받았거나 목록을 모르면 (0, 0).
  /// 한 개 평균 크기(KB)는 서버 파일 60개씩 재어 정함(12-25): 장면 44(태블릿 206)·음성 28·단어 그림 19.
  (int, int) get estimate {
    final keys = [for (final e in _wanted.entries) if (_index[e.key] != e.value) e.key];
    final cuts = keys.where((k) => k.startsWith('scene/')).length;
    final aud = keys.where((k) => k.startsWith('audio/')).length;
    final kb = cuts * (_large ? 206 : 44) + aud * 28 + (keys.length - cuts - aud) * 19;
    return (keys.length, (kb / 1024).ceil());
  }

  /// 테스트용 — 받을 목록(키 → v)을 바로 넣는다.
  @visibleForTesting
  void setWantedForTest(Map<String, String> wanted) {
    _wanted
      ..clear()
      ..addAll(wanted);
    progress.value = const SyncProgress('idle', 0, 0, false);
  }
}

/// 그림 주소 → 기기 파일 우선 ImageProvider(모든 Image.network 자리에서 쓴다).
ImageProvider artProvider(String url) => ContentSync.instance.provider(url);
