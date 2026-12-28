# Ghep hang concept (tren) voi anh dung (duoi): python3 tools/v3/prop_cmp.py <thu_muc_anh> <anh_ra.png> <id...>
import sys, json, os, glob
from PIL import Image
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../docs/design/v3/")
M = json.load(open(D + "manifest.json"))["models"]
Y = {"combat_props": [62, 200, 358, 524, 679, 813, 972], "green_kit": [50, 274, 428, 616, 762, 940], "terrain_supplement": [114, 279, 437, 595, 726, 877, 1015]}
W = 260
src, out, ids = sys.argv[1], sys.argv[2], sys.argv[3:]
o = Image.new("RGB", (W * 5, (W + 190) * len(ids)), "#d8d8da")
for k, i in enumerate(ids):
    x = next(m for m in M if m["id"] == i)
    key = os.path.basename(x["sheet"])[:-4]
    im = Image.open(D + x["sheet"]).convert("RGB")
    same = [m["id"] for m in M if m["sheet"] == x["sheet"]]
    n, r = len(same), same.index(i)
    y0 = k * (W + 190)
    if n == 1:  # 1 con ca sheet
        im.thumbnail((W * 5, 186)); o.paste(im, (0, y0))
    else:
        h = im.height
        yy = Y.get(key) or [int(h * (.065 + .935 * q / n)) for q in range(n + 1)]
        a = im.crop((0, max(0, yy[r] - 6), im.width, min(h, yy[r + 1] + 6)))
        a.thumbnail((W * 5, 186)); o.paste(a, ((W * 5 - a.width) // 2, y0))
    for c, v in enumerate(("a_front", "b_back", "c_top", "d_bottom", "e_q34")):
        f = "%s/%s__%s.png" % (src, i, v)
        if os.path.exists(f):
            o.paste(Image.open(f).convert("RGB").resize((W, W)), (c * W, y0 + 188))
o.save(out)
