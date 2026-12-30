#!/usr/bin/env python3
"""tong_endgame.py: gộp log/<phương án>-<bản lưu>-r<rng>.log thành bảng (in ra, và runs.csv từng lượt)."""
import glob, json, os, re, statistics as st
E = os.path.dirname(os.path.abspath(__file__))
TT = ["P0", "P1a", "P1b", "P2thu", "P2vk", "P2nua", "P3", "P4a", "P4b"]
R = {}
for p in glob.glob(E + "/log/*-r*.log"):
    m = re.match(r"(P\w+?)-([ABCD]_\d+)-r(\d+)\.log$", os.path.basename(p))
    if not m: continue
    t = open(p, encoding="utf-8", errors="replace").read()
    if "\nTONG " not in t or "SCRIPT ERROR" in t: continue
    R[(m[1], m[2], int(m[3]))] = [json.loads(l[5:]) for l in t.split("\n") if l.startswith("NGAY ")]

def chuoi(ng):
    dai = cur = 0
    for d in ng:
        cur = cur + 1 if d["thua"] else 0; dai = max(dai, cur)
    return dai

def hoi_phuc(ng):  # mỗi đợt thua (đêm thua mà hôm trước không thua): số ngày tới đêm đầu tiên hết nhà hỏng / lực >= 90% trước đợt
    nha, luc = [], []
    for i, d in enumerate(ng):
        if not d["thua"] or (i and ng[i - 1]["thua"]) or "luc0" not in d: continue
        for ds, ok in ((nha, lambda q: q["hong0"] == 0), (luc, lambda q: q["luc0"] >= 0.9 * d["luc0"])):
            k = next((j - i for j in range(i + 1, len(ng)) if "hong0" in ng[j] and ok(ng[j])), None)
            ds.append((k, len(ng) - 1 - i))  # None: chưa hồi tới ngày 55
    return nha, luc

def trong3(ds):  # % đợt hồi trong 3 đêm; chỉ tính đợt còn ít nhất 3 đêm phía sau
    v = [k is not None and k <= 3 for k, con in ds if con >= 3]
    return "-" if not v else "%d%%(%d)" % (100 * sum(v) / len(v), len(v))

def chua(ds): return "%d/%d" % (sum(k is None for k, _ in ds), len(ds))

def mot(ng):
    dem = sum(d["dem"] for d in ng); thua = sum(d["thua"] for d in ng)
    L = [d for d in ng if d["thua"]]
    D = [d for i, d in enumerate(ng) if d["thua"] and (not i or not ng[i - 1]["thua"]) and "luc0" in d]  # đêm thua đầu đợt
    f = lambda k: st.mean(d[k] for d in ng)
    return dict(dem=dem, thua=thua, chuoi=chuoi(ng), luc=st.mean(d["luc0"] for d in ng if "luc0" in d),
                thu_g=f("thu_g"), thu_d=f("thu_d"), chi_g=f("chi_g"), chi_d=f("chi_d"), ton_g=f("go"), ton_d=f("da"),
                ngay0=sum(d["go"] == 0 or d["da"] == 0 for d in ng), hong=sum(d.get("hong0", 0) > 0 for d in ng),
                sua_g=st.mean([d["sua_g"] for d in L]) if L else None, sua_d=st.mean([d["sua_d"] for d in L]) if L else None,
                tut=st.mean([1 - d["luc1"] / d["luc0"] for d in D]) if D else None,
                nha=st.mean(d.get("hong0", 0) for d in ng))

with open(E + "/runs.csv", "w") as o:
    o.write("phuong_an,ban_luu,rng,dem,thua,chuoi,luc,thu_g,thu_d,chi_g,chi_d,ton_g,ton_d,ngay_can,dem_co_nha_hong,sua_g_sau_thua,sua_d_sau_thua,tut_luc_dau_dot,nha_hong_dau_dem\n")
    for k in sorted(R):
        m = mot(R[k]); o.write(",".join([k[0], k[1], str(k[2])] + ["" if v is None else ("%g" % round(v, 3)) for v in m.values()]) + "\n")

def gop(keys, ten):
    print("\n== " + ten)
    print("PA     lượt  thắng%  (min-max lượt)  thua/lượt chuỗi_tb/max  nhà≤3đêm chưa lực≤3đêm chưa   lực_tb  thu g/đ   tiêu g/đ  tồn g/đ  ngày_cạn%  đêm_còn_hỏng%  sửa_sau_thua g/đ  tụt_lực_đầu_đợt%  nhà_hỏng_tb")
    for pa in TT:
        ks = [k for k in keys if k[0] == pa]
        if not ks: continue
        M = [mot(R[k]) for k in ks]
        nha, luc = [], []
        for k in ks:
            a, b = hoi_phuc(R[k]); nha += a; luc += b
        tb = lambda f: st.mean(m[f] for m in M if m[f] is not None) if any(m[f] is not None for m in M) else 0
        w = [100 * (1 - m["thua"] / m["dem"]) for m in M]
        ngay = sum(len(R[k]) for k in ks)
        print("%-6s %4d  %5.1f  (%3.0f-%3.0f)       %4.1f      %4.1f/%d     %-8s %-6s %-8s %-6s %6.0f  %3.0f/%-3.0f   %3.0f/%-3.0f  %3.0f/%-3.0f  %5.0f      %5.0f          %4.0f/%-4.0f       %4.0f          %4.1f" % (
            pa, len(ks), 100 * (1 - sum(m["thua"] for m in M) / sum(m["dem"] for m in M)), min(w), max(w), tb("thua"), tb("chuoi"), max(m["chuoi"] for m in M),
            trong3(nha), chua(nha), trong3(luc), chua(luc), tb("luc"), tb("thu_g"), tb("thu_d"), tb("chi_g"), tb("chi_d"), tb("ton_g"), tb("ton_d"),
            100 * sum(m["ngay0"] for m in M) / ngay, 100 * sum(m["hong"] for m in M) / ngay, tb("sua_g"), tb("sua_d"), 100 * tb("tut"), tb("nha")))

gop(list(R), "tất cả lượt đã xong")
for r in sorted({k[2] for k in R}): gop([k for k in R if k[2] == r], "chỉ rng %d" % r)
print("\n== thua theo bản lưu (tổng đêm thua / đêm)")
for pa in TT:
    o = []
    for b in ["A_23", "B_7", "C_23", "D_7"]:
        M = [mot(R[k]) for k in R if k[0] == pa and k[1] == b]
        if M: o.append("%s %d/%d" % (b, sum(m["thua"] for m in M), sum(m["dem"] for m in M)))
    print(pa, " | ".join(o))
