"""Liệt kê và kiểm nội dung gói xuất bằng bảng file của PCK (dùng bộ đọc của tools/chia_goi.py, đối chiếu md5 từng mục).
Dùng: kiem_goi.py <thư mục web | file .pck> [--nguon <cây>] [--thu] [--liet-ke] [--may-sach]
--thu: bản thử nội bộ (được có thu/, data chỉ được khác đúng poi.json "on"). --may-sach: chạy gói với thư mục lưu trống, soi bản lưu đầu tiên."""
import argparse, glob, hashlib, json, os, re, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from chia_goi import read

a = argparse.ArgumentParser(); a.add_argument("goi"); a.add_argument("--nguon", default=os.path.dirname(HERE)); a.add_argument("--thu", action="store_true"); a.add_argument("--liet-ke", action="store_true"); a.add_argument("--may-sach", action="store_true"); a = a.parse_args()
hong = []; so = [0]
def kiem(ok, ten):
    so[0] += 1
    if not ok: hong.append(ten); print("HONG", ten)

pcks = sorted(glob.glob(os.path.join(a.goi, "*.pck"))) if os.path.isdir(a.goi) else [a.goi]
if not pcks: sys.exit("HONG không thấy file .pck nào trong " + a.goi)
files = {}
for p in pcks:
    L = read(p)[3]
    kiem(all(hashlib.md5(e[5]).digest() == e[3] for e in L), "%s: md5 mọi mục khớp bảng file" % os.path.basename(p))
    for e in L:
        n = e[0].rstrip(b"\0").decode().removeprefix("res://"); files[n] = e[5]
    print("%s: %d file, %.1f MB" % (os.path.basename(p), len(L), os.path.getsize(p) / 1e6))
if a.liet_ke:
    for n in sorted(files): print("  %9d %s" % (len(files[n]), n))

CAM = [(r"(^|/)tests/", "thư mục tests"), (r"(^|/)(build|tools|luu_mau|luu_fps)/", "build/tools/bản lưu mẫu"), (r"\.(env|pem|key|keystore|jks|log|bak|tmp|sh|py)($|\.)", "khoá, .env, log, script công cụ"),
    (r"(^|/|-)(save(_rua)?|ngay\d+)[^/]*\.json", "bản lưu"), (r"(^|/|_|-)(test|tests|bot|perf|debug|cheat|playtest|fixture|do_goi|do_fps)([_.\-/]|$)", "test/bot/đo/debug")]
if not a.thu: CAM.append((r"(^|/)thu/", "đồ của bản thử"))
for n in sorted(files):
    for rx, vi in CAM:
        if a.thu and n.startswith("thu/"): break  # bản thử cố ý mang bản lưu và bộ đo trong thu/
        if vi.startswith("test/") and n.startswith(("assets/", ".godot/imported/")): continue  # tên ảnh, tiếng (scr_bot = đáy cuộn) không phải mã
        if re.search(rx, n, re.I): kiem(False, "lọt %s: %s" % (vi, n)); break
if os.path.isdir(a.goi):
    for r, _, fs in os.walk(a.goi):
        for f in fs: kiem(re.search(r"\.(html|js|wasm|pck|png|ico|import)$", f) is not None and not f.startswith("."), "file lạ cạnh gói: " + os.path.relpath(os.path.join(r, f), a.goi))

def git(*q): return subprocess.run(["git", "-C", a.nguon, *q], capture_output=True, check=True).stdout
goc = {n[len("game/"):]: n for n in git("ls-tree", "-r", "--name-only", "HEAD", "game/data").decode().split("\n") if n.endswith(".json")}
kiem(set(goc) == {n for n in files if n.startswith("data/") and n.endswith(".json")}, "danh sách data/*.json trong gói trùng commit")
for n, g in sorted(goc.items()):
    c = git("show", "HEAD:" + g); d = files.get(n)
    if a.thu and n == "data/poi.json" and d is not None:
        x, y = json.loads(c), json.loads(d); kiem(all(y["on"].values()), "bản thử: bốn công tắc bật"); x.pop("on"); y.pop("on"); kiem(x == y, "poi.json chỉ khác phần 'on'")
    else: kiem(d == c, "%s trùng commit %s" % (n, git("rev-parse", "--short", "HEAD").decode().strip()))
if "data/poi.json" in files: print("công tắc trong gói:", json.loads(files["data/poi.json"])["on"])
ban = git("status", "--porcelain", "game/data", "game/scripts").decode().strip()
if ban: print("LƯU Ý: cây nguồn có thay đổi chưa commit:\n" + ban)
pb = files.get("project.binary", b"")
if a.thu: kiem(b"primal-hero-thu" in pb and b"thu/khoi.tscn" in pb, "bản thử dùng thư mục lưu riêng primal-hero-thu")
else: kiem(b"primal-hero" in pb and b"primal-hero-thu" not in pb and b"thu/" not in pb, "bản phát hành dùng thư mục primal-hero, không dính bản thử")

if a.may_sach:
    g = os.environ.get("GODOT", os.path.expanduser("~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64"))
    with tempfile.TemporaryDirectory() as d:
        first = next((p for p in pcks if os.path.basename(p) == "primalhero.pck"), pcks[0])
        o = subprocess.run([g, "--headless", "--fixed-fps", "60", "--main-pack", os.path.abspath(first), "--quit-after", "900"], cwd=d, capture_output=True, text=True, errors="replace", timeout=300, env={**os.environ, "XDG_DATA_HOME": d})
        out = o.stdout + o.stderr; kiem("SCRIPT ERROR" not in out, "máy sạch: không SCRIPT ERROR")
        sav = os.path.join(d, "primal-hero-thu" if a.thu else "primal-hero", "save_rua.json")
        kiem(os.path.isfile(sav), "máy sạch: có ghi bản lưu đầu tiên")
        if os.path.isfile(sav):
            s = json.load(open(sav)); r = s["rua"]
            print("máy sạch: ngày %s cấp %s ví %s vũ khí %s" % (r["day"], s["level"], s["wallet"], s["weapons"]))
            kiem(r["day"] == 1 and s["level"] == 1 and s["xp"] == 0, "vào đúng ngày 1, cấp 1")
            kiem(all(v == 0 for v in s["wallet"].values()), "ví trống")
            kiem(s["weapons"] == {"sling": 1}, "chỉ có ná cấp 1")
            co = {k: v for k, v in {"gear": s["gear"], "mounts": s["mounts"], "tgear": s["tgear"], "buys": s["buys"], "claimed": s["claimed"], "own": s["own"], "upgrades": s["upgrades"], "nhà đã xây": {k: v for k, v in r["build"].items() if v["lv"] or v["paid"]}, "thú dấu chân": r.get("tamed")}.items() if v}
            kiem(not co, "không đồ, thú, nhà, gói, ưu đãi có sẵn: %s" % co)
        else: print(out[-3000:])
print("KIEM_GOI: %d test, %d hỏng" % (so[0], len(hong))); sys.exit(1 if hong else 0)
