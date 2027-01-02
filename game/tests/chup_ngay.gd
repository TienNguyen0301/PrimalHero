extends "res://tests/bot_b4x.gd"
## Chụp một ngày của chương 2 tới 5: mỗi bước vài tấm ngay trong góc máy người chơi. Chỉ để NHÌN, không phải test.
## Tham số: tu=<ngày> out=<thư mục> [chon=a|b] [dem=1]
func _physics_process(_d: float) -> void: pass
func _shot(ten: String) -> void:
	RenderingServer.render_loop_enabled = true; await get_tree().process_frame; await get_tree().process_frame; await get_tree().process_frame
	get_viewport().get_texture().get_image().save_jpg("%s/%s_%s.jpg" % [a.out, a.tu, ten], 0.88); RenderingServer.render_loop_enabled = false
func _cho(s: float) -> void:
	var k := int(s * 30.0)
	for i in k: await get_tree().physics_frame
func _dong() -> void:
	for i in 12:
		if g.open == null: return
		_screen(); await _cho(0.1)
func _tele(q: Vector3) -> void: tw.player.global_position = Vector3(q.x, 0, q.z); tw.player.reset_physics_interpolation(); tw._snap_cam()
func _dung(q: Vector3, s: float) -> void:
	for i in int(s * 30.0):
		tw.player.global_position = Vector3(q.x, 0, q.z); await get_tree().physics_frame
func _toi_(q: Vector3) -> void:  # đi bộ thật tới đích (khiêng đồ, dẫn người không nhảy chỗ được)
	for i in 45:
		var d := Vector3(q.x, 0, q.z) - tw.player.global_position * Vector3(1, 0, 1)
		if d.length() > 0.9: tw.player.global_position += d.normalized() * 0.2
		await get_tree().physics_frame
func _ready() -> void:
	super(); _lam.call_deferred()
func _lam() -> void:
	set_process(false); await _cho(1.2); await _dong(); g.hud.set_process(true); tw.player.health.immune = true
	if a.has("lang"): await _shot("0lang")
	tw.leave(); await _cho(1.0); await _dong()
	if tw.at != "hunt": tw.leave(); await _cho(1.0); await _dong()
	if tw.at != "hunt": print("KHONG XUONG DUOC ", g.open); get_tree().quit(1); return
	await _shot("1xuong"); var st := tw.story; var k := 2
	while st and not st.done() and k < 12:
		var s := st.now(); var i0 := st.idx; var aim := st.aim(); var q: Vector3 = aim.get("p", tw.player.global_position)
		if s.type == "fork": var c: Dictionary = s.a if a.get("chon", "a") != "b" else s.b; q = (Vector3(s.a.at[0], 0, s.a.at[1]) + Vector3(s.b.at[0], 0, s.b.at[1])) * 0.5; _tele(q); await _cho(0.3); await _shot("%d%s" % [k, s.id]); q = Vector3(c.at[0], 0, c.at[1])
		_tele(q + Vector3(0.6, 0, 1.4)); await _cho(0.9)
		if st.idx == i0 or s.type in ["see", "trail"]: await _shot("%d%s" % [k, s.id])
		if s.type == "flee":
			for i in 150:
				tw.player.global_position += Vector3(0, 0, signf(float(s.to) - float(s.from)) * 0.16); await get_tree().physics_frame
				if i in [30, 90]: await _shot("%d%s_%d" % [k, s.id, i])
		for i in 60:
			if st.done() or st.idx != i0: break
			for e in tw.enemies.duplicate():
				if is_instance_valid(e) and not e.health.dead and i > 2: e.health.hold = false; e.health.plate = 1.0; e.health.hit(99999, 1.0, 1.0, false)
			var b := st.aim(); await _toi_(b.get("p", tw.player.global_position)); await _dong()
			if i == 2 and s.type in ["escort", "haul", "guard", "cross", "lead", "nests"]: await _shot("%d%s_b" % [k, s.id])
		if st.idx == i0: print("KET o buoc ", s.id); break
		k += 1
	await _cho(0.6); await _shot("%dxong" % k); print("CHUP XONG ngay %s, %d node, %d luot ve" % [a.tu, get_tree().get_node_count(), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)])
	if a.has("dem"): tw.board(); await _cho(1.5); await _dong(); tw.begin_night(); await _cho(9.0); await _shot("9dem")
	get_tree().quit(0)
