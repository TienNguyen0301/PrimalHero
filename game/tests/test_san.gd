extends Node
## Hai chuyến mở sau Giếng Đá: săn Heo Đá Già và Hầm Pha Lê. Lối vào, kết cục, không rơi đồ, trả thú cưỡi, lưu, màn Cổng Đá, bản đồ. KHÔNG chứng minh vui.
var g: TurtleMain
var tw: TurtleWorld
var n := 0
var hong := 0
func ok(b: bool, t: String) -> void:
	n += 1
	if not b: hong += 1; print("HONG: ", t)
func _cho(s: float) -> void:
	for i in int(s * 60.0): await get_tree().physics_frame
func _ready() -> void: process_mode = Node.PROCESS_MODE_ALWAYS; _lam.call_deferred()
func _mo(d: int) -> void:
	if g: g.queue_free(); await get_tree().process_frame; await get_tree().process_frame
	get_tree().paused = false; Progress.mode = "rua"; Progress.store = SaveStore.new("user://test_san_%d.json" % d); Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); Progress.s.tutorial = 2
	preload("res://scripts/b4x/vao_ngay.gd").dung(d); Progress.load_source = "main"; g = TurtleMain.new(); add_child(g); tw = g.tw; await _cho(2.0); await _dong()
func _dong() -> void:
	for i in 8:
		if g.open == null: return
		var s: Variant = g.open; s.close()
		if s is TurtleTalk and (s.then as Callable).is_valid(): s.then.call()
		await _cho(0.1)
func _vi() -> Dictionary: return {"w": Progress.s.wallet.duplicate(), "xp": Progress.s.xp, "lv": Progress.s.level, "g": Progress.s.gear.duplicate(true), "wp": Progress.s.weapons.duplicate(true), "day": Tribe.day(), "load": Progress.s.load.duplicate(), "mount": Progress.s.mount}
func _lot(gd: TurtleGuide, z: float) -> Array:  # các ô đi được ngay trên đường cửa (loang từ nam lên bắc qua dải ±2 m)
	var o: Array = []; var seen := {}; var hang: Array = []; var c0 := gd._cell(Vector3(0, 0, z + 2.5)); var c1 := gd._cell(Vector3(0, 0, z - 2.5)); var y0 := mini(c0.y, c1.y); var y1 := maxi(c0.y, c1.y); var tu := c0.y; var den := c1.y
	for x in range(gd._cell(Vector3(-11, 0, z)).x, gd._cell(Vector3(11, 0, z)).x + 1): hang.append(Vector2i(x, tu))
	hang = hang.filter(func(c: Vector2i) -> bool: return not gd._grid.is_point_solid(c) and absf(gd._pos(c).x) < 7.2)
	for c: Vector2i in hang: seen[c] = true
	while not hang.is_empty():
		var c: Vector2i = hang.pop_back()
		if c.y == den: o.append(snappedf(gd._pos(c).x, 0.1)); continue
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var q := c + d
			if seen.has(q) or q.y < y0 or q.y > y1 or not gd._grid.is_in_boundsv(q) or gd._grid.is_point_solid(q): continue
			seen[q] = true; hang.append(q)
	return o
func _the(id: String) -> Node: return g.open.find_child("vao_" + id, true, false)
func _lam() -> void:
	# --- màn cổng: chỉ hiện nơi đã mở và một nơi kế ---
	await _mo(9); ok(Side.ids() == ["gieng", "heo", "ham"], "ba chuyến đúng thứ tự: %s" % [Side.ids()]); g._side({}); await _cho(0.3)
	ok(_the("gieng") != null and _the("heo") != null and _the("ham") == null, "ngày 9: giếng mở, thấy đúng một nơi kế"); ok((_the("heo") as Node).find_child("cho", true, false) != null, "nơi kế nói còn thiếu gì"); (_the("heo") as Button).pressed.emit(); await _cho(0.3); ok(tw.trip == null, "chạm nơi chưa mở thì không vào"); await _dong()
	for q: Array in [["heo", 12, 13], ["ham", 13, 14]]:
		await _mo(q[1]); ok(Side.wait(q[0]) != "", "%s: ngày %d còn khoá" % [q[0], q[1]]); await _mo(q[2]); ok(Side.wait(q[0]) == "", "%s: ngày %d mở" % [q[0], q[2]])
		# gục, bỏ, qua: không mất, không được đồ
		var t0 := _vi(); tw.side_enter(q[0]); await _cho(1.2); ok(tw.trip != null and tw.trip.act != null and tw.cyc.phase == DayCycle.P.MORNING, "%s: vào được, vẫn buổi sáng" % q[0]); ok(tw.hunt.find_children("*", "", true, false).size() < 700, "%s: dưới 700 node" % q[0])
		tw.player.health.hit(99999, 1.0, 1.0, false); await _cho(2.4); ok(tw.trip == null and tw.at == "back" and tw.player.health.hp == tw.player.health.max_hp and _vi() == t0, "%s: gục thì về đầy máu, không mất gì" % q[0]); ok(Side.stars(q[0]) == 0, "%s: gục không có sao" % q[0]); await _dong()
		tw.side_enter(q[0]); await _cho(1.0); tw.side_quit(); await _cho(1.0); ok(tw.trip == null and _vi() == t0, "%s: bỏ y như chưa vào" % q[0]); await _dong()
		tw.side_enter(q[0]); await _cho(1.0); tw.trip.time = 999.0; tw.trip.hits = 2
		if q[0] == "ham": tw.trip._learn("chong", tw.player.global_position); ok(Progress.main_weapon() == "spear" and Stance.style() == "chong", "lấy Lao chông thì cầm Lao thử ngay")
		tw.trip.finish(); await _cho(1.0); ok(Side.won(q[0]) and Side.stars(q[0]) == 1, "%s: qua mà chậm, bỏ phần phụ thì một sao" % q[0]); ok(_vi() == t0, "%s: qua không có gỗ đá, kinh nghiệm" % q[0]); ok(g.open is SideScreen, "%s: báo kết quả" % q[0]); await _dong()
		tw.side_enter(q[0]); await _cho(1.0); tw.trip.time = 30.0; tw.trip.hits = 0; tw.trip.act.clean = true; tw.trip.chest = true; tw.trip.finish(); await _cho(1.0); ok(Side.stars(q[0]) == 7, "%s: làm đủ thì ba sao" % q[0]); await _dong()
		var f: Dictionary = SaveStore.new("user://test_san_%d.json" % q[2]).load_save().data as Dictionary; ok(int(f.schema_version) == 3 and int(f.rua.side[q[0]].stars) == 7, "%s: xuống đĩa, schema 3" % q[0])
		if q[0] == "heo": ok(Side.bond("boar") and "boar" in f.rua.get("bond", []), "liên kết Lợn Gai còn trên đĩa")
		else: ok(Side.has("chong") and "chong" in f.rua.variant.own, "Lao chông còn trên đĩa")
	# --- cửa: đóng thì không có đường nào lách qua, việc xong thì mở ---
	for id: String in Side.ids():
		tw.side_enter(id); await _cho(1.0); var gd := tw.guide as TurtleGuide
		for b: Dictionary in Side.def(id).map.blocks:
			if b.type != "gate" or absf(float(b.a[1]) - float(b.b[1])) > 0.5: continue
			var za := (StoryDay._v(b.a) + StoryDay._v(b.b)) * 0.5; var lo := _lot(gd, za.z); ok(lo.is_empty(), "%s: cửa %s đóng mà còn khe ở x=%s" % [id, b.id, lo])
		tw.side_quit(); await _cho(1.0); await _dong()
	tw.side_enter("ham"); await _cho(1.0)
	for k: String in ["mat1", "vac", "mat2", "kieu", "giu"]: tw.story_done.emit(k)
	await _cho(0.5); ok(tw.terrain.find("cua3").is_empty(), "hạ bọ chúa thì cửa ra mở"); tw.side_quit(); await _cho(1.0); await _dong()
	# --- hầm: con lạc ở phòng trước không giữ chân ---
	tw.side_enter("ham"); await _cho(1.0); var v: LightVault = tw.trip.act; var s: Dictionary = {}
	for q: Dictionary in tw.trip.q.steps: if q.id == "giu": s = q.duplicate(true)
	tw.story._spawn("cave_bat", Vector3(-4, 0, 20)); v._sent = true; v._queen = null; tw.player.health.immune = true; ok(v.step(s, StoryDay._v(s.at), 0.1), "quái lạc ở phòng đầu không khoá phòng cuối")
	tw.story._spawn("cave_bat", StoryDay._v(s.at) + Vector3(3, 0, 0)); ok(not v.step(s, StoryDay._v(s.at), 0.1), "còn quái trong phòng thì chưa xong"); tw.side_quit(); await _cho(1.0); await _dong()
	# --- tắt hệ liên kết, bản lưu hỏng ---
	var xau := {"bond": ["boar", 3, "rong"]}; Side.clean(xau); ok(xau.bond == ["boar"], "bản lưu liên kết sai thì bỏ phần sai: %s" % [xau.bond])
	# --- bản đồ: lịch trùm mới, ngày sau kín ---
	ok([RouteMap.seg(0).to, RouteMap.seg(1).to, RouteMap.seg(2).to, RouteMap.seg(3).to, RouteMap.seg(4).to] == [7, 15, 27, 40, 45], "trùm trên bản đồ đúng lịch mới"); ok(JourneyScreen.hush(15) and not JourneyScreen.hush(7), "ngày chưa tới thì kín, ngày đã qua thì hiện")
	Progress.s.rua.erase("cal"); ok(int(RouteMap.seg(0).to) == 5 and not JourneyScreen.hush(40), "bản lưu cũ: bản đồ y như 1.5")
	print("test_san: %d test, %d hong" % [n, hong]); get_tree().quit(1 if hong else 0)
