extends "res://tests/b4x_level.gd"
## Đêm trùm chương 2 tới 5: mỗi trùm một trò địa hình, có trần số lần ngã, hết đêm thì dọn, lịch cũ không có. KHÔNG nói gì về việc có vui hay không.
func _ready() -> void:
	bat_dau("trum")
	for f: String in ["_thach", "_gum", "_lua", "_tan", "_ket", "_cu"]: await call(f)
	het("TRUM")
func _dem(d: int) -> NightBoss:
	pre = {}; await fresh(1); B4x.begin(Progress.s); preload("res://scripts/b4x/vao_ngay.gd").dung(d); m.queue_free(); await get_tree().process_frame; await get_tree().process_frame; get_tree().paused = false
	if Tribe.stage() < 5: Tribe.d().flags[Tribe.heart_flag()] = true
	m = TurtleMain.new(); add_child(m); tw = m.tw; w = tw; g = m; p = tw.player; await shut(); p.health.immune = true; tw.begin_night(); tw.night_t = 1.6; await sec(0.2); await shut()
	var b: NightBoss = tw.boss; b._climb = 0.01; tw.waves.clear(); b.health.hold = false; b.health.max_hp = 9000000; b.health.hp = 9000000; await sec(0.1); return b
func _dung(q: Vector3, s: float) -> void:
	for i in int(s / 0.1): p.global_position = q * Vector3(1, 0, 1); await sec(0.1)
func _thach() -> void:
	var b := await _dem(15); var h := tw.home as BossHome; ok(h != null and h.posts.is_empty() and h.vents.is_empty() and h.jars.is_empty(), "Thạch Vương: sân trống, gai là của nó")
	p.global_position = tw.BACK + Vector3(0, 0, 1); b.global_position = tw.BACK + Vector3(0, 0, 7.5); b.reset_physics_interpolation(); var at := p.global_position + Vector3(0, 0, 2.0); h.grow([p.global_position, at], p.global_position)
	ok(h.posts.size() == 1 and h.posts[0].p.distance_to(at) < 0.01, "gai ở lại thành trụ, không đè hero"); ok(tw.home_goal().word == "Nhử vào pha lê" and not b._bait().is_empty(), "mũi tên chỉ ra sau trụ, trùm nhận ra hero ở sau trụ")
	for i in 60:
		p.global_position = tw.home_goal().p if h.n_ == 0 and tw.home_goal().has("p") and not b.staggered() else p.global_position; await sec(0.15)
		if h.n_ > 0: break
	ok(h.n_ == 1 and b.staggered() and h.posts.is_empty() and tw.home_goal().word == "Đánh!", "đứng đúng mũi tên: nó húc vỡ trụ và ngã")
	h.n_ = h.top(); h.grow([at], p.global_position + Vector3(0, 0, -2)); ok(h.posts.is_empty(), "đủ số lần thì gai không ở lại nữa")
	b.health.max_hp = 100; b.health.hp = 1; b.health.hit(99999, 1.0, 1.0, false); await sec(3.4); await shut(); ok(Tribe.beaten(2), "hạ được trùm"); ok(tw.home_goal().get("word", "") != "Đánh!", "sáng ra hết việc đêm")
func _gum() -> void:
	var b := await _dem(27); var h := tw.home as BossHome; ok(h.vents.size() == 2 and (h.vents[0].p as Vector3).distance_to(h.vents[1].p) > 3.9, "Gùm: hai miệng hơi")
	for q: Dictionary in h.vents: ok(tw.inside(q.p).distance_to(q.p) < 0.05, "miệng hơi nằm trên lưng")
	b.global_position = tw.BACK + Vector3(0, 0, -19); p.global_position = tw.BACK + Vector3(0, 0, -12); await sec(0.1); ok(h.n_ == 0 and tw.home_goal().word == "Nhử qua hơi", "chưa dẫm thì chưa phụt")
	b.global_position = h.vents[0].p; await sec(0.1); ok(h.n_ == 1 and b.staggered() and float(h.vents[0].cd) > 10.0 and not h.vents[0].mark.visible, "dẫm lên là phụt, miệng đó nghỉ")
	await sec(BossHome.STUN + 0.4); ok(not b.staggered(), "rồi nó đứng dậy")
func _lua() -> void:
	var b := await _dem(40); var h := tw.home as BossHome; ok(h.jars.size() == 2 and tw.home_goal().word == "Lấy nước", "Hoả Gầm: hai chum nước")
	b.global_position = h.jars[0].p + Vector3(0, 0, 9); await _dung(h.jars[0].p, 0.5); ok(h.held != null and not h.jars[0].n.visible and tw.home_goal().word == "Dội nước" and h.n_ == 0, "chạm chum là vác lên, chưa tới gần thì chưa dội")
	await _dung(b.global_position + Vector3(0, 0, -3.5), 0.8); ok(h.held == null and h.n_ == 1 and b.staggered(), "tới gần là tự dội, nó ngã")
	h.n_ = h.top(); h.jars[1].cd = 0.0; await sec(0.1); ok(not h.jars[1].n.visible, "đủ số lần thì hết nước")
	h.n_ = 0; h.jars[1].cd = 0.0; await _dung(h.jars[1].p, 0.5); ok(h.held != null, "chum thứ hai"); h._drop(); await sec(0.1); ok(h.held == null, "gục hay trời sáng thì bỏ chum xuống")
func _tan() -> void:
	await _dem(45); var h := tw.home as BossHome; ok(h.jars.size() == 1 and h.posts.size() == 1, "Tàn Lửa: một chum, một cột"); ok(tw.home_goal().word == "Lấy nước", "nước trước"); h.jars[0].cd = 9.0; ok(tw.home_goal().word == "Nhử vào đá", "chờ nước thì nhử vào đá")
	h.refill(); ok(h.jars[0].cd == 0.0 and h.posts.size() == 1, "thua rồi đánh lại: đủ đồ")
func _ket() -> void:  # lối giữa Kho và Chòi trên lưng Tê Tê hẹp hơn thân trùm
	var b := await _dem(27); var h := tw.home as BossHome; h.n_ = h.top(); p.global_position = tw.BACK + Vector3(0, 0, -12); var z := 99.0
	for i in 26:
		p.global_position = tw.BACK + Vector3(0, 0, -12); b.chain.assign(["sweep"]); b._chase_t = 0.0; await sec(1.0); z = b.global_position.z - tw.BACK.z
		if z < 9.0: break
	ok(z < 9.0, "bỏ mặc thì nó vào được tới lều, không kẹt ở cổng: z=%.1f" % z)
func _cu() -> void:
	pre = {}; await fresh(15, {"bench": 1, "tower": 1, "fence": 1}, ["won", "heart", "heart2"]); tw.begin_night(); await sec(0.3); ok(not tw.home is BossHome, "lịch cũ: đêm trùm y như trước")
