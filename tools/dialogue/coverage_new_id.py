#!/usr/bin/env python3
"""새 회화(data/dialogue_new/ep) + L0 문장의 절벽구간 커버률(기본형으로 셈 — 빈도표와 같은 쪼개기·묶기).
  ~/.venvs/id-corpus/bin/python tools/dialogue/coverage_new_id.py [--missing]   → 구간·낱말 수·나온 수·% (+ data/dialogue_new/coverage.json)
구간: L0 1~128 · L1 129~390 · L2 391~875 · L3 876~1,062(확정 12-02). L0 은 「자주 쓰는 문장」 200개도 함께 센다."""
import contextlib, glob, io, json, os, re, runpy, sys, tempfile
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
table = os.path.expanduser('~/corpus/id/full/lang_id_freq_full.csv')
_argv, sys.argv = sys.argv, ['cliff_report_id.py', table, tempfile.mkdtemp()]
with contextlib.redirect_stdout(io.StringIO()):
    G = runpy.run_path(f'{R}/tools/freq/cliff_report_id.py')
sys.argv = _argv
words, lemma, ko = G['words'], G['lemma'], G['ko']
BAND = [('L0', 1, 128), ('L1', 129, 390), ('L2', 391, 875), ('L3', 876, 1062)]
toks = lambda s: [x for w in re.findall(r"[a-zA-Z'-]+", re.sub(r'\{\w+\}', ' ', s)) for x in lemma(w.lower())]
seen = {}   # 낱말 → 처음 나온 편
for s in json.load(open(f'{R}/assets/data/sentences/id_l0_sentences.json', encoding='utf-8'))['sentences']:
    for t in toks(s['id']): seen.setdefault(t, 'L0문장')
eps = sorted(glob.glob(f'{R}/data/dialogue_new/final/*.json'))
for p in eps:
    d = json.load(open(p, encoding='utf-8'))
    for t in d['turns']:
        for x in toks(t['id']): seen.setdefault(x, d['id'])
out = {'episodes': len(eps), 'bands': []}
for n, a, b in BAND:
    ws = words[a - 1:b]; hit = [w for w in ws if w in seen]
    out['bands'].append({'level': n, 'words': len(ws), 'met': len(hit), 'pct': round(len(hit) / len(ws) * 100, 1), 'missing': [w for w in ws if w not in seen]})
    print(n, len(ws), len(hit), f"{len(hit) / len(ws) * 100:.1f}%")
    if '--missing' in sys.argv: print('  없음:', ', '.join(f'{w}({ko.get(w, "")})' for w in ws if w not in seen))
json.dump(out, open(f'{R}/data/dialogue_new/coverage.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
