# kt.py <cây> : gom dòng KT của các lượt bot thành bảng theo mốc ngày
import glob, json, re, sys, statistics as st, collections
S="$SCRATCH/log/chain"; tree=sys.argv[1]
runs=collections.defaultdict(dict)
for f in glob.glob(f"{S}/{tree}_*_v*.log"):
    who,seed,v=re.match(rf".*/{tree}_(\w+?)_(\d+)_v(\d)\.log",f).groups()
    prev={}
    for line in open(f,encoding="utf-8",errors="replace"):
        if line.startswith("KT "):
            r=json.loads(line[3:]); runs[(who,int(seed))][r["ngay"]]=r|{"v":int(v)}
def med(x): x=list(x); return st.median(x) if x else None
def span(x): x=list(x); return "–" if not x else (f"{min(x):.0f}" if min(x)==max(x) else f"{min(x):.0f}–{max(x):.0f}")
DAYS=[int(a) for a in sys.argv[2].split(",")] if len(sys.argv)>2 else [5,13,14,20,25,26,34,39,40,45]
for who in ["thuong","nhat","lo"]:
    rs=[v for k,v in runs.items() if k[0]==who]
    if not rs: continue
    print(f"## {who} ({len(rs)} lượt)")
    print("ngày | n | Vỏ Sò còn | gỗ/đá còn | Lõi | cấp đồ (hat,body,boots,neck) | tổng cấp vk | đồ rùa | công trình (bench,tower,fence,pen,home,forge) | lực chiến")
    for d in DAYS:
        rows=[r[d] for r in rs if d in r]
        if not rows: print(d,"| 0"); continue
        g=lambda k: span(x[k] for x in rows)
        print(d,"|",len(rows),"|",g("gold"),"|",g("go")+"/"+g("da"),"|",g("core"),"|",",".join(span(x["do"].get(s,0) for x in rows) for s in ["hat","body","boots","neck"]),"|",span(sum(x["vk"].values()) for x in rows),"|",span(len(x["rua"]) for x in rows)+" món, cấp "+span(sum(x["rua"].values()) for x in rows),"|",",".join(span(x["lang"].get(b,0) for x in rows) for b in ["bench","tower","fence","pen","home","forge"]),"|",g("luc"))
