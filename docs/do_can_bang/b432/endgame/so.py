import json,sys
BO={'may','luc0','hong0','hong1','sua_g','sua_d','luc1','chi_g','chi_d'}
def doc(p): return [{k:v for k,v in json.loads(l[5:]).items() if k not in BO} for l in open(p) if l.startswith('NGAY ')]
a,b=doc(sys.argv[1]),doc(sys.argv[2])
print(sys.argv[1],sys.argv[2],len(a),len(b),'GIONG' if a==b else 'KHAC')
for x,y in zip(a,b):
    d={k:(x.get(k),y.get(k)) for k in set(x)|set(y) if x.get(k)!=y.get(k)}
    if d: print(x['ngay'],d)
