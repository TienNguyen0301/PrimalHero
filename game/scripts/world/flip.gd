class_name Flip
extends MeshInstance3D
## Hiệu ứng ảnh chuỗi khung hình, kết xuất từ Eteru-ThreeJS-VFX của SunneV (Apache License 2.0, xem res://assets/licenses/eteru).
## Ảnh được quay sẵn ở góc cúi 50° giống máy quay trong game. Nửa dưới ảnh trải lên mặt đất, nửa trên dựng đứng, nên vật đứng trước vẫn che đúng.
const DIR := "res://assets/vfx/eteru/"
const CODE := """shader_type spatial; render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
uniform sampler2D tex : source_color, filter_linear, repeat_disable; uniform vec3 at; uniform vec4 bb = vec4(0.0, 0.0, 1.0, 1.0); uniform float size = 1.0; uniform vec2 org = vec2(0.5); uniform vec2 grid = vec2(4.0); uniform float cell = 0.0; uniform float air = 0.0; uniform float push = 0.0; uniform float flip = 1.0; uniform float fade = 1.0; uniform float rot = 0.0;
varying vec2 q;
void vertex() { q = vec2(VERTEX.x + 0.5, VERTEX.y < 0.0 ? org.y * (1.0 + VERTEX.y) : org.y + (1.0 - org.y) * VERTEX.y); q = clamp(q, bb.xy, bb.zw); vec3 C = INV_VIEW_MATRIX[3].xyz;
 vec2 w = vec2((q.x - org.x) * flip, org.y - q.y) * size; w = vec2(w.x * cos(rot) - w.y * sin(rot), w.x * sin(rot) + w.y * cos(rot)); vec3 p = at + INV_VIEW_MATRIX[0].xyz * w.x + INV_VIEW_MATRIX[1].xyz * w.y; vec3 d = p - C; float k = 1.0;
 if (air > 0.5) k = 1.0 - push / length(d);
 else { vec3 n = normalize(vec3(d.x * 0.0, 0.0, 0.0) + vec3(INV_VIEW_MATRIX[2].x, 0.0, INV_VIEW_MATRIX[2].z)); float g = d.y < -0.01 ? (at.y + 0.06 - C.y) / d.y : 9.0; k = air < -0.5 ? g : min(g, dot(at + n * push - C, n) / dot(d, n)); }
 POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(C + d * k, 1.0); }
void fragment() { vec4 c = textureLod(tex, (vec2(mod(cell, grid.x), floor(cell / grid.x)) + clamp(q, vec2(0.004), vec2(0.996))) / grid, 0.0); if (c.a < 0.02) discard; ALBEDO = c.rgb; ALPHA = c.a * fade; }"""
static var busy: bool = false  # đang làm nóng, xem warm.gd
static var _meta: Dictionary = {}
static var _tex: Dictionary = {}
static var _sh: Shader
static var _quad: ArrayMesh
var loop: bool = false
var _d: Dictionary
var _t: float = 0.0
var _k: float = 1.0
var _out: float = 9.0     # từ phần này trở đi thì mờ dần
var _m: ShaderMaterial

static func meta(n: String) -> Dictionary:
	if _meta.is_empty(): _meta = JSON.parse_string(FileAccess.get_file_as_string(DIR + "flip.json"))
	return _meta[n]

static func warm(names: Array) -> void:  # nạp trước ảnh để lúc nổ khỏi khựng
	for n: String in names:
		if not _tex.has(n): _tex[n] = load(DIR + n + ".webp")

func _init() -> void:
	if _sh == null:
		_sh = Shader.new(); _sh.code = CODE; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 12:
			var a := -1.0 + j / 6.0; var b := a + 1.0 / 6.0
			for v: Vector3 in [Vector3(-0.5, a, 0), Vector3(0.5, a, 0), Vector3(0.5, b, 0), Vector3(-0.5, a, 0), Vector3(0.5, b, 0), Vector3(-0.5, b, 0)]: st.add_vertex(v)
		_quad = st.commit()
	mesh = _quad; _m = ShaderMaterial.new(); _m.shader = _sh; material_override = _m; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; custom_aabb = AABB(Vector3(-8, -8, -8), Vector3(16, 16, 16)); top_level = true; visible = false

func _ready() -> void: set_process(not _d.is_empty())  # Godot tự bật _process khi vào cây, phải tắt lại ở đây

func play(n: String, p: Vector3, r: float, air: bool = false, speed: float = 1.0) -> void:  # r: bán kính nhìn thấy, mét
	if busy: n = "hit"  # lúc làm nóng chỉ cần shader, mọi ảnh dùng chung một shader
	_d = meta(n); warm([n]); _t = 0.0; _k = speed / float(_d.sec); var z := float(_d.size) * r / float(_d.r); position = p; visible = true; set_process(true)
	_m.set_shader_parameter("tex", _tex[n]); _m.set_shader_parameter("size", z); _m.set_shader_parameter("org", Vector2(_d.ox, _d.oy)); _m.set_shader_parameter("grid", Vector2(_d.cols, _d.rows)); _m.set_shader_parameter("air", 1.0 if air else 0.0); _m.set_shader_parameter("push", 0.9 if air else r * 0.30); _m.set_shader_parameter("rot", 0.0); _out = 9.0
	_m.set_shader_parameter("flip", -1.0 if randf() < 0.5 and not loop else 1.0); _m.set_shader_parameter("at", p); _c = -1; _cell(0); _m.set_shader_parameter("fade", 1.0)

## Hiệu ứng kỹ năng: k là hệ số phóng so với cỡ gốc, mir 1 / -1 giữ đúng chiều hoặc lật ngang, rot quay thêm (rad), lie -1 nằm sát đất, 1 lơ lửng trước mặt, out tan dần từ phần này.
func skill(n: String, p: Vector3, k: float, mir: float = 1.0, rot: float = 0.0, lie: float = 0.0, out: float = 9.0) -> void:
	play(n, p, float(meta(n).r) * k); _m.set_shader_parameter("flip", mir); _m.set_shader_parameter("rot", rot); _out = out
	_m.set_shader_parameter("air", lie)
	if lie > 0.0: _m.set_shader_parameter("push", 3.0)

var _c: int = -1
func _cell(i: int) -> void:  # sang khung mới: chỉ vẽ phần có hình, bỏ rìa trong suốt cho card đồ họa đỡ tô thừa
	if i == _c: return
	_c = i; var b: Array = _d.bb[mini(i, _d.bb.size() - 1)]; _m.set_shader_parameter("cell", float(i)); _m.set_shader_parameter("bb", Vector4(b[0], b[1], b[2], b[3]) if TIGHT else Vector4(0, 0, 1, 1))
static var TIGHT: bool = true

func alpha(a: float) -> void: _m.set_shader_parameter("fade", a)

func _process(dt: float) -> void:
	_t += dt * _k; _m.set_shader_parameter("at", global_position)
	if _t >= 1.0:
		if loop: _t = fmod(_t, 1.0)
		else: visible = false; set_process(false); return
	_cell(int(_t * float(_d.n)))
	if _t > _out: _m.set_shader_parameter("fade", (1.0 - _t) / (1.0 - _out))
