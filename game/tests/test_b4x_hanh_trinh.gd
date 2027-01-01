extends "res://tests/test_rua.gd"
## B4X hành trình: Cụ Rùa lạnh, mảnh đá ấm, dân làng, bản đồ tự chạy tự đóng, nhật ký, không đọc chữ.
## Chạy: tools/ph_test.sh b4x_hanh_trinh. Chụp ảnh (cần xvfb): … res://tests/test_b4x_hanh_trinh.tscn -- anh <thư mục> [khongchu=1]
var shots := ""
var giu := false  # giữ lại màn tự mở để soi

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b4x_hanh_trinh.json"; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	var a := OS.get_cmdline_user_args()
	if a.size() > 1 and a[0] == "anh": shots = a[1]; await _anh(); get_tree().quit(); return
	NoRead.force("khongchu", false)
	_luat(); await _cu(); await _lanh(); await _manh(); await _qua_dem(); await _ban_do(); await _nhat_ky(); await _khong_chu()
	print("B4X_HANH_TRINH: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func moi(day: int, flags: Array = [], cal: bool = true) -> void:
	var st := {}
	for f: String in flags: st[f] = true
	pre = {"cal": 2, "story": {"flags": st}, "traits": {"own": [], "on": []}} if cal else {}
	await fresh(day, {}, ["tip:story_open"]); pre = {}  # khoảnh khắc mở đầu (của Lead) đã kể, khỏi dừng game giữa lúc đo
func shut() -> void:
	if giu: await sec(0.1); return
	await super()
func ban_do(mode: String) -> JourneyMapScreen:
	await shut(); var s := JourneyMapScreen.new(); s.mode = mode; m._show(s); return s
func con(s: Variant) -> bool: return is_instance_valid(s) and not (s as Node).is_queued_for_deletion()

func _luat() -> void:
	var bare: Array = [1, 2, 3, 4].map(func(d: int) -> float: return BeastMood.cold_of(d, 0))
	var warm: Array = [1, 2, 3, 4].map(func(d: int) -> float: return BeastMood.cold_of(d, 1))
	ok(bare[0] >= 0.8 and bare[1] >= bare[0] and bare[2] >= bare[1], "không mảnh: ngày 1 lạnh rõ, ngày sau không đỡ hơn %s" % [bare])
	ok(warm.all(func(v: float) -> bool: return v <= 0.25), "có mảnh: Cụ ấm hẳn và giữ ấm %s" % [warm])
	ok(range(4).all(func(i: int) -> bool: return warm[i] < bare[i] - 0.15), "ngày nào có mảnh cũng đỡ lạnh hơn thấy rõ")
	ok(BeastMood.cold_of(1, 2) == bare[0], "chưa tới ngày nhặt thì chưa ấm")
	ok(BeastMood.ember_power(40, 1) >= BeastMood.ember_power(1, 1) and BeastMood.ember_power(1, 1) > 0.0, "lửa trong bếp không tàn")
	for c: Dictionary in Journey.now().chapters:
		for s: Dictionary in c.stops:
			var thieu: bool = (s.get("icons", []) as Array).size() != 2 or (s.get("view", []) as Array).is_empty() or (s.get("icons", []) as Array).any(func(i: String) -> bool: return not ResourceLoader.exists("res://assets/ui/icons2/%s.png" % i))
			for q: Array in s.get("view", []): thieu = thieu or q[0] != "water" and not ResourceLoader.exists("res://assets/models/%s.glb" % q[0])
			ok(not thieu, "nơi %s: đủ hai hình và cảnh nhỏ có thật" % s.id)

func _cu() -> void:
	await moi(1, [], false)
	ok(not B4x.cal() and m.beast == null and tw.ride.frost == null and tw.ride.pose == null and get_tree().get_first_node_in_group("noi:chief") == null, "bản lưu cũ: không sương, không gục đầu, không dân mới")
	var mi: MeshInstance3D = tw.ride.model.find_children("*", "MeshInstance3D", true, false)[0]; ok(mi.material_overlay == null, "bản lưu cũ: model rùa không phủ gì")

func _them() -> int:  # số node phần này thêm lên lưng
	var k := 0
	for c in tw.back.get_children():
		if c is FolkVillage or c.name in [&"frost_deck", &"breath", &"ember"]: k += 1 + c.find_children("*", "", true, false).size()
	return k

func _lanh() -> void:
	await moi(1); await sec(0.6); var b: BeastMood = m.beast
	ok(b != null and b.cold > 0.8 and not b.placed, "ngày 1: Cụ lạnh rõ (%.2f)" % (b.cold if b else -1.0))
	ok(tw.ride.frost != null and float(tw.ride.frost.get_shader_parameter("k")) > 0.8 and tw.ride.model.find_children("*", "MeshInstance3D", true, false).all(func(x: MeshInstance3D) -> bool: return x.material_overlay == tw.ride.frost), "cả mai, đầu, chân phủ sương")
	ok(tw.back.get_node_or_null("frost_deck") != null and float((tw.back.get_node("frost_deck") as MeshInstance3D).material_override.get_shader_parameter("k")) > 0.8, "nền làng đóng sương")
	ok(tw.ride.head_pose().pitch > 0.2, "đầu gục")
	var chief := get_tree().get_first_node_in_group("noi:chief") as Node3D
	ok(chief != null and tw.speaker("chief") == chief and chief.global_position.distance_to(tw.tent.global_position) < 4.0, "trưởng làng đứng cạnh lều, là người nói của làng")
	p.global_position = TurtleWorld.BACK + Vector3(0, 0, 5.0); tw._snap_cam(); await sec(0.2); var sp := tw.cam.unproject_position(chief.global_position + Vector3.UP); var vs := get_viewport().get_visible_rect().size
	ok(sp.x > 60.0 and sp.x < vs.x - 60.0 and sp.y > vs.y * 0.14 and sp.y < vs.y * 0.6, "đứng ở chỗ vừa lên lưng là thấy cụ trong khung (%d, %d / %s)" % [sp.x, sp.y, vs])
	ok(chief.position.distance_to(FolkVillage.CHIEF) < 0.1 and tw._bsol.any(func(q: Array) -> bool: return (q[0] as Vector3).distance_to(TurtleWorld.BACK + FolkVillage.CHIEF) < 0.1 or (q[0] as Vector3).distance_to(FolkVillage.CHIEF) < 0.1) and not tw._bsol.any(func(q: Array) -> bool: return (q[0] as Vector3).distance_to(TurtleWorld.BACK + Vector3(-2.5, 0, -3.7)) < 0.1), "cụ đứng phía trước cạnh lều, khối chặn đi theo")
	ok(b.folk.folk.size() == 1 and not b.folk.saved_here(), "chưa cứu ai: một người sưởi lửa")
	ok(b._puffs.any(func(q: MeshInstance3D) -> bool: return float(q.get_meta("age")) < 3.3), "có thở khói")
	tw.ride.fade(true); ok(float(tw.ride.frost.get_shader_parameter("hide")) == 1.0, "rùa lấm chấm thì sương cũng ẩn"); tw.ride.fade(false)
	await down(); await sec(0.3)
	ok(tw.shell.frost != null and float(tw.shell.frost.get_shader_parameter("k")) > 0.8, "Cụ dưới đất cũng phủ sương")

func _manh() -> void:
	await moi(1); await sec(0.3); var b: BeastMood = m.beast; var at_ := p.global_position
	FxFine.of(tw)  # bộ hạt dùng chung của cả thế giới (một đèn loé, tắt khi không đánh): không tính là đèn của cảnh này
	var den := tw.find_children("*", "OmniLight3D", true, false).size()
	Story.mark("cuu_dan"); Story.mark("manh_am"); b.on_back({"ember": true, "npc": true, "stone": 0, "wood": 10, "horn": false})
	ok(b.scenes == 1 and b.ember != null and b.ember.position.distance_to(BeastMood.SPOT) > 1.0, "mảnh đá bay từ chỗ hero")
	ok(p.is_physics_processing() and m.open == null and not get_tree().paused, "không khoá cần, không dừng game")
	m.hud.set_process(false); m.hud.set_physics_process(false); p.move_input = Vector2(0, -1); await sec(0.4); var moved := p.global_position.distance_to(at_) > 0.5; await sec(0.8); var liec := tw._over; p.move_input = Vector2.ZERO; m.hud.set_process(true); m.hud.set_physics_process(true)
	ok(moved and liec == 0.0, "đang diễn vẫn chạy được, chạy thì máy quay không liếc")
	await sec(1.4)
	ok(b.placed and b.ember.position.distance_to(BeastMood.SPOT) < 0.05, "dưới 2,5 giây mảnh đá nằm trên mai")
	ok(b.cold < 0.3 and float(tw.ride.frost.get_shader_parameter("k")) < 0.3, "sương tan, Cụ ấm lên (%.2f)" % b.cold)
	ok(float((tw.back.get_node("frost_deck") as MeshInstance3D).material_override.get_shader_parameter("warm_r")) > 2.0, "sương tan loang quanh mảnh đá")
	ok(tw.ride.head_pose().pitch < 0.1, "Cụ ngẩng đầu")
	ok(b.folk.folk.size() == 2 and b.folk.saved_here(), "người được cứu có mặt trong làng")
	ok(_them() <= 60 and tw.find_children("*", "OmniLight3D", true, false).size() - den <= 2, "trên lưng thêm %d node, %d đèn" % [_them(), tw.find_children("*", "OmniLight3D", true, false).size() - den])
	b.on_back({"ember": true}); await sec(0.3); ok(b.scenes == 1, "lên lưng lần nữa không diễn lại")
	ok(b.folk.folk.all(func(q: Dictionary) -> bool: return (q.n as Node3D).position.z > tw.tent.position.z), "ban ngày dân ở quanh lửa")
	tw.night_t = 0.0; tw.waves = [{"t": 9999.0, "kind": "baby_lizard", "dir": "W", "i": 0}]; tw.cyc.start(DayCycle.P.NIGHT, 0.0); await sec(5.0)
	ok(b.folk.folk.all(func(q: Dictionary) -> bool: return (q.n as Node3D).position.z < tw.tent.position.z - 0.8), "đêm dân nép sau lều")
	await moi(1); await sec(0.2); b = m.beast; Story.mark("manh_am"); await sec(2.6)
	ok(b.scenes == 1 and b.placed, "chưa có tín hiệu back_home: vẫn diễn khi ở trên lưng")

func _qua_dem() -> void:
	await moi(2, ["manh_am"]); await sec(0.6); var b: BeastMood = m.beast; var c2 := b.cold
	ok(b.placed and b.scenes == 0 and b.ember != null and b.ember.position.distance_to(BeastMood.SPOT) < 0.05, "mở lại game: mảnh đá đã nằm sẵn, không diễn lại")
	var e2: float = b._light.light_energy
	await moi(3, ["manh_am"]); await sec(0.6); b = m.beast
	ok(c2 < 0.05 and b.cold < 0.05 and b._light.light_energy > e2 * 0.7, "ngày 3 Cụ vẫn ấm như ngày 2 (%.2f, %.2f), lửa không tàn" % [c2, b.cold])
	await moi(3); await sec(0.6); ok((m.beast as BeastMood).cold > 0.9, "không mảnh: ngày 3 lạnh buốt")

func _ban_do() -> void:
	giu = true; await moi(1); giu = false; ok(not m.open is JourneyMapScreen, "ngày 1 bản mới: không bản đồ nào tự mở")
	await shut(); Data.b4x.on["hud"] = false  # bản đồ đầy đủ (sau ba ngày đầu) vẫn phải chạy đúng
	var s := await ban_do("first"); await sec(0.1)
	ok(s.mode == "first" and s.walking, "bản đồ mở đầu, Cụ đang đi")
	ok(s.find_child("go", true, false) == null, "tự chạy thì không có nút phải bấm")
	await sec(0.3); var vs := get_viewport().get_visible_rect().size
	var tim := s._p(s.spot(Journey.stops().size() - 1) + Vector2(0, -105)); var cu := s._p(s.turtle_at())
	ok(tim.y > s._head_h() and tim.y < s._low() and cu.y > tim.y + 300.0 and cu.y < s._low() + 60.0 and tim.x > 0 and tim.x < vs.x, "một màn thấy cả Đá Tim cuối đường và Cụ Rùa ở đầu đường (%d, %d trong %d..%d)" % [tim.y, cu.y, s._head_h(), s._low()])
	ok(s.find_child("progress", true, false) != null, "có chấm đã đi được bao xa")
	ok(s.find_child("next_view", true, false) != null and s.find_child("need", true, false) != null and s.find_child("goal", true, false) != null, "nơi kế là cảnh nhỏ, hai hình lạnh → Đá Tim")
	await sec(1.8); ok(con(s), "chưa đóng khi chưa kể xong"); await sec(1.6); ok(not con(s) and not get_tree().paused, "khoảng 3 giây thì tự đóng")
	s = await ban_do("first"); await sec(0.5)
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; s._gui_input(e)
	ok(not con(s) and not s.walking and s.turtle_at().distance_to(s.spot(0)) < 1.0, "chạm là đóng ngay")
	Progress.s.rua.day = 2; s = await ban_do("move"); await sec(0.1)
	ok(s.turtle_at().distance_to(s.spot(0)) < 120.0, "sáng: đi từ nơi cũ"); await sec(1.6); ok(con(s) and s.turtle_at().distance_to(s.spot(1)) < 1.0, "tới nơi mới"); await sec(0.8); ok(not con(s), "bản đồ sáng tự đóng trong khoảng 2 giây")
	s = await ban_do("view"); await sec(3.5); ok(con(s) and s.find_child("go", true, false) != null and s.find_child("X", true, false) != null, "chế độ xem: không tự đóng"); s.close(); await sec(0.1)
	Progress.s.rua.day = 3; s = await ban_do("end"); await sec(0.3)
	ok(not s.can_close and (s.find_child("go", true, false) as Button).text.contains("Chơi lại") and s.find_child("next_view", true, false) != null, "hết bản thử: có nút chơi lại, hé cảnh ngày 4")
	ok((Journey.next().view as Array).any(func(q: Array) -> bool: return String(q[0]).ends_with("env_cage")) and (Journey.next().view as Array).any(func(q: Array) -> bool: return String(q[0]).contains("villager")), "nơi ngày 4: người trong lồng")
	s.queue_free(); m.open = null; get_tree().paused = false; Data.b4x.on["hud"] = true; await sec(0.1)

func _cham(s: JourneyMapScreen, at_: Vector2) -> void:
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = at_; e.pressed = true; s._gui_input(e); e = e.duplicate(); e.pressed = false; s._gui_input(e)

func _nhat_ky() -> void:
	await moi(2); await shut(); Data.b4x.on["hud"] = false; var s := await ban_do("view"); await sec(0.2)
	ok(s.diary_of(1).size() == Story.diary(1).size() and s.diary_of(1).size() > 3, "ngày đã qua: đủ lời")
	ok(s.diary_of(2).size() == 2 and s.diary_of(3).is_empty(), "hôm nay chưa làm: chỉ lời mở đầu; ngày chưa tới: không lộ")
	for q: Dictionary in Story.day(2).steps: if q.has("mark"): Story.mark(q.mark)
	ok(s.diary_of(2).size() == Story.diary(2).size(), "làm xong việc hôm nay: đủ lời")
	ok(s.find_child("diary", true, false) == null, "không tự mở")
	_cham(s, s._p(s.spot(2))); ok(s.find_child("diary", true, false) == null, "chạm nơi chưa tới: không mở")
	_cham(s, s._p(s.spot(0))); await sec(0.2); var d := s.find_child("diary", true, false)
	ok(d != null and d.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == String(Story.diary(1)[0][1])), "chạm nơi đã qua: hiện lời ngày đó")
	s.shut_diary(); await sec(0.1); ok(s.find_child("diary", true, false) == null and con(s), "đóng nhật ký, bản đồ còn"); s.close(); Data.b4x.on["hud"] = true

func _chu(root: Node) -> Array:  # chữ đang hiện, trừ nhãn nút và số
	return root.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree() and l.text.strip_edges() != "" and not l.get_parent() is Button).map(func(l: Label) -> String: return l.text)

func _khong_chu() -> void:
	NoRead.force("khongchu", true)
	await moi(2, ["manh_am", "cuu_dan"]); Data.b4x.on["hud"] = false
	for mode: String in ["move", "view", "end"]:
		var s := await ban_do(mode); await sec(0.2)
		ok(_chu(s).is_empty(), "không đọc, bản đồ %s: không còn chữ %s" % [mode, _chu(s)])
		if mode == "view": _cham(s, s._p(s.spot(0))); ok(s.find_child("diary", true, false) == null, "không đọc: không mở nhật ký")
		s.queue_free(); m.open = null; get_tree().paused = false; await sec(0.1)
	Data.b4x.on["hud"] = true; NoRead.force("khongchu", false)

# ---------------- chụp ảnh ----------------
func _chup(ten: String, cho: float = 0.4) -> void:
	await sec(cho); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [shots, ten]); print("ANH ", ten)
func _anh() -> void:
	DirAccess.make_dir_recursive_absolute(shots)
	await moi(2); var s := await ban_do("move"); await _chup("01_mo_dau", 0.3); await _chup("02_mo_dau_di", 1.0); s.dismiss(); await shut()
	await sec(0.2); tw._over = 30.0; await sec(2.0); (m.beast as BeastMood)._breath_t = 0.0; await _chup("03_ngay1_ca_con", 1.0)
	tw._over = 0.0; await _chup("04_ngay1_lang", 1.5)
	Story.mark("cuu_dan"); Story.mark("manh_am"); await _chup("05_manh_bay", 0.45); await _chup("06_suong_tan", 0.8); await _chup("07_cu_ngang_dau", 0.8); await _chup("08_am", 2.5)
	await moi(2, ["manh_am", "cuu_dan"]); await shut(); await _chup("09_ngay2_sang", 2.0); await _chup("10_ngay2_dung", 7.0)
	s = await ban_do("move"); await _chup("11_ban_do_sang", 1.2); s.dismiss()
	await moi(3, ["manh_am", "cuu_dan", "du_da"]); await shut(); await _chup("12_ngay3_co_manh", 4.0)
	await moi(3); await shut(); await _chup("13_ngay3_khong_manh", 4.0)
	s = await ban_do("view"); await _chup("14_xem"); s.open_diary(1); await _chup("15_nhat_ky"); s.shut_diary(); s.close()
	s = await ban_do("end"); await _chup("16_het"); s.queue_free(); m.open = null; get_tree().paused = false
	await moi(1); await shut(); await down(); p.global_position = tw.shell.global_position + Vector3(-8.5, 0, -3); p.global_position.y = 0.0; tw._snap_cam(); await _chup("17_duoi_dat", 1.2)
