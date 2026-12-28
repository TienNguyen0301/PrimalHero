"""Khối dựng tiếng dùng chung: gỗ, đá, trống da, dây, sáo, thú gầm, nổ. Tự tổng hợp bằng numpy, không lấy mẫu từ đâu."""
import numpy as np, subprocess
from scipy import signal
SR = 44100
rng = np.random.default_rng(7)
def seed(n): global rng; rng = np.random.default_rng(n)
def n_(d): return max(1, int(round(d * SR)))
def tt(d): return np.arange(n_(d)) / SR
def dec(d, t60): return np.exp(-6.908 * tt(d) / t60)  # tắt 60 dB sau t60 giây
def hz(m): return 440.0 * 2 ** ((m - 69) / 12)
def fade(x, a=0.0, b=0.004):
    x = x.copy(); i, o = n_(a) if a else 0, min(len(x), n_(b))
    if i: x[:i] *= np.linspace(0, 1, i)
    x[-o:] *= np.linspace(1, 0, o); return x
def mix(*L, d=None):  # L: (tín hiệu, lúc bắt đầu, độ lớn)
    n = max(n_(t) + len(x) for x, t, g in L); o = np.zeros(max(n, n_(d) if d else 0))
    for x, t, g in L: i = n_(t) if t > 0 else 0; o[i:i + len(x)] += x * g
    return o
def bp(x, lo, hi, k=2):
    lo, hi = max(lo, 15), min(hi, SR * 0.48)
    return signal.sosfilt(signal.butter(k, [lo, hi], "bandpass", fs=SR, output="sos"), x)
def lp(x, f, k=2): return signal.sosfilt(signal.butter(k, min(f, SR * 0.48), "lowpass", fs=SR, output="sos"), x)
def hp(x, f, k=2): return signal.sosfilt(signal.butter(k, f, "highpass", fs=SR, output="sos"), x)
def sat(x, g=1.5): return np.tanh(x * g) / np.tanh(g)
def norm(x): return x / (np.abs(x).max() + 1e-9)
def white(d): return rng.standard_normal(n_(d))
def shape(x, fn, w=1024):  # lọc thay đổi theo thời gian: fn(t, f) trả độ lớn
    p = np.pad(x, w); f, t, Z = signal.stft(p, SR, nperseg=w, noverlap=w * 3 // 4)
    T = np.clip(t - w / SR, 0, None); _, y = signal.istft(Z * fn(T[None, :], f[:, None] + 1.0), SR, nperseg=w, noverlap=w * 3 // 4); return y[w:w + len(x)]
def band(f, c, q): return np.exp(-0.5 * (np.log2(f / c) / q) ** 2)  # chuông lọc quanh c, rộng q quãng tám
def modal(d, f, modes, jit=0.012):  # modes: (tỉ lệ, độ lớn, t60)
    t = tt(d); o = np.zeros(len(t))
    for r, g, k in modes:
        q = f * r * (1 + rng.uniform(-jit, jit))
        if q < SR * 0.45: o += g * np.sin(2 * np.pi * q * t + rng.uniform(0, 0.5)) * np.exp(-6.908 * t / k)
    return o
def click(d=0.004, lo=1500, hi=7000): return norm(bp(white(d * 4) * dec(d * 4, d), lo, hi))
def env(d, a, r, p=1.0): t = tt(d); return np.minimum(1, t / max(a, 1e-4)) ** p * np.clip((d - t) / r, 0, 1)

# ---- chất liệu
def wood_hit(f=220, hard=1.0, d=0.28):  # rìu, búa vào thân gỗ đặc
    b = modal(d, f, [(1, 1, .16), (2.57, .55, .085), (4.2, .4, .05), (6.9, .3, .03), (9.4, .18, .02)])
    return sat(mix((norm(b), 0, 1), (click(.003, 1800, 6500), 0, .75 * hard), (norm(bp(white(.05) * dec(.05, .03), 500, 2200)), .001, .4), (thump(105, .11, .5), 0, .55)), 1.6)
def tok(m, d=0.5, ring=1.0, soft=0.0):  # thanh gỗ có cao độ, như đàn gỗ
    f = hz(m); k = ring * (440 / f) ** .45
    b = modal(d, f, [(1, 1, .62 * k), (3.93, .32 * (1 - soft * .7), .13 * k), (9.4, .12 * (1 - soft), .04)], .001)
    return fade(mix((b, 0, 1), (click(.0025, 900, 4500), 0, .28 * (1 - soft)), (norm(bp(white(.03) * dec(.03, .018), 250, 1100)), 0, .16)), 0, .02)
def kal(m, d=1.1):  # đàn thanh kim loại nhỏ gắn trên vỏ bầu
    f = hz(m); k = (440 / f) ** .3
    return fade(mix((modal(d, f, [(1, 1, 1.25 * k), (2, .16, .7 * k), (5.42, .10, .16), (6.27, .06, .10)], .0008), 0, 1), (click(.003, 600, 3000), 0, .14)), .001, .03)
def stone_hit(f=1750, d=0.16, ring=1.0, low=1.0):  # đá chạm đá
    b = modal(d, f, [(1, 1, .07 * ring), (1.47, .8, .06 * ring), (2.09, .75, .05 * ring), (2.56, .5, .04 * ring), (3.42, .4, .03), (4.7, .3, .02)], .03)
    return sat(mix((norm(b), 0, .8), (click(.002, 2500, 11000), 0, .8), (thump(150, .09, .6), 0, .6 * low), (norm(bp(white(.04) * dec(.04, .022), 700, 3200)), 0, .4 * low)), 1.5)
def clink(m, d=0.5, ring=1.0):  # sỏi, vỏ sò mỏng: có cao độ nhưng khô
    f = hz(m); return fade(mix((modal(d, f, [(1, 1, .20 * ring), (2.32, .5, .12 * ring), (3.11, .35, .09 * ring), (4.85, .22, .05)], .002), 0, 1), (click(.0015, 4000, 12000), 0, .3)), 0, .02)
def thump(f=70, d=0.25, drop=1.2, k=.022):  # cú nện trầm
    t = tt(d); return np.sin(2 * np.pi * (f * t + f * drop * k * (1 - np.exp(-t / k)))) * np.exp(-6.908 * t / d) * np.minimum(1, t / .0012)
def drum(f=95, d=0.55, skin=.5, drop=.55):  # trống da: thân trầm, mặt da, tiếng bàn tay
    t = tt(d); o = np.zeros(len(t))
    for r, g, k in [(1, 1, d), (1.59, .42, d * .5), (2.14, .24, d * .35), (2.65, .16, d * .25), (3.5, .08, d * .15)]:
        o += g * np.sin(2 * np.pi * f * r * (t + drop * .028 * (1 - np.exp(-t / .028)))) * np.exp(-6.908 * t / k)
    return fade(sat(mix((o * np.minimum(1, t / .0008), 0, 1), (norm(bp(white(.05) * dec(.05, .02), 900, 4200)), 0, skin)), 1.5), 0, .02)
def grains(d, n, make, tail=3.0, first=0.0):  # mảnh vụn rơi lả tả: dày lúc đầu, thưa dần
    L = [(make(), first + min(d, rng.exponential(d / tail)), rng.uniform(.15, 1) ** 1.8) for _ in range(n)]; return norm(mix(*L))
def chips(d=.25, n=14): return grains(d, n, lambda: norm(modal(.05, rng.uniform(900, 2600), [(1, 1, .03), (2.7, .5, .018)])))
def pebbles(d=.35, n=16, lo=1400, hi=4200): return grains(d, n, lambda: norm(modal(.06, rng.uniform(lo, hi), [(1, 1, .035), (1.6, .7, .025), (2.4, .4, .015)])))
def crackle(d=.3, n=30): return grains(d, n, lambda: click(rng.uniform(.0008, .003), 1200, 9000), 1.6)
def leaves(d=.5, a=.05): return norm(shape(white(d) * env(d, a, d - a, 1.0) ** 1.4, lambda t, f: band(f, 4800 - 2200 * t / d, .7)) * (0.6 + 0.4 * np.abs(lp(white(d), 28)) / .03).clip(0, 2.2))
def whoosh(d=.24, f0=700, f1=2600, q=.6, peak=.45):  # vật bay qua
    t0 = tt(d) / d; e = np.exp(-((t0 - peak) / .23) ** 2); return norm(shape(white(d) * e, lambda t, f: band(f, f0 * (f1 / f0) ** np.sin(np.pi * np.clip(t / d, 0, 1) ** .8), q)))
def boom(d=1.1, f=52, bright=5200, dirt=1.0):  # nổ: cú nện, hơi lửa, đất đá rơi
    t = tt(d); a = shape(white(d), lambda t, f_: 1 / (1 + (f_ / (170 + bright * np.exp(-t / .055))) ** 3)) * dec(d, d * .8)
    return fade(sat(mix((norm(a), 0, .9), (thump(f, min(d, .7), 2.4, .035), 0, 1.25), (click(.005, 700, 6000), 0, .8), (pebbles(d * .6, 26, 900, 3000), .07, .28 * dirt)), 2.1), 0, .08)
def fire(d=.6, a=.02):  # lửa phụt
    e = env(d, a, d - a) ** 1.5; w = 1 + .5 * norm(lp(white(d), 18)); return norm(shape(white(d) * e * w, lambda t, f: band(f, 520 + 900 * np.exp(-t / .1), 1.2)) + .28 * mix((crackle(d * .8, 26), .02, .5), d=d)[:n_(d)])
def pluck(f, d=.5, b=.5, t60=None):  # dây gảy
    P = SR / f; N = int(P); x = np.zeros(n_(d)); x[:N] = lp(rng.uniform(-1, 1, N), 1200 + 9000 * b); g = 10 ** (-3 * P / SR / (t60 or d)); c = np.zeros(N + 2); c[0] = 1; c[N] = -g * .5; c[N + 1] = -g * .5
    return norm(signal.lfilter([1], c, x))
def flute(m, d, vib=1.0, br=.10, bend=0.0):  # sáo tre
    t = tt(d); f = hz(m) * 2 ** ((bend * np.exp(-t / .05) + vib * .16 * np.sin(2 * np.pi * 5.1 * t) * np.clip((t - .18) / .3, 0, 1)) / 12); ph = 2 * np.pi * np.cumsum(f) / SR
    a = np.minimum(1, t / .045) * np.clip((d - t) / .07, 0, 1) * (1 + .08 * vib * np.sin(2 * np.pi * 5.1 * t)); w = white(d)
    return a * (np.sin(ph) + .30 * np.sin(2 * ph) + .13 * np.sin(3 * ph) + .04 * np.sin(4 * ph)) + br * norm(bp(w, hz(m) * .9, hz(m) * 2.6)) * a * (1 + 2.2 * np.exp(-t / .03))
def horn(m, d, a=.09, scoop=1.5, br=.05):  # tù và ốc
    t = tt(d); e = np.minimum(1, t / a) ** .7 * np.clip((d - t) / min(.25, d * .4), 0, 1); f = hz(m) * 2 ** ((-scoop * np.exp(-t / .06) + .10 * np.sin(2 * np.pi * 4.6 * t)) / 12); ph = 2 * np.pi * np.cumsum(f) / SR; o = np.zeros(len(t))
    for k in range(1, 13): o += np.sin(k * ph + k) * np.exp(-(k - 1) / (.9 + 2.6 * e)) * e
    return norm(o) * .9 + br * norm(bp(white(d), hz(m), hz(m) * 5)) * e
def voice(d, f0, form, rough=.5, wob=.03, air=.3):  # họng thú: f0(t) là cao độ, form(t) trả [(tần số, độ rộng, lớn)]
    t = tt(d); f = f0(t) * (1 + wob * norm(lp(white(d), 22))); ph = np.cumsum(f) / SR; x = 2 * (ph % 1) - 1; x = x + .55 * rough * np.sign(np.sin(np.pi * ph * 2 * .5)); x *= 1 + rough * .7 * np.sin(2 * np.pi * np.cumsum(f * .5) / SR); x += air * white(d)
    def g(T, F):
        o = .02
        for c, q, a in form(T): o = o + a * band(F, c, q)
        return o
    return norm(shape(x, g))
_ir = {}
def rev(x, t60=.5, wet=.18, lo=5200):  # tiếng vọng ngoài trời
    if t60 not in _ir:
        r = np.random.default_rng(3); d = t60 * 1.1; i = r.standard_normal(n_(d)) * dec(d, t60) * np.minimum(1, tt(d) / .006); _ir[t60] = hp(lp(i, lo), 220); _ir[t60] /= np.sqrt((_ir[t60] ** 2).sum())
    i = _ir[t60]; w = signal.fftconvolve(x, i); o = np.zeros(len(w)); o[:len(x)] = x; return o + wet * w
def loud(x):  # độ to theo tai người: đoạn 50 ms to nhất, dB
    X = np.fft.rfft(x, len(x) + 4410); f = np.fft.rfftfreq(len(x) + 4410, 1 / SR) + 1e-3; A = 1.2589 * 12194 ** 2 * f ** 4 / ((f ** 2 + 20.6 ** 2) * np.sqrt((f ** 2 + 107.7 ** 2) * (f ** 2 + 737.9 ** 2)) * (f ** 2 + 12194 ** 2)); y = np.fft.irfft(X * A)
    w = 2205; return 10 * np.log10(np.convolve(y ** 2, np.ones(w) / w)[::200].max() + 1e-12)
def level(x, db, peak=.80):  # đưa về độ to db, đỉnh vượt thì ép mềm chứ không cắt
    x = x * 10 ** ((db - loud(x)) / 20); k = .7; a = np.abs(x); return np.where(a > k * peak, np.sign(x) * peak * (k + (1 - k) * np.tanh((a / peak - k) / (1 - k))), x)
def trim(x, db=-62): i = np.nonzero(np.abs(x) > 10 ** (db / 20) * np.abs(x).max())[0]; return fade(x[:i[-1] + 1], 0, .012)
def save(x, path, q=4):
    x = np.asarray(x, np.float32); ch = 1 if x.ndim == 1 else 2
    subprocess.run(["ffmpeg", "-y", "-v", "error", "-f", "f32le", "-ar", str(SR), "-ac", str(ch), "-i", "-", "-map_metadata", "-1", "-c:a", "libvorbis", "-q:a", str(q), path], input=x.tobytes(), check=True)
