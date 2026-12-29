# Số thú săn được theo tỉ lệ chọn lối dấu chân, có tính nhịp lên chuồng (ESTIMATE)
import io, contextlib, random, statistics as st
with contextlib.redirect_stdout(io.StringIO()): exec(open('docs/b43/mo_hinh_bplus/bon_kieu_choi.py').read().split("def run(")[0])
def van(p, q, lich, R):
    tam = 0
    for d in sorted(PLAN):
        pen = sum(d >= x for x in lich)
        if 'D' in PLAN[d] and sum(c <= pen and d >= n for c, n in CON) > tam and R.random() < p and R.random() < q: tam += 1
    return tam
R = random.Random(1)
for ten, lich in NHIP.items():
    n = sum('D' in PLAN[d] and sum(c <= sum(d >= x for x in lich) for c, _ in CON) > 0 for d in PLAN)
    print(ten, 'ngày có D và đủ chuồng tối thiểu:', n)
    for p in (1, .75, .5, .25): print('  chọn D', p, {q: round(st.mean(van(p, q, lich, R) for _ in range(4000)), 1) for q in (.9, .7)})
