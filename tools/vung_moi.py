"""Sinh dữ liệu cho vùng 3 Đồng Tro, vùng 4 Tim Núi Lửa, vùng 5 Đất Xanh và việc hạ trùm mở cự thú.
Chạy lại nhiều lần vẫn ra như nhau. Dùng: python3 tools/vung_moi.py   (sửa số ở đây, không sửa tay phần này trong json)"""
import json, os
import os, sys
if not os.environ.get("SINH_THU"):  # khoá: JSON đang có mới là nguồn chuẩn, chạy thẳng sẽ ghi đè lệch
    sys.exit("Đang khoá. Xem thử: python3 tools/sinh.py vung_moi")
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "data")
def rd(n): return json.load(open(os.path.join(G, n + ".json"), encoding="utf-8"))
def wr(n, d): json.dump(d, open(os.path.join(G, n + ".json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)

# ---------------- quái và trùm ----------------
E = rd("enemies"); I = E["items"]
I["ember_raptor"] = dict(name="Thằn lằn than", hp=155, armor=10, attack=14, speed=3.3, ai="charge", range=4.6, windup=0.5, recover=1.1, charge_speed=11.0, charge_len=5.6, charge_w=1.2, radius=0.5, loot="small", model="enemy_ember_raptor", bar=1.7, mid=0.8)
I["basalt_beetle"] = dict(name="Bọ bazan", hp=250, armor=70, attack=17, speed=1.8, ai="melee", range=1.6, windup=0.6, recover=1.1, radius=0.65, loot="small", model="enemy_basalt_beetle", bar=1.7, mid=0.6)
I["ember_pup"] = dict(name="Thằn lằn than con", hp=90, armor=0, attack=10, speed=3.2, ai="melee", range=1.4, windup=0.5, recover=1.1, radius=0.4, scale=0.62, loot="small", model="enemy_ember_raptor", bar=1.2, mid=0.5, added=True)
def elite(src, **k): d = dict(I[src]); d.update(loot="elite", elite=True); d.update(k); return d
I["raptor_chief"] = elite("ember_raptor", name="Thằn lằn than đầu đàn", hp=3400, armor=40, attack=28, speed=2.4, range=6.5, windup=0.8, recover=1.8, charge_len=8.5, charge_w=2.2, radius=1.0, scale=1.8, bar=2.9, mid=1.3, summon="ember_pup")
I["basalt_king"] = elite("basalt_beetle", name="Bọ bazan khổng lồ", hp=6800, armor=70, attack=34, speed=1.9, ai="charge", range=6.5, windup=0.8, recover=1.9, charge_speed=10.0, charge_len=8.0, charge_w=2.5, radius=1.15, scale=1.95, bar=2.9, mid=1.1, summon="ember_pup")
CL = I["thach_night"]["clips"]
def boss(name, hp, armor, atk, model, sc, chains, **k):
    d = dict(I["thach_night"]); d.update(name=name, hp=hp, armor=armor, attack=atk, model=model, scale=sc, clips=CL, chains=chains); d.update(k); return d
I["gum_night"] = boss("Gùm", 15500, 60, 36, "boss_gum", 0.86, [["sweep", "stomp", "charge"], ["stomp", "sweep", "stomp", "charge"]], spike="ember", spikes=dict(windup=1.0, radius=1.5, n=5, n2=8), sweep=dict(windup=1.05, radius=4.8, angle=150), tent=2.4)
I["hoa_gam_night"] = boss("Hoả Gầm", 27000, 65, 42, "boss_hoa_gam", 0.90, [["charge", "spikes", "sweep"], ["spikes", "charge", "spikes", "stomp", "sweep"]], spike="ember", spikes=dict(windup=1.0, radius=1.6, n=6, n2=10), charge=dict(windup=1.0, len=10.0, width=2.8, speed=14.0), chain_rest=1.6, tent=2.5)
I["hoa_gam_last"] = boss("Hoả Gầm Tàn Lửa", 33000, 65, 44, "boss_hoa_gam", 0.96, [["spikes", "charge", "sweep"], ["spikes", "charge", "stomp", "spikes", "charge"]], spike="ember", spikes=dict(windup=0.95, radius=1.6, n=7, n2=11), charge=dict(windup=0.95, len=10.0, width=2.8, speed=14.5), chain_rest=1.5, tent=2.5)
wr("enemies", E)

# ---------------- vùng: ngày, thoại, màu ----------------
T = rd("turtle")
T["stages"] = T["stages"][:4] + [dict(name="Đất Xanh", **{"from": 41}, to=45, boss="Hoả Gầm Tàn Lửa", mid=0, save="")]
T["themes"].update(
    ash_field=dict(kit="fire", g1="#4b4340", g2="#5a504b", d1="#38302e", d2="#463b37", leaf=[0.78, 0.60, 0.52], rock=[0.74, 0.68, 0.68], trees=15, rocks=18, walls=8, bush=10, logs=8, grass=120, sun="#ffd0a8", fog="#8d7468", ember=True),
    ash_dusk=dict(kit="fire", g1="#5a3f35", g2="#6b4b3d", d1="#3d2c28", d2="#4d3830", leaf=[0.95, 0.52, 0.36], rock=[0.86, 0.62, 0.55], trees=14, rocks=20, walls=12, bush=12, logs=6, grass=100, sun="#ffbe8c", fog="#a06a50", ember=True),
    ash_grey=dict(kit="fire", g1="#4c4d50", g2="#5a5b5e", d1="#393839", d2="#474546", leaf=[0.62, 0.62, 0.64], rock=[0.72, 0.74, 0.80], trees=20, rocks=14, walls=6, bush=14, logs=12, grass=160, sun="#f0dccb", fog="#85827f", ember=True),
    lava=dict(kit="fire", g1="#3a2c2c", g2="#463433", d1="#2a2020", d2="#362827", leaf=[0.9, 0.42, 0.30], rock=[0.58, 0.48, 0.50], trees=9, rocks=22, walls=14, bush=9, logs=2, grass=0, sun="#ffb184", fog="#6e3a2c", ember=True, hot=True),
    lava_deep=dict(kit="fire", g1="#33262e", g2="#3f2f38", d1="#271c22", d2="#33262b", leaf=[0.85, 0.36, 0.42], rock=[0.54, 0.44, 0.54], trees=8, rocks=24, walls=16, bush=8, logs=0, grass=0, sun="#ff9d7c", fog="#58283a", ember=True, hot=True),
    basalt=dict(kit="fire", g1="#36373c", g2="#424348", d1="#282629", d2="#343136", leaf=[0.7, 0.5, 0.42], rock=[0.52, 0.53, 0.60], trees=10, rocks=26, walls=14, bush=8, logs=2, grass=0, sun="#ffc7a0", fog="#5c4a4a", ember=True, hot=True),
    green=dict(g1="#3f7a3a", g2="#4d8b42", d1="#7a6340", d2="#8a724b", leaf=[1.0, 1.06, 0.86], rock=[0.92, 0.98, 0.92], trees=32, rocks=7, walls=2, bush=54, logs=4, grass=860, sun="#fff6dc", fog="#a9dba0"),
    green_river=dict(g1="#37764a", g2="#448756", d1="#75643f", d2="#84734b", leaf=[0.90, 1.08, 0.95], rock=[0.90, 1.0, 1.0], trees=30, rocks=7, walls=2, bush=56, logs=4, grass=820, sun="#f8fff0", fog="#9adcc0", river=True))
R, B, P, A, W, M, C = "ember_raptor", "basalt_beetle", "ember_pup", "cave_bat", "wild_boar", "wild_monkey", "crystal_beetle"
kill = lambda n, t="any", w="quái": dict(type="kill", target=t, n=n, text="Hạ %d %s" % (n, w))
gat = lambda n: dict(type="gather", target="any", n=n, text="Gom %d món gỗ, đá" % n)
def day(name, base, flip, theme, kinds, goals, after): return dict(name=name, base=base, flip=flip, theme=theme, kinds=kinds, goals=goals, after=after)
GO = "Tham thêm chút nữa, hay về?"
T["lands"] = {
 "3": dict(sec=105, mult=1.9, hard=2.7, extra=[[R, P], [P, P]], fill=[R, B], hazard=dict(kind="ash", every=5.0, first=8.0, n=3, hit=9), gift=dict(wood=60, stone=60), nest=[-1, 8.4],
  ground=dict(g1="#4b4340", g2="#5a504b", d1="#38302e", d2="#463b37"), sides=["env_burnt_trunk", "env_basalt_spire", "env_ember_fern"], tint=[0.80, 0.74, 0.74], fog="#9a7a6a", fogn="#3a2630",
  packs=[[P, P, P], [R, R], [R, W, W], [B, P, P], [R, R, B]],
  days=[
   day("Mép Đồng Tro", 1, False, "ash_grey", [[P, P, P], [R, R], [W, W, R]], [kill(8), gat(70)], "Mang về dựng Bếp lửa"),
   day("Rừng cháy", 2, True, "ash_field", [[R, R], [P, P, P, R], [M, M, R]], [kill(6, R, "thằn lằn than"), gat(80)], GO),
   day("Đồi than hồng", 0, False, "ash_dusk", [[R, R, P], [B, P, P], [W, W, R]], [kill(20), gat(80)], GO),
   day("Khe bazan", 1, True, "ash_field", [[B, B], [R, R, P], [B, R, P]], [kill(4, B, "bọ bazan"), gat(90)], GO),
   day("Bãi xương cháy", 2, False, "ash_grey", [[R, R, R], [B, P, P], [A, A, A, A]], [kill(24), gat(90)], "Đêm nay ngủ đủ, mai có người cần cứu"),
   day("Hang ổ đầu đàn", 3, True, "ash_dusk", [[R, R, P], [B, B], [P, P, P, P]], [dict(type="rescue", target="veo", n=1, text="Cứu người trong lồng"), gat(80)], "Đưa Vèo về làng thôi"),
   day("Suối đã cạn", 4, False, "ash_grey", [[B, B, P], [R, R, R], [M, M, M]], [gat(100), kill(24)], GO),
   day("Sườn đồi khói", 0, True, "ash_field", [[R, R, B], [P, P, P, P], [B, B, P]], [kill(26), gat(100)], GO),
   day("Vết nứt đầu tiên", 1, False, "ash_dusk", [[B, B, R], [R, R, R], [A, A, A, A, A]], [kill(8, R, "thằn lằn than"), gat(100)], GO),
   day("Rừng cột đá", 2, True, "ash_field", [[B, B, P, P], [R, R, R, P], [B, R, R]], [kill(28), gat(110)], GO),
   day("Trước cửa nhà Gùm", 0, False, "ash_dusk", [[R, R, R, P], [B, B, B], [M, M, R, R]], [kill(30), gat(120)], "Đêm mai là trùm. Gom cho đủ!"),
   day("Sân nhà Gùm", 4, True, "ash_field", [[R, R, R], [B, B, P], [R, R, B], [P, P, P, P]], [dict(type="heart", target="heart", n=1, text="Tìm Đá Tim thứ ba"), gat(80)], "Về sửa soạn. Đêm nay Gùm tới!")]),
 "4": dict(sec=110, mult=2.1, hard=3.0, extra=[[B, R], [R, R]], fill=[B, R], hazard=dict(kind="lava", every=4.4, first=7.0, n=4, hit=12), gift=dict(wood=80, stone=80), nest=[-1, 8.4],
  ground=dict(g1="#3a2c2c", g2="#463433", d1="#2a2020", d2="#362827"), sides=["env_basalt_spire", "env_lava_wall", "env_obsidian"], tint=[0.74, 0.66, 0.68], fog="#7c4436", fogn="#331a26",
  packs=[[R, R], [B, B], [R, R, B], [B, B, P, P], [R, R, R, B]],
  days=[
   day("Chân núi lửa", 1, True, "basalt", [[B, B], [R, R, R], [P, P, P, P]], [kill(24), gat(110)], "Mang về dựng Lò rèn"),
   day("Đường dung nham", 2, False, "lava", [[R, R, R], [B, B, P], [B, R, R]], [kill(8, B, "bọ bazan"), gat(110)], GO),
   day("Cầu đá đen", 0, True, "basalt", [[B, B, R], [R, R, R, P], [A, A, A, A, A]], [kill(28), gat(120)], GO),
   day("Giếng khói", 1, False, "lava", [[R, R, R, P], [B, B, B], [M, M, R, R]], [gat(130), kill(26)], GO),
   day("Vách lửa", 2, True, "lava_deep", [[B, B, R], [R, R, R, R], [B, B, P, P]], [kill(30), gat(130)], GO),
   day("Lòng chảo", 4, False, "basalt", [[R, R, B], [B, B, B], [R, R, R, P]], [kill(10, R, "thằn lằn than"), gat(130)], GO),
   day("Tiếng gọi dưới đất", 0, False, "lava", [[B, B, R, P], [R, R, R], [B, R, R]], [kill(30), gat(130)], "Mai có người cần cứu"),
   day("Lồng trên miệng núi", 3, True, "lava_deep", [[R, R, R], [B, B, R], [P, P, P, P]], [dict(type="rescue", target="gam", n=1, text="Cứu người trong lồng"), gat(110)], "Đưa Gầm về làng thôi"),
   day("Rừng đá thuỷ tinh", 1, True, "basalt", [[B, B, B], [R, R, R, P], [B, R, R]], [gat(150), kill(28)], GO),
   day("Dòng lửa đôi", 2, False, "lava", [[R, R, R, R], [B, B, B], [B, B, R]], [kill(32), gat(140)], GO),
   day("Hang tro nóng", 4, True, "lava_deep", [[B, B, R, R], [A, A, A, A, A, A], [B, B, B]], [kill(32), gat(140)], GO),
   day("Bậc thang núi lửa", 0, True, "basalt", [[R, R, R, B], [B, B, B, P], [R, R, R, R]], [kill(34), gat(150)], GO),
   day("Mạch dung nham", 1, False, "lava_deep", [[B, B, B], [R, R, R, R], [B, B, R, R]], [kill(12, B, "bọ bazan"), gat(150)], GO),
   day("Cổng lửa", 2, True, "lava", [[R, R, R, B], [B, B, B, R], [R, R, R, R]], [kill(36), gat(160)], "Đêm mai là Hoả Gầm. Gom cho đủ!"),
   day("Tim Núi Lửa", 4, False, "lava_deep", [[B, B, R], [R, R, R], [B, B, R, R], [P, P, P, P]], [dict(type="heart", target="heart", n=1, text="Tìm Đá Tim thứ tư"), gat(100)], "Về sửa soạn. Đêm nay Hoả Gầm tới!")]),
 "5": dict(sec=110, mult=2.2, hard=3.0, extra=[[W, W], [M, M]], fill=[W, M], gift=dict(wood=100, stone=100), nest=[-1, 8.4],
  ground=dict(g1="#3f7a3a", g2="#4d8b42", d1="#7a6340", d2="#8a724b"), sides=[], tint=[0.82, 0.88, 0.82], fog="#bfe0a8", fogn="#26355c",
  packs=[[W, W], [M, M, R], [R, R, W], [B, R, R]],
  days=[
   day("Đất Xanh", 1, False, "green", [[W, W, W], [M, M, M], ["rock_lizard"] * 4], [gat(160), kill(16)], "Đất tốt quá! Mang đồ về dựng làng"),
   day("Suối trong", 2, True, "green_river", [[W, W, M], [R, R, W], [M, M, M]], [dict(type="gather", target="wood", n=80, text="Gom 80 gỗ dựng nhà mới"), kill(20)], "Đêm mai tàn quân núi lửa kéo tới"),
   day("Đồi gió", 0, False, "green", [[R, R, R], [W, W, M, M], [B, B, R]], [dict(type="gather", target="stone", n=80, text="Gom 80 đá đắp tường"), kill(24)], "Đêm thứ nhất trong ba đêm!"),
   day("Rìa rừng cháy", 1, True, "green", [[R, R, R, P], [B, B, R], [W, W, R, R]], [kill(28), gat(160)], "Đêm thứ hai. Giữ cho vững!"),
   day("Cây cổ thụ", 4, False, "green_river", [[R, R, B], [R, R, R], [B, B, P, P]], [gat(170), kill(28)], "Đêm cuối cùng. Cả làng trông vào cháu!")])}
for q, v in dict(ember_raptor=dict(xp=20, wood=2, stone=1, gold=3), basalt_beetle=dict(xp=24, stone=4, gold=3), ember_pup=dict(xp=10, wood=1, gold=1), raptor_chief=dict(xp=140, stone=18, wood=18, gold=40), basalt_king=dict(xp=200, stone=24, wood=24, gold=60), gum_night=dict(xp=340, gold=200), hoa_gam_night=dict(xp=520, gold=320), hoa_gam_last=dict(xp=700, gold=500)).items(): T["tables"][q] = v
T["free"]["sec"] = 100
T["gum"] = dict(keep=dict(grow=1.12), chase=dict(grow=0.9))
T["allies"] = dict(from_=1, cub=dict(dmg=70, every=1.5), gum=dict(dmg=260, every=2.2), folk=dict(dmg=80, every=1.4))
T["heroes"]["veo"] = dict(name="Vèo", skill="", text="Chạy nhanh hơn 18%. Dùng kỹ năng đang chọn"); T["heroes"]["gam"] = dict(name="Gầm", skill="", text="Khoẻ như đá: thêm 30% máu. Dùng kỹ năng đang chọn")
K = T["talk"]
K["win"] = [["turtle", "Cháu giữ được Đá Tim rồi. Nhưng chân ta mỏi, hang phía trước ta không qua nổi."], ["chief", "Có tiếng bước chân lớn lắm... Một con thú khổng lồ đang chờ ngoài kia!"]]
K["c1"] = [["chief", "Hang Pha Lê đây rồi. Lưng rộng hẳn ra, dựng Lán gỗ với Mỏ đá đi, dân làng sẽ tự xuống khai thác."], ["turtle", "Tối lắm, cháu nhớ bám theo ánh pha lê mà đi. Ta vẫn đi theo sau."]]
K["c8"][0] = ["turtle", "Đá Tim thứ hai ở rất gần. Thạch Vương đang ngồi trên nó. Đêm nay hắn sẽ tới."]
K["c6"] = [["meo", "Hôm nay để tớ đi săn cho! Cậu muốn đổi người thì chạm vào tớ hoặc Bụp trong làng."]]
K["win2"] = [["turtle", "Viên thứ hai... Ta nhớ ra rồi. Ngày xưa quái và người từng sống chung trên lưng bọn ta."], ["roc", "Sống chung? Chuyện đó để sau đã. Kìa, lại có ai đang chờ mình!"]]
K.update({
 "d1": [["chief", "Đồng Tro... Ngày trước nơi này toàn cỏ. Than nóng rơi từ trời, thấy vòng đỏ dưới đất thì tránh ngay nhé."], ["roc", "Có Bếp lửa với Đài pha lê là cháu yên tâm rồi."]],
 "d2": [["chief", "Thằn lằn than chạy nhanh lắm. Nó khom người là sắp lao tới, bước sang ngang mà né."]],
 "d4": [["meo", "Bọ bazan mai cứng như đá. Dùng cung băng hay lửa cho nhanh, đừng đứng gần nó."]],
 "d6": [["bup", "Tớ nghe tiếng huýt sáo trong khe đá. Là Vèo! Con đầu đàn đang canh bạn ấy."]],
 "rescue_veo": [["veo", "Nhanh thật đấy! Tớ là Vèo, kho to mấy tớ cũng xếp gọn được."]],
 "d9": [["turtle", "Đi cùng nhau thế này, đêm nào bọn ta cũng giúp cháu một tay. Cháu cứ lo giữ lều."]],
 "d12": [["chief", "Đá Tim thứ ba nằm ngay sân nhà Gùm. Lấy được nó thì đêm nay hắn chắc chắn mò tới."]],
 "noheart3": [["chief", "Gùm vẫn giữ Đá Tim. Hôm nay cháu tìm lại nhé."]],
 "boss3": [["gum", "Gùm... GÙM! Đói! Trả đá nóng cho Gùm!"]],
 "win3": [["gum", "Gùm... thua. Gùm không xấu. Gùm chỉ sợ núi lửa."], ["roc", "Hắn cũng chạy nạn như mình..."]],
 "gum_keep": [["gum", "Gùm ở lại? Gùm canh đêm! Gùm vui!"]],
 "gum_chase": [["chief", "Hắn đi rồi. Dân tị nạn nghe tin, kéo tới xin ở cùng làng ta."]],
 "e1_4": [["chief", "Tim Núi Lửa. Đất nứt là lửa phun lên, nghe đất rung thì chạy khỏi vệt đỏ ngay."], ["veo", "Lò rèn với lò gạch dựng được rồi đó. Để tớ khuân đồ cho!"]],
 "e2_4": [["chief", "Đêm nào cũng có bạn canh cùng. Cháu không phải giữ làng một mình nữa đâu."]],
 "e8_4": [["veo", "Có người đang đập lồng ầm ầm trên miệng núi. Chỉ có Gầm mới khoẻ vậy thôi!"]],
 "rescue_gam": [["gam", "Tớ là Gầm. Rào nào tớ dựng thì quái khỏi qua."]],
 "e15_4": [["turtle", "Viên Đá Tim cuối ở ngay trong tim núi. Hoả Gầm chính là kẻ làm núi thức giấc."]],
 "noheart4": [["chief", "Hoả Gầm vẫn giữ Đá Tim. Hôm nay cháu tìm lại nhé."]],
 "boss4": [["hoagam", "Lũ tí hon! Núi này, lửa này, đều là của Hoả Gầm!"]],
 "win4": [["hoagam", "Lửa của ta... tắt rồi sao..."], ["roc", "Núi im rồi! Nghe kìa, trời đang gầm. Có ai đó đang bay tới!"]],
 "g1": [["chief", "Đất Xanh... Đúng là Đất Xanh rồi, cháu ơi. Dựng làng mới thôi!"], ["turtle", "Ta kể chuyện này lâu lắm rồi. Giờ cháu thấy ta không nói dối chứ?"]],
 "g3": [["gam", "Khói đen ở phía núi! Tàn quân Hoả Gầm kéo tới."], ["chief", "Phải giữ làng ba đêm liền. Sập lều đêm nào là phải giữ lại từ đêm đầu."]],
 "g5": [["chief", "Đêm cuối cùng. Qua đêm nay là làng ta có nhà."]],
 "boss5": [["hoagam", "Ta... vẫn còn... một tàn lửa!"]],
 "win5": [["chief", "Trời sáng rồi! Tàn lửa tắt hẳn, làng ta có nhà rồi cháu ơi!"]],
 "end_all": [["turtle", "Người và quái, lại sống chung như ngày xưa. Đây mới đúng là Đất Xanh của muôn loài."]],
 "end_ours": [["turtle", "Đất Xanh của riêng ta, yên bình thật. Chỉ là... ta vẫn nhớ tiếng đàn quái con."]],
 "g9": [["roc", "Hôm nay đi đâu chơi đây? Cả Đất Xanh là của mình!"]]})
for q, l in {"c1": ["mammoth", "Bám chắc nhé. Quái mà leo lên, ta lắc một cái là rụng hết."], "d1": ["pangolin", "Tro nóng quá... Nhưng vảy ta dày lắm, cả làng cứ yên tâm ngủ."], "e1_4": ["triceratops", "Đi nhanh lên nào! Ta mong gặp lũ quái lửa từ lâu rồi."], "g1": ["dragon", "Gió ở đây thơm thật. Ta sẽ canh trời cho làng."], "g9": ["deer", "Rễ của ta đã bám xuống đất này. Các con ở lại bao lâu cũng được."]}.items():
    if not any(r[0] == l[0] for r in K[q]): K[q].append(l)
wr("turtle", T)

# ---------------- đêm ----------------
N = rd("nights"); G3 = ["W", "E", "S"]
def night(rows): return [dict(t=float(t), kind=k, n=n, dir=G3[d], gap=round(g, 2)) for t, k, n, d, g in rows]
def build(kinds, big, n0, i):  # một đêm: 6-7 đợt, đổi hướng liên tục, đông dần theo ngày
    o = []; t = 1.0; w = 6 + (i >= 4)
    for q in range(w):
        k = kinds[(q + int(i)) % len(kinds)]; heavy = k in big; n = max(2, round((n0 + i * 0.35) * (0.55 if heavy else 1.0))); o.append((round(t, 1), k, n, (q * 2 + int(i)) % 3, 1.05 if heavy else 0.5)); t += 4.6 if i else 5.2
    return night(o)
def bossn(k, a, b): return night([(1.5, k, 1, 2, 1.6)] + [(t, q, n, d, 0.66) for t, q, n, d in [(16, a, 5, 0), (34, b, 4, 1), (54, a, 5, 1), (74, b, 4, 0), (96, a, 5, 0), (120, b, 4, 1)]])
N["lands"] = {
 "3": [build([P, R, W, B, A], [B, W], 5.0, i * 1.3) for i in range(11)] + [bossn("gum_night", P, R)],
 "4": [build([R, B, P, A, M], [B, M], 8.0, int(i * 0.8)) for i in range(14)] + [bossn("hoa_gam_night", P, R)],
 "5": [build([W, M, "rock_lizard", A], [W, M], 8.0, 1), build([W, R, M, A], [W, M], 8.0, 2), build([R, B, P, W], [B, W], 9.0, 4), build([R, B, P, M, A], [B, M], 10.0, 5), bossn("hoa_gam_last", P, R)]}
N["after"] = build([R, B, W, A, M], [B, W, M], 9.0, 5)
N["hard"].update(cap=13, hp2=0.075, hit2=0.03, land={"3": [0.85, 0.85], "4": [1.4, 1.35], "5": [1.5, 1.4], "6": [1.6, 1.45]})  # qua vùng 2 thì quái đêm khoẻ thêm chậm lại vì bản thân quái mới đã khoẻ
wr("nights", N)

# ---------------- công trình mới ----------------
Bd = rd("buildings"); X = Bd["items"]
def bld(name, icon, model, cost, desc, op, short, text, **k):
    d = dict(name=name, icon=icon, models=[model] * 5, scale=1.0, col=1.0, stand=[1.8, 0.5], yaw=0.25, cost=cost, desc=desc, height=2.8, open=op, open_short=short, open_text=text); d.update(k); return d
X["forge"] = bld("Lò rèn", "fire", "bld_forge", dict(wood=30, stone=45), ["Vũ khí +15%, rèn đồ rẻ hơn 10%", "Vũ khí +30%, rèn đồ rẻ hơn 15%", "Vũ khí +50%, rèn đồ rẻ hơn 20%", "Vũ khí +75%, rèn đồ rẻ hơn 25%", "Vũ khí +100%, rèn đồ rẻ hơn 30%"], "won3", "Hạ Gùm", "Hạ Gùm để mở ô này", weapon=[0.15, 0.30, 0.50, 0.75, 1.0], cheap=[0.10, 0.15, 0.20, 0.25, 0.30],
    add=[[2, "env", "env_wood_pile", [-1.2, 0, 0.7], 0.5, 0.42], [3, "env", "env_brazier", [1.2, 0, 0.6], 0, 0.42], [4, "env", "env_stone_deposit", [-1.1, 0, -0.8], 0.6, 0.36], [5, "env", "env_brazier", [-0.2, 0, 1.4], 0, 0.42], [5, "env", "env_monolith", [1.2, 0, -0.8], 0.3, 0.42]])
X["brick"] = bld("Lò gạch", "shield", "bld_brick", dict(wood=35, stone=50), ["Rào và lều thêm 30% máu", "Rào và lều thêm 55% máu", "Rào và lều thêm 85% máu", "Rào và lều thêm 120% máu", "Rào và lều thêm 160% máu"], "won3", "Hạ Gùm", "Hạ Gùm để mở ô này", tough=[0.30, 0.55, 0.85, 1.20, 1.60],
    add=[[2, "env", "env_wood_pile", [1.2, 0, 0.6], 0.2, 0.42], [3, "env", "env_rock_wall", [-1.2, 0, -0.5], 0.4, 0.32], [4, "env", "env_brazier", [-1.1, 0, 0.8], 0, 0.40], [5, "env", "env_rock_wall", [1.2, 0, -0.7], -0.4, 0.36], [5, "env", "env_monolith", [0, 0, -1.3], 0, 0.40]])
X["bronze"] = bld("Tháp đồng", "target", "bld_bronze", dict(wood=45, stone=60), ["Phun lửa 3 quái, 90 sát thương", "Phun lửa 3 quái, 150 sát thương", "Phun lửa 4 quái, 230 sát thương", "Phun lửa 5 quái, 330 sát thương", "Phun lửa 6 quái, 460 sát thương"], "gam", "Cứu\nGầm", "Cứu Gầm để mở ô này", height=3.6, fire=[[90, 3], [150, 3], [230, 4], [330, 5], [460, 6]], every=2.4, range=10.0,
    add=[[2, "env", "env_brazier", [1.1, 0, 0.7], 0, 0.40], [3, "env", "env_brazier", [-1.1, 0, 0.7], 0, 0.40], [4, "env", "env_monolith", [1.1, 0, -0.7], 0.3, 0.40], [5, "env", "env_monolith", [-1.1, 0, -0.7], -0.3, 0.40]])
X["heart"] = bld("Tượng Tim", "heart_stone", "bld_heart", dict(wood=60, stone=60), ["Phòng thủ, lều và dân mạnh thêm 8%", "Phòng thủ, lều và dân mạnh thêm 14%", "Phòng thủ, lều và dân mạnh thêm 20%", "Phòng thủ, lều và dân mạnh thêm 28%", "Phòng thủ, lều và dân mạnh thêm 36%"], "won4", "Hạ\nHoả Gầm", "Hạ Hoả Gầm để mở ô này", height=3.2, all=[0.08, 0.14, 0.20, 0.28, 0.36],
    add=[[2, "env", "env_fern_cluster", [1.1, 0, 0.8], 0, 0.45], [3, "env", "env_fern_cluster", [-1.1, 0, 0.8], 0, 0.45], [4, "env", "env_quartz", [1.1, 0, -0.7], 0.5, 0.36], [5, "env", "env_quartz", [-1.1, 0, -0.7], 0.2, 0.36]])
Bd["order"] = ["bench", "store", "tower", "fence", "home", "lumber", "quarry", "pen", "kitchen", "spire", "forge", "brick", "bronze", "heart"]
Bd["plots"] = [q for q in Bd["plots"] if q["id"] not in ("forge", "brick", "bronze", "heart")] + [dict(id=i, p=[0, 0]) for i in ("forge", "brick", "bronze", "heart")]
Bd["villagers"]["veo"]["text"] = "Vèo xếp kho giỏi: mang thêm 20 món"; Bd["villagers"]["gam"]["text"] = "Gầm dựng rào giỏi: máu rào thêm 50%"
wr("buildings", Bd)

# ---------------- chỗ khác ----------------
U = rd("unlocks")
for q in U["items"]:
    if q["id"] == "ally": q.update(on=True, text="Quái và người được làng cưu mang sẽ canh đêm cùng cháu.")
wr("unlocks", U)
Mp = rd("map"); Mp["goal"].update(h=760, pts=[[740, 760], [725, 640], [560, 560], [330, 520], [300, 380], [500, 305]]); wr("map", Mp)
print("xong")
