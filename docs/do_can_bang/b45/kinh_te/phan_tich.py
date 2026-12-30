import json,glob,statistics as st,collections
def doc(p):
    t=open(p).read(); return [json.loads(l[5:]) for l in t.split('\n') if l.startswith('NGAY ')], next((json.loads(l[5:]) for l in t.split('\n') if l.startswith('TONG ')),None), t
print("== chiến dịch P0 ngày 1-45 (xay, 1c2bdc0)")
for k in "ABCD":
    for s in (31,37):
        thua=dem=0; last=None
        for tu in (1,16,31):
            try: ng,tg,t=doc(f"log/xay-{k}_{s}-d{tu}.log")
            except OSError: continue
            thua+=tg['thua_tong']; last=tg
        print(k,s,'thua',thua,'ngày cuối',last['ngay_cuoi'],'dat',last['dat'],'chuỗi',last['chuoi_thua_dai_nhat'])
print("== ca kẹt: dòng BOT DỪNG")
for p in ["log/xay-C_37-d16.log","../../log/f-b5-C11-d31.log"]:
    for l in open(p):
        if l.startswith("BOT DỪNG"): print(p, l[:600])
print("== kho (Kho cấp 1, làng hỏng hết, từ ngày 46, P0)")
for p in sorted(glob.glob('log/kho-*.log')):
    ng,tg,t=doc(p)
    hp=next((i for i,d in enumerate(ng) if d['hong_s']==0),None)
    print(p[8:-9], 'kho',ng[0]['kho'],'thu g/đ ngày 1:',ng[0]['thu_g'],ng[0]['thu_d'],'| tb',round(st.mean(d['thu_g'] for d in ng)),round(st.mean(d['thu_d'] for d in ng)),'| sửa đầu',ng[0]['sua_g_s'],ng[0]['sua_d_s'],'| hỏng theo ngày',[d['hong_s'] for d in ng],'| kq',''.join(d['kq'] for d in ng),'| lực',ng[0]['luc_s'],'->',ng[-1]['luc'])
