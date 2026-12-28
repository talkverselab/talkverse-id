> **말레이어도 맡음 — `~/talkverse/ms/HANDOFF.md`·`ms/MERGE_ANSWERS.md` 참조**(12-27 인계 끝, ms 8c1ebf3). 사용자(uk 가 전함): 「저 위에 모든 상황이 앱을 합친다는게 아니라 세션을 합친다는 의미야.」 — 앱은 둘 그대로, 한 세션이 둘을 맡음.
> ms 답에서 바로잡을 것: 「나중에」 저장 이름은 **id = `art_later_v1`(글자), ms = `art_download_later`(참·거짓)** (ms 문서에는 거꾸로 적힘).
> **사용자 결정(12-27, 고르는 창)**: 코드는 「한 벌로 맞추기」. 그림은 「확인한 것만」을 골랐다가 이어서 「그림 같이써도 될것 같은데」 → **같이 쓰는 것이 기본, 뜻·이야기가 틀린 것만 뺌**(목록 = ms/MERGE_ANSWERS.md §4).
> 되돌릴 지점 = 두 저장소 태그 `before-merge-20261227`.

## ★★ 인도네시아어·말레이어 코드 한 벌 (2026-12-27 맞춤 — 앞으로 고칠 때의 규칙)
- **고치는 곳은 늘 id 의 `lib`** → `python3 tools/sync_ms.py` 로 ms 에 옮김(다른 파일은 언어 값 `lib/core/lang.dart` 하나뿐) → 두 저장소를 따로 시험·커밋. 어긋나면 `test/shared_code_test.dart` 가 떨어진다. 함께 쓰는 시험 목록은 `sync_ms.py` 의 `TESTS`.
- 화면 문구에서 언어 이름은 `${Lang.ko}`·`${Lang.nation}` 으로 쓴다. `tools/i18n/extract_ui.py`(두 앱 같은 파일)가 앱의 값으로 바꿔 뽑는다. 문구를 바꾸면 **두 앱 모두** 번역을 채우고 옛 문구는 id `data/i18n/keep_ko.json`·ms `data/i18n/ui_legacy.json` 에 남긴다.
- 그림은 말레이어가 인도네시아어 것을 빌려 쓴다(`Lang.borrowArt`). 낱말 = `ms/assets/data/freq/art_borrow.json` 954개, 회화 = ms 원고의 `art` 155편. 서버 `ms` 그림 목록은 비워 둔 채다(깔린 빌드 14 에 틀린 그림이 나오지 않게).
- 말레이어에서 뺀 그림: 필수 회화 10편, 이야기·탈것·신체 접촉이 다른 28편, 뜻이 다른 낱말, `presiden`(인도네시아 국기).
- **뜻이 틀린 낱말 그림(인도네시아어 앱에도 나오는 중, 그림 작업이 멈춰 있어 그대로 둠)**: sabar(참다 ← 환자) · hak(권리 ← 오른쪽) · kan(~잖아 ← 오른쪽) · ringan(가볍다 ← 햇빛) · tahap(단계 ← 무대) · huruf(글자 ← 편지) · tanggung(책임지다 ← 곰) · halus(부드러운 ← 자전거). 영어 낱말을 잘못 알아들은 그림이다.
- 자료·원고·번호(rev)·음성·상품·번들 ID·버전은 앱마다 따로. 되돌릴 지점 = 두 저장소 태그 `before-merge-20261227`.

## ★ 재개하면 여기부터 (2026-12-27, lab → debug 계정으로 옮기며 멈춤)
- 돌던 작업 없음. 마지막 커밋 e422751(서버 rev 40, 앱 시험 129개 통과). 이 HANDOFF 글만 커밋 안 됨 — 재개 뒤 첫 커밋에 넣을 것.
- **말레이어앱도 이 세션이 맡게 됨**(uk 가 전한 사용자 말 「말레이시아 인니어 부터 묶자」): uk 가 「인계 끝」을 알리면 `~/talkverse/ms/HANDOFF.md` 를 읽고, 이 파일 맨 위에 「말레이어도 맡음 — ms/HANDOFF.md 참조」를 적고, uk 에 답한다. **그 전에는 ms 폴더를 건드리지 않는다.** 커밋·서버 올리기·빌드는 앱마다 따로, 보고 앞에 [id]/[ms].
- **회화 그림 317컷**을 문법 세션이 Klein 으로 그림: 독일어 뒤 여자 188컷 → 남자 129컷. 첫 2~3편: 여자는 uk 가 봄, 남자는 경로가 오면 이 세션이 얼굴·옷을 봄. 기준 그림 = 여자 `~/talkverse/READY/ref_id_learner_f_full.png`, 남자 `~/talkverse/READY/ref_id_learner_m_empty_20261227/cand5.jpg`. 서버에 올라오면 아래 「회화 장면 그림 연결」 항목대로 그림을 보고 `art` 를 적음.
  - **12-28 첫 9편 36컷 연결함(id·ms 둘 다)**: l2_08_f·l2_28_f·l2_38_f·l2_09_swap·l2_17_swap·l2_19_swap·r1_love_a2_swap·r1_love_c1_swap·r3_love_a2_swap. uk 가 통과 편을 알려 주면 `KLEIN=~/talkverse/READY/klein_conv_id_f_20261225 ~/.venvs/img/bin/python tools/scene_upload.py <편id…>` 로 올리고, 그림을 두 앱 대사와 견준 뒤 `art` 를 적음(`_swap` = `swap.turns[줄].art`, `_f` = 턴의 `art` + `swap.turns[줄].art: null`). 올리기가 먼저, `art` 가 나중.
  - **12-28 둘째 묶음(`klein_conv_id_f_20261228_PASS2`)**: id 27편 108컷(rev 43), ms 25편(rev 18). 뺀 것 = r1_love_a4_swap(2컷: 친구 셋을 보고 놀라는 대사인데 둘이 마주 봄 — 두 앱 모두, 서버에도 안 올림), ms 만 l2_26(베란다 이야기인데 그림은 집 안)·r1_love_a3(쇼핑몰 카페인데 그림은 집 거실). 여자 묶음 남은 것 = 이 편과 문법 세션이 다시 그리는 10편. 남자 묶음은 첫 세 편 인물 확인 끝(주인공 맞음, 나디아 안경은 가는 갈색 테로 고정 요청), uk 통과 연락을 기다림.
  - **12-28 셋째 묶음(여자, `klein_conv_id_f_20261228_PASS3` = REDO3·REDO4 의 고른 장을 모은 폴더)**: id 6편 24컷(l2_12_f·l2_15_swap·l2_25_swap·l2_35_swap·l2_36_f·r0_love_a2_swap, rev 45), ms 5편(rev 20 — l2_36 은 4컷이 손을 맞잡아 뺌). 안 올린 것 = l2_10_f(1컷: 여자가 우산 밖에 있어 「나만 안 젖으면」과 반대), l2_31_swap(1컷: 할아버지가 초록 옷이라 다음 줄 「초록 옷 입으신 분」=이모와 꼬임), l2_16_f(2컷 다시 그리는 중). 여자 묶음 남은 것 = 이 3편 + l2_07_swap 3컷 + r1_love_a4_swap 2컷.
  - **12-29 넷째 묶음(여자, `klein_conv_id_f_20261228_PASS4` = REDO5·4·3 의 고른 장)**: 두 앱 모두 4편 16컷(l2_07_swap·r1_love_a4_swap·l2_10_f·l2_31_swap, id rev 46, ms rev 21). 위 셋째 묶음에서 남은 것 중 이제 l2_16_f(2컷)만 남음. 작은 흠: l2_10_f 우산 색이 1·2컷 파랑, 3컷 갈색, 4컷 주황 / l2_07_swap 3컷은 열쇠고리에 열쇠가 달린 모습.
  - **12-28 남자 묶음 1차(`klein_conv_id_m_20261225`, 판정 `klein_conv_id_m_REDO1.json`)**: 12편 33컷 연결(id rev 44, ms rev 19). `_swap` 6편(l2_02·l2_18·l2_20·l2_34·l2_38·r3_love_a1)은 새로, 기본 6편(l1_16·l1_26·l1_27·l1_29·l1_36·l3_25)은 비워 둔 줄의 컷 9장만 바꿈. 바뀐 옛 컷 사본 = `~/talkverse/READY/klein_conv_id_m_replaced_20261228/`. 기본 편은 `_f` 가 없어 여자 학습자에게도 같은 그림이 나옴(그 편의 다른 컷도 원래 그럼). ms l3_25 는 1~4줄만 이음(나머지 줄은 전부터 비움). 뺀 것 = r2_travel_a1 1컷(다르토가 흰 콧수염 노인, 2~4컷은 검은 콧수염 — 안 올림, 줄은 그대로 비움). 나머지는 다시 그린 뒤 uk 연락을 기다림. 일부 컷만 있는 폴더도 `KLEIN` 으로 올릴 수 있게 도구를 고침.
  - **12-29 남자 묶음 2차(`klein_conv_id_m_20261228_PASS2` = REDO1 통과 + REDO2 고른 장)**: id 16편(rev 47), ms 14편(rev 22), 그림 62컷. `_swap` 14편 = l2_04·06·12·14·22·24·26·28·30·32, r0_love_a1·a3, r2_love_a1, r4_love_a1(ms 는 이야기가 다른 l2_26·r4_love_a1 뺌). 기본 = l1_17 1~4컷(1~6줄 새로 이음), r0_friends_a2 는 재작업 파일 이름이 cut1 이지만 지시문의 4컷(6줄)이라 **4컷으로** 올림, l1_36 2컷 교체(안경 테). 바뀐 옛 컷 6장 사본 = `~/talkverse/READY/klein_conv_id_m_replaced_20261229/`.
    뺀 것 = r2_love_a3_swap(4컷: 둘 다 시무룩 — 「우리 엄마고 우리 집 식당」 웃긴 반전과 반대). 다시 그리는 중 = l1_28 2, l2_08 4, l2_10 3·4, l2_16 1~4, l2_36 2, l3_05 1·2, l3_31 4, l3_36 4, r2_travel_a1 1. l2_10_swap 1컷(b)은 편이 다 모일 때 대조.
- WORDFIX4(rev 40): 지적 5건은 고칠 것 없음(telur 읽기는 007a0a0 에서 이미 「뜰루르」, 다음 빌드), cut 라오어 뜻만 고침. uk 에 알림.
- 아래에 나오는 `~/.claude-lab` 설정은 재개 뒤 debug 계정 폴더로 바꿔 쓸 것(폴더 이름은 그때 확인).

## 지금 (2026-12-26, lab 계정)
- 하던 일 없음.
- 말이 있을 때만: 빌드(사용자), 437줄 재녹음(「PC 다시」 뒤, 먼저 make_plan.py 가 swap 을 읽게).
- 다음 빌드 전까지 깔린 앱에서는 struk·berdiri·pasangan·kebetulan 칩이 뜻 없이 회색이다.
- `claude -p` 는 `~/.claude-lab` 설정으로.
- **회화 장면 그림 연결(12-26, 사용자 「확인하고 연결」, 서버 rev 39)**: 서버에 컷이 있는데 턴에 `art` 가 없던 170편을 그림·대사 대조한 뒤 148편 연결(이미 나오던 연애 5편도 다시 맞춤). 대조 기록은 턴의 `art` 자체. 연애 편은 그림이 한 벌뿐이라 성별을 바꾼 판(swap)에서는 `art: null` 로 비움.
  - **안 이은 22편(그림 다시 필요)**: l2_02~l2_38 짝수 번호 19편(상대가 남자인데 학습자도 남자로 그려짐 — 여자 학습자 그림 필요), l3_05·l3_31·l3_36(상대역 성별이 이름과 다름).
  - 일부 줄만 비운 편: r0_friends_a2 6줄 · l1_16 1~4 · l1_17 1~6 · l1_26·27·29 1~2 · l1_28 5~8 · l1_36 1~6 · r2_travel_a1 1~3 · l3_25 1~2(반전 미리 보임·대사와 모순).
  - 다시 그릴 32편 105장 요청서 `~/talkverse/READY/klein_redo_id_20261226.md`(uk 가 Klein 차례에 넣음). **올라왔다는 연락이 오면** 그림을 보고 턴에 `art` 를 적어 서버에 올릴 것 — 짝수 l2 19편은 `<편>_f` 로 올라오고, 서버에 올라온 것을 확인하기 전에는 적지 않는다(먼저 적으면 남자 학습자 그림이 나옴).
  - 성별을 바꾼 판의 그림 53편 212장 요청서 `~/talkverse/READY/klein_redo_id_swap_20261226.md`(사용자 결정, uk 전달). `<편>_swap` 으로 올라오면 그림을 보고 `swap.turns[줄].art` 를 `assets/images/scenes/<편>_swap_<컷>.jpg` 로 적는다(지금은 null). 앱 코드는 안 고쳐도 됨. 줄 범위는 요청서 표대로.
  - 새 컷을 올려도 `art` 를 적어야 나온다(ms 처럼 코드가 자동으로 잇지 않음 — 비운 줄을 지키려고).
- bercinta 는 어근 화면에 그대로 두기로 사용자가 정함(12-26).
- selingkuh 카드는 그대로 두기로 사용자가 정함(12-26).
- WORDFIX3(L2 힌트 지적 7개, rev 38): cing 뜻을 「야·친구(속어 부름말)」로(순다 말 아님), 웃음소리 ha 는 카드에서 숨김(다음 빌드). senyum·telat 읽기는 007a0a0 에서 이미 고침(다음 빌드) — 옛 원고 표 words_conv_id.csv 도 맞춤(114칸). heh·woi·selingkuh 는 그대로 둠.

## ★ 12-26 단어표 틀린 뜻·거친 말 (서버 rev 31 는 번역만, 나머지는 다음 빌드부터)
- 목록의 욕설(bangsat 등)·이름·조각은 11-22 에 이미 숨김 상태였음. 새로 숨김: RED(중첩 표지). 다시 보임(뜻 넣음): iblis·didik·melati·wow. DB 9.
- 한국어 뜻 고침 13: takut·tuduh·erti·usah·sila·meni·asa·ra·kutu·nakal·kenceng·lakukan·temukan(회화 어근 목록 포함), 한글 독음 6(앱에는 안 보임). 원본 `tools/freq/gloss_id.json` 도 같이.
- 번역은 한국어 뜻으로 찾으므로 풀이가 같은 낱말끼리 섞인다(배 = kapal·perut, 천 = kain·ribu …). 묶음 행에 `"key": 1` 을 주면 `낱말|뜻` 열쇠로 그 낱말에만 간다(`content_chunks/word_fix_1226*.json`). 새 뜻을 넣을 때 확인할 것. 시험 `test/word_table_test.dart`.
- 짧은 뜻(3글자 이하) 1,160개를 20개 언어에서 Opus 5.6 으로 점검해 낱말 74개의 번역 234개를 더 고침(rev 32, `word_fix_1226c`; 빈 값 = 그 언어는 고칠 것 없음). 긴 뜻 1,154개(단어표·어근·가족·회화 낱말 + 외국어에서 온 말·접사 예시·ID↔MS 비교)도 20개 언어 점검 끝 — 낱말 156개의 번역 223개 고침(rev 34, `word_fix_1226d`). 번역 빠진 낱말 0(단어표·어근·가족 낱말·회화 낱말 2,171쌍).
- 태국어 611줄·스페인어 1줄 번역 끝에 붙어 있던 「| 인도네시아어 원문」을 지움(rev 33). `check_content.py` 와 시험이 이제 잡는다.
- **WORDCHECK2 마~자(rev 37)**: 고쳐 쓴 문장에 없는 낱말을 설명하던 메모(💡) 41개와 완주 화면의 옛 핵심 표현 38개를 지금 문장에 맞춤(`note_fix_1226`, 시험 `dialogue_expression_test.dart`). 칩 뜻 번역 빠짐 0, 뜻으로 찾는 화면은 앱에 없음.
- **엉뚱한 뜻 확인(WORDCHECK2, rev 36)**: ① 낱말을 누르면 뜨는 분석 창이 칩과 다른 어근을 보이던 것(berapa → apa 등) — `WordAnalysisSheet.show(lemmas:)` 가 회화 `lemmas` 의 어근을 쓴다. 한 글자 낱말(l3_23 「B」「C」)에서 나누기가 멈추던 것도 고침(시험 `word_sheet_root_test.dart`). ② 소리 화면 예시 낱말의 뜻이 화면 문구 번역을 빌려 틀리던 것(survei → Particle 등) — `word_fix_1226e`. ③ 회화 2,286줄의 칩 점검: 어근 `SURF` 로 바로잡고 jadi·bagi·tahu 에 둘째 뜻을 더함, 칩은 18자까지 뜻을 전부 보인다. ④ kata_conv 읽기 116개를 회화 표기에 맞춤, struknya → struk, berdiri·pasangan·kebetulan 추가. 코드·단어표·어근은 다음 빌드부터.
  남긴 것: 드문 쓰임(habis=왜냐하면, kali=혹시, suka=자주, apa=~인가요, selamat=무사한)은 칩에 기본 뜻만 나온다.
- **이름 든 문장이 영어로 나오던 것(rev 35)**: 틀(`t`)은 먼저 맞는 것을 쓰는데 영어 뜻풀이가 앞에 실려, 영어 아닌 19개 화면 언어에서 이름 틀 53개가 영어로 나왔다. `ui_lang.dart` 가 화면 문구 → 고른 언어 → 영어 차례로 쌓게 고침(다음 빌드), 깔린 앱은 `pack_ui.py` 가 이름 틀을 화면 문구 묶음 뒤에 함께 실어 고침 — **pack_content.py 뒤에는 pack_ui.py 도 돌린다**. 시험 `ui_lang_first_run_test.dart`.
- 회화 어근이 잘못 쪼개진 것 18곳 더 고침(terasa→asa, pencuri→cur, berantakan→beranta 등, `add_lemmas.py` `WHOLE`). 단어표의 조각 asa·meni 숨김(다음 빌드).
- 회화 l3_14·l2_28 에서 sarapan 의 어근이 sarap 으로 잘못 쪼개진 것을 고침(`tools/add_lemmas.py` `WHOLE`). ID↔MS 비교 화면도 `glossTr` 를 씀(다음 빌드부터).
- 회화 낱말 칩·단어 분석 창이 한국어를 자르거나 괄호를 붙인 뒤 번역을 찾던 것을 `glossTr` 로 고침.
- 영어 뜻 칸은 id 자료에 없음(영어도 번역 묶음에서 나옴) → 목록의 「en 뜻 비어 있음」은 해당 없음.
- 남김: bercinta(어근 cinta 의 가족 낱말)·bule 는 문화 점검 때 남긴 것과 함께 사용자 결정 대기.

## ★ 12-26 자료를 새로 채워도 학습 기록이 남는지 확인 (앱 코드 안 바꿈)
- id 는 원래 지워지지 않음: 자료 번호가 올라가도 옛 회화 턴(`Turns`)은 비어 있을 때만 넣어 턴 id·`user_progress` 가 그대로다. 어근 기록은 어근 글자, 낱말 외움은 낱말 글자에 묶여 있어 순위가 바뀌어도 옮겨 붙지 않음.
- 대신 옛 회화 L1.json 의 턴을 고쳐도 이미 깐 기기에는 안 들어간다(11-04 뒤로 턴 80개는 바뀐 적 없음). 고칠 일이 생기면 pt 의 `_snapshotProgress` 방식으로. 지키는 시험 `test/seed_progress_test.dart`.

## ★ 12-26 낱말 그림: 낱말이 정확히 맞을 때만 (빌드 안 함 — 다음 빌드부터 보임)
- `ArtService` 에서 순위로 찾는 길(`_byRank`)을 없앰. id 화면은 이 길을 쓰지 않고 있어 실제로 틀린 그림은 0개였음(파일로 센 817개는 가능성).
- 대사에서 낱말을 찾아 붙이는 길에서 도시 Malang 에 「불운하다」 그림이 붙던 1줄(l3_05 11번째)을 고침. Dewi·Putri 도 이름이면 붙이지 않음(`_alsoNames`).
- 단어표의 사람 이름은 maria 하나 — 숨김(DB 8). 시험 `test/word_art_test.dart`.

## ★ 12-25 밤 첫 실행 내려받기: 먼저 묻기 (빌드 안 함 — 다음 빌드부터 보임)
- `SyncScreen` 이 개수·크기(전부 받으면 약 141MB, 태블릿은 더 큼)와 와이파이 권장을 보이고 「지금 받기 / 나중에」. 누르기 전에는 받지 않는다. 「나중에」·「그만 받고 앱 열기」는 줄 선 파일을 멈추고(`ContentSync.later`) 다음에 켤 때도 묻지 않음 → 프로필 · 설정 「그림·음성 내려받기」에서 이어 받기. 틀은 hu. 시험 `test/sync_screen_test.dart`.
- 새 문구 11개 × 20개 언어(5개는 Opus 5.6 이 새로 옮김, 6개는 hu 것). 서버 rev 30 으로 올림(번역 묶음 20개만 바뀜; 되돌리기 rev 29 원고 = 5ed3807).
- `data/i18n/keep_ko.json` = 코드에서는 빠졌지만 빌드 75 까지가 쓰는 문구(묶음에 남겨 둠).
- 덧고침(NOTICES 12-25 23:50): 받기·멈춤을 빨리 번갈아 눌러도 멈춘 채로 있게 멈춘 횟수(`_stops`)를 셈. 그림 버전은 두 성별 음성을 모두 넣어 계산해, 다 받은 뒤 성별을 바꿔도 다시 묻지 않음(바꾼 성별 음성은 앱을 다시 켠 뒤 설정에서 받을 수 있고, 그 전에는 인터넷으로 재생).
- 기기·통합 앱에서 띄워 보지는 않음.

## ★ 12-25 밤 켤 때 로고만 보이던 문제 (빌드 안 함 — 다음 빌드부터 보임)
- `embedInit` 은 설정만 읽고 바로 끝난다. 낱말 저장·서버 원고(3초)와 번역·그림 목록(5초)은 `lib/embed.dart` `_startupWork` 가 시작 화면(`_Starting`) 뒤에서 함께 한다. 통합 앱도 같은 길. 시험 `test/startup_test.dart`.
- 그림 목록이 5초를 넘기면 그 실행에서는 내려받기 화면 없이 열리고 그림은 네트워크로 보인다(다음에 켤 때 다시 확인).
- 기기에서 걸리는 시간은 재지 않음.
- 덧고침: 늦게 온 원고·번역은 `DialogueService.revision` 을 듣는 화면(회화 홈·편 목록·오늘의 컷·성취·커리큘럼 카드)이 바로 다시 그림. `ScriptSync.init` 은 읽는 중이면 끝나기를 기다림. 통합 앱에서 L0 지도 그림이 안 나오던 경로(`assetPath`) 고침.

## ★★ 12-25 저녁 빌드 75·서버 rev 29·필수 회화 1·8·9편 (world 계정)
- **빌드 75**(22d5063) https://apps.talkverse.uk/0wFAp/1547 — 사용자 허락. 아이폰(TestFlight)도 같은 커밋으로 사용자 허락, 결과는 아래 줄에. **PC 백업은 아직**(PC 재개 뒤, APK 는 `~/logs/rc/id_resume_20261225/talkverse-id-75.apk`).
- **아이폰**: TestFlight **2612251934** 업로드 성공(EXPORT SUCCEEDED, 22d5063). 심사 제출은 안 함. 애플 처리 뒤 TestFlight 에 보이는지는 이 세션에서 확인 못 함.
- **서버 rev 29**: 문화 점검 고침·상대역 판·번역 20개 언어·미뤘던 25편·tv_01·08·09. `publish_hold.txt` 는 비었음. 되돌리기: rev 27 원고 = 64daf64, rev 28 = 5fc4cab.
- **tv_01**(사용자 결정 「끝자리를 말하지 않게」): 0812 3456 78 까지만 말하고 끝 두 자리는 학습자가 나디아 휴대폰에 누름. **tv_08** 12~16줄: 몰래 찍어 올리는 결말 → 아유도 매운 것을 못 먹는다는 고백. **tv_09** 여성 학습자 상대 Dimas(swap). 대사 Fable, 검수 제미나이(`gemini_review_20261225_01_08_fix.txt`), 번역 Opus 5.6.
- 번역 묶음은 원문에서 없앤 줄도 계속 싣는다 → 남으면 안 되는 줄은 `data/i18n/drop_ko.json` 에(지금은 옛 전화번호 5줄).
- `tools/ios_release.sh`: 성공을 EXPORT SUCCEEDED 로만 판정, `--no-pc`.
- **남음**: 다시 녹음 437줄(「PC 다시」 뒤, 그 전에 `make_plan.py` 가 swap 을 읽게), 낱말 설명 중 등급 지적, 필수 회화 1~10편 장면 그림 요청, 구독 바꾸기 실제 결제 확인, 새 화면 기기 확인.

## ★ 12-25 문화 점검·연애 상대 성별·구독 고침 (빌드 75 에 담김)
- **회화 고침**: 필수 회화 6줄(1·2·3·5편) + 문화 점검 23편. 점검 보고 `~/talkverse/READY/culture/id.md`. 고친 대사는 번역·검수 전부 Opus 5.6, 원어민 검수 없음.
- 서버에 미뤘던 25편은 빌드 75 뒤 rev 29 로 올림(미루는 목록 = `data/review/publish_hold.txt`).
- **연애 상대 = 학습자와 다른 성별**(사용자): 연애 53편에 `swap`(ms 9555882 방식). `applySwap`·`audioId`·`view()` 는 `lib/services/dialogue_service.dart`, 시험 `test/dialogue_swap_test.dart`. 새 연애 편도 swap 을 같이 쓴다. 바꾼 상대의 녹음 편 id 는 `<편>_swap` — `make_plan.py` 는 아직 swap 을 읽지 않으니 녹음 전에 넣을 것.
- **다시 녹음 437줄** `~/talkverse/READY/rerecord/id.tsv`(대사 69·목소리 성별 28·바꾼 상대 300·학습자 줄 37). **사용자의 「PC 다시」 뒤에만.** 그 전에는 새 빌드에서 이 줄을 기기 음성으로 읽는다. 단 목소리 성별 28줄은 글이 그대로라 녹음 전까지 옛 목소리가 나온다.
- **그림**: 낱말 50개를 id 목록에서 숨김(uk 처리, 새 그림 요청서는 아직 없음). 장면 8장 숨김 요청함(l2_15#2·l2_27#4·l2_37#4·l3_03#4·r1_travel_a3_f#2~4·r1_travel_a2_f#4). 대사와 어긋나게 된 장면은 턴의 `art` 를 뺌(r1_travel_a3 3~8줄·r1_travel_a1 7~8줄·r1_work_a2 5~7줄·r1_travel_a2 7줄) — 그 줄은 낱말 그림이 나온다.
- **아직 안 고친 것**: 낱말 설명의 중 등급 지적(bule·pendatang·bercinta 등, 보고서에 있음).
- **앱(1e0b49d)**: 안드로이드 구독 바꾸기 때 옛 구독을 스토어에 물어 넘김(실제 결제로는 확인 못 함), iOS 최소 15.0, 홈에 L0·언어감각 메뉴.

## ★ 12-25 조연 이름 — 역할로만 적힌 17편에 이름을 지음, 서버 rev 27 (빌드 없음)
- 필수 회화 tv_04(Wulan) + 나머지 16편. **이름표만** 바꿈 — 대사·음성은 그대로. 표는 `lib/services/learner_prefs.dart` `_koNames`, 목소리는 `tools/tts/make_plan.py` `NAMED`.
- 이름표를 화면 언어 글자로: ja·th·hi·kk·mn 은 번역 묶음(Opus 5.6), 나머지 언어는 로마자 그대로. **앱 코드가 바뀌어 다음 일괄 빌드부터 보임** — 지금 깔린 앱은 한국어 화면에서도 새 이름이 로마자(Wulan)로 나온다.
- 전부터 대사·그림·자료와 음성의 성별이 어긋난 편(고치지 않음, 되도록 남녀 모두 쓰는 이름으로): l3_29(대사 Mas·음성 여), l3_33(대사 Pak·음성 여), l1_41(자료 여·음성 남), r1_life_a1(그림 남·음성 여), r1_survival_s2(그림 여·음성 남).
- 새 편을 쓸 때 조연도 이름을 지어 `_koNames`·`_voice`·`NAMED` 에 넣는다(시험 `test/speaker_label_test.dart` 가 막음).
- 되돌리기: rev 26 원고 = 커밋 b23b328.

## ★ 12-25 필수 회화 검수·번역 끝, 6~10편 서버 올림 — 서버 rev 26 (빌드 없음)
- **검수**: 제미나이(M6 9226, `READY/gemini_turn.py`) 두 건, 프롬프트·고칠 줄 정하기는 Opus 5.6(사용자 12-25). 자료 `data/newdlg/TV/gemini_{prompt,review}_20261225_*.txt`.
- **6~10편**: 고친 12줄(본문 6·각주 6, `review_20261225_06_10_applied.json`)을 넣고 앱 편(`assets/data/dialogues/R1/`)으로 옮겨 서버에 새로 올림. 음성·그림은 없음. **원본은 `data/newdlg/TV/tv_06~10.json`**(`newdlg_tv_id.py` 의 EPS 에는 1~5편만) — 고치면 앱 편에도 같이.
- **1~5편 남음**: 고칠 6줄(1편 10·11·14, 2편 14, 3편 1, 5편 6)은 `review_20261225_01_05_pending.json` 에만 있고 **넣지 않았다** — 서버에 올라간 음성과 어긋나서 uk 답을 기다림(12-25 공지 ⑤). 넣을 때는 EPS 고침 → 그 줄 번역·음성 다시.
- **번역**: 1~5편 132문장 + 6~10편 145문장 + 제목 10개 × 20개 언어(묶음 `content_chunks/tv_essential{,_2}.json`), 검사 통과. vi 의 뱃지 두 문구도 채움. 원어민 검수 없음.
- **되돌리기**: rev 25 원고 = 커밋 7553b04 의 `assets/data`.
- 빌드는 사용자가 「빌드」라고 할 때까지 안 함, 커밋마다 `[skip ci]`.

## ★ 12-21 필수 회화 6~10편 초안 + 아티팩트 (uk 전달 `READY/RELAY_tv_from_ko_20261221.md`)
- **새 초안 5편(Fable 하위 에이전트 작성)**: `data/newdlg/TV/tv_06~10.json`(`draft: true`·`topic`·`why`) — ⑥ 호칭(Pak·Bu·Mas·Mbak·Kak) ⑦ 때(sudah·belum·lagi·akan) ⑧ 부정(bukan·tidak·jangan) ⑨ 우리(kita·kami, 설렘 편) ⑩ 가족과 나이(kakak·adik). **앱 편(assets)·`newdlg_tv_id.py` EPS 에는 넣지 않음** — 서버·빌드에 실리지 않는다. 사용자가 말하면 EPS 로 옮기고 그때 독음 바로잡기 4개(tempenya 뗌뻬냐·video 비데오·film 필름·beda 베다, `rd()` 가 틀리게 냄)를 넣을 것.
- 기존 1~5편 고칠 곳 메모 `data/newdlg/TV/notes_tv01_05_20261221.md`(다시 쓰지 않음; tv_03 이 가장 모자람 — 「Hari ini hari apa?」·kemarin·besok·lusa 없음).
- 아티팩트 「인도네시아어 필수 회화」 https://claude.ai/artifact/D6bdozU5XMFFNpZBREoSCh (10편, 한 화면 한 편, 채팅형). 다시 만들 때는 편 JSON 에서 HTML 을 뽑으면 됨(만든 스크립트는 세션 임시 폴더라 남지 않음).
- **검수 못 함**(M4 제미나이 창 없음). 확신 덜한 줄: tv_07 3·4·6·9줄, tv_06 9·15줄, tv_08 13줄, tv_09 5줄. 서버 올림·빌드·번역·음성·그림 요청은 사용자가 말할 때까지 안 함. 하위 에이전트는 전부 Fable(12-21 사용자).
- iOS 시뮬레이터는 M4 에서만(`~/bin/sim-m4`, 12-21) — 다음 화면 컷 때 `tools/pane_shots.py` 를 거기에 맞출 것.

## ★ 12-14 토크버스 필수 회화 5편 — 빌드 74(671acc6) https://apps.talkverse.uk/0wFAp/1446, 원고는 Fable 재작성판 서버 rev 25, PC 백업 끝
- **12-21 필수 회화 5편 음성 올림(문법 세션, 2060 VoxCPM2·후처리 2단계)**: tv_01~05 각 28줄(105조각), `~/tts_work/id/run_1221/`. 마지막 받아쓰기 미달 3조각은 가장 나은 판(tv_02 8턴 「Delapan tiga puluh itu setengah sembilan.」 0.71 — 들어 볼 것, tv_05 7턴 남·여 0.55 는 받아쓰기가 1150000 으로 적어 생긴 거짓 미달로 보임). `qa.py` 에 받아쓰기 숫자 → 읽기 후보 비교 추가(그 전엔 숫자 줄이 군말로 판정돼 빠질 뻔함), `make_plan.py` 에 감정 18개 대응 추가. 원고를 고치면 그 편 음성 다시.
- 지시 `~/talkverse/READY/TV_ESSENTIAL_ROLLOUT_20261214.md` + NOTICES 12-14 11:00(원고는 Fable 하위 에이전트, 세션은 Opus). 원고 `tools/newdlg_tv_id.py`(EPS = Fable 작성) → 밑글 `data/newdlg/TV/tv_0N.json` · 앱 편 `assets/data/dialogues/R1/{friends,survival,life}/tv_0N.json`(`series: 토크버스 필수 회화`, 무료) → `add_lemmas.py`.
  ① 숫자 · 내 폰 어디 갔지? ② 시간 · 여덟 시의 반? ③ 요일 · 운동은 무슨 요일에? ④ 돈 · 오백 루피아는 어디에? ⑤ 큰 숫자 · 방이 왜 이렇게 싸요? 편당 14줄. 첫 Opus 판(빌드 74 안 원고)은 서버 rev 25 가 덮음. Fable 은 원고를 다 쓴 뒤 한도에 걸림(12-19 13:00 풀림) — 고칠 일이 생기면 그 뒤 Fable 로.
- 앱: `Dialogue.series`·`essential`, `DialogueService.essentials`(id 순) → 회화 홈 오늘의 컷 아래 「⭐ 토크버스 필수 회화」 줄·「★ 필수 n」 뱃지, 주제 줄·목록에서는 뺌. 시험 `test/essential_series_test.dart`(서버 판에서 series 빼면 내려감).
- **빌드 멈춤(사용자 12-14 12:20, uk 전달)**: 빌드·시뮬레이터 컷은 사용자가 「빌드」라고 할 때 uk 가 차례를 정해 한 번에. 이 저장소는 푸시하면 CI(Release APK)가 돌므로 **그때까지 모든 커밋 제목에 `[skip ci]`**. 서버 원고 올림·검수·그림 요청은 계속. 빌드 74 안에 든 원고는 옛 Opus 판이고 앱이 서버 rev 25 를 받으면 Fable 판으로 바뀜 — 다음 빌드에는 Fable 판이 들어감.
- **검수 못 함**: M4 에 제미나이 크롬 없음(9226·9227 꺼짐·로그아웃). 프롬프트는 `data/newdlg/TV/gemini_prompt_20261214.txt`(본보기 형식으로 다듬어 쓸 것). 검수는 Opus 하위 에이전트로(사용자 12-14). **그림 요청서는 검수 뒤** 씀(`~/talkverse/READY/id_tv_scene_request_20261214.md` 아직 없음).
- 번역 남음: 5편 제목·장면·뜻(사용자 12-14 번역 멈춤). 뱃지 두 문구만 vi 묶음 복사(vi 화면 언어 값은 vi 묶음에 없어 한국어로 나옴).
- `tools/check_dialogues.py` 는 tv_ 편에 턴 수 14(짧은 편 기준 6~8)·몇 줄 9단어 넘음을 띄움 — 필수 회화 규격(14줄)이라 그대로.
- 화면 컷 `~/talkverse/READY/shots/id/tv_essential/`. `tools/pane_shots.py` 는 Flutter 3.50 때문에 `flutter test -d` 로 바꿈, 시뮬레이터는 TV-iPhone.

## ★ 12-13 외부 앱 리뷰 수정 + L0 동네 지도 — 최종 빌드 73(329540c) https://apps.talkverse.uk/0wFAp/1404 (72 = b156b0f), 서버 rev 22, PC 백업 끝
- 빌드 73: uk 가 서버 그림을 다시 그림(학교 깃발 지움·초록 십자) → 그 그림을 `assets/images/map/l0_town.jpg` 로 넣고 핀을 ix·iy 에. 아래 「그림 지도(깃발)」 남김은 풀림.
- 지시 `RELAY_from_uk_20261213.md`(리뷰 `~/talkverse/READY/app_review_26_20261213.md` 3·4·5장 id 줄, high·mid).
- **고침**: 구매·복원 스토어 예외(복원 30초), 영수증 400 만 버림, 기한 지난 구독은 「복원됨」 아님, 안드로이드 구독 기간 바꿀 때 기존 구독 넘김(`in_app_purchase_android` 직접 의존), 이용 기록 공용 원본 복사·로그아웃/탈퇴 때 비움, 로그인 마무리·계정 삭제 20초 제한, 삭제 창에 「구독은 스토어에서 따로 해지」, 결제창 X·가격 없는 상품/빈 제목/구매 단추 숨김·무료 범위를 화면 이름으로·해지 안내 「설정」, 「N% 열람하면 환불 안 됨」→「환불은 구입한 스토어의 정책」, 듀오 좌우 시스템 여백·경첩(`core/platform.dart avoidDisplayFeatures`, embed.dart builder), 앱이 뒤로 가면 소리·TTS·영상 멈춤, 시작 그림 목록 10초 제한+예외, 원고 받기는 판(해시) 붙은 이름으로(옛 판을 덮지 않음), 진도 탭의 늘 0 인 「회화 턴」·편별 막대 뺌, 앱 안 APK 설치 권한·FileProvider·업데이트 코드 뺌, Gradle 9.3.1·AGP 9.1.1·Kotlin 2.4.0·CI Flutter 3.50.1, 릴리스는 릴리스 키로만, 스토어 데이터 안전 초안에 「로그인 때만 화면 열람 기록」.
- **L0 동네 지도**: L0 200문장을 상황 묶음 17개(`assets/data/sentences/id_l0_bundles.json`)로 나눠 ko 장소 10곳(`assets/data/map_places.json`, 같은 id·좌표, 편의점→구멍가게)에 붙임, `lib/widgets/l0_map.dart`(핀 44pt·이름표 안 겹침). 옛 날짜 진도는 처음 한 번 묶음 진도로 옮김. (빌드 72 는 깃발 때문에 코드 지도, 73 에서 그림 지도.) 열람 화면 목록(usage_catalog) l0 10→17.
- **해당 없음 4**: 종합 이용권 저장(이미 합침), 연속 학습 칩(계산 맞음), 마이크·음성 인식 권한(앱에 없음), DB 이름(ms 가 바꿀 일).
- **남김 7**: 구독 기한 기기 계산(서버가 최종, ko·vi 도 그대로), 이메일 로그인 노출(사용자 결정 11-02), PrivacyInfo.xcprivacy(Xcode 프로젝트 등록 필요), 내려받기 자동 시작·「나중에」도 계속 받기(사용자 결정 11-04), 진행 중 화면 뒤로 가기 확인(PopScope), 복습 플래시카드 평가 저장·새 회화 기록 연결, 워크플로의 디버그 키 설정값(키를 바꾸면 폰 재설치).
- 시뮬레이터 컷은 찍지 않음(위젯 시험으로 결제창·지도 폭 320~1000 확인, 87개 통과). iOS 는 올리지 않음(uk 가 통합 앱으로).

## ★ 세션 닫음(12-10 저녁, 영어 화면 네 곳 확인 뒤) — 최종 빌드 70
- **빌드 69(b397799) https://apps.talkverse.uk/0wFAp/1301, 서버 rev 21** — 언어감각 급 머리 번역·영상 아래 「영상은 한국어로 나옵니다」(ko 아닐 때), 어근·접사·낱말 분석 뜻 줄 `glossTr`, 발음 시트 소리 위치·그림 번호 번역, 모음 그림의 한국어 점·범례·설명은 ko 에서만, 높이 칸 「고/중/저(혀 높이)」 새 열쇠, 영어 「1 episodes」→「1 episode」(`trf`).
- **빌드 70(5cd0749) https://apps.talkverse.uk/0wFAp/1330** — 언어감각 레슨 제목 번역, 「Session 1」·「Reference」 칸 한 줄(FittedBox). 화면 컷 `READY/shots/id/en_check/`(en1~8 + en_check.jpg, 빌드 69 기준).
- **PC 백업 미룸**(NOTICES 14:05 PC 이동) — 빌드 69·70 은 PC 에 없음. iOS 는 여전히 빌드 61 이후 안 올림.
- **남은 것(12-10 18:50 지시로 멈춤)**: 빌드 70 고친 두 곳은 다시 찍지 않음. 모음 그림 제목 「Indonesian vs Korean」은 ko 아닐 때 한국어 점이 없어 제목과 안 맞음 — 한국어 비교 내용은 사용자 결정이라 손대지 않음.

## ★ 세션 닫음(12-10 오후, uk 재점검 뒤) — 지금 상태(최종 빌드 68)
- **uk 재점검(12-10) 결과 고친 것 — 빌드 67(0dfc583) https://apps.talkverse.uk/0wFAp/1243**, PC 백업·`BUILD_DONE.tsv` 끝, 서버 rev 19.
  - 한글 독음(발음 화면 낱말·예시, 대사·L0 독음 줄)·「한국어와 비교」·독음 단추는 **한국어 화면에서만** — 다른 화면 언어에서 독음 키가 같은 글자 낱말 뜻으로 옮겨졌다(아이→Kind·기기→Gerät, ms 알림).
  - 화면 문구와 한국어가 같은 낱말 뜻(puisi 시→o'clock, saya 저→Low, emas 금→Fri, racun 독, terjadi 일어나다 등 89개)은 `pack_content.py` 가 「낱말|뜻」 열쇠로 싣고, 빈도·어근·외래어 화면은 `glossTr(word, ko)` 로 먼저 찾는다.
  - 이용권 창: 열 때 상품이 없으면 그때 받기(`Purchase.requery`, 겹침 막음). 홈 타일 이름은 FittedBox 로 한 줄.
  - 문법·언어감각·글자 설명은 영어로만 된 칸 없음(es·hu 같은 문제 없음), 뜻풀이 20개 언어 빈 것 없음. 남은 「번역 없음」 화면 문구는 디버그 줄·한글 독음·한국어 화면 전용 이름(역할 낱말)뿐.
- **이어서 빌드 68(3ecc3fa) https://apps.talkverse.uk/0wFAp/1252, 서버 rev 20**: 커리큘럼 단계 설명 4줄을 20개 언어로(extract_ui 가 `assets/curriculum_*.json` 도 읽음, NOTICES 10:55), 발음 화면 예시 뜻은 `glossTr` + `data/i18n/gloss_extra.json`(jam 시·xenon 제논·saya 나 — 뜻풀이 원본에 없는 낱말|뜻은 여기에 더한다).
- 아래 「12-10 세션 닫음」 내용(화면 리뷰 통과·iOS 는 빌드 61 이후 안 올림·커밋 안 된 8개 파일·다시 여는 법)은 그대로 유효.

## 세션 닫음(12-10, uk 전달 — 사용자 「화면 리뷰가 끝난 세션은 일단 닫기」) — 지금 상태
- **화면 리뷰 통과**(uk 2차, `~/talkverse/READY/shots/id/REVIEW.md`). 화면 39장·README·sheet_1~4 는 `READY/shots/id/`. 점검표 `READY/id.md`.
- **최종 빌드 66**(ccf9a85) https://apps.talkverse.uk/0wFAp/1212 — PC 백업 `D:\OneDrive\app project\talkverse-id\` 끝, `BUILD_DONE.tsv` 기록. **iOS(TestFlight)는 빌드 61 이후 안 올림** — 다시 열면 먼저 올릴지 확인(메모리 「iOS·안드 함께 배포」).
- **서버 원고 rev 18**(화면 문구 20개 + 뜻풀이 20개 전부). 서버 올리기는 묻지 않고 한다(12-08 사용자).
- **번역**: 화면 문구 872문장·틀 42 × 20언어(빈 것은 디버그 줄·한글 독음·한국어 전용 이름뿐), 뜻풀이 6,673문장 × 20언어. 원어민 검수 없음(라오어 문법 설명은 직역투라고 담당이 알림).
- **남은 작은 것**: ① 커밋 안 된 파일 8개(`analysis_options.yaml`·`android/gradle.properties`·`ios/Flutter/*.xcconfig`·장면 그림 프롬프트 4개)는 이 세션 전부터 있던 것 — 손대지 않음. ② 새 회화 126편 음성(`~/talkverse/train/moss_pending/id.tsv`)·장면 그림·커리큘럼 단계 넣기는 그대로 대기. ③ 이용권 값은 스토어 연결 전이라 화면에서 「—」.
- **다시 열면**: `~/logs/rc/start_id_lab.sh`. 먼저 `~/talkverse/CHANGES.md`·`NOTICES.md` → 이 파일. 빌드 산출물(`build/`·`.dart_tool/`)은 닫으며 지웠으니 처음에 `flutter pub get`. 시뮬레이터는 줄 서기(`~/talkverse/READY/shots/wait_turn.sh id`, 끝나면 `… id done`), 찍기 도구는 `--display=1`, 영어 홈 한 장은 `integration_test/en_home_shot_test.dart`.

## 12-10 화면 찍기·uk 리뷰 1차(빌드 61~66)
- 화면 39장 `~/talkverse/READY/shots/id/`(README·sheet_1~4), uk 리뷰 `REVIEW.md` 9가지 모두 고침(81dbfb6, 빌드 65). 찍으며 더 찾아 고친 것: 단어 칸·진행 카드 넘침, 빠졌던 화면 문구 8개, 편 제목·힌트 번역, 언어 바꾸면 내려받기 화면 재등장(SyncScreen.passed), 아래 탭 이름 번역·「1 day」(빌드 66 https://apps.talkverse.uk/0wFAp/1212). 서버 rev 18.
- 찍기 도구: `pane_shots.py` 는 `--display=1`(iPhone Duo 화면 둘). 시트 만들기 = 스크래치 `mk_shots.py`(PIL 은 `~/.venvs/img/bin/python`).
- 남은 것: 탭 이름·「1 day」 실제 화면 확인 컷(다음 찍기), iOS TestFlight 는 빌드 61 이후 안 올림.

## 12-08 한 일과 남은 일(uk 공지 12-04·12-08)
- **공용 메뉴 번역표 적용 끝**(5a17115 · a7a8b51): `python3 tools/i18n/apply_menu.py --write` → `pack_ui.py`. 기록 `~/talkverse/MENU_DONE.tsv`.
- **뜻풀이 번역 20개 언어 끝**(Sonnet 담당, 한 번에 2개): 언어마다 6,673문장, 검사 20묶음 통과. 원어민 검수는 없음 — 라오어 문법 설명 줄은 직역투라고 담당이 알림. 새 회화 2,489문장은 `content_chunks/dialogues_5..10.json`. 지침 `data/i18n/TRANSLATE_CONTENT_BRIEF.md`(11·12번 추가).
- **빌드 60(92bc759) https://apps.talkverse.uk/0wFAp/1042**, PC 백업 끝. `BUILD_DONE.tsv`·`TR_DONE.tsv` 에 적고 uk 에 알림. 평생 이용권 값 65,000원(정가 92,900원)으로 바꿈.
- **서버 원고 rev 15**(10fac66): 화면 문구 20개 + 뜻풀이 20개 전부. **서버 올리기는 이제 묻지 않고 한다**(12-08 사용자 「서버올리는건 무조건 허용」) — 위 12-03 「한 번 것」 문장은 옛 기록.
- **리뷰 점검표** `~/talkverse/READY/id.md` 씀.
- **화면 찍기**: `integration_test/review_shots_test.dart`(한국어 02~30 · 영어 31~38). 시뮬레이터는 줄 서기 — `~/talkverse/READY/shots/wait_turn.sh id`(잡으면 종료 0) → `python3 tools/pane_shots.py <UDID> <폴더> integration_test/review_shots_test.dart` → 시뮬레이터 끄고 `wait_turn.sh id done`. 결과는 `~/talkverse/READY/shots/id/` 에 `NN_<화면>_<언어>.jpg`(긴 변 1600 이하) · `sheet_N.jpg` · `README.md`, 커밋하지 않음. 이 폴더가 없으면 아직 못 찍은 것.

## 세션 닫음(12-03 밤, 허브 전달) — 다음 세션이 할 일
1. **서버 원고**: 사용자 허락(「서버 당연히 올려야지」)으로 `python3 tools/script_publish.py --publish` 를 돌렸다(바뀜 78 · 새로 147: 새 회화 126편, 무료 표시, 글쓴이 표시, 화면 문구 묶음 20개, 영어 뜻풀이). 끝났는지는 `git log -1 -- assets/data/script_rev.json` 과 `curl -s https://auth.talkverse.uk/art/script/id/index.json | head -c 200` 의 rev 로 확인 — → **끝남: 서버 rev 13, 커밋함.** 이 허락은 이 한 번 것 — 다음에 올릴 때는 다시 묻는다.
2. **화면 문구 다시 옮기기**(멈춤 중): en · ja 끝, 나머지 18개 언어는 Fable 한도(12-08 09:00)가 풀리고 사용자가 다시 시작하라고 하면 zh-Hant · es 부터(아래 「화면 문구 전부 다시 옮기기」).
3. **음성**: 새 회화 1,492줄 × 남·여는 `~/talkverse/train/moss_pending/id.tsv` 에 표시만. 사용자가 말하면 uk 가 한 번에 돌린다.
4. 뜻풀이 번역 나머지 19개 언어(나중에 Sonnet), 새 회화 장면 그림·커리큘럼 단계 넣기, 사용자에게 물어 둔 것(L0 과정 다시 만들기 · 새 화면들 · 한국이 드러나는 대사 · 옛 이야기 무료 여부 · iOS)은 아래 기록 참고.
- 마지막 빌드 58(6bd9806) https://apps.talkverse.uk/0wFAp/944. 닫으면서 build/ · .dart_tool/ · 세션 스크래치를 지움(다음에 `flutter pub get` 한 번).

## 새 회화 126편 앱 반영(12-03 밤, uk 전달 — 사용자 「회화만 쓰고 마무리하라고 해」)
- 확정본 → 앱 편 파일: `python3 tools/dialogue/to_app_id.py`(→ `assets/data/dialogues/R1·R2·R3/<주제>/l?_NN.json`) → `~/.venvs/id-corpus/bin/python tools/add_lemmas.py` → `python3 tools/free_mark_id.py` → `python3 tools/usage_catalog_id.py`. 구간 L1·L2·L3 = 앱 안쪽 키 R1·R2·R3, 주제는 묶음 이름에서 정함(L2 는 전부 love). 독음은 규칙 변환.
- 회화는 이제 201편(R0 14 · R1 74 · R2 56 · R3 56 · R4 1). 무료 R1 37/74(새 l1_01~22 추가), R2·R3 다섯 편씩 그대로. 화면 목록 226개(무료 82 · 이용권 144) — `tool/usage_catalog.json` 은 uk 가 서버에 올린다(알리지 않았음 — 멈춤 중 보고 금지).
- 음성: 새 편은 녹음 없음 → 기기 음성으로 나옴. 만들 줄 2,984개(1,492줄 × 남·여)를 `~/talkverse/train/moss_pending/id.tsv` 에 표시만 함(사용자 「며칠 뒤 한번에」).
- 장면 그림 없음(그림 작업 멈춤). 커리큘럼 단계에는 아직 안 넣음(서버 커리큘럼은 옛 편 id).
- **서버 원고에는 못 올림** — `script_publish.py --publish` 가 이 세션 권한에서 막혀 사용자 허락 대기. 새 편은 빌드 안에 들어 있어 앱에서는 보인다.
- 「멈춤」은 메뉴 다시 옮기기·음성·번역에 그대로 적용.
- **빌드 58(6bd9806) Zealot https://apps.talkverse.uk/0wFAp/944**, PC 백업 끝. `~/talkverse/CONV_DONE.tsv`·`BUILD_DONE.tsv` 에 적음. 진행률 아티팩트 맨 위 두 줄(회화·빌드)은 `progress_id.py` 의 TOP_CONV·TOP_BUILD — 바뀌면 고쳐 다시 올린다. 사용자 알림(Push)은 보내지 않는다.

## 멈춤(12-03 밤, uk 전달 — 사용자 「언어세션에 지금 하던 작업 다 멈추고」)
- 모든 작업을 멈추고 다음 지시를 기다린다. 새 작업·하위 에이전트·빌드·올리기를 시작하지 않는다. uk 에 보고도 보내지 않는다.
- 멈춘 자리: 화면 문구 다시 옮기기 — **en · ja 끝(d77fed2, 묶음까지 바꿈, 빌드는 안 올림 — 마지막 Zealot 빌드는 57)**. zh-Hant · es 는 돌던 담당이 Fable 사용량 한도(429, 12월 8일 09:00 풀림)로 끊김 — `data/i18n/out2/` 에 결과 파일 없음, 나눠 쓰던 것은 세션 임시 폴더에만 있어 다시 시킬 때 처음부터일 수 있다. 나머지 16개 언어는 시작 전.
- 다시 시작하라는 말이 오면: 아래 「화면 문구 전부 다시 옮기기」 차례대로(zh-Hant · es 부터), 지침은 `data/i18n/TRANSLATE_BRIEF.md`(「한국어에 견준 설명」 구역 추가됨). Fable 한도가 안 풀렸으면 어느 모델로 할지 사용자에게 묻는다.
- 뒤에서 도는 것 없음(음성·빌드·올리기·크롬 없음).

## 화면 문구 전부 다시 옮기기(12-03 밤, 진행 중 — uk 전달 사용자 「메뉴전부다시」)
- 화면 문구 881개(문장 839 · 틀 42)를 20개 언어 모두 Fable 로 다시 옮긴다. 한 번에 2개 언어. 원문 `data/i18n/todo/full.json`, 짧은 낱말 쓰임 `todo/hints.json`, 지침 `TRANSLATE_BRIEF.md`, 결과 `data/i18n/out2/<코드>.json`, 검사 `python3 tools/i18n/check_out.py <코드> full`.
- 받은 뒤: `python3 tools/i18n/merge_full.py` → `python3 tools/i18n/pack_ui.py` → 테스트 → 커밋(빌드). `data/i18n/fix.json` 은 다시 옮긴 언어에서는 지운다(옛 오역 바로잡기라 새 번역을 덮으면 안 됨).
- 차례: en · ja → zh-Hant · es → th · vi → ms · fil → my · km → lo · hi → uz · kk → mn · pt → de · fr → it · nl. **끝난 언어는 out2 에 파일이 있고 검사가 통과하는 것.** 한도(429)에 걸리면 한 시간 뒤 끊긴 담당에게 이어서 시킨다.
- 뜻풀이는 그대로(나중에 Sonnet). 끝나면 uk 에 「메뉴 다시 옮김 — 881문구 × 20」.

## 글쓴이 표시(12-03 밤, uk 전달 — 사용자 「클로드로만 쓴건 표시하라고」)
- 자료 파일 맨 위 `written_by`: c = 밑글 그대로 · cg = 밑글 + 바꿔쓰기 모델 · x = 다른 모델이 쓴 옛 회화 · h = 사람 · ? = 기록 없음. 앱은 이 칸을 읽지 않는다(화면·공개 페이지에 드러내지 않음).
- 앱 회화 75편 x(기록 `data/review/script_meta/`) · 새 회화 확정 121편 c, 5편 cg · L0 문장 200개 c · 언어감각 예문 100문장과 옛 이야기 2편은 ?(누가 썼는지 적힌 기록이 없음 — 추측하지 않음).
- 편 목록 `~/talkverse/train/written_by/id.tsv`(저장소 밖). 새 편을 쓰면 `build_final_id.py` 가 표시를 넣고, 목록은 손으로 다시 만든다.

## 새 회화 밑글 확정(12-03 밤)
- 사용자 「젬마를 돌리지 말고 우리걸로 그냥 써」(uk 전달) — 바꿔쓰기를 그만두고 밑글이 본문. 126편 전부 `data/dialogue_new/final/`(l1 44 · l2 39 · l3 43). 앞 5편은 이미 바꿔쓰기를 거친 것 그대로, 나머지 121편은 다시 읽어 2줄 고침(l1_06·l1_14)·뜻풀이 1줄(l3_43)·L3 뜻풀이의 한글 이름을 로마자로. `build_final_id.py` 는 결정 파일이 없으면 밑글 그대로(src base), `c` = 밑글을 고침.
- 커버률(확정본): L0 100 · L1 98.1 · L2 99.8 · L3 100%(`coverage_new_id.py` 는 이제 final 을 읽음). 앱·서버·음성에는 넣지 않음 — 사용자 리뷰 뒤.
- `paraphrase_id.py`·`para/`·PAUSE 는 더 쓰지 않는다.

# HANDOFF — talkverse-id (인도네시아어유니버스) · 2026-11-09

다음 세션은 `~/talkverse/CHANGES.md` → `VI_STANDARD.md` → 이 파일 → `docs/STATUS.md` 순서로 읽는다. 저장소 `CLAUDE.md` 는 2026-12-03 사용자 지시로 지웠고 새로 만들지 않는다 — 운영 사실은 바로 아래.

## 화면 언어(설명 언어) 고르기 — 진행 중(12-03, uk 공지 · vi d0b2495 를 베낌)

- 앱: `lib/core/ui_lang.dart`(목록 21개 = 한국어 + 번역 20개, 가르치는 말 id 는 빼고 vi 를 넣음) · `lib/core/tr_text.dart`(material Text 를 가리는 Text, 화면 파일 39개가 `hide Text` 로 씀) · `lib/core/l10n.dart` 의 `tr`/`trf` 도 같은 표를 봄 · `lib/screens/ui_lang_select_screen.dart`. 이 앱은 로그인 없이 시작하므로 **처음 켤 때** 고르고(embed.dart `_FirstLang`), 프로필 → 설정 「화면 언어」에서 바꿈. **번역 묶음이 있는 언어만 목록에 보임**(`UiLang.available`).
- 번역 흐름: `tools/i18n/extract_ui.py`(문장 839 · 틀 42 → `data/i18n/ui_src.json`) → 담당이 `data/i18n/TRANSLATE_BRIEF.md` 대로 `data/i18n/out/<코드>.json`(번호순 목록, 스스로 검사 `tools/i18n/check_out.py <코드>`) → `python3 tools/i18n/merge_out.py ~/talkverse/vi/data/i18n/tr`(원문이 같은 약 220문장은 vi 번역을 씀) → `python3 tools/i18n/pack_ui.py` → `assets/data/i18n/<코드>.json`.
- 번역 20개 언어 모두 끝(12-03): 문장 717~742/839 · 틀 27/42(베트남어는 전부 새로 옮김). 묶음 `assets/data/i18n/<코드>.json` 20개.
- 빈 값(언어마다 100~125개)은 한글로 적은 발음 표기·개발 기록 문구 — 한국어 그대로 나온다. 「글자와 발음」 화면의 한글 독음 칸을 번역 언어에서 어떻게 보일지는 미정.
- 서버 원고로는 아직 안 올림(`script_publish --publish` 사용자 허락 대기).
- ② 학습 자료 뜻풀이: `tools/i18n/extract_content.py`(4,184문장 → `data/i18n/content_src/`, 14묶음 `content_chunks/`) → 담당이 `data/i18n/TRANSLATE_CONTENT_BRIEF.md` 대로 `data/i18n/content_out/<코드>/<묶음>.json`(번호순, 검사 `tools/i18n/check_content.py <코드> <묶음>`) → `python3 tools/i18n/pack_content.py` → `assets/data/i18n_content/<코드>.json`(vi 와 달리 앱 안에 넣음 — 서버 올리기가 막혀 있어서; 서버 원고 대상에도 들어 있음). **영어 끝(문장 4,096 · 이름 틀 3, 빈 값 0)**, 나머지 19개 언어는 uk 가 차례를 주면(번역 담당 동시에 2개까지).
- 12-03 저녁 사용자 지시(vi 전달): 화면 문구는 Fable 로, 뜻풀이는 Sonnet 으로 **나중에**. id 는 그 전에 받은 지시(값싼 모델 먼저)대로 화면 문구 20개 언어와 영어 뜻풀이를 이미 옮겨 넣었다 — Fable 로 다시 옮길지는 사용자에게 물어 둠. 뜻풀이 나머지 19개 언어는 시작하지 않는다.
- 번역 언어에서는 한글만으로 된 글(한글 독음)을 그리지 않는다(`UiLang.show`), 고른 언어의 뜻풀이가 없으면 영어 뜻풀이가 나온다. 요일 줄임은 `UiLang.weekdays`, 한 글자 오역 바로잡기는 `data/i18n/fix.json`.
- 번역 담당이 번호를 밀려 쓰는 일이 있었다(스스로 고침) — 받으면 로마자 낱말이 원문·번역에 같이 있는지로 짝을 한 번 확인할 것.

## 무료 범위·L0 통합(12-03, uk 공지)

- **무료 범위**: 회화는 편 파일의 `"free": true` 만 본다(`dialogueLocked`, lib/widgets/lock.dart). 목록 = `data/review/free_episodes_id.json`(왕초보 14편 전부 · L1 30편 중 15편 · L2 5 · L3 5 · L4 1편뿐이라 1) → `python3 tools/free_mark_id.py` 로 편 파일에 표시. 옛 이야기(L1 묶음)와 커리큘럼 1단계는 그대로 무료 — uk 에 물어 둠. 화면 목록 100개 = 무료 60 · 유료 40(`tool/usage_catalog.json`).
- **서버 원고에는 아직 안 올렸다**: `python3 tools/script_publish.py --publish` 가 세션 권한에서 막힘 → 사용자가 실행하거나 허락해야 함. 그 전까지 무료 표시는 새 빌드 묶음에만 있고, 옛 빌드는 옛 규칙(1단계 전부 무료)대로다. 올린 뒤 `assets/data/script_rev.json` 을 커밋할 것.
- **L0 통합**: 화면 표기 L0·L1·L2·L3(절벽 단어 단추·앱 소개 구간표·학습 메뉴). 내부 키 R1~R5 와 기록은 그대로(R1·R2 = L0). 앱 구간 경계(139·249·523·2000)는 옛 계산 그대로이고 L4 는 앱에 아직 없음 — 새 경계(128·390·875·1,062·1,330)로 바꾸는 일은 단원·기록이 걸려 따로.
- 진행률 아티팩트는 L0 하나로 다시 게시함(12-03). 남음: `tools/freq/cliff_report_id.py` 안쪽 이름(NAMES)과 절벽 페이지 틀 — 진행률 도구가 앞 두 줄을 합쳐 보이므로 화면에는 안 나옴.

## vi 한 주 체크리스트 대조(12-03, `~/talkverse/vi/docs/WEEK_CHECKLIST_20261203.md`)

넣은 것(12-03): 1-2 세션 번호를 원고 차례로 · 1-8 언어감각 영상을 서버 자리 `video/id/sense_L<n>.mp4`(원고 `video` 가 먼저)에서 찾고 주소에 파일 지문 · 1-3 원고 올리기 도구 대상 폴더를 vi 와 같게(없는 폴더는 지나감).
이미 있던 것: 1-1 회화 원고 · 1-6 커리큘럼 · 1-7 음성 목록 · 1-9 그림 목록 · 1-10 환불 기준 · 2-10 결제 화면 한 줄 · 2-11 열람 기록(v2 키) · 3-2 언어교류앱 · 3-8·3-9 새 회화(진행 중).
없는 것(사용자 답을 기다림 — 알림으로 물음):
- 1-3 절벽 단어·접사 자료는 앱 묶음(csv·json → 기기 DB)에서만 읽음. 서버로 바꾸려면 읽는 길을 고쳐야 함. 종결사·기능어·지도 장소 자료는 인도네시아어 앱에 아예 없음.
- 1-4·2-12 OPI·OPIc 메뉴(사용자가 넣을지 정함) · 1-5 주제 묶음 표(지금 8개가 코드에 박힘).
- 2-3 L0 과정 12문장 묶음·새 단어·문법 한 장·지도 핀(지금 20문장씩 10일) · 2-4 회화 앞 새 단어 · 2-5 문법 한 장 · 2-6 누적 단어 포함 · 2-7 문장 말하기 건너뛰기 · 2-8 달성률 탭·배지 20개 · 2-13 부록 · 2-14 글자와 발음 새 화면.
- 3-1 한국이 드러나는 대사: 공개 회화 3편(r1_travel_a4 · r3_study_a2 · r3_travel_a1), 언어감각 예문 2문장, 옛 이야기 L1 10곳 — 고치면 그 줄 음성도 다시 만들어야 함.
- 언어감각 영상은 인도네시아어 것이 서버에 아직 없음(자리만 만듦).

## 운영 사실(옛 CLAUDE.md 에서 옮김, 2026-12-03)
- **서명**: 폰에 깔린 앱과 같은 키만 쓴다. SHA-1 `9C:C4:BC:93:26:38:BE:43:A3:98:2D:F2:0B:71:C4:75:02:88:47:6B`. **새 키스토어를 만들지 않는다**(서명이 바뀌면 앱을 지워야 하고 학습 기록이 사라짐). 로컬 = `android/key.properties` + `android/app/signing-key.jks`(커밋 금지, 지우거나 덮어쓰지 말 것). 맥미니의 `~/.android/debug.keystore` 는 다른 키라 복사해 쓰지 않는다. Doppler `keys/prd`: `SIGNKEY_TALKVERSE_TR_ANDROID_APP_SIGNING_KEY_JKS`·`SIGNKEY_TALKVERSE_VI_ANDROID_KEY_PROPERTIES`(내용이 같은 파일은 한 이름, 찾기 `SIGNKEY_INDEX`). CI 는 리포 시크릿 `ANDROID_DEBUG_KEYSTORE_BASE64` 를 복원해 서명 — 워크플로의 `Restore signing key` 단계와 `build.gradle.kts` release 서명을 바꾸지 않는다. 확인 `apksigner verify --print-certs <apk> | grep SHA-1`.
- **배포**: `main` 푸시 → GitHub Actions(`.github/workflows/release.yml`)가 서명 APK·`latest.json` 을 `latest` 릴리스에 올림. 빌드 번호 = 워크플로 실행 번호, `pubspec.yaml` 은 `0.1.0+1` 그대로. `**.md` 만 고친 푸시·`[skip ci]` 는 빌드 안 함. 앱 안 「앱 업데이트」가 이 릴리스를 받는다(공개 저장소여야 함).
- **Zealot**: 앱이름 **인도네시아어유니버스**(고정). CI APK 만 올린다 — `gh run watch -R talkverselab/talkverse-id <run id>` → `bash tools/zealot_push.sh "<변경 한 줄>"`. 로컬 빌드는 올리지 않는다. PC 백업도 같은 APK(`pc:D:/OneDrive/app project/talkverse-id/talkverse-id-latest.apk` + `BUILD.txt`).
- **폰에 케이블로 설치**: `adb -s <기기> install --user 0 -r <apk>` — `--user 0` 을 빼면 듀얼 메신저 프로필에도 깔려 아이콘이 둘이 된다.
- **iOS**: `bash tools/ios_release.sh`(번들 ID `com.talkverse.indoUniverse`, 팀 `QP8QRMA9CC`, 빌드 번호 = KST `yymmddHHMM`). 지금 단독 iOS 빌드는 멈춤.
- **아이콘**: `~/.venvs/img/bin/python tools/make_icon.py ID`. `flutter_launcher_icons` 는 쓰지 않는다.
- **로그인·결제**: client_id `id`, 딥링크 `talkverse.id://auth`, 이용권 lang `id`(상품 iOS `com.talkverse.indoUniverse.lifetime` / Android `lang_id`). 안내서 `~/talkverse/TALKVERSE_ID_APP_GUIDE.md`. `flutter_secure_storage` 는 10.x 유지.
- **서버 원고**: `python3 tools/script_publish.py --publish`(R2 `script/id`, rev 를 올림).
- **공개 저장소**: 자막·말뭉치 제공처, 책 이름·쪽수, 드라마·영화 제목, 저작권 있는 원문을 코드·에셋·문서·파일명·화면 문구 어디에도 남기지 않는다. 문장은 자체 제작, 통계만 쓴다.

## 2026-12-03 — 새 회화 126편 밑글 + 젬마 바꿔 말하기(진행 중, 저장만)
- uk 전달(사용자 uk·th 창): 모자란 회화는 Claude 가 밑글을 쓰고 → GB10 젬마(`gemma4:31b-it-qat`)가 줄마다 바꿔 말한 문장 2개 → Claude 검토 → **본문은 젬마 문장**(조금 고침 가능, 버릴 변형은 Claude 가 살려 확정하고 다시 보내지 않음, 쓸 변형이 없는 줄만 밑글) → **저장소에 커밋만**. 앱 자료·서버 원고·리뷰 페이지·음성에는 넣지 않는다(쓰임새는 사용자가 다음에 정함).
- 자리: `data/dialogue_new/ep/`(밑글 126편: L1 44 · L2 39 · L3 43) · `para/`(젬마 답 그대로) · `review/`(줄마다 [출처 g·f·b, 본문, 한국어]) · `final/`(확정본, 줄마다 `src`·`base`) · `coverage.json`.
- 도구 `tools/dialogue/`: `check_new_id.py`(밑글 검사) · `paraphrase_id.py --wait`(한 편씩 젬마, 멈춤 = `data/dialogue_new/PAUSE`) · `build_final_id.py`(검토 결정 → 확정본) · `coverage_new_id.py --missing`(기본형으로 구간 커버률, `~/.venvs/id-corpus/bin/python`).
- 밑글 기준 커버률: L0 100 · L1 98.1 · L2 99.8 · L3 100%(안 나온 낱말 si·nya·dah·meni·pa·ra). 확정본으로 다시 세어야 함 — 젬마가 구간 낱말을 바꾸면 그 변형을 고쳐 낱말을 되살린다.
- **젬마 차례**: 12-03 uk 가 줄을 세움(vi → 소수언어 → th → ja → ko → zh → **id**). `PAUSE` 를 만들어 멈춰 둠 — uk 「젬마 시작」을 받으면 `rm data/dialogue_new/PAUSE` 후 `nohup python3 tools/dialogue/paraphrase_id.py --wait >> data/dialogue_new/para.log &`. 한 편 8~9분, 다 받으면 uk 에 「젬마 끝」.
- 끝나면: 확정본 커버률을 다시 세고 진행률 아티팩트(`tools/review/progress_id.py` 의 NEW·커버률 표)를 고쳐 같은 주소에 올림 → uk 에 「구간별 커버률 · 편 수 · 아티팩트 주소」.

## 2026-12-03 — 회화 프롬프트를 섀도잉 기준으로 처음부터 새로 씀
- 전자책 세션 전달(사용자 지시): 섀도잉 학습서의 구성·방식(듣기 → 읽기 → 보며 따라 말하기 → 안 보고 따라 말하기 → 녹음)을 기준으로 대화 프롬프트를 새로 쓴다. 옛 프롬프트는 지움. 책 본문은 싣지 않는다(참고 자료 위치는 세션 메모리).
- 새 것: `tools/dialogue/prompt_rules_id.md`(방 규칙) · `tools/dialogue/episodes_id.json`(110편: L1 40 · L2 30 · L3 40) · `tools/dialogue/make_prompts_id.py` → `data/review/prompts/<편id>.md` · `data/freq/level_words_id.json`. 설명 `docs/DIALOGUE.md` §9.
- 지운 것: `tools/grok_rewrite_id.py`, `tools/grok/rewrite_grok_id.md`, `tools/grok/rewrite_run.sh`, `data/review/rewrite/*_prompt.md`, `data/review/grok/skel/`. 받은 답(`*_grok.md`, `grok/out/`)은 옛 편 기록이라 남김.
- **아직 안 한 것**: 프롬프트를 보내 회화를 쓰는 일(Grok 정지 중 — 사용자가 풀 때), 보내는 도구(`tools/grok/grok_text.py` 로 새로 짬), 답을 편 JSON 으로 넣는 도구, 앱의 섀도잉 화면. 상황 110개와 규칙은 이 세션 초안 — 사용자 리뷰 전.

## 2026-12-03 — 출시국 43개국 — `~/talkverse/LAUNCH_COUNTRIES.md`
- uk 전달(사용자 12-02 확정): 첫 출시는 한국 1개국, 중국 본토 제외, 스토어 등록 때 이 43개국만, 인도는 현지 가격. 스토어 설명문·등록 문서의 나라는 이 목록대로.
- 인도네시아어에 걸리는 점: 인도네시아가 출시국에 들어 있음(동남아 11) — 다만 이 앱은 한국어 화자가 인도네시아어를 배우는 앱이라 첫 출시(한국)가 본 시장. 말레이시아·싱가포르·브루나이·동티모르도 목록에 있음.

## 2026-12-03 — L0 200문장 녹음 끝
- `PREFIX=l0_ TTS_TRIES=2 zsh tools/tts/dawn_id.sh`(편 `l0_day01`~`10`, 편은 `python3 tools/tts/l0_ep.py` 로 만듦). 남·여 400줄 전부 서버에 올림, 군말로 뺀 줄 0.
- 받아쓰기 미달 2조각(가장 나은 판 올림): `l0_day03` 4번 「Enggak, ah.」 남·여 — 짧은 구어라 받아쓰기가 약함. 들어 보고 이상하면 문장을 바꾸거나 그 줄만 다시.
- L0 문장을 고치면 `l0_ep.py` → 그 날 편을 `~/tts_work/id/done.txt` 에서 지우고 다시 돌린다(3090 순서는 uk 신호).

## 2026-12-03 — 회화 시험(OPI·OPIc) 메뉴: 규격만 받음, 만들지 않음
- uk 전달(사용자 uk 창): 인도네시아어도 OPI 메뉴를 넣으면 일본어·중국어 프로+시험과 같은 가격(`~/talkverse/PRICING.md`). 상품 ID `lang_id_exam_1m/_3m/_1y`, 화면 이름 「프로+OPI」.
- 잠금: OPI 메뉴는 권한 응답의 exam 값이 있어야 열림. 열람 목록에서 OPI 화면은 tier exam.
- **넣을지·언제 넣을지는 사용자가 id 창에서 정한다 — 그 전에는 만들지 않는다.** 넣게 되면 uk 에 한 줄.
- 음성학 자료(문법 세션): `~/talkverse/grammar-anim/phon/`(읽기만). 인도네시아어 음소 목록은 검수 전.

## 지금 배포된 것
- 아래 「마지막 배포」 참고. 매번 **Zealot + TestFlight 를 함께** 올리고 둘 다 보고(사용자 지시 2026-11-07).
- 순서: 커밋·푸시 → `gh run watch -R talkverselab/talkverse-id <id>` → `bash tools/zealot_push.sh "<한 줄>"` → `bash tools/ios_release.sh`(백그라운드, 병행 가능) → CI APK 를 `pc:D:/OneDrive/app project/talkverse-id/talkverse-id-latest.apk` + `BUILD.txt` → 잡음 되돌리기(`analysis_options.yaml`·`ios/Runner.xcodeproj/project.pbxproj`·`Runner.xcscheme`·`contents.xcworkspacedata`).
- 마지막 배포(07673fb, 통합 앱 연결 준비): **TestFlight 2611091207 업로드 완료**. 안드로이드 CI 25 는 돌던 중 이 세션의 대기 작업이 메모리 부족으로 멈춰 **Zealot 업로드·PC 백업을 아직 안 했다** → CI 25 가 성공했으면 `bash tools/zealot_push.sh "통합 앱 연결 준비"` 와 PC 백업부터. 그 전 Zealot 은 빌드 24(https://apps.talkverse.uk/0wFAp/394).

## 이번 주에 들어간 것(2026-11-07 ~ 09)
1. **회화 음성 받기·재생**(`content_sync`·`dialogue_audio`·`Dialogue.view()`) — `/art/id/audio/manifest` 에 줄이 올라오면 재빌드 없이 다음 시작 때 받는다. 지금 D1 `audio_lines`(lang id)는 **비어 있다**.
2. **음성 도구** `tools/tts/`(일본어·한국어 이식), 감정 계획 자동 생성 `make_plan.py`(회화 파일의 `emotion`·`segs` → `data/tts/plan/`), 후처리 `pack.py --post N`.
3. **알파벳과 발음**(학습 → 기초 첫 줄) — 모음 6·자음 21·겹글자 5·이중모음 4·끝소리 8. 조음 그림은 **임시**(출시 전 Grok 그림으로 교체, 출처 표기 넣지 않기 — 사용자 지시).
4. **확정 가격표 이용권**(`~/talkverse/PRICING.md`) — 1개월·3개월·1년·평생, 종합 1년·평생. 출시 때 잠금 없음. 상품 목록 `docs/STORE_PRODUCTS.md`(등록은 사용자).
5. **스토어 차별화 문안** `docs/store/listing.md`(첫 줄·전용 도구·실측 숫자·심사 메모 문단·스크린샷 순서), 심사 메모 `docs/store/review_notes.md`.
6. **통합 앱(Talkverse) 연결 준비** 07673fb — `lib/embed.dart`(embedInit·embedApp), `lib/core/embed_env.dart`(assetPath·dataDir), `lib/core/prefs.dart`(설정 키 `id_` 접두, 단독 앱 옛 키 1회 이전), clientId 통합=talkverse, 결제 스트림 분리(`Purchase.ownStream`·`onPurchaseUpdates`), 프로필 「다른 언어 배우기」. 통합 앱 자체는 uk 가 연결 — **여기서 고치거나 빌드하지 않는다**.

## 기다리는 결정·신호
- **음성 후처리 단계**: 사용자가 MOSS 를 골랐고 후처리 1·2·3 단계 비교판을 리뷰 페이지(`r3_work_b1`, https://talkverse.uk/talkverse/review/id/)에 올렸다. 단계를 고르면 → 그 판을 D1 에 넣고(`pack.py … --post N --upload`), **전편은 uk 가 PC 순서를 준 뒤**(「지금 시작」 → 끝나면 「GPU 끝」·「REVIEW_id 갱신」). 전편 전에 R1 30편에 감정 열을 채우고 `make_plan.py`.
- **장면 다시 그리기 진행(2026-11-10 00:30, 사용자 「대기」 지시로 멈춤)**: `tools/grok_scenes_room.py`(모델 「빠른」 — 사용자 지시, 한 방·편 첫 컷만 파일·시트 첨부, 이후 「<편> 컷 k」 한 줄, 컷마다 3분 넘으면 생성 중지). 끝남 = life_a1·study_a4·survival_s2·s3(16장, 기존은 `<편>_<n>.prev.jpg` — 커밋 안 함). **남음** = work_a2·work_a4(`ROOM=<새 방 없으면 생략> python3 tools/grok_scenes_room.py <편.json>…`), life_a1 3번 컷 점원이 여자로 나옴 → 다시. 그다음 검수 → `attach_scenes.py` → `scene_upload.py`, `.prev` 정리. 「전문가」 모드는 시트를 무시한 글자 포스터를 그려 그림에는 쓰지 않는다(실패작 `data/review/scenes/rejected/*_expert_20261109.jpg`).
- **Grok 장면 그림**: 11월 9일 13:30 재개(uk 공지). 다시 그릴 6편 = life_a1·study_a4·survival_s2·s3·work_a2·a4(`docs/STATUS.md`). Grok 은 M4 Chrome `~/chrome-grok-id`(9228), 한 번에 한 작업, 끝나면 Chrome·터널 닫기. **2026-11-09 허브 공지**: 크롬을 켠 뒤 M4 에서 `ssh macmini4 /usr/bin/python3 ~/talkverse-uk/tools/grok_cookie_sync.py 9231 9228` 로 쿠키 동기화(uk 방은 건드리지 않기). 한자 세션은 더 이상 대행하지 않는다 — 직접 처리, 요청 도구는 M6 `~/Hanja/tools/grok_req.py`·`grok_cdp.py` 를 복사해 쓴다. **PC 에서 Grok 쓰기(2026-11-09 헝가리어앱 공지)**: 절차 `~/talkverse/PC_GROK_GUIDE.md` — 포트 등록(`~/talkverse-uk/docs/GROK_CHROME_PORTS.md`) → PC 크롬은 작업 스케줄러(사용자 john)로 → M4 터널 + `grok_cookie_sync.py 9231 <포트>` → 모델 「전문가」 → 첨부는 PC 경로. **Grok 모델은 「전문가」(사용자 지시 2026-11-09)** — 크롬을 켠 뒤 `ssh macmini4 /usr/bin/python3 ~/talkverse-uk/tools/grok_mode.py 9228`(보기만은 `--check`)로 확인·전환. 11-09 확인 때 id 크롬(9228)은 꺼져 있어 못 봤다. **Grok 프롬프트 최소화(사용자 지시 2026-11-09)**: 규칙은 문서에 한 번만 두고, 방 첫 메시지에서 「앞으로 파일 이름 한 줄만 보낸다」고 약속한 뒤 채팅은 한 줄씩만. 그림이 처음과 달라지면 최초 통과 그림을 기준으로 맞춘다(이미 만든 그림은 그대로).
- **CLAUDE.md §2**: 「앱 업데이트」 타일 안내와 「가격 결정 대기」 문구가 옛 내용 — 사용자에게 고칠지 물어 둔 상태(다른 세션 요청만으로는 고치지 않는다).
- 사용자 결정 남음: R5 낱말 1,048개 뜻 없음(인명·영어·민감어 숨길지), 사랑 5편 여성판, 번들 장면 컷 19MB 제거, Play Protect 경고.

- **회화 만들기 규칙(사용자 지시 2026-11-09)**: 새 회화를 만들 때 **줄마다 음성을 고려한 감정 열(`emotion`)** 을 처음부터 넣는다(나중에 `make_plan.py` 가 그대로 씀).

- **회화는 일상이 먼저(사용자 지시 2026-11-09, 원칙 페이지 §9 https://talkverse.uk/talkverse/dialogue-rules/)**: 가게·식당·길·집·학교·직장·약속·전화의 흔한 표현이 중심, **반전·러브·플러팅은 비율 기준대로 그대로 다 넣는다**(11-09 정정 — 「반전을 줄이라」는 취소). 다만 실제 일상 장면과 그 자리의 실제 표현 흐름 속에서 터지게 하고, 일상과 동떨어진 비현실적 설정·판타지로만 가지 않는다.
  - **R1 점검(11-09, 장면·한국어 줄만 읽음) — 고칠 편**: ① `friends_a1` 셀카(「강아지에 백 명」「셀럽 됐어」) → 사진 부탁·찍어 주기 같은 실제 표현 흐름 속에서 반전이 터지게(반전 세기는 유지). ② `love_a4` 영화관(친구 셋이 우연히 다 나타남·「완전 미쳤어」) → 표 사기·좌석 고르기 흐름 속에서 반전·플러팅(세기 유지). ③ `travel_a3` 지름길(늦었는데 기사 집에 들러 밥) → 길 안내·시간 묻기 흐름 속에서 현실에 있을 법한 꼬임으로.
  - 가볍게 다듬을 편(반전은 살리고 일상 표현 보강): `life_a4`(양파 「스무 개 더」), `work_a2`(사장님께 「자기야」·「나 죽었어」), `friends_a2`(이웃이 두드리는데 「더 크게」).
  - 고칠 때 줄마다 감정 열을 넣고, 장면이 바뀌는 편만 그림·Grok 프롬프트를 새로 만든다(나머지는 이미 통과한 그림 유지).

## 2026-12-01 베트남어 기준(VI_STANDARD) 맞춤 — 다음 세션은 여기부터
- 커밋 a35e375. §1 절벽구간 화면 이름 L0A·L0B·L1·L2·L3(`cliffLabel`, word_freq_screen), 내부 키 R1~R5 그대로. 회화 단계는 화면에 왕초보·초보 등 한국어 이름만 나와 바꿀 글자 없음(R 글자가 나오던 커리큘럼 비상 목록만 이름으로).
- §2 언어감각 S1~S10(`senseLabel`). 각주 1곳도 S3 로(원고 rev 9, 서버 확인). §3 무료 S5: 앱 기본값·`assets/curriculum_id.json` rev 4(서버 rev 3 도 5). 결제 화면 문구는 서버 값을 따라감. 「마침 · 다음 회」로 잠긴 급이 열리던 빈틈도 막음.
- §4 열람 기록(`lib/usage_log.dart` 공용 사본, `lib/services/usage.dart`), 내 정보 열람률 칸, 결제 화면 한 줄. 화면 목록 `tool/usage_catalog.json`(90화면: 무료 54·유료 36) — 내용·잠금이 바뀌면 `python3 tools/usage_catalog_id.py` 뒤 uk 에 알림.
- §5 음성 11-29 전편 끝(해당 작업 없음). §6 맞춤 회화 메뉴 숨김이라 해당 없음.
- 남음: §1 끝의 「회화 ↔ 구간 어긋남 재기」(`tools/coverage.py` 는 옛 구간 경계라 고쳐야 함), 회화 단계 옮기기는 사용자 확정 뒤. 전용 iOS 빌드는 계속 멈춤.

## 2026-12-02 저녁 — 계정 바뀜·리뷰 진행 구역·학습자 이름(uk 전달)
- **진행률 아티팩트 새 주소(이 계정): https://claude.ai/artifact/VWgeVWfQQwKk4FRvE16FcA** — 옛 주소 YYq7RLDiWqdKktATDSpFyo 는 옛 계정이라 이 계정에서 못 엶(지우지 않음). 만들기 `~/.venvs/id-corpus/bin/python tools/review/progress_id.py <폴더>/index.html` → publish_files(slug e6e4e280-aada-4b3f-81bd-9f4b69e55b17, 다시 올릴 때 base_version 필요).
- 「새 회화 리뷰 진행」 구역: 새 회화는 아직 0편(Grok 정지) → 「리뷰 페이지 없음 — 초안 0편」, L0 는 리뷰 없이 게시. 새 회화를 쓰면 `progress_id.py` 의 NEW 를 고치고, **편마다 판정·메모 칸(아티팩트 db 저장)이 있는 리뷰 페이지**를 만들어 링크.
- 학습자 이름 전 언어 Alex(남)·Stella(여), 한국 이름·출신 문장 금지: L0 두 문장(s102·s111)을 나라 없이(d7e85ea, 원고 rev 11, 00:30 전), 이름 정하지 않으면 Alex·Stella(72f7def), 프롬프트 규칙(e0d9069). 옛 회화 대사의 Korea 2곳(write_r1_batch4·write_r3_batch1 편)은 사용자 말 있을 때까지 그대로.

## 2026-12-02 밤 — 절벽구간 사용자 확정(이 창): 99 · 128 · 390 · 875 · 1,062 · 1,330
- 사용자: 「2000단어라... 좀 많아 보이는데... 인도네시아어는 접사로 단어를 만들잖아」 → 「어근 1,330개」 선택. L4 를 「L3 뒤 1,200개」로 붙이는 것은 베트남어 전용이라 쓰지 않음(uk 공지).
- 끊는 법(`tools/freq/cliff_report_id.py` levels_vi, POP=2500): L0A·L0B = 전체의 55·60%(99·128, 그대로 — L0 문장 안 바뀜) → 상위 2,500 어근을 모집단으로 L1 = L0 뺀 나머지의 55%(390) → L2·L3·L4 = L1까지 뺀 나머지의 60·70·80%(875·1,062·1,330). 이탈리아어·러시아어와 같은 조건. 전체 누적 94.0%, 지금 회화 낱말의 93.4%.
- 구간 낱말 수 99 · 29 · 262 · 485 · 187 · 268. 옛 회화 75편을 이 구간으로 나누면 L1 5 · L2 29 · L3 0 · L4 41(앱에는 아직 반영 전).
- 아래 「저녁」 항목의 99·128·429·644·1,124·2,324 와 그 앞 값들은 모두 폐기. **앱의 구간·단원·기록 키는 uk 공지 전까지 그대로**(앱 경계는 아직 104·139·249·523).
- 진행률 페이지 다시 올림(같은 주소, 「구간별 특징」 보기 낱말도 새 구간에 맞춤).

## 2026-12-02 저녁 — 절벽구간 다시 계산(사용자 이 창 「절벽구간 지금 안 좋은것 같아」 → 「세 가지 다 고침」)
- 고친 것(`tools/freq/lemma_id.py` VARIANT·EXCLUDE·learn_token): ① 접사·접어·중첩 표지는 낱말 순위에서 뺌 ② 같은 말의 철자 변이를 합침(gak·ngga·enggak → nggak 등) ③ 감탄사·지명·약어·종교 인사·사람 이름·조각·외국어는 「○○로 제외」(목록에는 남김).
- **새 끝 순위(베트남어 방식, 아직 확정 전) 99 · 128 · 429 · 644 · 1,124 · 2,324**(12-01 방식이면 99·128·429·1,124·1,453·2,001). 앞의 85·111·385·585·1,031·2,231 은 폐기.
- 뜻풀이·제외 표 `data/freq/gloss_extra_id.json`(945개: 뜻 약 850, 「제외:이유」 약 95) — 학습 범위 2,324위 안에 뜻 없는 낱말 7개만 남음. 뜻은 Claude 가 단 것(원어민 검수 전).
- L0 낱말이 128개로 바뀌어 L0 문장 19개를 고침(hai·ingin·mbak·oke·pasti·ayah·boleh·baru·memang·sendiri·mungkin·minta·pada·hari·laku·hanya·ikut·dalam·cuma) → 128/128. 원고 rev 12, 00:30 전 커밋.
- 임시 분류 옛 회화 75편: L1 7 · L2 5 · L3 7 · L4 56. 앱 구간·단원·기록 키는 그대로.

## 2026-12-02 L0 「자주 쓰는 문장」 게시(uk 전달 — 사용자 「L0는 리뷰없이 바로 게시, 음성도 바로 반영」)
- 앱: 학습 탭 → 기초 → 「L0 자주 쓰는 문장」(`lib/screens/l0_course_screen.dart`). 200문장, 하루 20문장 × 10일. 2일차부터 맨 위에 누적 복습(플래시카드: 뜻 → 뒤집기 → 「알아요」/「다음에 다시」, 「달성률 보기」로 언제든 끝), 달성률·칭찬만. 무료. 열람 기록 `l0/day<n>`, 화면 목록 100개(무료 64·유료 36).
- 원고: `assets/data/sentences/id_l0_sentences.json`(서버 원고 rev 10 에도 올림 — 새 빌드 없이 고칠 수 있음). **고치는 곳 = `tools/freq/l0_build_id.py` 의 S** → `~/.venvs/id-corpus/bin/python tools/freq/l0_build_id.py` → `python3 tools/script_publish.py --publish`. sid 는 다시 매기지 말 것. 검수용 사본 `data/review/l0/L0_id.json`(day·묶음 포함).
- L0 낱말(원형 1~111위) 111개가 모두 문장에 나옴(100%). 문장 낱말의 약 86%가 L0.
- 스스로 한 번 훑음(뜻·어색한 문장·독음). 원어민·Gemini 검수는 안 거침. 독음은 규칙 변환.
- 음성: 서버 음성 목록(`auth.talkverse.uk/art/id/audio/manifest`)에서 편 id 가 `l0_` 로 시작하는 줄을 **문장 글자**로 찾아 녹음을 틀고, 없으면 기기 TTS(`speakSentence`, dialogue_audio.dart). 녹음은 uk 가 12-02 밤 음성 묶음에 넣음(episode `l0_day<N>`). 문장을 고치면 그 문장은 녹음이 다시 올 때까지 TTS.
- 그림: 그리지 않음 — 사용자가 이 창에서 직접 말할 때까지.

## 2026-12-01 절벽구간 분석 아티팩트(uk 전달 — 분석만, 앱 구간·단원·기록 키는 그대로)
- 아티팩트 https://claude.ai/artifact/YYq7RLDiWqdKktATDSpFyo (비공개 — 다른 사람이 보려면 사용자가 공유). **원형(레마) 기준 끝 순위 L0A 85 · L0B 111 · L1 385 · L2 1,031 · L3 1,345 · L4 1,885**(누적 54.9/59.9/82.0/92.8/94.6/96.4%). 처음 낸 값(103·138·626·2,425·3,347·4,932)은 이름·입말 꼴이 따로 세어진 것이라 폐기.
- **12-02 아티팩트는 언어마다 한 개**(uk 전달): 이 주소가 「인도네시아어 절벽구간과 진행률」 — 진행률 아티팩트를 따로 만들지 않고, 구간 확정 뒤 같은 페이지 앞쪽에 ① 레벨의 뜻과 회화 목표 ② 레벨별 낱말 목표를 더한다. **회화별(편마다·묶음별) 커버율은 넣지 않는다**(사용자 12-02 「회화별 절벽구간 낱말 커버율은 삭제」) — 차례 ① ② ③ 절벽구간 표·끊는 법 ④ 그래프 ⑤ 낱말 목록.
- **12-02 추가(uk 전달, 사용자 「다른 언어에도 동일방식이야」)**: 아티팩트에 끊는 법 두 가지를 고르게 넣음 — 베트남어 확정 방식(L2·L3 = 나머지의 30·60%, L4 = 그 뒤 1,200개) **85 · 111 · 385 · 585 · 1,031 · 2,231**(L4 까지 누적 97.15%, 회화 낱말 96.3%) / 12-01 방식 85 · 111 · 385 · 1,031 · 1,345 · 1,885. **어느 쪽으로 할지 사용자 확정 대기.** 확정되면: 옛 회화 75편을 새 레벨 뜻(L1 짧은 채팅 8줄 · L2 연애 위주 긴 채팅 · L3 장면 회화 · L4 다섯 주제)으로 분류하고 진행률 아티팩트(본보기 `~/talkverse/vi/tools/review/progress_vi.py`, 읽기만). 새 회화 쓰기(Grok)·앱 화면 바꾸기는 uk 공지 뒤.
- **12-02 베트남어 페이지와 같은 형식으로 다시 만듦**(사용자 「베트남어와 똑같은 형식으로 아티팩트 작성할것」): 생성 도구 `tools/review/progress_id.py`(스타일은 `~/talkverse/_shared/cliff_progress_sample_vi.html` 것을 읽어 씀) → `~/.venvs/id-corpus/bin/python tools/review/progress_id.py <출력.html>` 뒤 위 주소를 `url` 로 게시. 차례 ① 레벨의 뜻과 회화 목표 ② 레벨별 낱말 목표 ③ 구간 표·끊는 법·고를 안·구간별 특징 ④ 그래프 3개(3,000위까지) ⑤ 낱말 목록. **이 페이지가 정본** — 예전 틀 `tools/freq/cliff_page_id.html`(단추로 두 안 고르기)은 더 쓰지 않음.
  - 확정 전이라 ①② 는 베트남어 방식 값으로 낸 임시 값: 옛 회화 75편 임시 분류 L1 3 · L2 8 · L3 11 · L4 53(규칙 = 낱말 종류의 90% 이상을 알고 밖 낱말 4종류 이하, 그 구간 낱말 L2 3종류·L3 4종류 이상). 그 레벨까지 만나는 낱말 L0 111/111 · L1 79/274 · L2 28/200 · L3 60/446.
- 원형 묶기 `tools/freq/lemma_id.py`: 31,939종 → 10,175종. 입말 꼴을 표준 어근에(nyari → N- + cari, bener → benar, bantuin → bantu + -in, kubilang → ku- + bilang), 사전에 없는 이름·외국어·오타 18,627종(등장의 6.02%)은 뺌. 사람이 뜻을 단 입말 낱말(nggak·udah 등)은 남김. 좁게 잡아도 잘못 묶인 것이 조금 남음(ngaku → kaku 등, 꼬리 쪽).
- 회화 75편(643줄): 아는 낱말 누적 44.8/51.7/78.1/91.4/93.4/95.7%, 통째로 읽히는 줄 1.4/3.4/28.0/60.5/68.4/78.7%, 회화가 담은 구간 낱말 100/100/75/31/13/9%.
- 다시 만들기: `~/.venvs/id-corpus/bin/python tools/freq/cliff_report_id.py ~/corpus/id/full/lang_id_freq_full.csv <출력 폴더>` → `tools/freq/cliff_page_id.html` 의 `/*DATA*/null` 자리에 cliff_id.json 을 넣어 게시(낱말 목록 cliff_id_words.json 은 곁 파일, 새 대화에서는 위 주소를 `url` 로).
- 횟수 표 두 개(묶기 전·후)는 저장소 밖: M6 `~/corpus/id/full/` + PC `D:\OneDrive\app project\talkverse-id\freq\`(12-01 백업). 없어지면 `tools/corpus/cliff_id.py` 로 다시 셈(약 20분, 말뭉치 원본 `~/corpus/id/id_raw.zip`).
- 전 언어 적용 공지가 오면: 앱 구간 경계(104·139·249·523)와 `tools/coverage.py` 를 이 값으로.

## 2026-11-29 임시 파일 정리(uk 전달, NOTICES 11-29)
- 지움: `ios/Pods`·`.wrangler/`·`tools/**/__pycache__`·세션 scratchpad — 약 0.4MB(build/·.dart_tool/·android/.gradle 은 이미 없었음). M6 여유 80GB.
- 남김: `~/tts_work/id`(11-29 uk 가 돌린 75편 원본), `data/tts/audio_id.json` 는 uk 확인 뒤 커밋(11-29 전편 75편 음성 색인), `ios/Podfile*`(지울 후보), 위 「커밋 안 한 변경」 목록.

## 2026-11-28 세션 닫음(uk 전달 — 베트남어·일본어만 남김) — 다음 세션은 여기부터
- **먼저 `~/talkverse/CHANGES.md`** (전 앱 변경 기록·공지, 이후 uk 공지는 여기에).
- 돌던 작업 없음: 음성·그림·빌드·크롬 모두 안 돌고 있었음. 예약(cron·launchd)도 없음.
- 음성(회화 75편·조각 947개 + 참고 목소리 96개) **아직 시작 전**. 사용자(11-23, uk 전달 「지금돌려 가능하면」): 낮에도 됨. 시작 = uk 「id 지금 시작」 또는 앞 차례 fa 의 「GPU 끝」 뒤 `zsh tools/tts/dawn_id.sh`(백그라운드). 시각 제한 기본 없음, 멈춤 = `touch ~/tts_work/id/PAUSE`. 끝나면 「GPU 끝」을 베트남어앱(북부 MOSS 14줄)에 직접, uk 에 한 줄. 독일어는 빠짐.
  - 11-24 고침(d3f72b2): 3회째 재생성본도 검사·반영 후 묶음, 참고 음성이 PC 에 다 있으면 건너뜀(지금 24/120 있음 → 96개 만듦), GIVEUP_AT 미설정 오류.
  - 잡음 바닥 qa 수정(it 2ce965d)은 해당 없음 — 이 앱 qa 에는 잡음 판정이 없다.
- 「매칭앱」→「언어교류앱」(12세 등급, b54f281): L1 원고 3곳(서버 rev 8) + 레벨 이름 1곳(다음 빌드부터). 대사에는 해당 없음.
- 멈춤(사용자 말로만 풀림): Grok 전부(11-26), Gemini 는 베트남어만(11-25), 단어 목록·단어 그림(11-25, 첫 출시 = 베트남어), 회화 장면 그림은 공개 65편 것만(11-25). 단독 iOS 빌드도 멈춤(11-23).
- 커밋 안 한 변경(내 것 아님·작업 잡음): `analysis_options.yaml`(analyzer exclude build/android/ios — 누가 넣었는지 모름, 확인 후 커밋 여부 결정), `android/gradle.properties`·`ios/Flutter/*.xcconfig`·`ios/Podfile*`(빌드 잡음), `data/review/scenes/*` 40개(장면 그림 프롬프트 초안 — 그림 멈춤이라 보류), `RELAY_from_ja.md`, `.wrangler/`·`__pycache__/`(지울 후보).
- 사용자에게 물을 것: CLAUDE.md 의 「지금은 아무것도 잠그지 않는다」 줄을 이용권 잠금(R2+·커리큘럼 2단계+·언어감각 2급+)에 맞게 고쳐도 되는지.

## 2026-11-18 통합 앱 심사 준비(일본어앱 전달 `~/talkverse/ja/docs/RELAY_2026-11-18_ja_parity.md`) — 다음 세션은 여기부터
- **원고 서버 받기 완료**: `lib/services/script_sync.dart`(embedInit 에서 ContentSync 앞, 15초 상한) · 서버 `script/id` **rev 2**(R1 30편 + L1 + 언어감각 과정) · 올리기 `tools/script_publish.py --publish` → `assets/data/script_rev.json` 커밋 · 턴 잠금 `tools/turn_lock.py`(기준표 `data/review/turn_lock_id.json`). 실제 서버로 rev1→rev2 받기 시험 통과.
- **일본어앱 109~112 수준**: 언어감각 과정 10급(외울 대화 10줄 + 참고 4, 영상 자리는 비어 있음 「영상 준비 중」) · 외국어에서 온 말(kata serapan 120어, 3단계, 퀴즈 복습) · 카드 〇〇/장면 A → 이름. 한자 3자는 해당 없음.
- 빌드: iOS TestFlight **2611181434**. Android CI 는 Flutter 3.47.7 고정(7f565f9) 뒤 다시 도는 중 → 끝나면 `tools/zealot_push.sh`. (11-18 실수로 옛 빌드 25 를 Zealot 에 한 번 더 올림 — 해 없음)
- **회화 30% 기준(사용자, 11-18)**: 급별 목표 R0 14 · R1 21(이미 30) · R2 17 · R3 13 · R4 1. **새 원칙(11-18 uk 전달): Claude 는 초안까지, 대사는 Grok 이 새로 쓰고 그대로 붙여 넣기**(Claude 가 문장 손대지 않음 — 형식·독음·감정 열·단어 칩·검사기만).
  - 초안 45편 = `data/review/write/drafts_20261118/R0·R2·R3·R4/`(앱·서버 밖). 몇몇 줄이 단어 수 기준을 넘음 — Grok 판에서 검사기로 맞춘다.
  - **2026-11-19 Grok 대사 완료**: 45편 전부 Grok 「빠른」이 새로 씀 → `assets/data/dialogues/R0·R2·R3·R4/`, 서버 원고 rev 3. 도구 `tools/grok/`(rewrite_grok_id.md 규칙 · id_dialogue_txt.py export/import · rewrite_run.sh · grok_text.py). 뼈대는 대사 칸을 비우고 편마다 줄거리 메모(`data/review/grok/flow_20261119.json`)만 — 줄마다 초안 한국어를 인용했던 첫 시도는 Grok 이 그대로 옮겨 버림(`out_try1/`). 초안과 같은 줄 24/423. R4 는 1편(감정 반전)이라 카오스 0%.
  - 11-19 뒤처리: 메모 칸 정리 2줄(r0_travel_a2 칸 밀림 `emotion=neutral`, r1_study_a2 구성 표시) → 서버 원고 **rev 5**. Zealot 빌드 30 · TestFlight 2611190316 · PC 백업 빌드 30. 장면 컷 9장(work_a2·a4 4장씩, life_a1 3번) 다시 그려 R2·D1 올림(d8a733e), `.prev.jpg` 24장 지움(옛 컷은 git 기록). 다시 그릴 장면은 이제 없음.
  - **11-22 막힌 결정 정리(사용자 「진행」 — 이 세션 판단, fa71316)**: ① 음성 후처리 **2단계**(1은 약하고 3은 저역통과·강한 잡음 제거로 먹먹해질 위험) — `run_all.py` 가 `pack.py --post 2 --keep-id`. ② 번들 장면 컷 220장 **뺌**(모두 그림 서버에 있음 확인, 다른 언어앱도 번들 없음). ③ R4 카오스 **추가 안 함**(30% 는 묶음 기준, uk 확인). ④ R5 뜻 없는 1,048 → 뜻 661(`data/freq/r5_gloss_20261122.txt`) · 숨김 387(`kind=hidden`, 인명·영어·조각·욕설), DB 버전 7. R1 30편 감정 열, 음성 계획 75편(감정 28종 → 음성 16종 맵 `make_plan.py` TTS_EMO), 원고 rev 6. 빌드 Zealot 31(https://apps.talkverse.uk/0wFAp/537) · TestFlight 2611221548 · PC 백업 31.
  - **음성 전편 예약**: uk 3090 순서 11-25 03:40(06:30 뒤 새 묶음 금지), 남으면 11-27 00:01. `tools/tts/dawn_id.sh`(3090 빈 것 확인 → 참고 음성 96 → run_all 묶음 4편, STOP_AT). 분량 조각 947. 세션 예약(CronCreate)이라 **세션이 꺼지면 예약도 사라짐** — 그때는 손으로 dawn_id.sh. 끝나면 「GPU 끝」+남은 조각 수를 uk·pt 에. 앱 번들 컷(`attach_scenes.py`)은 안 바꿈 — 번들 컷 제거 여부가 사용자 결정 대기라서.
  - **uk Grok 순서 10번** — uk 가 「id 시작」을 보내면 M4 크롬 9228 켜고 `grok_cookie_sync.py 9231 9228`, 「빠른」 모드(사용자 11-18). Grok 판 → `assets/data/dialogues/R?/…` → `tools/check_dialogues.py` → `add_lemmas.py` → pubspec 에 새 급 폴더 → `script_publish.py --publish`.
- 장면 그림 10장 기준은 이미 넘음(220장). 단어 그림은 공용 DB.

## 2026-11-10 정리 후 종료(허브 지시) — 다음 세션은 여기부터
- **장면 컷 업로드 완료(11-10)**: 다시 그린 15장(life_a1 1·2·4, study_a4·survival_s2·s3 전부)을 R2·D1 에 올렸다(`SKIP=r1_life_a1:3 … scene_upload.py`). life_a1 3번 컷은 새 그림(점원이 여자)을 **안 올림** — 서버엔 기존 컷. 앱 번들 에셋(`attach_scenes.py`)은 아직 안 바꿈.
- **Grok 은 주간 한도로 11/16 초기화 전 쓰지 않기**(uk 공지). 그 뒤 할 일: work_a2·work_a4 4컷씩 + life_a1 3번 컷 다시 → `scene_upload.py` → `.prev.jpg` 정리.
- 음성은 D1 에 0줄 — 후처리 단계(1·2·3) 사용자 결정 대기.
- 정리로 지운 것: `build/`·`.dart_tool/`·`android/.gradle`·`ios/Pods`·`.wrangler/`(다음 빌드 전 `flutter pub get`·`pod install` 필요).
- **지울 후보(애매해서 남김)**: `data/review/scenes/*.prev.jpg`(옛 컷 사본, git 기록에도 있음), `~/tts_work/id`(14MB, 시험 음성 wav·로그 — 프로젝트 밖).

## 출시
- 지금 출시 = 한자앱만. 이 앱은 **아직 내지 않는다**: 회화 R1 30편만(전부 원어민 검수 전 초안), 음성 없음, 조음 그림 임시, 로그인 화면에 「준비 중」 제공자(구글·네이버·카카오).

## 주의
- 공개 저장소 — 자막·말뭉치 제공처, 책·작품 이름을 어디에도(커밋 메시지 포함) 남기지 않는다.
- `flutter test` 는 `analysis_options.yaml` 을 바꾼다 → 되돌린다. 다른 세션의 flutter 가 시작 잠금을 오래 쥐면 `dart analyze` 는 `/opt/homebrew/share/flutter/bin/cache/dart-sdk/bin/dart` 로 직접.
- 시뮬레이터 확인은 임시 기기(`xcrun simctl create … iOS-27-0`)를 만들고 끝나면 지운다. 디스크가 찰 수 있다(2026-11-09 한 번 가득 참).
- 회화 음성 PC 출력은 `out/ref_id/`·`out/id/<편>/` 로 언어별 분리. GPU 는 uk 신호를 받고만 쓴다.

## 2026-11-22 18시 — PC 멈춤·심사 정리(uk 전달)
- 사용자 「pc 작업은 잠시멈춤」(19시쯤, uk 전달): `~/tts_work/id/PC_PAUSED` 를 만들어 두었고 `dawn_id.sh` 는 이게 있으면 시작 안 함(e592672). 18:33 사용자 「PC재가동」(uk 전달)으로 풀림 — PC_PAUSED 지움, 빌드 32 APK PC 백업 끝(18:39). 11-25 03:40 그대로; 3090 은 :8002 vLLM 이 22.9GB 쥔 상태라 실행기가 빈 메모리를 기다리고, 06:00 까지 안 비면 포기(exit 2) → uk 에 한 줄.
- 통합 앱 심사 정리: 회차 영상 주소가 비면 「영상 준비 중」 칸 숨김(3808677). 다른 자리표시 없음(회화 급은 이미 내용 있을 때만 보임, 로그인 버튼은 uk 지시로 그대로).
- 빌드 32 → Zealot https://apps.talkverse.uk/0wFAp/556, TestFlight 2611221813. (빌드 31 이 Zealot 에 한 번 더 올라감 — 547, CI 기다림이 먼저 끝나서. 같은 APK라 무해.)

## 2026-11-22 20시 — TTS 대체·음성 순서 밀림(uk 전달)
- 녹음 없는 줄은 원래 기기 TTS. 녹음 대사(매니페스트 text)가 지금 원고와 다르면 녹음 대신 TTS(`sameLine`, 8beb4ad). 빌드 33 → Zealot 576, TestFlight 2611221957, PC 백업.
- 3090 음성 새 순서(사용자 「Moss지원언어부터」): 인도네시아어는 MOSS 미지원이라 뒤(페르시아어와 함께, 독일어 앞). **11-25 03:40·11-27 00:01 예약 지움.** 차례가 오면 uk 가 「id 지금 시작」 → 그때 `tools/tts/dawn_id.sh` 실행(낮 시작이면 06:00 포기·STOP_AT 줄 조정 필요). 낮 음성은 전역 규칙(01~07시)과 어긋나 사용자 확인 뒤에.
- 진행 페이지: `~/bin/tv-progress id <stop|wait|user|run|done> …` — 20:0x wait 로 올림.

## 2026-11-23 — 커리큘럼·문법 서버화·심사 수정·이용권(uk 전달)
- 커리큘럼(ja 기준 구현 옮김) → §12 단계 JSON(`assets/curriculum_id.json` rev 2, 서버 `talkverse.uk/api/curriculum/id` 가 rev 더 높으면 받음): 1~4단계, pick·pass·daily·desc·free 를 JSON 에서. 진도 `id_curriculum_v1`(level = 단계 '1'~'5').
- 문법(언어감각) 과정: 스텝 목록·제목·문장 모두 서버 원고(script/id), 빈 스텝 숨김, 원고 바뀌면 다시 읽기.
- AI 회화 작성 화면 옮김(숨김 `kCustomScriptLive=false`, /api/script/id).
- 심사 수정: 원고 review·draft 칸(Grok 이름)을 `tools/strip_review.py` 로 빼 `data/review/script_meta/` 로(올리기 도구가 매번 실행), 원고 rev 7. 로그인은 서버가 켠 제공자만, 결제 문구 iOS/안드로이드 가름.
- 이용권 잠금(PAYWALL_SPEC): 회화 R2+·커리큘럼 2단계+·언어감각 2급+ 자물쇠 → 결제(`lib/widgets/lock.dart`). 가격은 스토어 값만. 저장 `id_entitlement_v1`·`all_entitlement_v1`. **CLAUDE.md 의 「아무것도 잠그지 않는다」 줄은 사용자 확인 뒤 고칠 것.**
- 음성: 11-25 예약 지움, MOSS 미지원이라 뒤 순서 — uk 「id 지금 시작」 뒤 `tools/tts/dawn_id.sh`(빈 판정 = 낮은 값 3번 + PC 작업 파일 5분 정지). qa 캐시 키 = 파일 내용+대사.
- **단독 iOS(TestFlight) 빌드 멈춤**(uk 11-23, M6 디스크 — 통합 앱으로 출시). Android CI·Zealot 만. 마지막: Zealot 빌드 42(80efb59), TestFlight 2611231333.
- 12-12 13:06 (문법 세션) 새 회화 126편 음성: 2060 VoxCPM2 + 후처리 2단계 시작(~/tts_work/id/run_1212, 로그 run.log, 멈춤 PAUSE). 진행기는 TTS_ENGINE=vox·TTS_EPS 로도 돎, 직업 호칭 7개 목소리는 make_plan.py NAMED(성별 임의).
