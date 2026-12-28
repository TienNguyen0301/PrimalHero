#!/usr/bin/env python3
"""Cắt ảnh có sẵn trong assets/ui/art thành ảnh đại diện tròn ava_*.png cho popup Hồ sơ."""
import os
from PIL import Image, ImageDraw
A = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../game/assets/ui/art/"); N = 224
# tên: (ảnh gốc, ô cắt theo tỉ lệ x0 y0 cạnh, màu nền giữa, màu nền rìa)
L = {
    "roc": ("head_roc", (-.02, -.02, 1.04), "#3f7f7a", "#17302f"), "bup": ("head_bup", (-.02, -.02, 1.04), "#8a5a2a", "#33200f"),
    "meo": ("head_meo", (-.02, -.02, 1.04), "#6a4a86", "#25182f"), "gam": ("head_gam", (-.02, -.02, 1.04), "#5d6b3a", "#222a14"),
    "veo": ("head_veo", (-.02, -.02, 1.04), "#8a7a2a", "#332c0f"), "chief": ("chief", (.0, -.03, 1.0), "#8a4a2f", "#331a10"),
    "turtle": ("turtle", (-.12, -.10, 1.24), "#7a8a3a", "#2a3314"), "pet": ("pet", (.24, .0, .72), "#4a7a4a", "#182a18"),
    "boss": ("boss", (.12, -.03, .76), "#8a2f2a", "#30100e"), "thach": ("thach", (.12, .10, .78), "#5a3a9a", "#1c1236"),
    "gum": ("gum", (.08, -.02, .80), "#9a5a2a", "#30180c"), "hoagam": ("hoagam", (.08, -.02, .80), "#a3301c", "#380c0a"),
}
for k, c in {"forest": ("#5d8a2a", "#1f300e"), "fire": ("#a3431c", "#38140a"), "ice": ("#4a8ab0", "#173040"), "gold": ("#a37a1c", "#38280a"),
             "night": ("#4a3f9a", "#171436"), "sakura": ("#b05a80", "#401a2c"), "jade": ("#2a9a72", "#0c3527")}.items():
    L["skin_" + k] = ("skin_" + k, (.12, -.04, .80) if k in ("forest", "fire", "ice", "gold") else (.02, .10, .92), *c)

def rgb(h): return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))
def main():
    for k, (src, (x, y, s), c0, c1) in L.items():
        M = N * 2; im = Image.open(A + src + ".png").convert("RGBA"); w, h = im.size; b = im.crop((round(x * w), round(y * h), round((x + s) * w), round((y + s) * h))).resize((M, M), Image.LANCZOS)
        g = Image.radial_gradient("L").resize((M, M)); bg = Image.composite(Image.new("RGB", (M, M), rgb(c1)), Image.new("RGB", (M, M), rgb(c0)), g.point(lambda v: min(255, int(v * 1.5)))).convert("RGBA")
        o = Image.alpha_composite(bg, b); m = Image.new("L", (M, M), 0); ImageDraw.Draw(m).ellipse((2, 2, M - 3, M - 3), fill=255); o.putalpha(m)
        o.resize((N, N), Image.LANCZOS).save(A + "ava_%s.png" % k)
    print(len(L), "ảnh đại diện")
if __name__ == "__main__": main()
