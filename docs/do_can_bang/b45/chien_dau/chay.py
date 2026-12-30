#!/usr/bin/env python3
"""chay.py <jobs.json> <ra.jsonl> [song_song=2]  — chạy lượt đo của Agent E qua xepdo.sh, ghi từng lượt, gọi lại là chạy tiếp.
job = {"id":..., "scene":"do_e", "args":[...], "meta":{...}}. CAY=<thư mục game khác> để đo cây khác."""
import json, os, subprocess, sys, tempfile, threading, time, concurrent.futures as cf
W = os.path.expanduser("~/lam_viec/ph_b432"); GODOT = os.path.expanduser("~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64")
GAME = os.environ.get("CAY", W + "/g_cb/game")
jobs = json.load(open(sys.argv[1])); out = sys.argv[2]; n = int(sys.argv[3]) if len(sys.argv) > 3 else 2
done = {json.loads(l)["id"] for l in open(out)} if os.path.exists(out) else set()
todo = [j for j in jobs if j["id"] not in done]; lock = threading.Lock(); fails = []
def one(j):
    with tempfile.TemporaryDirectory(prefix="e6_") as home:
        args = list(j["args"]); san = None
        if j["scene"] == "do_vu_khi": san = home + "/o.jsonl"; args.append("out=" + san)
        p = subprocess.run(([] if os.environ.get("TRONG_CHO") else ["bash", W + "/xepdo.sh"]) + ["timeout", "900", GODOT, "--headless", "--fixed-fps", "60", "--path", GAME, f"res://tests/{j['scene']}.tscn", "--", *args],
                           capture_output=True, text=True, env={**os.environ, "XDG_DATA_HOME": home})
        t = p.stdout + p.stderr
        rows = []
        if "SCRIPT ERROR" not in t and "Parse Error" not in t:
            if san and os.path.exists(san) and "XONG " in t: rows = [json.loads(x) for x in open(san)]
            else: rows = [json.loads(l.split(" ", 1)[1]) for l in t.splitlines() if l.startswith("DEM ")]
        with lock:
            if not rows: fails.append(j["id"]); open(out + ".loi", "a").write(j["id"] + "\n" + t[-2500:] + "\n"); return
            with open(out, "a") as f:
                f.write(json.dumps({"id": j["id"], "meta": j.get("meta", {}), "rows": rows}, ensure_ascii=False) + "\n")
t0 = time.time()
with cf.ThreadPoolExecutor(n) as ex: list(ex.map(one, todo))
print(f"{out}: chạy {len(todo)} lượt, lỗi {len(fails)}, {time.time()-t0:.0f} s")
