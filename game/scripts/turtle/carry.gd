class_name Carry
extends Node3D
## Cột gỗ, đá trên lưng hero. Dưới đất là đồ trong bao, trên lưng rùa là đồ trong kho; góp vào ô thì từng món bay từ đỉnh cột xuống.
const MAX := 18
const STEP := 0.118
var world: TurtleWorld
var _mm: Dictionary = {}
var _n := {"wood": 0.0, "stone": 0.0}
var _lean: Vector2 = Vector2.ZERO
var _last: Vector3
static var _mesh: Dictionary = {}
static var _mat: StandardMaterial3D

func _ready() -> void:
	position = Vector3(0, 1.42, -0.30)
	for k: String in _n:
		var m := MultiMesh.new(); m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = true; m.mesh = mesh(k); m.instance_count = MAX; m.visible_instance_count = 0
		var o := MultiMeshInstance3D.new(); o.multimesh = m; o.material_override = mat(); o.custom_aabb = AABB(Vector3(-1.5, -0.5, -1.5), Vector3(3, 4.5, 3)); add_child(o); _mm[k] = o

static func mat() -> StandardMaterial3D:
	if _mat == null: _mat = StandardMaterial3D.new(); _mat.vertex_color_use_as_albedo = true; _mat.vertex_color_is_srgb = true; _mat.roughness = 1.0; _mat.metallic_specular = 0.0
	return _mat
static func mesh(k: String) -> Mesh:
	if not _mesh.has(k): _mesh[k] = _prism(8, 0.062, 0.062, 0.38, Color("#9a5b30"), Color("#f0c481"), true) if k == "wood" else _prism(6, 0.165, 0.120, 0.105, Color("#b9b3c9"), Color("#dcd7e6"), false)
	return _mesh[k]
static func _prism(n: int, r0: float, r1: float, h: float, side: Color, cap: Color, lie: bool) -> Mesh:  # khối lăng trụ cạnh phẳng; lie = nằm ngang như khúc gỗ
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var b := Basis(Vector3.FORWARD, PI / 2) if lie else Basis.IDENTITY
	for i in n:
		var a := Vector3(cos(TAU * i / n), 0, sin(TAU * i / n)); var c := Vector3(cos(TAU * (i + 1) / n), 0, sin(TAU * (i + 1) / n)); var u := Vector3(0, h * 0.5, 0)
		for t: Array in [[a * r0 - u, c * r0 - u, c * r1 + u, side], [a * r0 - u, c * r1 + u, a * r1 + u, side], [u, a * r1 + u, c * r1 + u, cap], [-u, c * r0 - u, a * r0 - u, cap]]:
			var p := [b * t[0], b * t[1], b * t[2]]; var no: Vector3 = (p[2] - p[0]).cross(p[1] - p[0]).normalized()
			if no.dot((p[0] + p[1] + p[2]) / 3.0) < 0.0: no = -no; p = [p[0], p[2], p[1]]
			for v: Vector3 in p: s.set_color((t[3] as Color).darkened(clampf(0.24 - v.y * 4.6, 0.0, 0.5))); s.set_normal(no); s.add_vertex(v)
	return s.commit()

static func shown(n: float) -> float: return minf(n, 10.0) + minf(MAX - 10.0, maxf(0.0, n - 10.0) * 0.3)  # nhiều quá thì cột cao chậm lại cho khỏi che màn hình
func _want(k: String) -> int: return int(world.bag[k]) if world.at == "hunt" else Progress.have(k)
func _x(k: String) -> float: return 0.0 if _n["stone" if k == "wood" else "wood"] < 0.5 else (-0.20 if k == "wood" else 0.20)
func top(k: String) -> Vector3: return to_global(Vector3(_x(k), _n[k] * STEP, 0))

func _process(dt: float) -> void:
	visible = world.cyc != null and not world._night_view() and not world.player.health.dead
	if not visible: _last = world.player.seen(); return
	var p := world.player.seen(); var v := (p - _last) / maxf(dt, 0.001); _last = p
	if v.length() > 20.0: v = Vector3.ZERO  # vừa dịch chỗ
	var l := global_transform.basis.orthonormalized().inverse() * v; _lean = _lean.lerp(Vector2(l.x, l.z) * -0.07, 1.0 - exp(-7.0 * dt))
	for k: String in _n:  # đang gõ búa thì chồng đồ hạ thấp cho khỏi che tay búa
		_n[k] = move_toward(_n[k], shown(_want(k)) if world.ham.is_empty() else minf(3.0, shown(_want(k))), dt * 26.0); var m: MultiMesh = _mm[k].multimesh; var c := ceili(_n[k]); m.visible_instance_count = c; var x := _x(k)
		for i in c:
			var t := float(i) / MAX; var o := _lean * t * t * 2.6; var tw := (sin(i * 2.4) * (0.22 if k == "wood" else 0.5))
			m.set_instance_transform(i, Transform3D(Basis(Vector3.UP, tw), Vector3(x + o.x + sin(i * 4.1) * 0.018, i * STEP, o.y))); m.set_instance_color(i, (Color.WHITE if i % 2 == 0 else Color(0.80, 0.80, 0.80)) * (Color(0.62, 0.60, 0.60) if k == "stone" and B4x.on("vfx2") else Color.WHITE))  # đá tím nhạt ra nắng cháy thành cục trắng

func fly(k: String, to: Vector3) -> void:  # một món rời đỉnh cột, bay vòng xuống ô
	var o := MeshInstance3D.new(); o.mesh = mesh(k); o.material_override = mat(); world.add_child(o); var a := top(k); o.global_position = a; var r := randf() * TAU; var side := Vector3(cos(r), 0, sin(r) * 0.8); var tw := world.create_tween()
	tw.tween_method(func(t: float) -> void: o.global_position = a.lerp(to + side * 0.62, t) + (Vector3.UP * 0.9 + side * 0.75) * sin(t * PI); o.rotation = Vector3(t * 5.0, r, 0); o.scale = Vector3.ONE * (1.5 - 0.6 * t), 0.0, 1.0, 0.45)
	tw.tween_callback(o.queue_free)
