#!/usr/bin/env python3
"""Cắt các tờ V1.0 (concepts/v10/sheets) thành hình rời: 48 vũ khí, 32 loại đạn, 2 icon.
Dùng: python3 tools/nhap_v10.py <concepts/v10/sheets> <thư mục hình 512> <game/assets/ui/icons2>"""
import os, sys
import numpy as np, cv2
from PIL import Image
src, big, ico = sys.argv[1:4]; os.makedirs(big, exist_ok=True)


def cells(name, cols, rows):
    im = np.array(Image.open(f"{src}/{name}.png").convert("RGBA")); H, W = im.shape[:2]; a = im[..., 3]
    if a.min() > 0: raise SystemExit(f"!! {name}: nền không trong suốt")
    # gom theo mảng liền: món nào lấn sang ô bên vẫn lấy trọn, mảnh vụn (tàn lửa, giọt độc) theo ô chứa nó
    n, lab, st, ce = cv2.connectedComponentsWithStats((a > 60).astype(np.uint8)); own = np.full(n, -1)
    for i in range(1, n):
        if st[i, 4] >= 12: own[i] = min(int(ce[i, 1] * rows / H), rows - 1) * cols + min(int(ce[i, 0] * cols / W), cols - 1)
    near = cv2.dilate(lab.astype(np.float32), np.ones((7, 7))).astype(int); lab = np.where(lab > 0, lab, near)  # viền mờ quanh món
    for k in range(cols * rows):
        m = own[lab] == k
        if m.sum() < 400: raise SystemExit(f"!! {name} ô {k + 1} trống")
        q = im.copy(); q[~m] = 0; ys, xs = np.nonzero(q[..., 3] > 30); yield k, Image.fromarray(q[ys.min():ys.max() + 1, xs.min():xs.max() + 1])


def square(im, s, pad):
    k = s * (1 - 2 * pad) / max(im.size); w, h = max(1, round(im.width * k)), max(1, round(im.height * k)); o = Image.new("RGBa", (s, s)); o.paste(im.convert("RGBa").resize((w, h), Image.LANCZOS), ((s - w) // 2, (s - h) // 2)); return o.convert("RGBA")


for f in ["sling", "bow", "xbow", "spear", "blow", "rang"]:
    for k, im in cells(f, 4, 2): square(im, 512, .03).save(f"{big}/wp_{f}_{k + 1}.png"); square(im, 192, .03).save(f"{ico}/wp_{f}_{k + 1}.png", optimize=True)
for k, im in cells("shots", 8, 4): square(im, 512, .03).save(f"{big}/{['pr_ball', 'pr_arrow', 'pr_bolt', 'pr_dart'][k // 8]}_{k % 8 + 1}.png")
for k, im in cells("icons", 2, 1): square(im, 192, .03).save(f"{ico}/{['core', 'evolve'][k]}.png", optimize=True)
print("xong", len(os.listdir(big)), "hình")
for k, im in cells("skills", 3, 2): square(im, 192, .02).save(f"{ico}/sk_{['boulder', 'rain', 'volley', 'javelins', 'whirl', 'darts'][k]}.png", optimize=True)  # icon kỹ năng
