"""Vẽ các món UI mà bộ V0.3 chưa có (thanh máu/XP/boss, joystick, núm trượt, nhãn cấp) theo concepts/ui.
Dùng: python3 tools/ui/ui_art.py game/assets/ui/kit"""
import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

OUT = sys.argv[1]
SS = 2
L = np.array([-0.42, -0.72, 0.62]); L /= np.linalg.norm(L)
hexc = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], float) / 255

def noise(h, w, s, seed):
    r = np.random.default_rng(seed)
    n = nd.gaussian_filter(r.standard_normal((h, w)), s * SS, mode="wrap")
    return n / (np.abs(n).max() + 1e-9)

class Art:
    def __init__(s, w, h):
        s.w, s.h = w * SS, h * SS
        s.rgb = np.zeros((s.h, s.w, 3)); s.a = np.zeros((s.h, s.w))
        s.y, s.x = np.mgrid[0:s.h, 0:s.w].astype(float) / SS

    def mask(s, pts=None, box=None, r=0, circle=None):
        im = Image.new("L", (s.w, s.h)); d = ImageDraw.Draw(im)
        if pts is not None: d.polygon([(x * SS, y * SS) for x, y in pts], fill=255)
        if box is not None: d.rounded_rectangle([v * SS for v in box], r * SS, fill=255)
        if circle is not None:
            x, y, q = circle; d.ellipse([(x - q) * SS, (y - q) * SS, (x + q) * SS, (y + q) * SS], fill=255)
        return np.asarray(im) > 127

    def put(s, m, height, col, amb=0.5, k=0.85, line=2.2, lc=(0.07, 0.09, 0.09), spec=0.0, shadow=0.0, soft=0.8):
        """Đè một khối: mặt nạ m, độ cao (px), màu; viền tối quanh khối như nét vẽ của concept."""
        if shadow > 0:
            sh = nd.gaussian_filter(np.roll(m.astype(float), int(shadow * SS), 0), shadow * SS * 0.7) * 0.55
            s.over(np.zeros(3), np.clip(sh, 0, 1))
        if line > 0:
            d = nd.distance_transform_edt(~m) / SS
            s.over(np.array(lc), np.clip(line + 0.5 - d, 0, 1))
        hh = nd.gaussian_filter(height * SS, soft * SS)
        gy, gx = np.gradient(hh)
        n = np.dstack([-gx, -gy, np.ones_like(gx)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
        lam = np.clip((n * L).sum(2), 0, 1)
        c = np.asarray(col, float)
        if c.ndim == 1: c = np.broadcast_to(c, s.rgb.shape)
        out = c * (amb + k * lam)[..., None]
        if spec:
            hv = L + np.array([0, 0, 1]); hv /= np.linalg.norm(hv)
            out = out + spec * (np.clip((n * hv).sum(2), 0, 1) ** 26)[..., None]
        s.over(np.clip(out, 0, 1), nd.gaussian_filter(m.astype(float), 0.5))

    def over(s, c, a):
        o = a + s.a * (1 - a); c = np.broadcast_to(c, s.rgb.shape)
        s.rgb = np.where(o[..., None] > 1e-6, (c * a[..., None] + s.rgb * (s.a * (1 - a))[..., None]) / np.maximum(o, 1e-6)[..., None], 0); s.a = o

    def save(s, name):
        im = np.dstack([s.rgb * s.a[..., None], s.a])  # thu nhỏ trên màu đã nhân alpha để viền không bị quầng
        im = im.reshape(s.h // SS, SS, s.w // SS, SS, 4).mean((1, 3)); a = im[..., 3:]
        im[..., :3] = np.where(a > 1e-6, im[..., :3] / np.maximum(a, 1e-6), 0)
        Image.fromarray((np.clip(im, 0, 1) * 255 + 0.5).astype("uint8")).save(f"{OUT}/{name}.png")

    # --- chất liệu ---
    def stone(s, m, seed=1, bevel=9, col="#77747b", cell=70, cracks=3, shadow=0, slope=0.9):
        d = nd.distance_transform_edt(m) / SS; r = np.random.default_rng(seed)
        h = np.minimum(d, bevel) * slope
        ys, xs = np.nonzero(m); x0, x1, y0, y1 = xs.min() / SS, xs.max() / SS, ys.min() / SS, ys.max() / SS
        n = max(3, int((x1 - x0) * (y1 - y0) / cell ** 2)); px = r.uniform(x0, x1, n); py = r.uniform(y0, y1, n)
        best = np.full(m.shape, 1e9); idx = np.zeros(m.shape, int)
        wob = noise(s.h, s.w, 14, seed + 5) * 14
        for i in range(n):  # mặt phẳng nghiêng theo ô, cho cảm giác đá đẽo
            q = np.hypot(s.x - px[i] + wob, s.y - py[i]); t = q < best; best[t] = q[t]; idx[t] = i
        ax, ay = r.uniform(-0.13, 0.13, n), r.uniform(-0.13, 0.13, n)
        facet = (s.x - px[idx]) * ax[idx] + (s.y - py[idx]) * ay[idx]
        h = h + nd.gaussian_filter(facet, 1.2 * SS) + noise(s.h, s.w, 1.6, seed + 1) * 0.5
        for _ in range(cracks):
            x, y, a = r.uniform(x0, x1), r.choice([y0, y1]), r.uniform(0, 6.28); pts = [(x * SS, y * SS)]; a = np.pi / 2 if y == y0 else -np.pi / 2
            for _ in range(5): a += r.uniform(-0.7, 0.7); x += np.cos(a) * 13; y += np.sin(a) * 13; pts.append((x * SS, y * SS))
            im = Image.new("L", (s.w, s.h)); ImageDraw.Draw(im).line(pts, fill=255, width=int(2.4 * SS)); h = h - nd.gaussian_filter(np.asarray(im) / 255.0, 0.5 * SS) * 2.6
        tint = 1 + noise(s.h, s.w, 26, seed + 2) * 0.10 + (idx % 5 - 2) * 0.012
        s.put(m, h, hexc(col) * tint[..., None], shadow=shadow)

    def rune(s, cx, cy, r, col="#39dccb"):
        q = np.abs(s.x - cx) + np.abs(s.y - cy)
        s.put(q < r * 1.28, np.minimum(r * 1.28 - q, 5) * -0.6, hexc("#4b4b52"), line=0)
        g = np.clip(1 - (q - r) / (r * 1.1), 0, 1) ** 2 * 0.35; s.over(hexc(col), g * (q > r))
        m = (q < r) & ~((q < r * 0.62) & (q > r * 0.36)); s.put(m, np.minimum(r - q, 3), hexc(col), line=0, amb=0.85, k=0.35)

def octa(x0, y0, x1, y1, c): return [(x0 + c, y0), (x1 - c, y0), (x1, y0 + c), (x1, y1 - c), (x1 - c, y1), (x0 + c, y1), (x0, y1 - c), (x0, y0 + c)]
def vgrad(a, y0, y1, c0, c1):
    t = np.clip((a.y - y0) / (y1 - y0), 0, 1)[..., None]; return hexc(c0) * (1 - t) + hexc(c1) * t

def bar():  # khung thanh máu: đá viền, đầu phải vát nhọn, lòng tối
    a = Art(200, 72); p = [(4, 14), (14, 4), (176, 4), (195, 36), (176, 67), (14, 67), (4, 57)]; m = a.mask(p); a.put(m, np.minimum(nd.distance_transform_edt(m) / SS, 7) * 0.9, hexc("#74727a"), line=2)
    q = a.mask([(13, 18), (18, 13), (171, 13), (184, 36), (171, 58), (18, 58), (13, 53)]); a.put(q, np.zeros((a.h, a.w)), hexc("#131b1a"), line=1.4, amb=1, k=0); a.save("bar")

def fill(name, c0, c1):
    a = Art(120, 46); m = a.mask([(2, 6), (6, 2), (106, 2), (117, 23), (106, 43), (6, 43), (2, 39)]); a.put(m, np.minimum(nd.distance_transform_edt(m) / SS, 6) * 0.35, vgrad(a, 0, 46, c0, c1), line=0, amb=0.62, k=0.6); a.save(name)

def joy():
    a = Art(340, 340); q = np.hypot(a.x - 170, a.y - 170); a.over(hexc("#16302b"), (q < 160) * 0.42); a.over(hexc("#c9e0d2"), np.clip(3.2 - np.abs(q - 159), 0, 1) * 0.8)
    for k in range(4):
        t = k * np.pi / 2; u = (a.x - 170) * np.cos(t) + (a.y - 170) * np.sin(t); v = -(a.x - 170) * np.sin(t) + (a.y - 170) * np.cos(t); a.over(hexc("#d9e6da"), ((u > 114) & (u < 140) & (np.abs(v) < (140 - u) * 0.75)) * 0.62)
    a.save("joy_base")
    a = Art(150, 150); q = np.hypot(a.x - 75, a.y - 75); a.put(q < 66, np.minimum(66 - q, 12) * 0.7, hexc("#c7bfae") * (1 + noise(a.h, a.w, 5, 9)[..., None] * 0.04), line=2.5, shadow=3); a.save("joy_knob")

def knob():
    a = Art(92, 92); a.stone(a.mask(octa(5, 5, 86, 86, 24)), 31, 9, "#b9ab8c", cell=300, cracks=0); a.rune(46, 46, 15); a.save("knob")

def badge():
    a = Art(150, 64); m = a.mask([(4, 12), (12, 4), (124, 4), (145, 32), (124, 59), (12, 59), (4, 51)]); a.put(m, np.minimum(nd.distance_transform_edt(m) / SS, 6), hexc("#4a5552"), line=2); a.save("badge")

def hand():  # bàn tay chỉ, dùng cho hướng dẫn kéo để chạy
    a = Art(180, 210); parts = [a.mask(box=(62, 6, 98, 130), r=18), a.mask(box=(94, 66, 126, 140), r=16), a.mask(box=(122, 78, 152, 146), r=15), a.mask(box=(56, 96, 154, 196), r=34), a.mask(pts=[(62, 150), (20, 108), (22, 94), (36, 90), (70, 116)])]; m = parts[0]
    for q in parts[1:]: m = m | q
    a.put(m, np.minimum(nd.distance_transform_edt(m) / SS, 12) * 0.6, hexc("#f3dfbd"), line=5, shadow=4)
    for x in (95, 123): a.over(hexc("#8a6a48"), nd.gaussian_filter(a.mask(box=(x - 1.5, 98, x + 1.5, 132), r=1).astype(float), 1) * .8)
    a.save("hand")

for f in (hand, bar, lambda: fill("fill_hp", "#8fd23f", "#4f9a26"), lambda: fill("fill_xp", "#ffcf57", "#d98f1f"), lambda: fill("fill_boss", "#f0604a", "#a82f27"), joy, knob, badge):
    f()
