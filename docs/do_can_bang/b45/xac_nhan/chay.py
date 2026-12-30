#!/usr/bin/env python3
"""chay.py <đợt...>: đợt xác nhận cuối B45. Đợt: smoke dot1 xay dot2 dot3:N1,N2,.. dot4:Nx.
Lượt đã có dòng TONG thì bỏ qua (gọi lại là chạy tiếp). Treo/lỗi: cất log vào log_treo/, chạy lại đúng một lần cùng tham số.
Số luồng đọc từ file `luong` (đổi lúc đang chạy được, tối đa 3); mỗi lượt Godot qua xep.sh."""
import os, sys, shutil, subprocess, threading, time, glob
W = os.path.expanduser("~/lam_viec/ph_b432"); K = W + "/plan7/xac_nhan"; CAY = W + "/g_a"
for d in ("log", "run", "ck", "log_treo"): os.makedirs(f"{K}/{d}", exist_ok=True)
NHOM = {"N1": ("P0", "S0"), "N2": ("P0", "S12"), "N3": ("P1b", "S0"), "N4": ("P1b", "S12")}
BAN = [(k, s) for s in (43, 47, 53) for k in "ABCD"]
DOAN = {"v3": (21, 30), "v4": (31, 40), "end": (46, 55)}
CAT = {21: 16, 31: 16, 46: 31}  # mốc bản lưu -> đoạn dựng sinh ra nó

def J(ten, k, sd, tu, toi, g, rng=None, src=None, rd=None, truoc=None):
    pa, cl = NHOM[g]; kw = dict(pa=pa, cl=cl)
    if rng: kw["rng"] = rng
    return dict(ten=ten, k=k, sd=sd, tu=tu, toi=toi, kw=kw, src=src, rd=rd, truoc=truoc)
def xoay(i): o = list(NHOM); return o[i % 4:] + o[:i % 4]  # xoay thứ tự bốn nhóm giữa các bản lưu nguồn
def chuoi(ten, k, sd, tu, toi, g, rd, truoc):
    return J(ten, k, sd, tu, toi, g, src=None if tu == 1 else f"{rd}/{k}_{sd}_d{tu}.json", rd=rd, truoc=truoc)
def nhom(a):
    if a == "smoke":
        return [J(f"smoke-{g}-{k}_{sd}-r101", k, sd, d, d + 1, g, 101, f"{K}/ca_{k}{sd}/{k}_{sd}_d{d}.json") for k, sd, d in (("C", 11, 34), ("C", 23, 21)) for g in NHOM]
    if a == "dot1":
        return [J(f"{n}-{g}-C_{sd}-r{r}", "C", sd, d, toi, g, r, f"{K}/ca_C{sd}/C_{sd}_d{d}.json")
                for r in range(101, 107) for i, (n, sd, d, toi) in enumerate((("c11", 11, 34, 40), ("c23", 23, 21, 28))) for g in xoay(r + i)]
    if a == "xay":  # chuỗi dựng bằng N1
        return [chuoi(f"xay-{k}_{sd}-d{tu}", k, sd, tu, toi, "N1", f"{K}/ck", None if tu == 1 else f"xay-{k}_{sd}-d{t0}")
                for tu, toi, t0 in ((1, 15, 0), (16, 30, 1), (31, 45, 16)) for k, sd in BAN]
    if a == "dot2" or a.startswith("dot3:"):
        gs = list(NHOM) if a == "dot2" else a[5:].split(",")
        doan = ["v3", "v4", "end"] if a == "dot2" else ["end"]; r = 101 if a == "dot2" else 102
        return [J(f"{n}-{g}-{k}_{sd}-r{r}", k, sd, DOAN[n][0], DOAN[n][1], g, r, f"{K}/ck/{k}_{sd}_d{DOAN[n][0]}.json", truoc=f"xay-{k}_{sd}-d{CAT[DOAN[n][0]]}")
                for i, n in enumerate(doan) for j, (k, sd) in enumerate(BAN) for g in xoay(i + j) if g in gs]
    if a.startswith("dot4:"):
        g = a[5:]; rd = f"{K}/ck4_{g}"; os.makedirs(rd, exist_ok=True)
        return [chuoi(f"chuoi-{g}-{k}_{sd}-d{tu}", k, sd, tu, toi, g, rd, None if tu == 1 else f"chuoi-{g}-{k}_{sd}-d{t0}")
                for tu, toi, t0 in ((1, 15, 0), (16, 30, 1), (31, 45, 16), (46, 55, 31)) for k, sd in BAN]
    raise SystemExit("không có đợt " + a)

def doc(n):
    try: return open(f"{K}/log/{n}.log", errors="replace").read()
    except OSError: return ""
def hong(s): return "\nTONG " not in s or "SCRIPT ERROR" in s or "BOT TREO" in s or "BOT LỖI" in s
def xong(n):  # xong hẳn: có TONG và (không hỏng hoặc đã chạy lại)
    s = doc(n); return "\nTONG " in s and (not hong(s) or bool(glob.glob(f"{K}/log_treo/{n}.*.log")))
def da_thu(n):  # hỏng cả lần chạy lại: không chạy nữa
    s = doc(n); return s != "" and hong(s) and os.path.exists(f"{K}/log_treo/{n}.1.log") and os.path.exists(f"{K}/log/{n}.cuoi")

def san(j):  # 1 chạy được, 0 chờ, -1 không bao giờ chạy được
    t = j["truoc"]
    if t:
        if t in dang or t in cho_ten: return 0
        if not xong(t): return -1
        if j["ten"].startswith(("xay-", "chuoi-")) and "BOT KẾT THÚC ĐẠT" not in doc(t): return -1
    return 1 if j["src"] is None or os.path.exists(j["src"]) else -1

def mot_lan(j):
    n = j["ten"]; k, sd = j["k"], j["sd"]
    if j["rd"]:
        rd = j["rd"]
        for f in glob.glob(f"{rd}/{k}_{sd}_d*.json"):  # không để bản lưu cũ của lần hỏng
            if int(f.rsplit("_d", 1)[1][:-5]) > j["tu"]: os.remove(f)
    else:
        rd = f"{K}/run/{n}"; shutil.rmtree(rd, ignore_errors=True); os.makedirs(rd)
        shutil.copy(j["src"], f"{rd}/{k}_{sd}_d{j['tu']}.json")
    args = [f"who={k}", f"seed={sd}", f"from={j['tu']}", f"to={j['toi']}", "on=all", f"ck={rd}"] + [f"{a}={b}" for a, b in j["kw"].items()]
    cmd = (f"XDG_DATA_HOME={W}/xdg/a7_{n} timeout 3600 $HOME/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 15 --path {CAY}/game res://tests/bot_b4.tscn -- "
           + " ".join(args) + " 2>&1 | awk '/SCRIPT ERROR|Parse Error/{e=1} {print; fflush()} e&&/Failed to load|at:/{exit 3}' > " + f"{K}/log/{n}.log")
    subprocess.run(["bash", W + "/xep.sh", "bash", "-c", "echo BAT_DAU $(date +%s) > " + f"{K}/log/{n}.gio; " + cmd])
    shutil.rmtree(f"{W}/xdg/a7_{n}", ignore_errors=True)

def chay(j):
    n = j["ten"]; t0 = time.time(); cu = f"{K}/log_treo/{n}.1.log"
    mot_lan(j)
    if hong(doc(n)) and not os.path.exists(cu):
        shutil.move(f"{K}/log/{n}.log", cu); print(f"{time.strftime('%H:%M')} {n} HỎNG/TREO lần 1, chạy lại", flush=True); mot_lan(j)
    if hong(doc(n)): open(f"{K}/log/{n}.cuoi", "w").close()
    tong = [l for l in doc(n).split("\n") if l.startswith("TONG ")]
    try: may = int(time.time() - int(open(f"{K}/log/{n}.gio").read().split()[1])); os.remove(f"{K}/log/{n}.gio")
    except Exception: may = -1
    print(f"{time.strftime('%H:%M')} {n} {may}s (chờ+chạy {int(time.time() - t0)}s) {tong[0][5:220] if tong else 'HỎNG (không có TONG)'}{' SCRIPT ERROR' if 'SCRIPT ERROR' in doc(n) else ''}", flush=True)

def luong():
    try: return max(1, min(3, int(open(K + "/luong").read())))
    except Exception: return 2
jobs = [j for a in sys.argv[1:] for j in nhom(a)]
cho = [j for j in jobs if not xong(j["ten"]) and not da_thu(j["ten"])]; cho_ten = {j["ten"] for j in cho}
dang = set(); khoa = threading.Lock()
print(f"{time.strftime('%H:%M')} {sys.argv[1:]}: {len(jobs)} lượt, còn {len(cho)}", flush=True)
def tho(i):
    while True:
        j = None
        with khoa:
            if not cho: return
            if i < luong():
                for q in list(cho):
                    s = san(q)
                    if s == 0: continue
                    cho.remove(q); cho_ten.discard(q["ten"])
                    if s == 1: j = q; dang.add(q["ten"]); break
                    print("KHÔNG CHẠY ĐƯỢC (thiếu bản lưu)", q["ten"], flush=True)
        if j is None: time.sleep(5); continue
        try: chay(j)
        finally:
            with khoa: dang.discard(j["ten"])
T = [threading.Thread(target=tho, args=(i,)) for i in range(3)]
for t in T: t.start()
for t in T: t.join()
print(f"{time.strftime('%H:%M')} XONG {sys.argv[1:]}", flush=True)
