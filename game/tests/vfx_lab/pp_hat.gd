## Phương pháp hạt GPU: lưỡi lửa, lõi, mảng đứt, khói, tàn; mỗi lớp một GPUParticles3D, ảnh vẽ bằng tools/vfx/anh_hat.py.
const D := "res://tests/vfx_lab/"

static func _curve(pts: Array) -> CurveTexture:
	var c := Curve.new(); c.max_value = 2.0
	for q: Vector2 in pts: c.add_point(q)
	var t := CurveTexture.new(); t.curve = c; return t

static func _ramp(offs: PackedFloat32Array, al: PackedFloat32Array) -> GradientTexture1D:
	var g := Gradient.new(); var cs := PackedColorArray()
	for a in al: cs.append(Color(1, 1, 1, a))
	g.offsets = offs; g.colors = cs
	var t := GradientTexture1D.new(); t.gradient = g; return t

static func _sh(name: String, prio: int, par: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load(D + name + ".gdshader"); m.render_priority = prio
	for k: String in par: m.set_shader_parameter(k, par[k])
	return m

## c: n số hạt, life tuổi thọ, ban bán kính sinh, v0 v1 vận tốc đầu, g gia tốc, s0 s1 cỡ, cong đường cỡ, off lệch gốc
static func _emit(root: Node3D, m: ShaderMaterial, base_mid: bool, c: Dictionary) -> void:
	var p := GPUParticles3D.new(); p.amount = c.n; p.lifetime = c.life; p.preprocess = c.life * 2.0; p.local_coords = false
	p.randomness = 0.5; p.draw_order = GPUParticles3D.DRAW_ORDER_LIFETIME; p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.visibility_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 7, 6)); p.fixed_fps = 30; p.interpolate = true
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pm.emission_sphere_radius = c.ban; pm.emission_shape_scale = Vector3(1, 0.25, 1)
	pm.direction = Vector3.UP; pm.spread = c.get("xoe", 8.0); pm.initial_velocity_min = c.v0; pm.initial_velocity_max = c.v1
	pm.gravity = c.g; pm.scale_min = c.s0; pm.scale_max = c.s1; pm.scale_curve = _curve(c.cong)
	pm.color_ramp = _ramp(c.ro, c.ra); pm.anim_offset_min = 0.0; pm.anim_offset_max = 1.0
	if c.has("xoay"):
		pm.turbulence_enabled = true; pm.turbulence_noise_strength = c.xoay; pm.turbulence_noise_scale = 1.6
		pm.turbulence_influence_min = 0.05; pm.turbulence_influence_max = 0.12
	p.process_material = pm
	var q := QuadMesh.new(); q.size = Vector2.ONE
	if not base_mid: q.center_offset = Vector3(0, 0.5, 0)
	q.material = m; p.draw_pass_1 = q
	root.add_child(p); p.position = c.get("off", Vector3.ZERO)

static func make(parent: Node3D, p: Vector3) -> Node3D:
	var root := Node3D.new(); parent.add_child(root); root.position = p
	var tex: Texture2D = load(D + "anh_hat_lua.png"); var nz: Texture2D = load(D + "anh_hat_nhieu.png")
	# khói
	_emit(root, _sh("hat_khoi", 0, {"tex": load(D + "anh_hat_khoi.png"), "duc": 0.34}), true,
		{"n": 16, "life": 2.8, "ban": 0.12, "v0": 0.9, "v1": 1.15, "g": Vector3(0.12, 0.08, -0.12), "s0": 0.9, "s1": 1.25, "xoe": 7.0,
		"cong": [Vector2(0, 0.45), Vector2(0.4, 0.85), Vector2(1, 1.3)], "ro": PackedFloat32Array([0, 0.18, 0.65, 1]), "ra": PackedFloat32Array([0, 1, 0.75, 0]), "off": Vector3(0, 1.45, -0.15), "xoay": 0.15})
	# lưỡi lửa chính
	_emit(root, _sh("hat_lua", 2, {"tex": tex, "nhieu": nz, "rong_cao": Vector2(0.8, 1.55), "o_dau": 0.0, "o_so": 4.0, "nhiet": 1.02, "meo": 0.2, "xoi0": 0.3, "day": 0.4}), false,
		{"n": 11, "life": 0.8, "ban": 0.25, "v0": 0.2, "v1": 0.55, "g": Vector3(0, 0.7, -0.15), "s0": 0.7, "s1": 1.05,
		"cong": [Vector2(0, 0.55), Vector2(0.3, 1.0), Vector2(1, 0.72)], "ro": PackedFloat32Array([0, 0.1, 0.8, 1]), "ra": PackedFloat32Array([0, 1, 1, 0])})
	# lõi thấp
	_emit(root, _sh("hat_lua", 3, {"tex": tex, "nhieu": nz, "rong_cao": Vector2(0.72, 1.1), "o_dau": 4.0, "o_so": 1.0, "nhiet": 1.0, "meo": 0.3, "xoi0": 0.55, "day": 0.55}), false,
		{"n": 5, "life": 0.62, "ban": 0.07, "v0": 0.03, "v1": 0.12, "g": Vector3(0, 0.15, 0), "s0": 0.8, "s1": 1.0,
		"cong": [Vector2(0, 0.7), Vector2(0.4, 1.0), Vector2(1, 0.8)], "ro": PackedFloat32Array([0, 0.25, 0.7, 1]), "ra": PackedFloat32Array([0, 1, 0.9, 0])})
	# mảng lửa đứt bay lên
	_emit(root, _sh("hat_lua", 4, {"tex": tex, "nhieu": nz, "rong_cao": Vector2(0.55, 0.9), "o_dau": 5.0, "o_so": 3.0, "nhiet": 1.0, "meo": 0.22, "xoi0": 0.2}), false,
		{"n": 6, "life": 0.8, "ban": 0.22, "v0": 1.3, "v1": 2.0, "g": Vector3(0, 0.6, -0.4), "s0": 0.5, "s1": 0.95, "xoe": 16.0,
		"cong": [Vector2(0, 0.6), Vector2(0.25, 1.0), Vector2(1, 0.35)], "ro": PackedFloat32Array([0, 0.12, 0.75, 1]), "ra": PackedFloat32Array([0, 1, 1, 0]), "off": Vector3(0, 1.0, 0)})
	# tàn
	var t := _sh("hat_tan", 5, {})
	_emit(root, t, true, {"n": 26, "life": 1.3, "ban": 0.28, "v0": 0.7, "v1": 1.9, "g": Vector3(0.15, 0.15, -0.2), "s0": 1.0, "s1": 1.0, "xoe": 24.0,
		"cong": [Vector2(0, 1), Vector2(1, 1)], "ro": PackedFloat32Array([0, 0.22, 0.65, 1]), "ra": PackedFloat32Array([0, 1, 0.9, 0]), "off": Vector3(0, 0.9, 0.1)})
	return root
