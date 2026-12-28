# Phan dung chung cua bo model Primal Hero (dua tren prop_lib / creature_lib cua du an Nem Da Dat Bom 3D).
# Truc: X phai, -Y mat truoc, Z len; met; hero cao ~1,8 m. GLB xuat ra mat truoc +Z cua Godot.
import math, random
import numpy as np
import bmesh
from mathutils import Vector, Matrix
import prop_lib
from prop_lib import Prop, MOTIF, REPEAT, KEY, SQ, stroke, rot, mix, srgb, orient, m_zigzag

pi = math.pi
V = Vector
ENV, WPN, CRE = "game/assets/models/env", "game/assets/models/weapons", "game/assets/models/creatures"
ROCK, ROCK2, ROCKL, BONE, BONE2, TEAL, TEALD = "#6b6568", "#7d7678", "#8f8883", "#efdcb2", "#d8bd8a", "#2b9c93", "#1a6e69"
WOOD, WOODD, LEA, OLIVE, OLIVE2, OLIVED = "#8b5833", "#5e3a24", "#b07a3c", "#93ad38", "#6d8f2e", "#456b27"

MOTIF["tealkey"] = lambda: stroke([rot(KEY, 45, .78)], .062, "#2fc0b4", "#4c4448")
MOTIF["tealkey_glow"] = lambda: stroke([rot(KEY, 45, .78)], .066, "#22c9ba")
MOTIF["tealkey0_glow"] = lambda: stroke([rot(KEY, 0, .95)], .080, "#22c9ba")
MOTIF["tealdia_glow"] = lambda: stroke([rot(SQ(.29), 45), rot(SQ(.09), 45)], .060, "#2fe0d0")
MOTIF["creamkey"] = lambda: stroke([rot(KEY, 45, .72)], .055, "#e9dcae", "#0f5b53")
MOTIF["creamdia"] = lambda: stroke([rot(SQ(.30), 45), rot(SQ(.11), 45)], .055, "#e9dcae", "#0f5b53")
MOTIF["creamchev"] = lambda: stroke([[(.1, .62), (.5, .34), (.9, .62)], [(.1, .86), (.5, .58), (.9, .86)]], .055, "#e9dcae")
MOTIF["lavazig_glow"] = lambda: m_zigzag(k=6, y0=.44, amp=.13, w=.05, col="#ffb020", lite="#e8601a")
REPEAT.add("lavazig_glow")
MOTIF["furv"] = lambda: _furv()


def _furv(n=128):  # song giua sang + ranh toi manh cua mang long
    from prop_lib import _xy, _ss
    u, v = _xy(n); q = abs(v - .5) * 2
    o = np.zeros((n, n, 4))
    rib = (1 - _ss(.03, .16, q)) * .22 * _ss(.1, .4, u)
    str_ = _ss(.35, .5, q) * (1 - _ss(.5, .62, q)) * .20
    o[..., :3] = np.where((rib >= str_)[..., None], srgb("#ffd9a8"), srgb("#2a120a"))
    o[..., 3] = np.maximum(rib, str_)
    return o


def ell(cx, cy, z, rx, ry, n=16, tilt=0.0, a0=0.0):
    return [(cx + math.cos(a) * rx, cy + math.sin(a) * ry, z + tilt * math.cos(a)) for a in [a0 + 2 * pi * i / n for i in range(n)]]


class Kit:  # tron vao Prop hoac Creature
    def fit(self, s):  # phong ca model (diem, xuong, doi cho trong clip) ve co that
        self.V = [v * s for v in self.V]
        if hasattr(self, "bones"):
            self.bones = [(n, q, h * s, t * s, d) for n, q, h, t, d in self.bones]
            for k, (sec, keys, loop) in list(self.clips.items()):
                self.clips[k] = (sec, {b: [(q[0], q[1], tuple(x * s for x in q[2]), *q[3:]) if len(q) > 2 else q for q in K] for b, K in keys.items()}, loop)
            if hasattr(self, "face"): self.face = tuple(x * s for x in self.face)
        return self

    def fur(self, c, n, d, L, W, ca, cb, lift=.22, th=.16, rows=4, veins=True, sharp=.04, **kw):
        # mang long / la / long vu nam tren mat phap tuyen n, chia theo d
        n = V(n).normalized(); d = V(d); d = (d - n * d.dot(n)).normalized(); r = n.cross(d)
        prof = {3: [(0, .62), (.45, 1), (1, sharp)], 4: [(0, .55), (.35, 1), (.70, .78), (1, sharp)], 5: [(0, .5), (.25, .92), (.5, 1), (.78, .66), (1, sharp)]}[rows]
        bm = bmesh.new(); st = bm.loops.layers.uv.new("st"); uv = {}; R = []
        for t, w in prof:
            o = V(c) + d * L * t + n * lift * L * t * t
            q = []
            for x, z, vv in ((-1, 0, 0), (0, 1, .5), (1, 0, 1), (0, -.6, .5)):
                v = bm.verts.new(o + r * x * W / 2 * w + n * z * th * W * (.3 + .7 * w)); uv[v] = (t, vv); q.append(v)
            R.append(q)
        for A, B in zip(R, R[1:]):
            for j in range(4): bm.faces.new((A[j], A[(j + 1) % 4], B[(j + 1) % 4], B[j]))
        bm.faces.new(R[0][::-1]); bm.faces.new(R[-1])
        for f in bm.faces:
            for l in f.loops: l[st].uv = uv[l.vert]
        orient(bm)
        kw.setdefault("edge", 0); kw.setdefault("var", .07); kw.setdefault("flat", False)
        self.put(bm, lambda co, m, s: mix(cb, ca, min(1, max(0, s[0] * 1.05 + .06))), dec=[("furv", lambda p, m, s: s)] if veins else (), **kw)

    def flap(self, pts, nrm, W, ca, cb, prof=None, th=.03, motif=None, ds=.8, at=.5, **kw):
        # manh la / vai / da bam theo duong pts (goc -> ngon), nrm = phap tuyen tung diem (hoac 1 huong chung)
        P = [V(q) for q in pts]; N = [V(q).normalized() for q in nrm] if isinstance(nrm[0], (tuple, list, Vector)) else [V(nrm).normalized()] * len(P)
        prof = prof or [.55, .95, 1, .72, .04]
        bm = bmesh.new(); st = bm.loops.layers.uv.new("st"); uv = {}; R = []
        for i, (q, n) in enumerate(zip(P, N)):
            t = i / (len(P) - 1); d = (P[min(i + 1, len(P) - 1)] - P[max(i - 1, 0)]).normalized(); r = n.cross(d).normalized()
            w = float(np.interp(t, np.linspace(0, 1, len(prof)), prof)) * W / 2
            a = [bm.verts.new(q - r * w), bm.verts.new(q + n * th), bm.verts.new(q + r * w), bm.verts.new(q - n * th * .6)]
            for v, k in zip(a, (0, .5, 1, .5)): uv[v] = (t, k)
            R.append(a)
        for A, B in zip(R, R[1:]):
            for j in range(4): bm.faces.new((A[j], A[(j + 1) % 4], B[(j + 1) % 4], B[j]))
        bm.faces.new(R[0][::-1]); bm.faces.new(R[-1])
        for f in bm.faces:
            for l in f.loops: l[st].uv = uv[l.vert]
        orient(bm)
        L = sum((b - a).length for a, b in zip(P, P[1:]))
        kw.setdefault("edge", 0); kw.setdefault("var", .05); kw.setdefault("flat", False)
        dec = [(motif, lambda p, m, s, k=W * ds: ((s[1] - .5) * W / k + .5, (at - s[0]) * L / k + .5))] if motif else []
        self.put(bm, lambda co, m, s: mix(cb, ca, min(1, .25 + s[0] * 1.1)), dec=dec, **kw)

    def drape(self, prof, a, z0, z1, off=.03, n=5, c=(0, 0)):  # duong + phap tuyen men theo mat tron xoay prof [(r, z) duoi len], goc a
        Z = np.linspace(z0, z1, n); rr = np.interp(Z, [q[1] for q in prof], [q[0] for q in prof]); d = V((math.cos(a), math.sin(a), 0))
        P = [V((c[0], c[1], z)) + d * (r + off) for z, r in zip(Z, rr)]
        N = []
        for i in range(n):
            t = P[min(i + 1, n - 1)] - P[max(i - 1, 0)]; N.append(t.cross(V((-d.y, d.x, 0))).normalized())
            if N[-1].dot(d + V((0, 0, .3))) < 0: N[-1] = -N[-1]
        return P, N

    def gem(self, c, n, s, up=(0, 0, 1), frame=BONE, glow=.5, k=1.0):  # khung xuong thoi + ngoc teal
        n = V(n).normalized(); u = V(up); u = (u - n * u.dot(n)).normalized(); r = u.cross(n); c = V(c)
        def dia(w, h0, h1, ins, col, **kw):
            P = [c + r * x * w + u * y * w * k + n * h0 for x, y in ((0, -1), (1, 0), (0, 1), (-1, 0))] + [c + r * x * w * ins + u * y * w * k * ins + n * h1 for x, y in ((0, -1), (1, 0), (0, 1), (-1, 0))]
            self.put(self.bevel(self.hull(P, 3), kw.pop("bev", s * .05)), col, **kw)
        dia(s, -s * .25, s * .22, .86, frame, edge=.5)
        dia(s * .62, s * .1, s * .46, .45, lambda q, m, t: mix("#1f9d92", "#7ff0e2", min(1, max(0, .5 + .6 * m.z))), glow=glow, edge=.2, bev=0, flat=True)

    def banner(self, c, n, w, h, motif="creamdia", col=TEAL, th=.03, ds=.8, up=(0, 0, 1), notch=.22, yk=.55):  # vai treo, day nhon
        n = V(n).normalized(); u = V(up); u = (u - n * u.dot(n)).normalized(); r = u.cross(n); c = V(c)
        P = [(-w / 2, 0), (w / 2, 0), (w / 2 * .94, -h * (1 - notch)), (0, -h), (-w / 2 * .94, -h * (1 - notch))]
        pts = [c + r * x + u * y + n * z for x, y in P for z in (0, th)]
        self.put(self.hull(pts, 2), lambda q, m, t: mix(TEALD, col, min(1, max(0, 1 + (q - c).dot(u) / h * .5))), edge=0, var=.03,
            dec=[self.dec(motif, c - u * h * yk * .85 + n * th, n, w * ds, up=u, lim=.6)] if motif else ())

    def fang(self, a, b, r, bend=(0, 0, 0), col=BONE, seg=7, n=6, **kw):  # sung / nanh cong nhon
        a, b = V(a), V(b); m = (a + b) / 2 + V(bend)
        kw.setdefault("edge", 0); kw.setdefault("var", .02)
        self.tube([a, m, b], [r, r * .8, r * .06], lambda q, k, t: mix(mix(col, "#a8804e", .45), col, min(1, .25 + t[0] * 1.6)), seg=seg, n=n, **kw)

    def log(self, a, b, r, col=WOOD, seg=8, n=None, r2=None, cut=True, bend=(0, 0, 0), up=(0, 0, 1)):  # khuc go, mat cat sang
        a, b = V(a), V(b); r2 = r2 or r
        if abs((b - a).normalized().dot(V(up))) > .9: up = (0, 1, 0)
        self.tube([a, (a + b) / 2 + V(bend), b], [r, (r + r2) / 2 * .97, r2], lambda q, m, t: mix(WOODD, col, .35 + .65 * abs(m.normalized().z if m.length else 0)) if 0 else srgb(col), seg=seg, n=n, up=up, edge=.4, var=.10, dec=[("wood", lambda p, m, t: (t[0] * 2, t[1] * 2))])
        if cut:
            d = (b - a).normalized()
            for o, k, rr in ((a, -1, r), (b, 1, r2)):
                q = d.to_track_quat("Z", "Y").to_matrix().to_4x4()
                self.lathe([(rr * .82, -.0), (rr * .78, rr * .06), (0, rr * .06)], lambda p, m, t: mix("#d9a566", "#b57d42", .5 + .5 * math.sin(t[1] * 22)), seg=seg, M=V(o).to_4d() and Matrix.Translation(o) @ (q if k > 0 else q @ Matrix.Rotation(pi, 4, "X")), edge=0, var=0)

    def bind(self, c, axis, r, k=3, t=.03, ry=None, seg=6, n=14):  # day quan k vong quanh truc
        d = V(axis).normalized(); q = d.to_track_quat("Z", "Y").to_matrix(); c = V(c); ry = ry or r
        for i in range(k):
            o = c + d * (i - (k - 1) / 2) * t * 1.75
            self.rope([o + q @ V((math.cos(a) * r, math.sin(a) * ry, .012 * math.sin(2 * a + i))) for a in [2 * pi * j / 8 for j in range(8)]], t, closed=True, n=n, seg=seg)

    def stones(self, P, seed=0, col=(ROCK, ROCK2, ROCKL), floor=0, **kw):  # nhieu tang: [(x, y, z, rx, ry, rz)]
        for i, (x, y, z, a, b, c) in enumerate(P):
            self.rock((x, y, z), (a, b, c), col[(i + seed) % len(col)], n=kw.get("n", 20), seed=seed * 13 + i, floor=floor, p=2.9, jit=.08, edge=.85, var=.10)

    def pot(self, c, r, h, col="#b9683a", dec=None, seg=12, lip=.72):
        x, y, z = c
        M = Matrix.Translation((x, y, z))
        self.lathe([(r * .55, 0), (r * .92, h * .22), (r, h * .48), (r * .82, h * .74), (r * lip * .8, h * .84), (r * lip, h * .94), (r * lip, h), (r * lip * .72, h), (r * lip * .6, h * .8), (0, h * .78)], col, seg=seg, M=M, edge=.3, var=.03, dec=dec or ())


class PProp(Kit, Prop):
    def build(self, samples=0):
        import os
        return super().build(samples or int(os.environ.get("MAU", 24)))

    def _cull(self, bm):  # don mat suy bien co the sinh da giac moi
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])
        super()._cull(bm)
