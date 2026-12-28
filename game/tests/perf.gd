extends Node
## Đo khung hình trên máy đang chạy: rừng 25 quái đang đánh, tắt vsync. In FPS, số lượt vẽ, tam giác.
func _ready() -> void:
	Progress.store = SaveStore.new("user://perf.json"); Progress.s = SaveStore.fresh(); Progress.s.settings.sfx = 0.0; Progress.s.settings.music = 0.0; Progress.s.level = 4; Progress.s.weapons = {"pebble": 1, "fire_bomb": 1, "oil_flask": 1}; Progress.s.equipped = ["pebble", "fire_bomb", "oil_flask"]; Progress.load_source = "main"
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); var g := GameMain.new(); add_child(g); var w := g.world; w.player.health.immune = true; w.player.global_position = Vector3(-11, 0, 9)
	for i in 21: w.spawn(["rock_lizard", "wild_boar", "wild_monkey"][i % 3], Vector3(-11 + cos(i) * 4.5, 0, 9 + sin(i) * 4.5)).health.max_hp = 9999
	for e in w.enemies: e.health.hp = 9999
	await get_tree().create_timer(1.5).timeout
	for q in 3:
		Progress.s.settings.quality = q; w.apply_quality(); await get_tree().create_timer(0.4).timeout
		var f0 := Engine.get_frames_drawn(); var t0 := Time.get_ticks_usec(); var worst := 0; var l := t0; var d := 0; var tr := 0
		while Time.get_ticks_usec() - t0 < 2200000:
			await get_tree().process_frame; var now := Time.get_ticks_usec(); worst = maxi(worst, now - l); l = now; d = maxi(d, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))); tr = maxi(tr, int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		print("chat luong %d: %.0f FPS, khung cham nhat %.1f ms, luot ve %d, tam giac %d, quai %d" % [q, (Engine.get_frames_drawn() - f0) / 2.2, worst / 1000.0, d, tr, w.enemies.size()])
	print(RenderingServer.get_video_adapter_name(), " ", get_viewport().size); get_tree().quit()
