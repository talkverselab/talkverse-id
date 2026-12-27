/// 이 앱의 언어 값 — **인도네시아어앱과 말레이어앱의 `lib` 에서 다른 파일은 이것 하나뿐이다**(2026-12-27).
/// 나머지 `lib` 는 인도네시아어 저장소가 원본이고 `tools/sync_ms.py` 가 말레이어 저장소로 그대로 옮긴다(`test/shared_code_test.dart` 가 지킴).
/// 언어마다 달라지는 것이 생기면 코드에서 `Lang.code` 로 가르지 말고 여기에 값을 하나 더한다.
abstract final class Lang {
  static const code = 'id';
  static const package = 'indo_universe'; // 통합 앱에서 에셋을 찾는 이름(pubspec name)
  static const packageId = 'com.talkverse.indo_universe';
  static const appName = '인도네시아어유니버스';
  static const appNameLatin = 'IndoUniverse';

  /// 배우는 말·나라 이름(한국어) — 화면 문구에 끼워 쓴다. 두 앱 모두 받침 없는 이름이라 조사가 같다.
  static const ko = '인도네시아어';
  static const nation = '인도네시아';
  static const native = 'Bahasa Indonesia';
  static const subtitleChip = 'Indonesia'; // 재생 화면 자막 단추
  static const badge = 'ID';
  static const hello = 'Halo!';
  static const sampleSentence = 'Saya belajar bahasa Indonesia di perpustakaan.'; // 접사 분석 첫 문장

  /// 견줄 말(「ID ↔ MS」 화면).
  static const variantTitle = 'ID ↔ MS';
  static const variantMenu = '인니어·말레이어 차이';
  static const variantLesson = '인니어 ↔ 말레이어';
  static const otherFormMark = 'MS:'; // 어근 창에서 다른 쪽 꼴 앞에 붙는 표시

  // ── 저장 ──
  static const dbName = 'indo_universe';
  static const String? oldDbName = null; // 단독 앱의 옛 파일 이름(있으면 처음 한 번 옮긴다)
  static const scriptFileMark = '.'; // 받은 원고 파일 이름과 해시 사이 글자 — 깔린 앱의 파일을 그대로 쓰려고 앱마다 둔다

  // ── 상품 ──
  static const lifetimeKrw = 65000, lifetimeListKrw = 92900;

  /// 옛 평생 상품 ID — 복원·영수증에 오면 `lang_<코드>_life` 로 친다.
  static const legacyProducts = {'com.talkverse.indoUniverse.lifetime': 'lang_id_life', 'lang_id': 'lang_id_life'};

  // ── 그림 ──
  /// 다른 언어 앱의 그림을 빌려 쓸 때 그 언어 코드(없으면 null). 낱말은 `assets/data/freq/art_borrow.json` 에 적은 것만, 회화 장면은 원고의 `art` 에 적은 것만 나온다.
  static const String? borrowArt = null;

  // ── 회화 인물 ──
  /// 고정 인물(data/review/uxui/CHARACTERS.md)과 이름 있는 조연의 목소리 성별. A = 학습자 프로필.
  static const voices = {
    'Ayu': 'female', 'Raka': 'male', 'Bu Sri': 'female', 'Pak Darto': 'male', 'Nadia': 'female', 'Dimas': 'male', //
    'Eka': 'male', 'Rizky': 'male', 'Pak Agus': 'male', 'Pak Yanto': 'male', 'Pak Hendra': 'male', 'Pak Wahyu': 'male', 'Pak Hadi': 'male', 'Pak Budi': 'male',
  };

  /// 한국어 화면에 쓰는 이름.
  static const koNames = {
    'Alex': '알렉스', 'Stella': '스텔라', 'Ayu': '아유', 'Dimas': '디마스', 'Nadia': '나디아', 'Raka': '라카', 'Mark': '마크', 'Sari': '사리', //
    'Bu Sri': '스리 아주머니', 'Pak Darto': '다르토 아저씨', 'Pak Budi': '부디 씨',
    // 역할로만 적혀 있던 조연에게 지은 이름(사용자 12-25)
    'Nur': '누르', 'Dwi': '드위', 'Eka': '에카', 'Wulan': '울란', 'Rizky': '리스키', 'Tri': '트리', 'Fitri': '피트리', 'Dewi': '데위', 'Maya': '마야', 'Intan': '인탄',
    'Pak Agus': '아구스 아저씨', 'Pak Yanto': '얀토 아저씨', 'Pak Hendra': '헨드라 아저씨', 'Pak Wahyu': '와휴 아저씨', 'Pak Hadi': '하디 아저씨',
    'Bu Lastri': '라스트리 아주머니', 'Bu Ratna': '라트나 아주머니',
  };

  // ── 메뉴 아랫줄(배우는 말로) ──
  static const subL0 = 'Kalimat sehari-hari', subDialogue = 'Percakapan', subSense = 'Rasa bahasa', subWords = 'Frekuensi', subAffix = 'Afiks meN-/ber-/-kan', subRoots = 'Kata dasar', subAlphabet = 'Abjad', subLoan = 'Kata serapan', subReview = 'Flashcard';

  // ── 절벽 단어(누적 55/60/70/80% 에 처음 닿는 순위 · L3 은 [wordCap] 에서 끊음) ──
  static const wordCliffs = [104, 139, 249, 523];
  static const wordCap = 2000;
  static const wordCapPct = 91.6;
  static const wordFreqNote = '빈도 2,000위 · 20어 단원 · 탭하면 발음';
  static const aboutLead = '인도네시아 영화·드라마 대사에서 자주 나오는 말은 아주 적습니다. 처음 104개가 대사의 55%를 차지하고, 523개면 80%입니다. 그 뒤로는 단어를 아무리 더 외워도 들리는 비율이 조금씩만 오릅니다 — 이 급한 경사를 「절벽」이라 부르고, 절벽이 끝나는 자리마다 구간(L0~L3)을 나눕니다.';
  static const aboutCount = '어근 1개 = 1, 접사도 각각 1(makanan = makan + -an). 그래서 meN-·-nya 같은 접사도 순위에 나옵니다. L3 은 2,000위에서 끊습니다(누적 91.6%).';
  static const aboutCorpus = '말뭉치 — 인도네시아에서 제작한 영화·드라마의 대사 자막 686편(작품당 1판, 343만 토큰). 소리 설명·기호·숫자는 뺐습니다.';
  static const aboutFreq = '빈도 — 각 어근·접사의 등장 횟수 ÷ 전체 등장 횟수. 가중치 없음.';
  static const aboutUse = '절벽 단어 — L0→L3 순서로 20어씩 한 단원. 「회화 단어 포함」을 누르면 이 앱의 회화에 나오는 단어 중 2,000위 밖의 말이 「회화」 구간으로 뒤에 붙습니다.';
  static const aboutVersion = '절벽 v2 · 2026-11-03';

  // ── 외래어 철자 퀴즈: 이 말에만 있는 어미의 틀린 꼴(어미, 바꿀 글자) ──
  static const loanEndings = <(String, String)>[];
}
