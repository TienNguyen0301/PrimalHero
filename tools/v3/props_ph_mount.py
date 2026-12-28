# Thu cuoi nuoi trong lang: Lon Gai, Than Lan Gio, Te Giac Con. Dang tron, mat to, co yen + day cuong, mau sang de khong nham voi quai.
# Clip: idle, run. Mat yen cao SEAT met sau khi fit (ghi trong data/mounts.json).
from ph_lib import *
from props_ph_cre import PH, NC, chop, paw, frame, bone_q, REN
DIR = CRE
ALL = {}
LEA1, LEA2 = "#a4653a", "#6b3d22"


def cre(f):
    ALL[f.__name__] = f; return f


def ride(p, S, y, a=96, w=.92, col=TEAL, bag=True, seat=.30):  # khan + yen + dai bung + ban dap + tui
    top = p.on_l(S, y, 0)[0]; p.on("Spine")
    A = list(range(-a, a + 1, 16)); q = [p.on_l(S, y, k) for k in A]
    p.flap([c + n * .035 for c, n in q], [n for c, n in q], w, "#35b3a6", TEALD, prof=[1, 1, 1, 1, 1], th=.03, motif="creamkey", ds=.42)
    for dy in (-w / 2, w / 2): p.tube([p.on_l(S, y + dy, k)[0] + p.on_l(S, y + dy, k)[1] * .05 for k in A], .035, "#f0d9a0", seg=5, n=16, edge=0)
    z = top.z + .05
    p.loft([(y - .42, z + .04, seat * .62, .20, .10), (y - .33, z + .02, seat * .80, .13, .10), (y - .12, z, seat * .95, .06, .10), (y + .14, z, seat, .06, .10), (y + .34, z + .02, seat * .95, .15, .10), (y + .43, z + .05, seat * .70, .24, .10)], lambda c, n, s: mix(LEA2, LEA1, .5 + .5 * n.z), seg=12, glow=NC)
    p.tube([(-.10, y - .44, z + .20), (0, y - .47, z + .30), (.10, y - .44, z + .20)], .045, BONE, seg=6, n=6, edge=0)
    p.tube([p.on_l(S, y + .04, k)[0] + p.on_l(S, y + .04, k)[1] * .065 for k in range(a - 6, 360 - a + 7, 14)], .055, LEA2, seg=5, n=16, flatk=1.5, up=(0, 1, 0), edge=0)
    for s in (1, -1):
        c, n = p.on_l(S, y - .06, s * 74); t = c + n * .10; p.tube([t, t + V((s * .02, 0, -.22))], .028, LEA2, seg=5, n=3, edge=0); p.tube(ell(t.x + s * .02, t.y, t.z - .30, .02, .02, 3) and [(t.x + s * .02 + 0, t.y + math.cos(k) * .10, t.z - .32 + math.sin(k) * .10) for k in [i * pi / 5 for i in range(10)]], .024, BONE, seg=5, n=12, closed=True, edge=0)
        c, n = p.on_l(S, y - .02, s * 62); p.gem(c + n * .10, n, .10)
        if bag:
            c, n = p.on_l(S, y + .50, s * 62); p.slab(c + n * .12, n, chop(.34, .34, .22, 7), .22, "#b98048", bulge=.04, bev=.03, edge=.4); p.slab(c + n * .235 + V((0, 0, .07)), n, chop(.35, .16, .2, 3), .05, LEA2, bev=.012, edge=.3)
    return z


def reins(p, mouth, chin, pom, col=LEA2):
    p.on("Head", "Neck", "Chest", "Spine")
    for s in (1, -1): p.rope([(s * mouth[0], mouth[1], mouth[2]), (s * chin[0], chin[1], chin[2]), (s * pom[0], pom[1], pom[2])], .028, n=12, seg=5)


def go(p, k, stride=.42, **kw):  # chi giu idle + run, dung ti le k
    p.moves(stride=stride, **kw); p.clips = {REN.get(a, a): v for a, v in p.clips.items() if REN.get(a, a) in ("idle", "run")}
    return p.fit(k)


@cre
def mount_boar():
    p = PH("mount_boar", edge=.02); p.tex = 1024; p.u = .72; p.face = (0, -1.7, 1.35)
    F1, F2, CR, OR = "#d99a55", "#a8652f", "#f7e2b4", "#e8622c"
    p.rig4((.50, -.58, .86, .10, .50, .18), (.50, .86, .84, -.10, .48, .18), [(0, 1.30, 1.30), (0, 1.50, 1.42), (0, 1.62, 1.58), (0, 1.60, 1.78)], (0, -.70, 1.30), (0, -1.00, 1.34), (0, -1.2, 1.02), (0, .85, 1.20), (0, -.5, 1.28))
    S = [(-1.0, 1.32, .54, .50, .52), (-.7, 1.30, .74, .64, .64), (-.1, 1.28, .82, .68, .70), (.55, 1.26, .80, .68, .66), (1.02, 1.26, .62, .54, .52), (1.30, 1.28, .32, .30, .28)]
    b = bone_q(-.25, .45); p.on("Hips", "Spine", "Chest"); p.loft(S, lambda c, n, s: mix(F1, CR, min(1, max(0, -n.z * 1.6 - .2))), seg=18, glow=NC)
    p.coat(S, [.80, 1.05], lambda i, y: (-70, -35, 0, 35, 70), .42, .36, F1, F2, bone=b, seed=3, lift=.25, rows=3, veins=False)
    p.on("Tail1", "Tail2"); p.horn([(0, 1.28, 1.30), (0, 1.48, 1.40), (0, 1.62, 1.55)], [.06, .05, .045], F2, seg=6, n=5); p.on("Tail3")
    for a in (0, 2.1, 4.2): p.fur((0, 1.62, 1.52), (math.cos(a), math.sin(a), .2), (math.cos(a) * .2, .2, 1), .46, .24, OR, "#a83a18", rows=3)
    p.on("Chest", "Neck", "Head"); p.loft([(-.75, 1.32, .60, .54, .54), (-1.1, 1.36, .58, .54, .50)], F1, seg=14, glow=NC)
    p.on("Head"); p.den = 1.6  # dau to, mom ngan
    p.loft([(-.90, 1.38, .58, .54, .50), (-1.20, 1.40, .68, .62, .54), (-1.50, 1.34, .62, .54, .46), (-1.74, 1.22, .42, .34, .32), (-1.92, 1.16, .30, .24, .24)], lambda c, n, s: mix(F1, CR, .9 if (c.y < -1.45 and c.z < 1.34) or n.z < -.5 else 0), seg=18, glow=NC)
    p.loft([(-1.88, 1.17, .27, .21, .21), (-1.97, 1.17, .33, .26, .25), (-2.08, 1.18, .32, .25, .24), (-2.12, 1.18, .24, .18, .17)], lambda c, n, s: mix("#e07f70", "#ffb29c", .5 + .5 * n.z), seg=14, pw=2.4)
    for s in (1, -1):
        p.ball((s * .12, -2.12, 1.19), (.05, .03, .075), "#7a2f2a", 8, 5)
        p.eye(s, (s * .40, -1.60, 1.56), .185, (s * .50, -1, .12), "#fff8ea", "#5a3216", ri=.72, look=(-s * .06, .05))
        p.ball((s * .52, -1.60, 1.24), (.10, .06, .07), "#f0906c", 8, 5)
        p.fur((s * .46, -1.08, 1.82), (s * .5, -1, .3), (s * 1, .1, .75), .62, .42, F1, F2, rows=4, veins=False); p.fur((s * .49, -1.14, 1.86), (s * .5, -1, .3), (s * 1, .1, .75), .42, .24, "#ffb29c", "#d9705e", rows=3, veins=False)
        p.horn([(s * .24, -1.80, 1.06), (s * .42, -1.96, 1.04), (s * .48, -1.98, 1.20), (s * .44, -1.94, 1.36)], [.06, .075, .06, .01], lambda c, n, t: mix("#e6cd9a", "#fff6df", min(1, t[0] * 2)), seg=8, n=10)
    for x, L, y in ((0, .74, -1.40), (.18, .60, -1.32), (-.18, .60, -1.32), (0, .70, -1.12), (.14, .55, -.98), (-.14, .55, -.98)): p.fur((x, y, 1.90), (x, -.7, 1), (x * 1.2, .7, .9), L, .32, "#ff8a3c", "#c0431c", lift=.2)
    p.tube([(s_x, -1.72, z) for s_x, z in ((-.46, 1.22), (-.36, 1.50), (0, 1.62), (.36, 1.50), (.46, 1.22), (.30, .92), (0, .84), (-.30, .92))], .035, LEA2, seg=5, n=24, closed=True, edge=0)
    p.on("Jaw"); p.loft([(-1.2, 1.04, .36, .10, .16), (-1.6, 1.00, .30, .08, .13), (-1.86, 1.00, .18, .06, .08)], CR, seg=10, glow=NC); p.den = 1
    for n, (h, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low")
        p.loft([(.16, a.y, .19, .20, .20, a.x), (.36, a.y, .20, .21, .21, a.x), (.62, a.y, .27, .31, .31, a.x), (.95, a.y, .25, .32, .32, a.x * .92)], lambda c, m, t: F1 if c.z > .34 else CR, seg=12, axis="z", glow=NC)
        p.on(n + "_Foot")
        for s in (1, -1): p.H([(a.x + s * .02 + dx * s, a.y + dy, z) for dx, dy, z in ((0, -.26, 0), (.16, -.24, 0), (.19, .10, 0), (0, .14, 0), (.01, -.18, .22), (.14, -.14, .23), (.16, .10, .23), (0, .12, .23))], "#5a3a30", bev=.012, edge=.3)
    z = ride(p, S, .06); reins(p, (.44, -1.70, 1.28), (.74, -.95, 1.45), (.08, -.36, z + .22))
    return go(p, .52, drop=.5, headlow=8, tail=1.2)


@cre
def mount_lizard():
    p = PH("mount_lizard", edge=.02); p.tex = 1024; p.u = .62; p.face = (0, -1.9, 1.35)
    G, G2, CR, SC, OR = "#48b58a", "#1f7f6e", "#f4e6a4", "#2b9aa6", "#ff9a34"
    p.rig4((.56, -.58, .84, .10, .50, .18), (.56, .86, .82, -.10, .50, .18), [(0, 1.35, .92), (0, 1.95, .86), (0, 2.55, .95), (0, 3.15, 1.20)], (0, -.80, 1.12), (0, -1.20, 1.42), (0, -1.35, 1.20), (0, .85, .98), (0, -.5, 1.02))
    S = [(-1.05, 1.14, .40, .38, .40), (-.7, 1.08, .56, .48, .50), (-.1, 1.02, .62, .50, .52), (.5, 1.00, .62, .48, .50), (1.0, .96, .50, .40, .42), (1.4, .92, .36, .30, .32)]
    b = bone_q(-.3, .4); p.on("Hips", "Spine", "Chest"); p.loft(S, lambda c, n, s: mix(G, CR, min(1, max(0, -n.z * 1.8 - .2))), seg=16, glow=NC)
    T = [(1.25, .93, .38, .31, .33), (1.8, .87, .28, .24, .25), (2.35, .90, .20, .18, .18), (2.85, 1.04, .13, .12, .12), (3.25, 1.26, .05, .05, .05)]
    p.on("Hips", "Tail1", "Tail2", "Tail3"); p.loft(T, lambda c, n, s: mix(G2, G, .5 + .5 * math.sin(c.y * 9)) if n.z > -.4 else CR, seg=12, glow=NC)
    for i, y in enumerate((.95, 1.35, 1.75, 2.15, 2.55, 2.9)): p.on("Hips" if y < 1.4 else "Tail1" if y < 2 else "Tail2" if y < 2.6 else "Tail3"); c, n = p.on_l(S if y < 1.2 else T, y, 0); p.fur(c - n * .03, (0, -.3, 1), (0, .6, 1), .42 - i * .03, .30 - i * .02, OR, "#d9541c", rows=3, veins=False, th=.2)
    p.on("Tail3"); p.fur((0, 3.15, 1.20), (1, 0, 0), (0, .7, .7), .60, .42, OR, "#d9541c", rows=4, th=.12)
    p.coat(S, [-.75, .85, 1.15], lambda i, y: (-52, -26, 0, 26, 52), .36, .34, SC, G2, bone=b, veins=False, rows=3, sharp=.3, th=.10, seed=1, lift=.1)
    p.on("Chest", "Neck", "Head"); p.loft([(-.80, 1.12, .50, .44, .46), (-1.05, 1.30, .40, .40, .42), (-1.30, 1.46, .40, .40, .38)], lambda c, n, s: mix(G, CR, 1 if n.z < -.3 else 0), seg=14, glow=NC)
    p.on("Head"); p.den = 1.6
    p.loft([(-1.15, 1.52, .42, .38, .34), (-1.42, 1.56, .60, .46, .36), (-1.74, 1.50, .60, .38, .30), (-2.05, 1.40, .48, .26, .22), (-2.28, 1.36, .34, .18, .16), (-2.38, 1.35, .18, .10, .09)], lambda c, n, s: G if n.z > -.25 else CR, seg=18, pw=2.3, glow=NC)
    for s in (1, -1):
        p.ball((s * .42, -1.58, 1.80), (.25, .25, .24), G, 14, 9, glow=NC)
        p.eye(s, (s * .50, -1.72, 1.86), .195, (s * .75, -.85, .20), "#fffbe6", "#f29a1c", pupil="#22140a", ri=.76, glow=.05)
        for i, (dz, L) in enumerate(((.10, .85), (-.10, .80), (-.28, .62))): p.fur((s * .46, -1.30, 1.52 + dz), (s * .35, -1, .1), (s * 1, .45, .55 - i * .5), L, .34, OR, "#e0531e", rows=4, th=.10)  # diem co
        p.ball((s * .11, -2.35, 1.42), (.03, .03, .03), "#17463c", 6, 4); p.ball((s * .52, -1.90, 1.40), (.09, .06, .06), "#ff9d7a", 8, 5)
    for x, L, y in ((0, .80, -1.45), (.16, .62, -1.40), (-.16, .62, -1.40)): p.fur((x, y, 1.98), (x * 1.6, -1, .5), (x * .9, .75, .7), L, .28, OR, "#d9541c", th=.2, lift=.1)
    p.tube([(x, -1.98, z) for x, z in ((-.50, 1.38), (-.36, 1.62), (0, 1.68), (.36, 1.62), (.50, 1.38), (.34, 1.18), (0, 1.14), (-.34, 1.18))], .032, LEA2, seg=5, n=24, closed=True, edge=0)
    p.on("Jaw"); p.loft([(-1.3, 1.24, .38, .10, .14), (-1.7, 1.20, .46, .08, .14), (-2.05, 1.20, .36, .06, .11), (-2.28, 1.23, .20, .04, .07)], CR, seg=12, glow=NC); p.den = 1
    for n, (h, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low")
        p.loft([(.14, a.y, .16, .17, .17, a.x), (.40, a.y, .17, .19, .19, a.x), (.66, a.y, .24, .30, .30, a.x), (.98, a.y, .20, .28, .28, a.x * .90)], lambda c, m, t: mix(G2, G, .55 + .45 * m.z), seg=11, axis="z", glow=NC)
        paw(p, n, .46, G, "#fff0c0", cn=3, cr=.075, ch=.12, spread=42, z=.15)
    z = ride(p, S, .06, w=.80, seat=.26, bag=True); reins(p, (.48, -1.96, 1.44), (.62, -1.0, 1.46), (.08, -.36, z + .22))
    return go(p, .56, stride=.52, lift=.26, drop=.45, headlow=6, tail=1.4, splay=.12)


@cre
def mount_rhino():
    p = PH("mount_rhino", edge=.02); p.tex = 1024; p.u = .85; p.face = (0, -1.9, 1.45)
    K, K2, CR, PL = "#93a7c4", "#64769a", "#e9e4d6", "#f0dba8"
    p.rig4((.66, -.64, .98, .10, .58, .20), (.66, .96, .96, -.10, .58, .20), [(0, 1.45, 1.35), (0, 1.62, 1.15), (0, 1.70, .95), (0, 1.72, .70)], (0, -.85, 1.42), (0, -1.20, 1.42), (0, -1.4, 1.06), (0, .95, 1.36), (0, -.5, 1.42))
    S = [(-1.15, 1.44, .62, .56, .56), (-.75, 1.42, .90, .76, .76), (-.1, 1.40, 1.00, .80, .82), (.65, 1.38, .98, .78, .78), (1.2, 1.36, .78, .64, .62), (1.52, 1.36, .42, .38, .38)]
    b = bone_q(-.25, .5); p.on("Hips", "Spine", "Chest"); p.loft(S, lambda c, n, s: mix(K, CR, min(1, max(0, -n.z * 1.7 - .25))), seg=18, glow=NC)
    for i, (y, w) in enumerate(((1.28, .50), (.92, .70))): p.on(b(y)); c, n = p.on_l(S, y, 0); p.slab(c + n * .05, n + V((0, .3, 0)), [(-w * .55, -.26), (0, -.36), (w * .55, -.26), (w * .5, .12), (0, .30), (-w * .5, .12)], .20, PL, up=(0, -1, 0), bulge=.05, bev=.03, edge=.4, dec="tealdia_glow", ds=.6)
    for s in (1, -1):
        p.on("Chest"); c, n = p.on_l(S, -.72, s * 62); p.slab(c + n * .05, n, chop(.52, .56, .26, 4), .18, PL, bulge=.04, bev=.03, edge=.4, dec="tealkey", ds=.7); p.on("Hips"); c, n = p.on_l(S, 1.02, s * 66); p.slab(c + n * .05, n, chop(.50, .50, .26, 6), .16, PL, bulge=.04, bev=.03, edge=.4)
    p.on("Hips", "Tail1", "Tail2"); p.horn([(0, 1.5, 1.36), (0, 1.68, 1.15), (0, 1.72, .95)], [.08, .055, .045], K, seg=7, n=5, glow=NC); p.on("Tail3")
    for a in (0, 2.1, 4.2): p.fur((0, 1.72, .98), (math.cos(a), math.sin(a), .1), (0, .1, -1), .36, .20, "#3fb8ab", TEALD, rows=3)
    p.on("Chest", "Neck", "Head"); p.loft([(-.95, 1.44, .70, .62, .62), (-1.25, 1.44, .64, .58, .56)], K, seg=14, glow=NC)
    p.on("Head"); p.den = 1.6
    p.loft([(-1.10, 1.46, .64, .58, .52), (-1.42, 1.46, .74, .60, .50), (-1.76, 1.32, .64, .46, .40), (-2.04, 1.18, .52, .34, .30), (-2.26, 1.12, .40, .24, .22), (-2.34, 1.11, .26, .15, .13)], lambda c, n, s: mix(K, CR, 1 if n.z < -.4 or (c.y < -2.0 and c.z < 1.12) else 0), seg=18, glow=NC)
    p.slab((0, -1.50, 1.98), (0, -.45, 1), [(0, -.32), (.30, -.08), (.26, .26), (-.26, .26), (-.30, -.08)], .14, PL, up=(0, 1, .4), bev=.025, edge=.4, dec="tealdia_glow", ds=.7)
    p.tube([(0, -2.02, 1.40), (0, -2.24, 1.66), (0, -2.26, 1.98)], [.17, .12, .015], lambda c, n, t: mix("#d9b777", "#fff3d6", min(1, t[0] * 1.3)), seg=9, n=9, edge=0); p.tube([(0, -1.76, 1.68), (0, -1.88, 1.86), (0, -1.89, 2.02)], [.11, .08, .012], lambda c, n, t: mix("#d9b777", "#fff3d6", min(1, t[0] * 1.3)), seg=8, n=7, edge=0)
    for s in (1, -1):
        p.eye(s, (s * .55, -1.72, 1.56), .185, (s * .72, -.80, .14), "#fffaf0", "#2f7fb0", ri=.74); p.ball((s * .18, -2.31, 1.16), (.045, .035, .04), "#4a5674", 6, 4); p.ball((s * .60, -1.86, 1.24), (.10, .06, .07), "#f0a08c", 8, 5)
        p.fur((s * .46, -1.22, 1.92), (s * .5, -1, .3), (s * .7, .15, 1), .58, .40, K, K2, rows=4, veins=False); p.fur((s * .48, -1.28, 1.97), (s * .5, -1, .3), (s * .7, .15, 1), .38, .22, "#ffb8ae", "#cf8088", rows=3, veins=False)
    p.tube([(x, -1.98, z) for x, z in ((-.58, 1.20), (-.42, 1.48), (0, 1.58), (.42, 1.48), (.58, 1.20), (.38, .94), (0, .88), (-.38, .94))], .038, LEA2, seg=5, n=24, closed=True, edge=0)
    p.on("Jaw"); p.loft([(-1.45, 1.06, .42, .10, .18), (-1.9, .98, .38, .08, .14), (-2.2, .96, .26, .06, .09)], CR, seg=10, glow=NC); p.den = 1
    for n, (h, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low")
        p.loft([(.18, a.y, .27, .28, .28, a.x), (.45, a.y, .27, .29, .29, a.x), (.75, a.y, .34, .38, .38, a.x), (1.12, a.y, .31, .38, .38, a.x * .93)], lambda c, m, t: mix(K2, K, .6 + .4 * m.z), seg=12, axis="z", glow=NC)
        p.on(n + "_Low"); p.tube(ell(a.x, a.y, .42, .30, .31, 10), .05, "#f0d9a0", seg=5, n=14, closed=True, flatk=1.6, edge=.2)
        paw(p, n, .58, K, "#f4ead0", cn=3, cr=.12, ch=.14, spread=44, z=.21)
    z = ride(p, S, .08, w=.96, seat=.30); reins(p, (.56, -1.94, 1.26), (.90, -1.0, 1.56), (.08, -.34, z + .22))
    return go(p, .52, drop=.5, headlow=10, tail=.8)
