# Trang bi gan len Cu Rua (m that, gan vao xuong hoac dat quanh vanh mai) + hai loai tien.
from ph_lib import *
from props_ph_cre import frame, chop
import props_ph_rua as RU
DIR = ENV
ALL = {}
PProp = RU.PProp
GOLD = "#e0ab45"


def prop(tex=512, **k):
    def d(f):
        def g():
            p = PProp(f.__name__, tex, **k); f(p); return p
        ALL[f.__name__] = g; return f
    return d


@prop(256)
def tg_spike(p):  # gai xuong, goc o (0,0,0), chia ra truoc (-Y) va len
    p.stones([(0, .05, .10, .55, .45, .30)], 3); p.fang((0, 0, .1), (0, -1.75, 1.15), .40, (0, .1, -.35), col=BONE, seg=9, n=9); p.bind((0, -.35, .20), (0, -1, .35), .40, 3, .06)
    p.gem((0, -.12, .62), (0, -.3, 1), .22)


@prop(256)
def tg_plate(p):  # khien da lon dung quanh vanh mai
    p.put(p.bevel(p.hull([(x, y, z) for x, z in ((-.95, 0), (.95, 0), (1.05, 1.0), (.55, 1.75), (-.55, 1.75), (-1.05, 1.0)) for y in (-.18, .18)], 4), .06), ROCK2, edge=.8, var=.12, dec=[p.dec("tealkey_glow", (0, -.18, .92), (0, -1, 0), 1.05, up=(0, 0, 1), lim=.6)])
    for s in (-1, 1): p.fang((s * .80, 0, 1.25), (s * 1.10, -.1, 2.25), .20, (s * .22, 0, 0))
    p.moss((.3, 0, 1.76), .32, 7, 3)


@prop(512)
def tg_horn(p):  # mu sung: tam da tran + hai sung lon, goc giua tran
    p.put(p.bevel(p.hull([(x, y, z) for x, y in ((-1.0, .5), (1.0, .5), (.75, -.8), (-.75, -.8)) for z in (-.1, .28)], 4), .07), ROCK2, edge=.8, var=.10, dec=[p.dec("tealkey_glow", (0, -.1, .28), (0, 0, 1), .95, up=(0, -1, 0), lim=.6)])
    for s in (-1, 1): p.tube([(s * .75, .2, .1), (s * 1.75, .1, .55), (s * 2.25, -.9, 1.05), (s * 1.95, -2.0, 1.75)], [.42, .36, .25, .03], lambda c, n, t: mix("#c79a5c", "#fff0cc", min(1, t[0] * 1.5)), seg=10, n=14, edge=0); p.bind((s * 1.05, .18, .24), (s, 0, .4), .42, 3, .07)
    p.fang((0, -.55, .2), (0, -1.45, 1.25), .30, (0, -.15, -.1), seg=9)


@prop(512)
def tg_crown(p):  # vuong mien pha le bang
    p.tube(ell(0, 0, .18, 1.05, .85, 14), .17, GOLD, seg=7, n=28, closed=True, edge=.4)
    for i in range(9):
        a = pi * (.05 + i * .1125) + pi; h = 1.5 - abs(i - 4) * .20; c = V((math.cos(a) * 1.02, math.sin(a) * .82, .2)); p.crystal(c, c + V((math.cos(a) * .35, math.sin(a) * .35, h)), .24, ("#3aa8e8", "#d4f6ff"), seg=6, glow=.7, seed=i)
    p.gem((0, -.98, .20), (0, -1, 0), .26)


@prop(256)
def tg_cuff_spike(p):  # vong chan gai, truc Z, ban kinh 1
    for z in (-.28, .28): p.tube(ell(0, 0, z, 1.0, 1.0, 14), .13, WOODD, seg=6, n=26, closed=True, flatk=1.4, edge=.4)
    for i in range(9): a = 2 * pi * i / 9; d = V((math.cos(a), math.sin(a), 0)); p.fang(d * .92, d * 1.75 + V((0, 0, .15)), .20, (0, 0, .05), seg=7, n=5)


@prop(256)
def tg_cuff_stone(p):  # giay da nang
    p.stones([(math.cos(a) * .98, math.sin(a) * .98, 0, .42, .36, .50) for a in [2 * pi * i / 9 for i in range(9)]], 2, n=18); p.tube(ell(0, 0, .34, 1.12, 1.12, 14), .10, GOLD, seg=6, n=26, closed=True, edge=.4)
    for i in range(3): a = -pi / 2 + (i - 1) * .9; d = V((math.cos(a), math.sin(a), 0)); p.gem(d * 1.36 + V((0, 0, -.05)), d, .22)


@prop(512)
def tg_catapult(p):  # may ban da: huong -Y
    for s in (-1, 1): p.log((s * .75, 1.1, .22), (s * .75, -1.2, .22), .16); p.log((s * .75, .55, .25), (s * .62, -.1, 1.75), .12); p.log((s * .75, -.85, .25), (s * .62, -.1, 1.75), .12); p.bind((s * .62, -.1, 1.68), (0, 0, 1), .17, 3, .045)
    for y in (-.95, .85): p.log((-.95, y, .25), (.95, y, .25), .13)
    p.log((-.85, -.1, 1.62), (.85, -.1, 1.62), .13); p.log((0, 1.55, .85), (0, -.55, 2.05), .11); p.lathe([(.20, 0), (.52, .10), (.60, .34), (.52, .34), (.42, .16), (0, .12)], WOOD, seg=12, M=Matrix.Translation((0, 1.62, .78)) @ Matrix.Rotation(-.35, 4, "X"), edge=.4)
    p.rock((0, 1.62, 1.18), (.38, .36, .34), ROCKL, n=18, seed=4); p.rock((0, -.62, 1.80), (.30, .26, .34), ROCK, n=16, seed=2); p.banner((0, -1.32, .75), (0, -1, 0), .75, .60, "creamdia")
    p.stones([(-1.25, .5, .22, .24, .22, .2), (-1.3, .05, .20, .22, .2, .2), (-1.22, .28, .52, .22, .2, .2)], 5, n=14)


@prop(512)
def tg_ballista(p):  # no xuong lon
    p.log((0, 0, 0), (0, 0, .95), .24); p.stones([(math.cos(a) * .55, math.sin(a) * .55, .14, .28, .24, .2) for a in [2 * pi * i / 6 for i in range(6)]], 1, n=14); p.log((0, 1.15, .98), (0, -1.25, 1.16), .17)
    for s in (-1, 1): p.tube([(0, -.95, 1.18), (s * .75, -1.05, 1.26), (s * 1.45, -.45, 1.22), (s * 1.62, .05, 1.18)], [.16, .15, .11, .05], BONE, seg=8, n=12, edge=0); p.rope([(s * 1.60, .03, 1.18), (0, .72, 1.22)], .03, n=4)
    p.bind((0, -.95, 1.15), (0, 1, 0), .22, 4, .05); p.log((0, .75, 1.32), (0, -1.75, 1.42), .055, seg=6); p.crystal((0, -1.65, 1.41), (0, -2.25, 1.45), .14, ("#2aa89c", "#8ff5e8"), seg=5, glow=.6); p.gem((0, .3, 1.24), (0, 0, 1), .16)
    for i in range(4): p.fur((0, .70, 1.32), (math.cos(i * pi / 2), 0, math.sin(i * pi / 2)), (math.cos(i * pi / 2) * .3, 1, math.sin(i * pi / 2) * .3), .42, .18, "#e8622c", "#a83a18", rows=3)


# ---- V0.4: dung lai theo concepts/v04/model (cac goc ve lech nhau nen khong nan tu dong duoc) ----
W4, W4D, R4, S4, S4L, B4, L4, G4 = "#94603a", "#6d4227", "#ecd09a", "#8f858b", "#aaa0a4", "#f6e4bd", "#8a4f36", "#e8ab3c"


def rope4(p, c, axis, r, k=2, t=.07, col=R4, ry=None): 
    d = V(axis).normalized(); q = d.to_track_quat("Z", "Y").to_matrix(); c = V(c); ry = ry or r
    for i in range(k):
        o = c + d * (i - (k - 1) / 2) * t * 1.8; p.tube([o + q @ V((math.cos(a) * r, math.sin(a) * ry, 0)) for a in [2 * pi * j / 10 for j in range(10)]], t, col, seg=7, n=18, closed=True, edge=.2, var=.05, twist=8, dec=[("rope", lambda q_, m, s_: s_)])


def beam4(p, a, b, w, h=None, col=W4, ends=True):  # dam go vuong canh vat
    a, b = V(a), V(b); d = (b - a).normalized(); u = V((0, 0, 1)) if abs(d.z) < .9 else V((0, 1, 0)); r = d.cross(u).normalized(); u = r.cross(d); h = h or w
    p.put(p.bevel(p.hull([o + r * x * w + u * y * h for o in (a, b) for x, y in ((-1, -1), (1, -1), (1, 1), (-1, 1))], 3), w * .22), lambda q, m, t: mix(W4D, col, .45 + .55 * max(0, m.z)), edge=.7, var=.10)


def wheel4(p, c, r, w):  # banh go khuc, van vong
    M = Matrix.Translation(c) @ Matrix.Rotation(pi / 2, 4, "Y")
    p.lathe([(0, -w), (r * .9, -w), (r, -w * .7), (r, w * .7), (r * .9, w), (0, w)], lambda q, m, t: mix("#c98f52", "#f0c98a", .5 + .5 * math.sin((V(q) - V(c)).length / r * 15)) if abs(m.x) > .7 else W4, seg=14, M=M, edge=.6)


@prop(512)
def tg_catapult(p):  # huong -Y, gau da phia sau
    for s in (-1, 1):
        beam4(p, (s * .72, 1.15, .48), (s * .72, -1.25, .48), .17); beam4(p, (s * .70, .85, .5), (s * .62, -.02, 1.95), .15); beam4(p, (s * .70, -.95, .5), (s * .62, -.08, 1.95), .15)
        for y in (-.95, .85): wheel4(p, (s * 1.08, y, .42), .44, .17)
        p.stones([(s * .98, -1.38, .50, .27, .22, .28)], 3 + s, col=(S4, S4L, S4)); rope4(p, (s * .63, -.05, 1.80), (0, 0, 1), .24, 2, .065); rope4(p, (s * .72, -.95, .50), (0, 1, 0), .25, 2, .06)
    for y in (-1.15, 1.0): beam4(p, (-.95, y, .48), (.95, y, .48), .15)
    beam4(p, (-.92, -.05, 1.78), (.92, -.05, 1.78), .13); wheel4(p, (.90, -.05, 1.78), .19, .10); wheel4(p, (-.90, -.05, 1.78), .19, .10)
    p.log((0, -.75, 1.30), (0, 1.45, 2.55), .17, W4); M = Matrix.Translation((0, 1.62, 2.50)) @ Matrix.Rotation(-.25, 4, "X"); p.lathe([(.22, -.12), (.56, .04), (.68, .36), (.58, .38), (.40, .22), (0, .16)], W4, seg=14, M=M, edge=.5)
    rope4(p, (0, 1.58, 2.62), (0, .25, 1), .66, 2, .07); rope4(p, (0, .95, 2.27), (0, .87, .5), .24, 3, .065); p.rock((0, 1.60, 2.88), (.50, .48, .44), S4L, n=20, seed=4, edge=.9)
    rope4(p, (0, -1.15, .48), (1, 0, 0), .22, 3, .065); p.banner((0, -1.42, .62), (0, -1, 0), .62, .78, "creamkey", th=.05); p.gem((0, -1.46, .66), (0, -1, .1), .24, frame=B4)


@prop(512)
def tg_ballista(p):  # huong -Y
    for x, y in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        beam4(p, (x * .72, y * .62, .30), (x * .16, y * .14, 1.30), .16); p.stones([(x * .82, y * .72, .22, .34, .32, .27)], int(x + y * 2 + 4), col=(S4, S4L, S4)); rope4(p, (x * .62, y * .53, .52), (-x * .5, -y * .5, 1), .24, 2, .06, G4)
    beam4(p, (0, 0, 1.0), (0, 0, 1.55), .30); beam4(p, (0, 1.35, 1.72), (0, -1.30, 1.72), .25, .20); beam4(p, (0, 1.30, 1.95), (0, -1.0, 1.95), .10, .08, "#7a4a2c")
    for y in (-.62, .72): p.put(p.bevel(p.hull([(x, y + d, z) for x in (-.31, .31) for d in (-.10, .10) for z in (1.47, 2.0)], 3), .03), G4, edge=.7)
    for s in (-1, 1):
        p.tube([(0, -.98, 1.78), (s * .70, -1.22, 1.86), (s * 1.42, -.92, 1.90), (s * 1.80, -.20, 1.86), (s * 1.74, .22, 1.84)], [.27, .28, .24, .17, .08], lambda c, n, t: mix("#d9b67c", B4, min(1, .3 + .7 * max(0, n.z))), seg=10, n=16, edge=.2); rope4(p, (s * 1.80, -.10, 1.86), (0, 1, 0), .17, 2, .055, G4); rope4(p, (s * .46, -1.14, 1.82), (1, -.25 * s, 0), .30, 3, .06)
        p.tube([(s * 1.76, .10, 1.86), (0, .95, 1.98)], .05, R4, seg=6, n=5, edge=.2)
    p.log((0, .95, 2.08), (0, -1.75, 2.08), .08, "#c98f52", seg=8); p.fang((0, -1.55, 2.08), (0, -2.35, 2.08), .24, (0, 0, 0), col=B4, seg=6, n=3); rope4(p, (0, -1.55, 2.08), (0, 1, 0), .15, 2, .05)
    p.banner((0, -1.30, 1.50), (0, -1, 0), .56, .82, "creamkey", th=.05); p.gem((0, -1.40, 1.60), (0, -1, .1), .26, frame=G4)


@prop(512)
def tg_cuff_spike(p):  # vong chan da nau, truc Z, ban kinh 1
    p.lathe([(.92, -.62), (1.12, -.58), (1.10, 0), (1.06, .56), (.94, .62)], lambda q, m, t: mix("#6d3a28", "#a9654a", .4 + .6 * abs(math.sin(math.atan2(q[1], q[0]) * 4))), seg=24, edge=.5, var=.10)
    for z, r in ((-.52, 1.15), (.34, 1.13)): rope4(p, (0, 0, z), (0, 0, 1), r, 1, .10)
    p.tube(ell(0, 0, .58, 1.02, 1.02, 16), .13, L4, seg=7, n=30, closed=True, flatk=1.3, edge=.6)
    for i in range(12): a = 2 * pi * (i + .5) / 12; d = V((math.cos(a), math.sin(a), 0)); p.tube([d * 1.12 + V((0, 0, .48)), d * 1.17 + V((0, 0, .60)), d * 1.08 + V((0, 0, .70))], .035, R4, seg=5, n=4, edge=0)
    for i in range(8): a = -pi / 2 + 2 * pi * (i + .5) / 8; d = V((math.cos(a), math.sin(a), 0)); p.fang(d * 1.0 + V((0, 0, -.12)), d * 1.92 + V((0, 0, -.20)), .30, (0, 0, .06), col=B4, seg=9, n=6)
    p.gem((0, -1.20, .26), (0, -1, 0), .30, frame=B4)


@prop(256)
def tg_spike(p):  # sung lon dau goc boc da, goc o (0,0,0), chia ra truoc (-Y) va len
    p.put(p.bevel(p.hull([(x, y, z) for x, z in ((-.50, -.28), (.50, -.28), (.56, .12), (.30, .46), (-.30, .46), (-.56, .12)) for y in (-.18, .42)], 4), .09), L4, edge=.7, var=.1)
    p.fang((0, -.05, .10), (0, -1.70, 1.45), .43, (0, -.10, -.42), col=B4, seg=11, n=10); rope4(p, (0, -.34, .08), (0, -1, .25), .43, 2, .09); p.gem((0, -.62, .50), (0, -.55, 1), .23, frame=B4)
    for s in (-1, 1): p.tube([(s * .30, -.20, .30), (s * .32, -.27, .10), (s * .30, -.20, -.10)], .045, R4, seg=5, n=5, edge=0)


@prop(512)
def tg_plate(p):  # phien da luc giac vien xuong, dung quanh vanh mai
    H = [(-.62, 0), (.62, 0), (1.12, .82), (.66, 1.72), (-.66, 1.72), (-1.12, .82)]
    p.put(p.bevel(p.hull([(x, .20, z) for x, z in H] + [(x * .92, -.12, .86 + (z - .86) * .92) for x, z in H] + [(x * .62, -.30, .86 + (z - .86) * .62) for x, z in H], 4), .06), lambda q, m, t: mix("#6f656c", "#b3a8ad", .45 + .55 * max(0, m.z)), edge=.9, var=.12, dec=[p.dec("key_dark", (0, -.30, .86), (0, -1, 0), .95, up=(0, 0, 1), lim=.6)])
    for (ax, az), (bx, bz) in list(zip(H, H[1:] + H[:1])): p.put(p.bevel(p.hull([V((x, y, z)) for t in (.10, .90) for x, z in [(ax + (bx - ax) * t, az + (bz - az) * t)] for x, z in [(x, z), (x * .82, .86 + (z - .86) * .82)] for y in (-.24, .10)], 3), .04), B4, edge=.6, var=.05)
    p.gem((0, -.30, 1.70), (0, -1, .3), .26, frame=B4); p.moss((.55, -.05, 1.74), .26, 7, 3)
