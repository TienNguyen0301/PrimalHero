extends Node3D
## Dựng hình biểu tượng từ chính mẫu vật trong game (chum nước, miệng hơi): -- out=<thư mục>
func _ready() -> void:
	Progress.mode = "rua"; Progress.s["rua"] = {"cal": 2}; var out := OS.get_cmdline_user_args()[0].trim_prefix("out=")
	var vp := SubViewport.new(); vp.size = Vector2i(256, 256); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, 35, 0); s.light_energy = 1.2; vp.add_child(s); var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 0.55; we.environment = e; vp.add_child(we)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; vp.add_child(c); c.current = true
	for k: String in ["quartz", "bait"]:  # đã vẽ trước: water, steam
		var n: Node3D = BossHome.pot() if k == "water" else Data.model("env", {"steam": "env_steam_vent", "quartz": "env_quartz", "bait": "env_bush_berries"}[k]).instantiate(); vp.add_child(n)
		if k != "water": Toon.apply(n, false, 1.6)
		var b := AABB(); for m in Toon.meshes(n): b = b.merge(n.global_transform.affine_inverse() * m.global_transform * m.get_aabb()) if b.size != Vector3.ZERO else m.global_transform * m.get_aabb()
		c.size = maxf(b.size.y, b.size.x) * 1.35; c.rotation_degrees = Vector3(-38, 20, 0); c.position = b.get_center() + c.basis.z * 12.0
		for i in 6: await get_tree().process_frame
		vp.get_texture().get_image().save_png("%s/%s.png" % [out, k]); print("KET ", k, b); n.queue_free(); await get_tree().process_frame
	get_tree().quit()
