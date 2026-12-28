"""Dựng nhạc nền và tiếng nền vào game/assets/audio/music, amb. Chạy: python3 tools/am_thanh/nhac.py [bgm_trai|bgm_rung|bgm_boss|amb_rung|amb_dem]
Bộ lạc: đàn gỗ, đàn thanh, sáo tre, trống da, hạt lắc, tù và. Thang Đô - Rê - Mi - Son - La. Bản nào cũng lặp khít: phần ngân cuối bài được cộng vào đầu bài."""
import os, sys
import numpy as np
import nen as N
from nen import *
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../game/assets/audio")
NOTE = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
def mid(s): return 12 * (int(s[-1]) + 1) + NOTE[s[0]] + (1 if "#" in s else -1 if "b" in s[1:] else 0)
class Bai:
    def __init__(s, bpm, bars): s.q = 60.0 / bpm; s.n = n_(s.q * 4 * bars); s.bus = {}; s.memo = {}; s.r = np.random.default_rng(11)
    def put(s, bus, x, beat, g=1.0, pan=0.0, hum=.006):
        i = int((beat * s.q + s.r.normal(0, hum)) * SR) % s.n; b = s.bus.setdefault(bus, np.zeros((s.n, 2))); a = (pan + 1) * np.pi / 4; v = g * (1 + s.r.uniform(-.07, .07))
        for o in range(0, len(x), s.n):
            p = x[o:o + s.n]; k = min(len(p), s.n - i); L = np.array([np.cos(a), np.sin(a)]) * v * 1.2; b[i:i + k] += p[:k, None] * L; b[:len(p) - k] += p[k:, None] * L
    def note(s, key, make): 
        if key not in s.memo: s.memo[key] = make()
        return s.memo[key]
    def mel(s, bus, tune, inst, at=0.0, g=1.0, pan=0.0, up=0):  # tune: "E5:1.5 G5:.5 -:1"
        b = at
        for w in tune.split():
            k, l = w.split(":"); l = float(l)
            if k != "-": m = mid(k) + up; s.put(bus, s.note((inst.__name__, m, l), lambda: inst(m, l * s.q)), b, g, pan)
            b += l
        return b
    def beat(s, bus, pat, kit, at, g=1.0, pan=0.0, step=.25, swing=0.0):  # pat: chữ = trống, dấu . = nghỉ, chữ hoa = mạnh
        for i, c in enumerate(pat):
            if c in ". |": continue
            v = kit[c.lower()]; x = s.note((id(kit), c.lower(), s.r.integers(3)), v[0]); s.put(bus, x, at + i * step + (swing * step if i % 2 else 0), g * v[1] * (1.0 if c.isupper() else .55), pan + v[2], .004)
    def out(s, gains, wets, t60, db):
        o = np.zeros((s.n, 2))
        for k, b in s.bus.items():
            o += b * gains[k]; w = wets.get(k, 0)
            if w:  # tiếng vọng vòng quanh, hai tai hơi khác nhau
                for c in (0, 1):
                    r = np.random.default_rng(20 + c); d = t60 * 1.2; i = hp(lp(r.standard_normal(n_(d)) * dec(d, t60) * np.minimum(1, tt(d) / .012), 4600), 260); i /= np.sqrt((i ** 2).sum()); i = np.pad(i, (0, max(0, s.n - len(i))))[:s.n]
                    o[:, c] += w * gains[k] * np.fft.irfft(np.fft.rfft(b.mean(1) * .6 + b[:, c] * .4) * np.fft.rfft(i), s.n)
        return master(o, db)
def master(o, db):
    o = signal.sosfilt(signal.butter(2, 32, "highpass", fs=SR, output="sos"), np.vstack([o, o]), axis=0)[len(o):]
    e = np.sqrt((o ** 2).mean()); o = o * 10 ** (db / 20) / e; k = .62; a = np.abs(o); return np.where(a > k, np.sign(o) * (k + (.95 - k) * np.tanh((a - k) / (.95 - k))), o)
# ---- nhạc cụ theo (nốt, độ dài)
def go(m, d): return tok(m, min(2.0, d + .6), 1.15)
def go_tram(m, d): return tok(m, min(2.2, d + .8), 1.5, .5)
def thanh(m, d): return kal(m, min(2.2, d + .9))
def sao(m, d): return fade(flute(m, d * .96 + .05, 1, .09, -.5), 0, .03)
def oc(m, d): return horn(m, d * .96 + .10, .10, 1.0)
def tram(m, d):  # dây trầm bấm ngắn
    f = hz(m); return fade(mix((lp(pluck(f, min(1.2, d + .15), .22, .9), 900), 0, .8), (np.sin(2 * np.pi * f * tt(min(1.2, d + .15))) * dec(min(1.2, d + .15), .8), 0, .7)), .002, .05)
def ngan(m, d):  # giọng ngân "u" rất nhẹ của cả làng
    t = tt(d + .5); o = np.zeros(len(t))
    for c in (-.09, .02, .11):
        f = hz(m) * 2 ** ((c + .06 * np.sin(2 * np.pi * (4.3 + c) * t + c * 30)) / 12); ph = 2 * np.pi * np.cumsum(f) / SR + c * 40
        for k in range(1, 9): o += np.sin(k * ph) * (np.exp(-((k * hz(m) - 380) / 260) ** 2) + .22 * np.exp(-((k * hz(m) - 850) / 300) ** 2) + .02)
    return norm(o) * np.minimum(1, t / .35) * np.clip((d + .5 - t) / .5, 0, 1)
def hat(a=.03, f=6500): return lambda: norm(shape(white(a * 2.4) * env(a * 2.4, a * .5, a * 1.6), lambda t, q: band(q, f, .45), 512))
KIT = {"k": (lambda: drum(62, .5, .22), 1.0, 0), "t": (lambda: drum(98, .36, .5), .62, -.25), "h": (lambda: drum(150, .22, .75), .45, .3), "s": (lambda: norm(bp(white(.09) * dec(.09, .06), 700, 4200)) * .8 + .5 * mix((drum(210, .1, .9), 0, 1), d=.12)[:n_(.09)], .34, .2),
       "x": (hat(), .20, .45), "o": (hat(.05, 4800), .16, -.45), "w": (lambda: tok(84, .09, .16), .26, -.5), "v": (lambda: tok(79, .1, .18), .26, .5), "r": (lambda: click(.004, 1800, 6500), .22, .1)}
TO = {"k": (lambda: drum(46, .95, .35, .8), 1.2, 0), "t": (lambda: drum(70, .6, .5), .85, -.35), "h": (lambda: drum(104, .4, .7), .6, .35), "s": KIT["s"], "x": (hat(.022, 7200), .17, .4), "w": (lambda: wood_hit(360, 1.0, .1), .24, -.5), "r": (lambda: click(.004, 1800, 6500), .22, .2)}

def bgm_trai():  # làng: 88 nhịp, ấm, thong thả, 28 ô nhịp
    s = Bai(88, 28); ch = {"C": ["C3", "G3", "C4", "E4", "G4"], "Am": ["A2", "E3", "A3", "C4", "E4"], "F": ["F2", "C3", "A3", "C4", "F4"], "G": ["G2", "D3", "G3", "B3", "D4"], "Dm": ["D3", "A3", "D4", "F4", "A4"], "Em": ["E2", "B2", "G3", "B3", "E4"]}
    A = ["C", "Am", "F", "G", "C", "Am", "F", "C"]; B = ["Am", "Em", "F", "C", "Am", "Em", "F", "G"]; order = ["C", "Am", "F", "G"] + A + B + A
    for i, c in enumerate(order):
        n, b = ch[c], i * 4; full = i >= 4
        s.mel("bass", "%s:1.5 %s:.5 %s:1 %s:1" % (n[0], n[0], n[1], n[1]), tram, b, .8)
        p = [2, 3, 4, 3, 2, 4, 3, 4] if i % 2 == 0 else [2, 4, 3, 4, 3, 4, 2, 3]
        for k, j in enumerate(p): s.mel("thanh", "%s:.5" % n[j], thanh, b + k * .5, .62 if k % 4 == 0 else .42, -.25 + .5 * (k % 2), 12)
        for j in (2, 3, 4): s.mel("ngan", n[j] + ":4", ngan, b, .20, (j - 3) * .5)
        s.beat("trong", ["K.....t.k...t.h.", "K.....t.k.t...hh"][i % 2] if full else "K.......k.......", KIT, b, .8, 0, .25, .10); s.beat("lac", "x.o.X.o.x.o.X.oo", KIT, b, 1.0, 0, .25, .14)
        if full: s.beat("lac", "....w.......w.v.", KIT, b, .8)
    m1 = "E5:1.5 G5:.5 A5:1 G5:1 E5:1 D5:.5 C5:.5 A4:2 C5:1.5 D5:.5 C5:1 A4:1 D5:3 -:1 E5:1.5 G5:.5 A5:1 C6:1 A5:1 G5:.5 E5:.5 G5:2 A5:1 G5:.5 E5:.5 D5:1 E5:.5 D5:.5 C5:3 -:1"
    m2 = "A5:1 C6:1 A5:.5 G5:.5 E5:1 G5:2 E5:1 D5:1 C5:1 D5:.5 E5:.5 A5:1 G5:1 E5:3 -:1 A5:1 C6:1 D6:.5 C6:.5 A5:1 G5:1.5 A5:.5 G5:1 E5:1 C5:.5 D5:.5 E5:1 G5:1 A5:1 G5:1 D5:2 -:1"
    s.mel("sao", m1, sao, 16, .50, .12); s.mel("go", m2, go, 48, .62, -.18); s.mel("sao", m2, sao, 48, .16, .35, -12); s.mel("sao", m1, sao, 80, .46, .12); s.mel("go", m1, go, 80, .34, -.3)
    for b in (15, 47, 79): s.beat("trong", "h.t.", KIT, b, .8)
    return s.out({"bass": .90, "thanh": .42, "ngan": .42, "trong": 1.5, "lac": 1.1, "sao": .36, "go": .75}, {"thanh": .28, "sao": .42, "go": .28, "ngan": .5, "trong": .12, "lac": .1}, 1.5, -21.0)

def bgm_rung():  # đi săn: 116 nhịp, trống dồn, đàn gỗ chạy lặp, 32 ô nhịp
    s = Bai(116, 32); R = {"Am": ("A2", "A4 E4 A4 C5 E4 A4 D5 C5"), "F": ("F2", "A4 F4 A4 C5 F4 A4 D5 C5"), "G": ("G2", "G4 D4 G4 B4 D4 G4 D5 B4"), "C": ("C3", "G4 E4 G4 C5 E4 G4 D5 C5"), "D": ("D3", "A4 D4 A4 D5 F4 A4 E5 D5")}
    order = ["Am", "Am", "F", "G"] * 3 + ["C", "G", "Am", "F", "C", "G", "D", "G"] + ["Am", "Am", "F", "G"] * 3
    for i, c in enumerate(order):
        r, rf = R[c]; b = i * 4; rf = rf.split(); lv = 0 if i < 4 else 2 if 20 <= i < 24 else 1
        for k in range(8): s.mel("go", rf[k] + ":.5", go, b + k * .5, .62 if k in (0, 3, 6) else .40, -.3 if k % 2 else .1)
        s.mel("bass", "%s:.75 %s:.75 %s:.5 -:.5 %s:.5 %s:1" % (r, r, r, r, r), tram, b, .85)
        if lv != 2: s.beat("trong", ["K..t..K.t.h.K.th", "K..t..K.t.hhK.tt"][i % 2], KIT, b, .95); s.beat("trong", "....S.......S...", KIT, b, 1.0)
        else: s.beat("trong", "K.......K.....h.", KIT, b, .9)
        s.beat("lac", "XxxoXxxoXxxoXxxo", KIT, b, 1.0, 0, .25, .06)
        if lv == 1: s.beat("lac", "..w..w..v..w..v.", KIT, b, .9)
        if i % 4 == 3: s.beat("trong", "........h.hhttKK", KIT, b, .9)
        if 12 <= i < 20: [s.mel("ngan", n + ":4", ngan, b, .22, p) for n, p in {"C": (("C4", -.4), ("G4", .4)), "G": (("B3", -.4), ("D4", .4)), "Am": (("C4", -.4), ("E4", .4)), "F": (("A3", -.4), ("F4", .4)), "D": (("A3", -.4), ("F4", .4))}[c]]
    h1 = "E5:1.5 D5:.5 C5:1 A4:1 C5:.5 D5:.5 E5:2 -:1 A5:1.5 G5:.5 E5:1 C5:1 D5:3 -:1"; h2 = "E5:1.5 G5:.5 A5:1 G5:1 D5:1 E5:.5 D5:.5 -:2 C5:1.5 D5:.5 E5:1 A5:1 G5:1 E5:1 C5:2 E5:1.5 G5:.5 A5:1 C6:1 B5:1 G5:1 D5:2 A5:1.5 G5:.5 F5:1 D5:1 E5:1 D5:2 -:1"
    s.mel("sao", h1, sao, 16, .5, .15); s.mel("sao", h1, sao, 32, .5, .15); s.mel("oc", "A3:3 C4:1 E4:4 F4:3 E4:1 D4:4", oc, 32, .40, -.2); s.mel("oc", h2, oc, 48, .42, -.1, -12); s.mel("sao", h2, sao, 48, .40, .2); s.mel("sao", h1, sao, 96, .5, .15); s.mel("oc", "A3:3 C4:1 E4:4 F4:3 E4:1 D4:4", oc, 96, .42, -.2); s.mel("thanh", h1, thanh, 112, .55, .2)
    return s.out({"go": .44, "bass": .95, "trong": 1.7, "lac": 1.2, "sao": .30, "oc": .50, "ngan": .36, "thanh": .5}, {"go": .16, "sao": .36, "oc": .36, "trong": .12, "lac": .06, "ngan": .5, "thanh": .4}, 1.2, -19.5)

def bgm_boss():  # đêm và trùm: 138 nhịp, trống lớn, tù và trầm, căng, 32 ô nhịp
    s = Bai(138, 32); R = {"Am": ("A1", "A3 A3 E4 A3 C4 A3 D4 C4"), "Bb": ("Bb1", "Bb3 Bb3 F4 Bb3 D4 Bb3 F4 D4"), "G": ("G1", "G3 G3 D4 G3 Bb3 G3 D4 Bb3"), "F": ("F1", "F3 F3 C4 F3 A3 F3 C4 A3")}
    order = ["Am", "Am", "Am", "Am"] + ["Am", "Bb", "Am", "G"] * 2 + ["F", "G", "Am", "Am", "F", "G", "Bb", "Bb"] + ["Am", "Bb", "Am", "G"] * 3
    for i, c in enumerate(order):
        r, rf = R[c]; b = i * 4; rf = rf.split(); lv = 0 if i < 2 else 2 if 12 <= i < 16 else 1
        for k in range(8): s.mel("go", rf[k] + ":.5", go_tram, b + k * .5, .8 if k in (0, 3, 6) else .5, .2 if k % 2 else -.2)
        s.mel("bass", " ".join([r + ":.5"] * 3 + ["-:.5"] + [r + ":.5"] * 2 + [r + ":1"]), tram, b, .9, 0, 12)
        if i % 2 == 0: s.mel("oc", r + ":7.5", oc, b, .34, -.1, 12)
        if lv: s.beat("trong", ["K..KT.K.H.T.K.TH", "K..KT.K.HHT.TTHH"][i % 2] if lv == 1 else "K...T...K...T.TT", TO, b, .95); s.beat("lac", "XxxxXxxxXxxxXxxx", TO, b, 1.0)
        else: s.beat("trong", "K.......K.......", TO, b, 1.0)
        if i >= 16 or lv == 2: s.beat("lac", "w..w..w.w..w.ww.", TO, b, 1.0)
        if i % 4 == 3: s.beat("trong", "....T.T.TTHHTTKK", TO, b, .9)
    m = "A4:2 C5:1 A4:1 Bb4:3 A4:1 G4:1.5 A4:.5 E4:2 D4:1 G4:3"; m2 = "A4:1 C5:1 F5:2 D5:1 B4:1 G4:2 C5:1 D5:.5 C5:.5 A4:6 A4:1 C5:1 F5:2 G5:1 D5:1 B4:2 D5:1.5 F5:.5 D5:2 Bb4:4"
    s.mel("oc", m, oc, 16, .60, .1, -12); s.mel("oc", m, oc, 32, .60, .1, -12); s.mel("oc", m2, oc, 48, .55, .1, -12); s.mel("sao", m2, sao, 48, .40, .3); s.mel("oc", m, oc, 80, .62, .1, -12); s.mel("oc", m, oc, 96, .5, -.2); s.mel("oc", m, oc, 96, .5, .2, -12); s.mel("oc", m, oc, 112, .62, .1, -12); s.mel("sao", m, sao, 112, .34, .3)
    return s.out({"go": .44, "bass": .80, "trong": 1.3, "lac": 1.2, "oc": .40, "sao": .24}, {"go": .14, "oc": .34, "trong": .18, "sao": .4, "lac": .05}, 1.3, -18.5)

def vong(make, d, db):  # tiếng nền lặp khít
    L = make(d); n = n_(d); o = np.zeros((n, 2))
    for x, at, g, pan in L:
        i = int(at * SR) % n; x = x[:n]; k = min(len(x), n - i); a = (pan + 1) * np.pi / 4; v = np.array([np.cos(a), np.sin(a)]) * g; o[i:i + k] += x[:k, None] * v; o[:len(x) - k] += x[k:, None] * v
    return master(o, db)
def gio(d, f0, q, seed):  # gió: phổ lặp khít nhờ dựng trong miền tần số
    r = np.random.default_rng(seed); n = n_(d); f = np.fft.rfftfreq(n, 1 / SR) + 1; x = norm(np.fft.irfft(band(f, f0, q) * np.exp(2j * np.pi * r.random(len(f))), n)); t = np.arange(n) / n * 2 * np.pi; return x * (.65 + .2 * np.sin(2 * t + seed) + .15 * np.sin(5 * t))
def hot(r, base):  # một câu chim hót: vài tiếng luyến
    L = []; t = 0
    for _ in range(r.integers(2, 6)):
        d = r.uniform(.05, .14); f = base * r.uniform(.85, 1.25); g = r.uniform(-.35, .5); u = tt(d); ph = 2 * np.pi * np.cumsum(f * (1 + g * u / d + .03 * np.sin(2 * np.pi * 38 * u))) / SR; L.append(((np.sin(ph) + .12 * np.sin(2 * ph)) * np.sin(np.pi * u / d) ** 1.2, t, r.uniform(.6, 1))); t += d + r.uniform(.03, .10)
    return rev(mix(*L), 1.2, .4)
def amb_rung():
    def make(d):
        r = np.random.default_rng(5); L = [(gio(d, 420, .9, 1), 0, .20, -.4), (gio(d, 3600, .8, 2), 0, .10, .5)]
        for _ in range(11): L.append((hot(r, r.choice([2300, 2900, 3500, 4200])), r.uniform(0, d), r.uniform(.05, .20), r.uniform(-.9, .9)))
        return L
    return vong(make, 22.0, -36.0)
def amb_dem():
    def make(d):
        r = np.random.default_rng(6); L = [(gio(d, 300, .9, 3), 0, .22, .3)]
        for f, p, g in ((4300, -.7, .10), (4750, .6, .08), (3900, .1, .05)):  # dế: từng tràng ba tiếng
            t = r.uniform(0, .5); per = d / round(d / r.uniform(.55, .8))
            c = mix(*[(np.sin(2 * np.pi * f * tt(.028)) * np.sin(np.pi * tt(.028) / .028), k * .042, 1) for k in range(3)])
            for k in range(round(d / per)):
                if r.random() < .86: L.append((c, t + k * per, g * r.uniform(.6, 1), p))
        for at in (5.5, 15.0):  # cú kêu xa
            L.append((rev(mix((flute(62, .32, .3, .10, -1), 0, 1), (flute(60, .6, .6, .10, .6), .42, 1)), 1.8, .8), at, .16, r.uniform(-.7, .7)))
        return L
    return vong(make, 20.0, -36.0)

if __name__ == "__main__":
    for k in sys.argv[1:] or ["bgm_trai", "bgm_rung", "bgm_boss", "amb_rung", "amb_dem"]:
        N.seed(5); x = globals()[k](); save(x, os.path.join(OUT, "music" if k[0] == "b" else "amb", k + ".ogg"), 3 if k[0] == "b" else 1); print("%s %.1fs đỉnh %.2f nối đầu-cuối %.3f" % (k, len(x) / SR, abs(x).max(), abs(x[0] - x[-1]).max()))
