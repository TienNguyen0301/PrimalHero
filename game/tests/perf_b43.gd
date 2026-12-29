extends Node
## Mốc hiệu năng B4.3: cảnh nặng dựng từ bản lưu mẫu, đo trên máy đang chạy. Số khung hình ở đây là GPU phần mềm hoặc không có màn hình, KHÔNG phải FPS điện thoại; dùng để so trước và sau.
## Mỗi cảnh in: thời gian luật (physics) và khung (process) mỗi khung, lượt vẽ, tam giác, node, quái.
const CANH := [["dem", 13], ["dem", 25], ["dem", 40], ["dem", 45], ["san", 12], ["san", 24], ["san", 39]]
func _ready() -> void:
	seed(3); Progress.mode = "rua"; Progress.store = SaveStore.new("user://perf_b43.json"); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0
	for q: Array in CANH:
		var o := SaveStore.validate(JSON.parse_string(FileAccess.get_file_as_string("res://tests/luu_mau/ngay%02d_chuan.json" % q[1]))); o.settings.music = 0.0; o.settings.sfx = 0.0; Progress.s = o; Progress._auto_equip(); Progress.pending_levels = 0; Progress.load_source = "new"
		var m := TurtleMain.new(); add_child(m); var w := m.tw; await _cho(0.3); await _shut(m)
		if q[0] == "san": Tribe.d().route = "danger"; w.leave(); await _cho(1.2); await _shut(m)
		else: w.begin_night(); await _shut(m); w.night_t = 24.0; await _cho(0.6); await _shut(m)
		w.player.health.immune = true; w.tent.health.immune = true; var ph: Array = []; var pr: Array = []; var ve := 0; var tg := 0; var qu := 0; var nd := 0; var f0 := Engine.get_frames_drawn(); var t0 := Time.get_ticks_usec()
		while Time.get_ticks_usec() - t0 < 4000000:
			await get_tree().process_frame; ph.append(Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0); pr.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
			ve = maxi(ve, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))); tg = maxi(tg, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))); qu = maxi(qu, w.enemies.size()); nd = maxi(nd, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
		ph.sort(); pr.sort(); print("PERF " + JSON.stringify({"canh": "%s %d" % q, "khung_giay": roundi((Engine.get_frames_drawn() - f0) / 4.0), "luat_ms": snappedf(ph[ph.size() / 2], 0.01), "luat_p95": snappedf(ph[int(ph.size() * 0.95)], 0.01), "khung_ms": snappedf(pr[pr.size() / 2], 0.01), "khung_p95": snappedf(pr[int(pr.size() * 0.95)], 0.01), "luot_ve": ve, "tam_giac": tg, "node": nd, "quai": qu}))
		m.queue_free(); get_tree().paused = false; await get_tree().process_frame; await get_tree().process_frame
	print("MAY %s %s, %d nhân, %s" % [OS.get_processor_name(), RenderingServer.get_video_adapter_name(), OS.get_processor_count(), get_viewport().size]); get_tree().quit()
func _cho(t: float) -> void: await get_tree().create_timer(t).timeout
func _shut(m: TurtleMain) -> void:
	await get_tree().process_frame
	while m.open: m.open.close(); await get_tree().process_frame; await get_tree().process_frame
