"""Màu yên cho 18 thú cưỡi dựng khối: nhuộm đúng tấm khăn xanh ngọc (props_ph_thu.py đã ghi sẵn các mặt khăn). Chạy trong game/ sau khi --import: python3 ../tools/v3/thu_yen.py <thư mục chứa mount_*_khan.json>"""
import sys, os, glob, json
import numpy as np
from PIL import Image, ImageDraw
M = "assets/models/creatures/"
for f in sorted(glob.glob(sys.argv[1] + "/mount_*_khan.json")):
    n = os.path.basename(f)[:-10]; im = Image.open(M + "%s_%s_albedo.jpg" % (n, n)).convert("HSV"); W, H = im.size; m = Image.new("1", (W, H)); d = ImageDraw.Draw(m)
    K = json.load(open(f))
    for t in K: P = [(u * W, (1 - v) * H) for u, v in t]; d.polygon(P, fill=1); d.line(P + P[:1], fill=1, width=5)
    a = np.asarray(im).astype(float) / 255; h = a[..., 0] * 360; m = (np.asarray(m) if K else (h > 171) & (h < 196)) & (h > 135) & (h < 205) & (a[..., 1] > .18); print(n, "khăn %.1f%%" % (m.mean() * 100))
    for k, hue, sk, vk in (("sad_red", 4, 1.05, 1.12), ("sad_royal", 274, .85, 1.05)):
        b = a.copy(); b[m, 0] = hue / 360; b[m, 1] = np.clip(b[m, 1] * sk, 0, 1); b[m, 2] = np.clip(b[m, 2] * vk, 0, 1); Image.fromarray((b * 255).astype("uint8"), "HSV").convert("RGB").save(M + "skins/%s_%s.jpg" % (n, k), quality=88)
