#!/usr/bin/env python3
"""tong.py: đọc log/ và log_treo/, ghi runs.csv (mọi lượt) và in tong_hop.txt theo TIEU_CHI_XAC_NHAN.md.
Đêm thắng trùm không phát night_done nên ngày nào sáng sau sang vùng mới được thêm một đêm thắng (như đợt trước).
Kẹt = bot dừng vì thua quá 5 lần liền ở một đêm. Thắng % = trung bình theo LƯỢT của 1 - đêm thua/đêm."""
import collections, csv, glob, json, os, random, re, statistics as st
K = os.path.dirname(os.path.abspath(__file__))
NH = ["N1", "N2", "N3", "N4"]; DOAN = ["v3", "v4", "end", "c11", "c23"]; MOI = ["v3", "v4", "end"]
LUAT = {"N1": 0, "N2": 0, "N3": 1, "N4": 1}; CL = {"N1": 0, "N2": 1, "N3": 0, "N4": 1}

def doc_log(p, lan):
    ten = os.path.basename(p).split(".")[0]; t = open(p, errors="replace").read()
    if ten.startswith("smoke"): return None
    m = re.match(r"(c11|c23|v3|v4|end)-(N\d)-(\w_\d+)-r(\d+)$", ten)
    if m: nhom, g, ban, rep = m[1], m[2], m[3], int(m[4])
    elif (m := re.match(r"xay-(\w_\d+)-d(\d+)$", ten)): nhom, g, ban, rep = "xay", "N1", m[1], int(m[2])
    elif (m := re.match(r"chuoi-(N\d)-(\w_\d+)-d(\d+)$", ten)): nhom, g, ban, rep = "chuoi", m[1], m[2], int(m[3])
    else: return None
    ng = [json.loads(l[5:]) for l in t.split("\n") if l.startswith("NGAY ")]
    tg = next((json.loads(l[5:]) for l in t.split("\n") if l.startswith("TONG ")), None)
    for i, d in enumerate(ng):
        sau = ng[i + 1]["vung"] if i + 1 < len(ng) else (tg or {}).get("vung", 0)
        if sau > d["vung"]: d["kq"] = d.get("kq", "") + "1"
    return dict(ten=ten, lan=lan, nhom=nhom, g=g, ban=ban, rep=rep, ng=ng, tg=tg, err="SCRIPT ERROR" in t, treo="BOT TREO" in t or "BOT LỖI" in t,
                dung_dong=next((l for l in t.split("\n") if l.startswith("BOT DỪNG")), ""))

def mot(r):
    ng, tg = r["ng"], r["tg"]; kq = "".join(d.get("kq", "") for d in ng)
    o = dict(ten=r["ten"], ban_ghi=r["lan"], nhom=r["nhom"], nhom_nc=r["g"], ban=r["ban"], rep=r["rep"], xong=int(bool(tg)), loi=int(r["err"]), treo=int(r["treo"]),
             ket=int(bool(tg) and "lần liền" in tg["vi_sao"]), vi_sao=tg["vi_sao"] if tg else "", ngay_cuoi=tg["ngay_cuoi"] if tg else "", dem=len(kq), thua=kq.count("0"),
             chuoi=max((len(x) for x in kq.split("1")), default=0), thua_1dem=max((d["thua"] for d in ng), default=0))
    o["ty_le_thua"] = round(o["thua"] / o["dem"], 4) if o["dem"] else ""
    if ng and "thu_g" in ng[0]:
        for k, f in (("luc", "luc"), ("thu_g", "thu_g"), ("thu_d", "thu_d"), ("chi_g", "chi_g"), ("chi_d", "chi_d"), ("ton_g", "go"), ("ton_d", "da")): o[k] = round(st.mean(d[f] for d in ng), 1)
        o["ngay"] = len(ng); o["ngay_co_hong"] = sum(d.get("hong_s", 0) > 0 for d in ng)
    return o

def nap():
    R = [r for p in sorted(glob.glob(K + "/log/*.log")) if (r := doc_log(p, "chinh"))]
    T = [r for p in sorted(glob.glob(K + "/log_treo/*.log")) if (r := doc_log(p, "hong_lan1"))]
    return R, T
def tot(r): return r["tg"] and not r["err"] and not r["treo"] and any(d.get("kq") for d in r["ng"])

def chon(R, nhom, g=None): return [(r, mot(r)) for r in R if r["nhom"] == nhom and (g is None or r["g"] == g) and tot(r)]
Y = {"kẹt": lambda m: m["ket"], "tỷ lệ thua": lambda m: m["thua"] / m["dem"], "chuỗi thua": lambda m: m["chuoi"]}

def tang(R, f):  # các tầng (bản lưu, đoạn) seed mới có đủ cả bốn nhóm với cùng tập rep
    s = collections.defaultdict(list)
    for n in MOI:
        for r, m in chon(R, n): s[(r["ban"], n)].append((r["g"], r["rep"], Y[f](m)))
    o = {}
    for k, v in s.items():
        reps = set.intersection(*[{rp for g, rp, _ in v if g == q} for q in NH])
        v = [(g, rp, y) for g, rp, y in v if rp in reps]
        if v: o[k] = v
    return o
def hieu(S, truc):  # dương = giảm y khi đổi sang P1b (truc=LUAT) hoặc S12 (truc=CL)
    a = [y for v in S for g, _, y in v if truc[g] == 0]; b = [y for v in S for g, _, y in v if truc[g] == 1]
    return st.mean(a) - st.mean(b)
def hoan_vi(S, truc, chat, n=100000):  # một phía. chat=False: trộn mọi lượt trong tầng (đúng chữ tiêu chí); True: chỉ trộn trong cùng mức của yếu tố kia
    khac = CL if truc is LUAT else LUAT; khoi = []
    for v in S:
        for muc in ((0, 1) if chat else (None,)):
            q = [(truc[g], y) for g, _, y in v if muc is None or khac[g] == muc]
            khoi.append(([y for _, y in q], sum(t for t, _ in q)))
    N = sum(len(v) for v, _ in khoi); nb = sum(k for _, k in khoi); tong = sum(sum(v) for v, _ in khoi); obs = hieu(S, truc); rnd = random.Random(1); c = 0
    for _ in range(n):
        tb = sum(sum(rnd.sample(v, k)) for v, k in khoi)
        c += (tong - tb) / (N - nb) - tb / nb >= obs - 1e-12
    return c / n
def tuong_tac(S):
    c = {g: st.mean(y for v in S for q, _, y in v if q == g) for g in NH}
    return (c["N4"] - c["N3"]) - (c["N2"] - c["N1"])
def boot(T, fn, n=10000):  # bootstrap theo chuỗi (bản lưu), KTC 95%
    theo = collections.defaultdict(list)
    for (ban, _), v in T.items(): theo[ban].append(v)
    bans = sorted(theo); rnd = random.Random(2)
    x = sorted(fn([v for b in rnd.choices(bans, k=len(bans)) for v in theo[b]]) for _ in range(n))
    return x[int(.025 * n)], x[int(.975 * n)]
def wilson(k, n, z=1.96):
    if not n: return 0, 0
    p = k / n; d = 1 + z * z / n; c = p + z * z / (2 * n); h = z * (p * (1 - p) / n + z * z / (4 * n * n)) ** .5
    return max(0, (c - h) / d), min(1, (c + h) / d)

def p1(a, b, n=100000):  # b thua ít hơn a; hoán vị lượt trong từng bản lưu
    s = collections.defaultdict(lambda: [[], 0])
    for r, m in a: s[r["ban"]][0].append(m["thua"] / m["dem"])
    for r, m in b: s[r["ban"]][0].append(m["thua"] / m["dem"]); s[r["ban"]][1] += 1
    nb = len(b); N = len(a) + nb; tong = sum(sum(v) for v, _ in s.values()); tl = lambda x: st.mean(m["thua"] / m["dem"] for _, m in x)
    obs = tl(a) - tl(b); rnd = random.Random(1); c = 0
    for _ in range(n):
        tb = sum(sum(rnd.sample(v, k)) for v, k in s.values())
        c += (tong - tb) / (N - nb) - tb / nb >= obs - 1e-12
    return c / n
def giam(R, n, g):  # điểm % giảm tỷ lệ thua so N1 trên đúng các (bản lưu, rep) có ở cả hai
    a, b = chon(R, n, "N1"), chon(R, n, g); chung = {(r["ban"], r["rep"]) for r, _ in a} & {(r["ban"], r["rep"]) for r, _ in b}
    a = [x for x in a if (x[0]["ban"], x[0]["rep"]) in chung]; b = [x for x in b if (x[0]["ban"], x[0]["rep"]) in chung]
    if not a: return None, [], []
    return 100 * (st.mean(m["thua"] / m["dem"] for _, m in a) - st.mean(m["thua"] / m["dem"] for _, m in b)), a, b

def dot(r):  # đợt thua làm hỏng làng: (tụt lực, tiền sửa gỗ+đá)
    ng = r["ng"]
    return [(1 - d["luc1"] / d["luc0"], d["sua_g1"] + d["sua_d1"]) for i, d in enumerate(ng) if d.get("vo") and not (i and ng[i - 1]["thua"]) and "luc0" in d]
def ngay30(R, nhom, g):  # tỷ lệ thắng ngày 1-30 theo chuỗi
    o = collections.defaultdict(str)
    for r in R:
        if r["nhom"] == nhom and r["g"] == g and r["rep"] in (1, 16) and r["tg"] and not r["err"] and not r["treo"]:
            o[r["ban"]] += "".join(d.get("kq", "") for d in r["ng"])
    return {b: s.count("1") / len(s) for b, s in o.items() if s}

def cua(R, g):
    o = {}
    d1, a, b = giam(R, "end", g); d4 = giam(R, "v4", g)[0]; d3 = giam(R, "v3", g)[0]
    if g == "N1" or d1 is None: o[1] = (None, "đối chiếu" if g == "N1" else "chưa đo")
    else:
        p = p1(a, b); ok = d1 >= 10 and p < .01 and d4 is not None and d4 >= 0 and d3 is not None and d3 >= 0
        o[1] = (ok, f"Endgame giảm {d1:+.1f} điểm p={p:.4f}; v4 {d4:+.1f}; v3 {d3:+.1f}")
    ev = [m for n in ("end", "v4") for _, m in chon(R, n, g)]; ev3 = ev + [m for _, m in chon(R, "v3", g)]
    if ev:
        t = sum(m["chuoi"] <= 3 for m in ev) / len(ev); t3 = sum(m["chuoi"] <= 3 for m in ev3) / len(ev3)
        o[2] = (t >= .9, f"{100*t:.0f}% ({len(ev)} lượt Endgame+v4); kể cả v3: {100*t3:.0f}%")
    else: o[2] = (None, "chưa đo")
    het = [m for n in DOAN for _, m in chon(R, n, g)] + [mot(r) for r in R if r["nhom"] == "chuoi" and r["g"] == g and r["tg"]]
    k = sum(m["ket"] for m in het); o[3] = (k == 0, f"{k} lượt kẹt / {len(het)} (kể cả C11, C23); thua tại một đêm tối đa {max((m['thua_1dem'] for m in het), default=0)}")
    e = chon(R, "end", g); D = [x for r, _ in e for x in dot(r)]; n1 = chon(R, "end", "N1")
    if D and n1:
        tn = st.mean(m["thu_g"] + m["thu_d"] for _, m in n1); tut = st.mean(x[0] for x in D); bill = st.mean(x[1] for x in D) / tn
        o[4] = (tut >= .15 or bill >= .75, f"lực tụt {100*tut:.0f}%, tiền sửa {bill:.2f} ngày thu nhập ({len(D)} đợt)")
    else: o[4] = (None, "không có đợt thua hỏng làng")
    a, b = ngay30(R, "xay", "N1"), ngay30(R, "chuoi", g); ch = sorted(set(a) & set(b))
    if len(ch) == 12:
        d = 100 * (st.mean(b[c] for c in ch) - st.mean(a[c] for c in ch)); o[5] = (abs(d) <= 5, f"ngày 1-30 thắng {d:+.1f} điểm so N1")
    else: o[5] = (None, "đối chiếu" if g == "N1" else "chưa đo (không chạy đợt 4 cho nhóm này)")
    return o

def bang(R, n, g):
    a = chon(R, n, g) if n != "moi" else [x for q in MOI for x in chon(R, q, g)]
    if not a: return
    M = [m for _, m in a]; w = [100 * (1 - m["thua"] / m["dem"]) for m in M]; k = sum(m["ket"] for m in M); lo, hi = wilson(k, len(M))
    tv = lambda f: st.mean(m[f] for m in M)
    print(f"{n:4} {g} lượt {len(M):3} đêm {sum(m['dem'] for m in M):4} kẹt {k:2} [{100*lo:.0f}-{100*hi:.0f}%] thắng {st.mean(w):5.1f}% [{min(w):.0f}-{max(w):.0f}]"
          f" chuỗi max {max(m['chuoi'] for m in M):2} <=3: {100*sum(m['chuoi']<=3 for m in M)/len(M):3.0f}% thua/1đêm max {max(m['thua_1dem'] for m in M)}"
          f" lực {tv('luc'):6.0f} thu {tv('thu_g'):3.0f}/{tv('thu_d'):3.0f} chi {tv('chi_g'):3.0f}/{tv('chi_d'):3.0f} tồn {tv('ton_g'):3.0f}/{tv('ton_d'):3.0f}"
          f" ngày còn hỏng {100*sum(m['ngay_co_hong'] for m in M)/sum(m['ngay'] for m in M):.0f}%")

def main():
    R, T = nap(); M = [mot(r) for r in R + T]
    cot = ["ten", "ban_ghi", "nhom", "nhom_nc", "ban", "rep", "xong", "loi", "treo", "ket", "vi_sao", "ngay_cuoi", "dem", "thua", "ty_le_thua", "chuoi", "thua_1dem", "ngay", "ngay_co_hong", "luc", "thu_g", "thu_d", "chi_g", "chi_d", "ton_g", "ton_d"]
    with open(K + "/runs.csv", "w") as f:
        w = csv.DictWriter(f, cot); w.writeheader(); w.writerows(M)
    print("== bảng theo đoạn (moi = gộp v3+v4+end seed mới)")
    for n in DOAN + ["moi"]:
        for g in NH: bang(R, n, g)
    print("\n== câu hỏi chính (seed mới, tầng có đủ bốn nhóm; dương = giảm; p một phía; KTC 95% bootstrap theo chuỗi; ngưỡng p<0,025)")
    for f in Y:
        S = tang(R, f)
        if not S: continue
        V = list(S.values()); he = 1 if f == "chuỗi thua" else 100
        print(f"-- {f}: {len(S)} tầng, {sum(map(len, V))} lượt" + ("" if he == 1 else " (đơn vị điểm %)"))
        print("   ô: " + "  ".join(f"{g}={he*st.mean(y for v in V for q,_,y in v if q==g):.2f}" for g in NH))
        for ten, truc in (("luật P1b", LUAT), ("chiến lược S12", CL)):
            lo, hi = boot(S, lambda W, t=truc: hieu(W, t))
            print(f"   {ten:15} {he*hieu(V, truc):+.2f} KTC [{he*lo:+.2f}; {he*hi:+.2f}] p={hoan_vi(V, truc, False):.4f} (nhạy: trộn trong cùng yếu tố kia p={hoan_vi(V, truc, True):.4f})")
        lo, hi = boot(S, tuong_tac)
        print(f"   tương tác (N4-N3)-(N2-N1) {he*tuong_tac(V):+.2f} KTC [{he*lo:+.2f}; {he*hi:+.2f}]")
    print("\n== năm cửa")
    for g in NH:
        print(g)
        for i, (ok, s) in cua(R, g).items(): print(f"   cửa {i}: {'-' if ok is None else 'ĐẠT' if ok else 'KHÔNG'} | {s}")
    for nhom in ("xay", "chuoi"):
        for g in NH:
            o = collections.defaultdict(list)
            for r in R:
                if r["nhom"] == nhom and r["g"] == g: o[r["ban"]].append(r)
            if not o: continue
            cuoi = 55 if nhom == "chuoi" else 45
            print(f"\n== {nhom} {g} ({'chuỗi dựng ngày 1-45' if nhom == 'xay' else 'ngày 1-55'})"); dat = 0; tat = ""
            for ban, v in sorted(o.items()):
                v.sort(key=lambda r: r["rep"]); ms = [mot(r) for r in v]; L = v[-1]["tg"] or {}
                ok = L.get("ngay_cuoi", 0) > cuoi and L.get("dat"); dat += bool(ok); tat += "".join(d.get("kq", "") for r in v for d in r["ng"])
                print(f"   {ban}: tới ngày {L.get('ngay_cuoi')} {'ĐẠT' if ok else L.get('vi_sao')}; đêm thua {sum(m['thua'] for m in ms)}/{sum(m['dem'] for m in ms)}, chuỗi max {max(m['chuoi'] for m in ms)}")
            d = ngay30(R, nhom, g)
            print(f"   tới đích {dat}/{len(o)}; thua {tat.count('0')}/{len(tat)} đêm; thắng ngày 1-30 {100*st.mean(d.values()):.1f}% ({len(d)} chuỗi)")
    print("\n== lượt kẹt")
    for r in R:
        if r["dung_dong"]: print(f"   {r['ten']}: {r['dung_dong'][:420]}")
    print("\n== hỏng/treo lần 1:", [r["ten"] for r in T]); print("== hỏng/treo cả hai lần hoặc chưa xong:", [r["ten"] for r in R if not r["tg"] or r["err"] or r["treo"]])

if __name__ == "__main__": main()
