#!/usr/bin/env python3
"""빈도표를 원형(레마) 기준으로 다시 묶는다(2026-12-01 「반드시 원형으로 묶어 센다」).
  ~/.venvs/id-corpus/bin/python tools/freq/lemma_id.py <전체 빈도표.csv(word,freq)> <출력.csv>   → word,freq (묶은 뒤) + 뺀 몫 출력
tools/corpus/cliff_id.py 가 낸 표는 이미 어근 + 접사로 쪼개져 있다. 여기서는 어근 사전에 없는 채 통째로 남은 낱말만 다시 본다.
 1) 접사·중첩 표지, 어근 사전에 있는 낱말 → 그대로.
 2) 입말 꼴·못 쪼갠 꼴 → 사전 어근으로 묶는다: 입말 비음 접두(nyari → N- + cari), -in(bantuin → bantu + -in), 입말 모음(bener → benar, sampe → sampai),
    ku-(kubilang → ku- + bilang), 그리고 분석기가 놓친 글말 접사(menangis → meN- + tangis).
 3) 그래도 사전에 없으면: 앱 절벽 단어 목록에서 사람이 뜻을 단 낱말(nggak·udah 같은 입말 낱말)만 남기고, 나머지(사람 이름·외국어·오타·조각)는 셈에서 뺀다.
"""
import csv, os, sys
from collections import Counter
import Sastrawi
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DICT = set(open(os.path.join(os.path.dirname(Sastrawi.__file__), 'Stemmer/data/kata-dasar.txt'), encoding='utf-8').read().split())
REVIEWED, HIDDEN = set(), set()
for r in csv.DictReader(open(f'{R}/assets/data/freq/lang_id_cliff2000.csv', encoding='utf-8')):
    (HIDDEN if r['kind'] == 'hidden' else REVIEWED).add(r['word']) if r['kind'] in ('hidden', 'root') and (r['kind'] == 'hidden' or r['ko']) else None
is_affix = lambda t: t.endswith('-') or t.startswith('-') or t == 'RED'

# (겉모양, 형태소, 되살릴 첫 글자 후보)
PRE = [('', None, ['']),
       ('nge', 'N-', ['']), ('ng', 'N-', ['', 'k']), ('ny', 'N-', ['s', 'c']), ('m', 'N-', ['p']), ('n', 'N-', ['t']),
       ('menge', 'meN-', ['']), ('meng', 'meN-', ['', 'k']), ('meny', 'meN-', ['s']), ('mem', 'meN-', ['', 'p']), ('men', 'meN-', ['', 't']), ('me', 'meN-', ['']),
       ('peng', 'peN-', ['', 'k']), ('peny', 'peN-', ['s']), ('pem', 'peN-', ['', 'p']), ('pen', 'peN-', ['', 't']), ('pel', 'per-', ['']), ('per', 'per-', ['']), ('pe', 'peN-', ['']),
       ('ber', 'ber-', ['']), ('ter', 'ter-', ['']), ('di', 'di-', ['']), ('ke', 'ke-', ['']), ('se', 'se-', ['']), ('ku', 'ku-', [''])]
SUF = [('', []), ('in', ['-in']), ('an', ['-an']), ('nya', ['-nya']), ('ku', ['-ku']), ('mu', ['-mu']), ('lah', ['-lah']), ('kan', ['-kan']), ('i', ['-i']),
       ('innya', ['-in', '-nya']), ('annya', ['-an', '-nya']), ('kannya', ['-kan', '-nya'])]


def vowels(b):
    yield b, 0
    i = b.rfind('e')
    if i > 0 and len(b) >= 4:
        yield b[:i] + 'a' + b[i + 1:], 1          # bener → benar, dateng → datang
    if b.endswith('e') and len(b) >= 4:
        yield b[:-1] + 'ai', 1                    # sampe → sampai, pake → pakai
    if b.endswith('o') and len(b) >= 4:
        yield b[:-1] + 'au', 1                    # kalo → kalau


def regroup(w, c, rootfreq):
    """사전에 없는 낱말(등장 c 번) → 형태소 목록, 못 묶으면 None. 잘못 묶지 않게 좁게 잡는다."""
    best = None
    for suf, st in SUF:
        if suf and (not w.endswith(suf) or len(w) - len(suf) < 3):
            continue
        body = w[:len(w) - len(suf)] if suf else w
        for pre, morph, restore in PRE:
            if pre and (not body.startswith(pre) or len(body) - len(pre) < 2):
                continue
            for first in restore:
                for root, vop in vowels(first + body[len(pre):]):
                    ops = (1 if pre else 0) + len(st) + vop
                    rf = rootfreq.get(root, 0)
                    if ops == 0 or root not in DICT:
                        continue
                    if len(root) < 4 and not (suf == 'in' and not pre and not vop and len(root) == 3 and rf >= 50):
                        continue
                    if vop and rf < 5 * c:               # 모음만 다른 꼴은 표준 꼴이 훨씬 흔할 때만(ribet → ribat 같은 우연 막기)
                        continue
                    if pre in ('m', 'n') and rf < c:      # 한 글자 비음 접두는 어근이 더 흔할 때만(이름 nania → tania 막기)
                        continue
                    if st in (['-i'], ['-an'], ['-ku'], ['-mu'], ['-lah']) and not pre and rf < c:
                        continue
                    key = (ops, -rf)
                    if best is None or key < best[0]:
                        best = (key, ([morph] if morph else []) + [root] + st)
    return best[1] if best else None


def build(rows):
    """rows = [(word, freq)] → (묶은 Counter, 뺀 토큰 수, 낱말 → 형태소 목록 또는 None)"""
    rootfreq = {w: c for w, c in rows if w in DICT}
    out, dropped, mp = Counter(), 0, {}
    for w, c in rows:
        if is_affix(w) or (w in DICT and w not in HIDDEN):
            toks = [w]
        elif w in HIDDEN:
            toks = None
        else:
            toks = regroup(w, c, rootfreq) or ([w] if w in REVIEWED else None)
        mp[w] = toks
        if toks is None:
            dropped += c
        else:
            for t in toks:
                out[t] += c
    return out, dropped, mp


if __name__ == '__main__':
    rows = [(r['word'], int(r['freq'])) for r in csv.DictReader(open(sys.argv[1], encoding='utf-8-sig'))]
    out, dropped, mp = build(rows)
    tot = sum(c for _, c in rows)
    with open(sys.argv[2], 'w', encoding='utf-8', newline='') as fo:
        wr = csv.writer(fo); wr.writerow(['word', 'freq']); wr.writerows(out.most_common())
    print(f'낱말 종류 {len(rows)} → {len(out)} · 뺀 종류 {sum(v is None for v in mp.values())} · 뺀 몫 {dropped / tot * 100:.2f}% · 다시 묶은 종류 {sum(v is not None and v != [w] for w, v in mp.items())}')
