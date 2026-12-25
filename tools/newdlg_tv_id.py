#!/usr/bin/env python3
"""토크버스 필수 회화 5편(uk 12-14 TV_ESSENTIAL_ROLLOUT) — 원본 data/newdlg/TV/tv_0N.json, 앱 편 assets/data/dialogues/R1/<주제>/tv_0N.json.
  python3 tools/newdlg_tv_id.py → 그다음 ~/.venvs/id-corpus/bin/python tools/add_lemmas.py · tools/check_dialogues.py
줄 = (화자, 인도네시아어, 한국어, 감정, 각주). 독음은 규칙 변환(tools/rd_id.py)."""
import json, os, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, f'{R}/tools')
from rd_id import rd

SERIES = '토크버스 필수 회화'
EPS = [
 dict(id='tv_01', island='friends', emoji='🔢', title='숫자 필수 회화 · 내 폰 어디 갔지?',
      scene='대학 매점. 휴대폰이 안 보여서 친구 나디아가 내 번호로 전화를 걸어 준다.', goal='Must-know numbers: nol, satu, dua, tiga, empat, lima, enam, tujuh, delapan, sembilan',
      speakers={'A': '{name}', 'B': 'Nadia'}, genders={}, twist=14, register='casual',
      turns=[
  ('A', 'Nadia, HP aku hilang!', '나디아, 내 휴대폰이 없어졌어!', 'panicked', 'HP(하뻬) = 휴대폰, hilang = 없어지다'),
  ('B', 'Tenang. Aku telepon, ya. Nomor kamu berapa?', '진정해. 내가 전화해 볼게. 네 번호 몇 번이야?', 'calm', 'nomor … berapa? = … 번호가 몇 번이에요?'),
  ('A', 'Nol delapan satu dua…', '공, 팔, 일, 이…', 'nervous', '전화번호는 한 자리씩 읽는다. 0 = nol(kosong 이라고도 한다)'),
  ('B', 'Nol, delapan, satu, dua. Terus?', '공, 팔, 일, 이. 그다음은?', 'neutral', 'terus? = 그다음은?'),
  ('A', 'Tiga empat lima enam.', '삼, 사, 오, 육.', 'neutral', '3 tiga · 4 empat · 5 lima · 6 enam'),
  ('B', 'Tiga, empat, lima, enam. Wah, gampang banget!', '삼, 사, 오, 육. 와, 엄청 쉽네!', 'amused', 'gampang = 쉽다, banget = 엄청(구어)'),
  ('A', 'Tujuh delapan…', '칠, 팔…', 'neutral', '7 tujuh · 8 delapan'),
  ('B', 'Tujuh, enam?', '칠, 육?', 'confused', ''),
  ('A', 'Bukan enam. Delapan! Tujuh, delapan.', '육이 아니야. 팔! 칠, 팔.', 'impatient', 'bukan = (그게) 아니다'),
  ('B', 'Oke. Tujuh, delapan. Masih kurang dua digit.', '알았어. 칠, 팔. 아직 두 자리 모자라.', 'neutral', 'digit = (번호의) 자리, kurang = 모자라다. 휴대폰 번호는 08로 시작하고 10~13자리'),
  ('A', 'Sini, sisanya aku yang tekan. Kelas mulai jam sembilan!', '이리 줘, 나머지는 내가 누를게. 수업이 아홉 시에 시작해!', 'impatient', 'tekan = 누르다, sisanya = 나머지. jam sembilan = 아홉 시(9 = sembilan)'),
  ('B', 'Sebentar… Nah, sudah nyambung!', '잠깐만… 자, 연결됐어!', 'cheerful', 'nyambung = 연결되다(구어)'),
  ('A', 'Lho, kok ada yang bunyi?', '어, 왜 어디서 소리가 나지?', 'confused', 'bunyi = 소리가 나다'),
  ('B', 'Bunyinya dari kantong kamu.', '네 주머니에서 나는데.', 'deadpan', 'kantong = 주머니(구어)'),
 ]),
 dict(id='tv_02', island='friends', emoji='⏰', title='시간 필수 회화 · 여덟 시의 반?',
      scene='영화관 앞. 아유가 기다리고 있는데 내가 느긋하게 도착한다.', goal='Must-know time: jam berapa, lewat, kurang, setengah, menit',
      speakers={'A': '{name}', 'B': 'Ayu'}, genders={}, twist=14, register='casual',
      turns=[
  ('A', 'Ayu! Aku sudah sampai. Sekarang jam berapa?', '아유! 나 도착했어. 지금 몇 시야?', 'cheerful', 'jam berapa = 몇 시'),
  ('B', 'Jam delapan lewat lima belas.', '8시 15분.', 'cold', 'lewat = (몇 분) 지나서'),
  ('A', 'Delapan lewat lima belas? Berarti aku nggak telat!', '8시 15분? 그럼 나 안 늦었네!', 'proud', 'telat = 늦다, nggak = tidak 의 구어'),
  ('B', 'Nggak telat? Filmnya jam berapa?', '안 늦었다고? 영화가 몇 시인데?', 'annoyed', ''),
  ('A', 'Jam setengah delapan. Delapan tiga puluh, kan?', '「8시의 반」. 8시 30분이잖아?', 'confident', 'setengah = 반'),
  ('B', 'Bukan! Setengah delapan itu jam tujuh tiga puluh.', '아니야! 「8시의 반」은 7시 30분이야.', 'exasperated', 'setengah delapan = 8시 되기 30분 전 = 7시 30분'),
  ('A', 'Hah? Tujuh tiga puluh? Bukan delapan tiga puluh?', '뭐? 7시 30분? 8시 30분이 아니고?', 'shocked', ''),
  ('B', 'Delapan tiga puluh itu setengah sembilan.', '8시 30분은 「9시의 반」이지.', 'patient', 'setengah sembilan = 8시 30분'),
  ('A', 'Aduh… Jadi aku telat empat puluh lima menit?', '아이고… 그럼 나 45분 늦은 거야?', 'embarrassed', 'menit = 분'),
  ('B', 'Iya. Aku tunggu dari jam tujuh kurang sepuluh.', '응. 난 7시 10분 전부터 기다렸어.', 'annoyed', 'kurang = (몇 분) 전, tujuh kurang sepuluh = 6시 50분'),
  ('A', 'Maaf! Tapi kenapa kamu nggak masuk dulu?', '미안! 근데 왜 먼저 안 들어갔어?', 'apologetic', 'masuk = 들어가다, dulu = 먼저'),
  ('B', 'Masuk? Pakai apa?', '들어가? 뭘로?', 'sarcastic', 'pakai = …(으)로·쓰다'),
  ('A', 'Ya pakai tiket, dong.', '그야 표로 들어가지.', 'innocent', 'dong = 당연하다는 느낌을 주는 말끝'),
  ('B', 'Tiketnya dua-duanya ada di kamu!', '표 두 장 다 너한테 있잖아!', 'angry', 'dua-duanya = 둘 다, ada di kamu = 너한테 있다'),
 ]),
 dict(id='tv_03', island='friends', emoji='📅', title='요일 필수 회화 · 운동은 무슨 요일에?',
      scene='퇴근길 회사 앞. 라카와 같이 운동할 요일을 정한다.', goal='Must-know days: Senin, Selasa, Rabu, Kamis, Jumat, Sabtu, Minggu',
      speakers={'A': '{name}', 'B': 'Raka'}, genders={}, twist=14, register='casual',
      turns=[
  ('A', 'Raka, ayo olahraga! Gimana kalau hari Senin?', '라카, 운동하자! 월요일 어때?', 'cheerful', 'gimana kalau … = …은/는 어때?(구어), hari Senin = 월요일'),
  ('B', 'Senin aku capek. Habis libur.', '월요일은 피곤해. 쉬고 난 다음 날이라.', 'lazy', 'capek = 피곤하다, libur = 쉬는 날'),
  ('A', 'Hari Selasa?', '화요일은?', 'neutral', 'Selasa = 화요일'),
  ('B', 'Selasa aku lembur.', '화요일은 야근이야.', 'tired', 'lembur = 야근'),
  ('A', 'Rabu? Kamis?', '수요일? 목요일?', 'hopeful', 'Rabu = 수요일, Kamis = 목요일'),
  ('B', 'Rabu biasanya hujan. Kamis juga hujan.', '수요일은 보통 비가 와. 목요일도 비 와.', 'serious', 'biasanya = 보통, hujan = 비'),
  ('A', 'Hari Jumat?', '금요일은?', 'doubtful', 'Jumat = 금요일'),
  ('B', 'Jumat macet banget. Aku sampai rumah malam.', '금요일은 길이 엄청 막혀. 밤에야 집에 와.', 'tired', 'macet = 길이 막히다. 자카르타 금요일 저녁은 특히 막힌다'),
  ('A', 'Sabtu?', '토요일은?', 'annoyed', 'Sabtu = 토요일'),
  ('B', 'Sabtu aku tidur sampai siang.', '토요일은 낮까지 자.', 'honest', 'sampai siang = 낮까지'),
  ('A', 'Jadi hari Minggu? Ada Car Free Day, lho.', '그럼 일요일? 차 없는 거리도 하잖아.', 'hopeful', 'Minggu = 일요일. 일요일 아침에는 큰길을 막고 걷고 뛰는 Car Free Day 가 열린다'),
  ('B', 'Minggu pagi? Oke, aku ikut!', '일요일 아침? 좋아, 나도 갈게!', 'excited', 'ikut = 같이 가다·끼다'),
  ('A', 'Serius? Kamu mau lari hari Minggu?', '진짜? 너 일요일에 뛰겠다고?', 'surprised', 'lari = 달리다'),
  ('B', 'Lari? Bukan. Di sana ada bubur ayam enak.', '뛴다고? 아니. 거기 맛있는 닭죽이 있거든.', 'cheerful', 'bubur ayam = 닭죽. 아침 길거리 음식의 대표'),
 ]),
 dict(id='tv_04', island='survival', emoji='💵', title='돈 필수 회화 · 오백 루피아는 어디에?',
      scene='동네 편의점 계산대. 물과 빵을 사고 거스름돈을 받는다.', goal='Must-know money: rupiah, ribu, ratus, berapa, uang, kembalian',
      speakers={'A': '{name}', 'B': 'Wulan'}, genders={}, twist=14, register='polite',
      turns=[
  ('A', 'Permisi, Mbak. Air mineral ini berapa?', '저기요. 이 생수 얼마예요?', 'polite', 'berapa = 얼마, Mbak = 젊은 여성을 부르는 말'),
  ('B', 'Lima ribu rupiah, Kak.', '5천 루피아예요.', 'friendly', 'ribu = 천, Kak = 점원이 손님을 부르는 말'),
  ('A', 'Kalau roti ini berapa?', '이 빵은 얼마예요?', 'curious', 'kalau … = …은/는(요)?'),
  ('B', 'Sembilan ribu lima ratus.', '9천5백이요.', 'neutral', 'ratus = 백, lima ratus = 500'),
  ('A', 'Lima ribu, sembilan ribu lima ratus… Semuanya berapa?', '5천, 9천5백… 다 해서 얼마예요?', 'thinking', 'semuanya = 전부'),
  ('B', 'Semuanya empat belas ribu lima ratus, Kak.', '다 해서 1만 4천5백이에요.', 'neutral', '5,000 + 9,500 = 14,500'),
  ('A', 'Ini uangnya. Dua puluh ribu.', '여기 돈이요. 2만이요.', 'neutral', 'uang = 돈'),
  ('B', 'Ada uang lima ratus, Kak?', '5백 루피아 있으세요?', 'polite', '거스름돈을 맞추려고 잔돈을 묻는 일이 흔하다'),
  ('A', 'Maaf, tidak ada uang kecil.', '죄송해요, 잔돈이 없어요.', 'apologetic', 'uang kecil = 잔돈'),
  ('B', 'Tidak apa-apa. Ini kembaliannya, lima ribu.', '괜찮아요. 여기 거스름돈 5천이요.', 'friendly', 'kembalian = 거스름돈'),
  ('A', 'Lima ribu? Lima ratusnya mana, Mbak?', '5천이요? 5백은 어디 있어요?', 'confused', '20,000 − 14,500 = 5,500. mana = 어디'),
  ('B', 'Ini, Kak. Dua permen. Uang kecilnya habis.', '여기요. 사탕 두 개. 잔돈이 다 떨어졌어요.', 'cheerful', 'permen = 사탕. 잔돈 대신 사탕을 주던 가게가 많았다'),
  ('A', 'Oke. Besok saya bayar pakai permen juga, ya?', '알겠어요. 내일은 저도 사탕으로 낼게요?', 'teasing', 'bayar = 돈을 내다, pakai = …(으)로'),
  ('B', 'Boleh, Kak. Air mineralnya dua puluh permen.', '그러세요. 생수는 사탕 스무 개예요.', 'deadpan', '사탕 2개 = 500루피아 → 5,000루피아 = 사탕 20개'),
 ]),
 dict(id='tv_05', island='life', emoji='🏠', title='큰 숫자 필수 회화 · 방이 왜 이렇게 싸요?',
      scene='수리 아주머니 와룽. 와룽 위층 셋방(kos) 값을 묻는다.', goal='Must-know big numbers: ribu, juta, miliar',
      speakers={'A': '{name}', 'B': 'Bu Sri'}, genders={}, twist=14, register='polite',
      turns=[
  ('A', 'Bu Sri, kamar kos di atas masih kosong?', '아주머니, 위층 셋방 아직 비어 있어요?', 'curious', 'kos = 달세 방, kosong = 비어 있다'),
  ('B', 'Masih. Sewanya satu juta sebulan.', '비어 있어요. 세는 한 달에 100만이에요.', 'friendly', 'juta = 백만, sewa = 세, sebulan = 한 달'),
  ('A', 'Satu juta? Seribu ribu, ya, Bu?', '100만이요? 천이 천 개인 거죠?', 'thinking', 'seribu = 1,000'),
  ('B', 'Betul. Seribu ribu itu satu juta.', '맞아요. 천이 천 개면 100만이에요.', 'patient', '1,000 × 1,000 = 1,000,000(satu juta)'),
  ('A', 'Listrik dan air sudah termasuk?', '전기랑 수도는 포함이에요?', 'curious', 'listrik = 전기, termasuk = 포함'),
  ('B', 'Belum. Listrik dan air seratus lima puluh ribu.', '아니요. 전기랑 수도 합쳐서 15만이에요.', 'neutral', 'seratus lima puluh ribu = 150,000'),
  ('A', 'Jadi satu juta seratus lima puluh ribu?', '그럼 115만이에요?', 'thinking', '큰 단위부터 차례로: 1,150,000'),
  ('B', 'Pintar! Kalau bayar setahun, sepuluh juta saja.', '똑똑하네! 1년 치를 내면 1,000만만 받아요.', 'friendly', 'setahun = 1년. 1년 치를 미리 내면 깎아 주는 집이 많다'),
  ('A', 'Sepuluh juta… Kalau seribu juta, namanya apa?', '1,000만… 그럼 백만이 천 개면 뭐라고 해요?', 'curious', 'namanya apa? = 뭐라고 불러요?'),
  ('B', 'Satu miliar. Itu harga rumah ini, Nak.', '10억이지. 이 집 값이 그래요.', 'proud', 'miliar = 10억(1,000 juta), Nak = 어른이 젊은 사람을 부르는 말'),
  ('A', 'Wah, satu miliar! Saya sewa kamar saja, Bu.', '와, 10억! 저는 방만 빌릴게요.', 'amazed', 'saja = …만'),
  ('B', 'Bagus. Besok sudah bisa masuk.', '잘됐네. 내일부터 들어와도 돼요.', 'happy', ''),
  ('A', 'Tapi kenapa kamarnya murah, Bu?', '근데 방이 왜 싸요?', 'suspicious', 'murah = 싸다, kenapa = 왜'),
  ('B', 'Tetangga sebelah pelihara ayam. Seribu ekor.', '옆집에서 닭을 키우거든. 천 마리.', 'deadpan', 'ekor = 동물을 세는 말(마리), pelihara = 기르다'),
 ]),
]

for e in EPS:
    turns = []
    for i, (sp, idt, ko, emo, note) in enumerate(e['turns'], 1):
        turns.append({'num': i, 'speaker': sp, 'id': idt, 'rd': rd(idt).replace('흐쁘', '하뻬'), 'ko': ko, 'note': note, 'emotion': emo,
                      'tags': ['twist'] if i == e['twist'] else [], 'lemmas': []})
    ep = {'id': e['id'], 'free': True, 'island': e['island'], 'kind': 'short', 'title': e['title'], 'emoji': e['emoji'],
          'scene': e['scene'], 'speakers': e['speakers'], **({'genders': e['genders']} if e['genders'] else {}),
          'register': e['register'], 'twist': e['twist'], 'twist_type': 'reveal', 'flags': [], 'purpose': [e['island']],
          'domain': [e['island']], 'expressions': [], 'region': 'R1', 'goal': e['goal'], 'series': SERIES,
          'written_by': 'x', 'turns': turns}
    os.makedirs(f'{R}/assets/data/dialogues/R1/{e["island"]}', exist_ok=True)
    for p in (f'{R}/data/newdlg/TV/{e["id"]}.json', f'{R}/assets/data/dialogues/R1/{e["island"]}/{e["id"]}.json'):
        open(p, 'w', encoding='utf-8').write(json.dumps(ep, ensure_ascii=False, indent=1) + '\n')
    print(e['id'], len(turns))
