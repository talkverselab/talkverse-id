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
 dict(id='tv_01', island='life', emoji='🔢', title='숫자 필수 회화 · 번호 좀 주세요',
      scene='동네 카페 계산대. 손님들이 직원 나디아에게 번호를 묻는다.', goal='Must-know numbers: satu, dua, tiga … sepuluh, nol',
      speakers={'A': '{name}', 'B': 'Nadia', 'C': 'Pelanggan'}, genders={'C': 'male'}, twist=14, register='casual',
      turns=[
  ('C', 'Es kopi susu satu, ya. Sama nomor HP-nya, boleh?', '아이스 커피 우유 하나요. 그리고 휴대폰 번호도 돼요?', 'flirty', 'nomor HP = 휴대폰 번호'),
  ('B', 'Boleh. Satu, satu, dua.', '돼요. 일, 일, 이.', 'teasing', '112 = 인도네시아 긴급 전화번호'),
  ('C', 'Satu satu dua? Itu nomor darurat!', '112요? 그건 긴급 번호잖아요!', 'surprised', 'darurat = 긴급'),
  ('B', 'Iya. Kalau darurat, telepon saja. Berikutnya!', '네. 급하면 전화하세요. 다음 손님!', 'playful', 'berikutnya = 다음'),
  ('A', 'Halo, Mbak. Saya pesan teh manis dua.', '안녕하세요. 달달한 차 두 잔 주세요.', 'neutral', 'Mbak = 젊은 여성을 부르는 말'),
  ('B', 'Teh manis dua. Nomor antreannya tujuh, ya.', '달달한 차 두 잔. 대기 번호는 7번이에요.', 'neutral', 'nomor antrean = 대기 번호'),
  ('A', 'Tujuh? Wah, itu angka keberuntungan saya!', '7번이요? 와, 제 행운의 숫자예요!', 'happy', 'angka = 숫자'),
  ('B', 'Kartu stempelnya mau dihitung?', '도장 카드 세어 드릴까요?', 'neutral', 'hitung = 세다'),
  ('A', 'Boleh, Mbak.', '네, 세어 주세요.', 'neutral', ''),
  ('B', 'Satu, dua, tiga, empat, lima, enam, tujuh, delapan, sembilan, sepuluh! Satu minuman gratis!', '하나, 둘, 셋, 넷, 다섯, 여섯, 일곱, 여덟, 아홉, 열! 음료 한 잔 무료예요!', 'excited', '1~10: satu dua tiga empat lima enam tujuh delapan sembilan sepuluh'),
  ('A', 'Asyik! Kalau begitu, nomor HP Mbak juga gratis?', '신난다! 그럼 언니 번호도 무료예요?', 'flirty', 'kalau begitu = 그렇다면'),
  ('B', 'Hmm… nol delapan satu dua…', '음… 공, 팔, 일, 이…', 'shy', '전화번호는 한 자리씩 읽는다. 0 = nol'),
  ('A', 'Nol delapan satu dua… lalu?', '0812… 그다음은요?', 'curious', 'lalu = 그다음'),
  ('B', 'Lalu kumpulkan sepuluh stempel lagi.', '그다음은 도장 열 개 더 모으세요.', 'teasing', 'kumpulkan = 모으세요'),
 ]),
 dict(id='tv_02', island='friends', emoji='⏰', title='시간 필수 회화 · 오 분만 더!',
      scene='저녁 약속 장소. 아유가 오기로 한 시간이 한참 지났다.', goal='Must-know time: jam, lewat, kurang, setengah',
      speakers={'A': '{name}', 'B': 'Ayu', 'C': 'Dimas'}, genders={}, twist=14, register='casual',
      turns=[
  ('C', 'Jam berapa sekarang?', '지금 몇 시예요?', 'bored', 'jam berapa = 몇 시'),
  ('A', 'Jam tujuh lewat lima belas.', '7시 15분이에요.', 'neutral', 'lewat = (몇 분) 지나서'),
  ('C', 'Ayu bilang dia datang jam tujuh.', '아유가 7시에 온다고 했는데.', 'annoyed', ''),
  ('A', 'Saya telepon dia. Halo, Ayu? Kamu di mana?', '제가 전화해 볼게요. 여보세요, 아유? 어디야?', 'neutral', ''),
  ('B', 'Lima menit lagi! Aku sudah dekat.', '5분만! 거의 다 왔어.', 'cheerful', 'menit = 분, lagi = 더'),
  ('C', 'Sekarang sudah jam setengah delapan.', '벌써 7시 반이에요.', 'annoyed', 'setengah delapan = 8시의 반 전 = 7시 30분'),
  ('A', 'Setengah delapan? Jam delapan lewat tiga puluh?', '「8의 반」이요? 8시 30분이요?', 'confused', ''),
  ('C', 'Bukan. Setengah delapan itu jam tujuh tiga puluh.', '아니요. 「8의 반」은 7시 30분이에요.', 'patient', 'setengah + 다음 시 = 그 앞 시 30분'),
  ('A', 'Ayu, sekarang jam berapa di sana?', '아유, 거기는 지금 몇 시야?', 'sarcastic', ''),
  ('B', 'Jam delapan kurang lima!', '8시 5분 전!', 'flustered', 'kurang = (몇 분) 전'),
  ('C', 'Jam delapan kurang lima. Lima menit lagi jam delapan.', '8시 5분 전. 5분 뒤면 8시예요.', 'annoyed', ''),
  ('B', 'Tenang! Lima menit lagi aku sampai.', '진정해! 5분 뒤에 도착해.', 'cheerful', 'sampai = 도착하다'),
  ('A', 'Ayu, sebenarnya kamu di mana?', '아유, 너 사실 어디야?', 'suspicious', 'sebenarnya = 사실은'),
  ('B', 'Di kamar. Aku baru bangun.', '방이야. 방금 일어났어.', 'sheepish', 'baru = 방금, bangun = 일어나다'),
 ]),
 dict(id='tv_03', island='friends', emoji='📅', title='요일 필수 회화 · 금요일에 봐!',
      scene='회사 앞. 라카와 풋살 할 날을 잡는다.', goal='Must-know days: Senin, Selasa, Rabu, Kamis, Jumat, Sabtu, Minggu',
      speakers={'A': '{name}', 'B': 'Raka'}, genders={}, twist=14, register='casual',
      turns=[
  ('B', 'Kapan kita main futsal?', '우리 언제 풋살 해?', 'cheerful', 'kapan = 언제'),
  ('A', 'Hari Senin?', '월요일?', 'neutral', 'hari Senin = 월요일'),
  ('B', 'Hari Senin aku kerja sampai malam.', '월요일은 밤까지 일해.', 'apologetic', ''),
  ('A', 'Hari Selasa?', '화요일은?', 'neutral', 'Selasa = 화요일'),
  ('B', 'Selasa aku les gitar.', '화요일은 기타 레슨.', 'neutral', 'les = 과외·레슨'),
  ('A', 'Rabu? Kamis?', '수요일? 목요일?', 'curious', 'Rabu = 수요일, Kamis = 목요일'),
  ('B', 'Rabu aku lembur. Kamis ada arisan kantor.', '수요일은 야근. 목요일은 회사 계모임.', 'tired', 'arisan = 돌아가며 목돈을 타는 모임'),
  ('A', 'Wah, sibuk sekali. Jumat?', '와, 엄청 바쁘네. 금요일은?', 'surprised', 'Jumat = 금요일'),
  ('B', 'Jumat bisa! Jam tujuh malam.', '금요일 돼! 저녁 7시.', 'happy', 'bisa = 되다·할 수 있다'),
  ('A', 'Oke, hari Jumat. Jangan lupa, ya!', '좋아, 금요일. 잊지 마!', 'happy', 'jangan lupa = 잊지 마'),
  ('B', 'Tidak akan. Sampai hari Jumat!', '안 잊어. 금요일에 봐!', 'confident', 'sampai … = …에 보자'),
  ('A', 'Halo, Raka! Kamu di mana? Sudah jam tujuh!', '여보세요, 라카! 어디야? 벌써 7시야!', 'annoyed', ''),
  ('B', 'Di rumah. Hari ini hari Kamis, kan?', '집이지. 오늘 목요일 아니야?', 'confused', 'hari ini = 오늘'),
  ('A', 'Hari ini Jumat! Kamis itu kemarin, arisan kantormu.', '오늘 금요일이야! 목요일은 어제, 너희 회사 계모임이었잖아.', 'deadpan', 'kemarin = 어제'),
 ]),
 dict(id='tv_04', island='survival', emoji='💵', title='돈 필수 회화 · 이십오 루피아?',
      scene='아침 시장 과일 가게. 수리 아주머니에게 망고 값을 묻는다.', goal='Must-know money: rupiah, ribu, berapa, kembalian',
      speakers={'A': '{name}', 'B': 'Bu Sri'}, genders={}, twist=14, register='polite',
      turns=[
  ('A', 'Bu, mangganya berapa?', '아주머니, 망고 얼마예요?', 'curious', 'berapa = 얼마'),
  ('B', 'Satu kilo dua puluh lima.', '1킬로에 이십오요.', 'neutral', '시장에서는 ribu(천)를 자주 뺀다 → 25,000루피아'),
  ('A', 'Dua puluh lima rupiah? Murah sekali!', '25루피아요? 엄청 싸네요!', 'excited', 'murah = 싸다'),
  ('B', 'Bukan rupiah, Nak. Dua puluh lima ribu.', '아이고, 25루피아가 아니라 2만 5천이에요.', 'amused', 'ribu = 천, dua puluh lima ribu = 25,000'),
  ('A', 'Oh, dua puluh lima ribu. Boleh kurang, Bu?', '아, 25,000. 좀 깎아 주실 수 있어요?', 'shy', 'boleh kurang? = 깎아 줄 수 있어요?'),
  ('B', 'Dua puluh ribu saja, deh.', '그냥 2만 해 줄게요.', 'neutral', ''),
  ('A', 'Lima belas ribu, ya?', '1만 5천은요?', 'hopeful', 'lima belas = 15'),
  ('B', 'Aduh… ya sudah, lima belas ribu.', '아이고… 알았어요, 1만 5천.', 'reluctant', 'ya sudah = 알았어요(체념)'),
  ('A', 'Ini uangnya. Seratus ribu.', '여기요. 10만이요.', 'neutral', '가장 큰 지폐 = 100,000루피아'),
  ('B', 'Waduh, tidak ada kembalian. Ada uang kecil?', '어머, 거스름돈이 없네. 잔돈 있어요?', 'worried', 'kembalian = 거스름돈'),
  ('A', 'Ada. Lima puluh ribu.', '있어요. 5만이요.', 'neutral', ''),
  ('B', 'Lima puluh ribu. Kembaliannya tiga puluh lima ribu.', '5만. 거스름돈은 3만 5천이에요.', 'neutral', '50,000 − 15,000 = 35,000'),
  ('A', 'Terima kasih, Bu. Saya pintar menawar, ya?', '감사합니다. 저 흥정 잘하죠?', 'proud', 'menawar = 흥정하다'),
  ('B', 'Pintar. Tapi pembeli tadi bayar sepuluh ribu saja.', '잘하네요. 근데 아까 손님은 만 루피아만 냈어요.', 'teasing', 'tadi = 아까'),
 ]),
 dict(id='tv_05', island='life', emoji='🏠', title='큰 숫자 필수 회화 · 일 년에 이천사백만?',
      scene='자카르타의 하숙방(kos). 다르토 아저씨가 방을 보여 준다.', goal='Must-know big numbers: ribu, juta, miliar',
      speakers={'A': '{name}', 'B': 'Pak Darto'}, genders={}, twist=14, register='polite',
      turns=[
  ('A', 'Pak, sewa kamar ini berapa?', '아저씨, 이 방 세가 얼마예요?', 'curious', 'sewa = 세·임대료'),
  ('B', 'Satu bulan dua juta.', '한 달에 2백만이에요.', 'neutral', 'juta = 백만, dua juta = 2,000,000루피아'),
  ('A', 'Dua juta. Boleh bayar per bulan?', '2백만. 달마다 내도 돼요?', 'hopeful', 'per bulan = 달마다'),
  ('B', 'Tidak bisa. Di sini bayar setahun.', '안 돼요. 여기는 1년 치를 한 번에 내요.', 'firm', '인도네시아 셋집은 1년 치를 미리 내는 일이 흔하다'),
  ('A', 'Setahun… dua puluh empat juta?!', '1년이면… 2천4백만이요?!', 'shocked', 'dua puluh empat juta = 24,000,000'),
  ('B', 'Pintar! Hitungnya cepat.', '똑똑하네! 계산 빠르네요.', 'amused', ''),
  ('A', 'Mahal sekali, Pak.', '너무 비싸요.', 'sad', 'mahal = 비싸다'),
  ('B', 'Ini dekat stasiun MRT. Rumah sebelah dijual lima miliar.', '여기 MRT역 가까워요. 옆집은 50억에 팔려고 내놨어요.', 'proud', 'miliar = 10억, lima miliar = 5,000,000,000'),
  ('A', 'Lima miliar?! Siapa yang beli?', '50억이요?! 누가 사요?', 'shocked', ''),
  ('B', 'Belum ada. Sudah sepuluh tahun dijual.', '아직 없어요. 10년째 내놨어요.', 'deadpan', 'belum = 아직 안'),
  ('A', 'Kalau dua puluh juta setahun, bagaimana?', '1년에 2천만이면 어때요?', 'hopeful', 'kalau = 만약 …면'),
  ('B', 'Dua puluh dua juta. Harga pas.', '2천2백만. 더는 못 깎아요.', 'firm', 'harga pas = 정가·더 못 깎는 값'),
  ('A', 'Oke, Pak. Saya ambil kamarnya.', '좋아요. 이 방 할게요.', 'happy', 'ambil = 가지다·고르다'),
  ('B', 'Bagus. Rumah sebelah itu rumah saya. Mau beli juga?', '좋아요. 그 옆집이 제 집이에요. 그것도 살래요?', 'teasing', ''),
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
