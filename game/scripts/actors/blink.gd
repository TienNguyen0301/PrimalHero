class_name Blink
extends Node
## Chớp mắt cho thú cưỡi: hai mí là khối vòm úp lên mắt, bám xương đầu, ẩn hẳn khi mắt mở nên không tốn lượt vẽ.
const DOWN := 0.07
const HOLD := 0.06
const UP := 0.12
static var _mats: Dictionary = {}
var lids: Array[Node3D] = []
var _t: float = 0.0  # thời gian trong một cú chớp
var _wait: float = 0.0

static func put(m: Node3D, eye: Dictionary) -> Blink:
	var sk := m.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D; var b := sk.find_bone("Head"); var at := BoneAttachment3D.new(); sk.add_child(at); at.bone_idx = b
	var rel := sk.transform; var q := sk.get_parent()
	while q != m: rel = (q as Node3D).transform * rel; q = q.get_parent()
	var back := (rel * sk.get_bone_global_rest(b)).affine_inverse(); var o := Blink.new(); m.add_child(o); var r := float(eye.r); var h := r * 1.12
	for s: float in [1.0, -1.0]:
		var z := Vector3(eye.n[0] * s, eye.n[1], eye.n[2]).normalized(); var x := Vector3.UP.cross(z).normalized(); var y := z.cross(x); var c := Vector3(eye.p[0] * s + float(eye.get("dx", 0.0)), eye.p[1], eye.p[2])
		var lid := MeshInstance3D.new(); lid.mesh = _dome(r, float(eye.get("deep", 0.84))); lid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; lid.position.y = -h; lid.set_surface_override_material(0, _mat(Color(String(eye.lid)))); lid.set_surface_override_material(1, _mat(Color("#33231f")))
		var hinge := Node3D.new(); hinge.add_child(lid); at.add_child(hinge); hinge.transform = back * Transform3D(Basis(x, y, z), c + y * h); hinge.set_meta("rest", hinge.transform); hinge.visible = false; o.lids.append(hinge)
	o._wait = randf_range(0.6, 3.0); return o

static func _mat(c: Color) -> ShaderMaterial:
	if not _mats.has(c):
		var k := Toon.make(null, 0.0); k.set_shader_parameter("base_col", Vector3(c.r, c.g, c.b)); k.set_shader_parameter("out_k", Vector3(0.90, 0.87, 0.85) * 0.92); _mats[c] = k
	return _mats[c]

static var _domes: Dictionary = {}
static func _dome(r: float, deep: float) -> ArrayMesh:  # nửa quả bầu phủ trọn mắt, viền dưới là hàng mi
	var id := Vector2(r, deep)
	if _domes.has(id): return _domes[id]
	var a := Vector3(1.34, 1.12, deep) * r; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 12; var k := 4
	var p := func(i: int, j: int) -> Vector3: var u := TAU * i / n; var v := (PI * 0.56) * j / k; return Vector3(cos(u) * sin(v), sin(u) * sin(v), cos(v))
	for j in k:
		for i in n:
			for q: Array in ([[i, j], [i + 1, j + 1], [i, j + 1]] if j == 0 else [[i, j], [i + 1, j + 1], [i, j + 1], [i, j], [i + 1, j], [i + 1, j + 1]]):
				var d: Vector3 = p.call(q[0], q[1]); st.set_normal((d / a).normalized()); st.set_uv(Vector2.ZERO); st.add_vertex(d * a)
	st.index(); var out := st.commit(); st = SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8:  # đường mi cong ở mép dưới
		var e := func(f: float, w: float) -> Vector3: var u := lerpf(-0.86, 0.86, f / 8.0); var d := Vector3(sin(u), -0.42 - 0.20 * cos(u) + w, 0); d.z = sqrt(maxf(0.0, 1.0 - d.x * d.x - d.y * d.y)); return d * a * 1.03
		var w0 := 0.075 * sin(PI * i / 8.0) + 0.01; var w1 := 0.075 * sin(PI * (i + 1) / 8.0) + 0.01
		for v: Vector3 in [e.call(i, -w0), e.call(i, w0), e.call(i + 1, w1), e.call(i, -w0), e.call(i + 1, w1), e.call(i + 1, -w1)]: st.set_normal((v / a / a).normalized()); st.set_uv(Vector2.ZERO); st.add_vertex(v)
	st.commit(out); _domes[id] = out; return out

func wink() -> void: _wait = 0.0; _t = 0.0  # chớp ngay
func _process(dt: float) -> void:
	if _wait > 0.0: _wait -= dt; return
	_t += dt; var k := clampf(_t / DOWN, 0.0, 1.0) if _t < DOWN + HOLD else 1.0 - clampf((_t - DOWN - HOLD) / UP, 0.0, 1.0); var done := _t >= DOWN + HOLD + UP
	for h in lids: h.visible = not done; h.transform = (h.get_meta("rest") as Transform3D).scaled_local(Vector3(1, maxf(k, 0.05), 1))
	if done: _t = 0.0; _wait = 0.10 if randf() < 0.2 else randf_range(2.0, 5.5)  # thỉnh thoảng chớp đôi
