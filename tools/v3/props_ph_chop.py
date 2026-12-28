# Cay va tang da de chat (25/12/2026): tach san tung phan de cay do that, da vo that. Dung: tools/v3/ph_run.sh ph_chop glb env_chop_tree ...
#   env_chop_tree : nut goc = goc cay con lai, "top" = than va tan (ban le o cao CUT), "cut" = vet chem trang phia truoc
#   env_chop_rock, env_chop_quartz : nut goc = da vun con lai, "c1".."c6" = cac tang se vo roi ra (c1 roi truoc)
#   wp_tool_axe, wp_tool_pick, wp_tool_hammer : can doc Z, luoi huong +X, tay nam o goc toa do
import props_ph_env as E
from props_ph_env import *
DIR = ENV
ALL = {}
DIRS = {"wp_tool_axe": WPN, "wp_tool_pick": WPN, "wp_tool_hammer": WPN}
CUT = .60
PALE, PALED = "#d8b27c", "#a97a45"


class CProp(PProp):
    def _cull(self, bm):  # cac phan se tach nhau ra nen mat dang ap vao nhau van phai con
        bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 3])


def prop(tex=512, **k):
    def d(f):
        def g():
            p = CProp(f.__name__, tex, **{"bevel": .03, "ao": .2, **k}); f(p); return p
        ALL[f.__name__] = g; return f
    return d


def disc(p, z, r, up=1):  # mat go cat: vong tuoi nhat dam
    p.lathe([(r, z), (r * .72, z + .012 * up), (r * .70, z + .012 * up), (r * .38, z + .02 * up), (.001, z + .022 * up)] if up > 0 else [(.001, z + .022 * up), (r * .38, z + .02 * up), (r * .72, z + .012 * up), (r, z)], lambda q, m, t: PALE if (int((q[0] ** 2 + q[1] ** 2) ** .5 / r * 4.99) % 2 == 0) else mix(PALE, PALED, .55), seg=10, edge=0, var=.04)


@prop()
def env_chop_tree(p):
    roots(p, .36, .5, 6, seed=11)
    p.tube([(0, 0, .02), (0, 0, .3), (0, 0, CUT)], [.45, .37, .33], WOOD, seg=10, n=4, up=(0, 1, 0), **BARK); disc(p, CUT, .335)
    p.stones([(.72, -.42, .1, .2, .17, .17)]); grassy(p, [(-.55, -.55), (.6, .35), (-.5, .45)], 31, .28, 5)
    p.node = "top"
    disc(p, CUT + .004, .325, -1)
    p.tube([(0, 0, CUT + .004), (.03, 0, 1.2), (-.04, 0, 1.9), (0, 0, 2.6)], [.33, .285, .25, .20], WOOD, seg=10, n=7, up=(0, 1, 0), **BARK)
    for a, z, L in ((.5, 1.75, .8), (2.8, 1.6, .85)):
        d = V((math.cos(a), math.sin(a), 0)); p.tube([d * .1 + V((0, 0, z)), d * L * .6 + V((0, 0, z + .3)), d * L + V((0, 0, z + .75))], [.15, .11, .07], WOOD, seg=6, n=5, **BARK)
    crown(p, (0, 0, 3.0), (1.05, 1.0, .85), 8, .86, .66, "#a9a43c", "#5f7a2c", seed=12, el=(75, 38, 6, -20))
    crown(p, (.72, 0, 2.45), (.55, .55, .42), 6, .56, .46, "#a9a43c", "#5f7a2c", seed=13, el=(60, 12)); crown(p, (-.76, .05, 2.4), (.55, .55, .42), 6, .56, .46, "#a9a43c", "#5f7a2c", seed=14, el=(60, 12))
    p.node = "cut"  # mieng chem hinh nem, an vao than, mieng quay ra truoc
    for s in (1, -1):
        p.put(p.hull([(x, y, z) for x, y, z in ((-.27, -.27, .82 + .17 * s), (0, -.345, .82 + .19 * s), (.27, -.27, .82 + .17 * s), (-.30, -.20, .82), (0, -.10, .82), (.30, -.20, .82), (-.2, -.1, .82 + .1 * s), (.2, -.1, .82 + .1 * s))], 3), PALE if s < 0 else mix(PALE, PALED, .6), edge=.25, var=.08, dec=[("wood", lambda q, m, t: (q[0] * 2, q[2] * 3))])


def rubble(p, col, seed):
    p.stones([(-.42, -.32, .12, .26, .22, .18), (.45, -.28, .1, .24, .2, .17), (.05, .32, .12, .30, .24, .2), (.0, -.42, .07, .18, .15, .13), (-.5, .2, .08, .2, .17, .14), (.55, .2, .07, .17, .15, .12)], seed)


# Mot tang lien che thanh 6 manh khit nhau: moi manh la mot day mat phang (diem, phap tuyen), giu phia sau phap tuyen
A_, B_, C_, D_ = ((0, 0, .86), (.22, -.12, 1)), ((.06, 0, 0), (1, .25, .1)), ((-.05, 0, 0), (1, -.35, -.12)), ((0, .02, 0), (.12, 1, .1))
NEG = lambda q: (q[0], tuple(-k for k in q[1]))
PIECE = [[NEG(A_), NEG(B_)], [NEG(A_), B_], [A_, NEG(C_), D_], [A_, C_, D_], [A_, NEG(C_), NEG(D_)], [A_, C_, NEG(D_)]]


def boulder(p, cols, seed, vein):
    src = p.rock_bm((0, 0, .72), (.92, .74, .92), n=40, seed=seed, p=2.9, floor=0, jit=.10)
    for i, L in enumerate(PIECE):
        bm = src.copy()
        for co, no in L:
            bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=V(co), plane_no=V(no).normalized(), clear_outer=True)
        P = [v.co.copy() for v in bm.verts]; bm.free(); c = sum(P, V((0, 0, 0))) / len(P)
        p.node = "c%d" % (i + 1); p.put(p.bevel(p.hull([tuple(c + (q - c) * .985) for q in P], 8), .035), cols[i % len(cols)], edge=.95, var=.10); vein(i, c, P)
    src.free()


def outer(P, d):  # diem ngoai cung cua manh theo huong d
    return max(P, key=lambda q: q.dot(V(d).normalized()))


@prop()
def env_chop_rock(p):
    rubble(p, ROCK2, 4); grassy(p, [(-.8, .1), (.82, .1)], 28, .26, 5)
    def vein(i, c, P):  # vai mau quang ho phach diu moc o canh tung manh
        if i in (0, 1, 4):
            d = V(((.35, -.7, .6)[(0, 1, 4).index(i)], -.8, .45)).normalized(); o = c + (outer(P, d) - c) * .74
            for k, (a, r) in enumerate(((0, .075), (.5, .05))): e = (d + V((a, 0, .55 * a))).normalized(); p.crystal(tuple(o), tuple(o + e * (.27 - .08 * k)), r, ("#b97f36", "#e0b45a"), seg=5, sh=.62, glow=.2)
    boulder(p, [ROCKL, ROCK2, mix(ROCKL, ROCK2, .5)], 5, vein)


@prop()
def env_chop_quartz(p):
    rubble(p, ROCK2, 9)
    def vein(i, c, P):
        for k, d in enumerate(((-.55, -.5, .75), (.6, -.45, .6))):
            if (i + k) % 3 == 2: continue
            d = V(d).normalized(); o = c + (outer(P, d) - c) * .7; p.crystal(tuple(o), tuple(o + d * (.50 - .12 * k)), .125 - .02 * k, ("#7f6bc8", "#c3b4f2"), seg=6, sh=.62, glow=.45)
    boulder(p, [ROCK2, mix(ROCK2, "#6a6488", .4)], 12, vein)


def handle(p, z1):
    p.tube([(0, 0, -.30), (.012, 0, 0), (-.008, 0, .3), (0, 0, z1)], [.030, .034, .032, .036], WOOD, seg=8, n=8, up=(0, 1, 0), edge=.4, var=.08, dec=[("wood", lambda q, m, t: (t[0] * 3, t[1] * 2))])
    p.tube([(0, 0, -.07), (0, 0, .09)], [.046, .046], TEAL, seg=8, n=3, up=(0, 1, 0), edge=.2, var=.06, dec=[("rope", lambda q, m, s: s)])
    for z in (.42, .52): p.tube(ell(0, 0, z, .062, .062, 10), .018, "#c79a58", seg=5, n=12, closed=True, edge=.3, var=.05)


@prop(256, bevel=.014)
def wp_tool_axe(p):  # riu da: luoi dep, mai sang o canh
    handle(p, .62)
    P = [(-.13, .43), (-.10, .56), (.08, .58), (.30, .66), (.35, .49), (.29, .31), (.08, .40)]
    p.put(p.bevel(p.hull([(x, y, z) for x, z in P for y in ((-.012, .012) if x > .25 else (-.062, .062))], 4), .012), lambda q, m, t: mix("#6d6a72", "#c4bfc6", min(1, max(0, (q[0] - .08) * 4.2))), edge=.95, var=.08)


@prop(256, bevel=.014)
def wp_tool_pick(p):  # cuoc da: hai mui nhon cong xuong
    handle(p, .60)
    for s in (1, -1):
        P = [(0, .53, .065), (.16, .525, .058), (.30, .47, .040), (.42, .37, .008)]
        for a, b in zip(P, P[1:]): p.put(p.bevel(p.hull([(s * x, y * r, z + k * r) for x, z, r in (a, b) for y in (-1, 1) for k in (-1, 1)], 3), .010), lambda q, m, t: mix("#66636c", "#bdb8c0", min(1, max(0, (abs(q[0]) - .12) * 3))), edge=.95, var=.08)


@prop(256, bevel=.014)
def wp_tool_hammer(p):  # bua da dung nha: dau da vuong to, hai mat go sang, dai ngoc quan giua
    handle(p, .60)
    p.put(p.bevel(p.hull([(x, y * k, .50 + z * k) for x, k in ((-.25, .125), (-.21, .150), (.21, .150), (.25, .125)) for y in (-1, 1) for z in (-1, 1)], 4), .022), lambda q, m, t: mix("#77747c", "#bdb7bd", min(1, max(0, (abs(q[0]) - .15) * 11))), edge=.95, var=.09)
    p.put(p.bevel(p.hull([(x, y * .165, .50 + z * .165) for x in (-.060, .060) for y in (-1, 1) for z in (-1, 1)], 4), .016), TEAL, edge=.5, var=.06)
    p.put(p.bevel(p.hull([(x, y, z) for x, z in ((-.048, .67), (.048, .67), (.035, .715), (-.035, .715)) for y in (-.05, .05)], 3), .008), "#e2c79a", edge=.6, var=.05)
