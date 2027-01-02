class_name ZoneBuilder
extends RefCounted
## Dựng cảnh từ bộ model modular + data/areas.json. Hạt giống cố định nên bản đồ luôn giống nhau.
var w: World
var root: Node3D
var rng := RandomNumberGenerator.new()
var taken: Array[Vector3] = []  # x, z, bán kính
var paths: Array = []
var fades: Array[Node3D] = []
var tone: Dictionary = {}  # màu vùng: leaf, rock, bld; trống thì giữ màu gốc

func _tone(id: String) -> Color:
	var k := "leaf" if id.contains("tree") or id.contains("bush") or id.contains("fern") or id.contains("grass") else ("rock" if id.contains("rock") or id.contains("boulder") or id.contains("stepping") else "bld")
	return tone.get(k, Color.WHITE)

func _init(world: World, r: Node3D) -> void:
	w = world; root = r

static func v3(a: Array) -> Vector3: return Vector3(float(a[0]), 0, float(a[1]))

func put(id: String, p: Vector3, yaw: float = 0.0, sc: float = 1.0, col: float = 0.0, shadow: bool = true, fade: bool = false) -> Node3D:
	var n: Node3D = Data.model("env", id).instantiate(); root.add_child(n); n.position = p; n.rotation.y = yaw; n.scale = Vector3.ONE * sc
	Toon.apply(n, false, 0.8, shadow, _tone(id))
	if col > 0.0:
		wall(p, Vector3(col * 2, 2.5, 0), 0.0)
	if fade:
		fades.append(n)
	taken.append(Vector3(p.x, p.z, maxf(col, 0.6) + 0.4))
	w.last_put = n
	return n

func wall(p: Vector3, size: Vector3, yaw: float) -> void:  # size.z == 0 → trụ tròn đường kính size.x
	w.solids.append([p, size, yaw])
	var c := CollisionShape3D.new()
	if size.z == 0.0:
		var s := CylinderShape3D.new(); s.radius = size.x * 0.5; s.height = size.y; c.shape = s
	else:
		var s := BoxShape3D.new(); s.size = size; c.shape = s
	if w is TurtleWorld and root == (w as TurtleWorld).hunt and Story.late():  # chương 2 tới 5: mọi cây đá dưới đất chung một thân tĩnh, mỗi khối một hình: bớt hơn 60 node
		if _chung == null: _chung = StaticBody3D.new(); _chung.name = "chung"; _chung.collision_layer = 1; _chung.collision_mask = 0; root.add_child(_chung)
		_chung.add_child(c); c.position = p + Vector3.UP * size.y * 0.5; c.rotation.y = yaw; return
	var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0
	c.position.y = size.y * 0.5; b.add_child(c); root.add_child(b); b.position = p; b.rotation.y = yaw
var _chung: StaticBody3D

var _seg := PackedVector2Array()  # các đoạn đường, từng cặp điểm đầu và cuối
var _segn: int = -1
func _segs() -> void:
	if _segn == paths.size(): return
	_segn = paths.size(); _seg.clear()
	for l: Array in paths:
		for i in l.size() - 1: _seg.append(Vector2(l[i][0], l[i][1])); _seg.append(Vector2(l[i + 1][0], l[i + 1][1]))
func path_dist(x: float, z: float) -> float:
	_segs(); var best := 1e9; var p := Vector2(x, z)
	for i in range(0, _seg.size(), 2): best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, _seg[i], _seg[i + 1])))
	return best

func is_free(x: float, z: float, r: float) -> bool:
	for t in taken:
		if Vector2(t.x - x, t.y - z).length() < t.z + r:
			return false
	return true

func ground(half: float, blobs: Array, width: float = 1.7) -> void:
	_segs(); var n := 180; var px := PackedByteArray(); px.resize(n * n); var u := half * 2 / n  # chỉ tô những điểm nằm gần đường và bãi trống, chỗ khác vốn bằng 0
	for q in range(0, _seg.size(), 2):
		var a := _seg[q]; var b := _seg[q + 1]; var r := width + 1.0; var x0 := minf(a.x, b.x) - r; var x1 := maxf(a.x, b.x) + r
		for j in range(maxi(0, int((minf(a.y, b.y) - r + half) / u)), mini(n, int((maxf(a.y, b.y) + r + half) / u) + 1)):
			var z := (j + 0.5) * u - half; var lo := x0; var hi := x1
			if absf(b.y - a.y) > 0.01:  # đoạn chéo: mỗi hàng chỉ xét khúc quanh đoạn đường
				var e := r * a.distance_to(b) / absf(b.y - a.y); var c := a.x + (b.x - a.x) * (z - a.y) / (b.y - a.y); lo = maxf(lo, c - e); hi = minf(hi, c + e)
			for i in range(maxi(0, int((lo + half) / u)), mini(n, int((hi + half) / u) + 1)):
				var p := Vector2((i + 0.5) * u - half, z); var k := int(clampf(0.5 + (width - p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b))) * 0.5, 0, 1) * 255.0)
				if k > px[j * n + i]: px[j * n + i] = k
	for b: Vector3 in blobs:
		var r := b.z + 1.0
		for j in range(maxi(0, int((b.y - r + half) / u)), mini(n, int((b.y + r + half) / u) + 1)):
			for i in range(maxi(0, int((b.x - r + half) / u)), mini(n, int((b.x + r + half) / u) + 1)):
				var k := int(clampf(0.5 + (b.z - Vector2(b.x - (i + 0.5) * u + half, b.y - (j + 0.5) * u + half).length()) * 0.5, 0, 1) * 255.0)
				if k > px[j * n + i]: px[j * n + i] = k
	var img := Image.create_from_data(n, n, false, Image.FORMAT_R8, px)
	var mi := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(half * 2, half * 2); mi.mesh = pm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = preload("res://assets/shaders/ground.gdshader"); m.set_shader_parameter("mask", ImageTexture.create_from_image(img)); m.set_shader_parameter("half_size", half)
	for k: String in ["g1", "g2", "d1", "d2"]:
		if tone.has(k): m.set_shader_parameter(k, tone[k])
	mi.material_override = m; root.add_child(mi)

func grass(half: float, count: int) -> void:  # chia ô để máy quay cắt bớt phần ngoài khung
	var src: Node3D = Data.model("env", "env_grass_tuft").instantiate(); var mesh := Toon.meshes(src)[0].mesh; var mat := Toon.make(mesh.surface_get_material(0) as BaseMaterial3D, 0.0); src.free(); var lf := _tone("env_grass_tuft"); mat.set_shader_parameter("out_k", Vector3(lf.r, lf.g, lf.b))
	var cells: Dictionary = {}
	for i in count:
		var x := rng.randf_range(-half, half); var z := rng.randf_range(-half, half)
		if path_dist(x, z) < 2.1 or not is_free(x, z, 0.1):
			continue
		var k := Vector2i(floori(x / 12.0), floori(z / 12.0))
		if not cells.has(k):
			cells[k] = []
		cells[k].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.45, 0.85)), Vector3(x, 0, z)))
	for k: Vector2i in cells:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = cells[k].size()
		for i in cells[k].size():
			mm.set_instance_transform(i, cells[k][i])
		var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = mat; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(o)

func scatter(ids: Array, count: int, half: float, gap: float, col: float, path_gap: float, smin: float, smax: float, fade: bool = false) -> void:
	var tries := 0; var done := 0
	while done < count and tries < count * 30:
		tries += 1
		var x := rng.randf_range(-half, half); var z := rng.randf_range(-half, half)
		if path_dist(x, z) < path_gap or not is_free(x, z, gap):
			continue
		var s := rng.randf_range(smin, smax)
		put(ids[rng.randi() % ids.size()], Vector3(x, 0, z), rng.randf() * TAU, s, col * s, true, fade); done += 1

func border(half: float, gates: Array) -> void:  # bậc đất đá cao + cây dày quanh mép
	for s in 4:
		var r := Basis(Vector3.UP, s * PI * 0.5)
		var i := -half - 2.0
		while i <= half + 2.0:
			var p := r * Vector3(i, 0, -half - 2.0); var open := false
			for g: Vector3 in gates:
				open = open or Vector2(p.x - g.x, p.z - g.z).length() < 4.6
			if not open:
				put("env_grass_tile", p, 0.0, 1.0)
				if rng.randf() < 0.55:
					put(["env_tree_canopy_a", "env_tree_canopy_b", "env_tree_fern"][rng.randi() % 3], p + Vector3(rng.randf_range(-1, 1), 1.0, rng.randf_range(-1, 1)), rng.randf() * TAU, rng.randf_range(0.9, 1.15), 0.0, true, true)
				else:
					put(["env_bush_berries", "env_fern_cluster", "env_rock_small"][rng.randi() % 3], p + Vector3(rng.randf_range(-1, 1), 1.0, rng.randf_range(-1, 1)), rng.randf() * TAU, 1.0)
			i += 4.0
		wall(r * Vector3(0, 0, -half - 1.0), Vector3(half * 2 + 6, 3, 2), s * PI * 0.5)

func keep(p: Vector3, r: float) -> void: taken.append(Vector3(p.x, p.z, r))

# ---------------- Rừng Sỏi ----------------
func forest() -> void:
	var a: Dictionary = Data.areas.forest; rng.seed = 20261223; paths = a.paths
	var half := float(a.bounds_m[0]) * 0.5
	var blobs: Array = []
	for c: Dictionary in a.clusters:
		blobs.append(Vector3(c.center[0], c.center[1], float(c.radius) * 0.75)); keep(v3(c.center), float(c.radius) + 0.8)
	blobs.append(Vector3(a.checkpoint[0], a.checkpoint[1], 3.0)); blobs.append(Vector3(a.chest[0], a.chest[1], 2.0)); blobs.append(Vector3(a.collection[0], a.collection[1], 2.4))
	ground(half + 15.0, blobs)
	keep(v3(a.checkpoint), 3.0); keep(v3(a.entry), 3.0); keep(v3(a.chest), 2.0); keep(v3(a.collection), 2.4); keep(v3(a.boss_gate), 4.0)
	for q: Array in a.wood_piles:
		keep(v3(q), 1.4)
	var gate := v3(a.boss_gate)
	put("env_boss_gate", gate, 0.0, 1.0, 0.0, true, true); wall(gate + Vector3(-2.3, 0, 0), Vector3(1.9, 3, 1.6), 0); wall(gate + Vector3(2.3, 0, 0), Vector3(1.9, 3, 1.6), 0)
	for s: float in [-1.0, 1.0]:
		put("env_brazier", gate + Vector3(s * 4.0, 0, 1.6), 0, 0.9, 0.45); put("env_rock_wall", gate + Vector3(s * 5.2, 0, -0.4), 0, 1.0); wall(gate + Vector3(s * 5.2, 0, -0.4), Vector3(3.0, 2, 0.8), 0)
	w.add_gate(gate + Vector3(0, 0, -0.6), "arena")
	var south := Vector3(0, 0, half - 1.0)
	put("env_gate_keystone", south, PI, 1.0, 0.0, true, true); wall(south + Vector3(-1.4, 0, 0), Vector3(1.0, 3, 1), 0); wall(south + Vector3(1.4, 0, 0), Vector3(1.0, 3, 1), 0)
	w.add_gate(south, "village")
	for s: float in [-1.0, 1.0]:
		put("env_fence", south + Vector3(s * 3.3, 0, 0), 0); wall(south + Vector3(s * 3.3, 0, 0), Vector3(2.5, 1.2, 0.4), 0)
	w.add_spot("checkpoint", put("env_checkpoint", v3(a.checkpoint) + Vector3(-1.6, 0, -0.6), 0.35, 1.0, 0.6), 2.6)
	w.add_spot("chest", put("env_chest", v3(a.chest), -0.6, 0.85, 0.7), 1.9)
	w.add_spot("deposit", put("env_stone_deposit", v3(a.collection), 0.5, 1.0, 0.7), 1.9)
	for q: Array in a.wood_piles:
		w.add_spot("wood", put("env_wood_pile", v3(q), rng.randf() * TAU, 0.8, 0.6), 1.7)
	for l: Array in paths:  # đá lát dẫn hướng
		for i in range(1, l.size() - 1, 2):
			put("env_stepping_stone", v3(l[i]) + Vector3(rng.randf_range(-0.4, 0.4), 0, rng.randf_range(-0.4, 0.4)), rng.randf_range(-0.4, 0.4), 0.8)
	border(half, [Vector3(0, 0, -half - 2.0), Vector3(0, 0, half + 2.0)])
	scatter(["env_boulder_moss"], 7, half - 3, 1.6, 1.0, 3.2, 0.8, 1.15)
	scatter(["env_tree_canopy_a", "env_tree_canopy_b", "env_tree_fern"], 34, half - 2, 1.9, 0.45, 3.0, 0.85, 1.1, true)
	scatter(["env_hollow_log"], 4, half - 4, 1.8, 0.75, 3.0, 0.9, 1.0)
	scatter(["env_rock_wall"], 4, half - 4, 2.0, 1.0, 3.2, 0.8, 0.95)
	scatter(["env_bush_berries", "env_fern_cluster", "env_fern_cluster"], 34, half - 1, 0.9, 0.0, 2.6, 0.75, 1.1)
	scatter(["env_rock_small"], 18, half - 1, 0.6, 0.0, 2.3, 0.6, 1.0)
	grass(half - 0.5, 520)

# ---------------- Sân boss ----------------
func arena() -> void:
	rng.seed = 777; var r := float(Data.areas.forest.boss_arena_seed_diameter_m) * 0.5
	paths = [[[0, r + 6], [0, r - 2]], [[0, -r - 6], [0, -r + 2]]]
	ground(34.0, [Vector3(0, 0, r - 1.2)], 1.8)
	var n := 26
	for i in n:
		var a := TAU * i / n; var d := Vector3(sin(a), 0, cos(a)); var p := d * (r + 0.9)
		var gate := absf(d.z) > 0.985
		if not gate:
			put(["env_boulder_moss", "env_rock_wall", "env_rock_wall"][i % 3], p, a + PI, 1.15)
		wall(p, Vector3(3.8, 3, 1.4), a)
		if i % 4 == 2:
			put("env_brazier", d * (r - 1.0), a, 0.9, 0.5)
		if not gate:
			for k in 2:
				put(["env_tree_canopy_a", "env_tree_canopy_b", "env_tree_fern"][rng.randi() % 3], d.rotated(Vector3.UP, rng.randf_range(-0.1, 0.1)) * (r + 4.0 + k * 3.6), rng.randf() * TAU, rng.randf_range(0.95, 1.25), 0.0, true, true)
	put("env_boss_gate", Vector3(0, 0, r + 1.0), PI, 1.0, 0.0, true, true)
	put("env_gate_keystone", Vector3(0, 0, -r - 1.0), 0, 1.0, 0.0, true, true)
	w.add_gate(Vector3(0, 0, -r + 0.6), "village")
	for i in 8:
		var a := TAU * i / 8 + 0.4; put("env_rock_small", Vector3(sin(a), 0, cos(a)) * (r - 1.6), a, 0.7)
	put("env_stepping_stone", Vector3.ZERO, 0, 1.6)
	keep(Vector3.ZERO, r - 1.0); grass(26.0, 200)

# ---------------- Làng ----------------
func village() -> void:
	rng.seed = 4242; var r := 13.0
	paths = [[[0, 13], [0, 8], [0, 1], [-5, -3.5]], [[0, 1], [6, -2]], [[0, 1], [0, -6]], [[0, 5], [-6.5, 5.5]], [[0, 5], [6.5, 6]]]
	ground(32.0, [Vector3(0, 0, 3.4)], 1.4)
	for q: Array in [[Vector3(0, 0, -7.6), "env_chief_tent", 0.0, 1.0, 2.5], [Vector3(-6.6, 0, -4.4), "env_craft_station", 0.55, 1.0, 1.1], [Vector3(7.4, 0, -3.0), "env_pet_pen", -0.5, 1.0, 1.9], [Vector3(-8.0, 0, 4.6), "env_storage_hut", 0.9, 1.0, 1.7]]:
		var n := put(q[1], q[0], q[2], q[3], q[4])
		if q[1] == "env_craft_station":
			w.add_spot("bench", n, 3.8)
	put("env_welcome_sign", Vector3(0, 0, 10.6), PI, 1.0, 0.0, true, true)
	for s: float in [-1.0, 1.0]:
		wall(Vector3(s * 1.75, 0, 10.6), Vector3(1.4, 3, 1.2), 0); put("env_brazier", Vector3(s * 2.6, 0, 7.6), 0, 0.8, 0.45)
	w.add_gate(Vector3(0, 0, 12.6), "forest")
	put("env_brazier", Vector3(0, 0, 0.6), 0, 1.15, 0.6)
	var npc: Node3D = Data.model("creatures", "npc_chief_guide").instantiate(); root.add_child(npc); npc.position = Vector3(2.0, 0, -3.6); npc.rotation.y = -0.1
	Toon.apply(npc); var ap := Toon.anim(npc); Toon.loops(ap, ["idle", "talk"]); ap.play("idle"); wall(npc.position, Vector3(0.8, 2, 0), 0); keep(npc.position, 1.6); w.add_spot("npc", npc, 2.6)
	put("env_wood_pile", Vector3(-4.6, 0, 7.4), 0.4, 0.8, 0.6); put("env_checkpoint", Vector3(4.2, 0, 3.4), -0.5, 0.9, 0.55)
	w.add_spot("checkpoint", w.last_put, 2.4)
	var nf := 22
	for i in nf:
		var a := TAU * i / nf; var d := Vector3(sin(a), 0, cos(a)); var p := d * r
		if d.z < 0.94:
			put("env_fence", p, a, 1.45); wall(p, Vector3(4.0, 1.5, 0.5), a)
		else:
			wall(p + d * 1.2, Vector3(3.8, 2, 0.5), a)
	for i in 30:
		var a := TAU * i / 30; var d := Vector3(sin(a), 0, cos(a))
		if d.z > 0.965:
			continue
		put(["env_tree_canopy_a", "env_tree_canopy_b", "env_tree_fern"][rng.randi() % 3], d * rng.randf_range(16.0, 21.0), rng.randf() * TAU, rng.randf_range(0.9, 1.15), 0.0, true, true)
	scatter(["env_bush_berries", "env_fern_cluster"], 10, 11.0, 0.9, 0.0, 2.0, 0.7, 0.9); grass(24.0, 260)
