import concurrent.futures as cf, json, os, subprocess, sys, tempfile, statistics as st
S="$SCRATCH"; G=os.path.expanduser("~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64")
def one(j):
    ten, f, cach, seed = j
    with tempfile.TemporaryDirectory() as h:
        p=subprocess.run([G,"--headless","--fixed-fps","60","--path",S+"/sau/game","res://tests/do_dem.tscn","--","ngay=5","do=file",f"file={f}",f"cach={cach}",f"seed={seed}"],capture_output=True,text=True,timeout=420,env={**os.environ,"XDG_DATA_HOME":h})
    for l in p.stdout.splitlines():
        if l.startswith("DEM "): return ten, cach, json.loads(l[4:])
    raise RuntimeError((p.stdout+p.stderr)[-1500:])
jobs=[]
for k in ("chuan","max"):
    for ten,f in (("3 vk (B1)",f"{S}/sau/game/tests/luu_mau/ngay05_{k}.json"),("Ná+Lao (B2)",f"{S}/b2do/ngay05_{k}_b2.json"),("chỉ Ná",f"{S}/b2do/ngay05_{k}_na.json")):
        for cach in (("choi","dung") if k=="chuan" else ("choi",)):
            jobs += [((k,ten),f,cach,s) for s in (1,2,3)]
g={}
for ten,cach,r in cf.ThreadPoolExecutor(4).map(one,jobs): g.setdefault((ten[0],ten[1],cach),[]).append(r)
for key,v in g.items():
    kills=[r["ha_trum_s"] for r in v if r["ha_trum_s"]>=0]
    print(key, "thắng %d/%d"%(sum(r["giu"] for r in v),len(v)), "hạ trùm", st.median(kills) if kills else "-", "máu mất %%", round(st.median([100*r["mat_mau"]/r["mau"] for r in v])), "lều min", round(st.median([r["leu_min"] for r in v])), "gục", st.median([r["guc"] for r in v]), "dps", v[0]["dps"], "vk", v[0].get("vk"))
