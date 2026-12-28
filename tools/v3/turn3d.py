#!/usr/bin/env python3
"""Nan khoi tu to nhieu goc V0.4: tach nen tung goc, moi lat ngang la mot hinh sieu elip chan boi bong truoc va bong ben, cat them theo bong tren, roi luu luoi + hinh da noi mau de phu len model.
Dung: turn3d.py <to_nhieu_goc.png> <ten> <ra.npz>. Buoc sau: blender -b -P turn3d_bl.py -- <ra.npz> <out.glb>"""
import sys
import numpy as np, cv2
from scipy import ndimage as nd
from turn_cfg import CFG
import thu_mat
SRC, NAME, OUT = sys.argv[1:4]; C = CFG[NAME]; N = C.get("n", 110)


def views():
    raw = cv2.imread(SRC, cv2.IMREAD_UNCHANGED); im = raw[..., 2::-1].copy(); lab = cv2.cvtColor(im, cv2.COLOR_RGB2LAB).astype(float); H, W = im.shape[:2]
    bg = np.stack([cv2.GaussianBlur(np.median(lab[::16, ::16, i]) * np.ones((H, W)), (0, 0), 3) for i in range(3)], -1)
    ring = np.concatenate([lab[:6].reshape(-1, 3), lab[-6:].reshape(-1, 3), lab[:, :6].reshape(-1, 3), lab[:, -6:].reshape(-1, 3)]); bg = np.median(ring, 0)
    d = np.sqrt((((lab - bg) * [.7, 1.6, 1.6]) ** 2).sum(-1)); m = d > C.get("thr", 13)
    if C.get("alpha"): m = raw[..., 3] > 110  # tờ nền trong suốt: lấy thẳng kênh alpha
    if C.get("grey"):  # bo hinh nom xam
        s = np.hypot(lab[..., 1] - 128, lab[..., 2] - 128); g = (s < (9 if C["grey"] is True else C["grey"])) & (lab[..., 0] > 95); g = nd.binary_opening(g, iterations=3); m &= ~nd.binary_dilation(g, iterations=3)
    m = nd.binary_opening(m, iterations=1); l, n = nd.label(m, np.ones((3, 3))); out = [np.zeros((H, W), bool) for _ in range(6)]
    hsv = cv2.cvtColor(im, cv2.COLOR_RGB2HSV)
    for i, sl in enumerate(nd.find_objects(l), 1):
        h = sl[0].stop - sl[0].start; w = sl[1].stop - sl[1].start; c = l[sl] == i; a = c.sum()
        if a < 60 or (h < 30 and w < 34 and hsv[sl][c][:, 1].mean() < 70): continue
        cy = (sl[0].start + sl[0].stop) / 2; cx = (sl[1].start + sl[1].stop) / 2; k = int(cy > H * .5) * 3 + min(2, int(cx / W * 3)); out[k][sl] |= c
    R = []
    for k, q in enumerate(out):
        if C.get("pair") and k != 5: q = one(q[:, ::-1])[:, ::-1] if C["pair"] == "L" and k in (0, 4) else one(q)  # "L": đúng chiếc chân trái, mặt ngoài quay ra ngoài
        q = nd.binary_closing(np.pad(q, 20), iterations=C.get("close", 2))[20:-20, 20:-20]; ys = np.where(q.sum(1) > 1)[0]; xs = np.where(q.sum(0) > 1)[0]; s = np.s_[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1]; q = q[s]; rgb = im[s]
        e = nd.binary_erosion(q, iterations=2); e = e if e.any() else q; j = nd.distance_transform_edt(~e, return_distances=False, return_indices=True); R.append((q, rgb[j[0], j[1]]))
    return dict(zip(("front", "right", "back", "left", "top", "q34"), R))


def one(q):  # to ve ca doi: lay chiec ben trai
    l, n = nd.label(q); xs = np.where(q.any(0))[0]; mid = (xs[0] + xs[-1]) // 2; a = q.copy(); a[:, mid + 1:] = False; l, n = nd.label(a); s = nd.sum(a, l, range(1, n + 1)); return l == 1 + int(np.argmax(s))


def fitm(m, w, h): return cv2.resize(m.astype(np.float32), (w, h), interpolation=cv2.INTER_AREA) > .5


def runs(m):  # m[hang, cot] -> u trong -1..1 theo tung doan lien, nua be rong
    u = np.full(m.shape, 9.0); hw = np.ones(m.shape)
    for r in range(m.shape[0]):
        x = np.flatnonzero(np.diff(np.concatenate([[0], m[r].astype(int), [0]])))
        for a, b in zip(x[::2], x[1::2]):
            t = np.arange(m.shape[1]); s = (t > a - 4) & (t < b + 3) if len(x) == 2 else (t >= a) & (t < b); k = (b - a) / 2; v = np.abs(t + .5 - (a + b) / 2) / k; q = s & (v < u[r]); u[r][q] = v[q]; hw[r][q] = k
    return u, hw


def pair(ua, ha, ub, hb, p): return (1 - (np.minimum(ua, 9) ** p + np.minimum(ub, 9) ** p) ** (1 / p)) * np.minimum(ha, hb)


V = views(); fr = V["front"][0]; ri = V["right"][0]
flip = C["side"] == "R"  # chuan: mat truoc nam ben trai
S = {"xp": V["left"] if flip else V["right"], "xn": V["right"] if flip else V["left"]}
top = V["top"]
if C.get("topfront") == "L": top = tuple(np.rot90(a, 1).copy() for a in top)  # dau dang o ben trai, quay cho xuong duoi
h, w = fr.shape; dd = np.mean([S[k][0].shape[1] / S[k][0].shape[0] for k in S]) * h; k = N / max(h, w, dd); nx, ny, nz = [max(8, int(round(a * k))) for a in (w, dd, h)]
F = fitm(fr, nx, nz)[::-1]  # [z, x]
Rm = (fitm(S["xp"][0], ny, nz) | fitm(S["xn"][0][:, ::-1], ny, nz))[::-1]  # [z, y], y tang ve phia sau
T = fitm(top[0], nx, ny)[::-1]  # [y, x]
P = 4; F, Rm, T = [np.pad(a, P) for a in (F, Rm, T)]
if C.get("sym"): F |= F[:, ::-1]
p = C["p"]; uf, hf = runs(F); ur, hr = runs(Rm); f = pair(uf[:, None, :], hf[:, None, :], ur[:, :, None], hr[:, :, None], p)  # [z, y, x]
if C["top"] and C.get("carve", True):
    T = nd.binary_dilation(T, iterations=1); ut, ht = runs(T); urt, hrt = runs(Rm.T); f = np.minimum(f, pair(ut[None], ht[None], urt.T[:, :, None], hrt.T[:, :, None], 6)); s = nd.distance_transform_edt(T) - nd.distance_transform_edt(~T); f = np.minimum(f, s[None])
f = np.clip(f, -3, 3); f = nd.gaussian_filter(f, C.get("blur", .9)) - C.get("thin", 0)


def nets(f):  # surface nets
    s = f > 0; a = f; Z, Y, X = f.shape; acc = np.zeros((Z - 1, Y - 1, X - 1, 3)); cnt = np.zeros((Z - 1, Y - 1, X - 1)); E = []
    for ax in range(3):
        d = np.eye(3, dtype=int)[ax]; o = [i for i in range(3) if i != ax]
        A = a[tuple(slice(0, n - d[i]) for i, n in enumerate(f.shape))]; B = a[tuple(slice(d[i], n) for i, n in enumerate(f.shape))]; c = (A > 0) != (B > 0); z = np.argwhere(c); t = (A / (A - B + 1e-12))[c]; pos = z.astype(float); pos[:, ax] += t; E.append((ax, z, A[c] > 0))
        for i in (0, 1):
            for j in (0, 1):
                q = z.copy(); q[:, o[0]] -= i; q[:, o[1]] -= j; np.add.at(acc, tuple(q.T), pos); np.add.at(cnt, tuple(q.T), 1)
    m = cnt > 0; idx = -np.ones(m.shape, int); idx[m] = np.arange(m.sum()); v = (acc[m] / cnt[m][:, None])[:, ::-1]; Q = []
    for ax, z, inside in E:
        o = [i for i in range(3) if i != ax]; L = []
        for i, j in ((0, 0), (1, 0), (1, 1), (0, 1)):
            q = z.copy(); q[:, o[0]] -= i; q[:, o[1]] -= j; L.append(idx[tuple(q.T)])
        L = np.stack(L, 1); fl = inside if ax != 1 else ~inside; L[fl] = L[fl][:, ::-1]; Q.append(L)
    return v, np.concatenate(Q)


f = np.pad(f, 1, constant_values=-3); v, q = nets(f); v = v - P - 1 + .5  # toa do voxel x,y,z voi 0..nx, 0..ny, 0..nz
occ = f[P + 1:P + 1 + nz, P + 1:P + 1 + ny, P + 1:P + 1 + nx] > 0
np.savez_compressed(OUT, v=v, q=q, dim=(nx, ny, nz), occ=occ, **thu_mat.clean(NAME, dict(front=V["front"][1], back=V["back"][1], xp=S["xp"][1], xn=S["xn"][1], top=top[1], q34=V["q34"][1]), (nx, ny, nz)))
print(NAME, "luoi", (nx, ny, nz), "dinh", len(v), "mat", len(q))
