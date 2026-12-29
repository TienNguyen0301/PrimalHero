#!/usr/bin/env python3
"""so_sanh.py <thư mục b3> <thư mục b32> : dựng bảng trước/sau B3.2 từ số thô -> <b32>/so_sanh.md
Đêm: chỉ gọi là khác khi khoảng tin cậy 95% của hiệu tỉ lệ thắng không chứa 0 (Newcombe)."""
import json, math, os, statistics as st, sys
A, B = sys.argv[1:3]
VK = ["sling", "spear", "bow", "rang", "blow", "xbow"]
TEN = {"sling": "Ná", "spear": "Lao", "bow": "Cung", "rang": "Boomerang", "blow": "Ống thổi", "xbow": "Nỏ"}
SC = [("don", "1 mục tiêu"), ("trum", "boss giáp 60"), ("nhom5", "nhóm 5"), ("nhom20", "nhóm 20"), ("bay50", "vây 50")]
doc = lambda d, t: [json.loads(x) for x in open(os.path.join(d, t), encoding="utf-8")]
so = lambda x: f"{x:,.0f}".replace(",", ".")
def md(dau, dong): return "\n".join(["| " + " | ".join(dau) + " |", "|" + "---|" * len(dau)] + ["| " + " | ".join(map(str, d)) + " |" for d in dong]) + "\n"
def gom(rows, *k):
    g = {}
    for r in rows: g.setdefault(tuple(r.get(x) for x in k), []).append(r)
    return g
def doi(a, b): return f"{so(a)} → {so(b)}" + (f" ({b / a - 1:+.0%})" if abs(b / a - 1) >= .03 else "")
def wilson(k, n):
    p, z = k / n, 1.96; m = 1 + z * z / n; c = (p + z * z / 2 / n) / m; h = z * math.sqrt(p * (1 - p) / n + z * z / 4 / n / n) / m
    return c - h, c + h
def khac(a, n, b, m):
    (la, ua), (lb, ub) = wilson(a, n), wilson(b, m); d = b / m - a / n
    lo = d - math.sqrt((b / m - lb) ** 2 + (ua - a / n) ** 2); hi = d + math.sqrt((ub - b / m) ** 2 + (a / n - la) ** 2)
    return "tăng" if lo > 0 else "giảm" if hi < 0 else "trong nhiễu"
out = ["# B3.2: bảng trước/sau (sinh bằng script/so_sanh.py)\n\nTrước = B3.1 (`789d5e1`). Sau = đủ D1, D2, D3, D4, D8. Sân đo: cấp 5 của mỗi bậc, trung bình 3 seed, 20 giây. Chỉ ghi phần trăm khi lệch từ 3%.\n"]
sa, sb = doc(A, "san.jsonl"), doc(B, "san.jsonl")
for r in doc(B, "ban67_truoc.jsonl"): sa.append(dict(r, nhom="ban"))
for r in doc(B, "ban67_sau.jsonl"): sb.append(dict(r, nhom="ban"))
ga, gb = (gom([r for r in s if r["kieu"] == "danh"], "vk", "bac", "sc", "bt") for s in (sa, sb))
d = lambda g, *k: st.mean(r["tong"] / r["giay"] for r in g[k])
for bt, n in (("tran", "không bàn chế tạo"), ("ban5", "bàn chế tạo cấp 5")):
    for b in (5, 6, 7, 8):
        out.append(f"\n## DPS bậc {b}, {n}\n\n" + md(["Vũ khí"] + [x for _, x in SC], [[TEN[v]] + [doi(d(ga, v, b, s, bt), d(gb, v, b, s, bt)) for s, _ in SC] for v in VK]))
out.append("\n## So với Lao, nhóm 20 (sau B3.2)\n\n" + md(["Vũ khí"] + [f"bậc {b}, {n}" for b in (5, 6, 7, 8) for n in ("không bàn", "bàn 5")], [[TEN[v]] + [f"×{d(gb, v, b, 'nhom20', bt) / d(gb, 'spear', b, 'nhom20', bt):.2f}" for b in (5, 6, 7, 8) for bt in ("tran", "ban5")] for v in VK]))
doi_khac = [(k, d(ga, *k), d(gb, *k)) for k in ga if k in gb and k[1] in (1, 2, 3, 4) and abs(d(gb, *k) / max(1, d(ga, *k)) - 1) >= .03]
out.append("\n## Bậc 1–4: ô lệch từ 3%\n\n" + (md(["Vũ khí", "bậc", "bài", "bàn", "DPS"], [[TEN[k[0]], k[1], k[2], k[3], doi(a, b)] for k, a, b in doi_khac]) if doi_khac else "Không có ô nào.\n"))
ka, kb = (gom([r for r in s if r["kieu"] == "kn"], "vk", "bac", "sc", "knlv") for s in (sa, sb))
t = lambda g, *k: st.mean(r["tong"] for r in g[k])
out.append("\n## Kỹ năng cấp 5, một lần tung (không buff)\n\n" + md(["Vũ khí"] + [f"bậc {b}, {n}" for b in (5, 8) for n in ("boss", "nhóm 20")], [[TEN[v]] + [doi(t(ka, v, b, s, 5), t(kb, v, b, s, 5)) for b in (5, 8) for s in ("trum", "nhom20")] for v in VK]))
ba, bb = (gom(doc(x, "ba_mon.jsonl"), "vk", "phu", "nhanh", "sc") for x in (A, B)); dong = []
for v, p, n, s in ba:
    if s != "don": continue
    dong.append([" + ".join(TEN[m] for m in [v] + p.split(",")), "tối đa" if n else "gốc", doi(d(ba, v, p, n, "don"), d(bb, v, p, n, "don")), doi(d(ba, v, p, n, "nhom20"), d(bb, v, p, n, "nhom20"))])
out.append("\n## Ba món cùng trang bị, bậc 5 (món đầu ở ô chính)\n\n" + md(["Bộ", "Tốc độ đánh", "DPS 1 mục tiêu", "DPS nhóm 20"], dong))
da, db = ([r for r in doc(x, "dem.jsonl") if not r.get("khoa")] for x in (A, B)); NH = [("chuan", "Bình thường"), ("yeu", "Ít farm"), ("max", "Tối ưu"), ("don", "Ưu tiên một món"), ("chia", "Đổi món liên tục"), ("khong_lang", "Tắt chòi đài, đồ cự thú")]
tl = lambda x: (sum(r["giu"] for r in x), len(x))
def o(x, y):
    (a, n), (b, m) = tl(x), tl(y); return f"{a}/{n} → {b}/{m}"
out.append("\n## Đêm: thắng theo nhóm người chơi, gộp mọi mốc ngày\n\n"); pa, pb = gom(da, "nhom", "vk"), gom(db, "nhom", "vk")
out.append(md(["Nhóm"] + [TEN[v] for v in VK] + ["Cả nhóm", "Kết luận"], [[n] + [o(pa[(k, v)], pb[(k, v)]) for v in VK] + [o(*[[r for r in z if r["nhom"] == k] for z in (da, db)]), khac(*tl([r for r in da if r["nhom"] == k]), *tl([r for r in db if r["nhom"] == k]))] for k, n in NH]))
xa, xb = [], []
if os.path.exists(os.path.join(B, "dem_them_truoc.jsonl")): xa, xb = doc(B, "dem_them_truoc.jsonl"), doc(B, "dem_them_sau.jsonl")  # seed 4–6 đo bù cho đêm khó, cả hai bản
W = lambda z, v: [r for r in z if r["nhom"] in ("yeu", "khong_lang") and r["ngay"] >= 26 and r["vk"] == v]
out.append("\n## Đêm khó (ít farm + tắt chòi đài, ngày 26–45, 6 seed)\n\n" + md(["Vũ khí", "Thắng", "Lều thấp nhất %, trung bình", "Kết luận về thắng"], [[TEN[v], o(W(da + xa, v), W(db + xb, v)), f"{st.mean(r['leu_min'] for r in W(da + xa, v)):.0f} → {st.mean(r['leu_min'] for r in W(db + xb, v)):.0f}", khac(*tl(W(da + xa, v)), *tl(W(db + xb, v)))] for v in VK]))
NG = sorted({r["ngay"] for r in da}); qa, qb = gom(da, "nhom", "ngay", "vk"), gom(db, "nhom", "ngay", "vk")
for k, n in NH:
    out.append(f"\n## Đêm theo mốc: {n}. Mỗi ô: thắng · lều thấp nhất % (trung vị), trước → sau\n\n" + md(["Ngày"] + [TEN[v] for v in VK], [[g] + ["–" if (k, g, v) not in qa else f"{tl(qa[(k, g, v)])[0]}/{len(qa[(k, g, v)])} · {st.median(r['leu_min'] for r in qa[(k, g, v)]):.0f} → {tl(qb[(k, g, v)])[0]}/{len(qb[(k, g, v)])} · {st.median(r['leu_min'] for r in qb[(k, g, v)]):.0f}" for v in VK] for g in NG]))
T = lambda z, v: [r["ha_trum_s"] for r in z if r["vk"] == v and r["ha_trum_s"] >= 0]
out.append("\n## Giây hạ boss trong đêm (mọi nhóm, mọi đêm boss có hạ)\n\n" + md(["Vũ khí", "Trung vị", "Số trận hạ được"], [[TEN[v], f"{st.median(T(da, v)):.0f} → {st.median(T(db, v)):.0f}", f"{len(T(da, v))} → {len(T(db, v))}"] for v in VK]))
open(os.path.join(B, "so_sanh.md"), "w", encoding="utf-8").write("".join(out)); print("đã ghi so_sanh.md")
