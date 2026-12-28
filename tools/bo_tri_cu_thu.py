# sinh data/beasts.json: bố trí làng trên từng cự thú, toạ độ tính từ tâm sàn, đầu thú ở -Z
import json,sys
import os, sys
if not os.environ.get("SINH_THU"):  # khoá: JSON đang có mới là nguồn chuẩn, chạy thẳng sẽ ghi đè lệch
    sys.exit("Đang khoá. Xem thử: python3 tools/sinh.py bo_tri_cu_thu")
S=json.load
C,out=sys.argv[1],sys.argv[2]
L={
"mammoth":dict(name="Ma Mút Đá",short="Ma Mút",rim=[9.2,9.6],pow=2.0,hunt=.55,front=22.5,tent=[0,-6.0],fire=[0,-1.9],bell=[2.6,-3.9],npc=[-2.5,-3.7],
  plots=dict(bench=[-4.9,-3.4],store=[4.9,-3.4],tower=[-4.6,1.9],home=[4.6,1.9],quarry=[0,1.6],pen=[-4.7,5.4],lumber=[4.7,5.4],fence=[0.1,6.1]),
  gates=dict(W=[-8.6,-.7],E=[8.6,-.7],S=[0,9.0]),fence=dict(W=[[-7.2,-.7,90]],E=[[7.2,-.7,-90]],S=[[-2.5,7.9,0],[2.5,7.9,0]]),
  exit=[0,8.2],inn=[0,7.8],mid=[-2.1,.4],guard=[0,-3.2],folk=[[-2.2,0,.4],[2.2,0,.4],[-2.0,0,4.2]],cam=[18.2,42,.72],deco=[]),
"pangolin":dict(name="Tê Tê Pha Lê",short="Tê Tê",rim=[3.85,22.3],pow=14.0,hunt=.42,front=34.2,tent=[-1.3,3.2],fire=[0.2,6.9],bell=[2.9,6.0],npc=[-2.9,-.4],
  plots=dict(lumber=[-1.9,-18.6],quarry=[1.9,-15.2],pen=[-1.9,-11.8],kitchen=[1.9,-8.4],home=[-1.9,-5.0],spire=[2.0,-1.8],bench=[-1.9,9.6],store=[1.9,12.2],tower=[-1.9,14.8],fence=[1.7,16.3]),
  gates=dict(W=[-3.4,6.8],E=[3.4,9.4],S=[0,21.6]),fence=dict(W=[[-2.6,6.8,90]],E=[[2.6,9.4,-90]],S=[[-2.2,18.6,0],[2.2,18.6,0]]),
  exit=[0,20.6],inn=[-.9,17.6],mid=[2.0,8.3],guard=[1.7,4.4],folk=[[-2.6,0,-14.8],[2.4,0,-11.9],[0,0,10.9]],cam=[17.8,52,.5],deco=[]),
"dragon":dict(name="Rồng Sấm",short="Rồng Sấm",rim=[5.8,11.4],pow=4.0,hunt=.52,front=31.9,tent=[0,-8.6],fire=[-0.8,-4.5],bell=[2.2,-4.3],npc=[-2.1,-5.0],
  plots=dict(bench=[-3.9,-3.4],store=[3.9,-3.4],lumber=[-3.9,-.45],quarry=[3.9,-.45],spire=[0,-1.3],tower=[-3.9,2.5],home=[3.9,2.5],pen=[-3.9,5.45],kitchen=[3.9,5.45],forge=[-3.8,8.4],brick=[3.8,8.4],bronze=[-4.4,-8.6],heart=[4.4,-8.6],fence=[0,5.4]),
  gates=dict(W=[-5.2,-6.7],E=[5.2,-6.7],S=[0,10.8]),fence=dict(W=[[-4.4,-6.7,90]],E=[[4.4,-6.7,-90]],S=[[-2.4,9.3,0],[2.4,9.3,0]]),
  exit=[0,9.9],inn=[0,7.4],mid=[0,2.75],guard=[0,-6.0],folk=[[0,0,4.1],[0,0,8.7],[0,0,-10.9]],cam=[17.6,48,.64],
  deco=[["env_brazier",-3.6,2.5,-17.6,.8],["env_brazier",3.6,2.5,-17.6,.8],["env_fern_cluster",-4.2,2.5,-21.5,.7],["env_fern_cluster",4.2,2.5,-22.0,.7],["env_bush_berries",0,2.5,-23.0,.7]]),
"triceratops":dict(name="Ba Sừng Lửa",short="Ba Sừng",rim=[9.0,11.2],pow=2.2,hunt=.55,front=23.2,tent=[0,-6.9],fire=[0,-2.8],bell=[1.9,-4.5],npc=[-1.9,-4.4],
  plots=dict(lumber=[-5.7,-6.3],quarry=[5.7,-6.3],bench=[-5.2,-2.7],store=[5.2,-2.7],spire=[0,.8],tower=[-5.0,3.0],home=[5.0,3.0],pen=[-4.8,6.6],kitchen=[4.8,6.6],fence=[0.3,6.4],forge=[3.7,-9.1],brick=[-3.7,-9.1],bronze=[2.4,.2]),
  gates=dict(W=[-8.5,.2],E=[8.5,.2],S=[0,10.6]),fence=dict(W=[[-7.1,.2,90]],E=[[7.1,.2,-90]],S=[[-2.5,9.2,0],[2.5,9.2,0]]),
  exit=[0,9.6],inn=[0,8.0],mid=[0,4.75],guard=[0,-4.2],folk=[[-2.2,0,1.6],[2.2,0,1.6],[-2.0,0,4.8]],cam=[18.4,44,.72],deco=[]),
"deer":dict(name="Hươu Thần",short="Hươu Thần",rim=[6.9,12.2],pow=2.6,hunt=.5,front=25.0,tent=[0,-8.6],fire=[0,-4.9],bell=[2.1,-5.0],npc=[-2.1,-5.0],
  plots=dict(bench=[-4.4,-3.3],store=[4.4,-3.3],lumber=[-4.5,-.25],quarry=[4.5,-.25],spire=[0,-1.3],tower=[-4.5,2.8],home=[4.5,2.8],pen=[-4.4,5.85],kitchen=[4.4,5.85],forge=[-4.0,8.8],brick=[4.0,8.8],bronze=[-4.4,-9.1],heart=[4.4,-9.1],fence=[0,5.4]),
  gates=dict(W=[-5.9,-6.7],E=[5.9,-6.7],S=[0,11.4]),fence=dict(W=[[-4.9,-6.7,90]],E=[[4.9,-6.7,-90]],S=[[-2.5,9.8,0],[2.5,9.8,0]]),
  exit=[0,10.4],inn=[0,7.4],mid=[0,2.75],guard=[0,-6.0],gaze=.12,folk=[[0,0,4.1],[0,0,9.0],[0,0,-10.9]],cam=[17.8,46,.68],deco=[]),
}
# nét riêng: hiện ở màn gặp mặt, tab Cự thú, và là luật lúc giữ làng
N={
"mammoth":dict(climb=1.4,reach=1.25,lift="Vòi nhấc bổng lên lưng",hello="Ta là Ma Mút Đá. Cho ta viên đá ấm ấy, ta cõng cả làng qua hang.",
  traits=[["up","Lưng rất cao","Quái leo lâu hơn 40%, chòi bắn xa hơn 25%"],["paw","Rùng mình","Lưng rung lên, quái đang leo rơi hết xuống"],["boot","Lên bằng vòi","Chạm vòi hay đuôi đều được nhấc lên lưng"]]),
"pangolin":dict(hello="Vảy ta là pha lê. Ngồi cho chắc, ta dựng tường băng quanh làng cho.",
  traits=[["village","Lưng dài như con phố","10 ô đất xếp hai bên đường"],["ice","Tường băng","Vảy dựng lên, quái ở cổng đông nhất bị đóng băng"],["boot","Đuôi kéo sát đất","Đuôi rất dài, dễ chạy về lúc hoàng hôn"]]),
"triceratops":dict(day=20.0,dusk=-3.0,hello="Ta ngửi thấy lửa trong viên đá đó. Đưa đây, ta húc đổ cả núi lửa cho!",
  traits=[["village","Lưng rộng 13 ô","Có chỗ cho Lò rèn, Lò gạch, Tháp đồng"],["fire","Sườn nóng đỏ","Quái nào leo lên cũng bị bỏng nặng"],["boot","Bước rất nhanh","Ngày dài thêm 20 giây, hoàng hôn ngắn đi 3 giây"]]),
"dragon":dict(lift="Cổ cúi xuống đón lên lưng",hello="Lâu rồi mới có kẻ dập được lửa. Lên đi, trời với đất ta đều đi được.",
  traits=[["village","Lưng dài 14 ô","Có chỗ cho Tháp đồng và Tượng Tim"],["bolt","Gai hút sét","Sét giật quái ngay lúc nó đang leo"],["boot","Lên bằng cổ","Chạm đầu hay đuôi đều được đón lên lưng"]]),
"deer":dict(hello="Các con về tới nhà rồi. Rễ của ta sẽ giữ làng này mãi mãi.",
  traits=[["village","Lưng có 14 ô","Tán cây lớn che trên đầu làng"],["heart","Rễ cây tự vá","Rào và lều tự hồi máu suốt đêm"],["shield","Rào mọc lại","Rào vỡ thì rễ dựng lại, mỗi đêm một lần"]]),
}
o={"version":1,"order":["turtle","mammoth","pangolin","triceratops","dragon","deer"],"items":{}}
for k,v in L.items():
    j=S(open(f"{C}/{k}/beast_{k}.json")); c=j["decks"][0]["c"]
    v.update(model="beast_"+k,top=c[1],c=[c[0],c[2]],tail=j["tail"],half=j["half"],lap=j["lap"],feet=j["feet"],icon="beast_"+k)
    v["fill"]=[]; v.update(N[k])
    ov=[]  # hai nhà chồng nhau thì báo
    R=dict(bench=.95,store=1.15,tower=.9,home=1.0,pen=1.05,lumber=1.05,quarry=1.05,kitchen=.95,spire=.75,forge=1,brick=1,bronze=1,heart=1)
    P={q:p for q,p in v["plots"].items() if q!="fence"}; P["tent"]=v["tent"]; P["fire"]=v["fire"]; R["tent"]=1.95; R["fire"]=.55; n=list(P)
    for a in range(len(n)):
        x,z=P[n[a]]; e=(abs(x)/(v["rim"][0]-.4))**v["pow"]+(abs(z)/(v["rim"][1]-.4))**v["pow"]
        r=R[n[a]]; e2=(( abs(x)+r*.7)/v["rim"][0])**v["pow"]+((abs(z)+r*.7)/v["rim"][1])**v["pow"]
        if e2>1.02: ov.append((n[a],"gần mép",round(e2,2)))
        for b in range(a+1,len(n)):
            d=((x-P[n[b]][0])**2+(z-P[n[b]][1])**2)**.5
            if d<R[n[a]]+R[n[b]]+.7: ov.append((n[a],n[b],round(d-R[n[a]]-R[n[b]],2)))
    T=dict(bench=(1.8,.6),store=(1.8,.6),tower=(1.65,.55),home=(1.95,.4),pen=(1.95,.4),lumber=(1.75,.6),quarry=(1.75,.6),kitchen=(1.8,.4),spire=(0,1.95),forge=(1.8,.5),brick=(1.8,.5),bronze=(1.8,.5),heart=(1.8,.5))
    s={q:((p[0]-(1 if p[0]>0 else -1)*T[q][0],p[1]+T[q][1]) if abs(p[0])>.5 else (p[0],p[1]+2.05)) for q,p in v["plots"].items() if q!="fence"}; s["fence"]=v["plots"]["fence"]; n=list(s)
    for a in range(len(n)):
        for b in range(a+1,len(n)):
            d=max(abs(s[n[a]][0]-s[n[b]][0]),abs(s[n[a]][1]-s[n[b]][1]))
            if d<1.95: ov.append(("ô",n[a],n[b],round(d,2)))
    for q in v["folk"]:
        for a in s:
            d=max(abs(s[a][0]-q[0]),abs(s[a][1]-q[2]))
            if d<1.3: ov.append(("dân đứng trên ô",a,round(d,2)))
    for q in ("mid","inn","guard"):
        for a in s:
            d=max(abs(s[a][0]-v[q][0]),abs(s[a][1]-v[q][1]))
            if d<1.45: ov.append((q,"đứng trúng ô",a,round(d,2)))
    if abs(v["inn"][1]-v["exit"][1])<2.0: ov.append("inn sát lối")
    print(k,ov); o["items"][k]=v
cu=json.load(open(out))["items"] if __import__("os").path.exists(out) else {}
for k in o["items"]:
    if "wear" in cu.get(k,{}): o["items"][k]["wear"]=cu[k]["wear"]  # chỗ gắn trang bị, tính bằng tools/gan_do
json.dump(o,open(out,"w"),ensure_ascii=False,separators=(",",":"))
