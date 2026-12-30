extends Node
## B4.4 G5: đo khung hình đêm 30, 37, 39, 44 trên làng thật (bản lưu bot A seed 11 ở đúng ngày đó). Tắt vsync; web không tắt được nên trần là tần số màn hình.
## Tham số: ngay=30,37,39,44 giay=30 chat=1 (chất lượng 0..2) phut=0 (>0: lặp vòng cho đủ số phút, soi tụt dần).
## Headless không vẽ gì nên FPS vô nghĩa: từ chối. Bản thử chép file này sang res://thu/do_fps.gd để đo trên web, điện thoại.
var a: Dictionary = {}  # khoi.gd của bản thử điền sẵn; máy bàn lấy từ dòng lệnh
var _chu: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if a.is_empty():
		for q in OS.get_cmdline_user_args():
			var k := q.split("=")
			if k.size() == 2: a[k[0]] = k[1]
	if DisplayServer.get_name() == "headless":
		_in("PERF_B44: TỪ CHỐI đo FPS khi chạy --headless (không vẽ khung nào). Cần màn hình thật."); get_tree().quit(2); return
	var cl := CanvasLayer.new(); cl.layer = 126; add_child(cl); _chu = Label.new(); _chu.position = Vector2(30, 420); _chu.add_theme_font_size_override("font_size", 30); _chu.add_theme_constant_override("outline_size", 8); _chu.add_theme_color_override("font_outline_color", Color.BLACK); cl.add_child(_chu)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; seed(3)
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://perf_b44.json")  # file riêng: không đụng bản đang chơi
	Late.start(get_tree()); await _cho(0.5)
	while not Late.full: await _cho(0.5)  # web: chờ gói thứ hai, không thì đo cảnh thiếu model
	var gpu := RenderingServer.get_video_adapter_name(); var mem := gpu.to_lower()
	_in("Máy: %s | %s | GPU %s | CPU %s | cửa sổ %s | tần số màn %.0f" % [OS.get_name(), OS.get_model_name(), gpu, OS.get_processor_name(), DisplayServer.window_get_size(), DisplayServer.screen_get_refresh_rate()])
	if "llvmpipe" in mem or "swiftshader" in mem or "softpipe" in mem: _in("CẢNH BÁO: vẽ bằng phần mềm, số dưới đây KHÔNG dùng để nghiệm thu")
	var dir := "res://thu/luu/" if (get_script() as Script).resource_path.begins_with("res://thu/") else "res://tests/luu_fps/"
	var days := String(a.get("ngay", "30,37,39,44")).split(","); var t_all := Time.get_ticks_msec(); var vong := 0; var n := 0; var hong := 0
	while true:
		vong += 1
		for d: String in days:
			n += 1
			if not await _do(dir + "b44_ngay%s.json" % d, vong): hong += 1
		if (Time.get_ticks_msec() - t_all) / 60000.0 >= float(a.get("phut", "0")): break
	_in("PERF_B44: %d test, %d hỏng" % [n, hong])
	if not OS.has_feature("web"): get_tree().quit(1 if hong else 0)

func _do(p: String, vong: int) -> bool:
	var o := SaveStore.validate(JSON.parse_string(FileAccess.get_file_as_string(p)))
	if o.is_empty(): _in("HONG không đọc được " + p); return false
	o.settings.music = 0.0; o.settings.sfx = 0.0; o.settings.quality = int(a.get("chat", "1"))
	Progress.s = o; Progress._auto_equip(); Progress.pending_levels = 0; Progress.load_source = "new"
	var m := TurtleMain.new(); add_child(m); var w := m.tw; await _cho(1.0); await _shut(m)
	w.apply_quality(); w.begin_night(); await _shut(m); w.player.health.immune = true; w.tent.health.immune = true; w.night_t = 0.0
	await _cho(1.0); await _shut(m)  # bỏ khung giật lúc dựng cảnh
	var ms: PackedFloat32Array = []; var ve := 0; var tg := 0; var qu := 0; var nd := 0; var dur := float(a.get("giay", "30")) * 1000000.0
	var t0 := Time.get_ticks_usec(); var l := t0; var dong := 0
	while Time.get_ticks_usec() - t0 < dur and w.cyc.phase == DayCycle.P.NIGHT:
		await get_tree().process_frame; var now := Time.get_ticks_usec()
		if m.open: m.open.close(); dong += 1; l = Time.get_ticks_usec(); continue  # bảng lên cấp, thoại dừng game: đóng, không tính khung đó
		ms.append((now - l) / 1000.0); l = now
		ve = maxi(ve, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))); tg = maxi(tg, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		qu = maxi(qu, w.enemies.size()); nd = maxi(nd, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
	var that := (Time.get_ticks_usec() - t0) / 1000000.0; m.queue_free(); get_tree().paused = false; await _cho(0.5)
	if ms.size() < 2: _in("HONG ngày %s: không đo được khung nào" % p); return false
	var tong := 0.0
	for x in ms: tong += x
	var s := ms.duplicate(); s.sort(); s.reverse(); var k := maxi(1, ceili(s.size() * 0.01)); var cham := 0.0
	for i in k: cham += s[i]
	_in("vòng %d, đêm %d: FPS TB %.1f | 1%% thấp %.1f | khung chậm nhất %.1f ms | lượt vẽ %d | tam giác %d | node %d | quái %d | %.0f giây, %d khung, đóng %d bảng" % [vong, int(o.rua.day), 1000.0 * ms.size() / tong, 1000.0 * k / cham, s[0], ve, tg, nd, qu, that, ms.size(), dong])
	return true

func _in(t: String) -> void:
	print(t)
	if _chu: _chu.text = (_chu.text + "\n" + t).right(1600); _chu.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _chu.size.x = 1000

func _cho(t: float) -> void: await get_tree().create_timer(t, true, false, true).timeout
func _shut(m: TurtleMain) -> void:
	await get_tree().process_frame
	while m.open: m.open.close(); await get_tree().process_frame; await get_tree().process_frame
