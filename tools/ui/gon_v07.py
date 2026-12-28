"""Hai ảnh làm lại từ art có sẵn (không vẽ mới):
- kit4/nav_slim.png: thanh điều hướng thấp hơn, giữ nguyên hai đầu, chỉ kéo phần đá ở giữa.
- icons2/ad.png: icon quảng cáo = khung của icon "Gỡ quảng cáo" bỏ gạch chéo đỏ, làm lại nút phát.
Dùng: python3 tools/ui/gon_v07.py (từ thư mục gốc dự án)"""
from PIL import Image, ImageDraw, ImageFilter
import numpy as np
U = "game/assets/ui/"
H = 196
n = Image.open(U + "kit4/nav_bar.png").convert("RGBA"); w, h = n.size; k = H / h; cap = 150; c = round(cap * k)
o = Image.new("RGBA", (w, H))
o.paste(n.crop((0, 0, cap, h)).resize((c, H), Image.LANCZOS), (0, 0))
o.paste(n.crop((w - cap, 0, w, h)).resize((c, H), Image.LANCZOS), (w - c, 0))
o.paste(n.crop((cap, 0, w - cap, h)).resize((w - 2 * c, H), Image.LANCZOS), (c, 0))
o.save(U + "kit4/nav_slim.png")

i = Image.open(U + "icons2/pk_noads.png").convert("RGBA"); a = np.asarray(i).astype(float)
red = (a[..., 0] > 135) & (a[..., 1] < 105) & (a[..., 2] < 95) & (a[..., 0] - a[..., 1] > 70)
print("diem do", red.sum(), "khung", np.argwhere(red).min(0)[::-1], np.argwhere(red).max(0)[::-1])
z = 6; W = 192 * z
def pl(p): return [(x * z, y * z) for x, y in p]
base = i.resize((W, W), Image.LANCZOS); m = i.transpose(Image.FLIP_LEFT_RIGHT)
# góc phải trên và góc trái dưới bị gạch đè: lấy từ góc đối xứng còn sạch
for box in ((128, 28, 160, 66), (32, 124, 62, 156)): base.paste(m.crop(box).resize(((box[2] - box[0]) * z, (box[3] - box[1]) * z), Image.LANCZOS), (box[0] * z, box[1] * z))
d = ImageDraw.Draw(base); lin = (49, 50, 145, 141)
g = Image.new("RGBA", (W, W)); gd = ImageDraw.Draw(g)
for y in range(lin[1] * z, lin[3] * z): t = (y / z - lin[1]) / (lin[3] - lin[1]); gd.line([(lin[0] * z, y), (lin[2] * z, y)], fill=(int(20 + 14 * t), int(66 + 26 * t), int(62 + 22 * t), 255))
mk = Image.new("L", (W, W)); ImageDraw.Draw(mk).rounded_rectangle([v * z for v in lin], 9 * z, fill=255); base.paste(g, (0, 0), mk)
sh = Image.new("RGBA", (W, W)); ImageDraw.Draw(sh).polygon(pl([(70, 62), (70, 136), (134, 99)]), fill=(6, 24, 22, 190)); base.alpha_composite(sh.filter(ImageFilter.GaussianBlur(3 * z)))
d = ImageDraw.Draw(base)
d.line(pl([(70, 60), (70, 132), (130, 96), (70, 60), (70, 132)]), fill=(66, 44, 28, 255), width=9 * z, joint="curve")
d.polygon(pl([(70, 60), (70, 132), (130, 96)]), fill=(233, 206, 160, 255))
d.polygon(pl([(70, 60), (130, 96), (118, 96), (76, 71)]), fill=(255, 238, 203, 255)); d.polygon(pl([(70, 60), (76, 71), (76, 121), (70, 132)]), fill=(247, 224, 182, 255)); d.polygon(pl([(70, 132), (76, 121), (118, 96), (130, 96)]), fill=(190, 152, 104, 255))
base.resize((192, 192), Image.LANCZOS).save(U + "icons2/ad.png")
