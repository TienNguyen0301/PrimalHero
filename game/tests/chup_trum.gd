extends "res://tests/bot_b4x.gd"
## Dàn cảnh đêm trùm để nhìn hình: tu=<15|27|40|45> out=<thư mục>. Trùm lên ngay, hero đứng đúng chỗ, chụp lúc sẵn sàng, lúc trúng, lúc ngã.
var _i := 0
func _sh(k: String) -> void:
	_i += 1; print("CHUP ", k, " ", t, " ", Engine.get_process_frames()); if DisplayServer.get_name() == "headless": return
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%02d_%s.jpg" % [a.out, _i, k], 0.88)
func _ready() -> void:
	super(); set_process(false); set_physics_process(false); _canh.call_deferred()
func _goal(_w: World, p: Player) -> Vector3: return p.global_position
func _canh() -> void:
	while tw == null or g.open != null or tw._busy: if g.open: _screen(); await get_tree().create_timer(0.1).timeout
	if Tribe.stage() < 5: Tribe.d().flags[Tribe.heart_flag()] = true
	tw.begin_night(); tw.night_t = 1.6; var p := tw.player; p.health.immune = true
	while tw.boss == null:
		if g.open: _screen()
		await get_tree().process_frame
	var b: NightBoss = tw.boss; b._climb = 0.01; tw.waves.clear(); var h := tw.home as BossHome
	for i in 4: await get_tree().physics_frame
	if h.vents: var q: Vector3 = h.vents[0].p; b.global_position = q + Vector3(0, 0, 3.6); p.global_position = tw.inside(q + Vector3(0.6, 0, -3.2))
	elif h.jars: var q: Vector3 = h.jars[0].p; b.global_position = q + Vector3(0.5, 0, 7.0); p.global_position = q + Vector3(-2.2, 0, 1.2)
	else: b.global_position = tw.BACK + Vector3(0, 0, 5.5); p.global_position = tw.BACK + Vector3(0.5, 0, 0.5)
	p.reset_physics_interpolation(); b.reset_physics_interpolation()
	if h.vents.is_empty() and h.jars.is_empty(): h.grow([p.global_position + Vector3(0.2, 0, 2.2)], p.global_position)
	await get_tree().create_timer(0.9).timeout; await _sh("san")
	if h.jars: p.global_position = h.jars[0].p; await get_tree().create_timer(0.45).timeout; await _sh("vac")
	var n0 := h.n_; var t0 := Time.get_ticks_msec()
	if h.jars: b.global_position = p.global_position + Vector3(0.5, 0, 4.9)
	while h.n_ == n0 and Time.get_ticks_msec() - t0 < 50000:
		p.move_input = Vector2.ZERO; if g.open: _screen()
		await get_tree().process_frame
	for w: float in [0.03, 0.12, 0.2, 0.35, 0.8]: await get_tree().create_timer(w).timeout; await _sh("nga")
	print("KET THUC DAT nga ", h.n_); get_tree().quit()
