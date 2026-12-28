extends Node
## Dựng ảnh nhân vật cho UI từ model của game (nền trong suốt) vào assets/ui/art.
## xvfb-run godot --path game res://tests/render_ui.tscn
const LIST := [["heroes", "hero_%s"], ["creatures", "boss_stonehorn_king", "boss", 460, 460, 1.0, 0.5, 0.45], ["creatures", "pet_stone_monkey", "pet", 320, 320, 1.08, 0.5, 0.5], ["creatures", "npc_chief_guide", "chief", 320, 320, 0.62, 0.72, 0.3]]

func _ready() -> void:
	if OS.get_cmdline_user_args().has("turtle"):
		await _shot("creatures", "turtle_elder", "turtle", 420, 420, 0.62, 0.6, 0.55); get_tree().quit()
		return
	DirAccess.make_dir_recursive_absolute("res://assets/ui/art")
	for id: String in Data.HEROES:
		await _shot("heroes", "hero_" + id, "face_" + id, 256, 256, 0.52, 0.74, 0.35); await _shot("heroes", "hero_" + id, "head_" + id, 320, 320, 0.46, 0.79, 0.35); await _shot("heroes", "hero_" + id, "full_" + id, 480, 720, 1.10, 0.5, 0.45)
	for q: Array in LIST.slice(1): await _shot(q[0], q[1], q[2], q[3], q[4], q[5], q[6], q[7])
	get_tree().quit()

func _shot(kind: String, id: String, out: String, w: int, h: int, zoom: float, cy: float, yaw: float) -> void:
	var v := SubViewport.new(); v.size = Vector2i(w, h) * 2; v.transparent_bg = true; v.own_world_3d = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v)
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#c4d2dc"); e.ambient_light_energy = 0.5; env.environment = e; v.add_child(env)
	var li := DirectionalLight3D.new(); li.rotation_degrees = Vector3(-38, -30, 0); li.light_color = Color("#fff0d6"); li.light_energy = 1.15; v.add_child(li)
	var m: Node3D = Data.model(kind, id).instantiate(); v.add_child(m); m.rotation.y = yaw; Toon.apply(m); var ap := Toon.anim(m)
	if ap and ap.has_animation("Idle"): ap.play("Idle"); ap.seek(0.2, true)
	var bb := AABB(); var first := true
	for mi in Toon.meshes(m):
		var b := mi.global_transform * mi.get_aabb(); bb = b if first else bb.merge(b); first = false
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; var span := maxf(bb.size.y, bb.size.x * h / w) if zoom > 0.9 else bb.size.y
	c.size = span * zoom; v.add_child(c); var mid := Vector3(bb.get_center().x, bb.position.y + bb.size.y * cy, bb.get_center().z); if id == "turtle_elder":  # thân dài 35 m: ngắm thẳng vào đầu
		mid = Vector3(0, 5.3, 14.6).rotated(Vector3.UP, yaw); c.size = 7.4; c.far = 200.0
	c.position = mid + (Vector3(0, 1.2, 8) if id != "turtle_elder" else Vector3(0, 6, 40)); c.look_at(mid); c.current = true
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var im := v.get_texture().get_image(); im.convert(Image.FORMAT_RGBA8); im.resize(w, h, Image.INTERPOLATE_LANCZOS)
	if out.begins_with("face") or out == "turtle":  # cắt tròn để nằm gọn trong vòng đá
		for y in h:
			for x in w:
				var k := clampf(w * 0.5 - Vector2(x + 0.5 - w * 0.5, y + 0.5 - h * 0.5).length(), 0.0, 1.0)
				if k < 1.0:
					var q := im.get_pixel(x, y); q.a *= k; im.set_pixel(x, y, q)
	if out.begins_with("head"):  # tóc được trồi lên khỏi vòng xương như concept, phần vai cắt theo vòng
		for y in range(h / 2, h):
			for x in w:
				var k := clampf(w * 0.5 - Vector2(x + 0.5 - w * 0.5, y + 0.5 - h * 0.5).length(), 0.0, 1.0)
				if k < 1.0:
					var q := im.get_pixel(x, y); q.a *= k; im.set_pixel(x, y, q)
	im.save_png("res://assets/ui/art/%s.png" % out); print(out, " ", bb.size); v.queue_free()
