import random
ROUTE=[3,7,8,10,11,12,15,16,17,18,20,21,22,23,24,27,28,29,30,31,32,34,35,36,37,38,39]
CYCLE=[('D','R'),('D','V'),('R','A'),('D','A'),('D','V'),('R','V')]
BAN={1,2,4,5,6,9,13,14,19,25,26,33,40,41,42,43,44,45}
def plan(days,start=0):
    out={};v=0
    for i,d in enumerate(days):
        a,b=CYCLE[(i+start)%6]
        if 'V' in (a,b):
            k='G' if v%2==0 else 'S'; v+=1; a=k if a=='V' else a; b=k if b=='V' else b
        out[d]=(a,b)
    return out
P={3:('R','G')}  # ngay 3: chua co chuong, chua co dau
P.update(plan([d for d in ROUTE if d>3]))
assert not set(P)&BAN
ds=sorted(P)
for d in ds: assert P[d][0]!=P[d][1] and not (P[d][0] in 'GS' and P[d][1] in 'GS')
for t in 'DRAGS':
    run=best=0
    for d in ds:
        run=run+1 if t in P[d] else 0; best=max(best,run)
    print(t,'ngay',sum(t in P[d] for d in ds),'chuoi max',best)
for d in ds: print(d,P[d],end='; ')
print()
# 14 thu: (ngay som nhat co dau, gia dinh chuong <=3 va du co)
AV=[7,7,7,7,7,10,14,14,20,26,34,34,41,41]
def sim(p,q,extra=(41,42),n=20000,maxday=45,post=False):
    r=random.Random(1);tot=0;full=[]
    for _ in range(n):
        got=0;day=None
        days=[(d,p) for d in ds if 'D' in P[d]]+[(d,1.0) for d in extra]
        for d,pp in days:
            if got<sum(a<=d for a in AV) and r.random()<pp and r.random()<q: got+=1
        tot+=got
        if post:
            d=45;i=0
            while got<14 and d<200:
                d+=1
                if 'D' in CYCLE[i%6] and r.random()<p and r.random()<q: got+=1
                i+=1
            full.append(d)
    return (tot/n, sorted(full)[n//2] if post else None)
print('ngay dau truoc 46:',sum('D' in P[d] for d in ds)+2)
for p in (1,.75,.5,.25):
    print(p,['%.1f'%sim(p,q)[0] for q in (.9,.7)],'ngay du 14 (trung vi, q=.9)',sim(p,.9,post=True)[1])
print('--- offset')
for s in range(6):
    Q={3:('R','G')};Q.update(plan([d for d in ROUTE if d>3],s))
    mx={}
    for t in 'DRAGS':
        run=best=0
        for d in sorted(Q):
            run=run+1 if t in Q[d] else 0; best=max(best,run)
        mx[t]=best
    print(s,'D=%d'%sum('D' in v for v in Q.values()),'ngay7=',Q[7],mx)
