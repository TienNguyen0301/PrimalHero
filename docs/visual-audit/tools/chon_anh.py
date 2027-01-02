#!/usr/bin/env python3
"""Chọn ảnh màn hình đưa vào báo cáo: bỏ ảnh trùng (gần như y hệt), nén JPG, không chỉnh nội dung. python3 chon_anh.py <scratch> <docs/visual-audit/screenshots>"""
import sys, os, glob, re, json, hashlib
from PIL import Image, ImageChops, ImageStat
S, O = sys.argv[1:3]; n = b = 0; M = {}; DA = {}
bo = []
def same(a, c):
    if a.size != c.size: return False
    d = ImageChops.difference(a.resize((90, 160)), c.resize((90, 160))); return max(ImageStat.Stat(d).mean) < 1.2
def put(p, sub, name=None, q=78):
    global n, b; os.makedirs(f"{O}/{sub}", exist_ok=True); im = Image.open(p).convert("RGB"); r = f"{O}/{sub}/{name or os.path.splitext(os.path.basename(p))[0]}.jpg"; im.save(r, quality=q, optimize=True); g = hashlib.md5(open(r, "rb").read()).hexdigest()
    if g in DA: os.remove(r); M[os.path.abspath(p)] = DA[g]; bo.append(os.path.basename(p)); return
    DA[g] = os.path.relpath(r, os.path.dirname(O.rstrip("/"))); n += 1; b += os.path.getsize(r); M[os.path.abspath(p)] = os.path.relpath(r, os.path.dirname(O.rstrip("/")))
for src, sub in (("ui", "ui"), ("ui_tl", "ti-le-man-hinh")):
    last = {}
    for p in sorted(glob.glob(f"{S}/{src}/*.jpg")):
        k = os.path.basename(p)[:-4]; nh, ma = re.match(r"(r\d+_d\d+|d\d+)_(.+)", k).groups(); im = Image.open(p).convert("RGB")
        if ma.endswith("_b") and ma[:-2] in last.get(nh, {}) and same(im, last[nh][ma[:-2]]): bo.append(k); continue
        if nh == "d40" and ma[:2] in ("10", "11", "13", "14", "15", "16"): 
            q = f"{S}/{src}/d14_{ma}.jpg"
            if os.path.exists(q) and same(im, Image.open(q).convert("RGB")): bo.append(k); continue
        last.setdefault(nh, {})[ma] = im; put(p, f"{sub}/{nh}")
for d, sub, step in (("san", "tran/dat-san", 1), ("trum_15", "tran/trum-15", 3), ("trum_27", "tran/trum-27", 3), ("trum_40", "tran/trum-40", 3), ("trum_45", "tran/trum-45", 3), ("gieng", "tran/gieng-da", 3), ("heo", "tran/heo-da", 4), ("ham", "tran/ham-pha-le", 3), ("cong", "tran/cong-da", 1), ("kieu", "tran/kieu-danh", 1), ("thucuoi", "tran/thu-cuoi", 2), ("con", "tran/cu-thu", 1), ("lang", "tran/lang", 1), ("vung", "tran/vung", 1), ("skien", "tran/su-kien", 1)):
    last = []
    for p in sorted(glob.glob(f"{S}/{d}/*.jpg") + glob.glob(f"{S}/{d}/*.png"))[::step]:
        im = Image.open(p).convert("RGB")
        if any(same(im, x) for x in last[-4:]): bo.append(f"{d}/{os.path.basename(p)}"); continue
        last.append(im); put(p, sub)
print(n, "ảnh,", round(b / 1e6, 1), "MB; bỏ trùng", len(bo))
json.dump(M, open(f"{S}/anh_map.json", "w"))
