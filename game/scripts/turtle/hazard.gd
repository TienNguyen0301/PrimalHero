class_name Hazard
extends Node3D
## Nguy hiểm của vùng nóng, ban ngày dưới đất. ash: than hồng rơi, đất cháy vài giây. lava: đất nứt thành vệt rồi lửa phun dọc vệt. Luôn báo vòng đỏ trước.
const WARN := 1.35
const BURN := 4.5
var tw: TurtleWorld
var d: Dictionary = {}
var t: float = 8.0
var hits: int = 0
var _wait: Array = []  # [điểm, bán kính, giây còn lại]
var _hot: Array = []   # [điểm, bán kính, giây còn lại, node]
var _tick: float = 0.0
static var _sh: Shader

func _ready() -> void: t = float(d.first)
func _physics_process(dt: float) -> void:
	if tw.at != "hunt" or tw._busy or tw.player.health.dead: return
	t -= dt
	if t <= 0.0: t = float(d.every) * randf_range(0.85, 1.2) * (1.0 if tw.cyc.phase == DayCycle.P.DAY else 0.8); _aim()
	for q: Array in _wait.duplicate():
		q[2] -= dt
		if q[2] <= 0.0: _wait.erase(q); _land(q[0], q[1])
	_tick -= dt; var bite := _tick <= 0.0
	if bite: _tick = 0.6
	for q: Array in _hot.duplicate():
		q[2] -= dt
		if q[2] <= 0.0: _hot.erase(q); q[3].queue_free(); continue
		(q[3].material_override as ShaderMaterial).set_shader_parameter("k", clampf(q[2] / 0.8, 0.0, 1.0))
		if bite: _hurt(q[0], q[1] * 0.85, 0.45)
func _aim() -> void:  # một chỗ ngay trước mặt hero, các chỗ khác rải quanh
	var p := tw.player.global_position; var v := tw.player.velocity; v.y = 0.0; var lead := p + v * 0.7
	if d.kind == "lava":
		var a := randf() * TAU; var dir := Vector3(cos(a), 0, sin(a)); var n := int(d.n) + 1
		for i in n: _mark(lead + dir * (i - (n - 1) * 0.5) * 2.1, 1.25, i * 0.09)
		return
	for i in int(d.n): var a := randf() * TAU; _mark(lead + (Vector3.ZERO if i == 0 else Vector3(cos(a), 0, sin(a)) * randf_range(3.0, 7.0)), 1.5, i * 0.12)
func _mark(p: Vector3, r: float, late: float) -> void:
	p = tw.inside(p); p.y = 0.0; var c := tw.shell.mid(); var h := tw.shell.half()
	if absf(p.x - c.x) < h.x + 0.5 and absf(p.z - c.z) < h.y + 0.5: return  # không rơi trúng cự thú
	_wait.append([p, r, WARN + late]); tw.vfx.fall_mark(p, r, Color("#ff5a2a"), WARN + late)
	if _wait.size() == 1: Audio.sfx("canh_bao_bo", 0.35)
func _land(p: Vector3, r: float) -> void:
	hits += 1
	if d.kind == "ash": tw.vfx.rock_hit(p, r)
	elif FxStrike.on(): FxElem.no(tw, p, r)
	else: tw.vfx.play("lava", p, r * 1.5); tw.vfx.burst(p, Color("#ff8a3c"), 10, 6.0)
	tw.shake(0.06); Audio.sfx("bom_no", 0.35); _hurt(p, r, 1.0)
	if _hot.size() < 14: _hot.append([p, r, BURN, _disc(p, r)])
func _hurt(p: Vector3, r: float, k: float) -> void:  # hero và quái đứng trong đều trúng
	var pl := tw.player
	if Vector2(pl.global_position.x - p.x, pl.global_position.z - p.z).length() < r and not pl.health.immune: pl.health.hit(maxf(float(d.hit), pl.health.max_hp * float(d.hit) * 0.006) * k, 1.0, 1.0, false)
	for e in tw.enemies_in(p, r): e.health.reaction_hit(maxi(1, roundi(e.health.max_hp * 0.10 * k)))
func _disc(p: Vector3, r: float) -> MeshInstance3D:
	if _sh == null:
		_sh = Shader.new(); _sh.code = """shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
uniform float k = 1.0; varying vec2 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float no(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
mat2 xoay() { return mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80)); }
void fragment() { vec2 q = w * 0.9 + vec2(no(w * 0.7), no(w * 0.7 + 9.0)) * 1.1;  // uốn miền và xoay lưới từng lớp: vảy nguội cong, không ra ô vuông
 float n = no(q + vec2(0.0, TIME * 0.10)) * 0.55 + no(xoay() * q * 2.1 + vec2(TIME * 0.12, 0.0)) * 0.30 + no(xoay() * xoay() * q * 4.3) * 0.15;
 float d = length(UV - 0.5) * 2.0 + (n - 0.5) * 0.9; float a = smoothstep(1.0, 0.80, d) * k; float heat = smoothstep(0.95, 0.15, d);
 float v = smoothstep(0.43, 0.56, n) * mix(0.35, 1.0, heat);  // khe nóng sáng dần vào lòng vũng, mép đã nguội
 ALBEDO = mix(vec3(0.13, 0.06, 0.05), mix(vec3(0.86, 0.20, 0.04), vec3(1.0, 0.66, 0.24), smoothstep(0.58, 0.74, n) * heat), v); ALPHA = a * mix(0.80, 0.96, v); }"""
	var m := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(r, r) * 2.3; m.mesh = pm; var sm := ShaderMaterial.new(); sm.shader = _sh; m.material_override = sm; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); m.global_position = Vector3(p.x, 0.05, p.z); return m
