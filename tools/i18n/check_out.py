#!/usr/bin/env python3
"""번역 담당의 스스로 검사 — data/i18n/out/<코드>.json 이 입력과 개수·자리표가 맞고 한글이 남지 않았는지."""
import json, re, sys
from pathlib import Path
R = Path(__file__).resolve().parents[2]
code = sys.argv[1]
full = len(sys.argv) > 2 and sys.argv[2] == 'full'   # full = 전부 다시 옮긴 판(data/i18n/out2, 원문 todo/full.json)
src = json.loads((R / 'data/i18n/todo' / ('full.json' if full else 'vi.json' if code == 'vi' else 'common.json')).read_text(encoding='utf-8'))
out = json.loads((R / f'data/i18n/{"out2" if full else "out"}/{code}.json').read_text(encoding='utf-8'))
PH = re.compile(r'\{[^{}]*\}'); HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]'); bad = []
for k in ('s', 't'):
    if len(out.get(k, [])) != len(src[k]):
        bad.append(f'{k}: 개수 {len(out.get(k, []))} ≠ {len(src[k])}'); continue
    for i, (a, b) in enumerate(zip(src[k], out[k])):
        if not isinstance(b, str): bad.append(f'{k}[{i}] 문자열 아님'); continue
        if not b: continue
        if sorted(re.findall(r'\{\d+\}', a)) != sorted(re.findall(r'\{\d+\}', b)): bad.append(f'{k}[{i}] 자리표 다름: {a!r} → {b!r}')
        if HAN.search(b): bad.append(f'{k}[{i}] 한글 남음: {b!r}')
empty = sum(1 for k in ('s', 't') for b in out.get(k, []) if b == '')
print('\n'.join(bad[:40]))
print('통과' if not bad else f'어긋남 {len(bad)}', '· 빈 값', empty)
sys.exit(1 if bad else 0)
