"""Cắt các tấm icon 4×4 trong concepts/ui_kit_v03 thành PNG rời 192×192.
Dùng: python3 tools/ui/cut_icons.py concepts/ui_kit_v03 game/assets/ui/icons2 [tên,tên,...]"""
import os
import sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
SRC, OUT = sys.argv[1:3]; S = 192
NAMES = {
    "01_menu": "village hero head bag map paw hammer quest book gear sound music vibrate globe privacy exit",
    "03_combat": "heart xp target hit fire oil ice bolt water poison shield boot armorbreak cooldown boss skill",
    "04_state": "star star_off lock unlock up plus check close retry next prev swap rare_green rare_blue rare_purple rare_gold",
    "05_system": "menu filter levelup info warn hourglass compass search joystick lockgear flag camp petfood portal chat go_village",
    "06_loot": "coin gem stone wood bone chest chest_open trophy defeat goldbag gift campfire treasure_map gate medal crate",
    "07_gear": "w_pebble w_fire w_oil w_crystal w_hammer w_bolt g_armor g_amulet g_a g_b g_c g_d g_e g_f g_g g_h",
}
USED = set(sys.argv[3].split(",")) if len(sys.argv) > 3 else None  # chỉ xuất icon game đang dùng cho nhẹ bản web
os.makedirs(OUT, exist_ok=True)
for f, names in NAMES.items():
    p = f"{SRC}/{f}.png"
    if not os.path.exists(p): print("thiếu", p); continue
    im = np.asarray(Image.open(p).convert("RGBA")).astype(float); h, w = im.shape[:2]; a = im[..., 3]
    lab, n = nd.label(nd.binary_dilation(a > 40, iterations=2)); com = nd.center_of_mass(a, lab, range(1, n + 1)); size = nd.sum(a > 40, lab, range(1, n + 1))
    cell = np.zeros(n + 1, int) - 1
    big = [i for i in range(n) if size[i] > 2500]
    for i in big: cell[i + 1] = min(3, int(com[i][0] / h * 4)) * 4 + min(3, int(com[i][1] / w * 4))
    for i in range(n):  # mảnh vụn nhập vào icon lớn gần nhất
        if cell[i + 1] < 0 and size[i] > 12: j = min(big, key=lambda b: np.hypot(com[b][0] - com[i][0], com[b][1] - com[i][1])); cell[i + 1] = cell[j + 1]
    own = cell[lab]
    for k, nm in enumerate(names.split()):
        if USED and nm not in USED: continue
        m = own == k
        if not m.any(): print("trống", f, nm); continue
        ys, xs = np.nonzero(m & (a > 16)); y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
        c = im[y0:y1, x0:x1].copy(); c[..., 3] *= m[y0:y1, x0:x1]; q = max(c.shape[:2]) + 6; sq = np.zeros((q, q, 4)); oy, ox = (q - c.shape[0]) // 2, (q - c.shape[1]) // 2; sq[oy:oy + c.shape[0], ox:ox + c.shape[1]] = c
        sq[..., :3] *= sq[..., 3:] / 255  # thu nhỏ trên màu nhân alpha để không viền tối
        r = np.dstack([np.asarray(Image.fromarray(sq[..., i].astype("float32")).resize((S, S), Image.LANCZOS)) for i in range(4)]); al = np.clip(r[..., 3:], 0, 255); r[..., :3] = np.where(al > 1, r[..., :3] / np.maximum(al, 1) * 255, 0); r[..., 3:] = al
        Image.fromarray(np.clip(r + 0.5, 0, 255).astype("uint8")).save(f"{OUT}/{nm}.png")
