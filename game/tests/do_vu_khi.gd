extends Node
## Sân đo vũ khí (B3.1): một vũ khí ở ô chính, bia không chết, chạy đúng code đánh của game. Chỉ đo, không đổi gì trong game.
## vk=<loại> out=<file.jsonl> [bac=1,..,8] [sc=don,giap,...] [seed=1,2] [giay=20] [bt=tran|ban3|ban5] [kieu=danh|kn] [knlv=3]
## lv=40,41: đo đúng các cấp này thay cho bac (bậc tự tính từ cấp)
## phu=<loại>,<loại>: mang thêm hai món ở ô phụ; nhanh=1: nâng "Bắn nhanh" tối đa và đeo bùa cùng bậc (để xem ba món có giành nhau nhịp ra đòn)
## tran: không bàn, không đồ, không nâng cấp, hero không được thưởng "hợp vũ khí" (đặt trống trong bộ nhớ lúc đo).
const BIA := 1000000000
const RA := Vector3(0, 0, 4.0)
var a := {}
var g: TurtleMain
var tw: TurtleWorld
var dmg := {}
var trung := {}
var bia: Array[Enemy] = []
var goc := Vector3.ZERO

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); a[k[0]] = k[1]
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://dovk_%d.json" % OS.get_process_id())
	for f: String in Data.weapons.fam: Data.weapons.fam[f].hero = ""  # bỏ thưởng hợp hero để 6 loại so ngang nhau
	Data._fam.clear()
	_luu(1, 1, "sling", 1, 0)
	g = TurtleMain.new(); add_child(g); tw = g.tw
	await _cho(90)
	if g.open: g.open.close()
	for o: Node in tw.find_children("*", "CollisionObject3D", true, false):
		if o != tw.player: (o as CollisionObject3D).collision_layer = 0  # sân trống: không vật cản
	goc = tw.player.global_position
	var f := FileAccess.open(a.out, FileAccess.WRITE)
	var vk: String = a.vk; var kieu: String = a.get("kieu", "danh")
	for bt: String in String(a.get("bt", "tran")).split(","):
		for bac: String in (String(a.lv) if a.has("lv") else String(a.get("bac", "1,2,3,4,5,6,7,8"))).split(","):
			for sc: String in String(a.get("sc", "don,giap,chay,hang6,nhom5,nhom20,bay50,trum")).split(","):
				for s: String in String(a.get("seed", "1,2")).split(","):
					var x := int(bac) - 1; var theo: bool = a.has("lv")
					var r: Dictionary = await _luot(vk, x / 10 + 1 if theo else x + 1, sc, int(s), bt, kieu, x % 10 + 1 if theo else 5)
					f.store_line(JSON.stringify(r))
	f.close(); print("XONG ", vk); get_tree().quit()

func _cho(n: int) -> void:
	for i in n: _mo(); await get_tree().physics_frame

func _mo() -> void:  # bảng thông báo bật lên (mở bậc, món mới) làm game tạm dừng: đóng ngay
	if g and g.open: g.open.close()
	get_tree().paused = false

func _luu(bac: int, cap: int, vk: String, knlv: int, ban: int) -> void:
	var o := SaveStore.fresh(); o.settings.music = 0.0; o.settings.sfx = 0.0; var G: Array = Data.weapons.fam_rule.gate
	for k in bac - 1: o.rua.flags[G[k][0]] = true
	o.rua.flags["gate"] = bac
	o.weapons = {vk: (bac - 1) * 10 + cap}; o.load = {"stone": vk, "b1": "", "b2": ""}; o.equipped = [vk]; o.gear = {}; o.upgrades = {}
	o.skills = {Data.weapons.fam[vk].skill: knlv}
	for i in String(a.get("phu", "")).split(",", false).size():
		var w: String = String(a.phu).split(",")[i]; o.weapons[w] = o.weapons[vk]; o.load["b%d" % (i + 1)] = w; o.equipped.append(w)
	if a.get("nhanh", "0") == "1": o.upgrades = {"rate": 5}; o.gear = {"neck": o.weapons[vk]}
	if ban > 0: o.rua.build["bench"] = {"lv": ban, "paid": {}, "broken": false}
	Progress.s = o; Progress.pending_levels = 0

func _don() -> void:  # dọn mọi thứ của lượt trước: bia, đạn, khói, hồn, kỹ năng
	tw.player.combat.cancel(); tw.player.combat.cd = {}; tw.player.combat.shots = 0
	for e: Enemy in bia:
		if is_instance_valid(e): tw.enemies.erase(e); e.queue_free()
	bia.clear()
	for p: Projectile in tw._proj: p.stop(); p._back = false
	for n: Node in tw.get_children():
		if n is Cloud or n is Spirit or n is SkillFx: n.queue_free()
	Projectile._shots.clear()
	await _cho(3)

func _cho_bia(p: Vector3, loai: String = "rock_lizard", giap: float = 0.0) -> Enemy:
	var e: Enemy = tw.spawn(loai, goc + p); e.set_physics_process(false); e.global_position = goc + p
	e.health.max_hp = BIA; e.health.hp = BIA; e.health.armor = giap; e.health.tough = bool(e.def.get("boss", false))
	var i := bia.size(); bia.append(e)
	e.health.damaged.connect(func(v: int, _c: bool, k: String) -> void: dmg[k] = int(dmg.get(k, 0)) + v; trung[i] = int(trung.get(i, 0)) + 1)
	return e

func _xep(sc: String) -> void:
	match sc:
		"don", "chay": _cho_bia(RA)
		"giap": _cho_bia(RA, "rock_lizard", 60.0)
		"trum": _cho_bia(RA, "gum_night", 60.0)
		"hang6":
			for i in 6: _cho_bia(Vector3(0, 0, 2.2 + 0.7 * i))
		"nhom5":
			for q: Vector2 in [Vector2.ZERO, Vector2(1.1, 0), Vector2(-1.1, 0), Vector2(0, 1.1), Vector2(0, -1.1)]: _cho_bia(RA + Vector3(q.x, 0, q.y))
		"nhom20":
			for i in 20: _cho_bia(Vector3(-2.2 + 1.1 * (i % 5), 0, 2.2 + 1.0 * (i / 5)))
		"bay50":  # vây quanh hero, xoắn ốc từ 1,8 m tới 5,5 m
			for i in 50: var r := sqrt(lerpf(1.8 * 1.8, 5.5 * 5.5, i / 49.0)); var t := i * 2.39996; _cho_bia(Vector3(cos(t) * r, 0, sin(t) * r))

func _luot(vk: String, bac: int, sc: String, s: int, bt: String, kieu: String, cap: int = 5) -> Dictionary:
	await _don()
	var knlv := int(a.get("knlv", "3")); var ban: int = {"tran": 0, "ban3": 3, "ban5": 5}[bt]
	_luu(bac, cap, vk, knlv, ban); seed(s * 7919 + bac)
	var pl := tw.player; pl.global_position = goc; pl.health.immune = true; pl.move_input = Vector2.ZERO
	pl.combat.set_physics_process(kieu == "danh"); pl.skill_left = 1e9 if kieu == "danh" else 0.0
	_xep(sc); dmg = {}; trung = {}
	var giay := float(a.get("giay", "20")) if kieu == "danh" else 9.0
	await _cho(2)
	if kieu == "kn": pl.use_skill()
	var n := roundi(giay * 60.0)
	for i in n:
		if sc == "chay" and not bia.is_empty():  # bia chạy vòng quanh hero, tốc độ bằng Thằn Lằn Đá
			var t := i / 60.0 * 2.6 / RA.z; bia[0].global_position = goc + Vector3(sin(t) * RA.z, 0, cos(t) * RA.z)
		pl.global_position = goc; _mo()
		await get_tree().physics_frame
	if kieu == "danh" and pl.combat.shots == 0: push_error("SÂN ĐO HỎNG: không ném phát nào"); print("SCRIPT ERROR sân đo %s bậc %d %s" % [vk, bac, sc]); get_tree().quit(1)
	var tong := 0
	for k: String in dmg: tong += int(dmg[k])
	return {"vk": vk, "bac": bac, "cap": (bac - 1) * 10 + cap, "sc": sc, "seed": s, "bt": bt, "kieu": kieu, "knlv": knlv, "giay": giay, "tong": tong, "loai": dmg.duplicate(), "so_bia": bia.size(), "bia_trung": trung.size(),
		"cu_trung": trung.values().reduce(func(x: int, y: int) -> int: return x + y, 0), "so_nem": pl.combat.shots, "toi_dich": Projectile._shots.duplicate(), "cd_tung_mon": Progress.s.equipped.reduce(func(d: Dictionary, q: String) -> Dictionary: d[q] = Progress.weapon_cd(q); return d, {}), "moi_phat": float(Data.weapon(vk).base_damage) * Progress.weapon_mult(vk), "cd": Progress.weapon_cd(vk),
		"ct_hero_dps": Progress.hero_dps(), "ct_skill_dps": Progress.skill_dps(), "luc_chien": Progress.power(), "kn_hoi": Progress.skill_cd()}
