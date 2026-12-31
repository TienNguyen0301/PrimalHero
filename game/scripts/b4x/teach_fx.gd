class_name TeachFx
extends RefCounted
## Đồ dựng cảnh dạy không chữ: bóng mờ của model thật, dấu chân trên đất, vật bay vòng cung.
static var _print: ArrayMesh
static var _paw: ArrayMesh
static var _chev: ArrayMesh

static func mat(c: Color, tex: Texture2D = null, over: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.albedo_texture = tex; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_BACK if tex else BaseMaterial3D.CULL_DISABLED; m.disable_fog = true; m.no_depth_test = over; m.render_priority = 2
	return m

## Bóng mờ: giữ nguyên hình và vân của model, chỉ cho trong suốt và ngả màu (renderer compatibility không có GeometryInstance3D.transparency).
static func ghost(n: Node, tint: Color) -> void:
	for mi: MeshInstance3D in Toon.meshes(n):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i) as BaseMaterial3D
			var m := mat(tint, src.albedo_texture if src else null); m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
			mi.set_surface_override_material(i, m)

static func model(parent: Node3D, kind: String, id: String, p: Vector3, sc: float) -> Node3D:
	var n: Node3D = Data.model(kind, id).instantiate(); parent.add_child(n); n.position = p; n.scale = Vector3.ONE * sc
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return n

static func play(n: Node3D, names: Array[String]) -> void:  # chạy hoạt ảnh đầu tiên có trong danh sách
	var ap := Toon.anim(n)
	if ap == null: return
	Toon.loops(ap, names)
	for k in names:
		if ap.has_animation(k): ap.play(k); return

static func _fan(st: SurfaceTool, c: Vector2, rx: float, rz: float) -> void:
	for k in 10:
		for a: float in [-1.0, TAU * k / 10.0, TAU * (k + 1) / 10.0]:
			var p := c if a < 0.0 else c + Vector2(cos(a) * rx, sin(a) * rz)
			st.add_vertex(Vector3(p.x, 0, p.y))
static func _shape(parts: Array) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q: Array in parts: _fan(st, q[0], q[1], q[2])
	return st.commit()

## Một dấu trên đất, mũi hướng +Z. kind: "foot" người, "paw" quái ba ngón, "chev" mũi nhọn chỉ hướng lao.
static func mark(parent: Node3D, kind: String, p: Vector3, yaw: float, sc: float, m: Material) -> MeshInstance3D:
	if _print == null:
		_print = _shape([[Vector2(0, -0.08), 0.13, 0.17], [Vector2(0, 0.17), 0.09, 0.08]])
		_paw = _shape([[Vector2(0, -0.1), 0.2, 0.17], [Vector2(-0.2, 0.15), 0.08, 0.13], [Vector2(0, 0.23), 0.08, 0.14], [Vector2(0.2, 0.15), 0.08, 0.13]])
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v: Vector2 in [Vector2(0, 0.45), Vector2(-0.55, -0.1), Vector2(-0.4, -0.35), Vector2(0, 0.45), Vector2(-0.4, -0.35), Vector2(0, 0.08), Vector2(0, 0.45), Vector2(0.4, -0.35), Vector2(0.55, -0.1), Vector2(0, 0.45), Vector2(0, 0.08), Vector2(0.4, -0.35)]: st.add_vertex(Vector3(v.x, 0, v.y))
		_chev = st.commit()
	var o := MeshInstance3D.new(); o.mesh = {"foot": _print, "paw": _paw}.get(kind, _chev); o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(o); o.position = p; o.rotation.y = yaw; o.scale = Vector3.ONE * sc
	return o

static func arc(n: Node3D, a: Vector3, b: Vector3, h: float, sec: float, wait: float = 0.0) -> Tween:  # bay vòng cung tới đích
	n.position = a; var t := n.create_tween()
	if wait > 0.0: n.visible = false; t.tween_interval(wait); t.tween_callback(func() -> void: n.visible = true)
	t.tween_method(func(k: float) -> void: n.position = a.lerp(b, k) + Vector3.UP * sin(k * PI) * h; n.rotation.x = k * 5.0, 0.0, 1.0, sec)
	return t

static func stone(parent: Node3D, s: float, k: String = "wall") -> MeshInstance3D:
	return Terrain._box(parent, Terrain._mat(k), Vector3(s, s * 0.8, s), Vector3.ZERO, 0.7, 0.3)

## Viên sỏi nảy khỏi vật quá cứng: dùng Juice.ping nếu đã có, chưa có thì tia trắng và vành xám.
static func ping(tw: TurtleWorld, p: Vector3) -> void:
	var s: GDScript = load("res://scripts/b4x/juice.gd")
	if s.get_script_method_list().any(func(m: Dictionary) -> bool: return m.name == "ping"): s.call("ping", p)
	else:
		tw.vfx.sparks(p, Color.WHITE, 10, 7.0, 0.12); tw.vfx.ring(Vector3(p.x, p.y, p.z), 1.3, Color("#cfd4d8"), false, 0.3); tw.vfx.burst(p, Color("#b9b4ae"), 6, 3.0)
