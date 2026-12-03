#!/usr/bin/python3
"""새 회화를 한 편씩 GB10 젬마에 보내 줄마다 바꿔 말한 문장 2개를 받는다(2026-12-03 uk 전달 규격).
  python3 tools/dialogue/paraphrase_id.py [--wait]     data/dialogue_new/ep/<id>.json → data/dialogue_new/para/<id>.json(받은 그대로: {"줄 번호": ["…","…"]})
- 한 번에 한 편만(동시에 여러 개 금지 — 전 세션이 한 줄로 선다). 제한 30분, 실패하면 5분 뒤 다시(편마다 3번까지).
- --wait: 아직 안 쓴 편이 있으면 2분마다 다시 보고 110편이 다 될 때까지 돈다. 멈춤 = data/dialogue_new/PAUSE 파일.
- 검토(뜻·말투·레벨·글자·문법)는 받은 뒤 따로 한다. 여기서는 받기만."""
import glob, json, os, re, subprocess, sys, time, urllib.request
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
D = f'{R}/data/dialogue_new'; URL = 'http://100.84.94.23:11434/api/chat'
ALL = [e['id'] for e in json.load(open(f'{R}/tools/dialogue/episodes_id.json', encoding='utf-8'))]
log = lambda *a: print(time.strftime('%H:%M:%S'), *a, flush=True)
SYS = ('You are a native speaker of Indonesian from Jakarta. For each numbered line of the dialogue, write 2 paraphrases in Indonesian: '
       'the same meaning, the same speaker, the same register (formal stays formal, casual stays casual), the same difficulty and similar length, '
       'natural spoken Indonesian that fits the lines before and after. Each paraphrase must differ in wording from the original and from the other. '
       'Keep {name} exactly as written. No emoji, no digits, no brackets, no explanations. '
       'Answer with JSON only: {"1": ["...", "..."], "2": ["...", "..."], ...} with every line number.')


def ask(d):
    lines = '\n'.join(f"{t['num']} {t['speaker']}: {t['id']}  (= {t['ko']})" for t in d['turns'])
    body = {'model': 'gemma4:31b-it-qat', 'stream': False, 'think': False, 'format': 'json', 'options': {'temperature': 0.7, 'num_ctx': 4096},
            'messages': [{'role': 'system', 'content': SYS},
                         {'role': 'user', 'content': f"Situation (Korean): {d['title']}. A = learner {{name}}, B = {d['b']}. Level {d['level']}.\n\n{lines}"}]}
    rq = urllib.request.Request(URL, json.dumps(body).encode(), {'Content-Type': 'application/json'})
    out = json.load(urllib.request.urlopen(rq, timeout=1800))['message']['content']
    j = json.loads(re.search(r'\{.*\}', out, re.S).group(0))
    got = {str(t['num']): [str(x).strip() for x in j.get(str(t['num']), []) if str(x).strip()][:2] for t in d['turns']}
    if sum(len(v) == 2 for v in got.values()) < len(got) * 0.8:
        raise ValueError('줄이 모자람 ' + out[:200])
    return got


def ok(i):
    r = subprocess.run([sys.executable, f'{R}/tools/dialogue/check_new_id.py', i], capture_output=True, text=True).stdout
    return '통과 1' in r


def main():
    wait = '--wait' in sys.argv; tries = {}
    os.makedirs(f'{D}/para', exist_ok=True)
    while True:
        if os.path.exists(f'{D}/PAUSE'):
            log('PAUSE'); return
        left = [i for i in ALL if not os.path.exists(f'{D}/para/{i}.json') and tries.get(i, 0) < 3]
        ready = [i for i in left if os.path.exists(f'{D}/ep/{i}.json') and time.time() - os.path.getmtime(f'{D}/ep/{i}.json') > 300 and ok(i)]
        if not ready:
            if not wait or not left:
                log('끝 — 받은 편', len(glob.glob(f'{D}/para/*.json')), '남음', len(left)); return
            time.sleep(120); continue
        i = ready[0]; t0 = time.time(); tries[i] = tries.get(i, 0) + 1
        try:
            got = ask(json.load(open(f'{D}/ep/{i}.json', encoding='utf-8')))
            json.dump(got, open(f'{D}/para/{i}.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
            log(i, '받음', int(time.time() - t0), '초')
        except Exception as e:
            log(i, '실패', tries[i], str(e)[:160]); time.sleep(300)


if __name__ == '__main__':
    main()
