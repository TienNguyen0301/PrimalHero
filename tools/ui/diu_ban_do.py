#!/usr/bin/env python3
"""Lam diu anh nen man Ban do: ha vung sang, bot dam mau, keo vang chanh ve xanh la. Chay sau ve_ban_do.
Dung: diu_ban_do.py <vao.png> <ra.png>"""
import sys, os
import numpy as np
from PIL import Image
# sat = giu lai bao nhieu do dam, top = muc sang toi da, gam = toi vung giua, lech = keo vang ve xanh, mau = nhan mau chung
CFG = {"map_1": dict(sat=.80, top=.80, gam=1.22, lech=.60, mau=(.97, 1.0, 1.0)), "map_2": dict(sat=.76, top=.80, gam=1.15, lech=0, mau=(.97, 1.0, .98)), "map_3": dict(sat=.92, top=.74, gam=1.05, lech=.25, mau=(1.0, 1.0, 1.02)),
       "map_4": dict(sat=.76, top=.74, gam=1.0, lech=0, mau=(.97, 1.0, 1.03)), "map_5": dict(sat=.74, top=.78, gam=1.25, lech=.5, mau=(.97, 1.0, 1.0))}


def diu(im, c):
    a = np.asarray(im.convert("RGB")).astype(float) / 255; L = (a @ [.30, .59, .11])[..., None]
    k = np.clip((np.minimum(a[..., 0], a[..., 1]) - a[..., 2]) * 1.6, 0, 1) * c["lech"]  # do vang cua tung diem
    a[..., 0] *= 1 - .30 * k; a[..., 2] += .10 * k * a[..., 1]
    m = (a @ [.30, .59, .11])[..., None]; a = m + (a - m) * c["sat"]
    v = a.max(-1, keepdims=True); t = c["top"]; w = v ** c["gam"]; n = np.where(w > t * .55, t * .55 + (t * .45) * np.tanh((w - t * .55) / (t * .75)), w)  # vung sang nen em, khong cat cut
    return Image.fromarray((np.clip(a * n / np.maximum(v, 1e-4) * c["mau"], 0, 1) * 255).astype("uint8"))


if __name__ == "__main__":
    n = os.path.basename(sys.argv[2])[:-4]; diu(Image.open(sys.argv[1]), CFG[n]).save(sys.argv[2])
