#!/usr/bin/env python3
"""Vẽ tay (bằng đường cong có chủ đích) chuỗi lửa trại lặp kín: 24 khung 256x256, lưới 6x4.
Mỗi lớp màu có dáng riêng: sống lưỡi chữ S, sóng phình dồn từ gốc lên, vết khoét chữ C, mảnh lửa đứt rời teo dần.
Chạy: ve_tay_lua.py [--xem thu_muc]  -> game/tests/vfx_lab/lua_tay.webp (alpha thẳng); --xem ghép thêm tấm xem trước."""
import os, sys
import numpy as np, cv2
from PIL import Image

N, O, S, COT = 24, 256, 4, 6          # số khung, cỡ ô, vẽ gấp S lần, số cột
BIG = O * S
CX, GOC = 128.0, 256 * 0.89            # gốc lửa: giữa ô, cách đáy 11%
TAU = np.pi * 2
def song(x): return np.sin(TAU * x)
def muot(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def moi(): return np.zeros((BIG, BIG), np.uint8)
def to(m, pts, v=255):
    cv2.fillPoly(m, [np.round(np.asarray(pts) * S * 16).astype(np.int32)], v, cv2.LINE_AA, 4)

class Luoi:
    """Một lưỡi lửa. H cao, W nửa bề rộng, x lệch gốc, nghieng độ ngả ngọn, cong độ chữ S, pha, nhip số sóng/vòng."""
    def __init__(s, H, W, x=0.0, nghieng=0.0, cong=12.0, pha=0.0, so_song=1.15, cho=0.0, cao_dong=0.12):
        s.H, s.W, s.x, s.ng, s.cong, s.pha, s.ss, s.cho, s.cd = H, W, x, nghieng, cong, pha, so_song, cho, cao_dong
    def cao(s, th): return s.H * (1 + s.cd * song(th + s.pha) + 0.5 * s.cd * song(2 * th + s.pha * 2.3 + 0.2))
    def song_lung(s, t, th):
        x = CX + s.x * (1 - 0.55 * t) + s.ng * t ** 1.7 + 5.0 * t ** 3 * song(2 * th - t + s.pha) \
            + s.cong * t ** 0.85 * (song(s.ss * t - th - s.pha) + 0.22 * song(2.2 * t - 2 * th + s.pha * 3))
        y = GOC - s.cho - s.cao(th) * t
        return x, y
    def be_rong(s, t, th, ben):
        dang = (1 - t) ** 0.92 * (0.70 + 0.30 * muot(0.0, 0.22, t)) * (1 + 0.55 * np.sin(np.pi * np.clip(t * 1.5, 0, 1)) * 0.45)
        phinh = 1 + (0.30 * song(1.7 * t - th - s.pha + ben * 0.31) + 0.07 * song(3.1 * t - 2 * th + ben * 0.57 + s.pha)) * muot(0.08, 0.4, t)
        return s.W * dang * phinh
    def ve(s, m, th, dem=46):
        t = np.linspace(0, 1, dem); x, y = s.song_lung(t, th)
        dx, dy = np.gradient(x), np.gradient(y); L = np.hypot(dx, dy) + 1e-6; nx, ny = -dy / L, dx / L   # pháp tuyến hướng sang phải
        wr, wl = s.be_rong(t, th, 0), s.be_rong(t, th, 1)
        phai = np.stack([x + nx * wr, y + ny * wr], 1); trai = np.stack([x - nx * wl, y - ny * wl], 1)
        # đáy bo tròn dẹt, hơi lệch
        g = np.linspace(0, np.pi, 18)[1:-1]
        day = np.stack([x[0] - np.cos(g) * (wl[0] * (g > np.pi / 2) + wr[0] * (g <= np.pi / 2)), y[0] + np.sin(g) * s.W * 0.34], 1)
        day = day[::-1]; day[:, 0] = 2 * x[0] - day[:, 0]
        day = np.stack([x[0] + np.cos(g) * np.where(g < np.pi / 2, wr[0], wl[0]), y[0] + np.sin(g) * s.W * 0.34], 1)
        to(m, np.concatenate([trai, phai[::-1], day]))

def khoet(m, l, th, ben, lech, r, doc=0.62):
    """Vết khoét chữ C trên một mép, đi từ gốc lên ngọn; khoét bằng hiệu hai cung nên để lại móc nhọn hướng lên."""
    u = (th + lech) % 1.0
    t = 0.16 + doc * u
    rr = r * np.sin(np.pi * min(1, u * 1.08)) ** 0.8
    if rr < 1.5: return
    x, y = l.song_lung(np.array([t, t + 0.02]), th)
    w = l.be_rong(np.array([t]), th, 0 if ben > 0 else 1)[0]
    c = (float(x[0] + ben * (w + rr * 0.22)), float(y[0]))
    cv2.ellipse(m, (int(c[0] * S), int(c[1] * S)), (int(rr * 0.80 * S), int(rr * 1.75 * S)), ben * 27, 0, 360, 0, -1, cv2.LINE_AA)

def manh(m, th, lech, x0, y0, bay, lech_x, co, dai, huong):
    """Mảng lửa đứt: tách khỏi ngọn, bay lên, cong như dấu phẩy, teo rồi tắt."""
    u = (th + lech) % 1.0
    if u > 0.80: return
    v = u / 0.80
    c = co * (0.35 + 0.65 * muot(0, 0.14, v)) * (1 - v) ** 0.72
    if c < 0.7: return
    cx = CX + x0 + lech_x * v + huong * 7 * song(v * 0.9)
    cy = GOC - y0 - bay * v ** 0.88
    t = np.linspace(0, 1, 26)
    h = c * dai * (1 + 0.5 * v)
    xs = cx + huong * c * 1.25 * np.sin(np.pi * t * 1.25) * t - huong * c * 0.35
    ys = cy + h * 0.45 - h * t
    w = c * np.sin(np.pi * np.clip(t * 0.78 + 0.22, 0, 1)) ** 0.9
    p = np.stack([xs + w, ys], 1); q = np.stack([xs - w * 0.85, ys + c * 0.18], 1)
    to(m, np.concatenate([p, q[::-1]]))

# ---------------- dáng từng lớp ----------------
NGOAI = [Luoi(164, 39, -2, 6, 22, 0.00, 1.25),
         Luoi(112, 24, -27, -21, 11, 0.37, 1.05, cao_dong=0.20),
         Luoi(128, 25, 25, 19, 12, 0.68, 1.30, cao_dong=0.18),
         Luoi(64, 20, -31, -17, 7, 0.81, 0.8, cao_dong=0.24),
         Luoi(52, 19, 31, 16, 7, 0.15, 0.8, cao_dong=0.24)]
VANG = [Luoi(116, 26, 3, 5, 14, 0.14, 1.30, cho=2, cao_dong=0.15),
        Luoi(78, 15, -22, -11, 9, 0.55, 1.1, cho=3, cao_dong=0.22),
        Luoi(86, 14, 21, 12, 9, 0.88, 1.2, cho=4, cao_dong=0.22)]
KEM = [Luoi(68, 11, -7, 6, 10, 0.31, 1.15, cho=9, cao_dong=0.18),
       Luoi(42, 8, 12, 9, 7, 0.74, 1.0, cho=8, cao_dong=0.28),
       Luoi(30, 8, -21, -8, 5, 0.02, 1.0, cho=8, cao_dong=0.28)]

def mat_na(th):
    o = moi()
    for l in NGOAI: l.ve(o, th)
    khoet(o, NGOAI[0], th, 1, 0.05, 17); khoet(o, NGOAI[0], th, -1, 0.55, 19)
    khoet(o, NGOAI[1], th, -1, 0.30, 10); khoet(o, NGOAI[2], th, 1, 0.78, 11)
    # khe chữ S hẹp chẻ giữa các lưỡi, trồi từ gốc lên rồi mở ra ngoài thành móc
    for lech, x, r, huong in ((0.20, -15, 6.0, -1), (0.70, 17, 6.5, 1)):
        u = (th + lech) % 1.0; rr = r * np.sin(np.pi * u)
        if rr > 1.0:
            t = np.linspace(0, 1, 20)
            ys = GOC - 34 - 62 * u - 58 * t
            xs = CX + x + huong * (26 * t ** 1.8 + 13 * u) - huong * 5 * np.sin(np.pi * t)
            w = rr * np.sin(np.pi * np.clip(t * 0.86 + 0.02, 0, 1)) ** 0.8 * (0.45 + 0.9 * t)
            to(o, np.concatenate([np.stack([xs + w, ys], 1), np.stack([xs - w, ys], 1)[::-1]]), 0)
    # mảnh đứt: (lệch pha, x0, y0, quãng bay, trôi ngang, cỡ, độ dài, hướng móc)
    for a in ((0.00, 8, 150, 60, 12, 15.5, 2.5, 1), (0.52, -6, 134, 68, -15, 13.0, 2.7, -1),
              (0.30, -36, 96, 54, -12, 9.5, 2.4, -1), (0.77, 35, 104, 58, 12, 10.0, 2.3, 1)):
        manh(o, th, *a)
    v = moi()
    for l in VANG: l.ve(v, th)
    khoet(v, VANG[0], th, -1, 0.18, 10, 0.55); khoet(v, VANG[0], th, 1, 0.66, 9, 0.55)
    manh(v, th, 0.015, 9, 146, 58, 12, 7.0, 2.6, 1)
    manh(v, th, 0.535, -5, 130, 66, -15, 5.2, 2.6, -1)
    k = moi()
    for l in KEM: l.ve(k, th)
    khoet(k, KEM[0], th, 1, 0.42, 6, 0.5)
    return o, v, k

def hex_(s): return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255
yy, xx = np.mgrid[0:BIG, 0:BIG].astype(np.float32) / S
CAO = (GOC - yy) / 185.0   # 0 ở gốc, ~1 ở ngọn

def doc_mau(*diem):
    t = [d[0] for d in diem]; c = np.stack([hex_(d[1]) for d in diem])
    return np.stack([np.interp(CAO, t, c[:, i]) for i in range(3)], -1).astype(np.float32)
M_MEP = doc_mau((0.0, "c8371a"), (0.35, "e84a17"), (0.8, "ec461a"), (1.2, "e03c18"))
M_CAM = doc_mau((0.0, "f76c14"), (0.25, "ff8a18"), (0.55, "ff7a16"), (1.0, "f05a15"))
M_VANG = doc_mau((0.0, "ffa81e"), (0.18, "ffc62f"), (0.45, "ffbe2a"), (0.75, "ff9a1c"))
M_KEM = doc_mau((0.0, "ffd75a"), (0.12, "fff0ae"), (0.28, "fff7cf"), (0.45, "ffe277"))

def phu(P, A, mau, a):
    a = a[..., None]; P *= (1 - a); P += mau * a; A *= (1 - a[..., 0]); A += a[..., 0]

def mo(m, r): return cv2.GaussianBlur(m, (0, 0), r * S).astype(np.float32) / 255

def lui(m, r):  # co mặt nạ, đẩy xuống ít để viền trên đỉnh dày hơn đáy
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (int(r * S) * 2 + 1,) * 2)
    return cv2.erode(m, k, borderType=cv2.BORDER_CONSTANT, borderValue=0)

def net(th, o_trong):
    """Vài nét cọ chữ S trong thân cam và vàng: nét mảnh hai đầu nhọn, trôi lên theo sóng."""
    m = moi()
    for lech, x, r, huong, dai in ((0.0, -20, 2.6, -1, 34), (0.33, 17, 3.1, 1, 40), (0.62, -6, 2.0, 1, 28), (0.80, 28, 2.2, 1, 24), (0.48, -31, 2.0, -1, 22)):
        u = (th + lech) % 1.0; a = np.sin(np.pi * u) ** 0.7
        t = np.linspace(0, 1, 24)
        y = GOC - 16 - 92 * u - dai * t
        xs = CX + x * (1 - 0.35 * u) + huong * 6.5 * np.sin(TAU * (t * 0.7 - u * 0.5)) + huong * 5 * t
        w = r * a * np.sin(np.pi * t) ** 0.9
        to(m, np.concatenate([np.stack([xs + w, y], 1), np.stack([xs - w, y], 1)[::-1]]))
    return np.minimum(m, o_trong)

def khung(i):
    th = i / N
    o, v, k = mat_na(th)
    trong = lui(o, 3.1)
    v = np.minimum(v, lui(o, 5.5)) if True else v
    # mảnh vàng đã đứt vẫn nằm trong mảnh cam vì co mảnh nhỏ ít hơn
    o2, v2, _ = o, v, k
    k = np.minimum(k, lui(v, 3.0))
    P = np.zeros((BIG, BIG, 3), np.float32); A = np.zeros((BIG, BIG), np.float32)
    # đáy cong hình chén, gợn nhẹ theo khung: lửa ôm bếp thay vì đứng trên một đường phẳng
    dx = (xx - CX) / 58.0
    day = GOC + 7 - 27 * np.abs(dx) ** 2.2 + 5.5 * song(xx / 29.0 - th) + 3.5 * song(xx / 14.0 + 2 * th)
    mem = np.clip((day - yy) / 7.0, 0, 1).astype(np.float32)
    mo_ngon = 1 - 0.22 * muot(0.6, 1.25, CAO)
    mo_day = mem * mem * (3 - 2 * mem)   # đáy tan vào than hồng
    phu(P, A, M_MEP, mo(o, 0.3) * mo_ngon * mo_day)
    phu(P, A, M_CAM, mo(trong, 0.9) * mo_ngon * mo_day)
    n = mo(net(th, lui(o, 5.0)), 0.55)
    phu(P, A, M_MEP, n * 0.55 * mo_day)
    phu(P, A, M_VANG, mo(v, 1.0) * mo_day)
    phu(P, A, M_KEM, mo(k, 1.15) * mo_day)
    P = cv2.resize(P, (O, O), interpolation=cv2.INTER_AREA); A = cv2.resize(A, (O, O), interpolation=cv2.INTER_AREA)
    # alpha thẳng; vùng trong suốt loang màu cam để lọc/mipmap không viền tối
    C = P / np.maximum(A, 1e-4)[..., None]
    nen = cv2.GaussianBlur(P, (0, 0), 6) / np.maximum(cv2.GaussianBlur(A, (0, 0), 6), 1e-4)[..., None]
    nen[cv2.GaussianBlur(A, (0, 0), 6) < 2e-3] = hex_("d9441a")
    C = np.where((A > 0.02)[..., None], C, nen)
    A = np.where(A < 0.006, 0, A)
    return (np.clip(np.dstack([C, A]), 0, 1) * 255 + 0.5).astype(np.uint8)

def main():
    goc = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
    ks = [khung(i) for i in range(N)]
    hang = [np.hstack(ks[r:r + COT]) for r in range(0, N, COT)]
    tam = np.vstack(hang)
    Image.fromarray(tam, "RGBA").save(os.path.join(goc, "game/tests/vfx_lab/lua_tay.webp"), lossless=True, exact=True, quality=100)
    if "--xem" in sys.argv:
        d = sys.argv[sys.argv.index("--xem") + 1]
        a = tam[..., 3:].astype(np.float32) / 255; c = tam[..., :3].astype(np.float32)
        for ten, nen in (("dem", (27, 26, 60)), ("ngay", (156, 107, 72))):
            Image.fromarray((c * a + np.array(nen, np.float32) * (1 - a)).astype(np.uint8)).save(os.path.join(d, "tam_%s.png" % ten))
    cham = max(int(k[..., 3][[0, 1, -2, -1], :].max()) for k in ks), max(int(k[..., 3][:, [0, 1, -2, -1]].max()) for k in ks)
    print("ok", tam.shape, "alpha o mep o (tren/duoi, trai/phai):", cham)

if __name__ == "__main__": main()
