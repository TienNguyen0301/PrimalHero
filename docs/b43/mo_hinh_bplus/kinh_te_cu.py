import json
D='game/data/'
T=json.load(open(D+'turtle.json')); N=json.load(open(D+'nights.json')); tab=T['tables']
EN=json.load(open(D+'enemies.json'))['items']
src=[T['days'][1],T['danger'],T['days'][2],T['days'][3],T['days'][4]]
LENS=[5,8,12,15,5]; SAVED={1:4,2:4,3:6,4:8}
def nodes(o): return [z for z in o['nodes'] if z[0] in('wood','stone')]
def ln(nd,m): return sum(int(float(z[3])*m+0.5) for z in nd)
def more(m): return 24*int(2*m+0.5)
def esum(cl,k): return sum(tab[e].get(k,0) for c in cl for e in c)
def days():
    d=0
    for r,L in enumerate(LENS,1):
        for c in range(1,L+1):
            d+=1; yield d,r,c,L
def route_day(d,r,c,L):
    if r==1: return d==3
    if r==5: return False
    return c>1 and c<L and c!=SAVED[r]
def defs(d,r,c,L):
    if r==1:
        s=T['days'][d-1]; S=(ln(nodes(s),1)+ (more(1) if any(z[0]=='stone' for z in s['nodes']) else 0), [x['enemies'] for x in s['clusters']])
        if d!=3: return S,None
        g=T['danger']; m=g['mult']; return S,(ln(nodes(g),m)+more(m),[x['enemies'] for x in g['clusters']])
    C=T['cave'] if r==2 else T['lands'][str(r)]; q=C['days'][min(c,len(C['days']))-1]
    base=src[q['base']]; kinds=q['kinds']
    scl=[list(kinds[i%len(kinds)]) for i in range(len(base['clusters']))]
    sl=ln(nodes(base),C['mult']); S=(sl+more(C['mult']),scl)
    dbase=src[(q['base']+2)%3]; extra=C.get('extra',[["crystal_beetle","cave_bat"],["cave_bat","cave_bat"]])
    dcl=[list(kinds[i%len(kinds)])+extra[i%2] for i in range(len(dbase['clusters']))]
    hp=lambda cl: sum(EN[e]['hp'] for c in cl for e in c)
    fill=C.get('fill',["cave_bat","crystal_beetle"]); i=0
    while hp(dcl)<hp(scl)*1.35 and i<24:
        min(dcl,key=len).append(fill[i%len(fill)]); i+=1
    md=sl*1.5/sum(z[3] for z in nodes(dbase))
    return S,(ln(nodes(dbase),md)+more(md),dcl)
def gear_e(d):
    p3=min(max(0.02*d-0.02,0),0.2); p2=min(max(0.10+0.07*d,0),0.6); return 1+max(p2-p3,0)+2*p3
GATE={5:2,9:3,13:4,19:5,25:6,33:8,40:10}
BOSS={5:'stonehorn_night',13:'thach_night',25:'gum_night',40:'hoa_gam_night',45:'hoa_gam_last'}
RESC={4,9,19,31,33}
RESC={4,9,19,33}
def nightgold(d,r,c,L):
    if d in BOSS:
        if r==1: q=N['nights'][4]
        elif r==2: q=N['cave'][7]
        elif r==5: q=N['lands']['5'][-1]
        else: q=N['lands'][str(r)][-1]
    elif r==1: q=N['nights'][d-1]
    elif r==2: q=N['cave'][min(c,7)-1]
    else: q=N['lands'][str(r)][min(c,len(N['lands'][str(r)]))-1]
    return sum(tab.get(g['kind'],{}).get('gold',0)*g['n'] for g in q)
TRAILFLAG=sorted([1,1,1,6,6,10,14,14,20,26,34,34,41,41])  # ngay som nhat co the san tung con
def sim(p,f=0.25,succ=1.0):
    acc=dict(wood_av=0,got=0,gold=0,core=0,gear=0,xp=0,chest=0); tamed=0; out={}; chestlost=0; safe_trail=0; tl=[]
    for d,r,c,L in days():
        S,G=defs(d,r,c,L); rd=route_day(d,r,c,L)
        trail = p in('D','Ds') and d>=7 and tamed<14 and TRAILFLAG[tamed]<=d and (rd or d in(41,42))
        if not rd: route='S'
        elif p in('A','B'): route='G'
        elif p=='C': route='S'
        elif p=='D': route='S' if trail else 'G'
        else: route='S'
        av,cl=S if route=='S' else G
        chest= route=='G'
        if trail: tamed+=1; safe_trail+=rd; tl.append(d)
        acc['got']+=f*av+esum(cl,'wood')+esum(cl,'stone')+(24 if chest else 0)
        acc['wood_av']+=av
        kills=40  # HYPOTHESIS quai theo toan
        acc['gold']+= esum(cl,'gold')+ (20 if chest else 0) + nightgold(d,r,c,L) + 15+3*d + 16+22 + 18.75 + (10 if d>=2 and d not in RESC else 0)+ (55/7)
        acc['xp']+=esum(cl,'xp')+(40 if d>=2 and d not in RESC else 0)
        acc['core']+= GATE.get(d,0) + (1 if d>=2 and d not in RESC else 0) + (1 if chest else 0) + (1 if d in(5,13,25) else (2 if d in(40,45) else 0)) + (1 if d in RESC else 0)
        acc['core']+= (1 if d in(8,14,22,28) else 0)  # ban che tao cap 2-5 (gia dinh ngay, log bot: cap 5 ngay 24-32)
        rolls=(1 if d>=2 and d not in RESC else 0)+(1 if chest else 0)+(1 if d>=9 else 0)+40*0.02+(2 if d in BOSS else 0)+(1 if d in RESC else 0)
        acc['gear']+=rolls*gear_e(d)
        if d in(13,25,33,40,45): out[d]={k:round(v) for k,v in acc.items() if k!='chest'}
    return out,tl
for p in 'ABCD' :
    o,tl=sim(p); print(p, o, tl)
o,tl=sim('Ds'); print('D-strict',o,tl)
for f in (0,0.25,0.5):
    a,_=sim('A',f); c,_=sim('D',f); print('f',f,{d:a[d]['got']-c[d]['got'] for d in a})
print('per route day')
for d,r,c,L in days():
    if route_day(d,r,c,L):
        S,G=defs(d,r,c,L)
        print(d,r,'av',S[0],G[0],'clusterWS',esum(S[1],'wood')+esum(S[1],'stone'),esum(G[1],'wood')+esum(G[1],'stone'),'gold',esum(S[1],'gold'),esum(G[1],'gold'),'xp',esum(S[1],'xp'),esum(G[1],'xp'),'foe',sum(map(len,S[1])),sum(map(len,G[1])))
print('--- ngay dat moc Loi cho 3 vu khi')
def cum(p):
    r={}
    import copy
    for stop in range(1,46):
        r[stop]=None
    return r
src_=open('docs/b43/mo_hinh_bplus/kinh_te_cu.py').read().split('def sim')[1].split('for p in ')[0]
exec('def sim2'+src_.replace('if d in(13,25,33,40,45):','if True:'))
for p in ['A','D','C']:
    o,_=sim2(p); 
    print(p,{need:next((d for d in o if o[d]['core']>=need),None) for need in (27,42,60,84,114)})
import random
n=0
for d in range(1,46): pass
