"""Ảnh lát liền mép của đất khô nứt: R khe (1 ở lòng khe), G quầng sáng hắt quanh khe, B số riêng từng mảng. Chạy: python3 tools/vfx/anh_ke_dat.py"""
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
N = 9; S = 1024; rng = np.random.default_rng(11)
gx, gy = np.meshgrid(np.arange(N), np.arange(N)); pts = np.stack([(gx + 0.5 + rng.uniform(-.42, .42, (N, N))) / N, (gy + 0.5 + rng.uniform(-.42, .42, (N, N))) / N], -1).reshape(-1, 2)
val = rng.permutation(N * N) / (N * N - 1)
u, v = np.meshgrid((np.arange(S) + .5) / S, (np.arange(S) + .5) / S)
def nh(a, s):
    z = gaussian_filter(rng.normal(size=(S, S)), a, mode="wrap"); return z / z.std() * s
u2 = u + nh(26, .006) + nh(7, .0016); v2 = v + nh(26, .006) + nh(7, .0016)
d1 = np.full((S, S), 9.0); d2 = d1.copy(); i1 = np.zeros((S, S), int)
for i, (x, y) in enumerate(pts):
    dx = (u2 - x + .5) % 1 - .5; dy = (v2 - y + .5) % 1 - .5; d = np.hypot(dx, dy)
    m = d < d1; d2 = np.where(m, d1, np.minimum(d2, d)); i1 = np.where(m, i, i1); d1 = np.where(m, d, d1)
e = (d2 - d1) * N; rong = np.clip(0.085 + nh(40, .035), .02, .18)
khe = np.clip(1.0 - e / rong, 0, 1) ** .7
q = gaussian_filter(khe, 9, mode="wrap") * 1.3 + gaussian_filter(khe, 26, mode="wrap") * 1.6
im = np.stack([khe, np.clip(q, 0, 1), val[i1]], -1)
o = Image.fromarray((im * 255).astype("uint8")).resize((512, 512), Image.LANCZOS); o.save("game/assets/vfx/b4x/min_ke.png"); print(o.size)
