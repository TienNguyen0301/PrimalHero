# Dong goi khung hinh ket xuat tu Eteru-ThreeJS-VFX (Apache 2.0) thanh anh chuoi cho Godot: cat sat, nhuom mep trong suot, luu webp + flip.json
# python3 pack_flip.py <thu muc bake> <thu muc ra> [ten...]   (co ten thi chi goi may cai do, giu nguyen cac cai khac trong flip.json)
import sys, json, math, os
import numpy as np
from PIL import Image
from scipy import ndimage as nd
from concurrent.futures import ThreadPoolExecutor
B, O, ONLY = sys.argv[1], sys.argv[2], sys.argv[3:]
# ten: (o vuong px, giay choi trong game)
T = dict(slam=(320, .95), meteor=(288, .80), spikes=(288, 1.0), bomb=(288, .62), react=(288, .90), ice=(288, 1.0), toxic=(160, .85), dust=(128, .60), hit=(160, .38), boulder=(256, .80), lava=(192, .50), icehit=(160, .42), thunder=(192, .40), rune=(224, 1.6),
    quills=(288, 1.7), orbit=(288, 1.35), nails=(288, 1.45), briar=(288, 2.0), claws=(256, .75), bone=(256, 1.95), rift_e=(224, 1.15), rift_se=(224, 1.15), rift_s=(224, 1.15), rift_ne=(224, 1.15), rift_n=(224, 1.15))
def one(n):
    m = json.load(open(f'{B}/{n}.json')); Z, N = m['z'], m['n']; a = np.fromfile(f'{B}/{n}.raw', np.uint8).reshape(N, Z, Z, 4); px, sec = T[n]
    t = math.tan(math.radians(m['fov'] / 2)); p = math.radians(m['pitch']); dz = m['dist'] + m['aim'] * math.sin(p); oy = (.5 + .5 * m['aim'] * math.cos(p) / (dz * t)) * Z; ox = Z / 2; mpp = 2 * dz * t / Z
    A = a[..., 3].max(0) > 40; A = nd.binary_opening(A, iterations=2); ys, xs = np.where(A); x0, x1, y0, y1 = xs.min(), xs.max(), ys.min(), ys.max()
    hw = max(ox - x0, x1 - ox); c = int(min(Z, max(2 * hw, y1 - y0) * 1.06)); X = int(np.clip(ox - c / 2, 0, Z - c)); Y = int(np.clip((y0 + y1) / 2 - c / 2, 0, Z - c))
    W = np.array([(f[..., 3] > 90).any(0).sum() for f in a]); r = np.percentile(W, 85) / 2 * mpp
    col = math.ceil(math.sqrt(N)); row = math.ceil(N / col); out = np.zeros((row * px, col * px, 4), np.uint8)
    g = np.minimum(np.arange(px), np.arange(px)[::-1]) / (px * .05); fe = np.clip(np.minimum.outer(g, g), 0, 1)
    bb = []  # phan co hinh cua tung khung (0..1), game chi ve phan do
    for i, f in enumerate(a):
        f = f[Y:Y + c, X:X + c].astype(np.float32) / 255; al = f[..., 3:]; pm = np.concatenate([f[..., :3] * al, al], 2)
        q = np.stack([np.asarray(Image.fromarray(pm[..., k]).resize((px, px), Image.BOX if c > px * 1.5 else Image.LANCZOS)) for k in range(4)], 2).clip(0, 1); al = q[..., 3]; rgb = q[..., :3] / np.maximum(al, 1e-4)[..., None]
        solid = al > .06
        if solid.any(): rgb = rgb[tuple(nd.distance_transform_edt(~solid, return_distances=False, return_indices=True))]
        al = np.where(al < .03, 0, al) * fe; out[i // col * px:(i // col + 1) * px, i % col * px:(i % col + 1) * px] = (np.dstack([rgb.clip(0, 1), al]) * 255 + .5).astype(np.uint8)
        vy, vx = np.where(al > .02); bb.append([0, 0, .05, .05] if not len(vx) else [round(float(v), 3) for v in (max(0, vx.min() - 2) / px, max(0, vy.min() - 2) / px, min(px, vx.max() + 3) / px, min(px, vy.max() + 3) / px)])
    Image.fromarray(out).save(f'{O}/{n}.webp', quality=80, method=4, exact=True)
    return n, dict(id=m['id'], src=m['name'], n=N, cols=col, rows=row, sec=sec, size=round(c * mpp, 3), r=round(float(r), 3), ox=round((ox - X) / c, 4), oy=round((oy - Y) / c, 4), bb=bb)
with ThreadPoolExecutor(3) as ex: new = dict(ex.map(one, ONLY or T))
M = {**json.load(open(f'{O}/flip.json')), **new} if ONLY else new
json.dump(M, open(f'{O}/flip.json', 'w'), indent=1); [print(k, {a: b for a, b in v.items() if a != 'bb'}) for k, v in new.items()]
