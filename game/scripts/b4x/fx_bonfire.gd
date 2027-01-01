class_name FxBonfire
extends Node3D
## Lửa trại nhiều lớp: bếp củi thật (mô hình, than hồng thở), ngọn lửa bake hai lớp lệch pha, khói mềm, tàn bay, quầng ấm trên đất.
## style 1 bán thực mềm, 2 vẽ tay, 3 khối dày. k là sức lửa 0..1,6.
const DIR := "res://assets/vfx/b4x/"
var k: float = 1.0
var bare: bool = false   # chỉ bếp củi và quầng đất: phòng thí nghiệm gắn ngọn lửa của từng phương pháp vào
var style: int = 1
var _t: float = 0.0
var _wood: ShaderMaterial
var _fl: Array[ShaderMaterial] = []
var _em: ShaderMaterial
var _gl: ShaderMaterial
var _puff: float = 0.0
var light: OmniLight3D   # nơi dùng gắn đèn của mình vào đây thì đèn nháy cùng nhịp ngọn lửa
var light_k: float = 1.0

static func make(parent: Node3D, p: Vector3, style_: int = 1, size: float = 1.0, bare_: bool = false) -> FxBonfire:
	var f := FxBonfire.new(); f.style = style_; f.bare = bare_; parent.add_child(f); f.position = p; f.scale = Vector3.ONE * size; f._build(); return f

func _add(mesh: Mesh, m: ShaderMaterial, prio: int) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.mesh = mesh; o.material_override = m; m.render_priority = prio; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 9, 8)); add_child(o); return o

func _build() -> void:
	_wood = ShaderMaterial.new(); _wood.shader = FxFire.sh("bep_cui"); _wood.set_shader_parameter("mau", load(DIR + "bep_cui_mau.webp")); _wood.set_shader_parameter("than", load(DIR + "bep_cui_than.webp")); _wood.set_shader_parameter("nhieu", FxFire.noise())
	var n: Node3D = (load(DIR + "bep_cui.glb") as PackedScene).instantiate(); add_child(n)
	for o: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false): o.material_override = _wood
	var g := Shader.new(); g.code = FxFire.GLOW; _gl = ShaderMaterial.new(); _gl.shader = g; _gl.set_shader_parameter("nhieu", FxFire.noise()); _gl.set_shader_parameter("c", Color("#ff7a2c"))
	var pl := PlaneMesh.new(); pl.size = Vector2.ONE * 7.0; _add(pl, _gl, -1).position.y = 0.04
	if bare: _apply(); return
	var q := QuadMesh.new()
	for a: Array in [[0.0, 3.05, 1.0, 1.0, 24.0, 0.5, 3], [17.0, 2.35, -1.0, 0.75, 19.0, 0.2, 2]]:  # pha, cỡ, lật, đậm, tốc độ, đẩy tới trước, thứ tự
		var m := ShaderMaterial.new(); m.shader = FxFire.sh("lua_chuoi"); m.set_shader_parameter("tex", load(DIR + "lua_%d.webp" % style)); m.set_shader_parameter("pha", a[0]); m.set_shader_parameter("co", a[1]); m.set_shader_parameter("lat", a[2]); m.set_shader_parameter("manh", a[3]); m.set_shader_parameter("fps", a[4]); m.set_shader_parameter("day", a[5])
		var o := _add(q, m, a[6]); o.position = Vector3(0.0 if a[2] > 0 else 0.14, 0.10, 0.0); _fl.append(m)
	_em = ShaderMaterial.new(); _em.shader = FxFire.sh("tan_lua"); _em.set_shader_parameter("cao", 2.9); _em.set_shader_parameter("rong", 0.34); _em.set_shader_parameter("co", 0.065)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q; mm.instance_count = FxTier.count(16)
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D.IDENTITY)
	var e := MultiMeshInstance3D.new(); e.multimesh = mm; e.material_override = _em; _em.render_priority = 4; e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; e.custom_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 9, 8)); add_child(e); _apply()

func flicker() -> float: return 1.0 + 0.06 * sin(_t * 7.3) + 0.045 * sin(_t * 13.1 + 1.0) + 0.03 * sin(_t * 23.7)
func _apply() -> void:
	var g := FxFire.wind * (0.6 + 0.5 * sin(_t * 0.7)); _wood.set_shader_parameter("k", minf(1.1, k) * flicker()); _gl.set_shader_parameter("k", 0.34 * k * flicker())
	for m in _fl: m.set_shader_parameter("k", k); m.set_shader_parameter("gio", g * 0.55)
	if _em: _em.set_shader_parameter("k", minf(1.2, k)); _em.set_shader_parameter("gio", g * 1.3)
	if light and is_instance_valid(light): light.light_energy = light_k * k * flicker()

func _process(dt: float) -> void:
	if not is_visible_in_tree(): return
	_t += dt; _apply(); _puff -= dt
	if _puff <= 0.0 and not bare and FxTier.smoke():
		_puff = 0.62; var w := get_parent_node_3d(); var s := scale.x
		FxSheet.of(w).puff("khoi", global_position + Vector3(randf_range(-0.12, 0.12), 1.75 * s, -0.25 * s), Vector3(FxFire.wind * 0.9, 1.15, -0.25), 2.5 * s, 2.7, Color(1, 1, 1, 0.42 * clampf(k, 0.35, 1.0)), {"drag": 0.25, "rise": 0.1, "grow": 0.55, "spin": randf_range(-0.25, 0.25), "f0": 3.0, "f1": 31.0, "rot": randf_range(-0.4, 0.4)})
