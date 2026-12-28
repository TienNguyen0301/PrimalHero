#!/usr/bin/env python3
"""Đưa bộ kit V0.4 (concepts/v04/kit) vào game: thu nhỏ khung cho vừa nét viền, lót nền tối vào ô đồ, làm sạch viền mờ.
Dùng: kit_v04.py <thư mục kit> <assets/ui/kit4>"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
SRC, OUT = sys.argv[1:3]
SIZE = {'item_card': (208, 208), 'offer_card': (208, 208), 'panel': (300, 300), 'popup': (360, 360), 'header_bar': (1080, 160), **{'btn_%s%s' % (c, d): (372, 150) for c in ('gold', 'green', 'grey', 'red') for d in ('', '_down')}, 'nav_bar': (1080, 280)}
FILL = {'slot_common': '#26302b', 'slot_rare': '#17403d', 'slot_epic': '#4a3312', 'slot_empty': '#141d19', 'slot_locked': '#121a17'}
os.makedirs(OUT, exist_ok=True)
for f in sorted(os.listdir(SRC)):
    n = f[:-4]
    if not f.endswith('.png'): continue
    m = Image.open(os.path.join(SRC, f)).convert('RGBA'); a = np.array(m)
    if not n.startswith(('stage', 'slot')): a[..., 3] = np.where(a[..., 3] < 26, 0, a[..., 3])
    if n.startswith('stage'): a[..., 3] = np.where(a[..., 3] > 200, 255, a[..., 3])
    m = Image.fromarray(a)
    if n in FILL:  # nền trong ô: sáng dần lên giữa
        w, h = m.size; bg = Image.new('RGBA', m.size, (0, 0, 0, 0)); d = ImageDraw.Draw(bg); c = Image.new('RGB', (1, 1), FILL[n]).getpixel((0, 0)); p = 12; k = 34
        d.polygon([(p + k, p), (w - p - k, p), (w - p, p + k), (w - p, h - p - k), (w - p - k, h - p), (p + k, h - p), (p, h - p - k), (p, p + k)], fill=c + (255,))
        b = np.array(bg).astype(float); yy, xx = np.mgrid[0:h, 0:w]; r = np.hypot(xx - w / 2, yy - h * .46) / (w * .55); b[..., :3] *= np.clip(1.45 - r * .85, .55, 1.45)[..., None]
        o = np.array(m).astype(float); q = 24; kk = 14; mk = Image.new('L', m.size, 255); ImageDraw.Draw(mk).polygon([(q + kk, q), (w - q - kk, q), (w - q, q + kk), (w - q, h - q - kk), (w - q - kk, h - q), (q + kk, h - q), (q, h - q - kk), (q, q + kk)], fill=0); o[..., 3] *= np.array(mk.filter(ImageFilter.GaussianBlur(2))) / 255.0  # chỉ giữ khung
        bg = Image.fromarray(np.clip(b, 0, 255).astype('uint8')); bg.alpha_composite(Image.fromarray(o.astype('uint8'))); m = bg
    if n in SIZE and SIZE[n] != m.size: m = m.resize(SIZE[n], Image.LANCZOS)
    m.save(os.path.join(OUT, f), optimize=True)
print(len(os.listdir(OUT)), 'hình')
