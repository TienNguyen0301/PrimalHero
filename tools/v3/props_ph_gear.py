# Do cho "Lang Tren Lung Rua": 4 loai da, 3 loai bom moi va 12 mon trang bi (4 o x 3 bac).
# Do mac dung thang trong khong gian hero_roc luc dung yen (met): x phai cua anh = trai cua Roc, -Y mat truoc, Z len.
from ph_lib import *
from props_ph_wpn import ball
GEAR = "game/assets/models/gear"
DIRS = {}
DIR = WPN
ALL = {}
GOLD, GOLDD = "#eab23a", "#9c6416"


def reg(tex=256, d=None, **k):
    def w(f):
        def g():
            p = PProp(f.__name__, tex, **{"bevel": .012, "ao": .2, **k}); r = f(p); return r or p
        ALL[f.__name__] = g
        if d: DIRS[f.__name__] = d
        return f
    return w


def core(p, col, col2, r=(.46, .30, .40), seed=2, n=24):
    p.rock((0, 0, .42), r, lambda q, m, t: mix(col2, col, min(1, max(0, .45 + .5 * m.z))), n=n, seed=seed, edge=.9, var=.10)


# ---------------- da ----------------
@reg(bevel=.02)
def wp_stone_ice(p):
    core(p, "#6f9fc4", "#3c6590", seed=3)
    g = random.Random(5)
    for i, (x, y, a) in enumerate(((-.22, -.12, -.5), (.02, -.16, 0), (.24, -.08, .5), (-.10, .14, -.2), (.16, .15, .3), (-.36, .02, -.9), (.38, .04, .9))):
        L = g.uniform(.38, .62) if i < 5 else .34; p.crystal((x, y, .50), (x + a * .42, y * 2.0, .52 + L), .115, ("#6fc9f2", "#e4fbff"), sh=.62, glow=.45, seed=i)
    p.rope(ell(0, 0, .40, .47, .32, 12, .03), .036, closed=True, n=22)
    return p.fit(.36)


@reg(bevel=.02)
def wp_stone_thunder(p):
    core(p, "#5a4f7a", "#2f2850", seed=7)
    for s in (-1, 1):
        z = [(s * .06, -.31, .78), (s * .22, -.33, .60), (s * .05, -.35, .50), (s * .20, -.33, .30), (s * .10, -.28, .14)]
        p.tube(z, [.03, .045, .04, .04, .012], "#ffe14a", seg=5, n=12, glow=1.0, edge=0, var=0)
    for i, (x, a) in enumerate(((-.2, -.5), (.02, 0), (.24, .5))): p.crystal((x, .02, .62), (x + a * .35, .03, 1.12 - abs(a) * .3), .10, ("#f2b61c", "#fff3a0"), sh=.6, glow=.9, seed=i)
    p.rope(ell(0, 0, .40, .48, .33, 12, -.03), .034, closed=True, n=22)
    return p.fit(.36)


@reg(bevel=.02)
def wp_stone_lava(p):
    ball(p, (0, 0, .42), (.42, .27, .36), lambda q, m, t: mix("#ff5a12", "#ffc23a", min(1, max(0, .4 + .6 * m.z))), glow=1.0, seg=16, rings=10)
    g = random.Random(9)
    for i in range(20):
        a = i * 2.399; z = 1 - 2 * (i + .5) / 20; r = math.sqrt(1 - z * z); d = V((math.cos(a) * r * .43, math.sin(a) * r * .28, z * .36))
        p.rock(tuple(V((0, 0, .42)) + d), (g.uniform(.12, .17), g.uniform(.11, .15), g.uniform(.10, .15)), ("#3a2c2e", "#4a3836", "#2c2226")[i % 3], n=13, seed=i, edge=.6, var=.08)
    for x in (-.14, .16): p.crystal((x, 0, .70), (x * 1.8, 0, 1.02), .08, ("#ff7a12", "#ffe07a"), sh=.5, glow=.9)
    return p.fit(.37)


@reg(bevel=.03)
def wp_stone_boulder(p):
    p.rock((0, 0, .50), (.56, .50, .50), lambda q, m, t: mix("#5d575a", "#a59c96", min(1, max(0, .42 + .5 * m.z))), n=34, seed=11, edge=1.0, var=.12)
    for i, (x, y, z) in enumerate(((-.42, -.28, .28), (.40, -.30, .62), (.10, .42, .35), (-.2, .3, .8))): p.rock((x, y, z), (.20, .18, .17), ROCKL, n=14, seed=i, edge=.9)
    p.moss((0, .02, .96), .26, n=10, seed=2)
    p.rope(ell(0, 0, .46, .57, .51, 14, .06), .045, closed=True, n=26); p.rope([(0, -.52, .05), (0, -.60, .5), (0, -.35, .95), (0, .1, 1.04), (0, .5, .75), (0, .56, .4)], .045, n=18)
    p.gem((0, -.60, .52), (0, -1, .1), .15, glow=.6)
    return p.fit(.40)


# ---------------- bom ----------------
PR = [(.18, .0), (.36, .10), (.47, .26), (.50, .44), (.47, .62), (.37, .78), (.22, .88), (.12, .92)]


@reg(bevel=.02)
def wp_bomb_ice(p):
    p.lathe(PR, lambda q, m, t: mix("#2f6f9e", "#7cc4e8", min(1, max(0, .45 + .55 * m.z))), seg=16, flat=True, edge=.5, var=.06)
    g = random.Random(3)
    for i in range(9):
        a = i * 2 * pi / 9 + .2; z = .34 + .26 * (i % 2); d = V((math.cos(a), math.sin(a), .25)); b = V((0, 0, z)) + V((d.x, d.y, 0)) * .42; p.crystal(tuple(b), tuple(b + d * g.uniform(.22, .34)), .085, ("#8fdcff", "#f2fdff"), sh=.5, glow=.4, seed=i)
    for z in (.90, .97): p.rope(ell(0, 0, z, .17, .17, 10), .042, closed=True, n=16)
    p.crystal((0, 0, .98), (0, 0, 1.40), .13, ("#6fd0ff", "#ffffff"), sh=.5, glow=.7)
    return p.fit(.40)


@reg(bevel=.02)
def wp_bomb_poison(p):
    p.lathe(PR, lambda q, m, t: mix("#3a4a24", "#7f9a3a", min(1, max(0, .4 + .55 * m.z))), seg=16, flat=True, edge=.4, var=.08)
    p.lathe([(.505, .50), (.52, .56), (.48, .62)], "#a6e83a", seg=16, glow=.7, edge=0, var=0)
    # so lau xuong mat truoc
    ball(p, (0, -.42, .46), (.21, .12, .19), BONE, seg=14, rings=9); p.box((0, -.46, .27), (.20, .10, .10), BONE2, bev=.02)
    for x in (-.085, .085): ball(p, (x, -.525, .47), (.055, .04, .06), "#b8ff3a", seg=8, rings=6, glow=.9)
    for x in (-.06, 0, .06): p.box((x, -.515, .27), (.012, .02, .08), "#4a3a2a", bev=0)
    for i, (x, y, z, r) in enumerate(((.20, .02, .92, .10), (-.18, .08, .90, .12), (.02, -.12, .98, .09), (.05, .18, 1.0, .08), (.30, -.10, .80, .07))): ball(p, (x, y, z), (r, r, r), lambda q, m, t: mix("#6fc21c", "#d8ff6a", min(1, max(0, .5 + .5 * m.z))), seg=9, rings=6, glow=.55)
    p.rope(ell(0, 0, .80, .37, .37, 10), .036, closed=True, n=18)
    return p.fit(.40)


@reg(bevel=.02)
def wp_bomb_cluster(p):
    for i in range(3):
        a = -pi / 2 + i * 2 * pi / 3; x, y = math.cos(a) * .27, math.sin(a) * .27
        p.lathe([(r * .56, z * .62 + .05) for r, z in PR], lambda q, m, t: mix("#6e2f22", "#c8583a", min(1, max(0, .4 + .55 * m.z))), seg=12, c=(x, y), flat=True, edge=.5, var=.08)
        p.crystal((x, y, .60), (x * 1.3, y * 1.3, .86), .075, ("#ff8a1c", "#ffe27a"), sh=.45, glow=.9)
        p.rope(ell(x, y, .34, .29, .29, 10), .026, closed=True, n=14)
    p.rope(ell(0, 0, .40, .50, .50, 14, .02), .045, closed=True, n=24); p.rope(ell(0, 0, .28, .52, .52, 14, -.02), .045, closed=True, n=24)
    p.log((0, 0, .1), (0, 0, .98), .07, LEA); p.crystal((0, 0, .95), (0, 0, 1.20), .09, ("#ffb01c", "#fff0a0"), sh=.45, glow=1.0)
    return p.fit(.42)


# ---------------- trang bi: mu ----------------
HX, HY, HZ = .035, .035, 1.545   # tam vong dau


def band(p, col, z=HZ, h=.030, r=(.176, .172), k=2.2, **kw): p.tube(ell(HX, HY, z, *r, 16, .0), h, col, seg=6, n=24, closed=True, flatk=k, edge=.5, var=.06, **kw)
def hd(a, k=1.0, z=HZ): return V((HX + math.cos(a) * .185 * k, HY + math.sin(a) * .180 * k, z))


def feather(p, a, d, L, W, ca, cb): p.flap([a, V(a) + V(d) * L * .5 + V((0, .02, .0)), V(a) + V(d) * L + V((0, .06, -.01))], (0, -1, .1), W, ca, cb, [.35, .9, 1, .7, .05], th=.012)


@reg(d=GEAR)
def gr_hat_1(p):
    band(p, "#8a5530"); p.rope(ell(HX, HY, HZ + .034, .172, .168, 14), .012, closed=True, n=26)
    for i, (x, L, c) in enumerate(((.12, .26, "#e8dcc0"), (.15, .22, TEAL), (.085, .20, "#c8553a"))): feather(p, (HX + x, HY - .10, HZ + .02), (.45 - i * .12, 0, .9), L, .065, c, mix(c, "#3a2c22", .45))
    p.gem(hd(-pi / 2, 1.02), (0, -1, 0), .035, glow=.3)


@reg(d=GEAR)
def gr_hat_2(p):
    band(p, BONE, h=.034); band(p, TEAL, z=HZ - .038, h=.014, k=1.2)
    for s in (-1, 1):
        a = -pi / 2 + s * 1.25; b = hd(a); p.fang(b, b + V((s * .20, -.02, .20)), .050, (s * .10, 0, -.06), seg=9, n=9); p.bind(b + V((s * .03, 0, .005)), (s, 0, .2), .050, k=2, t=.012)
        q = hd(-pi / 2 + s * .55); p.fang(q, q + V((s * .02, -.02, .10)), .020, (0, -.02, 0))
    p.gem(hd(-pi / 2, 1.05), (0, -1, .05), .055, glow=.7)


@reg(d=GEAR)
def gr_hat_3(p):
    band(p, GOLD, h=.036); band(p, GOLDD, z=HZ + .040, h=.012, k=1.2); band(p, GOLDD, z=HZ - .040, h=.012, k=1.2)
    for i in range(7):
        a = -pi / 2 + (i - 3) * .52; b = hd(a, .98, HZ + .02); L = .20 - abs(i - 3) * .028; d = V((math.cos(a) * .28, math.sin(a) * .28, 1)).normalized()
        if i % 2: p.crystal(tuple(b), tuple(b + d * L), .032, ("#ff7a1c", "#ffe88a"), sh=.6, glow=1.0, seed=i)
        else: p.fang(b, b + d * L, .030, tuple(d * 0 + V((0, -.01, 0))), col=GOLD)
    for s in (-1, 1):
        b = hd(-pi / 2 + s * 1.35); p.fang(b, b + V((s * .24, 0, .30)), .062, (s * .15, .02, -.06), col="#5a4a52", seg=9, n=10); p.bind(b + V((s * .045, 0, .012)), (s, 0, .25), .062, k=3, t=.012)
    p.gem(hd(-pi / 2, 1.06), (0, -1, .05), .070, frame=GOLD, glow=1.0)


# ---------------- giap: hai vai + tam nguc, bam Spine2 ----------------
def pads(p, s, col, n, r=.105, d=.05, dec=None):  # vay xep chong tren vai
    for i in range(n):
        c = V((s * (.235 + i * .045), 0, 1.185 - i * .055)); nr = V((s * (.55 + i * .30), 0, 1)).normalized()
        p.put(p.bevel(p.hull([tuple(c + V((s * x * .5, y, 0)) + nr * h) for x, y, h in ((-.12, -r, 0), (.12, -r * .8, 0), (.17, 0, 0), (.12, r * .8, 0), (-.12, r, 0), (-.08, -r * .7, d), (.08, -r * .6, d), (.10, 0, d), (.08, r * .6, d), (-.08, r * .7, d))], 6), .008), col, edge=.8, var=.08)


@reg(d=GEAR)
def gr_armor_1(p):
    for s in (-1, 1):
        for i in range(5):
            a = (i - 2) * .55; p.fur((s * .27, math.sin(a) * .10, 1.20), (s * .5, math.sin(a) * .5, 1), (s, math.sin(a) * .6, -.55), .15, .10, "#b07a4a", "#5e3a24", th=.2, rows=3)
        p.rock((s * .245, 0, 1.205), (.055, .06, .032), LEA, n=12, seed=3, edge=.6)
    p.flap([(-.20, -.10, 1.16), (-.02, -.185, 1.02), (.16, -.165, .90)], (0, -1, .1), .055, LEA, WOODD, [1, 1, 1, 1, 1], th=.012)
    p.gem((-.02, -.205, 1.02), (0, -1, .1), .045, glow=.3)


@reg(d=GEAR)
def gr_armor_2(p):
    for s in (-1, 1):
        pads(p, s, lambda q, m, t: mix(BONE2, BONE, min(1, max(0, .3 + .7 * m.z))), 3)
        p.fang((s * .27, 0, 1.23), (s * .40, .0, 1.37), .035, (s * .05, 0, -.02))
    for i, z in enumerate((1.05, .985, .92)):  # xuong suon om nguc
        for s in (-1, 1): p.tube([(s * .015, -.200 + i * .004, z), (s * .11, -.185, z + .015), (s * .185, -.09, z + .035)], [.022, .020, .010], BONE, seg=6, n=8, edge=.3, var=.05)
    p.box((0, -.195, .985), (.045, .03, .20), "#6e4a2e", bev=.008); p.gem((0, -.225, 1.04), (0, -1, .1), .050, glow=.7)


@reg(d=GEAR)
def gr_armor_3(p):
    for s in (-1, 1):
        pads(p, s, lambda q, m, t: mix("#3a3040", "#6e5f74", min(1, max(0, .3 + .7 * m.z))), 3, r=.125, d=.06)
        for y in (-.07, .0, .07): p.crystal((s * .27, y, 1.21), (s * (.37 + .02 * (y == 0)), y * 1.6, 1.38 + .05 * (y == 0)), .030, ("#ff7a1c", "#ffe88a"), sh=.6, glow=1.0, seed=int(y * 100))
        p.tube([(s * .30, -.10, 1.10), (s * .345, 0, 1.095), (s * .30, .10, 1.10)], .014, GOLD, seg=6, n=10, edge=.3)
    P = [(-.13, 1.06), (.13, 1.06), (.165, .98), (.10, .88), (0, .835), (-.10, .88), (-.165, .98)]
    p.put(p.bevel(p.hull([(x * k, -.165 - d - .02 * (1 - abs(x) / .17), z) for x, z in P for d, k in ((0, 1), (.045, .82))], 5), .008), lambda q, m, t: mix("#3a3040", "#75657c", min(1, max(0, .45 + .5 * m.z))), edge=.9, var=.08)
    p.tube([(x * 1.02, -.185 - .02 * (1 - abs(x) / .17), z) for x, z in P], .012, GOLD, seg=6, n=28, closed=True, edge=.3); p.gem((0, -.235, .97), (0, -1, .1), .070, frame=GOLD, glow=1.0)


# ---------------- giay: mot ong quyen, tam o goc (0,0) truc dung; game dat vao hai chan ----------------
def cuff(p, prof, col, **kw): p.lathe(prof, col, seg=14, edge=.5, var=.07, **kw)


@reg(d=GEAR)
def gr_boots_1(p):
    cuff(p, [(.098, -.10), (.108, -.06), (.108, .05), (.100, .08)], LEA)
    for i in range(9):
        a = i * 2 * pi / 9; d = (math.cos(a), math.sin(a), -.35); p.fur((math.cos(a) * .092, math.sin(a) * .092, .085), (math.cos(a), math.sin(a), .4), d, .085, .075, "#d8b98a", "#8a6238", th=.2, rows=3, veins=False)
    p.bind((0, 0, -.02), (0, 0, 1), .108, k=3, t=.011)


@reg(d=GEAR)
def gr_boots_2(p):
    cuff(p, [(.100, -.12), (.108, -.08), (.110, .07), (.104, .10)], TEALD); p.rope(ell(0, 0, .10, .107, .107, 12), .014, closed=True, n=20); p.rope(ell(0, 0, -.11, .104, .104, 12), .014, closed=True, n=20)
    for i, (z, w) in enumerate(((.07, .085), (.005, .10), (-.06, .085))): p.put(p.bevel(p.hull([(x * w, -.100 - y, z + dz) for x, y, dz in ((-.8, 0, .035), (.8, 0, .035), (0, .02, .05), (-.9, 0, -.02), (.9, 0, -.02), (0, .02, -.05), (-.4, .035, .0), (.4, .035, 0))], 6), .006), BONE, edge=.8, var=.06)
    for s in (-1, 1): p.fang((s * .10, .01, .06), (s * .17, .05, .16), .020, (s * .02, 0, -.01))


@reg(d=GEAR)
def gr_boots_3(p):
    cuff(p, [(.102, -.13), (.112, -.09), (.116, .08), (.108, .12)], "#4a3c50"); 
    for z in (.12, -.125): p.tube(ell(0, 0, z, .112, .112, 14), .016, GOLD, seg=6, n=22, closed=True, edge=.4)
    p.put(p.bevel(p.hull([(x, -.105 - y, z) for x, y, z in ((-.07, 0, .10), (.07, 0, .10), (0, .02, .15), (-.075, 0, -.06), (.075, 0, -.06), (0, .02, -.12), (0, .055, .02))], 6), .006), GOLD, edge=.8, var=.05); p.gem((0, -.155, .03), (0, -1, 0), .036, frame=GOLDD, glow=1.0)
    for s in (-1, 1):
        for i in range(3): p.flap([(s * .105, .02, .06 - i * .045), (s * (.17 - i * .012), .07, .10 - i * .045), (s * (.23 - i * .03), .11, .16 - i * .055)], (0, -1, .2), .05, "#ffd98a", "#e0701c", [.6, 1, .9, .5, .05], th=.010, glow=.35)


# ---------------- bua: day deo co ----------------
def cord(p, col, z0=.965): p.rope([(0, -.215, z0), (.10, -.20, 1.06), (.15, -.06, 1.19), (.10, .10, 1.24), (0, .13, 1.25), (-.10, .10, 1.24), (-.15, -.06, 1.19), (-.10, -.20, 1.06)], .012, closed=True, n=30, **({} if col is None else {"col": col}))


@reg(d=GEAR)
def gr_charm_1(p):
    cord(p, None)
    for i, (x, L) in enumerate(((-.075, .075), (-.038, .10), (0, .125), (.038, .10), (.075, .075))): z = .965 + abs(x) * .9; p.fang((x, -.222, z), (x * 1.05, -.235, z - L), .018, (0, -.012, 0))


@reg(d=GEAR)
def gr_charm_2(p):
    cord(p, None); p.gem((0, -.235, .925), (0, -1, .1), .068, glow=.9)
    for s in (-1, 1): p.fang((s * .062, -.222, .985), (s * .085, -.235, .90), .018, (0, -.01, 0)); ball(p, (s * .098, -.212, 1.045), (.018, .018, .018), TEAL, seg=8, rings=6)


@reg(d=GEAR)
def gr_charm_3(p):
    cord(p, None)
    for i in range(8):
        a = i * pi / 4; d = V((math.cos(a), 0, math.sin(a))); c = V((0, -.232, .915)); p.crystal(tuple(c + d * .055), tuple(c + d * (.105 if i % 2 else .13)), .018, (GOLDD, GOLD), sh=.5, glow=.3, seed=i)
    p.lathe([(.0, -.02), (.066, -.02), (.072, 0), (.060, .022), (0, .026)], GOLD, seg=14, edge=.5, M=Matrix.Translation((0, -.225, .915)) @ Matrix.Rotation(pi / 2, 4, "X"))
    p.gem((0, -.250, .915), (0, -1, 0), .052, frame=GOLDD, glow=1.0)
