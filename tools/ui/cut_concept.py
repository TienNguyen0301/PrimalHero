"""Cắt đúng hình dáng HUD và khung màn hình từ ảnh concept của dự án: xoá chữ/số mẫu, tách nền, giữ khung đá xương.
Dùng: python3 tools/ui/cut_concept.py concepts/ui game/assets/ui/kit"""
import sys
import cv2
import numpy as np
from PIL import Image, ImageDraw
SRC, OUT = sys.argv[1:3]
load = lambda n: np.asarray(Image.open(f"{SRC}/{n}.png").convert("RGB")).copy()
hud, board, res = load("ui_hud_high_fidelity"), load("ui_screens_board"), load("ui_hero_and_results")
DARK = (30, 43, 39)

def mask(shape, polys=(), circles=(), k=8):
    h, w = shape; im = Image.new("L", (w * k, h * k)); d = ImageDraw.Draw(im)
    for p in polys: d.polygon([(x * k, y * k) for x, y in p], fill=255)
    for x, y, r in circles: d.ellipse([(x - r) * k, (y - r) * k, (x + r) * k, (y + r) * k], fill=255)
    return np.asarray(im.resize((w, h), Image.BOX)).astype(float) / 255
def rrect(x0, y0, x1, y1, r):
    o = []
    for cx, cy, a in ((x1 - r, y0 + r, -90), (x1 - r, y1 - r, 0), (x0 + r, y1 - r, 90), (x0 + r, y0 + r, 180)):
        o += [(cx + r * np.cos(np.radians(a + t)), cy + r * np.sin(np.radians(a + t))) for t in range(0, 91, 10)]
    return o
def cut(img, x0, y0, x1, y1): return img[y0:y1, x0:x1].astype(float).copy()
def fill(im, m, col): return im * (1 - m[..., None]) + np.array(col, float) * m[..., None]
def save(im, a, name, scale=1.0):
    q = np.dstack([im * a[..., None], a * 255]).astype("float32")
    if scale != 1: q = cv2.resize(q, None, fx=scale, fy=scale, interpolation=cv2.INTER_CUBIC)
    al = np.clip(q[..., 3:], 0, 255); c = np.where(al > 1, q[..., :3] / np.maximum(al, 1) * 255, 0)
    if scale > 1.6:  # phóng to nhiều: làm nét lại cạnh
        c = c + 0.7 * (c - cv2.GaussianBlur(c.astype("float32"), (0, 0), scale * 0.9))
    Image.fromarray(np.clip(np.dstack([c, al]) + .5, 0, 255).astype("uint8")).save(f"{OUT}/{name}.png"); print(name, al.shape[1], al.shape[0])

# --- thanh máu + XP: khung nguyên, lòng tối
X, Y = 150, 48; im = cut(hud, X, Y, 540, 168); s = im.shape[:2]; sh = lambda p: [(x - X, y - Y) for x, y in p]
im = fill(im, mask(s, [sh(rrect(181, 66, 521, 101, 16))]), (22, 31, 29)); im = fill(im, mask(s, [sh([(178, 124), (184, 119), (243, 119), (256, 137), (243, 155), (184, 155), (178, 150)])]), DARK)
im = fill(im, mask(s, [sh([(262, 121.5), (510, 121.5), (518, 129), (518, 143), (510, 150.5), (258, 150.5), (264, 137)])]), (22, 31, 29))
save(im, mask(s, [sh([(150, 56), (520, 55), (530, 63), (535.5, 82), (530, 100), (520, 108.5), (150, 109)]), sh([(172, 112), (520, 116), (532, 138), (520, 161), (176, 163), (168, 156)]), sh([(150, 100), (250, 100), (250, 120), (168, 120)])]), "hud_bars", 1.5)
q = cut(hud, 176, 60, 228, 106); r = (q[..., 0] > 105) & (q[..., 0] > q[..., 1] * 1.55); r = cv2.morphologyEx(r.astype("uint8"), cv2.MORPH_CLOSE, np.ones((5, 5))); n, lab, st, _ = cv2.connectedComponentsWithStats(r); r = (lab == 1 + np.argmax(st[1:, 4])).astype("uint8"); c = max(cv2.findContours(r, 0, 2)[0], key=cv2.contourArea); r = np.zeros_like(r); cv2.drawContours(r, [c], -1, 1, -1)
save(q, cv2.GaussianBlur(cv2.dilate(r, np.ones((3, 3))).astype("float32"), (0, 0), .7), "hud_heart", 1.5)

# --- vòng xương chân dung: tóc che đoạn trên trái, chép đoạn xương sạch sang
C, R0, R1 = (92.0, 104.5), 57.0, 77.0; N = 720; ang = np.radians(np.arange(N) / 2.0); rad = np.arange(R0, R1, 0.5)
gx = (C[0] + np.outer(rad, np.cos(ang))).astype("float32"); gy = (C[1] + np.outer(rad, np.sin(ang))).astype("float32"); pol = cv2.remap(hud, gx, gy, cv2.INTER_CUBIC).astype(float)
A = lambda d: int((d % 360) * 2)
def copy(src, dst, n):
    for i in range(int(n * 2)): pol[:, (A(dst) + i) % N] = src_pol[:, (A(src) + i) % N]
src_pol = pol.copy(); copy(-38, 178, 100); copy(-38, 278, 46); copy(118, 66, 0)
yy, xx = np.mgrid[0:190, 0:190].astype("float32"); c = 95.0; rr = np.hypot(xx - c, yy - c); th = (np.degrees(np.arctan2(yy - c, xx - c)) % 360) * 2
ring = cv2.remap(np.concatenate([pol, pol[:, :2]], 1).astype("float32"), th.astype("float32"), ((rr - R0) / 0.5).astype("float32"), cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
im = np.where((rr > 60)[..., None], ring, np.array((32, 52, 49), float)); save(im, np.clip(75.5 - rr, 0, 1), "hud_ring", 1.5)
q = cut(hud, 78, 158, 120, 207); save(q, mask(q.shape[:2], [[(3, 3), (37.5, 3), (37, 30), (33, 33.5), (28, 32), (20.5, 45), (12, 32), (7, 33.5), (4, 28)]]), "hud_tag", 1.5)

# --- bảng nhiệm vụ, ô vàng, tạm dừng
X, Y = 18, 206; im = cut(hud, X, Y, 408, 308); s = im.shape[:2]; im = fill(im, mask(s, [[(x - X, y - Y) for x, y in [(50, 230), (372, 230), (381, 246), (381, 276), (369, 293), (54, 293), (44, 283), (44, 240)]]]), DARK)
save(im, mask(s, [[(x - X, y - Y) for x, y in p] for p in ([(32, 242), (44, 220), (376, 220), (392, 244), (392, 281), (371, 303), (52, 304), (32, 286)], [(22, 230), (26, 222), (38, 210), (50, 209), (62, 217), (62, 228), (48, 244), (34, 246), (23, 240)], [(366, 219), (374, 214), (386, 215), (390, 226), (402, 234), (403, 243), (393, 251), (382, 244), (380, 232)])]), "hud_quest", 1.148)
X, Y = 648, 50; im = cut(hud, X, Y, 826, 118); s = im.shape[:2]; im = fill(im, mask(s, [[(x - X, y - Y) for x, y in [(714, 63), (800, 63), (812, 83), (800, 105), (714, 105)]]]), DARK)
save(im, mask(s, [[(x - X, y - Y) for x, y in [(652, 82), (668, 57), (805, 56), (822, 82), (805, 114), (668, 114)]]]), "hud_gold", 1.148)
X, Y = 836, 44; im = cut(hud, X, Y, 924, 128); save(im, mask(im.shape[:2], [[(x - X, y - Y) for x, y in [(856, 48.5), (904, 48.5), (921, 65), (921, 106), (904, 123), (856, 123), (840, 106), (840, 65)]]]), "pause", 1.7)

# --- ô vũ khí, vòng kỹ năng
X, Y = 350, 1470; im = cut(hud, X, Y, 494, 1604); s = im.shape[:2]; im = fill(im, mask(s, [[(x - X, y - Y) for x, y in [(394, 1485), (448, 1485), (471, 1510), (471, 1566), (450, 1589), (393, 1589), (371, 1566), (371, 1510)]]]), DARK)
save(im, mask(s, [[(x - X, y - Y) for x, y in p] for p in ([(389, 1476.5), (453, 1476.5), (480, 1506), (480, 1570), (454, 1598), (388, 1598), (362, 1570), (362, 1506)], [(355, 1534), (360, 1530), (372, 1531), (375, 1547), (369, 1559), (359, 1555)], [(470, 1532), (482, 1529), (488, 1535), (486, 1551), (474, 1558), (468, 1546)])]), "slot", 1.6)
X, Y = 666, 1348; im = cut(hud, X, Y, 914, 1600); s = im.shape[:2]; cx, cy = 790.5 - X, 1472.5 - Y; yy, xx = np.mgrid[0:s[0], 0:s[1]]; rr = np.hypot(xx - cx, yy - cy); th = np.degrees(np.arctan2(yy - cy, xx - cx))
arc = np.clip(rr - 85, 0, 1) * np.clip(107 - rr, 0, 1) * ((th > -90.5) & (th < 90.5)); im = fill(im, arc, (24, 38, 35)); save(im, np.clip(118.5 - rr, 0, 1), "skill", 1.6)

# --- khung màn hình: trên (góc đá + bảng tiêu đề), giữa, dưới (đá rêu + rune + ô chứa tab)
K = 2.66
def text_out(im, boxes, m2=None):  # xoá chữ trên mặt đá bằng cách lấp từ đá xung quanh
    u = np.clip(im, 0, 255).astype("uint8"); m = np.zeros(im.shape[:2], "uint8")
    for x0, y0, x1, y1, lo in boxes:
        g = u[y0:y1, x0:x1].max(2) > lo; m[y0:y1, x0:x1] = cv2.dilate(g.astype("uint8"), np.ones((9, 9)))
    return cv2.inpaint(u, m, 6, cv2.INPAINT_TELEA).astype(float)
BG = (17.0, 28.0, 22.0)
def screen(src, x, name, bottom, title, wipe=(), low=0):
    im = cut(src, x, 12, x + 404, bottom); s = im.shape[:2]; im = fill(im, mask(s, [rrect(57, 10, 388, 60, 8)]), BG)
    im = text_out(im, [(x0 - x, y0 - 12, x1 - x, y1 - 12, lo) for x0, y0, x1, y1, lo in title])
    for x0, y0, x1, y1 in wipe: im[y0:y1, x0:x1] = BG
    if low:  # phần nền tối dưới bảng tiêu đề lẫn cảnh minh hoạ: đưa về màu nền chung
        g = np.zeros(s, "float32"); g[low:, 14:390] = (im[low:, 14:390].max(2) < 72); g = cv2.GaussianBlur(g, (0, 0), 1.0); im = fill(im, g, BG)
    save(im, mask(s, [[(24, 0), (380, 0), (396, 6), (404, 24), (404, s[0]), (0, s[0]), (0, 24), (8, 6)]]), name, K)
screen(board, 8, "scr_top", 198, [(112, 122, 312, 166, 118)])
screen(board, 1262, "scr_top_green", 274, [(1336, 184, 1590, 244, 150)], [(105, 250, 296, 262), (14, 236, 70, 262), (333, 232, 390, 262)], 200)
screen(res, 844, "scr_top_red", 258, [(936, 158, 1158, 218, 150)], (), 190)
im = cut(board, 8, 730, 412, 932); s = im.shape[:2]; im = fill(im, mask(s, [rrect(14, 88, 390, 180, 6), rrect(66, 0, 338, 26, 4), rrect(82, 0, 328, 67, 4)]), BG); a = mask(s, [[(0, 0), (404, 0), (404, s[0] - 24), (394, s[0] - 7), (380, s[0]), (24, s[0]), (8, s[0] - 7), (0, s[0] - 24)]])
save(im, a, "scr_bot", K); keep = np.r_[0:86, 176:s[0]]; save(im[keep], a[keep], "scr_bot_short", K)
im = cut(board, 8, 200, 412, 216); im = np.repeat(np.median(im, 0)[None], 8, 0); im[:, 14:390] = BG; save(im, np.ones(im.shape[:2]), "scr_mid", K)

# --- thẻ: lòng xanh rêu như concept (bộ V0.3 để lòng quá tối / quá sáng)
for n, c0, c1 in (("card", (46, 72, 50), (30, 50, 37)), ("card_sel", (50, 78, 52), (32, 54, 38))):
    q = np.asarray(Image.open(f"{OUT}/{n}.png").convert("RGBA")).astype(float); h, w = q.shape[:2]; yy, xx = np.mgrid[0:h, 0:w]; m = cv2.GaussianBlur(mask((h, w), [rrect(17, 17, w - 17, h - 17, 14)]).astype("float32"), (0, 0), 1.2)[..., None]
    t = np.clip(yy / h, 0, 1)[..., None]; q[..., :3] = q[..., :3] * (1 - m) + (np.array(c0) * (1 - t) + np.array(c1) * t) * m; Image.fromarray(np.clip(q + .5, 0, 255).astype("uint8")).save(f"{OUT}/{n}.png")
