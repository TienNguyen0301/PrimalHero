# 5 pet + Linh Hat V3 (docs/design/v3/actors.md, model-supplement.md): than tron, mat / mieng noi, xuong va clip.
# Kich thuoc met tu dat theo ti le hero 1.8 m. L = +X (ben trai con vat), mat truoc -Y.
import math, random, sys
import numpy as np
import bpy, bmesh
from mathutils import Vector, Matrix, Euler
from mathutils.bvhtree import BVHTree
from prop_lib import MOTIF, REPEAT, KEY, SQ, stroke, rot, mix, srgb, catmull, _xy, _ss, _seg
from creature_lib import Creature, FPS

DIR = "assets/pets_v3"
pi, sin, cos = math.pi, math.sin, math.cos
ALL = {}


def pet(f):
    ALL[f.__name__] = f
    return f


# ================= khung chung =================
class Pet(Creature):
    def __init__(self, name, **kw):
        kw.setdefault("bevel", .006); kw.setdefault("ao", .16); kw.setdefault("down", .8)
        super().__init__(name, 1024, **kw)
        self.k, self.kk, self.lids = 1.0, [], []

    def put(self, bm, *a, **k):  # self.k: do net anh mau cua khoi (mat, mieng > 1)
        n = len(self.F)
        super().put(bm, *a, **k)
        self.kk += [self.k] * (len(self.F) - n)

    def hook(self, ob):
        super().hook(ob)
        ids = {}
        g = np.zeros(len(self.V), int)
        for a, b, c in self.wg:
            g[a:b] = ids.setdefault(c, len(ids))
        self.multi = {i for c, i in ids.items() if len(c) > 1}  # da uon theo nhieu xuong: nep gap co the mo ra
        ob.data.attributes.new("grp", "INT", "POINT").data.foreach_set("value", g)
        ob.data.attributes.new("kk", "FLOAT", "FACE").data.foreach_set("value", self.kk)

    def _cull(self, bm):
        # chi bo mat bi che boi khoi CUNG xuong, de tay chan / mi mat cu dong khong lo lo thung
        nd = bm.faces.layers.int["node"]; gr = bm.verts.layers.int["grp"]; gl = bm.loops.layers.float.get("glow")
        bm.verts.index_update(); bm.faces.ensure_lookup_table(); bm.normal_update()
        D = [Vector((cos(i * 2.39996) * math.sqrt(1 - z * z), sin(i * 2.39996) * math.sqrt(1 - z * z), z)) for i in range(40) for z in [1 - (i + .5) / 20]]
        B = ((1/3, 1/3, 1/3), (.9, .05, .05), (.05, .9, .05), (.05, .05, .9), (.48, .48, .04), (.04, .48, .48), (.48, .04, .48))
        S = {}
        for f in bm.faces:
            S.setdefault((f.verts[0][gr], f[nd]), []).append(f)
        co, kill = [v.co for v in bm.verts], []
        for (g, _), fs in S.items():
            if g in self.multi: continue
            t = BVHTree.FromPolygons(co, [tuple(v.index for v in f.verts) for f in fs])
            for f in fs:
                a, b, c = [v.co for v in f.verts]
                ds = [d for d in D if d.dot(f.normal) > .08]
                if not any(t.ray_cast(a * q[0] + b * q[1] + c * q[2] + f.normal * .0015, d)[0] is None for q in B for d in ds):
                    kill.append(f)
        bmesh.ops.delete(bm, geom=kill, context="FACES")

    def _bake(self, samples):
        # phong to o UV cua mat / mieng roi xep lai; mi mat dang giau trong dau thi dua ra ngoai luc nuong
        me = self.me; uv = me.uv_layers["UVMap"].data
        for q, k in zip(me.polygons, me.attributes["kk"].data):
            if k.value != 1:
                for l in q.loop_indices:
                    uv[l].uv *= k.value
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT"); bpy.ops.uv.select_all(action="SELECT")
        if not getattr(self, "goi", False): bpy.ops.uv.pack_islands(rotate=True, scale=True, margin_method="FRACTION", margin=.003, shape_method="AABB")  # goi: ban sanh da tu xep
        bpy.ops.object.mode_set(mode="OBJECT")
        gn = {self.ob.vertex_groups[n].index for n, _ in self.lids}
        L = [v.index for v in me.vertices if v.groups and v.groups[0].group in gn]
        for i in L: me.vertices[i].co.y -= 1.0
        super()._bake(int(__import__('os').environ.get('MAU') or (8 if '--out=none' in sys.argv else 24)))  # anh 1024: 64 mau qua lau tren may 4 nhan
        for i in L: me.vertices[i].co.y += 1.0
        for a in ("grp", "kk"):
            me.attributes.remove(me.attributes[a])

    def shots(self, out, res=420, poses=""):
        # goc chup gan voi goc ve trong anh mau (truoc hoi cheo, tu tren xuong nhe)
        import os
        super().shots(out, 40, "")
        sc = bpy.context.scene; cam = sc.camera; sc.render.resolution_x = sc.render.resolution_y = res; sc.cycles.samples = 20
        B = np.array([v.co for v in self.me.vertices]); c = Vector((B.max(0) + B.min(0)) / 2); cam.data.ortho_scale = max(B.max(0) - B.min(0)) * 1.12
        for v, d in dict(a_front=(.22, -1, .22), b_back=(.12, 1, .30), c_top=(0, -.30, 1), d_bottom=(1, -.12, .15), e_q34=(-.62, -.85, .30)).items():
            d = Vector(d).normalized(); cam.location = c + d * 20
            cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(out, "%s__%s.png" % (self.name, v)); bpy.ops.render.render(write_still=True)
        for q in [q for q in poses.split(",") if q]:
            n, t = q.split(":"); self.set_pose(n, float(t))
            sc.render.filepath = os.path.join(out, "%s__pose_%s_%s.png" % (self.name, n, t)); bpy.ops.render.render(write_still=True)
        self.set_pose(None, 0)

    # ---- khoi huu co: hop cac bau / ong -> 1 da lien, muot ----
    def blob(self, parts, vox=.011, it=6, tris=900, sym=True):
        bm = bmesh.new()
        def ball(c, r, e=(0, 0, 0)):
            M = Matrix.Translation(c) @ Euler([math.radians(q) for q in e]).to_matrix().to_4x4() @ Matrix.Diagonal((*((r,) * 3 if np.isscalar(r) else r), 1))
            bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1, matrix=M)
        for q in parts:
            if q[0] == "t":
                P = np.column_stack([np.array(q[1], float), q[2] if not np.isscalar(q[2]) else [q[2]] * len(q[1])])
                L = np.sum(np.linalg.norm(np.diff(P[:, :3], axis=0), axis=1))
                for x, y, z, r in catmull(P, max(4, int(L / (min(P[:, 3]) * .45))), False):
                    ball((x, y, z), max(r, vox))
            else:
                ball(*q[1:])
        me = bpy.data.meshes.new("b"); bm.to_mesh(me); bm.free()
        ob = bpy.data.objects.new("b", me); bpy.context.scene.collection.objects.link(ob)
        m = ob.modifiers.new("r", "REMESH"); m.mode = "VOXEL"; m.voxel_size = vox
        m = ob.modifiers.new("s", "SMOOTH"); m.factor = .5; m.iterations = it
        def ev():
            e = ob.evaluated_get(bpy.context.evaluated_depsgraph_get())
            r = bmesh.new(); r.from_mesh(e.data); bmesh.ops.triangulate(r, faces=r.faces); r.normal_update()
            return r
        d = ev(); tree = BVHTree.FromBMesh(d); n = len(d.faces); d.free()
        m = ob.modifiers.new("d", "DECIMATE"); m.ratio = min(1, tris / n); m.use_symmetry = sym; m.symmetry_axis = "X"
        bpy.context.view_layer.update()
        r = ev(); bpy.data.objects.remove(ob)
        for l in list(r.loops.layers.uv): r.loops.layers.uv.remove(l)
        return r, tree

    def skin(self, parts, col, vox=.011, it=6, tris=900, sym=True, **kw):
        bm, t = self.blob(parts, vox, it, tris, sym)
        kw.setdefault("var", 0); kw.setdefault("edge", 0)
        self.put(bm, col, flat=False, **kw)
        return t

    def ball(self, c, r, col, sub=2, e=(0, 0, 0), **kw):
        bm = bmesh.new()
        M = Matrix.Translation(c) @ Euler([math.radians(q) for q in e]).to_matrix().to_4x4() @ Matrix.Diagonal((*((r,) * 3 if np.isscalar(r) else r), 1))
        bmesh.ops.create_icosphere(bm, subdivisions=sub, radius=1, matrix=M)
        for l in list(bm.loops.layers.uv): bm.loops.layers.uv.remove(l)
        kw.setdefault("var", 0); kw.setdefault("edge", 0)
        self.put(bm, col, flat=False, **kw)

    def lock(self, pts, r, col, seg=6, n=7, flatk=.55, up=(0, -1, 0), prof=(.55, 1, .8, .03), **kw):
        # lon toc / long: ong det nhon dau
        k = np.interp(np.linspace(0, 1, len(pts)), np.linspace(0, 1, len(prof)), prof)
        kw.setdefault("edge", 0); kw.setdefault("var", .05)
        self.tube(pts, list(k * r), col, seg=seg, n=n, flatk=flatk, up=up, **kw)

    def strap(self, pts, r, col="brown", closed=False, n=None, seg=6, **kw):
        self.tube(pts, r, col, seg=seg, n=n, closed=closed, twist=.32 / r, edge=0, var=0, dec=[("rope", lambda p, m, s: s)], **kw)

    # ---- 23/12/2026: canh ti le theo anh mau (goi truoc khi khai clip) ----
    def warp(self, names, pv, s, sh=(0, 0, 0)):
        pv, sh = Vector(pv), Vector(sh); s = (s,) * 3 if np.isscalar(s) else s
        f = lambda v: Vector([pv[i] + (v[i] - pv[i]) * s[i] + sh[i] for i in range(3)])
        for a, b, c in self.wg:
            if c[0] in names:
                for i in range(a, b): self.V[i] = f(Vector(self.V[i]))
        self.bones = [(n, q, f(h), f(t), d) if n in names else (n, q, h, t, d) for n, q, h, t, d in self.bones]
        self.lids = [(n, tuple(d[i] * s[i] for i in range(3))) if n in names else (n, d) for n, d in self.lids]

    def petal(self, c, n, d, L, W, T, ca, cb, tip=1.0, lift=.35, **kw):
        # vay / long / la reu day dan: goc c, nam tren mat co phap tuyen n, chia theo d
        n = Vector(n).normalized(); d = Vector(d); d = (d - n * d.dot(n)).normalized(); r = n.cross(d)
        bm = bmesh.new(); st = bm.loops.layers.uv.new("st"); uv = {}
        prof = [(0, .55), (.22, .92), (.48, 1), (.74, .70 * tip), (1, .06)] if L > .055 else [(0, .6), (.5, 1), (1, .35)]
        ring = ((-1, 0), (-.55, .75), (0, 1.0), (.55, .75), (1, 0), (0, -.45)) if L > .055 else ((-1, 0), (0, 1.0), (1, 0), (0, -.45))
        N = len(ring)
        row = []
        for t, w in prof:
            h = lift * L * t * t
            o = Vector(c) + d * L * t + n * h
            q = []
            for x, z in ring:
                v = bm.verts.new(o + r * (x * W / 2 * w) + n * (z * T * (.35 + .65 * w))); uv[v] = (t, x / 2 + .5); q.append(v)
            row.append(q)
        for A, B in zip(row, row[1:]):
            for j in range(N): bm.faces.new((A[j], A[(j + 1) % N], B[(j + 1) % N], B[j]))
        bm.faces.new(row[0][::-1]); bm.faces.new(row[-1])
        for f in bm.faces:
            for l in f.loops: l[st].uv = uv[l.vert]
        from prop_lib import orient
        orient(bm)
        kw.setdefault("var", .05); kw.setdefault("edge", 0)
        self.put(bm, lambda co, m, s: mix(cb, ca, min(1, max(0, s[0] * 1.1 + .25 * (1 - abs(s[1] - .5) * 2)))), flat=False, **kw)

    def mossy(self, c, nv, r, seed=0, k=9):
        # cum reu nhu anh mau: 2 lop la nho mo ra tu tam, om mat
        g = random.Random(seed + 41); z = Vector(nv).normalized(); q = z.to_track_quat("Z", "Y").to_matrix(); c = Vector(c)
        for ring, m, L, lf in ((.62, k + 6, .46, -.25), (.34, k + 2, .44, .0), (.06, max(5, k - 3), .40, .30)):
            for i in range(m):
                a = 2 * pi * (i + ring) / m + g.uniform(-.25, .25)
                d = q @ Vector((cos(a), sin(a), 0)); l = r * L * g.uniform(.75, 1.25)
                self.petal(c + d * r * ring * g.uniform(.85, 1.1) + z * r * (.30 - ring * .42), z, d, l, l * .95, r * .13, mix("#c4c92e", "#a2aa1e", g.random()), "#6f7d12", tip=1.5, lift=lf, var=.10)

    # ---- mieng dan om theo be mat ----
    def patch(self, tree, c, n, w, h, motif, rho=None, off=0.0, bulge=.012, rim=-.004, seg=22, rings=(.42, .75, .93, 1), col="cream", up=(0, 0, 1), **kw):
        n = Vector(n).normalized(); u = Vector(up); u = (u - n * u.dot(n)).normalized(); r = u.cross(n); c = Vector(c)
        bm = bmesh.new(); st = bm.loops.layers.uv.new("st"); uv = {}
        def vert(k, a):
            q = k * (rho(a) if rho else 1)
            x, y = q * cos(a), q * sin(a)
            o = c + r * (x * w) + u * (y * h)
            hit = tree.ray_cast(o + n * .3, -n)[0] or o
            v = bm.verts.new(hit + n * (off + bulge * (1 - k * k) + (rim if k > .99 else 0)))
            uv[v] = (x / 2 + .5, y / 2 + .5)
            return v
        o = vert(0, 0)
        R = [[vert(k, 2 * pi * i / seg) for i in range(seg)] for k in rings]
        for i in range(seg):
            j = (i + 1) % seg
            bm.faces.new((o, R[0][i], R[0][j]))
            for A, B in zip(R, R[1:]):
                bm.faces.new((A[i], B[i], B[j], A[j]))
        for f in bm.faces:
            for l in f.loops: l[st].uv = uv[l.vert]
        kw.setdefault("var", 0); kw.setdefault("edge", 0)
        self.put(bm, col, dec=[(motif, lambda p, m, s: s)] if motif else (), flat=False, **kw)

    def eyes(self, tree, x, z, w, h, motif, lid, front=.5, bulge=.014, tilt=0, rho=None, head="Head", k=3.2):
        # 2 mat + 2 mi (xuong LidL / LidR truot ra truoc de chop)
        for s, q in ((1, "L"), (-1, "R")):
            hit, nn = tree.ray_cast(Vector((s * x, -2, z)), Vector((0, 1, 0)))[:2]
            n = (Vector((0, -1, 0)) * front + nn * (1 - front)).normalized()
            up = (s * tilt, 0, 1)
            rr = (lambda a: rho(a)) if s > 0 else (lambda a: rho(pi - a))
            self.k = k; self.on(head)
            self.patch(tree, hit, n, w, h, motif + q, rr if rho else None, bulge=bulge, up=up)
            self.k = 1.4; self.on("Lid" + q)
            self.patch(tree, hit, n, w * 1.05, h * 1.05, "lid", rr if rho else None, off=-.022, bulge=bulge, up=up, col=lid, seg=16, rings=(.5, .85, 1))
            self.bone("Lid" + q, head, hit, hit + n * .03)
            self.lids.append(("Lid" + q, tuple(n * .0255)))
            self.k = 1.0
        self.on(head)

    def mouth(self, tree, z, w, motif, up=.25, top=.02, dep=.9, lip=None, x0=0, bone="Mouth", head="Head", nx=14, lr=.006, k=2.6, n=(0, -1, 0)):
        # mieng cuoi: mep nhech len (up), tran mieng (top), do sau (dep), don vi = nua be rong w
        hit = tree.ray_cast(Vector((x0, -2, z)), Vector((0, 1, 0)))[0]
        self.bone(bone, head, hit, hit + Vector((0, -.03, 0)))
        bm = bmesh.new(); st = bm.loops.layers.uv.new("st"); uv = {}
        yt = lambda x: up * x * x + top * (1 - x * x)
        yb = lambda x: up * x * x - dep * (1 - abs(x) ** 2.4) ** .8
        n = Vector(n).normalized()
        def P(x, y, o):
            q = Vector((x0 + x * w, 0, z + y * w))
            c = tree.ray_cast(q - n * -.5 , -n)[0] if False else tree.ray_cast(Vector((q.x, -2, q.z)), Vector((0, 1, 0)))[0]
            return (c or q) + n * o
        X = [-cos(pi * i / nx) for i in range(nx + 1)]
        T = (0, .3, .7, 1)
        G = []
        for i, x in enumerate(X):
            if i in (0, nx):
                v = bm.verts.new(P(x, yt(x), .001)); uv[v] = ((x + 1) / 2, .5); G.append([v] * 4)
            else:
                r = []
                for t in T:
                    v = bm.verts.new(P(x, yb(x) + (yt(x) - yb(x)) * t, .0065)); uv[v] = ((x + 1) / 2, t); r.append(v)
                G.append(r)
        for A, B in zip(G, G[1:]):
            for j in range(3):
                vs = list(dict.fromkeys((A[j], B[j], B[j + 1], A[j + 1])))
                if len(vs) > 2:
                    f = bm.faces.new(vs)
                    for l in f.loops: l[st].uv = uv[l.vert]
        self.on(bone); self.k = k
        self.put(bm, "#5a1a18", edge=0, var=0, flat=False, dec=[(motif, lambda p, m, s: s)])
        self.k = 1.0
        if lip:
            pts = [P(x, yt(x), .001) for x in X[::2]] + [P(x, yb(x), .001) for x in X[::-2][1:-1]]
            self.tube(pts, lr, lip, seg=5, closed=True, up=(0, -1, 0), edge=0, var=0)
        self.on(head)

    def brow(self, tree, x, z, w, r, dz, col="#4a2418", bend=.3, head="Head"):
        for s in (1, -1):
            P = []
            for t in (-1, -.4, .3, 1):
                zz = z + dz * t + bend * w * (1 - t * t)
                h = next(filter(None, (tree.ray_cast(Vector((s * (x + t * w), -2, zz - i * .006)), Vector((0, 1, 0)))[0] for i in range(12)))).copy(); h.z = zz
                P.append(h + Vector((0, -r * .35, 0)))
            self.tube(P, [r * .75, r, r * .85, r * .15], col, seg=5, n=6, up=(0, -1, 0), flatk=.6, edge=0, var=0)

    def toes(self, c, w, r, n, col, sub=2, y=1.25, spread=.35):
        for i in range(n):
            t = (i - (n - 1) / 2) / max(1, (n - 1) / 2)
            self.ball((c[0] + t * w, c[1] + abs(t) * r * spread, c[2]), (r * .92, r * y, r), col, sub)

    # ---- clip ----
    def wave(self, sec, f):
        n = round(sec * FPS)
        return [(i / n, *f(2 * pi * i / n)) for i in range(n + 1)]

    def idle(self, sec, keys, at=.6):
        for n, d in self.lids:
            keys[n] = [(0, (0, 0, 0)), (at, (0, 0, 0)), (at + .035, (0, 0, 0), d), (at + .06, (0, 0, 0), d), (at + .1, (0, 0, 0)), (1, (0, 0, 0))]
        self.clip("Idle", sec, keys)

    def shut(self, a, b):  # mat nhay / nham trong doan a..b
        return {n: [(0, (0, 0, 0)), (a, (0, 0, 0)), (a + .05, (0, 0, 0), d), (b - .05, (0, 0, 0), d), (b, (0, 0, 0)), (1, (0, 0, 0))] for n, d in self.lids}


def sym(d):  # hoa van doi xung 2 ben
    m, f = d
    def g(p, n, t):
        s = 1 if n.x >= 0 else -1
        return f((p[0] * s, p[1], p[2]), Vector((n.x * s, n.y, n.z)), t)
    return m, g


Z3 = (0, 0, 0)


# ================= hoa van =================
def m_eye(iris="#c8541a", dark="#3a1206", gx=0.0, gy=-.02, R=.60, lash=.16, flip=False, pup=.56, n=256, lashc="#2a130d"):
    # toa do -1..1 trong khung mat; ria tren day = mi mat
    u, v = _xy(n)
    x, y = (u - .5) * 2, (v - .5) * 2
    o = np.ones((n, n, 4)); rr = np.hypot(x, y)
    c = np.zeros((n, n, 3)) + srgb("#fbf5ea")
    def lay(c, col, a):
        return c * (1 - a[..., None]) + col * a[..., None]
    c = lay(c, srgb("#b9a5a0"), _ss(.05, .85, y) * .55)
    dx, dy = x - gx * (-1 if flip else 1), y - gy
    d = np.hypot(dx, dy) / R
    g = _ss(-.75, .75, -dy / R)[..., None]
    ir = srgb(dark) * (1 - g) + srgb(iris) * g
    ir = lay(ir, np.clip(srgb(iris) * 1.35 + .08, 0, 1), (1 - _ss(.10, .42, np.hypot(dx / R, dy / R + .62))) * .8)
    c = lay(c, ir, 1 - _ss(.95, 1.02, d))
    c = lay(c, srgb(dark) * .7, _ss(.84, .93, d) * (1 - _ss(.97, 1.03, d)) * .85)
    c = lay(c, srgb("#120806"), 1 - _ss(pup - .04, pup + .03, d))
    c = lay(c, np.array([1., 1, 1]), 1 - _ss(.20, .235, np.hypot(dx / R + .32, dy / R - .38)))
    c = lay(c, np.array([1., .97, .9]), (1 - _ss(.085, .115, np.hypot(dx / R - .33, dy / R + .36))) * .9)
    # vien mi: day o tren, manh o duoi
    t = lash * (.28 + .72 * _ss(-.15, .7, y))
    c = lay(c, srgb(lashc), _ss(1 - t - .03, 1 - t + .02, rr))
    o[..., :3] = np.clip(c, 0, 1)
    return o


def eye_motif(name, **k):
    MOTIF[name + "L"] = lambda: m_eye(**k)
    MOTIF[name + "R"] = lambda: m_eye(flip=True, **k)


def m_lid(n=128):
    u, v = _xy(n)
    x, y = (u - .5) * 2, (v - .5) * 2
    d = abs(y + .30 - .30 * x * x)
    o = np.zeros((n, n, 4)); o[..., :3] = srgb("#35180f"); o[..., 3] = (1 - _ss(.07, .11, d)) * (abs(x) < .9)
    return o


def m_mouth(teeth=0.0, low=0.0, tongue="#e8766a", tw=.36, th=.62, n=256):
    u, v = _xy(n)
    x = (u - .5) * 2
    c = srgb("#3a0d10") * np.ones((n, n, 1)) + (1 - v)[..., None] * (srgb("#7d2320") - srgb("#3a0d10"))
    def lay(c, col, a):
        return c * (1 - a[..., None]) + srgb(col) * a[..., None]
    t = th * np.sqrt(np.clip(1 - (x / (tw * 2)) ** 2, 0, 1))
    c = lay(c, tongue, 1 - _ss(-.03, .02, v - t))
    c = lay(c, "#f6a193", (1 - _ss(.0, .16, abs(v - t * .72))) * (v < t) * .22)
    c = lay(c, "#b04a42", (1 - _ss(.012, .03, abs(x))) * (v < t * .8) * .6)
    if teeth:
        e = teeth * (1 - .25 * x * x)
        a = _ss(1 - e - .02, 1 - e + .02, v) * (1 - _ss(.80, .86, abs(x)))
        c = lay(c, "#fffaf0", a)
        c = lay(c, "#cbb9a8", a * (1 - _ss(.02, .05, abs((x * 3.2) % 1 - .5))) * .55)
    if low:
        a = (1 - _ss(low - .02, low + .02, v)) * (1 - _ss(.45, .5, abs(x)))
        c = lay(c, "#f6ecdc", a)
    o = np.ones((n, n, 4)); o[..., :3] = np.clip(c, 0, 1)
    return o


def m_whisk(col="#fff3dc", n=256):  # 3 vet son ma toa ra, dau trong day, dau ngoai nhon
    x, y = _xy(n)
    a = np.zeros((n, n))
    for (x0, y0), (x1, y1), w in (((.18, .60), (.82, .92), .075), ((.12, .42), (.92, .50), .085), ((.22, .24), (.80, .10), .07)):
        vx, vy = x1 - x0, y1 - y0
        t = np.clip(((x - x0) * vx + (y - y0) * vy) / (vx * vx + vy * vy), 0, 1)
        d = np.hypot(x - x0 - t * vx, y - y0 - t * vy)
        a = np.maximum(a, 1 - _ss(-.012, .012, d - w * np.sin(pi * np.clip(t * .92 + .08, 0, 1)) ** .8))
    o = np.zeros((n, n, 4)); o[..., :3] = srgb(col); o[..., 3] = a * .95
    return o


def m_spot(col, r0=.1, r1=.5, a=.6, n=64):
    x, y = _xy(n)
    o = np.zeros((n, n, 4)); o[..., :3] = srgb(col); o[..., 3] = (1 - _ss(r0, r1, np.hypot(x - .5, y - .5))) * a
    return o


def m_frame(n=256, col="#8a6238"):  # vach chi ngang mai bung
    x, y = _xy(n)
    d = np.minimum(abs(((y * 5) % 1) - .5 - .10 * (abs(x - .5) * 2)) / 5, 9)
    o = np.zeros((n, n, 4)); o[..., :3] = srgb(col); o[..., 3] = (1 - _ss(.008, .018, d)) * .55
    return o


HOOK = [(.80, .18), (.22, .18), (.22, .80), (.78, .80), (.78, .46), (.50, .46), (.50, .58)]
def m_strand(n=256):  # soi toc: u doc lon, v quanh lon
    u, v = _xy(n); o = np.zeros((n, n, 4))
    w = .5 + .5 * np.sin(2 * pi * (v * 11 + .35 * np.sin(u * 3.1)))
    o[..., :3] = np.where((w > .5)[..., None], srgb("#c2643c"), srgb("#5a2415")); o[..., 3] = np.abs(w - .5) ** 1.6 * 1.25 * np.sin(pi * np.clip(u, 0, 1)) ** .5 * .75
    return o


MOTIF.update({
    "strand": m_strand,
    "lid": m_lid, "whisk": m_whisk, "whisk_or": lambda: m_whisk("#e98a3c"),
    "mouth": m_mouth, "mouth_t": lambda: m_mouth(teeth=.26, low=.0, tw=.32, th=.44), "mouth_w": lambda: m_mouth(tw=.33, th=.46),
    "blush": lambda: m_spot("#ef7a52", a=.55), "blush2": lambda: m_spot("#ff8a3a", a=.5),
    "warm": lambda: m_spot("#ffd766", .05, .5, .9),
    "paint": lambda: stroke([HOOK], .085, "#fbe6c2"), "paint2": lambda: stroke([rot(KEY, 45, .8)], .07, "#fbe6c2"),
    "paint_or": lambda: stroke([HOOK], .085, "#f7c79a"),
    "tail_key": lambda: stroke([[(.14, .2), (.14, .82), (.86, .82), (.86, .3), (.46, .3), (.46, .56)]], .10, "#e9c08e"),
    "teal_glow": lambda: stroke([rot(KEY, 0, .82)], .075, "#3fe8d6"), "tkey": lambda: stroke([rot(KEY, 45, .74)], .06, "#8ff0dc", "#0b5a50"),
    "tkey0": lambda: stroke([rot(KEY, 0, .85)], .07, "#8ff0dc", "#0b5a50"),
    "gold_glow": lambda: stroke([rot(KEY, 45, .8)], .065, "#ffe046"), "dash_glow": lambda: stroke([[(.3, .15), (.62, .85)], [(.66, .2), (.8, .6)]], .06, "#ffe046"),
    "lava_glow": lambda: stroke([rot(KEY, 45, .78)], .062, "#ffa512"), "vee_glow": lambda: stroke([[(.12, .78), (.5, .30), (.88, .78)]], .085, "#ffa512"),
    "key_t": lambda: stroke([KEY], .075, "#1fa08f", "#f6dca6"),
    "belly": m_frame, "keyg": lambda: stroke([KEY], .06, "#7c5733", "#f6dca6"),
    "gem": lambda: stroke([rot(SQ(.30), 45)], .05, "#b9fff0"),
    "zig_y": lambda: stroke([[(.0, .52), (.24, .52), (.5, .10), (.76, .52), (1, .52)], [(.12, .98), (.12, .74), (.34, .74), (.5, .48), (.66, .74), (.88, .74), (.88, .98)]], .062, "#f0b437"),
})


# ================= Linh Hat =================
@pet
def story_guide():
    p = Pet("story_guide", ao=.10)
    eye_motif("eg", iris="#d8780c", dark="#4a1a04", gx=-.04, gy=.0, R=.80, lash=.24, pup=.52)
    C, R = Vector((0, 0, .75)), .25
    p.face_c, p.face_s = Vector((0, 0, .78)), .62
    p.bone("Root", "", (0, 0, 0), (0, 0, .2), False)
    p.bone("Body", "Root", (0, 0, .75), (0, 0, .95))
    S = lambda az, el, k: C + Vector((cos(math.radians(el)) * cos(math.radians(az)), cos(math.radians(el)) * sin(math.radians(az)), sin(math.radians(el)))) * R * k
    p.on("Body")
    def bc(c, n, s):
        d = (Vector(c) - C) / R
        t = max(0, min(1, -d.y * 1.1 + .05 - max(0, d.z) * .5 + max(0, -d.z) * .35))
        return mix("#ea9418", "#ffd257", t)
    K = [("gold_glow", p.dec("gold_glow", C + Vector((0, R, .04)), (0, 1, .1), .22, lim=.45)[1])]
    K += [sym(p.dec("dash_glow", S(38, 22, 1), S(38, 22, 1) - C, .15, lim=.8)), sym(p.dec("whisk", S(-42, -6, 1), S(-42, -6, 1) - C, .12, lim=.45)), sym(p.dec("blush2", S(-55, -16, 1), S(-55, -16, 1) - C, .14, lim=.5))]
    K += [("lava_glow", p.dec("gold_glow", S(-90, -80, 1), S(-90, -80, 1) - C, .2, lim=.78)[1])]
    MOTIF["lava_glow"] = MOTIF["gold_glow"]
    p.k = 1.3
    t = p.skin([("e", C, (R, R, R * .97))], bc, vox=.014, it=3, tris=900, glow=.30, dec=K)
    p.k = 1
    p.eyes(t, .108, .80, .066, .078, "eg", "#f5a828", front=.45, bulge=.012, head="Body")
    p.mouth(t, .738, .046, "mouth_w", up=.28, top=.10, dep=1.05, lip="#e8891c", lr=.0045, head="Body")
    p.brow(t, .120, .890, .036, .010, -.008, "#5a2a10", bend=.35, head="Body")
    # vong da doi dau
    p.bone("Hat", "Body", S(-90, 60, 1), S(-90, 88, 1.2))
    p.on("Hat")
    def band(A, k0=.97, n=9, col=None):
        # dai da om cau: A = [(goc, mep duoi, mep tren, do day)], mat cat vat 2 mep
        T = np.linspace(0, len(A) - 1, n); A = np.array(A, float)
        bm = bmesh.new(); R = []
        for t in T:
            a, lo, hi, k1 = [float(np.interp(t, range(len(A)), A[:, j])) for j in range(4)]
            d = hi - lo; k1 += .012 * sin(t * 7.3)
            R.append([bm.verts.new(S(a, e, k)) for e, k in ((lo + .06 * d, k0), (lo, k1 - .05), (lo + .13 * d, k1), (hi - .13 * d, k1), (hi, k1 - .05), (hi - .06 * d, k0))])
        for p0, p1 in zip(R, R[1:]):
            for i in range(6): bm.faces.new((p0[i], p0[(i + 1) % 6], p1[(i + 1) % 6], p1[i]))
        bm.faces.new(R[0]); bm.faces.new(R[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        p.put(bm, lambda c, n, s: mix(mix("sand", "cream", .15), "#b98a5c", max(0, -n.z) * .8), edge=0, var=.02, flat=False, dec=[p.tex3("crackle", .35)])
    # bia truoc 6 canh om tran
    F = [(-122, 44), (-90, 29), (-58, 44), (-52, 62), (-90, 80), (-128, 62)]
    c0 = S(-90, 50, 1.0); nn = (c0 - C).normalized()
    P = [S(a, e, .97) for a, e in F] + [c0 + nn * .062 + (S(a, e, 1.0) - c0 - nn * nn.dot(S(a, e, 1.0) - c0)) * .92 for a, e in F]
    p.put(p.bevel(p.hull(P, 5), .008), mix("sand", "cream", .15), edge=.45, var=.04)
    q = c0 + nn * .064
    pr = nn.cross(Vector((1, 0, 0))).normalized()
    pr = pr if pr.z > 0 else -pr
    D = [Vector((1, 0, 0)) * x + pr * y for x, y in ((0, -.075), (.078, 0), (0, .078), (-.078, 0))]
    p.put(p.bevel(p.hull([q + d + nn * z for d in D for z in (-.02, .004)], 3), .003), "#1c8f7d", edge=.2, var=0)
    f2 = p.dec("tkey0", q, nn, .155, up=pr, lim=.8)
    p.lay_key = None
    P = [q + d * 1.0 + nn * .0052 for d in D]
    bm = bmesh.new(); bm.faces.new([bm.verts.new(v) for v in P]); bm.normal_update()
    if bm.faces[:][0].normal.dot(nn) < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
    p.k = 1.6
    MOTIF["hatkey"] = lambda: stroke([rot(KEY, 45, .62)], .062, mix("sand", "cream", .3), "#0b5a50")
    p.put(bm, "#1fa08c", edge=0, var=0, dec=[("hatkey", p.dec("hatkey", q, nn, .165, up=pr, lim=.5)[1])]); p.k = 1
    for s in (0, 1):
        m = (lambda a: a) if s == 0 else (lambda a: -180 - a)
        band([(m(-72), 41, 60, 1.17), (m(-44), 33, 62, 1.20), (m(-14), 26, 56, 1.23), (m(12), 25, 52, 1.2)])
        band([(m(-32), 52, 60, 1.18), (m(-20), 50, 76, 1.30), (m(-2), 50, 76, 1.29), (m(14), 48, 66, 1.2)], n=6)
        P = [S(m(a), e, k) for a, e in ((-60, 60), (-26, 60), (-20, 80), (-66, 80)) for k in (1.0, 1.17)]
        p.put(p.bevel(p.hull(P, 6), .008), "#2a9c86", edge=.35, var=.03)
    band([(4, 34, 58, 1.19), (30, 42, 64, 1.17), (90, 49, 70, 1.16), (150, 42, 64, 1.17), (176, 34, 58, 1.19)], n=15)
    # chum la vang
    p.bone("Crest", "Hat", (0, .0, .99), (0, .02, 1.15)); p.on("Crest")
    for yaw, L, W, e0, e1, y in ((.35, .25, .105, 96, 60, 0), (pi - .5, .15, .075, 70, 20, -.01), (.0, .15, .075, 55, 25, .02), (pi / 2, .19, .09, 85, 50, .04), (-pi / 2, .16, .08, 80, 60, -.02)):
        p.leaf((0, y, .985), yaw, L, W, e0, e1, "#ffc93c", "#cf8416", roll=60 if yaw == .35 else 0, fold=.25, fine=True)
    # canh la
    for s, q in ((1, "L"), (-1, "R")):
        o = Vector((s * .235, .02, .765))
        p.bone("Wing" + q, "Body", o, o + Vector((s * .22, 0, .06))); p.on("Wing" + q)
        p.leaf(o, 0 if s > 0 else pi, .26, .165, 12, 24, "#86dcb8", "#35a98c", roll=-68 * s if s > 0 else 68, fold=.16, fine=True, th=.07)
    # day + no + 2 chuong da
    p.on("Body")
    p.strap([(cos(a) * .258, sin(a) * .258, .685 - .035 * max(0, -sin(a)) ** 2) for a in np.linspace(0, 2 * pi, 22, endpoint=False)], .017, closed=True)
    p.bone("Scarf", "Body", (0, -.262, .655), (0, -.27, .5)); p.on("Scarf")
    p.ball((0, -.268, .652), (.032, .022, .024), "#2fa48c")
    p.leaf((-.008, -.27, .645), -pi / 2 - .9, .16, .11, -78, -100, "#4fbf9f", "#1f8a72", fold=.12, roll=10, veins=False)
    p.leaf((.008, -.282, .645), -pi / 2 + .5, .20, .125, -80, -98, "#5cc7a4", "#1f8a72", fold=.10, veins=False)
    p.patch(BVHTree.FromPolygons([Vector(v) for v in ((-1, -.327, 0), (1, -.327, 0), (1, -.327, 2), (-1, -.327, 2))], [(0, 1, 2, 3)]), (.010, -.3, .550), (0, -1, 0), .021, .032, None, rho=lambda a: 1 / (abs(cos(a)) + abs(sin(a))), bulge=.002, rim=-.01, seg=8, rings=(.6, 1), col="#d8f0a8")
    for s, q in ((1, "L"), (-1, "R")):
        x, y = s * .222, -.135
        p.bone("Charm" + q, "Body", (x, y, .67), (x, y, .52)); p.on("Charm" + q)
        for z, r in ((.655, .022), (.625, .019), (.598, .017)):
            p.ball((x + s * .012, y - .012, z), (r, r, r * .85), "#7c4526", 1)
        p.ball((x + s * .016, y - .014, .545), .044, mix("sand", "cream", .35), 2, dec=[p.dec("keyg", (x + s * .016, y - .05, .545), (0, -1, 0), .052, lim=.5)])
    # clip
    W, up = p.wave, (0, 0, 1)
    fl = lambda n, a, f=1, b=0: {("Wing" + q): W(n, lambda w, s=s: ((0, -s * (b + a * sin(f * w)), 0),)) for s, q in ((1, "L"), (-1, "R"))}
    p.idle(2.0, {"Body": W(2, lambda w: ((2 * sin(w), 2 * sin(w + 1), 0), (0, 0, .025 * sin(w)))), **fl(2, 16, 4, 6), "Crest": W(2, lambda w: ((4 * sin(w + 1), 4 * sin(2 * w), 0),)),
        "Scarf": W(2, lambda w: ((-7 + 6 * sin(w - 1), 0, 0),)), "CharmL": W(2, lambda w: ((5 * sin(w - 1), 6 * sin(w), 0),)), "CharmR": W(2, lambda w: ((5 * sin(w - 1), 6 * sin(w + 1), 0),))})
    p.clip("Run", .6, {"Body": W(.6, lambda w: ((20 + 2 * sin(w), 3 * sin(w), 0), (0, 0, .015 * sin(2 * w)))), **fl(.6, 30, 2, 5), "Crest": W(.6, lambda w: ((-22 + 5 * sin(2 * w), 0, 0),)),
        "Scarf": W(.6, lambda w: ((12 + 6 * sin(2 * w), 0, 0),)), "CharmL": W(.6, lambda w: ((18 + 6 * sin(2 * w), 4, 0),)), "CharmR": W(.6, lambda w: ((18 + 6 * sin(2 * w + 1), -4, 0),))})
    p.clip("Collect", 1.0, {"Body": [(0, Z3), (.4, (38, 0, 0), (0, -.10, -.26)), (.55, (38, 0, 0), (0, -.10, -.26)), (.85, (-8, 0, 0), (0, 0, .03)), (1, Z3)], **fl(1, 24, 4, 6), "Scarf": [(0, Z3), (.45, (-30, 0, 0)), (.8, (10, 0, 0)), (1, Z3)],
        "Mouth": [(0, Z3), (.45, Z3, Z3, .7), (.8, Z3, Z3, 1.2), (1, Z3)], "Crest": [(0, Z3), (.45, (14, 0, 0)), (.75, (-14, 0, 0)), (1, Z3)]}, loop=False)
    p.clip("Assist", 1.2, {"Body": [(0, Z3), (.2, (10, 0, 0), (0, 0, -.05), .94), (.45, (-10, 0, 180), (0, 0, .16), 1.08), (.7, (0, 0, 360), (0, -.03, .12), 1.08), (1, (0, 0, 360))],
        "WingL": [(0, Z3), (.2, (0, 30, 0)), (.45, (0, -50, 0)), (.75, (0, -40, 0)), (1, Z3)], "WingR": [(0, Z3), (.2, (0, -30, 0)), (.45, (0, 50, 0)), (.75, (0, 40, 0)), (1, Z3)],
        "Mouth": [(0, Z3), (.4, Z3, Z3, 1.25), (.75, Z3, Z3, 1.25), (1, Z3)], "Crest": [(0, Z3), (.45, Z3, Z3, 1.25), (1, Z3)],
        "CharmL": [(0, Z3), (.5, (0, -40, 0)), (1, Z3)], "CharmR": [(0, Z3), (.5, (0, 40, 0)), (1, Z3)], "Scarf": [(0, Z3), (.5, (-30, 0, 0)), (1, Z3)]}, loop=False)
    p.clip("React", 1.0, {"Body": [(0, Z3), (.15, Z3, (0, 0, -.05), .95), (.35, (-8, 12, 0), (0, 0, .16), 1.05), (.55, (0, -12, 0), (0, 0, .02)), (.75, (-8, 10, 0), (0, 0, .13), 1.04), (1, Z3)], **fl(1, 34, 5, 12),
        "Mouth": [(0, Z3), (.3, Z3, Z3, 1.25), (.8, Z3, Z3, 1.25), (1, Z3)], "CharmL": W(1, lambda w: ((0, 14 * sin(2 * w), 0),)), "CharmR": W(1, lambda w: ((0, 14 * sin(2 * w), 0),)), **p.shut(.3, .5)}, loop=False)
    p.clip("Talk", 1.2, {"Body": W(1.2, lambda w: ((3 + 3 * sin(2 * w), 3 * sin(w), 5 * sin(w)), (0, 0, .012 * sin(w)))), **fl(1.2, 14, 3, 6), "CharmL": W(1.2, lambda w: ((0, 6 * sin(w), 0),)), "CharmR": W(1.2, lambda w: ((0, 6 * sin(w), 0),)),
        "Mouth": [(0, Z3), (.12, Z3, Z3, .55), (.25, Z3, Z3, 1.1), (.38, Z3, Z3, .6), (.5, Z3, Z3, 1.2), (.62, Z3, Z3, .5), (.75, Z3, Z3, 1.0), (.88, Z3, Z3, .65)]})
    return p


# ================= chan ngan 4 chan (rua, than lan) =================
def stub_legs(p, spots, r, zt, col, dec=(), tris=165):
    # spots: {ten: (x, y)}; xuong <ten> (hong -> co chan) + <ten>F (ban chan), cha = Root de ban chan bam dat
    for n, (x, y) in spots.items():
        p.bone(n, "Root", (x * .82, y, zt), (x, y, .07)); p.bone(n + "F", n, (x, y, .07), (x, y - .07, .02))
        p.on("Body", n, n + "F") if False else p.on(n)
        p.skin([("t", [(x * .72, y, zt + .02), (x * .97, y, zt * .55), (x, y - .005, .05)], [r * 1.12, r * 1.05, r]), ("e", (x, y - .015, .04), (r * 1.08, r * 1.15, .042))], col, vox=.012, it=4, tris=tris, sym=False, dec=dec)


def trot(p, A, h, sec=.6):
    W, k = p.wave, {}
    for n, ph in (("ArmL", 0), ("LegR", 0), ("ArmR", pi), ("LegL", pi)):
        k[n] = W(sec, lambda w, ph=ph: ((A * sin(w + ph), 0, 0), (0, 0, h * max(0, -cos(w + ph)))))
        k[n + "F"] = W(sec, lambda w, ph=ph: ((-.8 * A * sin(w + ph) + 22 * max(0, -cos(w + ph)), 0, 0),))
    return k


def clip_turtle(p):
    W = p.wave
    p.idle(2.0, {"Body": W(2, lambda w: ((1.2 * sin(w), 0, 0), (0, 0, .008 * sin(w)))), "Head": W(2, lambda w: ((3 * sin(w - .8), 3 * sin(w), 6 * sin(w)),))})
    p.clip("Run", .6, {**trot(p, 24, .045), "Body": W(.6, lambda w: ((2 * sin(2 * w), 4 * sin(w), 3 * sin(w)), (0, 0, .012 + .012 * cos(2 * w)))), "Head": W(.6, lambda w: ((-4 - 5 * sin(2 * w), -4 * sin(w), -3 * sin(w)),))})
    p.clip("Collect", 1.0, {"Body": [(0, Z3), (.4, (13, 0, 0), (0, -.02, -.02)), (.6, (13, 0, 0), (0, -.02, -.02)), (1, Z3)], "Head": [(0, Z3), (.4, (19, 0, 0), (0, -.02, -.02)), (.5, (12, 0, 0), (0, -.02, -.01)), (.6, (20, 0, 0), (0, -.02, -.02)), (.85, (-10, 0, 0)), (1, Z3)],
        "Mouth": [(0, Z3), (.4, Z3, Z3, 1.2), (.6, Z3, Z3, .5), (.8, Z3, Z3, 1.15), (1, Z3)]}, loop=False)
    p.clip("Assist", 1.2, {"Body": [(0, Z3), (.2, (0, 0, 0), (0, 0, .03)), (.38, (0, 0, 0), (0, 0, -.075)), (.7, (0, 0, 0), (0, 0, -.075)), (1, Z3)], "Head": [(0, Z3), (.2, (-8, 0, 0)), (.38, (4, 0, 0), (0, .13, .01)), (.7, (4, 0, 0), (0, .13, .01)), (.88, (-10, 0, 0)), (1, Z3)],
        "Amulet": [(0, Z3), (.35, Z3), (.5, (0, 0, 0), (0, -.02, .05), 1.35), (.7, Z3, (0, -.02, .04), 1.25), (.9, Z3), (1, Z3)], **p.shut(.36, .72)}, loop=False)
    J = lambda a: [(0, Z3), (.12, Z3, (0, 0, 0)), (.3, Z3, (0, 0, a)), (.46, Z3), (.54, Z3), (.72, Z3, (0, 0, a * .8)), (.9, Z3), (1, Z3)]
    lg = [(0, Z3), (.3, (-22, 0, 0)), (.46, Z3), (.54, Z3), (.72, (-22, 0, 0)), (.9, Z3), (1, Z3)]
    p.clip("React", 1.0, {"Root": J(.12), "Body": [(0, Z3), (.12, Z3, (0, 0, -.03)), (.3, (-10, 0, 8)), (.5, Z3, (0, 0, -.03)), (.72, (-10, 0, -8)), (.9, Z3, (0, 0, -.02)), (1, Z3)], "Head": [(0, Z3), (.3, (-14, 10, 0)), (.5, (6, 0, 0)), (.72, (-14, -10, 0)), (1, Z3)],
        "ArmL": lg, "ArmR": lg, "LegL": [(a, (-b[0], 0, 0)) for a, b in lg], "LegR": [(a, (-b[0], 0, 0)) for a, b in lg], "Mouth": [(0, Z3), (.3, Z3, Z3, 1.3), (.8, Z3, Z3, 1.3), (1, Z3)]}, loop=False)


def eye_shape(flat=.25, out=.12):
    # khung mat: mep tren bot tron, duoi mat ngoai hoi xech
    return lambda a: 1 - flat * max(0, sin(a)) ** 2 * (.5 - .5 * cos(a)) + out * max(0, cos(a - .5)) ** 6


def clip_ash_lizard(p):
    W = p.wave
    tail = lambda sec, a, b=0, f=1: {"Tail1": W(sec, lambda w: ((b, 0, a * sin(f * w)),)), "Tail2": W(sec, lambda w: ((b, 0, a * sin(f * w - .8)),)), "Flame": W(sec, lambda w: ((b + 5 * sin(2 * f * w), 0, a * .8 * sin(f * w - 1.5)), Z3, 1 + .05 * sin(2 * f * w)))}
    p.idle(2.0, {"Body": W(2, lambda w: ((1.2 * sin(w), 0, 0), (0, 0, .007 * sin(w)))), "Head": W(2, lambda w: ((3 * sin(w - .8), 5 * sin(w), 5 * sin(w + 1)),)), **tail(2, 10), "Charm": W(2, lambda w: ((-4 + 4 * sin(w - 1), 4 * sin(w), 0),))})
    p.clip("Run", .6, {**trot(p, 30, .05), "Body": W(.6, lambda w: ((4 * sin(2 * w), 3 * sin(w), 5 * sin(w)), (0, 0, .015 + .015 * cos(2 * w)))), "Head": W(.6, lambda w: ((-6 * sin(2 * w), -3 * sin(w), -5 * sin(w)),)), **tail(.6, 14, -8), "Charm": W(.6, lambda w: ((-10 + 10 * sin(2 * w), 0, 0),))})
    p.clip("Collect", 1.0, {"Body": [(0, Z3), (.4, (16, 0, 0), (0, -.02, -.02)), (.6, (16, 0, 0), (0, -.02, -.02)), (1, Z3)], "Head": [(0, Z3), (.4, (27, 0, 0), (0, -.03, -.01)), (.5, (17, 0, 0), (0, -.03, .01)), (.6, (28, 0, 0), (0, -.03, -.01)), (.85, (-14, 0, 0)), (1, Z3)],
        "Mouth": [(0, Z3), (.4, Z3, Z3, 1.1), (.6, Z3, Z3, .5), (.8, Z3, Z3, 1.1), (1, Z3)], "Tail1": [(0, Z3), (.45, (12, 0, 0)), (1, Z3)], "Flame": [(0, Z3), (.45, (-10, 0, 0)), (1, Z3)], "Charm": [(0, Z3), (.45, (-30, 0, 0)), (1, Z3)]}, loop=False)
    up = lambda a: [(0, Z3), (.18, (8, 0, 0)), (.42, (a, 0, 0), (0, .02, .14)), (.62, (a, 0, 0), (0, .02, .14)), (.74, Z3), (1, Z3)]
    p.clip("Assist", 1.2, {"Body": [(0, Z3), (.18, (6, 0, 0), (0, 0, -.03)), (.42, (-24, 0, 0), (0, .05, .05)), (.62, (-24, 0, 0), (0, .05, .05)), (.74, (6, 0, 0), (0, 0, -.03)), (1, Z3)], "Head": [(0, Z3), (.18, (14, 0, 0)), (.42, (-2, 0, 0)), (.62, (-2, 0, 0)), (.76, (10, 0, 0)), (1, Z3)],
        "ArmL": up(-38), "ArmR": up(-38), "Mouth": [(0, Z3), (.18, Z3, Z3, .7), (.4, Z3, Z3, 1.2), (.65, Z3, Z3, 1.2), (1, Z3)], "Flame": [(0, Z3), (.42, Z3, Z3, 1.35), (.65, Z3, Z3, 1.35), (1, Z3)], "Tail1": [(0, Z3), (.42, (26, 0, 0)), (.62, (26, 0, 0)), (1, Z3)], "Charm": [(0, Z3), (.42, (22, 0, 0)), (1, Z3)]}, loop=False)
    hop(p, .13, .03, {"Tail1": W(1, lambda w: ((0, 0, 20 * sin(3 * w)),)), "Tail2": W(1, lambda w: ((0, 0, 20 * sin(3 * w - .8)),)), "Mouth": [(0, Z3), (.3, Z3, Z3, 1.15), (.8, Z3, Z3, 1.15), (1, Z3)]})


def hop(p, h, dip, more, ang=22):
    # nhay mung 2 nhip (4 chan)
    J = [(0, Z3), (.12, Z3), (.3, Z3, (0, 0, h)), (.46, Z3), (.54, Z3), (.72, Z3, (0, 0, h * .8)), (.9, Z3), (1, Z3)]
    lg = [(0, Z3), (.12, Z3), (.3, (-ang, 0, 0)), (.46, Z3), (.54, Z3), (.72, (-ang, 0, 0)), (.9, Z3), (1, Z3)]
    bk = [(a, (-b[0], 0, 0)) for a, b in lg]
    p.clip("React", 1.0, {"Root": J, "Body": [(0, Z3), (.12, Z3, (0, 0, -dip)), (.3, (-10, 0, 8)), (.5, Z3, (0, 0, -dip)), (.72, (-10, 0, -8)), (.9, Z3, (0, 0, -dip * .6)), (1, Z3)],
        "Head": [(0, Z3), (.3, (-14, 10, 0)), (.5, (6, 0, 0)), (.72, (-14, -10, 0)), (1, Z3)], "ArmL": lg, "ArmR": lg, "LegL": bk, "LegR": bk, **more}, loop=False)


def clip_wind_bird(p):
    W = p.wave
    wg = lambda f: {("Wing" + q): f(s) for s, q in ((1, "L"), (-1, "R"))}
    p.idle(2.0, {"Body": W(2, lambda w: ((1.5 * sin(w), 0, 0), (0, 0, .006 * sin(w)))), "Head": W(2, lambda w: ((3 * sin(w - .8), 5 * sin(w), 6 * sin(w + 1)),)), "Crest": W(2, lambda w: ((5 * sin(w - 1.4), 4 * sin(w - .5), 0),)), "Tail": W(2, lambda w: ((5 * sin(w), 0, 0),)),
        **wg(lambda s: W(2, lambda w: ((0, -s * (3 + 3 * sin(w)), 0),))), "Charm": W(2, lambda w: ((0, 3 * sin(w), 0),))})
    lk = {}
    for q, ph in (("L", 0), ("R", pi)):
        lk["Leg" + q] = W(.6, lambda w, ph=ph: ((38 * sin(w + ph), 0, 0), (0, 0, .045 * max(0, -cos(w + ph)))))
        lk["Foot" + q] = W(.6, lambda w, ph=ph: ((-28 * sin(w + ph) + 30 * max(0, -cos(w + ph)), 0, 0),))
    p.clip("Run", .6, {**lk, "Body": W(.6, lambda w: ((12, 5 * sin(w), 0), (0, 0, .012 + .014 * cos(2 * w)))), "Head": W(.6, lambda w: ((-9 + 4 * sin(2 * w), -4 * sin(w), 0),)), "Crest": W(.6, lambda w: ((-16 + 6 * sin(2 * w), 0, 0),)),
        **wg(lambda s: W(.6, lambda w: ((0, -s * (34 + 22 * sin(2 * w)), 0),))), "TipL": W(.6, lambda w: ((0, -14 * sin(2 * w - 1), 0),)), "TipR": W(.6, lambda w: ((0, 14 * sin(2 * w - 1), 0),)), "Tail": W(.6, lambda w: ((-14 + 5 * sin(2 * w), 0, 0),)), "Charm": W(.6, lambda w: ((-8 + 6 * sin(2 * w), 0, 0),))})
    wk = lambda K: wg(lambda s: [(t, (0, -s * a, 0)) for t, a in K])
    p.clip("Collect", 1.0, {"Body": [(0, Z3), (.4, (42, 0, 0), (0, -.02, -.03)), (.62, (42, 0, 0), (0, -.02, -.03)), (1, Z3)], "Head": [(0, Z3), (.4, (26, 0, 0)), (.5, (12, 0, 0)), (.6, (28, 0, 0)), (.85, (-14, 0, 0)), (1, Z3)], **wk([(0, 0), (.4, 38), (.62, 38), (1, 0)]),
        "Mouth": [(0, Z3), (.35, (24, 0, 0)), (.6, (0, 0, 0)), (.8, (20, 0, 0)), (1, Z3)], "Crest": [(0, Z3), (.45, (14, 0, 0)), (.8, (-10, 0, 0)), (1, Z3)], "Tail": [(0, Z3), (.45, (-18, 0, 0)), (1, Z3)]}, loop=False)
    p.clip("Assist", 1.2, {"Root": [(0, Z3), (.18, Z3), (.4, Z3, (0, 0, .16)), (.7, Z3, (0, 0, .14)), (.88, Z3), (1, Z3)], "Body": [(0, Z3), (.18, (10, 0, 0), (0, 0, -.03)), (.4, (-14, 0, 0)), (.7, (-6, 0, 0)), (.88, (6, 0, 0), (0, 0, -.02)), (1, Z3)], **wk([(0, 0), (.18, -4), (.36, 95), (.46, 30), (.56, 95), (.66, 30), (.76, 80), (1, 0)]),
        "Mouth": [(0, Z3), (.35, (32, 0, 0)), (.7, (32, 0, 0)), (1, Z3)], "Crest": [(0, Z3), (.4, (16, 0, 0), Z3, 1.15), (.7, (-10, 0, 0), Z3, 1.1), (1, Z3)], "LegL": [(0, Z3), (.4, (26, 0, 0)), (.7, (26, 0, 0)), (.88, Z3), (1, Z3)], "LegR": [(0, Z3), (.4, (14, 0, 0)), (.7, (14, 0, 0)), (.88, Z3), (1, Z3)]}, loop=False)
    p.clip("React", 1.0, {"Root": [(0, Z3), (.12, Z3), (.3, Z3, (0, 0, .13)), (.46, Z3), (.54, Z3), (.72, Z3, (0, 0, .11)), (.9, Z3), (1, Z3)], "Body": [(0, Z3), (.12, Z3, (0, 0, -.03)), (.3, (-6, 8, 0)), (.5, Z3, (0, 0, -.03)), (.72, (-6, -8, 0)), (.9, Z3, (0, 0, -.02)), (1, Z3)],
        **wk([(0, 0), (.12, 0), (.3, 85), (.5, 10), (.72, 85), (1, 0)]), "Head": [(0, Z3), (.3, (-12, -10, 0)), (.5, (6, 0, 0)), (.72, (-12, 10, 0)), (1, Z3)], "Mouth": [(0, Z3), (.25, (28, 0, 0)), (.8, (28, 0, 0)), (1, Z3)], "Crest": [(0, Z3), (.3, (12, 0, 0)), (.5, (-14, 0, 0)), (.72, (12, 0, 0)), (1, Z3)]}, loop=False)


def clip_monkey(p):
    W = p.wave
    tl = lambda sec, a, b=0, f=1: {n: W(sec, lambda w, i=i: ((b, a * sin(f * w - i * .8), a * .5 * sin(f * w - i * .8)),)) for i, n in enumerate(("Tail1", "Tail2", "Tail3"))}
    p.idle(2.0, {"Body": W(2, lambda w: ((1.0 * sin(w), 0, 0), (0, 0, .004 * sin(w)))), "Head": W(2, lambda w: ((3 * sin(w - .8), 7 * sin(w), 6 * sin(w + 1)),)), **tl(2, 7), "Bag": W(2, lambda w: ((0, 3 * sin(w), 0),)),
        "EarL": [(0, Z3), (.3, Z3), (.34, (0, 0, 18)), (.38, Z3), (.42, (0, 0, 18)), (.46, Z3), (1, Z3)], "EarR": [(0, Z3), (.3, Z3), (.34, (0, 0, -18)), (.38, Z3), (.42, (0, 0, -18)), (.46, Z3), (1, Z3)]})
    k = {}
    for n, f, ph, up in (("ArmL", "ForeL", 0, 1), ("ArmR", "ForeR", pi, 1), ("LegL", "ShinL", pi, 0), ("LegR", "ShinR", 0, 0)):
        k[n] = W(.6, lambda w, ph=ph, up=up: ((34 * sin(w + ph) - 10 * max(0, -cos(w + ph)), 0, 0), (0, 0, .018 * max(0, -cos(w + ph)))))
        k[f] = W(.6, lambda w, ph=ph, up=up: (((-26 if up else 46) * max(0, -cos(w + ph + .3)) - (6 * sin(w + ph)), 0, 0),))
    for q, ph in (("L", pi), ("R", 0)): k["Foot" + q] = W(.6, lambda w, ph=ph: ((-22 * sin(w + ph), 0, 0),))
    p.clip("Run", .6, {**k, "Body": W(.6, lambda w: ((5 * sin(2 * w + .6), 0, 5 * sin(w)), (0, 0, .016 + .018 * cos(2 * w)))), "Head": W(.6, lambda w: ((-8 - 5 * sin(2 * w), 0, -5 * sin(w)),)), **tl(.6, 8, -10), "Bag": W(.6, lambda w: ((8 * sin(2 * w), 8 + 8 * sin(2 * w), 0),)), "Knot": W(.6, lambda w: ((28 + 12 * sin(2 * w), 0, 0),))})
    p.clip("Collect", 1.1, {"Body": [(0, Z3), (.32, (12, 0, 0), (0, -.02, -.02)), (.42, (12, 0, 0), (0, -.02, -.02)), (.65, (-14, 0, -12), (0, 0, .01)), (.8, (-14, 0, -12), (0, 0, .01)), (1, Z3)], "Head": [(0, Z3), (.32, (22, 0, 0)), (.65, (6, 0, -34)), (.8, (10, 0, -34)), (1, Z3)],
        "ArmR": [(0, Z3), (.32, (-34, 0, 12)), (.42, (-34, 0, 12)), (.65, (6, 34, 0)), (.8, (10, 30, 0)), (1, Z3)], "ForeR": [(0, Z3), (.32, (8, 0, 0)), (.42, (12, 0, 0)), (.65, (-78, 0, 0)), (.8, (-52, 0, 0)), (1, Z3)],
        "ArmL": [(0, Z3), (.32, (-10, 0, 0)), (.65, (13, 0, 10)), (.8, (13, 0, 10)), (1, Z3)], "Mouth": [(0, Z3), (.35, Z3, Z3, .7), (.7, Z3, Z3, 1.1), (1, Z3)], "Tail1": [(0, Z3), (.35, (10, 8, 0)), (1, Z3)], "Bag": [(0, Z3), (.7, Z3), (.78, (0, 0, 0), (0, 0, -.012)), (.88, Z3), (1, Z3)]}, loop=False)
    # ne m da: dung hai chan, vung tay phai
    p.clip("Assist", 1.1, {"Body": [(0, Z3), (.25, (-34, 0, -14), (0, .01, .02)), (.42, (-38, 0, -22), (0, .01, .02)), (.55, (-10, 0, 20), (0, -.02, .01)), (.7, (-6, 0, 16), (0, -.02, 0)), (1, Z3)], "Head": [(0, Z3), (.25, (28, 0, 12)), (.42, (30, 0, 18)), (.55, (8, 0, -16)), (.7, (4, 0, -12)), (1, Z3)],
        "ArmR": [(0, Z3), (.25, (30, 40, 0)), (.42, (150, 20, 0)), (.55, (-60, 0, 10)), (.7, (-34, 0, 6)), (1, Z3)], "ForeR": [(0, Z3), (.25, (-60, 0, 0)), (.42, (-50, 0, 0)), (.55, (-10, 0, 0)), (1, Z3)],
        "ArmL": [(0, Z3), (.25, (-30, -20, 0)), (.42, (-52, -24, 0)), (.55, (10, -16, 0)), (.72, (6, -6, 0)), (1, Z3)], "ForeL": [(0, Z3), (.3, (-28, 0, 0)), (.55, (-20, 0, 0)), (.75, Z3), (1, Z3)], "Mouth": [(0, Z3), (.4, Z3, Z3, .8), (.55, Z3, Z3, 1.25), (.75, Z3, Z3, 1.2), (1, Z3)],
        "Tail1": [(0, Z3), (.4, (0, 14, 0)), (.6, (0, -12, 0)), (1, Z3)]}, loop=False)
    J = [(0, Z3), (.12, Z3), (.3, Z3, (0, 0, .13)), (.46, Z3), (.54, Z3), (.72, Z3, (0, 0, .11)), (.9, Z3), (1, Z3)]
    hy = [(0, Z3), (.12, Z3, (0, 0, -.02)), (.3, (-42, 0, 0)), (.5, (-26, 0, 0), (0, 0, -.02)), (.72, (-42, 0, 0)), (.9, (-6, 0, 0), (0, 0, -.015)), (1, Z3)]
    ar = lambda s: [(0, Z3), (.12, Z3), (.3, (-60, -s * 105, 0)), (.5, (-40, -s * 60, 0)), (.72, (-60, -s * 105, 0)), (.92, Z3), (1, Z3)]
    p.clip("React", 1.0, {"Root": J, "Body": hy, "Head": [(0, Z3), (.3, (28, 12, 0)), (.5, (24, 0, 0)), (.72, (28, -12, 0)), (1, Z3)], "ArmL": ar(1), "ArmR": ar(-1), "LegL": [(0, Z3), (.3, (18, 0, 0)), (.5, Z3), (.72, (18, 0, 0)), (.9, Z3), (1, Z3)], "LegR": [(0, Z3), (.3, (18, 0, 0)), (.5, Z3), (.72, (18, 0, 0)), (.9, Z3), (1, Z3)],
        "Mouth": [(0, Z3), (.25, Z3, Z3, 1.25), (.8, Z3, Z3, 1.25), (1, Z3)], **tl(1, 10, 0, 2), "Knot": W(1, lambda w: ((14 - 14 * cos(2 * w), 0, 0),)), **p.shut(.28, .52)}, loop=False)


def clip_crystal_sprout(p):
    W = p.wave
    cr = lambda sec, f=1, a=.05: {"Crystal": W(sec, lambda w: ((0, 0, 0), Z3, 1 + a * .5 * (1 - cos(f * w)))), "Sprout": W(sec, lambda w: ((6 * sin(f * w), 9 * sin(f * w + 1), 0),))}
    p.idle(2.0, {"Body": W(2, lambda w: ((1.5 * sin(w), 2.5 * sin(w + 1), 0), (0, 0, .006 * sin(w)))), "ArmL": W(2, lambda w: ((4 * sin(w), -3 - 3 * sin(w), 0),)), "ArmR": W(2, lambda w: ((4 * sin(w + .6), 3 + 3 * sin(w), 0),)), **cr(2, 1, .05)})
    lk = {}
    for q, ph in (("L", 0), ("R", pi)):
        lk["Leg" + q] = W(.6, lambda w, ph=ph: ((34 * sin(w + ph), 0, 0), (0, 0, .045 * max(0, -cos(w + ph)))))
        lk["Foot" + q] = W(.6, lambda w, ph=ph: ((-26 * sin(w + ph) + 16 * max(0, -cos(w + ph)), 0, 0),))
        lk["Arm" + q] = W(.6, lambda w, ph=ph, s=1 if q == "L" else -1: ((-42 * sin(w + ph), -s * 10, 0),)); lk["Hand" + q] = W(.6, lambda w, ph=ph: ((-14 - 10 * sin(w + ph), 0, 0),))
    p.clip("Run", .6, {**lk, "Body": W(.6, lambda w: ((8, 7 * sin(w), 6 * sin(w)), (0, 0, .014 + .014 * cos(2 * w)))), **cr(.6, 2, .02)})
    p.clip("Collect", 1.0, {"Body": [(0, Z3), (.4, (30, 0, 6), (0, -.02, -.015)), (.55, (30, 0, 6), (0, -.02, -.015)), (.8, (-6, 0, 0)), (1, Z3)], "ArmR": [(0, Z3), (.4, (-42, -12, 0)), (.55, (-48, -20, 0)), (.8, (-70, -10, 0)), (1, Z3)], "ArmL": [(0, Z3), (.4, (22, -20, 0)), (.55, (22, -20, 0)), (1, Z3)], "HandR": [(0, Z3), (.4, (14, 0, 0)), (.55, (-24, 0, 0)), (1, Z3)],
        "Mouth": [(0, Z3), (.45, Z3, Z3, .6), (.8, Z3, Z3, 1.25), (1, Z3)], "Sprout": [(0, Z3), (.4, (20, 0, 0)), (.75, (-14, 0, 0)), (1, Z3)]}, loop=False)
    p.clip("Assist", 1.2, {"Body": [(0, Z3), (.2, (10, 0, 0), (0, 0, -.02)), (.42, (-10, 0, 0), (0, 0, .02)), (.7, (-10, 0, 0), (0, 0, .02)), (1, Z3)], "ArmL": [(0, Z3), (.2, (-20, 14, 0)), (.42, (-20, -118, 0)), (.7, (-20, -112, 0)), (1, Z3)], "ArmR": [(0, Z3), (.2, (-20, -14, 0)), (.42, (-20, 118, 0)), (.7, (-20, 112, 0)), (1, Z3)],
        "Crystal": [(0, Z3), (.2, Z3, Z3, .9), (.45, Z3, Z3, 1.28), (.57, Z3, Z3, 1.14), (.68, Z3, Z3, 1.28), (1, Z3)], "Sprout": [(0, Z3), (.42, (-20, 0, 0), Z3, 1.2), (.7, (-20, 0, 0), Z3, 1.2), (1, Z3)], "Mouth": [(0, Z3), (.2, Z3, Z3, .7), (.42, Z3, Z3, 1.3), (.7, Z3, Z3, 1.3), (1, Z3)]}, loop=False)
    J = [(0, Z3), (.12, Z3), (.3, Z3, (0, 0, .12)), (.46, Z3), (.54, Z3), (.72, Z3, (0, 0, .10)), (.9, Z3), (1, Z3)]
    p.clip("React", 1.0, {"Root": J, "Body": [(0, Z3), (.12, Z3, (0, 0, -.025)), (.3, (-6, 10, 0)), (.5, Z3, (0, 0, -.025)), (.72, (-6, -10, 0)), (.9, Z3, (0, 0, -.015)), (1, Z3)], "ArmL": [(0, Z3), (.12, Z3), (.3, (0, -95, 0)), (.5, (0, -40, 0)), (.72, (0, -95, 0)), (1, Z3)], "ArmR": [(0, Z3), (.12, Z3), (.3, (0, 95, 0)), (.5, (0, 40, 0)), (.72, (0, 95, 0)), (1, Z3)],
        "LegL": [(0, Z3), (.3, (0, -14, 0)), (.5, Z3), (.72, (0, -14, 0)), (1, Z3)], "LegR": [(0, Z3), (.3, (0, 14, 0)), (.5, Z3), (.72, (0, 14, 0)), (1, Z3)], "Mouth": [(0, Z3), (.25, Z3, Z3, 1.3), (.8, Z3, Z3, 1.3), (1, Z3)], "Sprout": W(1, lambda w: ((0, 22 * sin(3 * w), 0),)), **p.shut(.28, .5)}, loop=False)


# ================= hinh net cao: tools/v3/pet_hd.py, pet_hd2.py (23/12/2026) =================
def _hd(n):
    def f():
        import pet_hd
        p = pet_hd.HDS[n](); globals()["clip_" + n[4:]](p)
        return p
    f.__name__ = n
    return pet(f)


for _n in ("pet_turtle", "pet_ash_lizard", "pet_wind_bird", "pet_monkey", "pet_crystal_sprout"):
    _hd(_n)
