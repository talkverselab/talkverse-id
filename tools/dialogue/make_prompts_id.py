#!/usr/bin/python3
"""새 회화(섀도잉용) 편별 요청문 만들기 — 2026-12-03 처음부터 새로 씀(옛 재작성 프롬프트·뼈대는 지움).
  python3 tools/dialogue/make_prompts_id.py [편id...]   → data/review/prompts/<편id>.md (편을 안 주면 아직 안 쓴 편 전부)
- 방 규칙(한 번만 보냄) = tools/dialogue/prompt_rules_id.md, 편 목록 = tools/dialogue/episodes_id.json(레벨·묶음·상대·상황 한 줄).
- 넣을 낱말: data/freq/level_words_id.json(L1 129~390 · L2 391~875 · L3 876~1,062위) 가운데 **이미 쓴 새 회화(assets/data/dialogues/L*/)에 아직 안 나온 낱말**을
  순위 순으로 남은 편에 고르게 나눠 준다. 편당 후보는 넉넉히 주고 「자연스러운 것만 N개 이상」(억지로 다 넣게 하면 앞뒤가 안 맞음).
  10편쯤 쓸 때마다 다시 돌리면 남은 낱말이 남은 편으로 다시 나뉜다. L3 편은 L2 에서 남은 낱말도 받는다.
- 요청문은 짧게: 상황 한 줄 · 형식·줄 수 · 넣을 낱말 한 줄 · 「반전이나 심쿵」 한 줄."""
import glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
EPS = json.load(open(f'{R}/tools/dialogue/episodes_id.json', encoding='utf-8'))
WORDS = json.load(open(f'{R}/data/freq/level_words_id.json', encoding='utf-8'))   # [순위, 낱말, 뜻, 레벨]
FORM = {'L1': ('채팅', '8줄', 4, 7), 'L2': ('연애 위주의 긴 채팅·대화', '8~12줄', 8, 14), 'L3': ('장면 회화', '12~16줄', 4, 18)}   # 형식, 줄 수, 최소 낱말, 후보 수
OUT = f'{R}/data/review/prompts'


def written():
    """이미 쓴 새 회화: 편 id → 대사에 나온 낱말(소문자 낱말·그 안의 어근 문자열 포함 여부로 느슨하게 본다)."""
    got = {}
    for p in glob.glob(f'{R}/assets/data/dialogues/L[1-3]/**/*.json', recursive=True):
        d = json.load(open(p, encoding='utf-8'))
        got[d['id']] = ' '.join(re.findall(r'[a-z]+', ' '.join(t.get('id', '') for t in d.get('turns', [])).lower()))
    return got


def main():
    got = written(); text = ' '.join(got.values())
    left = [w for w in WORDS if w[1] not in text]
    todo = [e for e in EPS if e['id'] not in got and (not sys.argv[1:] or e['id'] in sys.argv[1:])]
    todo = [e for e in todo if 'words' not in e and not os.path.exists(f"{R}/data/dialogue_new/ep/{e['id']}.json")]   # 낱말을 손으로 정한 보충 편·이미 밑글이 있는 편은 요청문을 다시 만들지 않는다
    rest = [e for e in EPS if e['id'] not in got and 'words' not in e]
    os.makedirs(OUT, exist_ok=True)
    pool = {}; carry = []
    for lv in ('L1', 'L2', 'L3'):
        eps = [e for e in rest if e['level'] == lv]; ws = carry + [w for w in left if w[3] == lv]; k = FORM[lv][3]
        for i, e in enumerate(eps):
            pool[e['id']] = ws[i::len(eps)][:k]          # 순위가 고르게 섞이도록 건너뛰며 나눔
        used = {w[1] for e in eps for w in pool[e['id']]}
        carry = [w for w in ws if w[1] not in used]      # 못 준 낱말은 다음 레벨로
    for e in todo:
        f, n, k, _ = FORM[e['level']]; ws = pool[e['id']]
        s = (f"[ID {e['id']}] 섀도잉 회화 1편.\n"
             f"상황: {e['who']}\n"
             f"형식: {e['level']} {f} · {n} · A = {{name}}(학습자), B = {re.sub(r' *\(.*\)', '', e['b'])}\n"
             f"넣을 낱말(자연스러운 것만 골라 {min(k, len(ws))}개 이상): " + ', '.join(f'{w[1]}({w[2]})' for w in ws) + '\n'
             '회화 공부가 재밌도록 반전이나 심쿵 포인트를 넣어 주세요.\n')
        open(f"{OUT}/{e['id']}.md", 'w', encoding='utf-8').write(s)
    print('요청문', len(todo), '편 · 남은 낱말', len(left), '· 어느 편에도 못 준 낱말', len(carry))


if __name__ == '__main__':
    main()
