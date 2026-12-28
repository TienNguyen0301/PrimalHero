class_name Spirit
extends Node3D
## Hồn cự thú của vũ khí bậc 8: một khối sáng lao thẳng qua đám quái rồi tan. Mỗi con chỉ trúng một lần.
const WHO := {"sling": "turtle_elder", "bow": "beast_deer", "xbow": "beast_triceratops", "spear": "beast_mammoth", "blow": "beast_dragon", "rang": "beast_pangolin"}
const LEN := 7.5
const SEC := 0.62
const CODE := """shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_back;
uniform vec3 tint = vec3(1.0, 0.78, 0.30); uniform float a = 1.0;
void fragment() { float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 1.6); ALBEDO = tint * (0.22 + 0.95 * f) * a; ALPHA = a; }"""
static var _sh: Shader
static var _size: Dictionary = {}
var world: World
var dir := Vector3.BACK
var dmg: float = 10.0
var _from: Vector3
var _t: float = 0.0
var _seen: Array[Enemy] = []
var _m: ShaderMaterial

static func mat() -> ShaderMaterial:
	if _sh == null: _sh = Shader.new(); _sh.code = CODE
	var m := ShaderMaterial.new(); m.shader = _sh; return m
static func rush(w: World, fam: String, from: Vector3, to: Vector3, n: float) -> void:
	var s := Spirit.new(); s.world = w; s.dmg = n; var d := to - from; d.y = 0.0; s.dir = d.normalized() if d.length() > 0.1 else Vector3.BACK; s._from = Vector3(from.x, 0.0, from.z); w.add_child(s); s.global_position = s._from; s.rotation.y = atan2(s.dir.x, s.dir.z); s._dress(fam)
func _dress(fam: String) -> void:
	var o: Node3D = Data.model("creatures", WHO[fam]).instantiate(); add_child(o); _m = mat()
	for mi in Toon.meshes(o): mi.material_override = _m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not _size.has(fam):
		var b := AABB(); var first := true
		for mi in Toon.meshes(o):
			var q := global_transform.affine_inverse() * mi.global_transform * mi.get_aabb(); b = q if first else b.merge(q); first = false
		_size[fam] = 2.6 / maxf(0.01, maxf(b.size.z, b.size.x))
	o.scale = Vector3.ONE * float(_size[fam]); Audio.sfx("rua_buoc", 0.7); Audio.sfx("vut_lon", 0.6)

func _physics_process(dt: float) -> void:
	_t += dt / SEC; var k := minf(_t, 1.0); global_position = _from + dir * LEN * k; _m.set_shader_parameter("a", clampf(k / 0.12, 0.0, 1.0) * clampf((1.0 - k) / 0.3, 0.0, 1.0))
	for e in world.enemies_in(global_position, 1.3):
		if _seen.has(e): continue
		_seen.append(e); e.health.hit(dmg, 1.0, 1.0, false, "", "skill"); e.push(global_position - dir, 1.2); world.vfx.impact(e.global_position + Vector3.UP * e.mid, true, Color("#ffe08a"))
	if _t >= 1.0: queue_free()
