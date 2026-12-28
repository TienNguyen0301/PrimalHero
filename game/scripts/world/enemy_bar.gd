class_name EnemyBar
extends Node3D
## Thanh máu trên đầu quái + biểu tượng trạng thái (hình, không chỉ màu).
var _m: ShaderMaterial
var _h: Health
var _q: MeshInstance3D
var _i: Array[Sprite3D] = []
const SH := """shader_type spatial;
render_mode unshaded, depth_test_disabled, shadows_disabled;
uniform float k = 1.0; uniform float elite = 0.0;
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() { vec2 e = min(UV, 1.0 - UV) * vec2(10.0, 1.4); float b = step(min(e.x, e.y), 0.26);
 vec3 c = UV.x < k ? mix(vec3(0.62, 0.10, 0.08), vec3(0.75, 0.32, 0.03), elite) : vec3(0.03, 0.04, 0.04); ALBEDO = mix(c, vec3(0.012, 0.022, 0.02), b); ALPHA = 0.95; }"""
static var _sh: Shader

func setup(h: Health, elite: bool) -> void:
	_h = h
	if _sh == null:
		_sh = Shader.new(); _sh.code = SH
	_q = MeshInstance3D.new(); var qm := QuadMesh.new(); qm.size = Vector2(1.25 if elite else 0.85, 0.12); _q.mesh = qm
	_m = ShaderMaterial.new(); _m.shader = _sh; _m.set_shader_parameter("elite", 1.0 if elite else 0.0); _q.material_override = _m; _q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_q); _q.visible = false
	for n: String in ["fire", "oil"]:
		var s := Sprite3D.new(); s.texture = Data.icon(n); s.billboard = BaseMaterial3D.BILLBOARD_ENABLED; s.no_depth_test = true; s.pixel_size = 0.0026; s.position = Vector3(-0.22 if n == "fire" else 0.22, 0.34, 0); s.visible = false; add_child(s); _i.append(s)
	h.changed.connect(func() -> void:
		_q.visible = _h.hp < _h.max_hp; _m.set_shader_parameter("k", float(_h.hp) / float(_h.max_hp)))

func set_status(burn: bool, oil: bool) -> void:
	_i[0].visible = burn; _i[1].visible = oil
