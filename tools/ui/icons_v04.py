#!/usr/bin/env python3
"""Đưa icon ChatGPT vẽ (concepts/v04/icons, 512 px) vào game (assets/ui/icons2, 192 px): cắt sát, canh giữa, cùng cỡ.
Dùng: python3 tools/ui/icons_v04.py <concepts/v04/icons> <game/assets/ui/icons2>   chạy lại được khi có thêm hình"""
import sys, glob, os
from PIL import Image
RENAME = {"wp_pebble": "w_pebble", "wp_fire_bomb": "w_fire", "wp_oil_flask": "w_oil"}  # tên cũ trong data của game
SIZE, FILL = 192, 186
src, dst = sys.argv[1:3]
for f in sorted(glob.glob(src + "/*.png")):
    n = os.path.basename(f)[:-4]; m = Image.open(f).convert("RGBA"); m.putalpha(m.getchannel("A").point(lambda a: 0 if a < 26 else a))  # bỏ quầng mờ rất nhạt quanh hình
    box = m.getchannel("A").point(lambda a: 255 if a > 40 else 0).getbbox()  # bỏ qua sương mờ khi canh giữa
    m = m.crop(box); k = FILL / max(m.size); m = m.convert("RGBa").resize((round(m.width * k), round(m.height * k)), Image.LANCZOS).convert("RGBA")
    c = Image.new("RGBA", (SIZE, SIZE)); c.paste(m, ((SIZE - m.width) // 2, (SIZE - m.height) // 2)); o = RENAME.get(n, n)
    c.save(f"{dst}/{o}.png"); print(o, end=" ")
print()
