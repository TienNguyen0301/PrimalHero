#!/usr/bin/env python3
# Dựng model 3D từ một hình icon vẽ gần thẳng: lấy viền làm hình, phồng dày theo khoảng cách tới viền, dùng luôn màu của hình cho hai mặt.
# icon3d.py <thư mục icon> <thư mục ra> [id...]   Trục: +Y là đầu mũi (hoặc đầu trên), +X là hướng bắn của cung, gốc ở chỗ tay cầm. Đơn vị m.
import sys, os, json, struct, io
import numpy as np, cv2
from scipy.spatial import Delaunay
from PIL import Image
# rot: xoay ngược kim đồng hồ (độ) để trục dọc đứng thẳng; h: chiều cao m; grip: chỗ cầm trên hình (0..1); cut: vùng xoá; line: nối lại dây
CFG = {
    # cut bỏ dây và mũi tên vẽ liền trong hình, vì trong game dây kéo được thật (held.gd); ends: hai đầu buộc dây
    "wp_sling": dict(rot=36, h=.80, grip=(.22, .74), ends=[(.455, .215), (.775, .36)],
        cut=[[(.495, .17), (.59, .12), (.60, .05), (.82, .05), (.89, .18), (.92, .32), (.92, .45), (.862, .445), (.862, .35), (.82, .305), (.74, .295), (.68, .33), (.58, .32), (.55, .26), (.495, .285)]]),
    "wp_bow_ice": dict(rot=20, h=1.30, grip=(.385, .49), flip=True, ends=[(.785, .225), (.525, .80)],
        cut=[[(.07, .49), (.255, .49), (.262, .56), (.262, .70), (.07, .70)], [(.47, .47), (.66, .35), (.70, .29), (.93, .29), (.93, .45), (.76, .45), (.70, .43), (.50, .50)],
             [(.735, .245), (.815, .245), (.565, .79), (.50, .785)]]),
    "wp_crossbow": dict(rot=38, h=1.05, grip=(.30, .62)),
    "wp_bow_thunder": dict(rot=20, h=1.35, grip=(.515, .53), ends=[(.405, .275), (.14, .80)],
        cut=[[(.355, .295), (.435, .30), (.20, .78), (.08, .785)], [(.12, .55), (.32, .57), (.425, .53), (.425, .60), (.34, .64), (.335, .715), (.26, .76), (.13, .73)], [(.585, .42), (.66, .36), (.70, .29), (.78, .26), (.92, .24), (.92, .43), (.72, .44), (.605, .50)]]),
    "wp_crossbow_fire": dict(rot=34, h=1.10, grip=(.30, .60), glow=True),
    "wp_spear_fire": dict(rot=42, h=1.45, grip=(.33, .66), glow=True),
    "wp_bolas": dict(rot=0, h=.72, grip=(.62, .27)),
    "wp_axe_ice": dict(rot=30, h=.95, grip=(.27, .62)),
    "wp_blowgun": dict(rot=42, h=1.10, grip=(.42, .55)),
    "wp_boomerang": dict(rot=-45, h=.42, grip=(.38, .38)),
    # món ghép V0.9
    "wp_mix_steam": dict(rot=38, h=1.45, grip=(.36, .64), glow=True, solo=True),
    "wp_mix_bolas": dict(rot=0, h=.76, grip=(.71, .25), glow=True, solo=True),
    "wp_mix_rang": dict(rot=-45, h=.46, grip=(.38, .38)),
    "wp_mix_bow": dict(rot=33, h=1.35, grip=(.45, .42), flip=True, ends=[(.80, .18), (.37, .85)]),
    "wp_mix_xbow": dict(rot=38, h=1.12, grip=(.30, .66), glow=True),
    "wp_mix_axe": dict(rot=30, h=.98, grip=(.29, .69)),
}

# V1.0: 6 loại x 8 bậc (concepts/v10). auto: góc xoay tự tính từ hình; m: cỡ cạnh dài nhất thay cho h; glow: vùng sáng theo chất liệu bậc
GL = ["gem", "gem", "ice", "fire", "fire", "fire", "gem", "gem"]
_E = {"sling": [((.51, .08), (.77, .245)), ((.36, .16), (.765, .30)), ((.37, .20), (.72, .34)), ((.44, .08), (.79, .21)), ((.455, .07), (.765, .21)), ((.41, .07), (.745, .20)), ((.37, .075), (.79, .225)), ((.43, .08), (.80, .225))],
      "bow": [((.765, .08), (.50, .915)), ((.79, .075), (.51, .92)), ((.785, .08), (.515, .915)), ((.775, .07), (.505, .92)), ((.785, .10), (.55, .925)), ((.785, .075), (.565, .925)), ((.79, .10), (.54, .925)), ((.79, .14), (.59, .905))]}
_G = {"sling": [(.31, .70), (.31, .72), (.33, .72), (.32, .72), (.32, .76), (.32, .73), (.33, .75), (.31, .76)], "bow": [(.40, .455), (.40, .46), (.39, .455), (.355, .46), (.40, .475), (.37, .475), (.36, .46), (.425, .48)],
      "xbow": [(.32, .60), (.30, .65), (.33, .64), (.28, .64), (.35, .64), (.32, .62), (.36, .60), (.33, .62)], "rang": [(.34, .32), (.36, .34), (.36, .38), (.50, .50), (.44, .44), (.36, .36), (.36, .50), (.36, .38)]}
for _t in range(8):
    _k = 1 + .02 * _t; _q = dict(glow=GL[_t], solo=True)  # bậc cao to hơn một chút
    CFG[f"wp_sling_{_t + 1}"] = dict(rot="fork", h=.80 * _k, grip=_G["sling"][_t], ends=_E["sling"][_t], **_q)
    CFG[f"wp_bow_{_t + 1}"] = dict(rot="ends", h=1.28 * _k, grip=_G["bow"][_t], ends=_E["bow"][_t], flip=True, **_q)
    CFG[f"wp_xbow_{_t + 1}"] = dict(rot=33 if _t == 4 else 38, h=1.05 * _k, grip=_G["xbow"][_t], **_q)
    CFG[f"wp_spear_{_t + 1}"] = dict(rot="long", h=1.42 * _k, grip=.40, **_q)
    CFG[f"wp_blow_{_t + 1}"] = dict(rot="long", h=1.06 * _k, grip=.44, **_q)
    CFG[f"wp_rang_{_t + 1}"] = dict(rot=-45, m=.92 * _k, grip=_G["rang"][_t], **_q)
    CFG[f"pr_ball_{_t + 1}"] = dict(rot=0, h=.40, grip=(.5, .5), ball=True, glow=GL[_t], tex=128, step=19)
    for _n, _h in (("arrow", 1.08), ("bolt", 1.0), ("dart", .62)): CFG[f"pr_{_n}_{_t + 1}"] = dict(rot=0, h=_h, grip=(.5, .5), glow=GL[_t], solo=True, tex=128, step=17)


def axis(im, c):  # đổi "auto" thành góc và chỗ cầm thật
    if isinstance(c["rot"], str):
        if c["rot"] == "long":  # lao, ống thổi: trục dài nhất của hình; grip là tỉ lệ tính từ chuôi
            ys, xs = np.nonzero(im[..., 3] > 110); n = im.shape[0]; p = np.stack([xs, -ys], 1).astype(float); m = p.mean(0); d = np.linalg.eigh(np.cov((p - m).T))[1][:, 1]; d = d if d[1] > 0 else -d; t = (p - m) @ d
            q = m + d * (t.min() + (t.max() - t.min()) * c["grip"]); c = dict(c, grip=(q[0] / n, -q[1] / n))
        else:
            (ax, ay), (bx, by) = c["ends"]; g = c["grip"]
            if c["rot"] == "ends": d = np.array([ax - bx, by - ay])
            else: d = np.array([(ax + bx) / 2 - g[0], g[1] - (ay + by) / 2]); d /= np.linalg.norm(d); e = np.array([bx - ax, ay - by]); e /= np.linalg.norm(e); d = d + np.array([-e[1], e[0]])
        c = dict(c, rot=float(np.degrees(np.arctan2(d[0], d[1]))))
    return c


def mesh(im, c):
    a = im[..., 3].copy(); n = a.shape[0]
    for poly in c.get("cut", []): cv2.fillPoly(a, [np.round(np.array(poly) * n).astype(np.int32)], 0)
    rgb = im[..., :3].copy()
    for (p, q) in c.get("line", []):  # dây cung liền lại sau khi bỏ mũi tên: hai màu xoắn như dây thừng trong hình
        P, Q = np.array(p) * n, np.array(q) * n; L = np.linalg.norm(Q - P); d = (Q - P) / L; o = np.array([-d[1], d[0]])
        yy, xx = np.mgrid[0:n, 0:n]; r = np.stack([xx - P[0], yy - P[1]], -1); s, t = r @ d, r @ o; m = (abs(t) < 5.2) & (s > 0) & (s < L) & (a < 128)
        k = (.5 + .5 * np.sin((s + t * 1.6) * .75))[..., None]; col = np.array([150, 98, 44]) * (1 - k) + np.array([226, 176, 100]) * k; rgb[m] = col[m]; a[m] = 255
    mask = cv2.morphologyEx((a > 110).astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)); k, lab, st, _ = cv2.connectedComponentsWithStats(mask)
    for i in range(1, k):
        if st[i, 4] < (st[1:, 4].max() if c.get("solo") else 700): mask[lab == i] = 0
    dt = cv2.GaussianBlur(cv2.distanceTransform(mask, cv2.DIST_L2, 5), (0, 0), 1.6); cs, _ = cv2.findContours(mask, cv2.RETR_CCOMP, cv2.CHAIN_APPROX_NONE); rim = []
    for q in cs:
        q = q[:, 0].astype(float)
        if len(q) < 16: continue
        q = np.stack([np.convolve(np.r_[q[-3:, i], q[:, i], q[:3, i]], np.ones(7) / 7, "valid") for i in (0, 1)], 1); step = c.get("step", 7.5); m = max(8, int(len(q) / step)); rim.append(q[np.linspace(0, len(q), m, endpoint=False).astype(int)])
    rim = np.vstack(rim); g = c.get("step", 7.5) * 26 / 15; X, Y = np.meshgrid(np.arange(g / 2, n, g), np.arange(g / 2, n, g)); X[1::2] += g / 2; P = np.stack([X.ravel(), Y.ravel()], 1); P = P[(P < n - 1).all(1)]; P = P[dt[P[:, 1].astype(int), P[:, 0].astype(int)] > 6.5]
    # đường sống giữa: phần mảnh như dây, cán cần điểm ở giữa mới có độ dày
    rg = (dt >= cv2.dilate(dt, np.ones((5, 5)))) & (dt > 1.8) & (dt < 9); ry, rx = np.nonzero(rg); keep = []
    for x, y in zip(rx, ry):
        if all((x - u) ** 2 + (y - v) ** 2 > 64 for u, v in keep): keep.append((x, y))
    if keep: P = np.vstack([P, np.array(keep, float)])
    V = np.vstack([rim, P]); T = Delaunay(V).simplices; ct = V[T].mean(1); T = T[mask[np.clip(ct[:, 1], 0, n - 1).astype(int), np.clip(ct[:, 0], 0, n - 1).astype(int)] > 0]
    d = np.zeros(len(V)); d[len(rim):] = dt[P[:, 1].astype(int), P[:, 0].astype(int)]; z = 29 * (np.minimum(d, 26) / 26) ** .62
    if c.get("ball"): z = np.sqrt(np.maximum(0, (n / 2 * .94) ** 2 - ((V - n / 2) ** 2).sum(1))); z[:len(rim)] = 0
    # nới màu ra ngoài viền
    f = rgb.astype(np.uint8); hole = (mask == 0).astype(np.uint8); near = cv2.dilate(mask, np.ones((25, 25), np.uint8)); f = cv2.inpaint(f, (hole & near), 3, cv2.INPAINT_TELEA) if hole.any() else f
    f[(near == 0)] = np.median(f[mask > 0], 0)
    return V, T, z, len(rim), f


def build(src, out, name):
    im = np.array(Image.open(f"{src}/{name}.png").convert("RGBA")); c = axis(im, CFG[name]); n = im.shape[0]; V, T, z, nr, tex = mesh(im, c); uv = V / n; g = np.array(c["grip"]) * n
    p = (V - g) * [1, -1]; a = np.radians(c["rot"]); p = p @ np.array([[np.cos(a), np.sin(a)], [-np.sin(a), np.cos(a)]]); k = c["m"] / np.ptp(p, 0).max() if "m" in c else c["h"] / np.ptp(p[:, 1]); p *= k; z = z * k
    if c.get("flip"): p[:, 0] *= -1
    for e in c.get("ends", []):
        q = ((np.array(e) * n - g) * [1, -1]) @ np.array([[np.cos(a), np.sin(a)], [-np.sin(a), np.cos(a)]]) * k; print("  dau day", name, round(-q[0] if c.get("flip") else q[0], 3), round(q[1], 3))
    N = len(V); idb = np.arange(N); idb[nr:] += N - nr; pos = np.vstack([np.c_[p, z], np.c_[p[nr:], -z[nr:]]]); UV = np.vstack([uv, uv[nr:]]); F = []
    for t in T:
        A, B, C = p[t]; s = np.cross(B - A, C - A)
        if s < 0: t = t[::-1]
        F.append(t); F.append(idb[t[::-1]])
    F = np.array(F); no = np.zeros_like(pos); fn = np.cross(pos[F[:, 1]] - pos[F[:, 0]], pos[F[:, 2]] - pos[F[:, 0]])
    for i in range(3): np.add.at(no, F[:, i], fn)
    no /= np.linalg.norm(no, axis=1)[:, None] + 1e-12
    def jpg(x, s): b = io.BytesIO(); Image.fromarray(x.astype(np.uint8)).resize((s, s), Image.LANCZOS).save(b, "JPEG", quality=92); return b.getvalue()
    ims = [(name + "_albedo", jpg(tex, c.get("tex", 256)))]
    if c.get("glow"):
        r, gg, b = [tex[..., i].astype(float) / 255 for i in range(3)]; mx = tex.max(-1) / 255.; mn = tex.min(-1) / 255.; sa = (mx - mn) / np.maximum(mx, .01); gl = c["glow"]
        m = ((gg > r + .12) & (sa > .5) & (mx > .52)) if gl == "gem" else ((b > r + .2) & (mx > .72)) if gl == "ice" else ((r > .88) & (sa > .74) & (gg > .30)); m = m.astype(np.float32); ims.append((name + "_glow", jpg(tex * cv2.GaussianBlur(m, (0, 0), 2)[..., None] * .8, 128)))
    blob = b""; views = []
    def put(b, tgt=None):
        nonlocal blob
        blob += b"\0" * (-len(blob) % 4); v = dict(buffer=0, byteOffset=len(blob), byteLength=len(b)); blob += b
        if tgt: v["target"] = tgt
        views.append(v); return len(views) - 1
    acc = [dict(bufferView=put(pos.astype("<f4").tobytes(), 34962), componentType=5126, count=len(pos), type="VEC3", min=pos.min(0).tolist(), max=pos.max(0).tolist()), dict(bufferView=put(no.astype("<f4").tobytes(), 34962), componentType=5126, count=len(pos), type="VEC3"),
           dict(bufferView=put(UV.astype("<f4").tobytes(), 34962), componentType=5126, count=len(pos), type="VEC2"), dict(bufferView=put(F.astype("<u2").tobytes(), 34963), componentType=5123, count=F.size, type="SCALAR")]
    mat = dict(name=name, pbrMetallicRoughness=dict(baseColorTexture=dict(index=0), metallicFactor=0, roughnessFactor=.9))
    if len(ims) > 1: mat.update(emissiveTexture=dict(index=1), emissiveFactor=[1, 1, 1])
    J = dict(asset=dict(version="2.0"), scene=0, scenes=[dict(nodes=[0])], nodes=[dict(mesh=0, name=name)], meshes=[dict(name=name, primitives=[dict(attributes=dict(POSITION=0, NORMAL=1, TEXCOORD_0=2), indices=3, material=0)])], materials=[mat], accessors=acc,
             textures=[dict(source=i) for i in range(len(ims))], images=[dict(name=k, mimeType="image/jpeg", bufferView=put(b)) for k, b in ims], bufferViews=views)
    blob += b"\0" * (-len(blob) % 4); J["buffers"] = [dict(byteLength=len(blob))]; j = json.dumps(J).encode(); j += b" " * (-len(j) % 4)
    with open(f"{out}/{name}.glb", "wb") as fh: fh.write(struct.pack("<4sII", b"glTF", 2, 28 + len(j) + len(blob)) + struct.pack("<I4s", len(j), b"JSON") + j + struct.pack("<I4s", len(blob), b"BIN\0") + blob)
    print(name, len(F), "tam giác", pos.min(0).round(2).tolist(), pos.max(0).round(2).tolist())


if __name__ == "__main__":
    os.makedirs(sys.argv[2], exist_ok=True)
    for q in sys.argv[3:] or CFG: build(sys.argv[1], sys.argv[2], q)
