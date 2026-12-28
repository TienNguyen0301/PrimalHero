# Quai, elite, boss, NPC Rung Soi (concept: concepts/creatures/*). Dung o "co boss" roi fit() ve met that, hero 1,8 m.
# Clip: idle, walk, run, attack, hit, death; boss them sweep, charge, stomp, recover; NPC them talk; khi hoang attack = nem da.
from ph_lib import *
from props_boss import Beast, frame, ease, chop, DIA, NC, paw
DIR = CRE
ALL = {}
H = 1.8
REN = {"Idle": "idle", "Walk": "walk", "Charge": "run", "Attack": "attack", "Stagger": "hit", "Defeat": "death"}


def cre(f):
    ALL[f.__name__] = f; return f


class PH(Kit, Beast):
    u = 1.0  # ti le buoc chan / nhun theo do dai chan
    face = (0, -1, 1)

    def act(self, name, sec, body, feet=None, loop=True):
        u = self.u
        sb = lambda t: {k: (v if not isinstance(v[0], tuple) else (v[0], tuple(x * u for x in v[1]))) for k, v in body(t).items()}
        sf = (lambda t: {k: tuple(x * u for x in v[:3]) + tuple(v[3:]) for k, v in feet(t).items()}) if feet else None
        super().act(name, sec, sb, sf, loop)

    def fin(self, size, axis=2):  # phong cho dung chieu cao (axis 2) roi doi ten clip
        a = [v[axis] for v in self.V]; self.clips = {REN.get(k, k): v for k, v in self.clips.items()}
        return self.fit(size / (max(a) - min(a)))

    def shots(self, out, res=260, poses=""):  # anh tu the phong theo chieu cao con vat
        import os, bpy; super().shots(out, res, ""); sc = bpy.context.scene; cam = sc.camera; z = max(v[2] for v in self.V); w = max(z, max(v[1] for v in self.V) - min(v[1] for v in self.V)) * 1.45
        sc.render.resolution_x = sc.render.resolution_y = 300
        for i, q in enumerate(q for q in poses.split(",") if q):
            c, t = q.split(":"); self.set_pose(c, float(t))
            for nm, d in (("p", V((-.55, -.8, .35))), ("s", V((-1, -.05, .05)))):
                d.normalize(); cam.location = V((0, 0, z * .5)) + d * 20; cam.data.ortho_scale = w; cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
                sc.render.filepath = os.path.join(out, "%s__%s%d.png" % (self.name, nm, i)); bpy.ops.render.render(write_still=True)
        self.set_pose(None, 0)

    def _cull(self, bm):
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3]); super()._cull(bm)

    # diem + phap tuyen tren than loft S [(y, z, rx, len, xuong)], a = goc tu dinh (do), + = ben trai con vat
    def on_l(self, S, y, a, pw=2.3):
        Y = [s[0] for s in S]; f = lambda k, y: float(np.interp(y, Y, [s[k] for s in S]))
        def P(y, a):
            t = math.radians(90 - a); c, s = math.cos(t), math.sin(t); k = (abs(c) ** pw + abs(s) ** pw) ** (-1 / pw)
            return V((c * k * f(2, y), y, f(1, y) + s * k * (f(3, y) if s > 0 else f(4, y))))
        p = P(y, a); n = (P(y, a + 2) - P(y, a - 2)).cross(P(y + .04, a) - P(y - .04, a)).normalized()
        if n.dot(p - V((0, y, f(1, y)))) < 0: n = -n
        return p, n

    def coat(self, S, ys, angs, L, W, ca, cb, d=(0, 1, -.12), bone=None, seed=0, lift=.22, sink=.03, **kw):
        # angs(i, y) -> danh sach goc; vay / long xep lop tu sau ra truoc
        g = random.Random(seed)
        for i, y in enumerate(sorted(ys, reverse=True)):
            if bone: self.on(bone(y))
            for a in angs(i, y):
                p, n = self.on_l(S, y, a + g.uniform(-3, 3)); k = g.uniform(.9, 1.12)
                self.fur(p - n * sink, n, V(d) + V((p.x * .12, 0, 0)), L * k, W * k, mix(ca, "#fff0d0", g.uniform(0, .08)), cb, lift=lift, **kw)

    # ---- hai chan ----
    def rig2(self, hips, chest, neck, head, jaw, leg, arm, tail=None):
        self.bone("Root", "", (0, 0, 0), (0, 0, .4), False); m = (V(hips) + V(chest)) / 2
        self.bone("Hips", "Root", hips, (V(hips) + m) / 2); self.bone("Spine", "Hips", (V(hips) + m) / 2, m); self.bone("Chest", "Spine", m, neck)
        self.bone("Neck", "Chest", neck, head); self.bone("Head", "Neck", head, V(head) + V((0, 0, .5))); self.bone("Jaw", "Head", jaw, V(jaw) + V((0, -.3, -.05)))
        self.legs = {}; sh, el, wr, tip = arm; x, y, z, ky, kz, az = leg
        for s, q in ((1, "L"), (-1, "R")):
            M = lambda v: V((s * v[0], v[1], v[2]))
            self.bone("Clav" + q, "Chest", M((sh[0] * .4, sh[1], sh[2])), M(sh)); self.bone("Arm" + q, "Clav" + q, M(sh), M(el)); self.bone("Fore" + q, "Arm" + q, M(el), M(wr)); self.bone("Hand" + q, "Fore" + q, M(wr), M(tip))
            n = "B" + q; h, k, a = M((x, y, z)), M((x, y + ky, kz)), M((x, y, az))
            self.bone(n + "_Up", "Hips", h, k); self.bone(n + "_Low", n + "_Up", k, a); self.bone(n + "_Foot", n + "_Low", a, a + V((0, -.4, -az * .6))); self.legs[n] = (h, k, a, "Hips")
        self.hand = tip
        if tail:
            for i in range(3): self.bone("Tail%d" % (i + 1), "Tail%d" % i if i else "Hips", tail[i], tail[i + 1])

    def moves2(self, stride=.42, lift=.26, armk=1.0, tail=False, run=.7, lean=8, fall=1.0, idle=2.2):
        s1 = lambda t, ph=0: math.sin(2 * pi * (t + ph)); e = ease
        tl = lambda t, k=1: {"Tail%d" % (i + 1): (3 * k * s1(t, -.1 * i), 0, 8 * k * s1(t, .1 - .12 * i)) for i in range(3)} if tail else {}
        self.act("idle", idle, lambda t: {"Hips": ((0, 0, 0), (0, 0, -.03 - .025 * s1(t))), "Spine": (-1.2 * s1(t), 0, 0), "Chest": (2 - 1.5 * s1(t, -.05), 0, 0), "Neck": (1.5 * s1(t, -.1), 0, 0), "Head": (1.5 * s1(t, -.2), 0, 3 * s1(t, .15)),
            "ArmL": (-4 + 3 * s1(t, -.1), 3 + 3 * s1(t), 0), "ArmR": (-4 + 3 * s1(t, -.1), -3 - 3 * s1(t), 0), "ForeL": (-10 - 3 * s1(t, -.15), 0, 0), "ForeR": (-10 - 3 * s1(t, -.15), 0, 0), **tl(t)})
        def gait(D, S, li, tilt):
            def f(t):
                o = {}
                for n, ph in (("BL", 0), ("BR", .5)):
                    u = (t + ph) % 1
                    if u < D: o[n] = (0, S * (2 * u / D - 1), 0, 0)
                    else: v = (u - D) / (1 - D); w = v * v * (3 - 2 * v); o[n] = (0, S * (1 - 2 * w), li * math.sin(pi * v), tilt * math.sin(2 * pi * v))
                return o
            return f
        def step(k, ln, bob):  # tay danh nguoc chan
            return lambda t: {"Hips": ((ln * .5, 3 * k * s1(t, .05), 6 * k * s1(t, .25)), (.04 * s1(t, .05), 0, -.07 + bob * s1(2 * t, .1))), "Spine": (ln * .3, 0, -4 * k * s1(t, .25)), "Chest": (ln * .4, -2 * k * s1(t), -7 * k * s1(t, .25)), "Neck": (-ln * .3, 0, 4 * k * s1(t, .25)), "Head": (-ln * .6, 0, 3 * k * s1(t, .25)),
                "ArmL": (34 * k * armk * s1(t, .25), 4, 0), "ArmR": (-34 * k * armk * s1(t, .25), -4, 0), "ForeL": (-28 * k - 12 * k * s1(t, .25), 0, 0), "ForeR": (-28 * k + 12 * k * s1(t, .25), 0, 0), **tl(t, 1.3)}
        self.act("walk", 1.1, step(.6, lean * .5, .03), gait(.6, stride * .8, lift * .8, 14)); self.act("run", run, step(1.0, lean * 1.6, .05), gait(.45, stride * 1.1, lift * 1.4, 26))
        def hb(t):
            a = e(t, [(0, 0), (.18, 1), (.5, .5), (1, 0)]); return {"Hips": ((-5 * a, 0, 6 * a), (0, .14 * a, -.08 * a)), "Spine": (-7 * a, 0, 4 * a), "Chest": (-9 * a, 0, 6 * a), "Neck": (-10 * a, 0, 0), "Head": (-14 * a, 6 * a, 8 * a), "ArmL": (-30 * a, -28 * a, 0), "ArmR": (-24 * a, 30 * a, 0), "ForeL": (-35 * a, 0, 0), "ForeR": (-35 * a, 0, 0)}
        self.act("hit", .5, hb, None, False)
        h = self.bones[1][2].z
        def db(t):
            r = e(t, [(0, 0), (.14, 1), (.3, .6), (.45, 0), (1, 0)]); f = e(t, [(.12, 0), (.58, 1), (.66, .94), (.74, 1), (1, 1)])
            return {"Hips": ((8 * r - 80 * f, 0, 4 * f), (0, (.75 * h * f) / self.u * .6, (-.70 * h * fall * f) / self.u - .05 * r)), "Spine": (6 * r + 3 * f, 0, 0), "Chest": (8 * r + 4 * f, 0, 3 * f), "Neck": (14 * r - 6 * f, 0, 0), "Head": (12 * r - 10 * f, 8 * f, 14 * f), "ArmL": (20 * r - 24 * f, -62 * f, 0), "ArmR": (20 * r - 18 * f, 58 * f, 0), "ForeL": (-20 * r - 18 * f, 0, 0), "ForeR": (-20 * r - 25 * f, 0, 0), "Jaw": (12 * f, 0, 0)}
        def df(t):
            f = e(t, [(.25, 0), (.62, 1), (1, 1)]); return {"BL": (.12 * f, -.10 * f, .22 * f * h, -55 * f), "BR": (-.12 * f, -.02 * f, .16 * f * h, -48 * f)}
        self.act("death", 1.2, db, df, False)


def bone_q(a, b):  # chon xuong than theo y
    return lambda y: "Chest" if y < a else "Spine" if y < b else "Hips"


@cre
def enemy_rock_lizard():
    p = PH("enemy_rock_lizard", edge=.02); p.tex = 512; p.u = .62; p.face = (0, -1.75, .95)
    G, G2, CR = "#7c7d42", "#5d6034", "#dcc48f"; SC, SC2 = "#77707a", "#46414a"
    p.rig4((.66, -.62, .78, .10, .46, .18), (.62, .95, .76, -.10, .46, .18), [(0, 1.45, .74), (0, 2.05, .58), (0, 2.65, .40), (0, 3.25, .24)], (0, -.95, .92), (0, -1.25, .98), (0, -1.35, .78), (0, .95, .85), (0, -.6, .9))
    S = [(-1.2, .92, .42, .36, .36), (-.8, .88, .60, .44, .48), (-.2, .88, .68, .50, .52), (.5, .86, .68, .48, .50), (1.1, .80, .54, .40, .44), (1.5, .74, .38, .30, .34)]
    b = bone_q(-.3, .4); p.on("Hips", "Spine", "Chest")
    p.loft(S, lambda c, n, s: mix(G, CR, 1 if n.z < -.45 else 0) if n.z < .3 else mix(G, SC2, .7), seg=14, glow=NC)
    T = [(1.35, .75, .40, .32, .34), (1.9, .62, .30, .26, .27), (2.5, .44, .20, .18, .19), (3.0, .32, .11, .10, .11), (3.4, .24, .03, .03, .03)]
    p.on("Hips", "Tail1", "Tail2", "Tail3"); p.loft(T, lambda c, n, s: mix(G2, CR, 1 if n.z < -.5 else 0), seg=10, glow=NC)
    # vay da xam lop lop
    p.coat(S, [-.95, -.55, -.15, .25, .65, 1.05, 1.4], lambda i, y: (-66, -24, 24, 66) if i % 2 else (-46, 0, 46), .62, .62, SC, SC2, bone=b, veins=False, rows=3, sharp=.3, th=.10, seed=1, lift=.12)
    p.coat(T, [1.75, 2.1, 2.45, 2.8, 3.1], lambda i, y: (-58, 0, 58), .50, .44, SC, SC2, bone=lambda y: "Tail1" if y < 2.05 else "Tail2" if y < 2.65 else "Tail3", veins=False, rows=3, sharp=.25, th=.12, seed=2, lift=.12)
    # 4 tam da cat khac xoan oc teal
    for s in (1, -1):
        for y, k, bn in ((-.42, 1.0, "Chest"), (.32, .86, "Spine")):
            p.on(bn); c, n = p.on_l(S, y, s * 38); n = (n + V((0, 0, .15))).normalized(); p.den = 1.6
            p.slab(c + n * .12, n, chop(.60 * k, .66 * k, .26, 3), .30 * k, "#c99e6c", up=(0, -.3, 1), ins=.82, edge=.5, bev=.022, dec="btealkey", ds=.70); p.den = 1
    # co + dau
    p.on("Chest", "Neck", "Head"); p.loft([(-.85, .92, .52, .40, .44), (-1.15, .95, .48, .38, .40), (-1.35, .97, .46, .36, .38)], lambda c, n, s: mix(G, CR, 1 if n.z < -.3 else 0), seg=12, glow=NC)
    p.on("Head"); p.den = 1.6
    HD = [(-1.15, 1.02, .46, .34, .22), (-1.45, 1.04, .60, .38, .22), (-1.75, 1.00, .56, .30, .18), (-2.05, .93, .42, .20, .14), (-2.25, .90, .28, .12, .10), (-2.32, .89, .14, .06, .06)]
    p.loft(HD, lambda c, n, s: mix(SC2, SC, .4 + .4 * n.z) if n.z > .25 else mix(CR, G, .15), seg=14, pw=2.4, glow=NC)
    for s in (1, -1):
        p.eye(s, (s * .47, -1.80, 1.12), .135, (s * .62, -.75, .12), "#ffd21f", "#f2a50c", pupil="#1c1206", ri=.8, glow=.25, lid=SC2, tilt=22, low=.45)
        p.fur((s * .40, -1.98, 1.22), (s * .4, -.6, 1), (s * .45, 1, .22), .55, .22, SC, SC2, veins=False, rows=3, th=.3)
        p.fur((s * .52, -1.45, .86), (s, -.2, .1), (s * .3, 1, -.05), .40, .26, CR, "#b49a66", veins=False, rows=3)
        p.ball((s * .12, -2.27, .95), (.035, .03, .03), "#2a2024", 6, 4)
    for x, L, y in ((0, .95, -1.42), (.16, .72, -1.36), (-.16, .72, -1.36), (.0, .55, -1.62)): p.fur((x, y, 1.36), (x * 1.6, -1, .5), (x * .9, .75, .8), L, .26, "#3fb8ab", TEALD, th=.22, lift=.1)
    p.on("Jaw"); p.loft([(-1.25, .84, .42, .10, .16), (-1.65, .82, .50, .08, .16), (-2.0, .82, .36, .06, .12), (-2.22, .84, .18, .04, .07)], lambda c, n, s: CR if n.z < .4 else "#8c4a44", seg=12, glow=NC); p.den = 1
    for n, (h, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low"); s = 1 if h.x > 0 else -1; q = 1.0 if n[0] == "F" else .95
        p.loft([(.14, a.y, .19, .20, .20, a.x), (.38, a.y, .22, .23, .23, a.x), (.62, a.y, .28 * q, .32 * q, .32 * q, a.x), (.92, a.y, .22 * q, .28 * q, .28 * q, a.x * .92)], lambda c, m, t: mix(G2, G, .5 + .5 * m.z), seg=10, axis="z", glow=NC)
        paw(p, n, .50, G, "#ead7a6", cn=3, cr=.085, ch=.13, spread=42, z=.16)
    p.moves(stride=.40, lift=.24, drop=.55, headlow=10, tail=1.6, splay=.26)
    return p.fin(.65 * H)


@cre
def enemy_wild_boar():
    p = PH("enemy_wild_boar", edge=.02); p.tex = 512; p.u = .72; p.face = (0, -1.7, 1.25)
    F1, F2, RD, TN = "#74452f", "#40241b", "#a84a2c", "#cfa06a"
    p.rig4((.55, -.62, .95, .12, .56, .20), (.52, .95, .92, -.12, .54, .20), [(0, 1.45, 1.35), (0, 1.68, 1.42), (0, 1.88, 1.55), (0, 2.0, 1.75)], (0, -.75, 1.35), (0, -1.05, 1.32), (0, -1.25, 1.0), (0, .9, 1.25), (0, -.55, 1.35))
    S = [(-1.05, 1.38, .52, .50, .50), (-.7, 1.38, .76, .72, .62), (-.1, 1.36, .84, .80, .66), (.6, 1.28, .80, .72, .60), (1.15, 1.22, .62, .54, .48), (1.45, 1.22, .34, .30, .28)]
    b = bone_q(-.25, .45); p.on("Hips", "Spine", "Chest"); p.loft(S, lambda c, n, s: mix(F2, TN, .8 if n.z < -.6 else 0), seg=14, glow=NC)
    p.coat(S, [-.75, -.35, .05, .45, .85, 1.2], lambda i, y: (-92, -62, -32, 32, 62, 92) if i % 2 else (-106, -77, -47, 47, 77, 106), .66, .46, F1, F2, bone=b, seed=3, lift=.20, rows=3, sharp=.05)
    p.coat(S, [-.95, -.6, -.25, .1, .45, .8, 1.15], lambda i, y: (-17, 17) if i % 2 else (0, -30, 30), .80, .46, RD, "#5a2618", bone=b, seed=4, lift=.42, d=(0, 1, .12))
    p.on("Tail1", "Tail2"); p.horn([(0, 1.45, 1.35), (0, 1.68, 1.42), (0, 1.86, 1.58)], [.07, .055, .05], F1, seg=6, n=5); p.on("Tail3")
    for a in (0, 2.1, 4.2): p.fur((0, 1.86, 1.55), (math.cos(a), math.sin(a), .2), (math.cos(a) * .15, .25, 1), .50, .24, RD, "#5a2618", rows=3)
    # dau
    p.on("Chest", "Neck", "Head"); p.loft([(-.8, 1.36, .60, .55, .52), (-1.15, 1.32, .58, .52, .48)], F2, seg=12, glow=NC)
    p.on("Head"); p.den = 1.5
    p.loft([(-.95, 1.32, .56, .52, .46), (-1.25, 1.30, .60, .52, .44), (-1.50, 1.24, .52, .42, .36), (-1.72, 1.14, .36, .27, .26), (-1.95, 1.08, .27, .21, .21)], lambda c, n, s: mix(F1, TN, .9 if (c.y < -1.4 and (abs(c.x) > .26 or c.z < 1.1)) else .15), seg=14, glow=NC)
    p.loft([(-1.90, 1.09, .25, .20, .19), (-1.98, 1.09, .31, .25, .23), (-2.10, 1.10, .31, .25, .23), (-2.14, 1.10, .26, .20, .18)], lambda c, n, s: mix("#c0604a", "#e08a6c", .5 + .5 * n.z), seg=12, pw=2.5)
    for s in (1, -1):
        p.ball((s * .12, -2.135, 1.10), (.055, .03, .085), "#5a2118", 8, 5)
        p.eye(s, (s * .30, -1.53, 1.48), .115, (s * .35, -1, .05), "#f6ead2", "#5a2a14", ri=.60, lid=F1, look=(-s * .2, -.1), tilt=24, low=.6)
        p.fur((s * .10, -1.62, 1.60), (s * .1, -1, .5), (s * 1, .18, .34), .48, .13, F2, "#2a1610", rows=3, veins=False, th=.35)
        for i, (x, z, L) in enumerate(((.46, 1.28, .52), (.44, 1.08, .55), (.32, .92, .50))): p.fur((s * x, -1.42, z), (s, -.7, -.1), (s * .55, .55, -.45 - i * .2), L, .30, TN, "#9a6a3e", rows=3)
        # tai + nanh
        p.fur((s * .42, -1.10, 1.70), (s * .35, -1, .3), (s * .75, .1, 1), .62, .36, "#8a5236", F2, rows=4, veins=False); p.fur((s * .45, -1.16, 1.75), (s * .35, -1, .3), (s * .75, .1, 1), .42, .20, "#d08a66", "#a8604a", rows=3, veins=False)
        p.horn([(s * .24, -1.80, 1.0), (s * .50, -1.98, .92), (s * .66, -2.02, 1.12), (s * .60, -1.98, 1.42)], [.085, .115, .09, .01], lambda c, n, t: mix("#cda670", "#f6e7c4", min(1, t[0] * 2)), seg=8, n=10)
    for x, L in ((0, .85), (.2, .7), (-.2, .7)): p.fur((x, -1.42, 1.70), (x, -.7, 1), (x * .8, .9, .75), L, .34, "#bd5530", "#6a2b1a", lift=.2)
    p.on("Jaw"); p.loft([(-1.2, 1.0, .34, .10, .18), (-1.6, .95, .28, .08, .14), (-1.88, .95, .18, .06, .09)], lambda c, n, s: mix(TN, "#8a4a3c", .8 if n.z > .4 else 0), seg=10, glow=NC); p.den = 1
    for x in (-.14, 0, .14): p.fur((x, -1.5, .92), (0, -1, -.3), (x, .1, -1), .42, .20, TN, "#9a6a3e", rows=3)
    for n, (h, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low"); q = 1.0 if n[0] == "F" else 1.05
        p.loft([(.16, a.y, .17, .18, .18, a.x), (.42, a.y, .19, .20, .20, a.x), (.72, a.y, .27 * q, .31 * q, .31 * q, a.x), (1.05, a.y, .25 * q, .32 * q, .32 * q, a.x * .92)], lambda c, m, t: mix(F1, F2, .3) if c.z > .4 else TN, seg=9, axis="z", glow=NC)
        p.on(n + "_Low")
        for i in range(5): t = 2 * pi * i / 5; p.fur((a.x + math.cos(t) * .16, a.y + math.sin(t) * .17, .52), (math.cos(t), math.sin(t), .1), (math.cos(t) * .25, math.sin(t) * .25, -1), .30, .24, F1, F2, rows=3, veins=False)
        p.on(n + "_Foot")
        for s in (1, -1): p.H([(a.x + s * .02 + dx * s, a.y + dy, z) for dx, dy, z in ((0, -.26, 0), (.15, -.24, 0), (.18, .10, 0), (0, .14, 0), (.01, -.16, .20), (.13, -.12, .22), (.15, .10, .22), (0, .12, .22))], "#3a2c28", bev=0, edge=.3)
    p.moves(stride=.42, drop=.62, headlow=22, tail=.6)
    return p.fin(.9 * H * .92)


@cre
def elite_stone_rhino():
    p = PH("elite_stone_rhino", edge=.02); p.tex = 1024; p.u = .85; p.face = (0, -1.9, 1.35)
    K, K2, SD = "#5b5864", "#403d48", "#cbb089"
    p.rig4((.80, -.70, 1.15, .14, .68, .24), (.78, 1.10, 1.12, -.14, .66, .24), [(0, 1.75, 1.45), (0, 1.92, 1.15), (0, 1.98, .90), (0, 2.0, .60)], (0, -1.0, 1.45), (0, -1.35, 1.38), (0, -1.5, 1.02), (0, 1.1, 1.45), (0, -.6, 1.5))
    S = [(-1.25, 1.46, .62, .56, .54), (-.8, 1.48, .92, .80, .74), (-.1, 1.48, 1.06, .88, .80), (.7, 1.46, 1.04, .84, .76), (1.35, 1.40, .84, .68, .64), (1.75, 1.38, .46, .40, .40)]
    b = bone_q(-.25, .5); p.on("Hips", "Spine", "Chest"); p.loft(S, lambda c, n, s: mix(K, K2, .5 - .5 * n.z), seg=16, glow=NC)
    for y in (-.55, .15, .85): p.on(b(y)); p.tube([p.on_l(S, y, a)[0] for a in (-150, -110, -70, 70, 110, 150)][:3], .05, K2, seg=5, n=5, edge=0); p.tube([p.on_l(S, y, a)[0] for a in (150, 110, 70)], .05, K2, seg=5, n=5, edge=0)
    # song lung: tam da cat xep ngoi
    for i, (y, w) in enumerate(((1.45, .62), (1.02, .78), (.56, .90), (.10, .94), (-.36, .90), (-.80, .78))):
        p.on(b(y)); c, n = p.on_l(S, y, 0)
        p.slab(c + n * .06 + V((0, 0, .02 * i)), n + V((0, .35, 0)), [(-w * .55, -.30), (0, -.42), (w * .55, -.30), (w * .5, .12), (0, .34), (-w * .5, .12)], .26, (SD, "#bfa27a")[i % 2], up=(0, -1, 0), bulge=.05, bev=.028, edge=.6)
        for s in (1, -1): c, n = p.on_l(S, y, s * 34); p.slab(c + n * .04, n, chop(.46, .50, .24, i), .20, ("#bfa27a", SD)[i % 2], bev=.022, edge=.6)
    # tang da hong + day thung + reu
    p.on("Spine")
    for s in (1, -1):
        c, n = p.on_l(S, .05, s * 78); p.slab(c + n * .10, n, chop(1.12, .98, .24, 5), .44, ROCK2, bulge=.05, bev=.04, edge=.8); p.moss2(c + n * .34 + V((0, 0, .20)), .34, 3, n + V((0, 0, .6)), 7)
        for dy in (-.38, .40): p.rope([p.on_l(S, .05 + dy, s * a)[0] + p.on_l(S, .05 + dy, s * a)[1] * o for a, o in ((28, .12), (50, .30), (78, .40), (104, .30), (124, .08))], .060, n=12)
        p.rope([c + n * .36 + V((0, y, -.28 - .04 * math.cos(y * 4))) for y in (-.62, -.3, 0, .3, .62)], .055, n=9)
    p.tube([p.on_l(S, .55, a)[0] * 1.0 + p.on_l(S, .55, a)[1] * .02 for a in range(70, 291, 20)], .06, "#7a5638", seg=5, n=14, flatk=1, up=(0, 1, 0), edge=0)
    p.on("Hips", "Tail1", "Tail2"); p.horn([(0, 1.7, 1.45), (0, 1.94, 1.15), (0, 1.98, .90)], [.09, .06, .05], K, seg=6, n=5, glow=NC); p.on("Tail3")
    for a in (0, 2.1, 4.2): p.fur((0, 1.98, .95), (math.cos(a), math.sin(a), .1), (0, .1, -1), .42, .20, K2, "#2a2730", rows=3)
    # dau
    p.on("Chest", "Neck", "Head"); p.loft([(-1.0, 1.46, .72, .62, .60), (-1.4, 1.40, .64, .54, .52)], K, seg=12, glow=NC)
    p.on("Head"); p.den = 1.5
    HD = [(-1.25, 1.40, .60, .50, .46), (-1.6, 1.34, .60, .44, .40), (-1.95, 1.18, .48, .34, .30), (-2.25, 1.02, .42, .28, .24), (-2.45, .98, .34, .20, .18), (-2.52, .97, .22, .12, .10)]
    p.loft(HD, lambda c, n, s: mix(K2, "#6d6a76", .5 + .5 * n.z), seg=14, glow=NC)
    p.slab((0, -1.62, 1.76), (0, -.55, 1), [(0, -.36), (.34, -.08), (.28, .28), (-.28, .28), (-.34, -.08)], .16, SD, up=(0, 1, .5), bev=.02, edge=.6)
    for s in (1, -1):
        p.eye(s, (s * .50, -1.80, 1.42), .095, (s * .75, -.65, .1), "#ff9a1c", "#ff7a0a", ri=.75, glow=.6, lid=K, tilt=22, low=.5); p.ball((s * .20, -2.46, 1.04), (.05, .04, .045), "#25222a", 6, 4)
        p.fur((s * .42, -1.35, 1.74), (s * .5, -1, .3), (s * .55, .15, 1), .56, .34, K, K2, rows=4, veins=False); p.fur((s * .44, -1.41, 1.80), (s * .5, -1, .3), (s * .55, .15, 1), .38, .18, "#a9757a", "#6d4a52", rows=3, veins=False)
        p.slab((s * .56, -1.42, 1.38), (s, -.25, .1), chop(.44, .5, .26, 2), .16, SD, bev=.02, edge=.6)
    p.put(p.bevel(p.hull([(x, y, z) for x, y, z in ((-.21, -2.02, 1.40), (.21, -2.02, 1.40), (-.17, -2.40, 1.22), (.17, -2.40, 1.22), (-.13, -2.32, 1.85), (.13, -2.32, 1.85), (-.12, -2.56, 1.68), (.12, -2.56, 1.68))], 5), .025), "#8d8a8e", edge=.9, var=.12)
    p.put(p.bevel(p.hull([(x, y, z) for x, y, z in ((-.13, -2.30, 1.80), (.13, -2.30, 1.80), (-.12, -2.56, 1.66), (.12, -2.56, 1.66), (-.06, -2.38, 2.25), (.06, -2.38, 2.25), (0, -2.58, 2.10), (0, -2.34, 2.62))], 5), .02), "#aaa6a4", edge=.9, var=.12)
    p.crystal((0, -1.92, 1.55), (0, -2.02, 1.98), .13, ("#8d8a8e", "#b5b0ac"), seg=5, glow=0, bev=.012)
    p.on("Jaw"); p.loft([(-1.5, 1.02, .40, .10, .20), (-1.95, .90, .36, .08, .16), (-2.3, .84, .26, .06, .10)], K2, seg=10, glow=NC); p.den = 1
    for n, (h, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low"); q = 1.0 if n[0] == "F" else 1.05
        p.loft([(.18, a.y, .28, .29, .29, a.x), (.50, a.y, .30, .31, .31, a.x), (.85, a.y, .38 * q, .42 * q, .42 * q, a.x), (1.28, a.y, .34 * q, .42 * q, .42 * q, a.x * .93)], lambda c, m, t: mix(K, K2, .5 - .5 * m.z), seg=10, axis="z", glow=NC)
        p.on(n + "_Low"); p.tube(ell(a.x, a.y, .44, .32, .33, 10), .055, "#8a5a38", seg=5, n=12, closed=True, flatk=1.6, edge=.3)
        paw(p, n, .62, K, "#d9c49c", cn=3, cr=.12, ch=.15, spread=44, z=.22)
    p.moves(stride=.42, drop=.60, headlow=24, tail=.7)
    return p.fin(1.5 * H * .80)


def arms(p, A, r, col, elbow=1.0):  # tay ong lien khoi, trong so tron
    sh, el, wr, tip = A
    for s, q in ((1, "L"), (-1, "R")):
        M = lambda v: (s * v[0], v[1], v[2]); p.on("Chest", "Clav" + q, "Arm" + q, "Fore" + q)
        p.tube([M((sh[0] * .72, sh[1], sh[2] + .02)), M(sh), M(tuple((a + b) / 2 for a, b in zip(sh, el))), M(el), M(tuple((a + b) / 2 for a, b in zip(el, wr))), M(wr)], r, col, seg=10, n=13, up=(0, 1, 0), edge=0, var=.03, glow=NC)


def fist(p, s, q, wr, tip, r, col, glove=None, open_=0.0):  # ban tay chibi: long tay + 3 ngon + ngon cai, ngon cong vao truoc / trong
    p.on("Hand" + q); w, t = V((s * wr[0], wr[1], wr[2])), V((s * tip[0], tip[1], tip[2])); d = (t - w).normalized(); m = w + (t - w) * .45
    M = d.to_track_quat("Z", "Y").to_matrix(); p.ball(m, (r * .92, r * .80, (t - w).length * .55), glove or col, 9, 6, M=M, glow=NC)
    f = V((0, -1, 0)); i_ = V((-s, 0, 0))
    for k in (-1, 0, 1):
        o = w + (t - w) * .80 + f * (r * .55 * k + r * .05); p.tube([o, o + d * r * .62 + i_ * r * .10, o + d * r * (.85 + .5 * open_) - i_ * r * (.45 - open_)], [r * .33, r * .32, r * .27], col, seg=6, n=5, edge=0, var=.02) if 0 else p.tube([o - i_ * r * .1, o + d * r * .55 - i_ * r * .02, o + d * r * (.75 + .5 * open_) + i_ * r * (.42 - .3 * open_)], [r * .33, r * .33, r * .27], col, seg=6, n=5, edge=0, var=.02)
    o = w + (t - w) * .42 + f * r * .72; p.tube([o, o + f * r * .32 + d * r * .38 + i_ * r * .25, o + f * r * .22 + d * r * .78 + i_ * r * .5], [r * .32, r * .31, r * .25], col, seg=6, n=4, edge=0, var=.02)


def skirt(p, z, rx, ry, n, L, W, ca, cb, y0=0, seed=0, out=.18, phase=0, tag=None, **kw):
    for i in range(n):
        a = 2 * pi * (i + phase) / n; d = V((math.cos(a), math.sin(a), 0)); x = math.cos(a) * rx
        p.on("Hips") if abs(x) < rx * .25 else p.on("Hips", "BL_Up" if x > 0 else "BR_Up")
        p.fur((x, y0 + math.sin(a) * ry, z), d + V((0, 0, .1)), d * out + V((0, 0, -1)), L * (1 + .10 * ((i * 7) % 3 - 1)), W, ca, cb, lift=.02, **kw)


@cre
def enemy_wild_monkey():
    p = PH("enemy_wild_monkey", edge=.02); p.tex = 512; p.u = .55; p.face = (0, -.25, 1.75)
    F1, F2, SK, SK2 = "#a14a2c", "#5c2517", "#e0a06c", "#b06f44"
    A = ((.38, .02, 1.34), (.60, .04, .98), (.72, -.06, .62), (.76, -.10, .36))
    TL = [(0, .22, .72), (0, .62, .50), (.02, .95, .85), (.04, .80, 1.22)]
    p.rig2((0, .02, .74), (0, 0, 1.10), (0, -.02, 1.42), (0, -.05, 1.54), (0, -.20, 1.56), (.21, .02, .66, -.05, .40, .13), A, TL)
    p.on("Hips", "Spine", "Chest")
    S = [(.55, .03, .24, .22, .20), (.72, .03, .29, .25, .23), (.92, .02, .30, .24, .24), (1.15, .0, .38, .27, .28), (1.34, .0, .36, .25, .24), (1.47, -.01, .20, .17, .16)]
    p.loft(S, lambda c, n, s: mix(F1, SK, 1 if n.y < -.55 and abs(c.x) < .24 and c.z > .74 else 0) if n.y < .3 else mix(F1, F2, .3), seg=14, axis="z", glow=NC)
    arms(p, A, [.13, .15, .125, .11, .125, .10], lambda c, n, t: mix(F2, F1, .5 + .4 * n.z))
    for s, q in ((1, "L"), (-1, "R")):
        fist(p, s, q, A[2], A[3], .125, SK, open_=.3); p.on("Fore" + q)
        for i in range(6): a = i * pi / 3; d = V((math.cos(a), math.sin(a), 0)); c = V((s * .705, -.05, .74)) + d * .11; p.fur(c, d, (s * .1 + d.x * .3, d.y * .3, -1), .22, .15, F1, F2, rows=3)
        for z, r in ((.88, .150), (.79, .150)): p.tube([V((s * (.645 + (.88 - z) * .28), -.02 , z)) + V((math.cos(a) * r, math.sin(a) * r, .02 * math.sin(3 * a))) for a in [2 * pi * i / 9 for i in range(9)]], .030, "#8f9a35", seg=5, n=14, closed=True, edge=0)
        for a in (.4, 2.4, 4.4): p.fur((s * .665 + math.cos(a) * .15, -.02 + math.sin(a) * .15, .84), (math.cos(a), math.sin(a), .1), (s * .5, 0, .8), .20, .10, "#b3bd4c", "#6d7a26", rows=3)
        p.on("Arm" + q)
        for i, (a, z) in enumerate(((0, 1.36), (1.2, 1.32), (-1.2, 1.32), (0, 1.22), (2.2, 1.28))): d = V((s * math.cos(a), math.sin(a), .25)); p.fur(V((s * .43, .02, z)) + d * .10, d, (s * .35 + d.x * .2, d.y * .3, -1), .34, .20, F1, F2, rows=3)
        # chan
        n = "B" + q; h, k, a_, _ = p.legs[n]; p.on("Hips", n + "_Up", n + "_Low")
        p.loft([(.10, .03, .095, .10, .10, a_.x), (.24, .03, .105, .11, .11, a_.x), (.44, .01, .14, .15, .15, a_.x), (.66, .02, .16, .17, .17, a_.x * .85)], lambda c, m, t: mix(F2, F1, .5 + .5 * m.z), seg=9, axis="z", glow=NC)
        p.on(n + "_Foot"); p.ball((a_.x, -.03, .075), (.115, .18, .085), SK, 9, 5, zmin=.0, glow=NC)
        for i in (-1, 0, 1): p.ball((a_.x + i * .072, -.19 + abs(i) * .02, .055), (.045, .06, .052), SK, 7, 4, zmin=0)
        p.on(n + "_Low")
        for i in range(5): t = i * 1.257; p.fur((a_.x + math.cos(t) * .10, .03 + math.sin(t) * .10, .26), (math.cos(t), math.sin(t), .1), (math.cos(t) * .3, math.sin(t) * .3, -1), .18, .14, F1, F2, rows=3)
    p.on("Hips", "Tail1", "Tail2", "Tail3"); p.tube([(0, .20, .70), (0, .50, .50), (.02, .82, .58), (.03, .96, .88), (.04, .84, 1.18), (.04, .62, 1.18), (.04, .60, 1.02)], [.085, .08, .075, .07, .065, .06, .03], lambda c, n, t: mix(F2, F1, .5 + .4 * n.z), seg=8, n=20, up=(1, 0, 0), edge=0, var=.02, glow=NC)
    # dai lung + kho + day xuong
    p.on("Hips"); p.rope(ell(0, .02, .74, .31, .265, 12), .034, closed=True, n=20); skirt(p, .73, .27, .24, 9, .30, .19, "#c99a5c", "#7e5430", y0=.02, rows=3, phase=.25)
    p.on("Chest"); p.tube([(-.20, -.12, 1.42), (-.13, -.26, 1.28), (0, -.32, 1.20), (.13, -.26, 1.28), (.20, -.12, 1.42), (0, .20, 1.44)], .018, "#6b3f28", seg=5, n=16, closed=True, edge=0)
    p.tube([(-.07, -.335, 1.17), (.07, -.335, 1.17)], .024, BONE, seg=6, n=2, edge=0)
    for x in (-1, 1):
        for z in (-1, 1): p.ball((x * .08, -.335, 1.17 + z * .022), .030, BONE, 6, 4)
    # dau
    p.on("Neck", "Head"); p.loft([(1.38, 0, .19, .16, .16), (1.52, -.02, .20, .18, .17)], F2, seg=10, axis="z", glow=NC)
    p.on("Head"); p.den = 1.6
    p.ball((0, -.02, 1.76), (.285, .27, .27), F1, 14, 9, glow=NC); p.ball((0, -.18, 1.80), (.225, .135, .125), SK, 12, 7); p.ball((0, -.20, 1.62), (.215, .165, .125), SK, 12, 7)
    p.ball((0, -.335, 1.70), (.055, .035, .035), "#c9835a", 8, 5)
    p.tube([(-.13, -.325, 1.575), (-.05, -.362, 1.60), (.05, -.362, 1.60), (.13, -.325, 1.575)], .013, "#5a2a1c", seg=5, n=8, edge=0)
    for s in (1, -1):
        p.ball((s * .025, -.362, 1.695), .012, "#5a2a1c", 5, 3); p.fang((s * .105, -.335, 1.575), (s * .11, -.355, 1.66), .022, col="#fff3d8")
        p.eye(s, (s * .092, -.300, 1.79), .048, (s * .18, -1, -.02), "#f8ecd4", "#7a3a14", ri=.62, lid=SK2, tilt=24, low=.62); p.fur((s * .02, -.330, 1.835), (0, -1, .35), (s, .12, .38), .22, .075, F2, "#3a160e", rows=3, veins=False, th=.4)
        p.ball((s * .30, -.02, 1.74), (.045, .085, .10), SK2, 9, 6, M=Matrix.Rotation(s * .35, 3, "Z")); p.ball((s * .315, -.045, 1.74), (.03, .055, .07), SK, 8, 5, M=Matrix.Rotation(s * .35, 3, "Z"))
        for i, (y, z, L) in enumerate(((-.10, 1.92, .30), (.06, 1.88, .34), (.14, 1.74, .34), (.14, 1.58, .32), (-.10, 1.52, .20))): p.fur((s * .22, y, z), (s, y * 2, .4), (s * .35, .9, -.15 + (z - 1.7)), L, .17, F1, F2, rows=3, lift=.35)
    for x, y, L, up in ((0, -.18, .42, 1.0), (.10, -.14, .36, .8), (-.10, -.14, .36, .8), (.05, .02, .42, .5), (-.05, .02, .42, .5), (0, .14, .44, .0), (.10, .18, .40, -.4), (-.10, .18, .40, -.4), (0, .22, .42, -.7)): p.fur((x, y, 1.76 + .26 * math.cos(y * 3.2)), (x * 2, y * 3, 1), (x * 1.2, .55, up), L, .22, "#b9552f", F2, rows=4, lift=.15)
    p.on("Jaw"); p.ball((0, -.20, 1.535), (.15, .12, .055), SK2, 10, 5, glow=NC); p.den = 1
    for x in (-.12, .12, 0): p.on("Chest"); p.fur((x, -.20, 1.42), (0, -1, .3), (x * 1.5, -.1, -1), .20, .15, F1, F2, rows=3)
    p.on("Chest")
    for i in range(9): a = pi * (i + .5) / 9; z = 1.40 - .16 * (i % 2); p.fur((math.cos(a) * .27, math.sin(a) * .20, z), (math.cos(a), math.sin(a), .2), (math.cos(a) * .2, math.sin(a) * .2, -1), .42, .24, F1, F2, rows=3)
    p.moves2(stride=.42, tail=True, run=.56, lean=14)
    e = ease
    def th(t):  # nem da: tha o 50%
        w = e(t, [(0, 0), (.36, 1), (.42, 1), (.52, 0), (1, 0)]); r = e(t, [(.42, 0), (.55, 1), (.7, .8), (1, 0)])
        return {"Hips": ((0, 0, -16 * w + 14 * r), (0, .10 * w - .16 * r, -.06 * w - .08 * r)), "Spine": (-6 * w + 10 * r, 0, -10 * w + 10 * r), "Chest": (-8 * w + 14 * r, 0, -16 * w + 18 * r), "Head": (4 * w - 10 * r, 0, 24 * w - 24 * r), "ArmR": (-178 * w - 62 * r, 10 * w, 0), "ForeR": (55 * w - 12 * r, 0, 0), "ArmL": (-55 * w + 30 * r, -14 * w, 0), "ForeL": (-40 * w, 0, 0), "Jaw": (18 * r, 0, 0), "Tail1": (12 * w - 12 * r, 0, 10 * w)}
    p.act("attack", 1.0, th, lambda t: {"BL": (0, -.22 * e(t, [(.1, 0), (.4, 1), (.8, 1), (1, 0)]), .12 * math.sin(pi * min(1, max(0, (t - .1) / .3))))}, False)
    return p.fin(.9 * H)


@cre
def boss_stonehorn_king():
    p = PH("boss_stonehorn_king", edge=.02); p.tex = 1024; p.face = (0, -.8, 3.55); p.u = .95
    F1, F2, SK, ST, ST2 = "#a9512d", "#5e2716", "#c68a5e", "#5c555b", "#6d666a"
    A = ((1.30, .02, 3.02), (1.72, .02, 2.28), (1.92, -.14, 1.52), (1.95, -.24, .92))
    p.rig2((0, .05, 1.62), (0, .02, 2.5), (0, -.10, 3.18), (0, -.30, 3.40), (0, -.62, 3.38), (.62, .05, 1.35, -.08, .82, .28), A)
    p.on("Hips", "Spine", "Chest")
    S = [(1.15, .06, .78, .62, .60), (1.55, .05, .92, .72, .68), (1.95, .04, .90, .70, .70), (2.45, .04, 1.10, .82, .82), (2.9, .04, 1.16, .82, .78), (3.2, .02, .86, .62, .58), (3.38, 0, .5, .4, .4)]
    p.loft(S, lambda c, n, s: "#6b4438" if n.y < -.3 and 1.7 < c.z < 3.0 else mix(F2, F1, .4 + .4 * n.z), seg=16, axis="z", glow=NC)
    # nguc da + loi cam
    p.on("Chest")
    for s in (1, -1):
        for x, z, w, h, r in ((.55, 2.62, .72, .44, .15), (.62, 2.28, .62, .34, .35), (.24, 2.12, .40, .28, .1)): p.slab((s * x, -.74 + abs(x) * .16, z), (s * x * .55, -1, .05), chop(w, h, .28, int(z * 10)), .20, ("#594b4c", "#6b5a57")[int(z * 10) % 2], roll=-s * r, bev=.028, edge=.6)
    p.slab((0, -.82, 2.62), (0, -1, .05), [(0, -.42), (.30, -.10), (.34, .18), (.12, .30), (0, .22), (-.12, .30), (-.34, .18), (-.30, -.10)], .22, lambda q, m, t: mix("#ff7a10", "#ffd24a", min(1, max(0, 1.1 - (V(q) - V((0, -.9, 2.62))).length * 2.2))), glow=1.0, bev=.02, edge=0, bulge=.06)
    # vong rang co + bom long nguc
    for i in range(9): a = -pi / 2 + (i - 4) * .30; p.fur((math.cos(a) * .80, math.sin(a) * .66 - .06, 3.08 - .02 * abs(i - 4)), (math.cos(a), math.sin(a), .35), (math.cos(a) * .35, math.sin(a) * .35, -1), .50 - .02 * abs(i - 4), .24, BONE, "#c9a469", rows=4, veins=False, th=.35)
    # long lung to nhu cu thong
    for k, (z, n, L, W) in enumerate(((1.95, 5, .95, .52), (2.3, 6, 1.0, .56), (2.65, 7, 1.0, .58), (3.0, 6, 1.0, .58), (3.3, 5, .95, .55))):
        for i in range(n): a = pi / 2 + (i - (n - 1) / 2) * (2.3 / n); r = float(np.interp(z, [q[0] for q in S], [q[2] for q in S])); ry = float(np.interp(z, [q[0] for q in S], [q[3] for q in S])); p.on("Chest" if z > 2.2 else "Spine"); p.fur((math.cos(a) * r * .95, .04 + math.sin(a) * ry * .98, z), (math.cos(a), math.sin(a), .25), (math.cos(a) * .15, .15, -1), L, W, F1, F2, lift=.18, seed=0) if 0 else p.fur((math.cos(a) * r * .95, .04 + math.sin(a) * ry * .98, z), (math.cos(a), math.sin(a), .25), (math.cos(a) * .15, .15, -1), L, W, mix(F1, "#c86a3c", .3 * (k % 2)), F2, lift=.18)
    # tay
    arms(p, A, [.46, .50, .42, .36, .38, .32], lambda c, n, t: mix(F2, F1, .5 + .4 * n.z))
    for s, q in ((1, "L"), (-1, "R")):
        M = lambda x, y, z: V((s * x, y, z))
        p.on("Clav" + q)  # giap vai da
        E = (tuple(M(1.36, .02, 3.02)), (.66, .66, .58)); p.ball(E[0], tuple(r * .92 for r in E[1]), "#3f393f", 12, 7)
        for i, (az, el, w, h) in enumerate(((-90, 34, .74, .66), (-38, 40, .78, .70), (22, 40, .78, .70), (82, 36, .74, .66), (-66, -10, .74, .52), (-10, -6, .80, .56), (48, -8, .74, .54), (0, 82, .95, .85))): c, n = p.on_e(E, az if s > 0 else 180 - az, el); p.slab(c, n, chop(w, h, .22, i), .20, (ST, ST2)[i % 2], bulge=.03, bev=.03, edge=.7)
        c, n = p.on_e(E, -52 if s > 0 else 232, 18); p.den = 1.6; p.slab(c + n * .10, n, chop(.68, .66, .16, 4), .16, ST, edge=.5, bev=.02, dec="tealkey0_glow", ds=.78); p.den = 1
        c, n = p.on_e(E, 0 if s > 0 else 180, 72); p.moss2(c + n * .14, .42, 3, n, 8)
        p.on("Arm" + q)
        for i in range(8): a = i * pi / 4; d = V((math.cos(a), math.sin(a), 0)); p.fur(M(1.52, .02, 2.62 - .10 * (i % 2)) + d * .40, d + V((0, 0, .1)), (s * .30 + d.x * .15, d.y * .15, -1), .72, .42, F1, F2, lift=.12)
        p.on("Fore" + q)  # bao tay da + dai teal
        ax = (M(*A[2]) - M(*A[1])).normalized(); o = M(*A[1]); R = ax.to_track_quat("Z", "Y").to_matrix().to_4x4()
        for z0, z1, r0, r1, col in ((.02, .30, .50, .54, ST), (.28, .52, .55, .57, ST2), (.62, .86, .57, .52, ST)): p.lathe([(r0 * .9, z0), (r0, z0 + .03), (r1, z1 - .03), (r1 * .9, z1)], col, seg=9, M=Matrix.Translation(o) @ R, flat=True, edge=.7, var=.12, bev=.02)
        p.lathe([(.50, .50), (.585, .52), (.585, .63), (.50, .65)], "#27b8ac", seg=9, M=Matrix.Translation(o) @ R, glow=.45, edge=0)
        for a in (-.9, -.2, .5): d = V((s * math.cos(a), math.sin(a), 0)); c = o + ax * .10 + d * .50; p.fang(c + V((0, 0, .32)), c + d * .18 + V((0, 0, -.38)), .13, tuple(d * .12))
        fist(p, s, q, A[2], A[3], .40, SK, glove="#4c464c")
        # chan
        n = "B" + q; h, k, a_, _ = p.legs[n]; p.on("Hips", n + "_Up", n + "_Low")
        p.loft([(.20, .05, .34, .36, .36, a_.x), (.55, .05, .37, .39, .39, a_.x), (.95, .03, .44, .46, .46, a_.x), (1.35, .05, .46, .48, .48, a_.x * .88)], lambda c, m, t: mix("#3f3238", "#5a484a", .5 + .5 * m.z), seg=12, axis="z", glow=NC)
        p.on(n + "_Low"); p.tube(ell(a_.x, .05, .46, .44, .46, 12, .03), .085, BONE2, seg=6, n=16, closed=True, flatk=1.5, edge=.5, dec=[p.tex3("crackle", .8)])
        p.on(n + "_Foot"); p.lathe([(.44, 0), (.46, .06), (.44, .30), (.36, .36)], ST, seg=11, M=Matrix.Translation((a_.x, -.02, 0)) @ Matrix.Diagonal((1, 1.12, 1, 1)), edge=.6, flat=True)
        for i in (-1.5, -.5, .5, 1.5): p.ball((a_.x + i * .20, -.48 + abs(i) * .05, .13), (.115, .18, .15), SK, 8, 5, zmin=0)
    # that lung + vay long + ngoc
    p.on("Hips"); p.tube(ell(0, .05, 1.78, .96, .76, 14), .085, BONE2, seg=6, n=22, closed=True, flatk=1.4, edge=.5); p.tube(ell(0, .05, 1.64, .97, .77, 14), .06, "#5b4238", seg=6, n=22, closed=True, edge=.3)
    skirt(p, 1.58, .88, .68, 13, .98, .50, F1, F2, y0=.05); skirt(p, 1.66, .95, .74, 11, .62, .34, BONE, "#c9a469", y0=.05, phase=.5, veins=False, th=.2, rows=3)
    p.on("Hips"); p.fur((0, -.76, 1.60), (0, -1, 0), (0, -.05, -1), .95, .44, F1, F2, lift=.0); p.gem((0, -.86, 1.74), (0, -1, 0), .36, glow=.6)
    # dau: mat khi + nanh + sung
    p.on("Chest", "Neck", "Head"); p.loft([(3.05, -.05, .62, .52, .52), (3.35, -.22, .52, .46, .46)], F2, seg=12, axis="z", glow=NC)
    p.on("Head"); p.den = 1.7
    p.ball((0, -.36, 3.66), (.46, .42, .46), "#6b4334", 14, 9, glow=NC); p.ball((0, -.66, 3.72), (.36, .20, .22), "#8a5a44", 12, 7); p.ball((0, -.72, 3.46), (.34, .24, .19), "#b98a6a", 12, 7)
    p.ball((0, -.93, 3.60), (.12, .07, .065), "#8a5a44", 8, 5)
    p.tube([(-.20, -.90, 3.38), (-.08, -.955, 3.41), (.08, -.955, 3.41), (.20, -.90, 3.38)], .022, "#3c201a", seg=5, n=8, edge=0)
    for s in (1, -1):
        p.ball((s * .055, -.985, 3.59), .022, "#3c201a", 5, 3)
        p.eye(s, (s * .17, -.845, 3.765), .070, (s * .2, -1, -.02), "#ffb52a", "#ff8a0a", ri=.72, glow=.8, lid="#6b4334", tilt=26, low=.55)
        p.fur((s * .03, -.88, 3.84), (0, -1, .4), (s, .15, .36), .42, .15, "#4a2a20", "#2c1712", rows=3, veins=False, th=.45)
        p.horn([(s * .24, -.82, 3.36), (s * .46, -1.0, 3.30), (s * .60, -1.02, 3.48), (s * .52, -.98, 3.72)], [.10, .135, .11, .015], lambda c, n, t: mix("#cda670", "#f6e7c4", min(1, t[0] * 2)), seg=8, n=10)
        # sung da: ngang ra roi vong len
        Q = [(s * .26, -.36, 3.92), (s * .72, -.38, 3.92), (s * 1.22, -.40, 4.02), (s * 1.60, -.42, 4.38), (s * 1.62, -.44, 4.82), (s * 1.38, -.46, 5.18)]
        p.tube(Q, [.26, .30, .36, .34, .22, .03], lambda c, n, t: mix("#5f575a", "#9a8f8a", min(1, max(0, .35 + .4 * n.z + .25 * t[0]))), seg=8, n=13, up=(0, 1, 0), flat=True, edge=.5, var=.12, dec=[p.tex3("crackle_dark", 1.0)])
        c = V((s * 1.44, -.76, 4.24)); p.slab(c, (s * .12, -1, .05), [(-.22, -.18), (.22, -.16), (.12, .30), (-.14, .20)], .10, ST, roll=-s * .3, edge=.4, bev=.015, dec="tealkey0_glow", ds=.80)
        for i, (y, z, L) in enumerate(((-.42, 3.98, .55), (-.20, 3.90, .7), (-.42, 3.50, .55), (-.30, 3.30, .6))): p.fur((s * .40, y, z), (s, -.1, .3), (s * .45, .8, -.35 if i > 1 else .1), L, .32, F1, F2)
    for x, y, L, up in ((0, -.62, .62, 1.2), (.16, -.52, .52, 1.0), (-.16, -.52, .52, 1.0), (.10, -.25, .8, .5), (-.10, -.25, .8, .5), (0, -.05, .95, -.1), (.24, .0, .9, -.4), (-.24, .0, .9, -.4)): p.fur((x, y, 4.06 - max(0, y + .3) * .35), (x, y + .4, 1), (x * 1.2, .7, up), L, .36, "#b85a30", F2, lift=.1)
    p.on("Jaw"); p.ball((0, -.66, 3.30), (.28, .22, .10), "#8a5a44", 10, 5, glow=NC); p.den = 1
    for x, L in ((-.20, .48), (.20, .48), (-.10, .62), (.10, .62), (0, .74)): p.fur((x, -.80, 3.30), (x, -1, .1), (x * .3, -.02, -1), L, .22, F1, F2)
    p.moves2(stride=.44, lift=.28, armk=.7, run=.72, lean=10, idle=2.6)
    e = ease; s1 = lambda t, ph=0: math.sin(2 * pi * (t + ph))
    def sweep(t):  # vung tay phai quet ngang: cham o 50%
        w = e(t, [(0, 0), (.36, 1), (.42, 1), (.52, 0), (1, 0)]); r = e(t, [(.42, 0), (.58, 1), (.72, .9), (1, 0)])
        return {"Hips": ((4 * w + 4 * r, 0, -20 * w + 20 * r), (0, .10 * w - .2 * r, -.12 * w - .16 * r)), "Spine": (4 * w + 6 * r, 0, -18 * w + 20 * r), "Chest": (4 * w + 8 * r, 0, -24 * w + 30 * r), "Head": (0, 0, 44 * w - 44 * r), "Neck": (0, 0, 10 * w - 12 * r), "ArmR": (-20 * w - 62 * r, 78 * w + 20 * r, 0), "ForeR": (-20 * w - 14 * r, 0, 0), "ArmL": (18 * w + 24 * r, -18 * w - 24 * r, 0), "ForeL": (-40 * w - 30 * r, 0, 0), "Jaw": (22 * r, 0, 0)}
    p.act("sweep", 1.6, sweep, lambda t: {"BR": (0, -.30 * e(t, [(.40, 0), (.52, 1), (.8, 1), (1, 0)]), .12 * math.sin(pi * min(1, max(0, (t - .40) / .12))))}, False)
    def stomp(t):  # gio hai tay dap dat: cham o 50%
        w = e(t, [(0, 0), (.10, -.2), (.36, 1), (.42, 1.05), (.50, 0), (1, 0)]); r = e(t, [(.43, 0), (.50, 1), (.72, .9), (1, 0)])
        return {"Hips": ((-10 * w + 26 * r, 0, 0), (0, .08 * w - .06 * r, .10 * w - .52 * r)), "Spine": (-8 * w + 16 * r, 0, 0), "Chest": (-10 * w + 20 * r, 0, 0), "Neck": (4 * w - 14 * r, 0, 0), "Head": (10 * w - 26 * r, 0, 0), "ArmL": (-165 * w - 62 * r, 12 * w, 0), "ArmR": (-165 * w - 62 * r, -12 * w, 0), "ForeL": (-28 * w - 6 * r, 0, 0), "ForeR": (-28 * w - 6 * r, 0, 0), "Jaw": (26 * max(0, w) + 10 * r, 0, 0)}
    p.act("stomp", 1.8, stomp, lambda t: {n: (s * .12 * e(t, [(.3, 0), (.5, 1), (.8, 1), (1, 0)]), 0, 0) for n, s in (("BL", 1), ("BR", -1))}, False)
    def charge(t):
        k = {"Hips": ((22, 3 * s1(t, .05), 5 * s1(t, .25)), (0, 0, -.22 + .05 * s1(2 * t, .1))), "Spine": (12, 0, 0), "Chest": (12, 0, -5 * s1(t, .25)), "Neck": (8, 0, 0), "Head": (6, 0, 0), "ArmL": (36 + 16 * s1(t, .25), -16, 0), "ArmR": (36 - 16 * s1(t, .25), 16, 0), "ForeL": (-46, 0, 0), "ForeR": (-46, 0, 0)}; return k
    def cf(t):
        o = {}
        for n, ph in (("BL", 0), ("BR", .5)):
            u = (t + ph) % 1
            if u < .45: o[n] = (0, .48 * (2 * u / .45 - 1), 0, 0)
            else: v = (u - .45) / .55; w = v * v * (3 - 2 * v); o[n] = (0, .48 * (1 - 2 * w), .36 * math.sin(pi * v), 26 * math.sin(2 * pi * v))
        return o
    p.act("charge", .5, charge, cf)
    p.act("recover", 1.4, lambda t: {"Hips": ((14, 0, 0), (0, 0, -.22 - .04 * s1(t))), "Spine": (10 - 2 * s1(t), 0, 0), "Chest": (12 - 3 * s1(t, -.05), 0, 0), "Neck": (12, 0, 0), "Head": (10 + 3 * s1(t, -.15), 4 * s1(t, .2), 0), "ArmL": (-34 + 3 * s1(t), 6, 0), "ArmR": (-34 + 3 * s1(t), -6, 0), "ForeL": (-10, 0, 0), "ForeR": (-10, 0, 0), "Jaw": (14 + 6 * s1(t), 0, 0)})
    p.clips["attack"] = p.clips["sweep"]
    return p.fin(2.8 * H)


@cre
def npc_chief_guide():
    p = PH("npc_chief_guide", edge=.02); p.tex = 1024; p.u = .50; p.face = (0, -.3, 1.35)
    SK, SK2, HR, HR2, GN, GN2, BR = "#e0935e", "#b9683c", "#c2b8b4", "#857a7a", "#6f8258", "#465539", "#6b4230"
    MOTIF["gkey"] = lambda: stroke([rot(KEY, 45, .76)], .055, "#dcc58e")
    A = ((.36, .02, 1.00), (.50, .02, .80), (.60, -.08, .58), (.63, -.12, .40))
    p.rig2((0, .02, .52), (0, .0, .84), (0, -.02, 1.06), (0, -.05, 1.14), (0, -.20, 1.20), (.17, .02, .44, -.03, .27, .10), A)
    p.on("Hips", "Spine", "Chest")
    S = [(.36, .03, .29, .26, .24), (.50, .03, .34, .30, .29), (.70, .02, .36, .31, .32), (.90, .01, .35, .28, .28), (1.04, 0, .26, .21, .20), (1.12, -.02, .16, .14, .14)]
    p.loft(S, lambda c, n, s: BR, seg=14, axis="z", glow=NC); arms(p, A, [.12, .13, .115, .10, .105, .09], lambda c, n, t: mix(SK2, SK, .6 + .4 * n.z))
    pr = [(q[2] * 1.0, q[0]) for q in S]
    # ao choang xanh: 2 lop vat phu quanh vai
    p.on("Chest", "Spine")
    G = [(1.10, .20, .18), (1.02, .38, .30), (.86, .45, .36), (.66, .48, .40), (.48, .52, .44)]
    N = 20; bm = bmesh.new(); st = bm.loops.layers.uv.new("st"); R = []
    for k, (z, rx, ry) in enumerate(G):
        row = []
        for i in range(N + 1):
            a = -pi / 2 + .55 + (2 * pi - 1.1) * i / N; jag = (.05 if i % 2 else -.03) if k == 4 else 0; w = 1 + (.03 * math.sin(i * 1.9) if k > 1 else 0)
            row.append((math.cos(a) * rx * w, .02 + math.sin(a) * ry * w, z + jag - (.12 * max(0, math.sin(a)) if k > 2 else 0)))
        R.append(row)
    vo = [[bm.verts.new(q) for q in r] for r in R]; vi = [[bm.verts.new((q[0] * .94, .02 + (q[1] - .02) * .94, q[2])) for q in r] for r in R]
    for a in range(4):
        for i in range(N): bm.faces.new((vo[a][i], vo[a + 1][i], vo[a + 1][i + 1], vo[a][i + 1])); bm.faces.new((vi[a][i + 1], vi[a + 1][i + 1], vi[a + 1][i], vi[a][i]))
    for i in range(N): bm.faces.new((vo[4][i], vi[4][i], vi[4][i + 1], vo[4][i + 1]))
    for i in (0, N):
        for a in range(4): bm.faces.new((vo[a][i], vi[a][i], vi[a + 1][i], vo[a + 1][i])[::1 if i else -1])
    orient(bm); p.put(bm, lambda c, n, t: mix(GN2, GN, min(1, max(0, .35 + .6 * n.z + .4 * (c.z - .4)))), edge=0, var=.03, flat=False, glow=NC, dec=[p.dec("gkey", (0, .5, .66), (0, 1, 0), .34, lim=.5), p.dec("gkey", (.42, .2, .62), (1, .5, 0), .22, lim=.75), p.dec("gkey", (-.42, .2, .62), (-1, .5, 0), .22, lim=.75)] and [p.dec("gkey", (0, .5, .66), (0, 1, 0), .34, lim=.5)])
    for s, q in ((1, "L"), (-1, "R")):
        p.on("Clav" + q)
        for i in range(8): a = i * pi / 4 + .2; d = V((s * math.cos(a) * .9, math.sin(a), 0)); c = V((s * .36, 0, 1.06)); p.fur(c + d * .07, (d.x * .8 + s * .3, d.y * .8, .8), d + V((0, 0, -.75)), .23, .115, BONE, "#c9a469", rows=4, veins=False, th=.32, lift=-.05)
        p.gem((s * .38, -.03, 1.13), (s * .5, -.45, .8), .085, glow=.5)
        p.on("Fore" + q); ax = (V((s * A[2][0], A[2][1], A[2][2])) - V((s * A[1][0], A[1][1], A[1][2]))); o = V((s * A[1][0], A[1][1], A[1][2]))
        for t, col in ((.15, BONE2), (.38, BR), (.60, BR), (.82, BONE2)): c = o + ax * t; M = ax.to_track_quat("Z", "Y").to_matrix(); p.tube([c + M @ V((math.cos(b) * .108, math.sin(b) * .108, 0)) for b in [2 * pi * i / 9 for i in range(9)]], .026, col, seg=5, n=12, closed=True, up=tuple(ax.normalized()), edge=.2)
        fist(p, s, q, A[2], A[3], .105, SK, open_=.5)
        n = "B" + q; h, k, a_, _ = p.legs[n]; p.on("Hips", n + "_Up", n + "_Low"); p.loft([(.08, .02, .085, .09, .09, a_.x), (.18, .02, .10, .10, .10, a_.x), (.30, .02, .115, .12, .12, a_.x), (.44, .02, .13, .14, .14, a_.x * .9)], SK, seg=9, axis="z", glow=NC)
        p.on(n + "_Low"); 
        for z in (.19, .225): p.tube(ell(a_.x, .02, z, .108, .108, 8), .02, BR, seg=5, n=10, closed=True, edge=0)
        p.on(n + "_Foot"); p.block([(a_.x + x * .115, y) for x, y in ((-1, .10), (-.9, -.20), (-.4, -.25), (.4, -.25), (.9, -.20), (1, .10), (.5, .14), (-.5, .14))], [(a_.x + x * .115, y) for x, y in ((-1, .10), (-.9, -.20), (-.4, -.25), (.4, -.25), (.9, -.20), (1, .10), (.5, .14), (-.5, .14))], 0, .04, "#4a342a", bev=0, edge=.3)
        p.ball((a_.x, -.05, .075), (.098, .165, .065), SK, 9, 5, zmin=.035, glow=NC)
        for i in (-1, 0, 1): p.ball((a_.x + i * .058, -.19 + abs(i) * .015, .062), (.036, .045, .034), SK, 6, 4)
        for y, c in ((-.10, BONE2), (-.03, BR)): p.tube([(a_.x - .105, y + .01, .05), (a_.x - .06, y, .125), (a_.x, y - .01, .148), (a_.x + .06, y, .125), (a_.x + .105, y + .01, .05)], .022, c, seg=5, n=8, flatk=.6, edge=.2)
    # vay la + that lung + ngoc
    skirt(p, .55, .34, .30, 12, .27, .19, "#8a5638", "#4e2e20", y0=.03, rows=3); skirt(p, .58, .36, .315, 11, .25, .15, "#e3c98f", "#a98a52", y0=.03, phase=.5, rows=4, th=.12)
    p.on("Hips"); 
    for z, r in ((.625, .355), (.585, .36)): p.rope(ell(0, .025, z, r, r * .90, 12), .026, closed=True, n=22)
    p.gem((0, -.335, .61), (0, -1, 0), .10, glow=.5); P = [(0, -.325, .54), (0, -.35, .45), (0, -.36, .36), (0, -.36, .27)]; p.flap(P, (0, -1, .05), .15, GN, GN2, [1, 1, 1, .15], motif="gkey", ds=.8, at=.45)
    p.on("Chest"); p.tube([(-.21, -.24, .98), (-.23, -.30, .85), (-.24, -.31, .72)], .013, BR, seg=5, n=5)
    for z in (.92, .76): p.tube([(-.27, -.315, z), (-.18, -.325, z)], .016, BONE, seg=5, n=2, edge=0); [p.ball((x, -.32, z + k * .012), .020, BONE, 5, 3) for x in (-.275, -.175) for k in (-1, 1)]
    # dau
    p.on("Head"); p.den = 1.6; C = V((0, -.05, 1.33))
    p.ball(C, (.195, .185, .20), SK, 14, 9, glow=NC); p.ball((0, -.235, 1.315), (.042, .045, .038), "#e58a5c", 8, 5)
    for s in (1, -1):
        p.ball((s * .095, -.195, 1.29), (.05, .035, .036), "#e8895c", 8, 5); p.ball((s * .20, -.03, 1.31), (.03, .042, .058), SK2, 8, 5, M=Matrix.Rotation(s * .4, 3, "Z")); p.ball((s * .206, -.045, 1.31), (.02, .028, .038), SK, 7, 4, M=Matrix.Rotation(s * .4, 3, "Z"))
        p.tube([(s * .035, -.232, 1.352), (s * .065, -.234, 1.372), (s * .10, -.219, 1.370), (s * .125, -.198, 1.348)], .0095, "#3a1c12", seg=5, n=8, edge=0)  # mat cuoi nham
        p.fur((s * .025, -.215, 1.415), (0, -1, .4), (s, .22, -.02), .17, .06, "#ded6d0", HR, rows=4, veins=False, th=.45)
        p.fur((s * .008, -.262, 1.272), (0, -1, .15), (s, .22, -.12), .17, .055, "#ded6d0", HR, rows=4, th=.45)  # ria mep
        for dx, z in ((.115, 1.315), (.135, 1.30)): p.tube([(s * dx, -.198 + (dx - .115) * .8, z), (s * (dx + .012), -.190 + (dx - .115) * .8, z - .03)], .006, "#fff3dc", seg=4, n=2, edge=0)
    p.on("Jaw"); p.ball((0, -.215, 1.218), (.062, .035, .036), "#6a1f1a", 9, 5); p.ball((0, -.238, 1.205), (.036, .018, .018), "#d9705e", 7, 4); p.tube([(-.045, -.243, 1.243), (0, -.254, 1.247), (.045, -.243, 1.243)], .009, "#fff6e4", seg=4, n=4, edge=0)
    for i, (a, z, L, W) in enumerate(((-1.25, 1.26, .30, .15), (1.25, 1.26, .30, .15), (-.95, 1.20, .32, .15), (.95, 1.20, .32, .15), (-.55, 1.17, .34, .14), (.55, 1.17, .34, .14), (-.2, 1.16, .36, .14), (.2, 1.16, .36, .14), (0, 1.165, .40, .13))): d = V((math.sin(a), -math.cos(a), 0)); p.fur(V((0, -.05, z)) + d * (.165 if abs(a) > .8 else .175), d + V((0, 0, .15)), d * .12 + V((-d.x * .35, 0, -1)), L, W, "#ddd5cf", HR2, lift=.10, th=.26)
    p.tube(ell(0, -.265, .905, .034, .030, 7), .016, BR, seg=5, n=9, closed=True); p.ball((0, -.268, .85), (.048, .042, .058), "#d6cdc7", 8, 6)
    p.on("Head")
    g = random.Random(2)
    for k, (el, n, L, W) in enumerate(((-28, 7, .30, .15), (-5, 8, .32, .16), (20, 8, .32, .16), (48, 6, .28, .15))):
        for i in range(n):
            a = pi / 2 + (i - (n - 1) / 2) * (3.9 / n); e_ = math.radians(el); d = V((math.cos(a) * math.cos(e_), math.sin(a) * math.cos(e_), math.sin(e_))); p.fur(C + V((d.x * .19, d.y * .18, d.z * .20)), d, (d.x * .9, .25 + d.y * .5, -.7 + .35 * k * abs(d.x)), L * g.uniform(.9, 1.15), W, "#cfc6c1", HR2, lift=.32)
    p.rope(ell(0, .0, 1.545, .072, .07, 8), .022, closed=True, n=12)
    for i in range(6): a = i * pi / 3; p.ball((math.cos(a) * .085, math.sin(a) * .083, 1.55), (.026, .026, .022), BONE, 6, 4)
    for i, (dx, dy, L) in enumerate(((-.5, .5, .32), (.4, .7, .32), (0, .9, .36), (-.2, .1, .34), (.45, .1, .28), (.1, -.35, .28), (-.6, -.05, .28))): p.fur((dx * .05, dy * .05, 1.54), (dx, dy - .2, .5), (dx * .75, dy * .75, 1), L, .14, "#cfc6c1", HR2, lift=-.45, th=.26)
    p.den = 1
    # gay (tay trai cam)
    p.on("HandL"); x, y = .64, -.24
    p.tube([(x, y, .0), (x + .015, y, .4), (x - .01, y, .8), (x + .01, y, 1.18)], [.028, .032, .030, .042], "#7c5138", seg=7, n=9, up=(0, 1, 0), edge=.3, dec=[("wood", lambda q, m, t: (t[0] * 3, t[1] * 2))])
    p.put(p.bevel(p.hull([(x + .01 + a, y + b * .055, 1.28 + c) for a, c in ((-.10, -.02), (-.05, -.12), (.05, -.12), (.12, 0), (.09, .10), (-.02, .13), (-.09, .08)) for b in (-1, 1)], 4), .012), "#7c5138", edge=.7, dec=[p.dec("tealkey_glow", (x + .01, y - .055, 1.285), (0, -1, 0), .17, lim=.6)])
    for z in (1.10, 1.07, .55, .28): p.rope(ell(x, y, z, .046, .046, 7), .013, closed=True, n=10, seg=5)
    p.fur((x - .04, y - .04, 1.06), (-.3, -1, 0), (-.25, -.1, -1), .19, .07, TEAL, TEALD, rows=3); p.fang((x + .04, y - .05, 1.07), (x + .06, y - .06, .95), .022)
    p.moves2(stride=.40, lift=.24, armk=.6, run=.7, idle=2.8)
    s1 = lambda t, ph=0: math.sin(2 * pi * (t + ph))
    p.act("talk", 2.4, lambda t: {"Hips": ((0, 0, 3 * s1(t)), (0, 0, -.03 + .02 * s1(2 * t))), "Chest": (-3 + 2 * s1(2 * t), 0, 5 * s1(t)), "Head": (-5 + 5 * s1(2 * t, .1), 4 * s1(t), 6 * s1(t, .2)), "Jaw": (6 + 8 * max(0, s1(4 * t)), 0, 0), "ArmR": (-52 + 14 * s1(t, .1), 22 + 8 * s1(2 * t), 0), "ForeR": (-48 + 16 * s1(2 * t, .15), 0, 0), "ArmL": (-4, 0, 0)})
    return p.fin(1.0 * H)
