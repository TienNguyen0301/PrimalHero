import sys,glob,os
from PIL import Image, ImageChops
a,b=sys.argv[1:3]; n=0; bad=[]
for f in sorted(glob.glob(a+'/*.png')):
    x=Image.open(f).convert('RGB'); y=Image.open(b+'/'+os.path.basename(f)).convert('RGB'); d=ImageChops.difference(x,y).convert('L'); h=d.histogram(); k=sum(h[1:]); n+=1
    if k: bad.append((os.path.basename(f),k,max(i for i in range(256) if h[i])))
print(f"{a} so {b}: {n} ảnh, {len(bad)} ảnh khác", bad[:12])
