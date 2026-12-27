#!/usr/bin/env python3
"""화면 문구 번역 묶음 만들기 — data/i18n/tr/<코드>.json(번역 원고) → assets/data/i18n/<코드>.json(앱·서버 원고).

  python3 tools/i18n/pack_ui.py          # 검사하고 묶음을 쓴다

검사: 원본(data/i18n/ui_src.json)에 없는 키는 버리고, 자리표가 원문과 다른 틀·한글이 남은 번역은 빼고 알린다(앱에서는 한국어로 나온다).
묶음 형식 {"s": {한국어: 번역}, "t": [[한국어 틀, 번역 틀]]} — 틀은 긴 것부터(먼저 맞는 것을 쓴다).
학습 자료 번역(pack_content.py)을 바꿨으면 이 도구도 다시 돌린다(이름 틀을 함께 싣는다).
새 문구가 생기면 tools/i18n/extract_ui.py → 빠진 키만 번역(data/i18n/TRANSLATE_BRIEF.md) → tools/i18n/merge_out.py → 이 도구 → tools/script_publish.py --publish.
"""
import glob
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HAN = re.compile('[가-힣]')
PH = re.compile(r'\{\d+\}')


def main():
    src = json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))
    S, T = set(src['s']), set(src['t'])
    # 코드에서는 빠졌지만 이미 깔린 빌드가 쓰는 문구 — 서버 묶음에서 빼면 그 빌드에 한국어가 나온다
    old = set(json.loads((ROOT / 'data/i18n/keep_ko.json').read_text(encoding='utf-8')))
    S |= old; T |= old
    out_dir = ROOT / 'assets/data/i18n'
    FIX = json.loads((ROOT / 'data/i18n/fix.json').read_text(encoding='utf-8'))
    out_dir.mkdir(parents=True, exist_ok=True)
    for p in sorted(glob.glob(str(ROOT / 'data/i18n/tr/*.json'))):
        code = Path(p).stem
        d = json.loads(Path(p).read_text(encoding='utf-8'))
        d.setdefault('s', {}).update(FIX.get(code, {}))
        s = {k: v for k, v in d.get('s', {}).items() if k in S and v and not HAN.search(v) and v != k and sorted(re.findall(r'\{\d+\}', k)) == sorted(re.findall(r'\{\d+\}', v))}
        t, bad = [], 0
        for k, v in d.get('t', {}).items():
            if k not in T or not v: continue
            if sorted(PH.findall(k)) != sorted(PH.findall(v)) or HAN.search(v):
                bad += 1; continue
            t.append([k, v])
        t.sort(key=lambda x: -len(PH.sub('', x[0])))
        # 깔린 빌드(≤75)는 틀을 화면 문구 → 영어 뜻풀이 → 고른 언어 차례로 찾는다 — 이름 든 문장이 영어로 나오지 않게 고른 언어의 뜻풀이 틀을 화면 문구 뒤에 함께 싣는다(12-26)
        cp = ROOT / f'assets/data/i18n_content/{code}.json'
        have = {k for k, _ in t}
        names = [e for e in json.loads(cp.read_text(encoding='utf-8'))['t'] if e[0] not in have] if cp.exists() else []
        han = sum(1 for k, v in d.get('s', {}).items() if k in S and v and HAN.search(v))
        (out_dir / f'{code}.json').write_text(json.dumps({'s': s, 't': t + names}, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
        print(f'{code}: 문장 {len(s)}/{len(S)} · 틀 {len(t)}/{len(T)} · 이름 틀 {len(names)} · 뺀 틀 {bad} · 한글 남아 뺀 문장 {han}')


if __name__ == '__main__':
    main()
