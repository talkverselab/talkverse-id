#!/usr/bin/env python3
"""무료 편 표시 — data/review/free_episodes_id.json 대로 회화 편 파일에 "free": true 를 붙이거나 뗀다.
앱은 편 파일의 free 만 본다(lib/widgets/lock.dart). 편 파일은 서버 원고라, 돌린 뒤 tools/script_publish.py --publish 하면 새 빌드 없이 무료 편이 바뀐다."""
import glob, json, os, re
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
want = json.load(open(f'{R}/data/review/free_episodes_id.json', encoding='utf-8'))
n = {}
for f in sorted(glob.glob(f'{R}/assets/data/dialogues/R[0-4]/*/*.json')):
    raw = open(f, encoding='utf-8').read()
    e = json.loads(raw)
    reg = f.split('/')[-3]
    on = want.get(reg) == 'all' or e['id'] in (want.get(reg) or [])
    n.setdefault(reg, [0, 0])[1] += 1
    n[reg][0] += on
    if on == (e.get('free') is True):
        continue
    # 파일 모양(들여쓰기·줄)을 그대로 두려고 글자로 고친다.
    raw = re.sub(r'\n "free": (true|false),', '', raw, count=1)
    if on:
        raw = re.sub(r'(\n "id": "[^"]+",)', r'\1\n "free": true,', raw, count=1)
    assert (json.loads(raw).get('free') is True) == on, f
    open(f, 'w', encoding='utf-8').write(raw)
print({k: f'{a}/{b}' for k, (a, b) in n.items()})
