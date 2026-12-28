# 3 boss V3 (docs/design/v3/actors.md, model-sheets/boss_*.png): Gum, Hoa Gam, Thach Vuong. Hero 1.8 m, boss cao ~3.3-3.8 m.
# Xuong chung: Root > Hips > Spine > Chest > Neck > Head > Jaw; Hips > Tail1..3; Chest > FL/FR_Up > _Low > _Foot; Hips > BL/BR_...  (L = +X)
# Clip: Idle, Walk, Charge (lap); Attack (cham o 45%), Stagger, Defeat (khong lap). Ban chan ghim dat bang IK tinh tung khung.
import math, random, os, sys
import numpy as np
from mathutils import Vector, Matrix
import bmesh, bpy
import prop_lib
from prop_lib import MOTIF, stroke, rot, KEY, SQ, mix, srgb, catmull
from creature_lib import Creature, FPS

DIR = "assets/bosses_v3"
pi = math.pi
ALL = {}
NC = 1e-4  # glow ~0: khong bi bo mat khuat, dung cho cho khop se lo ra khi cu dong

MOTIF["btealkey_glow"] = lambda: stroke([rot(KEY, 0, 1.0)], .085, "#19c9b4")
MOTIF["blavakey_glow"] = lambda: stroke([rot(KEY, 45, .86)], .082, "#ff8a12")
MOTIF["blavakey2_glow"] = lambda: stroke([rot(KEY, 0, .95)], .085, "#ff8a12")
MOTIF["bchev_glow"] = lambda: stroke([[(.08, .35), (.5, .68), (.92, .35)]], .085, "#ff8a12")
MOTIF["bkeyb"] = lambda: stroke([rot(KEY, 45, .8)], .07, "#6d4527", "#f3d3a2")
MOTIF["bkeyp"] = lambda: stroke([rot(KEY, 0, .9)], .075, "#2c262d", "#7d6c70")
MOTIF["btealkey"] = lambda: stroke([rot(KEY, 0, .9)], .085, "#3fb3a8", "#6d4527")
MOTIF["btealbig"] = lambda: stroke([rot(KEY, 0, .8)], .10, "#3fb3a8", "#6d4527")


def _tusk():  # khac tren nga: vach vong + o vuong
    L = [[(u, 0), (u, 1)] for u in (.30, .44, .58, .70)] + [[(.33, a), (.41, a), (.41, a + .12), (.35, a + .12)] for a in (.1, .35, .6, .85)] + [[(.47, a), (.55, a), (.55, a + .12), (.49, a + .12)] for a in (.0, .25, .5, .75)]
    return stroke(L, .0085, "#a87a42", "#fff0c8")


MOTIF["btusk"] = _tusk
prop_lib.REPEAT.add("btusk")


def reg(f):
    ALL[f.__name__] = f
    return f


def ease(t, K):
    if t <= K[0][0]: return K[0][1]
    for (a, x), (b, y) in zip(K, K[1:]):
        if t <= b:
            u = (t - a) / (b - a); u = u * u * (3 - 2 * u)
            return x + (y - x) * u
    return K[-1][1]


def frame(n, up=(0, 0, 1)):
    n = Vector(n).normalized(); u = Vector(up)
    if abs(u.normalized().dot(n)) > .98: u = Vector((0, 1, 0))
    u = (u - n * u.dot(n)).normalized()
    return Matrix((u.cross(n), u, n)).transposed()


def chop(w, h, c=.22, seed=0, j=.05):  # chu nhat vat goc, hoi lech
    g = random.Random(seed)
    a, b, k = w / 2, h / 2, c * min(w, h)
    return [(x + g.uniform(-j, j) * w, y + g.uniform(-j, j) * h) for x, y in ((-a + k, -b), (a - k, -b), (a, -b + k), (a, b - k), (a - k, b), (-a + k, b), (-a, b - k), (-a, -b + k))]


DIA = lambda w, h=None: [(0, -(h or w) / 2), (w / 2, 0), (0, (h or w) / 2), (-w / 2, 0)]


class Beast(Creature):
    def __init__(self, name, **kw):
        kw.setdefault("bevel", .03); kw.setdefault("ao", .12); kw.setdefault("down", .5)
        super().__init__(name, 1024, **kw)
        self.den, self.dens = 1.0, []

    def put(self, bm, *a, **k):
        n = len(self.F)
        super().put(bm, *a, **k)
        self.dens += [self.den] * (len(self.F) - n)
        if os.environ.get("PROF"):  # dem tam giac theo dong goi
            q = sys._getframe(1)
            while not q.f_code.co_name.startswith("boss_"): q = q.f_back
            self.prof = getattr(self, "prof", {}); self.prof[q.f_lineno] = self.prof.get(q.f_lineno, 0) + sum(len(f) - 2 for f in self.F[n:])

    def hook(self, ob):
        super().hook(ob)
        ob.data.attributes.new("den", "FLOAT", "FACE").data.foreach_set("value", self.dens)

    def _bake(self, samples):  # dau / hoa van duoc nhieu diem anh hon (den)
        me = self.me
        uv = me.uv_layers["UVMap"].data
        for q, d in zip(me.polygons, [x.value for x in me.attributes["den"].data]):
            for l in q.loop_indices:
                uv[l].uv *= d
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.uv.select_all(action="SELECT")
        bpy.ops.uv.pack_islands(rotate=True, scale=True, margin_method="FRACTION", margin=.003, shape_method="AABB")
        bpy.ops.object.mode_set(mode="OBJECT")
        me.attributes.remove(me.attributes["den"])
        super()._bake(32)

    def shots(self, out, res=260, poses=""):
        super().shots(out, 400)
        if os.environ.get("PROF"): print("PROF", sorted(self.prof.items(), key=lambda q: -q[1])[:24])
        sc = bpy.context.scene; cam = sc.camera; sc.render.resolution_x = sc.render.resolution_y = 400
        def shot(name, c, d, w):
            d = Vector(d).normalized(); cam.location = Vector(c) + d * 20; cam.data.ortho_scale = w
            cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
            sc.render.filepath = os.path.join(out, "%s__%s.png" % (self.name, name)); bpy.ops.render.render(write_still=True)
        if 1:
            h = Vector(self.face); shot("f_dau", h, (0, -1, .05), 2.6); shot("g_dau34", h, (-.55, -.8, .3), 2.8); shot("h_ben", (0, .1, 1.7), (-1, 0, .04), 5.4)
        sc.cycles.samples = 5; sc.render.resolution_x = sc.render.resolution_y = 240
        me = bpy.data.meshes.new("san"); me.from_pydata([(-9, -9, 0), (9, -9, 0), (9, 9, 0), (-9, 9, 0)], [], [(0, 1, 2, 3)])
        sc.collection.objects.link(bpy.data.objects.new("san", me))
        for q in [q for q in poses.split(",") if q]:
            c, t = q.split(":"); self.set_pose(c, float(t))
            shot("pose_%s_%s" % (c, t), (0, 0, 1.6), (-.5, -.8, .42), 6.2); shot("side_%s_%s" % (c, t), (0, 0, 1.6), (-1, 0, .02), 6.2)
        self.set_pose(None, 0)

    # ---- khoi ----
    def H(self, pts, col, bev=None, fl=8, **kw):
        kw.setdefault("var", .12)
        self.put(self.bevel(self.hull(pts, fl), bev), col, **kw)

    def slab(self, c, n, poly, h, col, up=(0, 0, 1), ins=.84, bulge=0, back=.5, roll=0, dec=None, ds=.8, bev=None, **kw):
        # tam da: da giac poly (x, y) tren mat phang phap tuyen n; dec = ten hoa van dan giua mat
        R = frame(n, up)
        if roll: R = R @ Matrix.Rotation(roll, 3, "Z")
        c = Vector(c)
        P = [c + R @ Vector((x, y, -h * back)) for x, y in poly] + [c + R @ Vector((x * ins, y * ins, h * (1 - back))) for x, y in poly]
        if bulge: P.append(c + R @ Vector((0, 0, h * (1 - back) + bulge)))
        kw.setdefault("var", .16)
        if dec:
            s = max(abs(y) for _, y in poly) * 2 * ds
            kw["dec"] = [self.dec(m, c, R.col[2], s, up=R.col[1], lim=.75) for m in ([dec] if isinstance(dec, str) else dec)]
        bm = self.hull(P, 6)  # chi vat mep mat tren cho it tam giac
        bm.normal_update()
        lo = -h * back + 1e-4
        e = [k for k in bm.edges if len(k.link_faces) == 2 and k.calc_face_angle(0) > math.radians(50 if len(poly) > 6 else 32) and any((v.co - c).dot(R.col[2]) > lo for v in k.verts)]
        w = self.bev if bev is None else bev
        bv = bm.faces.layers.int.new("bv")
        for q in () if w <= 0 else bmesh.ops.bevel(bm, geom=e, offset=w, segments=1, profile=.6, affect="EDGES", clamp_overlap=True, loop_slide=True)["faces"]: q[bv] = 1
        bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=w * .15)
        self.put(bm, col, **kw)
        return c + R.col[2] * h * (1 - back), R

    def on_e(self, E, az, el):  # diem + phap tuyen tren elip; az do tu +X, -90 = mat truoc
        a, e = math.radians(az), math.radians(el)
        d = Vector((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e)))
        c, r = Vector(E[0]), Vector(E[1])
        return c + Vector([d[i] * r[i] for i in range(3)]), Vector([d[i] / r[i] for i in range(3)]).normalized()

    def ball(self, c, r, col, seg=10, rings=6, M=None, zmin=None, **kw):
        bm = bmesh.new()
        st = bm.loops.layers.uv.new("st")
        bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=1)
        r = (r,) * 3 if np.isscalar(r) else r
        T = Matrix.Translation(c) @ (M.to_4x4() if M else Matrix()) @ Matrix.Diagonal((*r, 1))
        bm.transform(T)
        if zmin is not None:
            for v in bm.verts: v.co.z = max(v.co.z, zmin)
            bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=.004)
        kw.setdefault("edge", 0); kw.setdefault("var", .03)
        self.put(bm, col, flat=False, **kw)

    def loft(self, S, col, seg=14, pw=2.3, axis="y", **kw):
        # than / mom: lat cat (vi tri doc truc, tam kia, rx, len, xuong[, tam x])
        bm = bmesh.new(); st = bm.loops.layers.uv.new("st")
        R = []
        for s in S:
            y, z, rx, up, dn = s[:5]; x0 = s[5] if len(s) > 5 else 0
            r = []
            for i in range(seg):
                a = 2 * pi * i / seg + pi / 2
                k = (abs(math.cos(a)) ** pw + abs(math.sin(a)) ** pw) ** (-1 / pw)
                x, h = x0 + math.cos(a) * k * rx, z + math.sin(a) * k * (up if math.sin(a) > 0 else dn)
                r.append(bm.verts.new((x, y, h) if axis == "y" else (x, h, y)))
            R.append(r)
        for A, B in zip(R, R[1:]):
            for i in range(seg):
                bm.faces.new([A[i], A[(i + 1) % seg], B[(i + 1) % seg], B[i]])
        bm.faces.new(R[0]); bm.faces.new(R[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        if bm.calc_volume(signed=True) < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
        kw.setdefault("edge", 0); kw.setdefault("var", .03)
        self.put(bm, col, flat=False, **kw)

    def horn(self, pts, r, col, seg=8, n=9, **kw):
        kw.setdefault("var", .02); kw.setdefault("edge", 0)
        self.tube(pts, r, col, seg=seg, n=n, **kw)

    def moss2(self, c, r, seed=0, nv=(0, 0, 1), k=6):  # dem reu it tam giac
        g = random.Random(seed); R = frame(nv, (0, 1, .01)); n = Vector(nv).normalized()
        for i in range(k):
            a, d = i * 2.4, math.sqrt(i / k) * .8
            s = r * (.62 - .22 * d) * g.uniform(.9, 1.1)
            bm = self.rock_bm((0, 0, 0), (s, s, s * .42), 13, seed * 31 + i, p=2, jit=.09, flat=4)
            m = mix("#6f8a12", "#a9bd22", g.random())
            o = Vector(c) + R @ Vector((math.cos(a) * d * r, math.sin(a) * d * r, -d * d * r * .16))
            self.put(bm, lambda co, nn, t, m=m: m * (1.1 if nn.dot(n) > .3 else .72), edge=0, var=.12, M=Matrix.Translation(o) @ R.to_4x4())

    def flower(self, c, r, nv, seed=0):
        R = frame(nv, (0, .3, 1)); c = Vector(c)
        for i in range(5):
            a = 2 * pi * i / 5 + seed
            d, t = R @ Vector((math.cos(a), math.sin(a), .22)), R @ Vector((-math.sin(a), math.cos(a), 0))
            n = R.col[2]
            P = [c, c + d * r * .5 + t * r * .33, c + d * r * .95 + t * r * .2, c + d * r, c + d * r * .95 - t * r * .2, c + d * r * .5 - t * r * .33]
            P += [q - n * .03 for q in P]
            self.H(P, lambda q, m, s: mix("#ffb52e", "#fff0d0", min(1, max(0, ((q - c).length / r - .12) * 2.4))), bev=0, fl=30, edge=0, var=0)

    def frond(self, c, L, W, d, e0=70, e1=10, ca="#7fb82a", cb="#2f7d2c", **kw):  # la to: huong ngang d (goc do)
        self.leaf(c, math.radians(d), L, W, e0, e1, ca, cb, fold=.2, **kw)

    # ---- xuong ----
    def rig4(self, F, B, tail, neck, head, jaw, hips, chest):
        # F / B = (x, y, z hong, lech goi y, z goi, z co chan)
        self.bone("Root", "", (0, 0, 0), (0, 0, .4), False)
        mid = (Vector(hips) + Vector(chest)) / 2
        self.bone("Hips", "Root", hips, (Vector(hips) + mid) / 2)
        self.bone("Spine", "Hips", (Vector(hips) + mid) / 2, (mid + Vector(chest)) / 2)
        self.bone("Chest", "Spine", (mid + Vector(chest)) / 2, chest)
        self.bone("Neck", "Chest", neck, head)
        self.bone("Head", "Neck", head, Vector(head) + Vector((0, -.7, 0)))
        self.bone("Jaw", "Head", jaw, Vector(jaw) + Vector((0, -.5, -.05)))
        for i in range(3):
            self.bone("Tail%d" % (i + 1), "Tail%d" % i if i else "Hips", tail[i], tail[i + 1])
        self.legs = {}
        for n, L, par, s in (("FL", F, "Chest", 1), ("FR", F, "Chest", -1), ("BL", B, "Hips", 1), ("BR", B, "Hips", -1)):
            x, y, z, ky, kz, az = L
            H_, K_, A_ = Vector((s * x, y, z)), Vector((s * x, y + ky, kz)), Vector((s * x, y, az))
            self.bone(n + "_Up", par, H_, K_); self.bone(n + "_Low", n + "_Up", K_, A_); self.bone(n + "_Foot", n + "_Low", A_, A_ + Vector((0, -.4, -az * .6)))
            self.legs[n] = (H_, K_, A_, par)

    # clip tinh tung khung: body(t) -> {xuong: (rx, ry, rz)[, (dx, dy, dz)]}, feet(t) -> {chan: (dx, dy, dz, nghieng, xoay)}
    def act(self, name, sec, body, feet=None, loop=True):
        N = max(2, round(sec * FPS))
        rest = {b[0]: b for b in self.bones}
        out = {}
        rad = lambda r: Matrix.Rotation(math.radians(r[2]), 3, "Z") @ Matrix.Rotation(math.radians(r[1]), 3, "Y") @ Matrix.Rotation(math.radians(r[0]), 3, "X")
        over = (0,)
        for f in range(N + 1):
            t = f / N
            b = body(t); T = {}
            for n, par, h, _, _ in self.bones:
                if n[:2] in ("FL", "FR", "BL", "BR"): continue
                v = b.get(n, (0, 0, 0)); r, l = (v if isinstance(v[0], tuple) else (v, (0, 0, 0)))
                Gp, Pp = T.get(par, (Matrix.Identity(3), Vector((0, 0, 0))))
                hp = rest[par][2] if par else Vector((0, 0, 0))
                T[n] = (Gp @ rad(r), Pp + Gp @ (h - hp + Vector(l)))
                if n in b: out.setdefault(n, []).append((t, r, l))
            ft = feet(t) if feet else {}
            for n, (H_, K_, A_, par) in self.legs.items():
                o = tuple(ft.get(n, ())) + (0,) * 5
                Gp, Pp = T[par]
                S = Pp + Gp @ (H_ - rest[par][2])
                g = A_ + Vector(o[:3]) - S
                L1, L2 = (K_ - H_).length, (A_ - K_).length
                over = max(over, (g.length / (L1 + L2), n, round(t, 2)))
                d = max(abs(L1 - L2) + .05, min(g.length, .998 * (L1 + L2)))
                e0 = (A_ - H_).normalized(); p0 = K_ - H_; p0 = (p0 - e0 * p0.dot(e0)).normalized()
                dr = g.normalized(); ge = Gp @ e0
                pl = ge.rotation_difference(dr).to_matrix() @ (Gp @ p0)
                a = (L1 * L1 - L2 * L2 + d * d) / (2 * d)
                k = dr * a + pl * math.sqrt(max(0, L1 * L1 - a * a))
                bas = lambda u, n: Matrix((u.normalized(), n.normalized(), u.normalized().cross(n.normalized()))).transposed()
                n0, n1 = e0.cross(p0), dr.cross(pl)
                Gu = bas(k, n1) @ bas(K_ - H_, n0).transposed()
                Gl = bas(dr * d - k, n1) @ bas(A_ - K_, n0).transposed()
                Gf = rad((o[3], 0, o[4]))
                for bn, M in ((n + "_Up", Gp.transposed() @ Gu), (n + "_Low", Gu.transposed() @ Gl), (n + "_Foot", Gl.transposed() @ Gf)):
                    out.setdefault(bn, []).append((t, tuple(math.degrees(q) for q in M.to_euler("XYZ"))))
        if over[0] > 1.02: print("CHAN VOI QUA TAM", self.name, name, over)
        self.clip(name, sec, out, loop)

    def moves(self, stride=.42, lift=.26, attack="gore", drop=.7, headlow=26, tail=1.0, splay=.3, wside=8):
        s1 = lambda t, ph=0: math.sin(2 * pi * (t + ph))
        tl = lambda t, k=1, ph=0, up=0: {"Tail%d" % (i + 1): (up + 2.5 * k * s1(2 * t, ph - .08 * i), 0, 7 * k * tail * s1(t, ph - .1 * i)) for i in range(3)}
        self.act("Idle", 2.4, lambda t: {"Hips": ((.6 * s1(t), 0, 0), (0, 0, -.025 - .022 * s1(t))), "Spine": (-.8 * s1(t), 0, 0), "Chest": (-1.0 * s1(t, -.05), 0, 0), "Neck": (1.5 * s1(t, -.12), 0, 1.5 * s1(t, .2)),
            "Head": (1.5 * s1(t, -.2), 1.5 * s1(t, .1), 2 * s1(t, .15)), "Jaw": (2 + 2 * s1(t, -.25), 0, 0), **tl(t)})

        def walk(t):
            o = {}
            for n, ph in (("FL", 0), ("BR", .04), ("FR", .5), ("BL", .54)):
                u, D = (t + ph) % 1, .60
                if u < D: o[n] = (0, stride * (2 * u / D - 1), 0, 0)
                else:
                    v = (u - D) / (1 - D); w = v * v * (3 - 2 * v)
                    o[n] = (0, stride * (1 - 2 * w), lift * math.sin(pi * v), 16 * math.sin(2 * pi * v))
            return o
        self.act("Walk", 1.2, lambda t: {"Hips": ((.8 * s1(2 * t), 2.6 * s1(t, .05), 2.5 * s1(t, .2)), (.05 * s1(t, .05), 0, -.075 + .03 * s1(2 * t, .1))), "Spine": (0, -1.5 * s1(t, .05), -2.5 * s1(t, .2)), "Chest": (-1.2 * s1(2 * t, .1), -1.5 * s1(t, .05), -2 * s1(t, .2)),
            "Neck": (3 + 2 * s1(2 * t, .2), 0, 2 * s1(t, .2)), "Head": (2 * s1(2 * t, .1), 1.5 * s1(t), 1.5 * s1(t, .2)), "Jaw": (3, 0, 0), **tl(t, 1.3)}, walk)

        def run(t):
            o = {}
            for n, ph in (("FL", 0), ("FR", .10), ("BL", .48), ("BR", .58)):
                u, D, S = (t + ph) % 1, .42, stride * 1.12
                if u < D: o[n] = (0, S * (2 * u / D - 1), 0, 0)
                else:
                    v = (u - D) / (1 - D); w = v * v * (3 - 2 * v)
                    o[n] = (0, S * (1 - 2 * w), lift * 1.35 * math.sin(pi * v), 26 * math.sin(2 * pi * v))
            return o
        self.act("Charge", .6, lambda t: {"Hips": ((4 + 4.5 * s1(t, .12), 0, 0), (0, 0, -.10 + .05 * s1(2 * t, .1))), "Spine": (-1.5 * s1(t, .05), 0, 0), "Chest": (1 - 2 * s1(t), 0, 0),
            "Neck": (headlow * .55 - 3 * s1(t, .1), 0, 0), "Head": (headlow * .45 - 3 * s1(t), 0, 0), "Jaw": (8, 0, 0), **tl(t, .8, 0, -14)}, run)

        e = ease
        if attack == "gore":  # cui dau lay da roi hat nga len, chan truoc dam tai cho
            def body(t):
                p = e(t, [(0, 0), (.28, 1), (.36, 1), (.45, 0), (1, 0)]); q = e(t, [(.36, 0), (.46, 1), (.56, .85), (1, 0)])
                return {"Hips": ((5 * p - 3 * q, 3 * p, 4 * p - 5 * q), (0, .20 * p - .26 * q, -.10 * p - .07 * q)), "Spine": (2 * p - 1 * q, 0, 2 * p - 3 * q), "Chest": (3 * p - 2 * q, 3 * p - 3 * q, 3 * p - 5 * q),
                    "Neck": (16 * p - 20 * q, 0, 9 * p - 13 * q), "Head": (14 * p - 18 * q, 9 * p - 12 * q, 8 * p - 12 * q), "Jaw": (4 * p + 16 * q, 0, 0), "Tail1": (-14 * p + 10 * q, 0, 0), "Tail2": (-10 * p + 10 * q, 0, 0), "Tail3": (-8 * p + 8 * q, 0, 0)}
            def feet(t):
                a = e(t, [(.05, 0), (.22, 1), (.34, 1), (.44, 0), (1, 0)]); y = e(t, [(.05, 0), (.25, .12), (.45, -.30), (.68, -.30), (.9, 0), (1, 0)]); b = e(t, [(.68, 0), (.79, .14), (.9, 0)])
                return {"FL": (0, y, .30 * a + b, -14 * a)}
            self.act("Attack", 1.3, body, feet, False)
        else:  # chom hai chan truoc len roi dam xuong
            k = 1.0 if attack == "stomp" else 1.35
            def body(t):
                p = e(t, [(0, 0), (.12, -.25), (.32, 1), (.37, 1), (.45, -.22), (.56, -.12), (1, 0)])
                return {"Hips": ((-15 * k * p, 0, 0), (0, .16 * p, -.05 * abs(p) - (.10 * -p if p < 0 else 0))), "Spine": (-3 * k * p, 0, 0), "Chest": (-4 * k * p, 0, 0), "Neck": (4 * p + (30 * -p if p < 0 else 0), 0, 0), "Head": (-8 * p, 0, 0),
                    "Jaw": (4 + 20 * max(0, e(t, [(.1, 0), (.3, 1), (.55, .9), (.8, 0), (1, 0)])) - 4 * e(t, [(0, 1), (.1, 0), (.9, 0), (1, 1)]), 0, 0), "Tail1": (8 * p, 0, 0), "Tail2": (10 * p, 0, 0), "Tail3": (8 * p, 0, 0)}
            def feet(t):
                a = e(t, [(.08, 0), (.32, 1), (.37, 1), (.45, 0), (1, 0)]); y = e(t, [(.08, 0), (.32, -.18), (.45, -.24), (.7, -.24), (.92, 0), (1, 0)])
                b = lambda q: .12 * math.sin(pi * min(1, max(0, (t - q) / .11)))
                return {"FL": (.05 * a, y if t < .7 else -.24 * (1 - e(t, [(.7, 0), (.81, 1)])), .86 * k * a + b(.7), 24 * a), "FR": (-.05 * a, y if t < .8 else -.24 * (1 - e(t, [(.8, 0), (.91, 1)])), .86 * k * a + b(.8), 24 * a)}
            self.act("Attack", 1.4, body, feet, False)

        def sbody(t):
            a = e(t, [(0, 0), (.14, 1), (.75, .8), (1, 0)]); w = a * math.sin(2 * pi * 3 * t); h = e(t, [(0, 0), (.12, 1), (.3, 0), (1, 0)])
            return {"Hips": ((-5 * h + 4 * a, 5 * w * .7, 2 * w), (.07 * w, .22 * h + .05 * a, -.14 * a)), "Spine": (0, -1.5 * w, 0), "Chest": (3 * a, 2 * w, 2 * w), "Neck": (12 * a - 22 * h, 0, 9 * w), "Head": (7 * a - 10 * h, 13 * w, 9 * w), "Jaw": (12 * a, 0, 0),
                "Tail1": (0, 0, -8 * w), "Tail2": (0, 0, -10 * w), "Tail3": (0, 0, -10 * w)}
        def sfeet(t):
            a = e(t, [(0, 0), (.12, 1), (.82, 1), (.96, 0), (1, 0)]); up = lambda q, d: .13 * math.sin(pi * min(1, max(0, (t - q) / d)))
            return {"FL": (.16 * a, .14 * a, up(0, .12) + up(.82, .14)), "FR": (-.16 * a, -.12 * a, up(0, .12) + up(.82, .14))}
        self.act("Stagger", 1.4, sbody, sfeet, False)

        def dbody(t):
            a = e(t, [(0, 0), (.14, .0), (.42, .72), (.62, 1), (.70, .94), (.78, 1), (1, 1)]); r = e(t, [(0, 0), (.12, 1), (.35, 0), (1, 0)]); f = e(t, [(.3, 0), (.68, 1), (.76, .9), (.85, 1), (1, 1)])
            return {"Hips": ((-2.5 * r + 2 * a, wside * f, 3 * f), (.08 * f, .1 * r, -drop * a - .06 * r)), "Spine": (0, 0, 2 * f), "Chest": (6 * e(t, [(.1, 0), (.4, 1), (.7, 0), (1, 0)]), 0, 2 * f), "Neck": (-18 * r + headlow * .62 * f, 0, 7 * f), "Head": (-6 * r - headlow * .1 * f, 9 * f, 8 * f),
                "Jaw": (10 * r + 7 * f, 0, 0), "Tail1": (9 * f, 0, -8 * f), "Tail2": (0, 0, -12 * f), "Tail3": (0, 0, -12 * f)}
        def dfeet(t):
            a = e(t, [(.12, 0), (.5, 1), (1, 1)]); u = .1 * math.sin(pi * min(1, max(0, (t - .12) / .38)))
            return {n: (s * splay * a, d * a, u, 0, s * z * a) for n, s, d, z in (("FL", 1, -.42, 14), ("FR", -1, -.36, -4), ("BL", 1, .30, 18), ("BR", -1, .34, 6))}
        self.act("Defeat", 1.8, dbody, dfeet, False)

    def eye(self, s, c, r, n, white, iris, pupil="#1a0d0a", ri=.62, glow=0, look=(0, 0), lid=None, tilt=18, low=.55):
        # mat: trong + trong den ghep bang dia mong, n = huong nhin
        c = Vector(c); n = Vector(n).normalized(); R = frame(n)
        if lid:  # mi tren xech vao trong (mat du) + mi duoi
            Q = R @ Matrix.Rotation(math.radians(s * tilt), 3, "Z")
            self.ball(c + Q @ Vector((0, r * .82, 0)), (r * 1.6, r * .60, r * .98), lid, 10, 6, M=Q)
            Q = R @ Matrix.Rotation(math.radians(s * tilt * .4), 3, "Z")
            self.ball(c + Q @ Vector((0, -r * (.62 + low), 0)), (r * 1.5, r * .5, r * .80), lid, 10, 5, M=Q)
        self.ball(c, (r * 1.25, r, r * .55), white, 10, 6, M=R, glow=glow * .3 if glow else 0)
        o = c + R @ Vector((look[0] * r, look[1] * r, 0))
        self.ball(o + n * r * .36, (r * ri, r * ri, r * .26), iris, 10, 5, M=R, glow=glow)
        if pupil:
            self.ball(o + n * r * .52, (r * ri * .5, r * ri * .55, r * .15), pupil, 8, 4, M=R)
            self.ball(o + n * r * .64 + R @ Vector((-.16 * r, .18 * r, 0)), r * .10, "#fff3d8", 6, 4)


def mir(s, P):
    return [(s * x, y, z) for x, y, z in P]


STONE, STONE2, TAN, SKIN = "#4c4550", "#5d555f", "#cda273", "#85492f"


@reg
def boss_gum():
    p = Beast("boss_gum", edge=.02)
    F, B = (1.22, -.55, 1.45, .17, .85, .30), (1.0, 1.25, 1.40, -.17, .85, .30)
    p.face = (0, -1.6, 2.15)
    p.rig4(F, B, [(0, 1.95, 1.75), (0, 2.12, 1.35), (0, 2.18, .95), (0, 2.18, .3)], (0, -.75, 2.0), (0, -1.05, 2.05), (0, -1.15, 1.72), (0, 1.25, 1.75), (0, -.7, 1.8))
    g = random.Random(5)
    # than da nau; giua lung la lop khe phat teal nam duoi giap
    p.on("Hips", "Spine", "Chest")
    p.loft([(-1.12, 1.62, .55, .5, .5), (-.85, 1.72, .95, .85, .82), (-.2, 1.80, 1.18, 1.0, .98), (.6, 1.82, 1.18, 1.0, .95), (1.3, 1.74, 1.10, .92, .84), (1.85, 1.66, .78, .66, .6), (2.05, 1.66, .4, .36, .34)],
           lambda c, n, s: mix(SKIN, "#b98a5a", .75 if n.z < -.35 or (n.y < -.5 and c.z < 1.6) else 0), seg=16, glow=NC)
    p.loft([(-.45, 1.95, .9, .86, .1), (-.2, 1.95, 1.05, .98, .1), (.6, 1.95, 1.06, 1.0, .1), (1.3, 1.9, .96, .88, .1), (1.75, 1.85, .7, .62, .1)], "#0c6660", seg=14, glow=.4)
    # bung: 5 tam da vang
    for i, (y, w, z) in enumerate(((-.75, .8, .88), (-.3, 1.0, .82), (.18, 1.1, .82), (.66, 1.0, .85), (1.1, .8, .93))):
        p.on("Chest" if i < 2 else "Spine" if i < 3 else "Hips")
        p.slab((0, y, z), (0, -.12, -1), [(0, -.36), (w / 2, -.12), (w / 2 * .9, .26), (-w / 2 * .9, .26), (-w / 2, -.12)], .10, "#c39a63", up=(0, 1, 0), edge=.4, bev=.02)
    # ---- giap lung ----
    E = ((0, .35, 1.95), (1.18, 1.55, 1.08))
    for i, (az, el, w, h, b) in enumerate(((-30, 48, .95, .85, "Chest"), (-150, 48, .95, .85, "Chest"), (5, 50, .85, .85, "Spine"), (175, 50, .85, .85, "Spine"), (42, 46, .85, .85, "Hips"), (138, 46, .85, .85, "Hips"),
            (90, 72, 1.0, .85, "Spine"), (-90, 74, .95, .95, "Chest"), (90, 14, .9, .62, "Hips"), (62, 20, .75, .72, "Hips"), (118, 20, .75, .72, "Hips"), (-62, 46, .8, .85, "Chest"), (-118, 46, .8, .85, "Chest"), (4, 14, 1.0, .85, "Spine"), (176, 14, 1.0, .85, "Spine"), (30, 12, .7, .7, "Hips"), (150, 12, .7, .7, "Hips"))):
        c, n = p.on_e(E, az, el); p.on(b)
        p.slab(c, n, chop(w, h, .26, i), .26, STONE if i % 2 else STONE2, bulge=.05, roll=g.uniform(-.12, .12), dec=None)
    p.on("Hips")
    c, n = p.on_e(E, 90, 42)
    p.slab(c, n, [(-.62, .30), (-.62, -.12), (0, -.58), (.62, -.12), (.62, .30), (.3, .5), (-.3, .5)], .30, STONE2, bulge=.05)
    c = c + n * .17
    c, R = p.slab(c, n, DIA(.80), .13, TAN, ins=.9, edge=.7, dec="bkeyb", ds=.92, bev=.02)
    # ---- giap vai (truoc) + giap hong (sau) ----
    for s in (1, -1):
        for front in (1, 0):
            p.on("Chest" if front else "Hips")
            E = ((s * 1.42, -.42, 1.78), (.56, .74, .78)) if front else ((s * 1.18, 1.22, 1.62), (.50, .62, .66))
            k = 1.0 if front else .82
            p.ball(E[0], tuple(q * .93 for q in E[1]), "#2d282f", 10, 7)
            T = [(-88, 40, .62, .60), (-38, 52, .86, .62), (22, 52, .84, .66), (75, 42, .7, .66), (-78, -8, .6, .56), (30, 6, .72, .72), (78, 2, .66, .7), (-30, -40, .82, .44), (32, -42, .78, .46)]
            for i, (az, el, w, h) in enumerate(T):
                c, n = p.on_e(E, az if s > 0 else 180 - az, el)
                p.slab(c, n, chop(w * k, h * k, .24, i + 20 * front), .22 * k, STONE if (i + front) % 2 else STONE2, bulge=.03, roll=s * g.uniform(-.1, .14))
            c, n = p.on_e(E, -30 if s > 0 else 210, 8)
            p.den = 1.5
            t, R = p.slab(c + n * .04, n, chop(.80 * k, .74 * k, .10, 3), .26 * k, "#443d48", roll=s * .16, dec="btealkey_glow", ds=.86, edge=.45)
            p.den = 1
            c, n = p.on_e(E, -8 if s > 0 else 188, 74); p.moss2(c + n * .13, .50 * k, 3 + front, n, 7)
            c, n = p.on_e(E, 0 if s > 0 else 180, -34); p.moss2(c + n * .12, .24 * k, 8 + front, n, 4)
        p.on("Chest")
        p.flower((s * 1.28, -.72, 2.68), .19, (s * .3, -.7, .7), .3)
    # reu + chum la tren lung
    p.on("Chest")
    p.moss2((0, -.62, 3.02), .46, 4, (0, -.35, 1), 8)
    for d, L, e0, e1, W in ((180, 1.05, 48, -12, .34), (150, .95, 66, 5, .32), (118, .85, 76, 30, .32), (75, .85, 78, 35, .34), (30, .9, 62, 5, .32), (0, .8, 45, -5, .3), (250, .6, 80, 50, .28)):
        p.frond((0, -.35, 2.95), L, W, d, e0, e1, "#a9cf33" if d in (75, 250) else "#5fa52c", "#2c7a33")
    p.flower((-.52, -.95, 3.02), .23, (-.25, -.85, .45), .1)
    p.on("Hips"); p.moss2((0, 1.05, 2.98), .50, 6, (0, .4, 1), 7)
    for s in (1, -1): p.flower((s * .62, 1.25, 2.80), .17, (s * .3, .8, .6), .5)
    # vay la + long nga sau hong
    for i, (x, L, W, ca, cb) in enumerate(((-1.0, .95, .50, "#e3c08c", "#b98a55"), (1.0, .95, .50, "#e3c08c", "#b98a55"), (-.66, 1.05, .56, "#4f8a44", "#2b5a38"), (.66, 1.05, .56, "#4f8a44", "#2b5a38"), (-.30, 1.15, .56, "#5a9448", "#2b5a38"), (.30, 1.15, .56, "#5a9448", "#2b5a38"))):
        p.leaf((x * .95, 1.86 - abs(x) * .22, 2.08), math.radians(90 - x * 38), L, W, -38, -84, ca, cb, fold=.25)
    # duoi
    p.on("Hips", "Tail1", "Tail2")
    p.horn([(0, 1.85, 1.85), (0, 2.08, 1.55), (0, 2.18, 1.2), (0, 2.18, .98)], [.24, .17, .13, .12], SKIN, n=8, glow=NC)
    p.on("Tail2")
    for z, r in ((1.12, .17), (1.0, .18)): p.ball((0, 2.18, z), (r, r, .075), TAN, 9, 4)
    p.on("Tail3")
    for i in range(6): p.leaf((0, 2.18, .98), i * pi / 3 + .3, .74, .30, -52, -100, "#6fb038", "#2c7a33", fold=.25)
    # ---- chan ----
    for n, (hp, kn, an, par) in p.legs.items():
        s, fr = (1 if hp.x > 0 else -1), n[0] == "F"
        x, y = an.x, an.y
        p.on(par, n + "_Up", n + "_Low")
        k = 1 if fr else .95
        p.loft([(.30, y, .40 * k, .40 * k, .40 * k, x), (.62, y, .45 * k, .45 * k, .45 * k, x), (.95, y, .50 * k, .52 * k, .52 * k, x), (1.3, y, .52 * k, .60 * k, .60 * k, x * .97), (1.65, y, .42 * k, .50 * k, .50 * k, x * .9)], SKIN, seg=12, axis="z", glow=NC)
        p.on(n + "_Low")
        # vong da quan co chan: 6 khoi + bia xoan oc
        for i in range(6):
            a = math.radians(-90 + 60 * i); d = Vector((math.cos(a), math.sin(a), 0))
            p.slab(Vector((x, y, .64)) + d * .46 * k, d + Vector((0, 0, .15)), [(-.28 * k, -.13), (.28 * k, -.14), (.28 * k, .12), (-.28 * k, .14)], .15, TAN, edge=.6, bev=.02)
        p.on(n + "_Foot")
        p.ball((x, y, .36), (.47 * k, .47 * k, .16), STONE, 12, 5)
        p.on(n + "_Low")
        a = math.radians(-90 + s * 12) if fr else math.radians(-90 + s * 30)
        d = Vector((math.cos(a), math.sin(a), .10))
        p.den = 1.5; p.slab(Vector((x, y, .74)) + d * .50 * k, d, DIA(.60), .16, TAN, edge=.6, dec="bkeyb", ds=.9, bev=.02); p.den = 1
        p.on(n + "_Foot")
        p.ball((x, y - .02, .16), (.50 * k, .50 * k, .24), STONE, 12, 6, zmin=.015, glow=NC)
        for i, a in enumerate((-60, -20, 20, 60)):
            a = math.radians(-90 + a * .95); r = .155 if i in (1, 2) else .145
            p.ball((x + math.cos(a) * .43 * k, y + math.sin(a) * .45 * k, .16), (r, .19, .20), "#d8b283", 8, 5, zmin=.0, M=Matrix.Rotation(a + pi / 2, 3, "Z"))
        for i in range(3):
            a = math.radians(40 + 50 * i)
            p.ball((x + math.cos(a) * .40, y + math.sin(a) * .40, .10), (.15, .15, .14), "#c49c6c", 6, 4, zmin=0)
    # ---- nguc: co, la, bua ngoc ----
    p.on("Chest", "Neck", "Head")
    p.loft([(-.55, 1.85, .80, .80, .72), (-.85, 1.95, .74, .74, .66), (-1.15, 2.02, .66, .62, .58)], "#5f3626", seg=12, glow=NC)
    p.on("Chest")
    for i, x in enumerate((-.72, -.48, -.25, .25, .48, .72)):
        p.leaf((x, -1.02 + abs(x) * .22, 1.62 - abs(x) * .1), math.radians(-90 + x * 50), .62, .28, -30, -86, "#66803f", "#35552f", fold=.25)
    n = Vector((0, -1, -.12)); c = Vector((0, -1.24, 1.08))
    p.slab(c, n, DIA(.86, .92), .16, TAN, ins=.88, edge=.7, bev=.02)
    p.slab(c + n * .10, n, DIA(.62, .66), .06, "#3b3a40", edge=.3, bev=.012)
    p.slab(c + n * .15, n, DIA(.44, .48), .12, lambda q, m, t: mix("#0fa593", "#3fe6cc", .5 + .5 * m.z), ins=.55, glow=.6, edge=.3, bev=.012)
    # ---- dau ----
    p.den = 1.7
    p.on("Head")
    skin = lambda c, n, s: mix(mix("#8b4e33", "#a9643f", max(0, min(1, (-1.15 - c.y) * 1.2))), "#5f3626", .55 * max(0, -n.z))
    p.loft([(-.80, 2.02, .50, .50, .42), (-1.0, 2.06, .72, .62, .46), (-1.25, 2.08, .78, .62, .48), (-1.46, 2.04, .74, .48, .46), (-1.60, 1.99, .66, .17, .38), (-1.80, 1.93, .48, .22, .28), (-2.02, 1.93, .36, .27, .24)], skin, seg=18, pw=2.2, glow=NC)
    # ma + go ma
    for s in (1, -1):
        p.ball((s * .50, -1.55, 1.82), (.27, .30, .22), "#96573a", 10, 6)
        p.ball((s * .40, -1.70, 1.78), (.20, .24, .17), "#9c5a3b", 8, 6)
    # mui
    p.loft([(-1.95, 1.94, .33, .25, .24), (-2.05, 1.94, .40, .29, .27), (-2.20, 1.95, .41, .30, .28), (-2.27, 1.95, .36, .25, .23)], lambda c, n, s: mix("#b2604a", "#c97a5e", .5 + .5 * n.z), seg=16, pw=2.6)
    for s in (1, -1):
        M = Matrix.Rotation(s * .35, 3, "Y")
        p.ball((s * .165, -2.265, 1.95), (.105, .035, .135), "#cf8467", 10, 5, M=M)
        p.ball((s * .160, -2.285, 1.945), (.074, .035, .102), "#3a1812", 10, 5, M=M)
    # mat, long may
    for s in (1, -1):
        p.ball((s * .335, -1.50, 2.225), (.24, .13, .17), "#5a2f20", 10, 6)
        p.eye(s, (s * .335, -1.585, 2.215), .14, (s * .22, -1, -.03), "#f4e3c8", "#c43d12", glow=.35, ri=.72, look=(-s * .25, -.05), lid="#6d3a26", low=.5)
        p.H(mir(s, [(.05, -1.80, 2.28), (.07, -1.66, 2.17), (.08, -1.70, 2.42), (.30, -1.80, 2.31), (.34, -1.74, 2.52), (.58, -1.64, 2.42), (.60, -1.56, 2.60), (.70, -1.42, 2.42), (.30, -1.40, 2.34), (.5, -1.3, 2.5), (.1, -1.4, 2.4)]), "#453e48", bev=.02, edge=.7)
        # tai
        p.H(mir(s, [(.52, -1.12, 2.35), (.60, -1.02, 2.62), (.48, -.95, 2.5), (.80, -1.18, 2.40), (.88, -1.05, 2.80), (1.0, -1.16, 2.50), (1.13, -1.18, 2.84)]), "#94573a", bev=.02, edge=.4)
        p.H(mir(s, [(.62, -1.18, 2.42), (.68, -1.14, 2.62), (.82, -1.245, 2.46), (.88, -1.15, 2.74), (.98, -1.23, 2.56), (1.07, -1.20, 2.79)]), "#c97a5c", bev=.01, edge=0)
        # nga: cuon ngang ra roi vong len
        q = lambda c, n, t: mix("#c99a5c", "#f3dcae", min(1, t[0] * 1.5 + .12)) 
        p.horn(mir(s, [(.34, -1.72, 1.72), (.62, -1.90, 1.60), (.98, -1.98, 1.68), (1.20, -1.90, 1.98), (1.14, -1.82, 2.30), (.92, -1.80, 2.52)]), [.17, .235, .235, .19, .125, .012], q, seg=10, n=13, dec=[("btusk", lambda c, n, t: t)])
        # long gay / la canh ma
        p.leaf((s * .62, -1.20, 1.98), math.radians(-90 + s * 78), .50, .22, 15, -40, "#5d8a3c", "#39572c", fold=.25)
        p.leaf((s * .58, -1.24, 1.72), math.radians(-90 + s * 70), .46, .22, -10, -70, "#5d8a3c", "#39572c", fold=.25)
    # mao da 3 (5) canh
    for x, w, h, y, t in ((0, .24, .78, -1.52, 0), (.28, .19, .50, -1.45, .28), (-.28, .19, .50, -1.45, -.28), (.46, .15, .34, -1.36, .5), (-.46, .15, .34, -1.36, -.5)):
        b, u, sd = Vector((x, y, 2.42)), Vector((t * .9, .30, 1)).normalized(), Vector((1, 0, -t * .9)).normalized()
        f = Vector((0, -1, .3)).normalized()
        p.H([b - sd * w * .6, b + sd * w * .6, b + f * .10, b + u * h * .5 - sd * w, b + u * h * .5 + sd * w, b + u * h * .42 + f * .17, b + u * h * .5 - f * .16, b + u * h, b - f * .2], "#4a434e" if x else "#57505a", bev=.018, edge=.8, fl=4)
    for s in (1, -1): p.leaf((s * .14, -1.50, 2.5), math.radians(-90 + s * 60), .42, .16, 78, 60, "#6f9a35", "#41602a", fold=.2)
    # ham duoi + rau
    p.on("Jaw")
    p.loft([(-1.10, 1.66, .42, .16, .20), (-1.40, 1.64, .46, .14, .22), (-1.70, 1.64, .40, .13, .22), (-1.92, 1.66, .28, .11, .15)], lambda c, n, s: mix("#8a4a32", "#6b3626", .5 - .5 * n.z), seg=14, glow=NC)
    p.H([(-.24, -1.86, 1.52), (.24, -1.86, 1.52), (-.30, -1.45, 1.50), (.30, -1.45, 1.50), (0, -1.94, 1.50), (-.13, -1.74, 1.30), (.13, -1.74, 1.30), (0, -1.70, 1.17), (0, -1.5, 1.36)], "#6b3424", bev=.02, edge=.3)
    p.den = 1
    p.moves(stride=.40, attack="gore", drop=.62)
    return p


def paw(p, n, k, col, claw, cn=4, cr=.15, ch=.22, spread=62, z=.24, tip=0):
    # ban chan: khoi tron + mong; tip > 0 = mong nhon dai
    hp, kn, an, par = p.legs[n]
    x, y = an.x, an.y
    p.on(n + "_Foot")
    p.ball((x, y - .02, z * .75), (.50 * k, .52 * k, z * 1.15), col, 12, 6, zmin=.012, glow=NC)
    for i in range(cn):
        a = math.radians(-90 + spread * (2 * i / (cn - 1) - 1))
        d = Vector((math.cos(a), math.sin(a), 0))
        o = Vector((x, y, 0)) + d * .45 * k
        if tip:
            t = Vector((-d.y, d.x, 0))
            p.H([o - d * .10 + t * cr + Vector((0, 0, .03)), o - d * .10 - t * cr + Vector((0, 0, .03)), o - d * .06 + Vector((0, 0, ch * 1.55)), o + t * cr * .95 + Vector((0, 0, ch)), o - t * cr * .95 + Vector((0, 0, ch)), o + d * .10 + Vector((0, 0, ch * 1.45)),
                 o + d * tip * .75 + t * cr * .55 + Vector((0, 0, .0)), o + d * tip * .75 - t * cr * .55, o + d * tip, o + d * tip * .8 + Vector((0, 0, ch * .62))], claw, bev=0, edge=.5, fl=9, var=.05)
        else:
            p.ball(o + Vector((0, 0, ch * .8)), (cr, cr * 1.2, ch), claw, 7, 5, zmin=0, M=Matrix.Rotation(a + pi / 2, 3, "Z"))


def on_r(E, ph, ps):  # diem tren mai vom: ph = nghieng quanh truc Y (0 = dinh), ps = truoc (-) / sau (+)
    a, b = math.radians(ph), math.radians(ps)
    d = Vector((math.sin(a) * math.cos(b), math.sin(b), math.cos(a) * math.cos(b)))
    c, r = Vector(E[0]), Vector(E[1])
    return c + Vector([d[i] * r[i] for i in range(3)]), Vector([d[i] / r[i] for i in range(3)]).normalized()


@reg
def boss_hoa_gam():
    p = Beast("boss_hoa_gam", edge=.02)
    DK, DK2, RED, TANB, IV = "#453d45", "#544a50", "#93452a", "#cf9145", "#e8cb9a"
    F, B = (1.24, -.72, 1.42, .16, .84, .30), (1.12, 1.18, 1.35, -.16, .82, .30)
    p.face = (0, -1.7, 1.85)
    p.rig4(F, B, [(0, 1.45, 1.55), (0, 1.95, 1.25), (0, 2.40, .88), (0, 2.85, .5)], (0, -.95, 1.75), (0, -1.25, 1.80), (0, -1.35, 1.50), (0, 1.15, 1.6), (0, -.8, 1.65))
    g = random.Random(7)
    lava = lambda c, n, s: mix("#ffb024", "#f0641a", min(1, s[0] * 2.4)) if s[0] < .42 else mix("#f0641a", "#7d2a1e", min(1, (s[0] - .42) * 2.4))
    # than + bung
    p.on("Hips", "Spine", "Chest")
    p.loft([(-1.15, 1.35, .60, .55, .62), (-.85, 1.40, 1.0, .8, .78), (0, 1.40, 1.30, .8, .82), (.9, 1.38, 1.22, .8, .76), (1.4, 1.38, .8, .6, .6), (1.6, 1.38, .4, .35, .35)], lambda c, n, s: mix(RED, "#c07a3a", .8 if n.z < -.3 else 0), seg=16, glow=NC)
    # loi dung nham duoi giap
    E = ((0, .22, 1.62), (1.62, 1.42, 1.50))
    p.on("Spine")
    p.ball(E[0], tuple(q * .97 for q in E[1]), "#c9480c", 16, 10, zmin=1.35, glow=.5)
    bon = lambda y: "Chest" if y < -.25 else "Spine" if y < .55 else "Hips"
    # o da bazan giua cac gan
    for i, ph in enumerate((14, 40, 64)):
        for j, ps in enumerate((-52, -25, 2, 29, 55)):
            for s in (1, -1):
                c, n = on_r(E, s * ph, ps); p.on(bon(c.y))
                p.slab(c, n, chop((.70, .68, .62)[i] * math.cos(math.radians(ps)) ** .7 + .06, .70, .13, i * 7 + j + 40 * (s > 0), .03), .22, DK if (i + j) % 2 else DK2, up=(0, 1, 0), ins=.88, bulge=.02, edge=.8)
    # 5 gan dung nham: dau truoc nhon ruc, sau day do nau
    for ph, a, b, r in ((0, -66, 48, .235), (27, -56, 38, .215), (-27, -56, 38, .215), (52, -46, 30, .19), (-52, -46, 30, .19)):
        P, Rr = [], []
        for t, up, q in ((0, .08, .12), (.18, .13, .42), (.42, .22, .78), (.68, .32, 1), (.88, .26, .92), (1, .06, .55)):
            c, n = on_r(E, ph, a + (b - a) * t); P.append(c + n * up); Rr.append(r * q)
        p.on("Chest", "Spine", "Hips")
        p.den = 1.3; p.tube(P, Rr, lava, seg=6, n=11, up=tuple(on_r(E, ph, 0)[1]), glow=.62, edge=0, var=.10, flat=True); p.den = 1
    # vien duoi: tam lon co hoa van + hang rem
    E2 = ((0, .20, 1.72), (1.72, 1.50, .95))
    for s in (1, -1):
        for i, (az, el, w, h, dec) in enumerate(((-42, 12, .98, .92, 1), (4, 10, .90, .86, 1), (47, 12, .95, .86, 1))):
            c, n = p.on_e(E2, az if s > 0 else 180 - az, el); p.on(bon(c.y)); p.den = 1.5
            p.slab(c, n + Vector((0, 0, .12)), chop(w, h, .22, i, .02), .30, DK, roll=s * .10, dec="blavakey_glow", ds=.92, edge=.8); p.den = 1
        for az in (-20, 27):  # chen khe
            c, n = p.on_e(E2, az if s > 0 else 180 - az, 4); p.on(bon(c.y)); p.slab(c - n * .10, n, [(-.30, -.55), (.30, -.55), (.30, .45), (-.30, .45)], .16, DK2, edge=.6)
        for i, (az, el, w, h) in enumerate(((-64, -10, .55, .5), (-32, -24, .74, .50), (2, -24, .74, .50), (36, -24, .74, .50), (68, -12, .6, .5))):
            c, n = p.on_e(E2, az if s > 0 else 180 - az, el); p.on(bon(c.y))
            p.slab(c, n, chop(w, h, .28, i + 9, .03), .26, DK2 if i % 2 else DK, bulge=.03, edge=.8)
    p.on("Hips")
    c, n = p.on_e(E2, 90, 22); p.slab(c, n, [(-.62, .1), (0, -.35), (.62, .1), (.5, .42), (0, .55), (-.5, .42)], .32, DK2, edge=.8, bulge=.05)
    p.on("Chest")
    c, n = p.on_e(E2, -90, 40); p.slab(c, n, chop(1.0, .8, .25, 2), .28, DK, edge=.8)
    # duoi: 5 dot giap + bung vang
    S = [(1.40, 1.55, .66, .56), (1.78, 1.36, .60, .50), (2.12, 1.10, .52, .44), (2.44, .84, .43, .37), (2.72, .60, .33, .30)]
    p.on("Hips", "Tail1", "Tail2", "Tail3")
    p.horn([(0, 1.2, 1.5), (0, 1.75, 1.28), (0, 2.25, .92), (0, 2.75, .52)], [.52, .46, .34, .2], "#c07a3a", seg=10, n=8, glow=NC)
    for i, (y, z, w, h) in enumerate(S):
        p.on(("Hips", "Tail1", "Tail2", "Tail2", "Tail3")[i])
        d = Vector((0, .80, -.60)) if i else Vector((0, .9, -.35)); u = Vector((0, -d.z, d.y)); X = Vector((1, 0, 0)); o = Vector((0, y, z))
        P = []
        for q, k, v in ((-.24, .82, 0), (.10, 1.0, .03), (.30, .90, .02)):
            for a in (-25, 12, 50, 90, 130, 168, 205):
                a = math.radians(a); P.append(o + d * (q + (.10 if abs(math.cos(a)) < .1 else 0)) + X * math.cos(a) * w * k + u * math.sin(a) * h * k)
        t = o + d * .1 + u * h; p.den = 1.3
        p.H(P, DK if i % 2 else DK2, edge=.8, fl=6, glow=NC, dec=[p.dec("bchev_glow", t, u + d * .25, w * 1.05, up=-d, lim=.6)] if i in (1, 2) else [p.dec("blavakey2_glow", t, u + d * .2, w * 1.5, up=-d, lim=.6)] if i == 3 else ()); p.den = 1
    p.on("Tail3")
    p.H([(x * k, 2.80 + q * .8 + z * .6, .55 - q * .55 + z * .8) for q, k in ((0, 1), (.28, .85)) for x, z in ((-.30, 0), (.30, 0), (-.2, .24), (.2, .24), (0, -.18))] + [(0, 3.34, .20)], DK, edge=.8, glow=NC)
    # chan: dui vay do nau, co chan da
    for n, (hp, kn, an, par) in p.legs.items():
        s, fr = (1 if hp.x > 0 else -1), n[0] == "F"; k = 1.05 if fr else .92; x, y = an.x, an.y
        p.on(par, n + "_Up", n + "_Low")
        p.loft([(.25, y, .42 * k, .42 * k, .42 * k, x), (.6, y, .47 * k, .47 * k, .47 * k, x), (.95, y, .52 * k, .54 * k, .54 * k, x), (1.3, y, .52 * k, .58 * k, .58 * k, x * .96), (1.6, y, .4 * k, .48 * k, .48 * k, x * .88)], "#7d3a24", seg=12, axis="z", glow=NC)
        a0 = -90 + s * 20
        for r, (z, m, col, b, w, h) in enumerate(((1.22, 5, RED, "_Up", .72, .56), (.95, 5, "#a35032", "_Up", .72, .52), (.60, 6, DK2, "_Low", .58, .48), (.36, 6, DK, "_Low", .58, .36))):
            p.on(n + b)
            for i in range(m):
                a = math.radians(a0 + (i + .5 * (r % 2)) * 360 / m); d = Vector((math.cos(a), math.sin(a), 0))
                if r < 2 and d.x * s < -.8: continue
                q = Vector((x * (.97 if r == 0 else 1), y, z)) + d * (.52, .53, .47, .46)[r] * k
                p.slab(q, d + Vector((0, 0, .18)), [(-w * .5, h * .25), (-w * .36, -h * .3), (0, -h * .56), (w * .36, -h * .3), (w * .5, h * .25), (0, h * .45)], .13, col, ins=.78, bulge=.03 * (r % 2), bev=(.018, 0)[r % 2], edge=.45, var=.14)
        paw(p, n, k, "#3c353c", IV, 4 if fr else 4, .155 * k, .235, 58)
    # nguc: yem vang chong tang
    p.on("Chest")
    for i, (y, z, w, h) in enumerate(((-1.02, .74, 1.0, .56), (-1.22, .95, 1.12, .56), (-1.36, 1.19, 1.10, .56), (-1.44, 1.42, .92, .5))):
        p.slab((0, y, z), (0, -1, -.55), [(-w / 2, h * .42), (-w * .46, -h * .12), (0, -h * .55), (w * .46, -h * .12), (w / 2, h * .42)], .16, TANB if i % 2 else "#c08238", bulge=.03, edge=.5, bev=.02)
    for i, (y, w, z) in enumerate(((-.42, .95, .58), (.05, 1.05, .57), (.52, 1.0, .58), (.98, .85, .66))):
        p.on("Chest" if i < 1 else "Spine" if i < 2 else "Hips")
        p.slab((0, y, z), (0, -.10, -1), [(0, -.36), (w / 2, -.12), (w / 2 * .9, .26), (-w / 2 * .9, .26), (-w / 2, -.12)], .10, "#c08238", up=(0, 1, 0), edge=.4, bev=.02)
    p.on("Chest", "Neck", "Head")
    p.loft([(-.80, 1.65, .78, .62, .60), (-1.10, 1.72, .72, .56, .52), (-1.35, 1.75, .62, .48, .44)], "#7d3a24", seg=12, glow=NC)
    # ---- dau ----
    p.on("Head"); p.den = 1.7
    skin = lambda c, n, s: mix(mix("#94472b", "#b56038", max(0, min(1, (-1.4 - c.y) * 1.3))), "#6b2f1e", .5 * max(0, -n.z))
    p.loft([(-1.05, 1.84, .48, .42, .36), (-1.25, 1.85, .70, .50, .36), (-1.50, 1.82, .74, .44, .34), (-1.72, 1.76, .70, .19, .29), (-1.82, 1.72, .64, .10, .25), (-1.98, 1.69, .54, .15, .20), (-2.14, 1.66, .36, .17, .13)], skin, seg=18, pw=2.4, glow=NC)
    for s in (1, -1):  # vay ma
        for x, y, z, r in ((.60, -1.74, 1.66, .16), (.46, -1.93, 1.62, .14), (.68, -1.52, 1.70, .16)):
            p.rock((s * x, y, z), (r, r * .8, r * .8), "#a85634", n=14, seed=int(x * 100), jit=.05, edge=.4, bev=.012, var=.12)
    p.H([(-.17, -1.98, 1.98), (.17, -1.98, 1.98), (-.20, -2.14, 1.86), (.20, -2.14, 1.86), (-.25, -2.10, 1.72), (.25, -2.10, 1.72), (0, -2.24, 1.86), (-.11, -2.25, 1.75), (.11, -2.25, 1.75), (0, -2.22, 1.69), (0, -1.75, 2.05)], "#b06046", bev=.02, edge=.5, fl=5)
    for s in (1, -1): p.ball((s * .125, -2.205, 1.785), (.055, .035, .04), "#3a1510", 8, 4, M=Matrix.Rotation(s * .5, 3, "Y"))
    # khien tran
    n = Vector((0, -.80, .60)); c = Vector((0, -1.52, 2.42)); p.den = 2
    p.slab(c, n, [(0, -.56), (.34, -.26), (.60, .06), (.50, .36), (0, .52), (-.50, .36), (-.60, .06), (-.34, -.26)], .42, DK2, ins=.74, back=.6, dec="blavakey_glow", ds=.60, edge=.9, bev=.03)
    p.den = 1.7
    for s in (1, -1):
        p.ball((s * .37, -1.70, 1.89), (.24, .13, .18), "#5d2817", 10, 6)
        p.eye(s, (s * .37, -1.80, 1.885), .145, (s * .22, -1, -.02), "#f0a820", "#ffb41e", glow=.45, ri=.8, look=(-s * .15, -.05), lid="#6a2d1c", low=.5)
        p.H(mir(s, [(.05, -2.04, 1.97), (.08, -1.86, 1.88), (.12, -1.95, 2.13), (.34, -2.0, 2.03), (.38, -1.90, 2.26), (.62, -1.82, 2.16), (.66, -1.70, 2.33), (.76, -1.55, 2.14), (.34, -1.6, 2.02), (.5, -1.45, 2.3), (.1, -1.6, 2.1)]), "#6b5a60", bev=.025, edge=.8)
        # rieng nga hai ben ma
        for a, b, w in (((.66, -1.45, 2.05), (1.14, -1.42, 2.22), .17), ((.68, -1.48, 1.86), (1.12, -1.44, 1.84), .16), ((.62, -1.42, 1.66), (.98, -1.38, 1.52), .13)):
            a, b = Vector(mir(s, [a])[0]), Vector(mir(s, [b])[0]); d = b - a; u = Vector((0, 0, 1)).cross(d).cross(d).normalized()
            m = a + d * .45
            p.H([a - u * w * .6, a + u * w * .6, a + Vector((0, .1, 0)), m - u * w, m + u * w, m + Vector((0, -.10, 0)), m + Vector((0, .07, 0)), b], "#dcb074", bev=.012, edge=.5, fl=4)
        q = lambda c, n, t: mix("#c79c66", "#f6e2ba", min(1, t[0] * 1.4 + .15))
        p.horn(mir(s, [(.40, -1.86, 1.50), (.58, -2.0, 1.36), (.80, -2.06, 1.36), (.94, -2.0, 1.56), (.86, -1.94, 1.80), (.72, -1.92, 1.96)]), [.13, .18, .20, .165, .09, .01], q, seg=9, n=12)
    p.on("Jaw")
    jc = lambda c, n, s: mix("#c98a3e", "#a96a2c", .5 - .5 * n.z)
    p.loft([(-1.20, 1.46, .46, .14, .20), (-1.55, 1.44, .56, .15, .24), (-1.88, 1.43, .54, .15, .25), (-2.10, 1.43, .42, .14, .20), (-2.22, 1.43, .24, .10, .12)], jc, seg=14, pw=2.6, glow=NC)
    p.H([(-.44, -2.10, 1.50), (.44, -2.10, 1.50), (0, -2.33, 1.56), (-.26, -2.27, 1.54), (.26, -2.27, 1.54), (-.42, -2.02, 1.28), (.42, -2.02, 1.28), (-.18, -2.24, 1.26), (.18, -2.24, 1.26), (0, -2.18, 1.13), (-.3, -1.7, 1.2), (.3, -1.7, 1.2), (0, -1.8, 1.08)], "#d2944a", bev=.03, edge=.5)
    p.den = 1
    p.moves(stride=.38, attack="stomp", drop=.42, headlow=20, tail=1.2, wside=6)
    return p


@reg
def boss_thach_vuong():
    p = Beast("boss_thach_vuong", edge=.02)
    DK, DK2, GO, GO2, FUR = "#4e434a", "#5f5258", "#cf9c62", "#b9834c", "#463c43"
    PU = ("#7a1fc0", "#c05cf0")
    F, B = (1.40, -1.0, 1.75, .20, 1.0, .32), (1.05, 1.20, 1.40, -.18, .85, .30)
    p.face = (0, -1.9, 2.3)
    p.rig4(F, B, [(0, 1.70, 1.60), (0, 2.25, 1.45), (0, 2.75, 1.55), (0, 3.25, 1.95)], (0, -1.05, 2.15), (0, -1.40, 2.20), (0, -1.55, 1.95), (0, 1.15, 1.6), (0, -.9, 1.95))
    g = random.Random(11)
    p.on("Hips", "Spine", "Chest")
    p.loft([(-1.45, 1.85, .60, .55, .60), (-1.15, 1.85, .95, .78, .85), (-.5, 1.75, 1.02, .85, .88), (.3, 1.60, .98, .74, .72), (1.1, 1.52, .92, .64, .62), (1.7, 1.52, .55, .42, .42), (1.95, 1.52, .3, .25, .25)], lambda c, n, s: mix(FUR, "#a9764a", .8 if n.z < -.3 or n.y < -.5 else 0), seg=16, glow=NC)
    TOP = [(-1.3, 2.45, .80), (-.9, 2.74, 1.02), (-.3, 2.66, 1.06), (.4, 2.42, 1.02), (1.1, 2.22, .95), (1.7, 1.98, .62), (2.0, 1.78, .38)]
    tz = lambda y: float(np.interp(y, [a[0] for a in TOP], [a[1] for a in TOP]))
    tw = lambda y: float(np.interp(y, [a[0] for a in TOP], [a[2] for a in TOP]))
    p.loft([(y, z - .72, w * .97, .68, .1) for y, z, w in TOP[:-1]], "#7a2bb8", seg=14, glow=.5)  # khe tim duoi vay
    bon = lambda y: "Chest" if y < -.15 else "Spine" if y < .55 else "Hips"
    # vay da chong tang, mui chia ra sau
    for r, y in enumerate((-1.0, -.55, -.10, .35, .80, 1.25, 1.62)):
        W, Z = tw(y), tz(y)
        for ph in ((-78, -40, 0, 40, 78) if r % 2 else (-98, -60, -21, 21, 60, 98)):
            if r > 5 and abs(ph) > 70: continue
            a = math.radians(ph); n = Vector((math.sin(a) / W, 0, math.cos(a) / .72)).normalized()
            c = Vector((math.sin(a) * W * 1.0, y, Z - .72 + math.cos(a) * .72)); p.on(bon(y))
            w, h = (.80 if r < 5 else .6), .86
            p.slab(c, n + Vector((0, -.26, 0)), [(-w * .42, -h * .4), (w * .42, -h * .4), (w * .5, .02), (w * .22, h * .42), (0, h * .58), (-w * .22, h * .42), (-w * .5, .02)], .20, DK if (r + (ph > 0)) % 2 else DK2, up=(0, 1, 0), bulge=.05, bev=.022, edge=.8)
    def gem(c, n, r, h, up=(0, 0, 1), seg=6):  # ngoc cat giac trong khung
        R = frame(n, up); c = Vector(c)
        P = [c + R @ Vector((math.cos(a) * r * k, math.sin(a) * r * k, z)) for k, z in ((1, -.05), (.98, .05), (.55, h)) for a in [2 * pi * i / seg + pi / 6 for i in range(seg)]] + [c + R @ Vector((0, 0, h * 1.18))]
        m = {}
        p.H(P, lambda q, nn, t: mix(*PU, m.setdefault(tuple(round(v, 1) for v in nn), g.random()) * .8 + .1), bev=.014, fl=3, edge=1.0, glow=.42, var=.02)
    def rim(c, n, pts, w, h, col=GO, up=(0, 0, 1), **kw):  # khung vang: moi canh 1 thanh
        R = frame(n, up); c = Vector(c); m = len(pts)
        for i in range(m):
            a, b = Vector((*pts[i], 0)), Vector((*pts[(i + 1) % m], 0))
            k = 1 - w / max(a.length, b.length)
            Z = lambda v, z: c + R @ Vector((v.x, v.y, z))
            p.H([Z(a, -h * .5), Z(b, -h * .5), Z(a * .97, h * .5), Z(b * .97, h * .5), Z(a * k, -h * .5), Z(b * k, -h * .5), Z(a * k * 1.03, h * .42), Z(b * k * 1.03, h * .42)], col, bev=.018, edge=.7, var=.10, **kw)
    # ngoc giua lung + duong V doc song lung
    p.on("Spine")
    c = Vector((0, .02, 2.84)); n = Vector((0, .16, 1))
    rim(c, n, [(.30, -.60), (.52, .02), (.20, .58), (0, .78), (-.20, .58), (-.52, .02), (-.30, -.60)], .20, .26, up=(0, 1, 0))
    gem(c, n, .40, .42, (0, 1, 0))
    for i, y in enumerate((.95, 1.28, 1.58, 1.86)):
        p.on("Hips"); w = .50 - .07 * i
        for s in (1, -1):
            z = tz(y) + .13 - .02 * i
            p.H([(0, y + .20, z + .04), (0, y - .02, z + .06), (0, y + .20, z - .16), (0, y - .02, z - .16), (s * w, y - .12, z - .10), (s * w, y - .32, z - .08), (s * w, y - .12, z - .28), (s * w, y - .32, z - .28)], GO if i % 2 else GO2, bev=.016, edge=.6)
    # vai: khung luc giac + ngoc, tam hoa van teal phia truoc
    for s in (1, -1):
        p.on("Chest")
        p.ball((s * 1.08, -.92, 2.05), (.62, .66, .68), FUR, 12, 8, glow=NC)
        n = Vector((s * .72, -.38, .72)).normalized(); c = Vector((s * 1.40, -.98, 2.48))
        L = [(-.44, -.46), (.44, -.46), (.60, .08), (.38, .54), (-.38, .54), (-.60, .08)]
        p.slab(c - n * .10, n, [(x * .96, y * .96) for x, y in L], .22, "#3e353b", edge=0)
        rim(c, n, L, .19, .30); gem(c, n, .44, .32)
        p.den = 1.6
        c = Vector((s * 1.30, -1.58, 1.98)); n = Vector((s * .42, -1, .12))
        p.slab(c, n, chop(.62, .66, .10, 1, .02), .20, GO, roll=s * .22, ins=.9, dec="btealkey", ds=.86, edge=.7, bev=.022)
        p.den = 1
        for i, (y, z, h) in enumerate(((-.72, 2.02, .6), (-.35, 2.0, .6), (-.95, 1.70, .5))):
            p.slab((s * (1.62 - .10 * (i == 1)), y, z), (s, .05, .15), [(-.28, .25), (-.24, -.15), (0, -h * .6), (.24, -.15), (.28, .25)], .18, DK if i % 2 else DK2, bulge=.05, edge=.8, bev=.02)
        p.moss2((s * 1.68, -.60, 2.26), .27, 5, (s * .8, .2, .5), 5)
        p.on("Hips"); p.moss2((s * .74, 1.05, 2.16), .20, 7, (s * .5, .2, .8), 4)
    # yem nguc vang
    p.on("Chest")
    for i, (y, z, w, h) in enumerate(((-1.20, .98, .70, .66), (-1.42, 1.22, 1.02, .66), (-1.58, 1.48, 1.20, .62), (-1.62, 1.74, 1.05, .5))):
        p.slab((0, y, z), (0, -1, -.45), [(-w / 2, h * .42), (-w * .44, -h * .10), (0, -h * .62), (w * .44, -h * .10), (w / 2, h * .42)], .18, GO if i % 2 else GO2, bulge=.05, edge=.6, bev=.022)
    for s in (1, -1): p.slab((s * .78, -1.42, 1.60), (s * .45, -1, -.1), chop(.36, .74, .2, 4), .18, GO2, roll=s * .55, edge=.6, bev=.022)
    for i, (y, w, z) in enumerate(((-.55, .95, .86), (-.08, .95, .86), (.40, .9, .88), (.86, .8, .90), (1.28, .62, .94))):
        p.on("Chest" if i < 2 else "Spine" if i < 3 else "Hips")
        p.slab((0, y, z), (0, -.10, -1), [(0, -.36), (w / 2, -.12), (w / 2 * .9, .28), (-w / 2 * .9, .28), (-w / 2, -.12)], .10, GO2, up=(0, 1, 0), edge=.4, bev=.02)
    # duoi + chuy da
    p.on("Hips", "Tail1", "Tail2", "Tail3")
    T = [(0, 1.55, 1.58), (0, 2.05, 1.47), (0, 2.45, 1.47), (0, 2.80, 1.62), (0, 3.10, 1.86)]
    p.horn(T, [.44, .34, .25, .21, .20], DK, seg=10, n=10, glow=NC)
    q = catmull(np.array(T, float), 41)
    for i, (k, r, col) in enumerate(((9, .42, GO), (13, .37, GO2), (17, .33, DK2), (22, .30, GO), (26, .285, GO2), (30, .28, GO), (34, .27, GO2))):
        a, d = Vector(q[k]), (Vector(q[k + 1]) - Vector(q[k - 1])).normalized()
        p.on("Tail1" if k < 15 else "Tail2" if k < 27 else "Tail3")
        p.lathe([(r * .7, -.09), (r * 1.03, -.06), (r * 1.03, .06), (r * .7, .09)], col, seg=9, M=Matrix.Translation(a) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4(), edge=.4, flat=True)
    p.on("Tail3")
    c = Vector((0, 3.32, 2.08))
    p.rock(c, (.50, .50, .50), DK, n=22, seed=3, jit=.05, p=2.2, bev=.03, edge=.9, glow=NC)
    p.den = 1.5
    for n in ((.0, .45, .9), (.95, .1, .1), (-.95, .1, .1)):
        n = Vector(n).normalized(); p.slab(c + n * .44, n, DIA(.62), .14, GO, ins=.88, dec="bkeyb", ds=.92, edge=.7, bev=.018)
    p.den = 1
    for i in range(4):
        a = math.radians(45 + 90 * i); n = Vector((math.cos(a), .25, math.sin(a))).normalized()
        p.rock(c + n * .40, (.18, .18, .18), DK2, n=11, seed=i, bev=0, edge=.8)
    # chan
    for n, (hp, kn, an, par) in p.legs.items():
        s, fr = (1 if hp.x > 0 else -1), n[0] == "F"; k = 1.12 if fr else .92; x, y = an.x, an.y; zt = hp.z
        p.on(par, n + "_Up", n + "_Low")
        p.loft([(.25, y, .42 * k, .42 * k, .42 * k, x), (.62, y, .44 * k, .45 * k, .45 * k, x), (1.0, y, .47 * k, .52 * k, .52 * k, x), (zt - .1, y, .48 * k, .58 * k, .58 * k, x * .95), (zt + .25, y, .38 * k, .46 * k, .46 * k, x * .85)], FUR, seg=12, axis="z", glow=NC)
        p.on(n + "_Up")
        for i, a in enumerate((-60, -10, 40) if fr else (-70, -25, 20, 65)):  # vay dui
            a = math.radians(a) if s > 0 else pi - math.radians(a); d = Vector((math.cos(a), math.sin(a), .22))
            z = 1.38 if fr else 1.22
            p.slab(Vector((x, y, z)) + d * .50 * k, d, [(-.30, .28), (-.26, -.15), (0, -.42), (.26, -.15), (.30, .28)], .18, DK if i % 2 else DK2, bulge=.05, edge=.8, bev=.02)
        if fr:  # vong vang tren khuyu, cuc da khuyu
            a = math.radians(-90 - s * 20); d = Vector((math.cos(a), math.sin(a), .1))
            p.slab(Vector((x, y, 1.36)) + d * .55, d, chop(.62, .40, .2, 3), .16, GO2, roll=-s * .3, edge=.6, bev=.02)
        p.on(n + "_Low")
        if fr:
            for a, z, r in ((25, 1.10, .30), (-15, .98, .24), (65, .96, .24)):
                a = math.radians(a) if s > 0 else pi - math.radians(a)
                p.rock((x + math.cos(a) * .52, y + math.sin(a) * .52, z), (r * .85, r * .85, r * 1.15), DK2, n=16, seed=int(z * 50), jit=.06, bev=.022, edge=.9)
        for i in range(6):  # vong tay
            a = math.radians(-90 + 60 * i); d = Vector((math.cos(a), math.sin(a), 0))
            p.slab(Vector((x, y, .62)) + d * .49 * k, d + Vector((0, 0, .18)), [(-.31 * k, -.14), (.31 * k, -.12), (.31 * k, .14), (-.31 * k, .12)], .17, GO if i % 2 else GO2, edge=.7, bev=.02)
        if fr:
            a = math.radians(-90 + s * 16); d = Vector((math.cos(a), math.sin(a), .22)); c = Vector((x, y, .88)) + d * .50 * k
            p.den = 1.5; p.slab(c, d, [(-.42, -.22), (.42, -.22), (.44, 0), (.10, .40), (-.10, .40), (-.44, 0)], .20, GO, ins=.86, edge=.8, dec="btealbig", ds=.62, bev=.022); p.den = 1
        paw(p, n, k, DK, "#e6c592", 4, .165 * k, .235, 60, tip=.29)
        p.on(n + "_Foot")
        for i in range(4):
            a = math.radians(-90 + 56 * (2 * i / 3 - 1))
            p.rock((x + math.cos(a) * .36 * k, y + math.sin(a) * .36 * k, .30), (.16, .18, .13), DK2, n=11, seed=i, bev=0, edge=.7, var=.12)
    # ---- co + bom long da ----
    p.on("Chest", "Neck", "Head")
    p.loft([(-.80, 2.10, .85, .60, .70), (-1.20, 2.16, .74, .56, .62), (-1.55, 2.20, .62, .50, .50)], "#3d343a", seg=12, glow=NC)
    p.on("Head")
    spike = lambda a, b, w, col: (lambda A, B_: (lambda d: (lambda u, v: p.H([A - u * w * .6, A + u * w * .6, A - v * w * .35, A + v * w * .35, A + d * .42 - u * w, A + d * .42 + u * w, A + d * .42 + v * w * .42, A + d * .42 - v * w * .42, B_], col, bev=.014, edge=.8, fl=4))(d.cross(Vector((0, 1, 0))).normalized(), Vector((0, 1, 0)) - d.normalized() * d.normalized().y))(B_ - A))(Vector(a), Vector(b))
    for s in (1, -1):
        for a, b, w in (((.48, -1.62, 2.50), (.98, -1.48, 2.84), .20), ((.56, -1.66, 2.32), (1.13, -1.58, 2.48), .20), ((.56, -1.66, 2.10), (1.12, -1.60, 2.10), .19), ((.50, -1.62, 1.90), (.98, -1.56, 1.74), .19), ((.36, -1.62, 1.78), (.70, -1.56, 1.46), .18),
                        ((.45, -1.15, 2.60), (.92, -.80, 2.84), .20), ((.62, -1.12, 2.25), (1.16, -.95, 2.36), .19), ((.60, -1.12, 1.92), (1.05, -1.02, 1.72), .19)):
            p.on("Head" if a[1] < -1.3 else "Neck"); spike(mir(s, [a])[0], mir(s, [b])[0], w, "#75636a" if a[2] > 2.2 else "#62525a")
    p.on("Neck"); spike((0, -1.2, 2.6), (0, -.55, 2.98), .30, DK2)
    # ---- dau ----
    p.on("Head"); p.den = 1.8
    skin = lambda c, n, s: mix(mix("#8f6040", "#c79057", max(0, min(1, (-1.75 - c.y) * 1.6))), "#4d3a35", .5 * max(0, n.z) + .35 * max(0, -n.z))
    p.loft([(-1.30, 2.22, .45, .40, .34), (-1.50, 2.24, .60, .44, .36), (-1.80, 2.20, .64, .34, .30), (-1.96, 2.14, .61, .17, .24), (-2.06, 2.10, .58, .07, .20), (-2.18, 2.08, .50, .10, .17), (-2.28, 2.07, .38, .10, .14)], skin, seg=18, pw=2.4, glow=NC)
    p.H([(-.13, -2.02, 2.32), (.13, -2.02, 2.32), (-.17, -2.22, 2.24), (.17, -2.22, 2.24), (-.19, -2.26, 2.15), (.19, -2.26, 2.15), (0, -2.34, 2.22), (0, -2.33, 2.13)], "#5b4640", bev=.02, edge=.6, fl=5)
    for s in (1, -1): p.ball((s * .095, -2.315, 2.17), (.042, .025, .032), "#1d1412", 8, 4)
    # moi tren vang chia 2 ben
    for s in (1, -1):
        p.H(mir(s, [(0, -2.34, 2.10), (0, -2.35, 2.03), (0, -2.20, 2.12), (0, -2.2, 2.0), (.30, -2.30, 2.12), (.30, -2.31, 2.03), (.52, -2.12, 2.15), (.60, -2.10, 2.0), (.64, -1.86, 2.10), (.62, -1.84, 1.94), (.4, -1.9, 2.15)]), "#d4a469", bev=.025, edge=.7, fl=6)
        p.ball((s * .30, -1.94, 2.28), (.25, .13, .15), "#2e2326", 10, 6)
        p.eye(s, (s * .30, -2.05, 2.265), .125, (s * .25, -1, .02), "#35c8dc", "#4fe6f2", pupil=None, glow=.7, ri=.85, lid="#33272a", tilt=20, low=.28)
        # vanh tran chu V + may
        p.H(mir(s, [(0, -2.16, 2.32), (0, -2.12, 2.56), (0, -1.9, 2.36), (0, -1.86, 2.58), (.34, -2.10, 2.44), (.32, -2.04, 2.68), (.30, -1.85, 2.70), (.62, -1.92, 2.52), (.58, -1.84, 2.76), (.72, -1.70, 2.46), (.62, -1.58, 2.70), (.36, -1.8, 2.42)]), GO, bev=.025, edge=.9, fl=6)
        p.H(mir(s, [(.07, -2.13, 2.33), (.10, -2.0, 2.28), (.40, -2.10, 2.38), (.40, -2.02, 2.46), (.60, -1.94, 2.44), (.66, -1.82, 2.34), (.5, -1.8, 2.5), (.1, -1.9, 2.45)]), "#4b3c40", bev=.015, edge=.6)
        # nanh tren lon + nanh ngoai
        q = lambda c, n, t: mix("#cfa066", "#f7e6c2", min(1, t[0] * 1.5 + .1))
        p.horn(mir(s, [(.50, -2.10, 2.12), (.58, -2.20, 1.96), (.57, -2.23, 1.78), (.48, -2.20, 1.56)]), [.12, .15, .115, .008], q, seg=8, n=8)
        p.horn(mir(s, [(.62, -1.86, 2.14), (.74, -1.94, 2.00), (.76, -1.96, 1.82), (.70, -1.94, 1.64)]), [.10, .13, .10, .008], q, seg=8, n=8)
    p.H([(-.14, -2.22, 2.40), (.14, -2.22, 2.40), (0, -2.24, 2.26), (0, -2.18, 2.58), (-.22, -2.1, 2.55), (.22, -2.1, 2.55), (0, -1.9, 2.4)], GO2, bev=.02, edge=.9, fl=5)
    # chum tinh the
    p.on("Head")
    p.crystal((0, -1.62, 2.48), (0, -1.42, 3.82), .29, PU, seg=6, sh=.68, seed=1, glow=.45, bot=.7, bev=.016)
    for s in (1, -1):
        p.crystal((s * .22, -1.66, 2.46), (s * .84, -1.42, 3.40), .235, PU, seg=6, sh=.66, seed=2 + s, glow=.45, bot=.6, bev=.014)
    # ham duoi
    p.on("Jaw")
    p.loft([(-1.55, 1.92, .42, .12, .20), (-1.85, 1.88, .50, .12, .20), (-2.10, 1.86, .46, .12, .18), (-2.24, 1.86, .34, .10, .13)], lambda c, n, s: mix("#4a3b40", "#7a5a48", .5 + .5 * n.z), seg=14, pw=2.6, glow=NC)
    p.H([(-.48, -2.18, 2.02), (.48, -2.18, 2.02), (-.38, -2.36, 2.01), (.38, -2.36, 2.01), (0, -2.42, 1.99), (-.36, -2.34, 1.74), (.36, -2.34, 1.74), (-.50, -2.12, 1.80), (.50, -2.12, 1.80), (0, -2.40, 1.80), (-.2, -2.26, 1.67), (.2, -2.26, 1.67), (0, -2.0, 1.72)], "#dcb078", bev=.025, edge=.7, fl=6)
    for s in (1, -1): p.H(mir(s, [(.24, -2.36, 1.98), (.46, -2.24, 1.98), (.30, -2.24, 1.98), (.42, -2.36, 1.98), (.36, -2.36, 2.17)]), "#ecd2a0", bev=.012, edge=.5)
    p.den = 1
    p.moves(stride=.46, lift=.30, attack="slam", drop=.62, headlow=24, tail=1.3, wside=9)
    return p
