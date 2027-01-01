class_name Nums
extends MultiMeshInstance3D
## Số sát thương: chữ số lấy từ bảng vẽ sẵn (tools/ui/digits.py), tất cả gộp một lượt vẽ. Dùng Label3D thì mỗi số phải dàn chữ lại, cả bầy trúng đòn là khựng.
const CAP := 312  # 26 số, mỗi số tối đa 6 chữ, mỗi chữ một viền một ruột
const ADV := [0.7, 0.431, 0.6641, 0.68, 0.7201, 0.682, 0.7, 0.598, 0.668, 0.7, 0.341]  # bề rộng từng chữ, theo cỡ chữ
const PX := 0.0055
const CODE := """shader_type spatial; render_mode unshaded, shadows_disabled, depth_test_disabled, depth_draw_never, cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable; uniform float now = 0.0; uniform vec3 edge : source_color = vec3(0.125, 0.169, 0.161); varying flat vec2 k;
void vertex() { k = INSTANCE_CUSTOM.xw; vec3 b = MODEL_MATRIX[0].xyz; float t = now - b.x; float z = INSTANCE_CUSTOM.z; vec3 p = MODEL_MATRIX[3].xyz;
 if (b.y > 0.0) { float u = min(t / 0.16, 1.0) - 1.0; z *= b.y + (1.0 - b.y) * (u * u * (2.70158 * u + 1.70158) + 1.0); p.y += 1.1 * (1.0 - pow(max(0.0, 1.0 - t / b.z), 3.0)); }
 vec4 v = VIEW_MATRIX * vec4(p, 1.0); v.x += (INSTANCE_CUSTOM.y + VERTEX.x * 0.83333) * z; v.y += VERTEX.y * 1.39583 * z; POSITION = t < 0.0 || t >= b.z ? vec4(2.0, 2.0, 2.0, 1.0) : PROJECTION_MATRIX * v; }
void fragment() { vec4 t = texture(tex, vec2((k.x + clamp(UV.x, 0.01, 0.99)) / 11.0, UV.y)); ALBEDO = k.y > 0.5 ? COLOR.rgb : edge; ALPHA = k.y > 0.5 ? t.r : t.a; if (ALPHA < 0.01) discard; }"""
static var _sh: Shader
var _m: ShaderMaterial
var _i: int = 0
var _now: float = 0.0
var _end: float = 0.0

func _init() -> void:
	if _sh == null: _sh = Shader.new(); _sh.code = CODE
	_m = ShaderMaterial.new(); _m.shader = _sh; _m.set_shader_parameter("tex", load("res://assets/vfx/digits.png")); _m.render_priority = 6 if B4x.on("vfx2") else 1; var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = _m
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_colors = true; multimesh.use_custom_data = true; multimesh.mesh = q; multimesh.instance_count = CAP
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800)); visible = false

func add(t: String, p: Vector3, c: Color, font: int, pop: float, life: float) -> void:  # ghi một lần, bay và nảy do shader lo. Cột đầu của ma trận chứa: lúc sinh, độ phóng, thời gian sống
	var d: Array[int] = []; var w := 0.0; var z := font * PX; var f := Transform3D(Basis(Vector3(_now, pop, life), Vector3.ZERO, Vector3.ZERO), p)
	for ch in t.left(6): var g := 10 if ch == "!" else clampi(ch.unicode_at(0) - 48, 0, 9); d.append(g); w += ADV[g]
	if _i + d.size() * 2 > CAP: _i = 0
	for core in 2:  # viền trước, ruột sau
		var x := -w * 0.5
		for g in d: multimesh.set_instance_transform(_i, f); multimesh.set_instance_color(_i, c); multimesh.set_instance_custom_data(_i, Color(g, x + ADV[g] * 0.5, z, core)); x += ADV[g]; _i += 1
	_end = maxf(_end, _now + life); visible = true

func clear() -> void: _now = _end + 0.01; _m.set_shader_parameter("now", _now); visible = false  # bỏ hết số đang hiện

func _process(dt: float) -> void:
	if not visible: return
	_now += dt; _m.set_shader_parameter("now", _now)
	if _now > _end: visible = false
