class_name Cloud
extends Node3D
## Đám khói nằm lại sau khi nổ: khói độc, hơi nước bỏng hay vũng dầu cháy. Ai đứng trong thì dính.
const GAS := {"poison": [["poison"], Color(0.20, 0.42, 0.05), Color(0.55, 0.86, 0.12), Color(0.72, 1.0, 0.25, 0.75)], "steam": [["burn", "ice"], Color(0.52, 0.66, 0.72), Color(0.90, 0.97, 1.0), Color(0.92, 0.98, 1.0, 0.8)], "burn": [["burn"], Color(0.30, 0.08, 0.03), Color(1.0, 0.52, 0.12), Color(1.0, 0.62, 0.2, 0.85)]}
var world: World
var r: float = 2.0
var left: float = 4.0
var gas: String = "poison"
var k: float = 1.0  # ngấm mạnh theo cấp vũ khí
var _t: float = 0.0
var _p: float = 0.0
const DECAL := """shader_type spatial; render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
uniform float a = 1.0; uniform vec3 dark; uniform vec3 lit; varying vec3 lp; void vertex() { lp = VERTEX; }
void fragment() { float d = length(lp.xz); float w = atan(lp.x, lp.z); float e = 0.88 + 0.06 * sin(w * 5.0 + TIME * 1.4) + 0.04 * sin(w * 9.0 - TIME * 2.0); if (d > e) discard;
 float b = sin(lp.x * 9.0 + TIME * 1.7) * sin(lp.z * 8.0 - TIME * 1.3); ALBEDO = mix(dark, lit, smoothstep(e - 0.14, e, d) + 0.35 * step(0.55, b)); ALPHA = 0.62 * a; }"""
static var _sh: Shader
var _m: ShaderMaterial

static func drop(w: World, p: Vector3, r_: float, sec: float, g: String, k: float = 1.0) -> void:  # chỗ đó đã có đám cùng loại thì chỉ kéo dài thêm, không chồng lên nhau
	for o: Node in w.get_tree().get_nodes_in_group("cloud"):
		var c := o as Cloud
		if c.gas == g and Vector2(c.global_position.x - p.x, c.global_position.z - p.z).length() < c.r * 0.8: c.left = maxf(c.left, sec); c.k = maxf(c.k, k); return
	var c := Cloud.new(); c.world = w; c.r = r_; c.left = sec; c.gas = g; c.k = k; w.add_child(c); c.global_position = Vector3(p.x, 0, p.z)

func _ready() -> void:
	add_to_group("cloud")
	if _sh == null: _sh = Shader.new(); _sh.code = DECAL
	_m = ShaderMaterial.new(); _m.shader = _sh; for q: Array in [["dark", GAS[gas][1]], ["lit", GAS[gas][2]]]: _m.set_shader_parameter(q[0], Vector3(q[1].r, q[1].g, q[1].b))
	var o := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(2, 2); o.mesh = pm; o.material_override = _m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.position.y = 0.05; add_child(o)
	scale = Vector3(0.2, 1, 0.2); create_tween().tween_property(self, "scale", Vector3(r, 1, r), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _physics_process(dt: float) -> void:
	left -= dt; _t -= dt; _p -= dt; _m.set_shader_parameter("a", clampf(left / 0.5, 0.0, 1.0))
	if _t <= 0.0:
		_t = 0.25
		for e in world.enemies_in(global_position, r): _soak(e)
	if _p <= 0.0:
		_p = 0.16; var a := randf() * TAU; var q := global_position + Vector3(cos(a), 0, sin(a)) * r * sqrt(randf()); world.vfx.line(q + Vector3.UP * 0.2, Vector3.UP * randf_range(1.0, 2.0), 0.26, 0.24, 0.7, GAS[gas][3])
	if left <= 0.0: queue_free()
func _soak(e: Enemy) -> void:
	for q: String in GAS[gas][0]: e.health.status.power = maxf(e.health.status.power, k); e.health.status.apply(q)
