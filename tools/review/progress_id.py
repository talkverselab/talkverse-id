#!/usr/bin/env python3
"""「인도네시아어 절벽구간과 진행률」 페이지 — 베트남어 페이지와 같은 차례·표·그래프(사용자 12-02 「베트남어와 똑같은 형식으로」).
  ~/.venvs/id-corpus/bin/python tools/review/progress_id.py <출력 HTML> [전체 빈도표.csv]
본보기 ~/talkverse/_shared/cliff_progress_sample_vi.html · ~/talkverse/vi/tools/review/progress_vi.py (읽기만). 스타일은 그 페이지 것을 그대로 쓴다.
차례: ① 레벨의 뜻과 회화 목표 ② 레벨별 낱말 목표 ③ 구간 표·끊는 법(+ 고를 안 · 구간별 특징) ④ 그래프 3개(3,000 낱말까지) ⑤ 낱말 목록. 회화별 커버율은 넣지 않는다.
**구간은 사용자 확정 전** — ①② 와 ③④⑤ 는 베트남어 확정 방식으로 낸 값(임시)이고, 12-01 방식 값은 「고를 안」 표에 함께 둔다. 분석만 한다(앱 구간·단원·기록 키는 그대로)."""
import contextlib, datetime, html, io, json, os, re, runpy, sys, tempfile
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
sys.path.insert(0, f'{R}/tools')
from rd_id import rd
out_html = sys.argv[1]
table = sys.argv[2] if len(sys.argv) > 2 else os.path.expanduser('~/corpus/id/full/lang_id_freq_full.csv')
_argv, sys.argv = sys.argv, ['cliff_report_id.py', table, tempfile.mkdtemp()]
with contextlib.redirect_stdout(io.StringIO()):
    G = runpy.run_path(f'{R}/tools/freq/cliff_report_id.py')
sys.argv = _argv
e = html.escape
words, F, rank, lemma, WORD, KOG = G['words'], G['f'], G['rank'], G['lemma'], G['WORD'], G['ko']
SV, S12 = G['S']                         # 베트남어 확정 방식 · 12-01 방식
E = SV['ends']; tot = sum(F); XM = 3000
LV = ['L0', 'L1', 'L2', 'L3', 'L4']; END = {'L0': E[1], 'L1': E[2], 'L2': E[3], 'L3': E[4], 'L4': E[5]}
START = {'L0': 0, 'L1': E[1], 'L2': E[2], 'L3': E[3], 'L4': E[4]}
col = {'L0': 'c0', 'L1': 'c2', 'L2': 'c3', 'L3': 'c5', 'L4': 'c6', '밖': 'c4'}
N = lambda v: f'{v:,}'
is_affix = lambda t: t.endswith('-') or t.startswith('-') or t == 'RED'

# 옛 회화를 임시로 나눔 — 베트남어 기준과 같은 규칙: 낱말(종류)의 90% 이상을 알고 그 레벨 밖 낱말이 4종류 이하이면서,
# 그 레벨 구간의 낱말을 L2 는 3종류 이상, L3 는 4종류 이상 쓰는 편만 L1~L3 에 남기고 나머지는 L4.
def level_of(types):
    for l, need in (('L1', 0), ('L2', 3), ('L3', 4)):
        known = [t for t in types if rank.get(t, 10 ** 9) <= END[l]]
        own = [t for t in types if START[l] < rank.get(t, 10 ** 9) <= END[l]]
        if len(known) >= 0.9 * len(types) and len(types) - len(known) <= 4 and len(own) >= need:
            return l
    return 'L4'


EP = {}
for i, rg, lines in G['eps']:
    EP[i] = (level_of({t for l in lines for t in l}), {t for l in lines for t in l})
cnt = {l: sum(v[0] == l for v in EP.values()) for l in LV}
seen = {l: set().union(*[v[1] for v in EP.values() if v[0] == l] or [set()]) for l in LV}
l0s = json.load(open(f'{R}/assets/data/sentences/id_l0_sentences.json', encoding='utf-8'))['sentences']
l0 = {x for s in l0s for w in WORD.findall(s['id'].lower()) for x in lemma(w)}
allseen = set().union(*seen.values()) | l0
GOAL = {'L0': ('화자들이 가장 많이 쓰는 문장', '자주 쓰는 문장', None), 'L1': ('챗으로 갈 수 있는 교두보', '짧은 채팅(8줄)', 40), 'L2': ('친구를 만들 수 있는 교두보', '연애 위주의 긴 채팅·대화(8~12줄)', 30),
        'L3': ('일상 회화 가능', '장면 회화(12~16줄)', 40), 'L4': ('원하는 분야의 이야기 가능', '다섯 주제로 나눔', None)}   # 사용자 12-02(전 언어 같은 방식). 편 수는 기준일 뿐
PCT = 95
meter = lambda a, b, c: f'<div class="mt"><span class="{c}" style="width:{(a / b * 100 if b else 0):.0f}%"></span></div><span class="mv">{a}/{b} · {(a / b * 100 if b else 0):.0f}%</span>'


def drow(l):
    g = GOAL[l]
    if l == 'L0':
        return f'<tr><th><span class="dot {col[l]}"></span>L0</th><td class="tx">{g[0]}</td><td class="tx">{g[1]}</td><td>문장 {len(l0s)}개</td><td class="m">—</td><td class="tx">기기 음성(녹음은 12-02 밤 묶음)</td></tr>'
    goal = meter(0, g[2], col[l]) if g[2] else '—'
    return f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td class="tx">{g[0]}</td><td class="tx">{g[1]}</td><td>{cnt[l]}편<span class="sub">옛 {cnt[l]} · 새 0</span></td><td class="m">{goal}</td><td class="tx">녹음 {cnt[l]}편</td></tr>'


def plan(l):
    if l == 'L0': return f'문장 {len(l0s)}개'
    if not GOAL[l][2]: return f'{cnt[l]}편<span class="sub">그대로</span>'
    return f'{cnt[l] + GOAL[l][2]}편<span class="sub">옛 {cnt[l]} + 새 {GOAL[l][2]}</span>'


WS, cum = {}, set(l0)
for l in LV:
    learn = words[START[l]:END[l]]; cum |= seen[l]
    lo, hi = (F[END[l] - 1], F[START[l]] if START[l] else 10 ** 12)
    WS[l] = dict(learn=len(learn), ex=sum(lo <= c <= hi for c in G['EXCL'].values()), upto=sum(w in cum for w in learn), any=sum(w in allseen for w in learn))


def wrow(l):
    w = WS[l]; goal = round(w['learn'] * PCT / 100); left = max(goal - w['upto'], 0); dn = f'문장 {len(l0s)}개' if l == 'L0' else f'{cnt[l]}편'
    if l == 'L4':
        return (f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td>{dn}</td><td>{plan(l)}</td><td>{w["learn"]:,}</td><td>{w["ex"]}</td><td>—</td>'
                f'<td class="m"><span class="mv">{w["upto"]}개 · 목표 없음</span></td><td>—</td><td class="m">{meter(w["any"], w["learn"], col[l])}</td></tr>')
    return (f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td>{dn}</td><td>{plan(l)}</td><td>{w["learn"]:,}</td><td>{w["ex"]}</td><td>{goal:,}</td>'
            f'<td class="m">{meter(w["upto"], goal, col[l])}</td><td>{left:,}</td><td class="m">{meter(w["any"], w["learn"], col[l])}</td></tr>')


# ③ 구간
LVL = SV['levels']
# L0A·L0B 는 L0 하나(사용자 12-03) — 빈도 도구가 내는 앞 두 줄을 합쳐 보인다. LEND = 합친 뒤의 마지막(L4) 줄.
_a, _b = LVL[0], LVL[1]
LVL = [{**_b, 'level': 'L0', 'from': _a['from'], 'words': _a['words'] + _b['words'], 'share': _a['share'] + _b['share'],
        'per100': round((_a['share'] + _b['share']) / (_a['words'] + _b['words']) * 100, 2)}] + LVL[2:]
LEND = LVL[-1]
bar1 = ''.join(f'<span class="{col[x["level"]]}" style="flex:{x["words"]}" title="{x["level"]}"></span>' for x in LVL)
bar2 = ''.join(f'<span class="{col[x["level"]]}" style="flex:{x["share"]:.1f}" title="{x["level"]}"><b>{x["level"]}</b></span>' for x in LVL) + f'<span class="rest" style="flex:{100 - LEND["cum"]:.1f}"></span>'
crow = ''.join(f'<tr><th><span class="dot {col[x["level"]]}"></span>{x["level"]}</th><td>{N(x["from"])}~{N(x["to"])}위</td><td>{N(x["words"])}</td><td>{x["share"]:.1f}%p</td><td>{x["cum"]:.1f}%</td><td>{x["per100"]:.1f}</td><td class="grp">{x["known"]:.1f}%</td></tr>' for x in LVL)
crow += f'<tr><th><span class="dot c4"></span>학습범위 밖</th><td>{N(E[5] + 1)}위~</td><td>{N(len(words) - E[5])}</td><td>{100 - LEND["cum"]:.1f}%p</td><td>100%</td><td>—</td><td class="grp">—</td></tr>'
pick = ''.join(f'<tr><th>{e(s["title"])}{"<span class=sub>이 페이지의 값</span>" if s is SV else ""}</th>' + ''.join(f'<td>{N(x)}</td>' for x in s['ends'][1:]) + f'<td>{N(s["ends"][5])}낱말</td><td>{s["levels"][5]["cum"]:.1f}%</td><td class="grp">{s["levels"][5]["known"]:.1f}%</td></tr>' for s in (SV, S12))
fr = lambda a, b: f'{N(F[a])}~{N(F[b - 1])}번'
FEAT = [   # 구간별 특징 — 숫자는 빈도표에서, 설명은 낱말을 보고 적은 것(2026-12-02 밤, 확정 구간 기준)
    ('L0', '말의 뼈대', f'대명사, 부정·의문·대답, 문장을 잇는 말, 허락·바람·짐작을 말하는 틀, 가장 흔한 호칭과 동사. 여기까지가 「자주 쓰는 문장」으로 배우는 범위입니다. {fr(0, E[1])}.', 'aku · tidak · apa · sudah · mau · jangan · boleh · mungkin'),
    ('L1', '기본 동사·형용사', f'몸으로 하는 동작, 가족·호칭, 시간, 기분을 말하는 낱말과 입말 어기사(kok · dong). {fr(E[1], E[2])}.', 'minum · takut · sakit · besok · adik · jatuh · selalu · sebentar'),
    ('L2', '생활 낱말', f'물건·몸·방향, 사람 사이의 일, 판단과 평가를 말하는 낱말. 가장 큰 구간입니다. {fr(E[2], E[3])}.', 'baju · kunci · kiri · bersih · gampang · malas · pindah · peduli'),
    ('L3', '장면 낱말', f'나이·관계·상황을 말하는 낱말과 장면마다 다른 것들 이름. {fr(E[3], E[4])}이라 한 편에 한두 번만 나옵니다.', 'dewasa · usia · situasi · kereta · belanja · bosan · musuh · kisah'),
    ('L4', '분야 낱말', f'여행·돈·일 같은 분야에 들어가야 쓰는 낱말. {fr(E[4], E[5])}뿐이라 순위가 우연에 가깝습니다.', 'bandara · bioskop · tunai · paket · kursi · telur · tukar · sederhana'),
]
frow = ''.join(f'<tr><th><span class="dot {col[n]}"></span>{n}</th><td class="tx"><b>{t}</b></td><td class="tx">{d}</td><td class="tx" lang="id">{x}</td></tr>' for n, t, d, x in FEAT)


def chart(x0, cuts, cols, lab):
    base = sum(F[x0:]); cum_, t_ = [], 0
    for x in F[x0:XM]: t_ += x; cum_.append(t_ / base * 100)
    Wd, H, l, r, t, b = 720, 300, 44, 14, 16, 34; pw = Wd - l - r; ph = H - t - b
    X = lambda rk: l + (rk - x0) / (XM - x0) * pw; Y = lambda p: t + ph - p / 100 * ph
    o = f'<svg viewBox="0 0 {Wd} {H}" role="img" aria-label="{lab}">'
    for p in (0, 20, 40, 60, 80, 100): o += f'<line x1="{l}" x2="{Wd - r}" y1="{Y(p):.1f}" y2="{Y(p):.1f}" class="g"/><text x="{l - 6}" y="{Y(p) + 4:.1f}" class="ax" text-anchor="end">{p}%</text>'
    prev = x0
    for i, c in enumerate(cuts + [XM]):
        pts = [(X(prev), Y(0))] + [(X(k), Y(cum_[k - x0 - 1] if k > x0 else 0)) for k in range(prev, c + 1, 2)] + [(X(c), Y(cum_[c - x0 - 1])), (X(c), Y(0))]
        o += f'<polygon points="{" ".join(f"{a:.1f},{q:.1f}" for a, q in pts)}" fill="var(--{cols[i]})" opacity=".8"/>'
        if i < len(cuts):
            up = 22 + (i % 2) * 14 if len(cuts) > 1 and cuts[-1] - cuts[0] < 400 else 22   # 가까운 두 선의 글자가 겹치지 않게
            o += f'<line x1="{X(c):.1f}" x2="{X(c):.1f}" y1="{Y(cum_[c - x0 - 1]) - up:.1f}" y2="{Y(0):.1f}" class="cut"/><text x="{X(c):.1f}" y="{Y(cum_[c - x0 - 1]) - up - 4:.1f}" class="ax" text-anchor="{"start" if X(c) < l + 60 else "middle"}">{c:,}위 · {cum_[c - x0 - 1]:.0f}%</text>'
        prev = c
    o += f'<polyline points="{" ".join(f"{X(k):.1f},{Y(cum_[k - x0 - 1]):.1f}" for k in range(x0 + 1, XM + 1, 3))}" fill="none" stroke="var(--fg)" stroke-width="1.6"/>'
    for xt in (x0 + 1, 1000, 2000, XM):
        if xt > x0: o += f'<text x="{X(xt):.1f}" y="{H - 12}" class="ax" text-anchor="middle">{xt:,}위</text>'
    return o + '</svg>'


leg = lambda ks: '<div class="leg">' + ''.join(f'<span><span class="dot {col.get(k, "c4")}"></span>{k}</span>' for k in ks) + '</div>'
c1 = sum(F[:E[1]]) / tot * 100; c2 = sum(F[:E[2]]) / tot * 100


def tiles(a, b):
    o = ''
    for i in range(a, b):
        w = words[i]
        o += f'<li><span class="rk">{i + 1}</span><span class="vi" lang="id">{e(w)}</span><span class="rd">{"" if is_affix(w) else e(rd(w))}</span><span class="ko">{e(KOG.get(w, ""))}</span></li>'
    return o


bands = [(x['level'], x['from'] - 1, x['to']) for x in LVL]
lists = ''.join(f'<details class="lv"><summary><span class="dot {col[n]}"></span><b>{n}</b><span class="sm">{N(a + 1)}~{N(b)}위 · 학습 {N(b - a)}개</span></summary><ul class="tiles">{tiles(a, b)}</ul></details>' for n, a, b in bands)
lists += f'<details class="lv"><summary><span class="dot c4"></span><b>학습범위 밖</b><span class="sm">{N(E[5] + 1)}~{N(XM)}위만 보임</span></summary><ul class="tiles">{tiles(E[5], XM)}</ul></details>'
EXR = {}
for x, c in G['EXCL'].most_common():
    EXR.setdefault(G['LM'].EXCLUDE.get(x, '기타'), []).append((x, c))
for why, xs in EXR.items():
    li = ''.join(f'<li class="x"><span class="rk">{c:,}번</span><span class="vi" lang="id">{e(x)}</span><span class="ko">{e(why)}로 제외</span></li>' for x, c in xs[:300])
    lists += f'<details class="lv"><summary><span class="dot c4"></span><b>제외 — {e(why)}</b><span class="sm">{N(len(xs))}개{" · 많이 나온 300개만 보임" if len(xs) > 300 else ""}</span></summary><ul class="tiles">{li}</ul></details>'
nog = sum(not KOG.get(w) for w in words[:E[5]])
sample = open(os.path.expanduser('~/talkverse/_shared/cliff_progress_sample_vi.html'), encoding='utf-8').read()
style = re.sub(r'<title>.*?</title>|<meta charset[^>]*>|<meta name="viewport"[^>]*>|</?(head|body|html)[^>]*>', '', sample[sample.index('<meta'):sample.index('<main>')], flags=re.S).replace('Be+Vietnam+Pro:wght@400;600;800&family=', '').replace('"Be Vietnam Pro",', '')
now = datetime.datetime.now().strftime('%Y년 %-m월 %-d일 %H:%M')
neps = len(EP)
# 새 회화 리뷰 진행(사용자 12-02 저녁 「진행률 아티팩트에 리뷰진행률도 올려 아티팩트 링크도 달아주고」) — 새 회화는 아직 쓰지 않았다(Grok 정지).
NEW = {'L1': (44, 0, 0), 'L2': (39, 0, 0), 'L3': (43, 0, 0)}   # (쓴 편, 사용자 리뷰 마침, 앱에 넣음) — 새 회화를 쓰면 여기를 고친다
OLD_REVIEW = 'https://talkverse.uk/talkverse/review/id/'
rrow = ''.join(f'<tr><th><span class="dot {col[l]}"></span>{l}</th><td class="m">{meter(NEW[l][0], GOAL[l][2], col[l])}</td><td>{NEW[l][1]}편</td><td>{NEW[l][0]}편</td><td class="tx">리뷰 페이지 없음 — 밑글 확정 {NEW[l][0]}편</td></tr>' for l in ('L1', 'L2', 'L3'))
rrow = (f'<tr><th><span class="dot c0"></span>L0</th><td class="m">{meter(len(l0s), len(l0s), "c0")}</td><td>—</td><td>{len(l0s)}문장</td>'
        f'<td class="tx">리뷰 없이 바로 게시(사용자 12-02) — 검수 페이지 없음</td></tr>') + rrow
review = f'''<section><h2>새 회화 리뷰 진행</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">쓴 편 수 / 목표</th><th>사용자 리뷰 마침</th><th>앱에 넣음</th><th style="text-align:left">리뷰 페이지</th></tr></thead><tbody>{rrow}</tbody></table></div>
<p class="mut" style="margin-top:10px">새 회화는 밑글 확정 126/126편입니다(12-03). 다시 읽어 어색한 줄만 고쳤습니다. 확정본으로 센 구간별 커버률은 L0 100% · L1 98.1% · L2 99.8% · L3 100%입니다. 앱에 넣었고(빌드에 들어감), 녹음은 아직 없어 기기 음성으로 나옵니다. 옛 회화 75편의 리뷰 페이지는 <a href="{OLD_REVIEW}">talkverse.uk/talkverse/review/id</a> 입니다(새 레벨 기준 전의 것).</p></section>'''
# 지금 상태(사용자 12-03 「진행률 아티팩트 모두 업데이트」) — 수치는 손으로 적는다. 바뀌면 여기를 고친다.
STATUS = [
    ('회화', '앱에 든 것 201편(옛 75 + 새 126) · 옛 이야기 2편', '새로 쓴 126편(L1 44 · L2 39 · L3 43)을 확정해 앱에 넣었습니다(12-03). 녹음과 장면 그림은 아직 없습니다.'),
    ('무료 범위', '무료 62편 · 이용권 139편', 'L0는 전부(14편), 그 뒤는 단계마다 절반 또는 5편씩(37 · 5 · 5 · 1편) 무료입니다. 무료 사용자의 단계 완료와 시험은 열 수 있는 편만으로 셉니다. 옛 이야기 2편(80줄)은 정해질 때까지 무료입니다.'),
    ('화면 목록', '226개 화면 — 무료 82 · 이용권 144', '열람 기록과 환불 기준에 쓰는 화면 목록입니다.'),
    ('화면 언어 — 문구', '한국어 + 번역 20개 언어', '화면 문구 881개(문장 839 · 틀 42). 언어마다 문장 712~742개와 틀 27개를 옮겼고, 나머지(한글로 적은 발음 표기 등)는 한국어로 나옵니다. 처음 켤 때 고르고 프로필에서 바꿉니다.'),
    ('화면 언어 — 뜻풀이', '영어 끝 · 19개 언어 대기', '회화 뜻·낱말 뜻·문법 설명 4,184문장. 영어는 전부 옮겼습니다. 다른 언어는 화면 문구만 번역돼 있고 뜻풀이는 한국어입니다.'),
    ('음성 — 녹음', '회화 643줄 · L0 문장 200개(남·여)', '앱에 든 회화 75편의 말하는 줄은 전부 남·여 녹음이 있습니다(녹음 파일 1,686개). 빠진 3줄은 이모지·음성메시지 표시 줄입니다.'),
    ('음성 — 기기 음성', '언어감각 예문 100문장 · 옛 이야기 80줄', '녹음 없이 기기 음성으로 읽습니다. 녹음으로 바꿀지는 정해지지 않았습니다.'),
    ('음성 — 대기', '새 회화 126편 — 1,492줄(남·여)', '만들 줄로 표시만 해 두었습니다. 그때까지 기기 음성으로 나옵니다.'),
    ('낱말 그림', '있음 1,939장', '절벽 낱말 1,983개 가운데 그림이 있는 것 916개, 없는 것 1,067개(기능어 포함). 낱말 그림 작업은 멈춰 있습니다.'),
    ('장면 그림', '있음 30편 · 없음 171편', '서버에 220장이 있고, 앱에 든 201편 가운데 그림이 붙는 것은 30편입니다. 장면 그림 작업은 멈춰 있습니다.'),
    ('마지막 빌드', '안드로이드 빌드 58(12월 3일)', '새 회화 126편 · 화면 언어 고르기 · 영어 뜻풀이 · 번역 언어에서 한글 독음 숨김 · 편마다 정한 무료 범위 · L0 통합이 들어 있습니다. iOS는 올리지 않았습니다.'),
]
TODO = [
    '서버 원고 올리기 허락 — 무료 편 표시와 번역 묶음을 빌드 없이 고치려면 필요합니다.',
    '화면 문구 번역을 더 좋은 모델로 다시 옮길지(지금 것은 값싼 모델로 옮긴 것).',
    'L0 과정을 12문장 묶음·지도 핀 방식으로 다시 만들지.',
    '회화 앞 「새 단어」·「문법 한 장」, 달성률 탭·배지, 부록, 말하기 시험 메뉴를 넣을지와 순서.',
    '한국이 드러나는 대사를 고칠지 — 공개 회화 3편, 언어감각 예문 2문장, 옛 이야기 10곳(고치면 음성도 다시).',
    '옛 이야기 2편을 무료로 둘지, 이용권으로 돌릴지.',
    '언어감각 예문 100문장을 녹음으로 바꿀지.',
    'iOS도 같이 올릴지.',
]
srow = ''.join(f'<tr><th style="text-align:left;white-space:nowrap">{a}</th><td style="text-align:left;white-space:nowrap"><b>{b}</b></td><td class="tx">{c}</td></tr>' for a, b, c in STATUS)
status = f'''<section><h2>지금 상태</h2>
<div class="tw"><table><thead><tr><th style="text-align:left">항목</th><th style="text-align:left">지금</th><th style="text-align:left">설명</th></tr></thead><tbody>{srow}</tbody></table></div>
<h2 style="margin-top:22px">사용자가 정할 것</h2><ol class="mut" style="margin:8px 0 0 18px;line-height:1.7">{''.join(f'<li>{t}</li>' for t in TODO)}</ol></section>'''
# 맨 위 두 줄(사용자 12-03 밤 「언어별진행률 아티팩트로 해놔」) — 바뀔 때마다 여기를 고쳐 다시 올린다.
TOP_CONV = '다 씀 126편(L1 44 · L2 39 · L3 43) — 앱에 넣음, 회화는 모두 201편'
TOP_BUILD = '58 끝(12월 3일) — <a href="https://apps.talkverse.uk/0wFAp/944">https://apps.talkverse.uk/0wFAp/944</a>'
top2 = f'''<section style="border:2px solid var(--c2);border-radius:12px;padding:12px 14px"><p style="margin:0;font-size:17px"><b>회화:</b> {TOP_CONV}</p><p style="margin:6px 0 0;font-size:17px"><b>빌드:</b> {TOP_BUILD}</p></section>'''
page = f'''<!DOCTYPE html><html lang="ko"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover">
<title>인도네시아어 절벽구간과 진행률</title>
{style}</head><body><main>
<header><h1>인도네시아어 절벽구간과 진행률</h1>
<p class="mut">{now} 기준입니다. 절벽구간은 12월 2일 밤 이 값으로 정했습니다(L0 1~{N(E[1])}위 · L1 ~{N(E[2])} · L2 ~{N(E[3])} · L3 ~{N(E[4])} · L4 ~{N(E[5])}위, 어근 단위). 인도네시아어는 어근 하나가 접사로 여러 낱말이 되므로(ajar → belajar · mengajar · pelajaran) 학습 범위를 어근 {N(E[5])}개로 잡았습니다. 회화는 {neps}편입니다.</p></header>
<section><h2>레벨의 뜻과 회화 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th style="text-align:left">뜻</th><th style="text-align:left">형식</th><th>지금 있는 것</th><th style="text-align:left">새로 쓰는 회화 / 목표</th><th style="text-align:left">음성</th></tr></thead><tbody>{"".join(drow(l) for l in LV)}</tbody></table></div>
<p class="mut" style="margin-top:10px">앱에 든 회화 {neps}편을 새 구간으로 나눠 본 것입니다(앱에는 아직 반영 전). 옛 회화는 장면(여행·생활·연애 등)을 먼저 정하고 쓴 것이라 대부분 L4에 두고, 쓸 만한 편만 L1~L3에 남깁니다. 낱말의 90% 이상을 알고 그 레벨 밖 낱말이 4종류 이하이면서, 그 레벨 구간의 낱말을 L2는 3종류 이상, L3는 4종류 이상 쓰는 편입니다. L1~L3의 나머지는 절벽구간 낱말에 맞춰 새로 씁니다. 목표 편 수(L1 40 · L2 30 · L3 40)는 기준일 뿐이라 조금 적거나 많아도 됩니다. 새 회화는 아직 쓰지 않았습니다. 인도네시아어는 방언판이 없어 마지막 칸에 음성을 적었습니다.</p></section>
{top2}
{status}
{review}
<section><h2>레벨별 낱말 목표</h2>
<div class="tw"><table><thead><tr><th>레벨</th><th>회화 편 수(지금)</th><th>회화 편 수(예정)</th><th>학습 낱말</th><th>제외</th><th>목표(95%)</th><th style="text-align:left">그 레벨까지 배우면서 만나는 낱말 / 목표</th><th>더 넣을 낱말</th><th style="text-align:left">전체 회화 어디에든 나오는 낱말</th></tr></thead><tbody>{"".join(wrow(l) for l in LV)}</tbody></table></div>
<p class="mut" style="margin-top:10px">「그 레벨까지 배우면서 만나는 낱말」은 이런 뜻입니다. 예를 들어 L1 줄은, L0 문장과 L1 회화를 모두 공부한 사람이 L1 낱말 {WS["L1"]["learn"]}개 가운데 실제로 한 번이라도 본 낱말 수입니다. 목표는 학습 낱말의 95%입니다. 「더 넣을 낱말」이 목표까지 남은 수이고, 새 회화로 채웁니다. L4는 주제별로 골라 배우는 단계라 낱말 목표를 두지 않습니다. 오른쪽 칸은 레벨과 상관없이 앱의 어느 회화·L0 문장에든 나오는 낱말 수입니다. 「제외」는 같은 빈도 자리에 있었지만 가르치지 않는 낱말(사람 이름·지명·감탄사·약어·외국어·조각) 수이고, 학습 낱말에는 들어가지 않습니다. 접사(meN-·-nya·-an 등)는 낱말 순위에서 빼고 「접사 체계」 메뉴와 L0 문장으로 배웁니다.</p></section>
<h1 style="margin-top:14px">절벽구간</h1>
<section><h2>구간 — L0 · L1 · L2 · L3 · L4</h2>
<div class="bars" style="margin-top:6px"><span class="lab">낱말 수</span><div class="bar">{bar1}</div><span class="lab">덮는 몫</span><div class="bar">{bar2}</div></div>
<div class="tw" style="margin-top:14px"><table><thead><tr><th>구간</th><th>빈도 순위</th><th>낱말 수</th><th>덮는 몫</th><th>전체 누적</th><th>낱말 100개당 %p</th><th class="grp">지금 회화 {neps}편에서 아는 낱말(누적)</th></tr></thead><tbody>{crow}</tbody></table></div>
<p class="mut" style="margin-top:10px">학습 범위는 1~{N(E[5])}위이고, 그 뒤는 학습범위 밖입니다.</p>
<p class="mut" style="margin-top:6px">끊는 법: L0는 전체의 60%. 그 뒤는 상위 2,500 어근을 모집단으로 놓고, L1은 L0를 뺀 나머지의 55%, L2 · L3 · L4는 L1까지 뺀 나머지의 60 · 70 · 80%(이탈리아어·러시아어와 같은 조건).</p>
<p class="mut" style="margin-top:6px">세는 법: 모든 낱말을 어근 사전으로 어근과 접사로 쪼개 원형에 묶었습니다. 입말 꼴도 표준 어근에 묶고(nyari → cari, bener → benar), 같은 말의 철자 변이는 하나로 합쳤습니다(gak·ngga·enggak → nggak). 접사(meN-·-nya·-an 등)는 낱말 순위에서 뺐습니다. 감탄사·지명·약어·종교 인사·사람 이름·조각은 「제외」로 따로 모았습니다. 사전에 없는 사람 이름·외국어·오타 {N(sum(v is None for v in G["MP"].values()))}종(전체 등장의 {G["dropped"] / sum(c for _, c in G["raw"]) * 100:.2f}%)은 셈에서 뺐습니다. 남은 낱말은 {N(len(words))}종입니다.</p>
<h2 style="margin-top:22px">견준 안</h2><div class="tw"><table><thead><tr><th>안</th><th>L0</th><th>L1</th><th>L2</th><th>L3</th><th>L4</th><th>학습 범위</th><th>전체 누적</th><th class="grp">회화에서 아는 낱말</th></tr></thead><tbody>{pick}</tbody></table></div>
<p class="mut" style="margin-top:8px">L0는 두 안이 같습니다. 12-01 방식은 모집단을 자르지 않고 전체 낱말로 같은 비율을 낸 것이라 뒤 구간이 훨씬 깁니다.</p>
<h2 style="margin-top:22px">구간별 특징</h2><div class="tw"><table><thead><tr><th>구간</th><th style="text-align:left">성격</th><th style="text-align:left">어떤 낱말인가</th><th style="text-align:left">보기</th></tr></thead><tbody>{frow}</tbody></table></div></section>
<section><h2>그래프 1 — L0 포함, 전체 낱말로</h2><div class="fig">{chart(0, [E[1]], ['c0', 'c4'], 'L0 포함')}{leg(['L0', '그 뒤'])}</div>
<p class="mut" style="margin-top:8px">세로는 전체 회화에서 차지하는 누적 몫입니다. 낱말 {N(E[1])}개가 {c1:.0f}%를 덮습니다.</p></section>
<section><h2>그래프 2 — L0 제외, {N(E[1] + 1)}위부터 남은 낱말로</h2><div class="fig">{chart(E[1], [E[2]], ['c2', 'c4'], 'L0 제외')}{leg(['L1', '그 뒤'])}</div>
<p class="mut" style="margin-top:8px">L0가 덮는 {c1:.0f}%를 빼고 남은 {100 - c1:.0f}%를 100%로 놓았습니다. 그래프는 전체 낱말 기준이라 선의 %는 모집단(상위 2,500 어근) 기준 55%보다 낮게 보입니다. {N(E[2])}위가 L1의 끝입니다.</p></section>
<section><h2>그래프 3 — L0 · L1 제외, {N(E[2] + 1)}위부터 남은 낱말로</h2><div class="fig">{chart(E[2], [E[3], E[4], E[5]], ['c3', 'c5', 'c6', 'c4'], 'L0·L1 제외')}{leg(['L2', 'L3', 'L4', '학습범위 밖'])}</div>
<p class="mut" style="margin-top:8px">L0 · L1이 덮는 {c2:.0f}%를 빼고 남은 {100 - c2:.0f}%를 100%로 놓았습니다. 모집단(상위 2,500 어근) 기준 60% · 70% · 80% 자리에서 끊어 L2 · L3 · L4가 됩니다. 그래프의 %는 전체 낱말 기준입니다.</p></section>
<section><h2>낱말 목록 — {N(E[5])}위가 기준</h2>
<p class="mut">{N(E[5] + 1)}위부터는 「학습범위 밖」으로 두었습니다. 가르치지 않을 낱말은 순위에서 빼고 맨 아래 「제외」에 이유와 함께 모았습니다(지우지 않음). 뜻이 비어 있는 낱말 {N(nog)}개는 아직 뜻풀이를 만들지 않은 것입니다. 독음은 규칙으로 바꾼 것이라 원어민 확인 전입니다. 접사에는 독음을 달지 않았습니다.</p>
<div style="margin-top:14px">{lists}</div></section>
</main></body></html>'''
open(out_html, 'w', encoding='utf-8').write(page)
print({l: cnt[l] for l in LV}, {l: (WS[l]['learn'], WS[l]['upto'], WS[l]['any']) for l in LV}, len(page))
