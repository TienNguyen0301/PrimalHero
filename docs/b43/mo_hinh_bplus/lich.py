# Bảng luân phiên của GAMEPLAY_DEPTH_BPLUS 3.3: in lịch, kiểm không loại nào quá 2 ngày chọn đường liền (ngày 3–39)
CY = ['DR','DM','RA','DA','DM','RM']
ROUTE = [7,8,10,11,12,15,16,17,18,20,21,22,23,24,27,28,29,30,31,32,34,35,36,37,38,39]
P = {3: 'RM'} | {d: CY[i % 6] for i, d in enumerate(ROUTE)} | {41: 'DR', 42: 'DR'}
if __name__ == '__main__':
    print(' '.join(f'{d}:{P[d]}' for d in sorted(P)))
    for t in 'DRAM':
        r = m = 0
        for d in sorted(P):
            if d > 39: break
            r = r + 1 if t in P[d] else 0; m = max(m, r)
        print(t, 'số ngày', sum(t in v for v in P.values()), 'liền nhiều nhất', m); assert m <= 2
