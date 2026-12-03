#!/usr/bin/env python3
"""전 앱 공용 화면 문구 번역표(~/talkverse/_shared/menu)를 우리 번역 원고 data/i18n/tr/<코드>.json 에 반영.

  python3 -I tools/i18n/apply_menu.py            # 바꿀 것만 센다
  python3 -I tools/i18n/apply_menu.py --write    # 원고를 고친다 → 이어서 pack_ui.py

원문이 같으면 표의 번역(shared 먼저, app/id 가 우선). 값이 "" 인 것은 지금 번역을 그대로 둔다(지어 채우지 않는다).
자리표가 원문과 다르거나 한글이 남은 값은 쓰지 않고 목록으로 알린다(표는 uk 것 — 고치지 않는다).
fix.json 의 같은 키는 표에 값이 있으면 지운다(pack_ui 가 fix 를 덮어써 표가 묻히므로).
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MENU = Path.home() / 'talkverse/_shared/menu'
HAN = re.compile('[가-힣]')
PH = re.compile(r'\{\d+\}')


def load(p):
    return json.loads(p.read_text(encoding='utf-8')) if p.exists() else {}


def main():
    write = '--write' in sys.argv
    src = load(ROOT / 'data/i18n/ui_src.json')
    fix_path = ROOT / 'data/i18n/fix.json'
    fix = load(fix_path)
    drop = []
    for p in sorted((ROOT / 'data/i18n/tr').glob('*.json')):
        code = p.stem
        table = {**load(MENU / f'shared/{code}.json'), **load(MENU / f'app/id/{code}.json')}
        d = load(p)
        changed = same = blank = absent = 0
        bad = []
        for part in ('s', 't'):
            for k in src[part]:
                if k not in table:
                    absent += 1
                    continue
                v = table[k]
                if not v:
                    blank += 1
                    continue
                if sorted(PH.findall(k)) != sorted(PH.findall(v)) or HAN.search(v):
                    bad.append((k, v))
                    continue
                if k in fix.get(code, {}):
                    drop.append((code, k, fix[code].pop(k), v))
                if d.setdefault(part, {}).get(k) == v:
                    same += 1
                else:
                    d[part][k] = v
                    changed += 1
        print(f'{code}: 바꿈 {changed} · 같음 {same} · 표가 비움 {blank} · 표에 없음 {absent} · 못 씀 {len(bad)}')
        for k, v in bad[:6]:
            print('    못 씀', repr(k), '→', repr(v))
        if write:
            p.write_text(json.dumps(d, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    for x in drop:
        print('fix.json 에서 뺌', x)
    if write and drop:
        fix_path.write_text(json.dumps(fix, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')


main()
