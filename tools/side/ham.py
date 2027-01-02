import json,os
ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
L=8.6
def cliff(a,b,h=2.6,t=2.0): return {"type":"cliff","a":a,"b":b,"h":h,"t":t}
def cua(z,i): return [cliff([-L,z],[-2.7,z],2.2,1.6), cliff([2.7,z],[L,z],2.2,1.6), {"type":"gate","id":i,"a":[-2.9,z],"b":[2.9,z]}]
B=[cliff([-L,43],[-L,-28],3.0,2.4), cliff([L,43],[L,19.2],3.0,2.4), {"type":"gate","id":"khoang","a":[L,14.6],"b":[L,19.2]}, cliff([L,14.6],[L,-28],3.0,2.4),
 cliff([-L,43.6],[L,43.6],1.4,1.6), cliff([L,20.0],[16.4,20.0],2.4,1.6), cliff([16.4,20.0],[16.4,13.6],2.8,2.0), cliff([L,13.6],[16.4,13.6],2.4,1.6),
 *cua(24,"cua1"), *cua(1.5,"cua2"), *cua(-23,"cua3"), cliff([-L-1,-28.6],[L+1,-28.6],3.4,2.4)]
main=[[0,42],[0,33],[0,24],[0,12],[0,1.5],[0,-4],[0,-12],[0,-23],[0,-26]]
S=[{"id":"mat1","type":"act","do":"eye","at":[0,33],"eyes":["m1"],"foes":[[["baby_beetle","baby_beetle","baby_beetle"],[-5.0,26.6]]],"word":"Chiếu mắt đá","text":"Chiếu mắt đá","pic":["quartz"]},
 {"id":"vac","type":"haul","at":[-6.2,20.6],"to":[0,11.4],"m":"env_quartz","s":0.8,"put_s":0.01,"foes":{"go":["cave_bat","cave_bat","cave_bat"]},"word":"Vác pha lê","text":"Vác pha lê","pic":["quartz"]},
 {"id":"mat2","type":"act","do":"eye","at":[0,11.4],"eyes":["m2","m3"],"foes":[[["baby_beetle","baby_beetle","baby_beetle"],[-6.0,18.6]],[["baby_beetle","baby_beetle","baby_beetle"],[6.0,18.6]]],"word":"Chiếu mắt đá","text":"Chiếu mắt đá","pic":["quartz"]},
 {"id":"kieu","type":"reach","at":[0,-3.4],"r":1.7,"word":"Lấy lao","text":"Lấy lao","pic":["wp_spear_1"]},
 {"id":"giu","type":"act","do":"hold","at":[0,-12],"r":8.5,"sec":36,"waves":[[1.5,["baby_beetle"]*4,[-6.0,-19.6]],[8,["crystal_beetle","crystal_beetle"],[6.0,-19.6]],[15,["cave_bat"]*4,[0,-20.0]],[22,["crystal_beetle","baby_beetle","baby_beetle","baby_beetle"],[-6.0,-5.0]],[28,["crystal_beetle","crystal_beetle","cave_bat","cave_bat"],[6.0,-19.0]]],"last":"beetle_queen","last_at":[0,-19.6],"word":"Lái tia sáng","text":"Lái tia sáng","pic":["quartz","shield"],"word2":"Hạ bọ chúa","pic2":["hit"]},
 {"id":"ra","type":"reach","at":[0,-25.6],"r":1.7,"word":"Ra ngoài","text":"Ra ngoài","pic":["go_village"]}]
lamps={"g1":{"p":[0,33]},"g2":{"p":[0,11.4],"need":"vac"},"g3":{"p":[0,-12]}}
eyes={"m1":{"p":[5.6,26.2],"lamp":"g1","gate":"cua1","yaw":-20},"m2":{"p":[-5.8,3.6],"lamp":"g2","yaw":20},"m3":{"p":[5.8,3.6],"lamp":"g2","gate":"cua2","yaw":-20},"kin":{"p":[6.9,21.6],"lamp":"g2","gate":"khoang","yaw":-60}}
P=[{"m":"env_gate_keystone","p":[0,-27.0],"s":0.8,"halo":["#5cf0e6",4.0,1.4]}]
for i,(x,z,s) in enumerate([(-6.7,39,.9),(6.6,36.5,.8),(-6.8,29,1.0),(6.9,8.0,.9),(-6.9,13.5,.8),(-6.8,-6.6,1.0),(6.8,-9.4,.9),(-6.9,-16.5,.9),(6.9,-15.0,.8)]): P.append({"m":"env_quartz" if i%3 else "env_crystal_rock","p":[x,z],"s":s,"yaw":i*50})
P+=[{"m":"env_monolith","p":[-3.9,-25.8],"s":0.8,"yaw":25},{"m":"env_monolith","p":[3.9,-25.8],"s":0.8,"yaw":-25}]
ham={"id":"ham","name":"Hầm Pha Lê","from":14,"place":"Hầm Pha Lê","start":[0,41.2],"gives":"chong","take":"kieu","end":"ra","open":{"giu":"cua3"},"par":150,
 "secret":{"at":[13.4,16.8]},"lamps":lamps,"eyes":eyes,"win":"Qua Hầm Pha Lê!","lose":"Lên khỏi hầm","prize":["wp_spear_1","Lao chông"],"why":[["exit","Ra khỏi hầm"],["chest","Chiếu mắt kín"],["cooldown","Dưới 2:30"]],
 "steps":S,"props":P,"after":"",
 "map":{"seed":1414,"theme":"cave_teal","more":0,"lane_x":900,"paths":[main],"clusters":[],"nodes":[],"goals":[],"blocks":B,
  "san":{"main":main,"side":[[[0,16.8],[8,16.8],[13.4,16.8]],[[-6.2,20.6],[0,18]]],"dat":{"g1":"#2b4150","g2":"#35505f","d1":"#56697a","d2":"#66798a","r1":"#7c8e9c","r2":"#90a3b0"},
   "patches":[[0,33,5.6],[0,15,6.0],[0,-12,7.0],[13,16.8,3.2],[0,-25.6,3.0]],"giu":[[0,37,8.5],[0,30,8.5],[0,18,9],[0,8,9],[13,16.8,4.4],[0,-5,8.5],[0,-13,9],[0,-20,8.5],[0,-26,4]],
   "xe":[],"gian":[],"reu":"#4f8f88","cay":0.3,"xa":40,"bui_bay":"#9ff5ea"}}}
f=ROOT+'/game/data/side.json'; d=json.load(open(f)); d["runs"]["ham"]=ham; json.dump(d,open(f,'w'),ensure_ascii=False,indent=1)
