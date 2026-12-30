#!/usr/bin/env python3
"""chay.py <nhóm...> [--cay <thư mục cây>]: hàng đợi đo B45. Lượt đã có dòng TONG thì bỏ qua (gọi lại là chạy tiếp).
Nhóm: xay (ngày 1-45; 46-55 của P0 chính là lượt end-P0) end c11 c11b v4 send sv4 kho v3 som c37 c37b. Mỗi lượt qua xepdo.sh (xep.sh, tối đa 3 chỗ dùng chung theo Lead). --cay mặc định g_ui: đổi để đo trên source khác (cây đó phải có luật pa trong tribe.gd và bot này)."""
import os, sys, shutil, subprocess, threading, time
W = os.path.expanduser("~/lam_viec/ph_b432"); K = W + "/plan6/kinh_te"
a = sys.argv[1:]; CAY = W + "/g_ui"; RA = K
if "--cay" in a: i = a.index("--cay"); CAY = os.path.abspath(a[i + 1]); del a[i:i + 2]
if "--ra" in a: i = a.index("--ra"); RA = os.path.abspath(a[i + 1]); del a[i:i + 2]  # đo lại trên source mới: thư mục kết quả riêng
for d in ("log", "run", "ck"): os.makedirs(f"{RA}/{d}", exist_ok=True)
SAVES = [(k, s) for s in (31, 37) for k in "ABCD"]
PA = ["P0", "P1b", "P2nua", "P3", "P4b", "P5"]; CL = ["S1", "S2", "S12"]

def J(ten, k, sd, tu, toi, src=None, **kw):  # src: bản lưu nguồn; None với tu>1 là lấy ck chung (chuỗi dựng)
    return dict(ten=ten, k=k, sd=sd, tu=tu, toi=toi, src=src, kw=kw)
def ck(k, sd, d): return f"{RA}/ck/{k}_{sd}_d{d}.json"
def nhom(g):
    if g == "xay": return [J(f"xay-{k}_{sd}-d{tu}", k, sd, tu, toi) for tu, toi in ((1, 15), (16, 30), (31, 45)) for k, sd in SAVES]
    if g in ("end", "send"):
        V = [(p, "S0") for p in PA] if g == "end" else [("P0", c) for c in CL]
        return [J(f"end-{p}-{c}-{k}_{sd}-r{r}", k, sd, 46, 55, ck(k, sd, 46), pa=p, cl=c, rng=r) for r in (101, 102) for k, sd in SAVES for p, c in V]
    if g in ("v4", "sv4"):
        V = [(p, "S0") for p in PA] if g == "v4" else [("P0", c) for c in CL]
        return [J(f"v4-{p}-{c}-{k}_{sd}-r101", k, sd, 31, 40, ck(k, sd, 31), pa=p, cl=c, rng=101) for k, sd in SAVES for p, c in V]
    if g in ("c11", "c11b"):
        d = 34 if g == "c11" else 40
        return [J(f"{g}-{p}-S0-C_11-r{r}", "C", 11, d, 40, f"{K}/ca_C11/C_11_d{d}.json", pa=p, cl="S0", rng=r) for r in (101, 102, 103, 104) for p in PA]
    if g == "smoke": return [J(f"smoke-{p}-S0-C_11-r101", "C", 11, 34, 36, f"{K}/ca_C11/C_11_d34.json", pa=p, cl="S0", rng=101) for p in PA]
    if g == "khos": return [J(f"kho-P0-{c}-{k}_{sd}-r101", k, sd, 46, 55, ck(k, sd, 46), pa="P0", cl=c, rng=101, kho=1) for k, sd in SAVES for c in ("S1", "S12")]  # thăm dò
    if g == "c11s": return [J(f"c11-P0-{c}-C_11-r{r}", "C", 11, 34, 40, f"{K}/ca_C11/C_11_d34.json", pa="P0", cl=c, rng=r) for r in (101, 102, 103, 104) for c in CL]  # thăm dò
    if g == "kho": return [J(f"kho-P0-{c}-{k}_{sd}-r101", k, sd, 46, 55, ck(k, sd, 46), pa="P0", cl=c, rng=101, kho=1) for k, sd in SAVES for c in ("S0", "S1", "S12")]
    if g in ("c37", "c37b"):  # ca kẹt C seed 37, THĂM DÒ (thêm sau khi đã thấy số): từ sáng 25 và sáng 21
        d, toi = (25, 31) if g == "c37" else (21, 28)
        return [J(f"{g}-{p}-{c}-C_37-r{r}", "C", 37, d, toi, f"{K}/ca_C37/C_37_d{d}.json", pa=p, cl=c, rng=r) for r in (101, 102, 103, 104) for p, c in [(p, "S0") for p in PA] + [("P0", "S1"), ("P0", "S12")]]
    if g == "v3": return [J(f"v3-{p}-S0-C_{sd}-r{r}", "C", sd, 21, 28, ck("C", sd, 21), pa=p, cl="S0", rng=r) for r in (101, 102, 103, 104) for sd in (31,) for p in ("P0", "P1b", "P2nua", "P3")]
    if g.startswith("som:"):  # som:P1b,P3 — ngày 1-30 cho phương án còn sống sau cửa 1-4; cùng cách chia đoạn như chuỗi dựng P0
        return [J(f"som-{p}-S0-{k}_{sd}-d{tu}", k, sd, tu, toi, None if tu == 1 else f"{RA}/run/som-{p}-S0-{k}_{sd}-d1/{k}_{sd}_d16.json", pa=p, cl="S0") for tu, toi in ((1, 15), (16, 30)) for k, sd in SAVES for p in ["P0"] + [q for q in g[4:].split(",") if q != "P0"]]
    raise SystemExit("không có nhóm " + g)

def log_of(j): return f"{RA}/log/{j['ten']}.log"
def xong(j):
    try: return "\nTONG " in open(log_of(j), errors="replace").read()
    except OSError: return False
def san(j):  # 1 chạy được, 0 chờ, -1 không bao giờ chạy được
    ten = j["ten"]
    if ten.startswith("xay-"):
        if j["tu"] == 1: return 1
        t = {16: 1, 31: 16, 46: 31}[j["tu"]]; p = f"{RA}/log/xay-{j['k']}_{j['sd']}-d{t}.log"
        s = open(p, errors="replace").read() if os.path.exists(p) else ""
        if "\nTONG " not in s: return -1 if (j["k"], j["sd"], t) in chet else 0
        return 1 if "BOT KẾT THÚC ĐẠT" in s else -1
    return 1 if j["tu"] == 1 or os.path.exists(j["src"]) else 0  # ck ghi ở sáng ngày mới, đã có file là trọn

def chay(j):
    n = j["ten"]; rd = f"{RA}/run/{n}"; k, sd = j["k"], j["sd"]
    if n.startswith("xay-"): rd = f"{RA}/ck"
    else:
        os.makedirs(rd, exist_ok=True)
        if j["tu"] > 1: shutil.copy(j["src"], f"{rd}/{k}_{sd}_d{j['tu']}.json")
    args = [f"who={k}", f"seed={sd}", f"from={j['tu']}", f"to={j['toi']}", "on=all", f"ck={rd}"] + [f"{a}={b}" for a, b in j["kw"].items()]
    cmd = (f"XDG_DATA_HOME={W}/xdg/d6_{n} timeout 1800 $HOME/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 15 --path {CAY}/game res://tests/bot_b4.tscn -- "
           + " ".join(args) + " 2>&1 | awk '/SCRIPT ERROR|Parse Error/{e=1} {print; fflush()} e&&/Failed to load|at:/{exit 3}' > " + log_of(j))
    subprocess.run(["bash", W + "/xep.sh", "bash", "-c", cmd])
    shutil.rmtree(f"{W}/xdg/d6_{n}", ignore_errors=True)  # bản lưu tạm của chính lượt này

def ket(j):  # C seed 37 (P0) thua thật hơn 5 lần liền ở trùm ngày 25: không có mốc 31/46, Endgame/vùng 4 chỉ có 7 bản lưu (không thay seed)
    return j["k"] == "C" and j["sd"] == 37 and j["ten"].split("-")[0] in ("end", "v4", "kho")
jobs = [j for g in a for j in nhom(g) if not ket(j)]; cho = [j for j in jobs if not xong(j)]; chet = set(); khoa = threading.Lock(); dang = [0]
print(f"{len(jobs)} lượt, còn {len(cho)}", flush=True)
def tho():
    while True:
        with khoa:
            j = None
            for q in list(cho):
                s = san(q)
                if s == 1: j = q; cho.remove(q); dang[0] += 1; break
                if s == -1:
                    cho.remove(q); print("KHÔNG CHẠY ĐƯỢC", q["ten"], flush=True)
                    if q["ten"].startswith("xay-"): chet.add((q["k"], q["sd"], q["tu"]))
            if j is None and (not cho or dang[0] == 0): return
        if j is None: time.sleep(5); continue
        t0 = time.time()
        try: chay(j)
        finally:
            with khoa:
                dang[0] -= 1
                if j["ten"].startswith("xay-") and not xong(j): chet.add((j["k"], j["sd"], j["tu"]))
        s = open(log_of(j), errors="replace").read(); tong = [l for l in s.split("\n") if l.startswith("TONG ")]
        print(f"{time.strftime('%H:%M')} {j['ten']} {int(time.time() - t0)}s {tong[0][5:200] if tong else 'HỎNG (không có TONG)'}{' SCRIPT ERROR' if 'SCRIPT ERROR' in s else ''}", flush=True)
T = [threading.Thread(target=tho) for _ in range(3)]
for t in T: t.start()
for t in T: t.join()
print(f"XONG {a}; chưa chạy {len(cho)}", flush=True)
