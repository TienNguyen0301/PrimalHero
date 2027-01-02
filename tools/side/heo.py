import json,os
ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
W=11.5; I=4.4
def cliff(a,b,h=2.6,t=2.0): return {"type":"cliff","a":a,"b":b,"h":h,"t":t}
def gate(i,x0,x1,z): return {"type":"gate","id":i,"a":[x0,z],"b":[x1,z]}
def boulder(i,x,z): return {"type":"boulder","id":i,"p":[x,z],"sc":1.15,"r":1.25,"hits":2}
B=[cliff([-W,43.6],[W,43.6],1.4,1.6), cliff([-W,43],[-W,13],3.0,2.4), cliff([W,43],[W,13],3.0,2.4),
 cliff([-W,37.5],[1.5,37.5],2.0,1.6), cliff([-3.0,29.5],[W,29.5],2.0,1.6), cliff([-W,21.5],[3.0,21.5],2.0,1.6),
 cliff([-W,13],[-3.0,13],2.4,1.8), cliff([3.0,13],[W,13],2.4,1.8),
 cliff([-W,13],[-W,-30],3.0,2.4), cliff([W,13],[W,-30],3.0,2.4), cliff([-W-1,-30],[W+1,-30],3.4,2.4),
 cliff([-I+1,-7.6],[I-1,-7.6],2.6,2.0), cliff([-I+1,-7.6],[-I+1,-22.6],2.8,2.0), cliff([I-1,-7.6],[I-1,-22.6],2.8,2.0), cliff([-I+1,-22.6],[I-1,-22.6],2.8,2.0), cliff([0,-9],[0,-21.4],3.4,4.4),
 gate("vach1",-W,-I,-7.6), gate("vach2",I,W,-7.6),
 boulder("da1",0,-2.6), boulder("da2",-5.8,8.6), boulder("da3",5.8,8.6)]
L=[[-7.9,-2],[-7.9,-9],[-7.9,-25],[0,-26.3],[7.9,-25],[7.9,-9],[7.9,-1],[0,2.4]]
path=L+[[-7.9,-1]]+L[1:]
trail=[[0,42],[6.5,37],[6.5,33.5],[-7.0,33.2],[-7.0,26.0],[7.0,25.6],[7.0,17.5],[0,17],[0,11],[0,3]]
ring=[[0,3],[-7.9,-1],[-7.9,-25],[0,-26.3],[7.9,-25],[7.9,-1],[0,3]]
S=[{"id":"vet","type":"trail","look":"sign","ic":"paw","m":"env_hollow_log","s":0.55,"pts":[[6.5,33.6],[-7.0,25.8],[6.8,17.6]],"foes":{"1":["wild_boar","wild_boar"],"2":["rock_lizard","rock_lizard","rock_lizard"]},"word":"Theo dấu","text":"Theo dấu","pic":["paw"]},
 {"id":"khi","type":"kill","kinds":["wild_monkey","wild_monkey","wild_monkey"],"at":[-6.0,17.2],"r":9.0,"spread":2.4,"word":"Lấy mồi","text":"Lấy mồi","pic":["bait"]},
 {"id":"moi","type":"haul","at":[-9.0,17.2],"to":[0,9.4],"m":"env_bush_berries","s":0.95,"put_s":0.95,"word":"Đặt mồi","text":"Đặt mồi","pic":["bait"]},
 {"id":"o","type":"act","do":"den","at":[0,1.2],"block":["da1","da2","da3"],"stun":2.2,"word":"Dụ húc đá","text":"Dụ húc đá","pic":["mt_boar","stone"]},
 {"id":"duoi","type":"act","do":"chase","path":path,"lap":8,"home":0,"wall":"vach1","doors":[[5,"vach2"]],"pal":[0,13.5],"word":"Đuổi, húc nó","text":"Đuổi, húc nó","pic":["mt_boar","hit"]},
 {"id":"cuoi","type":"act","do":"last","at":[0,2.4],"block":["da1","da2","da3"],"stun":2.2,"word":"Đánh!","text":"Đánh!","pic":["hit"]}]
P=[{"m":"env_gate_keystone","p":[0,45.6],"s":0.8},{"m":"env_hollow_log","p":[-9.0,41.0],"s":0.8,"yaw":40},{"m":"env_hollow_log","p":[8.9,23.4],"s":0.7,"yaw":-30},
 {"m":"env_monolith","p":[9.4,11.0],"s":0.9,"yaw":-20},{"m":"env_monolith","p":[-9.4,11.0],"s":0.9,"yaw":20},
 {"mural":[["mt_boar",0,1.55,1.8],["paw",-1.6,1.8,0.9],["paw",1.6,1.8,0.9]],"p":[0,11.0],"m":"","s":0.01}]
P=P[:-1]
heo={"id":"heo","name":"Heo Đá Già","from":13,"need":"boar","ride":"boar","bond":"boar","place":"Ổ Heo Đá Già","start":[0,41.4],"end":"cuoi",
 "win":"Heo Già chịu thua!","lose":"Nó chạy mất rồi","prize":["mt_boar","Húc vỡ giáp"],"why":[["trophy","Hạ Heo Già"],["mt_boar","Húc vỡ hết giáp"],["boot","Không bị húc"]],
 "steps":S,"props":P,"after":"",
 "map":{"seed":1313,"theme":"savanna","more":0,"lane_x":900,"paths":[trail],"clusters":[],"nodes":[],"goals":[],"blocks":B,
  "tracks":[[1.0,40.6,6.2,36.0,1.2],[3.4,33.3,-5.4,33.0,1.3],[-6.6,31.0,-6.8,26.0,1.4],[-3.4,25.5,5.4,25.4,1.5],[6.8,22.6,6.8,18.0,1.6],[3.0,17.0,0.4,11.4,1.7]],
  "san":{"main":trail,"side":[ring],"dat":{"g1":"#5d6238","g2":"#6c7040","d1":"#80683f","d2":"#94794c","r1":"#94805f","r2":"#a8946f"},
   "patches":[[0,3,8.0],[6.5,35,3.6],[-7,30,3.8],[7,21,3.8],[0,-26,4.2],[-7.9,-16,3.4],[7.9,-16,3.4]],"giu":[[-8,17,4.5],[0,40,8],[6.5,35,5],[-7,30,5],[0,25.6,8],[7,20,5],[0,17,7],[0,3,11],[-7.9,-9,4.4],[-7.9,-18,4.4],[-7.9,-26,4.4],[0,-26.3,6],[7.9,-26,4.4],[7.9,-18,4.4],[7.9,-9,4.4]],
   "xe":[],"gian":[],"reu":"#8a8a48","cay":0.45,"xa":40,"bui_bay":"#f0dca0"}}}
f=ROOT+'/game/data/side.json'; d=json.load(open(f)); d["runs"]["heo"]=heo; json.dump(d,open(f,'w'),ensure_ascii=False,indent=1)
f=ROOT+'/game/data/enemies.json'; s=open(f).read(); e=json.loads(s)
e["items"]["old_boar"]={"name":"Heo Đá Già","hp":3600,"armor":10,"attack":24,"speed":2.6,"ai":"charge","range":9.0,"windup":0.9,"recover":1.6,"charge_speed":12.5,"charge_len":12.0,"charge_w":2.2,"radius":1.05,"bar":3.5,"mid":1.3,"scale":1.75,"loot":"elite","elite":True,"model":"mount_boar"}
json.dump(e,open(f,'w'),ensure_ascii=False,indent=1)
