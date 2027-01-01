class_name FxRock
extends RefCounted
## Khối đá thật cho viên sỏi, mảnh vỡ, đá tảng: cầu thưa bị gọt lệch, mặt phẳng có cạnh, màu sáng tối theo mặt. Không viền đen, không bóng bẩy.
static var _m: Dictionary = {}
static func mesh(seed_: int, lumpy: float = 0.30, seg: int = 1) -> ArrayMesh:  # bán kính khoảng 0,5
	var key := "%d|%.2f|%d" % [seed_, lumpy, seg]
	if _m.has(key): return _m[key]
	var r := RandomNumberGenerator.new(); r.seed = seed_ * 7919 + 13
	var g := (1.0 + sqrt(5.0)) * 0.5; var vs: Array[Vector3] = []
	for q: Vector3 in [Vector3(-1, g, 0), Vector3(1, g, 0), Vector3(-1, -g, 0), Vector3(1, -g, 0), Vector3(0, -1, g), Vector3(0, 1, g), Vector3(0, -1, -g), Vector3(0, 1, -g), Vector3(g, 0, -1), Vector3(g, 0, 1), Vector3(-g, 0, -1), Vector3(-g, 0, 1)]: vs.append(q.normalized())
	var fs: Array = [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	for s in seg:
		var mid: Dictionary = {}; var out: Array = []
		for f: Array in fs:
			var h: Array = []
			for i in 3:
				var a: int = f[i]; var b: int = f[(i + 1) % 3]; var k := Vector2i(mini(a, b), maxi(a, b))
				if not mid.has(k): mid[k] = vs.size(); vs.append(((vs[a] + vs[b]) * 0.5).normalized())
				h.append(mid[k])
			out.append_array([[f[0], h[0], h[2]], [f[1], h[1], h[0]], [f[2], h[2], h[1]], [h[0], h[1], h[2]]])
		fs = out
	var cut: Array = []  # vài nhát gọt phẳng cho ra mặt đá vỡ
	for i in 7: cut.append([Vector3(r.randf_range(-1, 1), r.randf_range(-1, 1), r.randf_range(-1, 1)).normalized(), r.randf_range(0.62, 0.90)])
	for i in vs.size():
		var v := vs[i] * r.randf_range(1.0 - lumpy * 0.45, 1.0 + lumpy * 0.25)
		for c: Array in cut:
			var d: float = v.dot(c[0])
			if d > c[1]: v -= (c[0] as Vector3) * (d - float(c[1]))
		vs[i] = v * Vector3(1.0, 1.0 - lumpy * 0.6, 1.0 - lumpy * 0.25) * 0.5
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f: Array in fs:
		var n := (vs[f[1]] - vs[f[0]]).cross(vs[f[2]] - vs[f[0]]).normalized(); var q: Array = [f[0], f[2], f[1]]
		if n.dot(vs[f[0]] + vs[f[1]] + vs[f[2]]) < 0.0: n = -n; q = f  # mặt luôn hướng ra ngoài
		var k := r.randf_range(0.88, 1.06)
		for i in 3: st.set_normal(n); st.set_color(Color(k, k, k)); st.add_vertex(vs[q[i]])
	var m := st.commit(); _m[key] = m; return m

static func mat(c: Color) -> StandardMaterial3D:  # nhận nắng và lửa như đá trong game
	var k := "mat" + c.to_html()
	if not _m.has(k):
		var m := StandardMaterial3D.new(); m.albedo_color = c; m.vertex_color_use_as_albedo = true; m.roughness = 0.95; m.metallic_specular = 0.15; m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON; m.rim_enabled = true; m.rim = 0.35; m.rim_tint = 0.6; _m[k] = m
	return _m[k]
