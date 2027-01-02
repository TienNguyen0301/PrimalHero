class_name FxMark
extends MeshInstance3D
## Dấu trên đất của B4X, thay mọi vòng kẻ: ánh sáng thấm lên từ kẽ đất, vài làn hơi đứng, đốm sáng bốc lên. Hai lượt vẽ, không cấp phát khi chạy.
## Bán kính danh nghĩa là scale; sáng tan dần ra ngoài tới 1,5 lần.
enum {TOI, GIU, TAM}  # chỗ phải tới · đứng giữ (k: phần đã xong) · tầm với
const VANG := Color("#ffc25a")
var _m: ShaderMaterial
var _d: ShaderMaterial
var _o: MultiMeshInstance3D

static func ke() -> Texture2D: return load("res://assets/vfx/b4x/min_ke.png")
static func on() -> bool: return FxStrike.on()
static func make(kieu: int, c: Color = VANG, r: float = 1.0, dom: int = 9) -> FxMark:
	var o := FxMark.new(); var pm := PlaneMesh.new(); pm.size = Vector2(3.2, 3.2); o.mesh = pm; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o._m = ShaderMaterial.new(); o._m.shader = FxFire.sh("min_dau"); o._m.render_priority = 1; o._m.set_shader_parameter("nhieu", FxFine._noise()); o._m.set_shader_parameter("ke", ke()); o._m.set_shader_parameter("kieu", float(kieu)); o.material_override = o._m; o.scale = Vector3.ONE * r
	if dom > 0:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var q := QuadMesh.new(); q.size = Vector2(2, 2); mm.mesh = q; mm.instance_count = dom + 3
		for i in dom + 3: mm.set_instance_transform(i, Transform3D.IDENTITY); mm.set_instance_custom_data(i, Color(fposmod(i * 0.618 + 0.13, 1.0), fposmod(i * 0.381 + 0.2, 1.0), 0.25 + 0.6 * fposmod(i * 0.47, 1.0) if i < dom else 0.12 + 0.16 * (i - dom), 0.0 if i < dom else 1.0))
		o._d = ShaderMaterial.new(); o._d.shader = FxFire.sh("min_dom"); o._d.render_priority = 3
		o._o = MultiMeshInstance3D.new(); o._o.multimesh = mm; o._o.material_override = o._d; o._o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o._o.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 5, 6)); o.add_child(o._o)
	o.tint(c); return o
func tint(c: Color) -> void:
	_m.set_shader_parameter("mau", c)
	if _d: _d.set_shader_parameter("mau", c)
func fade(a: float) -> void:
	_m.set_shader_parameter("op", a)
	if _d: _d.set_shader_parameter("op", a)
func fill(k: float) -> void:
	_m.set_shader_parameter("k", k)
	if _d: _d.set_shader_parameter("cao", lerpf(0.9, 2.2, k))
func cut(x: float) -> void: _m.set_shader_parameter("cat", x)  # chỉ vẽ phần phía tây của x (chòi không với tới phía kia)
func at(p: Vector3, r: float) -> void: global_position = p; scale = Vector3.ONE * r
