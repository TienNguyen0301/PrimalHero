import json, itertools, os
L = os.path.expanduser("~/lam_viec/ph_b432/plan6/chien_dau/luu")
def J(tag, day, kind, cach, seed, rep, extra=(), **meta):
    return {"id": f"{tag}-{day}-{kind}-{cach}-{'_'.join(extra)}-{seed}-{rep}", "scene": "do_e",
            "args": [f"ngay={day}", "do=file", f"file={L}/ngay{day:02d}_{kind}.json", f"cach={cach}", f"seed={seed}", *extra],
            "meta": dict(ngay=day, kind=kind, cach=cach, extra=list(extra), **meta)}
def w(name, l): json.dump(l, open(name + ".json", "w"), ensure_ascii=False); print(name, len(l))
S6 = [(s, r) for r in (1, 2) for s in (1, 2, 3)]
# 1
t = []
for d in (5, 12, 13, 24, 25, 39, 40, 45):
    t += [J("v1", d, "chuan", "choi", s, r) for s, r in S6] + [J("v1", d, "chuan", "dung", s, 1) for s in (1, 2, 3)]
for d in (13, 25, 40):
    for c in ("choi", "dung"): t += [J("v1", d, "yeu", c, s, 1) for s in (1, 2, 3)]
for d in (5, 13, 25, 40, 45): t += [J("v1", d, "max", "choi", s, 1) for s in (1, 2, 3)]
for d, k in ((39, "chuan"), (45, "chuan"), (45, "max")):
    t += [J("lua", d, k, "dung", s, 1, ("lua=cu",)) for s in (1, 2, 3)]
    if k == "max": t += [J("v1", d, k, "dung", s, 1) for s in (1, 2, 3)]
w("viec1", t)
# 3: đêm thật
t = []
for day, lv, ws, bo in ((39, (50, 51), ("sling", "bow"), ("sling", "bow", "spear")), (44, (70, 71), ("blow", "spear"), ("blow", "spear", "sling"))):
    for k in ("chuan", "yeu"):
        for v in lv:
            for s, r in S6[:4]:
                for x in ws: t.append(J("v3", day, k, "choi", s, r, (f"mon={x}", f"cap={x}:{v}"), vk=x, lv=v, bo=1))
                t.append(J("v3b", day, k, "choi", s, r, ("cap=" + ",".join(f"{x}:{v}" for x in bo),), vk="ba", lv=v, bo=3))
w("viec3_dem", t)
# 5
t = []
for d in (34, 39):
    for k, c in (("chuan", "dung"), ("yeu", "choi")):
        for s in (1, 2, 3):
            for thu, h in [(x, None) for x in ("turtle", "mammoth", "pangolin", "triceratops", "dragon", "deer")] + [("triceratops", "0.07"), ("triceratops", "0.05")]:
                t.append(J("v5", d, k, c, s, 1, (f"thu={thu}",) + ((f"heat={h}",) if h else ()), thu=thu, heat=h or "0.09"))
w("viec5", t)
# 3: sân đo
def A(vk, var, lvs, sua):
    return [{"id": f"san-{vk}-{var}-{l}", "scene": "do_vu_khi",
             "args": [f"vk={vk}", f"lv={l}", "sc=don,trum,nhom5,nhom20,bay50", "bt=tran,ban5", "seed=1,2", "giay=8"] + ([f"sua={sua}"] if sua else []),
             "meta": {"vk": vk, "var": var, "lv": l}} for l in lvs]
t = []
for v in ("sling", "bow"):
    t += A(v, "V0", (50, 51, 60, 61, 70), "")
    t += A(v, "V1", (51, 60), f"{v}.6.chain:2")
    t += A(v, "V2", (51, 61, 70), f"{v}.6.chain:2;{v}.7.chain:2")
for v, r in (("blow", 1.7), ("spear", 2.0)):
    t += A(v, "V0", (60, 61, 70, 71, 80), "")
    t += A(v, "W1", (71, 80), f"{v}.8.radius:{r + 0.7:.2f}")
    t += A(v, "W2", (71, 80), f"{v}.8.radius:{r + 0.35:.2f}")
w("viec3_san", t)
t = []
for d, con in ((5, "stone_rhino"), (10, "beetle_queen"), (18, "raptor_chief"), (27, "basalt_king"), (34, "basalt_king"), (45, "raptor_chief")):
    for k in ("chuan", "yeu"):
        t.append({"id": f"a-{d}-{k}", "scene": "do_alpha", "args": [f"file={L}/ngay{d:02d}_{k}.json", f"con={con}", "seed=1,2,3"], "meta": {"ngay": d, "kind": k, "con": con}})
w("viec4", t)
t = []
for d in (21, 23):
    for arm, nha in (("rao", "fence:5,tower:2"), ("choi", "fence:3,tower:4")):
        t += [J("v2", d, "chuan", "choi", s, 1, (f"nha={nha}", f"nights={os.path.dirname(L)}/nights_md27.json"), arm=arm) for s in (1, 2, 3, 4, 5)]
w("viec2", t)
# 3: phương án phụ (thêm sau khi xem sân đo đợt 1)
t = []
for v in ("sling", "bow"):
    t += A(v, "V0", (71,), "")
    t += A(v, "V2", (71,), f"{v}.6.chain:2;{v}.7.chain:2")
    t += A(v, "V3", (71,), f"{v}.6.chain:2;{v}.7.chain:2;{v}.8.chain:2")
    t += A(v, "C1", (51, 61, 71), f"{v}.6.chain:1;{v}.7.chain:1;{v}.8.chain:1")
t += A("blow", "W3", (71,), "blow.8.radius:2.2")
w("viec3_san2", t)
