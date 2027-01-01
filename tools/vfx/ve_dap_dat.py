"""Vẽ tay sóng đập NẰM TRÊN ĐẤT (nhìn thẳng từ trên xuống): ve_dap_dat.py <ra.webp> [khung=16] [cột=4] [ô=256]
Khung 0-1 ngôi sao ngà (đỉnh sáng) · 2-6 gai tách khỏi tâm, gộp thành vành mảnh chạy ra đúng mép vùng đánh · 7-15 vành đứt thành vảy rồi hết.
Nằm trên đất nên quái đứng đè lên nó: sóng không bao giờ che mục tiêu. Mép vùng đánh = 0,90 nửa ô."""
import sys, os, numpy as np, cv2
from PIL import Image
ra = sys.argv[1]; n = int(sys.argv[2]) if len(sys.argv) > 2 else 16; cot = int(sys.argv[3]) if len(sys.argv) > 3 else 4; o = int(sys.argv[4]) if len(sys.argv) > 4 else 256
S = o * 4; hx = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32) / 255
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1)); MEP = .90
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32); X = (xx + .5) / S * 2 - 1; Y = (yy + .5) / S * 2 - 1; RR = np.hypot(X, Y); TH = np.arctan2(Y, X); px = 2. / S
def bang(v): return np.interp(TH, np.linspace(-np.pi, np.pi, len(v)), v).astype(np.float32)  # hàm theo góc → ảnh
T_ = np.linspace(-np.pi, np.pi, 1441)
def song(seed, *bac):  # sóng vòng kín: tổng vài bậc nguyên, biên lệch nhau
    r = np.random.default_rng(seed); return sum(b * np.sin(k * T_ + r.uniform(0, 6.28)) for k, b in bac)
def gai(seed, m, nhon):  # gai nhọn lệch nhau: m hướng, dài ngắn khác nhau
    r = np.random.default_rng(seed); g = np.linspace(-np.pi, np.pi, m, endpoint=False) + r.uniform(-.2, .2, m); d = np.where(np.arange(m) % 3 == 0, 1., r.uniform(.42, .78, m)); v = np.zeros_like(T_)
    for gi, di in zip(g, d): x = np.abs((T_ - gi + np.pi) % (2 * np.pi) - np.pi); v = np.maximum(v, di * np.clip(1 - x / (nhon * (.7 + .6 * di)), 0, 1) ** 1.5)
    return v
def rang(seed, m, cong):  # răng cưa xô một chiều: lưỡi bụi bị hất nghiêng, không đều
    r = np.random.default_rng(seed); ph = m * (T_ + np.pi) / (2 * np.pi) + .5 * song(seed + 1, (2, .5), (3, .4)); i = np.floor(ph).astype(int) % m; u = ph - np.floor(ph); h = r.uniform(.45, 1., m)[i]; return h * np.where(u < cong, (u / cong) ** 1.4, ((1 - u) / (1 - cong)) ** .7)
GAI, GAI2 = gai(4, 12, .30), gai(9, 9, .24); NEN = song(3, (2, .04), (3, .05), (5, .03)); RA, RB, RC = rang(5, 15, .72), rang(6, 15, .70), rang(7, 11, .30); DUT = song(8, (3, .5), (5, .34), (8, .24), (13, .14)); DUT = (DUT - DUT.min()) / np.ptp(DUT)
mat = lambda d: np.clip(d / px / 2.2 + .5, 0, 1)  # khoảng cách có dấu → mặt nạ mép sạch
O = []
for f in range(n):
    u = f / (n - 1.); A, B, C = (np.zeros((S, S), np.float32) for _ in range(3))  # A đất tối, B bụi sáng, C lõi ngà: mỗi lớp một hình
    if f <= 4:  # sao nện: gai đất bắn ra, rỗng dần từ giữa
        e = [.62, .95, 1., 1., 1.][f]; r0 = [0, 0, .30, .58, .80][f]
        for M, G_, k, lo in ((A, GAI, 1.02, .30), (B, GAI, .92, .25), (C, GAI2, .66, .17)):
            if M is C and f > 2: continue
            M[:] = mat(bang(MEP * e * (lo * (1 - .2 * f) + NEN + (k - lo) * G_ * (1 - .10 * f))) - RR) * mat(RR - bang(r0 * MEP * (1 + NEN * 2 + .22 * RC)) if r0 > 0 else RR + 1)
    if f >= 2:  # vành bụi: dày lúc vừa bung, mảnh dần khi chạm mép vùng đánh, rồi đứt từng khúc
        t = (f - 2) / (n - 3.); e = 1 - (1 - min(1, t * 2.4 + .36)) ** 2.6; R = MEP * e; day = (.30 * (1 - t) ** 1.3 + .035) * (.5 + .5 * e); con = np.clip((DUT - (t - .30) / .66) / .22, 0, 1) ** .7  # con: còn bao nhiêu bề dày ở hướng này
        for M, ng, tr, k in ((A, RA, RC, 1.), (B, RB, RC, .74), (C, RA, RB, .34)):
            if M is C and f > 6: continue
            d = day * con * k; ngoai = R * (1 + NEN * .25) + (ng - .6) * d * .55 + (.014 if M is A else 0); trong = ngoai - d * (.55 + .75 * tr)
            m = mat(np.minimum(bang(ngoai) - RR, RR - bang(trong))) * (bang(con) > .02); M[:] = np.maximum(M, m)
    P = np.zeros((S, S, 3), np.float32); al = np.zeros((S, S), np.float32)
    for m, c in ((A, '#8a6640' if f < 9 else '#8a6a48'), (B, '#e6cd9f'), (C, '#fff6dc')):
        m = cv2.GaussianBlur(m, (0, 0), S / o * .55)[..., None]; P = P * (1 - m) + hx(c) * m; al = al * (1 - m[..., 0]) + m[..., 0]
    P = cv2.resize(P, (o, o), interpolation=cv2.INTER_AREA); al = cv2.resize(al, (o, o), interpolation=cv2.INTER_AREA); W = cv2.GaussianBlur(al, (0, 0), 5); lo = cv2.GaussianBlur(P, (0, 0), 5) / np.maximum(W, 1e-4)[..., None]; lo[W < 2e-3] = hx('#b9965f')
    O.append(np.dstack([np.where(al[..., None] > .02, P / np.maximum(al, 1e-3)[..., None], lo), al]))
T = np.zeros((-(-n // cot) * o, cot * o, 4), np.float32)
for i, im in enumerate(O): T[i // cot * o:(i // cot + 1) * o, i % cot * o:(i % cot + 1) * o] = im
b8 = lambda x: (np.clip(x, 0, 1) * 255 + .5).astype(np.uint8); Image.fromarray(b8(T)).save(ra, quality=92, method=6, exact=True); a = T[..., 3:]; Image.fromarray(b8(T[..., :3] * a + hx('#7d6a48') * (1 - a))).save(ra.rsplit('.', 1)[0] + '_xem.png'); print(T.shape, os.path.getsize(ra) // 1024, 'KB')
