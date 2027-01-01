class_name FxBlastPool
extends Node3D
## Thứ dùng lại của vụ nổ: chớp sáng, đèn, tàn lửa bay cong, vết cháy và vết lõm trên đất. Chuyển động theo giờ trong game.
const MARK := """shader_type spatial; render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_mix, fog_disabled;
uniform sampler2D nhieu : filter_linear, repeat_enable; uniform float t = 0.0; uniform float seed = 0.0; uniform vec3 c : source_color = vec3(0.10, 0.06, 0.05); uniform float nong = 1.0; uniform float op = 0.7;
void fragment() { vec2 u = UV * 2.0 - 1.0; float g = atan(u.y, u.x); float n = texture(nhieu, u * 0.35 + seed).r; float n2 = texture(nhieu, u * 1.1 - seed).g; float r = length(u) + (n - 0.5) * 0.55 + (n2 - 0.5) * 0.18;
 float vien = smoothstep(0.98, 0.86, max(abs(u.x), abs(u.y)));
 float con = 1.0 - smoothstep(0.55, 1.0, t + (n2 - 0.5) * 0.35); float a = (smoothstep(0.80, 0.77, r) * 0.55 + smoothstep(0.56, 0.53, r) * 0.45) * op * con * vien;  // hai mảng mép sạch, không quầng mờ
 float h = nong * smoothstep(0.60, 0.63, n2) * smoothstep(0.60, 0.56, r) * (1.0 - smoothstep(0.0, 0.5, t + (n - 0.5) * 0.3)) * vien;
 ALBEDO = mix(c, mix(vec3(0.84, 0.22, 0.05), vec3(1.0, 0.56, 0.12), smoothstep(0.70, 0.73, n2)), h); ALPHA = clamp(a + h * 0.5, 0.0, 1.0); }"""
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
var _so: Array = []      # sóng đất: [node, vật liệu, tuổi, đời]
var _si: int = 0
var _hen: Array = []     # việc hẹn theo giờ trong game: [còn bao lâu, việc]. Mọi lớp của một cú nện chạy từ cùng một mốc

func _ready() -> void:
	top_level = true; global_transform = Transform3D.IDENTITY; process_priority = 12; var pl := PlaneMesh.new(); pl.size = Vector2(2, 2); var ms := FxFire.code("vet", MARK); var ls := FxFire.code("loe", LOE)
	for i in 6: var m := ShaderMaterial.new(); m.shader = ms; m.render_priority = -2; m.set_shader_parameter("nhieu", FxFire.noise()); var o := MeshInstance3D.new(); o.mesh = pl; o.material_override = m; o.visible = false; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); _marks.append([o, m, 0.0, 1.0])
	for i in 4: var m := ShaderMaterial.new(); m.shader = ls; m.render_priority = 5; var o := MeshInstance3D.new(); o.mesh = pl; o.material_override = m; o.visible = false; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); _lo.append([o, m, 9.0, 0.1, 1.0])
	var ss := FxFire.sh("dat_chuoi")
	for i in 4: var m := ShaderMaterial.new(); m.shader = ss; m.render_priority = -1; m.set_shader_parameter("tex", load("res://assets/vfx/b4x/dap_tay.webp")); var o := MeshInstance3D.new(); o.mesh = pl; o.material_override = m; o.visible = false; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); _so.append([o, m, 1.0, 1.0])
	_lamp = OmniLight3D.new(); _lamp.light_color = Color("#ffb066"); _lamp.light_energy = 0.0; _lamp.visible = false; add_child(_lamp)

func _mark(p: Vector3, r: float, c: Color, hot: float, op: float, life: float) -> void:
	var q: Array = _marks[_i]; _i = (_i + 1) % _marks.size(); var o: MeshInstance3D = q[0]; var m: ShaderMaterial = q[1]; o.global_position = Vector3(p.x, 0.03 + 0.002 * _i, p.z); o.scale = Vector3(r, 1, r); o.visible = true; q[2] = 0.0; q[3] = life
	m.set_shader_parameter("c", c); m.set_shader_parameter("nong", hot); m.set_shader_parameter("op", op); m.set_shader_parameter("seed", randf() * 9.0); m.set_shader_parameter("t", 0.0)
func scorch(p: Vector3, r: float) -> void: _mark(p, r * 1.25, Color("#241611"), 1.0, 0.72, 2.0)
func dent(p: Vector3, r: float) -> void: _mark(p, r * 1.3, Color("#4a3222"), 0.0, 0.42, 1.2)

## Sóng đập nằm trên đất, mép ngoài dừng đúng bán kính r. Không che ai vì nằm dưới chân.
func wave(p: Vector3, r: float, life: float = 0.5, tint: Color = Color.WHITE) -> void:
	var q: Array = _so[_si]; _si = (_si + 1) % _so.size(); var o: MeshInstance3D = q[0]; var m: ShaderMaterial = q[1]; o.global_transform = Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * r / 0.90), Vector3(p.x, 0.05 + 0.002 * _si, p.z)); o.visible = true; q[2] = 0.0; q[3] = life
	m.set_shader_parameter("t", 0.0); m.set_shader_parameter("nhuom", tint)
func after(sec: float, f: Callable) -> void: _hen.append([sec, f])

func flash(p: Vector3, r: float) -> void:
	for i in 2:  # một chớp quay mặt về máy quay, một vệt sáng hắt lên đất
		var q: Array = _lo[i] if _lo[i][2] >= _lo[i][3] else _lo[i + 2]; var o: MeshInstance3D = q[0]; o.visible = true; q[2] = 0.0; q[3] = 0.085 if i == 0 else 0.30; q[4] = 1.2 if i == 0 else 0.7; (q[1] as ShaderMaterial).set_shader_parameter("k", q[4])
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
	for h: Array in _hen.duplicate():
		h[0] -= dt
		if h[0] <= 0.0: _hen.erase(h); (h[1] as Callable).call()
	for q: Array in _so:
		if not (q[0] as Node3D).visible: continue
		(q[1] as ShaderMaterial).set_shader_parameter("t", q[2] / q[3]); q[2] += dt
		if q[2] >= q[3]: (q[0] as Node3D).visible = false
	for q: Array in _marks:
		if not (q[0] as Node3D).visible: continue
		q[2] += dt / q[3]; (q[1] as ShaderMaterial).set_shader_parameter("t", q[2])
		if q[2] >= 1.0: (q[0] as Node3D).visible = false
	for q: Array in _lo:
		if not (q[0] as Node3D).visible: continue
		var u: float = q[2] / q[3]; (q[1] as ShaderMaterial).set_shader_parameter("k", q[4] * pow(maxf(0.0, 1.0 - u), 1.6)); q[2] += dt
		if u >= 1.0: (q[0] as Node3D).visible = false
	if _lamp.visible: _lt += dt; _lamp.light_energy = 5.0 * pow(maxf(0.0, 1.0 - _lt / 0.55), 2.0); _lamp.visible = _lt < 0.55
	var keep: Array = []; var im := FxImpact.of(get_parent())
	for s: Array in _sp:
		s[2] += dt
		if s[2] >= s[3]: continue
		var v: Vector3 = s[1]; v = v * exp(-2.2 * dt) + Vector3.DOWN * 9.0 * dt; var p: Vector3 = s[0] + v * dt
		if p.y < 0.06: p.y = 0.06; v = Vector3(v.x * 0.5, absf(v.y) * 0.3, v.z * 0.5)
		s[0] = p; s[1] = v; keep.append(s); var u: float = s[2] / s[3]
		im.streak(s[4], p - v * 0.045, p + v.normalized() * 0.03, 0.10 * (1.0 - u * 0.6), Color(1.0, lerpf(0.72, 0.22, u), lerpf(0.30, 0.03, u), 1.0 - u * u), 1.0 - u)
	_sp = keep
