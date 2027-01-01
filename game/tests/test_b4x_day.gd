extends Node3D
## Dạy bằng cảnh (Teach, TurtleCoach, mũi tên). -- anh=<thư mục> thì chụp ảnh từng cảnh thay vì kiểm.
var g: TurtleMain
var tw: TurtleWorld
var out := ""

func _ready() -> void:
	seed(5); process_mode = Node.PROCESS_MODE_ALWAYS
	for q in OS.get_cmdline_user_args():
		if q.begins_with("anh="): out = q.trim_prefix("anh=")
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://b4x_day%d.json" % OS.get_process_id())
	if out != "":
		await _anh(); get_tree().quit(); return
	await _kiem()
	for f in DirAccess.get_files_at("user://"):
		if f.begins_with("b4x_day%d" % OS.get_process_id()): DirAccess.remove_absolute("user://" + f)
	print("B4X_DAY: %d test, %d hỏng" % [n_, fails]); get_tree().quit(1 if fails else 0)

var n_: int = 0
var fails: int = 0
func ok(c: bool, t: String) -> void:
	n_ += 1; fails += 0 if c else 1; print(("  DAT  " if c else "  HONG  ") + t)
func _co(ten: String) -> bool: return g.teach.get_children().any(func(q: Node) -> bool: return q.name.begins_with(ten) and not q.is_queued_for_deletion())
func _nghi() -> void: await wait(0.15)

func _kiem() -> void:
	var nua := OS.get_cmdline_user_args()  # "sang" hoặc "san": chạy một nửa để hai nửa đi song song; không ghi gì thì chạy đủ
	if nua.has("nut"): await _nut(); return
	if not nua.has("san"): await _choi(); await _ban(); await _nhan(); await _rao(); await _dem()
	if not nua.has("sang"): await _ve(); await _huc(); await _tay(); await _mui(); await _tat()

func _nut() -> void:  # hai nút ở màn hết bản thử, và bản lưu cũ không dính gì
	var cu := SaveStore.fresh(); cu.rua.day = 3; cu.wallet.wood = 77
	Progress.s = cu; ok(not B4x.on("story") and B4x.stop() == 0 and Story.rule("dawn") == null, "bản lưu cũ: không chuyện, không dừng, không màn hết bản thử")
	await _start(1); Progress.s.wallet.wood = 5; g._end(); await wait(0.5)
	ok(g.open is StoryEnd, "màn hết bản thử mở")
	(g.open.find_child("more", true, false) as Button).pressed.emit(); await wait(3.0); await _shut()
	ok(Tribe.day() == 2 and Tribe.d().flags.has("xem_tiep"), "Xem tiếp ngày 2: sang ngày 2 (%d)" % Tribe.day())
	Progress.load_game(); ok(Tribe.day() == 2 and Progress.s.wallet.wood == 5, "mở lại: đúng ngày 2, đồ còn nguyên")
	Progress.s.settings.music = 0.0
	await _start(1); Progress.s.settings.music = 0.25; g._end(); await wait(0.5)
	var root := get_tree().root; get_tree().current_scene = null  # đổi cảnh không được dỡ luôn test
	(g.open.find_child("go", true, false) as Button).pressed.emit(); g.queue_free(); g = null
	await wait(8.0)
	var sc := get_tree().current_scene
	ok(sc != null and sc != self and not get_tree().paused, "Chơi lại từ đầu: nạp lại game (%s)" % (sc.scene_file_path if sc else "trống"))
	ok(Tribe.day() == 1 and B4x.cal() and not Story.flag("cuu_dan") and not Tribe.d().flags.has("xem_tiep") and is_equal_approx(float(Progress.s.settings.music), 0.25), "bản mới ở ngày 1, giữ cài đặt")
	Progress.load_game(); ok(Tribe.day() == 1 and B4x.cal(), "ghi đĩa đúng: mở lại vẫn là lượt mới ngày 1")
	if sc and sc != self: sc.queue_free()
	await wait(0.5)

func _choi() -> void:  # ngày 1: ô chòi chỉ bày sau khi lửa vào bếp, có bóng chòi, vòng tầm và khấc cho từng món
	await _start(1); await _nghi(); ok(not Tribe.shown("tower") and g.teach.tower_ghost == null, "chưa có lửa: chưa bày chòi")
	Story.mark("manh_am"); await wait(2.5); ok(Story.flag("lua_bep") and Tribe.shown("tower") and not Tribe.shown("bench"), "lửa vào bếp: bày đúng một ô chòi")
	var gh: Node3D = g.teach.tower_ghost
	ok(gh != null and gh.get_node_or_null("tam") != null, "có bóng chòi và vòng tầm bắn")
	ok(gh != null and gh.get_node_or_null("wood_1") != null and gh.get_node_or_null("stone_2") != null and gh.get_node_or_null("wood_2") == null and gh.get_node_or_null("nen_4") != null and gh.get_node_or_null("nen_5") == null, "5 khấc to: 2 khấc gỗ, 3 khấc đá, mỗi khấc 5 món")  # đổi 25 vòng nhỏ thành 5 khấc theo góp ý người đánh giá
	Tribe.st("tower")["paid"] = {"wood": 6}; await _nghi()
	ok((gh.get_node("wood_0") as Sprite3D).modulate == Color.WHITE and (gh.get_node("wood_1") as Sprite3D).modulate.a < 1.0, "góp tới đâu khấc sáng tới đó: đủ 5 món mới sáng")
	_lv("tower", 1); await _nghi(); ok(g.teach.tower_ghost == null, "dựng rồi: bóng thôi")

func _ban() -> void:
	await _start(1); await _nghi(); ok(g.teach.bench == null and g.teach.block == null and g.teach.fence == null, "ngày 1: chưa bày bài bàn, rào")
	await _start(2); await _nghi()
	ok(_co("bong_ban") and _co("da_chan"), "sáng ngày 2 chưa có Bàn: có bóng bàn và đá chắn đường")
	ok(g.teach.bench.get_node_or_null("lao") != null and g.teach.thrower() != null, "trên bóng bàn có cây lao mờ, có người ném sỏi")
	ok(g.teach.rock_pos().z < tw.BACK.z - 18.0 and g.teach.rock_pos().y < -5.0, "đá nằm trên đường trước đầu Cụ Rùa")
	g.teach._throw_t = 0.0; var truoc := g.teach.block.get_child_count(); await get_tree().process_frame; await get_tree().process_frame
	ok(g.teach.block.get_child_count() == truoc + 1, "tới nhịp thì một viên sỏi được ném ra")
	var so := g.teach.find_children("*", "", true, false).size(); ok(so <= 60, "cảnh sáng ngày 2 thêm không quá 60 node (%d)" % so)
	_lv("bench", 1); await _nghi(); ok(not _co("bong_ban") and _co("da_chan"), "dựng Bàn rồi: bóng bàn thôi, đá vẫn chắn đường")
	Story.mark("mo_duong"); await _nghi(); ok(not _co("da_chan"), "đường đã thông: đá thôi chắn")

func _nhan() -> void:
	await _start(2); _spear(); tw._show_built(); await _nghi(); g.teach.made("spear"); await _nghi()
	ok(_co("nhan_spear") and g.teach.gift.get_node_or_null("lao") != null, "có lao: cây lao hiện ra trên bàn")
	ok(g.open == null and not get_tree().paused, "không mở màn, không dừng game")
	await wait(1.1); var s: Node3D = g.teach.gift.get_node("lao"); ok(s.position.distance_to(tw.player.global_position) < 5.0 and s.position.y > tw.player.global_position.y + 2.0, "lao bay tới, hero giơ lên trên đầu")
	await wait(1.0); ok(not _co("nhan_"), "dưới 2 giây thì xong")

func _rao() -> void:
	await _start(2); _lv("bench", 1); tw._show_built(); await _nghi(); ok(not _co("bong_rao"), "ngày 2 chưa bày rào")
	await _start(3); _lv("bench", 1); tw._show_built(); await _nghi()
	ok(_co("bong_rao"), "ngày 3 chưa có rào: có bóng rào")
	var so := g.teach.find_children("*", "", true, false).size(); ok(so <= 60, "cảnh sáng ngày 3 thêm không quá 60 node (%d)" % so)
	var dirs := g.teach.fence_dirs(); ok(dirs.size() == 2 and g.teach.fence.get_child_count() == 2, "mỗi phía đêm nay có quái một đoạn rào và dấu chân (%s)" % [dirs])
	var side: Node3D = g.teach.fence.get_child(0); var from: Vector3 = side.get_meta("from"); var to: Vector3 = side.get_meta("to")
	ok((side.get_meta("prints") as Array).size() >= 4 and absf(from.x - tw.BACK.x) > absf(to.x - tw.BACK.x), "dấu chân và quái đi từ ngoài vào")
	Story.mark("cau"); g.teach.fence.queue_free(); await _nghi(); ok(g.teach.fence.get_child_count() == 1, "đã bắc cầu thì chỉ còn một phía")
	_lv("fence", 1); await _nghi(); ok(not _co("bong_rao"), "xây rào rồi: thôi")

func _dem() -> void:
	await _start(2); _spear(); Story.mark("chan_cong"); tw._show_built(); await _nghi()
	tw.begin_night(); await _nghi()
	var tong := 0.0; for q: Array in g.teach.looks: tong += float(q[0])
	ok(g.teach.looks.size() == 2 and tong <= 2.2 and float(g.teach.looks[0][0]) < 1.0 and g.teach.look != Vector3.INF, "đầu đêm: liếc hai cổng, mỗi cổng dưới 1 giây, tổng %.1f" % tong)
	ok(_co("cong_dem_da") and _co("cong_dem_ho"), "cổng có đá thì đá nảy, cổng hở thì bóng con to")
	await wait(2.3); ok(g.teach.look == Vector3.INF and g.teach.looks.is_empty() and not _co("cong_dem"), "hết thì trả máy quay, dọn sạch")
	await _start(2); _spear(); await _nghi(); tw.begin_night(); await _nghi()
	ok(_co("cong_dem_ho") and not _co("cong_dem_da"), "không mang đá về: cả hai cổng đều hở")
	_drag(Vector2.LEFT); await _nghi(); ok(g.teach.look == Vector3.INF and g.teach.looks.is_empty(), "chạm cần là thôi ngay")

func _ve() -> void:
	await _start(2); Story.mark("chan_cong"); tw._show_built(); await _nghi()
	g.teach._home({"stone": 10, "wood": 8}); await _nghi()
	ok(_co("da_ve") and _co("go_ve"), "mang đồ về: đá bay ra cổng, gỗ bay tới ô xây")
	var giau := tw._props.get_children().filter(func(q: Node) -> bool: return q is MeshInstance3D and not (q as Node3D).visible).size()
	ok(giau > 0, "đống đá chờ đá bay tới mới hiện")
	await wait(2.6); ok(not _co("da_ve") and not _co("go_ve") and tw._props.get_children().all(func(q: Node) -> bool: return not q is MeshInstance3D or (q as Node3D).visible), "bay xong: đống đá đủ, dọn sạch")
	await _start(2); tw._show_built(); await _nghi(); g.teach._home({"stone": 4, "wood": 0}); await _nghi(); ok(not _co("da_ve") and not _co("go_ve"), "không đủ đá chặn cổng thì không diễn đá, không gỗ thì không diễn gỗ")

func _vao_san(day: int, type: String) -> Dictionary:
	await _start(day); if day > 1: _spear()
	await _nghi(); await _shut(); await _hunt(); tw.player.combat.set_physics_process(false); return _step(type)

func _huc() -> void:
	var s := await _vao_san(3, "lure"); await _nghi(); ok(not _co("du_huc"), "chưa tới gần tảng đá: chưa dạy")
	_go(Vector3(float(s.at[0]) + 1.0, 0, float(s.at[1]) + 4.0)); await wait(0.4)
	ok(_co("du_huc") and g.teach.lure.get_node_or_null("bong") != null, "bước dụ húc bắt đầu: bóng hero đứng trước đá")
	var h: Node3D = g.teach.lure.get_node("bong"); g.teach._lure_t = 0.5; await get_tree().process_frame; var a := h.position; g.teach._lure_t = 1.8; await get_tree().process_frame; await get_tree().process_frame
	ok(a.distance_to(h.position) > 2.0, "bóng đứng rồi lách sang bên")
	g.teach._lure_left = 1; g.teach._lure_t = Teach.LOOP - 0.05; await wait(0.3); ok(not _co("du_huc"), "diễn đủ số lần thì thôi")
	tw.story.misses += 1; await _nghi(); ok(_co("du_huc"), "húc hụt thì diễn lại một lần")
	tw.story._st["hit"] = 1; await _nghi(); ok(not _co("du_huc") and Tribe.d().flags.has("tip:lure"), "húc trúng lần đầu: thôi hẳn, nhớ cờ")
	tw.story._st.erase("hit"); tw.story.misses += 1; await _nghi(); ok(not _co("du_huc"), "đã học thì không diễn nữa")

func _chay(sec: float) -> void:
	var i := 0
	while i * 0.1 < sec:
		_drag(Vector2(cos(i * PI * 0.5), sin(i * PI * 0.5))); await wait(0.1); i += 1
func _tha() -> void: g.hud.joy.release(); tw.player.move_input = Vector2.ZERO

func _tay() -> void:
	var s := await _vao_san(2, "break"); await _khong_lon(); var cc: TurtleCoach = g.hud._coach; var near := Vector3(float(s.at[0]) + 1.0, 0, float(s.at[1]) + 2.0)
	_go(near); await _chay(0.4)
	_go(near); await _chay(0.4); ok(cc.lift_on, "cầm lao, chạy quanh gần tường nứt: hiện bàn tay nhấc khỏi cần")
	_go(near + Vector3(14, 0, 14)); await _chay(2.0); ok(not cc.lift_on, "ra xa tường thì thôi")
	_tha(); await wait(4.2)
	for i in 2: _go(near); await _chay(0.4); ok(cc.lift_on, "đợt %d vẫn hiện" % (i + 2)); _tha(); await wait(5.8)
	_go(near); await _chay(0.4); ok(not cc.lift_on and Tribe.d().flags.has("tip:lift"), "quá ba đợt thì thôi hẳn")
	Tribe.d().flags.erase("tip:lift"); Tribe.d().flags.erase("tip:lift_n"); _tha(); await wait(4.2)
	_go(near); await _chay(0.3); _tha(); Stance._still = 1.0; await get_tree().process_frame; await get_tree().process_frame; tw.player.combat.cancel(); await get_tree().process_frame; await get_tree().process_frame
	ok(not Tribe.d().flags.has("tip:lift"), "vạch thế tụt vì dịch chỗ, không có phát nào: chưa tính là đã ném")
	Stance._still = 1.0; await get_tree().process_frame; await get_tree().process_frame; Stance._still = 0.0; tw.player.combat.shots += 1; await get_tree().process_frame; await get_tree().process_frame
	ok(Tribe.d().flags.has("tip:lift"), "ném nặng được một lần: thôi hẳn")

func _mui() -> void:
	await _start(2); await wait(0.6); var gd := tw.guide as TurtleGuide; var sai := 0; var co := 0
	for p: Vector3 in [Vector3(0, 0, -3), Vector3(0, 0, 5), tw.plot_pos("bench") - tw.BACK + Vector3(2.5, 0, 0), Vector3(3, 0, 0)]:
		_go(tw.BACK + p); await wait(0.7)
		if gd._arrow.visible and gd._mark.visible: sai += 1
		if gd._arrow.visible or gd._mark.visible: co += 1
	ok(sai == 0 and co >= 3, "ba ngày đầu: không lúc nào hai mũi tên vàng (%d trùng, %d có)" % [sai, co])

func _tat() -> void:
	var goc: Dictionary = Data.b4x.on; Data.b4x["on"] = goc.duplicate(); Data.b4x.on.story = false
	await _start(2); await wait(0.3); ok(g.teach == null or g.teach.get_child_count() == 0, "tắt công tắc story: không cảnh nào"); Data.b4x["on"] = goc
	var giu: Dictionary = Data.story.days; Data.story.days = giu.duplicate(); Data.story.days.erase("5")
	await _start(5); await wait(0.3); ok(g.teach.get_child_count() == 0, "ngày không có chuyện: không cảnh nào"); Data.story.days = giu

func wait(s: float) -> void: await get_tree().create_timer(s).timeout
func snap(n: String) -> void:
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
func _start(day: int) -> void:
	if g: g.queue_free(); await wait(0.2)
	Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0; Progress.s.tutorial = 2; Progress.s.stats.kills = 9; Progress.s.rua.day = day; Progress.s.wallet.wood = 12; Progress.s.level = day
	for f in ["tip:dusk", "tip:night", "tip:give", "tip:down", "tip:chop", "tip:teal", "tip:red", "tip:bell"]: Progress.s.rua.flags[f] = true
	g = TurtleMain.new(); add_child(g); tw = g.tw; await wait(0.4)
	_shut()
func _shut() -> void:
	while g.open: g.open.close(); await wait(0.1)

func _lv(id: String, lv: int) -> void:
	Tribe.d().build[id] = {"lv": lv, "paid": {}, "broken": false}
func _spear() -> void:
	_lv("bench", 1); Progress.s.weapons["spear"] = 1; Progress._fit(); Progress.carry_at("stone", "spear"); HudGate.see("lao"); HudGate.see("b:bench")
func _hunt() -> void:
	tw.leave(); await wait(1.6); await _shut(); tw.player.health.immune = true; await wait(0.2)
func _step(type: String) -> Dictionary:
	for i in tw.story.steps.size():
		if tw.story.steps[i].type == type: tw.story.idx = i; return tw.story.steps[i]
	return {}
func _khong_lon() -> void:  # bỏ con lợn của bước phá tường: nó húc đổ tường giữa chừng
	await get_tree().physics_frame; await get_tree().physics_frame; tw.story._st["sent"] = StoryDay.MISSES
func _drag(v: Vector2) -> void:
	var j: Joystick = g.hud.joy; var o := Vector2(200, j.size.y - 300)
	if j.finger < 0: j.press(0, o)
	j.drag(j._o + v * 60.0)
func _go(p: Vector3) -> void:
	tw.player.global_position = p; tw.player.reset_physics_interpolation(); tw._snap_cam()

var chi: PackedStringArray = []
func _muon(k: String) -> bool: return chi.is_empty() or k in chi
func _anh() -> void:
	for q in OS.get_cmdline_user_args():
		if q.begins_with("canh="): chi = q.trim_prefix("canh=").split(",")
	if chi.has("n1"): await _anh_n1(); return
	if chi.has("mat"):  # chỉ cảnh Cụ mở mắt
		await _start(1); await wait(1.0); await _shut(); Story.mark("cuu_dan"); Story.mark("manh_am"); await _hunt(); tw.story.idx = 9; await wait(0.5); tw.bag = {"wood": 10, "stone": 15}; tw.board()
		await wait(1.5)
		for q: Array in [[2.1, "b5_mat"], [3.5, "b5_mat_mo"]]:  # dựng máy thẳng vào chỗ đích: máy ảo vẽ chậm, chờ máy lướt tới thì cảnh đã qua
			g.beast.scene_t = q[0] - 0.05; await wait(0.25); g.beast.set_process(false); tw.cam.position = tw._cam_goal(); tw._pitch = tw._tilt(); tw._dist = tw._far(); tw.cam.position = tw._cam_goal(); tw.cam.rotation_degrees = Vector3(-tw._pitch, float(tw.cine.get("yaw", 0.0)), 0); tw.process_mode = Node.PROCESS_MODE_DISABLED; await snap(q[1]); tw.process_mode = Node.PROCESS_MODE_INHERIT; g.beast.set_process(true)
		await wait(2.5); await snap("b5_bong_choi"); return
	if chi.has("b0"):
		await _start(1); Progress.s.wallet.wood = 0; await wait(2.0); await _shut(); await snap("b0_lang"); return
	if chi.has("sang1") or chi.has("dem1"):  # chỉ đêm hoặc chỉ sáng ngày 1
		await _start(1); await wait(1.0); await _shut(); _lv("tower", 1); Story.mark("cuu_dan"); Story.mark("manh_am"); Story.mark("lua_bep"); Story.mark("dung_tower"); tw._show_built(); tw.player.health.immune = true; Progress.s.level = 30; Progress.pending_levels = 0
		if chi.has("dem1"):
			tw.player.global_position = TurtleWorld.BACK + Vector3(-1.5, 0, 1.6); tw.warn_night(0.1, 8.0); await wait(0.2)
			while tw.night_warn > 0.6: tw.warn_night(0.4, 8.0); await wait(0.4)
			await snap("b7_bao_dem"); tw.warn_off(true); tw.begin_night()
			await wait(9.0); await snap("b7_dem_1"); await wait(9.0); await snap("b7_sau"); await wait(6.0); await snap("b7_dem_2"); await wait(6.0); await snap("b7_sau2"); return
		tw.begin_night(); await wait(1.0); tw.waves.clear(); await wait(TurtleMain.DAWN + 1.5); await snap("b8_viec"); await wait(2.1); await snap("b8_so_sang"); await wait(3.8); await snap("b8_dung"); await wait(3.8); await snap("b8_tuong"); return
	if _muon("sang"):
		await _start(2); await wait(1.0); await _shut(); await snap("sang_0"); await wait(3.0); await _shut(); await snap("sang_1"); await wait(0.6); await snap("sang_2")
		_go(tw.plot_pos("bench") + Vector3(1.6, 0, 1.2)); await wait(0.9); await snap("sang_3")
		_go(tw.BACK + Vector3(0, 0, 1)); await wait(0.6); g.teach._peek([[2.0, tw.BACK + Vector3(0, 0, -15.0)]]); g.teach._throw_t = 0.55; await wait(1.05); await snap("liec_1"); await wait(0.35); await snap("liec_2")
	if _muon("lao"):
		await _start(2); await wait(1.0); await _shut(); _spear(); tw._show_built(); _go(tw.plot_pos("bench") + Vector3(0.6, 0, 1.4)); await wait(1.0); await _shut(); g.teach.made("spear"); await wait(0.45); await snap("lao_1"); await wait(0.65); await snap("lao_2"); await wait(0.4); await snap("lao_3")
	if _muon("tay"):
		await _start(2); _spear(); await wait(0.5); await _shut(); await _hunt(); tw.player.combat.set_physics_process(false); var s := _step("break"); await _khong_lon(); _go(Vector3(float(s.at[0]) + 2.0, 0, float(s.at[1]) + 3.0)); _drag(Vector2.RIGHT); await wait(0.05)
		for i in 14: _drag(Vector2(cos(i * 0.9), sin(i * 0.9))); await wait(0.1)
		await snap("tay_1"); for i in 5: _drag(Vector2(cos(i * 0.9), sin(i * 0.9))); await wait(0.1)
		await snap("tay_2")
		var i := 0
		while i < 600 and absf(fmod(Time.get_ticks_msec() / 1700.0, 1.0) - 0.7) > 0.05: _drag(Vector2(cos(i * 0.1), sin(i * 0.1))); await get_tree().process_frame; i += 1
		await snap("tay_3")
	if _muon("huc"):
		await _start(3); await wait(0.5); await _shut(); await _hunt(); var s := _step("lure"); _go(Vector3(float(s.at[0]) + 1.0, 0, float(s.at[1]) + 4.0)); await wait(0.45); await _shut()
		for i in 4: await wait(0.4); await snap("huc_%d" % i)
	if _muon("rao"):
		await _start(3); _lv("bench", 1); await wait(0.5); await _shut(); tw._show_built(); await wait(3.0); await snap("rao_1"); _go(tw.plot_pos("fence") + Vector3(0, 0, -1.5)); await wait(1.2); await snap("rao_2"); await wait(0.5); await snap("rao_3")
	for co: bool in [false, true]:
		if not _muon("dem"): break
		var n := "dem_co" if co else "dem_khong"
		await _start(2); _spear(); if co: Story.mark("chan_cong")
		await wait(0.5); await _shut(); tw._show_built(); await wait(0.5); tw.begin_night(); await wait(0.5); await snap(n + "_1"); await wait(0.45); await snap(n + "_2"); await wait(0.6); await snap(n + "_3")
	if _muon("ve"):
		await _start(2); Story.mark("chan_cong"); await wait(0.5); await _shut(); tw._show_built(); await wait(3.0); await _shut(); g.teach._home({"stone": 10, "wood": 8}); await wait(0.55); await snap("ve_1"); await wait(0.6); await snap("ve_2"); await wait(1.2); await snap("ve_3")


func _anh_n1() -> void:  # các nhịp ngày 1: 0 làng lạnh, 1 cứu, 3 đá lửa, 5 làng đổi, 7 đêm, 8 sáng
	await _start(1); Progress.s.wallet.wood = 0; Progress.s.level = 1; await wait(2.0); await _shut(); await snap("b0_lang")
	await _hunt(); await wait(0.8); await snap("b1_xuong")
	var dan := get_tree().get_first_node_in_group("noi:dan") as Node3D
	_go(dan.global_position + Vector3(4.5, 0, 2.0)); await wait(0.5); await snap("b1_cuu")
	tw.story.idx = 2; tw.player.combat.set_physics_process(false); tw.player.health.immune = true
	_go(Vector3(1.5, 0, 9.0)); await wait(1.2); await snap("b3_lon")
	for e: Enemy in tw.enemies.duplicate():
		if e.kind == "wild_boar": e.health.hit(99999, 1.0, 1.0, false)
	await wait(0.5); await snap("b3_vo"); await wait(1.6); await snap("b3_lua")
	var em: Node3D = tw.story.ember
	if em and is_instance_valid(em): _go(Vector3(em.global_position.x, 0, em.global_position.z + 0.3))
	await wait(1.2); _go(tw.shell.tail() + Vector3(-1.5, 0, 5.0)); await wait(1.0); await snap("b4_cau_thang")
	tw.bag = {"wood": 10, "stone": 15}; tw.board(); await wait(0.9); await snap("b5_bay"); await wait(0.8); await snap("b5_bung"); await wait(1.5); await snap("b5_mat"); await wait(1.6); await _shut(); await snap("b5_bong_choi")
	tw.player.combat.set_physics_process(true)
	_go(tw.plot_pos("tower")); await wait(1.3); await snap("b5_gop"); await wait(3.0); await snap("b5_dung")
	await wait(1.0); await snap("b6_the"); await _shut()
	await wait(5.0); await snap("b7_bao_dem"); await wait(5.0); await wait(8.0); await snap("b7_dem_1"); await wait(5.0); await snap("b7_sau"); await wait(3.0); await snap("b7_dem_2"); await wait(3.0); await snap("b7_sau2"); await wait(11.0); await snap("b7_dem_3")
	tw.waves.clear()
	for e: Enemy in tw.enemies.duplicate(): e.health.hit(99999, 1.0, 1.0, false)
	await wait(TurtleMain.DAWN + 1.5); await snap("b8_viec"); await wait(2.1); await snap("b8_so_sang"); await wait(3.8); await snap("b8_dung"); await wait(3.8); await snap("b8_tuong"); await wait(3.6); await snap("b9_het")
