class_name FxStun
extends MultiMeshInstance3D
## Vòng sao đá quay trên đầu con đang choáng. Con của quái nên đi theo nó, hết giờ hoặc nó chết thì tự mất. Một lượt vẽ mỗi con.
const N := 6
static var _star: ArrayMesh
var foe: Enemy
var left: float = 0.0
var _r: float = 0.6
var _a: float = 0.0

static func put(e: Enemy, sec: float) -> void:
	if e.has_meta("fx_stun"):
		var o: Variant = e.get_meta("fx_stun")
		if is_instance_valid(o) and not (o as Node).is_queued_for_deletion(): (o as FxStun).left = maxf((o as FxStun).left, sec); return
	var s := FxStun.new(); s.foe = e; s.left = sec; e.add_child(s); e.set_meta("fx_stun", s)

static func star_mesh(mat: Material) -> ArrayMesh:  # sao bốn cánh dẹt, nhìn từ trên thấy rõ hình
	if _star == null:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(-1)
		var pt: Array[Vector3] = []
		for i in 8: var a := TAU * i / 8.0; var r := 0.5 if i % 2 == 0 else 0.19; pt.append(Vector3(cos(a) * r, 0, sin(a) * r))
		for i in 8:
			var j := (i + 1) % 8
			for v: Vector3 in [pt[i], pt[j], Vector3(0, 0.22, 0), pt[j], pt[i], Vector3(0, -0.22, 0)]: st.add_vertex(v)
		st.generate_normals(); st.set_material(mat); _star = st.commit()
	return _star

func _ready() -> void:
	var gem: Material = foe.world.vfx._gm.mesh.surface_get_material(0)
	multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.use_colors = true; multimesh.mesh = star_mesh(gem); multimesh.instance_count = N
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_r = float(foe.def.radius) * 0.65 + 0.22
	position.y = maxf(float(foe.def.get("bar", 2.0)) + 0.35, foe.mid * 2.0 + 0.3)
	for i in N: multimesh.set_instance_color(i, (Color("#ffd35a") if i % 2 == 0 else Color("#fff4dc")).srgb_to_linear())
	_turn()

func _turn() -> void:
	for i in N:
		var a := _a + TAU * i / N; var z := 0.56 if i % 2 == 0 else 0.30
		multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, -a * 2.0).scaled(Vector3.ONE * z), Vector3(cos(a) * _r, sin(a * 2.0) * 0.07, sin(a) * _r * 0.75)))

func _process(dt: float) -> void:
	left -= dt; _a += dt * 4.6
	if left <= 0.0 or not is_instance_valid(foe) or foe.health.dead: visible = false; set_process(false); queue_free(); return
	_turn()
