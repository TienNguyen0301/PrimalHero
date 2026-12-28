# Pet Khi Nhat Da: sua tu pet_monkey cua pet_hd.py (doi mau, bo tui, them da tran + khoa xuong). Ban net dem giam luoi bang ph_pet_lo.py
from pet_hd import *
import pet_hd, props_pet
ALL = {}
DIR = "tools/v3/_hd"


def pet_stone_monkey():
    p = HD("pet_stone_monkey", ao=.10)
    eye_motif("em", iris="#d0691a", dark="#5a220a", gx=-.10, gy=.0, R=.70, lash=.17, pup=.50)
    fur, furd, skin, hand = "#8a5a3a", "#573420", "#ecc596", "#e6b98a"
    fd = [p.tex3("fur", .22)]
    p.face_c, p.face_s = V((0, -.25, .53)), .58
    p.bone("Root", "", (0, 0, 0), (0, 0, .15), False)
    p.bone("Body", "Root", (0, .16, .25), (0, -.06, .32)); p.bone("Head", "Body", (0, -.12, .40), (0, -.18, .60))
    J = {}
    for s, q in SIDES:
        a, b, c = V((s * .118, -.085, .325)), V((s * .172, -.100, .205)), V((s * .178, -.130, .055))
        p.bone("Arm" + q, "Body", a, b); p.bone("Fore" + q, "Arm" + q, b, c)
        h, k, f = V((s * .085, .170, .235)), V((s * .172, .130, .175)), V((s * .180, .175, .055))
        p.bone("Leg" + q, "Root", h, k); p.bone("Shin" + q, "Leg" + q, k, f); p.bone("Foot" + q, "Shin" + q, f, f + V((0, -.09, -.02)))
    fc = lambda c, n, s: mix(furd, fur, clamp(.45 + n.z * .35 + c.z * .5))
    # than + tay + chan lien khoi; tay khong keo theo giua nguc (giuo tay nguc khong bi lom)
    p.wfix = lambda n, q: sm(.055, .125, abs(q[0])) if n[:3] in ("Arm", "For") else 1
    f = Sdf((-.31, -.30, -.01), (.31, .36, .56), .0055)
    f.ell((0, .165, .245), (.112, .118, .112)).ell((0, .04, .275), (.103, .15, .098), .04).ell((0, -.085, .315), (.122, .108, .118), .04).tube([(0, -.09, .36), (0, -.15, .44)], [.10, .085], .03)
    f.tube([(.095, -.080, .345), (.150, -.092, .270), (.175, -.105, .190), (.177, -.118, .125)], [.066, .064, .060, .054], .03, both=True)
    f.tube([(.080, .175, .235), (.150, .140, .200), (.172, .140, .150), (.176, .165, .085)], [.092, .084, .066, .050], .035, both=True)
    p.on("Body", "ArmL", "ForeL", "ArmR", "ForeR", "LegL", "ShinL", "LegR", "ShinR")
    def bc(c, n, s):
        m = sm(.0, .05, .068 - .35 * max(0, .33 - c.z) - abs(c.x)) * sm(.0, .4, -n.y) * sm(.17, .21, c.z) * (c.y < -.05)
        return mix(fc(c, n, s), "#e0b98a", m)
    p.body(f, bc, 4200, dec=fd)
    # ban tay
    f = Sdf((-.30, -.30, -.01), (.30, .0, .22), .004)
    f.tube([(.177, -.112, .165), (.178, -.128, .055)], [.044, .054], both=True)
    p.paw(f, (.180, -.145, .042), (.064, .060, .044), 4, .0335, (.0225, .037, .029), .056)
    f.ell((.112, -.140, .026), (.021, .036, .024), .006, both=True, e=(0, 0, -20))
    for i in range(4): f.ell((.180 + (i - 1.5) * .0325, -.172, .054), (.017, .024, .018), .010, both=True)
    hc = lambda c, n, s: mix(hand, "#f5d0a4", clamp(c.z * 8 - .25))
    p.on("ForeL", "ForeR"); p.body(f, hc, 3200, it=1)
    # ban chan
    f = Sdf((-.30, .0, -.01), (.30, .32, .16), .004)
    f.tube([(.176, .165, .12), (.180, .175, .05)], [.042, .050], both=True)
    p.paw(f, (.182, .150, .040), (.056, .080, .042), 4, .0300, (.0205, .034, .026), .078)
    f.ell((.182, .215, .030), (.040, .036, .030), both=True)
    p.on("FootL", "FootR"); p.body(f, hc, 2600, it=1)
    # vien long co tay, co chan
    for s, q in SIDES:
        for bone, c, r, L, z0, m in (("Fore" + q, V((s * .177, -.112, .150)), .050, .100, .052, 9), ("Shin" + q, V((s * .175, .158, .110)), .044, .070, .036, 8)):
            p.on(bone)
            for i in range(m):
                a = 2 * pi * (i + .3) / m; d = V((cos(a), sin(a) * 1.0, 0)); o = c + d * r * .80
                g = 1 + .28 * (i % 2)
                p.hair([o + V((0, 0, z0)), o + d * .018 + V((0, 0, z0 * .2)), o + d * .026 + V((0, 0, -L * .32 * g)), o + d * .030 + V((0, 0, -L * .72 * g))], .0275, "#9a6844", furd, up=d, seg=12, n=9, ridge=3, fk=.45, prof=(.8, 1, .75, .03), dec=())
    # duoi cuon
    T = [(0, .22, .26), (-.10, .285, .225), (-.225, .300, .235), (-.330, .285, .300), (-.388, .262, .390), (-.380, .245, .475), (-.315, .235, .528), (-.240, .228, .500), (-.222, .222, .432), (-.262, .218, .400)]
    p.bone("Tail1", "Body", T[0], T[2]); p.bone("Tail2", "Tail1", T[2], T[4]); p.bone("Tail3", "Tail2", T[4], T[6]); p.on("Tail1", "Tail2", "Tail3")
    def tk(c, n, s):
        u = (s[0] - .40) / .50; v = (s[1] - .75) / .40 + .5 if s[1] > .5 else (.25 - s[1]) / .40 + .5
        return (u, v) if -.3 < v < 1.3 and -.1 < u < 1.1 else None
    p.tube(T, [.046, .050, .055, .061, .066, .068, .064, .056, .044, .028], fc, seg=24, n=52, up=(0, 1, 0), edge=0, var=0, dec=fd + [("tailk", tk)])
    p.ball(T[-1], .028, fur, 2)
    # dau: so long + mat da
    p.on("Head")
    f = Sdf((-.24, -.36, .34), (.24, .04, .76), .005)
    f.ell((0, -.165, .560), (.168, .150, .152)).ell((.112, -.190, .480), (.068, .080, .074), both=True).ell((.136, -.240, .462), (.032, .042, .052), .02, both=True)
    p.body(f, fc, 1800, dec=fd)
    p.k = 1.5
    f = Sdf((-.21, -.44, .36), (.21, -.05, .74), .0036)
    f.ell((0, -.235, .590), (.128, .094, .092)).ell((.066, -.238, .592), (.078, .090, .078), .03, both=True).ell((0, -.272, .466), (.118, .108, .066), .035).ell((.086, -.256, .490), (.070, .084, .062), .03, both=True).ell((0, -.285, .432), (.070, .070, .036), .03)
    f.ell((.068, -.350, .580), (.048, .018, .050), .02, sub=True, both=True)   # hoc mat
    f.ell((0, -.362, .532), (.030, .024, .017), .014).ell((.0185, -.366, .528), (.014, .016, .0125), .008, both=True)   # mui
    f.ell((.0145, -.384, .525), (.0048, .009, .0038), .003, sub=True, both=True)
    f.ell((.096, -.322, .504), (.040, .032, .030), .025, both=True)
    def face(c, n, s):
        k = mix(skin, "#e09a62", clamp(.10 - n.z * .45))
        return mix(k, "#ee8f62", .85 * sm(.034, .016, math.hypot(c.x * .8, c.z - .530)) * (c.y < -.352))
    t = p.body(f, face, 4600, it=1, dec=[sym(p.dec("whisk", (.122, -.31, .500), (.62, -.80, .05), .084, lim=.3)), sym(p.dec("blush", (.098, -.33, .490), (.45, -.9, 0), .085, lim=.3))])
    p.k = 1
    p.eyes2(t, .070, .586, .0500, .0550, "em", "#dc9a64", front=.55, bulge=.012, tilt=.06, rim=.12)
    p.smile(t, .480, .082, "mouth_t", up=.34, top=.06, dep=.95, lip="#c97f50", lr=.0052)
    p.brow(t, .074, .652, .050, .0190, .008, "#3a1a12", bend=.24)
    # tai
    for s, q in SIDES:
        c = V((s * .216, -.160, .512)); p.bone("Ear" + q, "Head", c - V((s * .055, 0, 0)), c + V((s * .03, 0, .01))); p.on("Ear" + q)
        f = Sdf([c[i] - .10 for i in range(3)], [c[i] + .10 for i in range(3)], .0036); e = (0, 0, s * 16)
        fr = V((s * sin(math.radians(16)), -cos(math.radians(16)), 0))
        f.ell(c, (.064, .026, .071), .01, e=e).ell(c - V((s * .05, 0, .012)), (.045, .024, .045), .02, e=e)
        o = c + fr * .030 + V((s * .002, 0, .002)); f.ell(o, (.046, .026, .052), .012, e=e, sub=True).ell(c - V((s * .026, 0, .010)) + fr * .010, (.022, .012, .028), .014, e=e)
        p.body(f, lambda c_, n, s_, o=o, s=s: mix("#eca674", "#c86f44", sm(.95, .55, math.hypot((c_.x - o.x) / .046, (c_.z - o.z) / .052)) * sm(-.2, .3, -n.y)), 1100, it=1)
    # toc
    p.on("Head"); H = V((0, -.160, .562)); R = V((.170, .152, .152))
    S = lambda az, el, k=1.0: H + V((cos(math.radians(el)) * cos(math.radians(az)) * R.x, cos(math.radians(el)) * sin(math.radians(az)) * R.y, sin(math.radians(el)) * R.z)) * k
    A, B = "#9c6a44", "#5c3823"
    F4 = (.50, 1, .98, .70, .03)
    # truoc: 1 ngon lua lon + cac lon xoe, chan toc o vien tran
    p.hair([(0.020, -0.270, 0.728), (-0.050, -0.271, 0.748), (-0.130, -0.250, 0.776), (-0.168, -0.218, 0.834), (-0.140, -0.196, 0.894), (-0.070, -0.191, 0.926)], .082, A, B, up=(0.100, -0.978, 0.284), seg=24, n=30, ridge=6, fk=.66, prof=(.30, .78, 1, .84, .44, .02))
    p.hair([(0.002, -0.264, 0.726), (0.040, -0.258, 0.776), (0.020, -0.220, 0.819), (-0.050, -0.171, 0.837)], .066, A, B, up=(.2, -1, .4), seg=24, n=20, ridge=6, fk=.75, prof=(.28, .95, 1, .4))
    p.hair([(0.034, -0.258, 0.728), (0.078, -0.237, 0.780), (0.094, -0.201, 0.822), (0.066, -0.171, 0.878)], .050, A, B, up=(.4, -1, .3), prof=F4)
    p.hair([(0.066, -0.248, 0.724), (0.126, -0.220, 0.757), (0.172, -0.187, 0.776), (0.166, -0.171, 0.830)], .046, A, B, up=(.6, -1, .3), prof=F4)
    p.hair([(0.104, -0.228, 0.698), (0.162, -0.198, 0.716), (0.208, -0.168, 0.728), (0.214, -0.156, 0.773)], .042, A, B, up=(.8, -1, .2), prof=F4)
    p.hair([(.146, -.225, .640), (.178, -.205, .600), (.176, -.200, .548), (.156, -.215, .500)], .034, A, B, up=(1, -.8, 0), prof=(.6, 1, .8, .05))
    p.hair([(-0.040, -0.264, 0.724), (-0.126, -0.240, 0.726), (-0.215, -0.193, 0.726), (-0.284, -0.162, 0.780)], .056, A, B, up=(-.3, -1, .2), n=22, prof=F4)
    p.hair([(-0.104, -0.233, 0.694), (-.172, -.225, .636), (-.232, -.190, .620), (-.290, -.165, .652)], .050, A, B, up=(-.6, -1, .1), prof=F4)
    p.hair([(-.146, -.225, .640), (-.180, -.205, .596), (-.178, -.200, .545), (-.156, -.215, .500)], .034, A, B, up=(-1, -.8, 0), prof=(.6, 1, .8, .05))
    # dinh dau + gay: lon to toa tu gay len nhu bup sen
    p.hair([S(-72, 58, .98), S(-60, 82, 1.10), S(90, 62, 1.16), S(90, 28, 1.12)], .100, A, B, up=(0, .2, 1), seg=24, ridge=6, fk=.55, prof=(.7, 1, 1, .5))
    nape = S(90, -42, 1.0)
    for (a1, e1, k1), (a2, e2, k2), (a3, e3, k3), r in (
            ((72, 10, 1.08), (52, 45, 1.22), (30, 62, 1.62), .078), ((112, 8, 1.09), (134, 40, 1.22), (158, 48, 1.62), .078),
            ((58, -6, 1.07), (28, 22, 1.20), (8, 34, 1.62), .070), ((122, -8, 1.07), (152, 18, 1.20), (172, 26, 1.62), .070),
            ((60, -26, 1.05), (30, -8, 1.17), (4, 4, 1.52), .058), ((120, -26, 1.05), (150, -8, 1.17), (176, 2, 1.52), .058)):
        P = [nape, S(a1, e1, k1), S(a2, e2, k2), S(a3, e3, k3)]
        p.hair(P, r, A, B, up=(P[1] - H) + (P[2] - H), seg=20, n=22, fk=.55, prof=(.30, .92, 1, .03))
    p.hair([nape - V((0, 0, .01)), S(92, -5, 1.10), S(92, 26, 1.24), S(100, 52, 1.38)], .072, A, B, up=(0, 1, .2), fk=.6, prof=(.25, .9, 1, .04))
    for s in (1, -1): p.hair([S(90 - s * 14, -30, 1.04), S(90 - s * 34, -38, 1.10), S(90 - s * 52, -42, 1.14), S(90 - s * 70, -34, 1.24)], .042, A, B, up=(s * .5, 1, -.3), prof=(.5, 1, .8, .03))
    p.warp(("Head", "Mouth", "Smile", "LidL", "LidR", "EarL", "EarR"), (0, -.14, .42), 1.10); p.sunk = [(a, b * 1.10) for a, b in p.sunk]
    # khan co
    p.bone("Scarf", "Body", (0, -.13, .42), (0, -.24, .36)); p.on("Scarf")
    ca, cb = "#37a288", "#14685a"
    ring = lambda rx, ry, z, dz, yy=0: [(cos(a) * rx, -.135 + yy + sin(a) * ry, z + dz * sin(a)) for a in np.linspace(0, 2 * pi, 16, endpoint=False)]
    p.cloth(ring(.128, .118, .398, .040), .036, ca, cb); p.cloth(ring(.120, .108, .430, .030, .004), .029, ca, cb)
    n = V((.10, -1, .12)).normalized(); c = V((.052, -.262, .385))
    p.feather(c + V((-.01, .0, .030)), (.10, -.10, -1), n, .205, .150, .012, ca, cb, cur=-6, fold=.05, prof=[(0, .62), (.15, .86), (.32, 1), (.55, .84), (.78, .50), (.93, .20), (1, .04)], dec=None)
    s_ = len(p.F); MOTIF["skey"] = lambda: stroke([rot(KEY, 45, .74)], .055, "#c9f2d6")
    P = [c + V((.012, -.0195, -.082)) + V((x, 0, z)) for x, z in ((0, -.052), (.052, 0), (0, .052), (-.052, 0))]
    p.k = 1.8
    bm = bmesh.new(); vs = [bm.verts.new(q + n * .001) for q in P]; bm.faces.new(vs); bm.normal_update()
    if bm.faces[:] and list(bm.faces)[0].normal.y > 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
    p.put(bm, "#1d7f6c", edge=0, var=0, flat=False, dec=[p.dec("skey", c + V((.012, -.02, -.082)), n, .098, lim=.2)]); p.k = 1
    k = V((.062, -.002, .425)); p.bone("Knot", "Scarf", k, k + V((.03, .04, -.10)))
    f = Sdf([k[i] - .08 for i in range(3)], [k[i] + .08 for i in range(3)], .004); f.ell(k + V((0, .012, 0)), (.040, .030, .034)).tube([k + V((-.045, .0, .012)), k + V((.0, .036, .004)), k + V((.045, .0, -.012))], .017, .006)
    p.body(f, lambda c_, n_, s: mix(cb, ca, clamp(.5 + n_.z * .5)), 500)
    p.on("Knot")
    for d, L, W in ((V((.75, .35, -.62)), .175, .085), (V((.10, .42, -1)), .185, .090)):
        p.feather(k + V((0, .020, -.012)), d, (.1, 1, .25), L, W, .009, ca, cb, cur=14, fold=.10, prof=[(0, .32), (.2, .70), (.5, 1), (.75, .92), (.92, .45), (1, .06)], dec=None)
    # xuong tui giu lai (clip mau co khoa) nhung khong co hinh; concept Khi Nhat Da khong deo tui
    B_ = V((-.225, .010, .215)); p.bone("Bag", "Body", B_ + V((.03, 0, .09)), B_ - V((0, 0, .08)))
    # vien da trang tren tran
    p.on("Head"); p.k = 1.4
    p.ball((0, -.330, .735), (.040, .028, .036), lambda c, n, s: mix("#b9b2aa", "#f4efe6", clamp(.5 + .5 * n.z)), 3)
    # khoa xuong cai khan
    p.on("Scarf"); p.k = 1.4
    p.tube([(-.030, -.285, .425), (.075, -.285, .408)], .013, "#f0dfb8", seg=10, n=6, edge=0, var=.02)
    for x, z in ((-.034, .438), (-.036, .414), (.079, .420), (.081, .396)): p.ball((x, -.285, z), .018, "#f7ead0", 2)
    p.k = 1
    return p


def _mk():
    p = pet_stone_monkey(); props_pet.clip_monkey(p); return p


ALL["pet_stone_monkey"] = _mk
