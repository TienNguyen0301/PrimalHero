# 3 vu khi MVP + ban cap 5 (GDD muc 04: cap 5 doi model). Concept: concepts/weapons/*, weapon_evolution_board.png
from ph_lib import *
DIR = WPN
ALL = {}


def reg(name, f, **k):
    ALL[name] = lambda: f(name, **k)


def ball(p, c, r, col, seg=12, rings=8, **kw):
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=1, matrix=Matrix.Translation(c) @ Matrix.Diagonal((*r, 1)))
    p.put(bm, col, edge=0, var=0, flat=False, **kw)


def pebble(name, lv5=False):
    p = PProp(name, 256, bevel=.022, ao=.2)
    c = lambda q, m, t: mix("#5f5a5e", "#a19a98", min(1, max(0, .35 + .45 * m.z + .25 * m.x)))
    p.put(p.bevel(p.hull([(x * .5, y * .27, z) for x, y, z in ((-.7, -.6, .06), (.65, -.65, .05), (.1, -.35, 0), (-.2, .5, 0), (.7, .55, .06), (-.72, .55, .08), (-1, -.55, .34), (-.45, -1, .38), (.35, -1.05, .33), (1, -.5, .32), (1, .5, .36), (.4, 1, .34), (-.4, 1, .36), (-1, .5, .3),
        (-.95, -.5, .66), (-.3, -.9, .7), (.4, -.88, .68), (.96, -.4, .66), (.95, .45, .66), (.3, .9, .7), (-.4, .88, .66), (-.95, .5, .68))], 5)), c, edge=.9, var=.12)
    p.put(p.bevel(p.hull([(-.44, -.13, .62), (-.12, -.22, .62), (.25, -.2, .62), (.44, -.08, .62), (.44, .1, .62), (.2, .2, .62), (-.15, .22, .62), (-.45, .12, .62), (-.30, -.08, .86), (-.05, -.15, .95), (.16, -.10, .92), (.20, .06, .92), (0, .14, .96), (-.28, .09, .88), (-.06, 0, 1.10), (.12, -.03, 1.08)], 5)), c, edge=.9, var=.12)
    p.put(p.bevel(p.hull([(-.20, -.07, .96), (.0, -.13, .94), (.19, -.06, .90), (.19, .06, .92), (-.02, .13, .95), (-.20, .07, .98), (-.02, -.05, 1.17), (.14, -.05, 1.12), (.02, .06, 1.18), (.24, -.02, 1.30), (.33, .0, 1.33), (.25, .03, 1.27)], 4), .012), c, edge=.9, var=.12)
    p.tube(ell(0, 0, .56, .515, .285, 14, .02), .040, lambda q, m, t: mix("#93602c", "#c98f47", .5 + .5 * m.z), seg=6, n=22, closed=True, flatk=2.4, edge=.4, var=.06, dec=[p.dec("tealkey", (0, -.33, .56), (0, -1, 0), .17, lim=.5)])
    if lv5:
        p.tube(ell(0, 0, .42, .53, .30, 14, .015), .045, TEAL, seg=7, n=26, closed=True, edge=0, var=0, twist=8, dec=[("rope", lambda q, m, s: s)])
        for x, a in ((-.40, -1), (.40, 1), (-.22, -1), (.22, 1)): p.fang((x, -.25 + abs(x) * .28, .56), (x * 1.25, -.34 + abs(x) * .3, .36), .045, (a * .03, -.05, 0))
        p.gem((0, -.335, .50), (0, -1, .1), .10, glow=.7)
    return p.fit(.36 if not lv5 else .40)


def fire(name, lv5=False):
    p = PProp(name, 256, bevel=.02, ao=.2)
    g = random.Random(4)
    N = {}
    bump = lambda i, a: (1 + N.setdefault((i, round(a, 2)), g.uniform(-.035, .02)), 0)
    pr = [(.18, .0), (.36, .10), (.47, .26), (.50, .44), (.47, .62), (.37, .78), (.22, .88), (.10, .92)]
    p.lathe(pr, lambda q, m, t: mix("#4a4042", "#6a5a56", .5 + .5 * m.z) if t[1] < .40 + .13 * (abs((t[0] * 6 % 1) - .5) * 4 - 1) else mix("#9c4526", "#cf6f3f", .4 + .6 * max(0, m.z)), seg=18, bump=bump, flat=True, edge=.5, var=.16, dec=[("lavazig_glow", lambda q, m, s: s)])
    for i in range(6):
        a = i * pi / 3 + .3; d = V((math.cos(a), math.sin(a), -.75)).normalized()
        p.rock(tuple(V((0, 0, .44)) + d * .44), (.15, .15, .10), "#4d4346", n=13, seed=i, edge=.8, var=.1)
    for i in range(4):
        a = -pi / 2 + (i - .5) * pi / 2
        P, N = p.drape(pr[2:], a, .93, .56, .035)
        p.flap(P, N, .46, "#37a79b", TEALD, [.45, .95, 1, .7, .12], motif="creamkey", ds=.62, at=.52)
        P, N = p.drape(pr[2:], a + pi / 4, .92, .70, .05, 4); p.flap(P, N, .10, BONE, BONE2, [.6, 1, .8, .1])
    for z, r in ((.93, .17), (.99, .15)): p.rope(ell(0, 0, z, r, r, 10), .042, closed=True, n=16)
    p.crystal((0, 0, .98), (0, 0, 1.26), .13, ("#f08a10", "#ffd45a"), seg=6, sh=.45, glow=.8)
    for x in (-.05, .06): p.rope([(x, -.16, .95), (x * 1.6, -.25, .88), (x * 2.2, -.29, .76)], .032, n=5)
    if lv5:
        p.gem((0, -.30, .86), (0, -1, .55), .13, glow=.7)
        p.rope(ell(0, 0, .30, .50, .50, 12), .035, closed=True, n=24)
        for i in range(6):
            a = i * pi / 3; p.fang((math.cos(a) * .50, math.sin(a) * .50, .32), (math.cos(a) * .56, math.sin(a) * .56, .10), .05, (math.cos(a) * .05, math.sin(a) * .05, 0))
    return p.fit(.40 if not lv5 else .44)


def oil(name, lv5=False):
    p = PProp(name, 256, bevel=.015, ao=.2)
    p.lathe([(.32, 0), (.44, .06), (.50, .22), (.48, .40), (.38, .58), (.24, .72), (.19, .80), (.19, .88), (.27, .92), (.27, .99), (.19, 1.0)], lambda q, m, t: mix("#3f3436", "#6e5b56", .45 + .5 * m.z), seg=16, edge=.3, var=.05, dec=[p.tex3("crackle_dark", .6)])
    pr = [(.44, .06), (.50, .22), (.48, .40), (.38, .58), (.24, .72), (.19, .80)]
    ball(p, (0, -.215, .30), (.33, .325, .235), lambda q, m, t: mix("#e08a14", "#ffc044", .5 + .5 * m.z), glow=.3, seg=28, rings=18)
    ball(p, (0, -.525, .26), (.075, .045, .085), "#ffd76a", glow=.7); p.crystal((0, -.525, .30), (0, -.50, .44), .055, ("#ffd76a", "#ffe9a0"), sh=.2, glow=.7, bev=0)
    for i in range(8):
        a = -pi / 2 + (i + .5) * pi / 4
        P, N = p.drape(pr, a, .75, .43, .03); p.flap(P, N, .30, "#c38c52", "#7d4f2a", [.5, .8, 1, .85, .1], th=.02)
        if i % 2: P, N = p.drape(pr, a + pi / 8, .62, .44, .045, 4); p.flap(P, N, .075, BONE, BONE2, [.7, 1, .8, .3], th=.03)
    for z in (.76, .82, .88): p.tube(ell(0, 0, z, .215, .215, 10), .036, TEAL, seg=6, n=16, closed=True, edge=0, var=0, twist=9, dec=[("rope", lambda q, m, s: s)])
    for x in (-1, 1): p.fur((x * .02, -.24, .80), (0, -1, .2), (x * .5, 0, -1), .20, .10, TEAL, TEALD, th=.2, rows=3)
    p.lathe([(.17, .98), (.18, 1.06), (.21, 1.20), (.20, 1.24), (0, 1.25)], "#b57a45", seg=10, edge=.4, var=.08, dec=[("wood", lambda q, m, s: (s[1], s[0] * 3))])
    if lv5:
        P, N = p.drape(pr, -pi / 2 + .75, .76, .40, .06); p.flap(P, N, .24, TEAL, TEALD, [.9, 1, 1, .95, .3], motif="creamkey", ds=.8)
        for i in range(8):
            a = i * pi / 4
            if i != 6: p.fang((math.cos(a) * .47, math.sin(a) * .47, .42), (math.cos(a) * .55, math.sin(a) * .55, .16), .05, (math.cos(a) * .06, math.sin(a) * .06, 0))
        p.gem((0, -.25, .82), (0, -1, .1), .10, glow=.7)
    return p.fit(.38 if not lv5 else .42)


for n, f in (("wp_pebble", pebble), ("wp_fire_bomb", fire), ("wp_oil_flask", oil)):
    reg(n, f); reg(n + "_lv5", f, lv5=True)
