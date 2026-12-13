#!/usr/bin/env python3
"""화면 열람 기록의 화면 목록을 tool/usage_catalog.json 으로 내보낸다(USAGE_LOG.md §앱 5, 2026-12-01).
  python3 tools/usage_catalog_id.py [빌드 번호]
화면 ID 와 tier 는 앱과 같은 기준 — lib/services/usage.dart(ID) · lib/widgets/lock.dart(회화는 편 파일의 free) · sense_course_screen.dart(freeSenseLevels).
  회화: 편 id. 옛 이야기는 L1_<ep>. 무료 = 편 파일에 free 가 붙은 편·옛 이야기.
  L0 자주 쓰는 문장: l0/day<n>(n = 상황 묶음 차례, id_l0_bundles.json — 12-13 하루 20문장에서 바꿈). 모두 무료.
  언어감각: sense/<회 id>. 무료 = 앞에서 freeSenseLevels 급과 참고. 다른 메뉴로 가는 단추(open)는 화면이 아니라 뺀다.
회화·언어감각이 늘거나 잠금 범위가 바뀌면 다시 내보내고 uk 세션에 알린다(올리기는 uk)."""
import glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
A = f'{R}/assets/data'
J = lambda p: json.load(open(p, encoding='utf-8'))
free_sense = J(f'{R}/assets/curriculum_id.json')['freeSenseLevels']
pages = []
add = lambda page, tier, title: pages.append({'page': page, 'tier': tier, 'title': title})
for f in sorted(glob.glob(f'{A}/dialogues/R*/*/*.json')):
    e = J(f)
    add(e['id'], 'free' if e.get('free') is True else 'pro', e.get('title') or e['id'])
old = J(f'{A}/dialogues/id/L1.json')
for e in old['episodes']:
    if e.get('turns'):
        add(f"{old.get('level', 'L1')}_{e['id']}", 'free', e.get('title') or e['id'])
for i, lv in enumerate([l for l in J(f'{A}/grammar/sense_course.json')['levels'] if l.get('lessons')]):
    for ls in lv['lessons']:
        if ls.get('open') is None:
            add(f"sense/{ls['id']}", 'free' if i < free_sense or ls.get('kind') == 'ref' else 'pro', f"S{lv['id'][1:]} {ls.get('title', '')}".strip())
for d, b in enumerate(J(f'{A}/sentences/id_l0_bundles.json')['sets'], 1):
    add(f'l0/day{d}', 'free', f"L0 자주 쓰는 문장 {d}. {b['title']}")
bad = [p['page'] for p in pages if not re.match(r'^[\w./:#-]{1,120}$', p['page'], re.A)]
assert not bad, bad
assert len({p['page'] for p in pages}) == len(pages), '겹치는 화면 ID'
out = {'pages': pages}
if len(sys.argv) > 1:
    out = {'build': int(sys.argv[1]), **out}
os.makedirs(f'{R}/tool', exist_ok=True)
json.dump(out, open(f'{R}/tool/usage_catalog.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('화면', len(pages), {t: sum(p['tier'] == t for p in pages) for t in ('free', 'pro')})
