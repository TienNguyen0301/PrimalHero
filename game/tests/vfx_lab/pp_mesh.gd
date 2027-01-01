## Phương pháp lưới: lưỡi lửa lồng nhau dựng bằng SurfaceTool, gộp một lưới; khói là một lưới thứ hai. Không hạt, không chuỗi ảnh.
const D := "res://tests/vfx_lab/"

## ống hình lưỡi lửa: chân goc, ngọn lệch nghieng, cao, bán kính; col = (pha, nhiệt, loại); dai: kiểu khói (miệng hở, nở dần)
static func _luoi(st: SurfaceTool, goc: Vector3, nghieng: Vector3, cao: float, r: float, col: Color, uv2: Vector2, vong: int = 10, tang: int = 12, khoi: bool = false) -> void:
	var pts: Array = []
	for j in tang + 1:
		var h := float(j) / tang
		var rr := r * pow(sin(PI * (h * 0.74 + 0.22)), 0.9) * (1.0 - h * h * h) + 0.004
		if khoi: rr = r * (0.35 + 1.0 * h)
		var c := goc + Vector3(nghieng.x * h * h, h * cao, nghieng.z * h * h)
		var row: Array = []
		for i in vong + 1:
			var a := TAU * i / vong; var n := Vector3(cos(a), 0, sin(a))
			row.append([c + n * rr, n, Vector2(float(i) / vong, h)])
		pts.append(row)
	for j in tang:
		for i in vong:
			for q: Array in [pts[j][i], pts[j][i + 1], pts[j + 1][i], pts[j][i + 1], pts[j + 1][i + 1], pts[j + 1][i]]:
				st.set_color(col); st.set_uv(q[2]); st.set_uv2(uv2); st.set_normal(q[1]); st.add_vertex(q[0])

static func _tan(st: SurfaceTool, p: Vector3, col: Color) -> void:
	for q: Vector2 in [Vector2(-1, -1), Vector2(-1, 1), Vector2(1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		st.set_color(col); st.set_uv(q * 0.5 + Vector2(0.5, 0.5)); st.set_uv2(q); st.set_normal(Vector3(0, 0, 1)); st.add_vertex(p)

static func _mi(root: Node3D, st: SurfaceTool, sh: String, prio: int) -> void:
	var m := ShaderMaterial.new(); m.shader = load(D + sh + ".gdshader"); m.render_priority = prio; m.set_shader_parameter("nhieu", load(D + "anh_hat_nhieu.png"))
	var o := MeshInstance3D.new(); o.mesh = st.commit(); o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	o.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 7, 6)); root.add_child(o)

static func make(parent: Node3D, p: Vector3) -> Node3D:
	var root := Node3D.new(); parent.add_child(root); root.position = p
	var rng := RandomNumberGenerator.new(); rng.seed = 3
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# thứ tự trong lưới = thứ tự vẽ: lưỡi sau, thân ngoài, lưỡi giữa, lưỡi trước, lõi
	for a: Array in [[-2.2, 0.2, 0.95, 0.15, 0.13], [-0.8, 0.22, 0.8, 0.14, 0.57]]:  # góc, xa tâm, cao, bán kính, pha
		var dir := Vector3(cos(a[0]), 0, sin(a[0])); _luoi(st, dir * a[1], dir * 0.14, a[2], a[3], Color(a[4], 0.46, 0), Vector2.ZERO)
	_luoi(st, Vector3.ZERO, Vector3(0.04, 0, 0), 1.6, 0.3, Color(0.0, 0.45, 0), Vector2.ZERO, 14, 16)
	_luoi(st, Vector3(-0.07, 0, 0.04), Vector3(-0.1, 0, 0), 1.2, 0.2, Color(0.31, 0.66, 0), Vector2.ZERO, 12, 14)
	for a: Array in [[2.8, 0.23, 0.72, 0.125, 0.77], [0.3, 0.22, 0.86, 0.13, 0.41], [1.9, 0.18, 0.55, 0.12, 0.9]]:
		var dir := Vector3(cos(a[0]), 0, sin(a[0])); _luoi(st, dir * a[1], dir * 0.17, a[2], a[3], Color(a[4], 0.52, 0), Vector2.ZERO)
	_luoi(st, Vector3(0.02, 0.08, 0.16), Vector3.ZERO, 0.66, 0.18, Color(0.19, 0.9, 0), Vector2.ZERO, 14, 12)
	for i in 6:  # mảng đứt: uv2 = (bán kính, cao)
		var a := i * TAU / 6.0 + rng.randf(); var w := rng.randf_range(0.11, 0.15)
		_manh(st, Vector3(cos(a), 0, sin(a)) * 0.22, w, Color(i / 6.0 + 0.04, 0.6, 0.5))
	for i in 20:
		var a := rng.randf() * TAU; _tan(st, Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.0, 0.24) + Vector3(0, 0.55, 0), Color(rng.randf(), rng.randf(), 1.0))
	_mi(root, st, "mesh_lua", 2)
	var k := SurfaceTool.new(); k.begin(Mesh.PRIMITIVE_TRIANGLES)
	_luoi(k, Vector3(0.0, 1.05, 0), Vector3(-0.35, 0, -0.1), 2.5, 0.36, Color(0.1, 0, 0), Vector2.ZERO, 12, 14, true)
	_luoi(k, Vector3(0.1, 1.2, 0.05), Vector3(0.25, 0, -0.1), 1.6, 0.26, Color(0.63, 0, 0), Vector2.ZERO, 10, 12, true)
	_mi(root, k, "mesh_khoi", 1)
	return root

## một mảng lửa đứt: giọt nhỏ; đỉnh để tại tâm + pháp tuyến*bán kính để shader dựng lại quanh tâm bay
static func _manh(st: SurfaceTool, tam: Vector3, w: float, col: Color) -> void:
	var vong := 7; var tang := 5; var cao := w * 4.5; var pts: Array = []
	for j in tang + 1:
		var h := float(j) / tang; var row: Array = []
		for i in vong + 1:
			var a := TAU * i / vong; var n := Vector3(cos(a), 0, sin(a))   # bán kính theo chiều cao do shader tính
			row.append([tam + n * w, n, Vector2(float(i) / vong, h)])
		pts.append(row)
	for j in tang:
		for i in vong:
			for q: Array in [pts[j][i], pts[j][i + 1], pts[j + 1][i], pts[j][i + 1], pts[j + 1][i + 1], pts[j + 1][i]]:
				st.set_color(col); st.set_uv(q[2]); st.set_uv2(Vector2(w, cao)); st.set_normal(q[1]); st.add_vertex(q[0])
