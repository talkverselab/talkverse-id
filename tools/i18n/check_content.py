#!/usr/bin/env python3
"""뜻풀이 번역 담당의 스스로 검사 — data/i18n/content_out/<코드>/<묶음>.json 이 입력과 개수·자리표가 맞고 한글이 남지 않았는지."""
import json, re, sys
from pathlib import Path
R = Path(__file__).resolve().parents[2]
code, name = sys.argv[1], sys.argv[2]
src = json.loads((R / f'data/i18n/content_chunks/{name}.json').read_text(encoding='utf-8'))
out = json.loads((R / f'data/i18n/content_out/{code}/{name}.json').read_text(encoding='utf-8'))
PH = re.compile(r'\{[^{}]*\}'); HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]')
key = lambda x: '|' + x.rsplit('|', 1)[1] if '|' in x else x
bad = []
if len(out) != len(src): bad.append(f'개수 {len(out)} ≠ {len(src)}')
else:
    for i, (a, b) in enumerate(zip(src, out)):
        if not isinstance(b, str): bad.append(f'[{i}] 문자열 아님'); continue
        if not b: continue
        if sorted(map(key, PH.findall(a['ko']))) != sorted(map(key, PH.findall(b))): bad.append(f'[{i}] 자리표 다름: {a["ko"]!r} → {b!r}')
        if '|' in b and '|' not in a['ko']: bad.append(f'[{i}] 원문 꼬리 붙음: {b!r}')
        if HAN.search(PH.sub('', b)): bad.append(f'[{i}] 한글 남음: {b!r}')
print('\n'.join(bad[:40]))
print('통과' if not bad else f'어긋남 {len(bad)}', '· 빈 값', sum(1 for b in out if b == ''))
sys.exit(1 if bad else 0)
