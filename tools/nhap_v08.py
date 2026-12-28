#!/usr/bin/env python3
"""Đưa tranh V0.8 (concepts/v08) vào game: cảnh gặp cự thú và chân dung thoại.
Dùng: python3 tools/nhap_v08.py <concepts/v08> <game/assets/ui/art>"""
import os, sys
from PIL import Image
src, out = sys.argv[1:3]
for b in ["mammoth", "pangolin", "triceratops", "dragon", "deer"]:
    p = f"{src}/scenes/meet_{b}.png"
    if os.path.exists(p):
        im = Image.open(p).convert("RGB"); im.resize((720, round(im.height * 720 / im.width)), Image.LANCZOS).save(f"{out}/meet_{b}.jpg", quality=84, optimize=True); print("cảnh", b, im.size)
    p = f"{src}/portraits/{b}.png"
    if os.path.exists(p):
        im = Image.open(p).convert("RGBA"); a = im.getchannel("A").getextrema()
        if a[0] > 0: print("!! nền không trong suốt:", b); continue
        im.putalpha(im.getchannel("A").point(lambda v: 0 if v < 40 else v)); im = im.convert("RGBa").resize((512, 512), Image.LANCZOS).convert("RGBA"); im.save(f"{out}/{b}.png", optimize=True); print("chân dung", b)
