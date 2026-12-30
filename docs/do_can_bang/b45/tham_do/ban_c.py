"""ban_c.py: kiểu C, cấp bàn chế tạo và lực vào đêm. Chạy: cd plan7; python3 tham_do/ban_c.py"""
import sys,os; sys.path.insert(0,"xac_nhan"); import tong
def ds(fm,s): return {d["ngay"]:d for t in(1,16,31) if os.path.exists(p:=fm.format(s,t)) for d in tong.doc_log(p,"x")["ng"]}
print("nhom,chuoi,ket_ngay_40,ban_25,ban_28,ban_31,luc_25,luc_28,luc_31,dem_thua_31_39,dem_vao_voi_lang_lanh_31_39")
for g,fm in(("N1","xac_nhan/log/xay-C_{}-d{}.log"),*[(g,f"tham_do/log/chuoi-{g}-C_{{}}-d{{}}.log") for g in("N2","N3","N4")]):
    for s in(43,47,53):
        D=ds(fm,s)
        if 31 not in D: continue
        v=[D[n] for n in range(31,40)]
        print(g,f"C_{s}",int(D[40]["kq"].count("0")>5),*[D[n]["lang"][2:3] for n in(25,28,31)],*[round(D[n]["luc0"]) for n in(25,28,31)],sum(d["kq"]=="0" for d in v),sum(d["hong0"]==0 for d in v),sep=",")
