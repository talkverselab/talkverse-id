#!/usr/bin/env python3
"""새 회화 확정본(data/dialogue_new/final) → 앱 편 파일 assets/data/dialogues/R<n>/<주제>/<id>.json.
  python3 tools/dialogue/to_app_id.py   → 그다음 ~/.venvs/id-corpus/bin/python tools/add_lemmas.py · tools/check_dialogues.py · tools/free_mark_id.py
2026-12-03 밤 사용자 「회화만 쓰고 마무리」 — 새 회화를 앱에 넣는다. 구간 L1·L2·L3 → 앱 안쪽 키 R1·R2·R3(화면 이름은 앱이 붙인다).
앱에 넣는 칸만 옮긴다(검토 기록 base·src 는 확정본에만 남긴다). 독음은 규칙 변환(tools/rd_id.py)."""
import glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, f'{R}/tools')
from rd_id import rd
ISLAND = {'첫 인사': 'friends', '근황': 'friends', '약속': 'friends', 'SNS': 'friends', '마음': 'friends', '만남': 'friends', '친구': 'friends',
          '취미': 'culture', '부탁': 'study', '격식': 'life', '가족': 'life', '쇼핑·맛집': 'life', '생활': 'life', '학교·일': 'work',
          '설렘': 'love', '가까워짐': 'love', '고백': 'love', '다툼': 'love', '멀리서': 'love', '첫 만남': 'love'}
EMOJI = {'friends': '🤝', 'love': '💘', 'life': '🏠', 'culture': '🎬', 'work': '💼', 'study': '🎓'}
ROLE = {'동료': 'Rekan kerja', '점원': 'Pelayan', '여행자': 'Turis', '행인': 'Bapak', '가게 주인': 'Pemilik toko', '상인': 'Pedagang', '기사': 'Sopir', '약사': 'Apoteker', '고객센터 상담원': 'Petugas'}
WHO = {e['id']: e for e in json.load(open(f'{R}/tools/dialogue/episodes_id.json', encoding='utf-8'))}
n = 0
for f in sorted(glob.glob(f'{R}/data/dialogue_new/final/*.json')):
    d = json.load(open(f, encoding='utf-8'))
    isl = 'love' if d['level'] == 'L2' else ISLAND[d['part']]
    m = re.match(r'(.+?) \((woman|man)_', d['b'])
    role = m.group(1) if m else d['b']
    bname = ROLE.get(role, role)
    gender = {'woman': 'female', 'man': 'male'}.get(m.group(2)) if m else ('female' if role == '고객센터 상담원' else None)
    ep = {'id': d['id'], 'free': False, 'island': isl, 'kind': 'short', 'title': d['title'], 'emoji': EMOJI[isl],
          'scene': WHO[d['id']]['who'], 'speakers': {'A': '{name}', 'B': bname}, 'register': 'polite' if d['part'] == '격식' else 'casual',
          'kick': d.get('kick', ''), 'expressions': [x['id'] for x in d['expressions']], 'expression_notes': d['expressions'],
          'region': 'R' + d['level'][1], 'part': d['part'],
          'turns': [{'num': t['num'], 'speaker': t['speaker'], 'id': t['id'], 'rd': rd(t['id']), 'ko': t['ko'], 'tags': [], 'emotion': t.get('emotion', 'neutral')} for t in d['turns']],
          'written_by': d.get('written_by', '?')}
    if gender: ep['genders'] = {'B': gender}
    out = f"{R}/assets/data/dialogues/{ep['region']}/{isl}/{d['id']}.json"
    os.makedirs(os.path.dirname(out), exist_ok=True)
    old = json.load(open(out, encoding='utf-8')) if os.path.exists(out) else {}
    ep['free'] = old.get('free', False)
    json.dump(ep, open(out, 'w', encoding='utf-8'), ensure_ascii=False, indent=1); n += 1
print('앱 편 파일', n)
