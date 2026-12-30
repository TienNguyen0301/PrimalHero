#!/usr/bin/env python3
"""tong.py: đọc log/*.log -> runs.csv và bang.txt. Chỉ tính lượt trong danh_sach_luot.txt."""
import json, csv, os, re, statistics as st
O = os.path.dirname(os.path.abspath(__file__)); R = []; loi = []
for n in open(f"{O}/danh_sach_luot.txt").read().split():
    try: s = open(f"{O}/log/{n}.log", errors="replace").read()
    except OSError: loi.append((n, "không có log")); continue
    D = [l[3:] for l in s.split("\n") if l.startswith("DO {")]; N = [l[5:] for l in s.split("\n") if l.startswith("NGAY {")]
    if not D or not N or "SCRIPT ERROR" in s or "BOT TREO" in s or "DO LỖI" in s: loi.append((n, "lỗi: " + ("treo" if "BOT TREO" in s else "script" if "SCRIPT ERROR" in s else "lối" if "DO LỖI" in s else "thiếu dòng"))); continue
    d = json.loads(D[0]); g = json.loads(N[0])
    grp, day, save, r = re.match(r"(\w+)-d(\d+)-(\w_\d+)-r(\d+)", n).groups()
    src = json.load(open(f"{O}/nguon/{save}_d{day}.json"))["s"]
    R.append(dict(ten=n, nhom=grp, ngay=int(day), ban=save, bot=save[0], rng=int(r), vung=d["vung"], loai=g["loai"], co_dau_dan=int(d["co"]), con=d["foe_kind"], hp_max=d["hp_max"],
        giay_ha=round(d["giay_ha"], 2) if d["giay_ha"] >= 0 else "", ha=int(d["giay_ha"] >= 0), guc_san=d["guc_san"], guc_danh=d["guc_danh"], guc_dem=d["guc_dem"],
        hero_min=round(d["hero_min"], 3), hero_min_danh=round(d["hero_min_danh"], 3) if d["co"] else "", con_giay=round(d["con_giay"], 1) if d["con_giay"] >= 0 else "", con_pct=round(d["con_pct"], 3) if d["con_pct"] >= 0 else "",
        bo75=int(d["bo75"]), tre=d["tre"], giay_san=round(d["giay_san"], 1), con_len=round(d["con_len"], 1), chuyen=d["chuyen"], ha_quai=d["ha_san"],
        go=d["thu_g"], da=d["thu_d"], so=d["thu_so"], loi=d["thu_loi"], cap_do=g["do"] - sum(src["gear"].values()), dem_thang=int(g["kq"][:1] == "1"), luc0=g.get("luc0", "")))
w = csv.DictWriter(open(f"{O}/runs.csv", "w", newline=""), fieldnames=list(R[0])); w.writeheader(); w.writerows(R)
def md(l): return st.median(l) if l else float("nan")
def rng(l): return f"{md(l):.1f} ({min(l):.1f}-{max(l):.1f})" if l else "-"
def mean(l): return sum(l) / len(l) if l else float("nan")
def sel(grp, f=lambda r: True): return [r for r in R if r["nhom"] == grp and f(r)]
print("lượt dùng được", len(R), "lỗi", loi)
VUNG = [("vùng 2", lambda r: r["ngay"] == 10), ("vùng 3", lambda r: r["ngay"] == 20), ("vùng 4", lambda r: r["ngay"] in (27, 35)), ("vùng 2-4", lambda r: r["ngay"] < 46), ("Endgame", lambda r: r["ngay"] >= 46), ("tất cả", lambda r: True)]
for ten, f in VUNG:
    print("\n==", ten)
    for g in ("x1", "x2", "kh"):
        l = sel(g, f); h = [r for r in l if r["ha"]]
        if not l: continue
        print(f"{g} n={len(l)} hạ={len(h)} giây hạ {rng([r['giay_ha'] for r in h])} | gục săn {sum(r['guc_san']>0 for r in l)}/{len(l)} (lượt), khi đánh {sum(r['guc_danh'] for r in l)} | gục đêm {sum(r['guc_dem']>0 for r in l)}"
              f" | máu thấp nhất đánh {rng([100*r['hero_min_danh'] for r in h if r['hero_min_danh']!=''])} cả buổi {rng([100*r['hero_min'] for r in l])} | còn giờ {rng([r['con_giay'] for r in h])}s {rng([100*r['con_pct'] for r in h])}% | ≥25% {sum(r['ha'] and r['con_pct']>=.25 for r in l)}/{len(l)}"
              f" | bỏ dở {len(l)-len(h) if g!='kh' else '-'} trễ {sum(r['tre'] for r in l)} | gỗ {mean([r['go'] for r in l]):.1f} đá {mean([r['da'] for r in l]):.1f} gỗ+đá {mean([r['go']+r['da'] for r in l]):.1f} Sò {mean([r['so'] for r in l]):.1f} Lõi {mean([r['loi'] for r in l]):.2f} cấp đồ {mean([r['cap_do'] for r in l]):+.2f}"
              f" | đêm thắng {sum(r['dem_thang'] for r in l)}/{len(l)} | giờ trên đất {mean([r['giay_san'] for r in l]):.1f} còn lúc lên {mean([r['con_len'] for r in l]):.1f} chuyến {mean([r['chuyen'] for r in l]):.2f}")
key = lambda r: (r["ngay"], r["bot"], r["rng"])
print("\n== cặp (cùng ngày, bot, rng)")
for a, b, ten in (("x1", "x2", "x2 - x1"), ("kh", "x1", "A(x1) - lối kia"), ("kh", "x2", "A(x2) - lối kia")):
    A = {key(r): r for r in sel(a)}; B = {key(r): r for r in sel(b)}; ks = sorted(set(A) & set(B))
    for t2, f in (("vùng 2-4", lambda k: k[0] < 46), ("Endgame", lambda k: k[0] >= 46), ("tất cả", lambda k: True)):
        K = [k for k in ks if f(k)]
        out = f"{ten} {t2} n={len(K)}:"
        for c, fn in (("gỗ", lambda r: r["go"]), ("đá", lambda r: r["da"]), ("gỗ+đá", lambda r: r["go"] + r["da"]), ("Sò", lambda r: r["so"]), ("Lõi", lambda r: r["loi"]), ("cấp đồ", lambda r: r["cap_do"])):
            d = [fn(B[k]) - fn(A[k]) for k in K]; base = mean([fn(A[k]) for k in K])
            se = st.stdev(d) / len(d) ** .5 if len(d) > 1 else float("nan")
            out += f" {c} {mean(d):+.1f} (±{1.96*se:.1f}; {100*mean(d)/base if base else float('nan'):+.0f}%; trung vị {md(d):+.0f})"
        print(out)
print("\n== theo ngày và bot: giây hạ x1 | x2 ; gỗ+đá x1 | x2 | lối kia")
for d in sorted({r["ngay"] for r in R}):
    for b in "ABCD":
        f = lambda r: r["ngay"] == d and r["bot"] == b
        print(d, b, [r["giay_ha"] for r in sel("x1", f)], [r["giay_ha"] for r in sel("x2", f)], [r["go"] + r["da"] for r in sel("x1", f)], [r["go"] + r["da"] for r in sel("x2", f)], [r["go"] + r["da"] for r in sel("kh", f)])
