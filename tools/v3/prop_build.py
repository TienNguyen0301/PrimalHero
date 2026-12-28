# Dung vat the V3: blender -b -P tools/v3/prop_build.py -- --set=dot1 [--only=palm_tree,bush] [--shots=thu_muc] [--out=none] [--poses=Idle:0.5,Run:0.25]
#   --set=X -> nap tools/v3/props_X.py. Nen chay qua tools/v3/prop_run.sh (gioi han so tien trinh, ghep anh so concept)
import sys, os, importlib, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import prop_lib as L
A = dict(a[2:].split("=", 1) for a in sys.argv if a.startswith("--") and "=" in a)
M = importlib.import_module("props_" + A.get("set", "dot1"))
for n in (A["only"].split(",") if "only" in A else M.ALL):
    t = time.time()
    p = M.ALL[n]()
    p.build()
    if A.get("save"):  # luu canh (ban sanh) de chup rieng
        p.save(A["save"])
    if A.get("shots"):
        p.shots(A["shots"], **({"poses": A["poses"]} if "poses" in A else {}))
    if A.get("out") != "none":
        p.export(os.path.join(L.ROOT, getattr(M, "DIRS", {}).get(n) or getattr(M, "DIR", "assets/props_v3"), n + ".glb"))
    print("XONG %s %.0fs" % (n, time.time() - t), flush=True)
