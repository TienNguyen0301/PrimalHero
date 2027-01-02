extends Node
## Năm kiểu đánh mới (Lao chông, Tên xâu, Xoáy quanh, Vệt độc, Tên ép): luật, việc mở khoá, bản lưu, sát thương thật so với gốc, màn chọn. KHÔNG chứng minh vui.
class San extends World:
	var story: Node
const W := {"chong": "spear", "xau": "bow", "quy": "rang", "vet": "blow", "ep": "xbow"}
const GIAY := 24.0
var n := 0
var hong := 0
var w: San
var g: TurtleMain
var tuong: StaticBody3D
var _chay := false
func ok(b: bool, t: String) -> void:
	n += 1
	if not b: hong += 1; print("HONG: ", t)
func _cho(s: float) -> void:
	for i in maxi(1, int(s * 60.0)): await get_tree().physics_frame
func _ready() -> void: process_mode = Node.PROCESS_MODE_ALWAYS; _lam.call_deferred()
func _physics_process(_d: float) -> void:  # "đang chạy" mà đứng tại chỗ: cần vận tốc thật, vị trí giữ nguyên để đo
	if w and w.player: w.player.move_input = Vector2.RIGHT if _chay else Vector2.ZERO; w.player.global_position = Vector3.ZERO

func _san(id: String, v: String) -> void:  # sân trống, một người cầm đúng một món ở ô chính
	if w: w.queue_free(); await get_tree().process_frame; await get_tree().process_frame
	_chay = false; tuong = null; Stance.reset(); Stance.trial = ""
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://test_kieu.json"); Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0
	Progress.s.weapons = {"sling": 1}; Progress.s.weapons[id] = 1; Progress.carry_at("stone", id); Progress.s.equipped = [id]
	if v != "goc": Side.own(v); Side.wear(id, v)
	w = San.new(); add_child(w); w.zone = "forest"; w.guide.process_mode = Node.PROCESS_MODE_DISABLED; w.root = Node3D.new(); w.add_child(w.root)
	w.player = Player.new(); w.player.setup(w, "roc"); w.add_child(w.player); w.player.health.immune = true; w.player.skill_left = 9999.0
func _quai(p: Vector3, kind: String = "rock_lizard", hp: int = 999999) -> Enemy:
	var e := w.spawn(kind, p); e.health.max_hp = hp; e.health.hp = hp; e.health.armor = 0.0; e.set_physics_process(false); return e
func _mat(e: Enemy) -> int: return e.health.max_hp - e.health.hp
func _tuong(z: float) -> void:  # vách ngang ở z, sau lưng lũ quái (nhìn từ người ném)
	tuong = StaticBody3D.new(); tuong.collision_layer = 1; var c := CollisionShape3D.new(); var b := BoxShape3D.new(); b.size = Vector3(14, 3, 0.5); c.shape = b; c.position.y = 1.5; tuong.add_child(c); w.root.add_child(tuong); tuong.position.z = z
func _ban(id: String, e: Enemy) -> void:  # đúng một phát thật rồi chờ nó xong
	w.player.combat.set_physics_process(false); w.player.combat.cancel(); Projectile.next = {}
	var mode := Stance.style()
	if mode != "": Projectile.next["mode"] = mode
	w.throw_weapon(id, w.player.hand_pos(), e); Projectile.next = {}; await _cho(1.6)

# ---------------- đo sức: bắn thật qua CombatController ----------------
const HINH := {"một": [Vector3(0, 0, -3.5)], "đàn": [Vector3(0, 0, -3.5), Vector3(0.75, 0, -3.9), Vector3(-0.75, 0, -3.9), Vector3(0.4, 0, -4.7), Vector3(-0.4, 0, -4.7)],
	"hàng": [Vector3(0, 0, -2.6), Vector3(0, 0, -3.4), Vector3(0, 0, -4.2), Vector3(0, 0, -5.0), Vector3(0, 0, -5.8)],
	"một sát": [Vector3(0, 0, -2.0)], "đàn sát": [Vector3(0, 0, -2.0), Vector3(0.7, 0, -2.3), Vector3(-0.7, 0, -2.3), Vector3(0.4, 0, -2.9), Vector3(-0.4, 0, -2.9)],
	"một gót": [Vector3(-1.2, 0, 0)], "đàn gót": [Vector3(-1.2, 0, 0), Vector3(-1.7, 0, 0.35), Vector3(-1.7, 0, -0.35), Vector3(-1.0, 0, 0.45), Vector3(-1.0, 0, -0.45)]}
## cach: "" đứng yên; "chay" vừa chạy vừa đánh; "du" mỗi lần có bẫy mới thì cho cả đàn chạy ra rồi chạy vào; "vach" có vách sau lưng quái
func _suc(id: String, v: String, hinh: String, cach: String = "") -> float:
	seed(11); await _san(id, v)
	if v == "goc": for k: String in ["xau", "quy", "vet", "ep"]: Side.own(k)  # đã có sẵn: tiếng mừng lúc mở không làm lệch số ngẫu nhiên giữa hai lần đo
	var l: Array[Enemy] = []
	for p: Vector3 in HINH[hinh]: l.append(_quai(p))
	if cach == "vach": _tuong((l.map(func(e: Enemy) -> float: return e.global_position.z).min()) - 1.0)
	_chay = cach == "chay"; var da: Dictionary = {}
	for i in int(GIAY * 60.0):
		await get_tree().physics_frame
		for e in l:
			if e.health.hp < 500000: e.health.hp += 400000; da[e] = int(da.get(e, 0)) + 400000
		if cach == "du":
			for t: Node in get_tree().get_nodes_in_group("chong"):
				if t.has_meta("du") or t.is_queued_for_deletion(): continue
				var buoc: int = t.get_meta("buoc", 0); t.set_meta("buoc", buoc + 1)
				var tr := t as SpearTrap
				if buoc == 12: for k in l.size(): l[k].global_position += Vector3(8, 0, 0)  # chạy ra khỏi chỗ lao vừa rơi
				if buoc == 20: tr._in.clear()
				if buoc == 21: for k in l.size(): l[k].global_position -= Vector3(8, 0, 0); t.set_meta("du", true)  # cả đàn chạy qua bẫy đúng một lần
	var s := 0.0
	for e in l: s += _mat(e) + int(da.get(e, 0))
	return s / GIAY

func _lam() -> void:
	Data.b4x.on["variant"] = true; var t0 := Time.get_ticks_msec()
	await _luat(); await _viec(); await _do(); await _hinh(); await _man()
	print("mất %.1f giây" % ((Time.get_ticks_msec() - t0) / 1000.0)); DirAccess.remove_absolute("user://test_kieu.json"); print("test_kieu: %d test, %d hong" % [n, hong]); get_tree().quit(1 if hong else 0)

func _luat() -> void:
	for v: String in W:
		ok(Side.weapon_of(v) == W[v] and Side.kinds(W[v])[0] == "goc", "%s: dữ liệu có gốc và kiểu" % v)
		await _san(W[v], v); ok(Stance.style() == v, "%s: đeo được, đang cầm thì chạy" % v)
		Progress.carry_at("stone", "sling"); ok(Stance.style() == "", "%s: không ở ô chính thì thôi" % v)
		await _san(W[v], v); Data.b4x.on["variant"] = false; ok(Stance.style() == "", "%s: tắt công tắc là hết" % v); Data.b4x.on["variant"] = true
	# --- Lao chông ---
	await _san("spear", "chong"); var base := float(Data.weapon("spear").base_damage) * Progress.weapon_mult("spear"); var q := Side.kind("spear", "chong")
	var dung := _quai(Vector3(0, 0, -3)); var ngoai := _quai(Vector3(5, 0, -3)); var tr := SpearTrap.plant(w, "spear", Vector3(0, 0, -3), Vector3.FORWARD)
	await _cho(0.2); ok(_mat(dung) == 0, "bẫy: con đứng sẵn lúc cắm không ăn thêm")
	ngoai.global_position = Vector3(0.5, 0, -3); await _cho(0.5); ok(absi(_mat(ngoai) - roundi(base * float(q.trap))) <= 1, "bẫy: chạy vào ăn ~30%% đòn lao (%d / %.0f)" % [_mat(ngoai), base])
	var m0 := _mat(ngoai); ngoai.global_position = Vector3(5, 0, -3); await _cho(0.2); ngoai.global_position = Vector3(0, 0, -3); await _cho(0.3); ok(_mat(ngoai) == m0, "bẫy: mỗi con một lần")
	await _cho(2.2); ok(not is_instance_valid(tr), "bẫy: tan sau 3 giây")
	await _san("spear", "chong"); var e := _quai(Vector3(0, 0, -3)); w.player.combat.set_physics_process(true); await _cho(1.9); ok(get_tree().get_nodes_in_group("chong").size() >= 1 and _mat(e) > 0, "đứng ném nặng thì lao cắm lại")
	await _san("spear", "chong"); e = _quai(Vector3(0, 0, -3.5)); _chay = true; await _cho(2.5); ok(get_tree().get_nodes_in_group("chong").is_empty() and _mat(e) > 0, "đang chạy ném thường: không cắm bẫy")
	# --- Tên xâu ---
	await _san("bow", "xau"); var l: Array[Enemy] = []
	for i in 5: l.append(_quai(Vector3(0, 0, -2.0 - i * 0.9)))
	var lech := _quai(Vector3(2.5, 0, -3.0)); base = float(Data.weapon("bow").base_damage) * Progress.weapon_mult("bow"); q = Side.kind("bow", "xau")
	Progress.s.upgrades = {}; seed(3); await _ban("bow", l[0]); var d := l.map(func(x: Enemy) -> int: return _mat(x));
	ok(d.slice(0, 4).all(func(x: int) -> bool: return x > 0) and d[4] == 0 and _mat(lech) == 0, "xuyên tối đa bốn con thẳng hàng: %s" % [d])
	ok(d[1] < d[2] and d[2] < d[3], "con sau đau hơn con trước: %s" % [d]); ok(absf(d[0] / base - float(q.first)) < 0.1 or d[0] / base > 1.2, "con đầu yếu đi (%d / %.0f)" % [d[0], base])
	# --- Xoáy quanh ---
	await _san("rang", "quy"); l.clear()
	for p: Vector3 in [Vector3(2.2, 0, 0), Vector3(-2.2, 0, 0), Vector3(0, 0, 2.2), Vector3(0, 0, -2.2)]: l.append(_quai(p))
	var xa := _quai(Vector3(0, 0, -5.5)); base = float(Data.weapon("rang").base_damage) * Progress.weapon_mult("rang"); await _ban("rang", l[3])
	ok(l.all(func(x: Enemy) -> bool: return _mat(x) >= roundi(base * 1.9) and _mat(x) <= roundi(base * 2.1 * 1.5 + 1)) and _mat(xa) == 0, "quay một lượt: mỗi con quanh người ăn đúng một lần, con ở xa không: %s" % [l.map(func(x: Enemy) -> int: return _mat(x))])
	await _san("rang", "quy"); xa = _quai(Vector3(0, 0, -5.5)); w.player.combat.set_physics_process(true); await _cho(2.0); ok(w.player.combat.shots == 0, "chưa ai sát thì giữ trong tay")
	xa.global_position = Vector3(0, 0, -2.0); await _cho(0.6); ok(w.player.combat.shots == 1, "chạy sát là quay ngay")
	# --- Vệt độc ---
	await _san("blow", "vet"); _quai(Vector3(0, 0, -5)); w.player.combat.set_physics_process(true); var may := func() -> int: return w.get_children().filter(func(x: Node) -> bool: return x is Cloud and (x as Cloud).dmg > 0.0).size()
	await _cho(2.0); ok(may.call() == 0, "đứng yên không rải"); _chay = true; await _cho(0.45); ok(may.call() == 0, "chạy chưa đủ 0,6 giây chưa rải"); await _cho(0.35); ok(may.call() == 1, "chạy đủ thì rải một vũng"); await _cho(1.2); ok(may.call() == 2, "cứ 1,2 giây thêm vũng"); _chay = false; await _cho(2.6); ok(may.call() == 0, "vũng sống 2 giây")
	# --- Tên ép ---
	base = float(Data.weapon("xbow").base_damage); q = Side.kind("xbow", "ep")
	await _san("xbow", "ep"); base *= Progress.weapon_mult("xbow"); e = _quai(Vector3(0, 0, -3)); seed(5); await _ban("xbow", e); var khong := _mat(e); ok(e._stun < 0.5, "không đập gì thì không choáng")
	await _san("xbow", "ep"); _tuong(-4.0); e = _quai(Vector3(0, 0, -3)); seed(5); await _ban("xbow", e); var co := _mat(e); ok(e._stun >= 0.9, "đập vách thì choáng 1 giây")
	ok(absf(float(co) / khong - (1.0 + float(q.up)) / (1.0 - float(q.down))) < 0.08 and absf(khong / base - float(q.k) * 0.9) < 0.06, "đập +30%%, không đập -10%%: %d / %d (gốc %.0f)" % [co, khong, base])
	await _san("xbow", "ep"); _tuong(-4.6); var boss := _quai(Vector3(0, 0, -3)); boss.def = boss.def.duplicate(); boss.def["boss"] = true; seed(5); await _ban("xbow", boss)
	ok(boss._stun <= 0.0 and boss._push == Vector3.ZERO and absf(_mat(boss) / base - float(q.k)) < 0.06, "trùm không choáng, không hất, không cộng trừ")

func _viec() -> void:
	await _san("blow", "goc"); ok(Side.need("vet") == 8 and Side.need("ep") == 8 and not Side.has("vet"), "hai kiểu mở bằng việc")
	var giet := func(doc: bool) -> void:
		var e := _quai(Vector3(0, 0, -3), "rock_lizard", 5)
		if doc: e.health.status.apply("poison")
		e.health.hit(999, 1.0, 1.0, false)
	giet.call(true); ok(Side.done("vet") == 0, "đứng yên hạ thì không đếm")
	_chay = true; await _cho(0.3); giet.call(false); ok(Side.done("vet") == 0, "không dính độc thì không đếm")
	Progress.carry_at("stone", "sling"); giet.call(true); ok(Side.done("vet") == 0, "ống thổi không ở ô chính thì không đếm"); Progress.carry_at("stone", "blow")
	for i in 7: giet.call(true)
	ok(Side.done("vet") == 7 and not Side.has("vet"), "đếm tới 7"); giet.call(true); ok(Side.has("vet"), "con thứ 8 thì có Vệt độc"); giet.call(true); ok(Side.done("vet") == 8, "có rồi thì thôi đếm")
	await _san("xbow", "goc"); _tuong(-4.0)
	var e0 := _quai(Vector3(0, 0, -3)); await _ban("xbow", e0); ok(Side.done("ep") == 1, "nỏ gốc hất đập vách cũng đếm"); ok(e0._stun < 0.5, "nỏ gốc không choáng"); await _ban("xbow", e0); ok(Side.done("ep") == 1, "một con chỉ tính một lần")
	for i in 7:
		w.enemies.erase(e0); e0.queue_free(); e0 = _quai(Vector3(0, 0, -3)); await _ban("xbow", e0)
	ok(Side.has("ep"), "tám con thì có Tên ép")
	# Cung: 12 mũi tên trúng từ hai con (nội tại xuyên của gốc cũng tính)
	await _san("bow", "goc"); ok(Side.need("xau") == 12 and Side.need("quy") == 10, "Cung, Boomerang cũng mở bằng việc")
	var truoc := _quai(Vector3(0, 0, -3)); await _ban("bow", truoc); ok(Side.done("xau") == 0, "tên trúng một con thì không đếm"); _quai(Vector3(0, 0, -4.2))
	await _ban("bow", truoc); ok(Side.done("xau") == 1, "một mũi trúng hai con đếm một lần")
	for i in 11: await _ban("bow", truoc)
	ok(Side.has("xau") and Side.done("xau") == 12, "đủ 12 mũi thì có Tên xâu")
	# Boomerang: 10 con hạ bằng boomerang khi đứng cách hero không quá 2,5 m
	await _san("rang", "goc"); var xa_ := _quai(Vector3(0, 0, -5), "rock_lizard", 5); await _ban("rang", xa_); ok(Side.done("quy") == 0, "hạ ở xa không đếm")
	var tay := _quai(Vector3(0, 0, -2), "rock_lizard", 5); tay.health.hit(999, 1.0, 1.0, false); ok(Side.done("quy") == 0, "không phải boomerang hạ thì không đếm")
	for i in 10: await _ban("rang", _quai(Vector3(0, 0, -2), "rock_lizard", 5))
	ok(Side.has("quy") and Side.done("quy") == 10, "đủ 10 con thì có Xoáy quanh (%d)" % Side.done("quy"))
	# --- bản lưu ---
	var xau := {"variant": {"own": [], "on": {}, "deed": {"vet": 3.0, "ep": "x", "a": -1.0}}}; Side.clean(xau); ok(xau.variant.deed == {"vet": 3.0}, "việc: số sai thì bỏ")
	xau = {"variant": {"own": ["quy"], "on": {"rang": "quy"}, "deed": 7}}; Side.clean(xau); ok(not xau.variant.has("deed") and xau.variant.own == ["quy"], "việc: cả khối sai kiểu thì bỏ khối đó")
	await _san("blow", "goc"); Side.deed("vet", w); Progress.s.rua.variant.deed["vet"] = 3; Progress.commit(); var f: Dictionary = Progress.store.load_save().data
	ok(int(f.rua.variant.deed.vet) == 3 and int(f.schema_version) == 3, "xuống đĩa, schema vẫn 3")

func _do() -> void:
	print("SÁT THƯƠNG MỖI GIÂY (%d giây đo), tỉ lệ so với gốc cùng đội hình" % int(GIAY))
	# [kiểu, đội hình, cách chơi đúng, cách đứng của gốc, tính vào ngưỡng]
	var bang := [["chong", "một", "du", true], ["chong", "đàn", "du", true], ["chong", "một", "", false], ["xau", "một", "", true], ["xau", "hàng", "", true], ["xau", "đàn", "", false],
		["quy", "một sát", "", true], ["quy", "đàn sát", "", true], ["vet", "một gót", "chay", true], ["vet", "đàn gót", "chay", true], ["vet", "một", "", false], ["ep", "một", "vach", true], ["ep", "đàn", "vach", true], ["ep", "một", "", false]]
	var goc: Dictionary = {}; var tis: Dictionary = {}
	for q: Array in bang:
		var v: String = q[0]; var id: String = W[v]; var cach: String = q[2]; var k := "%s|%s|%s" % [id, q[1], cach]
		if not goc.has(k): goc[k] = await _suc(id, "goc", q[1], "" if cach == "du" else cach)
		var s: float = await _suc(id, v, q[1], cach); var ti: float = s / float(goc[k])
		print("  %-5s %-8s %-5s gốc %6.1f  kiểu %6.1f  = %.2f %s" % [v, q[1], cach, goc[k], s, ti, "" if q[3] else "(chơi lệch, chỉ để xem)"])
		if q[3]: ok(ti >= 0.88 and ti <= 1.12, "%s %s: trong ±12%% (%.2f)" % [v, q[1], ti]); tis[v] = tis.get(v, []) + [ti]
	for v: String in W: ok((tis[v] as Array).size() == 2 and (tis[v] as Array).min() <= 1.0, "%s: không hơn gốc ở cả hai phép (%s)" % [v, tis[v]])
	for v: String in W:  # gốc y như trước: bật hay tắt công tắc ra cùng một con số
		var h := "một sát" if v == "quy" else "đàn"; var a: float = await _suc(W[v], "goc", h)
		Data.b4x.on["variant"] = false; var b: float = await _suc(W[v], "goc", h); Data.b4x.on["variant"] = true; ok(is_equal_approx(a, b), "%s gốc không đổi (%.1f / %.1f)" % [W[v], a, b])

func _hinh() -> void:  # chạy cả phần vẽ một lượt mỗi kiểu, để lỗi trong lúc vẽ không lọt
	Juice.khong_man = true
	for v: String in W:
		await _san(W[v], v); var l: Array[Enemy] = []
		for i in 3: l.append(_quai(Vector3(0, 0, -2.0 - i * 0.9)))
		if v == "ep": _tuong(-4.6)
		_chay = v == "vet"; w.player.combat.set_physics_process(true); await _cho(2.6)
		if v == "chong": l[0].global_position = Vector3(6, 0, 0); var t := SpearTrap.plant(w, "spear", Vector3(0, 0, -2), Vector3.FORWARD); l[0].global_position = Vector3(0, 0, -2); await _cho(0.4); ok(t._in.size() >= 1, "vẽ bẫy")
		ok(w.player.combat.shots > 0, "%s: đánh được khi có hình" % v)
	Juice.khong_man = false

func _man() -> void:
	if w: w.queue_free(); w = null; await get_tree().process_frame
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://test_kieu.json"); Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); Progress.s.tutorial = 2
	Progress.pending_levels = 0
	preload("res://scripts/b4x/vao_ngay.gd").dung(9); Progress.load_source = "main"; g = TurtleMain.new(); add_child(g); await _cho(2.0); await _dong()
	for id: String in Data.weapons.fam_order: Progress.s.weapons[id] = maxi(1, int(Progress.s.weapons.get(id, 1)))
	Progress.carry_at("stone", "sling"); g._side({}); await _cho(0.5); var s := g.open as SideScreen; ok(s != null, "mở màn cổng")
	if s == null: print("đang mở: ", g.open, " ", g.open.get_script().resource_path if g.open else ""); return
	for id: String in Data.weapons.fam_order: ok(s.find_child("w_" + id, true, false) != null, "có hình món %s" % id)
	for id: String in Data.weapons.fam_order:
		(s.find_child("w_" + id, true, false) as Button).pressed.emit(); await _cho(0.4)
		var cards := Side.kinds(id).map(func(v: String) -> Node: return s.find_child("k_" + v, true, false)); ok(cards.all(func(c: Node) -> bool: return c != null), "%s: đủ thẻ" % id)
		for c: Control in cards:
			var r := c.get_global_rect()
			for lb: Label in c.find_children("*", "Label", true, false):
				var q := lb.get_global_rect(); var need := lb.get_theme_font("font").get_string_size(lb.text, HORIZONTAL_ALIGNMENT_LEFT, -1, lb.get_theme_font_size("font_size")).x
				ok(need <= r.size.x - 20.0 and q.position.x >= r.position.x - 1.0 and q.end.x <= r.end.x + 1.0 and q.end.y <= r.end.y + 1.0, "%s: chữ '%s' nằm trong thẻ (%.0f / %.0f)" % [c.name, lb.text, need, r.size.x])
		var row := s.find_child("kieu", true, false) as Control; ok(row.get_global_rect().end.x <= 1080.0 and row.get_global_rect().position.x >= 0.0, "%s: hàng thẻ trong màn" % id)
	(s.find_child("w_blow", true, false) as Button).pressed.emit(); await _cho(0.3)
	ok(s.find_child("viec", true, false) != null and (s.find_child("viec", true, false) as Label).text == "0/8", "kiểu mở bằng việc hiện 0/8")
	(s.find_child("k_vet", true, false) as Button).pressed.emit(); await _cho(0.2); ok(s.get_node_or_null("warn") != null and Progress.main_weapon() == "sling", "chạm thiếu thì báo, không đổi gì")
	(s.find_child("w_rang", true, false) as Button).pressed.emit(); await _cho(0.3); ok((s.find_child("viec", true, false) as Label).text == "0/10", "Xoáy quanh hiện 0/10")
	Side.own("xau"); (s.find_child("w_bow", true, false) as Button).pressed.emit(); await _cho(0.3); (s.find_child("k_xau", true, false) as Button).pressed.emit(); await _cho(0.3)
	ok(Progress.main_weapon() == "bow" and Stance.style() == "xau", "chọn kiểu thì cầm món đó lên"); s.use("goc"); await _cho(0.3); ok(Stance.style() == "" and Progress.main_weapon() == "bow", "đổi về gốc")
	g.queue_free(); get_tree().paused = false
func _dong() -> void:
	for i in 8:
		if g.open == null: return
		var s: Variant = g.open; s.close()
		if s is TurtleTalk and (s.then as Callable).is_valid(): s.then.call()
		await _cho(0.1)
