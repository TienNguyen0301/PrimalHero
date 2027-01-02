import json, os
ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))  # ghi vào đúng cây chứa script
L=8.6
def cliff(a,b,h=2.6,t=2.0): return {"type":"cliff","a":a,"b":b,"h":h,"t":t}
B=[cliff([-L,43],[-L,-23.0],3.0,2.4), {"type":"gate","id":"cua5","a":[-L,-27.4],"b":[-L,-23.0]}, cliff([-L,-27.4],[-L,-30],3.0,2.4), cliff([-18.6,-11],[-18.6,-30],3.0,2.4), cliff([-18.6,-11.5],[-L,-11.5],2.4,1.8), cliff([L,43],[L,28],3.0,2.4), cliff([L,15.5],[L,-23.0],3.0,2.4), {"type":"gate","id":"cua4","a":[L,-27.4],"b":[L,-23.0]}, cliff([L,-27.4],[L,-30],3.0,2.4), cliff([18,9.5],[18,-30],3.0,2.4),
 cliff([-L,43.6],[L,43.6],1.4,1.6),
 cliff([-L,30],[-2.3,30],2.2,1.6), cliff([2.3,30],[L,30],2.2,1.6), {"type":"boulder","id":"da_tron","p":[0,30],"sc":2.05,"r":2.25},
 cliff([L,28],[17,28],2.2,1.6), cliff([17,28.6],[17,8.5],3.0,2.4), cliff([L,16.5],[10.4,16.5],2.0,1.6), cliff([14.6,16.5],[17,16.5],2.0,1.6),
 {"type":"wall","id":"tuong_kin","a":[10.4,16.5],"b":[14.6,16.5],"t":1.3}, cliff([L,8.5],[18,8.5],2.6,1.6),
 cliff([9.4,2.6],[11.7,2.6],2.4,1.6), cliff([14.9,2.6],[17.4,2.6],2.4,1.6),
 {"type":"boulder","id":"can1","p":[11.2,-18.5],"sc":1.25,"r":1.35,"hits":1},{"type":"boulder","id":"can2","p":[15.2,-12.5],"sc":1.25,"r":1.35,"hits":1},{"type":"boulder","id":"can3","p":[11.4,-6.5],"sc":1.25,"r":1.35,"hits":1},{"type":"boulder","id":"can4","p":[15.3,-1.5],"sc":1.1,"r":1.2,"hits":1},
 cliff([-L,13.5],[-2.7,13.5],2.2,1.6), cliff([2.7,13.5],[L,13.5],2.2,1.6), {"type":"gate","id":"cua1","a":[-2.9,13.5],"b":[2.9,13.5]},
 cliff([-L,-3],[-2.7,-3],2.2,1.6), cliff([2.7,-3],[L,-3],2.2,1.6), {"type":"gate","id":"cua2","a":[-2.9,-3],"b":[2.9,-3]},
 {"type":"boulder","id":"cot1","p":[-4.4,-7.6],"sc":1.05,"r":1.15,"hits":1},{"type":"boulder","id":"cot2","p":[4.4,-9.0],"sc":1.05,"r":1.15,"hits":1},{"type":"boulder","id":"cot3","p":[-3.6,-13.0],"sc":1.05,"r":1.15,"hits":1},
 cliff([-L,-17],[-2.7,-17],2.2,1.6), cliff([2.7,-17],[L,-17],2.2,1.6), {"type":"gate","id":"cua3","a":[-2.9,-17],"b":[2.9,-17]},
 cliff([-18.6,-30.2],[18,-30.2],3.4,2.4)]
main=[[0,42],[0,30],[0,22],[0,13.5],[0,5],[0,-3],[0,-10],[0,-17],[0,-25.2],[8,-25.2],[13.3,-25.2],[13.3,-14],[13.3,6.4]]
side=[[[0,22],[6,22],[12.4,22]],[[12.4,22],[12.4,11.5]]]
S=[{"id":"mo","type":"lure","kind":"wild_boar","n":1,"rock":1,"into":"da_tron","from":[[-5.6,39.6],[5.6,39.6]],"at":[0,33],"r":9.5,"word":"Dụ nó húc","text":"Dụ nó húc","pic":["mt_boar"]},
 {"id":"o_thu","type":"nests","look":"xanh","o":[[-3.9,24.2],[4.6,18.2],[13.0,23.4]],"kinds":["rock_lizard","rock_lizard","wild_boar"],"r":5.2,"word":"Dập ổ","text":"Dập ổ","pic":["hit"]},
 {"id":"loi","type":"haul","at":[-5.6,11.0],"to":[4.6,-0.4],"m":"env_heart_stone","s":0.9,"base":"env_stepping_stone","base_s":1.1,"put_y":0.25,"foes":{"go":["rock_lizard","rock_lizard"]},"word":"Vác lõi","text":"Vác lõi","pic":["heart_stone"]},
 {"id":"te_giac","type":"kill","kind":"stone_rhino","early":True,"at":[0.6,-11.4],"look_to":[0,0],"r":9.0,"rock":3,"block":["cot1","cot2","cot3"],"stun":2.2,"word":"Dụ nó húc","text":"Dụ nó húc","pic":["warn"],"word2":"Hạ nó","pic2":["hit"]},
 {"id":"kieu","type":"reach","at":[0,-20.4],"r":1.7,"word":"Lấy đá","text":"Lấy đá","pic":["wp_sling_1"]},
 {"id":"thu1","type":"kill","kinds":["baby_lizard"]*7,"at":[0,-23],"r":14,"spread":5.0,"word":"Chạy rồi đứng","text":"Chạy rồi đứng","pic":["boot"]},
 {"id":"cuu","type":"guard","look":"cage","at":[-13.8,-19.5],"r":5.0,"sec":24,"waves":[[1,["baby_lizard"]*4,[-13.8,-13.8]],[8,["rock_lizard"]*3,[-12.0,-27.6]],[15,["rock_lizard","rock_lizard","wild_monkey","wild_monkey"],[-14.4,-13.8]]],"word":"Cứu dê con","text":"Cứu dê con","pic":["mt_goat","shield"]},
 {"id":"chay","type":"flee","look":"tang","cx":13.3,"half":3.5,"from":-23.5,"to":3.2,"k":0.96,"out":[13.3,4.6],"crush":["can1","can2","can3","can4"],"word":"Chạy!","text":"Chạy!","pic":["boot"]},
 {"id":"ra","type":"reach","at":[13.3,6.2],"r":1.6,"word":"Ra ngoài","text":"Ra ngoài","pic":["go_village"]}]
P=[{"m":"env_gate_keystone","p":[13.3,6.9],"s":0.8,"halo":["#5cf0e6",4.0,1.4]},{"mural":[["stone",-1.6,1.7,1.5],["boot",0.9,1.5,1.3]],"p":[0,-28.6],"m":"","s":0.7},
 {"m":"env_monolith","p":[-6.2,35.5],"s":0.95,"yaw":20},{"m":"env_monolith","p":[6.3,26.0],"s":0.8,"yaw":-25},{"m":"env_ley_pillar","p":[-6.4,16.2],"s":0.9,"solid":0.6},{"m":"env_ley_pillar","p":[6.2,16.0],"s":0.9,"solid":0.6},
 {"m":"env_ley_pillar","p":[-6.3,-19.4],"s":0.9,"solid":0.6},{"m":"env_ley_pillar","p":[6.3,-19.4],"s":0.9,"solid":0.6},{"m":"env_quartz","p":[15.3,10.6],"s":1.1,"halo":["#5cf0e6",3.4,0.9]},{"m":"env_quartz","p":[9.9,10.5],"s":0.8},
 {"mural":[["wp_sling_1",0,1.55,1.7],["stone",-1.5,1.9,0.9],["stone",1.5,1.9,0.9]],"p":[12.5,9.9],"m":"","s":0.62},
 {"m":"env_hollow_log","p":[-6.3,-26.2],"s":0.7,"yaw":40},{"m":"env_checkpoint","p":[5.9,-25.6],"s":0.7}]
gieng={"id":"gieng","name":"Giếng Đá","from":9,"win":"Qua Giếng Đá!","lose":"Lên khỏi giếng","prize":["wp_sling_1","Sỏi nạp"],"why":[["exit","Ra khỏi giếng"],["chest","Mở rương kín"],["stone","Không trúng đá"]],"place":"Giếng Đá","start":[0,41.2],"theme_note":"di tích rêu, sáng hơn hang để đổi không khí",
 "gives":"nap","secret":{"at":[12.5,12.4],"gives":"doi","wall":"tuong_kin","room":[9.6,28,16.6,17.4]},"take":"kieu",
 "open":{"o_thu":"cua1","loi":"cua2","te_giac":"cua3","thu1":"cua5","cuu":"cua4"},"end":"ra",
 "lanes":{"x":8.6,"z0":13.0,"z1":-2.4,"l":[{"z":8.3,"dir":1,"every":3.3,"off":0.0},{"z":5.0,"dir":-1,"every":2.8,"off":1.2},{"z":1.7,"dir":1,"every":2.5,"off":0.5}]},
 "steps":S,"props":P,"after":"",
 "map":{"seed":909,"theme":"stream","more":0,"lane_x":900,"paths":[main],"clusters":[],"nodes":[],"goals":[],"blocks":B,
  "san":{"main":main,"side":side+[[[0,-25.2],[-8,-25.2],[-13.8,-25.2],[-13.8,-15]]],"dat":{"g1":"#3c5a44","g2":"#48684e","d1":"#6c6a5c","d2":"#7c7a6a","r1":"#8b8a7c","r2":"#a09e8e"},
   "patches":[[0,36,5.0],[0,22,5.6],[12.5,22,4.0],[12.5,12.5,3.2],[0,5.5,5.8],[0,-10,5.8],[0,-23,5.8],[13.3,-25,3.6],[13.3,5,2.6],[-13.8,-19.5,4.6]],"giu":[[0,37,8.5],[0,22,9],[12.5,22,6],[12.5,12.5,5],[0,5,9.5],[0,-10,9],[0,-23,9],[13.3,-24,5],[13.3,-12,5],[13.3,-2,5],[13.3,5,4],[-13.8,-20,8]],
   "xe":[],"gian":[],"reu":"#5f8a52","cay":0.5,"xa":40,"bui_bay":"#bff5df"}}}
# ---------------- kiểu đánh (khối riêng: mục variants của side.json) ----------------
VARIANTS={"sling":{"order":["goc","doi","nap"],
  "goc":{"name":"Sỏi thường","say":"Chạy bắn nhanh"},
  "doi":{"name":"Sỏi đôi","say":"Chạy: hai viên","k":0.55,"still":0.85,"sec":1.0},
  "nap":{"name":"Sỏi nạp","say":"Chạy nạp, đứng xả","max":4,"per":0.55,"gap":0.1}},
 # Lao chông: k là đòn ném nặng, light là ném thường (đang chạy), trap là phần của một đòn lao thường mà bẫy gây ra
 "spear":{"order":["goc","chong"],
  "goc":{"name":"Lao thường","say":"Đứng ném nặng"},
  "chong":{"name":"Lao chông","say":"Cắm bẫy, dụ dẫm","k":0.84,"light":0.82,"trap":0.3,"sec":3.0,"r":0.9,"key":["quartz","Hầm Pha Lê"]}},
 # Tên xâu: first là con đầu; con thứ i (2..max) ăn tail*(1+up)^(i-1) đòn gốc; đặt tail = first nếu muốn con sau đau hơn cả con đầu (mạnh hơn gốc khoảng 3 lần khi xâu đủ bốn)
 "bow":{"order":["goc","xau"],
  "goc":{"name":"Tên thường","say":"Xuyên một con"},
  "xau":{"name":"Tên xâu","say":"Kéo thành hàng","first":0.85,"tail":0.17,"up":0.25,"max":4,"wide":0.45,"rate":1.05,"deed":12,"key":["wp_bow_1","Xuyên hai con"]}},
 "rang":{"order":["goc","quy"],
  "goc":{"name":"Bay đi về","say":"Trúng hai lượt"},
  "quy":{"name":"Xoáy quanh","say":"Chạy sát đàn","k":2.05,"sec":1.2,"r":2.3,"w":0.9,"turns":1.25,"deed":10,"deed_r":2.5,"key":["wp_rang_1","Hạ quái sát"]}},
 # Vệt độc: k là phi tiêu, puddle là phần của đòn phi tiêu gốc mà vũng gây mỗi nửa giây
 "blow":{"order":["goc","vet"],
  "goc":{"name":"Phi tiêu","say":"Nổ khói độc"},
  "vet":{"name":"Vệt độc","say":"Chạy rải khói","k":0.65,"puddle":0.14,"run":0.6,"every":1.2,"life":2.0,"r":1.0,"deed":8,"key":["boot","Độc khi chạy"]}},
 # Tên ép: k là sức gốc của mũi tên, rồi mới cộng up khi con đó đập vật cản, trừ down khi không đập
 "xbow":{"order":["goc","ep"],
  "goc":{"name":"Nỏ thường","say":"Hất lùi"},
  "ep":{"name":"Tên ép","say":"Ép vào đá","k":0.76,"up":0.3,"down":0.1,"stun":1.0,"deed":8,"key":["stone","Hất vào đá"]}}}

side={"version":1,"note":"Chuyến phụ buổi sáng đi từ cổng đá trên lưng thú. Không rơi đồ, không tốn ngày, chơi lại bao nhiêu lần cũng được. Việc dùng chung các kiểu bước của StoryDay/StoryLate.",
 "shut":[15,27,40,43,44,45],"seal":8,
 "gate":{"mammoth":[-3.8,-6.7],"pangolin":[2.2,1.9],"triceratops":[-3.0,-6.1],"dragon":[-2.4,-6.9],"deer":[-2.7,-6.9]},
 "runs":{"gieng":gieng},  # chuyến khác do heo.py, ham.py ghi thêm: chạy gieng.py trước
 "variants":VARIANTS}
json.dump(side,open(ROOT+'/game/data/side.json','w'),ensure_ascii=False,indent=1)
b=json.load(open(ROOT+'/game/data/b4x.json')); b['on']['side']=True; b['on']['variant']=True; b['stop']=0; json.dump(b,open(ROOT+'/game/data/b4x.json','w'),ensure_ascii=False,indent=1)
