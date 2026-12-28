import json, sys, collections
rows=collections.defaultdict(list)
for f in sys.argv[1:]:
    for line in open(f,encoding="utf-8"):
        p=line.split(" ",2)
        if len(p)<3: continue
        r=json.loads(p[2])
        if r.get("loi"): continue
        rows[(r["ngay"],r["do"],r["cach"],p[0],p[1])].append(r)
def span(x): return f"{min(x)}" if min(x)==max(x) else f"{min(x)}–{max(x)}"
print("ngày build cách cây nhà | thắng | lều min % | hạ trùm | chòi+đài dps | lều | lực chiến?")
for k in sorted(rows):
    v=rows[k]
    print(*k,"|",f"{sum(r['giu'] for r in v)}/{len(v)}","|",span([r['leu_min'] for r in v]),"| mất",span([r['mat_mau'] for r in v]),"| hs",v[0]['he_so'],"dps",v[0]['dps'],"làng",v[0]['lang_choi'],v[0]['lang_dai_don'],"lều",v[0]['leu'])
