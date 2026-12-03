#!/usr/bin/python3
"""밑글 + 젬마 변형 + Claude 검토 결정 → 확정본. python3 tools/dialogue/build_final_id.py [편id...]
  data/dialogue_new/review/<id>.json = {"줄 번호": [출처, 본문, 한국어(바꿀 때만)]}  출처 g = 젬마 그대로 · f = 젬마를 Claude 가 고침 · b = 밑글(쓸 변형 없음)
  → data/dialogue_new/final/<id>.json (밑글 꼴 + 줄마다 src·base). 앱 자료가 아니다 — 저장만(2026-12-03).
검사: g 는 젬마 변형과 글자가 같아야 함, 줄 길이·글자 규칙, 핵심 표현이 본문에 남았는지, 밑글에 있던 넣을 낱말이 사라졌는지(알림)."""
import glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
D = f'{R}/data/dialogue_new'
LIM = {'L1': (3, 8), 'L2': (4, 12), 'L3': (4, 16)}
norm = lambda s: re.sub(r'[^a-z0-9{} ]', '', s.lower().replace('-', ' '))
SRC = {'g': 'gemma', 'f': 'gemma_fixed', 'b': 'base', 'c': 'base_fixed'}
ids = sys.argv[1:] or sorted(os.path.basename(p)[:-5] for p in glob.glob(f'{D}/ep/*.json'))
tot = {'g': 0, 'f': 0, 'b': 0, 'c': 0}; bad = 0
for i in ids:
    d = json.load(open(f'{D}/ep/{i}.json', encoding='utf-8')); ld = lambda q: json.load(open(q, encoding='utf-8')) if os.path.exists(q) else {}
    P = ld(f'{D}/para/{i}.json'); V = ld(f'{D}/review/{i}.json')   # 2026-12-03 밤 젬마 바꿔쓰기 그만둠 — 변형·결정이 없는 줄은 밑글 그대로(b), c = 밑글을 직접 고침
    err = []; lo, hi = LIM[d['level']]
    pool = re.findall(r'([a-z]+)\(', re.search(r'이상\): (.*)', open(f'{R}/data/review/prompts/{i}.md', encoding='utf-8').read()).group(1))
    base_text = norm(' '.join(t['id'] for t in d['turns']))
    for t in d['turns']:
        n = str(t['num'])
        if n not in V: V[n] = ['b', t['id']]
        s, text = V[n][0], V[n][1].strip(); ko = V[n][2] if len(V[n]) > 2 and V[n][2] else t['ko']
        if s == 'g' and text not in P.get(n, []): err.append(f'{n}번 g 인데 젬마 변형과 다름')
        if s == 'b' and text != t['id']: err.append(f'{n}번 b 인데 밑글과 다름')
        if not lo <= len(text.split()) <= hi: err.append(f'{n}번 낱말 {len(text.split())}')
        if re.search(r'[0-9()\[\]]|wkwk|[^\x00-\x7f’‘“”…é]', text): err.append(f'{n}번 글자')
        if ('{name}' in t['id']) != ('{name}' in text): err.append(f'{n}번 {{name}}')
        t['base'] = t['id']; t['id'] = text; t['ko'] = ko; t['src'] = SRC[s]; tot[s] += 1
    text = norm(' '.join(t['id'] for t in d['turns']))
    for x in d['expressions']:
        if norm(x['id']) not in text: err.append(f"표현 사라짐: {x['id']}")
    lost = [w for w in pool if len(w) > 3 and w in base_text and w not in text]   # 서너 글자 이하는 다른 낱말 속에 잡혀 믿을 수 없다 — 커버률은 coverage_new_id.py 로
    if lost: err.append('넣을 낱말 사라짐: ' + ', '.join(lost))
    if err:
        bad += 1; print(i, '·', ' | '.join(err)); continue
    d['written_by'] = 'cg' if any(t['src'].startswith('gemma') for t in d['turns']) else 'c'   # 글쓴이 표시(12-03): c = 밑글 그대로 · cg = 밑글 + 바꿔쓰기 모델
    json.dump(d, open(f'{D}/final/{i}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('확정', len(ids) - bad, '/', len(ids), '· 줄: 젬마 그대로', tot['g'], '· 젬마를 고침', tot['f'], '· 밑글', tot['b'], '· 밑글을 고침', tot['c'])
