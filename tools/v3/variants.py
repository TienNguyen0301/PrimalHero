"""Đổi màu ảnh bề mặt để ra skin Róc, yên thú, mai rùa. Chạy trong game/ sau khi --import: python3 ../tools/v3/variants.py"""
import numpy as np, os
from PIL import Image
M = "assets/models/"
def load(p): return np.asarray(Image.open(p).convert("HSV")).astype(float) / 255.0
def save(h, p): os.makedirs(os.path.dirname(p), exist_ok=True); Image.fromarray((np.clip(h, 0, 1) * 255).astype("uint8"), "HSV").convert("RGB").save(p, quality=92)
def band(h, lo, hi, smin=.0, vmin=.0): d = h[..., 0] * 360; return (d >= lo) & (d <= hi) & (h[..., 1] >= smin) & (h[..., 2] >= vmin)
def tint(h, m, hue, s=None, sk=1.0, vk=1.0, va=0.0):
    h[m, 0] = hue / 360; h[m, 1] = np.clip((h[m, 1] if s is None else s) * sk, 0, 1); h[m, 2] = np.clip(h[m, 2] * vk + va, 0, 1)

# Róc: khăn xanh -> màu chính, lông thú kem -> màu phụ, tóc/da thuộc tối -> màu nền; giữ nguyên da người và mặt
base = load(M + "heroes/hero_roc_hero_roc_albedo.jpg"); gl = load(M + "heroes/hero_roc_hero_roc_glow.jpg"); H, W = base.shape[:2]; face = np.zeros((H, W), bool); face[int(H * .68):, :int(W * .15)] = True
SK = {"night": ((262, 1.0, .95), (232, .30, .62), (240, .45, 1.0), 265), "sakura": ((335, .72, 1.25), (30, .10, 1.12), (345, .42, 1.25), 335), "jade": ((150, .95, 1.1), (46, .62, 1.12), (165, .42, .95), 150)}
for n, (cloth, fur, dark, g) in SK.items():
    a = base.copy(); c = band(base, 165, 215, .30, .12); f = ~c & band(base, 25, 60, .12, .42) & (base[..., 1] < .47); d = ~c & ~f & ((base[..., 2] < .34)) & ~face
    tint(a, c, cloth[0], None, cloth[1], cloth[2]); tint(a, f & ~face, fur[0], fur[1], 1.0, fur[2]); tint(a, d, dark[0], dark[1], 1.0, dark[2])
    save(a, M + "heroes/skins/roc_%s_albedo.jpg" % n); b = gl.copy(); b[..., 0] = g / 360; save(b, M + "heroes/skins/roc_%s_glow.jpg" % n)
# yên: chỉ phần vải xanh ngọc (thằn lằn xanh lá nằm ngoài khoảng này)
for m in ("mount_boar", "mount_lizard", "mount_rhino"):
    h = load(M + "creatures/%s_%s_albedo.jpg" % (m, m)); q = band(h, 171, 196, .40, .15)
    for n, hue, sk, vk in (("sad_red", 4, 1.05, 1.12), ("sad_royal", 274, .85, 1.05)): a = h.copy(); tint(a, q, hue, None, sk, vk); save(a, M + "creatures/skins/%s_%s.jpg" % (m, n))
# mai rùa: gạch nâu và hoa văn phát sáng
h = load(M + "creatures/turtle_elder_turtle_elder_albedo.jpg"); g = load(M + "creatures/turtle_elder_turtle_elder_glow.jpg"); st = band(h, 12, 48, .15, .10) & (h[..., 2] < .80) & (h[..., 1] < .62); cy = band(h, 165, 195, .40)
for n, stone, key in (("shell_jade", (158, .52, 1.15), 95), ("shell_lava", (350, .30, .50), 18)):
    a = h.copy(); tint(a, st, stone[0], stone[1], 1.0, stone[2]); tint(a, cy, key, .85, 1.0, 1.0); save(a, M + "creatures/skins/turtle_%s.jpg" % n); b = g.copy(); k = band(g, 150, 210); b[k, 0] = key / 360; save(b, M + "creatures/skins/turtle_%s_glow.jpg" % n)
