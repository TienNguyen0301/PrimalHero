extends "res://tests/test_b4x_dia_hinh.gd"
## Ngày 8 tới 45 (tham số 8 | 16 | 28 | 41 là ngày đầu một chương): bản đồ dựng được, việc nào cũng tới được, chữ ngắn, đêm và hành trình có đủ, tải lại giữa ngày không hỏng.
## Chỉ giữ đúng luật; không nói gì về việc có vui hay không.
const CHUONG := {"8": [8, 15], "16": [16, 27], "28": [28, 40], "41": [41, 45]}
func _ready() -> void:
	var p_ := (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]; bat_dau("b4x_sau" + p_)
	for k: String in ([p_] if p_ != "" else CHUONG.keys()):
		for d in range(int(CHUONG[k][0]), int(CHUONG[k][1]) + 1): await _mot(d)
	if p_ in ["", "8"]: await _cu()
	het("B4X_SAU " + p_)
func _mot(d: int) -> void:
	await fresh(1); B4x.begin(Progress.s); preload("res://scripts/b4x/vao_ngay.gd").dung(d); m.queue_free(); await get_tree().process_frame; await get_tree().process_frame; get_tree().paused = false
	m = TurtleMain.new(); add_child(m); tw = m.tw; w = tw; g = m; p = tw.player; await shut()
	Tribe.d()["hunter"] = "roc"
	if Tribe.needs_route(): Tribe.d().route = "danger" if d % 2 else "safe"  # hai lối thay phiên nhau
	for i in 3: if tw.at != "hunt": tw.leave(); await sec(0.8); await shut()  # lần đầu có thể bật màn hỏi người đi săn
	p.health.immune = true
	ok(tw.at == "hunt" and tw.story != null and tw.terrain != null and Story.late(), "ngày %d: xuống đất, có chuyện và địa hình" % d)
	if tw.story == null: return
	var q := Story.day(d); var st: Array = tw.story.steps
	ok((st.size() >= 2 or String(st[0].type) == "nests") and st.all(func(s: Dictionary) -> bool: return String(s.get("word", "x")).split(" ", false).size() <= 4 and String(s.get("word", "x")).length() <= 16), "ngày %d: có từ hai việc, ô việc ngắn" % d)
	ok(String(q.get("place", "")) != "" and not (q.get("pics", {}) as Dictionary).is_empty(), "ngày %d: có tên nơi và hình" % d)
	ok(st.all(func(s: Dictionary) -> bool: return String(s.type) in StoryDay.POINT or String(s.type) in ["lure", "kill", "see", "trail", "escort", "haul", "guard", "nests", "flee", "cross", "lead", "fork", "free", "stone", "brood"]), "ngày %d: kiểu việc nào cũng có mã" % d)
	var so := tw.terrain.blocks.filter(func(o: Dictionary) -> bool: return o.type in HARD).size(); var nn := dem_node(tw.hunt)
	ok(so <= 20 and nn < 700, "ngày %d: %d khối chắn (tối đa 20), %d node (< 700)" % [d, so, nn])
	var sinh := tw.enemies.filter(func(e: Enemy) -> bool: return tw.terrain.inside(e.global_position, float(e.def.radius) * 0.6))
	ok(sinh.is_empty(), "ngày %d: không quái nào đứng trong khối (%d con)" % [d, tw.enemies.size()])
	var a := tw.story.aim(); ok(a.has("p"), "ngày %d: vừa xuống là mũi tên có đích" % d)
	var dich: Array = []
	for n_: Dictionary in tw._nodes: dich.append(["mỏ %s" % [n_.p], n_.p])
	for c: Dictionary in tw._clusters: dich.append(["cụm %s" % [c.c], c.c])
	_toi(d, "nguyên", tw.player.global_position, dich)
	var f: Array = Tribe.night_def(); ok(not f.is_empty(), "ngày %d: đêm có quái" % d)
func _cu() -> void:  # bản lưu lịch cũ không có khoá cal: không thấy chuyện mới, bản đồ như cũ
	pre = {}; await fresh(9, {"bench": 1, "tower": 1, "fence": 1}, ["won"]); ok(not Story.late() and not B4x.cal(), "lịch cũ: không có chuyện chương sau")
	tw.leave(); await sec(0.8); await shut(); ok(tw.story == null, "lịch cũ: xuống đất không có chuỗi việc mới")
