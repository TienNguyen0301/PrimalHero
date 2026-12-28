import json,zipfile,hashlib
st=[]
for l in open('noi_dung.txt',encoding='utf8'):
    if not l.strip(): continue
    d=len(l)-len(l.lstrip('\t')); n=[l.strip(),[]]
    if d: st[d-1][1].append(n)
    st=st[:d]+[n]
root=st[0]
count=lambda n:1+sum(map(count,n[1]))
pick={'2.':2,'5.':1,'3.':0}
B=root[1][1:]
def cut(b):
    k=[]
    if b[0][0:2]=='2.':
        for v in b[1]:
            w=[c for c in v[1] if c[0]=='Thắng thì mở']
            k.append([v[0],[[c[0],[]] for c in w[0][1][:1]] if w else []])
    elif b[0].startswith('5.'): k=[[c[0],[]] for c in b[1][1][1]]+[['Cấp bộ lạc 11–50 💡',[]]]
    elif b[0].startswith('11.'): k=[[c[0],[]] for c in b[1]]
    elif b[0].startswith('7.'): k=[[c[0],[]] for c in b[1][:4]]
    else: k=[[c[0],[]] for c in b[1][:2 if b[0].split('.')[0] in ('1','4','8','10') else 3]]
    return [b[0],k]
short=[root[0],[cut(b) for b in B]]
print('tổng quan',count(short),'chi tiết',count(root)); assert count(short)<=60
def topic(n,p,cls=None,fold=9,d=0):
    t={'id':hashlib.md5(p.encode()).hexdigest()[:26],'class':'topic','title':n[0]}
    if cls: t['structureClass']=cls
    if n[1]:
        t['children']={'attached':[topic(c,p+'/%d'%i,None,fold,d+1) for i,c in enumerate(n[1])]}
        if d>=fold: t['branch']='folded'
    return t
def sheet(n,name,fold): return {'id':hashlib.md5(name.encode()).hexdigest()[:26],'class':'sheet','title':name,'rootTopic':topic(n,name,'org.xmind.ui.map.unbalanced',fold)}
def z(fn,files):
    with zipfile.ZipFile(fn,'w',zipfile.ZIP_DEFLATED) as f:
        for k,v in files.items(): f.writestr(k,json.dumps(v,ensure_ascii=False))
z('lo_trinh_lung_rua.xmind',{'content.json':[sheet(short,'Tổng quan',9),sheet(root,'Chi tiết',2)],'metadata.json':{'creator':{'name':'xmind','version':'1.0'}},'manifest.json':{'file-entries':{'content.json':{},'metadata.json':{}}}})
def g(n): 
    r={'data':{'text':n[0]}}
    if n[1]: r['children']=[g(c) for c in n[1]]
    return r
z('lo_trinh_lung_rua.gmind',{'content.json':{'relLines':[],'root':g(root),'style':{'theme':{'colorTheme':'colorful-1','structTheme':'mind-hayfork-rounded'}},'floatRoots':[]}})
