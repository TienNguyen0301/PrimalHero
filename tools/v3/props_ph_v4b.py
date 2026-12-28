# Dung lai theo concepts/v04/model bang tung manh khoi that (ban nan tu dong tu to nhieu goc bi chay mat net): 3 mu, 3 giap, Lon Gai.
from mathutils import Euler
from ph_lib import *
import props_ph_gear as GR
import props_ph_mount as MO
from props_ph_cre import PH, NC, chop, bone_q
from props_boss import Beast
GEAR = "game/assets/models/gear"
ALL, DIRS = {}, {}
DIR = CRE
B, B2, L, L2, L3, RP = "#f0d8a6", "#c79c62", "#84492f", "#56301f", "#a5623f", "#e0bb7a"
PU, PU2, GD, GD2 = "#7d5570", "#472e44", "#f0a93a", "#a8621a"
MOTIF["darkkey"] = lambda: stroke([rot(KEY, 45, .78)], .060, "#3a2438", "#9a7090")
MOTIF["tankey"] = lambda: stroke([rot(KEY, 45, .74)], .055, "#a0703e", "#fbeac4")
zz = lambda a, b: lambda q, m, t: mix(a, b, min(1, max(0, .42 + .55 * m.z)))


class GP(PProp): slab, ball, loft, bev = Beast.slab, Beast.ball, Beast.loft, .01


def reg(tex=512, **k):
    def w(f):
        def g():
            p = GP(f.__name__, tex, **{"bevel": .010, "ao": .25, **k}); f(p)
            if "armor" in f.__name__: p.V = [V((v[0] * 1.13, v[1] * 1.17 + .008, 1.04 + (v[2] - 1.04) * 1.10 + .012)) for v in p.V]  # noi rong de trum len khan choang
            return p
        ALL[f.__name__] = g; DIRS[f.__name__] = GEAR; return f
    return w


def gem2(p, c, n, s, fr, lo, hi, glow, k=1.15, up=(0, 0, 1)):  # khung thoi day + ngoc cat canh
    n = V(n).normalized(); u = V(up); u = (u - n * u.dot(n)).normalized(); r = u.cross(n); c = V(c); D = ((0, -1), (1, 0), (0, 1), (-1, 0))
    def dia(w, h0, h1, ins, col, **kw): p.put(p.bevel(p.hull([c + r * x * w + u * y * w * k + n * h0 for x, y in D] + [c + r * x * w * ins + u * y * w * k * ins + n * h1 for x, y in D], 3), kw.pop("bev", s * .06)), col, **kw)
    dia(s, -s * .3, s * .26, .84, fr, edge=.6); dia(s * .60, s * .1, s * .60, .30, lambda q, m, t: mix(lo, hi, min(1, max(0, .5 + .6 * m.z))), glow=glow, edge=.2, bev=0, flat=True)
TEALG = (B, "#14857c", "#5fe6d6", .35)
AMB = (GD, "#f08a12", "#ffe45a", .9)


def ribbon(p, pts, w, col, th=.45, n=12, up=(0, 0, 1), **kw):  # dai det uon theo duong
    p.tube(pts, w * th, col, seg=6, n=n, flatk=1 / th, up=up, edge=kw.pop("edge", .6), var=.06, **kw)


# ================= mu =================
CX, CY, CZ = -.03, .015, 1.575


def ring(rx, ry, z, a0=0, n=16, tilt=0): return [(CX + math.cos(a) * rx, CY + math.sin(a) * ry, z + tilt * math.sin(a)) for a in [a0 + 2 * pi * i / n for i in range(n)]]
def rp(a, rx, ry, z): return V((CX + math.cos(a) * rx, CY + math.sin(a) * ry, z))


def feather(p, a, d, ln, W, c):
    a, d = V(a), V(d).normalized(); p.flap([a, a + d * ln * .35 + V((0, -.012, 0)), a + d * ln * .7 + V((0, -.012, 0)), a + d * ln], (0, -1, .12), W, c, mix(c, "#5a2a14", .35), [.25, .85, 1, .75, .05], th=.012); p.tube([a, a + d * ln * .85 + V((0, -.022, 0))], .005, B, seg=4, n=3, edge=0)


@reg()
def gr_hat_1(p):
    p.tube(ring(.206, .180, CZ + .005), .020, zz(L2, L), seg=8, n=30, closed=True, flatk=2.0, edge=.7, var=.07); 
    for dz in (-.040, .046): p.tube(ring(.210, .184, CZ + dz), .008, L3, seg=5, n=28, closed=True, edge=.2)
    for a, k in ((-2.15, 1), (-1.75, 0)):  # mui khau chu X
        c = rp(a, .229, .203, CZ); r = V((-math.sin(a), math.cos(a), 0))
        for q in ((-1, 1) if k else (0,)): p.tube([c - r * .022 * q + V((0, 0, -.026)), c + r * .022 * q + V((0, 0, .026))], .008, RP, seg=6, n=3, edge=0)
    k = rp(-.95, .234, .208, CZ)
    for dz in (-.022, 0, .022): p.tube([k + V((-.035, -.012, dz - .010)), k + V((0, -.030, dz)), k + V((.035, .004, dz + .010))], .013, RP, seg=7, n=6, edge=.2, dec=[("rope", lambda q_, m, s_: s_)])
    for d, ln, c in (((-.32, -.25, -1), .20, "#f0702a"), ((.12, -.2, -1), .22, "#1f9c8c"), ((.62, -.1, -.85), .19, "#f6b32c")): feather(p, k + V((0, -.03, -.03)), d, ln, .068, c)


@reg()
def gr_hat_2(p):
    p.loft([(1.545, CY, .252, .216, .216, CX), (1.62, CY, .250, .214, .214, CX), (1.70, CY, .222, .190, .190, CX), (1.765, CY, .165, .142, .142, CX), (1.800, CY, .085, .075, .075, CX), (1.808, CY, .02, .02, .02, CX)], zz(L2, L), seg=20, axis="z")
    dome = lambda x, t: (CX + x * math.cos(t * .25), CY - math.sin(t) * .216, 1.60 + math.cos(t) * .212)
    for x in (-.085, .085):
        p.tube([dome(x, t) for t in (-1.45, -.9, -.4, 0, .4, .9, 1.45)], .010, L2, seg=5, n=20, edge=0)
        for t in (-1.0, -.5, 0, .5, .95): q = V(dome(x, t)); n = V((x * .6, -math.sin(t), math.cos(t))).normalized(); p.tube([q + V((-.032, 0, 0)), q + n * .016, q + V((.032, 0, 0))], .010, RP, seg=6, n=5, edge=0)
    p.tube(ring(.258, .222, 1.565), .020, zz(L2, L3), seg=8, n=30, closed=True, flatk=1.9, edge=.7)
    for s in (-1, 1):
        b = V((CX + s * .225, CY, 1.625)); p.tube([b, b + V((s * .10, -.01, .02)), b + V((s * .165, -.03, .11)), b + V((s * .145, -.05, .215)), b + V((s * .10, -.06, .285))], [.072, .070, .056, .032, .004], lambda q, m, t: mix("#c9995c", "#fbeac8", min(1, .15 + t[0] * 1.5)), seg=12, n=16, edge=0, var=.03)
        p.tube([V((b.x + s * .012, b.y + math.cos(a) * .080, b.z + math.sin(a) * .080)) for a in [2 * pi * i / 12 for i in range(12)]], .014, L3, seg=6, n=18, closed=True, edge=.3)
        p.slab((CX + s * .222, CY - .035, 1.475), (s, -.35, 0), [(-.075, .08), (.075, .08), (.060, -.105), (-.020, -.125), (-.065, -.08)], .030, L, bev=.008, edge=.6)
        p.slab((CX + s * .175, CY - .165, 1.500), (s * .62, -1, .02), [(-.060, .070), (.060, .050), (.072, -.070), (-.045, -.085)][:: s], .034, zz(B2, B), bev=.010, edge=.7, dec="tankey", ds=.75)
    gem2(p, (CX, CY - .238, 1.580), (0, -1, .1), .062, *TEALG)


@reg()
def gr_hat_3(p):
    p.tube(ring(.212, .186, 1.572), .021, zz(GD2, GD), seg=8, n=30, closed=True, flatk=1.5, edge=.7)
    for s in (-1, 1):
        b = V((CX + s * .188, CY - .005, 1.575)); f = lambda q, m, t: mix(PU2, PU, min(1, max(0, .45 + .5 * m.z + .2 * t[0])))
        p.tube([b, b + V((s * .085, .0, .075)), b + V((s * .110, .0, .185)), b + V((s * .060, -.01, .285)), b + V((s * .015, -.015, .345))], [.066, .082, .066, .034, .004], f, seg=7, n=14, edge=.8, var=.08, flat=True)
        p.slab(b + V((s * .105, -.075, .09)), (s * .35, -1, .1), chop(.10, .11, .25, 2), .02, PU, bev=.006, edge=.7, dec="darkkey", ds=.85)
        p.tube([b + V((-s * .03, -.13, -.015)), b + V((s * .012, -.145, -.090)), b + V((-s * .005, -.150, -.165))], [.036, .032, .004], f, seg=7, n=9, edge=.8, flat=True)
        p.tube([b + V((-s * .02, -.165, .0)), b + V((-s * .060, -.185, .055)), b + V((-s * .085, -.175, .135))], [.028, .026, .010], zz(GD2, GD), seg=6, n=8, edge=.6, flat=True)
        p.tube([b + V((s * .045, -.09, -.02)), b + V((-s * .06, -.185, -.01)), b + V((-s * .19, -.215, -.045))], .020, zz(GD2, GD), seg=6, n=9, flatk=1.4, edge=.6)
    fy = CY - .150
    def flame(P, d, lo, hi, gl): p.put(p.bevel(p.hull([(CX + x * k, fy - d * k2 + (z - 1.58) * .12, z) for x, z in P for k, k2 in ((1, -.6), (.72, 1))], 5), .004), lambda q, m, t: mix(hi, lo, min(1, max(0, (q.z - 1.58) / .26))), glow=gl, edge=.3, flat=True)
    flame([(-.085, 1.60), (-.105, 1.68), (-.060, 1.76), (0, 1.80), (.060, 1.75), (.100, 1.67), (.085, 1.60), (0, 1.57)], .040, "#e8590c", "#ffb01e", .45)
    for x, z0, dx, h, r in ((0, 1.76, .012, .15, .046), (-.066, 1.71, -.022, .11, .030), (.066, 1.70, .020, .10, .030)): p.tube([(CX + x, fy + .01, z0 - .05), (CX + x - dx * .8, fy + .02, z0 + h * .4), (CX + x + dx, fy + .03, z0 + h)], [r, r * .8, .003], lambda q, m, t: mix("#ff9a1c", "#e0480a", t[0]), seg=7, n=8, glow=.45, edge=0)
    flame([(-.045, 1.61), (-.052, 1.67), (0, 1.75), (.052, 1.67), (.045, 1.61)], .062, "#ff9a1c", "#ffe860", .8)
    gem2(p, (CX, CY - .222, 1.580), (0, -1, .1), .068, *AMB)


# ================= giap (bam Spine2) =================
def shell(p, z0, z1, col, g=0.0):  # ao om than
    Z = [(.80, .205, -.215, .165), (.90, .212, -.215, .165), (1.00, .222, -.222, .160), (1.10, .236, -.232, .175), (1.19, .226, -.215, .195), (1.245, .180, -.170, .170)]
    f = lambda z, i: float(np.interp(z, [q[0] for q in Z], [q[i] for q in Z])); S = [z0 + (z1 - z0) * i / 6 for i in range(7)]
    p.loft([(z, (f(z, 2) + f(z, 3)) / 2, f(z, 1) + g, (f(z, 3) - f(z, 2)) / 2 + g, (f(z, 3) - f(z, 2)) / 2 + g, 0) for z in S], col, seg=22, axis="z")
    return lambda a, z, k=0.0: V((math.cos(a) * (f(z, 1) + g + k), (f(z, 2) + f(z, 3)) / 2 + math.sin(a) * ((f(z, 3) - f(z, 2)) / 2 + g + k), z))


@reg()
def gr_armor_1(p):
    fr = lambda q: min(abs(q + pi / 2), abs(q - 1.5 * pi))
    for k, (rx, ry, z, ln, w, n) in enumerate(((.315, .150, 1.115, .175, .120, 20), (.275, .150, 1.180, .165, .115, 18), (.215, .145, 1.235, .150, .105, 16), (.150, .130, 1.270, .115, .085, 14))):
        for i in range(n):
            a = 2 * pi * (i + .5 * (k % 2)) / n
            if fr(a) < (.62, .56, .50, .48)[k]: continue
            d = V((math.cos(a), math.sin(a), 0)); sd = abs(d.x); c = V((d.x * rx, .005 + d.y * ry, z - .015 * (1 - sd)))
            p.fur(c, d * .75 + V((0, 0, .75)), d * (.55 + .25 * sd) + V((0, 0, -.95)), ln, w, "#f6dfb0", "#b98a52", lift=.0, th=.30, rows=4, veins=False, sharp=.08, var=.05)
    for s in (-1, 1):
        ribbon(p, [(s * .165, .02, 1.285), (s * .150, -.13, 1.235), (s * .085, -.235, 1.115), (-s * .03, -.258, 1.015), (-s * .15, -.215, .955), (-s * .215, -.06, .935)], .062, L, th=.30, n=16, up=(s * .7, 0, -.7))
        c = V((s * .122, -.205, 1.180)); r = V((1, 0, 0)); u = V((0, -.45, .9))
        for q in (-1, 1): p.tube([c - r * .022 * q - u * .022 + V((0, -.022, -.01)), c + r * .022 * q + u * .022 + V((0, -.022, -.01))], .008, RP, seg=6, n=3, edge=0)
    p.tube([(math.cos(a) * .222, -.02 + math.sin(a) * .200, .935) for a in [2 * pi * i / 16 for i in range(16)]], .020, L, seg=6, n=28, closed=True, flatk=1.9, edge=.5)
    gem2(p, (0, -.268, 1.050), (0, -1, .15), .060, *TEALG)


@reg()
def gr_armor_2(p):
    at = shell(p, .80, 1.235, zz(L2, L)); bz = zz(B2, B)
    for sy in (-1, 1):  # suon xuong truoc va sau, chu V xep tang
        for i, (z, w) in enumerate(((1.075, .046), (1.000, .044), (.930, .042))):
            Q = [(pi * 1.02, .065), (pi * 1.2, .030), (pi * 1.36, -.005), (pi * 1.5, -.045), (pi * 1.64, -.005), (pi * 1.8, .030), (pi * 1.98, .065)]
            ribbon(p, [at(a if sy < 0 else -a, z + dz, .014) for a, dz in Q], w, bz, th=.42, n=20)
        y = -.262 if sy < 0 else .205; p.slab((0, y, .860), (0, sy, 0), [(-.070, .055), (0, .030), (.070, .055), (.050, -.045), (0, -.095), (-.050, -.045)], .034, bz, bev=.010, edge=.7)
        P = [(-.175, .070), (-.070, .045), (0, .020), (.070, .045), (.175, .070), (.170, -.020), (.075, -.045), (0, -.085), (-.075, -.045), (-.170, -.020)]
        p.slab((0, -.238 if sy < 0 else .192, 1.150), (0, sy, .18), P, .036, bz, bulge=.012, bev=.012, edge=.7)
    for s in (-1, 1):
        for i, (x, z, w, h) in enumerate(((.340, 1.110, .175, .060), (.285, 1.185, .215, .080))):  # hai tang vai xuong
            nr = V((s * (1.15 - i * .55), 0, .85)).normalized(); p.slab((s * x, .0, z), nr, [(-w * .85, -.070), (-w * .55, -.105), (w * .55, -.105), (w * .85, -.070), (w * .70, .075), (0, .105), (-w * .70, .075)], .050, bz, up=(-s * .5, 0, 1), bulge=.030, bev=.014, edge=.7)
        ribbon(p, [(s * .135, -.262, 1.115), (s * .150, -.205, 1.225), (s * .155, -.05, 1.290), (s * .155, .10, 1.275), (s * .140, .205, 1.150)], .058, L3, th=.32, n=14, up=(1, 0, 0))
        c = V((s * .135, -.290, 1.130)); p.slab(c, (0, -1, .3), chop(.030, .030, .3, 1), .012, RP, bev=.003, edge=.2)
        for i in (0, 1): p.slab((s * (.150 + .018 * i), -.165 + .015 * i, .855 - i * .055), (s * .85, -1, .1), [(-.075, .038), (.075, .038), (.082, -.038), (-.082, -.038)], .026, L if i else L3, bev=.007, edge=.7); p.slab((s * (.150 + .018 * i), .125, .855 - i * .055), (s * .85, 1, .1), [(-.075, .038), (.075, .038), (.082, -.038), (-.082, -.038)], .026, L if i else L3, bev=.007, edge=.7)
    gem2(p, (0, -.278, 1.140), (0, -1, .15), .062, *TEALG)


@reg()
def gr_armor_3(p):
    at = shell(p, .80, 1.240, zz(PU2, PU)); g = zz(GD2, GD); f = zz(PU2, PU)
    for sy in (-1, 1):
        y = -.250 if sy < 0 else .198
        p.slab((0, y, 1.000), (0, sy, 0), [(-.120, .070), (0, .115), (.120, .070), (.090, -.045), (0, -.115), (-.090, -.045)], .040, f, bulge=.014, bev=.010, edge=.8, dec="darkkey", ds=.72)
        for s in (-1, 1): p.slab((s * .115, y + .004 * -sy, 1.145), (s * .30, sy, .15), chop(.150, .110, .25, 4), .034, f, bulge=.010, bev=.010, edge=.8); ribbon(p, [(s * .010, y + sy * .030, 1.075), (s * .085, y + sy * .024, 1.090), (s * .165, y * .82, 1.055), (s * .222, y * .35, 1.030)], .022, g, th=.6, n=10); ribbon(p, [(s * .005, y + sy * .030, .862), (s * .075, y + sy * .026, .905), (s * .150, y * .84, .900), (s * .222, y * .30, .905)], .026, g, th=.6, n=10)
    for s in (-1, 1):
        p.put(p.bevel(p.hull([(s * x, yy, z) for x, yy, z in ((.205, -.095, 1.170), (.205, .095, 1.170), (.225, -.075, 1.270), (.225, .075, 1.270), (.330, -.105, 1.255), (.330, .105, 1.255), (.425, -.075, 1.165), (.425, .075, 1.165), (.445, 0, 1.140), (.405, -.100, 1.085), (.405, .100, 1.085), (.340, -.135, 1.150), (.340, .135, 1.150))], 6), .012), f, edge=.9, var=.08, dec=[p.dec("darkkey", (s * .375, -.095, 1.175), (s * .5, -1, .35), .105, up=(0, 0, 1), lim=.45), p.dec("darkkey", (s * .375, .095, 1.175), (s * .5, 1, .35), .105, up=(0, 0, 1), lim=.45)])
        p.tube([(s * .330, 0, 1.235), (s * .405, 0, 1.305), (s * .400, .0, 1.390), (s * .350, 0, 1.440)], [.060, .046, .026, .003], f, seg=7, n=11, edge=.8, flat=True)
        ribbon(p, [(s * .285, -.150, 1.125), (s * .375, -.135, 1.070), (s * .450, 0, 1.100), (s * .375, .135, 1.070), (s * .285, .150, 1.125)], .024, g, th=.6, n=14)
        ribbon(p, [(s * .075, -.262, 1.120), (s * .155, -.215, 1.215), (s * .180, -.05, 1.285), (s * .180, .10, 1.265), (s * .130, .205, 1.140)], .036, g, th=.5, n=14, up=(1, 0, 0))
        for sy in (-1, 1): p.slab((s * .135, sy * .150 - .025, .835), (s * .55, sy, .1), [(-.090, .040), (.085, .040), (.070, -.060), (-.075, -.045)][:: 1], .030, f, bev=.008, edge=.8); ribbon(p, [(s * .055, sy * .200 - .030, .790), (s * .135, sy * .182 - .025, .780), (s * .205, sy * .085 - .02, .785)], .016, g, th=.7, n=8)
    gem2(p, (0, -.285, 1.140), (0, -1, .1), .074, *AMB)


# ================= Lon Gai =================
def mount_boar():
    p = PH("mount_boar", edge=.02); p.tex = 1024; p.u = .72; p.face = (0, -1.7, 1.35)
    F, FD, FL, OR, OD, IV = "#9a6840", "#5f3b25", "#c79a68", "#f0701a", "#a93a0e", "#f7e8c8"
    p.rig4((.46, -.62, .86, .10, .50, .18), (.46, .80, .84, -.10, .48, .18), [(0, 1.22, 1.30), (0, 1.42, 1.38), (0, 1.56, 1.40), (0, 1.66, 1.30)], (0, -.70, 1.26), (0, -1.00, 1.26), (0, -1.2, .98), (0, .80, 1.18), (0, -.5, 1.24))
    P0 = [(-1.05, 1.24, .52, .48, .50), (-.75, 1.24, .68, .60, .60), (-.15, 1.20, .70, .56, .58), (.45, 1.18, .69, .55, .56), (.95, 1.20, .60, .52, .50), (1.22, 1.22, .34, .32, .30)]
    fc = lambda c, n, s: mix(mix(FD, F, min(1, max(0, .75 + .5 * n.z))), FL, .55 if n.z > .55 and 0 else 0)
    p.on("Hips", "Spine", "Chest"); p.loft(P0, fc, seg=20, glow=NC)
    # chum long nguc, mong
    for y, L0 in ((.72, (-62, -36, -12, 12, 36, 62)), (.94, (-74, -48, -24, 0, 24, 48, 74)), (1.12, (-60, -30, 0, 30, 60))):
        for k in L0: c, n = p.on_l(P0, y, k); p.on("Hips"); p.fur(c, n, V((n.x * .15, 1, -.35)), .34, .30, "#a8744a", "#6d452b", lift=.03, rows=4, veins=False, th=.16)
    for i in range(7): a = (i - 3) * .42; p.on("Chest"); p.fur((math.sin(a) * .46, -1.02 - math.cos(a) * .10, .98), (math.sin(a), -1, 0), (math.sin(a) * .2, -.05, -1), .36, .30, F, FD, rows=4, veins=False, th=.22)
    p.on("Tail1", "Tail2"); p.horn([(0, 1.18, 1.32), (0, 1.36, 1.42), (0, 1.48, 1.44)], [.07, .06, .055], F, seg=7, n=5); p.on("Tail3")
    for a in range(5): b = a * 2 * pi / 5; p.fur((math.cos(b) * .05, 1.46 + math.sin(b) * .02, 1.44), (math.cos(b), math.sin(b), .3), (math.cos(b) * .18, .50, -.75), .50, .24, OR, OD, rows=4, veins=False, th=.3)
    # dau: to, mom vuong
    p.on("Chest", "Neck", "Head"); p.loft([(-.80, 1.26, .60, .54, .54), (-1.15, 1.28, .60, .56, .52)], fc, seg=16, glow=NC); p.on("Head"); p.den = 1.6
    p.loft([(-.95, 1.30, .56, .54, .50), (-1.25, 1.30, .66, .58, .54), (-1.52, 1.25, .60, .50, .48), (-1.74, 1.16, .44, .36, .36), (-1.92, 1.10, .33, .27, .27)], fc, seg=20, glow=NC)
    p.loft([(-1.88, 1.10, .29, .24, .24), (-1.96, 1.10, .355, .285, .28), (-2.07, 1.11, .345, .275, .27), (-2.11, 1.11, .26, .20, .19)], lambda c, n, s: mix("#b8665a", "#eda091", .5 + .5 * n.z), seg=18, pw=2.5)
    for s in (1, -1):
        p.ball((s * .125, -2.115, 1.11), (.058, .03, .085), "#5e2a2a", 9, 6)
        p.eye(s, (s * .355, -1.63, 1.42), .125, (s * .42, -1, .12), "#fff4e0", "#5a3216", ri=.80, look=(-s * .05, 0))
        p.slab((s * .335, -1.70, 1.560), (s * .30, -1, .55), [(-.20, .02), (.20, .10), (.20, -.02), (-.18, -.085)][:: 1] if s > 0 else [(.20, .02), (-.20, .10), (-.20, -.02), (.18, -.085)], .10, FD, bev=.02, edge=.2)  # long may xeo xuong, dang du
        p.horn([(s * .27, -1.78, .94), (s * .46, -1.90, .90), (s * .56, -1.98, 1.04), (s * .53, -2.02, 1.24), (s * .44, -2.02, 1.40)], [.09, .115, .10, .065, .008], lambda c, n, t: mix("#d2a566", IV, min(1, .2 + t[0] * 2)), seg=12, n=16)
        p.fur((s * .44, -1.18, 1.66), (s * .45, -1, .25), (s * 1.0, .05, .75), .60, .46, F, FD, rows=5, veins=False, th=.18); p.fur((s * .475, -1.245, 1.70), (s * .45, -1, .25), (s * 1.0, .05, .75), .43, .27, "#8f4a46", "#5a2c2c", rows=5, veins=False, th=.10)
        c = V((s * .610, -1.36, 1.19)); n = V((s, -.42, .05))
        for w, col, h in ((.170, IV, .015), (.115, "#c08a5a", .024), (.058, IV, .034)): p.slab(c + n.normalized() * h, n, [(0, -w), (w, 0), (0, w), (-w, 0)], .03, col, bev=0, edge=0)
        for i, (z, y) in enumerate(((.92, -1.50), (.84, -1.32), (.80, -1.12))): p.fur((s * .46, y, z + .06), (s, -.2, -.1), (s * .1, .25, -1), .30, .28, F, FD, rows=4, veins=False, th=.2)  # rau quai non
    for x in (-.13, 0, .13): p.fur((x, -1.72, .86), (0, -1, 0), (x * .6, -.1, -1), .36 - abs(x) * .8, .20, OR, OD, rows=4, veins=False, th=.3)
    # bom la: tung phien to, nga ra sau
    lf = dict(rows=5, veins=False, th=.24, sharp=.03, var=.06)
    for y, z, L_, X, lift in ((-1.66, 1.62, .52, (0,), .10), (-1.48, 1.76, .62, (-.20, .20), .10), (-1.36, 1.82, .78, (0,), .12), (-1.20, 1.78, .74, (-.34, -.14, .14, .34), .10), (-1.00, 1.80, .82, (-.24, 0, .24), .10), (-.82, 1.72, .76, (-.42, -.15, .15, .42), .08), (-.66, 1.70, .62, (-.27, 0, .27), .06)):
        for x in X: p.fur((x, y, z - x * x * 1.3), (x * 1.6, -.55, 1), (x * 1.15, .62, .88 - abs(x) * .7), L_ * (1 - abs(x) * .35), .34, OR, OD, lift=lift, **lf)
    p.on("Neck", "Chest")
    for s in (1, -1):  # vien bom om hai ben co
        for y, r0, m in ((-1.02, .60, 5), (-.82, .66, 5)):
            for i in range(m): a = math.radians(38 + i * 25 + (12 if y > -1 else 0)); d = V((s * math.sin(a), 0, math.cos(a))); p.fur(V((0, y, 1.24)) + V((d.x * r0 * 1.02, 0, d.z * r0 * .92)), d + V((0, -.5, 0)), V((d.x * .45, .95, d.z * .30 - .18)), .46, .28, OR, OD, **lf)
    p.on("Jaw"); p.loft([(-1.2, .92, .36, .10, .14), (-1.6, .89, .30, .08, .11), (-1.84, .90, .20, .06, .07)], FL, seg=10, glow=NC); p.den = 1
    for n, (h, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low"); p.loft([(.16, a.y, .185, .20, .20, a.x), (.36, a.y, .20, .22, .22, a.x), (.62, a.y, .27, .31, .31, a.x), (.98, a.y, .25, .32, .32, a.x * .92)], fc, seg=13, axis="z", glow=NC); p.on(n + "_Low")
        for i in range(6): b = i * pi / 3; p.fur((a.x + math.cos(b) * .17, a.y + math.sin(b) * .18, .40), (math.cos(b), math.sin(b), 0), (math.cos(b) * .12, math.sin(b) * .12, -1), .22, .20, F, FD, rows=3, veins=False, th=.2)
        p.on(n + "_Foot")
        for s in (1, -1): p.H([(a.x + s * .02 + dx * s, a.y + dy, z) for dx, dy, z in ((0, -.27, 0), (.17, -.25, 0), (.20, .11, 0), (0, .15, 0), (.01, -.19, .22), (.15, -.15, .23), (.17, .11, .23), (0, .13, .23))], "#4f3634", bev=.02, edge=.5)
    # yen: tham teal hai ben, nem da do, vanh xuong lon phia sau, hai sung xuong phia truoc
    p.on("Spine"); y0 = .30; top = p.on_l(P0, y0, 0)[0].z
    A = list(range(-84, 85, 12)); q = [p.on_l(P0, y0, k) for k in A]; p.flap([c + n * .04 for c, n in q], [n for c, n in q], .74, L3, L2, prof=[1, 1, 1, 1, 1], th=.03)
    p.loft([(y0 - .40, top + .05, .20, .10, .10), (y0 - .30, top + .05, .28, .10, .10), (y0, top + .03, .33, .07, .10), (y0 + .28, top + .05, .31, .13, .10), (y0 + .38, top + .08, .22, .16, .10)], lambda c, n, s: mix("#4e2a30", "#8c5058", .5 + .5 * n.z), seg=14, glow=NC)
    p.tube([(math.cos(a) * .36, y0 + .44, top - .06 + math.sin(a) * .40) for a in [pi * i / 8 for i in range(9)]], [.075, .095, .105, .11, .115, .11, .105, .095, .075], lambda q, m, t: mix("#cfa468", IV, min(1, max(0, .5 + .7 * m.z))), seg=10, n=18, edge=0)
    for s in (1, -1):
        p.ball((s * .38, y0 + .44, top - .10), (.105, .10, .10), IV, 10, 7); p.horn([(s * .30, y0 - .40, top - .04), (s * .36, y0 - .46, top + .14), (s * .24, y0 - .50, top + .24)], [.085, .08, .05], IV, seg=9, n=8)
        c, n = p.on_l(P0, y0, s * 52); c2, n2 = p.on_l(P0, y0, s * 78); m = (n + n2).normalized(); u = (c - c2).normalized(); o = c + n * .10
        p.slab(o - u * .26 + m * .0, m, [(-.36, .26), (.36, .26), (.33, -.20), (0, -.44), (-.33, -.20)], .06, IV, up=tuple(u), bev=.015, edge=.4); p.slab(o - u * .255 + m * .035, m, [(-.30, .22), (.30, .22), (.275, -.165), (0, -.365), (-.275, -.165)], .05, zz(TEALD, "#1f9488"), up=tuple(u), bev=.008, edge=.2)
        for w, col, h in ((.150, IV, .062), (.100, "#1c867b", .070), (.050, IV, .078)): p.slab(o - u * .27 + m * h, m, [(0, -w), (w, 0), (0, w), (-w, 0)], .02, col, up=tuple(u), bev=0, edge=0)
        p.rope([p.on_l(P0, y0 + dy, s * 47)[0] + p.on_l(P0, y0 + dy, s * 47)[1] * .13 for dy in (-.42, -.2, 0, .2, .42)], .055, n=16, seg=7)
        for dy, zz_ in ((-.44, 0), (.44, 0)): c, n = p.on_l(P0, y0 + dy, s * 60); p.ball(c + n * .11, (.09, .09, .085), IV, 9, 6); c, n = p.on_l(P0, y0 + dy, s * 76); p.rope([c + n * .10, c + n * .12 + V((0, 0, -.16))], .032, n=4); p.ball(c + n * .12 + V((0, 0, -.22)), (.075, .075, .075), IV, 9, 6)
    print("YEN", round((top + .12) * .58, 3), "tam y", y0 * .58)
    return MO.go(p, .58, drop=.5, headlow=8, tail=1.2)
ALL["mount_boar"] = mount_boar


# ================= Te Giac Con =================
def mount_rhino():
    p = PH("mount_rhino", edge=.02); p.tex = 1024; p.u = .72; p.face = (0, -1.6, 1.3)
    G, GD_, GL, IV, IVD, BL = "#857c8d", "#574e61", "#a89fb1", "#f3dfb4", "#c08f56", "#c9a573"
    p.rig4((.41, -.56, .84, .10, .46, .18), (.43, .66, .84, -.10, .46, .18), [(0, 1.02, 1.20), (0, 1.18, 1.24), (0, 1.30, 1.36), (0, 1.34, 1.52)], (0, -.70, 1.22), (0, -.98, 1.24), (0, -1.2, 1.00), (0, .66, 1.16), (0, -.45, 1.18))
    gc = lambda c, n, s: mix(mix(GD_, G, min(1, max(0, .80 + .55 * n.z))), GL, max(0, n.z - .45) * .55)
    body = lambda c, n, s: mix(gc(c, n, s), BL, min(1, max(0, (-n.z - .50) * 5)))
    P0 = [(-.98, 1.16, .46, .46, .44), (-.70, 1.16, .64, .60, .56), (-.10, 1.14, .70, .62, .60), (.45, 1.15, .70, .62, .60), (.82, 1.16, .60, .54, .52), (1.05, 1.16, .34, .32, .30)]
    p.on("Hips", "Spine", "Chest"); p.loft(P0, body, seg=22, glow=NC)
    for y in (-.50, -.30, -.12): p.tube([p.on_l(P0, y, k)[0] + p.on_l(P0, y, k)[1] * .004 for k in range(140, 221, 10)], .016, "#9c7a4e", seg=5)  # ngan bung
    p.on("Tail1", "Tail2", "Tail3"); p.horn([(0, .98, 1.16), (0, 1.16, 1.18), (0, 1.27, 1.30), (0, 1.29, 1.50)], [.13, .125, .10, .02], gc, seg=10, n=9)
    # dau tron, mom ngan
    p.on("Chest", "Neck", "Head"); p.loft([(-.62, 1.20, .56, .52, .50), (-1.02, 1.24, .56, .54, .48)], body, seg=20, glow=NC); p.on("Head"); p.den = 1.6
    HD = [(-.82, 1.27, .50, .48, .44), (-1.05, 1.29, .64, .57, .52), (-1.32, 1.24, .65, .53, .51), (-1.58, 1.13, .56, .41, .40), (-1.80, 1.06, .44, .30, .30), (-1.94, 1.04, .26, .17, .18)]
    p.loft(HD, gc, seg=24, glow=NC)
    # sung nga to cong len, vanh da quanh goc
    p.ball((0, -1.62, 1.36), (.31, .29, .13), G, 16, 7)
    p.horn([(0, -1.66, 1.30), (0, -1.76, 1.52), (0, -1.79, 1.78), (0, -1.70, 2.08)], [.250, .220, .145, .012], lambda c, n, t: mix(IVD, IV, min(1, .15 + t[0] * 2.2)), seg=16, n=14, up=(1, 0, 0))
    p.ball((0, -1.42, 1.72), (.105, .115, .085), IV, 10, 6)
    for s in (1, -1):
        for x, y, z, r in ((.21, -1.36, 1.70, .090), (.36, -1.20, 1.68, .070)): p.ball((s * x, y, z), (r, r * 1.1, r * .85), IV, 9, 6)
        p.ball((s * .13, -1.12, 1.84), (.13, .14, .09), GL, 9, 6)
        p.eye(s, (s * .515, -1.545, 1.27), .150, (s * .72, -1, .10), "#fff2dc", "#6a3c1c", ri=.80, look=(-s * .04, 0))
        p.ball((s * .20, -1.905, 1.12), (.085, .05, .070), GL, 9, 6); p.ball((s * .205, -1.945, 1.115), (.045, .025, .040), "#2e2638", 8, 5)
        p.tube([p.on_l(HD, y, s * k)[0] + p.on_l(HD, y, s * k)[1] * .006 for y, k in ((-1.90, 150), (-1.86, 134), (-1.78, 122), (-1.68, 113), (-1.58, 104), (-1.52, 97))], [.012, .018, .019, .019, .017, .010], "#332a40", seg=5, n=12)  # mieng cuoi
        # tai to, long hong
        q = Euler((math.radians(-10), math.radians(s * 24), math.radians(s * 14))).to_matrix(); e = V((s * .50, -1.02, 1.96))
        p.tube([(s * .36, -1.02, 1.66), (s * .44, -1.02, 1.80)], [.15, .15], G, seg=9, n=3); p.ball(e, (.195, .115, .305), G, 14, 9, M=q); p.ball(e + q @ V((0, -.060, -.015)), (.140, .075, .235), "#c4605c", 12, 8, M=q); p.ball(e + q @ V((0, -.100, -.055)), (.085, .050, .150), "#e08a7c", 10, 6, M=q)
    p.on("Jaw"); p.loft([(-1.05, .88, .38, .10, .14), (-1.45, .86, .38, .08, .12), (-1.72, .88, .28, .06, .09)], G, seg=12, glow=NC); p.den = 1
    # chan tru tron, mong nga, tam da o goi
    for n, (h, k, a, par) in p.legs.items():
        R = 1.0 if a.y < 0 else 1.12; o = 1 if a.x > 0 else -1
        p.on(par, n + "_Up", n + "_Low"); p.loft([(.03, a.y, .27, .28, .28, a.x), (.14, a.y, .285, .30, .30, a.x), (.34, a.y, .25, .27, .27, a.x), (.58, a.y, .275 * R, .31 * R, .31 * R, a.x), (.84, a.y, .29 * R, .35 * R, .35 * R, a.x * .98), (1.04, a.y, .22, .28, .28, a.x * .86)], gc, seg=16, axis="z", glow=NC)
        p.on(n + "_Low"); p.tube([(a.x + math.cos(b) * .262, a.y + math.sin(b) * .282, .33) for b in [i * pi / 8 for i in range(17)]], .024, "#6d6476", seg=5)
        if a.y < 0: p.slab((a.x + o * .235, a.y - .13, .60), (o, -.6, .1), [(.135 * math.cos(i * pi / 3), .135 * math.sin(i * pi / 3)) for i in range(6)], .09, GL, bev=.02, edge=.5)
        p.on(n + "_Foot")
        for i in (-1, 0, 1): p.ball((a.x + i * .155, a.y - .235 + abs(i) * .055, .075), (.092, .085, .085), IV, 9, 6, zmin=0)
    p.on("Hips")
    for s in (1, -1):  # xoan nga tren dui sau
        SP = [(.20, .02), (.20, .20), (-.20, .20), (-.20, -.20), (.10, -.20), (.10, .06), (-.07, .06), (-.07, -.06)]
        RX = lambda z: float(np.interp(z, (.34, .58, .84, 1.04), (.25, .308, .325, .22))); RY = lambda z: float(np.interp(z, (.34, .58, .84, 1.04), (.27, .347, .392, .28)))
        w = lambda u, v: V((s * (.43 + RX(.76 + v * .9) * max(0, 1 - abs(u * .95 / RY(.76 + v * .9)) ** 2.3) ** (1 / 2.3) + .004), .66 + u * .95, .76 + v * .9)); L_ = []
        for (a0, b0), (a1, b1) in zip(SP, SP[1:]): L_ += [w(a0 + (a1 - a0) * t / 4, b0 + (b1 - b0) * t / 4) for t in range(4)]
        p.tube(L_ + [w(*SP[-1])], .034, "#d9c6b4", seg=5)
    # day da quanh than, yen da, khuc xuong truoc sau
    LT = "#7a4229"; ring = lambda y, a0, a1, off, m=16, dy=0: [p.on_l(P0, y + dy * abs(math.sin(math.radians(a0 + (a1 - a0) * i / m))), a0 + (a1 - a0) * i / m)[0] + p.on_l(P0, y, a0 + (a1 - a0) * i / m)[1] * off for i in range(m + 1)]
    p.on("Spine"); y0 = .20; top = p.on_l(P0, y0, 0)[0].z
    for y, wd in ((-.44, .085), (.06, .10)):
        q = [p.on_l(P0, y, k) for k in range(-180, 181, 15)]; p.flap([c + n * .035 for c, n in q], [n for c, n in q], wd * 2, LT, L2, th=.045, prof=[1, 1, 1, 1, 1])
    p.on("Hips", "Spine"); p.tube([(s * x, y, z) for s, L0 in ((-1, 1), (1, -1)) for x, y, z in ((.73, .36, 1.34), (.70, .66, 1.24), (.50, .96, 1.10), (.16, 1.09, 1.02))[::L0]], .060, LT, seg=7, n=22); p.on("Spine")
    q = [p.on_l(P0, y0, k) for k in range(-52, 53, 8)]; p.flap([c + n * .05 for c, n in q], [n for c, n in q], .78, LT, L2, prof=[1, 1, 1, 1, 1], th=.06)
    p.loft([(y0 - .36, top + .06, .24, .11, .10), (y0 - .22, top + .06, .34, .10, .10), (y0 + .06, top + .05, .37, .08, .10), (y0 + .26, top + .06, .35, .13, .10), (y0 + .38, top + .08, .26, .18, .10)], lambda c, n, s: mix("#5e3022", "#9a5a3c", .5 + .5 * n.z), seg=16, glow=NC)
    bone = lambda q, m, t: mix("#cf9f60", IV, min(1, max(0, .45 + .7 * m.z)))
    for y, r, hi in ((y0 - .46, .072, .10), (y0 + .47, .100, .20)):
        p.tube([(math.sin(a) * .47, y, top - .20 + math.cos(a) * (.24 + hi)) for a in [math.radians(k) for k in range(-90, 91, 15)]], [r * (.85 + .3 * math.cos(math.radians(k))) for k in range(-90, 91, 15)], bone, seg=10, n=20, edge=0)
        for s in (1, -1):
            p.bind((s * .47, y, top - .20), (0, 0, 1), .085, k=3, t=.034, seg=6, n=10)
            p.horn([(s * .47, y, top - .22), (s * .60, y - .03, top - .33), (s * .66, y - .10, top - .50)], [.075, .085, .02], bone, seg=9, n=8)
    for s in (1, -1):
        p.rope([V((s * .60, y0 - .42, top - .30)), p.on_l(P0, y0 - .44, s * 68)[0] + p.on_l(P0, y0 - .44, s * 68)[1] * .10, p.on_l(P0, y0 - .40, s * 84)[0] + p.on_l(P0, y0 - .40, s * 84)[1] * .10], .040, n=8, seg=6)
        c, n = p.on_l(P0, y0 - .40, s * 90); p.horn([c + n * .10 + V((0, -.15, .05)), c + n * .13 + V((0, .0, -.04)), c + n * .11 + V((0, .17, .04))], [.02, .065, .055], bone, seg=9, n=8)
        c, n = p.on_l(P0, y0 + .05, s * 52); c2, n2 = p.on_l(P0, y0 + .05, s * 78); m = (n + n2).normalized(); u = (c - c2).normalized(); o = c + n * .11
        PL = [(-.33, .24), (.33, .24), (.31, -.25), (0, -.50), (-.31, -.25)]
        p.slab(o - u * .24, m, PL, .06, "#7fcbb0", up=tuple(u), bev=.015, edge=.4); p.slab(o - u * .235 + m * .035, m, [(x * .82, y * .82) for x, y in PL], .05, zz(TEALD, "#1f9488"), up=tuple(u), bev=.008, edge=.2)
        for w_, col, h in ((.165, "#bfe6cf", .062), (.115, "#1c867b", .070), (.055, "#bfe6cf", .078)): p.slab(o - u * .27 + m * h, m, [(0, -w_), (w_, 0), (0, w_), (-w_, 0)], .02, col, up=tuple(u), bev=0, edge=0)
        c, n = p.on_l(P0, .06, s * 112); p.gem(c + n * .085, n, .125, k=1.1)
        for y in (y0 + .42,): c, n = p.on_l(P0, y, s * 74); p.ball(c + n * .07, (.075, .075, .075), IV, 9, 6)
    print("YEN", round((top + .13) * .60, 3), "tam y", y0 * .60)
    return MO.go(p, .60, drop=.5, headlow=6, tail=1.0)
ALL["mount_rhino"] = mount_rhino
