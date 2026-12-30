#!/usr/bin/env python3
"""tong.py [thư mục kết quả]: đọc log, ghi runs.csv (từng lượt, kể cả lượt hỏng) và in bảng + năm cửa của TIEU_CHI_B45.
Định nghĩa (chốt trước khi xem số endgame): tỷ lệ thua = đêm thua / đêm của TỪNG lượt; chuỗi = số đêm thua liền dài nhất;
đợt thua = đêm thua LÀM HỎNG làng (không tính trùm, không tính ba đêm vây) mà ngày trước không thua; lực tụt và tiền sửa đo ngay sau đêm đó
(riêng P4b đo sáng hôm sau, sau khi dân sửa); thu nhập ngày = gỗ+đá thu trung bình/ngày của P0 cùng đoạn; cửa 2 và 3 tính trên Endgame+vùng 4 (cửa 3 thêm cả ca C11)."""
import collections, csv, glob, json, os, random, re, statistics as st, sys
K = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__))
PA = ["P0", "P1b", "P2nua", "P3", "P4b", "P5"]; random.seed(1)
R = []
for p in sorted(glob.glob(K + "/log/*.log")):
    ten = os.path.basename(p)[:-4]; t = open(p, errors="replace").read()
    nhom = ten.split("-")[0]
    ng = [json.loads(l[5:]) for l in t.split("\n") if l.startswith("NGAY ")]
    tg = next((json.loads(l[5:]) for l in t.split("\n") if l.startswith("TONG ")), None)
    if nhom == "xay": pa, cl, m = "P0", "S0", re.match(r"xay-(\w_\d+)-d(\d+)", ten); ban, rep = m[1], int(m[2])
    else:
        m = re.match(r"(\w+?)-(\w+?)-(S\d+)-(\w_\d+)-(?:r|d)(\d+)$", ten)
        if not m: continue
        pa, cl, ban, rep = m[2], m[3], m[4], int(m[5])
    for i, d in enumerate(ng):  # đêm THẮNG trùm không phát night_done nên bot không ghi: ngày nào sáng sau sang vùng mới thì thêm một "1" (đã đối chiếu khớp số dòng HẠ BOSS)
        sau = ng[i + 1]["vung"] if i + 1 < len(ng) else (tg or {}).get("vung", 0)
        if sau > d["vung"]: d["kq"] = d.get("kq", "") + "1"
    R.append(dict(ten=ten, nhom=nhom, pa=pa, cl=cl, ban=ban, rep=rep, ng=ng, tg=tg, err="SCRIPT ERROR" in t, treo="BOT TREO" in t or "BOT LỖI" in t))

def mot(r):
    ng = r["ng"]; kq = "".join(d.get("kq", "") for d in ng)
    o = dict(ten=r["ten"], nhom=r["nhom"], pa=r["pa"], cl=r["cl"], ban=r["ban"], rep=r["rep"], xong=int(bool(r["tg"])), loi=int(r["err"]), treo=int(r["treo"]),
             dung=int(bool(r["tg"]) and "lần liền" in r["tg"]["vi_sao"]), ngay_cuoi=r["tg"]["ngay_cuoi"] if r["tg"] else "", dem=len(kq), thua=kq.count("0"),
             chuoi=max((len(x) for x in kq.split("1")), default=0), thua_1dem=max((d["thua"] for d in ng), default=0))
    if not ng or "thu_g" not in ng[0]: return o
    for k, f in (("luc", "luc"), ("thu_g", "thu_g"), ("thu_d", "thu_d"), ("chi_g", "chi_g"), ("chi_d", "chi_d"), ("ton_g", "go"), ("ton_d", "da")): o[k] = round(st.mean(d[f] for d in ng), 1)
    o["ngay_co_hong"] = sum(d.get("hong_s", 0) > 0 for d in ng); o["ngay"] = len(ng)
    return o

def dot(r):  # các đợt thua làm hỏng làng: (tụt lực, tiền sửa g+đ, số ngày hết hỏng, số ngày lực >=90%, số ngày còn lại)
    ng = r["ng"]; o = []
    for i, d in enumerate(ng):
        if not d.get("vo") or (i and ng[i - 1]["thua"]) or "luc0" not in d: continue
        if r["pa"] == "P4b":
            if i + 1 >= len(ng): continue
            luc, sg, sd = ng[i + 1]["luc_s"], ng[i + 1]["sua_g_s"], ng[i + 1]["sua_d_s"]
        else: luc, sg, sd = d["luc1"], d["sua_g1"], d["sua_d1"]
        nha = next((j - i for j in range(i + 1, len(ng)) if ng[j].get("hong0", 1) == 0), None)
        lc = next((j - i for j in range(i + 1, len(ng)) if ng[j].get("luc0", 0) >= 0.9 * d["luc0"]), None)
        o.append((1 - luc / d["luc0"], sg + sd, nha, lc, len(ng) - 1 - i))
    return o

M = [mot(r) for r in R]
cot = ["ten", "nhom", "pa", "cl", "ban", "rep", "xong", "loi", "treo", "dung", "ngay_cuoi", "dem", "thua", "chuoi", "thua_1dem", "ngay", "ngay_co_hong", "luc", "thu_g", "thu_d", "chi_g", "chi_d", "ton_g", "ton_d"]
with open(K + "/runs.csv", "w") as f:
    w = csv.DictWriter(f, cot); w.writeheader(); w.writerows(M)
def chon(nhom, pa=None, cl="S0"): return [(r, m) for r, m in zip(R, M) if r["nhom"] == nhom and (pa is None or r["pa"] == pa) and r["cl"] == cl and r["tg"] and not r["err"] and not r["treo"] and m["dem"]]
rate = lambda m: m["thua"] / m["dem"]
def perm(a, b, n=100000):  # một phía: b thua ít hơn a; hoán vị cả lượt trong từng bản lưu
    s = collections.defaultdict(lambda: [[], 0])
    for _, m in a: s[m["ban"]][0].append(rate(m))
    for _, m in b: s[m["ban"]][0].append(rate(m)); s[m["ban"]][1] += 1
    na, nb = len(a), len(b); tong = sum(sum(v) for v, _ in s.values()); obs = sum(rate(m) for _, m in a) / na - sum(rate(m) for _, m in b) / nb; c = 0
    for _ in range(n):
        tb = sum(sum(random.sample(v, k)) for v, k in s.values())
        c += (tong - tb) / na - tb / nb >= obs - 1e-12
    return c / n
def pct(x): return "-" if x is None else "%.0f%%" % (100 * x)

for nhom in ("end", "v4", "c11", "c11b", "c37", "c37b", "v3", "kho", "som"):
    if not any(r["nhom"] == nhom for r in R): continue
    P0 = chon(nhom, "P0")
    thu_nhap = st.mean(m["thu_g"] + m["thu_d"] for _, m in P0) if P0 else 0
    print(f"\n== {nhom}   (thu nhập P0 {thu_nhap:.0f} gỗ+đá/ngày)")
    for pa, cl in [(p, "S0") for p in PA] + [("P0", c) for c in ("S1", "S2", "S12")]:
        a = chon(nhom, pa, cl)
        if not a: continue
        w = [100 * (1 - rate(m)) for _, m in a]; D = [x for r, _ in a for x in dot(r)]
        tl = collections.Counter(m["chuoi"] for _, m in a)
        def trong3(i):
            v = [x[i] is not None and x[i] <= 3 for x in D if x[4] >= 3]; return "-" if not v else "%d%%(%d)" % (100 * sum(v) / len(v), len(v))
        tv = lambda f: st.mean(m[f] for _, m in a)
        print(f"{pa:5} {cl:3} lượt {len(a):2} đêm {sum(m['dem'] for _,m in a):3} thắng {100*(1-st.mean(rate(m) for _,m in a)):.0f}% [{min(w):.0f}-{max(w):.0f}, sd {st.pstdev(w):.0f}]"
              f" chuỗi max {max(tl)} phân bố {dict(sorted(tl.items()))} thua/1đêm max {max(m['thua_1dem'] for _,m in a)} dừng {sum(m['dung'] for _,m in a)}"
              f" lực {tv('luc'):.0f} thu {tv('thu_g'):.0f}/{tv('thu_d'):.0f} chi {tv('chi_g'):.0f}/{tv('chi_d'):.0f} tồn {tv('ton_g'):.0f}/{tv('ton_d'):.0f} ngày còn hỏng {100*sum(m['ngay_co_hong'] for _,m in a)/sum(m['ngay'] for _,m in a):.0f}%")
        if D:
            tut = st.mean(x[0] for x in D); bill = st.mean(x[1] for x in D)
            print(f"      đợt {len(D)}: lực tụt {pct(tut)} [{pct(min(x[0] for x in D))}..{pct(max(x[0] for x in D))}] sửa {bill:.0f} = {bill/thu_nhap if thu_nhap else 0:.2f} ngày; đợt đạt một trong hai {pct(sum(x[0]>=0.15 or x[1]>=0.75*thu_nhap for x in D)/len(D))}; hết hỏng<=3 {trong3(2)} chưa {sum(x[2] is None for x in D)}; lực>=90%<=3 {trong3(3)} chưa {sum(x[3] is None for x in D)}")
        if pa != "P0" or cl != "S0":
            if P0 and len(a) > 1 and nhom in ("end", "v4", "c11", "v3"): print(f"      so P0: giảm thua {100*(st.mean(rate(m) for _,m in P0)-st.mean(rate(m) for _,m in a)):+.1f} điểm, p một phía {perm(P0, a):.4f}")

print("\n== CỬA (end đủ 16 lượt, v4 đủ 8 mới kết luận)")
P0e, P0v = chon("end", "P0"), chon("v4", "P0"); tn = st.mean(m["thu_g"] + m["thu_d"] for _, m in P0e) if P0e else 0
P0s = chon("som", "P0")
for pa in PA[1:] + ["P0"]:
    e, v, c = chon("end", pa), chon("v4", pa), chon("c11", pa)
    if not e: continue
    g = (st.mean(rate(m) for _, m in P0e) - st.mean(rate(m) for _, m in e)) * 100; p = perm(P0e, e) if pa != "P0" else 1.0
    dv = (st.mean(rate(m) for _, m in P0v) - st.mean(rate(m) for _, m in v)) * 100 if v and P0v else None
    c2 = [m["chuoi"] <= 3 for _, m in e + v]; D = [x for r, _ in e for x in dot(r)]
    tut = st.mean(x[0] for x in D) if D else 0; bill = st.mean(x[1] for x in D) / tn if D and tn else 0
    s = chon("som", pa); ds = (st.mean(rate(m) for _, m in P0s) - st.mean(rate(m) for _, m in s)) * 100 if s and P0s else None
    c3 = max(m["thua_1dem"] for _, m in e + v + c)
    print(f"{pa:5} n_end {len(e)} n_v4 {len(v)} | 1: {g:+.1f} điểm p={p:.4f} v4 {'-' if dv is None else '%+.1f' % dv} -> {'ĐẠT' if g >= 10 and p < 0.01 and dv is not None and dv >= 0 else 'KHÔNG'}"
          f" | 2: {pct(sum(c2)/len(c2))} -> {'ĐẠT' if sum(c2)/len(c2) >= 0.9 else 'KHÔNG'} | 3: max {c3} -> {'ĐẠT' if c3 <= 5 else 'KHÔNG'}"
          f" | 4: tụt {pct(tut)} sửa {bill:.2f} ngày -> {'ĐẠT' if tut >= 0.15 or bill >= 0.75 else 'KHÔNG'} | 5: {'chưa đo' if ds is None else '%+.1f điểm -> %s' % (ds, 'ĐẠT' if abs(ds) <= 5 else 'KHÔNG')}")
print("\n== lượt hỏng/treo/lỗi/chưa xong:", [m["ten"] for m in M if not m["xong"] or m["loi"] or m["treo"]])
