#!/usr/bin/env python3
"""chon.py loai|dot4: áp quy tắc loại sớm (sau đợt 2) hoặc chọn nhóm cho đợt 4, ghi NHAT_KY.md. In danh sách nhóm ra stdout."""
import sys, time, statistics as st
from tong import *
R, _ = nap()
def ghi(s):
    open(K + "/NHAT_KY.md", "a").write(f"- {time.strftime('%d/%m %H:%M')} {s}\n")
def so(g):
    moi = [m for q in MOI for _, m in chon(R, q, g)]; e = chon(R, "end", g)
    return sum(m["ket"] for m in moi), len(moi), st.mean(1 - m["thua"] / m["dem"] for _, m in e) if e else 0.0, len(e)
con = ["N1"]
k1, n1, w1, e1 = so("N1")
for g in NH[1:]:
    k, n, w, e = so(g)
    if not (k >= k1 and w <= w1): con.append(g)
if sys.argv[1] == "loai":
    for g in NH:
        k, n, w, e = so(g); ghi(f"sau đợt 2, {g}: kẹt seed mới {k}/{n}, thắng Endgame {100*w:.1f}% ({e} lượt) -> {'giữ' if g in con else 'LOẠI SỚM'}")
    print(",".join(con))
else:
    ok = [g for g in con if all(cua(R, g)[i][0] for i in (2, 3, 4))]
    for g in con: ghi(f"xét đợt 4, {g}: " + "; ".join(f"cửa {i} {'ĐẠT' if cua(R, g)[i][0] else 'KHÔNG'} ({cua(R, g)[i][1]})" for i in (2, 3, 4)))
    if ok:
        g = min(ok, key=lambda q: (so(q)[0], -so(q)[2])); ghi(f"đợt 4 chọn {g}"); print(g)
    else: ghi("không nhóm nào đạt cửa 2, 3, 4: KHÔNG chạy đợt 4")
