class_name FxFire
extends Node3D
## Một đống lửa: ngọn lửa (shader, không lặp), tàn bay, khói, quầng sáng nhấp nháy trên đất. Lửa trại và đuốc chung một bộ, khác cỡ và sức.
## Mọi chuyển động nằm trong shader; mã chỉ đổi sức lửa. Đèn thật do nơi dùng tự lo (giới hạn số đèn), ở đây trả về độ nháy để đèn đi cùng nhịp.
const DIR := "res://assets/vfx/b4x/"
static var wind: float = 0.35   # gió chung: lửa, tàn, khói cùng ngả một phía
static var _sh: Dictionary = {}
var k: float = 1.0              # sức lửa 0..1,6
var _flame: Array[ShaderMaterial] = []
var _em: ShaderMaterial
var _sm: ShaderMaterial
var _gl: ShaderMaterial
var _t: float = 0.0
var _seed: float = 0.0
var _big: bool = true

static func sh(n: String) -> Shader:
	if not _sh.has(n): _sh[n] = load("res://assets/shaders/%s.gdshader" % n)
	return _sh[n]
static func code(n: String, c: String) -> Shader:  # shader viết thẳng trong mã: mỗi đoạn chỉ dịch một lần cho cả game
	if not _sh.has(n): var g := Shader.new(); g.code = c; _sh[n] = g
	return _sh[n]
static func noise() -> Texture2D: return load(DIR + "nhieu.png")

const GLOW := """shader_type spatial; render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_add, fog_disabled;
uniform vec3 c : source_color = vec3(1.0, 0.45, 0.12); uniform float k = 1.0; uniform float seed = 0.0; uniform sampler2D nhieu : filter_linear, repeat_enable;
void fragment() { vec2 u = UV * 2.0 - 1.0; float r = length(u); float n = texture(nhieu, UV * 0.55 + vec2(TIME * 0.05, seed - TIME * 0.07)).r;
 float a = pow(clamp(1.0 - r, 0.0, 1.0), 2.0) * (0.82 + 0.36 * n); ALBEDO = c * a * k; }"""

static func make(parent: Node3D, p: Vector3, size: float, big: bool = true) -> FxFire:  # size: bề cao ngọn lửa, mét
	var f := FxFire.new(); f._big = big; parent.add_child(f); f.position = p; f._build(size); return f

func _mi(mesh: Mesh, m: Material, prio: int) -> GeometryInstance3D:
	var o := MeshInstance3D.new(); o.mesh = mesh; o.material_override = m; m.render_priority = prio; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 9, 8)); add_child(o); return o

func _many(n: int, m: ShaderMaterial, prio: int) -> void:
	var q := QuadMesh.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q; mm.instance_count = n
	for i in n: mm.set_instance_transform(i, Transform3D.IDENTITY)
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = m; m.render_priority = prio; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 9, 8)); add_child(o)

func _build(size: float) -> void:
	_seed = randf(); var q := QuadMesh.new(); q.size = Vector2.ONE
	if GLOW not in _sh: var g := Shader.new(); g.code = GLOW; _sh[GLOW] = g
	_gl = ShaderMaterial.new(); _gl.shader = _sh[GLOW]; _gl.set_shader_parameter("nhieu", noise()); _gl.set_shader_parameter("seed", _seed)
	var pl := PlaneMesh.new(); pl.size = Vector2.ONE * size * (4.2 if _big else 3.0); var go := _mi(pl, _gl, -1); go.position.y = 0.05 - (0.0 if _big else position.y)
	var m := ShaderMaterial.new(); m.shader = sh("lua"); m.set_shader_parameter("nhieu", noise()); m.set_shader_parameter("seed", _seed * 7.0); m.set_shader_parameter("hep", 1.0 if _big else 1.15); m.set_shader_parameter("nhanh", 1.0 if _big else 1.35)
	var o := _mi(q, m, 2); o.scale = Vector3(size * 0.98, size, 1.0); _flame.append(m)
	_em = ShaderMaterial.new(); _em.shader = sh("tan_lua"); _em.set_shader_parameter("cao", size * (1.9 if _big else 1.5)); _em.set_shader_parameter("rong", size * 0.16); _em.set_shader_parameter("co", 0.085 if _big else 0.06); _many(18 if _big else 5, _em, 3)
	if _big:
		_sm = ShaderMaterial.new(); _sm.shader = sh("khoi"); _sm.set_shader_parameter("tex", load(DIR + "bui.webp")); _sm.set_shader_parameter("nhieu", noise()); _sm.set_shader_parameter("co", size * 0.85); _sm.set_shader_parameter("cao", size * 2.0); _sm.set_shader_parameter("so", 9.0); _sm.set_shader_parameter("mau", Color("#c9bfb8")); _many(9, _sm, 1)
	_apply()

func flicker() -> float:  # 0,8..1,15: đèn của nơi dùng nhân vào cho cùng nhịp với ngọn lửa
	return 1.0 + 0.07 * sin(_t * 7.3 + _seed * 9.0) + 0.05 * sin(_t * 13.1 + _seed * 4.0) + 0.04 * sin(_t * 23.7)

func _apply() -> void:
	var g := wind * (0.75 + 0.45 * sin(_t * 0.7 + _seed * 6.0))
	for m in _flame: m.set_shader_parameter("k", k); m.set_shader_parameter("gio", g)
	_em.set_shader_parameter("k", minf(1.2, k)); _em.set_shader_parameter("gio", g * 1.4)
	_gl.set_shader_parameter("k", 0.42 * k * flicker())
	if _sm: _sm.set_shader_parameter("k", clampf(k, 0.0, 1.0) * 0.8); _sm.set_shader_parameter("gio", g * 1.6)

func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	_t += dt; _apply()
