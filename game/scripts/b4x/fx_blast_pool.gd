class_name FxBlastPool
extends Node3D
## Thứ dùng lại của vụ nổ: chớp sáng, đèn, tàn lửa bay cong, vết cháy và vết lõm trên đất. Chuyển động theo giờ trong game.
const MARK := """shader_type spatial; render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_mix, fog_disabled;
uniform sampler2D nhieu : filter_linear, repeat_enable; uniform float t = 0.0; uniform float seed = 0.0; uniform vec3 c : source_color = vec3(0.10, 0.06, 0.05); uniform float nong = 1.0; uniform float op = 0.7;
void fragment() { vec2 u = UV * 2.0 - 1.0; float g = atan(u.y, u.x); float n = texture(nhieu, u * 0.35 + seed).r; float n2 = texture(nhieu, u * 1.1 - seed).g; float r = length(u) + (n - 0.5) * 0.55 + (n2 - 0.5) * 0.18;
 float a = smoothstep(0.92, 0.30, r) * op * (1.0 - smoothstep(0.55, 1.0, t + (n2 - 0.5) * 0.35)); float h = nong * smoothstep(0.55, 0.75, n2) * smoothstep(0.75, 0.2, r) * (1.0 - smoothstep(0.0, 0.55, t));
 ALBEDO = mix(c, vec3(1.0, 0.22, 0.02), h); ALPHA = clamp(a + h * 0.5, 0.0, 1.0); }"""
const LOE := """shader_type spatial; render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_add, fog_disabled;
uniform vec3 c : source_color = vec3(1.0, 0.62, 0.25); uniform float k = 0.0; void fragment() { float r = length(UV * 2.0 - 1.0); ALBEDO = mix(c, vec3(1.0, 0.95, 0.8), smoothstep(0.35, 0.0, r)) * pow(clamp(1.0 - r, 0.0, 1.0), 2.4) * k; }"""
var _marks: Array = []
var _i: int = 0
var _lo: Array = []      # chớp: [node, vật liệu, tuổi, đời, sức]
var _lamp: OmniLight3D
var _lt: float = 9.0
var _lr: float = 1.0
var _sp: Array = []      # tàn bay: vị trí, vận tốc, tuổi, đời, khoá vệt
var _key: int = 1000

func _sh(code: String) -> Shader: var s := Shader.new(); s.code = code; return s
func _ready() -> void:
	top_level = true; process_priority = 12; var pl := PlaneMesh.new(); pl.size = Vector2(2, 2); var ms := _sh(MARK); var ls := _sh(LOE)
	for i in 6: var m := ShaderMaterial.new(); m.shader = ms; m.render_priority = -2; m.set_shader_parameter("nhieu", FxFire.noise()); var o := MeshInstance3D.new(); o.mesh = pl; o.material_override = m; o.visible = false; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); _marks.append([o, m, 0.0, 1.0])
	for i in 4: var m := ShaderMaterial.new(); m.shader = ls; m.render_priority = 5; var o := MeshInstance3D.new(); o.mesh = pl; o.material_override = m; o.visible = false; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); _lo.append([o, m, 9.0, 0.1, 1.0])
	_lamp = OmniLight3D.new(); _lamp.light_color = Color("#ffb066"); _lamp.light_energy = 0.0; _lamp.visible = false; add_child(_lamp)

func _mark(p: Vector3, r: float, c: Color, hot: float, op: float, life: float) -> void:
	var q: Array = _marks[_i]; _i = (_i + 1) % _marks.size(); var o: MeshInstance3D = q[0]; var m: ShaderMaterial = q[1]; o.global_position = Vector3(p.x, 0.03 + 0.002 * _i, p.z); o.scale = Vector3(r, 1, r); o.visible = true; q[2] = 0.0; q[3] = life
	m.set_shader_parameter("c", c); m.set_shader_parameter("nong", hot); m.set_shader_parameter("op", op); m.set_shader_parameter("seed", randf() * 9.0); m.set_shader_parameter("t", 0.0)
func scorch(p: Vector3, r: float) -> void: _mark(p, r * 1.25, Color("#241611"), 1.0, 0.72, 2.0)
func dent(p: Vector3, r: float) -> void: _mark(p, r * 1.3, Color("#4a3222"), 0.0, 0.42, 1.2)

func flash(p: Vector3, r: float) -> void:
	for i in 2:  # một chớp quay mặt về máy quay, một vệt sáng hắt lên đất
		var q: Array = _lo[i] if _lo[i][2] >= _lo[i][3] else _lo[i + 2]; var o: MeshInstance3D = q[0]; o.visible = true; q[2] = 0.0; q[3] = 0.10 if i == 0 else 0.34; q[4] = 1.5 if i == 0 else 0.85
		if i == 0:
			var cam := get_viewport().get_camera_3d(); var z := (cam.global_position - p).normalized() if cam else Vector3.UP; var x := Vector3.UP.cross(z).normalized(); o.global_transform = Transform3D(Basis(x, z, x.cross(z)).scaled_local(Vector3.ONE * r * 1.9), p + z * r * 1.2)
		else: o.global_transform = Transform3D(Basis.from_scale(Vector3(r * 2.7, 1, r * 2.7)), Vector3(p.x, 0.045, p.z))
	_lamp.global_position = p + Vector3.UP * r * 0.6; _lamp.omni_range = r * 4.5; _lamp.visible = FxTier.level > 0; _lt = 0.0; _lr = r

func sparks(p: Vector3, r: float, n: int) -> void:
	for i in n:
		var a := TAU * (i + randf() * 0.8) / n; var e := randf_range(0.15, 1.2); _key += 1
		_sp.append([p, Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e)) * r * randf_range(4.5, 8.0), 0.0, randf_range(0.35, 0.75), _key])
	while _sp.size() > 40: _sp.pop_front()

func _process(dt: float) -> void:
	for q: Array in _marks:
		if not (q[0] as Node3D).visible: continue
		q[2] += dt / q[3]; (q[1] as ShaderMaterial).set_shader_parameter("t", q[2])
		if q[2] >= 1.0: (q[0] as Node3D).visible = false
	for q: Array in _lo:
		if not (q[0] as Node3D).visible: continue
		var u: float = q[2] / q[3]; (q[1] as ShaderMaterial).set_shader_parameter("k", q[4] * pow(maxf(0.0, 1.0 - u), 1.6)); q[2] += dt
		if u >= 1.0: (q[0] as Node3D).visible = false
	if _lamp.visible: _lt += dt; _lamp.light_energy = 5.0 * pow(maxf(0.0, 1.0 - _lt / 0.55), 2.0); _lamp.visible = _lt < 0.55
	var keep: Array = []; var im := FxImpact.of(get_parent_node_3d())
	for s: Array in _sp:
		s[2] += dt
		if s[2] >= s[3]: continue
		var v: Vector3 = s[1]; v = v * exp(-2.2 * dt) + Vector3.DOWN * 9.0 * dt; var p: Vector3 = s[0] + v * dt
		if p.y < 0.06: p.y = 0.06; v = Vector3(v.x * 0.5, absf(v.y) * 0.3, v.z * 0.5)
		s[0] = p; s[1] = v; keep.append(s); var u: float = s[2] / s[3]
		im.streak(s[4], p - v * 0.045, p + v.normalized() * 0.03, 0.10 * (1.0 - u * 0.6), Color(1.0, lerpf(0.72, 0.22, u), lerpf(0.30, 0.03, u), 1.0 - u * u), 1.0 - u)
	_sp = keep
