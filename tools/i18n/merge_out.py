#!/usr/bin/env python3
"""번역 담당이 낸 번호순 목록(data/i18n/out/<코드>.json)을 번역 원고(data/i18n/tr/<코드>.json = {"s": {원문: 번역}, "t": {…}})로 합친다.

  python3 tools/i18n/merge_out.py [SEED_DIR]

SEED_DIR(없어도 됨) = 같은 원문을 이미 옮겨 둔 다른 앱의 번역 원고 폴더 — 원문이 글자까지 같은 것만 가져다 쓴다.
담당이 새로 옮긴 것이 먼저다. 다음: tools/i18n/pack_ui.py → tools/script_publish.py --publish.
"""
import json, sys
from pathlib import Path
R = Path(__file__).resolve().parents[2]
I = R / 'data/i18n'
src = json.loads((I / 'ui_src.json').read_text(encoding='utf-8'))
seed_dir = Path(sys.argv[1]) if len(sys.argv) > 1 else None
for p in sorted((I / 'out').glob('*.json')):
    code = p.stem
    todo = json.loads((I / 'todo' / ('vi.json' if code == 'vi' else 'common.json')).read_text(encoding='utf-8'))
    out = json.loads(p.read_text(encoding='utf-8'))
    seed = {}
    if seed_dir and (seed_dir / f'{code}.json').exists():
        seed = json.loads((seed_dir / f'{code}.json').read_text(encoding='utf-8'))
    tr = {}
    for k in ('s', 't'):
        if len(out.get(k, [])) != len(todo[k]):
            print(code, k, '개수가 달라 건너뜀'); continue
        new = dict(zip(todo[k], out[k]))
        tr[k] = {x: new.get(x) if new.get(x) is not None else seed.get(k, {}).get(x, '') for x in src[k]}
        tr[k] = {x: (v if isinstance(v, str) else '') for x, v in tr[k].items()}
    if len(tr) == 2:
        (I / 'tr').mkdir(exist_ok=True)
        (I / 'tr' / f'{code}.json').write_text(json.dumps(tr, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
        print(code, '문장', sum(1 for v in tr['s'].values() if v), '/', len(src['s']), '틀', sum(1 for v in tr['t'].values() if v), '/', len(src['t']))
