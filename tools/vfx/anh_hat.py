#!/usr/bin/env python3
"""Vẽ ảnh cho hai phương pháp lửa 'hat' và 'mesh' trong game/tests/vfx_lab.
anh_hat_lua.png  : atlas 4x2 ô 128x256. R = nhiệt (tô dải màu trong shader), G = ngưỡng xói, A = phủ.
                   ô 0-3 lưỡi lửa, 4 lõi, 5-7 mảng đứt rời.
anh_hat_khoi.png : atlas 2x2 ô 128x128. R = sáng tối, G = ngưỡng xói, A = phủ (có lỗ thủng).
anh_hat_nhieu.png: 256x256 lặp liền mạch. R = vệt lửa kéo dọc, G = cụm xói, B = méo.
"""
import os, numpy as np, cv2
from PIL import Image

RA = os.path.join(os.path.dirname(__file__), "../../game/tests/vfx_lab")
rng = np.random.default_rng(7)

def nhieu(n, fx, fy):
    """nhiễu giá trị lặp liền mạch n x n, fx x fy ô"""
    g = rng.random((fy, fx)).astype(np.float32)
    y = np.arange(n) * fy / n; x = np.arange(n) * fx / n
    x0 = x.astype(int); y0 = y.astype(int); tx = x - x0; ty = y - y0
    tx = tx * tx * (3 - 2 * tx); ty = ty * ty * (3 - 2 * ty)
    a = g[np.ix_(y0 % fy, x0 % fx)]; b = g[np.ix_(y0 % fy, (x0 + 1) % fx)]
    c = g[np.ix_((y0 + 1) % fy, x0 % fx)]; d = g[np.ix_((y0 + 1) % fy, (x0 + 1) % fx)]
    return (a * (1 - tx) + b * tx) * (1 - ty)[:, None] + (c * (1 - tx) + d * tx) * ty[:, None]

def fbm(n, fx, fy, o=4):
    s = 0; w = 0.5; t = 0
    for i in range(o):
        s = s + nhieu(n, fx << i, fy << i) * w; t += w; w *= 0.5
    s = s / t
    return ((s - s.min()) / (s.max() - s.min())).astype(np.float32)

def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)

def bezier(p, n=90):
    t = np.linspace(0, 1, n)[:, None]
    p = np.array(p, np.float32)
    return ((1-t)**3)*p[0] + 3*((1-t)**2)*t*p[1] + 3*(1-t)*t*t*p[2] + (t**3)*p[3]

def luoi(W, H, spine, rong, phinh=0.28):
    """tô một lưỡi lửa: dải dọc sống Bézier, phình gần gốc, thuôn nhọn ở ngọn. Trả (phủ, nhiệt)"""
    pts = bezier(spine); n = len(pts)
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    best = np.full((H, W), -9.0, np.float32); tb = np.zeros((H, W), np.float32)
    for i, (px, py) in enumerate(pts):
        t = i / (n - 1)
        r = rong * (np.sin(np.pi * min(1.0, (t * (1 - phinh) + phinh * 0.9))) ** 0.9) * (1 - t ** 3) + 0.6
        if t < 0.12: r *= 0.55 + 0.45 * ss(0, 0.12, t)
        v = 1 - np.hypot(xx - px, yy - py) / r
        m = v * r > best
        best = np.where(m, v * r, best); tb = np.where(m, t, tb)
    return best, tb   # best = khoảng cách vào trong (px)

def o_lua(spine_list, W=256, H=512, seed=0, loi=False):
    d = np.full((H, W), -99.0, np.float32); t = np.zeros((H, W), np.float32); rm = 1.0
    for spine, rong in spine_list:
        dd, tt = luoi(W, H, spine, rong)
        m = dd > d; d = np.where(m, dd, d); t = np.where(m, tt, t); rm = max(rm, rong)
    # méo mép bằng nhiễu để không trơn như giọt nước
    n1 = cv2.resize(fbm(256, 5, 5), (W, H)); n2 = cv2.resize(fbm(256, 5, 5), (W, H))
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    amp = 7 + 20 * (1 - yy / H)
    mx = (xx + (n1 - 0.5) * 2 * amp).astype(np.float32); my = (yy + (n2 - 0.5) * amp).astype(np.float32)
    d = cv2.remap(d, mx, my, cv2.INTER_LINEAR, borderValue=-99)
    t = cv2.remap(t, mx, my, cv2.INTER_LINEAR, borderValue=1)
    d = cv2.GaussianBlur(d, (0, 0), 1.2)
    a = ss(-2.0, 5.0, d)
    depth = np.clip(cv2.GaussianBlur(np.maximum(d, 0), (0, 0), 7) / (rm * 0.85), 0, 1)
    streak = cv2.resize(fbm(256, 9, 3), (W, H))
    heat = depth * (1.12 - 0.62 * t) + (streak - 0.5) * 0.28
    if loi: heat = depth * 1.12 - 0.34 * t + (streak - 0.5) * 0.55
    heat = np.clip(heat, 0, 1) * (a > 0.001)
    # ngưỡng xói: cụm nhiễu + mép và ngọn đi trước
    clump = cv2.resize(fbm(256, 6, 10), (W, H))
    ero = np.clip(0.62 * clump + 0.28 * depth + 0.22 * (1 - t) - 0.05, 0, 1)
    return np.dstack([heat, ero, np.zeros_like(a), a])

def atlas(cells, cols, cw, ch, name):
    rows = (len(cells) + cols - 1) // cols
    out = np.zeros((rows * ch, cols * cw, 4), np.float32)
    for i, c in enumerate(cells):
        s = cv2.resize(c, (cw, ch), interpolation=cv2.INTER_AREA)
        # xoá dần sát lề ô để không lem sang ô bên
        yy, xx = np.mgrid[0:ch, 0:cw]
        le = ss(1, 7, np.minimum(np.minimum(xx, cw - 1 - xx), np.minimum(yy, ch - 1 - yy)).astype(np.float32))
        s[..., 3] *= le
        out[(i // cols) * ch:(i // cols + 1) * ch, (i % cols) * cw:(i % cols + 1) * cw] = s
    Image.fromarray((np.clip(out, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(os.path.join(RA, name), optimize=True)

# ---- lưỡi lửa: toạ độ trên ô 256x512, gốc ở dưới
cells = [
    o_lua([([(128,452),(60,340),(200,230),(140,50)], 66), ([(120,420),(60,370),(52,300),(70,230)], 24)]),
    o_lua([([(132,452),(210,330),(60,240),(112,60)], 60), ([(145,400),(200,340),(206,290),(180,200)], 22)]),
    o_lua([([(124,452),(90,370),(90,250),(180,80)], 58), ([(130,440),(190,380),(150,290),(196,230)], 24), ([(112,430),(60,390),(80,330),(56,300)], 18)]),
    o_lua([([(130,452),(170,360),(170,250),(88,90)], 52), ([(118,430),(56,350),(110,260),(70,170)], 30)]),
    o_lua([([(128,460),(100,400),(150,330),(128,190)], 92), ([(96,450),(50,400),(80,350),(62,280)], 34), ([(160,450),(210,400),(170,340),(198,270)], 34)], loi=True),
    o_lua([([(130,390),(80,320),(160,250),(140,120)], 46)]),
    o_lua([([(120,370),(180,310),(90,260),(112,160)], 34), ([(166,420),(178,395),(158,375),(170,340)], 16)]),
    o_lua([([(140,380),(100,340),(120,270),(180,190)], 30), ([(92,300),(76,270),(100,250),(88,215)], 14)]),
]
atlas(cells, 4, 128, 256, "anh_hat_lua.png")

# ---- khói: cụm cuộn có lỗ
kh = []
for k in range(4):
    N = 256
    yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)
    dens = np.zeros((N, N), np.float32); sh = np.zeros((N, N), np.float32)
    for i in range(11):
        ang = rng.random() * 6.283; rr = rng.random() ** 0.5 * 55
        cx, cy = 128 + np.cos(ang) * rr, 128 + np.sin(ang) * rr * 0.9; r = 26 + rng.random() * 30
        b = np.clip(1 - np.hypot(xx - cx, yy - cy) / r, 0, 1)
        m = ss(0, 0.35, b)
        lit = np.clip(0.55 - ((xx - cx) * 0.25 + (yy - cy)) / r * 0.5, 0, 1)   # sáng phía dưới-trái đảo trong shader
        sh = sh * (1 - m) + lit * m; dens = np.maximum(dens, m)
    wx = fbm(N, 5, 5); wy = fbm(N, 5, 5)
    mx = xx + (wx - 0.5) * 60; my = yy + (wy - 0.5) * 60
    dens = cv2.remap(dens, mx, my, cv2.INTER_LINEAR); sh = cv2.remap(sh, mx, my, cv2.INTER_LINEAR)
    holes = ss(0.30, 0.55, fbm(N, 7, 7))
    a = cv2.GaussianBlur(dens * (0.25 + 0.75 * holes), (0, 0), 1.5)
    a *= ss(128, 100, np.hypot(xx - 128, yy - 128))
    ero = np.clip(0.7 * fbm(N, 5, 5) + 0.3 * dens, 0, 1)
    kh.append(np.dstack([cv2.GaussianBlur(sh, (0, 0), 3), ero, np.zeros_like(a), a]))
atlas(kh, 2, 128, 128, "anh_hat_khoi.png")

# ---- nhiễu lặp cho mesh
r = fbm(256, 6, 3, 4); r = ss(0.15, 0.85, r)
# vệt lửa vẽ: giọt thuôn nhọn hướng lên, rải lưới lệch, quấn mép để lặp liền
ve = np.zeros((256, 256), np.float32)
t = np.linspace(0, 1, 24)
for hang in range(5):
    for cot in range(6):
        cx = cot * 256 / 6 + (hang % 2) * 21 + rng.random() * 18; cy = hang * 256 / 5 + rng.random() * 30
        h = 45 + rng.random() * 50; w = 7 + rng.random() * 9; cong = (rng.random() - 0.5) * 26
        x = cx + cong * t * t; y = cy - h * t; rr = w * np.sin(np.pi * (t * 0.8 + 0.18)) * (1 - t ** 2)
        pts = np.concatenate([np.stack([x - rr, y], 1), np.stack([x + rr, y], 1)[::-1]])
        m = np.zeros((256, 256), np.uint8); v = 0.55 + rng.random() * 0.45
        for dx in (-256, 0, 256):
            for dy in (-256, 0, 256): cv2.fillPoly(m, [(pts + [dx, dy]).astype(np.int32)], 255, cv2.LINE_AA)
        ve = np.maximum(ve, m / 255.0 * v)
ve = cv2.GaussianBlur(np.tile(ve, (3, 3)), (0, 0), 3)[256:512, 256:512]
r = np.clip(0.65 * ve + 0.45 * r, 0, 1)
g = fbm(256, 7, 7, 3)
b = fbm(256, 4, 4, 3)
Image.fromarray((np.dstack([r, g, b]) * 255).astype(np.uint8), "RGB").save(os.path.join(RA, "anh_hat_nhieu.png"), optimize=True)
