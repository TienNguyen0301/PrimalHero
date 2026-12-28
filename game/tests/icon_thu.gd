extends Node
## Dựng hình nhỏ nguyên con cho màn Cự thú: nền trong, góc 3/4.
func _ready() -> void:
	var out := OS.get_environment("OUT")
	for k: String in Data.beasts.order:
		var vp := SubViewport.new(); vp.size = Vector2i(512, 512); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
		var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#cfe0dc"); e.ambient_light_energy = 0.72; we.environment = e; vp.add_child(we)
		var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-42, 32, 0); sun.light_energy = 1.25; vp.add_child(sun)
		var t := Turtle.new(); t.bd = Beast.of(k); vp.add_child(t); t.rotation.y = PI - 0.62
		if k == "turtle":
			TurtleZones.surface(t.deck, 0, Vector2(13.4, 19.0)); var tent: Node3D = Data.model("env", "env_chief_tent").instantiate(); t.deck.add_child(tent); tent.position = Vector3(0, 0, -3.0); Toon.apply(tent, true)
		var box := AABB(); var first := true
		for m in Toon.meshes(t): var b := m.global_transform * m.get_aabb(); box = b if first else box.merge(b); first = false
		var c := Camera3D.new(); c.fov = 24.0; vp.add_child(c); var d := Vector3(0, 0.55, 1).normalized(); c.position = box.get_center() + d * box.size.length() * 2.0; c.far = 600; c.look_at(box.get_center())
		for i in 6: await get_tree().process_frame
		var im := vp.get_texture().get_image(); var r := im.get_used_rect(); im = im.get_region(r); var s := maxi(r.size.x, r.size.y); var o := Image.create_empty(s, s, false, im.get_format()); o.blit_rect(im, Rect2i(Vector2i.ZERO, r.size), Vector2i((s - r.size.x) / 2, (s - r.size.y) / 2)); o.resize(256, 256, Image.INTERPOLATE_LANCZOS); o.save_png("%s/beast_%s.png" % [out, k]); vp.queue_free()
	print("ICON xong"); get_tree().quit()
