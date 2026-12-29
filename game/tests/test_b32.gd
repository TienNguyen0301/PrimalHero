extends "res://tests/test_b41.gd"
## Test B3.2: cân bằng 6 vũ khí. Đo bằng hành vi thật trên bia, không gọi hàm mới, nên chạy được cả trên code B3.1 (để thấy đỏ).
## Chạy riêng một phần: -- phan=d2

const MAU := 1000000000
var bia: Array = []
var hon := 0          # số hồn cự thú đã lao ra
var ngoc := {}        # id đạn -> lực, của các viên ngọc
var don: Array = []   # [con thứ mấy, sát thương, loại] mỗi lần bia mất máu
var C := Vector3(12, 0, 24)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(5); Progress.mode = "rua"; SV = "user://test_b32.json"; Progress.store = SaveStore.new(SV); _xoa()
	get_tree().node_added.connect(func(x: Node) -> void: hon += 1 if x is Spirit else 0)
	var phan := ""
	for q in OS.get_cmdline_user_args(): phan = q.trim_prefix("phan=") if q.begins_with("phan=") else phan
	await _san()
	for k: String in ["d2_dem", "d2_khac", "d3"]:
		if phan == "" or k.begins_with(phan): await call("_" + k)
	print("B32: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

# ---------------- sân thử ----------------
func _san() -> void:  # xuống đất ngày 3, dọn trống, hero đứng yên không tự đánh
	await fresh(3, {"bench": 1}); await shut(); Progress.s.rua.route = "danger"; tw.leave(); await sec(1.4); await shut(); tw._clear_enemies(); tw._clusters.clear()
	p.health.immune = true; tw.cyc.left = 99999.0
	for x: Node in tw.find_children("*", "CollisionObject3D", true, false):
		if x != p: (x as CollisionObject3D).collision_layer = 0
func _dung(at: Array, giap: float = 0.0) -> void:  # dựng bia không chết, không đi lại, không hồi choáng
	for e: Enemy in bia:
		if is_instance_valid(e): tw.enemies.erase(e); e.queue_free()
	for q: Projectile in tw._proj: q.stop(); q._back = false
	for x: Node in tw.get_children():
		if x is Cloud or x is Spirit or x is SkillFx: x.queue_free()
	bia = []; don = []; ngoc = {}; hon = 0; Projectile._shots.clear(); tw.cyc.left = 99999.0; p.combat.cancel(); Progress.s.equipped = []; p.skill_left = 99999.0; p.global_position = C
	await get_tree().physics_frame
	for q: Vector3 in at:
		var e: Enemy = tw.spawn("rock_lizard", C + q); e.set_physics_process(false); e.global_position = C + q; e.health.max_hp = MAU; e.health.hp = MAU; e.health.armor = giap; e._stun = 0.0
		var i := bia.size(); bia.append(e); e.health.damaged.connect(func(v: int, _c: bool, k: String) -> void: don.append([i, v, k]))
	await get_tree().physics_frame
func _cam(vk: String, lv: int, ban: int = 0) -> void:  # vũ khí ở ô chính, bàn chế tạo cấp ban, không buff nào khác
	Progress.s.weapons = {vk: lv}; Progress.s.load = {"stone": vk, "b1": "", "b2": ""}; Progress.s.upgrades = {}; Progress.s.gear = {}; Progress.s.equipped = []
	Tribe.d().build["bench"] = {"lv": ban, "paid": {}, "broken": false}
func _nem(vk: String, giay: float) -> void:
	p.global_position = C; tw.throw_weapon(vk, p.hand_pos(), bia[0]); await _cho_ngoc(giay)
func _cho_ngoc(giay: float) -> void:
	for i in roundi(giay * 60.0):
		p.global_position = C; await get_tree().physics_frame
		if m.open: m.open.close()
		for q: Projectile in tw._proj:
			if q.active and q.ally and q.weapon == "" and not ngoc.has(q.id): ngoc[q.id] = q.power
func _so_don(loai: String = "hit") -> int: return don.filter(func(q: Array) -> bool: return q[2] == loai).size()

const DAY := [Vector3(0, 0, -3.6), Vector3(1.3, 0, -3.6), Vector3(-1.3, 0, -3.6), Vector3(0, 0, -4.9), Vector3(1.3, 0, -4.9), Vector3(-1.3, 0, -4.9), Vector3(0, 0, -6.2), Vector3(1.3, 0, -6.2)]

# ---------------- D2: chỉ phát ném gốc được đếm ----------------
func _d2_dem() -> void:
	for vk: String in ["sling", "bow", "xbow", "spear", "rang", "blow"]:
		var da: bool = Data.is_stone(vk)
		for nay in ([0, 1, 2, 3, 4] if da else [4]):
			_cam(vk, 71, nay + 1); await _dung(DAY); var sai: Array = []; var it := 99
			for i in range(1, 13):
				var h0 := _so_don(); await _nem(vk, 0.9 if da else 1.6); it = mini(it, _so_don() - h0)
				if i in [1, 5, 6, 12] and (hon != i / 6 or int(Projectile._shots.get(vk, 0)) != i): sai.append("%d phát: đếm %d, %d hồn" % [i, Projectile._shots.get(vk, 0), hon])
			ok(sai.is_empty(), "%s bậc 8, nảy %d: 1, 5, 6, 12 phát ra 0, 0, 1, 2 hồn %s" % [vk, nay if da else 0, sai])
			if da: ok(it >= nay + 1, "%s nảy %d: mỗi phát vẫn trúng ít nhất %d lượt (%d)" % [vk, nay, nay + 1, it])

func _d2_khac() -> void:
	for nay in 5:  # nội tại Ná: đúng phát 5 và 10, đúng con bị ném
		_cam("sling", 1, nay + 1); await _dung(DAY); var luc: Array = []; var khac := 0
		for i in range(1, 13):
			for e: Enemy in bia: e._stun = 0.0
			await _nem("sling", 0.9)
			if bia[0]._stun > 0.5: luc.append(i)
			khac += bia.slice(1).filter(func(e: Enemy) -> bool: return e._stun > 0.5).size()  # 0,7 giây là choáng; khựng nhẹ khi trúng đòn thì ngắn hơn
		ok(luc == [5, 10] and khac == 0, "ná, nảy %d: choáng ở phát %s, %d con khác bị choáng thừa" % [nay, luc, khac])
	for vk: String in ["sling", "bow", "xbow"]:  # viên ngọc của lần nảy yếu dần ×0,65 như đòn nảy
		_cam(vk, 61, 5); await _dung(DAY); await _nem(vk, 2.2); var goc := float(Data.weapon(vk).base_damage) * Progress.weapon_mult(vk) * 0.35; var l: Array = ngoc.values(); l.sort(); l.reverse()
		var mong: Array = range(5).map(func(i: int) -> float: return goc * pow(0.65, i))
		ok(l.size() == 5 and range(5).all(func(i: int) -> bool: return absf(l[i] - mong[i]) < 0.01), "%s bậc 7, nảy 4: ngọc %s, đúng phải %s" % [vk, l.map(func(x: float) -> int: return roundi(x)), mong.map(func(x: float) -> int: return roundi(x))])
	for vk: String in ["spear", "rang", "blow"]:  # loại không nảy: một viên, lực đủ
		_cam(vk, 61, 5); await _dung(DAY); await _nem(vk, 2.2); var goc := float(Data.weapon(vk).base_damage) * Progress.weapon_mult(vk) * 0.35
		ok(ngoc.size() == 1 and absf(ngoc.values()[0] - goc) < 0.01, "%s bậc 7: một viên ngọc, lực %.0f" % [vk, goc])

# ---------------- D3, D4: tiến hoá không mất phần diện vừa có ----------------
func _d3() -> void:
	var goc := {"sling": [20, 0.8, 0.0], "spear": [30, 1.6, 2.0], "bow": [18, 0.85, 0.0], "xbow": [36, 1.5, 1.2], "rang": [17, 1.6, 1.6], "blow": [15, 1.8, 1.7]}
	for vk: String in Data.weapons.fam_order:
		var f: Dictionary = Data.weapons.fam[vk]; var b := range(1, 9).map(func(t: int) -> Dictionary: return Data.fam_at(vk, t))
		ok([int(f.base_damage), float(f.cooldown), float(f.radius)] == [int(goc[vk][0]), float(goc[vk][1]), float(goc[vk][2])] and b.all(func(d: Dictionary) -> bool: return d.base_damage == f.base_damage and d.cooldown == f.cooldown), "%s: sát thương gốc, hồi, bán kính gốc giữ nguyên ở mọi bậc" % vk)
		ok(is_equal_approx(float(b[6].radius), float(b[5].radius)) and [0, 1, 2, 3, 4, 7].all(func(i: int) -> bool: return is_equal_approx(float(b[i].radius), float(f.radius))), "%s: bậc 7 nổ rộng bằng bậc 6 (%.1f), bậc khác giữ bán kính gốc" % [vk, float(b[6].radius)])
		ok(b.map(func(d: Dictionary) -> int: return int(d.get("chain", 0))) == [0, 0, 0, 3, 2 if vk in ["sling", "bow"] else 0, 0, 0, 0], "%s: giật lan %s" % [vk, b.map(func(d: Dictionary) -> int: return int(d.get("chain", 0)))])
		ok(not b[6].has("cloud") and b[6].element == f.element, "%s: bậc 7 không kèm đất nóng, cháy của bậc 6" % vk)
	for vk: String in ["sling", "bow"]:  # con đầu và 3 con nối đuôi sang ngang, cách nhau 2 m: tên không xuyên được theo hướng đó
		_cam(vk, 41); await _dung([Vector3(0, 0, -3.6), Vector3(2, 0, -3.6), Vector3(4, 0, -3.6), Vector3(6, 0, -3.6)]); await _nem(vk, 1.0)
		var tr: Array = range(4).map(func(i: int) -> int: return don.filter(func(q: Array) -> bool: return q[0] == i and q[2] == "hit").size())
		ok(tr == [1, 1, 1, 0], "%s bậc 5: trúng con đầu, giật sang đúng 2 con kế %s" % [vk, tr])
	for vk: String in Data.weapons.fam_order:  # bia nằm giữa bán kính gốc và bán kính bậc 6
		var r := float(Data.weapons.fam[vk].radius); var x := r + float(Data.enemy("rock_lizard").radius) + 0.35; var tr := {}
		for lv in [55, 61, 71]:
			_cam(vk, lv); await _dung([Vector3(0, 0, -3.6), Vector3(x, 0, -3.6)]); don.clear(); await _nem(vk, 0.7 if Data.is_stone(vk) else (0.75 if vk == "rang" else 1.0))
			var luc := float(Data.weapon(vk).base_damage) * Progress.weapon_mult(vk) * 0.35  # ngọc bậc 7 bay sang con kế: không tính
			tr[lv] = don.any(func(q: Array) -> bool: return q[0] == 1 and q[2] == "hit" and not (lv == 61 and absf(q[1] - luc) < 1.5))
		ok(tr[55] and tr[61] and not tr[71], "%s: bia cách %.2f m trúng ở bậc 6 và 7, không ở bậc 8 %s" % [vk, x, tr])
