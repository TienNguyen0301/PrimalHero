# Bốn kiểu chơi dưới luật B+ sau phản biện (ESTIMATE). Dùng lại hàm của kinh_te_cu.py và bảng của luan_phien_g.py
import io, contextlib
THU_MUC = 'docs/b43/mo_hinh_bplus/'
exec(open(THU_MUC + 'kinh_te_cu.py').read().split("for p in 'ABCD' :")[0])
g = open(THU_MUC + 'luan_phien_g.py').read().split("print('ngay dau truoc 46:'")[0]
with contextlib.redirect_stdout(io.StringIO()): exec(g.replace('def sim(', 'def simG('))
PLAN = {d: tuple('M' if x in 'GS' else x for x in v) for d, v in P.items()}; PLAN[41] = PLAN[42] = ('D', 'R')
# 14 con săn: (chuồng cần theo MD-03 mới, ngày có cờ truyện)
CON = [(1,7),(1,7),(2,7),(2,7),(2,7),(2,10),(3,14),(3,14),(3,20),(3,26),(3,34),(3,34),(3,41),(3,41)]
NHIP = {'nhu bot': (9,12,25), 'don chuong': (7,9,14)}
GIA_CHUONG = (50, 100, 200)
PRI = {'A tham hiem':'RDAM', 'B tho san':'ARDM', 'C xay dung':'MRAD', 'D thuan thu':'DARM', 'xen ke':None}
def run(pri, nhip='nhu bot', f=0.25, q=0.9, chinh=2.0, phu=0.8, thieu=lambda d: 'go' if d % 2 or d >= 26 else 'da'):
    a = dict(go=0, da=0, gold=0, core=0, gear=0); tam = 0.0; out = {}; cnt = dict.fromkeys('DRAM', 0); alt = 0
    lich = NHIP[nhip]
    for d, r, c, L in days():
        S, _ = defs(d, r, c, L); av, cl = S; k = None
        if d in PLAN:
            opt = list(PLAN[d]); pen = sum(d >= x for x in lich)
            co = sum(p <= pen and d >= n for p, n in CON) - tam > 0.5
            if 'D' in opt and not co:                      # không có thú để theo: D thành mạch, KHÔNG thành A
                o = [x for x in opt if x != 'D'][0]; opt = ['R' if o == 'M' else 'M', o]
            if pri: k = min(opt, key=pri.index)
            else: k = opt[alt % 2]; alt += 1
            cnt[k] += 1
        hard = 1.35 if k in ('R', 'A') else 1.0           # R, A: thêm quái, nên đồ quái rơi cũng thêm
        w = f * av / 2; go = w + esum(cl, 'wood') * hard; da = w + esum(cl, 'stone') * hard
        if k == 'M':
            if thieu(d) == 'go': go += w * (chinh - 1); da += w * (phu - 1)
            else: da += w * (chinh - 1); go += w * (phu - 1)
        gold = esum(cl, 'gold') * hard + nightgold(d, r, c, L) + 15 + 3*d + 16 + 22 + 18.75 + 55/7
        boar = d >= 2 and d not in RESC
        core = GATE.get(d, 0) + boar + (1 if d in (5,13,25) else 2 if d in (40,45) else 0) + (d in RESC) + (d in (8,14,22,28))
        rolls = boar + (d >= 9) + 0.8 + (2 if d in BOSS else 0) + (d in RESC)
        gear = rolls * gear_e(d); gold += 10 * boar
        if k == 'R': gold += 20; gear += 2 * gear_e(d)
        if k == 'A': core += 2
        if k == 'D':
            b = int(tam + 1e-9); tam += q; go += 12*q; da += 12*q
            core += sum(b < z <= int(tam + 1e-9) for z in (4, 8, 12))
        for x, v in zip(('go','da','gold','core','gear'), (go, da, gold, core, gear)): a[x] += v
        if d in (13, 25, 40, 45): out[d] = {x: round(v) for x, v in a.items()} | {'thu': round(tam, 1)}
    return out, cnt
def troi(R): return [(x, y) for x in R for y in R if x != y and all(R[x][k] >= R[y][k] for k in R[x])]
if __name__ == '__main__':
    print('Luật cũ, lối dữ :', sim('A')[0][45]); print('Luật cũ, an toàn:', sim('C')[0][45])
    for nhip in NHIP:
        print('\n== nhịp chuồng:', nhip); R = {}
        for n, p in PRI.items():
            o, c = run(p, nhip); R[n] = o[45]; print(n, c); [print('  ', d, o[d]) for d in o]
        print('kiểu trội mọi mặt:', troi(R) or 'không có')
    print('\nNhạy: hệ số thu f, mức mạch')
    for f in (.2, .25, .35):
        for m in ((1.6,.8), (1.8,.7), (2.0,.8)):
            R = {n: run(p, f=f, chinh=m[0], phu=m[1])[0][45] for n, p in PRI.items()}
            print(f, m, {n: R[n]['go'] + R[n]['da'] for n in R}, troi(R) or 'không trội')
