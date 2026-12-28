# Bo model cho "Lang Tren Lung Rua" V0.3: Cu Rua biet di, choi nem da 3 cap, ban / kho / rao cap 2-3, chuong, long, Da Tim, chim cong.
# Rua: dung o co 1/4 roi fit x4. Mat lung phang o z = 1.65 (x4 = 6.6 m), nua truc 1.62 x 2.35 (x4 = 6.5 x 9.4 m). Mat truoc -Y.
from ph_lib import *
import props_ph_env as E
from props_ph_cre import PH, NC, chop, paw, frame
from props_ph_env import grassy, post, thatch, cone
DIRS = {}
ALL = {}
DIR = ENV
TOP = 1.65


def prop(tex=512, **k):
    def d(f):
        def g():
            p = PProp(f.__name__, tex, **k); f(p); return p
        ALL[f.__name__] = g; return f
    return d


def cre(f):
    ALL[f.__name__] = f; DIRS[f.__name__] = CRE; return f


def els(rx, ry, a): return V((math.cos(a) * rx, math.sin(a) * ry, 0))


@cre
def turtle_elder():
    p = PH("turtle_elder", edge=.02); p.tex = 2048; p.u = 1.0; p.face = (0, -15.4, 6.2)
    G, G2, BE = "#8db04c", "#4f7d3c", "#efdca4"; SH, SH2, SH3 = "#86704e", "#a88f62", "#5c4c38"
    p.rig4((2.02, -1.86, 1.02, .16, .62, .26), (2.02, 1.86, 1.02, -.16, .62, .26), [(0, 2.55, 1.02), (0, 3.15, .72), (0, 3.75, .40), (0, 4.45, .10)], (0, -2.35, 1.02), (0, -3.15, 1.22), (0, -3.30, 1.02), (0, .9, 1.0), (0, -.9, 1.0))
    p.on("Spine")  # mai va bung cung khoi, khong bien dang
    R = [(.46, 1.35, 2.05), (.58, 1.72, 2.45), (.80, 2.02, 2.80), (1.02, 2.10, 2.90), (1.25, 2.00, 2.76), (1.48, 1.80, 2.52), (TOP, 1.62, 2.35)]
    p.loft([(z, 0, rx, ry, ry) for z, rx, ry in R], lambda c, n, s: mix(BE, "#b59f6c", .4) if c.z < .72 else mix(SH3, SH, min(1, (c.z - .7) * 1.4)), seg=30, axis="z", pw=2.0, glow=NC)
    def side(a, z):
        Z = [q[0] for q in R]; rx, ry = float(np.interp(z, Z, [q[1] for q in R])), float(np.interp(z, Z, [q[2] for q in R]))
        c = els(rx, ry, a) + V((0, 0, z)); n = V((math.cos(a) / rx, math.sin(a) / ry, 0)).normalized()
        k = {0: .15, 1: .55, 2: .85}[0 if z < 1.05 else 1 if z < 1.4 else 2]; return c, (n + V((0, 0, k))).normalized()
    p.den = 1.3
    for i in range(16):  # vay lon quanh suon
        a = 2 * pi * (i + .5) / 16; c, n = side(a, 1.30); w = .98 if abs(math.sin(a)) < .5 else .82
        p.slab(c + n * .03, n, chop(w, .56, .18, i), .22, (SH2, "#957b52", "#b89d6c")[i % 3], ins=.80, bulge=.07, edge=.7, bev=.03, dec="tealkey_glow", ds=.66)
    for i in range(26):  # vanh mai
        a = 2 * pi * i / 26; c, n = side(a, .95); p.slab(c + n * .04, (n + V((0, 0, -.1))).normalized(), chop(.60, .34, .10, i + 40), .20, (SH, SH2)[i % 2], ins=.82, edge=.7, bev=.025)
    for z, k in ((1.02, .10), (1.545, .02)): p.tube([(side(2 * pi * i / 40, z)[0] + side(2 * pi * i / 40, z)[1] * k)[:] for i in range(40)], .030, "#35e6d2", seg=5, n=80, closed=True, edge=0, var=0, glow=.8)  # vong sang quanh mai
    for i in range(9):  # bui la va hoa moc tren suon mai
        a = 2 * pi * (i + .45) / 9
        if abs(math.sin(a) - 1) < .06: continue
        c, n = side(a, 1.12); p.tuft(c + n * .16, .30, 7, OLIVE, OLIVED, seed=i); [p.ball(c + n * .30 + V((dx, dy, .16)), (.045, .045, .04), ("#ff9ac4", "#ffd35a", "#ffffff")[i % 3], 7, 5) for dx, dy in ((0, 0), (.12, .05), (-.08, .10))]
    g = random.Random(4)
    for i in range(34):  # da vien quanh mat lung, chua loi o duoi
        a = 2 * pi * i / 34 + pi / 2
        if min(i, 34 - i) < 2: continue
        q = els(1.66, 2.39, a); p.rock((q.x, q.y, TOP + .02), (g.uniform(.13, .19), g.uniform(.12, .17), g.uniform(.07, .12)), (ROCK, ROCK2, ROCKL)[i % 3], n=14, seed=i, p=2.9, jit=.08, edge=.8, var=.08)
    for i in range(13):
        a = g.uniform(0, 2 * pi); c, n = side(a, g.uniform(1.0, 1.5)); p.moss2(c + n * .10, g.uniform(.20, .34), i, n + V((0, 0, .5)), 5)
    for i in range(10):  # day leo ru xuong
        a = 2 * pi * (i + .3) / 10; c, n = side(a, 1.55); L = g.uniform(.35, .7)
        p.flap([c + n * .06, c + n * .22 + V((0, 0, -L * .35)), c + n * .30 + V((0, 0, -L))], [n] * 3, .16, OLIVE, OLIVED, [.6, 1, .1])
    # duoi = cau thang: van go tren duoi
    p.on("Hips", "Tail1", "Tail2", "Tail3")
    p.loft([(2.3, 1.02, .66, .34, .34), (2.75, .92, .56, .28, .30), (3.25, .68, .46, .22, .26), (3.75, .42, .36, .16, .22), (4.2, .20, .26, .10, .14), (4.5, .10, .14, .05, .08)], lambda c, n, s: mix(G2, G, .5 + .5 * n.z) if n.z > -.4 else BE, seg=12, glow=NC)
    TZ = lambda y: float(np.interp(y, [2.3, 2.75, 3.25, 3.75, 4.2, 4.5], [1.36, 1.20, .90, .58, .30, .15]))
    for i in range(10):
        y = 2.42 + i * .205; p.on("Hips" if y < 2.8 else "Tail1" if y < 3.2 else "Tail2" if y < 3.8 else "Tail3")
        p.box((0, y, TZ(y) + .05), (.86 - i * .035, .15, .06), (WOOD, "#a06a3e")[i % 2], bev=.012, edge=.7, dec=[("wood", lambda q, m, t: (q[0], q[1] * 4))])
        if i % 3 == 0:
            for s in (-1, 1): p.log((s * (.42 - i * .017), y, TZ(y)), (s * (.45 - i * .017), y, TZ(y) + .34), .035, seg=6)
    # co + dau gia
    p.on("Chest", "Neck", "Head")
    p.loft([(-2.1, 1.0, .72, .42, .44), (-2.55, 1.04, .60, .40, .42), (-2.95, 1.14, .50, .38, .40), (-3.25, 1.22, .48, .38, .38)], lambda c, n, s: mix(G, BE, 1 if n.z < -.35 else .25 * (math.sin(c.y * 26) > .4)), seg=14, glow=NC)
    p.on("Head"); p.den = 2.4; n0 = len(p.V)
    HD = [(-3.05, 1.24, .46, .36, .32), (-3.35, 1.30, .62, .46, .36), (-3.70, 1.26, .62, .42, .32), (-4.00, 1.17, .50, .32, .26), (-4.22, 1.09, .34, .22, .20), (-4.32, 1.05, .18, .12, .12)]
    p.loft(HD, lambda c, n, s: mix(G2, G, .6 + .4 * n.z) if n.z > -.3 else BE, seg=16, glow=NC)
    p.slab((0, -3.42, 1.76), (0, -.25, 1), [(0, -.36), (.30, -.12), (.26, .24), (-.26, .24), (-.30, -.12)], .12, SH2, up=(0, 1, .2), bev=.02, edge=.6, dec="tealdia_glow", ds=.7)
    for s in (1, -1):
        p.slab((s * .36, -3.40, 1.66), (s * .6, -.2, 1), chop(.34, .40, .2, 3), .12, SH, bev=.02, edge=.6)
        p.ball((s * .44, -3.62, 1.56), (.27, .27, .24), G, 14, 9, glow=NC); p.eye(s, (s * .47, -3.74, 1.65), .235, (s * .50, -.72, .52), "#fffbe8", "#f0a020", pupil="#1c1206", ri=.78, glow=.10); p.moss2((s * .42, -3.46, 1.80), .20, int(s) + 5, (0, .3, 1), 5); p.ball((s * .50, -3.98, 1.14), (.09, .07, .06), "#f2a07a", 8, 5)
        p.fur((s * .44, -3.78, 1.60), (s * .5, -.8, .8), (s * 1, .25, -.25), .46, .20, "#e8e2cf", "#a8a288", rows=4, veins=False, th=.2)  # long may bac
        p.ball((s * .11, -4.27, 1.14), (.035, .03, .03), "#2a2a20", 6, 4)
    for i in range(7):  # rau reu
        x = (i - 3) * .11; p.fur((x, -4.05 + abs(x) * .3, .92), (0, -1, -.1), (x * .4, .10, -1), .52 - abs(x) * .7, .15, "#e4dec8", "#8f9a5a", rows=4, veins=False, th=.22)
    p.on("Jaw"); p.loft([(-3.15, .98, .44, .12, .16), (-3.6, .92, .50, .10, .14), (-4.0, .90, .38, .08, .11), (-4.2, .92, .20, .05, .07)], lambda c, n, s: BE if n.z < .4 else "#9c5a50", seg=12, glow=NC); p.den = 1.3
    o = V((0, -3.12, 1.22)); p.V[n0:] = [o + (V(v) - o) * 1.42 for v in p.V[n0:]]  # dau to len cho nhin tu tren van ro mat
    for n, (h, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low"); s = 1 if h.x > 0 else -1
        p.loft([(.16, a.y, .46, .48, .48, a.x), (.46, a.y, .48, .50, .50, a.x), (.80, a.y, .56, .62, .62, a.x), (1.12, a.y, .50, .58, .58, a.x * .88)], lambda c, m, t: mix(G2, G, .5 + .5 * m.z), seg=12, axis="z", glow=NC)
        p.on(n + "_Low")
        for i in range(5):
            b = (0 if s > 0 else pi) + (i - 2) * .55; d = V((math.cos(b), math.sin(b), .1)).normalized(); p.slab(V((a.x, a.y, .60 + .10 * (i % 2))) + d * .50, d, chop(.28, .32, .22, i), .10, (SH, SH2)[i % 2], bev=.018, edge=.6)
        p.on(n + "_Up"); d = V((s * .45, 0, 1)).normalized(); p.slab(V((a.x * .97, a.y, 1.40)), d, chop(.66, .74, .24, 3), .16, SH2, up=(0, -1, 0), bulge=.06, bev=.025, edge=.6, dec="tealkey_glow", ds=.62); p.on(n + "_Low")
        paw(p, n, 1.06, G, "#fff0c4", cn=4, cr=.17, ch=.21, spread=58, z=.28)
    s1 = lambda t, ph=0: math.sin(2 * pi * (t + ph))
    tl = lambda t, k=1.0: {"Tail1": (0, 0, 2.0 * k * s1(t)), "Tail2": (0, 0, 3 * k * s1(t, -.1)), "Tail3": (0, 0, 4 * k * s1(t, -.2))}
    p.act("idle", 4.0, lambda t: {"Neck": (2.5 * s1(t), 0, 4 * s1(t, .2)), "Head": (3 * s1(t, -.15), 2 * s1(t, .1), 5 * s1(t, .1)), "Jaw": (1.5 + 1.5 * s1(t, -.2), 0, 0), **tl(t)})
    def walk(t):
        o = {}
        for n, ph in (("FL", 0), ("BR", .10), ("FR", .5), ("BL", .60)):
            u, D = (t + ph) % 1, .66
            if u < D: o[n] = (0, .34 * (2 * u / D - 1), 0, 0)
            else: v = (u - D) / (1 - D); w = v * v * (3 - 2 * v); o[n] = (0, .34 * (1 - 2 * w), .22 * math.sin(pi * v), 12 * math.sin(2 * pi * v))
        return o
    p.act("walk", 2.4, lambda t: {"Hips": ((.35 * s1(2 * t), .8 * s1(t, .05), 0), (0, 0, -.012 + .012 * s1(2 * t, .1))), "Neck": (4 + 3 * s1(2 * t, .2), 0, 3 * s1(t, .2)), "Head": (-2 + 3 * s1(2 * t, .1), 1.5 * s1(t), 2 * s1(t, .2)), "Jaw": (2, 0, 0), **tl(t, 1.4)}, walk)
    from props_ph_cre import ease as e
    p.act("call", 3.0, lambda t: (lambda k: {"Neck": (-26 * k, 0, 0), "Head": (-18 * k, 0, 3 * k * s1(6 * t)), "Jaw": (30 * k, 0, 0), **tl(t)})(e(t, [(0, 0), (.25, 1), (.7, 1), (1, 0)])), None, False)
    p.act("eat", 3.0, lambda t: (lambda k, j: {"Neck": (16 * k, 0, 0), "Head": (14 * k, 0, 0), "Jaw": (26 * j, 0, 0), **tl(t)})(e(t, [(0, 0), (.25, 1), (.45, .2), (1, 0)]), e(t, [(0, 0), (.2, 1), (.3, 0), (.45, .7), (.55, 0), (.7, .7), (.8, 0), (1, 0)])), None, False)
    return p.fit(4.0)


@cre
def bird_carrier():  # chim co dai cong hero: sai canh ~4 m
    p = PH("bird_carrier", edge=.02); p.tex = 512; p.legs = {}; p.face = (0, -1.2, .3)
    A, B, C = "#d9683a", "#8a3a22", "#f2d9a0"
    p.bone("Root", "", (0, 0, 0), (0, 0, .3), False); p.bone("Body", "Root", (0, .4, .2), (0, -.4, .25)); p.bone("Head", "Body", (0, -.55, .32), (0, -1.2, .5))
    for s, q in ((1, "L"), (-1, "R")): p.bone("Wing" + q, "Body", (s * .25, 0, .3), (s * 1.1, 0, .35)); p.bone("Tip" + q, "Wing" + q, (s * 1.1, 0, .35), (s * 2.1, .2, .3))
    p.on("Body"); p.loft([(-.62, .28, .22, .20, .20), (-.25, .24, .38, .32, .34), (.3, .22, .36, .28, .32), (.8, .24, .18, .14, .16)], lambda c, n, s: C if n.z < -.3 else mix(B, A, .5 + .5 * n.z), seg=12, glow=NC)
    for i in range(5): x = (i - 2) * .13; p.fur((x, .75, .26), (0, 0, 1), (x * 1.6, 1, 0), .75 - abs(x), .24, A, B, rows=4)
    for s in (-1, 1): p.tube([(s * .18, .1, -.05), (s * .2, .05, -.32)], .05, "#e0a030", seg=5, n=3, edge=0); [p.fang((s * .2, .05, -.30), (s * .2 + dx, .05 + dy, -.46), .04, col="#e0a030") for dx, dy in ((-.08, -.12), (.08, -.12), (0, .12))]
    p.on("Head"); p.ball((0, -.86, .50), (.26, .30, .26), A, 12, 8, glow=NC); p.fang((0, -1.05, .48), (0, -1.75, .30), .13, (0, 0, .06), col="#f0b13a")
    for i in range(4): p.fur((0, -.78 + i * .08, .70), (0, -.4, 1), (0, .8, .6), .42 - i * .04, .16, TEAL, TEALD, rows=3)
    for s in (-1, 1): p.ball((s * .20, -1.0, .56), (.05, .06, .07), "#fff3d8", 8, 6); p.ball((s * .235, -1.03, .56), (.02, .035, .04), "#1a0d0a", 6, 4)
    for s, q in ((1, "L"), (-1, "R")):
        p.on("Wing" + q)
        for i in range(6): x = .22 + i * .17; p.fur((s * x, -.10, .32), (0, 0, 1), (s * .25, 1, 0), .95 - i * .03, .28, mix(A, C, i * .05), B, rows=4)
        p.tube([(s * .2, -.12, .33), (s * .7, -.2, .36), (s * 1.15, -.12, .35)], .09, A, seg=6, n=6, edge=0)
        p.on("Tip" + q)
        for i in range(6): a = i * .24; p.fur((s * (1.1 + i * .07), -.06, .34), (0, 0, 1), (s * math.sin(.25 + a), math.cos(.25 + a), 0), 1.0, .26, A if i < 3 else TEAL, B if i < 3 else TEALD, rows=4)
    s1 = lambda t, ph=0: math.sin(2 * pi * (t + ph))
    p.act("fly", .6, lambda t: {"Body": ((-4 * s1(t), 0, 0), (0, 0, -.08 * s1(t))), "Head": (4 * s1(t), 0, 0), "WingL": (0, -34 * s1(t), 0), "WingR": (0, 34 * s1(t), 0), "TipL": (0, -24 * s1(t, -.15), 0), "TipR": (0, 24 * s1(t, -.15), 0)})
    return p.fit(1.0)


def tower(p, lv):
    h = {1: 1.9, 2: 2.3, 3: 2.6}[lv]
    if lv < 3: p.stones([(math.cos(a) * .95, math.sin(a) * .95, .14, .24, .22, .20) for a in [i * pi / 3 + .3 for i in range(6)]], lv)
    else:
        for r in range(3):
            for i in range(8): a = i * pi / 4 + r * .4; p.rock((math.cos(a) * (.92 - r * .05), math.sin(a) * (.92 - r * .05), .24 + r * .40), (.40, .34, .26), (ROCK, ROCK2, ROCKL)[(i + r) % 3], n=16, seed=i + r * 9, floor=0 if r == 0 else None, p=3.2, jit=.06, edge=.9, var=.06, tilt=0)
        p.lathe([(.86, 0), (.80, 1.25), (0, 1.25)], ROCK, seg=12, edge=0)
    for s in (-1, 1):
        for y in (-1, 1): p.log((s * .92, y * .86, 0), (s * .62, y * .58, h + .1), .11); p.bind((s * .64, y * .60, h - .08), (0, 0, 1), .13, 3, .035)
    for s in (-1, 1): p.log((s * .90, -.80, .35), (s * .66, .62, h - .35), .06); p.log((-s * .86, s * .80, .45), (s * .68, s * .64, h - .45), .06)
    for i in range(7): p.box((-.78 + i * .26, 0, h + .10), (.24, 1.62, .09), (WOOD, "#a06a3e")[i % 2], bev=.02, edge=.7, var=.10, dec=[("wood", lambda q, m, t: (q[1], q[0] * 3))])
    for s in (-1, 1): p.log((s * .86, -.84, h + .1), (s * .86, -.84, h + .66), .07); p.log((s * .86, .84, h + .1), (s * .86, .84, h + .66), .07); p.log((s * .86, -.95, h + .58), (s * .86, .95, h + .58), .06)
    p.log((-.98, -.84, h + .58), (.98, -.84, h + .58), .06)
    p.banner((0, -.93, h + .56), (0, -1, 0), .62, .74, "creamdia")
    p.stones([(-.46, .40, h + .26, .17, .15, .14), (-.20, .52, h + .26, .16, .15, .14), (-.34, .30, h + .44, .15, .14, .13), (.40, .50, h + .26, .17, .15, .14)], 5, n=14)
    for i in range(5): p.log((-.24, -1.02 + i * .02, .32 + i * .36), (.24, -1.02 + i * .02, .32 + i * .36), .04, seg=6)
    for s in (-1, 1): p.log((s * .24, -1.12, 0), (s * .24, -.94, h + .1), .05, seg=6)
    if lv >= 2:
        z = h + 1.75
        for s in (-1, 1):
            for y in (-1, 1): p.log((s * .80, y * .78, h + .1), (s * .72, y * .70, z), .06, seg=6)
        thatch(p, cone(p, z - .10, 1.28, z + .95, .14), (15, 12, 8), .52, 3, L=.80); p.rope(ell(0, 0, z + .92, .18, .18, 10), .05, closed=True, n=20); p.crystal((0, 0, z + .85), (0, 0, z + 1.35), .10, (WOODD, WOOD), seg=5, glow=0)
    if lv == 3:
        for s in (-1, 1): p.fang((s * .55, -.66, z + .18), (s * 1.35, -.95, z + .85), .17, (s * .30, 0, -.16), seg=9, n=10); p.gem((s * .86, -.94, h + .58), (0, -1, 0), .16)
        p.pot((.45, -.30, h + .15), .24, .26, ROCK, lip=1.05)
        for a, b, r in (((.45, -.30, h + .36), (.47, -.30, h + .86), .15), ((.55, -.24, h + .36), (.60, -.24, h + .68), .09)): p.crystal(a, b, r, ("#ff8a1c", "#ffe06a"), seg=6, sh=.35, glow=1.0, bev=0)
    grassy(p, [(-1.05, -.7), (1.0, .8), (.9, -.95)], lv, .3, 5)


@prop(1024)
def bld_tower_1(p): tower(p, 1)
@prop(1024)
def bld_tower_2(p): tower(p, 2)
@prop(1024)
def bld_tower_3(p): tower(p, 3)


@prop(1024)
def bld_bench_2(p):
    E.env_craft_station(p)
    for s in (-1, 1): p.log((s * 1.45, -.75, 0), (s * 1.38, -.72, 2.35), .10); p.log((s * 1.42, .62, 0), (s * 1.36, .60, 2.75), .10)
    def f(u, k): return (-1.75 + 3.5 * u, -1.15 + 1.95 * k, 2.46 + .52 * k), (0, -.26, .96), (0, -.96, -.26)
    p.box((0, -.15, 2.62), (3.3, 1.9, .07), WOODD, R=Matrix.Rotation(.26, 3, "X"), bev=.02); thatch(p, f, (9, 8, 9, 8), .52, 7, L=.72)
    p.banner((-1.45, -.86, 2.1), (0, -1, 0), .38, .66, "creamdia"); p.banner((1.45, -.86, 2.1), (0, -1, 0), .38, .66, "creamdia")
    p.pot((1.75, -.45, 0), .28, .55, "#c06e3a", dec=[("zigzag", lambda q, m, t: (t[0], t[1]))])


@prop(1024)
def bld_bench_3(p):
    bld_bench_2(p)
    for i in range(7): a = i * .9; p.rock((-2.05 + math.cos(a) * .42, .1 + math.sin(a) * .42, .30), (.26, .26, .34), (ROCK2, ROCKL)[i % 2], n=16, seed=i, floor=0, p=3, edge=.9, var=.06)  # lo ren da
    p.pot((-2.05, .1, .45), .50, .34, ROCK, lip=1.05)
    for a, b, r in (((-2.05, .1, .72), (-2.02, .1, 1.45), .24), ((-1.88, .15, .72), (-1.80, .15, 1.15), .14), ((-2.22, .06, .72), (-2.30, .06, 1.2), .14)): p.crystal(a, b, r, ("#ff8a1c", "#ffe06a"), seg=6, sh=.35, glow=1.0, bev=0)
    for s in (-1, 1): p.fang((s * 1.30, -1.05, 2.62), (s * 2.05, -1.25, 3.35), .18, (s * .30, 0, -.14), seg=9, n=10)
    p.gem((0, -1.18, 2.62), (0, -1, .2), .30)
    for i in range(4): p.crystal((1.72 + (i % 2) * .22, .35 + i * .10, 0), (1.78 + i * .10, .35 + i * .12, .55 + .16 * (i % 3)), .13, ("teal", "teal2"), seg=5, glow=.6, bev=0)


@prop(1024)
def bld_storage_2(p):
    E.env_storage_hut(p)
    for s in (-1, 1):
        for i, z in enumerate((0, .46)): p.box((s * 2.05, .15 + .1 * i, z + .23), (.52, .52, .45), (WOOD, "#a06a3e")[i], bev=.025, edge=.7, dec=[("wood", lambda q, m, t: (q[0], q[2] * 3))]); p.box((s * 2.05, -.12 + .1 * i, z + .23), (.46, .03, .08), BONE2, bev=.008, R=Matrix.Rotation(.7, 3, "Y"))
    for i, (y, z) in enumerate(((-.05, .13), (.20, .13), (.08, .34))): p.log((-2.75, y - .55, z), (-1.75, y - .60, z), .12)
    p.log((0, -1.0, 3.05), (0, -1.0, 4.05), .06); p.flap([(0, -1.0, 4.0), (.45, -1.05, 3.92), (.85, -1.0, 3.98)], [(0, -1, 0)] * 3, .44, TEAL, TEALD, [1, .9, .1], motif="creamdia", ds=.7)


@prop(1024)
def bld_storage_3(p):
    bld_storage_2(p)
    for s in (-1, 1):
        p.stones([(s * 1.55, -1.10, .35, .32, .30, .42), (s * 1.55, -1.10, .95, .27, .26, .32)], 3); p.fang((s * 1.55, -1.12, 1.15), (s * 2.10, -1.30, 2.15), .16, (s * .28, 0, -.05), seg=9, n=10); p.gem((s * 1.55, -1.42, .72), (0, -1, .1), .20)
    for i in range(6): a = i * 1.05; p.crystal((.15 + math.cos(a) * .2, -.95 + math.sin(a) * .15, .05), (.15 + math.cos(a) * .34, -.95 + math.sin(a) * .26, .55 + .1 * (i % 3)), .12, ("teal", "teal2"), seg=5, glow=.7, bev=0)
    p.box((2.62, -.1, .22), (.52, .52, .44), WOOD, bev=.025, edge=.7); p.box((2.62, -.1, .68), (.44, .44, .40), "#a06a3e", bev=.025, edge=.7)


@prop()
def bld_fence_2(p):  # 2,4 m coc nhon
    for i in range(9): x = -1.12 + i * .28; h = 1.55 + .16 * (i % 2); p.log((x, 0, 0), (x, 0, h), .13, seg=7, cut=False); p.crystal((x, 0, h - .02), (x, 0, h + .34), .13, ("#e3b67a", "#f3d6a0"), seg=7, glow=0, bev=0)
    for z in (.50, 1.15): p.log((-1.28, -.15, z), (1.28, -.15, z), .07); p.bind((-.84, -.12, z), (1, 0, 0), .11, 2, .03); p.bind((.84, -.12, z), (1, 0, 0), .11, 2, .03)
    p.banner((0, -.24, 1.20), (0, -1, 0), .50, .66, "creamdia"); p.stones([(-1.25, -.2, .1, .20, .18, .17), (1.25, -.15, .1, .20, .18, .17), (-.4, -.28, .08, .16, .13, .12)]); grassy(p, [(-.9, -.3), (.8, -.3)], 21, .28, 5)


@prop()
def bld_fence_3(p):  # 2,4 m chan da + sung
    for i in range(6): p.rock((-1.05 + i * .42, 0, .34), (.27, .32, .40), (ROCK, ROCK2, ROCKL)[i % 3], n=18, seed=i, floor=0, p=3.3, jit=.06, edge=.9, var=.06, tilt=0)
    for i in range(7): x = -1.05 + i * .35; p.log((x, .02, .5), (x, .02, 1.95), .15, seg=7, cut=False); p.crystal((x, .02, 1.93), (x, .02, 2.34), .15, ("#e3b67a", "#f3d6a0"), seg=7, glow=0, bev=0)
    for z in (1.0, 1.65): p.log((-1.28, -.16, z), (1.28, -.16, z), .08); p.bind((0, -.14, z), (1, 0, 0), .12, 3, .03)
    for x in (-.80, .0, .80): p.fang((x, -.20, .95), (x, -.92, 1.42), .13, (0, -.12, -.16), seg=8, n=8)
    for s in (-1, 1): p.gem((s * .42, -.26, 1.32), (0, -1, 0), .17)


@prop()
def env_bell(p):  # chuong bao hoang hon: khung go + chuong da treo
    for s in (-1, 1): p.log((s * .95, 0, 0), (s * .72, 0, 2.15), .13); p.stones([(s * 1.0, -.1, .16, .26, .26, .22)], 2 + s); p.bind((s * .74, 0, 2.02), (0, 0, 1), .15, 3, .035)
    p.log((-1.15, 0, 2.12), (1.15, 0, 2.12), .13, bend=(0, 0, .08)); [p.fang((s * 1.05, 0, 2.16), (s * 1.55, 0, 2.72), .14, (s * .2, 0, -.1), seg=8, n=8) for s in (-1, 1)]
    p.rope([(0, 0, 2.12), (0, 0, 1.82)], .05, n=3)
    p.lathe([(.05, 1.86), (.20, 1.84), (.30, 1.66), (.36, 1.30), (.50, 1.06), (.48, 1.00), (.40, 1.02), (.0, 1.4)], "#c98a3a", seg=16, edge=.3, var=.03, dec=[("zigzag", lambda q, m, t: (t[0] * 1, t[1] * 2))])
    p.gem((0, -.36, 1.42), (0, -1, .2), .13); p.log((0, 0, 1.25), (0, 0, .92), .05, seg=6)


@prop()
def env_cage(p):  # long go nhot Bup
    for i in range(12):
        a = 2 * pi * i / 12 + pi / 12; p.log((math.cos(a) * .95, math.sin(a) * .95, 0), (math.cos(a) * .82, math.sin(a) * .82, 2.05), .065, seg=6)
    for z, r in ((.35, .96), (1.75, .86)): p.tube(ell(0, 0, z, r, r, 14), .06, WOODD, seg=6, n=28, closed=True, edge=.3)
    for i in range(6): a = 2 * pi * i / 6; p.log((math.cos(a) * .92, math.sin(a) * .92, 2.02), (0, 0, 2.62), .07, seg=6)
    p.bind((0, 0, 2.52), (0, 0, 1), .13, 3, .045); p.stones([(math.cos(a) * 1.05, math.sin(a) * 1.05, .1, .2, .18, .17) for a in (.4, 2.2, 3.6, 5.2)], 4)


@prop()
def env_heart_stone(p):  # Da Tim: tim pha le teal phat sang tren be da
    for i in range(7): a = i * 2 * pi / 7; p.rock((math.cos(a) * .48, math.sin(a) * .48, .18), (.27, .27, .24), (ROCK, ROCK2, ROCKL)[i % 3], n=16, seed=i, floor=0, p=3, edge=.9, var=.06)
    p.rock((0, 0, .30), (.48, .48, .22), ROCK2, n=20, seed=8, p=3, edge=.9)
    q = [(0, -.62), (.52, -.05), (.56, .24), (.34, .44), (0, .22), (-.34, .44), (-.56, .24), (-.52, -.05)]
    p.put(p.bevel(p.hull([(x, y * .10, 1.18 + z) for x, z in [(0, -.62), (.52, -.05), (.56, .24), (.34, .44), (.06, .26)] for y in (-1, 1)] + [(.28, s * .30, 1.24) for s in (-1, 1)] + [(0, s * .20, 1.05) for s in (-1, 1)], 6), .02), lambda c, m, t: mix("#12867e", "#8ff5e8", min(1, max(0, .45 + .6 * m.z))), glow=.8, edge=.4, flat=True)
    p.put(p.bevel(p.hull([(-x, y * .10, 1.18 + z) for x, z in [(0, -.62), (.52, -.05), (.56, .24), (.34, .44), (.06, .26)] for y in (-1, 1)] + [(-.28, s * .30, 1.24) for s in (-1, 1)] + [(0, s * .20, 1.05) for s in (-1, 1)], 6), .02), lambda c, m, t: mix("#12867e", "#8ff5e8", min(1, max(0, .45 + .6 * m.z))), glow=.8, edge=.4, flat=True)
    for i in range(5): a = i * 1.26 + .4; p.crystal((math.cos(a) * .45, math.sin(a) * .45, .25), (math.cos(a) * .72, math.sin(a) * .72, .72), .10, ("teal", "teal2"), seg=5, glow=.7, bev=0)
