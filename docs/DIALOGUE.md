# 회화(다이얼로그) — 인도네시아어앱

**공통 원칙(2026-11-02 확정)**: https://talkverse.uk/talkverse/dialogue-rules/ — 회화를 만들거나 고칠 때 이것을 따른다.
절벽 기준표: https://talkverse.uk/cliff/18/
이 문서에는 인도네시아어 특이점만 적는다.

## 1. 기본 변이

- 기본 = **인도네시아어 표준어(bahasa baku)**, 회화 말투는 자카르타 구어를 참고(gue/lo 같은 속어는 R3 이상에서 note 로만).
- 말레이어(Bahasa Melayu Malaysia)는 **별도 파일**로 둔다(원칙 §11). 지금 데이터는 턴 안 `ms` 필드로 병기돼 있어 옮겨야 한다 → §5.

## 2. 성별판

- 인도네시아어는 동사·형용사·대명사에 문법 성별이 없다(dia = 그/그녀). **한 판만** 만든다.
- 호칭만 상대 성별에 따라 바뀐다: 손윗 남성 Mas·Bapak(Pak), 손윗 여성 Mbak·Ibu(Bu). 학습자 성별과 무관하게 상대역에 맞춰 쓴다.

## 3. 턴 길이 (원칙 §4 — 언어별)

단어 수 = 공백으로 나눈 낱말 수(중첩어 `teman-teman` 은 1).

| 구간 | 한 턴 단어 수 | 비고 |
|---|---|---|
| R1 | 3~8 | 1~2단어 단답 금지(인사 관용구 `Apa kabar?` 같은 2단어는 다른 문장과 한 턴으로) |
| R2 | 4~12 | |
| R3·R4 | 4~16 | |

(지금 데이터: ep1·ep2 평균 5.3~5.4, 최대 9 — R1·R2 기준 안.)

## 4. 한글 독음 표기표 (원칙 §7 — `rd` 칸, 초안 2026-11-02)

학습용 발음 표기다(국립국어원 외래어 표기법과 다를 수 있음). 원어민 검수 전 초안.

| 철자 | 독음 | 예 |
|---|---|---|
| a i u o | 아 이 우 오 | `ada` 아다 |
| e (약한 e, ə) | 으 | `terima` 뜨리마 |
| e (강한 e, é) | 에 | `enak` 에낙 |
| p t k (첫소리) | ㅃ ㄸ ㄲ — 숨이 안 나오는 소리 | `kamu` 까무, `tidak` 띠닥 |
| b d g j | ㅂ ㄷ ㄱ ㅈ | `baik` 바익 |
| c | ㅉ | `cari` 짜리 |
| s / sy | ㅅ / 샤 계열 | `syukur` 슈꾸르 |
| h (첫소리·모음 사이) | ㅎ | `hari` 하리 |
| h (끝소리) | 흐 (작게) | `rumah` 루마흐 |
| r | ㄹ (끝소리는 르) | `besar` 브사르 |
| l | ㄹ, 모음 사이는 ㄹㄹ | `pulau` 뿔라우 |
| m n ng | ㅁ ㄴ ㅇ (받침 가능) | `makan` 마깐, `datang` 다땅 |
| ny | 냐 냐 녀… (니+모음) | `banyak` 바냑 |
| kh / f / v / z | ㅎ / ㅍ / ㅍ / ㅈ | `khusus` 후수스 |
| 끝소리 -k | ㄱ 받침(성문 멈춤) | `tidak` 띠닥 |
| 끝소리 -t / -p | ㅅ / ㅂ 받침 | `dapat` 다빳, `cukup` 쭈꿉 |
| ai / au | 아이 / 아우 | `pantai` 빤따이, `pulau` 뿔라우 |

- 검사 스크립트가 이 표로 `rd` 를 다시 만들어 비교한다(작성 예정).
- 강한 e / 약한 e 는 철자로 구분되지 않는다 → 단어별 예외표를 둔다(작성 예정).

## 5. 지금 데이터와 원칙의 차이 — 할 일

1. L1(ep1·ep2, 80턴)을 R 구간으로 다시 태그하고, 40턴 에피소드를 원칙 §3 길이(R1 6~8턴)의 편 여러 개로 나눈다.
2. 모든 턴에 `rd`(한글 독음) 추가 — 지금 없음.
3. 턴의 `ms` 필드를 `assets/data/dialogues/ms/` 별도 파일로 옮기고 앱의 MS 토글이 그 파일을 읽게 한다(앱 코드 변경 필요).
4. 편마다 반전 1회(`twist`), 수위 `flags[]`, `purpose[]`·`domain[]` 태그 — 기존 연애 서사는 `love` 도메인.
5. 검수: 자동 검사 → Grok·Gemini 교차 검수(지적만) → 반영, 원어민 검수 전 `draft`. 프롬프트·결과는 `docs/dialogue_review/` 에 남긴다.

## 6. 톤 — 카오스·재미·심쿵을 많이 (사용자 지시 2026-11-03)

- 편마다 **웃음 또는 설렘이 터지는 순간**을 넣는다: 엉뚱한 오해, 말실수와 정정, 과장된 반응, 갑작스러운 설렘, 여자 쪽이 먼저 던지는 플러팅, 앞 편을 받는 콜백 개그.
- 원칙의 「반전 1회」(`twist`)는 최소치 — 짧은 편에도 킥을 아끼지 않는다.
- 교과서체·설명 대사·다짐이나 감사로 끝내기 금지. 마지막 턴은 웃음이나 여운(다음 편 떡밥).
- Grok 재작성 요청에도 "카오스·재미·심쿵을 더 세게"를 명시하고, 장면 그림도 표정·상황이 웃기거나 설레게.
- 수위는 원칙 §10(12+) 안에서.

### 6-1. 반전 비율 기준 (사용자 지시 2026-11-03, 모든 언어앱 공통 — 한국어앱 세션 경유)

- **카오스(일이 걷잡을 수 없이 커지는 반전) = 전체의 30% 이상**(앱당 ~250편이면 75편+). 예: 「네」만 했더니 점원이 봉투·영수증·적립·1+1까지 / 「아무거나」 시켰더니 음식이 전부 나옴 / 하트 세 개를 단톡방에 보냄 / 셀카 한 장에 지나가던 사람·강아지까지 / 깜짝 파티가 다 망했는데 제일 좋은 생일. 인도네시아 장면 예: 오젝 기사가 길을 「잘 안다」더니 동네 투어가 됨, 와룽에서 「pedas sedikit(조금만 맵게)」가 삼발 폭탄이 됨, 단톡방(WA 그룹)에 잘못 보낸 음성 메시지.
- **심쿵**: 연애·플러팅 편은 편마다 심쿵 한 줄(마음을 들키는 말·말끝 흐리기·여운), 다른 주제에도 가끔. **여성이 먼저 다가가는 편을 더 많이.**
- 편마다 `twist_type`: `chaos` · `slip`(말실수) · `reveal`(의외 사실) · `emotion`(갑작스러운 감정) · `ignore`(무시·엇박자). **묶음(레벨·주제)마다 비율을 검사기로 확인**한다.
- 기존 편을 고칠 때는 끝 2~4턴만 카오스로 바꾸고, 바뀐 대화 쌍의 컷만 다시 그린다.
- 참고: 한국어앱 `~/talkverse/ko/assets/data/dialogues/`(96편, 카오스 27%), 반전 고친 예 커밋 `a2e8eb9`.

## 7. 절벽 R1 토큰 채우기와 Grok 재작성 「꼭 남길 낱말」 (2026-11-03 밤)

- 절벽은 어근+접사 토큰으로 다시 셌다(인도네시아 제작 686편, R1 104 · R2 139 · R3 249 · R4 523, 도구 `tools/corpus/`). 회화 낱말을 같은 분석기로 쪼개 R1 토큰이 몇 개 나오는지 본다.
- Grok 재작성은 표준형을 구어형으로 바꾼다(tidak→nggak, sudah→udah, saja→aja, seperti→kayak, lihat→liat, -mu→kamu). 구어형도 R1 이지만 표준형 R1 이 회화에서 빠진다.
  → 편 JSON 에 `keep`(남길 낱말 목록)을 두면 `tools/grok_rewrite_id.py` 가 요청문에 「꼭 남길 낱말 — 표준형 그대로」 줄을 넣는다. 4차부터 적용, 효과 확인.
- 받은 재작성은 그대로 쓰지 않는다: `tools/fix_turns.py <편> "<사유>" 번호="인니어|한국어"` 로 고치고 사유는 `review.final` 에. 자주 고친 것 — 호칭 음역(Kak→「카크」), 채팅체 wkwk 를 말에, 앞뒤 논리 깨짐, 8단어 초과, 한국어 말투 섞임.
- 결과(2026-11-03): R1 24편, 카오스 58%, R1 104 토큰 전부 등장, 회화 토큰의 R1 비율 51%.
- 5차(2026-11-04 새벽, `tools/write_r1_batch5.py`): 1~2회만 나온 R1 토큰(dan·kalau·harus·dengan·maaf·siapa·bagaimana·mereka·kami·kalian·tak·ayo·sekali) 위주로 6편, 반전 유형 reveal·ignore 추가.
  → R1 30편, 카오스 57%(chaos 17·emotion 6·slip 4·ignore 2·reveal 1), 회화 토큰의 R1 비율 53%. 컷 120장.
  장면 컷 검수에서 자주 걸린 것: 시트에 없는 조연(교수·기사)이 컷마다 바뀜 → redo 문구에 생김새를 글로 고정, 「라벨·말풍선 넣지 말 것」이라고 쓰면 오히려 그려 넣음 → "인물과 배경만 있는 순수한 그림"으로.

## 8. 감정 열 (사용자 지시 2026-11-07, 모든 언어앱 공통)

- 앞으로 쓰는 회화는 턴마다 음성을 고려한 `emotion` 을 함께 쓴다. 값은 16개: neutral polite stiff cheerful amused teasing excited surprised shout tsukkomi annoyed sad worried flustered shy gentle.
- 한 턴에서 감정이 바뀌면 `emotion` 대신 `segs`(`[감정, 본문]` 목록)로 나눈다. 이어 붙이면 그 턴의 `id` 와 같아야 한다.
- neutral 만 쓰지 않는다 — 대사 맥락으로 정한다. 작성 기준은 `data/tts/PLAN_GUIDE.md`.
- 이미 쓴 편은 고치지 않고, 음성 작업 때 `data/tts/plan/<편id>.json` 으로 정한다.

## 9. 새 회화 = 섀도잉용 (2026-12-03, 프롬프트를 처음부터 새로 씀)

- 새 회화(L1~L3)는 **듣기 → 읽기(뜻·핵심 표현) → 글 보며 따라 말하기 → 글 없이 따라 말하기 → 녹음해 견주기**로 되풀이하는 섀도잉 글로 쓴다. 한 줄은 한 호흡, 지문·이모지 없음, 편마다 핵심 표현과 받아쓰기 줄.
- 방 규칙 `tools/dialogue/prompt_rules_id.md`(한 번만 보냄) · 편 목록 `tools/dialogue/episodes_id.json`(L1 40 · L2 30 · L3 40, 상황 한 줄) · 편별 요청문 `python3 tools/dialogue/make_prompts_id.py` → `data/review/prompts/<편id>.md`.
- 넣을 낱말은 `data/freq/level_words_id.json`(확정 절벽구간 L1~L3) 가운데 아직 새 회화에 안 나온 것을 남은 편에 나눠 준다. 10편쯤 쓸 때마다 다시 돌린다.
- 옛 재작성 프롬프트(§7 의 `grok_rewrite_id.py`·`tools/grok/rewrite_grok_id.md`·뼈대)는 지웠다. §6·§7 의 톤·비율 기준은 옛 편 기록이고, 새 편은 위 규칙 파일이 기준이다.

## 원고 서버 받기(2026-11-18, 일본어앱 빌드 113·114 와 같은 구조)

- 규격 = 일본어앱 `docs/CONTENT_SYNC.md` §6. 서버 R2 `talkverse-art` `script/id/…`, 앱이 읽는 주소 `https://auth.talkverse.uk/art/script/id/index.json`·`…/<경로>?v=<sha>`.
- 대상: 회화 편 `assets/data/dialogues/R0~R4/**.json` + 옛 이야기 `dialogues/id/L1.json`. 앱 안 기준표 `assets/data/script_rev.json`(rev 1 = 2026-11-18, 파일 31).
- 앱: `lib/services/script_sync.dart`. `embedInit` 에서 그림·음성 내려받기 앞에 켤 때마다 확인(15초 상한), `DialogueService` 가 `ScriptSync.load(rel)` 로 읽고 받은 뒤 `revision` 을 올린다. 기기 폴더 `Application Support/id/script/`.
- 원고를 고친 뒤: `python3 tools/script_publish.py`(바뀐 것 보기) → `--publish`(턴 잠금 검사 → 올림 → rev+1) → `assets/data/script_rev.json` 커밋.
- 편 id·턴 번호는 다시 매기지 않는다(`tools/turn_lock.py`, 기준표 `data/review/turn_lock_id.json`). 음성이 있는 턴은 화면 글자가 음성 본문을 따르므로 대사를 고치면 음성도 다시.
