#!/usr/bin/env python3
"""앱 코드 맞추기 — 인도네시아어 저장소의 `lib` 를 말레이어 저장소로 그대로 옮긴다(2026-12-27).

  python3 tools/sync_ms.py           # 옮긴다(말레이어 저장소는 따로 시험·커밋)
  python3 tools/sync_ms.py --check   # 어긋난 파일만 보인다(어긋나면 종료 코드 1)

· 함께 쓰는 시험(TESTS)도 옮긴다.
· 고치는 곳은 늘 인도네시아어 쪽이다. 두 앱에서 다른 `lib` 파일은 언어 값 `lib/core/lang.dart` 하나뿐 — 이것은 옮기지 않는다.
· 말레이어 쪽에 커밋 안 된 `lib` 변경이 있으면 덮지 않고 멈춘다. 원본에 없는 파일은 이름만 알리고 지우지 않는다.
"""
import subprocess
import sys
from pathlib import Path

ID = Path(__file__).resolve().parents[1]
MS = ID.parent / 'ms'
OWN = {'core/lang.dart'}
# 두 앱이 함께 쓰는 시험 — 패키지 이름만 바꿔 옮긴다. 언어 자료를 보는 시험은 앱마다 따로 둔다.
TESTS = ['art_borrow', 'art_download_ask', 'dialogue_scene_art', 'essential_series', 'late_script', 'purchase_replace', 'shared_code', 'speaker_label', 'startup', 'sync_screen']


def main():
    src = {str(p.relative_to(ID / 'lib')): p.read_bytes() for p in (ID / 'lib').rglob('*.dart')}
    dst = {str(p.relative_to(MS / 'lib')): p.read_bytes() for p in (MS / 'lib').rglob('*.dart')}
    diff = sorted(k for k, v in src.items() if k not in OWN and dst.get(k) != v)
    for n in TESTS:
        k = f'../test/{n}_test.dart'
        src[k] = (ID / 'lib' / k).read_bytes().replace(b'package:indo_universe/', b'package:malay_universe/')
        dst[k] = (MS / 'lib' / k).read_bytes() if (MS / 'lib' / k).exists() else None
        if src[k] != dst[k]: diff.append(k)
    extra = sorted(k for k in dst if k not in src)
    if '--check' in sys.argv:
        for k in diff: print('다름', k)
        for k in extra: print('말레이어에만 있음', k)
        print(f'파일 {len(src)}개 · 다름 {len(diff)} · 말레이어에만 {len(extra)}')
        return 1 if diff or extra else 0
    dirty = subprocess.run(['git', '-C', str(MS), 'status', '--porcelain', '--', 'lib'], capture_output=True, text=True, check=True).stdout.splitlines()
    dirty = [l[3:].removeprefix('lib/') for l in dirty if l[3:].removeprefix('lib/') not in OWN]
    if dirty and '--force' not in sys.argv:
        print('말레이어 저장소에 커밋 안 된 변경이 있어 멈춤(확인한 뒤 --force):', *dirty, sep='\n  ')
        return 1
    for k in diff:
        (MS / 'lib' / k).parent.mkdir(parents=True, exist_ok=True)
        (MS / 'lib' / k).write_bytes(src[k])
    print(f'옮김 {len(diff)}개')
    for k in extra: print('원본에 없음(확인 뒤 지울 것):', k)
    return 0


if __name__ == '__main__':
    sys.exit(main())
