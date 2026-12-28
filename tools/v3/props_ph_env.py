# 20 mon moi truong Rung Soi + lang (concept: concepts/environment/*). Goc toa do o giua day, met that.
from ph_lib import *
DIR = ENV
ALL = {}


def prop(tex=512, **k):
    def d(f):
        def g():
            p = PProp(f.__name__, tex, **{"bevel": .03, "ao": .2, **k}); f(p); return p
        ALL[f.__name__] = g; return f
    return d


GR = lambda q, m, t: mix("#6f9430", "#a3bf45", min(1, max(0, .5 + .6 * m.z)))


def grassy(p, spots, seed=0, r=.32, k=6):  # cum la nho quanh goc vat
    for i, (x, y) in enumerate(spots):
        p.tuft((x, y, 0), r, k, OLIVE, OLIVED, e0=62, e1=5, w=.30, seed=seed + i)


def crown(p, c, R, n, L, W, ca=OLIVE, cb=OLIVED, seed=0, el=(75, 40, 8, -18), drop=-48):  # tan la: loi toi + cac vong la to xoe
    p.rock(c, (R[0] * .74, R[1] * .74, R[2] * .62), "#33551f", n=22, seed=seed, edge=0, var=.05, jit=.04, smooth=True)
    g = random.Random(seed); c = V(c)
    for j, e in enumerate(el):
        m = max(3, round(n * math.cos(math.radians(e))))
        for i in range(m):
            a = 2 * pi * (i + .5 * (j % 2)) / m + g.uniform(-.12, .12); b = math.radians(e + g.uniform(-6, 6))
            d = V((math.cos(a) * math.cos(b), math.sin(a) * math.cos(b), math.sin(b)))
            o = c + V((d.x * R[0] * .62, d.y * R[1] * .62, d.z * R[2] * .66)); k = g.uniform(.88, 1.12)
            p.leaf(tuple(o), a, L * k, W * k, max(e * .55, -6) + 14, drop - (20 if e < 0 else 0), mix(ca, "#b4c84c", g.random() * .4), cb, fold=.2, veins=True)


def roots(p, r, h, n, col=WOOD, seed=0, c=(0, 0)):
    g = random.Random(seed)
    for i in range(n):
        a = 2 * pi * i / n + g.uniform(-.25, .25); d = V((math.cos(a), math.sin(a), 0)); L = r * g.uniform(1.7, 2.3); o = V((*c, 0))
        p.tube([o + d * r * .35 + V((0, 0, h)), o + d * r * .85 + V((0, 0, h * .42)), o + d * L * .8 + V((0, 0, .07)), o + d * L + V((0, 0, -.05))], [r * .5, r * .44, r * .26, r * .08], col, seg=6, n=7, edge=.3, var=.08, dec=[("wood", lambda q, m, t: (t[0] * 2, t[1] * 2))])


BARK = dict(edge=.35, var=.08, dec=[("wood", lambda q, m, t: (t[0] * 3, t[1] * 2))])


@prop()
def env_tree_canopy_a(p):
    roots(p, .42, .75, 7, seed=1)
    p.tube([(0, 0, .1), (.05, 0, .9), (-.06, 0, 1.7), (.0, 0, 2.5)], [.48, .36, .31, .28], WOOD, seg=9, n=8, **BARK)
    for a, z, L in ((.3, 1.9, 1.25), (2.6, 1.7, 1.3), (4.4, 2.0, 1.0)):
        d = V((math.cos(a), math.sin(a), 0)); p.tube([d * .1 + V((0, 0, z)), d * L * .6 + V((0, 0, z + .35)), d * L + V((0, 0, z + .95))], [.20, .15, .09], WOOD, seg=6, n=6, **BARK)
    crown(p, (0, 0, 3.55), (1.35, 1.25, .95), 9, 1.0, .72, seed=1)
    crown(p, (1.25, .05, 2.95), (.85, .85, .62), 7, .78, .58, seed=2, el=(65, 20, -12)); crown(p, (-1.25, .1, 2.85), (.85, .85, .62), 7, .78, .58, seed=3, el=(65, 20, -12))
    p.bind((0, 0, 1.45), (0, 0, 1), .37, 2, .035)
    p.banner((.02, -.42, 1.40), (0, -1, .05), .34, .52, "creamdia")
    for x in (-.28, .30): p.fang((x, -.36, 1.38), (x * 1.05, -.42, 1.12), .045)
    p.stones([(-.95, -.55, .14, .30, .24, .24), (.95, -.5, .1, .22, .18, .18)]); grassy(p, [(-.6, -.8), (.75, -.85), (1.0, .4), (-1.0, .3)])


@prop()
def env_tree_canopy_b(p):
    roots(p, .38, .6, 6, seed=4, c=(-.5, 0))
    T = [(-.5, 0, .1), (-.78, 0, .9), (-.62, 0, 1.8), (.05, 0, 2.5), (.75, 0, 2.75)]
    p.tube(T, [.44, .34, .29, .23, .15], WOOD, seg=9, n=12, up=(0, 1, 0), **BARK)
    p.tube([(-.45, 0, 2.1), (-.75, .1, 2.7), (-.8, .1, 3.0)], [.17, .13, .08], WOOD, seg=6, n=5, up=(0, 1, 0), **BARK)
    crown(p, (-.45, 0, 3.25), (1.05, 1.0, .72), 8, .88, .64, seed=5, el=(68, 25, -8)); crown(p, (.95, 0, 3.0), (1.1, 1.0, .70), 8, .88, .64, seed=6, el=(68, 25, -8))
    p.bind((-.74, 0, 1.2), (.05, 0, 1), .35, 2, .035); p.banner((-.70, -.37, 1.12), (0, -1, .05), .30, .48, "creamdia")
    for x, z in ((.45, 2.5), (.78, 2.5)): p.rope([(x, 0, z + .1), (x, -.02, z - .35)], .022, n=3); p.fang((x, -.02, z - .32), (x, -.02, z - .62), .05)
    p.stones([(.1, -.5, .16, .32, .26, .26), (-1.2, -.35, .1, .22, .2, .18)]); grassy(p, [(-.2, -.8), (-1.25, .2), (.4, .3)], 5)


@prop()
def env_tree_fern(p):
    for i in range(6):
        z = .30 + i * .36; r = .36 - i * .028
        p.lathe([(r * .78, z - .24), (r * 1.08, z + .10), (r * .86, z + .16)], mix(WOOD, WOODD, .15 * (i % 2)), seg=9, edge=.6, var=.10, M=Matrix.Translation((.03 * i, 0, 0)), dec=[("wood", lambda q, m, t: (t[1], t[0] * 3))])
    g = random.Random(3)
    for j, (n, e0, e1, L) in enumerate(((5, 72, -10, 1.5), (7, 40, -52, 1.85), (6, 12, -72, 1.6))):
        for i in range(n):
            a = 2 * pi * (i + j * .5) / n + g.uniform(-.1, .1)
            p.leaf((.16 + math.cos(a) * .08, math.sin(a) * .08, 2.32 - j * .06), a, L, .62, e0, e1, "#5fa34a", "#1f6a48", n=5, jag=5, cut=.62, fold=.24)
    p.bind((.1, 0, 1.55), (.1, 0, 1), .31, 3, .035)
    for x in (.0, .25): p.fang((x, -.30, 1.48), (x, -.36, 1.20), .045)
    p.stones([(.5, -.35, .13, .28, .22, .22)]); grassy(p, [(-.45, -.35), (.35, .4), (-.35, .4)], 8, .42)


@prop()
def env_fern_cluster(p):
    g = random.Random(6)
    for j, (n, e0, e1, L) in enumerate(((5, 80, 25, .95), (8, 55, -30, 1.0))):
        for i in range(n):
            a = 2 * pi * (i + j * .5) / n + g.uniform(-.15, .15); p.leaf((math.cos(a) * .05, math.sin(a) * .05, 0), a, L, .34, e0, e1, "#7fae42", "#2f6d33", jag=4, cut=.6, fold=.22)
    for a in (.4, 2.4, 4.3):
        d = V((math.cos(a), math.sin(a), 0)); P = [d * .1, d * .34 + V((0, 0, .36)), d * .44 + V((0, 0, .60)), d * .58 + V((0, 0, .66)), d * .62 + V((0, 0, .55)), d * .54 + V((0, 0, .52))]
        p.tube(P, [.035, .034, .034, .034, .03, .02], "#8fb84a", seg=6, n=14, edge=0, var=0)
    p.stones([(-.5, -.42, .12, .24, .2, .2), (-.18, -.58, .06, .14, .12, .11)])


@prop(256)
def env_grass_tuft(p):
    g = random.Random(2)
    for i in range(11):
        a = i * 2.4; L = g.uniform(.5, .85); p.leaf((math.cos(a) * .07, math.sin(a) * .07, 0), a, L, .10, 86 - i * 2.2, 40 - i * 7, "#a3bf4a", "#4d7a2a", fold=.25, veins=False)


@prop()
def env_bush_berries(p):
    p.tube([(0, 0, 0), (.02, 0, .5)], [.12, .08], WOOD, seg=6, n=3, **BARK)
    crown(p, (0, 0, .72), (.72, .70, .60), 9, .55, .40, OLIVE, OLIVED, seed=9, el=(75, 42, 8, -22), drop=-30)
    g = random.Random(4)
    for i in range(6):
        a = i * 1.05 + .3; e = .55 + .35 * (i % 2); d = V((math.cos(a) * math.cos(e), math.sin(a) * math.cos(e), math.sin(e))); o = V((0, 0, .72)) + V((d.x * .86, d.y * .84, d.z * .72))
        for k in range(3): p.rock(tuple(o + V((math.cos(k * 2.1) * .07, math.sin(k * 2.1) * .07, .03 * k))), (.075, .075, .075), "#f0932b", n=12, seed=k, edge=0, var=.04, smooth=True, jit=.02)
    p.stones([(-.62, -.4, .1, .22, .18, .18)])


@prop(256)
def env_rock_small(p):
    p.stones([(0, 0, .22, .42, .34, .34), (.42, -.18, .1, .2, .17, .17), (-.4, -.2, .07, .15, .13, .12)], 1); p.moss((-.05, .02, .53), .24, 6, 1); grassy(p, [(.3, .3), (-.42, .18)], 3, .26, 5)


@prop()
def env_boulder_moss(p):
    p.stones([(0, 0, .75, 1.10, .85, .95), (.95, -.35, .35, .55, .45, .52), (-.95, -.3, .25, .42, .38, .38)], 0, n=26)
    p.put(p.hull([(x * .52 - .1, -.80 - .10 * (abs(x) < .9) - d, .82 + z * .5) for x, z in ((-1, -.6), (-.6, -1), (.7, -.95), (1, -.4), (.9, .6), (.3, .95), (-.6, .9), (-1, .4)) for d in (0, .06)], 6), ROCKL, edge=.8, var=.05, dec=[p.dec("key_dark", (-.1, -.95, .82), (0, -1, .1), .62, lim=.5)])
    p.moss((-.1, .05, 1.66), .62, 11, 2, h=.3); p.moss((.95, -.32, .85), .32, 7, 3, h=.3); grassy(p, [(-.5, -.95), (.4, -.98), (1.4, .1), (-1.3, .2)], 11, .4)


@prop()
def env_hollow_log(p):
    c = lambda q, m, t: mix(WOODD, WOOD, .5 + .5 * m.z)
    pr = [(.46, -1.05), (.50, -.4), (.47, .5), (.42, 1.0), (.30, 1.0), (.32, -.9), (.36, -1.05)]
    M = Matrix.Translation((0, 0, .46)) @ Matrix.Rotation(pi / 2, 4, "Y") @ Matrix.Rotation(.3, 4, "Z")
    p.lathe(pr, lambda q, m, t: mix(WOOD, WOODD, .35) if t[1] < .55 else mix("#3a241a", "#d9a566", 1 if t[1] > .94 else 0), seg=11, closed=True, M=M, edge=.4, var=.12, dec=[("wood", lambda q, m, t: (t[1] * 3, t[0] * 4))])
    for a in (.4, 1.5, 2.6, 3.9, 5.2): p.crystal((.92, math.cos(a) * .36, .46 + math.sin(a) * .36), (1.42, math.cos(a) * .46, .50 + math.sin(a) * .5), .11, (WOOD, "#a56e42"), seg=5, glow=0)
    p.tube([(.3, .25, .85), (.5, .45, 1.15), (.62, .5, 1.25)], [.12, .09, .05], WOOD, seg=6, n=4, **BARK)
    p.moss((-.35, 0, .96), .42, 8, 4, h=.3); p.bind((.35, 0, .46), (1, 0, 0), .51, 3, .032); p.banner((.35, -.53, .52), (0, -1, .15), .26, .40, "creamdia")
    for x, z in ((-.55, .62), (-.35, .45)): p.lathe([(.02, 0), (.14, .02), (.15, .05), (0, .10)], "#e9c79a", seg=8, M=Matrix.Translation((x, -.50, z)), edge=0)
    grassy(p, [(-.9, -.5), (.1, -.65), (1.0, .4), (-.6, .55)], 14)


@prop()
def env_rock_wall(p):  # 3 m, noi duoc theo truc X
    g = random.Random(8)
    for i in range(5): p.rock((-1.2 + i * .6, g.uniform(-.05, .05), .36), (.36, .42, .42), (ROCK, ROCK2, ROCKL)[i % 3], n=20, seed=i, floor=0, p=3.4, jit=.06, edge=.9, var=.08)
    for i in range(4): p.rock((-.9 + i * .6, g.uniform(-.05, .05), .92), (.34, .38, .30), (ROCK2, ROCKL, ROCK)[i % 3], n=20, seed=i + 9, p=3.4, jit=.06, edge=.9, var=.08)
    p.put(p.hull([(x * .24, -.40 - d, .40 + z * .24) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1)) for d in (0, .05)], 4), ROCKL, edge=.6, var=.03, dec=[p.dec("key_dark", (0, -.45, .40), (0, -1, 0), .36, lim=.6)])
    p.moss((-.95, 0, 1.2), .34, 7, 2, h=.3); p.moss((.6, 0, 1.2), .30, 6, 5, h=.3); grassy(p, [(-1.3, -.45), (.7, -.5), (1.4, .4)], 17, .3)


def slab4(p, col, seed, top=None, h=1.0):  # khoi dat 4 x 4 m: chan da, mat phang, vien co ru
    q = [(-2, -2), (2, -2), (2, 2), (-2, 2)]
    p.block([(x * .97, y * .97) for x, y in q], q, 0, h * .82, "#7d5a3a", bev=.05, edge=.3, var=.05)
    p.block(q, q, h * .82, h, col, bev=.05, edge=.2, var=.02, dec=top or ())
    g = random.Random(seed)
    for s in range(4):
        R = Matrix.Rotation(s * pi / 2, 3, "Z")
        for i in range(6):
            c = R @ V((-1.7 + i * .68 + g.uniform(-.05, .05), -1.98, h * .28 * g.uniform(.8, 1.2))); p.rock(tuple(c), (.36, .30, h * .36) if s % 2 == 0 else (.30, .36, h * .36), (ROCK, ROCK2, ROCKL)[(i + s) % 3], n=16, seed=seed * 9 + s * 7 + i, floor=0, p=3, jit=.07, edge=.8, var=.08)
        for i in range(11):
            c = R @ V((-1.9 + i * .38, -1.96, h + .02)); d = R @ V((g.uniform(-.3, .3), -1, 0)); p.leaf(tuple(c), math.atan2(d.y, d.x), g.uniform(.34, .46), .24, 14, -88, OLIVE, OLIVED, fold=.2, veins=False)


GT = [("grass", lambda q, m, t: (q[0] / 2, q[1] / 2) if m[2] > .8 else None)]


@prop()
def env_grass_tile(p): slab4(p, "#87a83a", 1, GT)


@prop()
def env_dirt_edge_tile(p):
    slab4(p, "#87a83a", 2, GT); q = [(-1.55, -1.2), (-1.2, -1.55), (1.2, -1.5), (1.55, -1.15), (1.5, 1.2), (1.15, 1.55), (-1.2, 1.5), (-1.5, 1.2)]
    p.block(q, [(x * .97, y * .97) for x, y in q], .97, 1.02, "#a9743f", bev=.02, edge=.2, var=.02)


@prop()
def env_dirt_curve_tile(p):
    slab4(p, "#87a83a", 3, GT)
    A = [i * pi / 2 / 8 for i in range(9)]
    for a, b in zip(A, A[1:]):  # duong cong noi canh truoc voi canh trai, rong 2 m
        P = [(-2 + math.cos(t) * r, -2 + math.sin(t) * r) for t, r in ((a, 1.0), (b, 1.0), (b, 3.0), (a, 3.0))]; p.block(P, P, .97, 1.02, "#a9743f", bev=0, edge=0, var=.02)


@prop()
def env_stepping_stone(p):
    q = [(math.cos(a) * .72 * k, math.sin(a) * .58 * k) for i in range(9) for a, k in [(2 * pi * i / 9 + .2, 1 + .08 * math.sin(i * 2.7))]]
    p.block(q, [(x * .93, y * .93) for x, y in q], 0, .20, ROCKL, bev=.035, edge=.9, var=.04, dec=[p.dec("tealkey", (0, 0, .2), (0, 0, 1), .62, up=(0, 1, 0), lim=.8)])
    p.stones([(-.72, -.45, .06, .16, .13, .12)], 2); p.moss((.62, .3, .12), .18, 5, 1); p.moss((-.5, .42, .12), .15, 5, 2)


def post(p, x, y, h, r=.15, seed=0):
    p.log((x, y, -.05), (x, y, h), r, r2=r * .92); p.bind((x, y, h * .80), (0, 0, 1), r * 1.06, 2, .028)


@prop()
def env_fence(p):  # 2,4 m
    for x in (-1.1, 1.1): post(p, x, 0, 1.15, .17); p.fang((x * .86, -.16, .90), (x * .84, -.24, .58), .055)
    p.log((-1.15, 0, .88), (1.15, 0, .84), .10); p.log((-1.15, .02, .42), (1.15, .02, .45), .08); p.banner((0, -.12, .90), (0, -1, 0), .46, .58, "creamdia")
    p.stones([(-1.3, -.2, .08, .17, .14, .14), (1.32, .1, .08, .17, .15, .15)]); grassy(p, [(-.9, -.2), (1.0, -.25)], 20, .28, 5)


def pillar(p, x, w, h, seed, key=True, n=3):
    z = 0
    for i in range(n):
        H = h / n; k = 1 - .14 * i; p.rock((x * (1 - .02 * i), 0, z + H * .5), (w * k, w * .92 * k, H * .62), (ROCK, ROCK2, ROCK)[i % 3], n=24, seed=seed + i, floor=0 if i == 0 else None, p=3.4, jit=.06, edge=.9, var=.08); z += H


@prop()
def env_gate_keystone(p):
    for s in (-1, 1):
        pillar(p, s * 1.25, .52, 2.3, 5 + s); p.bind((s * 1.22, 0, 2.05), (0, 0, 1), .47, 3, .05)
        p.fang((s * 1.15, -.05, 2.55), (s * 1.95, -.1, 3.15), .24, (s * .32, 0, -.25), seg=9, n=9)
        p.put(p.hull([(s * 1.25 + x * .3, -.50 - d, .95 + z * .3) for x, z in ((-1, 0), (0, -1), (1, 0), (0, 1)) for d in (0, .05)], 3), ROCK2, edge=.5, var=.02, dec=[p.dec("tealkey_glow", (s * 1.25, -.55, .95), (0, -1, 0), .40, lim=.6)])
    p.put(p.bevel(p.hull([(x, y * .42, z) for x, z in ((-1.05, 2.35), (1.05, 2.35), (-.95, 2.95), (.95, 2.95), (-.4, 3.25), (.4, 3.25), (0, 2.2)) for y in (-1, 1)], 6), .05), ROCK2, edge=.9, var=.08, dec=[p.dec("tealdia_glow", (0, -.42, 2.75), (0, -1, 0), .62, lim=.7)])
    for i in range(4): x = -.45 + i * .3; p.fang((x, -.2, 2.3), (x, -.22, 1.92), .06)
    p.moss((0, 0, 3.24), .4, 7, 1, h=.25); grassy(p, [(-1.8, -.3), (1.75, -.35), (-.75, .4)], 22, .34)


@prop()
def env_checkpoint(p):
    p.rock((0, 0, .85), (.62, .46, 1.02), ROCK2, n=30, seed=3, floor=0, p=2.7, jit=.05, edge=.9, var=.08)
    p.put(p.hull([(x * .30, -.40 - .06 * (1 - z) * .5 - d, 1.32 + z * .30) for x, z in ((-1, 0), (0, -1), (1, 0), (0, 1)) for d in (0, .06)], 3), "#575156", edge=.5, var=.02, dec=[p.dec("tealdia_glow", (0, -.47, 1.32), (0, -1, 0), .52, lim=.5)])
    for i, z in enumerate((.86, .94)): p.rope(ell(0, 0, z, .64, .49, 12, .03 * (-1) ** i), .042, closed=True, n=26)
    p.fang((-.08, -.50, .86), (-.02, -.58, .42), .065); p.banner((.34, -.46, .88), (.35, -1, .05), .34, .62, "creamchev")
    p.stones([(-.62, -.35, .16, .30, .25, .25), (.66, -.2, .12, .22, .2, .2), (.42, -.55, .07, .14, .12, .12)], 1); grassy(p, [(-.85, .05), (.85, .15), (-.3, .6)], 25, .4)


@prop()
def env_chest(p):  # nut lid = nap, ban le o (0, .42, .55)
    W, D, H = .72, .44, .55
    p.box((0, 0, H / 2 + .04), (W * 2 - .1, D * 2 - .1, H - .02), WOODD, bev=.02)
    for i in range(3):
        z = .15 + i * .165
        for s in (-1, 1): p.box((0, s * (D - .02), z), (W * 2 - .16, .07, .15), WOOD, bev=.014, edge=.6, var=.1, dec=[("wood", lambda q, m, t: (q[0], q[2] * 3))]); p.box((s * (W - .02), 0, z), (.07, D * 2 - .16, .15), WOOD, bev=.014, edge=.6, var=.1, dec=[("wood", lambda q, m, t: (q[1], q[2] * 3))])
    for x in (-1, 1):
        for y in (-1, 1): p.rock((x * W, y * D, .12), (.15, .15, .14), BONE, n=16, seed=int(x + 2 * y) + 4, floor=0, p=3.2, jit=.05, edge=.5, var=.03); p.box((x * W, y * D, .36), (.15, .15, .34), BONE2, bev=.03, edge=.5, var=.04)
    for s in (-1, 1): p.box((0, s * (D + .02), H - .02), (W * 2, .08, .09), BONE2, bev=.02, edge=.5); p.box((s * (W + .02), 0, H - .02), (.08, D * 2, .09), BONE2, bev=.02, edge=.5)
    p.node = "lid"
    A = [i * pi / 6 for i in range(7)]
    for a, b in zip(A, A[1:]):
        f = lambda t, r: (math.cos(t) * D * r, H + .03 + math.sin(t) * .42 * r); P = [f(a, .98), f(b, .98), f(b, .80), f(a, .80)]
        p.put(p.bevel(p.hull([(x, y, z) for y, z in P for x in (-W + .04, W - .04)], 2), .014), WOOD, edge=.6, var=.12, dec=[("wood", lambda q, m, t: (q[0], q[1] * 3 + q[2] * 3))])
        for s in (-1, 1): P = [f(a, 1.12), f(b, 1.12), f(b, .74), f(a, .74)]; p.put(p.bevel(p.hull([(x, y, z) for y, z in P for x in (s * W - .10, s * W + .08)], 2), .022), BONE, edge=.5, var=.05)
    for s in (-1, 1): p.put(p.hull([(s * (W - .06) + d, math.cos(t) * D * .82, H + .03 + math.sin(t) * .34) for t in A for d in (-.02, .02)], 3), WOODD, edge=0)
    p.box((0, -D - .02, H + .08), (W * 2, .08, .09), BONE2, bev=.02, edge=.5)
    p.flap([(0, y, z) for y, z in [(math.cos(t) * D * 1.05, H + .04 + math.sin(t) * .455) for t in (1.75, 2.1, 2.45, 2.75, 2.95)]], [(0, math.cos(t), math.sin(t)) for t in (1.75, 2.1, 2.45, 2.75, 2.95)], .40, TEAL, TEALD, [1, 1, 1, 1, .3], motif="creamchev", ds=.8, at=.6)
    p.gem((0, -D - .09, H + .0), (0, -1, 0), .23, glow=.5)
    p.box((0, -D - .19, H - .02), (.035, .03, .12), "#1d2a2a", bev=0, edge=0)


@prop()
def env_stone_deposit(p):
    p.stones([(0, .05, .42, .52, .46, .60), (.52, -.12, .26, .38, .34, .40), (-.50, -.12, .22, .36, .34, .36), (.1, -.50, .16, .30, .26, .26)], 0)
    for a, b, r in (((.05, .05, .75), (.18, .0, 1.42), .20), ((-.12, .1, .75), (-.32, .12, 1.18), .13), ((.52, -.2, .5), (.72, -.32, .92), .15), ((-.5, -.25, .42), (-.62, -.42, .72), .11)): p.crystal(a, b, r, ("#f08a1c", "#ffcf52"), seg=6, sh=.62, glow=.55)
    grassy(p, [(-.8, .2), (.85, .25)], 28, .26, 5)


@prop()
def env_wood_pile(p):
    for (y, z, x0) in ((-.27, .17, 0), (.10, .17, .06), (.44, .16, -.04), (-.08, .46, .04), (.27, .45, -.05), (.1, .72, .02)): p.log((-.75 + x0, y, z), (.75 + x0, y, z), .17)
    p.tube([(.1, .1, .8), (.35, 0, 1.08)], [.06, .04], WOOD, seg=6, n=3, **BARK); p.tuft((.36, 0, 1.06), .24, 3, "#a3c545", OLIVED, seed=2)
    for x in (-.28, .30): p.rope([(x, -.46, .16), (x, -.30, .56), (x, .02, .90), (x, .30, .80), (x, .60, .42), (x, .62, .12)], .035, n=16)
    p.stones([(.72, -.48, .07, .16, .13, .13)])


# ---------------- lang ----------------
def tealflag(p, c, n, w, h, m="creamdia"): p.banner(c, n, w, h, m)


@prop(1024)
def env_craft_station(p):
    for x, y in ((-.95, -.35), (.95, -.35), (-.95, .45), (.95, .45)): p.rock((x, y, .22), (.32, .30, .30), ROCK2, n=20, seed=int(x * 3 + y * 5) + 9, floor=0, p=3.2, jit=.06, edge=.9, var=.06)
    p.box((0, .05, .55), (1.7, .8, .6), WOODD, bev=.03, edge=.4, dec=[("wood", lambda q, m, t: (q[2], q[0] * 2))])
    q = [(-1.25, -.5), (-1.05, -.68), (1.0, -.70), (1.25, -.45), (1.22, .45), (1.0, .62), (-1.05, .6), (-1.25, .4)]
    p.block([(x * .95, y * .95) for x, y in q], q, .84, 1.06, ROCKL, bev=.045, edge=.9, var=.05)
    for i in range(6):
        x = -.78 + i * .31; h = 2.35 - abs(i - 2.5) * .16; p.box((x, .48, h / 2 + .3), (.29, .10, h - .2), WOOD, bev=.02, edge=.6, var=.12, dec=[("wood", lambda q, m, t: (q[2], q[0] * 3))])
    for z in (1.35, 2.0): p.box((0, .40, z), (1.85, .07, .11), WOODD, bev=.015)
    p.fang((-.45, .35, 2.42), (-1.35, .2, 1.65), .24, (-.28, 0, .28), seg=9, n=10); p.log((-.5, .38, 2.42), (1.25, .36, 2.36), .15, bend=(0, 0, .14)); p.bind((.72, .37, 2.48), (1, 0, -.1), .165, 3, .035); p.bind((-.45, .37, 2.42), (1, 0, .2), .22, 3, .035)
    p.put(p.bevel(p.hull([(x, .32 + y * .16, 2.62 + z) for x, z in ((-.40, -.12), (0, -.34), (.40, -.12), (.36, .16), (0, .34), (-.36, .16)) for y in (-1, 1)], 3), .03), ROCK2, edge=.8); p.gem((0, .14, 2.62), (0, -1, 0), .20)
    p.rope([(1.18, .30, 2.36), (1.18, .28, 2.10)], .02, n=3); p.lathe([(.05, 0), (.14, .05), (.16, .14), (.10, .24), (.05, .27)], "#ffb030", seg=9, M=Matrix.Translation((1.18, .28, 1.82)), glow=.9, edge=.2)
    # riu + dao treo, bua tren ban
    p.log((-.35, .36, 1.42), (-.35, .34, 2.10), .035, seg=6); p.put(p.bevel(p.hull([(-.35 + x, .34 + y * .05, 1.95 + z) for x, z, in ((-.30, -.16), (-.32, .14), (-.05, .08), (-.05, -.08), (.12, .07), (.12, -.07)) for y in (-1, 1)], 3), .012), "#8c9296", edge=1)
    for x in (.12, .30): p.log((x, .35, 1.50), (x, .35, 1.68), .028, seg=5); p.crystal((x, .35, 1.68), (x, .35, 2.05), .05, ("#80878c", "#c9d0d2"), seg=4, glow=0)
    p.log((-.55, -.30, 1.12), (.0, -.42, 1.12), .035, seg=6); p.box((-.55, -.30, 1.15), (.20, .32, .18), "#7d8488", bev=.025, edge=1)
    p.pot((.82, -.1, 1.05), .24, .20, WOOD, lip=1.0)
    for i in range(6): a = i * 1.05; p.crystal((.82 + math.cos(a) * .11, -.1 + math.sin(a) * .11, 1.18), (.82 + math.cos(a) * .14, -.1 + math.sin(a) * .14, 1.36), .07, ("teal", "teal2"), seg=5, glow=.4, bev=0)
    p.flap([(0, -.45, 1.09), (0, -.70, 1.09), (0, -.74, .95), (0, -.75, .70), (0, -.75, .42)], [(0, 0, 1), (0, -.5, 1), (0, -1, .1), (0, -1, 0), (0, -1, 0)], .52, TEAL, TEALD, [1, 1, 1, .95, .15], motif="creamdia", ds=.72, at=.66)
    p.pot((-1.22, -.55, 0), .24, .62, ROCKL, lip=.95); p.bind((-1.22, -.55, .36), (0, 0, 1), .25, 2, .03)
    for i, (dx, dy) in enumerate(((-.08, 0), (.08, .05), (0, -.09))): p.log((-1.22 + dx, -.55 + dy, .5), (-1.22 + dx * 2.4, -.55 + dy * 2, 1.08), .026, seg=5, cut=False); p.crystal((-1.22 + dx * 2.4, -.55 + dy * 2, 1.06), (-1.22 + dx * 2.9, -.55 + dy * 2.3, 1.36), .07, ("#80878c", "#c9d0d2"), seg=4, glow=0, bev=0)


def thatch(p, path, rows, W, seed=0, ca="#f0bd55", cb="#a8702a", L=.8, tilt=.12):  # path(u, k) -> (diem, phap tuyen, huong xuoi)
    g = random.Random(seed)
    for k, n in enumerate(rows):
        for i in range(n):
            c, m, d = path((i + .5 * (k % 2) + g.uniform(-.1, .1)) / n, k / max(1, len(rows) - 1)); p.fur(V(c) + V(m).normalized() * .05, m, d, L * g.uniform(.9, 1.12), W * g.uniform(.95, 1.15), ca, cb, lift=tilt, th=.12, rows=4, sharp=.12)


def cone(p, z0, r0, z1, r1):
    def f(u, k):
        a = 2 * pi * u; r = r0 + (r1 - r0) * k; z = z0 + (z1 - z0) * k; d = V((math.cos(a), math.sin(a), 0)); dn = (d * (r1 - r0) + V((0, 0, z1 - z0))).normalized(); n = d * -dn.z + V((0, 0, d.dot(dn)))
        return d * r + V((0, 0, z)), n, dn
    return f


@prop(1024)
def env_chief_tent(p):
    n = 14
    for i in range(n):
        a = 2 * pi * i / n + pi / n
        if abs((a - 1.5 * pi)) < .30: continue
        p.rock((math.cos(a) * 2.25, math.sin(a) * 2.25, .22), (.46, .40, .34), (ROCK, ROCK2, ROCKL)[i % 3], n=18, seed=i, floor=0, p=3.2, jit=.06, edge=.9, var=.06, tilt=0)
    p.lathe([(2.1, 0), (2.1, .10), (0, .10)], "#8a6138", seg=20, edge=0)
    A = [2 * pi * i / 10 + pi / 10 for i in range(10)]
    for i, a in enumerate(A):  # vai leu giua cac cot, cua o mat truoc
        b = A[(i + 1) % 10] + (2 * pi if i == 9 else 0); f = lambda t, r, z: (math.cos(t) * r, math.sin(t) * r, z)
        m = (a + b) / 2
        if abs(m - 1.5 * pi) < .05:
            p.put(p.hull([f(a, 1.7, .1), f(b, 1.7, .1), f(a, .5, 2.7), f(b, .5, 2.7), f(a, 1.6, .1), f(b, 1.6, .1)], 3), "#2a1a14", edge=0, var=0); continue
        p.put(p.hull([f(a, 1.95, .1), f(b, 1.95, .1), f(a, .45, 3.0), f(b, .45, 3.0), f(a, 1.85, .1), f(b, 1.85, .1), f(m, 1.98, .1)], 2), "#e9c08a", edge=.2, var=.05, dec=[p.tex3("crackle", 1.6)])
    for i, a in enumerate(A):
        d = V((math.cos(a), math.sin(a), 0)); p.log(d * 2.08, d * .34 + V((0, 0, 3.35)), .11, r2=.08, cut=False, seg=7); p.bind(d * 1.45 + V((0, 0, 1.18)), (d * -1.74 + V((0, 0, 3.35))), .12, 2, .032, n=9)
    for s in (-1, 1): p.flap([(s * .10, -.78, 2.25), (s * .30, -1.15, 1.6), (s * .52, -1.55, .9), (s * .60, -1.85, .25)], (s * .2, -1, .5), .42, "#c8763a", "#8a4522", [.3, .8, 1, .8])
    thatch(p, cone(p, 2.05, 1.12, 3.05, .42), (16, 13, 10), .52, 3, L=.95)
    p.rope(ell(0, 0, 3.10, .50, .50, 12), .06, closed=True, n=24); p.rope(ell(0, 0, 3.22, .44, .44, 12), .06, closed=True, n=24)
    for i in range(7): a = i * .9; p.crystal((math.cos(a) * .16, math.sin(a) * .16, 3.2), (math.cos(a) * .34, math.sin(a) * .34, 3.72), .11, (WOODD, WOOD), seg=5, glow=0)
    for s in (-1, 1): p.fang((s * .22, -.12, 3.42), (s * .55, -.18, 4.35), .17, (s * .42, 0, -.10), seg=9, n=10)
    p.gem((0, -.52, 3.20), (0, -1, .35), .25)
    p.banner((0, -.74, 2.86), (0, -1, .55), .46, .82, "creamdia")
    for s in (-1, 1): p.banner((s * 1.02, -1.18, 1.72), (s * .75, -1, .55), .40, .72, "creamdia")
    p.block([(-.42, -2.35), (.42, -2.35), (.42, -1.5), (-.42, -1.5)], [(-.42, -2.35), (.42, -2.35), (.42, -1.5), (-.42, -1.5)], .10, .14, TEAL, bev=0, edge=0, dec=[p.dec("creamdia", (0, -1.92, .14), (0, 0, 1), .72, up=(0, 1, 0), lim=.6)])


@prop(1024)
def env_pet_pen(p):
    R = 1.7
    for i in range(14): a = 2 * pi * i / 14; p.rock((math.cos(a) * (R + .12), math.sin(a) * (R + .12), .16), (.40, .34, .26), (ROCK2, ROCKL, ROCK)[i % 3], n=16, seed=i, floor=0, p=3.2, jit=.06, edge=.9, var=.06)
    p.lathe([(R, 0), (R, .10), (0, .10)], "#b98048", seg=20, edge=0)
    n = 9
    for i in range(n):
        a = -pi / 2 + 2 * pi * (i + .5) / n; tall = math.sin(a) > .2; x, y = math.cos(a) * R, math.sin(a) * R; post(p, x, y, 2.15 if tall else .95, .15)
        b = -pi / 2 + 2 * pi * (i + 1.5) / n
        for z in (.38, .74): p.tube([(math.cos(t) * R, math.sin(t) * R, z) for t in np.linspace(a, b, 4)], .055, "#c9974c", seg=6, n=5, edge=.2, var=.06)
        for k in range(3):
            t0, t1 = a + (b - a) * k / 3, a + (b - a) * (k + 1) / 3
            for u, w in ((.36, .76), (.76, .36)): p.tube([(math.cos(t0) * R, math.sin(t0) * R, u), (math.cos(t1) * R, math.sin(t1) * R, w)], .032, "#b9823c", seg=5, n=2, edge=0)
    T = [(-1.45, .75, 2.02), (1.40, .75, 2.02), (.95, 1.45, 2.25), (0, 1.7, 2.3), (-.95, 1.45, 2.25)]
    p.put(p.hull([(-1.4, .62, 1.95), (1.4, .62, 1.95), (0, .55, 1.72), (1.0, 1.5, 2.22), (-1.0, 1.5, 2.22), (0, 1.72, 2.25), (0, 1.0, 1.92), (0, .6, 1.70)], 1), "#ecd2a0", edge=.2, var=.03)
    for dx, dz, r in ((0, 0, .13), (-.17, .16, .065), (-.06, .24, .065), (.07, .24, .065), (.18, .16, .065)): p.lathe([(r, 0), (r, .02), (0, .02)], "#c98238", seg=8, M=Matrix.Translation((dx, .52, 1.80 + dz)) @ Matrix.Rotation(1.25, 4, "X"), edge=0)
    x, y = 1.62, -.35  # cot so bo + long vu
    p.log((x, y, 0), (x, y, 2.3), .15, r2=.12); p.bind((x, y, 1.9), (0, 0, 1), .15, 3, .03); p.gem((x, y - .17, 1.35), (0, -1, 0), .16)
    p.rock((x, y - .12, 2.42), (.24, .20, .22), BONE, n=22, seed=2, edge=.4, var=.03, jit=.04); p.rock((x, y - .30, 2.20), (.13, .15, .20), BONE, n=16, seed=5, edge=.4, var=.03, jit=.04)
    for s in (-1, 1): p.rock((x + s * .10, y - .29, 2.40), (.06, .05, .065), "#2c1c18", n=10, seed=1, edge=0); p.fang((x + s * .18, y - .1, 2.50), (x + s * .50, y - .12, 2.86), .085, (s * .14, 0, -.10))
    for k, (c1, c2) in enumerate((("#f08a2a", "#b0521a"), ("#2b9c93", TEALD), ("#f08a2a", "#b0521a"))): p.fur((x + .12 + k * .06, y + .08, 2.5), (.3, -1, .2), (.25 + k * .25, 0, 1), .72 - k * .1, .17, c1, c2, th=.08)
    p.banner((-1.62, -.1, 1.55) if 0 else (-1.45, .48, 1.92), (-.5, -1, 0), .34, .56, "creamdia"); p.pot((1.75, -1.15, 0), .34, .30, ROCKL, lip=1.0)
    for i in range(8): a = i * 2.4; r = .20 * math.sqrt(i / 8); p.rock((1.75 + math.cos(a) * r, -1.15 + math.sin(a) * r, .27), (.07, .07, .07), "#f3a02c", n=10, seed=i, edge=0, smooth=True)


@prop(1024)
def env_storage_hut(p):
    for s in (-1, 1): p.stones([(s * 1.45, -.45, .35, .46, .42, .5), (s * 1.5, .35, .35, .45, .45, .5), (s * 1.35, -.4, 1.0, .36, .34, .36), (s * 1.4, .4, 1.0, .36, .4, .36)], 1 + s)
    p.box((0, .75, .95), (2.7, .14, 1.9), WOODD, bev=.03, dec=[("wood", lambda q, m, t: (q[2], q[0] * 2))]); p.box((0, .1, .08), (2.5, 1.4, .14), "#8a6138", bev=.02)
    for z in (.78, 1.42): p.box((0, .35, z), (2.3, .7, .08), WOOD, bev=.02, edge=.6)
    for x in (-1.12, 1.12): p.log((x, -.55, 0), (x, -.55, 2.0), .12)
    for i, (x, z, s) in enumerate(((-.55, .14, .56), (.18, .14, .50), (.74, .14, .44))): p.box((x, .10, z + s / 2), (s, s, s), WOOD, bev=.02, edge=.7, var=.05, dec=[("wood", lambda q, m, t: (q[0], q[2] * 3))]); p.box((x, .10 - s / 2, z + s / 2), (s * .9, .03, .07), BONE2, bev=.008, R=Matrix.Rotation(.75, 3, "Y"))
    p.pot((-.6, .3, .82), .22, .42, "#c06e3a", dec=[("zigzag", lambda q, m, t: (t[0] * 1, t[1]))]); p.lathe([(.12, 0), (.12, .5), (0, .5)], "#e5c48c", seg=8, M=Matrix.Translation((.0, .25, .95)) @ Matrix.Rotation(pi / 2, 4, "Y"), edge=0); p.lathe([(.12, 0), (.12, .5), (0, .5)], "#d8b277", seg=8, M=Matrix.Translation((.0, .5, .95)) @ Matrix.Rotation(pi / 2, 4, "Y"), edge=0)
    p.box((.7, .35, 1.0), (.5, .4, .36), "#c9974c", bev=.03, edge=.5)
    ap, ev = 3.05, 1.85  # mai: dinh, diem
    for s in (-1, 1): p.put(p.hull([(0, -1.05, ap - .12), (0, 1.0, ap - .12), (s * 1.95, -1.05, ev - .12), (s * 1.95, 1.0, ev - .12), (0, -1.05, ap - .24), (0, 1.0, ap - .24), (s * 1.95, -1.05, ev - .24), (s * 1.95, 1.0, ev - .24)], 1), WOODD, edge=.2)
    for s in (-1, 1):
        def f(u, k, s=s): x = s * (1.45 - 1.25 * k); z = ap - abs(x) * (ap - ev) / 1.95; return (x, -1.05 + 2.1 * u, z), (s * .52, 0, .85), (s * .85, 0, -.52)
        thatch(p, f, (8, 7, 8, 7), .42, 5 + s, L=.85)
        for y in (-1.12, 1.02): p.log((-s * .32, y, ap + .22), (s * 2.12, y, ev - .10), .14)
    p.log((0, -1.35, ap - .02), (0, 1.25, ap - .02), .15); p.bind((0, -1.12, ap - .02), (0, 1, 0), .24, 3, .045); p.banner((0, -1.30, ap - .22), (0, -1, 0), .46, .90, "creamdia")
    p.pot((-1.75, -1.1, 0), .30, .62, "#c06e3a", dec=[("zigzag", lambda q, m, t: (t[0], t[1]))]); p.pot((-1.25, -1.30, 0), .27, .52, "#d0803f", dec=[("zigzag", lambda q, m, t: (t[0], t[1]))])


@prop(1024)
def env_welcome_sign(p):
    for s in (-1, 1):
        p.rock((s * 1.75, 0, .9), (.66, .52, 1.12), ROCKL, n=28, seed=6 + s, floor=0, p=2.8, jit=.05, edge=.9, var=.07); p.stones([(s * 2.35, -.3, .25, .42, .36, .36), (s * 1.3, -.5, .15, .28, .24, .24)], 1)
        p.put(p.hull([(s * 1.75 + x * .36, -.50 + .05 * z - d, 1.12 + z * .36) for x, z in ((-1, 0), (0, -1), (1, 0), (0, 1)) for d in (0, .06)], 3), ROCK2, edge=.5, dec=[p.dec("tealkey_glow", (s * 1.75, -.55, 1.12), (0, -1, 0), .52, lim=.6)])
        for i, z in enumerate((.55, .64)): p.rope(ell(s * 1.75, 0, z, .70, .56, 12, .05 * (-1) ** i), .05, closed=True, n=26)
        p.log((s * 1.75, .05, 1.6), (s * 1.62, .05, 2.75), .16); p.fang((s * 1.75, 0, 2.95), (s * 2.35, -.05, 3.62), .24, (s * .32, 0, -.14), seg=9, n=9); p.bind((s * 1.4, .02, 2.86), (1, 0, 0), .19, 4, .045)
        p.rope([(s * 1.0, -.1, 2.85), (s * 1.0, -.12, 2.45)], .022, n=3); p.fang((s * 1.0, -.12, 2.48), (s * 1.0, -.14, 2.05), .07)
    p.log((-2.15, .02, 2.72), (2.15, .02, 2.72), .17, bend=(0, 0, .32), n=9)
    p.put(p.bevel(p.hull([(x, -.05 + y * .22, 3.10 + z) for x, z in ((-.42, -.14), (0, -.36), (.42, -.14), (.38, .2), (0, .38), (-.38, .2)) for y in (-1, 1)], 3), .035), ROCK2, edge=.8); p.gem((0, -.28, 3.10), (0, -1, 0), .22)
    P = [(-.62, 0), (.62, 0), (.66, -.5), (.52, -.95), (.2, -1.05), (0, -1.28), (-.22, -1.05), (-.52, -.92), (-.66, -.5)]
    p.put(p.hull([(x, -.16 - d, 2.72 + z) for x, z in P for d in (0, .04)], 2), "#ecd2a0", edge=.4, var=.02, dec=[p.dec("sunmt", (0, -.2, 2.18), (0, -1, 0), .95, lim=.6)])
    for x in (-.45, .45): p.rope([(x, -.1, 2.95), (x, -.18, 2.68)], .03, n=3)
    for i, (x, y) in enumerate(((-.7, -.1), (0, .05), (.7, -.1), (-.35, -.6), (.4, -.6))): p.rock((x, y, .03), (.36, .28, .07), ROCKL, n=14, seed=i, floor=0, p=3, edge=.7, var=.05)


MOTIF["sunmt"] = lambda: stroke([[(.5 + .2 * math.cos(a), .50 + .2 * math.sin(a)) for a in np.linspace(.1, pi - .1, 9)], *[[(.5 + .28 * math.cos(a), .50 + .28 * math.sin(a)), (.5 + .38 * math.cos(a), .50 + .38 * math.sin(a))] for a in np.linspace(.15, pi - .15, 6)], [(.18, .16), (.38, .40), (.5, .26), (.64, .42), (.84, .16)]], .055, "#d98324")


@prop(1024)
def env_boss_gate(p):  # rong 6 m, long 2,8 m; mat truoc -Y
    for s in (-1, 1):
        p.stones([(s * 2.25, 0, .5, .95, .80, .66), (s * 2.12, .02, 1.45, .74, .66, .78), (s * 2.0, 0, 2.45, .66, .62, .72), (s * 2.95, -.35, .3, .5, .45, .42), (s * 1.75, -.62, .2, .4, .32, .3)], 0, col=("#5a5457", "#655f61", "#5f595c"), n=26)
        for z, k in ((1.45, .62),):
            p.put(p.hull([(s * 2.12 + x * k, -.70 - d, z + y * k * 1.15) for x, y in ((-1, 0), (0, -1), (1, 0), (0, 1)) for d in (0, .08)], 3), "#4f494d", edge=.5, dec=[p.dec("tealkey_glow", (s * 2.12, -.78, z), (0, -1, 0), .92, lim=.6)])
        p.bind((s * 2.12, 0, .98), (0, 0, 1), .83, 2, .06, ry=.74); p.moss((s * 2.9, -.3, .72), .36, 6, 2, h=.3); p.moss((s * 2.5, -.3, 1.02), .3, 6, 3, h=.3)
        for k, (c1, c2) in enumerate((("#e08a34", "#a5531f"), ("#e8a24a", "#a5531f"), ("#e08a34", "#a5531f"))): p.fur((s * (1.55 + k * .28), -.62, 2.95), (0, -1, .1), (s * (.1 + k * .15), 0, -1), .72, .30, c1, c2, th=.08)
        p.banner((s * 2.45, -.72, 3.02), (0, -1, .05), .36, .90, "creamdia"); p.fang((s * 1.62, -.66, 2.95), (s * 1.60, -.70, 2.32), .11); p.bind((s * 1.62, -.5, 3.05), (1, 0, 0), .17, 3, .05); p.bind((s * 2.3, -.5, 3.05), (1, 0, 0), .17, 3, .05)
    for i, (x, w) in enumerate(((-2.35, .85), (-.95, .82), (.5, .85), (1.95, .95))): p.rock((x, .08, 3.42), (w, .78, .46), ("#5a5457", "#655f61")[i % 2], n=26, seed=i + 30, p=3.6, jit=.05, edge=.9, var=.07)
    p.rock((0, .1, 3.95), (1.3, .62, .42), "#655f61", n=24, seed=41, p=3, jit=.05, edge=.9, var=.07)
    p.log((-2.75, -.5, 3.05), (2.75, -.5, 3.05), .15)
    p.put(p.bevel(p.hull([(x, -.72 - .16 * (abs(x) < .4) + y, 3.72 + z) for x, z in ((-1.0, .02), (-.5, -.28), (0, -.52), (.5, -.28), (1.0, .02), (.75, .30), (0, .46), (-.75, .30)) for y in (0, .28)], 4), .04), BONE, edge=.5, var=.03, dec=[p.dec("tealdia_glow", (0, -.88, 3.75), (0, -1, 0), .62, lim=.6)])
    for s in (-1, 1): p.fang((s * .80, -.62, 3.78), (s * 1.62, -.66, 4.92), .30, (s * .62, 0, -.18), seg=10, n=11)
    p.gem((0, -.72, 3.05), (0, -1, 0), .32, glow=.9); p.moss((-1.9, 0, 3.88), .5, 8, 5, h=.25); p.moss((1.6, 0, 3.88), .5, 8, 6, h=.25)


@prop(512)
def env_brazier(p):  # them ngoai manifest: lo lua trong concept canh lang / san boss
    for i in range(6): a = i * pi / 3; p.rock((math.cos(a) * .34, math.sin(a) * .34, .22), (.22, .22, .27), (ROCK2, ROCKL)[i % 2], n=16, seed=i, floor=0, p=3, edge=.9, var=.06)
    p.rope(ell(0, 0, .30, .56, .56, 12), .035, closed=True, n=24); p.pot((0, 0, .36), .46, .28, ROCK, lip=1.05)
    for i in range(3): a = i * 2.1; p.log((math.cos(a) * .25, math.sin(a) * .25, .60), (-math.cos(a) * .22, -math.sin(a) * .22, .68), .06, seg=6)
    for a, b, r in (((0, 0, .6), (.03, 0, 1.25), .20), ((.14, .05, .6), (.22, .05, 1.0), .12), ((-.14, -.03, .6), (-.20, -.03, 1.05), .13)): p.crystal(a, b, r, ("#ff8a1c", "#ffe06a"), seg=6, sh=.35, glow=1.0, bev=0)
