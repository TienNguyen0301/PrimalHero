#!/usr/bin/env python3
"""chay.py smoke|chinh : mỗi lượt một ngày. Lượt đã có dòng DO và TONG thì bỏ qua (gọi lại là chạy tiếp). Một luồng, qua xep.sh."""
import os, sys, shutil, subprocess, time
W = os.path.expanduser("~/lam_viec/ph_b432"); O = W + "/plan7/dau_dan"; K = W + "/plan6/kinh_te"
for d in ("log", "run", "nguon"): os.makedirs(f"{O}/{d}", exist_ok=True)
NHOM = [("x1", "A", "1"), ("x2", "A", "2"), ("kh", "khac", "1")]
def nguon(k, sd, d):
    f = f"{K}/ck/{k}_{sd}_d{d}.json"
    return f if d <= 46 else f"{K}/run/end-P0-S0-{k}_{sd}-r101/{k}_{sd}_d{d}.json"
def J(k, sd, d, rng, g, scene="do_dau_dan"):
    loi, hp = next((l, h) for n, l, h in NHOM if n == g)
    return dict(ten=f"{g}-d{d}-{k}_{sd}-r{rng}" + ("" if scene == "do_dau_dan" else "-goc"), k=k, sd=sd, d=d, rng=rng, loi=loi, hp=hp, scene=scene)
def ds(g):
    if g == "smoke": return [J("B", 31, 27, 101, "x1"), J("B", 31, 27, 101, "x2"), J("B", 31, 27, 101, "x1", "bot_b4")]
    o = []
    for rep, rng in ((0, 101), (1, 102)):
        for d in (10, 20, 27, 35, 49):
            for k in "ABCD":
                sd = (31, 37)[rep]
                if not os.path.exists(nguon(k, sd, d)): sd = 31  # C_37 chỉ có tới ngày 25: lặp lại bản C_31 với rng khác
                o += [J(k, sd, d, rng, n) for n, _, _ in NHOM]
    return o
def xong(j):
    try: s = open(f"{O}/log/{j['ten']}.log", errors="replace").read()
    except OSError: return False
    return "\nTONG " in s and ("\nNGAY " in s)
def chay(j):
    n = j["ten"]; rd = f"{O}/run/{n}"; k, sd, d = j["k"], j["sd"], j["d"]
    shutil.rmtree(rd, ignore_errors=True); os.makedirs(rd)
    src = f"{O}/nguon/{k}_{sd}_d{d}.json"
    if not os.path.exists(src): shutil.copy(nguon(k, sd, d), src)
    shutil.copy(src, f"{rd}/{k}_{sd}_d{d}.json")
    args = f"who={k} seed={sd} from={d} to={d} on=all ck={rd} rng={j['rng']}" + (f" ahp={j['hp']} loi={j['loi']}" if j["scene"] == "do_dau_dan" else "")
    xdg = f"{W}/xdg/c7_{n}"; log = f"{O}/log/{n}.log"
    cmd = (f"XDG_DATA_HOME={xdg} timeout 1200 $HOME/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 15 --path {W}/g_c/game res://tests/{j['scene']}.tscn -- {args} 2>&1"
           f" | awk '/SCRIPT ERROR|Parse Error/{{e=1}} {{print; fflush()}} e&&/Failed to load|at:/{{exit 3}}' > {log}")
    subprocess.run(["bash", W + "/xep.sh", "bash", "-c", cmd])
    shutil.rmtree(xdg, ignore_errors=True)
jobs = ds(sys.argv[1]); cho = [j for j in jobs if not xong(j)]
if sys.argv[1] == "chinh": open(f"{O}/danh_sach_luot.txt", "w").write("".join(j["ten"] + "\n" for j in jobs))
print(f"{len(jobs)} lượt, còn {len(cho)}", flush=True)
for j in cho:
    t0 = time.time(); chay(j)
    s = open(f"{O}/log/{j['ten']}.log", errors="replace").read()
    print(f"{time.strftime('%H:%M')} {j['ten']} {int(time.time()-t0)}s {'ok' if xong(j) else 'HỎNG'}{' SCRIPT ERROR' if 'SCRIPT ERROR' in s else ''}", flush=True)
print("XONG", flush=True)
