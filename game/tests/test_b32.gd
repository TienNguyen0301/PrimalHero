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
	for k: String in ["d2_dem", "d2_khac", "d3", "d1_buff", "d1_nguon", "d8"]:
		if phan == "" or k.begins_with(phan): await call("_" + k)
	print("B32: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

# ---------------- sân thử ----------------
func _san() -> void:  # xuống đất ngày 3, dọn trống, hero đứng yên không tự đánh
	await fresh(3, {"bench": 1}); await shut(); Progress.s.rua.route = "danger"; tw.leave(); await sec(1.4); await shut(); tw._clear_enemies(); tw._clusters.clear()
	p.health.immune = true; tw.cyc.left = 99999.0
	for x: Node in tw.find_children("*", "CollisionObject3D", true, false):
		if x != p: (x as CollisionObject3D).collision_layer = 0
func _dung(at: Array, giap: float = 0.0) -> void:  # dựng bia không chết, không đi lại, không hồi choáng
	for e: Enemy in tw.enemies.duplicate():  # cả bia cũ lẫn quái tự sinh trong lúc bộ test chạy lâu: để lại thì đạn nảy sang con lạ gần hơn
		if is_instance_valid(e): e.queue_free()
	tw.enemies.clear()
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
		for e: Enemy in tw.enemies.duplicate():
			if not e in bia: tw.enemies.erase(e); e.queue_free()
		for q: Projectile in tw._proj:
			if q.active and q.ally and q.weapon == "" and not ngoc.has(q.id): ngoc[q.id] = q.power
func _so_don(loai: String = "hit") -> int: return don.filter(func(q: Array) -> bool: return q[2] == loai).size()

const DAY := [Vector3(0, 0, -3.6), Vector3(1.3, 0, -3.6), Vector3(-1.3, 0, -3.6), Vector3(0, 0, -4.9), Vector3(1.3, 0, -4.9), Vector3(-1.3, 0, -4.9), Vector3(0, 0, -6.2), Vector3(1.3, 0, -6.2)]
const THUA := [Vector3(-6.4, 0, -3.6), Vector3(-3.2, 0, -3.6), Vector3(0, 0, -3.6), Vector3(3.2, 0, -3.6), Vector3(6.4, 0, -3.6)]  # thưa hơn bán kính nổ 1,9 m của Nỏ: đứng sát thì một phát nổ trúng hết, không còn con để nảy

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
		_cam(vk, 61, 5); await _dung(DAY if vk != "xbow" else THUA); await _nem(vk, 2.2); var goc := float(Data.weapon(vk).base_damage) * Progress.weapon_mult(vk) * 0.35; var l: Array = ngoc.values(); l.sort(); l.reverse()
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

# ---------------- D1: cháy, độc nhận buff đúng nguồn ----------------
func _tick(i: int, tu: int = 0) -> Array: return don.slice(tu).filter(func(q: Array) -> bool: return q[0] == i and q[2] == "burn").map(func(q: Array) -> int: return int(q[1]))
func _toan(l: Array, v: int) -> bool: return not l.is_empty() and l.all(func(x: int) -> bool: return x == v)
func _sach() -> void:  # quên đòn cũ và trạng thái cũ, giữ nguyên bia
	for e: Enemy in bia: e.health.status.clear()
	don.clear()
func _buff(ten: String, vk: String) -> float:  # đặt đúng một loại buff, trả về hệ số sát thương mong đợi (tự cộng tay, không gọi weapon_mult)
	var g := 1.0; var yeu := 1.0; Data.weapons.fam_rule.love = 1.0  # ngày 3 chỉ có Róc, vốn hợp Ná: tắt hệ số hợp, chỉ bật khi thử đúng nó
	if ten in ["ban", "tat"]: Tribe.d().build["bench"].lv = 5; g += 1.2
	if ten in ["nang", "tat"]: Progress.s.upgrades = {"dmg": 5}; g += 0.5
	if ten in ["do", "tat"]:
		for sl: String in Data.gear.slots.keys(): Progress.s.gear = {sl: 35}; if Progress.gear_sum("dmg") > 0.0: break
		ok(Progress.gear_sum("dmg") > 0.0, "có món đồ tăng sát thương"); g += Progress.gear_sum("dmg")
	if ten in ["hop", "tat"] and vk == "sling": Data.weapons.fam_rule.love = 1.15; yeu = 1.15
	return Progress.fam_k(int(Progress.s.weapons[vk])) * g * yeu
func _d1_buff() -> void:
	Data.weapons.crit_chance = -9.0  # bỏ chí mạng, kể cả từ đồ, để so đúng từng đòn
	for vk: String in ["sling", "blow"]:
		for ten: String in ["khong", "ban", "nang", "do", "hop", "tat"]:
			if ten == "hop" and vk == "blow": continue  # chưa có hero nào hợp Ống thổi
			_cam(vk, 41 if vk == "sling" else 21); await _dung([Vector3(0, 0, -3.6)]); var k := _buff(ten, vk); var nen := 5 if vk == "sling" else 7
			await _nem(vk, 1.9); var hit: Array = don.filter(func(q: Array) -> bool: return q[2] == "hit").map(func(q: Array) -> int: return int(q[1])); var don1 := float(Data.weapons.fam[vk].base_damage) * k
			ok(_toan(_tick(0), roundi(nen * k)), "%s, buff %s: mỗi nhịp %s, đúng phải %d" % [vk, ten, _tick(0), roundi(nen * k)])
			ok(hit.size() == 1 and absf(hit[0] - don1) <= 1.0, "%s, buff %s: đòn trực tiếp %s vẫn là %.0f, không nhân hai lần" % [vk, ten, hit, don1])
	for vk: String in ["sling", "blow"]:  # đám cháy của bậc 6 và khói độc của kỹ năng: con đi vào sau cũng ngấm đúng lực
		_cam(vk, 55); await _dung([Vector3(0, 0, -3.6), Vector3(9, 0, 9)]); var k := _buff("ban", vk); await _nem(vk, 0.8); bia[1].global_position = C + Vector3(0.3, 0, -3.6); don.clear(); await _cho_ngoc(1.3)
		ok(_toan(_tick(1), roundi(5 * k)), "%s bậc 6: đất nóng đốt con đi vào sau %s, đúng phải %d" % [vk, _tick(1), roundi(5 * k)])
	_cam("blow", 21); Progress.s.skills = {Data.weapons.fam.blow.skill: 5}; await _dung([Vector3(0, 0, -3.6), Vector3(0.8, 0, -3.6), Vector3(9, 0, 9)]); var kd := _buff("ban", "blow")
	SkillFx.cast(tw, Progress.skill_id()); await _cho_ngoc(3.4); bia[2].global_position = C + Vector3(0.4, 0, -3.6); await _cho_ngoc(1.0)
	ok(_toan(_tick(0), roundi(7 * kd)) and _toan(_tick(2), roundi(7 * kd)), "kỹ năng Ống thổi cấp 5: độc ngấm %s, khói %s, đúng phải %d (không nhân cấp kỹ năng)" % [_tick(0).slice(0, 4), _tick(2), roundi(7 * kd)])
	var sk := float(Data.skills.items[Progress.skill_id()].damage) * Progress.skill_mult() * Progress.fam_k(21) if Data.skills.items[Progress.skill_id()].has("damage") else 0.0
	var dk: Array = don.filter(func(q: Array) -> bool: return q[2] == "skill").map(func(q: Array) -> int: return int(q[1]))
	ok(sk > 0.0 and not dk.is_empty() and dk.all(func(x: int) -> bool: return absf(x - sk) <= 1.0), "đòn trực tiếp của kỹ năng giữ nguyên %s, đúng phải %.0f" % [dk.slice(0, 3), sk])

func _d1_nguon() -> void:
	# vũ khí không gây cháy, độc không được làm mạnh nguồn khác
	_cam("spear", 75); await _dung([Vector3(0, 0, -3.6)]); await _nem("spear", 1.0); don.clear(); bia[0].health.hit(10.0, 1.0, 1.0, false, "fire", "skill"); await _cho_ngoc(1.2)
	ok(_toan(_tick(0), 5), "trúng Lao bậc 8 rồi tháp đồng phun lửa: cháy %s, đúng phải 5" % [_tick(0)])
	_sach(); await _nem("spear", 1.0); don.clear(); bia[0].health.status.apply("burn"); await _cho_ngoc(1.2)
	ok(_toan(_tick(0), 5), "trúng Lao bậc 8 rồi cự thú đốt: cháy %s, đúng phải 5" % [_tick(0)])
	_sach(); await _nem("spear", 1.0); don.clear(); var q: Projectile = tw._free_proj(); q.from_enemy = false; q.ally = true; q.hot = true; q.power = 20.0; q.fire("", "wp_fire_bomb", C + Vector3(0, 4, 0), bia[0].global_position + Vector3.UP * bia[0].mid, 15.0, 0.8, bia[0]); await _cho_ngoc(2.2)
	ok(_toan(_tick(0), 5), "trúng Lao bậc 8 rồi đạn lửa của chòi canh: cháy %s, đúng phải 5" % [_tick(0)])
	Progress.s.weapons = {"blow": 1, "spear": 75}; Progress.s.load = {"stone": "blow", "b1": "spear", "b2": ""}; _sach(); await _nem("spear", 1.0); don.clear(); await _nem("blow", 1.5)
	ok(_toan(_tick(0), 7), "Ống thổi cấp 1 cùng trúng với Lao bậc 8: độc %s, đúng phải 7" % [_tick(0)])
	# hai trạng thái khác nhau trên một con: mỗi thứ theo nguồn của nó
	Progress.s.weapons = {"blow": 1, "sling": 41}; Progress.s.load = {"stone": "blow", "b1": "sling", "b2": ""}; _sach(); await _nem("sling", 0.35); await _nem("blow", 0.75); var kc := roundi(5 * Progress.weapon_mult("sling")); var l := _tick(0)
	ok(l.all(func(x: int) -> bool: return x in [7, kc, kc + 7]) and l.has(7), "Ná bậc 5 đốt, Ống thổi cấp 1 bỏ độc: mỗi nhịp %s, độc vẫn 7, cháy %d" % [l, kc])
	# cùng một trạng thái từ hai nguồn: lấy nguồn mạnh, không cộng; nguồn mạnh hết thì trả về nguồn yếu
	for thu: Array in [[6.0, 2.0], [2.0, 6.0]]:
		await _dung([Vector3(0, 0, -3.6)]); var o := C + Vector3(0, 0, -3.6); Cloud.drop(tw, o, 1.5, 1.4 if thu[0] > 3.0 else 7.0, "poison", thu[0]); Cloud.drop(tw, o, 1.5, 1.4 if thu[1] > 3.0 else 7.0, "poison", thu[1]); await _cho_ngoc(1.3)
		var som := _tick(0); await _cho_ngoc(2.0); var tu := don.size(); await _cho_ngoc(2.5); var muon := _tick(0, tu)
		ok(_toan(som, 42), "khói lực %s chồng nhau: %s, lấy nguồn mạnh 42, không cộng" % [thu, som]); ok(_toan(muon, 14), "khói mạnh tan thì còn %s, đúng phải 14" % [muon])
	await _dung([Vector3(0, 0, -3.6)]); Cloud.drop(tw, C + Vector3(0, 0, -3.6), 1.5, 1.0, "poison", 2.0); Cloud.drop(tw, C + Vector3(0, 0, -3.6), 1.5, 2.0, "poison", 2.0)
	ok(get_tree().get_nodes_in_group("cloud").filter(func(c: Node) -> bool: return not c.is_queued_for_deletion()).size() == 1, "hai đám cùng nguồn vẫn gộp làm một")
	# độc lây khi con mang độc chết
	_cam("blow", 21, 5); Progress.s.equipped = ["blow"]; await _dung([Vector3(0, 0, -3.6), Vector3(0.9, 0, -3.6)]); Progress.s.equipped = ["blow"]; bia[0].health.venom = true; tw._spread(bia[0]); await _cho_ngoc(1.2)
	ok(_toan(_tick(1), roundi(7 * Progress.fam_k(21) * 2.2)), "độc lây sang con bên %s, đúng phải %d" % [_tick(1), roundi(7 * Progress.fam_k(21) * 2.2)])
	# thú cưỡi: lửa theo thú, không theo vũ khí của hero, cũng không làm mạnh độc của hero
	_cam("spear", 75, 5); await _dung([Vector3(0, 0, -3.6)]); Tribe.d().build["pen"] = {"lv": 5, "paid": {}, "broken": false}; Tribe.d().flags["veo"] = true; Progress.s.mounts = {"phoenix": 1}; Progress.s.mount = "phoenix"; tw.perk._q = Data.mounts.items.phoenix.perk; var kb: float = tw.perk._burn(); await _nem("spear", 1.0); don.clear(); tw.perk.ram(bia[0], C, false); await _cho_ngoc(1.2)
	ok(kb > 1.0 and _toan(_tick(0), roundi(5 * kb)), "Phượng Đất húc sau Lao bậc 8: cháy %s, đúng phải %d theo thú" % [_tick(0), roundi(5 * kb)])
	_sach(); tw.perk.ram(bia[0], C, false); await _cho_ngoc(0.1); bia[0].health.status.left.erase("burn"); don.clear(); bia[0].health.status.apply("poison"); await _cho_ngoc(1.2); ok(_toan(_tick(0), 7), "thú húc không làm mạnh độc: %s" % [_tick(0)])
	tw.perk._q = {}; Progress.s.mount = ""
	# quái và hero không bị ảnh hưởng: cháy của hero theo lực 1
	p.health.immune = false; p.health.status.clear(); var mat: Array = []; p.health.damaged.connect(func(v: int, _c: bool, k: String) -> void: if k == "burn": mat.append(v)); p.health.status.apply("burn"); await _cho_ngoc(1.2); ok(mat == [5], "hero dính cháy: mỗi nhịp %s, không nhận buff của vũ khí mình" % [mat]); p.health.immune = true

# ---------------- D8: mô tả bàn chế tạo nói đúng số lần nảy ----------------
func _d8() -> void:
	var ten := ["Ná", "Cung", "Nỏ"]; var d: Array = Data.buildings.items.bench.desc if Data.buildings.has("items") else Tribe.bld("bench").desc; var bad := {}
	for lv in range(1, 6):
		_cam("sling", 1, lv); await _dung(DAY); tw.throw_weapon("sling", p.hand_pos(), bia[0]); var nay := 0
		for q: Projectile in tw._proj: nay = maxi(nay, q.bounce if q.active and q.weapon == "sling" else 0)
		var chu := String(d[lv - 1]); ok(nay == lv - 1, "bàn cấp %d: ná nảy thêm %d" % [lv, nay])
		if nay == 0: ok(not "nảy" in chu, "bàn cấp %d không nói nảy: %s" % [lv, chu]); continue
		ok(ten.all(func(q: String) -> bool: return q in chu) and "nảy thêm %d con" % nay in chu, "bàn cấp %d: '%s' phải nói Ná, Cung, Nỏ nảy thêm %d con" % [lv, chu, nay])
		ok("+%d%%" % roundi(float(Tribe.bld("bench").weapon[lv - 1]) * 100.0) in chu, "bàn cấp %d: vẫn ghi đúng phần trăm sát thương" % lv)
	ok(Data.weapons.fam_order.filter(func(q: String) -> bool: return Data.is_stone(q)).map(func(q: String) -> String: return Data.weapons.fam[q].name.split(" ")[0]).size() == 3, "đúng 3 loại vũ khí biết nảy")
	for lv in [1, 2, 3, 4]:  # thẻ công trình ở làng: đọc cả cấp đang có và cấp kế
		await fresh(20, {"bench": lv}); await shut(); m.show_screen("village"); await sec(0.2); await _soat("làng, bàn cấp %d" % lv, bad); await shut()
	var f := UiKit.bold; var rong := 0.0
	for q: String in d: rong = maxf(rong, f.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x)
	ok(rong < 1080.0 - 60.0, "dòng báo xây xong vừa bề ngang màn hình (%d)" % rong); ok(bad.is_empty(), "không tràn chữ %s" % [bad])
