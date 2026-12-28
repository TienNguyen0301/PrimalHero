# Chang 2 "Hang Pha Le": bo pha le, doi hang, dan lang di lam, cong trinh cap 4-5, lan go, mo da.
from ph_lib import *
import props_ph_env as E
import props_ph_rua as RU
from props_ph_cre import PH, NC, H, chop, paw, frame, ease, arms, fist, skirt
from props_ph_env import grassy, post, thatch, cone
DIRS = {}
ALL = {}
DIR = ENV
PUR = ("#7a35d6", "#dba6ff")
GOLD = "#d9a441"


def prop(tex=512, **k):
    def d(f):
        def g():
            p = PProp(f.__name__, tex, **k); f(p); return p
        ALL[f.__name__] = g; return f
    return d


def cre(f):
    ALL[f.__name__] = f; DIRS[f.__name__] = CRE; return f


PProp = RU.PProp
s1 = lambda t, ph=0: math.sin(2 * pi * (t + ph))


def spikes(p, c, n, r, h, seed=0, col=PUR, glow=.6, lean=.35, k=.16):  # cum tinh the
    g = random.Random(seed)
    for i in range(n):
        a = 2 * pi * i / max(1, n - 1) + seed; q = 0 if i == 0 else 1; o = V(c) + V((math.cos(a) * r * q, math.sin(a) * r * q, 0)); L = h * (1 if i == 0 else g.uniform(.5, .75))
        p.crystal(tuple(o), tuple(o + V((math.cos(a) * lean * L * q, math.sin(a) * lean * L * q, L))), k * (1.25 if i == 0 else g.uniform(.7, .95)) * (h / 1.0) ** .4, col, seg=6, sh=.66, glow=glow, bev=0, seed=i)


# ---------------- quai ----------------
@cre
def enemy_crystal_beetle():
    p = PH("enemy_crystal_beetle", edge=.02); p.tex = 512; p.legs = {}; p.face = (0, -1.2, .6); p.u = 1.0
    A, B, C = "#4b4560", "#2d2940", "#b98a5a"
    p.bone("Root", "", (0, 0, 0), (0, 0, .3), False); p.bone("Body", "Root", (0, .5, .62), (0, -.5, .62)); p.bone("Head", "Body", (0, -.72, .56), (0, -1.25, .50)); p.bone("ManL", "Head", (.16, -1.15, .46), (.10, -1.6, .42)); p.bone("ManR", "Head", (-.16, -1.15, .46), (-.10, -1.6, .42))
    LG = [("F", -.48, -.55), ("M", .0, .0), ("B", .48, .55)]
    for n, y, dy in LG:
        for s, q in ((1, "L"), (-1, "R")): p.bone(n + q, "Body", (s * .52, y, .52), (s * 1.0, y + dy * .4, .62)); p.bone(n + q + "2", n + q, (s * 1.0, y + dy * .4, .62), (s * 1.28, y + dy * .8, .0))
    p.on("Body")
    S = [(-.82, .58, .44, .26, .26), (-.55, .62, .66, .48, .34), (-.05, .64, .80, .62, .38), (.45, .62, .74, .56, .36), (.85, .56, .46, .34, .28), (1.02, .52, .16, .12, .12)]
    p.loft(S, lambda c, n, s: mix(C, "#8a6238", .3) if n.z < -.35 else mix(B, A, .5 + .5 * n.z), seg=16, glow=NC)
    # vo giap tung manh, vien vang dong
    for y, k in ((.62, .86), (.12, 1.0), (-.38, .92)):
        for a in (-52, 0, 52):
            c, n = p.on_l(S, y, a); p.slab(c + n * .05, n, chop(.52 * k, .58 * k, .24, int(y * 10) + a), .20, mix(A, "#6a6284", .4 if a else .8), up=(0, -1, .2), ins=.80, edge=.6, bev=.02)
    for x, y, h, r in ((0, .12, .82, .20), (.30, .42, .56, .14), (-.30, .42, .56, .14), (.32, -.18, .50, .13), (-.32, -.18, .50, .13), (0, .66, .50, .14)):
        z = 1.10 - abs(x) * .4 - max(0, y - .3) * .4; p.crystal((x, y, z), (x * 1.8, y + .16, z + h), r, PUR, seg=6, sh=.62, glow=.65, bev=0, seed=int(x * 9 + y * 7))
    p.on("Head"); p.den = 1.5
    p.loft([(-.70, .56, .40, .26, .24), (-.95, .54, .42, .28, .24), (-1.18, .50, .32, .20, .18), (-1.32, .47, .16, .10, .10)], lambda c, n, s: mix(B, "#5c5478", .5 + .5 * n.z), seg=14, glow=NC)
    p.fang((0, -1.12, .66), (0, -1.55, 1.12), .11, (0, .06, .02), col=PUR[1]); p.crystal((0, -.98, .70), (0, -1.20, 1.18), .10, PUR, seg=5, glow=.7, bev=0)
    for s in (1, -1): p.eye(s, (s * .27, -1.12, .60), .105, (s * .55, -.8, .22), "#7ef2e6", "#22c9ba", pupil="#0d2a2e", ri=.75, glow=.5, lid=B, tilt=24, low=.5); p.tube([(s * .14, -1.16, .70), (s * .34, -1.45, .98), (s * .52, -1.42, 1.18)], [.03, .024, .018], B, seg=5, n=6, edge=0)
    for s, q in ((1, "L"), (-1, "R")): p.on("Man" + q); p.fang((s * .20, -1.14, .44), (s * .05, -1.62, .42), .09, (s * .16, 0, 0), col="#e8cf9a")
    p.den = 1
    for n, y, dy in LG:
        for s, q in ((1, "L"), (-1, "R")):
            p.on(n + q); p.tube([(s * .46, y, .50), (s * .74, y + dy * .2, .74), (s * 1.0, y + dy * .4, .64)], [.13, .13, .10], A, seg=7, n=6, edge=0, glow=NC)
            p.on(n + q + "2"); p.fang((s * 1.0, y + dy * .4, .68), (s * 1.30, y + dy * .8, .0), .115, (s * .12, 0, .10), col="#5f5878"); p.ball((s * 1.0, y + dy * .4, .65), (.12, .12, .12), GOLD, 7, 5)
    def legs(t, k, lift):
        o = {}
        for i, (n, y, dy) in enumerate(LG):
            for j, (s, q) in enumerate(((1, "L"), (-1, "R"))): w = t + .5 * ((i + j) % 2); o[n + q] = (0, -s * max(0, lift * s1(w)), s * -k * s1(w, .25)); o[n + q + "2"] = (0, s * max(0, lift * .6 * s1(w)), 0)
        return o
    p.act("idle", 2.0, lambda t: {"Body": ((1.5 * s1(t), 0, 0), (0, 0, .02 * s1(t))), "Head": (3 * s1(t, .2), 0, 5 * s1(t)), "ManL": (0, 0, -8 * s1(2 * t)), "ManR": (0, 0, 8 * s1(2 * t))})
    p.act("walk", .8, lambda t: {"Body": ((0, 3 * s1(t), 2 * s1(t, .25)), (0, 0, .03 * s1(2 * t))), "Head": (3 * s1(t), 0, 0), **legs(t, 20, 18)})
    p.act("run", .42, lambda t: {"Body": ((-4, 4 * s1(t), 3 * s1(t, .25)), (0, 0, .05 * s1(2 * t))), "Head": (4 * s1(t), 0, 0), **legs(t, 28, 26)})
    def at(t): a = ease(t, [(0, 0), (.38, 1), (.50, 0), (1, 0)]); b = ease(t, [(.38, 0), (.52, 1), (.66, .8), (1, 0)]); return {"Body": ((-20 * a + 12 * b, 0, 0), (0, .24 * a - .46 * b, .10 * a)), "Head": (-14 * a + 20 * b, 0, 0), "ManL": (0, 0, -26 * a + 14 * b), "ManR": (0, 0, 26 * a - 14 * b), "FL": (0, -24 * a, 0), "FR": (0, 24 * a, 0)}
    p.act("attack", 1.0, at, None, False)
    p.act("hit", .4, lambda t: (lambda a: {"Body": ((-10 * a, 8 * a, 0), (0, .16 * a, -.08 * a)), "Head": (14 * a, 0, 8 * a)})(ease(t, [(0, 0), (.2, 1), (1, 0)])), None, False)
    def de(t): f = ease(t, [(0, 0), (.5, 1), (.62, .94), (.72, 1), (1, 1)]); o = {"Body": ((0, 172 * f, 0), (0, 0, .30 * f + .55 * math.sin(pi * min(1, t / .5)))), "Head": (18 * f, 0, 0)}; o.update({n + q: (0, s * 46 * f, 0) for n, _, _ in LG for s, q in ((1, "L"), (-1, "R"))}); return o
    p.act("death", 1.0, de, None, False)
    return p.fit(.62)


def web(p, P, col, th=.018, **kw):  # mang canh: quat tu P[0] toi cac diem con lai, day 2 mat
    bm = bmesh.new(); a = [bm.verts.new(V(q) + V((0, 0, th))) for q in P]; b = [bm.verts.new(V(q) - V((0, 0, th))) for q in P]
    for i in range(1, len(P) - 1): bm.faces.new((a[0], a[i], a[i + 1])); bm.faces.new((b[0], b[i + 1], b[i]))
    for i in range(len(P)): j = (i + 1) % len(P); bm.faces.new((a[i], b[i], b[j], a[j]))
    orient(bm); p.put(bm, col, edge=0, var=.03, flat=False, **kw)


@cre
def enemy_cave_bat():
    p = PH("enemy_cave_bat", edge=.02); p.tex = 512; p.legs = {}; p.face = (0, -.5, 1.35); p.u = 1.0
    A, B, C, M = "#6b4a86", "#3b2750", "#d8b48e", "#a45a9c"; Z = 1.15
    p.bone("Root", "", (0, 0, 0), (0, 0, .3), False); p.bone("Body", "Root", (0, .30, Z - .1), (0, -.2, Z + .1)); p.bone("Head", "Body", (0, -.18, Z + .20), (0, -.55, Z + .28)); p.bone("Jaw", "Head", (0, -.36, Z + .12), (0, -.62, Z + .04))
    for s, q in ((1, "L"), (-1, "R")): p.bone("Wing" + q, "Body", (s * .22, .02, Z + .10), (s * .85, -.04, Z + .30)); p.bone("Tip" + q, "Wing" + q, (s * .85, -.04, Z + .30), (s * 1.65, .1, Z + .22))
    p.on("Body"); p.loft([(-.30, Z + .12, .26, .26, .28), (-.05, Z + .06, .32, .32, .34), (.22, Z - .04, .27, .24, .28), (.46, Z - .12, .13, .12, .14)], lambda c, n, s: C if n.z < -.1 and n.y < .3 else mix(B, A, .5 + .5 * n.z), seg=14, glow=NC)
    for i in range(7): a = (i - 3) * .42; p.fur((math.sin(a) * .24, -.26, Z + .02 + math.cos(a) * .10), (math.sin(a) * .5, -1, .3), (math.sin(a), -.2, -.9), .26, .16, "#efe0c4", C, rows=3)
    for i, (y, h) in enumerate(((-.02, .36), (.18, .28), (.34, .20))): p.crystal((0, y, Z + .28 - i * .08), (0, y + .14, Z + .28 - i * .08 + h), .085 - i * .012, PUR, seg=5, glow=.7, bev=0, seed=i)
    for s in (1, -1): p.tube([(s * .12, .22, Z - .28), (s * .14, .16, Z - .44)], .035, B, seg=5, n=3, edge=0); [p.fang((s * .14 + dx, .15, Z - .42), (s * .14 + dx * 1.7, .04, Z - .54), .025) for dx in (-.05, 0, .05)]
    p.on("Head"); p.den = 1.6; HC = V((0, -.40, Z + .28)); p.ball(HC, (.30, .27, .27), A, 14, 9, glow=NC); p.ball(HC + V((0, -.18, -.08)), (.20, .14, .13), C, 12, 7); p.ball(HC + V((0, -.32, -.03)), (.06, .04, .045), "#5a2c3a", 8, 5)
    for s in (1, -1):
        p.eye(s, HC + V((s * .125, -.205, .075)), .078, (s * .30, -1, .08), "#ffe46a", "#ff9d1a", pupil="#1c0f0a", ri=.75, glow=.45, lid=B, tilt=26, low=.55)
        p.fur(HC + V((s * .16, .02, .14)), (0, -1, .15), (s * .55, .1, 1), .62, .34, A, B, rows=5, veins=False, lift=.10); p.fur(HC + V((s * .17, -.03, .18)), (0, -1, .15), (s * .55, .1, 1), .44, .20, "#d58ab0", M, rows=5, veins=False, lift=.10)
        p.fang(HC + V((s * .075, -.29, -.13)), HC + V((s * .07, -.31, -.27)), .028, col="#fff6e0")
    p.on("Jaw"); p.ball(HC + V((0, -.17, -.17)), (.13, .11, .055), B, 10, 5); p.den = 1
    for s, q in ((1, "L"), (-1, "R")):
        X = lambda x, y, z: (s * x, y, Z + z)
        p.on("Wing" + q); p.tube([X(.18, .0, .10), X(.52, -.12, .26), X(.85, -.06, .32)], [.065, .055, .05], A, seg=7, n=6, edge=0)
        web(p, [X(.85, -.05, .31), X(.20, .0, .10), X(.20, .44, .0), X(.50, .50, .06), X(.82, .74, .12)], M); web(p, [X(.52, -.11, .25), X(.18, .0, .09), X(.85, -.05, .30)], M)
        p.tube([X(.85, -.05, .31), X(.84, .36, .24), X(.82, .76, .12)], [.032, .026, .016], B, seg=5, n=5, edge=0); p.fang(X(.86, -.05, .33), X(.92, -.26, .44), .035)
        p.on("Tip" + q); p.tube([X(.85, -.05, .31), X(1.25, -.02, .34), X(1.68, .14, .22)], [.042, .032, .014], B, seg=5, n=6, edge=0); p.tube([X(.85, -.05, .31), X(1.10, .32, .26), X(1.28, .66, .14)], [.030, .024, .014], B, seg=5, n=5, edge=0)
        web(p, [X(.85, -.04, .30), X(.82, .74, .12), X(1.04, .56, .16), X(1.28, .66, .14)], M); web(p, [X(.85, -.04, .30), X(1.28, .66, .14), X(1.42, .34, .20), X(1.68, .14, .22), X(1.25, -.02, .33)], M)
    fl = lambda t, k, b=0: {"WingL": (0, -k * s1(t) - b, 0), "WingR": (0, k * s1(t) + b, 0), "TipL": (0, -k * .7 * s1(t, -.17), 0), "TipR": (0, k * .7 * s1(t, -.17), 0)}
    p.act("idle", .8, lambda t: {"Body": ((3 * s1(t), 0, 0), (0, 0, -.07 * s1(t))), "Head": (-3 * s1(t), 0, 4 * s1(t, .3)), "Jaw": (4 + 4 * s1(t), 0, 0), **fl(2 * t % 1, 32)})
    p.act("walk", .5, lambda t: {"Body": ((8 + 2 * s1(t), 0, 0), (0, 0, -.07 * s1(t))), "Head": (-6, 0, 0), **fl(t, 38)}); p.act("run", .34, lambda t: {"Body": ((16 + 3 * s1(t), 0, 0), (0, 0, -.06 * s1(t))), "Head": (-12, 0, 0), "Jaw": (10, 0, 0), **fl(t, 44)})
    def at(t): a = ease(t, [(0, 0), (.4, 1), (.52, 0), (1, 0)]); b = ease(t, [(.4, 0), (.54, 1), (.68, .7), (1, 0)]); return {"Body": ((-28 * a + 24 * b, 0, 0), (0, .22 * a - .5 * b, .30 * a - .45 * b)), "Head": (10 * a - 14 * b, 0, 0), "Jaw": (26 * a + 6 * b, 0, 0), "WingL": (0, -52 * a + 42 * b, 0), "WingR": (0, 52 * a - 42 * b, 0), "TipL": (0, -20 * a + 30 * b, 0), "TipR": (0, 20 * a - 30 * b, 0)}
    p.act("attack", 1.0, at, None, False)
    p.act("hit", .4, lambda t: (lambda a: {"Body": ((-22 * a, 14 * a, 0), (0, .22 * a, .10 * a)), "Head": (-14 * a, 0, 10 * a), "WingL": (0, 34 * a, 0), "WingR": (0, -30 * a, 0)})(ease(t, [(0, 0), (.2, 1), (1, 0)])), None, False)
    def de(t): f = ease(t, [(0, 0), (.55, 1), (1, 1)]); return {"Body": ((60 * f, 0, 40 * f), (0, 0, -.92 * f)), "Head": (20 * f, 0, 0), "WingL": (0, 60 * f, 0), "WingR": (0, -60 * f, 0), "TipL": (0, 50 * f, 0), "TipR": (0, -50 * f, 0)}
    p.act("death", .9, de, None, False)
    return p.fit(.95)


# ---------------- dan lang ----------------
def villager(name, HR, HR2, CL, CL2, tool, girl):
    p = PH(name, edge=.02); p.tex = 512; p.u = .50; p.face = (0, -.3, 1.33); SK, SK2, BR = "#dd9462", "#b46a40", "#6b4230"
    A = ((.31, .02, .98), (.44, .02, .78), (.53, -.08, .56), (.56, -.12, .40))
    p.rig2((0, .02, .52), (0, .0, .82), (0, -.02, 1.02), (0, -.05, 1.10), (0, -.20, 1.18), (.15, .02, .44, -.03, .27, .10), A)
    p.on("Hips", "Spine", "Chest"); S = [(.36, .03, .23, .20, .19), (.50, .03, .26, .23, .22), (.70, .02, .27, .23, .22), (.90, .01, .29, .22, .22), (1.01, 0, .21, .17, .17), (1.09, -.02, .12, .11, .11)]
    p.loft(S, lambda c, n, s: SK if (c.z > .82 and c.x > -.02 + (c.z - .82) * -.8) else CL, seg=14, axis="z", glow=NC); arms(p, A, [.09, .10, .09, .08, .085, .075], lambda c, n, t: mix(SK2, SK, .6 + .4 * n.z))
    for s, q in ((1, "L"), (-1, "R")):
        fist(p, s, q, A[2], A[3], .095, SK, open_=.1); n = "B" + q; h, k, a_, _ = p.legs[n]
        p.on("Hips", n + "_Up", n + "_Low"); p.loft([(.08, .02, .075, .08, .08, a_.x), (.18, .02, .085, .09, .09, a_.x), (.30, .02, .10, .11, .11, a_.x), (.44, .02, .12, .13, .13, a_.x * .9)], SK, seg=9, axis="z", glow=NC)
        p.on(n + "_Foot"); p.ball((a_.x, -.05, .07), (.092, .16, .075), BR, 9, 5, zmin=0); p.on(n + "_Low"); p.tube(ell(a_.x, .02, .20, .095, .095, 8), .02, BONE2, seg=5, n=10, closed=True, edge=0)
        p.on("Fore" + q); o = V((s * .50, -.05, .64)); p.tube([o + V((math.cos(b) * .092, math.sin(b) * .092, .02 * math.cos(b))) for b in [2 * pi * i / 9 for i in range(9)]], .022, CL2, seg=5, n=10, closed=True, edge=0)
    skirt(p, .56, .27, .24, 11, .28, .18, CL, CL2, y0=.03, rows=3); p.on("Hips"); p.rope(ell(0, .025, .59, .28, .25, 12), .026, closed=True, n=22)
    p.on("Chest"); p.tube([(-.20, -.12, 1.02), (0, -.25, .86), (.20, -.17, .72)], .02, BR, seg=5, n=6, edge=0)
    p.on("Head"); p.den = 1.6; C = V((0, -.05, 1.31)); p.ball(C, (.205, .19, .205), SK, 14, 9, glow=NC); p.ball((0, -.238, 1.29), (.026, .026, .022), "#e08a5c", 7, 4)
    for s in (1, -1):
        p.eye(s, (s * .078, -.205, 1.335), .042, (s * .25, -1, .02), "#fff6e6", "#7a4a1c", ri=.72, lid=SK2, tilt=-4, low=.62); p.tube([(s * .035, -.232, 1.40), (s * .08, -.226, 1.415), (s * .125, -.200, 1.402)], .011, HR2, seg=5, n=5, edge=0); p.ball((s * .205, -.03, 1.30), (.03, .042, .055), SK2, 8, 5)
        p.ball((s * .10, -.205, 1.265), (.032, .018, .020), "#ec9a76", 7, 4)
    p.tube([(-.05, -.232, 1.225), (0, -.243, 1.215), (.05, -.232, 1.225)], .010, "#7a2c22", seg=5, n=5, edge=0)
    p.ball(C + V((0, .028, .035)), (.212, .20, .200), HR, 14, 9, glow=NC)
    g = random.Random(3)
    for k, (el, n, L, W) in enumerate(((-22, 7, .24 if girl else .16, .15), (5, 8, .26 if girl else .18, .16), (30, 8, .24, .16), (56, 6, .22, .15), (80, 4, .20, .15))):
        for i in range(n): a = pi / 2 + (i - (n - 1) / 2) * (4.0 / n); e_ = math.radians(el); d = V((math.cos(a) * math.cos(e_), math.sin(a) * math.cos(e_), math.sin(e_))); p.fur(C + V((d.x * .195, d.y * .185, d.z * .20)), d, (d.x * .9, .2 + d.y * .5, -.75 + .35 * k * abs(d.x)), L * g.uniform(.9, 1.12), W, HR, HR2, lift=.22)
    for x in (-.11, 0, .11): p.fur((x, -.16, 1.49), (0, -1, .8), (x * 2.5, -.7, -.35), .15, .12, HR, HR2, rows=3, lift=.1)
    if girl:
        for i, (dx, L) in enumerate(((0, .42), (-.3, .32), (.3, .32))): p.fur((dx * .1, .10, 1.50), (dx, .4, .8), (dx, 1, -.35), L, .16, HR, HR2, lift=-.3)
        p.rope(ell(0, .11, 1.50, .06, .05, 8, tilt=0), .02, closed=True, n=10)
    p.tube(ell(0, -.045, 1.425, .212, .200, 14, tilt=0), .022, CL2 if girl else TEAL, seg=5, n=20, closed=True, flatk=.6, edge=0); p.gem((0, -.255, 1.43), (0, -1, .1), .045, glow=.5); p.den = 1
    p.on("HandR"); h = V((-.565, -.12, .44)); top = h + V((0, -.62, .10)); p.log(tuple(h + V((0, .22, -.03))), tuple(top), .026, seg=6)
    if tool == "axe": p.put(p.bevel(p.hull([tuple(top + V((x, .06 + y, z))) for y, z in ((-.07, .03), (.07, .03), (-.13, -.22), (.13, -.22), (0, -.26), (0, .07)) for x in (-.03, .03)], 3), .01), "#8c9296", edge=1)
    else: p.fang(tuple(top + V((0, .04, 0))), tuple(top + V((0, .16, -.34))), .05, (0, -.05, 0), col="#8c9296"); p.fang(tuple(top + V((0, .04, 0))), tuple(top + V((0, .10, .28))), .045, (0, -.04, 0), col="#8c9296")
    p.moves2(stride=.40, run=.6, lean=8); e = ease
    def ch(t): w = e(t, [(0, 0), (.42, 1), (.56, 0), (1, 0)]); r = e(t, [(.42, 0), (.56, 1), (.72, .85), (1, 0)]); return {"Hips": ((-4 * w + 10 * r, 0, -10 * w + 8 * r), (0, .05 * w - .06 * r, -.10 * r)), "Spine": (-6 * w + 14 * r, 0, -6 * w), "Chest": (-10 * w + 18 * r, 0, -10 * w + 8 * r), "Head": (6 * w - 12 * r, 0, 10 * w), "ArmR": (-150 * w - 40 * r, 14 * w, 0), "ForeR": (-30 * w - 6 * r, 0, 0), "ArmL": (-110 * w - 44 * r, -20 * w - 10 * r, 0), "ForeL": (-40 * w - 20 * r, 0, 0)}
    p.act("attack", .8, ch, None, True)
    return p.fin(.80 * H)


@cre
def npc_villager_a(): return villager("npc_villager_a", "#7a3f22", "#45210f", "#c08a4a", "#7e5430", "axe", False)
@cre
def npc_villager_b(): return villager("npc_villager_b", "#2f2a33", "#17141b", "#4f9a8c", "#2b625c", "pick", True)


# ---------------- cong trinh cap 4-5 ----------------
def bstones(p, R, n, h, seed=0):  # vong mong da quanh chan
    for i in range(n): a = 2 * pi * i / n + .2; p.rock((math.cos(a) * R, math.sin(a) * R, .13), (R * 2.4 / n, .26, h), (ROCK, ROCK2, ROCKL)[i % 3], n=14, seed=seed + i, floor=0, p=3.2, jit=.06, edge=.9, var=.06, tilt=0)


@prop(1024)
def bld_bench_4(p):
    RU.bld_bench_3(p)
    for s in (-1, 1): spikes(p, (s * 1.62, .72, 0), 4, .16, 1.25, 3 + s); p.crystal((s * 1.38, -.72, 2.42), (s * 1.42, -.80, 3.15), .15, PUR, seg=6, glow=.7, bev=0); p.tube(ell(s * 1.39, -.72, 2.42, .15, .15, 8), .035, GOLD, seg=5, n=12, closed=True, edge=.4)
    p.log((-1.75, -.10, 3.05), (1.75, -.10, 3.05), .11); spikes(p, (0, -.05, 3.02), 5, .20, .95, 2, lean=.55)


@prop(1024)
def bld_bench_5(p):
    bld_bench_4(p)
    def f(u, k): return (-1.15 + 2.3 * u, -.85 + 1.35 * k, 3.42 + .40 * k), (0, -.26, .96), (0, -.96, -.26)
    for s in (-1, 1): p.log((s * .95, -.55, 2.7), (s * .92, -.55, 3.5), .08); p.log((s * .95, .45, 2.8), (s * .92, .45, 3.8), .08)
    p.box((0, -.15, 3.55), (2.1, 1.35, .06), WOODD, R=Matrix.Rotation(.26, 3, "X"), bev=.02); thatch(p, f, (7, 6, 7), .46, 9, L=.60)
    p.crystal((0, -.1, 3.65), (0, -.15, 5.0), .30, PUR, seg=6, sh=.6, glow=.9, bev=0); p.tube(ell(0, -.1, 3.72, .32, .32, 10), .06, GOLD, seg=6, n=16, closed=True, edge=.5)
    for s in (-1, 1): p.gem((s * 1.05, -.86, 3.42), (0, -1, .1), .20); p.fang((s * 1.0, -.80, 3.55), (s * 1.6, -1.0, 4.2), .13, (s * .24, 0, -.10), seg=8, n=8)
    for i in range(6): x = -1.5 + i * .6; p.box((x, -1.30, .07), (.54, .42, .14), (ROCKL, ROCK2)[i % 2], bev=.03, edge=.9, var=.06)


@prop(1024)
def bld_storage_4(p):
    RU.bld_storage_3(p)
    for s in (-1, 1): spikes(p, (s * 1.95, .85, 0), 4, .16, 1.35, 5 + s); p.crystal((s * 1.98, -1.05, 1.95), (s * 2.12, -1.15, 2.75), .15, PUR, seg=6, glow=.7, bev=0)
    for y in (-.75, .0, .75): p.crystal((0, y, 3.10), (0, y, 3.75 + .25 * (y == 0)), .14, PUR, seg=6, glow=.7, bev=0); p.tube(ell(0, y, 3.18, .16, .16, 8), .035, GOLD, seg=5, n=12, closed=True, edge=.4)
    p.box((-2.65, .35, .25), (.55, .55, .50), "#a06a3e", bev=.025, edge=.7); p.box((-2.65, .06, .25), (.48, .03, .09), GOLD, bev=.008, R=Matrix.Rotation(.75, 3, "Y"))


@prop(1024)
def bld_storage_5(p):
    bld_storage_4(p)
    p.lathe([(.62, 0), (.60, .9), (.66, 1.0), (.0, 1.0)], ROCK, seg=12, M=Matrix.Translation((2.75, .75, 0)), edge=.5); p.stones([(2.75 + math.cos(a) * .60, .75 + math.sin(a) * .60, z, .24, .20, .20) for z in (.18, .56) for a in [i * pi / 3 + z for i in range(6)]], 4, floor=None)
    M = Matrix.Translation((2.75, .75, 1.0))
    def f(u, k): a = 2 * pi * u; r = .92 * (1 - k) + .06; return (2.75 + math.cos(a) * r, .75 + math.sin(a) * r, 1.0 + 1.1 * k), (math.cos(a) * .75, math.sin(a) * .75, .66), (math.cos(a) * .66, math.sin(a) * .66, -.75)
    thatch(p, f, (11, 9, 6), .40, 3, L=.60); p.crystal((2.75, .75, 2.0), (2.75, .75, 2.75), .17, PUR, seg=6, glow=.9, bev=0)
    p.gem((0, -1.42, 2.55), (0, -1, 0), .34); p.tube([(-1.95, -1.18, 1.86), (0, -1.18, 3.06), (1.95, -1.18, 1.86)], .06, GOLD, seg=6, n=10, edge=.5)
    for i in range(9): g = random.Random(i); p.crystal((.95 + g.uniform(-.25, .25), -1.35 + g.uniform(-.2, .2), .0), (.95 + g.uniform(-.5, .5), -1.40 + g.uniform(-.4, .3), .28 + g.uniform(0, .25)), .09, (PUR, ("teal", "teal2"), ("#f08a1c", "#ffcf52"))[i % 3], seg=5, glow=.7, bev=0)


@prop(1024)
def bld_tower_4(p):
    RU.tower(p, 3); h = 2.6; z = h + 1.75
    p.crystal((0, 0, z + .9), (0, 0, z + 2.0), .24, PUR, seg=6, sh=.6, glow=.9, bev=0); p.tube(ell(0, 0, z + .98, .26, .26, 10), .05, GOLD, seg=6, n=14, closed=True, edge=.5)
    for a in (.8, 2.35, 3.95, 5.5): spikes(p, (math.cos(a) * 1.12, math.sin(a) * 1.12, 0), 3, .13, 1.15, int(a * 3))
    for s in (-1, 1): p.crystal((s * .86, .84, h + .62), (s * .92, .90, h + 1.15), .11, PUR, seg=6, glow=.7, bev=0)


@prop(1024)
def bld_tower_5(p):
    bld_tower_4(p); h = 2.6
    for s in (-1, 1):  # hai canh ban phu
        p.log((s * 1.45, -.45, 0), (s * 1.30, -.40, 1.72), .10); p.log((s * 1.45, .45, 0), (s * 1.30, .40, 1.72), .10); p.box((s * 1.28, 0, 1.75), (.78, 1.25, .09), WOOD, bev=.02, edge=.7, dec=[("wood", lambda q, m, t: (q[1], q[0] * 3))])
        p.log((s * 1.62, -.62, 1.75), (s * 1.62, -.62, 2.30), .06); p.log((s * 1.62, .62, 1.75), (s * 1.62, .62, 2.30), .06); p.log((s * 1.62, -.70, 2.24), (s * 1.62, .70, 2.24), .05); p.banner((s * 1.68, 0, 2.20), (s, 0, 0), .52, .60, "creamdia")
        p.crystal((s * 1.30, 0, 1.80), (s * 1.38, 0, 2.85), .20, ("teal", "teal2"), seg=6, sh=.6, glow=.9, bev=0); p.fang((s * 1.62, -.62, 2.28), (s * 2.10, -.90, 2.85), .11, (s * .18, 0, -.08), seg=8, n=8)
    for i in range(4): p.tube(ell(0, 0, .75 + i * .02, 1.02, 1.02, 14), .05, GOLD, seg=5, n=20, closed=True, edge=.5) if i == 0 else None
    p.gem((0, -.98, h + .10), (0, -1, 0), .30)


@prop()
def bld_fence_4(p):
    RU.bld_fence_3(p)
    for i, x in enumerate((-1.18, -.42, .42, 1.18)): p.crystal((x, -.28, 0), (x * 1.02, -.50, .95 + .2 * (i % 2)), .16, PUR, seg=6, sh=.62, glow=.7, bev=0, seed=i)
    p.gem((0, -.30, 1.95), (0, -1, .1), .24)


@prop()
def bld_fence_5(p):  # tuong da khoi lon, dinh pha le
    for r in range(3):
        for i in range(5 + r % 2): p.box(((-1.02 + i * .51) if r % 2 == 0 else (-1.12 + i * .45), 0, .32 + r * .60), (.50 if r % 2 == 0 else .44, .62 - r * .08, .58), (ROCK, ROCK2, ROCKL)[(i + r) % 3], bev=.05, edge=.95, var=.07)
    for i in range(5): x = -1.0 + i * .5; p.crystal((x, 0, 1.80), (x, 0, 2.55 + .22 * (i % 2)), .19, PUR, seg=6, sh=.6, glow=.8, bev=0, seed=i)
    p.box((0, -.02, 1.86), (2.44, .66, .12), GOLD, bev=.03, edge=.6)
    for x in (-.80, 0, .80): p.fang((x, -.30, .75), (x, -1.10, 1.25), .15, (0, -.14, -.18), seg=8, n=8)
    for s in (-1, 1): p.gem((s * .42, -.36, 1.30), (0, -1, 0), .22)


# ---------------- lan go, mo da ----------------
@prop()
def bld_lumber_1(p):
    for s in (-1, 1): p.log((s * 1.05, -.55, 0), (s * 1.0, -.50, 1.55), .10); p.log((s * 1.05, .65, 0), (s * 1.0, .60, 1.95), .10)
    def f(u, k): return (-1.35 + 2.7 * u, -.95 + 1.85 * k, 1.60 + .50 * k), (0, -.26, .96), (0, -.96, -.26)
    p.box((0, -.05, 1.76), (2.5, 1.75, .06), WOODD, R=Matrix.Rotation(.26, 3, "X"), bev=.02); thatch(p, f, (8, 7, 8), .46, 5, L=.62)
    for y, z in ((.10, .17), (.45, .17), (.28, .47)): p.log((-.80, y, z), (.80, y, z), .17)
    p.lathe([(.34, 0), (.30, .42), (0, .42)], "#c99a5c", seg=10, M=Matrix.Translation((1.35, -.75, 0)), edge=.5); p.log((1.30, -.72, .40), (1.62, -.95, 1.02), .035, seg=6); p.put(p.bevel(p.hull([(1.30 + x, -.70 + y, .48 + z) for x, z in ((-.18, -.10), (-.18, .16), (.08, .14), (.05, -.04)) for y in (-.03, .03)], 3), .01), "#8c9296", edge=1)
    p.banner((0, -1.02, 1.58), (0, -1, 0), .44, .56, "creamdia"); grassy(p, [(-1.2, -.6), (1.2, .7)], 3, .28, 5)


@prop()
def bld_lumber_2(p):
    bld_lumber_1(p)
    for s in (-1, 1): p.log((s * .62 - 1.55, -.75, 0), (s * .22 - 1.55, -.75, .72), .06); p.log((s * .62 - 1.55, -.15, 0), (s * .22 - 1.55, -.15, .72), .06)  # gia cua
    p.log((-1.55, -1.15, .80), (-1.55, .30, .80), .16); p.box((-1.55, -.40, 1.02), (.62, .025, .20), "#9aa1a5", bev=.006, edge=.8)
    for i in range(4): p.box((1.62, .10 + i * .05, .08 + i * .13), (.40, 1.15, .10), ("#b98048", "#c9974c")[i % 2], bev=.015, edge=.6, dec=[("wood", lambda q, m, t: (q[1], q[0] * 3))])


@prop()
def bld_lumber_3(p):
    bld_lumber_2(p)
    M = Matrix.Translation((1.95, -.55, .95)) @ Matrix.Rotation(pi / 2, 4, "Y"); p.lathe([(.78, -.06), (.78, .06), (.62, .06), (.62, -.06)], WOOD, seg=16, M=M, closed=True, edge=.5)  # banh xe
    for i in range(6): a = i * pi / 3; p.log((1.95, -.55, .95), (1.95, -.55 + math.cos(a) * .70, .95 + math.sin(a) * .70), .045, seg=5)
    p.log((1.70, -.55, .95), (2.15, -.55, .95), .10); p.log((2.12, -.75, 0), (2.10, -.55, 1.0), .07); p.log((2.12, -.30, 0), (2.10, -.55, 1.0), .07)
    for s in (-1, 1): p.fang((s * 1.15, -.85, 1.72), (s * 1.75, -1.0, 2.35), .13, (s * .24, 0, -.10), seg=8, n=8)
    p.gem((0, -1.02, 1.80), (0, -1, .2), .22)


@prop()
def bld_quarry_1(p):
    p.stones([(-.55, .55, .55, .75, .60, .75), (.55, .60, .42, .65, .55, .60), (0, .85, .85, .60, .45, .60)], 3)
    for a, b, r in (((-.6, .2, .9), (-.7, .0, 1.55), .17), ((.45, .25, .8), (.60, .05, 1.35), .15), ((0, .55, 1.3), (.05, .45, 1.95), .18)): p.crystal(a, b, r, ("#f08a1c", "#ffcf52"), seg=6, sh=.62, glow=.55)
    for s in (-1, 1): p.log((s * 1.10, -.45, 0), (s * .95, -.40, 1.55), .10)  # khung cua mo
    p.log((-1.25, -.42, 1.55), (1.25, -.42, 1.55), .12); p.bind((-.95, -.42, 1.55), (1, 0, 0), .15, 3, .03); p.bind((.95, -.42, 1.55), (1, 0, 0), .15, 3, .03); p.banner((0, -.56, 1.50), (0, -1, 0), .44, .50, "creamkey")
    p.stones([(.75, -.85, .13, .24, .20, .17), (1.05, -.65, .15, .26, .22, .20), (.95, -.95, .10, .18, .16, .13)], 9); p.log((-.95, -.85, .02), (-.75, -.62, .78), .035, seg=6); p.fang((-.76, -.63, .76), (-1.10, -.70, .62), .05, (0, 0, .05), col="#8c9296"); p.fang((-.76, -.63, .76), (-.42, -.56, .70), .05, (0, 0, .05), col="#8c9296")


@prop()
def bld_quarry_2(p):
    bld_quarry_1(p)
    for x in (-.24, .24): p.box((x, -1.05, .05), (.07, 1.5, .07), "#6f767a", bev=.01, edge=.8)
    for i in range(5): p.box((0, -.45 - i * .30, .02), (.72, .12, .05), WOODD, bev=.01)
    p.box((0, -1.15, .48), (.66, .80, .44), WOOD, bev=.03, edge=.7, taper=-.12, dec=[("wood", lambda q, m, t: (q[1], q[2] * 3))])  # xe goong
    p.stones([(-.12, -1.30, .76, .20, .20, .16), (.14, -1.02, .78, .20, .20, .17), (0, -1.15, .92, .17, .17, .14)], 6, floor=None)
    for x in (-.36, .36):
        for y in (-1.38, -.92): p.lathe([(.13, -.03), (.13, .03), (0, .03)], "#5d6468", seg=9, M=Matrix.Translation((x, y, .17)) @ Matrix.Rotation(pi / 2, 4, "Y"), edge=.6)


@prop()
def bld_quarry_3(p):
    bld_quarry_2(p)
    p.log((-1.45, .15, 0), (-1.45, .15, 2.75), .12); p.log((-1.75, -.10, 2.55), (-.10, -.75, 2.85), .09); p.log((-1.45, .15, 1.75), (-.95, -.25, 2.60), .06); p.rope([(-.18, -.72, 2.80), (-.18, -.72, 1.95)], .025, n=4); p.stones([(-.18, -.72, 1.78, .24, .22, .20)], 2, floor=None)  # can cau
    for s in (-1, 1): p.fang((s * 1.05, -.45, 1.68), (s * 1.60, -.60, 2.25), .13, (s * .24, 0, -.10), seg=8, n=8)
    p.gem((0, -.58, 1.72), (0, -1, .1), .22); p.stones([(1.50, .15, .30, .36, .32, .38), (1.42, -.25, .16, .24, .22, .20)], 8)
