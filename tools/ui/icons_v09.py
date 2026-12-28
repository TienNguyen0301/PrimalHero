#!/usr/bin/env python3
# Cắt hai tờ V0.9: vũ khí ghép và sự kiện. icons_v09.py <concepts/v09> <game> <thư mục icon lớn để dựng 3D>
import sys
import numpy as np
from PIL import Image
src, game, big = sys.argv[1:4]
W = ["wp_mix_steam", "wp_mix_bolas", "wp_mix_rang", "wp_mix_bow", "wp_mix_xbow", "wp_mix_axe"]
E = ["ev_ash", "ev_trader", "ev_moon", "ev_ruin", "merge", "trader"]
def fit(m, s, k=.92):
    f = k * s / max(m.size); m = m.convert("RGBa").resize((round(m.width * f), round(m.height * f)), Image.LANCZOS).convert("RGBA"); c = Image.new("RGBA", (s, s)); c.alpha_composite(m, ((s - m.width) // 2, (s - m.height) // 2)); return c
for f, names in (("weapons", W), ("events", E)):
    im = np.array(Image.open(f"{src}/{f}.png").convert("RGBA")); im[im[..., 3] < 24] = 0; h, w = im.shape[:2]
    for i, n in enumerate(names):
        y, x = i // 3 * h // 2, i % 3 * w // 3; c = Image.fromarray(im[y:y + h // 2, x:x + w // 3]); box = Image.fromarray((np.array(c)[..., 3] > 40).astype("uint8") * 255).getbbox(); c = c.crop(box); print(n, box)
        fit(c, 384 if n == "trader" else 192).save(f"{game}/assets/ui/" + ("art/trader.png" if n == "trader" else f"icons2/{n}.png"))
        if f == "weapons": fit(c, 512).save(f"{big}/{n}.png")
