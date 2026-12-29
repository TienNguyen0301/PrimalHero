# Tìm chỗ đặt rặng cho từng khung: thử ngẫu nhiên (hạt giống cố định), chấm theo quãng phải đi vòng. Dùng: python3 xep_rang.py layouts.json ra.json
# Khung B biến thể 1 chọn tay từ danh sách ứng viên. Kết quả cuối nằm trong game/data/layouts.json và do test_b43_tuyen kiểm.
import json,sys,math,random,numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra
from multiprocessing import Pool
L=json.load(open(sys.argv[1])); X0,Z0,NX,NZ=-30,-30,76,61
gx,gz=np.meshgrid(np.arange(NX)+X0,np.arange(NZ)+Z0,indexing='ij')
def cell(p): return int(np.clip(round(p[0])-X0,0,NX-1))*NZ+int(np.clip(round(p[1])-Z0,0,NZ-1))
def graph(bl):
    free=~bl; r=[];c=[];w=[]
    ids=np.arange(NX*NZ).reshape(NX,NZ)
    for dx,dz in((1,0),(0,1),(1,1),(1,-1)):
        a=slice(0,NX-dx); b=slice(dx,NX); 
        if dz==0: za,zb=slice(0,NZ),slice(0,NZ)
        elif dz==1: za,zb=slice(0,NZ-1),slice(1,NZ)
        else: za,zb=slice(1,NZ),slice(0,NZ-1)
        ok=free[a,za]&free[b,zb]
        if dx and dz: ok&=free[a,zb]&free[b,za]
        r.append(ids[a,za][ok]);c.append(ids[b,zb][ok]);w.append(np.full(ok.sum(),math.hypot(dx,dz)))
    return coo_matrix((np.concatenate(w),(np.concatenate(r),np.concatenate(c))),shape=(NX*NZ,)*2).tocsr()
def pts(l,step=1.5):
    o=[];left=0
    for (a,b) in zip(l,l[1:]):
        n=math.dist(a,b);t=left
        while t<=n: o.append((a[0]+(b[0]-a[0])*t/n,a[1]+(b[1]-a[1])*t/n));t+=step
        left=t-n
    return o
def run(k):
    f,v=k; F=L['frames'][f]; V=F['var'][v]; rnd=random.Random(f+v)
    no=[(c,4.3) for c in F['clusters']+[V['lead']]]+[(V['goal'],3.2),(V['cage'],3.2),(F['nest'],3.0)]+[(q[1:],2.3) for q in F['nodes']]
    src=[(34,28),(34,-28),V['goal']]+[q[1:] for q in F['nodes']]
    sc=[cell(p) for p in src]
    D0=dijkstra(graph(np.zeros((NX,NZ),bool)),directed=False,indices=sc)[:,sc]
    best=[]
    for _ in range(1500):
        a=(rnd.uniform(-26,24),rnd.uniform(-26,26)); t=rnd.uniform(0,2*math.pi); l1=rnd.choice([9,10.5]); b=(a[0]+l1*math.cos(t),a[1]+l1*math.sin(t)); t2=t+rnd.choice([0,.35,-.35,.7,-.7,1.1,-1.1]); l2=10.5; c=(b[0]+l2*math.cos(t2),b[1]+l2*math.sin(t2))
        P=pts([a,b,c])
        if any(p[0]<-29 or p[0]>27 or abs(p[1])>28.5 for p in P): continue
        if any(math.dist(p,q)<r for p in P for q,r in no): continue
        bl=np.zeros((NX,NZ),bool)
        for p in pts([a,b,c],.5): bl|=(gx-p[0])**2+(gz-p[1])**2<0.95
        D=dijkstra(graph(bl),directed=False,indices=sc)[:,sc]; E=np.where(np.isfinite(D),D,D0+30)-D0
        s=min(E.max(),16)+1.5*min(E[0,2],10)+1.5*min(E[1,2],10)+40*(E>2).mean(); best.append((s,E.max(),E[0,2],E[1,2],(E>2).sum()//2,[tuple(round(x*2)/2 for x in q) for q in(a,b,c)]))
    best.sort(key=lambda x:-x[0]); return k,best[:40],len(best)
if __name__=='__main__':
    ks=[(f,v) for f in 'ABCF' for v in '12']
    R=dict((k,b) for k,b,n in Pool(3).imap(run,ks))
    for f in 'ABCF':
        c=max(((x[0]+y[0],x,y) for x in R[f,'1'] for y in R[f,'2'] if math.dist(x[5][1],y[5][1])>11),default=None) or (0,R[f,'1'][0],R[f,'2'][0])
        for v,x in zip('12',c[1:]): print(f+v,[round(float(q),1) for q in x[:5]],x[5]); L['frames'][f]['var'][v]['ridges']=[["wood",[list(x[5][0]),list(x[5][1])]],["stone",[list(x[5][1]),list(x[5][2])]]]
    json.dump(L,open(sys.argv[2],'w'))
