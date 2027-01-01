extends Node3D
## Thử năng lực renderer: mỗi ô một kỹ thuật, chụp một ảnh và in số đo. Chạy được cả trên máy và trên web (console).
## Hàng 1: 1 hạt GPU thường · 2 GPU + turbulence · 3 GPU + attractor · 4 GPU trail · Hàng 2: 5 mờ theo độ sâu (DEPTH_TEXTURE) · 6 méo nền (SCREEN_TEXTURE) · 7 màu > 1 (glow) · 8 cộng sáng
const X := [-3.0, -1.0, 1.0, 3.0]
func _o(p: Vector3, m: Mesh, mat: Material) -> MeshInstance3D: var o := MeshInstance3D.new(); o.mesh = m; o.material_override = mat; o.position = p; add_child(o); return o
func _sh(c: String) -> ShaderMaterial: var s := Shader.new(); s.code = "shader_type spatial; render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never" + c; var m := ShaderMaterial.new(); m.shader = s; return m
func _ready() -> void:
	var glow := OS.get_cmdline_user_args().has("glow"); var co_hat := OS.get_cmdline_user_args().has("hat"); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 8.4; cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.position = Vector3(0, 0, 10); add_child(cam)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("#2b3a4a"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE
	if glow: e.glow_enabled = true; e.glow_intensity = 1.0; e.glow_hdr_threshold = 1.0
	we.environment = e; add_child(we); var bm := StandardMaterial3D.new(); bm.albedo_color = Color("#6b8f5a"); bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in (4 if co_hat else 0):
		var g := GPUParticles3D.new(); g.amount = 60; g.lifetime = 1.2; g.fixed_fps = 0; var pm := ParticleProcessMaterial.new(); pm.direction = Vector3.UP; pm.spread = 25.0; pm.initial_velocity_min = 1.2; pm.initial_velocity_max = 1.8; pm.gravity = Vector3.ZERO; pm.color = Color(1.0, 0.7, 0.3)
		if i == 1: pm.turbulence_enabled = true; pm.turbulence_noise_strength = 4.0; pm.turbulence_noise_scale = 1.5; pm.turbulence_influence_min = 0.4; pm.turbulence_influence_max = 0.6
		if i == 2: var at := GPUParticlesAttractorSphere3D.new(); at.radius = 1.5; at.strength = 12.0; at.position = Vector3(X[i] + 0.6, 2.6, 0); add_child(at)
		if i == 3: g.trail_enabled = true; g.trail_lifetime = 0.4
		g.process_material = pm; var q: Mesh = QuadMesh.new(); (q as QuadMesh).size = Vector2(0.07, 0.07)
		if i == 3: var rb := RibbonTrailMesh.new(); rb.size = 0.07; q = rb
		var mt := StandardMaterial3D.new(); mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.vertex_color_use_as_albedo = true; mt.use_particle_trails = i == 3; q.surface_set_material(0, mt); g.draw_pass_1 = q; g.position = Vector3(X[i], 1.6, 0); add_child(g); print("KT hạt %d" % (i + 1))
	for i in 4: var b := BoxMesh.new(); b.size = Vector3(1.6, 0.5, 1.0); _o(Vector3(X[i], -1.5, 0), b, bm)
	var d := QuadMesh.new(); d.size = Vector2(1.5, 1.5)
	# 5: tấm cắt qua khối; có đọc độ sâu thì mép giao mềm
	var s5 := _o(Vector3(X[0], -1.2, 0.3), d, _sh(", blend_mix; uniform sampler2D z : hint_depth_texture, filter_nearest, repeat_disable; void fragment() { float a = texture(z, SCREEN_UV).r; vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, a * 2.0 - 1.0, 1.0); float k = clamp((VERTEX.z - v.z / v.w) / 0.5, 0.0, 1.0); ALBEDO = vec3(1.0, 0.8, 0.5); ALPHA = k; }")); s5.rotation.x = -0.7
	_o(Vector3(X[1], -1.3, 0.8), d, _sh(", blend_mix; uniform sampler2D s : hint_screen_texture, filter_linear; void fragment() { vec2 u = UV * 2.0 - 1.0; float r = length(u); float w = smoothstep(0.5, 0.8, r) * smoothstep(1.0, 0.8, r); ALBEDO = texture(s, SCREEN_UV + u * w * 0.03).rgb + w * 0.15; ALPHA = step(r, 1.0); }"))
	_o(Vector3(X[2], -1.3, 0.8), d, _sh(", blend_mix; void fragment() { float r = length(UV * 2.0 - 1.0); ALBEDO = vec3(3.0, 1.8, 0.7); ALPHA = step(r, 0.25); }"))
	_o(Vector3(X[3], -1.3, 0.8), d, _sh(", blend_add; void fragment() { float r = length(UV * 2.0 - 1.0); ALBEDO = vec3(1.0, 0.6, 0.25) * exp(-r * r * 6.0) * (1.0 - r); }"))
	await get_tree().create_timer(1.6).timeout; await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); var at2 := func(x: float, y: float) -> String: return im.get_pixelv(Vector2i(cam.unproject_position(Vector3(x, y, 0.8)) * Vector2(im.get_size()) / get_viewport().get_visible_rect().size)).to_html(false)
	print("KT glow=%s lõi %s, cách lõi 0.35m %s (nền khối 6b8f5a) | %s | %s" % [glow, at2.call(1.0, -1.3), at2.call(1.35, -1.3), RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version()])
	if not OS.has_feature("web"):
		for q in OS.get_cmdline_user_args(): if q.begins_with("ra="): im.save_png(q.substr(3))
		get_tree().quit()
