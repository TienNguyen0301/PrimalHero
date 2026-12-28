#!/usr/bin/env python3
"""Cắt 4 tờ trang bị V1.2 (concepts/v12/sheets, 3 cột x 2 hàng, bậc 3 tới 8) thành 24 icon.
Dùng: python3 tools/nhap_v12.py <concepts/v12/sheets> <game/assets/ui/icons2>"""
import sys
import numpy as np
from PIL import Image
src, ico = sys.argv[1:3]


def square(im, s, pad):
    k = s * (1 - 2 * pad) / max(im.size); w, h = max(1, round(im.width * k)), max(1, round(im.height * k)); o = Image.new("RGBa", (s, s)); o.paste(im.convert("RGBa").resize((w, h), Image.LANCZOS), ((s - w) // 2, (s - h) // 2)); return o.convert("RGBA")


for f in ["hat", "armor", "boots", "charm"]:
    im = Image.open(f"{src}/{f}.png").convert("RGBA"); w, h = im.width // 3, im.height // 2
    for k in range(6):
        q = im.crop((k % 3 * w, k // 3 * h, (k % 3 + 1) * w, (k // 3 + 1) * h)); ys, xs = np.nonzero(np.array(q)[..., 3] > 30)
        square(q.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)), 192, .03).save(f"{ico}/gr_{f}_{k + 3}.png", optimize=True)
print("xong 24 icon")
