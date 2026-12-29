#!/usr/bin/env python3
"""dem_them.py <bản chép> <file ra> [số tiến trình] : đo bù seed 4–6 cho đêm khó (ít farm, tắt chòi đài; ngày 26, 34, 40, 45)"""
import sys, json, importlib.util, concurrent.futures as cf
sp = importlib.util.spec_from_file_location("m", sys.argv[1] + "/tools/do_vu_khi.py"); m = importlib.util.module_from_spec(sp); sp.loader.exec_module(m)
jobs = [(n, [f"ngay={d}", f"seed={s}", f"vk={v}", *a]) for d in (26, 34, 40, 45) for v in m.VK for s in (4, 5, 6) for n, a in (("yeu", ["do=yeu"]), ("khong_lang", ["do=chuan", "lang=0"]))]
with cf.ThreadPoolExecutor(int(sys.argv[3]) if len(sys.argv) > 3 else 2) as ex, open(sys.argv[2], "w", encoding="utf-8") as f:
    for r in ex.map(m.mot_dem, jobs): f.write(json.dumps(r, ensure_ascii=False) + "\n"); f.flush()
print(len(jobs), "đêm bù", sys.argv[2].split("/")[-1])
