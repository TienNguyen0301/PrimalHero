import sys,json,re,os,statistics as st
sys.path.insert(0,"xac_nhan"); import tong
def ds(p):
    r=[]
    for f in p:
        if os.path.exists(f): r.append(tong.doc_log(f,"x"))
    return r
def gop(L): return [d for r in L for d in r["ng"]]
print("khoá NGAY:",list(gop(ds(["tham_do/log/chuoi-N2-C_53-d31.log"]))[0]))
def wr(D): 
    k="".join(d.get("kq","") for d in D); return "%d/%d (%.1f%%)"%(k.count("1"),len(k),100*k.count("1")/max(1,len(k)))
for g,fm in(("N1","xac_nhan/log/xay-{}_{}-d{}.log"),("N2","tham_do/log/chuoi-N2-{}_{}-d{}.log")):
    A={}
    for k in "ABCD":
        for s in(43,47,53): A[k,s]=ds([fm.format(k,s,t) for t in(1,16,31,46)])
    al=[d for v in A.values() for d in gop(v) if d["ngay"]<=30]; print(g,"ngày 1-30 tất cả",wr(al))
    for k in "ABCD": print("  ",k,"1-30",wr([d for s in(43,47,53) for d in gop(A[k,s]) if d["ngay"]<=30]),"31-45",wr([d for s in(43,47,53) for d in gop(A[k,s]) if 30<d["ngay"]<=45]),"46-55",wr([d for s in(43,47,53) for d in gop(A[k,s]) if d["ngay"]>45]))
    for (k,s),v in A.items():
        D={d["ngay"]:d for d in gop(v)}
        print("  ",k,s,{n:(round(D[n]["luc"]),D[n].get("kq")) for n in(25,31,35,39,40) if n in D})
for f in["tham_do/log/chuoi-N2-C_53-d31.log","xac_nhan/log/xay-C_53-d31.log"]:
    print(f); 
    for d in ds([f])[0]["ng"][-11:]: print("  ",json.dumps(d,ensure_ascii=False)[:420])
