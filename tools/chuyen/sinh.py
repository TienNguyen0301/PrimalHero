#!/usr/bin/env python3
"""Sinh data/story_2..5.json và phần stops của journey.json từ khuon.py, ngay.py. Soát luôn: mọi chỗ phải đi tới được, không đè lên vách hay mỏ.
Chạy: python3 tools/chuyen/sinh.py   (từ gốc cây làm việc)"""
import json, copy, math, sys, os
from collections import deque
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from khuon import KHUON; from ngay import NGAY
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../game/data/")
CH = {2: range(8, 16), 3: range(16, 28), 4: range(28, 41), 5: range(41, 46)}
KEYS_PT = ("at", "to", "look", "out", "p", "a", "b")
def lat(x, k=None):  # lật bắc nam
    if isinstance(x, dict): return {q: lat(v, q) for q, v in x.items()}
    return x
R_ = 0.45
def seg(p, a, b):
    vx, vz = b[0]-a[0], b[1]-a[1]; l = vx*vx+vz*vz; t = 0 if l == 0 else max(0, min(1, ((p[0]-a[0])*vx+(p[1]-a[1])*vz)/l))
    return math.hypot(p[0]-a[0]-t*vx, p[1]-a[1]-t*vz)
def solids(m, d, flags=()):
    o = []
    for q in m["blocks"]:
        if flags is None and "if" in q: continue
        if q["type"] in ("cliff", "rocks"): o.append(lambda p, q=q: seg(p, q["a"], q["b"]) - q.get("t", 1.4)/2)
        elif q["type"] == "water": o.append(lambda p, q=q: max(abs(p[1]-q["a"][1])-q["w"]/2, q["a"][0]-p[0], p[0]-q["b"][0]))
        elif q["type"] == "boulder": o.append(lambda p, q=q: math.hypot(p[0]-q["p"][0], p[1]-q["p"][1]) - 1.5*q["sc"])
    for n in m["nodes"]: o.append(lambda p, n=n: math.hypot(p[0]-n[1], p[1]-n[2]) - (0.55 if n[0] == "wood" else 0.9))
    for q in d.get("props", []):
        if "mural" in q: o.append(lambda p, q=q: max(abs(p[0]-q["p"][0])-2.9*q["s"], abs(p[1]-q["p"][1])-0.5))
        elif "solid" in q: o.append(lambda p, q=q: math.hypot(p[0]-q["p"][0], p[1]-q["p"][1]) - q["solid"])
    return o
def diem(d):  # mọi chỗ hero hoặc người đi cùng phải đứng được: (tên, điểm, bán kính cho phép)
    for s in d["steps"]:
        t, i = s["type"], s["id"]
        if t in ("see", "kill"): yield i, s["at"], min(s.get("r", 3), 3.0)
        elif t == "haul": yield i+".at", s["at"], 2.0; yield i+".to", s["to"], 2.0
        elif t == "guard":
            yield i, s["at"], 3.0
            for w in s["waves"]: yield i+".w", w[2], 1.5
        elif t == "trail":
            for k, q in enumerate(s["pts"]): yield f"{i}.{k}", q, 1.0
        elif t == "escort":
            for k, q in enumerate(s["path"]): yield f"{i}.{k}", q, 0.3
        elif t == "nests":
            for k, q in enumerate(s["o"]): yield f"{i}.{k}", q, 2.0
        elif t == "lead":
            for k, q in enumerate(s["from"]): yield f"{i}.{k}", q, 1.0
            yield i+".to", s["to"], 2.0
        elif t == "fork": yield i+".a", s["a"]["at"], 2.0; yield i+".b", s["b"]["at"], 2.0
        elif t in ("flee", "cross"): yield i+".out", s["out"], 1.0
        elif t == "lure":
            for k, q in enumerate(s["from"]): yield f"{i}.{k}", q, 1.0
def soat(n, d):
    m = d["map"]; sl = solids(m, d); e = []
    def d0(p): return min(f(p) for f in sl)
    N = 0.5; seen = set(); q = deque()
    def ok(c): return -30 <= c[0]*N <= 34.5 and -29 <= c[1]*N <= 31 and d0((c[0]*N, c[1]*N)) > R_
    for st in ((34, 24), (34, 30)):
        c = (int(st[0]/N), int(st[1]/N))
        if ok(c): seen.add(c); q.append(c)
    while q:
        c = q.popleft()
        for a, b_ in ((1,0),(-1,0),(0,1),(0,-1)):
            v = (c[0]+a, c[1]+b_)
            if v not in seen and ok(v): seen.add(v); q.append(v)
    def toi(p, r): return any(math.hypot(c[0]*N-p[0], c[1]*N-p[1]) <= r+0.36 for c in seen if abs(c[0]*N-p[0]) < r+1)
    for ten, p, r in diem(d):
        if not toi(p, r): e.append(f"{ten} {p} không tới được")
        elif d0(p) < 0.2 and r < 2: e.append(f"{ten} {p} đè khối ({d0(p):.1f})")
    for k, p in m["spots"].items():
        if not toi(p, 1.5) or d0(p) < 0.6: e.append(f"spot {k} {p} ({d0(p):.1f})")
    for p in m["clusters"]:
        if d0(p) < 0.8: e.append(f"cụm {p} ({d0(p):.1f})")
    for w in m["nodes"]:
        x = min((f((w[1], w[2])) for f in solids(dict(m, nodes=[]), d)), default=9)
        if x < 0.9: e.append(f"mỏ {w[:3]} đè khối ({x:.1f})")
        if not toi(w[1:3], 1.6): e.append(f"mỏ {w[:3]} không tới được")
    s0 = solids(m, d, None)  # khối chỉ có khi lỡ một việc: đường vẽ có thể bị chặn, nhưng vẫn phải tới được mọi chỗ
    d0 = lambda p: min(f(p) for f in s0)
    for l in m["paths"]:
        for a, b_ in zip(l, l[1:]):
            k = int(math.dist(a, b_))+1
            for j in range(k+1):
                p = (a[0]+(b_[0]-a[0])*j/k, a[1]+(b_[1]-a[1])*j/k)
                if p[0] < 33 and d0(p) < 0.35: e.append(f"đường qua khối ở ({p[0]:.0f},{p[1]:.0f})"); break
    for s in d["steps"]:
        if len(s["word"].split()) > 4: e.append("chữ dài: " + s["word"])
    if len(m["blocks"]) > 20: e.append("quá 20 khối")
    return e
def sinh():
    bad = 0; J = json.load(open(G+"journey.json")); ch = J["journeys"][0]["chapters"]
    for c, ds in CH.items():
        days = {}; stops = []
        for n in ds:
            if n not in NGAY: continue
            s = copy.deepcopy(NGAY[n]); k = copy.deepcopy(KHUON[s.pop("khuon")]); s.pop("lat", None); s.pop("khoi", None)
            k["blocks"] += s.pop("them", [])
            if "sec" in s: k["halt_z"] = 14; k["end_z"] = 14
            s["map"] = k; who, pics = s.pop("buoi"); s["pics"] = {"morning": {"who": who, "pics": pics, "text": ""}}
            ic = s.pop("icons"); xong = s.pop("done"); boss = s.pop("boss", False)
            for q in s["steps"]:
                if q["type"] == "cross": pass
            for x in soat(n, s): print("ngày", n, x); bad += 1
            days[str(n)] = s
            marks = [[q["mark"], q["pic"][0]] for q in s["steps"] if "mark" in q][:2]
            view = [["%s/%s" % (q.get("k", "env"), q["m"]), [-0.9, 0.9][i % 2], [0, -0.5][i % 2], 20 * i, 0.55] for i, q in enumerate([q for q in s.get("props", []) if "m" in q][:2])]
            st = {"day": n - ds[0] + 1, "id": "ngay_%d" % n, "icons": ic, "marks": marks, "view": view, "name": s["place"], "icon": ic[0], "wait": s["steps"][0]["word"], "seek": s["steps"][-1]["word"], "done": xong}
            if boss: st["boss"] = True
            stops.append(st)
        json.dump({"version": 1, "note": "Sinh bằng tools/chuyen/sinh.py, sửa ở tools/chuyen/ngay.py và khuon.py rồi chạy lại.", "days": days}, open(G+f"story_{c}.json", "w"), ensure_ascii=False, indent=1)
        ch[c-1]["stops"] = stops
    json.dump(J, open(G+"journey.json", "w"), ensure_ascii=False, indent=1)
    print("lỗi:", bad); return bad
sys.exit(1 if sinh() else 0)
