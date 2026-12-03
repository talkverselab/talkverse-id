#!/usr/bin/env python3
"""전부 다시 옮긴 판(data/i18n/out2/<코드>.json, 원문 todo/full.json)을 번역 원고 data/i18n/tr/<코드>.json 으로 — 그 언어의 옛 번역을 통째로 바꾼다.

  python3 tools/i18n/merge_full.py        # out2 에 있는 언어만. 다음: tools/i18n/pack_ui.py
2026-12-03 밤 사용자 「메뉴전부다시」 — 화면 문구는 전부 한 모델로 다시 옮긴다(옛 번역·다른 앱에서 가져온 것 안 씀)."""
import json
from pathlib import Path
I = Path(__file__).resolve().parents[2] / 'data/i18n'
src = json.loads((I / 'todo/full.json').read_text(encoding='utf-8'))
for p in sorted((I / 'out2').glob('*.json')):
    out = json.loads(p.read_text(encoding='utf-8'))
    if any(len(out.get(k, [])) != len(src[k]) for k in ('s', 't')):
        print(p.stem, '개수가 달라 건너뜀'); continue
    tr = {k: {a: (b if isinstance(b, str) else '') for a, b in zip(src[k], out[k])} for k in ('s', 't')}
    (I / 'tr' / f'{p.stem}.json').write_text(json.dumps(tr, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    print(p.stem, '문장', sum(1 for v in tr['s'].values() if v), '/', len(src['s']), '틀', sum(1 for v in tr['t'].values() if v), '/', len(src['t']))
