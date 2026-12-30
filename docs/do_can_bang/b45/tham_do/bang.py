"""bang.py: bảng thăm dò chơi từ ngày 1. Chạy: cd plan7; python3 tham_do/bang.py. Đêm tính như tong.py (thêm đêm thắng trùm)."""
import sys,os,csv; sys.path.insert(0,"xac_nhan"); import tong
F={"N1":"xac_nhan/log/xay-{}_{}-d{}.log","N2":"tham_do/log/chuoi-N2-{}_{}-d{}.log","N3":"tham_do/log/chuoi-N3-{}_{}-d{}.log","N4":"tham_do/log/chuoi-N4-{}_{}-d{}.log"}
W=csv.writer(open("tham_do/bang.csv","w",newline="\n")); W.writerow("nhom chuoi toi_ngay ket thua_1_15 thua_16_30 thua_31_39 trum40 dem45 e46_55 mang_ngay luc25 luc40 thua_lien_max loi".split())
for g,fm in F.items():
    for k in("ABCD" if g in("N1","N2") else "C"):
        for s in(43,47,53):
            L=[tong.doc_log(p,"x") for t in(1,16,31,46) if os.path.exists(p:=fm.format(k,s,t))]
            D=[d for r in L for d in r["ng"]]; e=L[-1]["tg"]; kq=lambda a,b:"".join(d.get("kq","") for d in D if a<=d["ngay"]<=b)
            f=lambda a,b:"%d/%d"%(kq(a,b).count("0"),len(kq(a,b))) if kq(a,b) else "-"
            lu={d["ngay"]:round(d["luc"]) for d in D}; al=kq(1,55)
            row=[g,f"{k}_{s}",e["ngay_cuoi"]-(1 if "tới hết" in e["vi_sao"] else 0),e["vi_sao"] if "liền" in e["vi_sao"] else "",f(1,15),f(16,30),f(31,39),kq(40,40),kq(45,45),f(46,55),sum(d["kho"]==30 for d in D if d["ngay"]>30),lu.get(25,""),lu.get(40,""),max(len(x) for x in al.split("1")),sum(r["err"] or r["treo"] for r in L)]
            W.writerow(row); print(*row,sep=" | ")
