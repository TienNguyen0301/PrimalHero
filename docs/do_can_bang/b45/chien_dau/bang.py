#!/usr/bin/env python3
"""bang.py <1|3s|3d|4|5|2> — bảng tóm tắt từ số thô (trung vị, thấp–cao)."""
import json, sys, statistics as st, collections as C
def load(f):
    try: return [json.loads(l) for l in open(f)]
    except FileNotFoundError: return []
def sp(v, d=0):
    if not v: return "–"
    lo, hi, m = min(v), max(v), st.median(v); f = f"{{:.{d}f}}"
    return f.format(m) if lo == hi else f"{f.format(m)} ({f.format(lo)}–{f.format(hi)})"
def night(rows, key):
    g = C.defaultdict(list)
    for x in rows: g[key(x)].append(x["rows"][0])
    for k in sorted(g):
        v = g[k]; kill = [r["ha_trum_s"] for r in v if r["ha_trum_s"] >= 0]
        print("|", " | ".join(map(str, k)), f"| {len(v)} | {sum(r['giu'] for r in v)}/{len(v)} | {sp([r['leu_min'] for r in v])} | {sp([r['dem_s'] for r in v])} | {sp(kill)} | {sp([100*r['mat_mau']/r['mau'] for r in v])} | {sp([r['guc'] for r in v])} | {v[0]['dps']} | {sp([r.get('beast_dmg',0)/1000 for r in v])} |")
H = "| n | giữ | lều min % | đêm (s) | hạ trùm (s) | máu mất % | gục | dps | cự thú (nghìn máu) |"
w = sys.argv[1]
if w == "1":
    rows = load("viec1.jsonl"); print("| ngày | build | cách | lửa " + H)
    night(rows, lambda x: (x["meta"]["ngay"], x["meta"]["kind"], x["meta"]["cach"], "cũ" if "lua=cu" in x["meta"]["extra"] else "nay"))
elif w == "3d":
    rows = load("viec3_dem.jsonl"); print("| ngày | build | vk | bậc (cấp) " + H)
    night(rows, lambda x: (x["meta"]["ngay"], x["meta"]["kind"], x["meta"]["vk"], x["meta"]["lv"]))
elif w == "5":
    rows = load("viec5.jsonl"); print("| ngày | build | thú | sườn " + H)
    night(rows, lambda x: (x["meta"]["ngay"], x["meta"]["kind"], x["meta"]["thu"], x["meta"]["heat"]))
elif w == "2":
    rows = load("viec2.jsonl"); print("| ngày | nhánh " + H)
    night(rows, lambda x: (x["meta"]["ngay"], x["meta"]["arm"]))
    for d in (21, 23):
        for s in (1,2,3,4,5):
            r = {x["meta"]["arm"]: x["rows"][0]["leu_min"] for x in rows if x["meta"]["ngay"] == d and x["rows"][0]["seed"] == s}
            print(d, s, r)
elif w == "3s":
    D = {}
    for x in load("viec3_san.jsonl") + [y for y in load("viec4.jsonl") if "var" in y["meta"]]:
        for r in x["rows"]:
            D.setdefault((x["meta"]["vk"], x["meta"]["var"], x["meta"]["lv"], r["bt"], r["sc"]), []).append(r["tong"] / r["giay"])
    M = {k: st.mean(v) for k, v in D.items()}
    for vk in ("sling", "bow", "blow", "spear"):
        cols = sorted({(k[1], k[2]) for k in M if k[0] == vk}, key=lambda c: (c[1], c[0]))
        for bt in ("tran", "ban5"):
            print(f"\n{vk} {bt}\n| tình huống | " + " | ".join(f"{v} {l}" for v, l in cols) + " |")
            for sc in ("don", "trum", "nhom5", "nhom20", "bay50"):
                print(f"| {sc} | " + " | ".join(f"{M.get((vk, v, l, bt, sc), float('nan')):.0f}" for v, l in cols) + " |")
elif w == "4":
    print("| ngày | build | con | hệ số | cách | n | hạ | giây hạ | máu mất % | máu thấp % | gục | máu quái | dps |")
    for x in [y for y in load("viec4.jsonl") if "con" in y["meta"]]:
        g = C.defaultdict(list)
        for r in x["rows"]: g[(r["hs"], r["cach"])].append(r)
        m = x["meta"]
        for (h, c), v in sorted(g.items()):
            print(f"| {m['ngay']} | {m['kind']} | {m['con']} | {h} | {c} | {len(v)} | {sum(r['ha'] for r in v)}/{len(v)} | {sp([r['ttk'] for r in v],1)} | {sp([r['mat_pct'] for r in v])} | {sp([r['mau_thap'] for r in v])} | {sum(r['guc'] for r in v)}/{len(v)} | {v[0]['mau_quai']} | {v[0]['dps']} |")
