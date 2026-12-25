import 'package:flutter/foundation.dart';
import '../core/prefs.dart';
import '../core/ui_lang.dart';

/// 학습자 프로필(「나」) — 2026-11-02 사용자 지시 "성별이 정해지면 나가 나오는 거니까".
/// 회화의 화자 A = 학습자. 성별 → A 의 목소리(나중엔 장면 그림의 A 도), 이름 → `{name}` 자리.
class LearnerPrefs {
  LearnerPrefs._();
  static const _kName = 'learner_name';
  static const _kGender = 'learner_gender'; // male | female
  static const _kReading = 'reading_aid';

  static final ValueNotifier<String> name = ValueNotifier('');
  static final ValueNotifier<String> gender = ValueNotifier('male');
  static final ValueNotifier<bool> reading = ValueNotifier(false); // 독음 표시 — 기본 미표시(사용자 지시 2026-11-07)

  static Future<void> load() async {
    final p = await Prefs.getInstance();
    name.value = p.getString(_kName) ?? '';
    gender.value = p.getString(_kGender) ?? 'male';
    reading.value = p.getBool(_kReading) ?? false;
  }

  static Future<void> setReading(bool v) async {
    reading.value = v;
    (await Prefs.getInstance()).setBool(_kReading, v);
  }

  static Future<void> setName(String v) async {
    name.value = v.trim();
    (await Prefs.getInstance()).setString(_kName, name.value);
  }

  static Future<void> setGender(String v) async {
    gender.value = v == 'female' ? 'female' : 'male';
    (await Prefs.getInstance()).setString(_kGender, gender.value);
  }

  static bool get isFemale => gender.value == 'female';

  /// 화자 코드 → 목소리 성별. A = 학습자(프로필), C = 남성 조연, 그 밖(B·D) = 여성.
  static String voiceGender(String speaker) => speaker == 'A' ? gender.value : (speaker == 'C' ? 'male' : 'female');

  /// 이름을 정하지 않았을 때 쓰는 학습자 이름 — 전 언어 Alex(남)·Stella(여)(사용자 12-02, 한국 이름·출신 문장 쓰지 않음).
  static String get displayName => name.value.isNotEmpty ? name.value : (isFemale ? 'Stella' : 'Alex');

  /// 한국어 화면에 쓰는 이름 — 기본 이름·등장인물 이름은 한글로(인도네시아어 본문은 로마자 그대로, uk 리뷰 12-10).
  /// 다른 화면 언어는 번역 묶음에 그 글자 표기가 있으면 그것(ja·th·hi·kk·mn), 없으면 로마자 그대로.
  static String koName(String latin) {
    final ko = _koNames[latin];
    if (ko == null || UiLang.code == 'ko') return ko ?? latin;
    return UiLang.gloss(ko) ?? latin;
  }
  static const _koNames = {
    'Alex': '알렉스', 'Stella': '스텔라', 'Ayu': '아유', 'Dimas': '디마스', 'Nadia': '나디아', 'Raka': '라카', 'Mark': '마크', 'Sari': '사리',
    'Bu Sri': '스리 아주머니', 'Pak Darto': '다르토 아저씨', 'Pak Budi': '부디 씨',
    // 역할로만 적혀 있던 조연에게 지은 이름(사용자 12-25)
    'Nur': '누르', 'Dwi': '드위', 'Eka': '에카', 'Wulan': '울란', 'Rizky': '리스키', 'Tri': '트리', 'Fitri': '피트리', 'Dewi': '데위', 'Maya': '마야', 'Intan': '인탄',
    'Pak Agus': '아구스 아저씨', 'Pak Yanto': '얀토 아저씨', 'Pak Hendra': '헨드라 아저씨', 'Pak Wahyu': '와휴 아저씨', 'Pak Hadi': '하디 아저씨',
    'Bu Lastri': '라스트리 아주머니', 'Bu Ratna': '라트나 아주머니',
  };

  /// 본문의 `{name}` 치환. 이름이 없으면 Alex·Stella.
  static String fill(String text, {bool ko = false}) {
    if (!text.contains('{')) return text;
    final n = ko ? koName(displayName) : displayName;
    return text.replaceAll('{name}', n).replaceAll(RegExp(r'\{(country|city|lang)\}'), '○○');
  }
}
