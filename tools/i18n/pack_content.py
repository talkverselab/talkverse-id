#!/usr/bin/env python3
"""학습 자료 뜻풀이 번역 → 앱 묶음 assets/data/i18n_content/<코드>.json (서버 원고로도 올라가 빌드 없이 고친다).

  python3 tools/i18n/pack_content.py

번역 = data/i18n/content_out/<코드>/<묶음>.json(번호순 목록, 입력 data/i18n/content_chunks/<묶음>.json 과 짝).
앱(lib/core/ui_lang.dart)은 화면 문구 묶음 뒤에 얹는다. 그래서 화면 문구와 같은 키는 뺀다(화면 문구가 이긴다).
`{name}` 이 든 문장은 앱이 이름을 넣은 뒤에 그리므로 틀(t)로 보낸다.
"""
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]')
PH = re.compile(r'\{[^{}]*\}')


def ph_key(x):
    return '|' + x.rsplit('|', 1)[1] if '|' in x else x


def main():
    ui = set(json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))['s'])
    drop = set(json.loads((ROOT / 'data/i18n/drop_ko.json').read_text(encoding='utf-8')))  # 원문에서 없앤 줄 가운데 묶음에도 남으면 안 되는 것(tv_01 옛 전화번호)
    out_dir = ROOT / 'assets/data/i18n_content'
    out_dir.mkdir(parents=True, exist_ok=True)
    for d in sorted((ROOT / 'data/i18n/content_out').iterdir()):
        if not d.is_dir(): continue
        s, t, empty, han, ph, todo = {}, [], 0, 0, 0, 0
        for c in sorted((ROOT / 'data/i18n/content_chunks').glob('*.json')):
            src = json.loads(c.read_text(encoding='utf-8'))
            p = d / c.name
            if not p.exists(): todo += len(src); continue
            out = json.loads(p.read_text(encoding='utf-8'))
            if len(out) != len(src): print(d.name, c.stem, '개수가 달라 건너뜀'); todo += len(src); continue
            for row, tr in zip(src, out):
                ko = row['ko']
                if ko in drop: continue
                if not tr: empty += 1; continue
                if HAN.search(PH.sub('', tr)): han += 1; continue
                if row.get('key'):  # 한국어 풀이 하나를 낱말 둘이 쓰는 것(배 = kapal·perut) — 이 낱말에만
                    s[f"{row['id']}|{ko}"] = tr
                    continue
                if ko in ui:
                    # 화면 문구와 같은 한국어 뜻(시·저·금·독 …)은 「낱말|뜻」 열쇠로 — 앱 UiLang.gloss 가 먼저 본다(NOTICES 12-09 05:20)
                    if row.get('id') and ' ' not in row['id'].strip(): s[f"{row['id'].strip()}|{ko}"] = tr
                    continue
                if sorted(map(ph_key, PH.findall(ko))) != sorted(map(ph_key, PH.findall(tr))): ph += 1; continue
                if '{name}' in ko:
                    t.append([ko.replace('{name}', '{0}'), tr.replace('{name}', '{0}')])
                else:
                    s[ko] = tr
        for k, v in json.loads((ROOT / 'data/i18n/gloss_extra.json').read_text(encoding='utf-8')).get(d.name, {}).items():
            s.setdefault(k, v)  # 뜻풀이 원본에 없는 낱말|뜻(발음 예시 jam·xenon 등)
        f = out_dir / f'{d.name}.json'
        f.write_text(json.dumps({'s': s, 't': t}, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
        print(f'{d.name}: 문장 {len(s)} · 이름 틀 {len(t)} · 빈 값 {empty} · 한글 남아 뺌 {han} · 자리표 달라 뺌 {ph} · 아직 안 온 묶음 {todo}문장 · {f.stat().st_size // 1024}KB')


if __name__ == '__main__':
    main()
