extends Node3D
## Công cụ: chụp model nền trong suốt (làm hình món đồ) và đo xương hero. -- out=<dir> what=bones|icons|hero
var a := {}
func _ready() -> void:
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); a[k[0]] = k[1]
	if a.what == "bones":
		var m: Node3D = load("res://assets/models/heroes/hero_roc.glb").instantiate(); add_child(m); var s: Skeleton3D = m.find_children("*", "Skeleton3D", true, false)[0]
		for i in s.get_bone_count(): var t := s.global_transform * s.get_bone_global_rest(i); print("%s %s | cha %s" % [s.get_bone_name(i), t.origin.snappedf(0.001), s.get_bone_name(s.get_bone_parent(i)) if s.get_bone_parent(i) >= 0 else "-"])
		for x in Toon.meshes(m): print(x.name, " ", x.get_aabb(), " ", x.mesh.get_surface_count())
	else: await _shoot()
	get_tree().quit()

func _shoot() -> void:
	var vp := SubViewport.new(); vp.size = Vector2i(512, 512); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-42, 28, 0); l.light_energy = 1.25; vp.add_child(l); var env := Environment.new(); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color("#c2c8dc"); env.ambient_light_energy = 0.55; env.background_mode = Environment.BG_CLEAR_COLOR; var we := WorldEnvironment.new(); we.environment = env; vp.add_child(we)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; vp.add_child(cam)
	for f: String in String(a.list).split(","):
		var p := f.split(":"); var m: Node3D = load("res://assets/models/%s.glb" % p[0]).instantiate(); vp.add_child(m); Toon.apply(m, true, 0.9); var ap := Toon.anim(m)
		if ap: ap.stop()
		if a.has("skin"):
			for x in Toon.meshes(m): (x.get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("tex", load("res://assets/models/heroes/skins/roc_%s_albedo.jpg" % a.skin)); (x.get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("glow", load("res://assets/models/heroes/skins/roc_%s_glow.jpg" % a.skin))
		if a.has("wear"):
			for g: String in String(a.wear).split("+"):
				for sd: float in ([1.0, -1.0] if g.contains("boots") else [0.0]):
					var q: Node3D = load("res://assets/models/gear/%s.glb" % g).instantiate(); m.add_child(q); Toon.apply(q, true, 0.9); q.position = Vector3(0.16 * sd, 0.26, -0.005)  if sd != 0.0 else Vector3.ZERO; q.scale.x = -1.0 if sd < 0.0 else 1.0
		for v: String in String(a.get("views", "25/-18")).split("+"):
			var r := v.split("/"); var bb := AABB(); var first := true; var b := Basis.from_euler(Vector3(deg_to_rad(float(r[1])), deg_to_rad(float(r[0])), 0))
			for x in Toon.meshes(m):
				var q: AABB = x.global_transform * x.get_aabb(); bb = q if first else bb.merge(q); first = false
			if a.has("wear"): bb = AABB(Vector3(-0.65, 0, -0.4), Vector3(1.3, 2.05, 0.8))
			if a.has("box"): var z := String(a.box).split("/"); bb = AABB(Vector3(float(z[0]) - float(z[3]) * 0.5, float(z[1]) - float(z[3]) * 0.5, float(z[2])), Vector3(float(z[3]), float(z[3]), 0.01))
			var c := bb.get_center(); var mx := 0.0; var o := b.transposed()
			for i in 8: var e := o * (bb.get_endpoint(i) - c); mx = maxf(mx, maxf(absf(e.x), absf(e.y)))
			cam.global_transform = Transform3D(b, c + b.z * 10.0); cam.size = mx * 2.0 * float(a.get("zoom", "1.0")); await get_tree().process_frame; await get_tree().process_frame; await RenderingServer.frame_post_draw
			var im := vp.get_texture().get_image(); im.save_png("%s/%s_%s.png" % [a.out, p[p.size() - 1].get_file() + String(a.get("tag", "")), r[0]])
		m.free()
