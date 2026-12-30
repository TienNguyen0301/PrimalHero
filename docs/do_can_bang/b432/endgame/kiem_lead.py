import csv,collections,random,statistics as st,sys
R=list(csv.DictReader(open(sys.argv[1]))); random.seed(1)
D=collections.defaultdict(list)
for r in R: D[r['phuong_an']].append((r['ban_luu'],int(r['rng']),int(r['thua']),int(r['chuoi']),int(r['dem'])))
def loss(v): return sum(x[2] for x in v)/sum(x[4] for x in v)
def perm(a,b,n=20000):  # hoán vị cả LƯỢT trong từng bản lưu, một phía: b thua ít hơn a
    obs=st.mean(x[2] for x in a)-st.mean(x[2] for x in b); s=collections.defaultdict(list)
    for x in a: s[x[0]].append((x[2],0))
    for x in b: s[x[0]].append((x[2],1))
    na,nb=len(a),len(b); c=0
    for _ in range(n):
        ta=tb=0
        for k,v in s.items():
            l=[q[1] for q in v]; random.shuffle(l)
            for (t,_),g in zip(v,l):
                if g: tb+=t
                else: ta+=t
        c+= ta/na-tb/nb >= obs-1e-9
    return c/n
for k,v in D.items(): print(f"{k:8} lượt {len(v):2} đêm {sum(x[4] for x in v)} thắng {100-100*loss(v):.0f}% chuỗi max {max(x[3] for x in v)}  seed12 {100-100*loss([x for x in v if x[1]<3]):.0f}%"+(f" seed34 {100-100*loss([x for x in v if x[1]>2]):.0f}%" if any(x[1]>2 for x in v) else ""))
P=D['P0']
print('-- p một phía so với P0 (hoán vị theo lượt, phân tầng theo bản lưu)')
for k,v in D.items():
    if k in('P0','G0'): continue
    print(k,'vs P0 16 lượt p=%.3f'%perm(P,v),'| cùng seed 1-2 p=%.3f'%perm([x for x in P if x[1]<3],[x for x in v if x[1]<3]),end='')
    w=[x for x in v if x[1]>2]; print(' | seed 3-4 p=%.3f'%perm([x for x in P if x[1]>2],w) if w else '')
for b in ['A_23','B_7','C_23','D_7']:
    print(b,{k:'%d/%d'%(sum(x[2] for x in v if x[0]==b),sum(x[4] for x in v if x[0]==b)) for k,v in D.items()})
