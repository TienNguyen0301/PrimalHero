# Ba hướng làng: mỗi ngày thu vật liệu X, dân = min(người)*haul*4.5; đổ tiền theo thứ tự; so tổng vật liệu không-kinh-tế tích luỹ
M=[1,2,4,7,11]; B=dict(home=50,lumber=40,quarry=45); H=[3,4,5,6,7]
def sim(target,haul,hunt=lambda d:75 if d<14 else 85 if d<26 else 100):
    lv=dict(home=0,lumber=0,quarry=0); inv=0;eco=0;res={}
    for d in range(6,46):
        ppl=lv['home'];jobs=[j for j in('lumber','quarry') if lv[j]]
        day=hunt(d)+sum(haul[lv[jobs[i%len(jobs)]]-1]*4.5 for i in range(ppl)) if jobs else hunt(d)
        cap=4 if d<14 else 5
        q=[j for j in('home','lumber','quarry') if lv[j]<min(target[j],cap)]
        bud=day
        global save
        save+=bud
        for j in sorted(q,key=lambda j:B[j]*M[lv[j]]):
            c=B[j]*M[lv[j]]
            if save>=c: save-=c;lv[j]+=1;eco+=c
        if not [j for j in lv if lv[j]<min(target[j],cap)]: inv+=save;save=0
        if d in(13,25,40,45):res[d]=round(inv)
    return res,eco
for nm,h in(('haul nay',[3,4,5,6,7]),('haul 3,5,7,9,11',[3,5,7,9,11])):
    for t in((0,0,0),(2,1,0),(2,2,2),(3,3,3),(4,4,4),(5,5,5)):
        save=0; print(nm,t,sim(dict(zip(('home','lumber','quarry'),t)),h))
