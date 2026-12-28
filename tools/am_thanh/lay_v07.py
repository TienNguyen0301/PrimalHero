#!/usr/bin/env python3
"""Dua tieng do ChatGPT tao (concepts/v07/audio) vao game: cat khoang lang dau, can do to theo ban dang dung, xuat OGG.
Dung: lay_v07.py <thu muc nguon> <thu muc game/assets/audio> [--thu]   (--thu: chi do, khong ghi). Ban cu duoc giu o <nguon>/../audio_cu neu chua co."""
import sys, os, re, subprocess, shutil
import numpy as np
SR = 44100


def doc(p, ch):
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-f", "f32le", "-ac", str(ch), "-ar", str(SR), "-"], capture_output=True)
    if r.returncode: raise RuntimeError(r.stderr.decode()[:200])
    return np.frombuffer(r.stdout, np.float32).reshape(-1, ch).astype(float)


def ghi(p, a, q):
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", str(a.shape[1]), "-i", "-", "-c:a", "libvorbis", "-q:a", str(q), p], input=a.astype(np.float32).tobytes(), check=True)


db = lambda x: 20 * np.log10(max(float(x), 1e-9))


def to(a):  # do to cam nhan gon: rms cua 50 ms to nhat (tieng ngan)
    m = (a ** 2).mean(1); n = min(len(m), int(.05 * SR)); return db(np.sqrt(np.convolve(m, np.ones(n) / n, "valid").max()))


def loa(a, f0=300):  # nghe qua loa dien thoai: bo dan phan duoi 300 Hz
    X = np.fft.rfft(a, axis=0); f = np.fft.rfftfreq(len(a), 1 / SR); return np.fft.irfft(X * ((1 / (1 + (f0 / np.maximum(f, 1)) ** 6)) ** .5)[:, None], len(a), axis=0)


def ham(a, g, tran=.89):  # nhan len roi ep mem phan vuot, khong vo tieng
    a = a * g; k = tran * .6; m = np.abs(a); return np.where(m > k, np.sign(a) * (k + (tran - k) * np.tanh((m - k) / (tran - k))), a)


def ten(f):  # chat_go_1 -> chat_go, chat_go_2 -> chat_go_2
    n = os.path.splitext(os.path.basename(f))[0]; return re.sub(r"_1$", "", n)


if __name__ == "__main__":
    src, dst = sys.argv[1:3]; thu = "--thu" in sys.argv; cu = os.path.join(src, "..", "audio_cu")
    for f in sorted(os.listdir(src)):
        if not f.lower().endswith((".wav", ".ogg", ".mp3", ".flac")): continue
        n = ten(f); nhac = n.startswith(("bgm_", "amb_")); d = os.path.join(dst, "music" if n.startswith("bgm_") else "amb" if n.startswith("amb_") else "sfx", n + ".ogg"); a = doc(os.path.join(src, f), 2 if nhac else 1); e = np.abs(a).max(1); pk = e.max(); i = int(np.argmax(e > pk * .02)); lang = i / SR
        if not nhac:
            i = i if n.startswith("do_go") else int(np.argmax(e > pk * .15)); a = a[max(0, i - 260):]  # cay do: giu doan rang rac nho o dau; e = np.abs(a).max(1); j = len(e) - int(np.argmax(e[::-1] > pk * .003)); a = a[:min(len(a), j + 400)].copy(); k = min(400, len(a) // 4); a[-k:] *= np.linspace(1, 0, k)[:, None]; a[:30] *= np.linspace(0, 1, 30)[:, None]
        old = doc(d, a.shape[1]) if os.path.exists(d) else None; g = 1.0
        if old is not None: g = 10 ** ((min(9.0, to(loa(old)) - to(loa(a))) if not nhac else db(np.sqrt((old ** 2).mean())) - db(np.sqrt((a ** 2).mean()))) / 20)
        if nhac: g = min(g, .89 / max(np.abs(a).max(), 1e-6))
        clip = float((np.abs(a) > .999).mean())
        X = np.abs(np.fft.rfft(a.mean(1))) ** 2; fr = np.fft.rfftfreq(len(a), 1 / SR); c = float((X * fr).sum() / X.sum())
        print("%-22s dai %.2fs lang dau %.0fms dinh %.1fdB vo tieng %.3f%% trong tam %.0fHz nhan %.1fdB%s" % (n, len(a) / SR, lang * 1000, db(pk), clip * 100, c, db(g), "" if old is not None else "  (MOI)"))
        if thu: continue
        if old is not None: os.makedirs(cu, exist_ok=True); b = os.path.join(cu, n + ".ogg"); os.path.exists(b) or shutil.copy(d, b)
        ghi(d, a * g if nhac else ham(a, g), 5 if nhac else 4)
