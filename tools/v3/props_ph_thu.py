# 18 thu cuoi them sau, dung tung bo phan that trong Blender nhu Lon Gai va Te Giac (props_ph_v4b.py): than, dau, mat, sung, chan, yen la khoi rieng.
# Hinh theo to 6 goc concepts/v11/model/mt_*_turnaround.png. Chay: PHTMP=<tam> tools/v3/ph_run.sh ph_thu glb mount_icebear
import os, json
from mathutils import Euler
from ph_lib import *
import props_ph_mount as MO
from props_ph_v4b import zz
from props_ph_cre import PH as PH0, NC, REN, chop, bone_q
from prop_lib import _xy, _ss
import bmesh
DIR = os.environ.get("THU_OUT", CRE); TEX = int(os.environ.get("THU_TEX", 1024))  # THU_OUT: xuat ra cho khac; THU_TEX=256: dung nhap cho nhanh
ALL = {}
IV, IVD, LT, LT2, GD, GDD = "#f3dfb4", "#c08f56", "#7a4229", "#56301f", "#f0b43c", "#a8621a"
bone = lambda q, m, t: mix("#cf9f60", IV, min(1, max(0, .45 + .7 * m.z)))
R4 = dict(f=(.43, -.60, .84, .10, .46, .18), b=(.44, .74, .84, -.10, .46, .18))


class PH(PH0):
    def on_l(self, S, y, a, pw=2.3): return super().on_l(sorted(S), y, a, pw)  # lat cat xep nguoc (dau) van tra dung diem
    da = None; dk = 1.0; ao2 = .11  # da: lop ve da phu len than, dau, chan (vay, long, nut, da)
    def tube(self, pts, r, col, **kw):  # ong nam trong mat phang doc (duoi) thi lay truc ngang lam chuan, khong bi that o doan dung dung
        if len({round(q[0], 6) for q in pts}) == 1 and "up" not in kw: kw["up"] = (1, 0, 0)
        super().tube(pts, r, col, **kw)

    def loft(self, S, col, seg=14, pw=2.3, axis="y", tron=False, **kw):  # nhu loft cu, them toa do trai doc than de ve da lien mach
        if axis == "y" and len(S) >= 5 and S[-1][0] > .85 and S[-1][2] > .2 and self.den == 1: e = S[-1]; S = list(S) + [(e[0] + .13, e[1], e[2] * .72, e[3] * .72, e[4] * .72), (e[0] + .19, e[1], e[2] * .34, e[3] * .34, e[4] * .34)]  # mong bo tron
        if tron or not self.da or kw.get("glow") is not NC: return super().loft(S, col, seg=seg, pw=pw, axis=axis, **kw)
        bm = bmesh.new(); st = bm.loops.layers.uv.new("st"); R = []; per = 0
        for q in S:
            y, z, rx, up, dn = q[:5]; x0 = q[5] if len(q) > 5 else 0; r = []; per = max(per, pi * (rx + (up + dn) / 2))
            for i in range(seg):
                a = 2 * pi * i / seg + pi / 2; k = (abs(math.cos(a)) ** pw + abs(math.sin(a)) ** pw) ** (-1 / pw); x, h = x0 + math.cos(a) * k * rx, z + math.sin(a) * k * (up if math.sin(a) > 0 else dn); r.append(bm.verts.new((x, y, h) if axis == "y" else (x, h, y)))
            R.append(r)
        k = {"vay": .82, "long": 1.05, "nut": 1.15, "da": 1.0}[self.da] * self.dk * (.72 if self.den > 1 else 1); m = max(1, round(per / k)); L = [0]; sg = -1 if axis == "z" else 1
        for a, b in zip(S, S[1:]): L.append(L[-1] + math.hypot(b[0] - a[0], ((b[2] - a[2]) + (b[1] - a[1])) * .6))
        for j, (A, B) in enumerate(zip(R, R[1:])):
            for i in range(seg):
                f = bm.faces.new([A[i], A[(i + 1) % seg], B[(i + 1) % seg], B[i]])
                for l, uv in zip(f.loops, ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))): l[st].uv = (uv[0] / seg * m, sg * L[uv[1]] / k + 40)
        bm.faces.new(R[0]); bm.faces.new(R[-1]); bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        if bm.calc_volume(signed=True) < 0: bmesh.ops.reverse_faces(bm, faces=bm.faces)
        kw.setdefault("edge", 0); kw.setdefault("var", .03); kw["dec"] = list(kw.get("dec") or ()) + [("s_" + self.da, lambda q, m, t: t if t[1] > 1 else None)]; self.put(bm, col, flat=False, **kw)

    khan = 0; kf = None  # danh dau mat khan yen de thu_yen.py nhuom dung cho

    def put(self, bm, *a, **k):
        n = len(self.F); super().put(bm, *a, **k); self.kf = (self.kf or []) + [self.khan] * (len(self.F) - n)

    def hook(self, ob):
        super().hook(ob); ob.data.attributes.new("khan", "INT", "FACE").data.foreach_set("value", self.kf)

    def done(self):
        super().done(); me = self.me; uv = me.uv_layers["UVMap"].data; T = [[tuple(uv[l].uv) for l in q.loop_indices] for q, a in zip(me.polygons, me.attributes["khan"].data) if a.value]
        if os.path.isabs(DIR): json.dump([[[round(x, 5) for x in v] for v in t] for t in T], open(os.path.join(DIR, self.name + "_khan.json"), "w"))


def thu(f):
    ALL[f.__name__] = f; return f


def shade(d, m, l):  # mau than: toi duoi bung, sang tren lung
    return lambda c, n, s: mix(mix(d, m, min(1, max(0, .80 + .55 * n.z))), l, max(0, n.z - .45) * .55)


def yen(p, P0, y0, gem="#25b8a8", w=.78, fr=None, kx=1.0):  # yen theo Than Lan: dem da cuon hai dau, day thung xau khuc xuong, ngoc thoi tren khan; tra ve do cao mat yen
    top = p.on_l(P0, y0, 0)[0].z; p.on("Spine"); fr = fr or bone; X = .47 * kx; le = lambda c, n, s: mix("#4e281c", "#a4614a", min(1, max(0, .48 + .55 * n.z)))
    q = [p.on_l(P0, y0 - .30, k) for k in range(-180, 181, 15)]; p.flap([c + n * .035 for c, n in q], [n for c, n in q], .20, LT, LT2, th=.045, prof=[1] * 5)
    q = [p.on_l(P0, y0, k) for k in range(-66, 67, 11)]; p.flap([c + n * .04 for c, n in q], [n for c, n in q], w * 1.10, LT2, "#3c1f16", prof=[1] * 5, th=.05)
    q = [p.on_l(P0, y0, k) for k in range(-50, 51, 10)]; p.flap([c + n * .09 for c, n in q], [n for c, n in q], w * .96, "#8a4c34", LT, prof=[1] * 5, th=.06)
    p.loft([(y0 - .36, top + .08, .24 * kx, .11, .10), (y0 - .20, top + .08, .35 * kx, .11, .10), (y0 + .06, top + .07, .38 * kx, .09, .10), (y0 + .26, top + .08, .36 * kx, .13, .10), (y0 + .38, top + .10, .26 * kx, .16, .10)], le, seg=16)
    for y, r, hi, ln in ((y0 - .42, .105, .06, -.10), (y0 + .44, .130, .13, .12)):  # hai cuon da, moi cuon hai lop
        for k_, g, a1 in ((1, 1, 82), (.74, .62, 66)):
            A = [math.radians(k) for k in range(-a1, a1 + 1, a1 // 6)]; p.tube([(math.sin(a) * X * .98, y + ln * (.2 + .8 * math.cos(a)) * (1 if g == 1 else .1) - (0 if g == 1 else ln * .5), top - .14 + math.cos(a) * (.24 + hi) * (1 if g == 1 else .92)) for a in A], [r * g * (.72 + .40 * math.cos(a)) for a in A], lambda q, m, t: mix(le(q, m, t), "#3c1f16", .45 if (t[0] * 9) % 1 < .07 else 0), seg=9, n=18, edge=0)
    for s in (1, -1):
        c, n = p.on_l(P0, y0 + .03, s * 50); c2, n2 = p.on_l(P0, y0 + .03, s * 80); m = (n + n2).normalized(); u = (c - c2).normalized(); o = c + n * .15; e = [p.on_l(P0, y, s * 47) for y in (y0 - .46, y0 - .24, y0 + .26, y0 + .48)]
        p.rope([e[0][0] + e[0][1] * .13, e[1][0] + e[1][1] * .15 - u * .04, o + m * .02 - u * .05, e[2][0] + e[2][1] * .15 - u * .04, e[3][0] + e[3][1] * .13], r=.045, n=14)
        for (k, kn), R_ in zip((e[0], e[1], e[2], e[3]), (.085, .070, .070, .085)): p.ball(k + kn * .14 - u * .02, (R_, R_ * 1.15, R_), fr if fr is not bone else (lambda c, n, t: mix("#cf9f60", IV, min(1, max(0, .5 + .6 * n.z)))), 9, 6)
        PL = [(-.30, .20), (.30, .20), (.29, -.27), (0, -.54), (-.29, -.27)]; o2 = o - u * .32
        p.slab(o2, m, PL, .06, "#e2d6ae", up=tuple(u), bev=.015, edge=.4); p.khan = 1; p.slab(o2 + m * .035, m, [(x * .80, y * .82) for x, y in PL], .05, zz(TEALD, "#1f9488"), up=tuple(u), bev=.008, edge=.2)
        for w_, col, h in ((.150, "#e2d6ae", .062), (.104, "#1c867b", .070), (.050, "#e2d6ae", .078)): p.slab(o2 - u * .10 + m * h, m, [(0, -w_), (w_, 0), (0, w_), (-w_, 0)], .02, col, up=tuple(u), bev=0, edge=0)
        p.khan = 0; g = o + m * .06 - u * .06
        for k, col, h in ((.185, fr if fr is not bone else zz("#c9a878", "#f3e2bc"), 0), (.108, gem, .05)): p.slab(g + m * h, m, [(0, -k * 1.1), (k, 0), (0, k * 1.1), (-k, 0)], .07, (lambda c, n, t: mix(gem, "#d8fff4", min(1, max(0, .1 + .6 * n.z)))) if h else col, up=tuple(u), bev=.014 if not h else .03, edge=.4, **(dict(glow=.12) if h else {}))
    return top + .15


def legs(p, col, claw="#6a5550", R=1.0, furry=None, toe=3):  # chan tru tron, mong
    for n, (h, k, a, par) in p.legs.items():
        q = R if a.y < 0 else R * 1.08; p.on(par, n + "_Up", n + "_Low")
        p.loft([(.03, a.y, .25 * R, .27 * R, .27 * R, a.x), (.14, a.y, .275 * R, .30 * R, .30 * R, a.x), (.34, a.y, .235 * R, .25 * R, .25 * R, a.x), (.58, a.y, .27 * q, .31 * q, .31 * q, a.x), (.86, a.y, .29 * q, .36 * q, .36 * q, a.x * .98), (1.06, a.y, .22, .28, .28, a.x * .86)], col, seg=15, axis="z", glow=NC)
        if furry:
            p.on(n + "_Low"); m = 8
            for i in range(m): b = (i + .5) * 2 * pi / m; p.fur((a.x + math.cos(b) * .235 * R, a.y + math.sin(b) * .26 * R, .46), (math.cos(b), math.sin(b), .1), (math.cos(b) * .18, math.sin(b) * .18, -1), .30, .25, *furry, rows=4, veins=False, th=.22, lift=.02, sharp=.12)
            p.on(n + "_Up")
            for i in range(m): b = i * 2 * pi / m; o = 1 if a.x > 0 else -1; d = math.cos(b) * o; p.fur((a.x + math.cos(b) * .275 * q, a.y + math.sin(b) * .32 * q, .76), (math.cos(b), math.sin(b), .1), (math.cos(b) * .12, math.sin(b) * .12, -1), .32, .28, *furry, rows=4, veins=False, th=.22, lift=.02, sharp=.12) if d > -.3 else None
        p.on(n + "_Foot")
        for i in range(toe): x = i - (toe - 1) / 2; p.ball((a.x + x * .155 * R, a.y - (.245 - abs(x) * .05) * R, .080), (.085 * R, .10 * R, .085), claw, 9, 6, zmin=0)


def eyes(p, x, y, z, r, n, iris="#8a4a18", brow=None, ang=.10, look=.04, lid="#c8b8b6", HD=None, off=None):  # mat khoi that, moi ben mot con
    if HD:  # dat mat ngay tren mat dau, khong lun
        q = min((p.on_l(HD, y, a)[0] for a in range(10, 150)), key=lambda q: (q.x - x) ** 2 + (q.z - z) ** 2); x, y, z = q + V(n).normalized() * r * ((.10 if r > .115 else -.12) if off is None else off)
    p.mi = dict(p=(x, y, z), n=n, r=r, lid=lid)
    for s in (1, -1):
        p.eye(s, (s * x, y, z), r, (s * n[0], n[1], n[2]), "#fff2dc", iris, ri=.80, look=(-s * look, 0))
        if brow: Q = [(-.17, .02 - ang * .3), (.17, .06 + ang * .5), (.17, -.04 + ang * .3), (-.16, -.075 - ang * .3)]; p.slab((s * (x - .015), y - .04, z + r * 1.12), (s * n[0] * .8, n[1], .55), Q if s > 0 else [(-a, b) for a, b in Q], .09, brow, bev=.02, edge=.2)


def ket(p, k, y0, z, q=None, **kw):  # phong ve co that, giu idle + run, ghi cho ngoi va cho dat mi mat
    q = q or dict(drop=.5, headlow=6, tail=1.0); MO.go(p, k, **q) if q.get("drop") is not None else p.fit(k); m = p.mi
    os.makedirs(DIR if os.path.isabs(DIR) else ".", exist_ok=True); g = lambda v, a=1: [round(v[0] * a, 4), round(v[2] * a, 4), round(-v[1] * a, 4)]
    if os.path.isabs(DIR): json.dump(dict(seat=round(z * k + .07, 3), back=round(y0 * k, 3), eye=dict(p=g(m["p"], k), n=g(m["n"]), r=round(m["r"] * k, 4), lid=m["lid"])), open(os.path.join(DIR, p.name + ".json"), "w"))
    return p


# ---------------- hoa van lap ----------------
def _dom(P, col, a=.9, n=256):  # dom tron meo, lap lien mach
    x, y = _xy(n); o = np.zeros((n, n, 4)); o[..., :3] = srgb(col)
    for i, (cx, cy, rx, ry) in enumerate(P):
        dx = (x - cx + .5) % 1 - .5; dy = (y - cy + .5) % 1 - .5; d = np.hypot(dx / rx, dy / ry) + .12 * np.sin(3 * np.arctan2(dy, dx) + i); o[..., 3] = np.maximum(o[..., 3], (1 - _ss(.86, 1.05, d)) * a)
    return o


def _hoa(n=512):  # dom bao: hoa xanh ngoc nhuy do, xen dom nho
    x, y = _xy(n); o = np.zeros((n, n, 4))
    for cx, cy, r, k in ((.25, .25, .17, 1), (.75, .75, .17, 1), (.76, .24, .09, 0), (.24, .76, .09, 0)):
        dx = (x - cx + .5) % 1 - .5; dy = (y - cy + .5) % 1 - .5; d = np.hypot(dx, dy) / r; a = np.arctan2(dy, dx); e = .80 + .20 * np.cos(a * 6 if k else a * 4)
        for w, col in ((1.16, "#7a4a14"), (1.0, "#5f9a2c" if k else "#6f7a2a"), (.55, "#8fc84a"), (.30, "#c8402c")):
            if not k and w < 1: continue
            m = 1 - _ss(w * e * .95, w * e * 1.03, d); o[..., :3] = o[..., :3] * (1 - m[..., None]) + srgb(col) * m[..., None]; o[..., 3] = np.maximum(o[..., 3], m * .95)
    return o


def _soc(col, n=256, w=.21):  # soc luon song
    x, y = _xy(n); u = (x + .09 * np.sin(2 * pi * y) + .04 * np.sin(6 * pi * y)) % 1; o = np.zeros((n, n, 4)); o[..., :3] = srgb(col); k = w * (.75 + .35 * np.sin(4 * pi * y + 1)); o[..., 3] = 1 - _ss(k * .88, k, abs(u - .5)); return o


def _nham(seed=4, n=512, k=9):  # khe nham thach phat sang, lap lien mach
    r = np.random.default_rng(seed); P = r.random((k, 2)); x, y = _xy(n); D = np.sort(np.stack([np.hypot(x - a - i, y - b - j) for a, b in P for i in (-1, 0, 1) for j in (-1, 0, 1)]), 0); d = D[1] - D[0]
    o = np.zeros((n, n, 4)); t = 1 - _ss(.0, .018, d); o[..., :3] = srgb("#e8500c") * (1 - t[..., None]) + srgb("#ffc440") * t[..., None]; o[..., 3] = 1 - _ss(.015, .026, d); return o


def _phu(g, n):  # do sang -1..1 thanh lop phu den / kem
    o = np.zeros((n, n, 4)); o[..., :3] = np.where((g > 0)[..., None], srgb("#fff0cf"), srgb("#1c1014")); o[..., 3] = np.clip(abs(g), 0, .75); return o


def _o(nx, ny, seam, lite, dark, jit=.20, seed=3, n=512):  # mang vay / da nut: moi o sang giua, vien toi, mep tren bat sang
    r = np.random.default_rng(seed); x, y = _xy(n); P = [((i + .5 + .5 * (j % 2) + r.uniform(-jit, jit)) / nx % 1, (j + .5 + r.uniform(-jit, jit)) / ny) for j in range(ny) for i in range(nx)]; D = []
    for a, b in P: dx = (x - a + .5) % 1 - .5; dy = (y - b + .5) % 1 - .5; D.append(np.hypot(dx * nx, dy * ny))
    D = np.stack(D, 0); i = D.argmin(0); q = np.sort(D, 0); d = q[1] - q[0]; tone = r.uniform(-.10, .10, len(P))[i]; dy = (y - np.array([b for a, b in P])[i] + .5) % 1 - .5
    g = tone + lite * (1 - _ss(.0, .55, q[0])) + lite * .9 * _ss(seam, seam * 1.6, d) * (1 - _ss(seam * 1.9, seam * 3.4, d)) * (dy < 0); return _phu(np.where(d < seam * 1.5, -dark * (1 - _ss(seam * .5, seam * 1.5, d)) + g * _ss(seam * .5, seam * 1.5, d), g), n)


def _loc(n=512, seed=5, k=34):  # lon long: nhung ngon long nho roi rac, ngon ve sau (v tang), bong toi ngay duoi ngon
    r = np.random.default_rng(seed); x, y = _xy(n); g = .05 * np.sin(2 * pi * (x * 3 + .5 * np.sin(2 * pi * y))) * np.sin(2 * pi * (2 * y + .3 * np.sin(4 * pi * x))); P = []
    while len(P) < k:  # rai deu, khong thanh hang
        q = max(r.random((14, 2)), key=lambda q: min([np.hypot((q[0] - a + .5) % 1 - .5, ((q[1] - b + .5) % 1 - .5) * .7) for a, b in P] or [1])); P.append(tuple(q))
    for a, b in P:
        L = r.uniform(.15, .24); w = r.uniform(.045, .070); bend = r.uniform(-.05, .05); v = ((y - b + .5) % 1 - .5) / L; du = (x - a + .5) % 1 - .5 - bend * v ** 2
        for off, wd, val in ((.10, 1.12, -.30), (0, 1.0, .13)):
            t = v - off; prof = wd * w * np.clip(1 - np.clip(t, 0, 1) ** 1.8, 0, 1); m = (t > 0) & (t < 1); e = _ss(-.010, .006, prof - abs(du)); f = e * m * _ss(.05, .55, t); g = g * (1 - f) + val * f
    return _phu(g, n)


MOTIF["s_vay"] = lambda: _o(4, 4, .055, .17, .52)
MOTIF["s_nut"] = lambda: _o(3, 3, .050, .16, .60, jit=.34, seed=8)
MOTIF["s_long"] = _loc
MOTIF["s_da"] = lambda: _phu(_dom([(.2, .22, .05, .05), (.62, .14, .07, .06), (.42, .52, .04, .05), (.86, .46, .06, .05), (.14, .76, .06, .05), (.66, .82, .05, .06), (.36, .92, .03, .03), (.9, .72, .03, .03)], "#ffffff")[..., 3] * .26, 256)
REPEAT.update({"s_vay", "s_nut", "s_long", "s_da"})
MOTIF["spots"] = lambda: _dom([(.2, .22, .10, .13), (.62, .14, .12, .08), (.42, .52, .11, .12), (.86, .46, .09, .12), (.14, .76, .11, .09), (.66, .82, .12, .11)], "#8a5630")
MOTIF["rosette"] = _hoa
MOTIF["goldstripe"] = lambda: _soc("#e6a433")
MOTIF["nham_glow"] = _nham
BOLT = [(.62, 1.0), (.34, .56), (.58, .54), (.38, .02)]
MOTIF["bolt"] = lambda: stroke([BOLT], .085, "#f6bc3c", "#8a5a14")
SPI = [(.5 + math.cos(a) * r, .5 + math.sin(a) * r) for a, r in [(i * .5, .42 - i * .022) for i in range(17)]]
MOTIF["xoan"] = lambda: stroke([SPI], .055, "#f0a040", "#8a5a24")
MOTIF["xoankem"] = lambda: stroke([SPI], .060, "#f6e6c4", "#8a4a20")
REPEAT.update({"spots", "rosette", "goldstripe", "nham_glow"})
gold = lambda q, m, t: mix("#b06a18", "#f8c94e", min(1, max(0, .5 + .6 * m.z)))
goldf = lambda c, n, s: mix("#b06a18", "#f8c94e", min(1, max(0, .5 + .6 * n.z)))
HOOF, CR = "#4f3a34", "#f0dcb8"
FUR = dict(rows=4, veins=False, th=.20, sharp=.10, lift=.04)
KH = dict(rows=3, veins=False, th=.20, sharp=.10, lift=.04)
pm = lambda *a: [x for k in a for x in ((k, -k) if k else (0,))]


def new(name, f=None, b=None, tail=None, neck=(0, -.70, 1.22), head=(0, -.98, 1.26), jaw=(0, -1.2, 1.00), hips=(0, .72, 1.16), chest=(0, -.42, 1.18), u=.72, face=(0, -1.6, 1.3), da="long"):
    p = PH(name, edge=.02); p.da = da; p.tex = TEX; p.u = u; p.face = face; p.rig4(f or R4["f"], b or R4["b"], tail or [(0, 1.06, 1.20), (0, 1.22, 1.18), (0, 1.36, 1.12), (0, 1.50, 1.04)], neck, head, jaw, hips, chest); return p


def ring(p, P, y, K, L, W, ca, cb, d=(0, .75, -.70), **kw):  # mot vong chum long om than
    for k in K: c, n = p.on_l(P, y, k); p.fur(c - n * .02, n, V(d) + V((n.x * .15, 0, 0)), L, W, ca, cb, **{**FUR, **kw})


def smile(p, HD, Y, col="#4a3028", w=.018):  # duong mieng
    for s in (1, -1): p.tube([p.on_l(HD, y, s * k)[0] + p.on_l(HD, y, s * k)[1] * .008 for y, k in Y], [w * .6] + [w] * (len(Y) - 2) + [w * .5], col, seg=5, n=10)


def ear(p, c, r, col, inn, roll=16, pitch=-8):  # tai tron
    for s in (1, -1): q = Euler((math.radians(pitch), 0, math.radians(s * roll))).to_matrix(); e = V((s * c[0], c[1], c[2])); p.ball(e, (r, r * .55, r), col, 14, 9, M=q); p.ball(e + q @ V((0, -r * .32, -r * .06)), (r * .64, r * .34, r * .64), inn, 12, 8, M=q)


def leafear(p, c, d, L, W, col, dark, inn, n=(.35, -1, .15)):  # tai nhon hai lop
    for s in (1, -1): o = V((s * c[0], c[1], c[2])); m = V((s * n[0], n[1], n[2])).normalized(); D = (s * d[0], d[1], d[2]); p.fur(o, m, D, L, W, col, dark, rows=5, veins=False, th=.22, lift=.05); p.fur(o + m * W * .14 + V(D).normalized() * L * .06, m, D, L * .74, W * .60, inn[0], inn[1], rows=5, veins=False, th=.10, lift=.05)


def dia(p, c, n, w, cols, k=1.0):  # hinh thoi long nhau tren mat
    n = V(n).normalized(); c = V(c)
    for i, (q, col) in enumerate(zip((1, .66, .32), cols)): p.slab(c + n * (.010 + i * .010), n, [(0, -w * q * k), (w * q, 0), (0, w * q * k), (-w * q, 0)], .026, col, bev=0, edge=0)


def ngoc(p, c, n, w, col="#1fae5a", k=1.25, glow=.25):  # ngoc thoi khung vang
    n = V(n).normalized(); c = V(c); p.slab(c, n, [(0, -w * k), (w, 0), (0, w * k), (-w, 0)], w * .42, gold, bev=w * .10, edge=.3)
    p.slab(c + n * w * .24, n, [(0, -w * .66 * k), (w * .66, 0), (0, w * .66 * k), (-w * .66, 0)], w * .34, lambda q, m, t: mix(col, "#b8ffd0", min(1, max(0, .15 + .7 * m.z))), ins=.45, bev=0, edge=0, glow=glow, flat=True)


def cuff(p, z, r, h, col=gold, ry=None, rims=None, dec=None):  # vong co chan
    for n, (H_, k, a, par) in p.legs.items():
        p.on(n + "_Low"); ry_ = ry or r * 1.06; p.loft([(z - h / 2, a.y, r * .96, ry_ * .96, ry_ * .96, a.x), (z - h / 2 + .015, a.y, r, ry_, ry_, a.x), (z + h / 2 - .015, a.y, r, ry_, ry_, a.x), (z + h / 2, a.y, r * .95, ry_ * .95, ry_ * .95, a.x)], col, seg=14, axis="z", dec=[p.dec(dec, (a.x + (r if a.x > 0 else -r), a.y - .04, z), (1 if a.x > 0 else -1, -.2, 0), h * .92, lim=.35), p.dec(dec, (a.x, a.y - ry_, z), (0, -1, 0), h * .92, lim=.6)] if dec else ())
        if rims:
            for q in (-1, 1): p.tube(ell(a.x, a.y, z + q * h / 2, r * 1.02, ry_ * 1.02, 12), .028, rims, seg=5, n=14, closed=True, edge=0)


def hoof(p, col=HOOF, k=1.0):  # mong che doi
    for n, (H_, kn, a, par) in p.legs.items():
        p.on(n + "_Foot")
        for s in (1, -1): p.H([(a.x + (s * .012 + dx * s) * k, a.y + dy * k, z * k) for dx, dy, z in ((0, -.27, 0), (.17, -.25, 0), (.20, .11, 0), (0, .15, 0), (.01, -.19, .22), (.15, -.15, .23), (.17, .11, .23), (0, .13, .23))], col, bev=.02, edge=.5)


def coc(p, col, R=1.0, dec=()):  # chan thu dat mong, bap to phia tren
    for n, (H_, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low"); p.loft([(.16, a.y, .175 * R, .19 * R, .19 * R, a.x), (.36, a.y, .19 * R, .21 * R, .21 * R, a.x), (.62, a.y, .26 * R, .30 * R, .30 * R, a.x), (.88, a.y, .28 * R, .35 * R, .35 * R, a.x * .97), (1.04, a.y, .22 * R, .28 * R, .28 * R, a.x * .88)], col, seg=14, axis="z", glow=NC, dec=dec)


def manh(p, col, z1, R=1.0, dec=()):  # chan thon dai (linh duong, ngua van, huou)
    for n, (H_, k, a, par) in p.legs.items():
        f = a.y < 0; p.on(par, n + "_Up", n + "_Low"); p.loft([(.16, a.y, .125 * R, .135 * R, .135 * R, a.x), (.34, a.y, .115 * R, .125 * R, .125 * R, a.x), (k.z, k.y * .5 + a.y * .5, .145 * R, .165 * R, .165 * R, a.x), (z1 * .82, a.y, .19 * R, (.25 if f else .31) * R, (.25 if f else .31) * R, a.x * .98), (z1 * 1.12, a.y, .16 * R, .24 * R, .24 * R, a.x * .80)], col, seg=13, axis="z", glow=NC, dec=dec)


def curl(p, c, n, r, col, w=.07, turn=1.55, s=1, a0=0.0):  # loc xoan
    q = Euler((0, 0, 0)).to_matrix(); n = V(n).normalized(); u = V((0, 0, 1)); u = (u - n * u.dot(n)).normalized() if abs(n.z) < .98 else V((0, 1, 0)); t = u.cross(n); c = V(c); m = 9
    p.tube([c + (t * math.cos(a) * s + u * math.sin(a)) * r * (1 - .80 * i / m) + n * w * (.2 + .9 * i / m) for i, a in [(i, a0 + 2 * pi * turn * i / m) for i in range(m + 1)]], [w * .30, w * .9, w * 1.1, w * 1.1, w, w, w * .95, w * .9, w * .85, w * .8], col, seg=6, n=16, edge=0)


@thu
def mount_icebear():
    p = PH("mount_icebear", edge=.02); p.da = "long"; p.tex = TEX; p.u = .72; p.face = (0, -1.6, 1.3)
    W, WD, WL, IC, IC2, NO = "#ebe1dc", "#c8b8b6", "#fffaf5", "#2aa8ee", "#8fe4ff", "#4a3634"
    p.rig4(R4["f"], R4["b"], [(0, 1.06, 1.12), (0, 1.16, 1.12), (0, 1.26, 1.08), (0, 1.36, 1.00)], (0, -.70, 1.22), (0, -.98, 1.26), (0, -1.2, 1.00), (0, .72, 1.16), (0, -.42, 1.18))
    fc = shade(WD, W, WL); P0 = [(-1.00, 1.18, .48, .48, .46), (-.72, 1.18, .66, .62, .56), (-.10, 1.14, .70, .62, .58), (.50, 1.15, .74, .64, .60), (.92, 1.14, .64, .56, .52), (1.18, 1.12, .36, .34, .32)]
    b = bone_q(-.25, .45); p.on("Hips", "Spine", "Chest"); p.loft(P0, fc, seg=22, glow=NC); f = dict(rows=3, veins=False, th=.18, sharp=.12, lift=.03)
    for y, K in ((.86, (-125, -98, -71, -44, -18, 18, 44, 71, 98, 125)), (1.06, (-110, -78, -46, -15, 15, 46, 78, 110))):
        for k in K: c, n = p.on_l(P0, y, k); p.on("Hips"); p.fur(c - n * .02, n, (n.x * .1, .75, -.75), .36, .30, WL, WD, **f)
    p.on("Tail1", "Tail2", "Tail3"); p.ball((0, 1.24, 1.12), (.17, .20, .20), W, 12, 8)
    for a in range(6): t = a * pi / 3; p.fur((math.cos(t) * .13, 1.28, 1.12 + math.sin(t) * .13), (math.cos(t), .5, math.sin(t)), (-math.cos(t) * .2, .8, -.8), .28, .20, WL, WD, **f)
    # dau tron to, mom ngan
    p.on("Chest", "Neck", "Head"); p.loft([(-.62, 1.24, .58, .54, .52), (-1.02, 1.32, .58, .56, .50)], fc, seg=20, glow=NC); p.on("Head"); p.den = 1.6
    HD = [(-.84, 1.38, .52, .50, .46), (-1.08, 1.42, .66, .58, .54), (-1.34, 1.38, .64, .52, .52), (-1.54, 1.28, .50, .38, .40), (-1.74, 1.20, .34, .25, .26), (-1.94, 1.18, .27, .20, .20), (-2.02, 1.18, .16, .12, .12)]
    p.loft(HD, fc, seg=24, glow=NC); p.ball((0, -2.02, 1.29), (.150, .095, .105), NO, 12, 8); p.ball((0, -2.09, 1.33), (.06, .03, .03), "#8a706c", 8, 5)
    for s in (1, -1):
        p.tube([p.on_l(HD, y, s * k)[0] + p.on_l(HD, y, s * k)[1] * .008 for y, k in ((-1.97, 172), (-1.93, 145), (-1.82, 122), (-1.70, 108), (-1.60, 98))], [.012, .018, .019, .017, .009], NO, seg=5, n=11)
        e = V((s * .46, -1.02, 1.93)); q = Euler((math.radians(-8), 0, math.radians(s * 16))).to_matrix(); p.ball(e, (.205, .11, .205), W, 14, 9, M=q); p.ball(e + q @ V((0, -.065, -.015)), (.130, .070, .130), "#d8685c", 12, 8, M=q)
        for y, K in ((-1.28, (84, 106, 128)), (-1.06, (66, 88, 110, 132))):  # rau ma
            for k in K: c, n = p.on_l(HD, y, s * k); p.fur(c - n * .02, n, (n.x * .3, .75, -.70), .36, .30, WL, WD, rows=3, veins=False, th=.24, sharp=.12, lift=.45)
    for x in (-.24, 0, .24): p.fur((x, -1.30, .93 + abs(x) * .2), (0, -1, -.3), (x * .5, .15, -1), .30, .26, WL, WD, **f)
    eyes(p, .325, -1.545, 1.475, .150, (.46, -1, .12), brow="#a8979a")
    ice = lambda c, d, L, r: p.crystal(V(c), V(c) + V(d).normalized() * L, r, col=(IC, IC2), seg=6, glow=.25, edge=.6) if 0 else p.crystal(V(c), V(c) + V(d).normalized() * L, r, col=(IC, IC2), seg=6, glow=.25)
    ice((0, -1.00, 1.88), (0, .55, 1), .74, .150)
    for s in (1, -1): ice((s * .20, -1.10, 1.90), (s * .5, .15, 1), .38, .095); ice((s * .24, -.86, 1.86), (s * .45, .9, .8), .42, .095)
    p.on("Jaw"); p.loft([(-1.10, .98, .38, .10, .14), (-1.50, 1.00, .34, .08, .12), (-1.84, 1.03, .20, .06, .08)], W, seg=12, glow=NC); p.den = 1
    p.on("Chest")  # vong co nanh va tinh the vai
    p.tube([(math.sin(a) * .69, -.92 - math.cos(a) * .22, .96 - math.cos(a) * .10 + (1 - math.cos(a)) * .16) for a in [math.radians(k) for k in range(-100, 101, 20)]], .060, LT, seg=7, n=20)
    for x, L in ((-.42, .26), (-.22, .32), (0, .40), (.22, .32), (.42, .26)): y = -1.17 + abs(x) * .22; p.fang((x, y, .92 + abs(x) * .10), (x, y - .05, .92 - L + abs(x) * .10), .115, bend=(0, -.05, 0), col="#f0c98a")
    for s in (1, -1): ice((s * .66, -.78, .98), (s * .30, -.15, 1), .46, .115); ice((s * .68, -.70, .98), (s * .35, .65, .8), .42, .100); ice((s * .66, -.88, .98), (s * .35, -.75, .55), .32, .085)
    legs(p, fc, furry=(WL, WD), R=1.06); y0 = .16; z = yen(p, P0, y0)
    p.on("Hips")
    for x, L, r in ((0, .46, .125), (.28, .36, .10), (-.28, .36, .10)): c, n = p.on_l(P0, y0 + .62, x * 130); ice(c - n * .04, (x * 1.2, .55, 1), L, r)
    return ket(p, .60, y0, z)


HB = [(-1.00, 1.18, .46, .46, .44), (-.72, 1.18, .62, .58, .54), (-.10, 1.14, .68, .60, .56), (.50, 1.15, .70, .60, .57), (.92, 1.14, .60, .54, .50), (1.16, 1.14, .34, .32, .30)]  # than thu chac dam


@thu
def mount_goat():
    p = new("mount_goat"); A, AD, AL, C1, C2, HN = "#b98f66", "#8a6545", "#d9b88c", "#f2dcb0", "#c9a472", "#8f7f78"; fc = shade(AD, A, AL)
    p.on("Hips", "Spine", "Chest"); p.loft(HB, fc, seg=20, glow=NC)
    p.on("Hips"); ring(p, HB, .80, pm(30, 58, 86, 114), .40, .32, AL, AD); ring(p, HB, 1.02, pm(0, 34, 68, 100), .40, .32, A, AD)
    p.on("Chest"); ring(p, HB, -.62, pm(62, 92, 122), .42, .34, AL, AD, d=(0, .5, -.9)); p.on("Tail1", "Tail2", "Tail3")
    for a in range(5): t = a * 2 * pi / 5; p.fur((math.cos(t) * .08, 1.12, 1.28 + math.sin(t) * .06), (math.cos(t), .3, math.sin(t)), (math.cos(t) * .25, .9, .15 - .3 * math.sin(t)), .42, .26, AL, AD, **FUR)
    p.on("Chest", "Neck", "Head"); p.loft([(-.62, 1.24, .54, .52, .50), (-1.02, 1.36, .50, .48, .48)], fc, seg=18, glow=NC); p.on("Head"); p.den = 1.6
    HD = [(-.84, 1.46, .40, .42, .40), (-1.06, 1.50, .50, .48, .46), (-1.32, 1.46, .47, .42, .44), (-1.54, 1.35, .36, .30, .33), (-1.76, 1.27, .27, .20, .23), (-1.90, 1.26, .17, .12, .14)]; fh = lambda c, n, s: mix(fc(c, n, s), C1, min(1, max(0, (-c.y - 1.50) * 3)))
    p.loft(HD, fh, seg=22, glow=NC); p.slab((0, -1.905, 1.32), (0, -1, .35), [(-.12, .05), (.12, .05), (.07, -.05), (0, -.09), (-.07, -.05)], .07, "#4a3430", bulge=.03, bev=.015, edge=.2); smile(p, HD, ((-1.89, 168), (-1.84, 142), (-1.74, 122), (-1.64, 108)))
    ridge = lambda q, m, t: mix(mix("#6b5c56", "#a8978c", .5 + .5 * m.z), "#5a4c48", .55 if (t[0] * 15) % 1 < .24 else 0)
    for s in (1, -1):  # sung xoan oc to
        p.tube([(s * (.20 + .40 * min(1, i / 6) + .010 * i), -1.02 + math.sin(b) * R_ * -1 + .10, 1.62 + math.cos(b) * R_) for i, b, R_ in [(i, math.radians(20 - i * 38), .46 * (1 - i * .055)) for i in range(14)]], [.20, .215, .21, .20, .19, .175, .16, .145, .13, .115, .095, .075, .05, .02], ridge, seg=10, n=30, edge=0)
        p.fur((s * .44, -1.30, 1.56), (s * .3, -.6, 1), (s * 1, -.15, .10), .36, .22, A, AD, rows=4, veins=False, th=.2); p.fur((s * .46, -1.34, 1.57), (s * .3, -1, .8), (s * 1, -.15, .08), .26, .12, "#d88a70", "#a85a48", rows=4, veins=False, th=.1)
    for x, L in ((-.20, .40), (-.07, .46), (.07, .46), (.20, .40)): p.fur((x, -1.26, 1.90 - abs(x) * .3), (0, -.7, 1), (x * 1.4, -1, -.42), L, .24, C1, C2, **FUR)
    for y, z, K, L in ((-1.62, 1.05, (-.18, 0, .18), .50), (-1.44, 1.02, (-.30, -.10, .10, .30), .56), (-1.24, 1.00, (-.36, -.13, .13, .36), .52)):  # rau
        for x in K: p.fur((x, y, z + abs(x) * .3), (x * .8, -1, 0), (x * .3, .10, -1), L, .30, C1, C2, **{**FUR, "th": .42})
    for s in (1, -1): ring(p, HD, -1.24, (s * 96, s * 120), .36, .28, C1, C2, d=(0, .5, -.9))
    eyes(p, .30, -1.44, 1.55, .135, (.52, -1, .10), brow=AD, lid=A, HD=HD); p.on("Jaw"); p.loft([(-1.2, 1.10, .26, .08, .12), (-1.6, 1.08, .20, .06, .10), (-1.80, 1.11, .12, .05, .06)], C1, seg=10, glow=NC); p.den = 1
    coc(p, lambda c, n, s: mix(C1, A, min(1, max(0, (c.z - .45) * 4)))); hoof(p)
    for n, (h, k, a, par) in p.legs.items():
        p.on(n + "_Low")
        for i in range(7): b = i * 2 * pi / 7; p.fur((a.x + math.cos(b) * .205, a.y + math.sin(b) * .225, .56), (math.cos(b), math.sin(b), 0), (math.cos(b) * .15, math.sin(b) * .15, -1), .32, .25, AL, AD, **KH)
    y0 = .16; z = yen(p, HB, y0, gem="#c9d8a0"); p.on("Chest")
    for s in (1, -1):  # day da co da tron va la
        p.tube([p.on_l(HB, -.60 - k * .001, s * k)[0] + p.on_l(HB, -.60, s * k)[1] * .10 for k in (20, 50, 80, 110, 140, 165)], .05, LT, seg=6, n=12)
        for k in (84, 112): c, n = p.on_l(HB, -.62, s * k); p.ball(c + n * .17, (.095, .095, .095), "#b8a898", 9, 6)
        for d in ((.2, -.5, .5), (.3, .6, .3), (.2, 0, -1)): c, n = p.on_l(HB, -.58, s * 58); p.fur(c + n * .13, n, (s * d[0], d[1], d[2]), .26, .17, "#8fb83a", "#4f7a1c", rows=4, th=.1, lift=.1)
    return ket(p, .60, y0, z)


@thu
def mount_hyena():
    p = new("mount_hyena"); A, AD, AL, BR, OR, OD = "#cf9658", "#a06a3a", "#e6b880", "#6a4436", "#e0762a", "#a8481a"; fc = shade(AD, A, AL); sp = [p.tex3("spots", .62)]
    P0 = [(-1.00, 1.26, .46, .48, .46), (-.72, 1.26, .60, .60, .56), (-.10, 1.20, .62, .56, .54), (.50, 1.12, .60, .54, .50), (.90, 1.06, .52, .48, .44), (1.14, 1.06, .30, .30, .28)]
    p.on("Hips", "Spine", "Chest"); p.loft(P0, fc, seg=20, glow=NC, dec=sp); p.on("Tail1", "Tail2", "Tail3")
    for a in range(6): t = a * pi / 3; p.fur((math.cos(t) * .07, 1.12, 1.12 + math.sin(t) * .07), (math.cos(t), .2, math.sin(t)), (math.cos(t) * .16, .75, -.62), .56, .26, "#8a5a44", BR, **FUR)
    p.on("Chest", "Neck", "Head"); p.loft([(-.62, 1.32, .52, .52, .50), (-1.02, 1.42, .50, .50, .46)], fc, seg=18, glow=NC, dec=sp); p.on("Head"); p.den = 1.6
    HD = [(-.84, 1.48, .44, .46, .42), (-1.08, 1.50, .56, .52, .48), (-1.34, 1.44, .54, .44, .46), (-1.56, 1.32, .42, .32, .36), (-1.78, 1.24, .32, .22, .26), (-1.92, 1.23, .20, .14, .16)]; fh = lambda c, n, s: mix(fc(c, n, s), "#8a5c46", min(1, max(0, (-c.y - 1.42) * 3)) * .85)
    p.loft(HD, fh, seg=22, glow=NC); p.ball((0, -1.94, 1.29), (.13, .085, .09), "#3a2826", 11, 7); smile(p, HD, ((-1.90, 170), (-1.85, 142), (-1.74, 120), (-1.60, 104), (-1.52, 98)))
    # so thu doi dau
    bn = lambda c, n, s: mix("#c9a06a", "#f8ecd0", min(1, max(0, .45 + .6 * n.z))); p.loft([(-1.02, 1.80, .36, .22, .10), (-1.22, 1.80, .48, .22, .16), (-1.44, 1.70, .40, .18, .16), (-1.64, 1.56, .24, .14, .14), (-1.82, 1.44, .17, .11, .10), (-1.92, 1.40, .10, .07, .07)], bn, seg=16, glow=NC)
    for s in (1, -1):
        c = V((s * .27, -1.375, 1.835)); p.ball(c, (.125, .085, .095), "#4a342c", 10, 6, M=Euler((.5, 0, s * .35)).to_matrix()); p.ball((s * .07, -1.76, 1.575), (.038, .05, .028), "#4a342c", 7, 4)
        p.fang((s * .40, -1.42, 1.60), (s * .44, -1.48, 1.36), .055, col=IV); p.fang((s * .20, -1.72, 1.42), (s * .24, -1.78, 1.26), .040, col=IV); ring(p, HD, -1.16, (s * 104, s * 128), .34, .26, AL, AD, d=(0, .6, -.8))
    p.fang((0, -1.90, 1.46), (0, -2.02, 1.34), .06, col=IV); ear(p, (.50, -1.00, 1.90), .235, A, "#c87858", roll=18)
    for y, z, L in ((-1.10, 1.96, .52), (-.92, 1.94, .56), (-.74, 1.90, .54), (-.56, 1.84, .46)):
        for x in (-.20, 0, .20): p.fur((x, y, z - abs(x) * .25), (x, -.5, 1), (x * 1.8, .75, .55), L, .28, OR, OD, **{**FUR, "lift": .12})
    p.on("Head", "Neck", "Chest")
    for y, z, L in ((-1.16, 1.98, .42), (-.96, 2.00, .46), (-.76, 1.96, .44), (-.56, 1.88, .36)): p.fang((0, y, z - .06), (0, y + .20, z + L), .085, bend=(0, -.04, .02), col=IV)
    p.on("Hips")
    for i, y in enumerate((.82, .96, 1.08)): c, n = p.on_l(P0, y, 0); p.fang(c - n * .03, c + V((0, .16, .26 - i * .04)), .065, col=IV)
    eyes(p, .33, -1.47, 1.49, .138, (.48, -1, .06), iris="#c8641c", brow="#5a3a2c", lid="#9a6844"); p.on("Jaw"); p.loft([(-1.15, 1.04, .32, .09, .12), (-1.55, 1.04, .27, .07, .10), (-1.80, 1.07, .16, .05, .07)], "#8a5c46", seg=11, glow=NC); p.den = 1
    legs(p, lambda c, n, s: mix(BR, fc(c, n, s), min(1, max(0, (c.z - .36) * 5))), claw="#8a6a58", R=.92)
    for n, (h, k, a, par) in p.legs.items():
        o = 1 if a.x > 0 else -1; p.on(n + "_Up")
        for dy, z, r in ((-.10, .78, .062), (.13, .84, .055), (.04, .62, .05)): p.ball((a.x + o * .245, a.y + dy, z), (.030, r, r * 1.15), "#8a5630", 8, 5)
    y0 = .10; z = yen(p, P0, y0, gem="#e8b04a", kx=.94); p.on("Chest"); p.tube([(math.sin(a) * .62, -.86 - math.cos(a) * .26, 1.02 - math.cos(a) * .06 + (1 - math.cos(a)) * .20) for a in [math.radians(k) for k in range(-110, 111, 20)]], .055, LT, seg=7, n=20)
    for x, L in ((-.34, .24), (-.17, .30), (0, .38), (.17, .30), (.34, .24)): y = -1.13 + abs(x) * .26; p.fang((x, y, 1.00 + abs(x) * .12), (x, y - .05, 1.00 - L + abs(x) * .12), .095, bend=(0, -.05, 0), col=IV)
    return ket(p, .60, y0, z)


@thu
def mount_axolotl():
    p = new("mount_axolotl", da="da", f=(.44, -.52, .64, .08, .36, .14), b=(.44, .66, .64, -.08, .36, .14), tail=[(0, .96, .94), (0, 1.36, .96), (0, 1.80, .98), (0, 2.30, 1.00)], neck=(0, -.66, .96), head=(0, -.90, 1.02), jaw=(0, -1.15, .82), hips=(0, .62, .92), chest=(0, -.40, .94), u=.55)
    A, AD, AL, BL, IC, IC2, PK = "#9ad2e2", "#6aaec6", "#c6ecf2", "#eef6ee", "#2a9fe8", "#8fe4ff", "#e888b8"; fc = shade(AD, A, AL); fb = lambda c, n, s: mix(fc(c, n, s), BL, min(1, max(0, (-n.z - .40) * 4)))
    P0 = [(-.95, .96, .44, .38, .36), (-.66, .94, .58, .46, .44), (-.05, .92, .60, .46, .44), (.45, .93, .58, .45, .42), (.80, .94, .44, .36, .34), (1.10, .95, .26, .24, .22), (1.45, .97, .14, .14, .13)]
    p.on("Hips", "Spine", "Chest", "Tail1"); p.loft(P0, fb, seg=20, glow=NC); p.on("Tail1", "Tail2", "Tail3"); f = dict(rows=5, th=.10, lift=.0, sharp=.05)
    p.tube([(0, 1.30, .97), (0, 1.75, .98), (0, 2.30, 1.02)], [.14, .10, .02], A, seg=8, n=8)
    for s in (1, -1): p.fur((s * .03, 1.05, 1.04), (s, 0, 0), (0, 1, .42), 1.30, .56, IC2, IC, **f); p.fur((s * .03, 1.10, .90), (s, 0, 0), (0, 1, -.26), 1.15, .50, IC2, IC, **f); p.fur((s * .04, 1.00, .98), (s, 0, 0), (0, 1, .06), 1.55, .50, "#b8f0ff", IC, **f)
    p.on("Chest", "Neck", "Head"); p.loft([(-.60, 1.00, .50, .42, .40), (-.95, 1.06, .52, .44, .42)], fb, seg=18, glow=NC); p.on("Head"); p.den = 1.6
    HD = [(-.80, 1.10, .50, .44, .40), (-1.02, 1.13, .66, .52, .46), (-1.30, 1.11, .69, .50, .46), (-1.56, 1.05, .60, .40, .38), (-1.78, 1.00, .42, .27, .27), (-1.90, .99, .22, .14, .15)]; p.loft(HD, fb, seg=24, glow=NC)
    smile(p, HD, ((-1.88, 128), (-1.80, 114), (-1.66, 104), (-1.50, 97), (-1.38, 89)), "#3a5a6a", .020); p.tube([p.on_l(HD, -1.88, k)[0] + V((0, -.012, 0)) for k in (128, 150, 180, 210, 232)], .020, "#3a5a6a", seg=5, n=8)
    for s in (1, -1):
        p.ball((s * .10, -1.885, 1.075), (.030, .022, .024), "#3a5a6a", 7, 4); c, n = p.on_l(HD, -1.26, s * 100); dia(p, c, n, .115, ("#1c867b", "#d8f0e0", "#1c867b"), 1.2)
        for (x, y, z), d, L in (((.44, -.98, 1.46), (.62, .30, 1), .50), ((.60, -.94, 1.22), (1, .34, .50), .50), ((.62, -.94, .98), (1, .30, -.12), .42)):  # mang ngoai: cuong hong, pha le xanh
            o = V((s * x, y, z)); D = V((s * d[0], d[1], d[2])).normalized(); p.tube([o - D * .10, o + D * L * .55, o + D * L], [.080, .060, .03], PK, seg=7, n=6)
            up = V((0, 0, 1)) - D * D.z; up.normalize()
            for t, a, l in ((.30, 1, .26), (.30, -1, .26), (.62, .8, .30), (.62, -.8, .30), (.92, 0, .40)): b = o + D * L * t; p.crystal(b, b + (D + up * a * .8).normalized() * l, .072, col=(IC, IC2), seg=5, glow=.25)
    eyes(p, .50, -1.42, 1.30, .185, (.74, -1, .16), iris="#8a4a1e", look=.03, lid=A, HD=HD); p.on("Jaw"); p.loft([(-1.0, .74, .42, .08, .10), (-1.4, .74, .38, .06, .09), (-1.70, .80, .24, .05, .06)], BL, seg=11, glow=NC); p.den = 1
    for n, (h, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low"); p.loft([(.03, a.y, .19, .21, .21, a.x), (.12, a.y, .20, .22, .22, a.x), (.34, a.y, .165, .18, .18, a.x), (.60, a.y, .20, .23, .23, a.x * .98), (.86, a.y, .20, .24, .24, a.x * .84)], fc, seg=14, axis="z", glow=NC); p.on(n + "_Foot")
        for i in (-1, 0, 1): p.ball((a.x + i * .125, a.y - .20 + abs(i) * .05, .065), (.075, .10, .068), "#f2ead8", 9, 6, zmin=0)
    y0 = .16; z = yen(p, P0, y0, kx=.94); p.on("Hips")
    for x, L, r in ((0, .40, .10), (.24, .32, .085), (-.24, .32, .085)): c, n = p.on_l(P0, y0 + .60, x * 130); p.crystal(c - n * .04, c + V((x * 1.2, .6, 1)).normalized() * L, r, col=(IC, IC2), seg=5, glow=.25)
    return ket(p, 0.63, y0, z)


SL = dict(f=(.27, -.46, 1.02, .05, .54, .16), b=(.28, .56, 1.04, -.12, .56, .16), tail=[(0, .84, 1.50), (0, 1.02, 1.50), (0, 1.26, 1.36), (0, 1.40, 1.04)], neck=(0, -.56, 1.55), head=(0, -.92, 2.06), jaw=(0, -1.12, 1.90), hips=(0, .54, 1.36), chest=(0, -.36, 1.40), u=.62, face=(0, -1.4, 2.1))
SB = [(-.80, 1.42, .32, .36, .38), (-.56, 1.40, .45, .44, .46), (-.05, 1.34, .46, .40, .40), (.42, 1.36, .46, .41, .40), (.74, 1.38, .39, .37, .36), (.94, 1.38, .22, .22, .22)]  # than thon


def co_dai(p, col, R=1.0, dec=()):  # co vuon len
    p.on("Chest", "Neck", "Head"); p.loft([(1.12, -.52, .34 * R, .30, .34, 0), (1.42, -.66, .33 * R, .32, .32, 0), (1.70, -.80, .27 * R, .27, .26, 0), (1.94, -.92, .245 * R, .24, .23, 0), (2.16, -1.00, .235 * R, .22, .20, 0)], col, seg=16, axis="z", glow=NC, dec=dec)


@thu
def mount_antelope():
    p = new("mount_antelope", **SL); A, AD, AL, CW, CD, G = "#745070", "#4c3450", "#9a7894", "#f2e8dc", "#c0aeb0", "#f0b43c"; fc = shade(AD, A, AL)
    p.on("Hips", "Spine", "Chest"); p.loft(SB, lambda c, n, s: mix(fc(c, n, s), CW, min(1, max(0, (-n.z - .45) * 4))), seg=20, glow=NC); co_dai(p, fc)
    p.on("Tail1", "Tail2", "Tail3")
    for a in range(6): t = a * pi / 3; p.fur((math.cos(t) * .06, .92, 1.50 + math.sin(t) * .05), (math.cos(t), .2, math.sin(t)), (math.cos(t) * .22, .72, -.62), .62, .32, CW if a in (1, 2) else A, CD if a in (1, 2) else AD, **FUR)
    p.on("Head"); p.den = 1.6; HD = [(-.80, 2.16, .24, .24, .24), (-.98, 2.18, .33, .30, .30), (-1.20, 2.14, .33, .26, .28), (-1.42, 2.04, .25, .18, .20), (-1.62, 1.98, .185, .125, .145), (-1.74, 1.97, .12, .08, .10)]
    p.loft(HD, lambda c, n, s: mix(fc(c, n, s), CW, min(1, max(0, (-n.z - .05) * 3 + (-c.y - 1.60) * 2))), seg=20, glow=NC); p.ball((0, -1.755, 2.015), (.085, .055, .055), "#3a2630", 10, 6); smile(p, HD, ((-1.73, 170), (-1.68, 135), (-1.58, 116), (-1.48, 106)), "#3a2630", .014)
    leafear(p, (.25, -.92, 2.28), (1, .30, .22), .60, .30, A, AD, ("#d8909c", "#a05a70"), n=(.25, -1, .35)); hc = lambda q, m, t: mix(mix(AD, "#8a7088", .5 + .5 * m.z), G, 1 if (t[0] * 6.5) % 1 < .20 else 0)
    for s in (1, -1):
        p.tube([(s * .13, -1.02, 2.38), (s * .20, -.88, 2.66), (s * .33, -.62, 2.90), (s * .36, -.34, 3.10), (s * .27, -.12, 3.34)], [.115, .115, .095, .070, .012], hc, seg=9, n=26, edge=0); c, n = p.on_l(HD, -1.10, s * 100); dia(p, c, n, .105, (G, A, G), 1.1)
    eyes(p, .262, -1.26, 2.20, .098, (.80, -1, .10), iris="#c87a1c", brow=CW, ang=.08, lid=AL, HD=HD); p.on("Jaw"); p.loft([(-1.1, 1.90, .18, .06, .08), (-1.4, 1.88, .15, .05, .07), (-1.62, 1.89, .10, .04, .05)], CW, seg=9, glow=NC); p.den = 1
    p.on("Chest", "Neck")  # yem long trang
    for y, z, K, L in ((-1.10, 1.78, (-.16, 0, .16), .42), (-1.06, 1.58, (-.24, -.08, .08, .24), .46), (-1.00, 1.38, (-.26, -.09, .09, .26), .46), (-.90, 1.20, (-.22, 0, .22), .42)):
        for x in K: p.fur((x, y + abs(x) * .55, z), (x * 2, -1, .1), (x * .5, .16, -1), L, .29, CW, CD, **{**FUR, "th": .40})
    dl = [("bolt", lambda q, m, t: ((q[1] - (-.46 if q[1] < 0.05 else .56)) / .34 + .5, (q[2] - .74) / .42) if abs(m.x) > .5 and q[2] > .72 else None)]; manh(p, fc, 1.02, dec=dl); hoof(p, "#3e3036", .72); cuff(p, .29, .150, .13, gold)
    y0 = .10; z = yen(p, SB, y0, gem="#ffb52e", kx=.74, w=.70); p.on("Spine")
    for s in (1, -1): p.horn([(s * .36, y0 - .44, 1.62), (s * .56, y0 - .48, 1.66), (s * .60, y0 - .50, 1.86)], [.085, .075, .01], "#4a3c48", seg=8, n=8)
    return ket(p, .60, y0, z, dict(drop=.5, headlow=8, tail=1.2))


@thu
def mount_zebra():
    p = new("mount_zebra", da="da", **SL); A, AD, AL, G, GD2_ = "#5a4256", "#3c2b3e", "#7a6072", "#eaa934", "#a86a1a"; fc = shade(AD, A, AL); st = [("goldstripe", lambda q, m, t: (q[1] / .30 + q[2] * .35, q[2] / 1.1))]; sl = [("goldstripe", lambda q, m, t: (q[2] / .24, q[1] / 1.1 + q[0] * .4))]
    B = [(y, z, x * 1.06, u, d) for y, z, x, u, d in SB]; p.on("Hips", "Spine", "Chest"); p.loft(B, fc, seg=20, glow=NC, dec=st); co_dai(p, fc, 1.06, dec=[("goldstripe", lambda q, m, t: (q[2] / .27 + q[1] * .7, q[0] / 1.1 + .3))])
    p.on("Tail1", "Tail2", "Tail3")
    p.tube([(0, .90, 1.52), (0, 1.14, 1.56), (0, 1.36, 1.38), (0, 1.44, 1.06), (0, 1.40, .74), (0, 1.50, .52)], [.07, .125, .17, .175, .13, .012], lambda q, m, t: mix(mix(AD, A, .5 + .5 * m.z), G, 1 if (t[0] * 5 + t[1] * .5) % 1 < .36 else 0), seg=9, n=22, edge=0)
    p.on("Head"); p.den = 1.6; HD = [(-.78, 2.16, .26, .26, .26), (-.98, 2.18, .35, .32, .32), (-1.22, 2.12, .34, .27, .30), (-1.46, 1.99, .27, .20, .22), (-1.68, 1.91, .235, .165, .18), (-1.82, 1.90, .16, .11, .12)]
    p.loft(HD, lambda c, n, s: mix(fc(c, n, s), "#4a3646", min(1, max(0, (-c.y - 1.48) * 5))), seg=20, glow=NC, dec=[("goldstripe", lambda q, m, t: (q[1] / .26 + abs(q[0]) * 1.2, q[2] / 1.1) if q[1] > -1.50 else None)])
    leafear(p, (.22, -.94, 2.40), (.45, .12, 1), .42, .25, A, AD, ("#e8a898", "#b06a68")); smile(p, HD, ((-1.80, 170), (-1.74, 135), (-1.62, 116), (-1.52, 106)), "#2c1e2a", .015)
    for s in (1, -1): p.ball((s * .10, -1.80, 1.955), (.045, .035, .035), "#241820", 8, 5); c, n = p.on_l(HD, -1.12, s * 104); dia(p, c, n, .110, (G, AD, G), 1.1)
    eyes(p, .285, -1.27, 2.17, .102, (.80, -1, .10), iris="#d8861c", brow=G, ang=.08, lid=A, HD=HD); p.on("Jaw"); p.loft([(-1.1, 1.86, .19, .06, .08), (-1.45, 1.80, .17, .05, .07), (-1.70, 1.80, .13, .04, .05)], "#4a3646", seg=9, glow=NC); p.den = 1
    p.on("Head", "Neck", "Chest")  # bom dung thanh vong cung
    M_ = [(-1.16, 2.42, -.55), (-1.02, 2.50, -.25), (-.88, 2.50, 0), (-.76, 2.40, .28), (-.68, 2.24, .5), (-.61, 2.08, .7), (-.54, 1.92, .85), (-.47, 1.78, 1.0)]
    for i, (y, z, a) in enumerate(M_):
        for s in (1, -1): p.fur((s * .05, y, z - .12), (s, 0, 0), (s * .10, a * .9, 1 - abs(a) * .45), .58, .30, G if i % 2 else "#6a4e64", GD2_ if i % 2 else AD, rows=4, veins=False, th=.30, lift=.05, sharp=.30)
    manh(p, fc, 1.02, 1.06, dec=sl); hoof(p, "#3e3036", .74); cuff(p, .29, .158, .13, gold); y0 = .10; z = yen(p, B, y0, gem="#ffb52e", kx=.76, w=.70); p.on("Spine")
    for s in (1, -1): p.horn([(s * .38, y0 - .44, 1.60), (s * .60, y0 - .50, 1.60), (s * .66, y0 - .54, 1.84)], [.095, .085, .01], "#4a3c48", seg=8, n=8)
    return ket(p, .60, y0, z, dict(drop=.5, headlow=8, tail=1.2))


@thu
def mount_emberfox():
    p = new("mount_emberfox", f=(.36, -.54, .84, .08, .46, .17), b=(.38, .62, .84, -.12, .46, .17), tail=[(0, .92, 1.16), (0, 1.26, 1.24), (0, 1.62, 1.30), (0, 2.00, 1.38)]); A, AD, AL, CW, CD, DK = "#ea6a2c", "#b8441a", "#f79a52", "#fbeedc", "#d8b89c", "#6a4640"; fc = shade(AD, A, AL)
    P0 = [(-.92, 1.18, .38, .42, .40), (-.66, 1.18, .52, .52, .50), (-.05, 1.12, .53, .48, .46), (.45, 1.12, .54, .48, .46), (.80, 1.12, .46, .42, .40), (1.00, 1.12, .26, .26, .24)]
    p.on("Hips", "Spine", "Chest"); p.loft(P0, fc, seg=20, glow=NC); tc = lambda q, m, t: mix(mix(A, CW, min(1, max(0, (t[0] - .30) * 5))), mix("#ff7a14", "#ffd040", min(1, max(0, (t[0] - .82) * 7))), min(1, max(0, (t[0] - .66) * 7)))
    p.on("Tail1", "Tail2", "Tail3")  # ba duoi lua
    for x, z0, zz_ in ((0, 1.30, 1.95), (.30, 1.12, 1.42), (-.30, 1.12, 1.42)): p.tube([(x * .3, .86, 1.18), (x * 1.3, 1.22, z0), (x * 2.0, 1.66, z0 + (zz_ - z0) * .35), (x * 2.1, 2.02, z0 + (zz_ - z0) * .70), (x * 1.9, 2.22, zz_)], [.10, .24, .29, .20, .015], tc, seg=10, n=16, edge=0); [p.fur(V((x * 2.0, 1.86, z0 + (zz_ - z0) * .5)) + V((math.cos(t) * .20, 0, math.sin(t) * .20)), (math.cos(t), 0, math.sin(t)), (math.cos(t) * .10, .8, .45), .44, .24, "#ffc83c", "#f0601a", glow=.25, **KH) for t in (0.4, 1.6, 2.8, 4.7)]
    p.on("Chest", "Neck", "Head"); p.loft([(-.60, 1.26, .46, .46, .46), (-.98, 1.42, .44, .46, .44)], fc, seg=18, glow=NC); p.on("Head"); p.den = 1.6
    HD = [(-.80, 1.52, .42, .42, .40), (-1.02, 1.56, .56, .48, .46), (-1.26, 1.52, .53, .42, .44), (-1.48, 1.41, .37, .28, .31), (-1.68, 1.34, .24, .18, .20), (-1.84, 1.33, .14, .11, .12)]; p.loft(HD, lambda c, n, s: mix(fc(c, n, s), CW, min(1, max(0, (1.44 - c.z + (-c.y - 1.1) * .10) * 7))), seg=22, glow=NC)
    p.ball((0, -1.86, 1.40), (.095, .065, .065), "#3a2624", 10, 6); smile(p, HD, ((-1.82, 170), (-1.76, 140), (-1.64, 118), (-1.52, 104)), w=.016); leafear(p, (.33, -.98, 1.88), (.30, .05, 1), .66, .44, A, AD, (CW, "#e0b8a0"))
    for s in (1, -1): c, n = p.on_l(HD, -1.12, s * 84); dia(p, c, n, .120, (CW, A, CW)); ring(p, HD, -1.02, (s * 78, s * 104, s * 130), .42, .30, AL, AD, d=(s * .25, .7, -.55), lift=.2)
    eyes(p, .32, -1.37, 1.62, .138, (.52, -1, .10), iris="#d8761c", brow=CW, lid=A, HD=HD); p.on("Jaw"); p.loft([(-1.1, 1.14, .28, .08, .10), (-1.45, 1.16, .20, .06, .09), (-1.72, 1.21, .10, .04, .06)], CW, seg=10, glow=NC); p.den = 1; p.on("Chest", "Neck")
    for y, z, K, L in ((-1.16, 1.28, (-.26, 0, .26), .46), (-1.10, 1.10, (-.34, -.12, .12, .34), .50), (-1.00, .94, (-.26, 0, .26), .44)):
        for x in K: p.fur((x, y + abs(x) * .4, z), (x * 1.6, -1, .1), (x * .4, .16, -1), L, .33, CW, CD, **{**FUR, "th": .38})
    legs(p, lambda c, n, s: mix(DK, fc(c, n, s), min(1, max(0, (c.z - .48) * 6))), claw="#8a6258", R=.84); p.on("Chest")
    y0 = .12; z = yen(p, P0, y0, gem="#ff8a1c", kx=.86)
    for s in (1, -1):
        for a in (-.5, 0, .5): c, n = p.on_l(P0, y0 - .54, s * (62 + a * 40)); p.on("Chest"); p.fur(c + n * .06, n, (s * .2, .35 + a, -.8), .32, .17, "#ffb02e", "#e0601a", rows=4, th=.1, lift=.12)
    return ket(p, .62, y0, z, dict(drop=.5, headlow=6, tail=1.6))


@thu
def mount_lavabuffalo():
    p = new("mount_lavabuffalo", da="nut", tail=[(0, 1.08, 1.30), (0, 1.24, 1.22), (0, 1.30, 1.00), (0, 1.34, .72)]); A, AD, AL, MN, MD = "#6a4e4a", "#463432", "#8a6a62", "#7a6058", "#4c3a38"; fc = shade(AD, A, AL); lv = [p.tex3("nham_glow", 1.25)]
    P0 = [(-1.00, 1.24, .50, .52, .48), (-.70, 1.24, .70, .68, .60), (-.10, 1.18, .70, .60, .58), (.50, 1.14, .70, .58, .57), (.92, 1.13, .60, .52, .50), (1.16, 1.13, .34, .32, .30)]
    p.on("Hips", "Spine", "Chest"); p.loft(P0, fc, seg=20, glow=NC, dec=lv); p.on("Tail1", "Tail2", "Tail3"); p.tube([(0, 1.08, 1.32), (0, 1.26, 1.26), (0, 1.33, 1.02), (0, 1.35, .80)], [.07, .055, .045, .04], A, seg=7, n=9)
    for a in range(5): t = a * 2 * pi / 5; p.fur((math.cos(t) * .03, 1.35 + math.sin(t) * .03, .84), (math.cos(t), math.sin(t), 0), (math.cos(t) * .18, math.sin(t) * .18, -1), .42, .22, MN, MD, **FUR)
    p.on("Chest", "Neck", "Head"); p.loft([(-.62, 1.28, .60, .58, .54), (-1.02, 1.32, .56, .54, .50)], fc, seg=18, glow=NC); p.on("Head"); p.den = 1.6
    HD = [(-.84, 1.38, .48, .50, .46), (-1.08, 1.40, .58, .54, .50), (-1.34, 1.33, .54, .44, .46), (-1.58, 1.20, .43, .32, .36), (-1.82, 1.11, .37, .25, .28), (-1.96, 1.10, .26, .17, .19)]; p.loft(HD, lambda c, n, s: mix(fc(c, n, s), "#8a6c66", min(1, max(0, (-c.y - 1.62) * 4)) * .8), seg=22, glow=NC); smile(p, HD, ((-1.95, 172), (-1.90, 142), (-1.78, 122), (-1.66, 108)), "#2e2220")
    hc = lambda q, m, t: mix("#5a403c", "#8a6458", .5 + .5 * m.z)
    for s in (1, -1):  # sung nham thach to cong len
        H_ = [(s * .30, -1.10, 1.80), (s * .66, -1.10, 1.76), (s * .94, -1.14, 1.94), (s * .98, -1.18, 2.26), (s * .74, -1.20, 2.54)]; p.tube(H_, [.215, .215, .185, .13, .012], hc, seg=10, n=20, edge=0, dec=[p.tex3("nham_glow", .85)])
        p.fur((s * .50, -1.12, 1.52), (s * .2, -.8, .8), (s * 1, .05, -.25), .50, .30, A, AD, rows=5, veins=False, th=.2); p.fur((s * .52, -1.17, 1.53), (s * .2, -1, .7), (s * 1, .02, -.25), .38, .17, "#d8745c", "#9a4a40", rows=5, veins=False, th=.1); p.ball((s * .15, -1.94, 1.16), (.055, .04, .045), "#2a1e1e", 8, 5)
        c, n = p.on_l(HD, -1.32, s * 100); p.slab(c + n * .01, n, [(-.13, .05), (-.02, .10), (.12, .03), (.03, -.03), (.09, -.12), (-.05, -.07)], .03, "#ff8a1c", bev=0, edge=0, glow=.6)
    for y, z, K, L in ((-1.34, 1.80, (-.16, .16), .40), (-1.20, 1.90, (-.26, 0, .26), .48), (-1.00, 1.92, (-.34, -.12, .12, .34), .52), (-.80, 1.88, (-.44, -.16, .16, .44), .50)):
        for x in K: p.fur((x, y, z - x * x * .8), (x * 1.5, -.55, 1), (x * 1.1, .8, .10), L, .34, MN, MD, **{**FUR, "th": .36})
    for y, z, K, L in ((-1.58, .92, (-.20, 0, .20), .44), (-1.36, .88, (-.36, -.12, .12, .36), .52), (-1.12, .86, (-.42, -.14, .14, .42), .52)):
        for x in K: p.fur((x, y, z + abs(x) * .25), (x, -1, 0), (x * .3, .10, -1), L, .30, MN, MD, **{**FUR, "th": .42})
    for s in (1, -1): p.on("Neck", "Chest"); ring(p, P0, -.86, (s * 60, s * 88, s * 116), .50, .36, MN, MD, d=(0, .6, -.8))
    p.on("Head"); eyes(p, .36, -1.47, 1.40, .135, (.55, -1, .08), iris="#f08a1c", brow=MD, ang=.13, lid=A, HD=HD); p.on("Jaw"); p.loft([(-1.15, .92, .34, .09, .12), (-1.55, .88, .30, .07, .10), (-1.85, .92, .20, .05, .07)], A, seg=11, glow=NC); p.den = 1
    coc(p, fc, 1.08, dec=lv); hoof(p, "#7a6058", 1.05); y0 = .18; z = yen(p, P0, y0, gem="#ff8a1c", fr=lambda q, m, t: mix("#a8541c", "#f0a24a", min(1, max(0, .45 + .7 * m.z))))
    return ket(p, .62, y0, z, dict(drop=.5, headlow=12, tail=1.2))


@thu
def mount_ankylo():
    p = new("mount_ankylo", da="nut", f=(.60, -.56, .56, .08, .32, .13), b=(.60, .60, .56, -.08, .32, .13), tail=[(0, 1.02, .78), (0, 1.40, .78), (0, 1.78, .80), (0, 2.20, .86)], neck=(0, -.76, .78), head=(0, -.98, .78), jaw=(0, -1.25, .62), hips=(0, .60, .80), chest=(0, -.40, .82), u=.45, face=(0, -1.6, .9))
    A, AD, AL, BL, SP = "#574448", "#3a2e34", "#7a6264", "#cf9552", lambda c, m, t: mix("#b8641c", "#ffd07a", min(1, .15 + t[0] * 1.3)); fc = shade(AD, A, AL); lv = [p.tex3("nham_glow", 1.3)]; fb = lambda c, n, s: mix(fc(c, n, s), BL, min(1, max(0, (-n.z - .45) * 5)))
    P0 = [(-1.02, .80, .52, .36, .34), (-.72, .84, .80, .50, .44), (-.05, .86, .90, .54, .46), (.50, .85, .84, .50, .44), (.88, .82, .60, .40, .36), (1.20, .80, .36, .27, .25), (1.60, .80, .21, .17, .16), (1.95, .83, .15, .13, .12)]
    p.on("Hips", "Spine", "Chest", "Tail1", "Tail2"); p.loft(P0, fb, seg=20, glow=NC, dec=[(lv[0][0], lambda q, m, t, f=lv[0][1]: f(q, m, t) if m.z > -.35 else None)]); p.on("Tail3"); p.ball((0, 2.16, .90), (.33, .34, .31), A, 14, 9, dec=[p.tex3("nham_glow", .52)])
    for a in (40, -40, 140, -140): t = math.radians(a); p.fang((math.sin(t) * .24, 2.16, .90 + math.cos(t) * .22), (math.sin(t) * .48, 2.22, .90 + math.cos(t) * .44), .075, col="#f0a850")
    sp = lambda c, d, L, r: p.tube([V(c), V(c) + V(d).normalized() * L * .5, V(c) + V(d).normalized() * L], [r, r * .72, r * .05], SP, seg=6, n=4, edge=0, flat=True)
    for y, K, L, r in ((-.92, pm(0, 34, 66), .30, .125), (-.70, pm(24, 56, 84), .36, .145), (.76, pm(0, 38, 72), .32, .135), (.98, pm(24, 62), .26, .11), (1.22, pm(0, 46), .24, .095), (1.46, pm(30,), .20, .08), (1.68, pm(0,), .18, .07)):
        for k in K: c, n = p.on_l(P0, y, k); p.on("Chest" if y < -.3 else "Hips" if y < 1.1 else "Tail1" if y < 1.5 else "Tail2"); sp(c - n * .04, n + V((0, .55, .25)), L, r)
    p.on("Spine")
    for y in (-.42, -.10, .24, .56):
        for s in (1, -1): c, n = p.on_l(P0, y, s * 98); sp(c - n * .05, n + V((0, .35, .05)), .40, .150)
    p.on("Chest", "Neck", "Head"); p.loft([(-.80, .82, .54, .38, .36), (-1.10, .82, .50, .36, .34)], fb, seg=16, glow=NC); p.on("Head"); p.den = 1.6
    HD = [(-.96, .84, .44, .36, .32), (-1.16, .86, .54, .40, .34), (-1.42, .82, .52, .35, .33), (-1.66, .75, .42, .26, .27), (-1.84, .71, .29, .18, .19), (-1.92, .70, .18, .11, .12)]; p.loft(HD, lambda c, n, s: mix(fc(c, n, s), BL, min(1, max(0, (.62 - c.z) * 8))), seg=22, glow=NC); smile(p, HD, ((-1.91, 172), (-1.86, 132), (-1.74, 114), (-1.58, 104), (-1.46, 98)), "#2a2024")
    for x, y, z, L, d in ((.0, -1.22, 1.24, .32, (0, .5, 1)), (.24, -1.14, 1.20, .34, (.5, .5, 1)), (.44, -1.06, 1.04, .38, (1, .4, .5)), (.50, -1.06, .82, .32, (1, .4, 0)), (.13, -1.42, 1.13, .16, (.2, .1, 1)), (.0, -1.56, 1.04, .13, (0, 0, 1))):
        for s in ((1, -1) if x else (1,)): sp((s * x, y, z - .05), (s * d[0], d[1], d[2]), L, L * .36)
    for s in (1, -1): p.ball((s * .11, -1.90, .775), (.042, .03, .034), "#1e1618", 7, 4)
    eyes(p, .38, -1.52, .94, .135, (.62, -1, .14), iris="#e8821c", brow=AD, ang=.12, lid=AL, HD=HD); p.on("Jaw"); p.loft([(-1.15, .54, .34, .07, .09), (-1.5, .53, .32, .06, .08), (-1.80, .57, .18, .04, .05)], BL, seg=11, glow=NC); p.den = 1
    for n, (h, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low"); p.loft([(.03, a.y, .23, .25, .25, a.x), (.12, a.y, .24, .26, .26, a.x), (.30, a.y, .215, .235, .235, a.x), (.52, a.y, .25, .30, .30, a.x * .97), (.74, a.y, .22, .28, .28, a.x * .86)], fc, seg=14, axis="z", glow=NC, dec=[p.tex3("nham_glow", .72)]); p.on(n + "_Foot")
        for i in (-1, 0, 1): p.ball((a.x + i * .145, a.y - .225 + abs(i) * .05, .072), (.080, .095, .078), "#f0b868", 9, 6, zmin=0)
    y0 = .10; z = yen(p, P0, y0, gem="#ff8a1c", fr=lambda q, m, t: mix("#a8641c", "#f4b45c", min(1, max(0, .45 + .7 * m.z)))); return ket(p, .64, y0, z, dict(drop=.4, headlow=3, tail=1.6))


@thu
def mount_nghe():
    p = new("mount_nghe", da="vay", tail=[(0, 1.00, 1.36), (0, 1.12, 1.56), (0, 1.22, 1.76), (0, 1.30, 1.98)]); A, AD, AL, CW, CD = "#76a06e", "#4c7450", "#a2c092", "#f4e4c8", "#c8a884"; fc = shade(AD, A, AL); cream = lambda q, m, t: mix(CD, CW, min(1, max(0, .5 + .6 * m.z))); jade = lambda q, m, t: mix(AD, AL, min(1, max(0, .4 + .6 * m.z)))
    p.on("Hips", "Spine", "Chest"); p.loft(HB, fc, seg=20, glow=NC); p.on("Tail1", "Tail2", "Tail3")  # duoi xoan lon
    p.tube([(0, 1.08, 1.28), (0, 1.26, 1.44), (0, 1.36, 1.66), (0, 1.32, 1.92), (0, 1.10, 2.02), (0, .98, 1.86), (0, 1.08, 1.72), (0, 1.17, 1.78)], [.13, .20, .27, .28, .23, .17, .12, .05], lambda q, m, t: mix(jade(q, m, t), cream(q, m, t), 1 if (t[0] * 3.4 + t[1] * 1.0) % 1 < .42 else 0), seg=10, n=22, edge=0)
    p.on("Chest", "Neck", "Head"); p.loft([(-.62, 1.26, .58, .56, .52), (-1.02, 1.38, .56, .56, .50)], fc, seg=18, glow=NC); p.on("Head"); p.den = 1.6
    HD = [(-.84, 1.44, .52, .52, .48), (-1.08, 1.47, .64, .58, .54), (-1.34, 1.42, .58, .50, .50), (-1.56, 1.33, .46, .36, .40), (-1.72, 1.27, .36, .25, .30), (-1.82, 1.25, .24, .16, .19)]; p.loft(HD, fc, seg=22, glow=NC)
    for s in (1, -1): p.ball((s * .17, -1.72, 1.20), (.23, .18, .17), CW, 12, 8); p.fur((s * .36, -1.50, 1.70), (s * .2, -1, .6), (s * .9, .1, .55), .34, .17, CW, CD, **FUR)  # ma, long may
    p.ball((0, -1.70, 1.02), (.20, .14, .10), CW, 10, 6); p.ball((0, -1.86, 1.35), (.150, .080, .090), "#4a3834", 12, 7); p.tube([(-.26, -1.80, 1.12), (-.12, -1.895, 1.07), (0, -1.90, 1.12), (.12, -1.895, 1.07), (.26, -1.80, 1.12)], .016, "#4a3834", seg=5, n=12)
    ngoc(p, (0, -1.50, 1.86), (0, -1, .55), .135); leafear(p, (.50, -1.24, 1.70), (1, .35, .30), .40, .28, A, AD, ("#d87a68", "#a84c44"))
    g = 0  # bom loc xoan
    for y, K, r in ((-1.20, pm(0, 34, 66), .20), (-1.02, pm(18, 50, 96, 124), .23), (-.82, pm(0, 34, 66, 112), .25)):
        for k in K: c, n = p.on_l(HD, max(y, -1.18), k); g += 1; p.on("Head" if y < -.9 else "Neck", "Head"); o = c + n * .05 + V((0, (y + 1.18) if y > -1.18 else 0, 0)); p.ball(o - n * .03, (r * .92, r * .7, r * .92), CD if g % 3 else AD, 8, 5); curl(p, o + n * .03, n + V((0, -.45, 0)), r, cream if g % 3 else jade, w=r * .33, s=1 if k >= 0 else -1, a0=g * 1.1)
    p.on("Chest")
    for x, y, z, r in ((-.42, -1.18, 1.02, .20), (.42, -1.18, 1.02, .20), (-.22, -1.30, .88, .17), (.22, -1.30, .88, .17)): curl(p, (x, y, z), (x, -1, 0), r, cream, w=r * .33, s=1 if x > 0 else -1)
    p.tube([(math.sin(a) * .70, -.88 - math.cos(a) * .32, .86 - math.cos(a) * .04 + (1 - math.cos(a)) * .22) for a in [math.radians(k) for k in range(-100, 101, 20)]], .062, gold, seg=7, n=20, flatk=1.3); ngoc(p, (0, -1.27, .82), (0, -1, 0), .165)
    p.on("Head"); eyes(p, .33, -1.52, 1.54, .135, (.46, -1, .08), iris="#e8a01c", brow=None, lid=AL, HD=HD); p.den = 1
    legs(p, fc, claw=CW, R=1.0); cuff(p, .33, .275, .17, "#f0dcb8", rims=gold, dec="xoan")
    for n, (h, k, a, par) in p.legs.items(): o = 1 if a.x > 0 else -1; p.on(n + "_Up"); curl(p, (a.x + o * .27, a.y, .78), (o, 0, 0), .20, cream, w=.062, s=o)
    y0 = .16; z = yen(p, HB, y0, gem="#2fc45e", fr=gold); return ket(p, .60, y0, z)


@thu
def mount_jaguar():
    p = new("mount_jaguar", f=(.38, -.56, .86, .08, .48, .18), b=(.39, .66, .86, -.12, .48, .18), tail=[(0, .98, 1.26), (0, 1.26, 1.30), (0, 1.52, 1.44), (0, 1.62, 1.74)]); A, AD, AL, CW, CD = "#e8a23c", "#b8701e", "#f8c468", "#fbeed4", "#d8b48a"; fc = shade(AD, A, AL); rs = [p.tex3("rosette", .66)]
    P0 = [(-.94, 1.22, .40, .44, .42), (-.68, 1.22, .55, .54, .52), (-.05, 1.16, .56, .49, .47), (.48, 1.16, .57, .50, .47), (.84, 1.16, .48, .45, .42), (1.06, 1.18, .26, .26, .25)]
    p.on("Hips", "Spine", "Chest"); p.loft(P0, fc, seg=20, glow=NC, dec=rs); p.on("Tail1", "Tail2", "Tail3"); tl = lambda q, m, t: mix(fc(q, m, t), "#1f7f78", 1 if .80 < t[0] < .90 or .36 < t[0] < .43 else 0)
    p.tube([(0, .98, 1.24), (0, 1.28, 1.24), (0, 1.54, 1.38), (0, 1.66, 1.66), (0, 1.58, 1.92), (0, 1.34, 1.96), (0, 1.26, 1.78)], [.11, .115, .12, .125, .13, .13, .06], tl, seg=9, n=22, edge=0, dec=[p.tex3("rosette", .5)])
    p.on("Chest", "Neck", "Head"); p.loft([(-.60, 1.30, .48, .48, .48), (-.98, 1.46, .46, .48, .46)], fc, seg=18, glow=NC, dec=rs); p.on("Head"); p.den = 1.6
    HD = [(-.80, 1.54, .44, .44, .42), (-1.02, 1.58, .58, .50, .48), (-1.28, 1.54, .55, .44, .46), (-1.48, 1.45, .43, .32, .36), (-1.64, 1.39, .33, .22, .27), (-1.74, 1.37, .22, .14, .17)]; p.loft(HD, lambda c, n, s: mix(fc(c, n, s), CW, min(1, max(0, (1.40 - c.z) * 7))), seg=22, glow=NC, dec=[("rosette", lambda q, m, t: ((q[1] + 1.12) / .84 + .25, (q[2] - 1.56) / .84 + .25) if abs(m.x) > .55 and q[1] > -1.34 else None)])
    for s in (1, -1): p.ball((s * .135, -1.66, 1.325), (.18, .14, .13), CW, 12, 8)
    p.ball((0, -1.63, 1.18), (.16, .11, .08), CW, 9, 6); p.slab((0, -1.775, 1.45), (0, -1, .35), [(-.115, .05), (.115, .05), (.05, -.05), (0, -.08), (-.05, -.05)], .08, "#5a3a34", bulge=.03, bev=.015, edge=.2); p.tube([(-.22, -1.73, 1.25), (-.10, -1.80, 1.21), (0, -1.805, 1.26), (.10, -1.80, 1.21), (.22, -1.73, 1.25)], .014, "#5a3a34", seg=5, n=12)
    ear(p, (.42, -1.00, 2.02), .215, A, "#e09078", roll=20)
    cap = [(-.86, 1.86, .30, .20, .06), (-1.04, 1.90, .37, .23, .06), (-1.24, 1.86, .34, .20, .06), (-1.42, 1.74, .22, .14, .06), (-1.52, 1.66, .10, .07, .05)]; p.loft(cap, lambda c, n, s: mix("#1a6a68", "#3aa89c", min(1, max(0, .4 + .6 * n.z))), seg=16, glow=NC)  # mu ngoc
    p.tube([p.on_l(cap, y, k)[0] for y, k in ((-1.52, 0), (-1.42, 62), (-1.26, 84), (-1.04, 88), (-.86, 60), (-.84, 0), (-.86, -60), (-1.04, -88), (-1.26, -84), (-1.42, -62))], .036, gold, seg=6, n=26, closed=True, edge=0); p.tube([p.on_l(cap, y, 0)[0] for y in (-1.46, -1.30, -1.10, -.92)], .026, gold, seg=5, n=8, edge=0, up=(1, 0, 0))
    eyes(p, .315, -1.42, 1.63, .135, (.50, -1, .08), iris="#e8941c", brow=None, lid=AL, HD=HD); p.den = 1; p.on("Chest", "Neck")
    for y, z, K, L in ((-1.16, 1.24, (-.26, 0, .26), .46), (-1.12, 1.06, (-.34, -.12, .12, .34), .48), (-1.02, .92, (-.24, 0, .24), .40)):
        for x in K: p.fur((x, y + abs(x) * .4, z), (x * 1.6, -1, .1), (x * .4, .16, -1), L, .31, CW, CD, **{**FUR, "th": .38})
    legs(p, fc, claw=CW, R=.86)
    for n, (h, k, a, par) in p.legs.items(): o = 1 if a.x > 0 else -1; p.on(n + "_Up"); p.slab((a.x + o * .235, a.y - .02, .76), (o, 0, .05), [(math.cos(i * pi / 5) * (.115 if i % 2 else .080), math.sin(i * pi / 5) * (.115 if i % 2 else .080)) for i in range(10)], .05, "#6aa838", bev=0, edge=0); p.ball((a.x + o * .262, a.y - .02, .76), (.02, .035, .035), "#c8402c", 7, 4)
    cuff(p, .30, .235, .14, gold); y0 = .12; z = yen(p, P0, y0, gem="#5fd040", fr=gold, kx=.88); return ket(p, .62, y0, z, dict(drop=.5, headlow=6, tail=1.6))


@thu
def mount_mammoth():
    p = new("mount_mammoth", tail=[(0, 1.10, 1.24), (0, 1.24, 1.14), (0, 1.30, .94), (0, 1.34, .70)]); A, AD, AL = "#b0704a", "#7e4a2e", "#cc9468"; fc = shade(AD, A, AL)
    P0 = [(-1.00, 1.24, .52, .54, .50), (-.70, 1.24, .72, .68, .62), (-.10, 1.18, .74, .62, .62), (.50, 1.15, .74, .60, .60), (.94, 1.12, .62, .54, .52), (1.18, 1.12, .34, .32, .30)]; p.on("Hips", "Spine", "Chest"); p.loft(P0, fc, seg=20, glow=NC)
    p.on("Hips"); ring(p, P0, .78, pm(26, 54, 82, 110), .42, .36, AL, AD); ring(p, P0, 1.02, pm(0, 34, 68, 102), .42, .34, A, AD); p.on("Spine"); ring(p, P0, .34, pm(104, 130), .40, .36, A, AD, d=(0, .3, -1)); ring(p, P0, -.10, pm(104, 130), .40, .36, A, AD, d=(0, .3, -1))
    p.on("Tail1", "Tail2", "Tail3"); p.tube([(0, 1.10, 1.24), (0, 1.27, 1.12), (0, 1.33, .92), (0, 1.35, .74)], [.075, .06, .05, .045], A, seg=7, n=8)
    for a in range(5): t = a * 2 * pi / 5; p.fur((math.cos(t) * .03, 1.35 + math.sin(t) * .03, .80), (math.cos(t), math.sin(t), 0), (math.cos(t) * .2, math.sin(t) * .2, -1), .38, .22, AL, AD, **FUR)
    p.on("Chest", "Neck", "Head"); p.loft([(-.62, 1.32, .60, .60, .56), (-1.02, 1.42, .58, .60, .52)], fc, seg=18, glow=NC); p.on("Head"); p.den = 1.6
    HD = [(-.80, 1.52, .54, .60, .50), (-1.04, 1.56, .66, .68, .56), (-1.30, 1.50, .62, .58, .54), (-1.50, 1.38, .46, .40, .44), (-1.62, 1.30, .30, .26, .32)]; p.loft(HD, fc, seg=22, glow=NC)
    tk = lambda q, m, t: mix(mix(AD, A, .6 + .4 * m.z), "#6a3e28", .5 if (t[0] * 13) % 1 < .16 else 0); p.tube([(0, -1.50, 1.36), (0, -1.72, 1.16), (0, -1.92, 1.02), (0, -2.10, 1.06), (0, -2.20, 1.26), (0, -2.18, 1.46)], [.27, .225, .185, .160, .145, .150], tk, seg=11, n=22, edge=0); p.ball((0, -2.19, 1.47), (.165, .13, .10), "#c88862", 11, 7)  # voi cong len
    for s in (1, -1):
        p.ball((s * .062, -2.25, 1.53), (.036, .035, .038), "#4a2a20", 7, 4); p.horn([(s * .32, -1.50, 1.12), (s * .42, -1.74, .92), (s * .46, -2.00, .92), (s * .40, -2.14, 1.12), (s * .32, -2.12, 1.26)], [.120, .125, .105, .070, .012], lambda c, n, t: mix("#d8b888", "#fdf2dc", min(1, .3 + t[0] * 2)), seg=10, n=16); p.tube([(s * .30 + math.cos(b) * .10, -1.56 + math.sin(b) * .05, 1.07 + math.sin(b) * .11) for b in [i * pi / 4 for i in range(8)]], .03, gold, seg=5, n=12, closed=True, edge=0)
        e = V((s * .74, -1.00, 1.42)); q = Euler((math.radians(4), math.radians(s * -8), math.radians(s * 26))).to_matrix(); p.ball(e, (.30, .10, .42), A, 14, 9, M=q)  # tai xoe long
        for i, (x, z, L) in enumerate(((-.10, .22, .40), (.10, .24, .40), (.22, .06, .40), (-.08, -.04, .44), (.10, -.08, .46), (0, -.24, .40))): p.fur(e + q @ V((s * x, -.095, z)), q @ V((0, -1, .1)), q @ V((s * (.15 + x), 0, -1)), L, .28, AL if i % 2 else A, AD, **FUR)
    for y, z, K, L in ((-1.44, 1.96, (-.12, .12), .40), (-1.28, 2.10, (-.24, 0, .24), .50), (-1.08, 2.18, (-.34, -.12, .12, .34), .54), (-.88, 2.12, (-.44, -.16, .16, .44), .54), (-.70, 1.98, (-.40, 0, .40), .48)):
        for x in K: p.fur((x, y, z - x * x * .9), (x * 1.5, -.5, 1), (x * 1.2, .8, .20), L, .36, AL, AD, **{**FUR, "th": .36, "lift": .02})
    p.tube([p.on_l(HD, -1.30 + abs(k) * .0014, k)[0] + p.on_l(HD, -1.30, k)[1] * .07 for k in range(-84, 85, 14)], .068, gold, seg=7, n=20, flatk=1.5, edge=0); ngoc(p, (0, -1.405, 2.02), (0, -1, .55), .155)
    eyes(p, .405, -1.475, 1.60, .128, (.55, -1, .06), iris="#8a4a1e", brow=None, lid=A, HD=HD); p.den = 1; p.on("Chest")
    p.tube([(math.sin(a) * .76, -.84 - math.cos(a) * .32, .88 - math.cos(a) * .06 + (1 - math.cos(a)) * .24) for a in [math.radians(k) for k in range(-100, 101, 20)]], .070, lambda q, m, t: mix(gold(q, m, t), CR, 1 if (t[0] * 13) % 1 < .5 else 0), seg=7, n=26, flatk=1.5, edge=0); ngoc(p, (0, -1.25, .82), (0, -1, 0), .16)
    legs(p, fc, claw="#f4e2c0", R=1.10); cuff(p, .33, .305, .22, "#f0dcb8", rims=gold, dec="xoan"); y0 = .20; z = yen(p, P0, y0, gem="#2fc45e", fr=gold); return ket(p, .60, y0, z, dict(drop=.5, headlow=5, tail=1.2))


@thu
def mount_deer():
    p = new("mount_deer", **SL); A, AD, AL, CW, CD, GR, GR2 = "#e09650", "#b06a30", "#f4ba7c", "#fdf0da", "#dcc09a", "#8fc83a", "#4c8a1e"; fc = shade(AD, A, AL); fb = lambda c, n, s: mix(fc(c, n, s), CW, min(1, max(0, (-n.z - .40) * 4)))
    p.on("Hips", "Spine", "Chest"); p.loft(SB, fb, seg=20, glow=NC); co_dai(p, fc); p.on("Tail1", "Tail2", "Tail3")
    for a in range(6): t = a * pi / 3; p.fur((math.cos(t) * .06, .92, 1.50 + math.sin(t) * .05), (math.cos(t), .1, math.sin(t)), (math.cos(t) * .30, .65, .65), .44, .27, CW, CD, **FUR)
    p.on("Head"); p.den = 1.6; HD = [(-.78, 2.16, .26, .26, .25), (-.98, 2.19, .37, .33, .32), (-1.20, 2.14, .36, .28, .30), (-1.40, 2.04, .26, .19, .21), (-1.58, 1.98, .18, .13, .145), (-1.70, 1.97, .115, .08, .095)]; p.loft(HD, lambda c, n, s: mix(fc(c, n, s), CW, min(1, max(0, (-n.z - .10) * 3 + (-c.y - 1.56) * 2))), seg=20, glow=NC)
    p.ball((0, -1.715, 2.02), (.080, .055, .055), "#4a2c26", 10, 6); smile(p, HD, ((-1.69, 170), (-1.64, 135), (-1.54, 116), (-1.44, 106)), w=.013); leafear(p, (.29, -.94, 2.26), (1, .25, .10), .54, .30, A, AD, ("#f4c4a8", "#d08a70"), n=(.25, -1, .4)); eyes(p, .285, -1.245, 2.19, .108, (.78, -1, .08), iris="#a85a1c", brow=None, lid=AL, HD=HD)
    p.tube([p.on_l(HD, -1.14, k)[0] + p.on_l(HD, -1.14, k)[1] * .03 for k in range(-80, 81, 16)], .038, gold, seg=6, n=16, flatk=1.5, edge=0); ngoc(p, (0, -1.24, 2.45), (0, -1, .7), .092); wd = lambda q, m, t: mix("#6a4028", "#a86c42", .5 + .5 * m.z); tip = []
    for s in (1, -1):  # gac cay no hoa
        p.tube([(s * .13, -1.00, 2.44), (s * .24, -.92, 2.64), (s * .46, -.84, 2.78), (s * .66, -.80, 2.98)], [.072, .066, .055, .030], wd, seg=7, n=12, edge=0); p.tube([(s * .26, -.91, 2.66), (s * .24, -.94, 2.86), (s * .32, -.92, 3.04)], [.055, .046, .024], wd, seg=6, n=7, edge=0); p.tube([(s * .48, -.84, 2.79), (s * .74, -.88, 2.78)], [.045, .022], wd, seg=6, n=5, edge=0); p.tube([(s * .19, -.96, 2.56), (s * .10, -1.10, 2.68)], [.045, .018], wd, seg=6, n=4, edge=0); tip += [(s * .70, -.80, 3.00, .26), (s * .33, -.92, 3.06, .25), (s * .78, -.88, 2.78, .22)]
    for i, (x, y, z, r) in enumerate(tip):
        for a in range(6): t = a * pi / 3 + i; d = V((math.cos(t), .25 * math.sin(t * 2), math.sin(t))); p.fur(V((x, y, z)) - d * .02, (.5 if x > 0 else -.5, -.8, .4), d + V((0, .1, 0)), r * 1.15, r * .74, GR, GR2, rows=4, th=.10, lift=.12)
        p.flower((x * 1.02, y - .07, z), r * .60, (.5 if x > 0 else -.5, -.8, .4), seed=i)
    p.on("Jaw"); p.loft([(-1.1, 1.90, .18, .06, .08), (-1.35, 1.88, .14, .05, .07), (-1.58, 1.89, .09, .04, .05)], CW, seg=9, glow=NC); p.den = 1; p.on("Chest", "Neck")
    for y, z, K, L in ((-1.12, 1.80, (-.16, 0, .16), .42), (-1.08, 1.60, (-.24, -.08, .08, .24), .46), (-1.02, 1.40, (-.26, -.09, .09, .26), .46), (-.92, 1.22, (-.22, 0, .22), .42)):
        for x in K: p.fur((x, y + abs(x) * .55, z), (x * 2, -1, .1), (x * .5, .16, -1), L, .29, CW, CD, **{**FUR, "th": .40})
    p.on("Chest")
    for y, K in ((-.50, pm(40, 64, 88)), (-.34, pm(52, 78, 100))):
        for k in K: c, n = p.on_l(SB, y, k); p.fur(c + n * .02, n, (n.x * .2, .5, -.8), .30, .20, GR, GR2, rows=4, th=.10, lift=.10)
    dx = [("xoankem", lambda q, m, t: ((q[1] - (-.46 if q[1] < 0.05 else .56)) / .30 + .5, (q[2] - .92) / .30 + .5) if abs(m.x) > .5 and q[2] > .60 else None)]; manh(p, fc, 1.02, dec=dx); hoof(p, HOOF, .72); cuff(p, .32, .150, .17, "#f0b850", rims=gold); y0 = .12; z = yen(p, SB, y0, gem="#2fc45e", fr=gold, kx=.74, w=.70); return ket(p, .60, y0, z, dict(drop=.5, headlow=8, tail=1.2))


@thu
def mount_tricera():
    p = new("mount_tricera", da="vay", tail=[(0, 1.04, 1.06), (0, 1.36, .98), (0, 1.68, .98), (0, 1.98, 1.10)]); A, AD, AL, CW, RD = "#b4503c", "#7c3028", "#d4785a", "#f6e2b8", "#8a3a34"; fc = shade(AD, A, AL); fb = lambda c, n, s: mix(fc(c, n, s), "#e0b07c", min(1, max(0, (-n.z - .45) * 5)))
    P0 = [(-1.00, 1.12, .48, .46, .46), (-.70, 1.12, .66, .58, .58), (-.10, 1.08, .70, .57, .57), (.50, 1.07, .69, .56, .56), (.88, 1.05, .56, .48, .48), (1.20, 1.00, .34, .31, .30), (1.55, .98, .20, .18, .18), (1.90, 1.08, .08, .08, .08), (2.02, 1.14, .03, .03, .03)]
    p.on("Hips", "Spine", "Chest", "Tail1", "Tail2", "Tail3"); p.loft(P0, fb, seg=20, glow=NC)
    for i, y in enumerate((.86, 1.04, 1.22, 1.40, 1.58, 1.74)): c, n = p.on_l(P0, y, 0); p.on("Hips" if y < 1.1 else "Tail1" if y < 1.45 else "Tail2"); r = .125 - i * .015; p.ball(c, (r, r * 1.05, r * .85), CW, 9, 6)
    p.on("Chest", "Neck", "Head"); p.loft([(-.62, 1.16, .56, .52, .50), (-1.00, 1.20, .54, .52, .46)], fb, seg=18, glow=NC); p.on("Head"); p.den = 1.6
    HD = [(-.90, 1.24, .46, .46, .42), (-1.10, 1.26, .56, .50, .48), (-1.34, 1.20, .55, .42, .46), (-1.58, 1.09, .42, .30, .36), (-1.80, 1.01, .28, .21, .26), (-1.96, .97, .15, .13, .17)]; p.loft(HD, lambda c, n, s: mix(fc(c, n, s), CW, 1 if c.z < .90 and c.y < -1.5 or c.y < -1.88 else 0), seg=22, glow=NC); smile(p, HD, ((-1.93, 140), (-1.84, 118), (-1.70, 108), (-1.56, 104), (-1.46, 98)), "#4a2420")
    F0 = V((0, -.90, 1.34)); up_ = V((0, .30, 1)).normalized(); nf = V((0, -1, .30)).normalized(); W_ = lambda a, r, h=0: F0 + V((math.sin(a), 0, 0)) * r + up_ * math.cos(a) * r + nf * h
    p.ball(F0, (.70, .10, .70), RD, 18, 8, M=Euler((-.29, 0, 0)).to_matrix())  # diem co hinh hoa
    for a in range(-120, 121, 30):
        t = math.radians(a); u = V((math.sin(t), 0, 0)) + up_ * math.cos(t); c = W_(t, .70); PT = [(-.17, -.30), (.17, -.30), (.225, .06), (.12, .22), (-.12, .22), (-.225, .06)]; p.slab(c, nf, PT, .14, CW, up=tuple(u), bev=.02, edge=.3)
        p.slab(c + nf * .055 - u * .03, nf, [(x * .78, y * .78) for x, y in PT], .08, zz(RD, "#c05a44"), up=tuple(u), bev=.012, edge=.2); p.slab(c - nf * .055 - u * .03, -nf, [(x * .78, y * .78) for x, y in PT], .06, RD, up=tuple(u), bev=0, edge=0)
        for r, col, h in ((.088, "#f4b83c", .105), (.050, RD, .115)): p.slab(c + nf * h, nf, [(math.cos(i * pi / 3) * r, math.sin(i * pi / 3) * r) for i in range(6)], .03, col, up=tuple(u), bev=0, edge=0)
    hc = lambda c, n, t: mix("#c89458", "#fdf0cc", min(1, .15 + t[0] * 2)); p.horn([(0, -1.72, 1.16), (0, -1.84, 1.34), (0, -1.86, 1.54)], [.125, .100, .010], hc, seg=11, n=9); ngoc(p, (0, -1.30, 1.70), (0, -1, .8), .125, k=.85)
    for s in (1, -1): p.horn([(s * .30, -1.26, 1.56), (s * .38, -1.42, 1.78), (s * .42, -1.42, 2.06)], [.150, .120, .010], hc, seg=11, n=10); p.ball((s * .11, -1.90, 1.09), (.036, .03, .03), "#4a2420", 7, 4); p.fang((s * .50, -1.18, 1.00), (s * .74, -1.16, .84), .09, col=CW)
    eyes(p, .37, -1.46, 1.33, .138, (.58, -1, .06), iris="#f0a01c", brow=AD, ang=.12, lid=A, HD=HD); p.on("Jaw"); p.loft([(-1.15, .80, .34, .08, .10), (-1.5, .78, .28, .06, .09), (-1.84, .82, .13, .05, .06)], CW, seg=11, glow=NC); p.den = 1
    legs(p, fc, claw=CW, R=1.04); cuff(p, .33, .285, .20, "#f0dcb8", rims=gold, dec="xoan"); y0 = .16; z = yen(p, P0, y0, gem="#2fc45e", fr=gold); return ket(p, .62, y0, z, dict(drop=.5, headlow=8, tail=1.4))


# ================= chim hai chan =================
def chim(name, tail, head, neck=(0, -.50, 1.42), u=.62, step=1.0):  # xuong chim: hai chan, goi gap ra sau, nhip chay nay dau
    p = PH(name, edge=.02); p.da = "long"; p.dk = .72; p.tex = TEX; p.u = u; p.face = (0, -1.2, head[2]); hips, chest = (0, .20, 1.22), (0, -.34, 1.26); m = (V(hips) + V(chest)) / 2
    p.bone("Root", "", (0, 0, 0), (0, 0, .4), False); p.bone("Hips", "Root", hips, (V(hips) + m) / 2); p.bone("Spine", "Hips", (V(hips) + m) / 2, (m + V(chest)) / 2); p.bone("Chest", "Spine", (m + V(chest)) / 2, chest); p.bone("Neck", "Chest", neck, head); p.bone("Head", "Neck", head, V(head) + V((0, -.6, 0))); p.legs = {}
    for i in range(3): p.bone("Tail%d" % (i + 1), "Tail%d" % i if i else "Hips", tail[i], tail[i + 1])
    for s, q in ((1, "BL"), (-1, "BR")):
        h, k, a = V((s * .27, .06, 1.02)), V((s * .27, .20, .56)), V((s * .27, .04, .13)); p.bone(q + "_Up", "Hips", h, k); p.bone(q + "_Low", q + "_Up", k, a); p.bone(q + "_Foot", q + "_Low", a, a + V((0, -.4, -.08))); p.legs[q] = (h, k, a, "Hips")
    s1 = lambda t, ph=0: math.sin(2 * pi * (t + ph)); tl = lambda t, k=1: {"Tail%d" % (i + 1): (3 * k * s1(t, -.1 * i), 0, 4 * k * s1(t, .1 - .12 * i)) for i in range(3)}
    p.act("Idle", 2.4, lambda t: {"Hips": ((0, 0, 0), (0, 0, -.03 - .02 * s1(t))), "Chest": (-1.2 * s1(t, -.05), 0, 0), "Neck": (2.5 * s1(t, -.1), 0, 2 * s1(t, .2)), "Head": (2.5 * s1(t, -.2), 2 * s1(t, .1), 6 * s1(t, .15)), **tl(t)}, lambda t: {"BL": (0, 0, 0), "BR": (0, 0, 0)})
    def feet(t):
        o = {}
        for n, ph in (("BL", 0), ("BR", .5)):
            u_, D, S_ = (t + ph) % 1, .44, .50 * step
            if u_ < D: o[n] = (0, S_ * (2 * u_ / D - 1), 0, 0)
            else: v = (u_ - D) / (1 - D); w = v * v * (3 - 2 * v); o[n] = (0, S_ * (1 - 2 * w), .38 * math.sin(pi * v), 34 * math.sin(2 * pi * v))
        return o
    p.act("Charge", .56, lambda t: {"Hips": ((5, 2.5 * s1(t, .05), 3 * s1(t, .25)), (.03 * s1(t, .05), 0, -.09 + .06 * s1(2 * t, .1))), "Chest": (2 - 1.5 * s1(2 * t), 0, -3 * s1(t, .25)), "Neck": (7 - 4 * s1(2 * t, .12), 0, 0), "Head": (-9 + 5 * s1(2 * t, .05), 0, 0), **tl(t, 1.6)}, feet)
    return p


def chan_chim(p, col, claw="#4a3a38", dark="#a8763a", thigh=None):  # chan vay, ba ngon vuot
    for n, (h, k, a, par) in p.legs.items():
        p.on(par, n + "_Up", n + "_Low")
        if thigh: p.loft([(.66, k.y - .02, .13, .14, .14, a.x), (.84, .12, .21, .24, .24, a.x), (1.10, .06, .22, .28, .28, a.x * .9)], thigh, seg=12, axis="z", glow=NC)
        p.tube([(a.x, .08, .98), (a.x, .19, .60), (a.x, .13, .36), (a.x, .05, .12)], [.17, .115, .100, .115], lambda q, m, t: mix(col if not callable(col) else col, dark, .55 if (t[0] * 9) % 1 < .16 else 0), seg=9, n=16, edge=0); p.on(n + "_Foot"); p.ball((a.x, .02, .085), (.135, .15, .085), col, 10, 6, zmin=0)
        for dx, dy, L in ((-.13, -.26, 1), (0, -.31, 1), (.13, -.26, 1), (0, .24, .8)): q = V((a.x + dx, dy, .06)); p.tube([(a.x + dx * .3, dy * .3, .085), q + V((0, 0, .02)), q + V((dx * .3, dy * .22, -.01))], [.072, .066, .055], col, seg=7, n=5, edge=0); p.fang(q + V((dx * .3, dy * .18, .02)), q + V((dx * .75, dy * .62, -.045)), .052, col=claw)


CB = [(-.74, 1.30, .24, .28, .32), (-.52, 1.28, .43, .42, .46), (-.10, 1.24, .54, .44, .48), (.30, 1.26, .50, .40, .44), (.62, 1.32, .34, .28, .30), (.84, 1.36, .14, .14, .14)]  # than chim
VC = [(.88, -.40, .10, .10, .10, 0), (.98, -.47, .25, .20, .26, 0), (1.16, -.56, .34, .28, .30, 0), (1.42, -.62, .27, .25, .27, 0), (1.72, -.70, .195, .19, .20, 0), (2.02, -.80, .175, .17, .18, 0), (2.24, -.86, .19, .18, .18, 0)]  # co dai


def nguc(p, ca, cb, rows=((-.86, 1.46, (-.12, .12)), (-.88, 1.28, (-.24, 0, .24)), (-.80, 1.10, (-.18, .0, .18))), L=.32, W=.28):  # long nguc xep vay
    p.on("Chest")
    for y, z, K in rows:
        for x in K: p.fur((x, y + abs(x) * .7, z + .10), (x * 2.4, -1, .05), (x * .5, .30, -1), L, W, ca, cb, rows=4, veins=False, th=.24, lift=-.05, sharp=.12)


def canh(p, cols, L=.64, W=.29, veins=True, y0=-.46):  # canh ep hai ben, ba lop
    p.on("Chest", "Spine")
    for s in (1, -1):
        for r_, (z, n, k) in enumerate(((1.16, 4, 1.0), (1.32, 4, .92), (1.46, 3, .80))):
            for i in range(n): ca, cb = cols[(i + r_) % len(cols)]; y = y0 + i * .22 + r_ * .04; c = p.on_l(CB, y, s * (112 - r_ * 26))[0]; p.fur(c + V((s * (.045 + .012 * (3 - r_)), 0, 0)), (s, -.05, .15), (s * .05, 1, -.42 + r_ * .10), L * k, W, ca, cb, rows=4, veins=veins, th=.12, lift=.05, sharp=.08)


def mo(p, y, z, L, h, w, col, hook=.0, dark="#8a5a28"):  # mo: loft thuon, chop cong xuong
    p.loft([(y, z, w, h, h * .9), (y - L * .35, z - hook * .15, w * .80, h * .82, h * .78), (y - L * .72, z - hook * .5, w * .50, h * .52, h * .56), (y - L, z - hook, w * .12, h * .12, h * .16)], col, seg=14, pw=2.0, glow=NC)
    for s in (1, -1): p.tube([(s * w * .98, y - .01, z - h * .28), (s * w * .82, y - L * .33, z - h * .30 - hook * .15), (s * w * .48, y - L * .70, z - h * .26 - hook * .5)], .013, dark, seg=5, n=8)


@thu
def mount_leafbird():
    p = chim("mount_leafbird", [(0, .62, 1.36), (0, .92, 1.50), (0, 1.24, 1.62), (0, 1.60, 1.72)], (0, -.86, 2.24)); A, AD, AL, GR, GR2 = "#ecd6ac", "#c4a478", "#fbeccb", "#9ccc3a", "#5a9420"; fc = shade(AD, A, AL); g2 = [(GR, GR2), ("#8abe34", "#4c8a1e"), ("#b4d84a", "#6aa428")]
    p.on("Hips", "Spine", "Chest"); p.loft(CB, fc, seg=18, glow=NC); p.on("Chest", "Neck", "Head"); p.loft(VC, fc, seg=15, axis="z", glow=NC); nguc(p, AL, AD); canh(p, g2)
    p.on("Tail1", "Tail2", "Tail3")
    for r_, (z, n, L, el) in enumerate(((1.30, 5, .86, .12), (1.40, 5, 1.02, .42), (1.46, 4, 1.04, .78))):
        for i in range(n): a = (i - (n - 1) / 2) * .36; p.fur((math.sin(a) * .22, .60 + r_ * .04, z), (math.sin(a) * .8, -.45 * el, 1), (math.sin(a) * .95, 1, el), L, .38, *g2[(i + r_) % 3], rows=5, veins=True, th=.14, lift=-.06)
    p.on("Head"); p.den = 1.6; HD = [(-.62, 2.32, .20, .20, .20), (-.78, 2.35, .29, .27, .27), (-.96, 2.34, .30, .26, .26), (-1.12, 2.29, .23, .19, .20), (-1.22, 2.26, .15, .13, .14)]; p.loft(HD, fc, seg=20, glow=NC); mo(p, -1.14, 2.25, .46, .105, .165, "#e8a860", hook=.07)
    for x, y, z, d, L in ((0, -1.00, 2.56, (0, .25, 1), .46), (.13, -.95, 2.54, (.55, .55, .8), .50), (.0, -.86, 2.58, (0, .9, .7), .58), (.20, -.84, 2.48, (.8, .8, .4), .54), (.10, -.74, 2.50, (.3, 1, .45), .62), (.20, -.70, 2.38, (.7, 1, 0), .52), (0, -.66, 2.44, (0, 1, .1), .56)):
        for s in ((1, -1) if x else (1,)): p.fur((s * x, y, z), (s * d[0] * .6, -d[2], d[1] + .3), (s * d[0], d[1], d[2]), L, .30, *g2[int(L * 50) % 3], rows=4, veins=True, th=.30, lift=-.08)
    for s in (1, -1): c, n = p.on_l(HD, -.82, s * 100); dia(p, c, n, .095, ("#1c867b", "#d8f0c8", "#1c867b"), 1.15)
    eyes(p, .25, -1.03, 2.38, .108, (.75, -1, .08), iris="#7a4420", lid=A, HD=HD); p.den = 1; chan_chim(p, "#dca866"); y0 = .06; z = yen(p, CB, y0, gem="#a8d84a", kx=.80, w=.62); return ket(p, .64, y0, z)


@thu
def mount_skullbird():
    p = chim("mount_skullbird", [(0, .60, 1.34), (0, .88, 1.42), (0, 1.16, 1.46), (0, 1.46, 1.46)], (0, -.80, 1.80), neck=(0, -.50, 1.36)); A, AD, AL, BR, BD = "#eed8b0", "#c0a078", "#faebcc", "#a8583a", "#6a3222"; g2 = [(BR, BD), ("#b8683f", "#7a3c26"), ("#98503a", "#5e2c20")]; fc = shade(AD, A, AL)
    p.on("Hips", "Spine", "Chest"); p.loft(CB, shade(BD, BR, "#c07850"), seg=18, glow=NC); p.on("Chest", "Neck", "Head"); p.loft([(.86, -.38, .10, .10, .10, 0), (.96, -.45, .28, .20, .28, 0), (1.12, -.54, .38, .32, .34, 0), (1.42, -.64, .37, .32, .33, 0), (1.70, -.74, .34, .30, .31, 0), (1.92, -.80, .30, .28, .28, 0)], fc, seg=16, axis="z", glow=NC); nguc(p, AL, AD, rows=((-.96, 1.62, (-.16, .16)), (-.92, 1.44, (-.28, 0, .28)), (-.90, 1.26, (-.28, -.09, .09, .28)), (-.80, 1.08, (-.18, 0, .18))), W=.32); canh(p, g2, veins=False)
    p.on("Tail1", "Tail2", "Tail3")
    for r_, (z, n, L, el) in enumerate(((1.28, 5, .74, -.10), (1.38, 5, .84, .16), (1.44, 4, .82, .46))):
        for i in range(n): a = (i - (n - 1) / 2) * .34; p.fur((math.sin(a) * .22, .58 + r_ * .04, z), (math.sin(a) * .8, -.4 * el, 1), (math.sin(a) * .85, 1, el), L, .32, *(g2[(i + r_) % 3] if (i + r_) % 4 else (AL, AD)), rows=5, veins=False, th=.16, lift=-.10)
    p.on("Head"); p.den = 1.6; HD = [(-.54, 1.94, .28, .26, .26), (-.74, 1.98, .39, .34, .34), (-.96, 1.96, .39, .31, .33), (-1.14, 1.90, .30, .24, .27), (-1.24, 1.88, .22, .19, .22)]; p.loft(HD, fc, seg=20, glow=NC); mo(p, -1.14, 1.88, .62, .215, .225, lambda c, n, s: mix("#e08a24", "#ffc860", min(1, max(0, .45 + .6 * n.z))), hook=.26)
    bn = lambda c, n, s: mix("#c9a06a", "#f8ecd0", min(1, max(0, .45 + .6 * n.z))); p.loft([(-.62, 2.20, .30, .20, .08), (-.80, 2.24, .38, .20, .14), (-.98, 2.20, .34, .18, .14), (-1.14, 2.12, .23, .14, .10), (-1.28, 2.05, .14, .10, .07), (-1.36, 2.02, .07, .05, .05)], bn, seg=16, glow=NC)
    for s in (1, -1): p.ball((s * .20, -1.035, 2.285), (.095, .075, .075), "#4a342c", 10, 6, M=Euler((.5, 0, s * .35)).to_matrix()); p.fang((s * .33, -1.02, 2.08), (s * .36, -1.06, 1.90), .045, col=IV); p.fang((s * .36, -.86, 2.08), (s * .40, -.88, 1.84), .055, col=IV)
    for x, y, z, d, L in ((0, -.72, 2.40, (0, .5, 1), .40), (.14, -.70, 2.40, (.5, .6, .9), .42), (.26, -.62, 2.28, (.8, .7, .5), .46), (.0, -.56, 2.32, (0, 1, .6), .50), (.14, -.52, 2.24, (.35, 1, .3), .52), (.24, -.50, 2.08, (.6, 1, -.1), .46), (0, -.48, 2.10, (0, 1, 0), .50), (.12, -.44, 1.92, (.3, 1, -.4), .44)):
        for s in ((1, -1) if x else (1,)): p.fur((s * x, y, z), (s * d[0] * .6, -d[2], d[1] + .3), (s * d[0], d[1], d[2]), L, .27, *g2[int(L * 50) % 3], rows=4, veins=False, th=.2, lift=-.06)
    eyes(p, .31, -1.05, 1.99, .112, (.72, -1, .04), iris="#d8781c", brow="#c8a878", ang=.12, lid=AD, HD=HD); p.den = 1; chan_chim(p, "#e8a848", thigh=fc); y0 = .08; z = yen(p, CB, y0, gem="#3ac0b0", kx=.80, w=.62); return ket(p, .68, y0, z)


@thu
def mount_phoenix():
    p = chim("mount_phoenix", [(0, .62, 1.36), (0, .92, 1.56), (0, 1.24, 1.66), (0, 1.56, 1.56)], (0, -.86, 2.18)); A, AD, AL, OR, RD, YE = "#f2cfa0", "#d89a60", "#fbe6c4", "#ff8a22", "#d8301c", "#ffc83a"; g2 = [(YE, "#f0701a"), (OR, RD), ("#f0501c", "#a81c1c")]; fc = shade(AD, A, AL); fr = shade("#a82a1c", "#e8582a", "#ff8a3a")
    p.on("Hips", "Spine", "Chest"); p.loft(CB, fr, seg=18, glow=NC); p.on("Chest", "Neck", "Head"); p.loft(VC, lambda c, n, s: mix(fr(c, n, s), A, min(1, max(0, -n.y * 2.2 + .3))), seg=15, axis="z", glow=NC); nguc(p, AL, AD); canh(p, g2, veins=False)
    p.on("Neck", "Chest")
    for z, y in ((2.06, -.72), (1.84, -.62), (1.62, -.54)):
        for x in (-.16, 0, .16): p.fur((x, y + abs(x) * -.3, z), (x * 4, 1, .1), (x * .6, .40, -1), .36, .24, *g2[1 if x else 0], rows=4, veins=False, th=.2, lift=.10)
    p.on("Tail1", "Tail2", "Tail3")  # duoi lua vong cau vong
    for i, (x, h, L, w) in enumerate(((0, .62, 1.0, .15), (.16, .50, .98, .14), (-.16, .50, .98, .14), (.30, .30, .90, .13), (-.30, .30, .90, .13), (.38, .08, .74, .12), (-.38, .08, .74, .12), (.10, .20, .80, .13), (-.10, .20, .80, .13))):
        ca, cb = g2[i % 3]; p.tube([(x * .5, .62, 1.36), (x * 1.2, .62 + L * .42, 1.42 + h * .72), (x * 1.7, .62 + L * .82, 1.40 + h * .72), (x * 2.0, .62 + L * 1.08, 1.18 + h * .42), (x * 2.1, .62 + L * 1.12, .94 + h * .30)], [w * .35, w, w * 1.15, w * .85, .01], lambda q, m, t, ca=ca, cb=cb: mix(cb, ca, min(1, max(0, .35 + t[0] * .9 + .3 * m.z))), seg=8, n=14, edge=0, flatk=1.6)
    p.on("Head"); p.den = 1.6; HD = [(-.64, 2.26, .20, .20, .20), (-.80, 2.29, .28, .26, .26), (-.98, 2.27, .285, .24, .25), (-1.13, 2.22, .22, .18, .19), (-1.22, 2.20, .15, .13, .14)]; p.loft(HD, fc, seg=20, glow=NC); mo(p, -1.14, 2.19, .40, .105, .155, "#f0a050", hook=.10)
    for x, y, z, d, L in ((0, -1.06, 2.44, (0, .1, 1), .46), (.12, -1.00, 2.46, (.45, .35, 1), .46), (0, -.92, 2.50, (0, .6, 1), .60), (.18, -.92, 2.42, (.8, .55, .7), .50), (.10, -.80, 2.48, (.25, .9, .75), .66), (.22, -.80, 2.36, (.9, .8, .3), .52), (0, -.72, 2.42, (0, 1, .5), .66), (.16, -.68, 2.32, (.5, 1, .1), .56)):
        for s in ((1, -1) if x else (1,)): p.fur((s * x, y, z), (s * d[0] * .6, -d[2], d[1] + .3), (s * d[0], d[1], d[2]), L, .24, *g2[int(L * 50) % 3], rows=4, veins=False, th=.2, lift=.10, glow=.12)
    eyes(p, .24, -1.04, 2.31, .102, (.75, -1, .08), iris="#d8761c", brow="#e8582a", ang=.06, lid=AD, HD=HD); p.den = 1; chan_chim(p, "#f0913c"); y0 = .06; z = yen(p, CB, y0, gem="#ff8a1c", kx=.80, w=.62); return ket(p, .66, y0, z)


@thu
def mount_peacock():
    p = chim("mount_peacock", [(0, .62, 1.34), (0, .98, 1.30), (0, 1.40, 1.16), (0, 1.86, 1.00)], (0, -.86, 2.20)); T1, T2, T3, GR, GD_, CW, CD = "#1f9aa8", "#14607c", "#38c4b8", "#4fb838", "#1f6a2c", "#f4e2c0", "#c8a878"; g2 = [(T3, T2), (T1, "#0f4a68"), ("#4fc48a", "#1a7a5a")]; ft = shade(T2, T1, T3)
    p.on("Hips", "Spine", "Chest"); p.loft(CB, ft, seg=18, glow=NC); p.on("Chest", "Neck", "Head"); p.loft(VC, ft, seg=15, axis="z", glow=NC); nguc(p, CW, CD)
    p.on("Neck", "Chest")
    for i, (z, y) in enumerate(((2.02, -.94), (1.86, -.90), (1.70, -.88), (1.54, -.90), (1.40, -.94))):
        for x in ((-.12, .12) if i % 2 else (-.18, 0, .18)): p.fur((x, y + abs(x) * .8, z), (x * 5, -1, .1), (x * .5, .10, -1), .28, .21, *g2[(i + (x > 0)) % 3], rows=4, veins=False, th=.2, lift=.06, sharp=.15)
    canh(p, g2, veins=False); p.on("Chest")
    for s in (1, -1): c, n = p.on_l(CB, -.36, s * 74); curl(p, c + n * .15, n, .24, gold, w=.055, s=-s, a0=1.2); p.ball(c + n * .17, (.075, .075, .075), GR, 9, 6, glow=.2)
    p.on("Tail1", "Tail2", "Tail3"); long_ = lambda x, y, z, d, L, k=1.0: (p.fur((x, y, z), (x * .5, .1, 1), d, L, .30 * k, "#3a9a5a", GD_, rows=5, veins=True, th=.12, lift=-.04, sharp=.45), [(lambda o: (p.ball(o, (.135 * k, .155 * k, .042), gold, 9, 4), p.ball(o + V((0, 0, .022)), (.098 * k, .115 * k, .046), lambda c, n, t: mix(GR, "#b4f078", 1 if n.z > .9 else 0), 9, 4, glow=.2)))(V((x, y, z)) + V(d).normalized() * L * .86 + V((0, 0, .055)))])
    for r_, (z, n, L, el, sp) in enumerate(((1.24, 7, 1.62, -.34, .25), (1.34, 6, 1.20, -.20, .27), (1.42, 4, .80, -.06, .36))):
        for i in range(n): a = (i - (n - 1) / 2) * sp; long_(math.sin(a) * .22, .54 + r_ * .03, z, (math.sin(a) * 1.05, math.cos(a), el), L * (1 - abs(a) * .16), 1.0 - r_ * .06)
    p.on("Head"); p.den = 1.6; HD = [(-.66, 2.26, .19, .19, .19), (-.82, 2.29, .265, .25, .25), (-.98, 2.27, .265, .23, .24), (-1.12, 2.22, .205, .17, .18), (-1.21, 2.20, .14, .12, .13)]; p.loft(HD, lambda c, n, s: mix(ft(c, n, s), CW, min(1, max(0, (-c.y - .90) * 6))), seg=20, glow=NC); mo(p, -1.13, 2.19, .38, .095, .145, "#e8a860", hook=.09)
    p.tube([p.on_l(HD, -.90, k)[0] + p.on_l(HD, -.90, k)[1] * .02 for k in range(-70, 71, 20)], .032, gold, seg=6, n=12, edge=0)
    for i in range(7): a = (i - 3) * .40; d = V((math.sin(a), .22, math.cos(a))); o = V((math.sin(a) * .06, -.86, 2.48)); e = o + d * .50; p.tube([o, o + d * .25, e], [.030, .022, .020], gold, seg=5, n=4, edge=0); p.ball(e + d * .05, (.098, .045, .098), gold, 9, 4); p.ball(e + d * .05, (.070, .062, .070), GR, 8, 4, glow=.25)  # mao ngoc
    eyes(p, .225, -1.02, 2.31, .098, (.75, -1, .08), iris="#c8781c", lid="#e8d0a8", HD=HD); p.den = 1; chan_chim(p, "#e8a850"); y0 = .06; z = yen(p, CB, y0, gem="#4fd040", fr=gold, kx=.80, w=.62); return ket(p, .64, y0, z)


# ================= Than Lan: mau chuan cua ca bo =================
@thu
def mount_lizard():
    p = new("mount_lizard", da="vay", f=(.48, -.70, .90, .08, .48, .18), b=(.48, .84, .88, -.12, .48, .18), tail=[(0, 1.08, 1.22), (0, 1.72, 1.46), (0, 2.14, 2.10), (0, 1.80, 2.95)], neck=(0, -.88, 1.32), head=(0, -1.16, 1.82), jaw=(0, -1.35, 1.68), hips=(0, .76, 1.12), chest=(0, -.52, 1.14), u=.66, face=(0, -1.8, 2.0))
    G, GD_, GL, CR_, CD, OR, OD = "#2f9680", "#1c6456", "#58bfa2", "#ecd6a8", "#b8946a", "#f2ac38", "#b8701e"; fg = shade(GD_, G, GL); fc = lambda c, n, s: mix(fg(c, n, s), CR_, min(1, max(0, -n.z * 3 - .9)))
    P0 = [(-1.04, 1.18, .34, .34, .34), (-.78, 1.14, .55, .47, .47), (-.20, 1.10, .61, .47, .51), (.45, 1.10, .61, .47, .49), (.92, 1.14, .50, .42, .43), (1.22, 1.22, .34, .32, .33)]
    p.on("Hips", "Spine", "Chest"); p.loft(P0, fc, seg=20, glow=NC); p.on("Hips", "Tail1", "Tail2", "Tail3")
    Q = [(1.05, 1.20), (1.42, 1.28), (1.78, 1.50), (2.06, 1.86), (2.18, 2.28), (2.10, 2.70), (1.84, 3.00), (1.48, 3.06), (1.18, 2.90), (1.08, 2.62), (1.24, 2.42), (1.44, 2.50), (1.44, 2.66)]; O = V((0, 1.30, 2.55))
    def ct(c, m, t): b = .55 < t[0] < .68; w = V((0, c.y, c.z)) - O; k = m.dot(w.normalized()); return mix(CR_, CD, .75 if (t[0] * 38) % 1 < .24 else 0) if b else mix(CR_, CD, .5 if (t[0] * 26) % 1 < .16 else 0) if k > .55 else mix(GD_, G, min(1, max(0, .75 - .5 * k)))
    R_ = [.36, .34, .30, .26, .225, .20, .205, .185, .160, .145, .125, .100, .03]; per = 7.4; p.tube([(0, y, z) for y, z in Q], R_, ct, seg=12, n=40, edge=0, glow=NC, dec=[("s_vay", lambda q, m, t: (t[1] * 2, t[0] * per / .82) if not .55 < t[0] < .68 else None)])
    for y, z, d, L in ((1.10, 1.56, (0, .15, 1), .30), (1.42, 1.60, (0, -.25, 1), .38), (1.66, 1.80, (0, -.7, 1), .40), (1.84, 2.10, (0, -1, .6), .36), (1.92, 2.42, (0, -1, .2), .30)): p.fur((0, y + .06, z - .08), (1, 0, 0), d, L, .30, OR, OD, rows=3, veins=False, th=.42, lift=0, sharp=.05)
    p.on("Chest", "Neck", "Head"); p.loft([(.92, -.66, .26, .24, .26, 0), (1.16, -.80, .43, .36, .38, 0), (1.44, -.94, .42, .34, .36, 0), (1.72, -1.08, .42, .34, .34, 0), (1.98, -1.18, .32, .28, .28, 0)], lambda c, n, s: mix(fg(c, n, s), CR_, min(1, max(0, -n.y * 4 - 2.2))), seg=18, axis="z", glow=NC)
    p.on("Head"); p.den = 1.6; HD = [(-.96, 1.98, .36, .34, .30), (-1.18, 2.04, .55, .43, .40), (-1.48, 2.04, .61, .43, .39), (-1.76, 1.98, .52, .32, .32), (-2.00, 1.91, .41, .22, .24), (-2.18, 1.88, .30, .15, .18), (-2.27, 1.87, .18, .08, .11)]
    p.loft(HD, lambda c, n, s: mix(fg(c, n, s), CR_, min(1, max(0, (1.83 - c.z + (c.y + 2.2) * -.10) * 14))), seg=26, glow=NC); smile(p, HD, ((-2.25, 150), (-2.14, 116), (-1.96, 104), (-1.76, 103), (-1.56, 106)), col="#5a4030", w=.020)
    for s in (1, -1):
        p.ball(p.on_l(HD, -2.17, s * 42)[0], (.035, .035, .025), "#17463c", 7, 5); c, n = p.on_l(HD, -1.22, s * 100); dia(p, c + n * .01, n, .205, (CR_, "#1f8a7c", CR_), 1.1)
        c, n = p.on_l(HD, -1.70, s * 42); p.fur(c + n * .02, n, (s * .30, 1, .30), .60, .24, CR_, CD, rows=5, veins=False, th=.40, lift=-.12, sharp=.05)
        for x, y, z, d, L, w in ((.20, -1.42, 2.40, (.22, .80, .72), .98, .46), (.36, -1.20, 2.32, (.45, 1, .40), .90, .44), (.48, -1.06, 2.12, (.55, 1, .10), .72, .40), (.46, -.98, 1.88, (.50, 1, -.25), .54, .34)): p.fur((s * x, y, z), (s * (.6 + x), -.2, .8), (s * d[0], d[1], d[2]), L, w, OR, OD, rows=4, veins=True, th=.40, lift=.02, sharp=.04)
    p.fur((0, -1.58, 2.38), (0, -.7, 1), (0, .72, .78), 1.16, .56, "#f8b944", OD, rows=4, veins=True, th=.40, lift=.02, sharp=.04)
    eyes(p, .43, -1.60, 2.12, .148, (.72, -1, .10), iris="#7a4420", lid="#3fa089", HD=HD); p.on("Jaw"); p.loft([(-1.30, 1.70, .40, .08, .12), (-1.75, 1.70, .38, .06, .09), (-2.10, 1.74, .24, .05, .06)], CR_, seg=12, glow=NC, tron=True); p.den = 1
    legs(p, fg, claw=CR_, R=1.10); p.on("Chest"); N = [(math.sin(a) * .56, -.80 - math.cos(a) * .32, 1.22 - math.cos(a) * .18) for a in [math.radians(k) for k in range(-110, 111, 20)]]; p.tube(N, .085, lambda q, m, t: mix(LT2, "#9a5a44", .5 + .5 * m.z), seg=8, n=22, edge=0, flatk=1.3)
    for a in (-44, -22, 22, 44): t = math.radians(a); p.ball((math.sin(t) * .58, -.82 - math.cos(t) * .35, 1.20 - math.cos(t) * .18), (.10, .085, .125), CR_, 10, 7)
    p.fang((0, -1.18, 1.06), (0, -1.21, .66), .125, bend=(0, -.05, 0), col=CR_); y0 = .12; z = yen(p, P0, y0); return ket(p, .62, y0, z, dict(drop=.45, headlow=6, tail=.8))


def _cu(n, da):  # Lon Gai, Te Giac: giu nguyen khoi cu, chi phu them lop da cho cung chat voi ca bo
    import props_ph_v4b as V4
    def f():
        V4.PH = type("PHd", (PH,), dict(da=da)); p = V4.ALL[n](); p.tex = TEX; M = [sum(c, 0 * c[0]) / len(c) for c in p.col]
        p.kf = [int(m[0] < .45 * m[1] and m[2] > .55 * m[1]) for m in M]; return p  # khan yen = moi mat xanh ngoc
    f.__name__ = n; return thu(f)


_cu("mount_boar", "long"); _cu("mount_rhino", "nut")
