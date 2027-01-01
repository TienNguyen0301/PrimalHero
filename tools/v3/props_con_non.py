# Con non cua Vua Sung Da (ngay 6, 7 cua chuong 1): long do nhu bo, dau to, mat to, sung da moi nhu, khong yen. Cung bo khoi voi thu cuoi.
# Chay: THU_OUT=<tam> PHTMP=<tam> tools/v3/ph_run.sh con_non glb con_non
from props_ph_thu import *
from props_ph_thu import _loc
ALL = {}


def con_non():
    p = new("con_non", tail=[(0, 1.00, 1.10), (0, 1.12, 1.06), (0, 1.20, .98), (0, 1.26, .88)], head=(0, -.90, 1.34)); A, AD, AL = "#b4522c", "#7c2f1c", "#dc7c42"; G, GD_, GL = "#8b8a92", "#5c5a64", "#b9b8bd"; SK, SKD = "#a8735a", "#6e4434"
    fc = shade(AD, A, AL); P0 = [(-.94, 1.10, .42, .44, .42), (-.66, 1.08, .62, .56, .54), (-.10, 1.02, .66, .54, .56), (.44, 1.02, .66, .54, .55), (.84, 1.02, .54, .46, .46), (1.06, 1.02, .30, .28, .26)]
    p.on("Hips", "Spine", "Chest"); p.loft(P0, fc, seg=20, glow=NC)
    p.on("Hips"); ring(p, P0, .74, pm(26, 54, 82, 110), .46, .40, AL, AD); ring(p, P0, .94, pm(0, 34, 68, 102), .44, .38, A, AD)
    p.on("Spine"); ring(p, P0, .30, pm(0, 30, 60, 90, 118), .48, .42, AL, A); ring(p, P0, -.12, pm(16, 48, 80, 112), .48, .42, A, AD)
    p.on("Tail1", "Tail2", "Tail3")
    for a in range(6): t = a * pi / 3; p.fur((math.cos(t) * .06, 1.08, 1.06 + math.sin(t) * .06), (math.cos(t), .5, math.sin(t)), (math.cos(t) * .3, 1, .25 + math.sin(t) * .4), .34, .22, AL, AD, **FUR)
    p.on("Chest", "Neck", "Head"); p.loft([(-.56, 1.16, .56, .54, .52), (-.96, 1.30, .56, .56, .50)], fc, seg=18, glow=NC); p.on("Head"); p.den = 1.6
    HD = [(-.74, 1.44, .56, .58, .50), (-1.00, 1.50, .74, .68, .58), (-1.28, 1.46, .74, .62, .56), (-1.50, 1.34, .60, .46, .44), (-1.70, 1.23, .44, .30, .32), (-1.82, 1.21, .28, .18, .20)]
    p.loft(HD, lambda c, n, s: mix(fc(c, n, s), SK, min(1, max(0, (-c.y - 1.50) * 5)) * .9), seg=24, glow=NC); smile(p, HD, ((-1.81, 172), (-1.77, 142), (-1.68, 122), (-1.58, 106)), "#3a2018")
    p.ball((0, -1.84, 1.31), (.15, .08, .09), SKD, 12, 8)
    hc = lambda q, m, t: mix(GD_, GL, min(1, max(0, .45 + .6 * m.z)))
    for s in (1, -1):  # hai mau sung da ngan, cong len
        p.tube([(s * .40, -1.08, 1.92), (s * .66, -1.08, 2.02), (s * .84, -1.10, 2.20), (s * .86, -1.12, 2.40)], [.19, .18, .135, .030], hc, seg=9, n=12, edge=.1)
        p.fur((s * .62, -1.02, 1.62), (s * .3, -.8, .7), (s * 1, .10, -.35), .44, .32, A, AD, rows=5, veins=False, th=.2); p.fur((s * .64, -1.07, 1.62), (s * .3, -1, .6), (s * 1, .07, -.35), .32, .18, "#e8927a", "#a85444", rows=5, veins=False, th=.1)
        for y, K in ((-1.22, (92, 116)), (-.98, (80, 106, 130))):  # long ma
            for k in K: c, n = p.on_l(HD, y, s * k); p.fur(c - n * .02, n, (n.x * .3, .7, -.75), .38, .32, AL, AD, rows=3, veins=False, th=.24, sharp=.12, lift=.30)
    for y, z, K, L in ((-1.30, 2.02, (-.12, .12), .42), (-1.12, 2.10, (-.24, 0, .24), .50), (-.92, 2.08, (-.30, -.10, .10, .30), .50), (-.72, 1.96, (-.36, 0, .36), .46)):  # mao long dung
        for x in K: p.fur((x, y, z - x * x * .9), (x * 1.5, -.5, 1), (x * 1.4, .55, .80), L, .32, AL, A, **{**FUR, "th": .34, "lift": .02})
    eyes(p, .40, -1.44, 1.56, .185, (.50, -1, .08), iris="#e8a01c", brow=None, lid=A, HD=HD)
    p.on("Jaw"); p.loft([(-1.05, .98, .36, .10, .13), (-1.42, 1.00, .34, .08, .11), (-1.70, 1.05, .22, .05, .07)], SK, seg=12, glow=NC); p.den = 1
    p.on("Chest")
    for x in (-.30, -.10, .10, .30): p.fur((x, -1.00, .88 + abs(x) * .2), (x, -1, -.1), (x * .4, -.05, -1), .40, .30, "#f0c48e", "#c07848", **FUR)
    legs(p, fc, claw=GL, R=1.06, furry=(AL, AD)); m = p.mi; p.fit(.60) if 0 else None
    return ket(p, .60, .1, 1.5, dict(drop=.5, headlow=4, tail=1.0))


ALL["con_non"] = con_non
DIR = os.environ.get("THU_OUT", CRE)
