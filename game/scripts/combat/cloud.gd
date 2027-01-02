class_name Cloud
extends Node3D
## Đám khói nằm lại sau khi nổ: khói độc, hơi nước bỏng hay vũng dầu cháy. Ai đứng trong thì dính.
const GAS := {"poison": [["poison"], Color(0.20, 0.42, 0.05), Color(0.55, 0.86, 0.12), Color(0.72, 1.0, 0.25, 0.75)], "steam": [["burn", "ice"], Color(0.52, 0.66, 0.72), Color(0.90, 0.97, 1.0), Color(0.92, 0.98, 1.0, 0.8)], "burn": [["burn"], Color(0.30, 0.08, 0.03), Color(1.0, 0.52, 0.12), Color(1.0, 0.62, 0.2, 0.85)]}
var world: World
var r: float = 2.0
var left: float = 4.0
var gas: String = "poison"
var k: float = 1.0  # lực ngấm của nguồn thả ra
var dmg: float = 0.0  # vũng Vệt độc còn cắn trực tiếp mỗi nửa giây; nhiều vũng chồng nhau vẫn chỉ một nhịp
const BITE := 30  # khung vật lý giữa hai lần cắn
var _t: float = 0.0
var _p: float = 0.0
const DECAL := """shader_type spatial; render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
uniform float a = 1.0; uniform vec3 dark; uniform vec3 lit; varying vec3 lp; void vertex() { lp = VERTEX; }
void fragment() { float d = length(lp.xz); float w = atan(lp.x, lp.z); float e = 0.88 + 0.06 * sin(w * 5.0 + TIME * 1.4) + 0.04 * sin(w * 9.0 - TIME * 2.0); if (d > e) discard;
 float b = sin(lp.x * 9.0 + TIME * 1.7) * sin(lp.z * 8.0 - TIME * 1.3); ALBEDO = mix(dark, lit, smoothstep(e - 0.14, e, d) + 0.35 * step(0.55, b)); ALPHA = 0.62 * a; }"""
static var _sh: Shader
var _m: ShaderMaterial
var _min: bool = false  # bản mịn của B4X

static func drop(w: World, p: Vector3, r_: float, sec: float, g: String, k: float = 1.0) -> void:  # chỗ đó đã có đám cùng loại, cùng lực thì chỉ kéo dài thêm; khác nguồn thì mỗi đám giữ lực và thời gian của mình
	for o: Node in w.get_tree().get_nodes_in_group("cloud"):
		var c := o as Cloud
		if c.gas == g and is_equal_approx(c.k, k) and Vector2(c.global_position.x - p.x, c.global_position.z - p.z).length() < c.r * 0.8: c.left = maxf(c.left, sec); return
	var c := Cloud.new(); c.world = w; c.r = r_; c.left = sec; c.gas = g; c.k = k; w.add_child(c); c.global_position = Vector3(p.x, 0, p.z)

func _ready() -> void:
	add_to_group("cloud")
	if _sh == null: _sh = Shader.new(); _sh.code = DECAL
	_min = FxStrike.on(); _m = ShaderMaterial.new(); _m.shader = FxFire.sh("min_khi") if _min else _sh
	if _min:
		var t: Array = {"poison": [0.0, Color("#2c4210"), Color("#a4d83c")], "steam": [1.0, Color("#7f9aa6"), Color("#e2f2f8")], "burn": [2.0, Color("#2a1610"), Color("#ff6a1c")]}[gas]
		_m.set_shader_parameter("nhieu", FxFine._noise()); _m.set_shader_parameter("kieu", t[0]); _m.set_shader_parameter("toi", t[1]); _m.set_shader_parameter("mau", t[2]); _m.set_shader_parameter("seed", randf())
	else: for q: Array in [["dark", GAS[gas][1]], ["lit", GAS[gas][2]]]: _m.set_shader_parameter(q[0], Vector3(q[1].r, q[1].g, q[1].b))
	var o := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(2, 2); o.mesh = pm; o.material_override = _m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.position.y = 0.05; add_child(o)
	scale = Vector3(0.2, 1, 0.2); create_tween().tween_property(self, "scale", Vector3(r, 1, r), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _physics_process(dt: float) -> void:
	left -= dt; _t -= dt; _p -= dt; _m.set_shader_parameter("a", clampf(left / 0.5, 0.0, 1.0))
	if _t <= 0.0:
		_t = 0.25
		for e in world.enemies_in(global_position, r): _soak(e)
	if dmg > 0.0: _bite()
	if _p <= 0.0 and _min: _p = 0.11 / maxf(0.7, r * 0.5); _khi()
	elif _p <= 0.0:
		_p = 0.16; var a := randf() * TAU; var q := global_position + Vector3(cos(a), 0, sin(a)) * r * sqrt(randf()); world.vfx.line(q + Vector3.UP * 0.2, Vector3.UP * randf_range(1.0, 2.0), 0.26, 0.24, 0.7, GAS[gas][3])
	if left <= 0.0: queue_free()
func _khi() -> void:  # khí, tàn bốc lên từ cả vùng, thưa dần khi sắp hết
	if left < 0.35 or randf() > FxTier.count(10) / 10.0: return
	var f := FxFine.of(world); var g := randf() * TAU; var q := global_position + Vector3(cos(g), 0, sin(g)) * r * sqrt(randf()) * 0.9
	match gas:
		"burn":
			f.embers(q, 0.25, 2, 1.0, FxElem.LUA, 0.8, 0.060)
			if randf() < 0.35: f.crown(q, 0.42, 0.45, 1.5, 0.75, FxElem.LUA)
		"steam": f.dust(q, 0.1, 1, 0.3, r * 0.46, 1.2, 0.58, 0.0, FxElem.SUONG, 0.9)
		_: f.dust(q, 0.1, 1, 0.25, r * 0.48, 1.5, 0.60, 0.0, Color("#9cc748"), 0.40); f.embers(q, 0.3, 1, 1.3, FxElem.DOC, 0.40, 0.080)
func _bite() -> void:
	var now := Engine.get_physics_frames()
	for e in world.enemies_in(global_position, r):
		if now - int(e.get_meta("vet_t", -BITE)) < BITE: continue
		e.set_meta("vet_t", now); e.health.hit(dmg, Traits.damage_mult(world), 1.0, false, "", "burn")
func _soak(e: Enemy) -> void:
	for q: String in GAS[gas][0]: e.health.status.apply(q, k)
