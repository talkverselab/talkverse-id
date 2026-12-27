import 'package:flutter_tts/flutter_tts.dart';

import '../core/constants.dart';

/// flutter_tts 기반 — Android 시스템 id-ID / ms-MY voice 사용.
///
/// 화자별 음성: 기기에 남/여 보이스가 있으면 voice 전환,
/// 없으면 피치(남 0.72 / 여 1.12)로 구분한다.
/// [variant] 를 바꾸면 인도네시아어 ↔ 말레이어 로케일이 전환된다(기본은 이 앱의 말).
class TtsService {
  TtsService._();
  static final TtsService instance = TtsService._();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  String? _speaking;
  LangVariant _variant = LangVariant.own;

  final Map<LangVariant, Map<String, String>?> _maleVoice = {};
  final Map<LangVariant, Map<String, String>?> _femaleVoice = {};
  bool _voicesScanned = false;

  LangVariant get variant => _variant;

  Future<void> setVariant(LangVariant v) async {
    if (_variant == v) return;
    _variant = v;
    if (_initialized) {
      await _tts.setLanguage(v.ttsLocale);
    }
  }

  Future<void> _ensureInit() async {
    if (_initialized) return;
    await _tts.setLanguage(_variant.ttsLocale);
    await _tts.setSpeechRate(0.45);
    await _tts.setPitch(1.0);
    await _tts.setVolume(1.0);
    _tts.setCompletionHandler(() => _speaking = null);
    _tts.setCancelHandler(() => _speaking = null);
    _tts.setErrorHandler((msg) => _speaking = null);
    _initialized = true;
  }

  /// id/ms 보이스 중 이름에 male/female 힌트가 있는 것을 1회 스캔.
  Future<void> _scanVoices() async {
    if (_voicesScanned) return;
    _voicesScanned = true;
    try {
      final voices = await _tts.getVoices;
      if (voices is! List) return;
      for (final v in voices) {
        if (v is! Map) continue;
        final name = (v['name'] ?? '').toString();
        final locale = (v['locale'] ?? '').toString().toLowerCase();
        final LangVariant? lv = locale.startsWith('id')
            ? LangVariant.id
            : locale.startsWith('ms')
                ? LangVariant.ms
                : null;
        if (lv == null) continue;
        final lower = name.toLowerCase();
        final voice = {'name': name, 'locale': (v['locale'] ?? '').toString()};
        if (_maleVoice[lv] == null &&
            lower.contains('male') &&
            !lower.contains('female')) {
          _maleVoice[lv] = voice;
        }
        if (_femaleVoice[lv] == null && lower.contains('female')) {
          _femaleVoice[lv] = voice;
        }
      }
    } catch (_) {
      // 보이스 목록 실패 시 피치 폴백만 사용
    }
  }

  bool isSpeaking(String text) => _speaking == text;

  Future<void> speak(String text) => _speakWith(text, null, 1.0);

  /// 화자 성별에 맞춰 읽기. gender: 'male' | 'female'
  /// rate: 말 속도(기본 0.45) — 회화 재생 패널의 속도 칩이 바꾼다.
  Future<void> speakAs(String text, {required String gender, double? rate}) async {
    await _scanVoices();
    final male = gender == 'male';
    final voice = male ? _maleVoice[_variant] : _femaleVoice[_variant];
    final pitch = voice != null ? 1.0 : (male ? 0.72 : 1.12);
    await _speakWith(text, voice, pitch, rate: rate);
  }

  Future<void> _speakWith(
      String text, Map<String, String>? voice, double pitch, {double? rate}) async {
    await _ensureInit();
    await _tts.stop();
    await _tts.setSpeechRate(rate ?? 0.45);
    if (voice != null) {
      await _tts.setVoice(voice);
    } else {
      // 이전 speakAs 가 남긴 voice 를 초기화하기 위해 언어 재설정
      await _tts.setLanguage(_variant.ttsLocale);
    }
    await _tts.setPitch(pitch);
    _speaking = text;
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
    _speaking = null;
  }
}
