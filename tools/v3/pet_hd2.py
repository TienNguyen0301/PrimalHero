# 23/12/2026: than lan tro, chim gio, mam pha le ban net cao (bo nan: pet_hd.py)
from pet_hd import *
from pet_hd import HD, Sdf, hd, sm, clamp, V, SIDES, HDS, m_rockd, stroke2
from pet_hd import _ss, _xy


def frame4(p, c, k, dep, col, dec=(), y=(.022, -.010), bev=.004):
    # khung thoi 4 thanh, mat truoc -Y
    D4 = [(0, -1), (1, 0), (0, 1), (-1, 0)]
    for i in range(4):
        a, b = np.array(D4[i]), np.array(D4[(i + 1) % 4])
        P = [c + V((q[0], 0, q[1])) * k + V((0, y_, 0)) for q in (a, b, a * .56, b * .56) for y_ in (y[0], y[1])] + [c + V((q[0], 0, q[1])) * k + V((0, y[1] - dep, 0)) for q in (a * .90, b * .90, a * .68, b * .68)]
        p.put(p.bevel(p.hull(P, 4), bev, seg=2), col, edge=.6, var=.04, dec=dec)


# ================= than lan tro =================
@hd
def pet_ash_lizard():
    p = HD("pet_ash_lizard", ao=.11)
    eye_motif("ea", iris="#f7ac12", dark="#8a3c06", gx=-.10, gy=.03, R=.76, lash=.17, pup=.54)
    org, org2, bel, lava = "#ee7a30", "#c65420", "#f2d3a2", "#5d4042"
    MOTIF["paint_or"] = lambda: stroke([HOOK], .088, "#f8cfa6")
    rk = lambda: [p.tex3("rockl", .22)]
    MOTIF["rockl"] = lambda: m_rockd(col="#2c1a1c", lite="#b08078"); REPEAT.add("rockl"); REPEAT.add("rocks"); MOTIF["rocks"] = MOTIF["rockt"]
    p.face_c, p.face_s = V((0, -.35, .50)), .56
    p.bone("Root", "", (0, 0, 0), (0, 0, .15), False)
    p.bone("Body", "Root", (0, .20, .24), (0, -.06, .26)); p.bone("Head", "Body", (0, -.15, .34), (0, -.33, .48))
    p.bone("Tail1", "Body", (0, .28, .25), (0, .36, .25)); p.bone("Tail2", "Tail1", (0, .36, .25), (0, .43, .31)); p.bone("Flame", "Tail2", (0, .43, .31), (0, .55, .50))
    sp = dict(ArmL=(.175, -.105), ArmR=(-.175, -.105), LegL=(.178, .220), LegR=(-.178, .220))
    for n, (x, y) in sp.items():
        p.bone(n, "Root", (x * .78, y, .23), (x, y, .07)); p.bone(n + "F", n, (x, y, .07), (x, y - .07, .02))
    f = Sdf((-.31, -.36, -.01), (.31, .48, .46), .005)
    f.ell((0, .115, .235), (.140, .195, .118)).ell((0, -.045, .250), (.140, .125, .128), .05).tube([(0, -.09, .29), (0, -.20, .38)], [.118, .112], .04)
    for y0 in (-.105, .220):
        f.tube([(.105, y0, .255), (.165, y0, .185), (.176, y0, .110), (.178, y0, .06)], [.088, .082, .070, .066], .03, both=True).ell((.179, y0 - .018, .036), (.082, .090, .044), .015, both=True)
    f.tube([(0, .24, .245), (0, .36, .250), (0, .44, .320)], [.095, .060, .034], .03)
    def bc(c, n, s):
        k = mix(org2, org, clamp(.45 + n.z * .35 + c.z * .5))
        b = sm(.02, -.02, abs(c.x) - .105 + .25 * max(0, c.y + .02)) * (sm(.1, .5, -n.y) if c.z > .17 else sm(.1, .6, max(-n.y, -n.z)))
        k = mix(k, bel, b * (c.y < .30) * sm(.09, .12, c.z))
        return mix(lava, k, sm(.098, .112, c.z)) if abs(c.x) > .085 else k
    p.on("Body", "Tail1", "Tail2", "ArmL", "ArmLF", "ArmR", "ArmRF", "LegL", "LegLF", "LegR", "LegRF")
    MOTIF["dots"] = lambda: sum_spots()
    p.body(f, bc, 6500, it=1, dec=[sym(p.dec("dots", (.20, -.17, .205), (.75, -.6, .25), .13, lim=.3)), sym(p.dec("dots", (.215, .24, .20), (1, .2, .25), .13, lim=.3))])
    for n, (x, y) in sp.items():
        p.on(n + "F")
        f = Sdf((x - .13, y - .16, -.01), (x + .13, y + .02, .10), .0035)
        for i in range(3): f.ell((x + (i - 1) * .054, y - .088 + abs(i - 1) * .014, .034), (.0295, .038, .034), .004)
        p.body(f, lambda c, n_, s: mix("#d9642a", "#ff9a55", clamp(.45 + n_.z * .55)), 700, it=1)
        p.on(n)
        p.lathe([(.058, .100), (.084, .096), (.094, .103), (.0955, .122), (.0935, .128), (.0935, .150), (.092, .163), (.083, .170), (.058, .166)], mix("sand", "cream", .45), seg=20, c=(x, y), edge=0, var=.03, dec=[p.dec("sq", (x, y - .09, .137), (0, -1, 0), .060, lim=.55), p.tex3("rocks", .2)])
    # dau: ma phinh, mom rong
    p.on("Head"); p.k = 1.5; H = V((0, -.300, .480))
    f = Sdf((-.27, -.56, .28), (.27, -.06, .70), .0044)
    f.ell(H + V((0, .02, .035)), (.180, .165, .130)).ell(H + V((.115, -.035, -.045)), (.105, .125, .088), .04, both=True).ell(H + V((0, -.105, -.010)), (.150, .115, .066), .05).ell(H + V((0, -.080, -.072)), (.150, .125, .064), .04)
    f.ell(H + V((.118, -.080, .052)), (.080, .075, .078), .03, both=True).tube([(0, -.14, .34), (0, -.25, .40)], [.115, .12], .04)
    f.ell(H + V((.142, -.172, .048)), (.050, .030, .054), .02, sub=True, both=True)
    f.ell(H + V((.030, -.214, .032)), (.0085, .012, .0055), .004, sub=True, both=True, e=(0, 30, 0))
    MZ = .432
    def hc(c, n, s):
        x = abs(c.x); zb = MZ + (.30 * x if x < .12 else .036 - 1.1 * (x - .12))
        k = mix(org2, org, clamp(.55 + n.z * .45))
        return mix(k, mix(bel, "#d9ae78", clamp(-n.z * .7)), sm(.006, -.006, c.z - zb) * (c.y < -.10))
    t = p.body(f, hc, 6500, it=1, dec=[sym(p.dec("paint_or", H + V((.190, -.085, -.030)), (.86, -.52, -.05), .100, lim=.35))])
    p.k = 1
    p.eyes2(t, .128, .528, .062, .066, "ea", "#c9561f", front=.36, bulge=.014, tilt=.10, rho=eye_shape(.16, .08), rim=.17, rimc="#5a2413")
    p.smile(t, MZ, .118, "mouth_w", up=.30, top=.03, dep=.72, lip="#b04c1e", line="#6a2410", lr=.0055, hide=.045)
    for s in (1, -1):   # go may day
        P = [(t.ray_cast(V((s * x, -2, z)), V((0, 1, 0)))[0] or V((s * x, -.33, z))) + V((0, .002, 0)) for x, z in ((.060, .552), (.088, .592), (.128, .607), (.170, .590))]
        p.tube(P + [P[-1] + V((s * .020, .035, -.022))], [.010, .020, .022, .018, .006], "#c9561f", seg=10, n=14, up=(0, -1, 0), edge=0, var=0)
    # vay da bazan kieu ngoc cat
    g = random.Random(5)
    def scale(c, d, up, L, W, T, dec=(), bev=.007, col=lava):
        d = V(d).normalized(); up = V(up); up = (up - d * up.dot(d)).normalized(); r = d.cross(up); c = V(c)
        P = [c + d * L * a + r * W * b + up * T * k for a, b, k in ((-.05, -.26, 0), (-.05, .26, 0), (.32, -.50, .05), (.32, .50, .05), (.62, -.44, .10), (.62, .44, .10), (.86, -.20, .12), (.86, .20, .12), (1, 0, .10), (.02, 0, .70), (.40, 0, 1.05), (.72, 0, .85), (.45, -.24, .74), (.45, .24, .74), (.4, 0, -.5))]
        p.put(p.bevel(p.hull(P, 4), bev, seg=2), mix(col, "#7d5652", g.random() * .55), edge=.55, var=.08, dec=list(dec) + rk())
    C = V((0, -.235, .545))
    for a, L, W, T, y, dy in ((0, .215, .170, .070, .015, .10), (48, .195, .160, .066, .015, .16), (-48, .195, .160, .066, .015, .16), (88, .185, .150, .062, .040, .22), (-88, .185, .150, .062, .040, .22), (122, .150, .120, .052, .055, .30), (-122, .150, .120, .052, .055, .30)):
        A = math.radians(a); d = V((sin(A), dy, cos(A))); o = C + V((sin(A) * .095, y, cos(A) * .058))
        scale(o, d, (sin(A) * .35, -.75, .55 + cos(A) * .2), L * 1.04, W * 1.24, T * 1.10)
    for a, L, W, T, r_, y, dy in ((24, .175, .165, .062, .070, .085, .62), (-24, .175, .165, .062, .070, .085, .62), (72, .170, .165, .062, .090, .095, .62), (-72, .170, .165, .062, .090, .095, .62), (112, .160, .150, .056, .090, .100, .62), (-112, .160, .150, .056, .090, .100, .62)):
        A = math.radians(a); scale(C + V((sin(A) * r_, y, cos(A) * r_ - .01)), (sin(A), dy, cos(A)), (sin(A) * .4, .55, .75), L * 1.04, W * 1.24, T * 1.10)
    # tam tran chu V + tam gay
    q = V((0, -.405, .640)); n = V((0, -.62, .78)).normalized()
    MOTIF["vee_glow"] = lambda: stroke([[(.10, .80), (.5, .30), (.90, .80)]], .075, "#ffb41c")
    P = [V(v) for v in ((0, -.490, .562), (.060, -.468, .604), (.128, -.405, .640), (.135, -.340, .668), (.060, -.350, .700), (0, -.335, .712))]; P += [V((-v.x, v.y, v.z)) for v in P[1:5]]
    P = P + [v - n * .05 for v in P] + [V((0, -.465, .612)) + n * .018, V((0, -.395, .672)) + n * .020, V((.052, -.415, .648)) + n * .012, V((-.052, -.415, .648)) + n * .012]
    p.put(p.bevel(p.hull(P, 5), .007, seg=2), "#6a4a4a", edge=.55, var=.08, dec=[p.dec("vee_glow", (0, -.428, .660), n, .172, up=(0, .8, .6), lim=.35)] + rk())
    scale((0, -.075, .590), (0, .30, -1), (0, 1, .25), .185, .200, .062, dec=[p.dec("vee_glow", (0, -.02, .520), (0, 1, .2), .15, lim=.35)])
    for s in (1, -1): scale((s * .055, -.085, .480), (s * .55, .25, -1), (s * .3, 1, .1), .150, .150, .050)
    # lung: mai vay chu V xep lop, khe nham
    p.on("Body")
    for i, (y0, y1, z0, z1, w, dz) in enumerate(((-.075, .055, .392, .380, .176, .135), (.020, .150, .380, .354, .188, .145), (.115, .235, .354, .310, .172, .130), (.205, .305, .310, .272, .130, .092))):
        P = []
        for y, z, k in ((y0, z0, .92), ((y0 + y1) / 2, (z0 + z1) / 2 + .012, 1.0), (y1, z1 + .004, .94)):
            b = .045 if y == y1 else (.020 if y != y0 else 0)
            P += [V((0, y + b, z + .012)), V((w * .52 * k, y + b * .3, z - dz * .18)), V((-w * .52 * k, y + b * .3, z - dz * .18)), V((w * k, y - .012, z - dz)), V((-w * k, y - .012, z - dz))]
        P += [v - V((v.x * .22, 0, .035)) for v in P]
        p.put(p.bevel(p.hull(P, 4), .007, seg=2), mix(lava, "#7d5652", .15 * i), edge=.55, var=.08, dec=rk())
        if i < 3:
            y, z = y1 + .010, z1
            p.tube([(-w * .92, y - .028, z - dz * .90), (-w * .50, y + .004, z - dz * .20 - .004), (0, y + .040, z + .004), (w * .50, y + .004, z - dz * .20 - .004), (w * .92, y - .028, z - dz * .90)], .0105, "#ffb01a", seg=6, edge=0, var=0, glow=1.0)
    MOTIF["lava_glow"] = lambda: stroke([rot(KEY, 45, .78)], .066, "#ffae1c")
    for s in (1, -1): scale((s * .095, -.050, .345), (s * .62, .50, -.75), (s * .85, -.15, .6), .165, .150, .044, dec=[p.dec("lava_glow", (s * .150, -.012, .285), (s * .85, -.1, .55), .100, up=(0, .2, 1), lim=.45)])
    p.on("Tail1"); scale((0, .295, .290), (0, 1, .0), (0, 0, 1), .115, .095, .036)
    p.on("Tail2"); scale((0, .372, .296), (0, 1, .75), (0, -.5, 1), .085, .072, .030)
    # ngon lua la
    p.on("Flame"); o = V((0, .435, .318)); n = V((0, -.72, .70))
    for x, L, W, cu, dz in ((0, .300, .165, -10, .0), (-.62, .215, .125, -4, -.010), (.62, .215, .125, -4, -.010), (-1.15, .140, .090, 0, -.018), (1.15, .140, .090, 0, -.018)):
        p.feather(o + n * dz, V((sin(x), .70 * cos(x), .72 * cos(x))), n, L, W, .015, "#ffc02a", "#f2660c", cur=cu, fold=.10, glow=.42)
    # vong co ben + 4 hat + mat day chuyen
    p.on("Body"); N0 = V((0, -.150, .330)); ring = lambda a: N0 + V((sin(a) * .142, -cos(a) * .112, -.052 * cos(a)))
    MOTIF["braid"] = lambda: braid(); REPEAT.add("braid")
    p.tube([ring(a) for a in np.linspace(0, 2 * pi, 24, endpoint=False)], .0205, "#24988a", seg=12, n=56, closed=True, twist=16, edge=0, var=0, dec=[("braid", lambda q, m, s: s)])
    for a in (.62, -.62, 2.5, -2.5):
        c = ring(a); d = (ring(a + .05) - ring(a - .05)).normalized()
        p.lathe([(0, -.031), (.024, -.031), (.030, -.024), (.031, 0), (.030, .024), (.024, .031), (0, .031)], mix("sand", "cream", .55), seg=14, M=Matrix.Translation(c) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4(), edge=0, dec=[p.tex3("rocks", .15)])
    c = ring(0) + V((0, -.026, -.092)); p.bone("Charm", "Body", c + V((0, .01, .10)), c); p.on("Charm")
    p.ball(c + V((0, .012, .088)), (.028, .024, .022), "#1f8f83", 3); p.ball(c + V((0, .010, .066)), (.017, .015, .016), "#1f8f83", 2)
    p.k = 1.8; frame4(p, c, .076, .008, "#3cc7b0", bev=.004)
    MOTIF["tkey"] = lambda: stroke([rot(KEY, 45, .92)], .085, "#2fb49e")
    p.put(p.hull([c + V((x * .054, y, z * .054)) for x, z in ((0, 1), (1, 0), (0, -1), (-1, 0)) for y in (.01, -.006)], 2), "#0f6a60", edge=0, var=0, dec=[p.dec("tkey", c, (0, -1, 0), .074, lim=.6)]); p.k = 1
    return p


def sum_spots(n=256):   # dom son nhat kieu dau ban tay
    x, y = _xy(n); a = np.zeros((n, n))
    for cx, cy, rx, ry in ((.42, .74, .16, .13), (.66, .52, .10, .09), (.38, .44, .09, .15), (.60, .24, .13, .10), (.22, .62, .07, .07)):
        a = np.maximum(a, 1 - _ss(.85, 1.05, np.hypot((x - cx) / rx, (y - cy) / ry)))
    o = np.zeros((n, n, 4)); o[..., :3] = srgb("#ffc593"); o[..., 3] = a * .62
    return o


def braid(n=256):   # soi ben: moi nhip 1 vong, van xien 2 chieu
    u, v = _xy(n); a = (u + abs(((v * 2) % 1) - .5) * 1.2) % 1; d = np.minimum(a, 1 - a)
    o = np.zeros((n, n, 4)); k = 1 - _ss(.03, .13, d); l = _ss(.28, .5, d)
    o[..., :3] = np.where((k > l)[..., None], srgb("#0b4a44"), srgb("#7fe6d2")); o[..., 3] = np.maximum(k * .75, l * .45)
    return o


# ================= chim gio =================
@hd
def pet_wind_bird():
    p = HD("pet_wind_bird", ao=.10); p.beak = True
    eye_motif("eb", iris="#f4a512", dark="#7a3506", gx=-.10, gy=.0, R=.72, lash=.12, pup=.54, lashc="#2b1a18")
    teal, teald, tl, yel, yeld, cream = "#2fa79b", "#12666a", "#4cc7b6", "#ffc935", "#d8860f", "#f5e4c6"
    p.face_c, p.face_s = V((0, -.1, .53)), .56
    p.bone("Root", "", (0, 0, 0), (0, 0, .1), False)
    p.bone("Body", "Root", (0, .01, .20), (0, .01, .38)); p.bone("Head", "Body", (0, .0, .39), (0, 0, .60)); p.bone("Tail", "Body", (0, .13, .28), (0, .24, .12))
    fg = [p.tex3("furg", .20)]
    # than
    p.on("Body"); B0, R0 = V((0, .01, .250)), V((.168, .158, .150))
    f = Sdf((-.22, -.20, .07), (.22, .22, .48), .005); f.ell(B0, R0).ell((0, .005, .335), (.142, .132, .105), .05)
    p.body(f, lambda c, n, s: mix(teald, mix("#e6c89c", cream, clamp(.4 + n.z * .6)), sm(-.25, .05, -n.y)), 1600, dec=fg)
    U = lambda az, el: V((cos(math.radians(el)) * cos(math.radians(az)), cos(math.radians(el)) * sin(math.radians(az)), sin(math.radians(el))))
    on = lambda az, el, k=1.0: B0 + V([U(az, el)[m] * R0[m] for m in range(3)]) * k
    for q, (el, k, w, L, W) in enumerate(((-34, 5, 30, .095, .105), (-14, 6, 27, .105, .108), (8, 5, 28, .105, .110), (30, 4, 28, .095, .105))):
        for i in range(k):
            az = -90 + (i - (k - 1) / 2) * w; u = U(az, el)
            p.feather(on(az, el, 1.005) + V((0, 0, .022)), (0, 0, -1), u + V((0, 0, -.10)), L, W, .008, "#f3ddb8", "#cfa878", cur=30 if el < 0 else 12, fold=.12, prof=[(0, .5), (.25, .92), (.5, 1), (.72, .84), (.90, .42), (1, .06)], dec=None)
    # dai vang + dai nau + khoa ngoc
    gold = [p.tex3("rocks", .16)]; MOTIF["rocks"] = MOTIF["rockt"]; REPEAT.add("rocks")
    for s in (1, -1):
        p.tube([(s * .165, .035, .418), (s * .146, -.080, .396), (s * .090, -.146, .360), (.0, -.186, .318)], [.019, .020, .020, .018], "#e3aa45", seg=10, n=14, flatk=1.4, up=(0, 0, 1), edge=0, dec=gold)
        p.tube([(s * .178, .03, .345), (s * .158, -.075, .330), (s * .095, -.142, .312), (.0, -.172, .300)], .017, "#6d4b3c", seg=8, n=12, flatk=1.7, up=(0, 0, 1), edge=0, var=0)
    p.tube([(.165, .035, .418), (.128, .128, .420), (0, .168, .422), (-.128, .128, .420), (-.165, .035, .418)], .019, "#e3aa45", seg=10, n=24, flatk=1.4, edge=0, dec=gold)
    c = V((0, -.198, .322)); p.bone("Charm", "Body", c + V((0, .02, .06)), c - V((0, 0, .06))); p.on("Charm"); frame4(p, c, .092, .010, "#e8b04a", dec=gold, bev=.005)
    k = .060; P = [c + V((x * k, y, z * k)) for x, z in ((0, 1), (1, 0), (0, -1), (-1, 0)) for y in (.012, -.004)] + [c + V((x * k * .5, -.020, z * k * .5)) for x, z in ((0, 1), (1, 0), (0, -1), (-1, 0))]
    p.put(p.hull(P, 3), lambda c_, n, s: mix("#128a78", "#8ff7da", clamp(.45 + n.z * .55 - n.x * .30)), edge=0, var=0, glow=.35, flat=True)
    # dau
    p.on("Head"); p.k = 1.5; H = V((0, 0, .535))
    f = Sdf((-.24, -.24, .36), (.24, .20, .71), .0042)
    f.ell(H, (.178, .158, .138)).ell(H + V((.078, -.042, -.050)), (.106, .114, .082), .04, both=True).ell(H + V((0, -.045, -.075)), (.135, .120, .066), .04).ell(H + V((.100, -.160, .004)), (.052, .024, .052), .02, sub=True, both=True)
    def ch(c, n, s):
        x = abs(c.x); top = .588 + .52 * x if x < .085 else .632 - 1.15 * (x - .085)
        m = sm(.007, -.007, c.z - top) * sm(.010, -.010, c.y + .022 + .10 * max(0, c.z - .50))
        return mix(mix(teald, teal, clamp(.55 + n.z * .45)), mix("#e2c496", cream, clamp(.75 + n.z * .6)), m)
    t = p.body(f, ch, 5600, it=1, dec=fg + [p.dec("zig_y", H + V((0, -.08, .108)), (0, -.78, .62), .225, lim=.35), sym(p.dec("whisk_or", H + V((.128, -.105, -.056)), (.70, -.70, 0), .092, lim=.35))])
    p.k = 1
    p.eyes2(t, .094, .540, .056, .059, "eb", "#d9bd92", front=.42, bulge=.012, tilt=.12, rho=eye_shape(.14, .08), rim=.18, rimc="#2b1a18")
    for s in (1, -1):   # long mi duoi mat
        h = t.ray_cast(V((s * .142, -2, .566)), V((0, 1, 0)))[0]
        for dx, dz in ((.030, .016), (.028, -.002)): p.tube([h + V((-s * .014, 0, 0)), h + V((s * dx * .4, -.008, dz * .3)), h + V((s * dx, .0, dz))], [.008, .007, .0015], "#2b1a18", seg=7, n=8, edge=0, var=0)
        P = [(t.ray_cast(V((s * x, -2, z)), V((0, 1, 0)))[0]) + V((0, .001, 0)) for x, z in ((.034, .582), (.066, .612), (.104, .618), (.140, .600))]
        p.tube(P, [.006, .011, .011, .004], "#cdb083", seg=8, n=12, up=(0, -1, 0), edge=0, var=0)
    # mo khep: tren co dinh, duoi = xuong Mouth
    bo = lambda c, n, s: mix("#ea7f10", "#ffc33c", clamp(.45 + n.z * .55))
    f = Sdf((-.08, -.29, .42), (.08, -.10, .58), .003)
    f.ell((0, -.158, .520), (.046, .042, .036), .01).tube([(0, -.160, .535), (0, -.205, .524), (0, -.236, .500), (0, -.246, .478)], [.031, .028, .018, .006], .018).box((0, -.17, .452), (.10, .12, .042), .004, .006, sub=True)
    f.ell((.017, -.190, .528), (.005, .008, .0035), .003, sub=True, both=True)
    p.body(f, bo, 1100, it=1)
    p.on("Mouth"); p.bone("Mouth", "Head", (0, -.130, .492), (0, -.20, .478))
    f = Sdf((-.08, -.27, .42), (.08, -.10, .51), .003); f.ell((0, -.156, .488), (.041, .040, .026), .01).tube([(0, -.165, .482), (0, -.205, .480), (0, -.224, .482)], [.022, .015, .005], .015).box((0, -.17, .532), (.10, .12, .036), .004, .005, sub=True)
    p.body(f, bo, 800, it=1); p.ball((0, -.172, .4955), (.024, .034, .005), "#e8766a", 2)
    p.on("Head"); p.ball((0, -.140, .494), (.036, .030, .010), "#5a1614", 2)
    # long dau: ma xoe + gay xep lop
    for s in (1, -1):
        for a, z, L, W, dz in ((-20, .600, .110, .080, .10), (-10, .550, .125, .088, -.25), (-14, .495, .115, .085, -.60), (14, .585, .125, .095, -.10), (18, .530, .130, .098, -.45), (12, .470, .110, .090, -.85)):
            A = math.radians(a); o = V((s * cos(A) * .160, sin(A) * .15 + .012, z)); u = V((s * cos(A), sin(A) * .9, .15))
            p.feather(o, V((s * .80, .28, dz)), u + V((0, -.75, .35)), L, W, .010, teal, teald, cur=26, fold=.18)
    for el, k, w, L, W in ((-14, 6, 31, .125, .110), (14, 5, 34, .130, .115), (42, 4, 38, .125, .110)):
        for i in range(k):
            az = 90 + (i - (k - 1) / 2) * w; u = U(az, el); o = H + V((u.x * .176, u.y * .156, u.z * .136))
            p.feather(o + V((0, 0, .035)), (u.x * .35, u.y * .35, -1), u, L, W, .010, "#35b0a4", teald, cur=24 if el > 0 else -6, fold=.14)
    # mao vang
    p.bone("Crest", "Head", (0, .02, .65), (0, .06, .80)); p.on("Crest"); YA, YB = "#ffd23e", "#dd8a10"
    LG = [(i / 16, w) for i, w in enumerate((.30, .46, .62, .76, .87, .95, 1, 1, .97, .92, .85, .76, .65, .52, .37, .20, .03))]
    for (x, y, z), d, L, W, side, bk in (
            ((.010, .030, .640), (-.10, 0, 1), .440, .128, 118, .10), ((-.004, .012, .640), (-.10, 0, 1), .285, .100, 34, .10), ((-.020, .036, .640), (-.34, 0, 1), .275, .098, -14, .12),
            ((-.030, .056, .635), (-.70, 0, 1), .250, .090, -20, .14), ((-.040, .072, .625), (-1.25, 0, 1), .215, .078, -16, .16), ((.022, .010, .640), (.38, 0, 1), .235, .084, 66, .10),
            ((.0, .075, .630), (-.12, .55, 1), .290, .104, 26, .55), ((-.030, .090, .620), (-.55, .62, 1), .245, .092, -12, .60), ((.030, .085, .625), (.36, .60, 1), .240, .090, 40, .60), ((.0, .115, .600), (.0, 1.2, 1), .235, .095, 0, 1.1)):
        d = V((d[0], d[1] + bk * .3, d[2])).normalized(); p.feather((x, y, z), d, V((0, -1, bk)), L, W, .016, YA, YB, cur=10, fold=.20, side=side, prof=LG)
    # canh: 3 hang la
    for s, q in SIDES:
        o = V((s * .135, .02, .395)); m = V((s * .230, .03, .270)); p.bone("Wing" + q, "Body", o, m); p.bone("Tip" + q, "Wing" + q, m, (s * .33, .05, .12)); p.on("Wing" + q)
        f = Sdf((-.32, -.14, .16), (.32, .18, .47), .006); f.tube([(s * .135, .015, .385), (s * .185, .02, .335), (s * .215, .03, .250)], [.062, .066, .036]); p.body(f, lambda c, n, s_: mix(teald, teal, clamp(.4 + n.z * .6)), 500, dec=fg)
        def row(z, k0, L, W, azs, out, ca, cb, bone, **kw):
            p.on(bone + q)
            for i, a in enumerate(azs):
                A = math.radians(a); u = V((s * cos(A), sin(A), 0)); b = V((s * (.165 + k0) * cos(A) + s * .012, (.150 + k0) * sin(A) + .012, z - .010 * abs(a) / 40))
                p.feather(b, u * out + V((0, 0, -1)), u + V((0, 0, out * .8)), L * (1 - .10 * (i % 2)), W, .012, ca, cb, cur=6, fold=.16, side=0, **kw)
        row(.305, .020, .245, .092, (-46, -22, 2, 26, 50), .62, teal, teald, "Tip")
        row(.355, .046, .170, .090, (-52, -28, -4, 20, 44), .66, "#36b1a5", teald, "Wing", tipc=yel, tip0=.38)
        row(.412, .040, .128, .092, (-58, -34, -10, 14, 38, 62), .72, "#3db5a9", "#187a78", "Wing")
    # lung + duoi: la lon xep lop
    for bone, z, k0, L, W, azs, out, ca, cb in (("Tail", .285, .010, .225, .140, (0, 34, -34, 62, -62), .34, tl, "#1d8580"), ("Body", .345, .030, .185, .125, (18, -18, 50, -50), .34, teal, teald), ("Body", .408, .030, .165, .125, (0, 32, -32, 60, -60), .40, "#3fbcae", "#187a78")):
        p.on(bone)
        for a in azs[::-1]:
            A = math.radians(90 + a); u = V((cos(A), sin(A), 0)); b = V(((.150 + k0) * u.x, (.145 + k0) * u.y + .012, z))
            p.feather(b + u * (.006 if a == 0 else 0), u * out + V((0, 0, -1)), u + V((0, 0, out * .8)), L * (1.05 if a == 0 else 1), W, .013, ca, cb, cur=4, fold=.14)
    # chan
    for s, q in SIDES:
        x = s * .088; p.bone("Leg" + q, "Root", (x, .01, .14), (x, .01, .045)); p.bone("Foot" + q, "Leg" + q, (x, .01, .045), (x, -.06, .02))
        f = Sdf((x - .11, -.15, -.01), (x + .11, .11, .18), .004); f.tube([(x * .95, .01, .150), (x, .012, .090), (x, .006, .035)], [.043, .031, .030]).ell((x, -.005, .032), (.036, .042, .030))
        for d in (-.62, 0, .62): f.tube([(x, .0, .032), (x + sin(d) * .050, -cos(d) * .055, .031)], [.024, .026], .010).ell((x + sin(d) * .078, -cos(d) * .088, .030), (.029, .033, .030), .006)
        f.tube([(x, .01, .030), (x, .062, .022)], [.022, .019], .01)
        for z in (.075, .10, .125): f.tube([(x - .03, -.022, z), (x, -.034, z), (x + .03, -.022, z)], .003, .005, sub=True)
        p.on("Leg" + q, "Foot" + q); p.body(f, lambda c, n, s_: mix("#e07a12", "#ffab35", clamp(.45 + n.z * .55)), 1500, it=1)
    return p


# ================= mam pha le =================
def sph_cells(dirs):
    # o Voronoi tren mat cau: tra ve day dinh (vecto don vi) quanh moi hat
    bm = bmesh.new(); vs = [bm.verts.new(d) for d in dirs]; bmesh.ops.convex_hull(bm, input=vs); bm.normal_update(); out = []
    bm.verts.index_update()
    for v in vs:
        z = V(v.co).normalized(); x = z.orthogonal().normalized(); y = z.cross(x)
        N = [f.normal.copy() for f in v.link_faces]; N.sort(key=lambda n: math.atan2(n.dot(y), n.dot(x))); out.append((z, N))
    bm.free(); return out


@hd
def pet_crystal_sprout():
    p = HD("pet_crystal_sprout", ao=.11, bevel=.008)
    eye_motif("ec", iris="#a85420", dark="#3a160a", gx=-.06, gy=.0, R=.78, lash=.16, pup=.54)
    pur, purd, sd = "#a18497", "#7c6177", mix("sand", "cream", .30)
    MOTIF["rocks"] = MOTIF["rockt"]; REPEAT.add("rocks")
    rp, rs = [p.tex3("rockd", .26)], [p.tex3("rocks", .22)]
    p.face_c, p.face_s = V((0, -.2, .38)), .60
    p.bone("Root", "", (0, 0, 0), (0, 0, .1), False); p.bone("Body", "Root", (0, 0, .15), (0, 0, .42)); p.on("Body")
    B, R = V((0, .01, .305)), V((.222, .200, .222)); g = random.Random(11)
    sf = lambda u, k: B + V((u.x * R.x, u.y * R.y, u.z * R.z)) * k
    p.lathe([(0, -.95), (.55, -.78), (.90, -.30), (.95, 0), (.90, .32), (.62, .72), (0, .95)], "#4d3a4a", seg=28, edge=0, var=0, M=Matrix.Translation(B) @ Matrix.Diagonal((R.x, R.y, R.z, 1)))
    D = []
    for i in range(30):
        z = 1 - (i + .5) / 15; a = i * 2.39996 + .5; q = math.sqrt(1 - z * z); D.append(V((q * cos(a) + g.uniform(-.14, .14), q * sin(a) + g.uniform(-.14, .14), z + g.uniform(-.10, .10))).normalized())
    fd = V((0, -1, .22)).normalized()
    for u, N in sph_cells(D):
        if u.dot(fd) > .80: continue
        ins = lambda k: [(u + (n - u) * k).normalized() for n in N]
        P = [sf(n, .90) for n in N] + [sf(n, 1.02) for n in ins(.965)] + [sf(n, 1.085 + g.uniform(-.012, .020)) for n in ins(.74)]
        p.put(p.bevel(p.hull(P, 9), .012, seg=2), mix(purd, pur, .35 + .65 * g.random()), edge=.50, var=.05, dec=rp)
    # vien da quanh mat: tran chu M + ma
    def stone(P, col, w=.012): p.put(p.bevel(p.hull([V(v) for v in P], 9), w, seg=2), col, edge=.50, var=.05, dec=rp)
    for s in (1, -1):
        stone([(s * x, y, z) for x, y, z in ((-.004, -.205, .478), (.052, -.212, .505), (.125, -.196, .500), (.180, -.150, .470), (.185, -.080, .500), (.105, -.075, .575), (-.004, -.090, .590), (-.004, -.165, .555), (.06, -.180, .550), (.125, -.155, .540))], mix(purd, pur, .85))
        stone([(s * x, y, z) for x, y, z in ((.176, -.150, .475), (.212, -.140, .420), (.222, -.130, .350), (.205, -.080, .480), (.252, -.070, .420), (.258, -.070, .345), (.225, -.02, .47), (.262, -.02, .38))], mix(purd, pur, .6))
        stone([(s * x, y, z) for x, y, z in ((.215, -.140, .345), (.205, -.155, .285), (.160, -.180, .235), (.255, -.075, .335), (.252, -.075, .250), (.195, -.120, .185), (.225, -.02, .22), (.14, -.12, .20))], mix(purd, pur, .75))
        stone([(s * x, y, z) for x, y, z in ((.150, -.180, .232), (.060, -.205, .225), (.150, -.185, .160), (.085, -.180, .105), (.190, -.120, .175), (.170, -.080, .110), (.03, -.18, .13))], mix(purd, pur, .5))
    stone([(-.075, -.110, .585), (.085, -.105, .575), (-.060, -.165, .562), (.070, -.160, .555), (-.045, -.110, .612), (.060, -.105, .606), (.0, -.06, .60)], mix(purd, "sand", .45))
    # mat da cat
    p.k = 1.5
    f = Sdf((-.25, -.29, .19), (.25, .02, .54), .0042)
    f.ell((0, -.085, .365), (.205, .150, .125), .02).ell((.105, -.085, .318), (.108, .138, .082), .04, both=True).ell((0, -.095, .300), (.110, .140, .068), .04).ell((.085, -.085, .425), (.100, .132, .068), .04, both=True)
    f.ell((.085, -.245, .388), (.045, .018, .042), .02, sub=True, both=True)
    t = p.body(f, lambda c, n, s: mix(sd, "#c98f5a", clamp(.08 - n.z * .5)), 4200, it=1, dec=rs + [sym(p.dec("whisk", (.152, -.20, .325), (.55, -.85, 0), .105, lim=.3)), sym(p.dec("blush", (.115, -.21, .33), (.35, -.9, 0), .09, lim=.3))])
    p.k = 1
    p.eyes2(t, .088, .390, .051, .055, "ec", "#dba671", front=.6, bulge=.010, head="Body", rim=.12)
    p.smile(t, .320, .062, "mouth_w", up=.30, top=.06, dep=.95, lip="#bf8a58", line="#5a2c1a", head="Body")
    p.brow(t, .092, .462, .045, .0155, -.001, "#2f2224", bend=.42)
    # giap bung
    MOTIF["bkey"] = lambda: stroke([rot(KEY, 45, .80)], .088, "#1c9a88", "#7d5a34")
    P = [(-.178, -.180, .170), (-.060, -.215, .236), (.060, -.215, .236), (.178, -.180, .170), (.060, -.190, .078), (-.060, -.190, .078)]
    P2 = [(-.140, -.226, .170), (-.045, -.250, .216), (.045, -.250, .216), (.140, -.226, .170), (.045, -.236, .100), (-.045, -.236, .100)]
    p.k = 1.5; p.put(p.bevel(p.hull([V(v) for v in P + P2] + [V((x * .8, -.10, z)) for x, _, z in P], 9), .011, seg=2), sd, edge=.5, var=.03, dec=rs + [p.dec("bkey", (0, -.25, .160), (0, -1, -.08), .150, lim=.6)]); p.k = 1
    # xoan da noi sau lung
    K = [((x - .5) * .40, (y - .5) * .40) for x, y in rot([(.10, .22), (.10, .90), (.90, .90), (.90, .12), (.36, .12), (.36, .62), (.62, .62), (.62, .40)], 45, .86)]
    def sp(x, z, k): u = V((x / R.x, 1.0, z / R.z)); w = math.hypot(x / R.x, z / R.z); th = min(1.35, w); d = V((x / R.x / (w + 1e-6) * sin(th), cos(th), z / R.z / (w + 1e-6) * sin(th))); return sf(d, k)
    for a, b in zip(K, K[1:]):
        a, b = np.array(a), np.array(b); L = np.linalg.norm(b - a); d = (b - a) / L; m = np.array([-d[1], d[0]]); a, b = a - d * .021, b + d * .021; L += .042; n = max(1, round(L / .085))
        for i in range(n):
            q0, q1 = a + d * L * i / n, a + d * L * (i + 1) / n
            P = [sp(*(q + m * h), k) for q in (q0, q1) for h, k in ((-.024, .98), (.024, .98), (-.024, 1.105), (.024, 1.105), (-.013, 1.145), (.013, 1.145))]
            p.put(p.bevel(p.hull(P, 6), .006, seg=2), sd, edge=.5, var=.04, dec=rs)
    # tinh the
    p.bone("Crystal", "Body", (0, .03, .50), (0, .04, .78)); p.on("Crystal")
    for a, b, r, sd_ in (((0, .035, .44), (.0, .040, .860), .122, 1), ((-.125, .02, .44), (-.235, .015, .735), .096, 2), ((.120, .035, .45), (.200, .040, .715), .072, 3)):
        a, b = V(a), V(b); d = b - a; L = d.length; q = d.to_track_quat("Z", "Y").to_matrix().to_4x4(); gg = random.Random(sd_); P = []
        for tt, k in ((0, .62), (.60, 1)):
            for i in range(6): an = 2 * pi * i / 6 + .3 + sd_; w = r * k * gg.uniform(.92, 1.08); P.append((cos(an) * w, sin(an) * w, L * (tt + (gg.uniform(-.07, .07) if tt else 0))))
        P.append((gg.uniform(-.12, .12) * r, gg.uniform(-.12, .12) * r, L)); g2 = {}
        def cc(co, n, s_, a=a, d=d, L=L, g2=g2, gg=gg):
            k = g2.setdefault(tuple(round(x, 2) for x in n), gg.random()); tt = clamp((V(co) - a).dot(d) / (L * L))
            return mix(mix("#6a25b5", "#b56cf0", clamp(.10 + .75 * k + .25 * (tt - .5))), "#ff9cf2", .75 * sm(.52, .20, tt))
        p.put(p.bevel(p.hull(P, 5), r * .055), cc, edge=1.4, var=.02, glow=.40, M=Matrix.Translation(a) @ q, flat=True, dec=[p.tex3("vein", .20)])
    # reu + mam
    p.on("Body")
    for c, r, s, w in (((-.105, -.125, .555), .062, 1, 1.4), ((-.185, -.055, .500), .055, 2, 1.0), ((.040, -.115, .590), .040, 3, 1.2), ((.165, -.085, .515), .052, 4, 1.1), ((.10, .12, .530), .062, 5, 1.2), ((-.10, .13, .525), .062, 6, 1.3), ((-.050, -.236, .238), .038, 7, 1.7), ((-.165, .165, .235), .052, 8, 1.0), ((.170, .150, .175), .045, 9, 1.0)):
        p.moss2(c, (V(c) - B), r, s, w=w)
    o = V((.196, -.085, .528)); p.bone("Sprout", "Body", o, o + V((.02, 0, .09))); p.on("Sprout")
    p.ball(o + V((0, 0, -.006)), (.030, .028, .022), "#b98a4e", 3, dec=rs); p.tube([o, o + V((.004, -.005, .034)), o + V((.012, -.008, .066))], [.011, .009, .008], "#2f9e7c", seg=9, n=8, edge=0, var=0)
    for d, n, L, W in (((1, -.1, .42), (-.3, -.6, .8), .150, .088), ((-.62, -.25, .85), (.5, -.75, .5), .098, .066)): p.feather(o + V((.012, -.008, .062)), d, n, L, W, .008, "#5cd8ae", "#239a7a", cur=20, fold=.12, prof=[(0, .22), (.12, .60), (.3, .92), (.5, 1), (.7, .86), (.86, .52), (.95, .25), (1, .04)])
    # tay: bao tay da cat + nam dam
    MOTIF["akey"] = lambda: stroke([KEY], .088, "#1c9a88", "#7d5a34")
    O8 = ((1, .45), (.45, 1), (-.45, 1), (-1, .45), (-1, -.45), (-.45, -1), (.45, -1), (1, -.45))
    for s, q in SIDES:
        a, w = V((s * .225, .0, .385)), V((s * .325, -.01, .215)); p.bone("Arm" + q, "Body", a, w); p.bone("Hand" + q, "Arm" + q, w, w + V((s * .01, -.01, -.1))); p.on("Arm" + q)
        p.rock(a + V((s * .022, 0, -.010)), (.075, .080, .072), mix(purd, pur, .5), n=22, seed=60, p=2.5, jit=.04, flat=12, bev=.010, edge=.45, var=.06, dec=rp)
        M = Matrix.Translation((s * .318, -.005, .292)) @ Matrix.Rotation(-s * .40, 4, "Y"); n = V((s * .66, -.72, .18)).normalized(); p.k = 1.4
        bm = p.bevel(p.hull([(x * k * .098, y * k * .106, z) for z, k in ((-.090, 1.0), (-.050, 1.08), (.045, .95), (.095, .60), (.108, .36)) for x, y in O8], 6), .010, seg=2); bm.transform(M)
        p.put(bm, sd, edge=.5, var=.03, dec=rs + [p.dec("akey", V((s * .318, -.005, .300)) + n * .10, n, .150, lim=.55)]); p.k = 1
        p.put(p.bevel(p.hull([(x * k * .098, y * k * .106, z) for z, k in ((-.122, 1.04), (-.112, 1.19), (-.072, 1.19), (-.062, 1.05)) for x, y in O8], 6), .008, seg=2), mix(sd, "sand", .45), edge=.55, var=.03, M=M, dec=rs)
        p.on("Hand" + q); c = V((s * .345, -.018, .128)); f = Sdf([c[i] - .13 for i in range(3)], [c[i] + .13 for i in range(3)], .0042)
        f.ell(c, (.076, .078, .080), .01).box(c + V((0, .01, .0)), (.070, .062, .070), .035, .02)
        for i in range(4): f.ell(c + V((s * (-.046 + .031 * i), -.064 + abs(i - 1.6) * .007, -.018 - .004 * (i % 2))), (.0190, .034, .044), .004)
        f.ell(c + V((-s * .058, -.044, .022)), (.027, .042, .026), .004, e=(0, 0, s * 25))
        p.body(f, lambda c_, n_, s_: mix(purd, pur, clamp(.35 + n_.z * .6)), 2000, it=1, dec=rp)
    # chan
    for s, q in SIDES:
        x = s * .118; p.bone("Leg" + q, "Root", (x, 0, .15), (x, 0, .05)); p.bone("Foot" + q, "Leg" + q, (x, 0, .05), (x, -.06, .02))
        p.on("Leg" + q); p.rock((x, .0, .108), (.094, .092, .080), mix(purd, pur, .45), n=22, seed=50, p=2.6, jit=.04, flat=12, bev=.010, edge=.45, var=.06, dec=rp)
        p.on("Foot" + q); f = Sdf((x - .13, -.16, -.01), (x + .13, .13, .11), .004); f.box((x, -.004, .034), (.080, .088, .036), .030)
        for i in range(3): f.ell((x + (i - 1) * .052, -.090 + abs(i - 1) * .010, .031), (.029, .032, .033), .004)
        p.body(f, lambda c_, n_, s_: mix("#c98f5a", sd, clamp(.5 + n_.z * .6)), 1000, it=1, dec=rs)
    for s, q in SIDES: p.warp(("Arm" + q, "Hand" + q), (s * .225, 0, .33), .88)
    return p
