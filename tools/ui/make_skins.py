# Doi mau da ve cua Roc thanh 4 skin: vai xanh, toc + da thuoc, xuong. Giu nguyen da nguoi va mat. Chay tu thu muc game/.
import numpy as np
from PIL import Image
H = 'assets/models/heroes/hero_roc_hero_roc_'
a = np.asarray(Image.open(H + 'albedo.jpg').convert('RGB')).astype(float) / 255
gl = Image.open(H + 'glow.jpg').convert('RGB'); g = np.asarray(gl).astype(float) / 255
mx, mn = a.max(-1), a.min(-1); d = mx - mn + 1e-6; r, gg, b = a[..., 0], a[..., 1], a[..., 2]
h = np.where(mx == r, ((gg - b) / d) % 6, np.where(mx == gg, (b - r) / d + 2, (r - gg) / d + 4)) / 6; s = d / (mx + 1e-6)
ss = lambda lo, hi, x: np.clip((x - lo) / (hi - lo), 0, 1) ** 2 * (3 - 2 * np.clip((x - lo) / (hi - lo), 0, 1))
teal = ss(.38, .44, h) * (1 - ss(.56, .62, h)) * ss(.12, .28, s)
dark = (1 - ss(.36, .50, mx)) * (1 - teal)
bone = ss(.075, .092, h) * (1 - ss(.17, .22, h)) * ss(.42, .55, mx) * ss(.10, .2, s) * (1 - teal)
hexc = lambda c: np.array([int(c[i:i + 2], 16) / 255 for i in (1, 3, 5)])
def dye(o, m, c, ref, k):  # giu do sang tuong doi cua anh goc
    t = hexc(c)[None, None] * np.clip(mx / ref, 0, 1.35)[..., None]; return o * (1 - (m * k)[..., None]) + np.clip(t, 0, 1) * (m * k)[..., None]
SK = {'ice': ('#c9efff', '#8fb0d6', '#dfeaf6', '#5fd0ff'), 'fire': ('#e2431f', '#6a1d18', '#5b4a48', '#ff8a1e'), 'forest': ('#76b83a', '#4a5a2c', '#b98d58', '#b6ff4a'), 'gold': ('#7b3fb0', '#2e2a3a', '#f2bd3e', '#ffcf4a')}
for n, (cl, hair, bo, gw) in SK.items():
    o = dye(a, teal, cl, .72, 1.0); o = dye(o, dark, hair, .30, .85); o = dye(o, bone, bo, .85, .9)
    Image.fromarray((np.clip(o, 0, 1) * 255).astype('uint8')).save(f'assets/models/heroes/skins/roc_{n}_albedo.jpg', quality=88)
    l = g.max(-1); Image.fromarray((np.clip(l[..., None] * hexc(gw)[None, None], 0, 1) * 255).astype('uint8')).resize((512, 512)).save(f'assets/models/heroes/skins/roc_{n}_glow.jpg', quality=85)
