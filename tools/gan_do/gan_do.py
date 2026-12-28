#!/usr/bin/env python3
"""Tính chỗ gắn trang bị cho 5 cự thú (không kể Cụ Rùa), ghi vào "wear" của game/data/beasts.json.
Trước đó chép do_luoi.gd/.tscn vào game/tests rồi chạy Godot với RA=<thư mục> để đổ lưới model ra file .bin.
Chạy: gan_do.py <thư mục .bin>. Toạ độ theo model (đầu ở +Z); arm theo mặt lưng."""
import json, math, pathlib, sys
import numpy as np
P = pathlib.Path(__file__).resolve().parents[2] / "game/data/beasts.json"; S = pathlib.Path(sys.argv[1])
# [x, y, z, cỡ, ngả] của mũ sừng và vương miện băng; chỗ đặt vũ khí trên lưng [x, y, z, cỡ]
HEAD = {
    "mammoth": ([0, 16.4, 13.6, 2.0, 0.0], [0, 15.6, 13.6, 2.2, 0.0]),
    "pangolin": ([0, 14.6, 26.6, 1.9, 0.35], [0, 14.0, 26.4, 2.1, 0.25]),
    "dragon": ([0, 31.2, 26.4, 1.35, 0.0], [0, 30.9, 26.0, 1.5, 0.0]),
    "triceratops": ([0, 17.6, 16.2, 1.7, 0.2], [0, 16.8, 16.0, 1.9, 0.2]),
    "deer": ([0, 22.0, 19.6, 1.2, 0.1], [0, 21.8, 19.6, 1.3, 0.1]),
}
ARM = {"mammoth": [4.2, 0, -7.7, 1.2], "pangolin": [2.3, 0, 1.7, 1.0], "dragon": [2.4, 0, -10.5, 1.0], "triceratops": [0, 0, -10.3, 1.2], "deer": [2.3, 0, -11.1, 1.0]}
HO = 3.7  # khoảng cách giữa hai món trên vành


def ray(T, x, z):
    a, b, c = T[:, 0], T[:, 1], T[:, 2]; d = (b[:, 2] - c[:, 2]) * (a[:, 0] - c[:, 0]) + (c[:, 0] - b[:, 0]) * (a[:, 2] - c[:, 2]); d = np.where(abs(d) < 1e-9, 1e-9, d)
    u = ((b[:, 2] - c[:, 2]) * (x - c[:, 0]) + (c[:, 0] - b[:, 0]) * (z - c[:, 2])) / d; v = ((c[:, 2] - a[:, 2]) * (x - c[:, 0]) + (a[:, 0] - c[:, 0]) * (z - c[:, 2])) / d; w = 1 - u - v
    k = (u >= 0) & (v >= 0) & (w >= 0); y = u * a[:, 1] + v * b[:, 1] + w * c[:, 1]; return float(y[k].max()) if k.any() else -99.0


def cut(T, h):
    out = []
    for i, j in ((0, 1), (1, 2), (2, 0)):
        p, q = T[:, i], T[:, j]; s = (p[:, 1] - h) * (q[:, 1] - h) < 0; t = ((h - p[s, 1]) / (q[s, 1] - p[s, 1]))[:, None]; out.append(p[s] + t * (q[s] - p[s]))
    return np.concatenate(out)


D = json.loads(P.read_text(encoding="utf-8"))
for n, b in D["items"].items():
    T = np.fromfile(S / (n + ".bin"), np.float32).reshape(-1, 3, 3); feet = []
    for fx, fz in b["feet"]:
        best = None; sg = 1 if fx > 0 else -1
        for h in np.arange(2.0, 4.6, 0.25):  # chỗ cổ chân thon nhất
            q = cut(T, h); q = q[(q[:, 0] * sg > 2.4) & (abs(q[:, 2] - fz) < 6.5)]; lo, hi = q.min(0), q.max(0); r = (hi - lo) / 2; m = (hi + lo) / 2
            if best is None or r[0] * r[2] < best[0] - 0.05: best = (r[0] * r[2], [round(float(v), 2) for v in (m[0], h, m[2], r[0], r[2])])
        feet.append(best[1])
    rx, rz = b["rim"]; e = 2.0 / b["pow"]; cx, cz = b["c"]; top = b["top"]; A = np.linspace(0, 2 * math.pi, 2881)
    X = np.sign(np.cos(A)) * abs(np.cos(A)) ** e * rx; Z = np.sign(np.sin(A)) * abs(np.sin(A)) ** e * rz; L = np.r_[0, np.cumsum(np.hypot(np.diff(X), np.diff(Z)))]
    N = min(20, max(8, round(L[-1] / HO))); rim = {"spike": [], "plate": []}
    for i in range(N):
        s = (i + 0.5) * L[-1] / N; x, z = np.interp(s, L, X), np.interp(s, L, Z); x1, z1 = np.interp(s + .4, L, X), np.interp(s + .4, L, Z); x0, z0 = np.interp(s - .4, L, X), np.interp(s - .4, L, Z)
        t = np.array([x1 - x0, z1 - z0]); t /= np.hypot(*t); o = np.array([t[1], -t[0]]); o = o if o @ [x, z] > 0 else -o
        if any(math.hypot(x - g[0], z - g[1]) < 2.0 for g in b["gates"].values()): continue  # chừa cửa quái leo lên
        if abs(x) < 3.4 and abs(z) > rz * 0.8: continue  # chừa cổ và đuôi
        for k, ha in (("spike", 1.0), ("plate", 1.7)):
            for d in np.arange(0.2, 6.2, 0.2):  # ra tới chỗ sườn thấp hơn mặt lưng
                mx, mz = cx - (x + o[0] * d), cz - (z + o[1] * d); y = ray(T, mx, mz)
                if y > top + 0.6 and d > 1.3: y = None; break
                if y <= top - ha: break
            if y is None or y < top - 5: continue
            y = max(y, top - ha - 0.5); rim[k].append([round(float(v), 2) for v in (mx, y, mz, math.atan2(-o[0], -o[1]))])
    b["wear"] = {"horn": HEAD[n][0], "crown": HEAD[n][1], "feet": feet, "spike": rim["spike"], "plate": rim["plate"], "arm": ARM[n]}
    print(n, "chân", feet[0], "| gai", len(rim["spike"]), "phiến", len(rim["plate"]))
P.write_text(json.dumps(D, ensure_ascii=False, separators=(",", ":")) + ("\n" if P.read_bytes().endswith(b"\n") else ""), encoding="utf-8")
