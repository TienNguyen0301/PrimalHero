import json,glob,math,statistics as st
B=json.load(open('../../g_ui/game/data/buildings.json')); I=B['items']; M=B['mult']
def gia(lv,id,k): return {m:math.ceil(v*M[lv-1]*k) for m,v in I[id]['cost'].items()}
print("== giá sửa toàn làng theo bản lưu dựng (gỗ/đá): P0 | P1b | P3 (trần 150/110) | bàn+lò rèn")
for d in (16,31,46):
    o={'P0':[], 'P1b':[], 'P3':[], 'ban':[]}
    for p in sorted(glob.glob(f'ck/*_d{d}.json')):
        s=json.load(open(p))['s']['rua']['build']
        for ten,k in (('P0',.25),('P1b',.10)):
            t={'wood':0,'stone':0}
            for id,q in s.items():
                if q['lv']>0:
                    for m,v in gia(int(q['lv']),id,k).items(): t[m]+=v
            o[ten].append((t['wood'],t['stone']))
        o['P3'].append((min(o['P0'][-1][0],150),min(o['P0'][-1][1],110)))
    print(d, ' | '.join(f"{n} {st.mean(a for a,b in v):.0f}/{st.mean(b for a,b in v):.0f}" for n,v in o.items() if v), 'n=',len(o['P0']))
T=D=0
for k in "ABCD":
    for s in (31,37):
        for tu in (1,16):
            t=open(f'log/xay-{k}_{s}-d{tu}.log').read(); ng=[json.loads(l[5:]) for l in t.split('\n') if l.startswith('NGAY ')]; tg=next(json.loads(l[5:]) for l in t.split('\n') if l.startswith('TONG '))
            for i,d in enumerate(ng):
                sau=ng[i+1]['vung'] if i+1<len(ng) else tg['vung']
                kq=d['kq']+('1' if sau>d['vung'] else ''); T+=kq.count('0'); D+=len(kq)
print(f"== ngày 1-30, P0 (8 lượt): thua {T}/{D} đêm = {100*T/D:.1f}%")
