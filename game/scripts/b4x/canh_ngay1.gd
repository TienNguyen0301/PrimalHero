class_name CanhNgay1
extends Node3D
## Dựng đất săn NGÀY 1 (chủ: Level), toạ độ ở data/story.json "days.1.map.canh". Con của hunt nên hết ngày là mất theo.
## Đường chính rộng, sáng, có đuốc; đường phụ hẹp, tối; ba chỗ khác hẳn nhau (xe gãy, trảng gỗ, sân Đá Lửa);
## càng gần Đá Lửa thì vệt tro và than hồng trên mặt đường càng to, càng sáng: mỗi khung hình có ít nhất hai dấu.
## Luật màu: đồ trang trí trầm; màu nóng chỉ ở đích, đồ lấy được và dấu của Đá Lửa.
const GROUND := 62.0
const RES := 220           # số điểm mặt nạ đất mỗi chiều
const W_MAIN := 2.5        # nửa bề rộng đường chính
const W_SIDE := 1.05
const TORCH_GAP := 5.5     # đuốc cách nhau dọc đường chính
const LOG_MAT := "wood"

var tw: TurtleWorld
var z: TurtleZones
var c: Dictionary = {}
var main: PackedVector2Array
var sides: Array = []
var tat: PackedVector2Array
var da: Vector3
var _smoke: MultiMesh
var _ember: MultiMesh
var _src: Array = []       # chỗ nhả đốm lửa: [vị trí, hướng trôi, cỡ, lệch pha]
var _col: float = 1.0      # cột khói: 1 lúc còn Đá Lửa, nhỏ lại khi đã vỡ
var _t: float = 0.0
var _rng := RandomNumberGenerator.new()
var dat := {"g1": "#35562a", "g2": "#3f6530", "d1": "#6b4d31", "d2": "#7a5a39"}  # màu cỏ, đất
static var _soft: GradientTexture2D

static func _p(a: Array) -> Vector2: return Vector2(float(a[0]), float(a[1]))
static func _line(l: Array) -> PackedVector2Array:
	var o := PackedVector2Array()
	for a: Array in l: o.append(_p(a))
	return o
static func _v3(q: Vector2, y: float = 0.0) -> Vector3: return Vector3(q.x, y, q.y)

func prepare(world: TurtleWorld, zones: TurtleZones, q: Dictionary) -> void:  # gọi trước khi dựng khối và mỏ: chừa chỗ, khai đường cho path_dist
	tw = world; z = zones; z.dull = Color(0.74, 0.78, 0.86); c = q; _rng.seed = 2027; name = "canh"
	main = _line(q.main); tat = _line(q.tat); da = ZoneBuilder.v3(q.da)
	for l: Array in q.side: sides.append(_line(l))
	for l: Array in [q.main, q.tat] + (q.side as Array): z.paths.append(l)
	z.keep(da, 5.0); z.keep(ZoneBuilder.v3(q.xe), 2.6); z.keep(ZoneBuilder.v3(q.go_da), 3.0); z.keep(ZoneBuilder.v3(q.cuu), 3.0)
	for g: Array in q.get("logs", []): z.keep(ZoneBuilder.v3(g), 1.8)

# ---------------- mặt đất ----------------
func _paint(px: PackedByteArray, ch: int, a: Vector2, b: Vector2, w: float) -> void:  # một đoạn (hay một đốm khi a == b) vào một kênh mặt nạ
	var u := GROUND * 2.0 / RES; var r := w + 1.0
	for j in range(maxi(0, int((minf(a.y, b.y) - r + GROUND) / u)), mini(RES, int((maxf(a.y, b.y) + r + GROUND) / u) + 1)):
		for i in range(maxi(0, int((minf(a.x, b.x) - r + GROUND) / u)), mini(RES, int((maxf(a.x, b.x) + r + GROUND) / u) + 1)):
			var p := Vector2((i + 0.5) * u - GROUND, (j + 0.5) * u - GROUND); var k := int(clampf(0.5 + (w - p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))) * 0.5, 0, 1) * 255.0)
			if k > px[(j * RES + i) * 4 + ch]: px[(j * RES + i) * 4 + ch] = k

static func along(l: PackedVector2Array, step: float, start: float = 0.0) -> Array:  # các điểm cách đều dọc đường: [điểm, hướng, tỉ lệ đã đi]
	var total := 0.0
	for i in l.size() - 1: total += l[i].distance_to(l[i + 1])
	var o: Array = []; var s := start; var done := 0.0
	for i in l.size() - 1:
		var d := l[i].distance_to(l[i + 1]); var dir := (l[i + 1] - l[i]) / d
		while s <= done + d:
			o.append([l[i] + dir * (s - done), dir, s / total]); s += step
		done += d
	return o

func ground() -> void:
	var px := PackedByteArray(); px.resize(RES * RES * 4); var lane := float(Data.turtle.lane_x)
	for x: float in [-3.0, 0.0, 3.0]: _paint(px, 0, Vector2(lane + x, 62), Vector2(lane + x, -62), 1.7)
	for i in main.size() - 1: _paint(px, 1, main[i], main[i + 1], W_MAIN); _paint(px, 0, main[i], main[i + 1], W_MAIN)
	for i in tat.size() - 1: _paint(px, 0, tat[i], tat[i + 1], 1.7)
	for l: PackedVector2Array in sides:
		for i in l.size() - 1: _paint(px, 0, l[i], l[i + 1], W_SIDE); _paint(px, 3, l[i], l[i + 1], W_SIDE + 0.25)
	var o := _p(c.da); _paint(px, 2, o, o, float(c.da_r) + 0.5)
	for q: Array in c.get("patches", []): _paint(px, 0, _p(q), _p(q), float(q[2]))
	for q: Array in marks():  # dấu Đá Lửa: vệt tro giữa đường, càng gần càng to
		var at: Vector2 = q[0]; var f: float = q[2]; var d: Vector2 = q[1]
		_paint(px, 2, at - d * (0.4 + f * 0.9), at + d * (0.4 + f * 0.9), 0.65 + f * 0.85)
	var img := Image.create_from_data(RES, RES, false, Image.FORMAT_RGBA8, px)
	var mi := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2.ONE * GROUND * 2.0; mi.mesh = pm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = preload("res://assets/shaders/ground.gdshader"); m.set_shader_parameter("mask", ImageTexture.create_from_image(img)); m.set_shader_parameter("half_size", GROUND); m.set_shader_parameter("canh", 1.0); m.set_shader_parameter("fire_at", Vector2(da.x, da.z))
	for k: String in dat: m.set_shader_parameter(k, Color(dat[k]))
	mi.material_override = m; z.root.add_child(mi)

const MARK_GAP := 5.0
func marks() -> Array:  # [điểm, hướng, 0..1 càng gần Đá Lửa càng lớn]: cách nhau 5 m dọc đường chính, so le hai bên tim đường
	var o: Array = []; var i := 0
	for q: Array in along(main, MARK_GAP, 2.5):
		var p: Vector2 = q[0] + Vector2(-q[1].y, q[1].x) * (0.9 if i % 2 else -0.9)
		if p.distance_to(_p(c.da)) < float(c.da_r) - 2.0 or p.x > 31.0: continue
		o.append([p, q[1], float(q[2])]); i += 1
	return o

static func coals(parent: Node3D, l: Array, rng: RandomNumberGenerator) -> MultiMesh:  # than hồng trên đất: [x, z, số hòn, tản, cỡ] — hòn méo, đen, chỉ hở lõi đỏ
	var sm := SphereMesh.new(); sm.radius = 0.5; sm.height = 1.0; sm.radial_segments = 5; sm.rings = 2
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; sm.material = m
	var xf: Array = []; var col: Array = []
	for q: Array in l:
		for i in int(q[2]):
			var a := rng.randf() * TAU; var r := sqrt(rng.randf()) * float(q[3]); var sz := float(q[4]) * rng.randf_range(0.6, 1.5)
			var p := Vector3(float(q[0]) + cos(a) * r, 0.05, float(q[1]) + sin(a) * r); var yaw := rng.randf() * TAU
			var b := Basis.from_euler(Vector3(rng.randf_range(-0.4, 0.4), yaw, rng.randf_range(-0.4, 0.4)))
			xf.append(Transform3D(b * Basis.from_scale(Vector3(sz * 2.1, sz * 1.1, sz * 1.25)), p)); col.append(Color("#1d1210"))
			xf.append(Transform3D(b * Basis.from_scale(Vector3(sz * 1.25, sz * 0.8, sz * 0.55)), p + Vector3(0, sz * 0.5, 0))); col.append(Color(1.0, rng.randf_range(0.28, 0.62), 0.06))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = sm; mm.instance_count = xf.size()
	for i in xf.size(): mm.set_instance_transform(i, xf[i]); mm.set_instance_color(i, col[i])
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(o); return mm

# ---------------- dựng cảnh ----------------
func build() -> void:
	z.root.add_child(self)
	_torches(); _verges(); _side_edges()
	_cart(ZoneBuilder.v3(c.xe)); _grove(ZoneBuilder.v3(c.go)); _yard(); _far(); _low()
	var l: Array = []
	for q: Array in marks(): l.append([q[0].x, q[0].y, 3 + int(q[2] * 5.0), 0.55 + q[2] * 0.6, 0.18 + q[2] * 0.06])
	coals(z.root, l, _rng)
	var go := CanhGo.new(); add_child(go); go.setup(tw, z, ZoneBuilder.v3(c.go_da))
	for id: String in _by: z.mass(id, _by[id][1], _by[id][0])
	_by.clear(); _fire(); _lights()
	if tw.terrain: tw.terrain.blasted.connect(_on_blast)
	z.grass(30.0, 160)

func _on_blast(id: String, _at: Vector3) -> void:
	if id == "boulder": _col = 0.4

func _near(l: PackedVector2Array, p: Vector2) -> float:
	var d := 1e9
	for i in l.size() - 1: d = minf(d, p.distance_to(Geometry2D.get_closest_point_to_segment(p, l[i], l[i + 1])))
	return d
func _in_front(p: Vector2) -> bool:  # phía máy quay của đường (phía +z), trong tầm tán cây che được người đi trên đường
	for l: PackedVector2Array in [main, tat] + sides:
		for dy: float in [2.0, 4.0, 6.0, 8.0, 10.0]:
			if _near(l, p - Vector2(0, dy)) < 3.6: return true
	return false
func _clear(p: Vector2, gm: float = 3.2, gs: float = 1.9) -> bool:  # chỗ này không lấn đường, sân, khối chắn hay mỏ
	if _near(main, p) < gm or _near(tat, p) < minf(gm, 2.4): return false
	for l: PackedVector2Array in sides:
		if _near(l, p) < gs: return false
	if p.distance_to(_p(c.da)) < float(c.da_r) + 0.6: return false
	if p.x > 30.0 or absf(p.x) > 29.0 or absf(p.y) > 29.5: return false
	return z.is_free(p.x, p.y, 0.3) and not (tw.terrain and tw.terrain.inside(_v3(p), 0.6))

static func _mix(l: Array, p: Vector3, yaw: float, sc: float) -> void: l.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), p))

## Đuốc lấy lửa từ Đá Lửa: cọc gỗ, dải vải đỏ, chậu lửa trên đầu. So le hai bên đường chính. Cọc KHÔNG chặn: hero cắt góc hay vướng vào.
func _torches() -> void:
	var post := CylinderMesh.new(); post.bottom_radius = 0.15; post.top_radius = 0.11; post.height = 1.5; post.radial_segments = 7; post.rings = 1
	var flag := _pennant(); var posts: Array = []; var flags: Array = []; var bowls: Array = []; var i := 0
	for q: Array in along(main, TORCH_GAP, 2.0):
		var side := Vector2(-q[1].y, q[1].x)
		for s: float in ([1.0, -1.0] if i % 2 == 0 else [-1.0, 1.0]):
			var p: Vector2 = q[0] + side * s * (W_MAIN + 0.35)
			if p.distance_to(_p(c.da)) < 4.5 or tw.terrain.inside(_v3(p), 0.4) or not sides.all(func(l: PackedVector2Array) -> bool: return _near(l, p) > 1.3) or _near(tat, p) < 1.6 or p.x > 31.0: continue
			posts.append(Transform3D(Basis(), _v3(p, 0.75))); flags.append(Transform3D(Basis(Vector3.UP, _rng.randf_range(-0.4, 0.4)), _v3(p, 1.38))); _mix(bowls, _v3(p, 1.42), _rng.randf() * TAU, 0.55)
			_src.append([_v3(p, 1.9), Vector3.UP * 0.9, 0.09, _rng.randf(), 2, 0.12])
			break
		i += 1
	_group(post, Terrain._mat(LOG_MAT), posts, true)
	var red := StandardMaterial3D.new(); red.albedo_color = Color("#c8462a"); red.cull_mode = BaseMaterial3D.CULL_DISABLED; red.roughness = 1.0
	_group(flag, red, flags, false)
	_one("env_brazier", bowls)

static func _pennant() -> ArrayMesh:  # dải vải buộc đầu cọc: hai lá xẻ đuôi én
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for t: Array in [[Vector3(0.08, 0.06, 0), Vector3(0.95, -0.16, 0), Vector3(0.08, -0.24, 0)], [Vector3(0.08, -0.20, 0), Vector3(0.62, -0.72, 0.05), Vector3(0.08, -0.46, 0)]]:
		for p: Vector3 in t: st.add_vertex(p)
	st.generate_normals(); return st.commit()

func _group(mesh: Mesh, mat: Material, at: Array, shadow: bool) -> void:  # nhiều bản một lưới vẽ chung
	if at.is_empty(): return
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = at.size()
	for i in at.size(): mm.set_instance_transform(i, at[i])
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = mat; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; z.root.add_child(o)

var _by: Dictionary = {}   # model -> [bóng, các bản]: cuối cùng mới vẽ, mỗi model một lượt
func _one(id: String, l: Array, col: float = 0.0, shadow: bool = false) -> void:  # gộp các bản của một model; col > 0 thì mỗi bản chặn bán kính col × cỡ
	if l.is_empty(): return
	if col > 0.0 and id.begins_with("env_tree_canopy"):  # cây trong vùng đi lại: dựng rời để tán mờ đi lúc che hero (lưới gộp không mờ riêng từng cây được)
		for x: Transform3D in l:
			var n := z.put(id, x.origin, 0.0, 1.0, 0.0, shadow, true); n.transform = x; z.taken.pop_back()  # chỗ giữ do nơi gọi đặt, mỏ không đổi chỗ
			z.wall(x.origin * Vector3(1, 0, 1), Vector3(col * x.basis.get_scale().x * 2.0, 2.5, 0), 0.0)
		return
	if not _by.has(id): _by[id] = [false, []]
	_by[id][0] = _by[id][0] or shadow; (_by[id][1] as Array).append_array(l)
	if col > 0.0:
		for x: Transform3D in l: z.wall(x.origin * Vector3(1, 0, 1), Vector3(col * x.basis.get_scale().x * 2.0, 2.5, 0), 0.0)

## Bờ đường chính: cỏ cao, dương xỉ, đá nhỏ sát mép; đá lớn và cây lùi ra ngoài (chặn thật) để thành một lối.
func _verges() -> void:
	var tuft: Array = []; var fern: Array = []; var rock: Array = []; var wall_: Array = []; var tree: Array = [[], []]; var i := 0
	for q: Array in along(main, 0.85, 0.5):
		var side := Vector2(-q[1].y, q[1].x); i += 1
		for s: float in [-1.0, 1.0]:
			var p: Vector2 = q[0] + side * s * _rng.randf_range(3.0, 3.7) + q[1] * _rng.randf_range(-0.3, 0.3)
			if _clear(p, 2.8, 1.5): _mix(tuft, _v3(p), _rng.randf() * TAU, _rng.randf_range(1.5, 2.3))
			p = q[0] + side * s * _rng.randf_range(3.8, 4.5)
			if i % 3 == (0 if s > 0 else 1) and _clear(p, 3.5): _mix(fern if i % 2 == 0 else rock, _v3(p), _rng.randf() * TAU, _rng.randf_range(0.8, 1.15))
			p = q[0] + side * s * _rng.randf_range(5.6, 6.6)
			if i % 8 == (2 if s > 0 else 6) and _clear(p, 5.2, 3.0):
				if i % 4 == 0 or _in_front(p): _mix(wall_, _v3(p), atan2(-q[1].y, q[1].x), _rng.randf_range(0.75, 0.95))
				else: _mix(tree[i % 2], _v3(p), _rng.randf() * TAU, _rng.randf_range(0.66, 0.82))
				z.keep(_v3(p), 1.4)
	_one("env_grass_tuft", tuft); _one("env_fern_cluster", fern); _one("env_rock_small", rock); _one("env_rock_wall", wall_, 0.75)
	_one("env_tree_canopy_a", tree[0], 0.5, true); _one("env_tree_canopy_b", tree[1], 0.5, true)

## Đường phụ hẹp: dương xỉ, đá chen sát hai bên, không đuốc.
func _side_edges() -> void:
	var fern: Array = []; var rock: Array = []
	for l: PackedVector2Array in sides:
		var i := 0
		for q: Array in along(l, 1.25, 2.6):
			var side := Vector2(-q[1].y, q[1].x); i += 1
			for s: float in [-1.0, 1.0]:
				var p: Vector2 = q[0] + side * s * _rng.randf_range(1.7, 2.3)
				if _clear(p, 3.2, 1.5): _mix(fern if (i + int(s > 0)) % 3 else rock, _v3(p), _rng.randf() * TAU, _rng.randf_range(0.75, 1.2))
	_one("env_fern_cluster", fern); _one("env_rock_small", rock)

static func _log(st: SurfaceTool, r: float, h: float, x: Transform3D) -> void:
	var cm := CylinderMesh.new(); cm.bottom_radius = r; cm.top_radius = r * 0.92; cm.height = h; cm.radial_segments = 9; cm.rings = 1; st.append_from(cm, 0, x)
func _solid_mesh(st: SurfaceTool, mat: Material, parent: Node3D = null) -> void:
	var o := MeshInstance3D.new(); o.mesh = st.commit(); o.material_override = mat; (parent if parent else z.root).add_child(o)
static func _new_st() -> SurfaceTool:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); return st

## Chỗ cứu người: xe kéo gãy trục đổ nghiêng, một bánh văng ra, bao tải và lồng rơi vãi.
func _cart(at: Vector3) -> void:
	var node := Node3D.new(); z.root.add_child(node); node.position = at; node.scale = Vector3.ONE * 1.2; var p := Vector3.ZERO  # xe dựng quanh gốc riêng rồi phóng 1,2
	var wood := _new_st(); var pale := _new_st(); var dark := _new_st(); var cloth := _new_st()
	var bed := Transform3D(Basis.from_euler(Vector3(0.05, -0.5, -0.30)), p + Vector3(0, 0.75, 0))
	var bm := BoxMesh.new(); bm.size = Vector3(0.40, 0.12, 1.55)
	for i in 6: (wood if i % 2 else pale).append_from(bm, 0, bed * Transform3D(Basis(Vector3.UP, _rng.randf_range(-0.05, 0.05)), Vector3(-1.05 + i * 0.42, 0, 0)))
	var rail := BoxMesh.new(); rail.size = Vector3(2.6, 0.22, 0.14)
	for s: float in [-0.82, 0.82]:
		dark.append_from(rail, 0, bed * Transform3D(Basis(), Vector3(0, 0.34, s)))
		for x: float in [-1.15, 0.0, 1.15]: _log(dark, 0.07, 0.4, bed * Transform3D(Basis(), Vector3(x, 0.16, s)))
	var shaft := BoxMesh.new(); shaft.size = Vector3(1.5, 0.13, 0.13)
	dark.append_from(shaft, 0, Transform3D(Basis.from_euler(Vector3(0, -0.75, 0.22)), p + Vector3(-1.75, 0.22, -0.6)))
	dark.append_from(shaft, 0, Transform3D(Basis.from_euler(Vector3(0, 0.35, 0.0)), p + Vector3(-2.3, 0.08, 0.5)))
	var ring := TorusMesh.new(); ring.inner_radius = 0.52; ring.outer_radius = 0.74; ring.rings = 16; ring.ring_segments = 6
	for w: Transform3D in [Transform3D(Basis.from_euler(Vector3(PI * 0.5 - 0.2, 0.9, 0)), p + Vector3(0.9, 0.68, 0.9)), Transform3D(Basis.from_euler(Vector3(0.12, 0.4, 0.06)), p + Vector3(-1.2, 0.12, 1.9))]:
		dark.append_from(ring, 0, w)
		for k in 3: var sp := BoxMesh.new(); sp.size = Vector3(1.1, 0.09, 0.11); pale.append_from(sp, 0, w * Transform3D(Basis(Vector3.UP, k * PI / 3.0), Vector3.ZERO))
		_log(wood, 0.17, 0.22, w)
	var ball := SphereMesh.new(); ball.radius = 0.5; ball.height = 1.0; ball.radial_segments = 10; ball.rings = 6
	for q: Array in [[Vector3(1.9, 0.30, 0.2), 0.85], [Vector3(1.55, 0.25, 1.15), 0.68], [Vector3(-0.2, 0.22, 1.5), 0.6]]:
		var x := Transform3D(Basis.from_euler(Vector3(0.15, _rng.randf() * TAU, 0.1)).scaled(Vector3(1.0, 0.75, 0.85) * float(q[1])), p + q[0])
		cloth.append_from(ball, 0, x); _log(dark, 0.09, 0.2, Transform3D(Basis(), p + (q[0] as Vector3) + Vector3(0, float(q[1]) * 0.40, 0)))
	_solid_mesh(wood, Terrain._mat("wood"), node); _solid_mesh(pale, Terrain._mat("wood_end"), node); _solid_mesh(dark, Terrain._mat("wood"), node)
	var cm := Toon.make(null, 0.0); cm.set_shader_parameter("tex", Terrain._tex(Color("#b9a37c"), 0.03, 0.08)); _solid_mesh(cloth, cm, node)
	z.wall(at, Vector3(3.2, 2.0, 2.0), -0.5); z.wall(at + Vector3(2.1, 0, 0.7), Vector3(1.4, 2.0, 0), 0.0)
	var cage: Node3D = z.put("env_cage", at + Vector3(2.4, 0.5, -1.5), 0.7, 0.62, 0.55); cage.rotation.z = 1.25
	var l: Array = []
	for q: Array in [[2.6, -1.0, 0.8], [-2.8, 1.4, 0.65], [0.3, -1.9, 0.6]]: l.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * float(q[2])), at + Vector3(q[0], 0, q[1])))
	_dead([l[2]])

## Trảng gỗ: nắng rọi, cây đổ mục phủ rêu xám (nhìn là biết không nhặt được), cây nền quây phía sau. Cây chặt được là mỏ sáng ở map.nodes.
func _grove(g: Vector3) -> void:
	var l: Array = []
	for q: Array in c.logs: var at := ZoneBuilder.v3(q); _mix(l, at, float(q[2]), 1.05); z.wall(at, Vector3(2.2, 2.0, 0.9), float(q[2]))
	_dead(l)
	var ring: Array = [[], []]
	for i in 26:
		var a := TAU * i / 26.0 + _rng.randf_range(-0.08, 0.08); var p := Vector2(g.x, g.z) + Vector2.from_angle(a) * _rng.randf_range(8.2, 10.2)
		if _clear(p, 5.0, 2.8) and not _in_front(p): _mix(ring[i % 2], _v3(p), _rng.randf() * TAU, _rng.randf_range(0.7, 0.9)); z.keep(_v3(p), 1.4)
	_one("env_tree_canopy_b", ring[0], 0.5, true); _one("env_tree_canopy_a", ring[1], 0.5, true)

func _dead(l: Array) -> void:  # thân cây mục: xám rêu, khác hẳn gỗ lấy được
	if not l.is_empty(): Terrain.merged(z.root, "env_hollow_log", l, false, Color(0.50, 0.58, 0.52))

## Sân Đá Lửa: đất cháy (kênh mặt nạ), cột đá đen quây vòng, thân cây cháy.
func _yard() -> void:
	var o := _p(c.da); var r := float(c.da_r); var spire: Array = []; var trunk: Array = []
	for i in 22:
		var a := TAU * i / 22.0; var p := o + Vector2.from_angle(a) * (r + 0.9 + _rng.randf_range(-0.3, 0.4))
		if _near(main, p) < 3.4 or _near(tat, p) < 2.8 or not sides.all(func(l: PackedVector2Array) -> bool: return _near(l, p) > 2.0) or tw.terrain.inside(_v3(p), 0.8): continue
		_mix(spire, _v3(p), _rng.randf() * TAU, _rng.randf_range(1.35, 2.1) if p.y < o.y + 3.0 else _rng.randf_range(0.9, 1.2)); z.keep(_v3(p), 1.2)
	for i in 7:
		var p := o + Vector2.from_angle(TAU * i / 7.0 + 0.55) * _rng.randf_range(6.2, 8.0)
		if _near(main, p) < 2.8 or _near(tat, p) < 2.6 or p.distance_to(Vector2(-1, 4)) < 2.5: continue
		_mix(trunk, _v3(p), _rng.randf() * TAU, _rng.randf_range(0.85, 1.15)); z.keep(_v3(p), 1.2)
	_one("env_basalt_spire", spire, 0.0, true)
	for x: Transform3D in spire: z.wall(x.origin, Vector3(x.basis.get_scale().x * 1.1, 2.5, 0), 0.0)
	_one("env_burnt_trunk", trunk, 0.45)

func _decor_ok(p: Vector2) -> bool:  # cảnh thấp không chặn ai: được ra tới sát viền vùng săn
	return _near(main, p) > 3.3 and _near(tat, p) > 2.4 and sides.all(func(l: PackedVector2Array) -> bool: return _near(l, p) > 1.9) and p.distance_to(_p(c.da)) > float(c.da_r) + 0.6 and p.x < 31.0 and p.y < (31.6 if Story.side.is_empty() else 44.0) and not tw.terrain.inside(_v3(p), 0.5)

## Lớp cảnh thấp hai bên đường chính: cụm hoa dại nhạt và đá dẹt, không che ai, dày hơn phía gần máy quay (nửa dưới khung hình).
func _low() -> void:
	var st := _new_st()
	for i in 5:
		var a := TAU * i / 5.0
		for p: Vector3 in [Vector3.ZERO, Vector3(cos(a - 0.5), 0.1, sin(a - 0.5)) * 0.8, Vector3(cos(a), 0.15, sin(a)) * 1.15, Vector3.ZERO, Vector3(cos(a), 0.15, sin(a)) * 1.15, Vector3(cos(a + 0.5), 0.1, sin(a + 0.5)) * 0.8]:
			st.set_normal(Vector3.UP); st.set_color(Color(0.75, 0.62, 0.35) if p == Vector3.ZERO else Color.WHITE); st.add_vertex(p)
	var m := StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.roughness = 1.0
	var mesh := st.commit(); var xf: Array = []; var col: Array = []; var rock: Array = []
	for q: Array in along(main, 1.9, 0.5):
		if float(q[2]) > 0.72: continue  # gần Đá Lửa là đất cháy
		var side := Vector2(-q[1].y, q[1].x)
		for s: float in [-1.0, 1.0]:
			var front := side.y * s > 0.0
			for n in (4 if front else 1):
				var p: Vector2 = q[0] + side * s * _rng.randf_range(3.9, 9.5 if front else 5.0) + q[1] * _rng.randf_range(-0.9, 0.9)
				if not _decor_ok(p): continue
				if _rng.randf() < 0.3: _mix(rock, _v3(p), _rng.randf() * TAU, _rng.randf_range(0.4, 0.75)); continue
				var tint := Color(0.66, 0.64, 0.54) if _rng.randf() < 0.6 else Color(0.54, 0.50, 0.64)
				for k in _rng.randi_range(3, 5):
					xf.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.14, 0.24)), _v3(p, 0.16) + Vector3(_rng.randf_range(-0.6, 0.6), 0, _rng.randf_range(-0.6, 0.6)))); col.append(tint)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = mesh; mm.instance_count = xf.size()
	for i in xf.size(): mm.set_instance_transform(i, xf[i]); mm.set_instance_color(i, col[i])
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; z.root.add_child(o)
	_one("env_rock_small", rock)

## Nền xa: rừng và đá thưa lấp các khoảng trống ngoài lối, đều chặn thật, đều trầm màu.
func _far() -> void:
	var by: Array = [[], [], [], []]; var n := 0; var t := 0
	while n < 70 and t < 1500:
		t += 1; var p := Vector2(_rng.randf_range(-28, 29), _rng.randf_range(-29, 29))
		if not _clear(p, 7.0, 4.5) or p.distance_to(_p(c.go)) < 9.0 or p.distance_to(_p(c.go_da)) < 7.0: continue
		var k := _rng.randi_range(0, 3) if t % 3 else 3
		if k < 2 and _in_front(p): k = 3  # phía gần máy quay trong tầm che đường: chỉ bụi thấp
		_mix(by[k], _v3(p), _rng.randf() * TAU, _rng.randf_range(0.7, 0.92)); z.keep(_v3(p), 2.0); n += 1
	_one("env_tree_canopy_a", by[0], 0.5); _one("env_tree_canopy_b", by[1], 0.5); _one("env_rock_wall", by[2], 0.75); _one("env_fern_cluster", by[3])
	var edge: Array = [[], [], []]  # viền vùng săn: cây, đá, dương xỉ (không bụi quả)
	for l: Array in [[-32, -32, -32, 32], [-32, -32, 48, -32], [-32, 32, 26, 32], [26.5, 32, 26.5, 52], [48, -32, 48, 52]]:
		var a := Vector3(l[0], 0, l[1]); var b := Vector3(l[2], 0, l[3]); var k := int(a.distance_to(b) / 2.6)
		for i in k:
			var m := 0 if i % 3 == 0 else (1 if i % 3 == 1 else 2)
			var at := a.lerp(b, (i + 0.5) / k) + Vector3(_rng.randf_range(-0.6, 0.6), 0, _rng.randf_range(-0.6, 0.6)); var front := _in_front(Vector2(at.x, at.z))
			if front and m < 2: m = 2  # viền phía gần máy quay của đường: chỉ bụi thấp
			_mix(edge[m], at, _rng.randf() * TAU, _rng.randf_range(0.6, 0.85) if front else _rng.randf_range(1.0, 1.35))
	_one("env_tree_canopy_a", edge[0]); _one("env_rock_wall", edge[1]); _one("env_fern_cluster", edge[2]); z._walls()

# ---------------- ánh sáng, khói, đốm lửa ----------------
static func glow_quads(parent: Node3D, col: Color, l: Array) -> MultiMeshInstance3D:  # quầng sáng trên đất (shader sẵn có của vùng săn): [x, z, bán kính]
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var pm := PlaneMesh.new(); pm.size = Vector2(2, 2); mm.mesh = pm; mm.instance_count = l.size()
	for i in l.size(): mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * float(l[i][2])), Vector3(float(l[i][0]), 0.06 + (i % 5) * 0.002, float(l[i][1]))))
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; var m := ShaderMaterial.new(); m.shader = TurtleZones._glow_sh(); m.set_shader_parameter("c", col); o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(o); return o

func _lights() -> void:
	var weak: Array = []; var strong: Array = [[da.x, da.z + 1.5, 8.0], [da.x - 3.5, da.z + 3.0, 3.5], [da.x + 3.8, da.z + 2.6, 3.5]]
	for q: Array in marks():
		var f: float = q[2]
		(strong if f > 0.75 else weak).append([q[0].x, q[0].y, 1.1 + f * 1.0])
	glow_quads(z.root, Color(0.24, 0.085, 0.015), weak); glow_quads(z.root, Color(0.40, 0.14, 0.022), strong)
	var sun: Array = []
	for q: Array in c.sun: sun.append(q)
	glow_quads(z.root, Color(0.24, 0.24, 0.14), sun)

static func soft() -> GradientTexture2D:  # đốm tròn mờ dần
	if _soft == null:
		var g := Gradient.new(); g.set_color(0, Color(1, 1, 1, 1)); g.set_color(1, Color(1, 1, 1, 0)); g.add_point(0.55, Color(1, 1, 1, 0.75))
		_soft = GradientTexture2D.new(); _soft.gradient = g; _soft.width = 64; _soft.height = 64; _soft.fill = GradientTexture2D.FILL_RADIAL; _soft.fill_from = Vector2(0.5, 0.5); _soft.fill_to = Vector2(1.0, 0.5)
	return _soft

static func billboards(parent: Node3D, n: int, add: bool) -> MultiMesh:  # một bầy đốm luôn quay mặt về máy quay, mỗi đốm một màu
	var q := QuadMesh.new(); q.size = Vector2.ONE; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.albedo_texture = soft(); m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.billboard_keep_scale = true; m.disable_fog = true
	if add: m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	q.material = m
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = q; mm.instance_count = n
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-40, -2, -40), Vector3(90, 30, 90)); parent.add_child(o)
	return mm

const PUFF := 22
func _fire() -> void:  # cột khói, đốm lửa bốc từ Đá Lửa; dọc đường không thả hạt bay, dấu nằm trên mặt đất
	for i in 46:
		var a := _rng.randf() * TAU; var r := _rng.randf_range(0.4, 3.4)
		_src.append([da + Vector3(cos(a) * r, _rng.randf_range(0.8, 4.0), sin(a) * r), Vector3(cos(a) * 0.7, _rng.randf_range(2.5, 5.0), sin(a) * 0.7), _rng.randf_range(0.14, 0.30), _rng.randf(), 0, 0.0])
	_smoke = billboards(self, PUFF, false); _ember = billboards(self, _src.size(), true); _process(0.0)

func _process(dt: float) -> void:
	if _smoke == null or tw == null or tw.at != "hunt": return
	_t += dt
	for i in PUFF:
		var k := fposmod(_t * 0.11 + float(i) / PUFF, 1.0); var sz := lerpf(1.3, 4.2, k) * _col
		var p := da + Vector3(sin(i * 2.4 + _t * 0.5) * (0.3 + k) + k * k * 3.2, 3.2 + k * 10.0 * _col, cos(i * 1.7) * 0.5 + k * k * 2.0)
		_smoke.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * sz), p))
		var hot := maxf(0.0, 1.0 - k * 4.0)
		_smoke.set_instance_color(i, Color(0.17 + hot * 0.65, 0.13 + hot * 0.22, 0.12, 0.62 * smoothstep(0.0, 0.08, k) * (1.0 - k)))
	for i in _src.size():
		var s: Array = _src[i]; var k := fposmod(_t * (0.55 if int(s[4]) == 2 else 0.32) + float(s[3]), 1.0)
		var p: Vector3 = (s[0] as Vector3) + (s[1] as Vector3) * k + Vector3(sin(_t * 2.3 + i) * 0.22, 0, cos(_t * 1.9 + i * 2.0) * 0.18)
		var a := sin(k * PI) * (_col if int(s[4]) == 0 else 1.0)
		_ember.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * float(s[2]) * (1.15 - k * 0.5)), p))
		_ember.set_instance_color(i, Color(1.0, 0.62 - k * 0.3, 0.16, a))
