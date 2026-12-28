# 23/12/2026: 5 thu cung V3 ban NET CAO (uu tien giong anh mau, chua toi uu tris).
# Than thit: nan lien khoi bang truong khoang cach (Sdf) roi lay be mat; da / vay: khoi vat canh; toc / long: ong co ranh, la co gan.
# Mieng: dang dung thuong khep (xuong Smile), mieng mo (xuong Mouth) giau trong dau, chi hien trong clip co dong tac.
# Hinh o day, clip (dong tac) o props_pet.py. Truc: +X = ben trai con vat, -Y = mat truoc.
import math, os, random
import numpy as np
import bpy, bmesh
from mathutils import Vector, Matrix, Euler, Quaternion
from mathutils.bvhtree import BVHTree
import props_pet as PP
from prop_lib import MOTIF, REPEAT, KEY, SQ, stroke, rot, mix, srgb, catmull, orient, _xy, _ss, _seg
from props_pet import Pet, sym, eye_motif, eye_shape, Z3, HOOK

pi, sin, cos = math.pi, math.sin, math.cos
V = Vector
TEX = int(os.environ.get("PETTEX", "2048"))
SIDES = ((1, "L"), (-1, "R"))
clamp = lambda x: min(1, max(0, x))
sm = lambda a, b, x: float(_ss(a, b, x))


# ================= nan khoi =================
class Sdf:
    def __init__(s, lo, hi, h=.005):
        s.h = h; s.ax = []
        for a, b in zip(lo, hi):
            n = int(round((b - a) / h)) + 1
            s.ax.append(np.linspace(a, b, n, dtype=np.float32))
        s.D = np.full([len(a) for a in s.ax], 9., np.float32)

    def _do(s, f, a, b, k, sub):
        m = k + 3 * s.h; sl = []
        for i in range(3):
            q = np.searchsorted(s.ax[i], (a[i] - m, b[i] + m))
            if q[1] - q[0] < 1: return s
            sl.append(slice(q[0], q[1]))
        sl = tuple(sl)
        X, Y, Z = s.ax[0][sl[0]][:, None, None], s.ax[1][sl[1]][None, :, None], s.ax[2][sl[2]][None, None, :]
        d = f(X, Y, Z); D = s.D[sl]
        if sub:
            h = np.clip(.5 - .5 * (D + d) / k, 0, 1); s.D[sl] = D * (1 - h) - d * h + k * h * (1 - h)
        else:
            h = np.clip(.5 + .5 * (D - d) / k, 0, 1); s.D[sl] = D * (1 - h) + d * h - k * h * (1 - h)
        return s

    def ell(s, c, r, k=.02, e=(0, 0, 0), sub=False, both=False):
        r = (r,) * 3 if np.isscalar(r) else r
        for q in ((1, -1) if both else (1,)):
            cc = (c[0] * q, c[1], c[2])
            R = np.array(Euler([math.radians(v) for v in (e[0], e[1] * q, e[2] * q)]).to_matrix())
            def f(X, Y, Z, cc=cc, R=R):
                x, y, z = X - cc[0], Y - cc[1], Z - cc[2]
                p = [R[0][i] * x + R[1][i] * y + R[2][i] * z for i in range(3)]
                a = np.sqrt(sum((p[i] / r[i]) ** 2 for i in range(3))); b = np.sqrt(sum((p[i] / r[i] ** 2) ** 2 for i in range(3))) + 1e-6
                return a * (a - 1) / b
            m = max(r); s._do(f, [v - m for v in cc], [v + m for v in cc], k, sub)
        return s

    def tube(s, pts, r, k=.02, sub=False, both=False, n=None):
        P = np.column_stack([np.array(pts, float), [r] * len(pts) if np.isscalar(r) else r])
        P = catmull(P, n or 4 * len(P), False)
        for q in ((1, -1) if both else (1,)):
            A = P * np.array([q, 1, 1, 1])
            def f(X, Y, Z, A=A):
                o = None
                for a, b in zip(A, A[1:]):
                    d = b[:3] - a[:3]; L = d @ d + 1e-12
                    t = np.clip(((X - a[0]) * d[0] + (Y - a[1]) * d[1] + (Z - a[2]) * d[2]) / L, 0, 1)
                    u = np.sqrt((X - a[0] - t * d[0]) ** 2 + (Y - a[1] - t * d[1]) ** 2 + (Z - a[2] - t * d[2]) ** 2) - (a[3] + (b[3] - a[3]) * t)
                    o = u if o is None else np.minimum(o, u)
                return o
            m = A[:, 3].max(); s._do(f, A[:, :3].min(0) - m, A[:, :3].max(0) + m, k, sub)
        return s

    def box(s, c, half, rd, k=.01, e=(0, 0, 0), sub=False, taper=0):
        R = np.array(Euler([math.radians(v) for v in e]).to_matrix())
        def f(X, Y, Z):
            x, y, z = X - c[0], Y - c[1], Z - c[2]
            p = [R[0][i] * x + R[1][i] * y + R[2][i] * z for i in range(3)]
            g = 1 + taper * p[2] / half[2]
            q = [np.abs(p[0]) - half[0] * g + rd, np.abs(p[1]) - half[1] * g + rd, np.abs(p[2]) - half[2] + rd]
            return np.sqrt(sum(np.maximum(v, 0) ** 2 for v in q)) + np.minimum(np.maximum(np.maximum(q[0], q[1]), q[2]), 0) - rd
        m = math.hypot(*half[:2]) * 1.3 + half[2]
        return s._do(f, [v - m for v in c], [v + m for v in c], k, sub)

    def mesh(s):
        D = s.D   # bit kin o bien luoi, khong de khoi bi cat ho
        for q in range(3):
            for e in (0, -1): i = [slice(None)] * 3; i[q] = e; D[tuple(i)] = np.maximum(D[tuple(i)], s.h * .4)
        S = D < 0
        o = [(i, j, k) for i in (0, 1) for j in (0, 1) for k in (0, 1)]
        n = D.shape; g = lambda A, q: A[q[0]:n[0] - 1 + q[0], q[1]:n[1] - 1 + q[1], q[2]:n[2] - 1 + q[2]]
        cnt = sum(g(S, q).astype(np.int8) for q in o)
        act = (cnt > 0) & (cnt < 8); I = np.argwhere(act)
        idx = np.full(act.shape, -1, np.int64); idx[act] = np.arange(len(I))
        pos, num = np.zeros((len(I), 3)), np.zeros(len(I))
        for a in o:
            for ax in range(3):
                if a[ax]: continue
                b = list(a); b[ax] = 1
                da, db = g(D, a)[act], g(D, b)[act]; x = (da < 0) != (db < 0)
                t = np.where(x, da / np.where(x, da - db, 1), 0)
                q = np.array([a] * len(I), float); q[:, ax] = t
                pos += q * x[:, None]; num += x
        P = (I + pos / num[:, None]) * s.h + np.array([a[0] for a in s.ax])
        F = []
        for ax in range(3):
            a, b = [i for i in range(3) if i != ax]
            s0 = [slice(1, -1)] * 3; s0[ax] = slice(0, -1); s1 = list(s0); s1[ax] = slice(1, None)
            u, v = S[tuple(s0)], S[tuple(s1)]
            for fl, M in ((0, u & ~v), (1, ~u & v)):
                E = np.argwhere(M)
                for i in (a, b): E[:, i] += 1
                q = []
                for da, db in ((-1, -1), (0, -1), (0, 0), (-1, 0)):
                    e = E.copy(); e[:, a] += da; e[:, b] += db; q.append(idx[e[:, 0], e[:, 1], e[:, 2]])
                q = np.stack(q, 1)
                F.append(q[:, ::-1] if (fl ^ (ax == 1)) else q)
        return P, np.concatenate(F)


# ================= hoa van them =================
def m_fur(n=512, k=1500, la="#d07a4c", da="#4a1c10", sd=4):
    # net co long ngan, xuoi xuong
    r = np.random.default_rng(sd); x, y = _xy(n); o = np.zeros((n, n, 4))
    for i in range(k):
        cx, cy, a, L = r.integers(n), r.integers(n), r.uniform(1.25, 1.9), r.uniform(.05, .11)
        m = int(L * n) + 3
        jj, ii = np.arange(cy - m, cy + m), np.arange(cx - m, cx + m)
        X, Y = np.meshgrid((ii - cx) / n, (jj - cy) / n)
        t = np.clip((X * cos(a) + Y * sin(a)) / L, 0, 1)
        d = np.hypot(X - t * L * cos(a), Y - t * L * sin(a))
        w = .0042 * np.sin(pi * np.clip(t, .02, .98))
        al = np.clip(1 - d / (w + 1e-5), 0, 1) * .34
        J, I_ = np.meshgrid(jj % n, ii % n, indexing="ij")
        c = srgb(la if i % 2 else da)
        up = al > o[J, I_, 3]
        o[J[up], I_[up], :3] = c; o[J[up], I_[up], 3] = al[up]
    return o


def m_moss(n=256):  # xom min nhu reu
    r = np.random.default_rng(8); x, y = _xy(n); o = np.zeros((n, n, 4))
    P = r.random((150, 2)); D = np.full((n, n), 9.)
    for a, b in P:
        D = np.minimum(D, np.hypot((x - a + .5) % 1 - .5, (y - b + .5) % 1 - .5))
    k = _ss(.012, .05, D)
    o[..., :3] = np.where((k > .5)[..., None], srgb("#5b6a08"), srgb("#e6ea50")); o[..., 3] = abs(k - .5) * .62
    return o


def stroke2(polys, w, col, asp, n=256):  # nhu stroke, khung dai asp : 1
    x, y = _xy(n, n); a = np.min([_seg(x * asp, y, [(p * asp, q) for p, q in P]) for P in polys], 0)
    o = np.zeros((n, n, 4)); o[..., :3] = srgb(col); o[..., 3] = 1 - _ss(w * .85, w * 1.05, a)
    return o


def m_vein(n=512, col="#f3d2ff"):  # van sang trong tinh the
    r = np.random.default_rng(5); x, y = _xy(n); P = r.random((11, 2))
    D = np.sort(np.stack([np.hypot((x - a + .5) % 1 - .5, (y - b + .5) % 1 - .5) for a, b in P]), 0); d = D[1] - D[0]
    o = np.zeros((n, n, 4)); o[..., :3] = srgb(col); o[..., 3] = (1 - _ss(.0, .022, d)) * .24 + (1 - _ss(0, .16, d)) * .12
    return o


def m_rockd(n=512, col="#38293a", lite="#d8bccb"):  # vet nut mo + dom sang tren da
    r = np.random.default_rng(12); x, y = _xy(n); P = r.random((13, 2))
    D = np.sort(np.stack([np.hypot((x - a + .5) % 1 - .5, (y - b + .5) % 1 - .5) for a, b in P]), 0); d = D[1] - D[0]
    a = (1 - _ss(.002, .012, d)) * .30; l = (1 - _ss(.012, .04, d)) * .22
    o = np.zeros((n, n, 4)); o[..., :3] = np.where((a >= l)[..., None], srgb(col), srgb(lite)); o[..., 3] = np.maximum(a, l)
    return o


MOTIF.update({"fur": m_fur, "furg": lambda: m_fur(k=900, la="#ffffff", da="#5a6a5a", sd=9), "moss": m_moss, "vein": m_vein, "rockd": m_rockd, "rockt": lambda: m_rockd(col="#8a5f38", lite="#ffe9c4"),
    "tailk": lambda: stroke2([[(.03, .22), (.10, .80), (.18, .40), (.25, .62), (.90, .62), (.90, .12), (.64, .12)]], .20, "#ecc392", 2.6)})
REPEAT |= {"fur", "furg", "moss", "vein", "rockd", "rockt"}


class HD(Pet):
    def __init__(s, name, **kw):
        super().__init__(name, **kw); s.tex = TEX; s.sunk = []; s.beak = False

    # ---- lay be mat tu truong khoang cach ----
    def body(s, f, col, tris, it=2, dec=(), **kw):
        P, F = f.mesh()
        me = bpy.data.meshes.new("b"); me.from_pydata(P.tolist(), [], F.tolist()); me.update()
        ob = bpy.data.objects.new("b", me); bpy.context.scene.collection.objects.link(ob)
        m = ob.modifiers.new("s", "SMOOTH"); m.factor = .5; m.iterations = it
        def ev():
            e = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()); r = bmesh.new(); r.from_mesh(e.data); bmesh.ops.triangulate(r, faces=r.faces); r.normal_update(); return r
        d = ev(); orient(d); tree = BVHTree.FromBMesh(d); n = len(d.faces); d.free()
        m = ob.modifiers.new("d", "DECIMATE"); m.ratio = min(1, tris / n)
        bpy.context.view_layer.update()
        r = ev(); bpy.data.objects.remove(ob); orient(r)
        for l in list(r.loops.layers.uv): r.loops.layers.uv.remove(l)
        kw.setdefault("var", 0); kw.setdefault("edge", 0)
        s.put(r, col, flat=False, dec=dec, **kw)
        return tree

    # ---- lon toc co ranh ----
    def hair(s, pts, r, ca, cb, up=(0, -1, 0), seg=20, n=18, fk=.6, prof=(.55, 1, .82, .03), ridge=5, dep=.13, rough=0, dec=()):
        P = np.array(pts, float); k = np.interp(np.linspace(0, 1, len(P)), np.linspace(0, 1, len(prof)), prof)
        Q = catmull(np.column_stack([P, k * r]), n, False); Q[:, 3] = np.maximum(Q[:, 3], r * .02)
        T = np.gradient(Q[:, :3], axis=0); bm = bmesh.new(); st = bm.loops.layers.uv.new("st"); R = []; uv = {}
        u0 = V(up)
        for i in range(n):
            t = V(T[i]).normalized(); u = u0 - t * u0.dot(t); u = u.normalized() if u.length > .05 else u0
            u0 = (u * .6 + V(up) * .4) if n else u; w = t.cross(u); row = []
            for j in range(seg):
                a = 2 * pi * j / seg; q = 1 + dep * cos(ridge * a)
                v = bm.verts.new(V(Q[i, :3]) + (w * cos(a) + u * sin(a) * fk) * Q[i, 3] * q); uv[v] = (i / (n - 1), j / seg); row.append(v)
            R.append(row)
        for i, (A, B) in enumerate(zip(R, R[1:])):
            for j in range(seg):
                q = (j + 1) % seg; f = bm.faces.new((A[j], A[q], B[q], B[j]))
                for l, z in zip(f.loops, ((i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j))): l[st].uv = (z[0] / (n - 1), z[1] / seg)
        bm.faces.new(R[0][::-1]); bm.faces.new(R[-1]); orient(bm)
        s.put(bm, lambda c, m, t: mix(cb, ca, clamp(.34 + .30 * t[0] + .20 * m.z + .34 * cos(2 * pi * ridge * t[1]))), edge=0, var=0, flat=False, dec=dec)

    # ---- la / long vu day, co gan giua ----
    LEAF = [(0, .34), (.12, .68), (.28, .94), (.44, 1), (.60, .92), (.74, .72), (.87, .42), (.95, .19), (1, .03)]

    def feather(s, c, d, n, L, W, T, ca, cb, cur=20, fold=.16, prof=None, dec="leaf", twist=0, tipc=None, tip0=.6, side=0, **kw):
        # d: huong moc, n: mat ngoai; cur: do cong xuong mat trong (do); side: cong ngang (do)
        n = V(n).normalized(); d = V(d); d = (d - n * d.dot(n)).normalized(); r = d.cross(n)
        prof = prof or s.LEAF; bm = bmesh.new(); st = bm.loops.layers.uv.new("st"); R = []; uv = {}
        X = (-1, -.62, -.22, 0, .22, .62, 1, .5, -.5); o = V(c); last = 0
        for t, w in prof:
            m = (t + last) / 2; a = math.radians(cur) * m * 1.6; b = math.radians(side) * m
            dd = (d * cos(a) - n * sin(a)); dd = dd * cos(b) + r * sin(b)
            o = o + dd * (t - last) * L; last = t
            a = math.radians(cur) * t * 1.6; b = math.radians(side) * t
            nn = n * cos(a) + d * sin(a); rr = r * cos(b) - d * sin(b); q = math.radians(twist) * t
            rr, nn = rr * cos(q) + nn * sin(q), nn * cos(q) - rr * sin(q); row = []
            for i, x in enumerate(X):
                h = W / 2 * w
                if i < 7: z = -abs(x) ** 1.4 * fold * W * w + T * (.55 if abs(x) < .9 else 0) * min(1, w * 1.4) + (T * .5 * min(1, w * 2) if x == 0 else 0)
                else: z = -T * .5 * min(1, w * 1.4) - .3 * fold * W * w
                v = bm.verts.new(o + rr * x * h + nn * z); uv[v] = (t, x / 2 + .5); row.append(v)
            R.append(row)
        N = len(X)
        for A, B in zip(R, R[1:]):
            for j in range(N): bm.faces.new((A[j], A[(j + 1) % N], B[(j + 1) % N], B[j]))
        bm.faces.new(R[0][::-1]); bm.faces.new(R[-1])
        for f in bm.faces:
            for l in f.loops: l[st].uv = uv[l.vert]
        orient(bm)
        def col(co, m, t):
            k = mix(cb, ca, clamp(t[0] * 1.05 + .10 + .22 * (1 - abs(t[1] - .5) * 2)))
            if tipc: k = mix(k, tipc, sm(tip0 - .10, tip0 + .10, t[0] + .10 * sin(t[1] * 25)))
            return k
        s.put(bm, col, flat=False, edge=0, var=.04, dec=[(dec, lambda q, m, t: t)] if dec else (), **kw)

    def moss2(s, c, nv, r, seed=0, down=(0, 0, -1), w=1.0):
        # tham reu ru: cac la reu nho xep hang, ru xuoi theo mat
        g = random.Random(seed + 77); n = V(nv).normalized(); d = V(down); d = (d - n * d.dot(n)); d = d.normalized() if d.length > .05 else V((0, 1, 0)); q = d.cross(n); c = V(c)
        for row, (y, k, sp) in enumerate(((.42, 6, .85), (.16, 7, 1.0), (-.10, 6, .92), (-.34, 5, .72), (-.56, 4, .46))):
            for i in range(k):
                x = (i - (k - 1) / 2) / max(1, (k - 1) / 2) * sp + g.uniform(-.08, .08)
                a = x * .75 + g.uniform(-.2, .2); y_ = y - .22 * x * x + g.uniform(-.05, .05)
                o = c + q * x * r * w + d * y_ * r + n * (r * .075 * row - r * .16 * x * x)
                s.feather(o, d * cos(a) + q * sin(a) * w, n + q * x * .45, r * g.uniform(.58, .78), r * g.uniform(.44, .56), r * .13, mix("#d2da34", "#b4c222", g.random()), "#879a16", cur=g.uniform(20, 42), fold=.20, prof=[(0, .5), (.25, .95), (.5, 1), (.75, .75), (1, .10)], dec=None)

    # ---- mat: them go mi noi quanh mat ----
    def eyes2(s, tree, x, z, w, h, motif, lid, front=.5, bulge=.012, tilt=0, rho=None, head="Head", k=3.0, rim=.13, low=.0, rimc=None):
        s.eyes(tree, x, z, w, h, motif, lid, front, bulge, tilt, rho, head, k)
        for q in (1, -1):
            hit, nn = tree.ray_cast(V((q * x, -2, z)), V((0, 1, 0)))[:2]
            n = (V((0, -1, 0)) * front + nn * (1 - front)).normalized(); u = V((q * tilt, 0, 1)); u = (u - n * u.dot(n)).normalized(); r = u.cross(n)
            P, R = [], []
            for i in range(28):
                a = 2 * pi * i / 28; g = (rho(a if q > 0 else pi - a) if rho else 1) * 1.03; o = hit + r * (cos(a) * g * w) + u * (sin(a) * g * h)
                t = tree.ray_cast(o + n * .3, -n)[0] or o
                P.append(t + n * .0015); R.append(w * max(.006, low + (rim - low) * sm(-.15, .5, sin(a))))
            s.on(head); s.tube(P, R, rimc or lid, seg=8, closed=True, up=tuple(n), edge=0, var=0)

    # ---- mieng khep (Smile) + mieng mo giau trong dau (Mouth) ----
    def smile(s, tree, z, w, motif, up=.28, top=.05, dep=.9, lip="#a86a3c", line="#4a2016", lr=.0048, head="Head", hide=.035, x0=0, cz=0, cw=.92, dim=True):
        a = len(s.V); s.mouth(tree, z, w, motif, up=up, top=top, dep=dep, lip=lip, lr=lr, nx=20, head=head)
        for i in range(a, len(s.V)): s.V[i] = s.V[i] + V((0, hide, 0))
        s.bones[-1] = ("Mouth", head, s.bones[-1][2] + V((0, hide, 0)), s.bones[-1][3] + V((0, hide, 0)), True)
        s.sunk.append(("Mouth", V((0, -hide - .001, 0))))
        f = lambda x, zz: tree.ray_cast(V((x, -2, zz)), V((0, 1, 0)))[0]
        c = f(0, z + cz); s.bone("Smile", head, c, c + V((0, -.03, 0))); s.on("Smile")
        P = [f(x * w * cw, z + cz + (up * 1.15 * x * x) * w) + V((0, -.0004, 0)) for x in np.linspace(-1, 1, 17)]
        s.tube(P, [lr * (.35 + .75 * (1 - abs(x) ** 3)) for x in np.linspace(-1, 1, 17)], line, seg=6, up=(0, -1, 0), edge=0, var=0)
        if dim:
            for q in (0, -1):
                d = P[q]; sx = -1 if q == 0 else 1
                s.tube([f(d.x - sx * .002, d.z - lr * 2.2), d + V((sx * lr * .9, -.0004, 0)), f(d.x + sx * .001, d.z + lr * 2.4)], [lr * .3, lr * .8, lr * .3], line, seg=6, n=7, up=(0, -1, 0), edge=0, var=0)
        s.on(head)

    def _bake(s, samples):
        g = {s.ob.vertex_groups["Mouth"].index} if s.sunk else set()
        L = [v.index for v in s.me.vertices if v.groups and v.groups[0].group in g]
        for i in L: s.me.vertices[i].co.y -= 2.0
        super()._bake(samples)
        for i in L: s.me.vertices[i].co.y += 2.0

    def clip(s, name, sec, keys, loop=True):
        keys = dict(keys)
        if s.sunk:
            out = s.sunk[0][1]; M, S_ = [], []
            for k in keys.get("Mouth", [(0, Z3), (1, Z3)]):
                o = len(k) > 3 and k[3] >= .35
                M.append((k[0], Z3, tuple(out) if o else Z3, k[3] if o else .3)); S_.append((k[0], Z3, (0, .02, 0) if o else Z3))
            keys["Mouth"], keys["Smile"] = M, S_
        for n in [q for q, _ in s.lids] + (["Mouth"] if s.beak else []):
            keys.setdefault(n, [(0, Z3), (1, Z3)])
        super().clip(name, sec, keys, loop)

    def paw(s, f, c, r, n=4, sp=.032, tr=(.0215, .036, .027), y=.055, k=.006, both=True, turn=0):
        # ban chan + ngon co khe
        f.ell(c, r, .02, both=both)
        for i in range(n):
            t = i - (n - 1) / 2; f.ell((c[0] + t * sp, c[1] - y + abs(t) ** 1.6 * sp * .16, tr[2] * .98), tr, k, both=both, e=(0, 0, -t * 6))
        return f

    def cloth(s, pts, r, ca, cb, closed=True, seg=20, n=44, ridge=4, dep=.10, fk=1.0, up=(0, 0, 1)):
        # khan cuon co nep
        P = np.array(pts, float); Q = catmull(np.column_stack([P, [r] * len(P) if np.isscalar(r) else r]), n, closed)
        T = np.roll(Q[:, :3], -1, 0) - np.roll(Q[:, :3], 1, 0) if closed else np.gradient(Q[:, :3], axis=0)
        bm = bmesh.new(); st = bm.loops.layers.uv.new("st"); R = []
        for i in range(n):
            t = V(T[i]).normalized(); u = V(up); u = (u - t * u.dot(t)).normalized(); w = t.cross(u); ph = .9 * sin(2 * pi * i / n * 2)
            R.append([bm.verts.new(V(Q[i, :3]) + (w * cos(a) + u * sin(a) * fk) * Q[i, 3] * (1 + dep * cos(ridge * a + ph) + .04 * sin(3 * a + 5 * i / n * 2 * pi))) for a in [2 * pi * j / seg for j in range(seg)]])
        for i in range(n if closed else n - 1):
            A, B = R[i], R[(i + 1) % n]; ph = .9 * sin(2 * pi * i / n * 2)
            for j in range(seg):
                f = bm.faces.new((A[j], A[(j + 1) % seg], B[(j + 1) % seg], B[j]))
                for l, z in zip(f.loops, (j, j + 1, j + 1, j)): l[st].uv = (cos(ridge * 2 * pi * z / seg + ph) * .5 + .5, i / n)
        if not closed: bm.faces.new(R[0][::-1]); bm.faces.new(R[-1])
        orient(bm); s.put(bm, lambda c, m, t: mix(cb, ca, clamp(.25 + .35 * t[0] + .30 * m.z)), edge=0, var=0, flat=False)


HDS = {}


def hd(f):
    HDS[f.__name__] = f; return f


# ================= khi =================
@hd
def pet_monkey():
    p = HD("pet_monkey", ao=.10)
    eye_motif("em", iris="#d0691a", dark="#5a220a", gx=-.10, gy=.0, R=.70, lash=.17, pup=.50)
    fur, furd, skin, hand = "#a04e30", "#6e2e1c", "#f0bd88", "#efb083"
    fd = [p.tex3("fur", .22)]
    p.face_c, p.face_s = V((0, -.25, .53)), .58
    p.bone("Root", "", (0, 0, 0), (0, 0, .15), False)
    p.bone("Body", "Root", (0, .16, .25), (0, -.06, .32)); p.bone("Head", "Body", (0, -.12, .40), (0, -.18, .60))
    J = {}
    for s, q in SIDES:
        a, b, c = V((s * .118, -.085, .325)), V((s * .172, -.100, .205)), V((s * .178, -.130, .055))
        p.bone("Arm" + q, "Body", a, b); p.bone("Fore" + q, "Arm" + q, b, c)
        h, k, f = V((s * .085, .170, .235)), V((s * .172, .130, .175)), V((s * .180, .175, .055))
        p.bone("Leg" + q, "Root", h, k); p.bone("Shin" + q, "Leg" + q, k, f); p.bone("Foot" + q, "Shin" + q, f, f + V((0, -.09, -.02)))
    fc = lambda c, n, s: mix(furd, fur, clamp(.45 + n.z * .35 + c.z * .5))
    # than + tay + chan lien khoi; tay khong keo theo giua nguc (giuo tay nguc khong bi lom)
    p.wfix = lambda n, q: sm(.055, .125, abs(q[0])) if n[:3] in ("Arm", "For") else 1
    f = Sdf((-.31, -.30, -.01), (.31, .36, .56), .0055)
    f.ell((0, .165, .245), (.112, .118, .112)).ell((0, .04, .275), (.103, .15, .098), .04).ell((0, -.085, .315), (.122, .108, .118), .04).tube([(0, -.09, .36), (0, -.15, .44)], [.10, .085], .03)
    f.tube([(.095, -.080, .345), (.150, -.092, .270), (.175, -.105, .190), (.177, -.118, .125)], [.066, .064, .060, .054], .03, both=True)
    f.tube([(.080, .175, .235), (.150, .140, .200), (.172, .140, .150), (.176, .165, .085)], [.092, .084, .066, .050], .035, both=True)
    p.on("Body", "ArmL", "ForeL", "ArmR", "ForeR", "LegL", "ShinL", "LegR", "ShinR")
    def bc(c, n, s):
        m = sm(.0, .05, .068 - .35 * max(0, .33 - c.z) - abs(c.x)) * sm(.0, .4, -n.y) * sm(.17, .21, c.z) * (c.y < -.05)
        return mix(fc(c, n, s), "#e5b07c", m)
    p.body(f, bc, 4200, dec=fd)
    # ban tay
    f = Sdf((-.30, -.30, -.01), (.30, .0, .22), .004)
    f.tube([(.177, -.112, .165), (.178, -.128, .055)], [.044, .054], both=True)
    p.paw(f, (.180, -.145, .042), (.064, .060, .044), 4, .0335, (.0225, .037, .029), .056)
    f.ell((.112, -.140, .026), (.021, .036, .024), .006, both=True, e=(0, 0, -20))
    for i in range(4): f.ell((.180 + (i - 1.5) * .0325, -.172, .054), (.017, .024, .018), .010, both=True)
    hc = lambda c, n, s: mix(hand, "#f5d0a4", clamp(c.z * 8 - .25))
    p.on("ForeL", "ForeR"); p.body(f, hc, 3200, it=1)
    # ban chan
    f = Sdf((-.30, .0, -.01), (.30, .32, .16), .004)
    f.tube([(.176, .165, .12), (.180, .175, .05)], [.042, .050], both=True)
    p.paw(f, (.182, .150, .040), (.056, .080, .042), 4, .0300, (.0205, .034, .026), .078)
    f.ell((.182, .215, .030), (.040, .036, .030), both=True)
    p.on("FootL", "FootR"); p.body(f, hc, 2600, it=1)
    # vien long co tay, co chan
    for s, q in SIDES:
        for bone, c, r, L, z0, m in (("Fore" + q, V((s * .177, -.112, .150)), .050, .100, .052, 9), ("Shin" + q, V((s * .175, .158, .110)), .044, .070, .036, 8)):
            p.on(bone)
            for i in range(m):
                a = 2 * pi * (i + .3) / m; d = V((cos(a), sin(a) * 1.0, 0)); o = c + d * r * .80
                g = 1 + .28 * (i % 2)
                p.hair([o + V((0, 0, z0)), o + d * .018 + V((0, 0, z0 * .2)), o + d * .026 + V((0, 0, -L * .32 * g)), o + d * .030 + V((0, 0, -L * .72 * g))], .0275, "#ad5836", furd, up=d, seg=12, n=9, ridge=3, fk=.45, prof=(.8, 1, .75, .03), dec=())
    # duoi cuon
    T = [(0, .22, .26), (-.10, .285, .225), (-.225, .300, .235), (-.330, .285, .300), (-.388, .262, .390), (-.380, .245, .475), (-.315, .235, .528), (-.240, .228, .500), (-.222, .222, .432), (-.262, .218, .400)]
    p.bone("Tail1", "Body", T[0], T[2]); p.bone("Tail2", "Tail1", T[2], T[4]); p.bone("Tail3", "Tail2", T[4], T[6]); p.on("Tail1", "Tail2", "Tail3")
    def tk(c, n, s):
        u = (s[0] - .40) / .50; v = (s[1] - .75) / .40 + .5 if s[1] > .5 else (.25 - s[1]) / .40 + .5
        return (u, v) if -.3 < v < 1.3 and -.1 < u < 1.1 else None
    p.tube(T, [.046, .050, .055, .061, .066, .068, .064, .056, .044, .028], fc, seg=24, n=52, up=(0, 1, 0), edge=0, var=0, dec=fd + [("tailk", tk)])
    p.ball(T[-1], .028, fur, 2)
    # dau: so long + mat da
    p.on("Head")
    f = Sdf((-.24, -.36, .34), (.24, .04, .76), .005)
    f.ell((0, -.165, .560), (.168, .150, .152)).ell((.112, -.190, .480), (.068, .080, .074), both=True).ell((.136, -.240, .462), (.032, .042, .052), .02, both=True)
    p.body(f, fc, 1800, dec=fd)
    p.k = 1.5
    f = Sdf((-.21, -.44, .36), (.21, -.05, .74), .0036)
    f.ell((0, -.235, .590), (.128, .094, .092)).ell((.066, -.238, .592), (.078, .090, .078), .03, both=True).ell((0, -.272, .466), (.118, .108, .066), .035).ell((.086, -.256, .490), (.070, .084, .062), .03, both=True).ell((0, -.285, .432), (.070, .070, .036), .03)
    f.ell((.068, -.350, .580), (.048, .018, .050), .02, sub=True, both=True)   # hoc mat
    f.ell((0, -.362, .532), (.030, .024, .017), .014).ell((.0185, -.366, .528), (.014, .016, .0125), .008, both=True)   # mui
    f.ell((.0145, -.384, .525), (.0048, .009, .0038), .003, sub=True, both=True)
    f.ell((.096, -.322, .504), (.040, .032, .030), .025, both=True)
    def face(c, n, s):
        k = mix(skin, "#e09a62", clamp(.10 - n.z * .45))
        return mix(k, "#ee8f62", .85 * sm(.034, .016, math.hypot(c.x * .8, c.z - .530)) * (c.y < -.352))
    t = p.body(f, face, 4600, it=1, dec=[sym(p.dec("whisk", (.122, -.31, .500), (.62, -.80, .05), .084, lim=.3)), sym(p.dec("blush", (.098, -.33, .490), (.45, -.9, 0), .085, lim=.3))])
    p.k = 1
    p.eyes2(t, .070, .586, .0500, .0550, "em", "#dc9a64", front=.55, bulge=.012, tilt=.06, rim=.12)
    p.smile(t, .480, .082, "mouth_t", up=.34, top=.06, dep=.95, lip="#c97f50", lr=.0052)
    p.brow(t, .074, .652, .050, .0190, .008, "#3a1a12", bend=.24)
    # tai
    for s, q in SIDES:
        c = V((s * .216, -.160, .512)); p.bone("Ear" + q, "Head", c - V((s * .055, 0, 0)), c + V((s * .03, 0, .01))); p.on("Ear" + q)
        f = Sdf([c[i] - .10 for i in range(3)], [c[i] + .10 for i in range(3)], .0036); e = (0, 0, s * 16)
        fr = V((s * sin(math.radians(16)), -cos(math.radians(16)), 0))
        f.ell(c, (.064, .026, .071), .01, e=e).ell(c - V((s * .05, 0, .012)), (.045, .024, .045), .02, e=e)
        o = c + fr * .030 + V((s * .002, 0, .002)); f.ell(o, (.046, .026, .052), .012, e=e, sub=True).ell(c - V((s * .026, 0, .010)) + fr * .010, (.022, .012, .028), .014, e=e)
        p.body(f, lambda c_, n, s_, o=o, s=s: mix("#eca674", "#c86f44", sm(.95, .55, math.hypot((c_.x - o.x) / .046, (c_.z - o.z) / .052)) * sm(-.2, .3, -n.y)), 1100, it=1)
    # toc
    p.on("Head"); H = V((0, -.160, .562)); R = V((.170, .152, .152))
    S = lambda az, el, k=1.0: H + V((cos(math.radians(el)) * cos(math.radians(az)) * R.x, cos(math.radians(el)) * sin(math.radians(az)) * R.y, sin(math.radians(el)) * R.z)) * k
    A, B = "#b4603a", "#6c2c1a"
    F4 = (.50, 1, .98, .70, .03)
    # truoc: 1 ngon lua lon + cac lon xoe, chan toc o vien tran
    p.hair([(0.020, -0.270, 0.728), (-0.050, -0.271, 0.748), (-0.130, -0.250, 0.776), (-0.168, -0.218, 0.834), (-0.140, -0.196, 0.894), (-0.070, -0.191, 0.926)], .082, A, B, up=(0.100, -0.978, 0.284), seg=24, n=30, ridge=6, fk=.66, prof=(.30, .78, 1, .84, .44, .02))
    p.hair([(0.002, -0.264, 0.726), (0.040, -0.258, 0.776), (0.020, -0.220, 0.819), (-0.050, -0.171, 0.837)], .066, A, B, up=(.2, -1, .4), seg=24, n=20, ridge=6, fk=.75, prof=(.28, .95, 1, .4))
    p.hair([(0.034, -0.258, 0.728), (0.078, -0.237, 0.780), (0.094, -0.201, 0.822), (0.066, -0.171, 0.878)], .050, A, B, up=(.4, -1, .3), prof=F4)
    p.hair([(0.066, -0.248, 0.724), (0.126, -0.220, 0.757), (0.172, -0.187, 0.776), (0.166, -0.171, 0.830)], .046, A, B, up=(.6, -1, .3), prof=F4)
    p.hair([(0.104, -0.228, 0.698), (0.162, -0.198, 0.716), (0.208, -0.168, 0.728), (0.214, -0.156, 0.773)], .042, A, B, up=(.8, -1, .2), prof=F4)
    p.hair([(.146, -.225, .640), (.178, -.205, .600), (.176, -.200, .548), (.156, -.215, .500)], .034, A, B, up=(1, -.8, 0), prof=(.6, 1, .8, .05))
    p.hair([(-0.040, -0.264, 0.724), (-0.126, -0.240, 0.726), (-0.215, -0.193, 0.726), (-0.284, -0.162, 0.780)], .056, A, B, up=(-.3, -1, .2), n=22, prof=F4)
    p.hair([(-0.104, -0.233, 0.694), (-.172, -.225, .636), (-.232, -.190, .620), (-.290, -.165, .652)], .050, A, B, up=(-.6, -1, .1), prof=F4)
    p.hair([(-.146, -.225, .640), (-.180, -.205, .596), (-.178, -.200, .545), (-.156, -.215, .500)], .034, A, B, up=(-1, -.8, 0), prof=(.6, 1, .8, .05))
    # dinh dau + gay: lon to toa tu gay len nhu bup sen
    p.hair([S(-72, 58, .98), S(-60, 82, 1.10), S(90, 62, 1.16), S(90, 28, 1.12)], .100, A, B, up=(0, .2, 1), seg=24, ridge=6, fk=.55, prof=(.7, 1, 1, .5))
    nape = S(90, -42, 1.0)
    for (a1, e1, k1), (a2, e2, k2), (a3, e3, k3), r in (
            ((72, 10, 1.08), (52, 45, 1.22), (30, 62, 1.62), .078), ((112, 8, 1.09), (134, 40, 1.22), (158, 48, 1.62), .078),
            ((58, -6, 1.07), (28, 22, 1.20), (8, 34, 1.62), .070), ((122, -8, 1.07), (152, 18, 1.20), (172, 26, 1.62), .070),
            ((60, -26, 1.05), (30, -8, 1.17), (4, 4, 1.52), .058), ((120, -26, 1.05), (150, -8, 1.17), (176, 2, 1.52), .058)):
        P = [nape, S(a1, e1, k1), S(a2, e2, k2), S(a3, e3, k3)]
        p.hair(P, r, A, B, up=(P[1] - H) + (P[2] - H), seg=20, n=22, fk=.55, prof=(.30, .92, 1, .03))
    p.hair([nape - V((0, 0, .01)), S(92, -5, 1.10), S(92, 26, 1.24), S(100, 52, 1.38)], .072, A, B, up=(0, 1, .2), fk=.6, prof=(.25, .9, 1, .04))
    for s in (1, -1): p.hair([S(90 - s * 14, -30, 1.04), S(90 - s * 34, -38, 1.10), S(90 - s * 52, -42, 1.14), S(90 - s * 70, -34, 1.24)], .042, A, B, up=(s * .5, 1, -.3), prof=(.5, 1, .8, .03))
    p.warp(("Head", "Mouth", "Smile", "LidL", "LidR", "EarL", "EarR"), (0, -.14, .42), 1.10); p.sunk = [(a, b * 1.10) for a, b in p.sunk]
    # khan co
    p.bone("Scarf", "Body", (0, -.13, .42), (0, -.24, .36)); p.on("Scarf")
    ca, cb = "#37a288", "#14685a"
    ring = lambda rx, ry, z, dz, yy=0: [(cos(a) * rx, -.135 + yy + sin(a) * ry, z + dz * sin(a)) for a in np.linspace(0, 2 * pi, 16, endpoint=False)]
    p.cloth(ring(.128, .118, .398, .040), .036, ca, cb); p.cloth(ring(.120, .108, .430, .030, .004), .029, ca, cb)
    n = V((.10, -1, .12)).normalized(); c = V((.052, -.262, .385))
    p.feather(c + V((-.01, .0, .030)), (.10, -.10, -1), n, .205, .150, .012, ca, cb, cur=-6, fold=.05, prof=[(0, .62), (.15, .86), (.32, 1), (.55, .84), (.78, .50), (.93, .20), (1, .04)], dec=None)
    s_ = len(p.F); MOTIF["skey"] = lambda: stroke([rot(KEY, 45, .74)], .055, "#c9f2d6")
    P = [c + V((.012, -.0195, -.082)) + V((x, 0, z)) for x, z in ((0, -.052), (.052, 0), (0, .052), (-.052, 0))]
    p.k = 1.8
    bm = bmesh.new(); vs = [bm.verts.new(q + n * .001) for q in P]; bm.faces.new(vs); bm.normal_update()
    if bm.faces[:] and list(bm.faces)[0].normal.y > 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    p.put(bm, "#1d7f6c", edge=0, var=0, flat=False, dec=[p.dec("skey", c + V((.012, -.02, -.082)), n, .098, lim=.2)]); p.k = 1
    k = V((.062, -.002, .425)); p.bone("Knot", "Scarf", k, k + V((.03, .04, -.10)))
    f = Sdf([k[i] - .08 for i in range(3)], [k[i] + .08 for i in range(3)], .004); f.ell(k + V((0, .012, 0)), (.040, .030, .034)).tube([k + V((-.045, .0, .012)), k + V((.0, .036, .004)), k + V((.045, .0, -.012))], .017, .006)
    p.body(f, lambda c_, n_, s: mix(cb, ca, clamp(.5 + n_.z * .5)), 500)
    p.on("Knot")
    for d, L, W in ((V((.75, .35, -.62)), .175, .085), (V((.10, .42, -1)), .185, .090)):
        p.feather(k + V((0, .020, -.012)), d, (.1, 1, .25), L, W, .009, ca, cb, cur=14, fold=.10, prof=[(0, .32), (.2, .70), (.5, 1), (.75, .92), (.92, .45), (1, .06)], dec=None)
    # tui da + day deo
    p.on("Body")
    p.rope([(cos(a) * .142, .060 + .045 * cos(a), .285 + sin(a) * .122) for a in np.linspace(0, 2 * pi, 24, endpoint=False)], .0135, closed=True, seg=8, n=40)
    B_ = V((-.225, .010, .215)); p.bone("Bag", "Body", B_ + V((.03, 0, .09)), B_ - V((0, 0, .08))); p.on("Bag"); e = (0, -7, 6)
    f = Sdf((-.36, -.13, .08), (-.10, .15, .35), .0042); f.box(B_ - V((0, 0, .005)), (.076, .066, .084), .036, e=e, taper=.10).box(B_ + V((0, 0, .068)), (.086, .077, .017), .015, .006, e=e).box(B_ + V((0, 0, .100)), (.062, .052, .035), .02, .006, e=e, sub=True)
    bk = lambda c, n, s: mix("#b57f35", "#e0ac58", clamp(.5 + n.z * .5))
    MOTIF["bagd"] = lambda: stroke([rot(SQ(.30), 45), rot(SQ(.11), 45)], .055, "#8a5a22", "#f3cf8a")
    p.body(f, bk, 1500, it=1, dec=[p.dec("bagd", B_ + V((0, -.066, -.006)), (-.12, -1, 0), .105, lim=.6), ("bagd", p.dec("bagd", B_ + V((-.076, 0, -.006)), (-1, 0, 0), .105, lim=.7)[1]) if False else p.dec("key", B_ + V((0, .066, -.006)), (0, 1, 0), .095, lim=.6), p.tex3("rockt", .22)])
    p.rope([B_ + V((cos(a) * .080, sin(a) * .071, .052 - .010 * cos(a))) for a in np.linspace(0, 2 * pi, 16, endpoint=False)], .0085, closed=True, seg=7, n=32)
    for q in ((.050, -.045), (.050, .045)): p.rope([B_ + V((q[0], q[1], .066)), B_ + V((q[0] + .03, q[1] * .6, .105)), (-.118, .035 + q[1] * .3, .375)], .011, n=9, seg=7)
    for x, y, z, r in ((-.030, -.018, .086, .034), (.026, -.022, .090, .033), (.0, .028, .094, .034)):
        p.ball(B_ + V((x, y, z)), (r, r, r * 1.08), lambda c, n, s: mix("#5b5570", "#a29bb4", clamp(.45 + n.z * .55)), 3, dec=[p.tex3("rockd", .12)])
    return p


# ================= rua =================
@hd
def pet_turtle():
    p = HD("pet_turtle", ao=.12)
    eye_motif("et", iris="#c25a1c", dark="#46160a", gx=-.08, gy=.0, R=.76, lash=.16, pup=.52)
    tan, tan2 = "#e2ae6c", "#c48748"
    p.face_c, p.face_s = V((0, -.4, .36)), .50
    p.bone("Root", "", (0, 0, 0), (0, 0, .15), False); p.bone("Body", "Root", (0, .20, .26), (0, -.10, .26)); p.bone("Head", "Body", (0, -.24, .25), (0, -.42, .33))
    C, E = V((0, .06, .285)), (.378, .352, .360)
    S = lambda az, el, k: C + V((cos(math.radians(el)) * cos(math.radians(az)) * E[0], cos(math.radians(el)) * sin(math.radians(az)) * E[1], sin(math.radians(el)) * E[2])) * k
    sp = dict(ArmL=(.215, -.185), ArmR=(-.215, -.185), LegL=(.215, .265), LegR=(-.215, .265))
    for n, (x, y) in sp.items():
        p.bone(n, "Root", (x * .82, y * .95, .23), (x, y, .07)); p.bone(n + "F", n, (x, y, .07), (x, y - .07, .02))
    # than + 4 chan lien khoi, ngon co khe
    f = Sdf((-.36, -.46, -.01), (.36, .47, .40), .0055)
    f.ell((0, .06, .215), (.290, .285, .115)).tube([(0, -.10, .22), (0, -.28, .25)], [.14, .125], .04)
    for y0, q in ((-.185, 0), (.265, 1)):
        f.tube([(.150, y0 * .92, .250), (.214, y0, .160), (.226, y0 - .004, .060)], [.112, .106, .100], .035, both=True).ell((.227, y0 - .010, .044), (.110, .110, .050), .02, both=True)
        for i in range(4):
            t = i - 1.5; f.ell((.229 + t * .051, y0 - .092 + abs(t) ** 1.8 * .012, .036), (.0300, .035, .038), .005, both=True, e=(0, 0, -t * 12))
    f.tube([(0, .32, .175), (0, .40, .150), (0, .445, .110)], [.055, .040, .012])
    for z in (.145, .190): f.tube([(-.10, -.352, z + .02), (0, -.372, z), (.10, -.352, z + .02)], .004, .008, sub=True)
    bc = lambda c, n, s: mix(tan2, tan, clamp(.25 + c.z * 2.2 + n.z * .25 - n.y * .15))
    p.on("Body", "ArmL", "ArmLF", "ArmR", "ArmRF", "LegL", "LegLF", "LegR", "LegRF")
    MOTIF["paint"] = lambda: stroke([HOOK], .088, "#fbe3bd"); MOTIF["paint2"] = lambda: stroke([rot(KEY, 45, .84)], .075, "#fbe3bd")
    p.body(f, bc, 7500, it=1, dec=[sym(p.dec("paint2", (.262, -.262, .150), (.55, -1, .12), .150, lim=.25)), sym(p.dec("paint2", (.262, .335, .150), (.65, 1, .12), .150, lim=.25)), p.dec("belly", (0, .08, .1), (0, 0, -1), .55, up=(0, 1, 0), lim=.6)])
    # mai: loi + tam da
    p.on("Body")
    p.lathe([(0, C.z - .05)] + [(cos(math.radians(e)) * .955, C.z + sin(math.radians(e)) * E[2] * .955) for e in (-8, 12, 30, 48, 66, 80)] + [(0, C.z + E[2] * .955)], "#2f2a32", seg=28, edge=0, var=0, M=Matrix.Translation((0, C.y, 0)) @ Matrix.Diagonal((E[0], E[1], 1, 1)))
    g = random.Random(3); rd = [p.tex3("rockd", .34)]
    def plate(out, k1=1.075, col="#6b6166", sh=.80, w=.016):
        a, e = np.mean(out, 0)
        P = [S(q[0], q[1], .92) for q in out] + [S(a + (q[0] - a) * .965, e + (q[1] - e) * .965, 1.01) for q in out] + [S(a + (q[0] - a) * sh, e + (q[1] - e) * sh, k1 + g.uniform(-.010, .014)) for q in out]
        p.put(p.bevel(p.hull(P, 10), w, seg=2), mix(col, "#8a7e84", g.random() * .6), edge=.55, var=.05, dec=rd)
    h = 22.5
    for i in range(8):
        a = -90 + 45 * i
        plate([(a - h, 70), (a + h, 70), (a + h, 47), (a, 36), (a - h, 47)])
        b = a + h
        plate([(b, 46), (b + h, 35), (b + h, 1), (b, -7), (b - h, 1), (b - h, 35)])
    plate([(a, 68) for a in range(0, 360, 45)], 1.03)
    # vanh da cat rang cua
    MOTIF["rocks"] = MOTIF["rockt"]; REPEAT.add("rocks"); rs = [p.tex3("rocks", .30)]
    for i in range(12):
        a = -90 + 30 * i + 15; up = i % 2 == 0
        e0, e1 = (-7, 7) if up else (7, -7)
        P = [S(q, e + o, k) for q, e in ((a - 15.3, e0), (a + 15.3, e1)) for o, ks in ((-7.5, (.92, 1.10)), (0, (1.155,)), (7.0, (.96, 1.10))) for k in ks]
        if abs(((a + 90 + 180) % 360) - 180) < 20: continue   # cho dau
        p.put(p.bevel(p.hull(P, 7), .010, seg=2), mix("sand", "cream", .12), edge=.55, var=.04, dec=rs)
    # vom mai che dau
    A = [(-.272, -.215, .270), (-.268, -.285, .392), (-.172, -.350, .505), (-.055, -.385, .556), (.055, -.385, .556), (.172, -.350, .505), (.268, -.285, .392), (.272, -.215, .270)]
    for i in range(7):
        a, b = V(A[i]), V(A[i + 1]); P = []
        for q in (a + (a - b) * .02, b + (b - a) * .02):
            o = V((q.x * 1.0, 0, q.z - .20)).normalized()
            P += [q - o * .006, q + V((0, -.040, 0)) - o * .004, q + o * .034 + V((0, -.034, 0)), q + o * .058 + V((0, .030, 0)), q + o * .050 + V((0, .16, 0)), q + V((0, .13, 0))]
        p.put(p.bevel(p.hull(P, 6), .012, seg=2), mix("#8a7e84", "sand", .22), edge=.55, var=.05, dec=rd)
    # bua hinh thoi tren dinh
    p.bone("Amulet", "Body", (0, .0, .62), (0, -.02, .74)); p.on("Amulet")
    n = V((0, -.42, 1)).normalized(); c = S(-90, 74, 1.045); u = V((0, 1, 0)); u = (u - n * u.dot(n)).normalized(); r = u.cross(n) * -1
    Q4 = [(0, -.150), (.045, -.142), (.150, -.030), (.150, .030), (.040, .142), (-.040, .142), (-.150, .030), (-.150, -.030), (-.045, -.142)]
    Q4 = [(.0, -.190), (.190, 0), (0, .190), (-.190, 0)]
    for i in range(4):
        a, b = np.array(Q4[i]), np.array(Q4[(i + 1) % 4]); a_, b_ = a * .86 + b * .14, b * .86 + a * .14
        if i == 0: a_ = a * .70 + b * .30
        pts = [(a_, 1.0), (b_, 1.0), (a if i else a_, .60), (b, .60)]
        P = [c + r * float(q[0] * k) + u * float(q[1] * k) + n * z for q, k in pts for z in (-.07, .022)] + [c + r * float(q[0] * k) + u * float(q[1] * k) + n * .040 for q, k in ((a_, .90), (b_, .90), (a if i else a_, .70), (b, .70))]
        p.put(p.bevel(p.hull(P, 4), .010, seg=2), mix("sand", "cream", .12), edge=.6, var=.05, dec=rs)
    a = np.array(Q4[0]); b = np.array(Q4[1]); q = a * .86 + b * .14   # manh vo o goc truoc
    P = [c + r * float(x) + u * float(y) + n * z for x, y in ((0, -.180), (.048, -.135), (.014, -.096), (-.024, -.120), (-.022, -.168)) for z in (-.05, .012)]
    p.put(p.bevel(p.hull(P, 4), .008, seg=2), "sand", edge=.6, var=.05, dec=rs)
    p.k = 1.6
    MOTIF["teal_glow"] = lambda: stroke([rot(KEY, 0, .86)], .082, "#46f0dc")
    p.put(p.hull([c + r * x * .66 + u * y * .66 + n * z for x, y in Q4 for z in (-.03, .012)], 2), "#0c665f", edge=0, var=0, glow=.10, dec=[("teal_glow", p.dec("teal_glow", c, n, .178, up=u + r, lim=.7)[1])]); p.k = 1
    # reu ru
    p.on("Body")
    for az, el, rr, s, w in ((-150, 40, .098, 1, 1.0), (-166, 12, .082, 2, .9), (-30, 44, .092, 4, 1.0), (-10, 16, .080, 5, .9), (42, 40, .096, 6, 1.1), (74, 20, .070, 7, .9), (120, 46, .092, 8, 1.0), (152, 20, .080, 9, .9), (90, 66, .066, 10, 1.1)):
        q = S(az, el, 1.080); m = V(((q - C).x / E[0] ** 2, (q - C).y / E[1] ** 2, (q - C).z / E[2] ** 2)); p.moss2(q, m, rr, s, w=w)
    p.moss2((0, -.418, .572), (0, -.80, .60), .078, 11, w=1.7)
    # dau tron, ma phinh
    p.on("Head"); p.k = 1.5
    H = V((0, -.395, .345)); K_ = 1.16
    f = Sdf((-.23, -.62, .14), (.23, -.12, .52), .0042)
    f.ell(H + V((0, .02, .035)), (.150, .140, .110)).ell(H + V((.068, -.020, -.040)), (.112, .125, .088), .05, both=True).ell(H + V((0, -.060, -.050)), (.120, .110, .072), .04).tube([(0, -.20, .25), (0, -.33, .28)], [.115, .12], .04)
    f.ell(H + V((0, -.128, .002)), (.052, .034, .030), .035).ell(H + V((.105, -.085, .040)), (.046, .026, .046), .025, sub=True, both=True)
    f.ell(H + V((.019, -.166, .022)), (.0048, .010, .0036), .003, sub=True, both=True, e=(0, 25, 0))
    cf = lambda c, n, s: mix(mix(tan, "#cf9450", clamp(-n.z * .8)), "#f2cf9a", .55 * sm(.31, .26, c.z) * clamp(-n.y))
    t = p.body(f, cf, 4600, it=2, dec=[sym(p.dec("paint", H + V((.142, -.075, -.040)), (.78, -.70, 0), .094, lim=.35)), sym(p.dec("blush", H + V((.10, -.13, -.035)), (.5, -.8, 0), .085, lim=.3))])
    p.k = 1
    p.eyes2(t, .090, .378, .047, .054, "et", "#d9a05e", front=.42, bulge=.021, rim=.12)
    p.smile(t, .300, .066, "mouth_w", up=.32, top=.06, dep=.85, lip="#b97c40", line="#6b3a1c")
    p.warp(("Head", "Mouth", "Smile", "LidL", "LidR"), (0, -.24, .28), 1.16)
    p.sunk = [(a, b * 1.16) for a, b in p.sunk]
    return p


from pet_hd2 import *  # noqa: than lan, chim, mam
