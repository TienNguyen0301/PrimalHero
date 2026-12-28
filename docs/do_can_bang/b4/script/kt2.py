import glob, json, re, sys, collections, statistics as st
S="$SCRATCH/log/chain"; tree=sys.argv[1]
runs=collections.defaultdict(list)
for f in sorted(glob.glob(f"{S}/{tree}_*_v*.log")):
    who,seed,v=re.match(rf".*/{tree}_(\w+?)_(\d+)_v(\d)\.log",f).groups()
    rows=[json.loads(l[3:]) for l in open(f,encoding="utf-8",errors="replace") if l.startswith("KT ")]
    runs[(who,int(seed))].append((int(v),rows))
G={1:(1,5),2:(6,13),3:(14,25),4:(26,40),5:(41,45)}
inc=collections.defaultdict(list); sp=collections.defaultdict(lambda:collections.defaultdict(float)); tiers=collections.defaultdict(list); wt=collections.defaultdict(list)
for k,parts in runs.items():
    first={}
    for v,rows in sorted(parts):
        for a,b in zip(rows,rows[1:]):
            d=b["gold"]-a["gold"]; ds={g:b["tieu"].get(g,0)-a["tieu"].get(g,0) for g in b["tieu"]}
            r=b["vung"]; inc[(k,r)].append((d+sum(ds.values()), b["ngay"]-a["ngay"]))
        if rows:
            for g,x in rows[-1]["tieu"].items(): sp[(k[0],v)][g]+=x
        for r in rows:
            m=min(r["do"].get(s,0) for s in ["hat","body","boots","neck"])
            for t in range(1,9):
                if m>=t*10 and t not in first: first[t]=r["ngay"]
    for t,d in first.items(): tiers[(k[0],t)].append(d)
def span(x): return "–" if not x else (f"{min(x):.0f}" if min(x)==max(x) else f"{min(x):.0f}–{max(x):.0f}")
print("Vỏ Sò kiếm mỗi ngày (bot, không dùng cửa hàng/rương):")
for who in ["thuong","nhat","lo"]:
    o=[]
    for r in range(1,6):
        vals=[sum(a for a,_ in inc[(k,r)])/max(1,sum(b for _,b in inc[(k,r)])) for k in runs if k[0]==who and inc[(k,r)]]
        o.append(f"v{r} {span(vals)}")
    print(" ",who," | ".join(o))
print("Tỷ lệ Vỏ Sò tiêu theo nhóm (vũ khí/trang bị/đồ rùa/thú), cộng cả campaign:")
for who in ["thuong","nhat","lo"]:
    t=collections.defaultdict(float)
    for (w,v),x in sp.items():
        if w==who:
            for g,y in x.items(): t[g]+=y
    n=sum(1 for k in runs if k[0]==who); tot=sum(t.values())
    print(" ",who,"tổng/lượt %d:"%(tot/n),", ".join("%s %d%%"%(g,round(100*y/tot)) for g,y in t.items()))
print("Ngày đầu tiên cả 4 ô đạt hết bậc t (cấp 10t):")
for who in ["thuong","nhat","lo"]:
    print(" ",who,", ".join(f"b{t}: {span(tiers[(who,t)])} ({len(tiers[(who,t)])}/{sum(1 for k in runs if k[0]==who)})" for t in range(1,9) if tiers[(who,t)]))
