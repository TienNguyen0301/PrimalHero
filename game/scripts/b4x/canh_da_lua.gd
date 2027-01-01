class_name DaLua
extends Node3D
## Mốc "Đá Lửa" ở cuối đường chính ngày 1 (chủ: Level): khối đá cháy xếp chồng, khe rực cam, cột khói và đốm lửa.
## Khối chắn và việc vỡ tung do Terrain lo; ở đây chỉ có hình. Terrain gọi crack() ở cú húc đầu.
var _glows: Array[ShaderMaterial] = []

func build(sc: float) -> void:
	var k := sc / 1.7
	# model -> [màu, độ sáng khe, các khối [vị trí, xoay, cỡ]]: mỗi model gộp một lượt vẽ
	for q: Array in [["env_boulder_moss", Terrain.CHAR, 0.3, [[Vector3(0, -0.2, -0.3), 0.25, 3.3]]],
			["env_lava_wall", Color(0.92, 0.80, 0.76), 2.0, [[Vector3(0.1, 0, 1.9), 0.05, 1.9], [Vector3(-2.0, 0, 0.2), 1.25, 1.6], [Vector3(2.0, 0, 0.3), -1.2, 1.6], [Vector3(0.1, 2.75, 0.35), 0.35, 1.45]]],
			["env_basalt_spire", Color(0.80, 0.70, 0.70), 1.6, [[Vector3(-1.7, 0.6, -1.5), 0.6, 2.7], [Vector3(1.7, 0.2, -1.3), 2.4, 2.4], [Vector3(0.1, 3.5, -0.6), 4.0, 1.7]]]]:
		var at: Array = (q[3] as Array).map(func(x: Array) -> Transform3D: return Terrain._xf((x[0] as Vector3) * k, Vector3(0, float(x[1]), 0), float(x[2]) * k))
		for m: ShaderMaterial in Terrain.merged(self, q[0], at, true, q[1])[1]:
			m.set_shader_parameter("glow_k", float(q[2])); _glows.append(m)

func crack() -> void:  # cú húc đầu: tia nứt sáng chạy dọc mặt đá, khối nghiêng đi
	for m in _glows: m.set_shader_parameter("glow_k", float(m.get_shader_parameter("glow_k")) + 1.6)
	var t := create_tween(); t.tween_property(self, "rotation:z", 0.11, 0.25).set_trans(Tween.TRANS_BACK); t.parallel().tween_property(self, "scale", Vector3(1.06, 0.88, 1.06), 0.25)
	var root_ := Node3D.new(); add_child(root_); root_.position = Vector3(0.2, 2.3, 1.4); root_.scale = Vector3.ONE * 0.05
	var paths: Array = []  # ba vết chính chạy từ đỉnh xuống chân đá, thêm nhánh rẽ: đọc ra là đá đang toác, không phải ngôi sao
	for l: Array in [[[-0.2, 1.9], [0.15, 1.25], [-0.25, 0.7], [0.2, 0.1], [-0.15, -0.55], [0.1, -1.2], [-0.1, -1.9]],
			[[0.15, 1.25], [0.9, 0.95], [1.1, 0.35], [1.85, 0.05], [2.2, -0.65]], [[-0.25, 0.7], [-1.0, 0.75], [-1.45, 0.1], [-2.25, -0.15]],
			[[0.2, 0.1], [0.75, -0.35], [0.7, -1.0]], [[-0.15, -0.55], [-0.85, -0.85], [-1.1, -1.55]], [[1.1, 0.35], [1.7, 0.8]]]:
		paths.append(l.map(func(q: Array) -> Vector2: return Vector2(q[0], q[1])))
	root_.add_child(_lines(paths, 0.34, Color(1.0, 0.42, 0.04), 1)); root_.add_child(_lines(paths, 0.13, Color(1.0, 0.95, 0.62), 2))
	var g := root_.create_tween(); g.tween_property(root_, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	g.tween_callback(func() -> void:
		var b := root_.create_tween().set_loops(); b.tween_property(root_, "scale", Vector3.ONE * 1.05, 0.18); b.tween_property(root_, "scale", Vector3.ONE, 0.18))

static func _lines(paths: Array, w: float, col: Color, order: int) -> MeshInstance3D:  # dải sáng thon dần, vẽ đè lên mặt đá
	var up := Vector3(0, 0.515, -0.857); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for l: Array in paths:
		for j in l.size() - 1:
			var a: Vector2 = l[j]; var b: Vector2 = l[j + 1]; var s := (b - a).normalized().orthogonal() * 0.5
			var wa := w * (1.0 - float(j) / l.size()); var wb := w * (1.0 - float(j + 1) / l.size())
			for q: Vector2 in [a - s * wa, a + s * wa, b + s * wb, a - s * wa, b + s * wb, b - s * wb]:
				st.add_vertex(Vector3(q.x, 0, 0) + up * q.y)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = col; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.no_depth_test = true; m.render_priority = order; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.disable_fog = true
	var o := MeshInstance3D.new(); o.mesh = st.commit(); o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return o

## Lõi lửa nằm lại chỗ đá vỡ: đống than, vành đá cháy, ngọn lửa cao. Lấy mảnh lửa rồi (cờ manh_am) thì lụi còn than.
class Core extends Node3D:
	var _flame: MultiMesh
	var _t := 0.0
	var _k := 1.0
	const TONGUE := [[0.0, 0.0, 1.5, 2.6, 0], [-0.7, 0.2, 1.0, 1.8, 0], [0.75, 0.1, 1.05, 2.0, 0], [0.1, 0.6, 0.9, 1.4, 0], [0.0, 0.05, 0.8, 1.7, 1], [-0.6, 0.25, 0.5, 1.1, 1], [0.65, 0.15, 0.55, 1.2, 1]]  # x, z, rộng, cao, lõi vàng

	func _ready() -> void:
		var rng := RandomNumberGenerator.new(); rng.seed = 5
		var rim: Array = []
		for i in 9:
			var a := TAU * i / 9.0 + rng.randf_range(-0.15, 0.15)
			rim.append(Terrain._xf(Vector3(cos(a), 0, sin(a)) * rng.randf_range(1.35, 1.65), Vector3(0, rng.randf() * TAU, 0), rng.randf_range(0.55, 0.85)))
		Terrain.merged(self, "env_rock_small", rim, false, Terrain.CHAR)
		CanhNgay1.coals(self, [[0.0, 0.0, 26, 1.25, 0.22]], rng)
		CanhNgay1.glow_quads(self, Color(0.85, 0.34, 0.05), [[0.0, 0.0, 3.6]])
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)  # ngọn lửa hình giọt nước, mép gọn
		var ring := [Vector2(0, 0), Vector2(0.34, 0.14), Vector2(0.36, 0.36), Vector2(0.17, 0.62), Vector2(0.10, 1.0), Vector2(-0.04, 0.70), Vector2(-0.30, 0.46), Vector2(-0.36, 0.20)]
		for i in ring.size():
			for p: Vector2 in [Vector2(0, 0.28), ring[i], ring[(i + 1) % ring.size()]]: st.add_vertex(Vector3(p.x, p.y, 0))
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.billboard_keep_scale = true; m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_fog = true
		var mesh := st.commit(); _flame = MultiMesh.new(); _flame.transform_format = MultiMesh.TRANSFORM_3D; _flame.use_colors = true; _flame.mesh = mesh; _flame.instance_count = TONGUE.size()
		for i in TONGUE.size(): _flame.set_instance_color(i, Color(1.0, 0.88, 0.30) if TONGUE[i][4] == 1 else Color(1.0, 0.42, 0.06))
		var o := MultiMeshInstance3D.new(); o.multimesh = _flame; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); _process(0.0)

	func _process(dt: float) -> void:
		_t += dt; _k = move_toward(_k, 0.22 if Story.flag("manh_am") else 1.0, dt * 0.8)
		for i in TONGUE.size():
			var q: Array = TONGUE[i]; var h := float(q[3]) * (1.0 + 0.18 * sin(_t * 9.0 + i * 2.1) + 0.08 * sin(_t * 17.0 + i)) * _k
			_flame.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(float(q[2]) * _k * (1.0 + 0.08 * sin(_t * 13.0 + i)), h, 1.0)), Vector3(float(q[0]) * _k, 0.2 + (0.05 if q[4] == 1 else 0.0), float(q[1]) * _k + (0.12 if q[4] == 1 else 0.0))))
