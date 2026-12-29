# Đêm có tên: đổi thành phần mà giữ tổng máu (lệch <=3%), số con tăng <=10%. Kiểm khả thi trên nights.json
import json, collections as C
D = 'game/data/'; N = json.load(open(D+'nights.json')); E = json.load(open(D+'enemies.json'))['items']
dem = N['nights'] + N['cave'] + N['lands']['3'] + N['lands']['4'] + N['lands']['5']
def mau(c): return sum(E[k]['hp']*n for k, n in c.items())
def cu(d):
    c = C.Counter()
    for x in dem[d-1]: c[x['kind']] += x['n']
    return c
def doi(d, ti_le):  # ti_le = phần số con là dơi
    c = cu(d); hp = mau(c); n = sum(c.values()); khac = {k: v for k, v in c.items() if k != 'cave_bat'}; best = None
    for b in range(0, n + 1):
        z = (hp - b*E['cave_bat']['hp']) / mau(khac)
        m = {k: max(0, round(v*z)) for k, v in khac.items()} | ({'cave_bat': b} if b else {})
        t = sum(m.values()); lech = abs(mau(m)-hp)/hp
        if t and t <= n*1.1 and lech <= .03 and (b/t >= ti_le if ti_le else b == 0): best = (m, t, round(100*b/t), round(100*lech, 1)); break
    print(d, 'cũ', dict(c), n, 'con', round(hp), 'máu | mới', best or 'KHÔNG ĐƯỢC')
for d in (17, 23): doi(d, 0)
for d in (21, 30, 37): doi(d, .5)
print('đêm 7 dơi %.0f%%, đêm 43 dơi %.0f%%' % (100*cu(7)['cave_bat']/sum(cu(7).values()), 100*cu(43)['cave_bat']/sum(cu(43).values())))
