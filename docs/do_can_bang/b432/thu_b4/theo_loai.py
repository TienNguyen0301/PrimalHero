#!/usr/bin/env python3
"""theo_loai.py <thư mục log> <tiền tố>: mức tăng trung bình một ngày theo loại lối đã đi (mọi kiểu, mọi seed), và chuỗi ngày thua.
Gỗ, đá trong kho đã trừ phần tiêu nên không so được; chỉ so Lõi, tổng cấp trang bị, thú, Vỏ Sò, thời gian. Lõi và Vỏ Sò cũng có tiêu: số âm là do tiêu."""
import glob, json, os, re, sys
D = {}
for p in glob.glob(os.path.join(sys.argv[1], sys.argv[2] + "*.log")):
    m = re.search(r"([ABCD])(\d+)-d(\d+)\.log$", p)
    if not m: continue
    for l in open(p, encoding="utf-8", errors="replace"):
        if l.startswith("NGAY "): d = json.loads(l[5:]); D.setdefault((m[1], int(m[2])), {})[d["ngay"]] = d
G = {}
for k, ng in D.items():
    for n, d in ng.items():
        if n - 1 not in ng or d["thua"]: continue
        a = ng[n - 1]; G.setdefault(d["loai"] or "một lối", []).append([d["loi"] - a["loi"], d["do"] - a["do"], d["thu"] - a["thu"], d["so"] - a["so"], d["giay"]])
print("| Loại | Số ngày | Lõi | Cấp trang bị | Thú | Vỏ Sò | Giây game |\n|---|---|---|---|---|---|---|")
for k in ["D", "M", "R", "A", "một lối"]:
    v = G.get(k, [])
    if v: print("| %s | %d | " % (k, len(v)) + " | ".join("%+.2f" % (sum(x[i] for x in v) / len(v)) for i in range(4)) + " | %d |" % (sum(x[4] for x in v) / len(v)))
print("\n| Lượt | Ngày thua | Chuỗi dài nhất |\n|---|---|---|")
for k in sorted(D):
    t = [n for n in sorted(D[k]) if D[k][n]["thua"]]; dai = cur = 0; cu = -9
    for n in t: cur = cur + 1 if n == cu + 1 else 1; cu = n; dai = max(dai, cur)
    print("| %s seed %d (tới %d) | %s | %d |" % (k[0], k[1], max(D[k]), ", ".join(map(str, t)) or "–", dai))
