#!/usr/bin/env python3
"""Bộ đo cân bằng 45 ngày (B6). Mỗi lượt đo một đêm bằng game/tests/do_dem.gd.
  tools/do_can_bang.py luu            tạo lại 10 bản lưu mẫu trong game/tests/luu_mau
  tools/do_can_bang.py do <ten>       đo cả bảng, ghi <out>/<ten>.jsonl và in bảng tóm tắt
  tools/do_can_bang.py so <a> <b>     đặt hai lần đo cạnh nhau
Chạy trên ổ SSD (chép game/ và tools/ sang) cho nhanh. Biến môi trường: GODOT, OUT, JOBS, SEEDS, DAYS."""
import concurrent.futures as cf, json, os, statistics as st, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAME = os.path.join(ROOT, "game")
GODOT = os.environ.get("GODOT", os.path.expanduser("~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64"))
OUT = os.environ.get("OUT", os.path.join(tempfile.gettempdir(), "do_can_bang"))
JOBS = int(os.environ.get("JOBS", "3"))
SEEDS = [int(x) for x in os.environ.get("SEEDS", "1,2,3").split(",")]
DAYS = [int(x) for x in os.environ.get("DAYS", "5,13,25,40,45").split(",")]  # 5 đêm trùm; đêm thường cuối vùng: DAYS=12,24,39
LUU = os.path.join(GAME, "tests", "luu_mau")


def godot(args, timeout=420):
    with tempfile.TemporaryDirectory() as home:  # mỗi lượt một thư mục lưu riêng, không đụng bản lưu thật
        p = subprocess.run([GODOT, "--headless", "--fixed-fps", "60", "--path", GAME, "res://tests/do_dem.tscn", "--", *args],
                           capture_output=True, text=True, timeout=timeout, env={**os.environ, "XDG_DATA_HOME": home})
    text = p.stdout + p.stderr
    if "SCRIPT ERROR" in text or "Parse Error" in text:
        raise RuntimeError(text[-2000:])
    return text


def save_path(day, kind):
    return os.path.join(LUU, f"ngay{day:02d}_{kind}.json")


def make_saves():
    os.makedirs(LUU, exist_ok=True)
    for d in DAYS:
        for k in ("chuan", "max"):
            godot([f"ngay={d}", f"do={k}", "seed=7", f"xuat={save_path(d, k)}"])
            print("đã ghi", save_path(d, k))


def one(job):
    day, build, cach, seed = job
    kind = "max" if build == "toi_uu" else "chuan"
    text = godot([f"ngay={day}", "do=file", f"file={save_path(day, kind)}", f"cach={cach}", f"seed={seed}"])
    for line in text.splitlines():
        if line.startswith("DEM "):
            r = json.loads(line[4:])
            r["do"] = build
            return r
    raise RuntimeError(f"không ra kết quả: {job}\n{text[-2000:]}")


def load(name):
    with open(os.path.join(OUT, name + ".jsonl")) as f:
        return [json.loads(x) for x in f]


def span(v, fmt="{:.0f}"):
    lo, hi = min(v), max(v)
    m = fmt.format(st.median(v))
    return m if fmt.format(lo) == fmt.format(hi) else f"{m} ({fmt.format(lo)}–{fmt.format(hi)})"


def groups(rows):
    g = {}
    for r in rows:
        g.setdefault((r["ngay"], r["do"], r["cach"]), []).append(r)
    return g


def summary(rows):
    print("| Ngày | Build | Cách | n | Thắng | Hạ trùm (giây) | Máu hero mất % | Lều thấp nhất % | Gục | Hệ số | DPS |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    for (d, b, c), v in sorted(groups(rows).items()):
        kills = [r["ha_trum_s"] for r in v if r["ha_trum_s"] >= 0]
        print(f"| {d} | {b} | {c} | {len(v)} | {sum(r['giu'] for r in v)}/{len(v)} | {span(kills) if kills else '–'} | "
              f"{span([100 * r['mat_mau'] / r['mau'] for r in v])} | {span([r['leu_min'] for r in v])} | "
              f"{span([r['guc'] for r in v])} | ×{v[0]['he_so']:.2f} | {v[0]['dps']} |")


def compare(a, b):
    ga, gb = groups(load(a)), groups(load(b))
    print(f"| Ngày | Build | Cách | Hệ số {a} → {b} | DPS | Hạ trùm (giây) | Thắng |")
    print("|---|---|---|---|---|---|---|")
    for k in sorted(ga):
        x, y = ga[k], gb[k]
        t = [span([r["ha_trum_s"] for r in v if r["ha_trum_s"] >= 0]) if any(r["ha_trum_s"] >= 0 for r in v) else "–" for v in (x, y)]
        print(f"| {k[0]} | {k[1]} | {k[2]} | ×{x[0]['he_so']:.2f} → ×{y[0]['he_so']:.2f} | {x[0]['dps']} → {y[0]['dps']} | {t[0]} → {t[1]} | "
              f"{sum(r['giu'] for r in x)}/{len(x)} → {sum(r['giu'] for r in y)}/{len(y)} |")


def measure(name):
    jobs = [(d, b, c, s) for d in DAYS for b, c in (("thuong", "choi"), ("toi_uu", "choi"), ("thuong", "dung")) for s in SEEDS]
    jobs += [(d, "thuong", "vang", SEEDS[0]) for d in DAYS]  # hero không đánh: sức riêng của làng
    os.makedirs(OUT, exist_ok=True)
    with cf.ThreadPoolExecutor(JOBS) as ex:
        rows = list(ex.map(one, jobs))
    with open(os.path.join(OUT, name + ".jsonl"), "w") as f:
        f.writelines(json.dumps(r, ensure_ascii=False) + "\n" for r in rows)
    summary(rows)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "luu":
        make_saves()
    elif cmd == "do":
        measure(sys.argv[2])
    elif cmd == "so":
        compare(sys.argv[2], sys.argv[3])
    elif cmd == "bang":
        summary(load(sys.argv[2]))
    else:
        sys.exit(__doc__)
