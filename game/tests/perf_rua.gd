extends Node
## Đo khung hình chế độ Lưng Rùa trên máy đang chạy, tắt vsync: đêm trùm làng cấp 3, đêm đông, ban ngày cạnh rùa.
func _ready() -> void:
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://perf_rua.json"); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	for k: String in ["dem trum", "dem 4", "canh rua"]:
		Progress.s = SaveStore.fresh(); Progress.s.settings.sfx = 0.0; Progress.s.settings.music = 0.0; Progress.s.level = 5; Progress.s.tutorial = 2; Progress.s.rua.day = {"dem trum": 5, "dem 4": 4, "canh rua": 2}[k]; Progress.s.rua.flags = {"bup": true, "heart": true}; Progress.s.weapons = {"sling": 4, "spear": 4}; Progress._fit()
		for id: String in ["bench", "store", "tower", "fence"]: Progress.s.rua.build[id] = {"lv": 3, "paid": {}, "broken": false}
		var m := TurtleMain.new(); add_child(m); var w := m.tw; await get_tree().create_timer(0.3).timeout; await _shut(m)
		if k == "canh rua": w.leave(); await get_tree().create_timer(1.2).timeout; await _shut(m); w.player.global_position = Vector3(31, 0, 26)
		else: w.begin_night(); await _shut(m); w.night_t = 3.0; await get_tree().create_timer(3.5).timeout; await _shut(m)
		w.player.health.immune = true
		for q in 3:
			Progress.s.settings.quality = q; w.apply_quality(); await get_tree().create_timer(0.3).timeout
			var f0 := Engine.get_frames_drawn(); var t0 := Time.get_ticks_usec(); var worst := 0; var l := t0; var d := 0; var tr := 0
			while Time.get_ticks_usec() - t0 < 1800000:
				await get_tree().process_frame; var now := Time.get_ticks_usec(); worst = maxi(worst, now - l); l = now; d = maxi(d, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))); tr = maxi(tr, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
			print("%s, chat luong %d: %.0f FPS, khung cham nhat %.1f ms, luot ve %d, tam giac %d, quai %d" % [k, q, (Engine.get_frames_drawn() - f0) / 1.8, worst / 1000.0, d, tr, w.enemies.size()])
		m.queue_free(); get_tree().paused = false; await get_tree().process_frame; await get_tree().process_frame
	print(RenderingServer.get_video_adapter_name(), " ", get_viewport().size); get_tree().quit()

func _shut(m: TurtleMain) -> void:
	await get_tree().process_frame
	while m.open: m.open.close(); await get_tree().process_frame; await get_tree().process_frame
