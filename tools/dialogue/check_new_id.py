#!/usr/bin/python3
"""새 섀도잉 회화(data/dialogue_new/ep/<편id>.json) 검사. python3 tools/dialogue/check_new_id.py [편id...]
꼴: {"id","level","part","title"(한국어),"b","turns":[{"num","speaker":"A"|"B","id","ko","emotion"}],"expressions":[{"id","ko"}],"dictation":[줄 번호 3개],"kick"}"""
import glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EPS = {e['id']: e for e in json.load(open(f'{R}/tools/dialogue/episodes_id.json', encoding='utf-8'))}
EMO = set('neutral polite stiff cheerful amused teasing excited surprised shout tsukkomi annoyed sad worried flustered shy gentle'.split())
LIM = {'L1': (8, 8, 3, 8, 3, 3), 'L2': (8, 12, 4, 12, 4, 5), 'L3': (12, 16, 4, 16, 5, 7)}   # 줄 수 최소·최대, 낱말 최소·최대, 표현 최소·최대
norm = lambda s: re.sub(r'[^a-z0-9{} ]', '', s.lower().replace('-', ' '))


def pool(i):
    m = re.search(r'골라 (\d+)개 이상\): (.*)', open(f'{R}/data/review/prompts/{i}.md', encoding='utf-8').read())
    return int(m.group(1)), re.findall(r'([a-z]+)\(', m.group(2))


def check(i):
    err = []; p = f'{R}/data/dialogue_new/ep/{i}.json'
    if not os.path.exists(p):
        return ['파일 없음']
    d = json.load(open(p, encoding='utf-8')); e = EPS[i]; a, b, w0, w1, x0, x1 = LIM[e['level']]; T = d['turns']
    if not a <= len(T) <= b: err.append(f'줄 수 {len(T)}')
    if [t['num'] for t in T] != list(range(1, len(T) + 1)): err.append('줄 번호')
    for t in T:
        n = len(t['id'].split())
        if not w0 <= n <= w1: err.append(f"{t['num']}번 낱말 {n}")
        if re.search(r'[0-9()\[\]]|wkwk|[^\x00-\x7f’‘“”…é]', t['id']): err.append(f"{t['num']}번 글자")
        if t['emotion'] not in EMO: err.append(f"{t['num']}번 감정 {t['emotion']}")
        if t['speaker'] not in 'AB' or not t['ko'].strip(): err.append(f"{t['num']}번 화자·뜻")
        if re.search(r'korea|한국', t['id'] + t['ko'], re.I): err.append(f"{t['num']}번 한국")
    if {t['speaker'] for t in T} != {'A', 'B'}: err.append('화자 하나')
    text = norm(' '.join(t['id'] for t in T)); X = d.get('expressions', [])
    if not x0 <= len(X) <= x1: err.append(f'표현 {len(X)}')
    for x in X:
        if norm(x['id']) not in text: err.append(f"표현이 대사에 없음: {x['id']}")
    D = d.get('dictation', [])
    if len(D) != 3 or any(n not in range(1, len(T) + 1) for n in D): err.append('받아쓰기')
    k, ws = pool(i); hit = [w for w in ws if w in text]
    if len(hit) < k: err.append(f'넣을 낱말 {len(hit)}/{k} ({", ".join(hit)})')
    for f in ('title', 'kick'):
        if not d.get(f): err.append(f + ' 없음')
    return err


ids = sys.argv[1:] or sorted(EPS); bad = 0
for i in ids:
    e = check(i)
    if e: bad += 1; print(i, '·', ' | '.join(e))
print('검사', len(ids), '통과', len(ids) - bad)
