"""Liệt kê và kiểm nội dung gói xuất bằng bảng file của PCK (dùng bộ đọc của tools/chia_goi.py, đối chiếu md5 từng mục).
Dùng: kiem_goi.py <thư mục web | file .pck> [--nguon <cây>] [--thu] [--liet-ke] [--may-sach] [--luu <thư mục lưu>] [--cong-tac tat|bat]
--thu: bản thử nội bộ (được có thu/, data chỉ được khác đúng poi.json "on"). --may-sach: chạy gói với thư mục lưu trống, soi bản lưu đầu tiên.
--luu, --cong-tac: cho gói Alpha (tools/ban_alpha.sh): thư mục lưu phải đúng tên này; bốn công tắc phải cùng tắt (mặc định) hoặc cùng bật."""
import argparse, glob, hashlib, json, os, re, shutil, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from chia_goi import read

a = argparse.ArgumentParser(); a.add_argument("goi"); a.add_argument("--nguon", default=os.path.dirname(HERE)); a.add_argument("--thu", action="store_true"); a.add_argument("--liet-ke", action="store_true"); a.add_argument("--may-sach", action="store_true"); a.add_argument("--luu", default="primal-hero"); a.add_argument("--cong-tac", choices=["tat", "bat"], default="tat"); a = a.parse_args()
if a.thu and (a.luu != "primal-hero" or a.cong_tac != "tat"): sys.exit("HONG --luu, --cong-tac không dùng cùng --thu")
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
on = json.loads(files.get("data/poi.json", b'{"on":{"?":1}}'))["on"]
if not a.thu and a.cong_tac == "tat": kiem(not any(on.values()), "bản phát hành: bốn công tắc còn tắt (đổi dòng này khi gói G7 được duyệt)")
if a.cong_tac == "bat": kiem(sorted(on) == ["alpha", "chest", "trail", "vein"] and all(v is True for v in on.values()), "bản Alpha: bốn công tắc đều bật")
gd = ["game/scripts", "game/data", "game/scenes", "game/web", "game/assets", "game/project.godot", "game/export_presets.cfg"]
ks = os.path.join(os.path.dirname(os.path.abspath(a.goi if os.path.isdir(a.goi) else os.path.dirname(os.path.abspath(a.goi)))), "web.nguon")  # tools/web.sh build ghi
if os.path.isfile(ks):
    k = open(ks).read().split("\n"); sha = {q.split()[1]: q.split()[0] for q in k[2:] if q}
    kiem(all(sha.get(os.path.basename(p)) == hashlib.sha256(open(p, "rb").read()).hexdigest() for p in pcks), "gói đúng là gói đã ghi giấy khai sinh")
    if os.path.isdir(a.goi): kiem(set(sha) == {os.path.basename(p) for p in pcks}, "đủ và đúng các file .pck trong giấy khai sinh")
    kiem(k[1] == "sach", "dựng từ cây sạch (không có mã chưa commit)")
    kiem(re.fullmatch(r"[0-9a-f]{40}", k[0]) is not None and subprocess.run(["git", "-C", a.nguon, "diff", "--quiet", k[0], "HEAD", "--", *gd]).returncode == 0, "mã game từ lúc dựng (%s) tới HEAD không đổi" % k[0][:7])
else: kiem(False, "không có %s: không biết gói dựng từ mã nào, dựng lại bằng tools/web.sh build" % ks)
pb = files.get("project.binary", b"")
if a.thu: kiem(b"primal-hero-thu" in pb and b"thu/khoi.tscn" in pb, "bản thử dùng thư mục lưu riêng primal-hero-thu")
else:
    # đọc đúng giá trị trong project.binary (khoá, cỡ, kiểu chuỗi 4, độ dài), không chỉ dò chuỗi con
    k = b"application/config/custom_user_dir_name"; i = pb.find(k) + len(k); ten = None
    if i >= len(k) and int.from_bytes(pb[i + 4:i + 8], "little") == 4: ten = pb[i + 12:i + 12 + int.from_bytes(pb[i + 8:i + 12], "little")].decode("utf-8", "replace")
    kiem(ten == a.luu and b"primal-hero-thu" not in pb and b"thu/" not in pb, "bản phát hành dùng thư mục %s, không dính bản thử (trong gói: %s)" % (a.luu, ten))

if a.may_sach:
    g = os.environ.get("GODOT", os.path.expanduser("~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64"))
    with tempfile.TemporaryDirectory() as d:
        first = next((p for p in pcks if os.path.basename(p) == "primalhero.pck"), pcks[0])
        o = subprocess.run([g, "--headless", "--fixed-fps", "60", "--main-pack", os.path.abspath(first), "--quit-after", "900"], cwd=d, capture_output=True, text=True, errors="replace", timeout=300, env={**os.environ, "XDG_DATA_HOME": d})
        out = o.stdout + o.stderr; kiem("SCRIPT ERROR" not in out, "máy sạch: không SCRIPT ERROR")
        sav = os.path.join(d, "primal-hero-thu" if a.thu else a.luu, "save_rua.json")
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
