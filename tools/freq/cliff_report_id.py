#!/usr/bin/env python3
"""절벽구간 분석(2026-12-01 방식) — 끝 순위·경사도 + 지금 회화와의 맞춤 → JSON 두 개(아티팩트 데이터).
  ~/.venvs/id-corpus/bin/python tools/freq/cliff_report_id.py <전체 빈도표.csv(word,freq)> <출력 폴더>
분석만 한다. 앱의 구간·단원·기록 키는 바꾸지 않는다.
- 빈도표는 먼저 tools/freq/lemma_id.py 로 원형에 묶는다(사전에 없는 이름·외국어·오타는 뺌).
- 끝 순위: ~/talkverse/vi/tools/freq/cliff_levels.py 와 같은 계산(아래 levels). 단위 = 어근 1 + 접사 각 1(절벽 v2 와 같은 쪼개기).
- 회화: assets/data/dialogues/R*/ 편의 턴 대사(id). 줄 = 한 턴. 문장부호·{name}·그 편 등장인물 이름은 뺀다.
  낱말은 빈도표와 같은 쪼개기(tools/corpus/cliff_id.py 의 analyze)로 어근·접사 토큰으로 바꿔 순위와 맞춘다.
"""
import csv, glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
table, out = sys.argv[1], sys.argv[2]
# 쪼개기 함수만 빌려 온다(말뭉치를 읽는 부분 앞까지)
_src = open(f'{R}/tools/corpus/cliff_id.py', encoding='utf-8').read().split('\nsurf = Counter()')[0]
_argv, sys.argv = sys.argv, ['cliff_id.py', '-', '-']
G = {}
exec(compile(_src, 'cliff_id_head', 'exec'), G)
sys.argv = _argv
analyze, WORD = G['analyze'], G['WORD']

NAMES = ['L0A', 'L0B', 'L1', 'L2', 'L3', 'L4']


def ends(f, start, targets):
    base, s, o, ti = sum(f[start:]), 0, [], 0
    for i in range(start, len(f)):
        s += f[i]
        while ti < len(targets) and s / base * 100 >= targets[ti]:
            o.append(i); ti += 1
    return o


def levels(f):
    a, b = ends(f, 0, [55, 60])
    (l1,) = ends(f, b, [55])
    l2, l3, l4 = ends(f, l1, [60, 70, 80])
    return [a, b, l1, l2, l3, l4]


sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lemma_id as LM
raw = [(r['word'], int(r['freq'])) for r in csv.DictReader(open(table, encoding='utf-8-sig'))]
grouped, dropped, MP = LM.build(raw)          # 원형으로 다시 묶고, 사전에 없는 이름·외국어·오타는 뺀다
ROOTF = {w: c for w, c in raw if w in LM.DICT}
ranked = grouped.most_common()
words = [w for w, _ in ranked]; f = [c for _, c in ranked]
tot = sum(f); E = levels(f); rank = {w: i + 1 for i, w in enumerate(words)}
lvl_of = lambda rk: next((i for i, e in enumerate(E) if rk <= e), len(E))  # 6 = L4 밖


def lemma(w):
    """회화 낱말 → 빈도표와 같은 원형 토큰들. 가린 이름은 [] (셈에서 뺌), 묶지 못한 낯선 말은 그대로(= 모르는 낱말)."""
    o = []
    for t in analyze(w):
        if t in MP:
            m = MP[t]
            o += m if m is not None else ([] if t in LM.HIDDEN else [t])
        elif LM.is_affix(t) or t in LM.DICT:
            o.append(t)
        else:
            o += LM.regroup(t, 1, ROOTF) or [t]
    return o

# 회화
eps = []
for p in sorted(glob.glob(f'{R}/assets/data/dialogues/R*/*/*.json')):
    d = json.load(open(p, encoding='utf-8'))
    skip = {w for n in (d.get('speakers') or {}).values() for w in WORD.findall(str(n).lower())}
    lines = []
    for t in d['turns']:
        s = re.sub(r'\{[^}]*\}|\([^)]*\)', ' ', t.get('id') or '').lower()
        toks = [x for w in WORD.findall(s) if w not in skip for x in lemma(w)]
        if toks:
            lines.append([lvl_of(rank[x]) if x in rank else 7 for x in toks])  # 7 = 빈도표에 없음
    eps.append((d['id'], d.get('region', ''), lines, {x for t in d['turns'] for w in WORD.findall(re.sub(r'\{[^}]*\}|\([^)]*\)', ' ', t.get('id') or '').lower()) if w not in skip for x in lemma(w)}))
alltok = [x for _, _, ls, _ in eps for l in ls for x in l]
alllines = [l for _, _, ls, _ in eps for l in ls]
used = set().union(*[s for *_, s in eps])

levels_out, prev = [], 0
for i, (name, end) in enumerate(zip(NAMES, E)):
    share = sum(f[prev:end]) / tot * 100
    band = words[prev:end]
    levels_out.append({
        'level': name, 'from': prev + 1, 'to': end, 'words': end - prev, 'share': round(share, 2), 'cum': round(sum(f[:end]) / tot * 100, 2),
        'per100': round(share / (end - prev) * 100, 2),
        'known': round(sum(x <= i for x in alltok) / len(alltok) * 100, 1),                 # 그 구간까지 알면 회화 토큰 중 아는 비율
        'lines': round(sum(all(x <= i for x in l) for l in alllines) / len(alllines) * 100, 1),  # 모르는 낱말 없이 읽히는 줄
        'held': round(sum(w in used for w in band) / len(band) * 100, 1),                     # 회화가 담은 그 구간 낱말
    })
    prev = end

# 그래프 점(순위, 누적 %) — 세 가지 기준. 순위는 촘촘→성기게.
def curve(start, upto):
    base = sum(f[start:]); pts, s, step = [], 0, 1
    for i in range(start, upto):
        s += f[i]
        n = i - start + 1
        if n % step == 0 or i + 1 in E or i == upto - 1:
            pts.append([i + 1, round(s / base * 100, 2)])
        step = 1 if n < 60 else 5 if n < 400 else 20
    return pts
upto = min(len(f), int(E[-1] * 1.25))
charts = [
    {'key': 'all', 'title': 'L0 포함 — 전체 누적', 'start': 0, 'cuts': [[NAMES[0], E[0], 55], [NAMES[1], E[1], 60]], 'pts': curve(0, upto)},
    {'key': 'noL0', 'title': 'L0 제외 — 나머지를 100%로', 'start': E[1], 'cuts': [[NAMES[2], E[2], 55]], 'pts': curve(E[1], upto)},
    {'key': 'noL01', 'title': 'L0·L1 제외 — 나머지를 100%로', 'start': E[2], 'cuts': [[NAMES[3], E[3], 60], [NAMES[4], E[4], 70], [NAMES[5], E[5], 80]], 'pts': curve(E[2], upto)},
]
by_region = {}
for _, rg, ls, _ in eps:
    by_region.setdefault(rg, []).extend(x for l in ls for x in l)
KO = {'R0': '왕초보', 'R1': '초보', 'R2': '중급', 'R3': '고급', 'R4': '최상급'}
regions = [{'region': rg, 'label': KO.get(rg, rg), 'tokens': len(v), 'known': [round(sum(x <= i for x in v) / len(v) * 100, 1) for i in range(6)]} for rg, v in sorted(by_region.items())]

ko = {}
for r in csv.DictReader(open(f'{R}/assets/data/freq/lang_id_cliff2000.csv', encoding='utf-8')):
    ko[r['word']] = r['ko'] if r['kind'] != 'hidden' else ''
ko.update({'N-': '입말 능동 접두사(meN- 의 입말 꼴: nyari·nunggu)', '-in': '입말 접미사(-kan·-i 의 입말 꼴: bantuin)', 'ku-': '내가 ~(aku 의 붙는 꼴: kubilang)'})
os.makedirs(out, exist_ok=True)
json.dump({'lang': 'id', 'types': len(words), 'tokens': tot, 'rawTypes': len(raw), 'droppedTypes': sum(v is None for v in MP.values()), 'droppedShare': round(dropped / sum(c for _, c in raw) * 100, 2), 'episodes': len(eps), 'turns': len(alllines), 'dialogueTokens': len(alltok),
           'outside': round(sum(x >= 6 for x in alltok) / len(alltok) * 100, 1), 'ends': E, 'levels': levels_out, 'charts': charts, 'regions': regions},
          open(f'{out}/cliff_id.json', 'w', encoding='utf-8'), ensure_ascii=False)
json.dump([[i + 1, words[i], ko.get(words[i], ''), lvl_of(i + 1), 1 if words[i] in used else 0] for i in range(E[-1])],
          open(f'{out}/cliff_id_words.json', 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
print('끝 순위', E, '· 낱말 종류', len(raw), '→', len(words), '· 뺀 몫', round(dropped / sum(c for _, c in raw) * 100, 2), '%')
for o in levels_out:
    print(o)
print('회화', len(eps), '편', len(alllines), '줄', len(alltok), '토큰 · L4 밖', sum(x >= 6 for x in alltok))
