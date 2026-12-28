# Bo dung vat the V3 (da, cay, dao cu) bang Blender: khoi vat canh + mau dinh, roi nuong 1 anh mau (vien sang, bong khe, hoa van).
# Truc: X = phai anh FRONT, -Y = mat truoc, Z = len -> GLB mat truoc +Z, goc toa do o day giua. Don vi met, hero chuan cao 1.8 m.
# Danh sach vat: tools/v3/props_dot*.py. Chay: tools/v3/prop_build.py
import bpy, bmesh, math, os, sys, random
import numpy as np
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
C = dict(rock="#57525a", rock2="#6d676c", basalt="#454148", sand="#dda76c", sand2="#bd8149", groove="#7c5733", teal="#13c4b8", teal2="#5ff5e6", cloth="#1f8f83",
    leafa="#c0da2c", leafb="#79b020", leafc="#3f9a34", leafd="#1f6e3c", moss="#8f9e1c", mossd="#6b7d17", wood="#8a5530", woodd="#5c3720", rope="#d49c4b", amber="#ffae1c",
    brown="#8f4c1e", leather="#ad5f2b", red="#c4452e", cream="#f0dfba", grass="#86ad22", grassd="#5a8c1c", coco="#b0702f", flame="#ffd23c")


def srgb(h):
    if not isinstance(h, str):
        return np.array(h, float)
    h = C.get(h, h).lstrip("#")
    return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])


def lin(h):
    c = srgb(h)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def mix(a, b, t):
    return srgb(a) * (1 - t) + srgb(b) * t


# ---- hoa van: ve bang khoang cach toi net, tra anh RGBA (hang 0 = duoi, dung kieu Blender) ----
def _xy(n, m=None):
    m = m or n
    return np.meshgrid((np.arange(n) + .5) / n, (np.arange(m) + .5) / m)


def _seg(x, y, pts):
    d = np.full(x.shape, 9.0)
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        vx, vy = bx - ax, by - ay
        t = np.clip(((x - ax) * vx + (y - ay) * vy) / (vx * vx + vy * vy + 1e-12), 0, 1)
        d = np.minimum(d, np.maximum(abs(x - ax - t * vx), abs(y - ay - t * vy)) if 0 else np.hypot(x - ax - t * vx, y - ay - t * vy))
    return d


def _ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def stroke(polys, w, col, lite=None, n=256):
    # ranh khac: net dam + vien sang lech xuong duoi phai
    x, y = _xy(n)
    f = lambda dx, dy: np.min([_seg(x + dx, y + dy, p) for p in polys], 0)
    a = 1 - _ss(w * .75, w * 1.1, f(0, 0))
    o = np.zeros((n, n, 4))
    o[..., :3], o[..., 3] = srgb(col), a
    if lite is not None:
        b = (1 - _ss(w * .8, w * 1.2, f(-w * .55, w * .75))) * (1 - a) * .7
        o[..., :3] = np.where((b > a)[..., None], srgb(lite), o[..., :3])
        o[..., 3] = np.maximum(a, b)
    return o


def rot(pts, deg, k=1.0):
    c, s = math.cos(math.radians(deg)) * k, math.sin(math.radians(deg)) * k
    return [(.5 + (x - .5) * c - (y - .5) * s, .5 + (x - .5) * s + (y - .5) * c) for x, y in pts]


KEY = [(.14, .3), (.14, .86), (.86, .86), (.86, .14), (.38, .14), (.38, .6), (.62, .6), (.62, .4)]
SQ = lambda r: [(.5 - r, .5 - r), (.5 + r, .5 - r), (.5 + r, .5 + r), (.5 - r, .5 + r), (.5 - r, .5 - r)]


def m_leaf(n=128):  # u doc la, v ngang 0..1: gan giua sang, gan xien
    u, v = _xy(n)
    q = abs(v - .5) * 2
    o = np.zeros((n, n, 4))
    ph = ((u * 6 - q * 1.6) % 1)
    vein = _ss(.80, .93, ph) * (1 - _ss(.93, 1.0, ph)) * .20 * (1 - _ss(.7, 1, q))
    rib = (1 - _ss(.05, .11, q)) * .42
    dark = _ss(.1, .16, q) * (1 - _ss(.16, .5, q)) * .16
    a = np.maximum(rib, vein)
    o[..., :3] = np.where((a >= dark)[..., None], srgb("#e6f58c"), srgb("#0d3d1c"))
    o[..., 3] = np.maximum(a, dark)
    return o


def m_rope(n=128):
    u, v = _xy(n)
    p = (u + v) % 1
    d = np.minimum(p, 1 - p)
    o = np.zeros((n, n, 4))
    k = 1 - _ss(.05, .2, d)
    l = _ss(.3, .5, d) * .45
    o[..., :3] = np.where((k > l)[..., None], srgb("#6e4016"), srgb("#ffdf9a"))
    o[..., 3] = np.maximum(k * .55, l)
    return o


def m_lattice(n=512):  # luoi nan nau tren qua hat, o ho phach sang giua
    u, v = _xy(n, n // 2)
    a, b = (u * 5 + v * 2.1) % 1, (u * 5 - v * 2.1) % 1
    d = np.minimum(np.minimum(a, 1 - a), np.minimum(b, 1 - b))
    o = np.ones((n // 2, n, 4))
    t = _ss(.12, .5, d)[..., None]
    o[..., :3] = srgb("#f08a0c") * (1 - t) + srgb("#ffd038") * t
    k = 1 - _ss(.10, .135, d)
    r = 1 - _ss(.0, .11, d)
    br = srgb("#8a4a1b") * (1 - r[..., None]) + srgb("#b9702c") * r[..., None]
    o[..., :3] = o[..., :3] * (1 - k[..., None]) + br * k[..., None]
    o[..., :3] *= (1 - .35 * (_ss(.10, .135, d) - _ss(.135, .19, d)))[..., None]
    return o


def m_lattice_glow(n=512):
    o = m_lattice(n)
    o[..., 3] = (o[..., 0] > .85) & (o[..., 1] > .5)
    return o


def m_zigzag(k=5, y0=.44, amp=.11, w=.035, col="#f0b45a", lite="#8a4310", n=512):
    x, y = _xy(n, n // 2)
    z = y0 + amp * (abs((x * k % 1) - .5) * 4 - 1)
    d = abs(y - z)
    o = np.zeros((n // 2, n, 4))
    a = 1 - _ss(w * .85, w, d)
    e = (1 - _ss(w, w * 1.5, d)) * .55
    o[..., :3] = np.where((a >= e)[..., None], srgb(col), srgb(lite))
    o[..., 3] = np.maximum(a, e)
    return o


CRK = [(.5, 1.02), (.38, .8), (.62, .62), (.42, .42), (.58, .24), (.5, -.02)]


def m_crackle(seed=3, n=256, col="#3b2c22", k=9):  # vet nut manh kieu mang o
    r = np.random.default_rng(seed)
    P = r.random((k, 2))
    x, y = _xy(n)
    D = np.sort(np.stack([np.hypot(x - a, y - b) for a, b in P]), 0)
    d = D[1] - D[0]
    o = np.zeros((n, n, 4))
    a = (1 - _ss(.004, .016, d)) * .42
    l = (1 - _ss(.016, .035, d)) * .16
    o[..., :3] = np.where((a >= l)[..., None], srgb(col), srgb("#ffe6b8"))
    o[..., 3] = np.maximum(a, l)
    return o


def m_wood(n=256):
    u, v = _xy(n)
    g = np.zeros((n, n))
    for i, (f, p) in enumerate(((5, .3), (9, 1.7), (15, .9))):
        g += np.sin(2 * math.pi * (v * f + .12 * np.sin(2 * math.pi * u * (1 + i) + p) + p)) / 3
    o = np.zeros((n, n, 4))
    o[..., :3] = np.where((g > 0)[..., None], srgb("#e0a566"), srgb("#3a2011"))
    o[..., 3] = _ss(.15, .8, abs(g)) * .4
    return o


def m_grass(n=256, k=420):
    r = np.random.default_rng(2)
    x, y = _xy(n)
    o = np.zeros((n, n, 4))
    for i in range(k):
        cx, cy, a, L = r.random(), r.random(), r.uniform(1.1, 2.0), r.uniform(.03, .06)
        dx, dy = (x - cx + .5) % 1 - .5, (y - cy + .5) % 1 - .5
        t = np.clip((dx * math.cos(a) + dy * math.sin(a)) / L, 0, 1)
        d = np.hypot(dx - t * L * math.cos(a), dy - t * L * math.sin(a))
        m = (d < .007 * (1 - t * .8)) * .42
        w = m > 0
        o[w, :3] = srgb("#c8e04a") if i % 2 else srgb("#3f6a12")
        o[w, 3] = m[w]
    return o


MOTIF = {
    "grass": m_grass,
    "key": lambda: stroke([KEY], .055, "groove", "#f6dca6"),
    "keyd": lambda: stroke([rot(KEY, 45, .72)], .042, "groove", "#f6dca6"),
    "key_dark": lambda: stroke([KEY], .05, "#2b272d", "#8f8890"),
    "key_cream": lambda: stroke([rot(KEY, 45, .72)], .05, "#eadfb4", "#0f5b53"),
    "key_amber": lambda: stroke([rot(KEY, 45, .8)], .062, "#ffc56a", "#8a4310"),
    "dia": lambda: stroke([rot(SQ(.27), 45), rot(SQ(.1), 45)], .042, "groove", "#f6dca6"),
    "sq": lambda: stroke([SQ(.33), SQ(.12)], .055, "groove", "#f6dca6"),
    "dia_glow": lambda: stroke([rot(SQ(.3), 45), rot(SQ(.08), 45)], .062, "teal2"),
    "crack_glow": lambda: stroke([CRK, [(.62, .62), (.85, .74)], [(.42, .42), (.2, .34)]], .05, "teal2"),
    "leaf": m_leaf, "rope": m_rope, "lattice": m_lattice, "lattice_glow": m_lattice_glow, "zigzag": lambda: m_zigzag(w=.055), "wood": m_wood,
    "crackle": m_crackle, "crackle2": lambda: m_crackle(11, k=14), "crackle_dark": lambda: m_crackle(5, col="#1d1a20", k=6),
    "chev": lambda: m_zigzag(6, .46, .13, .035, "#cf8344", "#6b3413"),
}
REPEAT = {"grass", "rope", "lattice", "lattice_glow", "zigzag", "wood", "crackle", "crackle2", "crackle_dark", "chev"}


class Prop:
    def __init__(self, name, tex=512, seed=1, bevel=.02, ao=.35, edge=.03, down=.3):
        self.name, self.tex, self.bev, self.ao, self.edge_w, self.down = name, tex, bevel, ao, edge, down
        self.rng = random.Random(seed)
        self.V, self.F, self.col, self.edge, self.glow, self.nodes, self.lay = [], [], [], [], [], [], {}
        self.flat = []
        self.node = "main"

    # moi khoi: bmesh -> mau tung goc; dec = [(hoa van, ham(diem, phap tuyen, st) -> uv | None)]
    def put(self, bm, col, edge=.6, var=.07, glow=0.0, dec=(), flat=None, M=None):
        if flat is None:  # khoi deo (khong co toa do doc than) thi de mat phang
            flat = not bm.loops.layers.uv.get("st")
        if M is not None:
            bm.transform(M)
            if M.determinant() < 0:
                bmesh.ops.reverse_faces(bm, faces=bm.faces)
        bm.normal_update()
        st = bm.loops.layers.uv.get("st")
        bv = bm.faces.layers.int.get("bv")
        b = len(self.V)
        bm.verts.index_update()
        self.V += [v.co.copy() for v in bm.verts]
        for f in bm.faces:
            vat = edge if bv and f[bv] else 0  # mat vat canh = net vien sang
            q = 1 if vat else 1 + self.rng.uniform(-var, var)
            self.F.append(tuple(b + v.index for v in f.verts))
            s = [tuple(l[st].uv) if st else (0, 0) for l in f.loops]
            c = [(lin(col(v.co, f.normal, t)) if callable(col) else lin(col)) * q for v, t in zip(f.verts, s)]
            self.col.append(c)
            self.edge.append(vat); self.glow.append(glow); self.nodes.append(self.node); self.flat.append(flat)
            fi = len(self.F) - 1
            for m, fn in dec:
                uv = [fn(v.co, f.normal, t) for v, t in zip(f.verts, s)]
                if all(u is not None for u in uv):
                    self.lay.setdefault(m, {})[fi] = uv
        bm.free()

    # ---- khoi co ban ----
    def bevel(self, bm, w=None, seg=1, ang=25):
        w = self.bev if w is None else w
        if w <= 0:
            return bm
        bm.normal_update()
        e = [k for k in bm.edges if len(k.link_faces) == 2 and k.calc_face_angle(0) > math.radians(ang)]
        bv = bm.faces.layers.int.get("bv") or bm.faces.layers.int.new("bv")
        e = [k for k in bm.edges if len(k.link_faces) == 2 and k.calc_face_angle(0) > math.radians(ang)]
        R = bmesh.ops.bevel(bm, geom=e, offset=w, segments=seg, profile=.6, affect="EDGES", clamp_overlap=True, loop_slide=True)
        for f in R["faces"]:
            f[bv] = 1
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=w * .15)
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=w * .05)
        return bm

    def hull(self, pts, flat=12):
        bm = bmesh.new()
        for p in pts:
            bm.verts.new(p)
        r = bmesh.ops.convex_hull(bm, input=bm.verts)
        bmesh.ops.delete(bm, geom=list({g for g in r["geom_interior"] + r["geom_unused"] if isinstance(g, bmesh.types.BMVert)}), context="VERTS")
        bmesh.ops.dissolve_limit(bm, angle_limit=math.radians(flat), verts=bm.verts, edges=bm.edges)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        return bm

    def rock_bm(self, c, r, n=26, seed=0, p=2.6, floor=None, jit=.12, flat=14, tilt=0):
        # da deo: diem rai deu tren khoi tron vuong, lam phang mat gan nhau. floor: cat phang day o cao do nay
        g = random.Random(seed * 77 + 5)
        P = []
        ph = g.random() * 6.28
        for i in range(n):
            z = 1 - (i + .5) / n * 2
            a = ph + i * 2.39996 + g.uniform(-.25, .25)
            q = math.sqrt(1 - z * z)
            d = np.array([q * math.cos(a), q * math.sin(a), z])
            d = d / (np.sum(abs(d) ** p) ** (1 / p)) * (1 - g.uniform(0, jit * 2))
            v = Matrix.Rotation(tilt, 3, "Y") @ Vector(d * np.array(r))
            v += Vector(c)
            if floor is not None:
                v.z = max(v.z, floor)
            P.append(v)
        return self.hull(P, flat)

    def rock(self, c, r, col="rock", n=26, seed=0, bev=None, **kw):
        k = {a: kw.pop(a) for a in ("p", "floor", "jit", "flat", "tilt") if a in kw}
        kw.setdefault("edge", .75); kw.setdefault("var", .30)
        if kw.pop("smooth", False): kw["flat"], kw["var"] = False, .04
        bev = min(self.bev, min(r) * .05) if bev is None else bev
        self.put(self.bevel(self.rock_bm(c, r, n, seed, **k), bev), col, **kw)

    def block(self, bot, top, z0, z1, col="sand", bev=None, M=None, **kw):
        # khoi tu 2 da giac (x, y); top / z1 co the la ham nghieng
        zt = z1 if callable(z1) else lambda x, y: z1
        P = [(x, y, z0) for x, y in bot] + [(x, y, zt(x, y)) for x, y in top]
        self.put(self.bevel(self.hull(P, 3), bev), col, M=M, **kw)

    def box(self, c, s, col="sand", R=None, bev=None, taper=0, **kw):
        h = [k / 2 for k in s]
        P = [(x * h[0] * (1 - taper * (z > 0)), y * h[1] * (1 - taper * (z > 0)), z * h[2]) for x in (-1, 1) for y in (-1, 1) for z in (-1, 1)]
        M = Matrix.Translation(c) @ (R.to_4x4() if R else Matrix())
        self.put(self.bevel(self.hull(P, 1), bev), col, M=M, **kw)

    def lathe(self, prof, col, seg=16, c=(0, 0), bump=None, M=None, closed=False, bev=0, **kw):
        # tron xoay quanh Z: prof = (ban kinh, z) tu duoi len
        bm = bmesh.new()
        st = bm.loops.layers.uv.new("st")
        R = []
        for i, (r, z) in enumerate(prof):
            if r < 1e-5:
                R.append([bm.verts.new((c[0], c[1], z))])
            else:
                R.append([bm.verts.new((c[0] + math.cos(a) * r * k, c[1] + math.sin(a) * r * k, z + dz)) for j in range(seg) for a in [2 * math.pi * j / seg - math.pi / 2] for k, dz in [bump(i, a) if bump else (1, 0)]])
        N = len(prof)
        L = [0]
        for a, b in zip(prof, prof[1:]):
            L.append(L[-1] + math.hypot(b[0] - a[0], b[1] - a[1]))
        for i in range(N if closed else N - 1):
            A, B = R[i], R[(i + 1) % N]
            v0, v1 = L[i] / L[-1], (L[i + 1] / L[-1] if i + 1 < N else 1.0)
            for j in range(seg):
                q = (j + 1) % seg
                if len(A) == 1 and len(B) == 1:
                    continue
                vs, uv = ([A[0], B[q], B[j]], [(j + .5, v0), (j + 1, v1), (j, v1)]) if len(A) == 1 else ([A[j], A[q], B[0]], [(j, v0), (j + 1, v0), (j + .5, v1)]) if len(B) == 1 else ([A[j], A[q], B[q], B[j]], [(j, v0), (j + 1, v0), (j + 1, v1), (j, v1)])
                f = bm.faces.new(vs)
                for l, (u, v) in zip(f.loops, uv):
                    l[st].uv = (u / seg, v)
        if not closed:
            for r, rev in ((R[0], True), (R[-1], False)):
                if len(r) > 1:
                    bm.faces.new(r[::-1] if rev else r)
        orient(bm)
        if bev:
            self.bevel(bm, bev)
        self.put(bm, col, M=M, **kw)

    def tube(self, pts, r, col, seg=7, n=None, closed=False, twist=0, up=(0, 0, 1), caps=True, flatk=1.0, **kw):
        # ong theo day diem; twist > 0: van day thung (so vong / met)
        P = np.array(pts, float)
        rr = np.array([r] * len(P) if np.isscalar(r) else r, float)
        if n:
            Q = catmull(np.column_stack([P, rr]), n, closed)
            P, rr = Q[:, :3], Q[:, 3]
        m = len(P)
        T = np.roll(P, -1, 0) - np.roll(P, 1, 0) if closed else np.gradient(P, axis=0)
        bm = bmesh.new()
        st = bm.loops.layers.uv.new("st")
        R = []
        L = [0]
        for i in range(m):
            t = T[i] / (np.linalg.norm(T[i]) + 1e-9)
            u = np.array(up, float) - t * np.dot(up, t)
            u /= np.linalg.norm(u) + 1e-9
            w = np.cross(t, u)
            R.append([bm.verts.new(P[i] + (w * math.cos(a) + u * math.sin(a) * flatk) * rr[i]) for a in [2 * math.pi * k / seg for k in range(seg)]])
            L.append(L[-1] + np.linalg.norm(P[(i + 1) % m] - P[i]))
        k = max(1, round(L[-1] * twist)) / L[-1] if twist else 1 / L[-2 if not closed else -1]
        for i in range(m if closed else m - 1):
            A, B = R[i], R[(i + 1) % m]
            for j in range(seg):
                q = (j + 1) % seg
                f = bm.faces.new([A[j], A[q], B[q], B[j]])
                for l, uv in zip(f.loops, ((L[i] * k, j / seg), (L[i] * k, (j + 1) / seg), (L[i + 1] * k, (j + 1) / seg), (L[i + 1] * k, j / seg))):
                    l[st].uv = uv
        if caps and not closed:
            bm.faces.new(R[0][::-1]); bm.faces.new(R[-1])
        orient(bm)
        self.put(bm, col, **kw)

    def rope(self, pts, r=.03, closed=False, n=None, seg=6, **kw):
        self.tube(pts, r, "rope", seg=seg, n=n, closed=closed, twist=.32 / r, edge=0, var=0, dec=[("rope", lambda p, m, s: s)], **kw)

    def leaf(self, p, yaw, L, W, e0=60, e1=-30, ca="leafa", cb="leafb", n=5, fold=.22, prof=None, roll=0, th=.05, cup=1.0, veins=True, jag=0, cut=.86, bend=1.15, fine=False):
        # la cong: goc nang e0 -> e1 (do), hai mat khep mep. jag: mep rang cua (la co)
        base = [(0, .28), (.22, .82), (.45, 1), (.72, .74), (1, .02)]
        if fine:
            base = [(0, .26), (.14, .68), (.32, .97), (.5, 1), (.68, .82), (.85, .48), (.95, .2), (1, .02)]
        prof = prof or base
        if jag:  # moi thuy la: loe ra roi that lai
            f = lambda t: float(np.interp(t, [a for a, _ in base], [b for _, b in base]))
            prof = [(0, .2)]
            for i in range(jag):
                a, b = .1 + .8 * i / jag, .1 + .8 * (i + 1) / jag
                prof += [(a + (b - a) * .72, f(b) * 1.05 + .03), (b, f(b) * cut)]
            prof += [(1, .02)]
        rows, pos, last = [], np.zeros(2), 0
        cy, sy = math.cos(yaw), math.sin(yaw)
        for t, w in prof:
            k = 6
            for j in range(k):
                q = last + (t - last) * (j + .5) / k
                e = math.radians(e0 + (e1 - e0) * q ** bend)
                pos = pos + np.array([math.cos(e), math.sin(e)]) * (t - last) * L / k
            last = t
            e = math.radians(e0 + (e1 - e0) * t ** bend)
            c = np.array([cy * pos[0], sy * pos[0], pos[1]]) + np.array(p, float)
            sd = np.array([-sy, cy, 0])
            nv = np.array([-cy * math.sin(e), -sy * math.sin(e), math.cos(e)])
            if roll:
                a = math.radians(roll)
                sd, nv = sd * math.cos(a) + nv * math.sin(a), nv * math.cos(a) - sd * math.sin(a)
            h = W * w / 2
            rows.append((t, w, c, sd * h, nv * W * fold * w))
        bm = bmesh.new()
        st = bm.loops.layers.uv.new("st")
        A = []
        for t, w, c, s, q in rows:
            A.append([bm.verts.new(c - s - q * .5 * cup), bm.verts.new(c + q * .5), bm.verts.new(c + s - q * .5 * cup), bm.verts.new(c + q * .5 - q / (np.linalg.norm(q) + 1e-9) * max(W * th, .004) - q * .35)])
        for (a, ra), (b, rb) in zip(zip(A, rows), zip(A[1:], rows[1:])):
            for i, j, va, vb in ((0, 1, 0, .5), (1, 2, .5, 1), (2, 3, 1, .8), (3, 0, .2, 0)):
                f = bm.faces.new([a[i], b[i], b[j], a[j]][::-1])
                wa, wb = .5 + (va - .5), .5 + (vb - .5)
                for l, uv in zip(f.loops, ((ra[0], wa), (rb[0], wa), (rb[0], wb), (ra[0], wb))[::-1]):
                    l[st].uv = uv
        bmesh.ops.contextual_create(bm, geom=A[0])
        bmesh.ops.remove_doubles(bm, verts=A[-1], dist=W * .05)
        orient(bm)
        def col(co, m, s):
            k = mix(cb, ca, min(1, max(0, s[0] * 1.15 - .05)))
            return k * (1 if m.z > -.2 else .78)
        self.put(bm, col, edge=0, var=.05, dec=[("leaf", lambda q, m, s: s)] if veins else ())

    def tuft(self, c, r, k=6, ca="leafa", cb="leafb", e0=55, e1=-10, w=.42, seed=0, **kw):
        g = random.Random(seed + 3)
        a0 = g.random() * 6.28
        for i in range(k):
            a = a0 + 2 * math.pi * i / k + g.uniform(-.2, .2)
            L = r * g.uniform(.85, 1.1)
            self.leaf((c[0] + math.cos(a) * r * .06, c[1] + math.sin(a) * r * .06, c[2]), a, L, L * w, e0 + g.uniform(-10, 10), e1, ca, cb, **kw)

    def moss(self, c, r, n=9, seed=0, h=.35, nv=(0, 0, 1), k=1.0):
        # dem reu: nhieu cum det nho dinh len mat da, huong nv
        g = random.Random(seed + 9)
        z = Vector(nv).normalized()
        q = z.to_track_quat("Z", "Y").to_matrix()
        for i in range(n):
            a = i * 2.4
            d = math.sqrt(i / n) * .82
            s = r * (.5 - .16 * d) * g.uniform(.85, 1.15)
            o = Vector(c) + q @ Vector((math.cos(a) * d * r * k, math.sin(a) * d * r, -d * d * r * .22))
            bm = self.rock_bm((0, 0, 0), (s, s, s * h * 1.6), 11, seed * 31 + i, p=2, jit=.1, flat=5)
            m = mix("mossd", "moss", g.random())
            self.put(bm, lambda co, nn, t, m=m: m * (1.12 if nn.dot(z) > .3 else .85), edge=.25, var=.1, M=Matrix.Translation(o) @ q.to_4x4())

    def crystal(self, base, tip, r, col=("teal", "teal2"), seg=6, sh=.7, w=1.0, seed=0, glow=.8, bot=.75, bev=None):
        # tinh the: lang tru + chop, moi mat 1 sac do
        a, b = Vector(base), Vector(tip)
        d = b - a
        q = d.to_track_quat("Z", "Y").to_matrix().to_4x4()
        L = d.length
        g = random.Random(seed)
        P = []
        for t, k in ((0, bot), (sh, 1)):
            for i in range(seg):
                an = 2 * math.pi * i / seg + .3 + seed
                s = r * k * g.uniform(.88, 1.1)
                P.append((math.cos(an) * s * w, math.sin(an) * s, L * (t + (g.uniform(-.08, .08) if t else 0))))
        P.append((g.uniform(-.1, .1) * r, g.uniform(-.1, .1) * r, L))
        bm = self.hull(P, 6)
        self.bevel(bm, r * .06 if bev is None else bev)
        g2 = {}
        def c(co, n, s):
            key = tuple(round(x, 2) for x in n)
            k = g2.setdefault(key, g.random())
            t = (Vector(co) - a).dot(d) / (L * L)
            return np.clip(mix(col[0], col[1], .15 + .6 * k + .25 * (1 - abs(t - .35) * 2)), 0, 1)
        self.put(bm, c, edge=1.2, var=.03, glow=glow, M=Matrix.Translation(a) @ q, flat=True)

    # hoa van dan phang len mat: tam c, phap tuyen n, canh s (met)
    def dec(self, motif, c, n, s, up=(0, 0, 1), lim=.45, sy=None):
        n = Vector(n).normalized(); c = Vector(c)
        u = Vector(up); u = (u - n * u.dot(n)).normalized()
        r = u.cross(n)
        return motif, lambda p, m, t: ((Vector(p) - c).dot(r) / s + .5, (Vector(p) - c).dot(u) / (sy or s) + .5) if m.dot(n) > lim else None

    def tex3(self, motif, k):
        # hoa van lap theo mat gan nhat (vet nut da)
        def f(p, m, t):
            a = max(range(3), key=lambda i: abs(m[i]))
            u, v = [(p[1], p[2]), (p[0], p[2]), (p[0], p[1])][a]
            return (u / k + a * .37, v / k + a * .19)
        return motif, f

    # ---- gop, bo mat khuat, trai UV, nuong ----
    def build(self, samples=64):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        me = bpy.data.meshes.new(self.name)
        me.from_pydata(self.V, [], self.F)
        def fa(n, t, v):
            me.attributes.new(n, t, "FACE").data.foreach_set("value", v)
        ids = list(dict.fromkeys(self.nodes))
        fa("node", "INT", [ids.index(k) for k in self.nodes])
        fa("flat", "INT", [int(k) for k in self.flat])
        cl = me.attributes.new("col", "FLOAT_COLOR", "CORNER")
        D = []
        for c, e in zip(self.col, self.edge):
            for q in c:
                D += [*np.clip(q, 0, 1), e]
        cl.data.foreach_set("color", D)
        me.attributes.new("glow", "FLOAT", "CORNER").data.foreach_set("value", [g for g, f in zip(self.glow, self.F) for _ in f])
        for m, d in self.lay.items():
            D = []
            for i, f in enumerate(self.F):
                uv = d.get(i)
                for k in range(len(f)):
                    D += [*(uv[k] if uv else (-9, -9)), 1.0 if uv else 0.0]
            me.attributes.new("d_" + m, "FLOAT_VECTOR", "CORNER").data.foreach_set("vector", D)
        ob = bpy.data.objects.new(self.name, me)
        bpy.context.scene.collection.objects.link(ob)
        bpy.context.view_layer.objects.active = ob
        ob.select_set(True)
        self.hook(ob)  # creature_lib: gan xuong
        bm = bmesh.new(); bm.from_mesh(me)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        bmesh.ops.dissolve_degenerate(bm, edges=bm.edges, dist=1e-5)
        n0 = len(bm.faces)
        self._cull(bm)
        bm.to_mesh(me); bm.free()
        for q in me.polygons:
            q.use_smooth = True
        bm = bmesh.new(); bm.from_mesh(me)
        fl = bm.faces.layers.int["flat"]
        for e in bm.edges:
            f = e.link_faces
            e.smooth = len(f) == 2 and e.calc_face_angle(0) < math.radians(9 if f[0][fl] and f[1][fl] else 52)
        bm.to_mesh(me); bm.free()
        mo = ob.modifiers.new("wn", "WEIGHTED_NORMAL"); mo.keep_sharp = True; mo.weight = 80
        bpy.ops.object.modifier_apply(modifier="wn")
        me.uv_layers.new(name="UVMap")
        me.uv_layers.active = me.uv_layers["UVMap"]
        nhap = getattr(self, "nhap", False)  # xem nhap ban sanh: khong nuong anh nen khoi trai UV
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        if not nhap: bpy.ops.uv.smart_project(angle_limit=math.radians(60), island_margin=0)
        bpy.ops.object.mode_set(mode="OBJECT")
        uv = me.uv_layers["UVMap"].data
        for q in me.polygons:  # mat quay xuong dat: it diem anh
            if q.normal.z < -.85:
                for l in q.loop_indices:
                    uv[l].uv *= self.down
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.uv.select_all(action="SELECT")
        if not nhap: bpy.ops.uv.pack_islands(rotate=True, scale=True, margin_method="FRACTION", margin=.004, shape_method="AABB")
        bpy.ops.object.mode_set(mode="OBJECT")
        self.ob, self.me, self.ids = ob, me, ids
        z = [v.co.z for v in me.vertices]
        self.z0, self.z1 = min(z), max(z)
        self.size = max(ob.dimensions)
        self._bake(samples)
        print("PROP %-18s tam giac %5d (bo %d mat khuat)  dai %.2f sau %.2f cao %.2f" % (self.name, len(me.polygons), n0 - len(me.polygons), *ob.dimensions))
        self.done()
        return ob

    def done(self):
        pass

    def hook(self, ob):
        pass

    def _cull(self, bm):
        # bo mat nam kin trong khoi khac; phan tach roi (da trong ro, lua) khong tinh la vat che
        nd = bm.faces.layers.int["node"]
        bm.verts.index_update(); bm.faces.ensure_lookup_table(); bm.normal_update()
        fs = [tuple(v.index for v in f.verts) for f in bm.faces if f[nd] == 0]
        t = BVHTree.FromPolygons([v.co for v in bm.verts], fs)
        D = [Vector((math.cos(i * 2.39996) * math.sqrt(1 - z * z), math.sin(i * 2.39996) * math.sqrt(1 - z * z), z)) for i in range(40) for z in [1 - (i + .5) / 20]]
        B = ((1/3, 1/3, 1/3), (.9, .05, .05), (.05, .9, .05), (.05, .05, .9), (.48, .48, .04), (.04, .48, .48), (.48, .04, .48))
        kill = []
        gl = bm.loops.layers.float.get("glow")
        for f in bm.faces:
            if gl and f.loops[0][gl] > 0: continue  # khe ngoc hep, tia thu de truot
            a, b, c = [v.co for v in f.verts]
            ds = [d for d in D if d.dot(f.normal) > .08]
            for q in B:
                o = a * q[0] + b * q[1] + c * q[2] + f.normal * .0015
                if any(t.ray_cast(o, d)[0] is None for d in ds):
                    break
            else:
                kill.append(f)
        bmesh.ops.delete(bm, geom=kill, context="FACES")

    def _bake(self, samples):
        sc = bpy.context.scene
        sc.render.engine = "CYCLES"
        sc.cycles.samples = samples
        sc.cycles.device = "CPU"
        sc.view_settings.view_transform = "Standard"
        mt = bpy.data.materials.new("bake"); mt.use_nodes = True
        nt = mt.node_tree; N = nt.nodes; L = nt.links
        N.clear()
        def nd(t, **k):
            x = N.new("ShaderNode" + t)
            for a, v in k.items():
                setattr(x, a, v)
            return x
        def math_(op, a, b=None, clamp=False):
            x = nd("Math", operation=op, use_clamp=clamp)
            for i, v in enumerate((a, b)):
                if v is None: continue
                if isinstance(v, (int, float)): x.inputs[i].default_value = v
                else: L.new(v, x.inputs[i])
            return x.outputs[0]
        def mixc(fac, a, b, mode="MIX"):
            x = nd("Mix", data_type="RGBA", blend_type=mode)
            for s, v in ((x.inputs[0], fac), (x.inputs[6], a), (x.inputs[7], b)):
                if isinstance(v, (int, float)): s.default_value = v
                elif isinstance(v, tuple): s.default_value = v
                else: L.new(v, s)
            return x.outputs[2]
        def scale(c, f):
            x = nd("VectorMath", operation="SCALE"); L.new(c, x.inputs[0]); L.new(f, x.inputs[3]); return x.outputs[0]
        at = nd("Attribute", attribute_name="col")
        geo = nd("NewGeometry"); sep = nd("SeparateXYZ"); L.new(geo.outputs["Position"], sep.inputs[0])
        sn = nd("SeparateXYZ"); L.new(geo.outputs["Normal"], sn.inputs[0])
        c = at.outputs["Color"]
        def noise(s, a):
            x = nd("TexNoise"); L.new(geo.outputs["Position"], x.inputs["Vector"]); x.inputs["Scale"].default_value = s; x.inputs["Detail"].default_value = 3
            return math_("ADD", 1 - a, math_("MULTIPLY", x.outputs[0], a * 2))
        c = scale(c, noise(5 / self.size, .22)); c = scale(c, noise(26 / self.size, .13))
        glow_c = None
        images = {}
        for m in self.lay:
            D = MOTIF[m]()
            h, w = D.shape[:2]
            im = bpy.data.images.new("m_" + m, w, h, alpha=True); im.alpha_mode = "CHANNEL_PACKED"
            im.pixels.foreach_set(D.astype(np.float32).ravel()); im.update()
            a = nd("Attribute", attribute_name="d_" + m)
            t = nd("TexImage", image=im, extension="REPEAT" if m in REPEAT else "CLIP"); L.new(a.outputs["Vector"], t.inputs[0])
            sp = nd("SeparateXYZ"); L.new(a.outputs["Vector"], sp.inputs[0])
            f = math_("MULTIPLY", t.outputs["Alpha"], math_("GREATER_THAN", sp.outputs[2], .5))
            if m.endswith("_glow"):
                e = scale(t.outputs["Color"], f)
                glow_c = e if glow_c is None else mixc(1.0, glow_c, e, "ADD")
                if m == "lattice_glow": continue
            c = mixc(f, c, t.outputs["Color"])
        k = nd("TexNoise"); L.new(geo.outputs["Position"], k.inputs["Vector"]); k.inputs["Scale"].default_value = 9 / self.size; k.inputs["Detail"].default_value = 2
        k = math_("MULTIPLY", math_("MULTIPLY", math_("SUBTRACT", k.outputs[0], .30, True), 3.4, True), at.outputs["Alpha"])
        c = mixc(math_("MULTIPLY", k, .8), c, mixc(.30, scale(c, math_("ADD", 1.75, 0)), (*lin("#e8b98c"), 1)))
        ao = nd("AmbientOcclusion", only_local=True, samples=4); ao.inputs["Distance"].default_value = self.ao * self.size
        gf = nd("Attribute", attribute_name="glow")
        c = scale(c, math_("MAXIMUM", math_("ADD", .42, math_("MULTIPLY", ao.outputs["AO"], .60)), math_("MULTIPLY", gf.outputs["Fac"], 1.2, True)))
        if getattr(self, "ao2", 0):  # ban sanh: bong khoi lon + ke sat, toi ve sac am (khong toi xam)
            na = nd("Attribute", attribute_name="noao")
            for ds, lo_, k0, k1 in ((self.ao2, (*lin("#d6aa98"), 1), .15, .85), (.018, (*lin("#a87a6a"), 1), .25, .95)):
                q = nd("AmbientOcclusion", only_local=True, samples=6); q.inputs["Distance"].default_value = ds * self.size
                f = math_("MAXIMUM", math_("DIVIDE", math_("SUBTRACT", q.outputs["AO"], k0), k1 - k0, True), math_("MAXIMUM", math_("MULTIPLY", gf.outputs["Fac"], 1.5, True), na.outputs["Fac"]))
                c = mixc(1.0, c, mixc(f, lo_, (1, 1, 1, 1)), "MULTIPLY")
        z = math_("DIVIDE", math_("SUBTRACT", sep.outputs[2], self.z0), self.z1 - self.z0)
        c = scale(c, math_("ADD", .90, math_("MULTIPLY", z, .16)))
        c = scale(c, math_("ADD", 1.0, math_("MULTIPLY", sn.outputs[2], .20)))
        em = nd("Emission"); out = nd("OutputMaterial"); L.new(em.outputs[0], out.inputs[0])
        self.me.materials.clear(); self.me.materials.append(mt)
        def bake(src, n, name):
            im = bpy.data.images.new(name, n, n)
            t = nd("TexImage", image=im)
            uvn = nd("UVMap", uv_map="UVMap"); L.new(uvn.outputs[0], t.inputs[0])
            N.active = t
            for l in list(em.inputs[0].links): L.remove(l)
            L.new(src, em.inputs[0])
            bpy.ops.object.bake(type="EMIT", margin=6, use_clear=True)
            im.pack()
            return im
        alb = bake(c, self.tex, self.name + "_albedo")
        ga = nd("Attribute", attribute_name="glow")
        g = scale(c, ga.outputs["Fac"])
        if glow_c is not None: g = mixc(1.0, g, glow_c, "ADD")
        gl = bake(g, self.tex // 2, self.name + "_glow") if glow_c is not None or any(self.glow) else None
        mat = bpy.data.materials.new(self.name + "_mat"); mat.use_nodes = True; mat.use_backface_culling = True
        bs = mat.node_tree.nodes["Principled BSDF"]
        bs.inputs["Roughness"].default_value = .85; bs.inputs["Specular IOR Level"].default_value = .2
        t = mat.node_tree.nodes.new("ShaderNodeTexImage"); t.image = alb
        mat.node_tree.links.new(t.outputs[0], bs.inputs["Base Color"])
        if gl:
            t = mat.node_tree.nodes.new("ShaderNodeTexImage"); t.image = gl
            mat.node_tree.links.new(t.outputs[0], bs.inputs["Emission Color"])
            bs.inputs["Emission Strength"].default_value = .6
        self.me.materials.clear(); self.me.materials.append(mat)

    def export(self, path):
        me = self.me
        nd_ = [d.value for d in me.attributes["node"].data]
        obs = [self.ob]
        for i, n in enumerate(self.ids):
            if i == 0: continue
            o = self.ob.copy(); o.data = me.copy(); o.name = n; bpy.context.scene.collection.objects.link(o); obs.append(o)
        for i, o in enumerate(obs):
            if len(obs) > 1:
                bm = bmesh.new(); bm.from_mesh(o.data)
                l = bm.faces.layers.int["node"]
                bmesh.ops.delete(bm, geom=[f for f in bm.faces if f[l] != i], context="FACES")
                bm.to_mesh(o.data); bm.free()
            for a in [a.name for a in o.data.attributes if a.name.startswith("d_") or a.name in ("col", "glow", "node", "flat")]:
                o.data.attributes.remove(o.data.attributes[a])
            if i: o.parent = self.ob
        bpy.ops.object.select_all(action="DESELECT")
        for o in obs: o.select_set(True)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_yup=True, export_apply=False, export_animations=False, export_image_format="JPEG", export_image_quality=90, export_attributes=False, export_vertex_color="NONE")
        print("GLB %s %d KB" % (os.path.basename(path), os.path.getsize(path) // 1024))

    def shots(self, out, res=260):
        sc = bpy.context.scene
        sc.cycles.samples = 12; sc.cycles.max_bounces = 1; sc.cycles.use_denoising = False
        sc.render.resolution_x = sc.render.resolution_y = res
        w = sc.world or bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
        w.node_tree.nodes["Background"].inputs[0].default_value = (.70, .70, .72, 1); w.node_tree.nodes["Background"].inputs[1].default_value = .85
        sl = bpy.data.lights.new("sun", "SUN"); sl.energy = 1.5; sl.angle = .3
        so = bpy.data.objects.new("sun", sl); so.rotation_euler = (.75, -.5, 0); sc.collection.objects.link(so)
        cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam")); sc.collection.objects.link(cam); cam.data.type = "ORTHO"; sc.camera = cam
        B = np.array([v.co for v in self.me.vertices]); c = Vector((B.max(0) + B.min(0)) / 2)
        cam.data.ortho_scale = max(B.max(0) - B.min(0)) * 1.12
        os.makedirs(out, exist_ok=True)
        for v, d in dict(a_front=(0, -1, .06), b_back=(0, 1, .06), c_top=(0, -.001, 1), d_bottom=(0, -.001, -1), e_q34=(-.5, -.8, .42)).items():
            d = Vector(d).normalized()
            cam.location = c + d * 20; cam.data.clip_end = 100
            up = "Y"
            cam.rotation_euler = (-d).to_track_quat("-Z", up).to_euler()
            sc.render.filepath = os.path.join(out, "%s__%s.png" % (self.name, v))
            bpy.ops.render.render(write_still=True)


def orient(bm):
    # mat quay ra ngoai: the tich am thi lat het
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bm.calc_volume(signed=True) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)


def catmull(P, n, closed=False):
    m = len(P)
    if closed:
        Q, T = np.vstack([P[-1:], P, P[:2]]), np.linspace(0, m, n, endpoint=False)
    else:
        Q, T = np.vstack([2 * P[0] - P[1], P, 2 * P[-1] - P[-2]]), np.linspace(0, m - 1, n)
    out = []
    for t in T:
        i = min(int(t), m - 1 if closed else m - 2)
        u = t - i
        a, b, c, d = Q[i], Q[i + 1], Q[i + 2], Q[(i + 3) % len(Q)]
        out.append(.5 * (2 * b + (c - a) * u + (2 * a - 5 * b + 4 * c - d) * u * u + (3 * b - a - 3 * c + d) * u ** 3))
    return np.array(out)
