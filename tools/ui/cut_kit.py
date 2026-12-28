"""Cắt khung/nút từ concepts/ui_kit_v03/02_frames.png và ghép bảng tiêu đề, ô vũ khí, nút pause từ chính các mảnh đó.
Dùng: python3 tools/ui/cut_kit.py concepts/ui_kit_v03 game/assets/ui/kit"""
import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
SRC, OUT = sys.argv[1:3]
sheet = Image.open(f"{SRC}/02_frames.png").convert("RGBA"); a = np.asarray(sheet)[..., 3]
lab, n = nd.label(nd.binary_dilation(a > 40, iterations=2)); bx = [b for i, b in enumerate(nd.find_objects(lab)) if (lab[b] == i + 1).sum() > 9000]
bx.sort(key=lambda b: (round((b[0].start + b[0].stop) / 2 / 330), b[1].start))
names = "frame card card_sel btn_gold btn_green btn_red btn_off horn ring".split(); assert len(bx) == 9, len(bx)
P = {}
for nm, b in zip(names, bx):
    y0, y1, x0, x1 = b[0].start, b[0].stop, b[1].start, b[1].stop; im = sheet.crop((x0, y0, x1, y1)); q = np.asarray(im).copy(); q[q[..., 3] < 10] = 0; P[nm] = Image.fromarray(q); print(nm, im.size)

def scale(im, k):
    q = np.asarray(im).astype("float32"); q[..., :3] *= q[..., 3:] / 255; w, h = round(im.width * k), round(im.height * k)
    r = np.dstack([np.asarray(Image.fromarray(q[..., i]).resize((w, h), Image.LANCZOS)) for i in range(4)]); al = np.clip(r[..., 3:], 0, 255); r[..., :3] = np.where(al > 1, r[..., :3] / np.maximum(al, 1) * 255, 0); r[..., 3:] = al
    return Image.fromarray(np.clip(r + .5, 0, 255).astype("uint8"))

def tint(im, col, k=0.96):  # đổi màu lòng tối của bảng tiêu đề, chừa đá, rêu, sừng
    q = np.asarray(im).astype(float).copy(); lum = nd.gaussian_filter(q[..., :3].mean(2), 1.5); y, x = np.mgrid[0:im.height, 0:im.width]
    ins = nd.gaussian_filter(((x > 24) & (x < im.width - 24) & (y > 34) & (y < im.height - 40)).astype(float), 3); mk = (ins * np.clip((58 - lum) / 14, 0, 1))[..., None] * k; row = np.median(lum[:, 60:-60], axis=1)[:, None, None]; q[..., :3] = q[..., :3] * (1 - mk) + np.array(col, float) * (0.75 + row / 130) * mk
    return Image.fromarray(np.clip(q, 0, 255).astype("uint8"))

def plaque(w, h):
    """Bảng tiêu đề: 4 góc sừng + rêu và viên rune giữ nguyên; khoảng giữa lát bằng cạnh đá không rêu của khung lớn."""
    f = scale(P["horn"], 0.86); g = scale(P["frame"], 0.86); W, H = f.size; c = int(W * .395); r1 = W - c; mid = r1 - c; m = int(H * .27); out = Image.new("RGBA", (w, h))
    def colm(x0, x1, tx):
        for y0, y1, ty, th in [(0, m, 0, m), (m, H - m, m, h - 2 * m), (H - m, H, h - m, m)]: out.paste(f.crop((x0, y0, x1, y1)).resize((x1 - x0, th), Image.LANCZOS), (tx, ty))
    s = (w - 2 * c - mid) // 2; b = 34; gx0, gx1 = int(g.width * .40), int(g.width * .66)
    top = g.crop((gx0, 0, gx1, b)); bot = g.crop((gx0, g.height - b, gx1, g.height)); inner = f.crop((int(W * .42), int(H * .4), int(W * .58), int(H * .6)))
    for x0 in (c - 14, w - c - s - 14):
        L = s + 28; out.paste(inner.resize((L, h - 44), Image.LANCZOS), (x0, 22)); x = 0; i = 0
        while x < L:
            for im, y in ((top, 9), (bot, h - b - 9)):
                q = im.transpose(Image.FLIP_LEFT_RIGHT) if i % 2 else im; q = q.crop((0, 0, min(q.width, L - x), b)); out.paste(Image.new("RGBA", q.size), (x0 + x, 0 if y < 50 else h - 9)); out.alpha_composite(q, (x0 + x, y))
            x += top.width; i += 1
    keep = out.copy(); out2 = Image.new("RGBA", (w, h)); out = out2
    colm(0, c, 0); colm(c, r1, (w - mid) // 2); colm(r1, W, w - c)
    keep.alpha_composite(out); lo = np.asarray(keep).copy()
    return Image.fromarray(lo)

P["plaque"] = plaque(860, 236); raw = P["plaque"]; P["plaque"] = tint(raw, (34, 48, 43)); P["plaque_green"] = tint(raw, (74, 122, 52)); P["plaque_red"] = tint(raw, (150, 52, 44))
P["quest"] = scale(tint(plaque(1160, 236), (34, 48, 43)), 0.5)
sq = Image.open(f"{SRC}/07_gear.png").convert("RGBA"); la, m = nd.label(np.asarray(sq)[..., 3] > 40); ob = nd.find_objects(la); b = max((q for i, q in enumerate(ob) if q[0].start > 900 and q[1].start > 900), key=lambda q: (q[0].stop - q[0].start)); st = sq.crop((b[1].start, b[0].start, b[1].stop, b[0].stop)); print("slot", st.size)
def holed(im, col):
    q = np.asarray(im)[..., 3] > 128; hole = nd.binary_fill_holes(q); base = Image.fromarray((nd.binary_erosion(hole, iterations=3) * 255).astype("uint8")); o = Image.new("RGBA", im.size); o.paste(Image.new("RGBA", im.size, col), (0, 0), base); o.alpha_composite(im); return o
P["slot"] = holed(st, (26, 38, 36, 235)); pz = holed(st, (38, 56, 52, 255)); d = ImageDraw.Draw(pz); w, h = pz.size
for x in (.40, .60): d.rounded_rectangle((w * (x - .055), h * .32, w * (x + .055), h * .68), w * .03, fill=(243, 228, 196, 255), outline=(60, 48, 38, 255), width=3)
P["pause"] = pz
for k, v in P.items(): v.save(f"{OUT}/{k}.png")
