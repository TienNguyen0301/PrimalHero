extends SceneTree
## Chụp nhiều icon một lần, tự cắt sát rồi canh giữa. godot --path game -s ../tools/v3/icons_batch.gd -- <file json> <thư mục ra>
## json: {tên: {"m": [[glb trong assets/models, x, y, z, góc y, cỡ, ảnh bề mặt hoặc "", màu hoặc ""]…], "yaw": góc, "tilt": độ cúi, "px": 256}}
func _init() -> void: _go.call_deferred()
func _go() -> void:
	var a := OS.get_cmdline_user_args(); var L: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[0])); var vp := SubViewport.new(); vp.size = Vector2i(1024, 1024); vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; root.add_child(vp)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#e4dcff"); e.ambient_light_energy = 0.9; we.environment = e; vp.add_child(we); var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-48, 34, 0); l.light_energy = 1.5; vp.add_child(l); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.far = 200.0; vp.add_child(c); c.current = true
	for n: String in L:
		var q: Dictionary = L[n]; var o := Node3D.new(); vp.add_child(o); o.rotation_degrees.y = float(q.get("yaw", 30)); var bb := AABB(); var first := true
		for m: Array in q.m:
			var x: Node3D = load("res://assets/models/%s.glb" % m[0]).instantiate(); o.add_child(x); x.position = Vector3(m[1], m[2], m[3]); x.rotation_degrees.y = m[4]; x.scale = Vector3.ONE * float(m[5])
			for ap: AnimationPlayer in x.find_children("*", "AnimationPlayer", true, false): ap.play("Idle" if ap.has_animation("Idle") else ap.get_animation_list()[0]); ap.seek(0.4, true)
			for g: MeshInstance3D in x.find_children("*", "MeshInstance3D", true, false):
				var t := g.global_transform * g.get_aabb(); bb = t if first else bb.merge(t); first = false
				for i in g.mesh.get_surface_count():
					var mt := g.mesh.surface_get_material(i) as BaseMaterial3D
					if mt and (String(m[6]) != "" or String(m[7]) != ""):
						mt = mt.duplicate()
						if String(m[6]) != "": mt.albedo_texture = load("res://assets/models/%s.jpg" % m[6])
						if String(m[6]) != "" and ResourceLoader.exists("res://assets/models/%s_glow.jpg" % m[6]): mt.emission_texture = load("res://assets/models/%s_glow.jpg" % m[6])
						if String(m[7]) != "": mt.albedo_color = Color(String(m[7]))
						g.set_surface_override_material(i, mt)
		var tilt := deg_to_rad(float(q.get("tilt", 24))); var ct := bb.get_center(); c.size = bb.size.length() * 1.08; c.position = ct + Vector3(0, sin(tilt), cos(tilt)) * 60.0; c.look_at(ct)
		if q.has("view"): c.size = float(q.view[0]); c.position = Vector3(0, float(q.view[1]), 12); c.rotation = Vector3.ZERO  # khung cố định, không cắt
		for i in 5: await process_frame
		var im := vp.get_texture().get_image(); var r := im.get_used_rect() if not q.has("view") else Rect2i(0, 0, 1024, 1024); im = im.get_region(r); var px := int(q.get("px", 192)); var k := (px - (0.0 if q.has("view") else 8.0)) / maxf(r.size.x, r.size.y); im.resize(maxi(1, int(r.size.x * k)), maxi(1, int(r.size.y * k)), Image.INTERPOLATE_LANCZOS); var out := Image.create_empty(px, px, false, im.get_format()); out.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), (Vector2i(px, px) - im.get_size()) / 2); out.save_png(a[1].path_join(n + ".png")); o.free()
	quit()
