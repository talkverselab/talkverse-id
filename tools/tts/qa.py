#!/usr/bin/env python3
"""생성된 문장 조각을 받아쓰기로 검사하고, 나쁜 조각의 재생성 작업을 만든다(mlx-whisper 필요).
  python qa.py <wav폴더> <편id>... [--jobs <moss_jobs.json>]   결과는 <wav폴더>/qa.json 에 쌓인다(조각 → sim·dur·tries·ok)
소문자로 바꿔 글자·숫자만 남겨 견준다(띄어쓰기·문장부호 무시). 나쁨 = 비슷함 0.72 미만 또는 길이가 글자 수에 견줘 지나치게 길거나 짧음.
재생성본은 PC 의 out/id/retake/<편>/<조각>.t<N>.wav — 받아 온 뒤 다시 돌리면 가장 잘 나온 판을 본 파일로 고른다. 세 번 해도 나쁘면 가장 나은 판을 쓰고 qa.json 에 ok=false 로 남긴다."""
import difflib, glob, json, os, re, shutil, subprocess, sys
import mlx_whisper
import ttslib as L
M = 'mlx-community/whisper-large-v3-turbo'
TRIES = int(os.environ.get('TTS_TRIES', '3'))
HYP = {}   # 파일 → 받아쓴 글(군말 판정용)
norm = lambda s: re.sub(r'[^a-z0-9]', '', s.lower())   # 인도네시아어: 소문자화 뒤 공백·문장부호 제거


def dur(f):
    return float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f], capture_output=True, text=True).stdout or 0)


def peak(f):
    o = subprocess.run(['ffmpeg', '-hide_banner', '-i', f, '-af', 'volumedetect', '-f', 'null', '-'], capture_output=True, text=True).stderr
    m = re.search(r'max_volume: (-?[\d.]+) dB', o)
    return float(m.group(1)) if m else -99.0


def score(f, text):
    w = norm(text); d = dur(f)
    if d <= 0 or peak(f) < -30:            # 거의 무음으로 나온 조각(생성 실패)
        return 0.0, d
    if d > 2.2 + 0.17 * len(w) or d < 0.025 * len(w):   # 라틴 글자 하나 ≈ 0.07초
        return 0.0, d
    if len(w) <= 4:                       # 아주 짧은 말은 받아쓰기를 믿을 수 없다 — 길이만 본다
        return (1.0 if d <= 2.0 else 0.0), d
    raw = mlx_whisper.transcribe(f, path_or_hf_repo=M, language='id', condition_on_previous_text=False)['text']
    best = (-1.0, '')
    for g in num_variants(raw):   # 받아쓰기의 숫자(0812·9.500·7:30)를 읽기 후보로 바꿔 가장 가까운 것(12-21, CHANGES 12-09 ko 본보기와 같은 방식)
        g = norm(g); r = difflib.SequenceMatcher(None, w, g).ratio()
        if r > best[0]:
            best = (r, g)
    HYP[f] = best[1]
    return best[0], d


def num_reads(s):
    """숫자 덩어리 하나 → 읽기 후보(숫자 하나씩 · 수 전체 · 앞/뒤 두 자리로 나눈 시각)."""
    from make_plan import say, ONES
    c = {' '.join(ONES[int(x)] for x in s)}
    if len(s) <= 6:
        c.add(say(int(s)))
        if len(s) in (3, 4):
            c.add(say(int(s[:-2])) + ' ' + say(int(s[-2:])))
    return sorted(c)


def num_variants(raw):
    import itertools
    t = re.sub(r'(?<=\d)[.,:](?=\d)', '', raw)
    parts = re.split(r'(\d+)', t)
    nums = [i for i, x in enumerate(parts) if x.isdigit()]
    if not nums or len(nums) > 4:
        return [raw]
    out = []
    for combo in itertools.product(*[num_reads(parts[i]) for i in nums]):
        q = list(parts)
        for i, r in zip(nums, combo):
            q[i] = ' ' + r + ' '
        out.append(''.join(q))
    return out[:256] + [raw]


def _sig(f, text):
    import hashlib
    return hashlib.sha1(open(f, 'rb').read() + text.encode('utf-8') + b'num2').hexdigest()[:16]   # num2 = 숫자 읽기 후보 판(12-21) — 옛 점수 다시 매김


def main():
    a = sys.argv[1:]; jobs_out = None
    if '--jobs' in a:
        i = a.index('--jobs'); jobs_out = a[i + 1]; a = a[:i] + a[i + 2:]
    wav, eps = a[0], a[1:]
    qf = f'{wav}/qa.json'; Q = json.load(open(qf, encoding='utf-8')) if os.path.exists(qf) else {}
    jobs = []; bad = 0
    for ep in eps:
        for name, voice, emo, text in L.seg_files(ep):
            k = f'{ep}/{name}'; f = f'{wav}/{k}'; q = Q.setdefault(k, {'tries': 0})
            if not os.path.exists(f):
                q.update(sim=0.0, ok=False); bad += 1; continue
            sig = _sig(f, text)  # 캐시 키 = 파일 내용 + 대사(같은 이름으로 다시 만든 조각에 옛 점수가 남던 문제, 한국어앱 c6433c4 와 같은 수정 2026-11-23)
            if 'sim' not in q or q.get('sig') != sig:
                q['sim'], q['dur'] = score(f, text); q['sig'] = sig; q['hyp'] = HYP.get(f, '')
            for c in sorted(glob.glob(f'{wav}/retake/{k[:-4]}.t*.wav')):          # 받아 온 재생성본 중 더 나은 것을 본 파일로
                s, d = score(c, text)
                if s > q['sim']:
                    shutil.copy(c, f); q['sim'], q['dur'] = s, d; q['sig'] = _sig(f, text); q['hyp'] = HYP.get(c, '')
                os.remove(c)
            q['ok'] = q['sim'] >= 0.72
            w = norm(text)   # 군말 = 받아쓴 글이 대사보다 눈에 띄게 길거나, 길이 규칙에 걸림(sim 0) — pack --drop-extra 가 그 줄을 뺀다
            q['extra'] = (not q['ok']) and (q['sim'] == 0.0 or len(q.get('hyp', '')) > len(w) + max(3, len(w) // 5))
            if not q['ok']:
                bad += 1
                if q['tries'] < TRIES:
                    q['tries'] += 1
                    jobs.append({**L.job(ep, name, voice, emo, text, out=f"id/retake/{k[:-4]}.t{q['tries']}.wav"), 'seed': 42 + 97 * q['tries']})
    json.dump(Q, open(qf, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    if jobs_out:
        json.dump(jobs, open(jobs_out, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    print(f'QA 편 {len(eps)} 나쁨 {bad} 재생성 {len(jobs)}')


if __name__ == '__main__':
    main()
