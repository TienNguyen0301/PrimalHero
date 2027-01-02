class_name TurtleZones
extends ZoneBuilder
## Dựng hai vùng của chế độ Lưng Rùa: rừng săn mỗi ngày một khác (seed, lối, đồ lấy từ turtle.json) và mặt lưng rùa.
const TREES := ["env_tree_canopy_a", "env_tree_canopy_b", "env_tree_fern"]

const BLD := Color(0.53, 0.56, 0.66)  # hạ mái rơm và gỗ, bớt vàng, để nắng sáng không cháy

static func surface(parent: Node3D, mode: int, size: Vector2) -> ShaderMaterial:
	var mi := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = size; mi.mesh = pm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.position.y = 0.02 if mode == 0 else 0.0
	var m := ShaderMaterial.new(); m.shader = preload("res://assets/shaders/rua_ground.gdshader"); m.set_shader_parameter("mode", mode)
	if mode == 0:  # sân làng trầm hơn đất rừng để nhà, người và ô xây nổi lên
		for k: Array in [["g1", "#3f5736"], ["g2", "#4b663c"], ["d1", "#69543f"], ["d2", "#78624a"]]: m.set_shader_parameter(k[0], Color(k[1]))
	mi.material_override = m; parent.add_child(mi)
	return m

static func grow(level: int) -> float: return float(Data.buildings.grow[clampi(level, 1, 5) - 1])  # cấp cao thì to hơn thấy rõ
static func house(parent: Node3D, id: String, level: int, p: Vector3, yaw: float) -> Node3D:  # một công trình đúng cấp
	var b := Tribe.bld(id); var n: Node3D = Data.model("env", b.models[clampi(level, 1, 5) - 1]).instantiate(); parent.add_child(n); n.position = p; n.rotation.y = yaw; n.scale = Vector3.ONE * float(b.scale) * (1.0 if id == "fence" else grow(level)); Toon.apply(n, false, 0.8, true, BLD)
	for a: Array in b.get("add", []):  # đồ thêm theo cấp, để nâng cấp nhìn là thấy khác
		if level < int(a[0]): continue
		var o: Node3D = Data.model(a[1], a[2]).instantiate(); n.add_child(o); o.position = ZoneBuilder.v3([a[3][0], a[3][2]]); o.rotation.y = float(a[4]); o.scale = Vector3.ONE * float(a[5]) / float(b.scale); Toon.apply(o, false, 0.8, true, BLD)
		var ap := Toon.anim(o)
		if ap: Toon.loops(ap, ["idle", "Idle"]); ap.play("idle" if ap.has_animation("idle") else "Idle"); ap.seek(randf() * 1.5)
	return n

# ---------------- rừng săn ----------------
const FLAT := ["env_boulder_moss", "env_crystal_rock", "env_rock_wall", "env_rock_small", "env_hollow_log", "env_monolith", "env_tree_canopy_a", "env_tree_canopy_b", "env_tree_fern"]
var _wild: bool = false
var dull: Color = Color.WHITE  # đất săn dựng cảnh: đồ nền trầm hẳn để cây, mỏ lấy được nổi lên
func _tone(id: String) -> Color:  # cây đá chỉ để ngắm thì trầm xuống, nhường mắt cho thứ khai thác được
	var c := super(id)
	if _wild and id in FLAT: return c * (Color(0.80, 0.82, 0.86) if id.contains("tree") else Color(0.66, 0.67, 0.72)) * dull
	return c * dull if _wild and (id.contains("fern") or id.contains("grass")) else c
func put(id: String, p: Vector3, yaw: float = 0.0, sc: float = 1.0, col: float = 0.0, shadow: bool = true, fade: bool = false) -> Node3D:
	var n := super(id, p, yaw, sc, col, shadow, fade)
	if _wild and id in FLAT:
		for q in Toon.meshes(n): (q.get_surface_override_material(0) as ShaderMaterial).set_shader_parameter("glow_k", 0.18)  # vết sáng trên đá thường dễ tưởng là quặng
	return n
static func theme(k: String) -> Dictionary:  # màu đất, nắng của vùng; bản mới nâng sáng các vùng quá tối (hang, tro, dung nham) để thấy rõ người và quái
	var t: Dictionary = Data.turtle.themes.get(k, {})
	if not (B4x.cal() and B4x.on("story")) or not t.has("g1") or Color(t.g1).get_luminance() > 0.29: return t
	var o := t.duplicate(); var l := clampf((0.31 - Color(t.g1).get_luminance()) * 1.1, 0.05, 0.15)
	for c: String in ["g1", "g2", "d1", "d2"]: if t.has(c): o[c] = "#" + Color(t[c]).lightened(l).to_html(false)
	if t.has("energy"): o["energy"] = float(t.energy) + 0.12; o["amb_e"] = float(t.amb_e) + 0.16
	return o
func hunt(day: Dictionary) -> void:
	_wild = true
	rng.seed = int(day.seed); var lane := float(day.get("lane_x", Data.turtle.lane_x)); paths = [[[lane - 3, 62], [lane - 3, -62]], [[lane, 62], [lane, -62]], [[lane + 3, 62], [lane + 3, -62]]]
	for l: Array in day.paths: paths.append(l)
	th = theme(String(day.get("theme", "forest")))
	for k: String in ["g1", "g2", "d1", "d2"]:
		if th.has(k): tone[k] = Color(th[k])
	for k: String in ["leaf", "rock"]:
		if th.has(k): tone[k] = Color(th[k][0], th[k][1], th[k][2])
	var ter: Terrain = Terrain.new() if day.has("blocks") and B4x.on("terrain") else null
	var canh: CanhNgay1 = null  # đất săn có dựng cảnh riêng (ngày 1): mặt đất, lối, mốc, đồ trang trí do canh_*.gd lo
	if ter and day.has("canh"): canh = CanhNgay1.new(); canh.prepare(w as TurtleWorld, self, day.canh)
	if ter and day.has("san"): canh = CanhSan.new(); canh.prepare(w as TurtleWorld, self, day)
	if ter: ter.reserve(self, day.blocks)  # chừa chỗ cho vách, suối trước khi rải mỏ, bụi, cỏ
	var blobs: Array = []
	for c: Dictionary in day.clusters:
		blobs.append(Vector3(c.center[0], c.center[1], float(c.radius) * 0.75)); keep(v3(c.center), float(c.radius) + 0.8)
	cave = th.get("kit", "") == "cave"
	for q: Array in day.nodes: keep(Vector3(q[1], 0, q[2]), 1.6)
	for k: String in ["cage", "heart", "chest", "nest", "trader", "ruin"]:
		if day.has(k): keep(v3(day[k]), 4.4 if k == "ruin" else (3.0 if k == "trader" else 2.4)); blobs.append(Vector3(day[k][0], day[k][1], 2.2))
	var pl := HuntPoi.plan(day, Tribe.day(), String(Tribe.d().route))  # công tắc tắt thì rỗng: bản đồ y như cũ
	if not pl.is_empty():
		keep(v3(pl.pos), 2.5)  # chừa chỗ cho mục tiêu (lồng, mỏ mạch, rương, đầu đàn) và dấu chân, mỏ nhỏ rải thêm không mọc đè lên
		for q: Array in pl.get("steps", []): keep(v3(q), 1.0)
	if canh: canh.ground()
	else: ground(62.0, blobs)
	if th.get("river", false) and not day.has("blocks"): _river(day)
	if ter: ter.build(w as TurtleWorld, self, day.blocks); (w as TurtleWorld).terrain = ter
	_ns = day.nodes + _more(day)
	for i in _ns.size():
		var q: Array = _ns[i]; var small := float(q[3]) <= 3.0; var n := Harvest.make(self, q[0], Vector3(q[1], 0, q[2]), rng.randf() * TAU, (rng.randf_range(0.62, 0.80) if small else 0.72 + 0.02 * float(q[3])) if q[0] == "wood" else (rng.randf_range(0.92, 1.06) if small else 1.02 + 0.03 * float(q[3])), 0.45 if q[0] == "wood" else (0.66 if small else 0.88), cave)
		var lk: Array = th.get("leaf" if q[0] == "wood" else "rock", [0.80, 1.0, 0.74] if q[0] == "wood" else [1, 1, 1]); n.tint = Color.WHITE.lerp(Color(lk[0], lk[1], lk[2]), 0.65 if q[0] == "wood" else 0.25)
		(w as TurtleWorld).add_node(q[0], n, Tribe.node_n(day, q[0], float(q[3])) if i < day.nodes.size() else Tribe.few_n(day, q[0], float(q[3])))
	_work()
	if canh: canh.build(); return
	if cave: _cave(day); return
	if th.get("kit", "") == "fire": _fire(day); return
	_hedge(["env_bush_berries", "env_fern_cluster", "env_bush_berries"], 2.3, 1.35, 1.9, 0.0)
	_strew(["env_bush_berries", "env_fern_cluster", "env_fern_cluster"], 10, 0.75, 1.1)
	grass(30, int(th.get("grass", 520)) / 2)

## Rừng săn gọn (28/12/2026): cây và đá nào thấy trong vùng cũng chặt, đập được; không còn cây đá trang trí. Bụi, cỏ và viền vẽ gộp cho nhẹ máy.
var _ns: Array = []  # mọi mỏ của ngày: [loại, x, z, số món]
func _more(day: Dictionary) -> Array:  # cây nhỏ, đá nhỏ rải thêm: mỗi chỗ vài món, đỡ phải chạy xa. Ngày chưa có đá thì chỉ thêm cây
	var R: Dictionary = Data.turtle.more; var o: Array = []; var t := 0; var rocky: bool = day.nodes.any(func(q: Array) -> bool: return q[0] == "stone"); var wood := float(th.get("trees", 34)) / (float(th.get("trees", 34)) + float(th.get("rocks", 8)))
	var nw := 0  # số cây trong 24 mỏ nhỏ: chia đúng như khi rải ngẫu nhiên, rặng chắn chỉ đổi chỗ đứng
	var total := int(day.get("more", R.n))
	for i in total: nw += int(not rocky or float(i + 0.5) / float(total) < clampf(wood, 0.35, 0.65))
	var ns := total - nw
	for r: Array in day.get("ridges", []):  # rặng cây, dãy đá chắn đường: chặt để mở lối hoặc đi vòng
		for q: Array in r[1]:
			var k: String = r[0] if (nw if r[0] == "wood" else ns) > 0 else ("wood" if nw > 0 else "stone")
			if o.size() >= total or not is_free(q[0], q[1], 0.0): continue
			o.append([k, q[0], q[1], rng.randi_range(int(R.amount[0]), int(R.amount[1]))]); nw -= int(k == "wood"); ns -= int(k == "stone")
	for q: Array in o: keep(Vector3(q[1], 0, q[2]), 0.6)
	while o.size() < total and t < 900:
		t += 1; var x := rng.randf_range(-27, 27); var z := rng.randf_range(-27, 27)
		if path_dist(x, z) < 2.4 or path_dist(x, z) > 9.0 or not is_free(x, z, float(R.gap)): continue
		var k := "wood" if nw > 0 else "stone"; nw -= int(k == "wood"); o.append([k, x, z, rng.randi_range(int(R.amount[0]), int(R.amount[1]))]); keep(Vector3(x, 0, z), 0.6)
	return o

func mass(id: String, l: Array, shadow: bool = false) -> void:  # nhiều bản của một model vẽ chung một lần, chia ô 24 m để máy quay cắt bớt phần ngoài khung
	var src: Node3D = Data.model("env", id).instantiate(); Toon.apply(src, false, 0.8, shadow, _tone(id)); var cells: Dictionary = {}
	for x: Transform3D in l:
		var k := Vector2i(floori(x.origin.x / 24.0), floori(x.origin.z / 24.0))
		if not cells.has(k): cells[k] = []
		cells[k].append(x)
	for q in Toon.meshes(src):
		var own := q.transform; var up := q.get_parent()
		while up != src and up is Node3D: own = (up as Node3D).transform * own; up = up.get_parent()
		if q == src: own = Transform3D.IDENTITY
		for k: Vector2i in cells:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q.mesh; mm.instance_count = cells[k].size()
			for i in cells[k].size(): mm.set_instance_transform(i, cells[k][i] * own)
			var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = q.get_surface_override_material(0); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(o)
	src.free()
func _all(ids: Array, at: Array, a: float, b: float, col: float = 0.0) -> void:  # col > 0: mỗi vật có khối chặn bán kính col × cỡ của nó
	var by: Dictionary = {}
	for p: Vector3 in at:
		var id: String = ids[rng.randi() % ids.size()]
		if not by.has(id): by[id] = []
		var yaw := rng.randf() * TAU; var sc := rng.randf_range(a, b); by[id].append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * sc), p))
		if col > 0.0: wall(p, Vector3(col * sc * 2.0, 2.5, 0), 0.0)
	for id: String in by: mass(id, by[id])
func _hedge(ids: Array, step: float, a: float, b: float, y: float) -> void:  # viền quanh vùng săn, chừa phía đường rùa đi
	var at: Array = []
	for l: Array in [[-32, -32, -32, 32], [-32, -32, 48, -32], [-32, 32, 26, 32], [26.5, 32, 26.5, 52], [48, -32, 48, 52]]:
		var p := Vector3(l[0], y, l[1]); var q := Vector3(l[2], y, l[3]); var n := int(p.distance_to(q) / step)
		for i in n: at.append(p.lerp(q, (i + 0.5) / n) + Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6)))
	_all(ids, at, a, b); _walls()
const BUI := 0.6  # bán kính chặn của bụi ở cỡ 1: hero đi sát mép lá, không lọt vào trong
func _strew(ids: Array, count: int, a: float, b: float) -> void:  # vài bụi quanh rìa: to ngang hero nên phải chặn như cây, đi xuyên thì hero lọt thỏm bên trong
	var at: Array = []; var t := 0
	while at.size() < count and t < count * 30:
		t += 1; var x := rng.randf_range(-28, 28); var z := rng.randf_range(-28, 28)
		if path_dist(x, z) < 2.6 or not is_free(x, z, 0.9): continue
		at.append(Vector3(x, 0, z)); keep(Vector3(x, 0, z), 0.8)
	_all(ids, at, a, b, BUI); root.set_meta("bui", at)

var th: Dictionary = {}
var cave: bool = false
var _lit: Array[Vector3] = []  # chỗ có pha lê sáng: x, z, bán kính quầng

func _work() -> void:  # cây và mỏ nhỏ dọc đường rùa đi, để dân làng khai thác
	var jobs := Tribe.crew()
	if jobs.is_empty(): return
	for i in 8:
		var job: String = jobs[i % jobs.size()]; var p := Vector3(float(Data.turtle.work.x[i % 2]) + 0.4, 0, 32.0 - float(Data.turtle.work.gap) * i)
		if path_dist(p.x, p.z) < 1.0 or not is_free(p.x, p.z, 0.5): continue
		var n := Harvest.make(self, "wood" if job == "lumber" else "stone", p, rng.randf() * TAU, 0.70 if job == "lumber" else 0.85, 0.45 if job == "lumber" else 0.66, cave); keep(p, 1.4); (w as TurtleWorld).work.append({"job": job, "p": p, "n": n, "who": null})

func _cave(day: Dictionary) -> void:  # hang tối: mỏ đá và cây trong hang tự sáng, soi lối đi
	for q: Array in _ns: _lit.append(Vector3(q[1], q[2], 4.0 if q[0] == "stone" else 2.8))
	for k: String in ["cage", "heart", "chest", "nest"]:
		if day.has(k): _lit.append(Vector3(day[k][0], day[k][1], 4.6))
	var ent := v3(day.paths[0][1]); var out := v3(day.paths[0][0]) - ent; put("env_crystal_arch", ent, atan2(out.x, out.z), 1.25, 0.0, true, true); _lit.append(Vector3(ent.x, ent.z, 5.0))
	_hedge(["env_rock_wall", "env_rock_wall", "env_monolith", "env_quartz"], 3.3, 1.35, 1.8, -0.2); _glow()

func _fire(day: Dictionary) -> void:  # vùng nóng: vách bazan và dung nham quanh rìa, vệt than hồng trên nền
	_hedge(["env_lava_wall", "env_basalt_spire", "env_basalt_spire"], 3.8, 1.1, 1.6, -0.1); _strew(["env_ember_fern"], 8, 0.75, 1.1)
	for i in (12 if th.get("hot", false) else 7): _lit.append(Vector3(rng.randf_range(-26, 26), rng.randf_range(-26, 26), rng.randf_range(2.0, 4.0)))
	for k: String in ["cage", "heart", "chest"]:
		if day.has(k): _lit.append(Vector3(day[k][0], day[k][1], 4.0))
	_glow()
	if int(th.grass) > 0: grass(30, int(th.grass) / 2)
func _glow() -> void:  # quầng sáng trên nền quanh pha lê, vẽ chung một lần cho nhẹ
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var pm := PlaneMesh.new(); pm.size = Vector2(2, 2); mm.mesh = pm; mm.instance_count = _lit.size()
	for i in _lit.size(): mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * _lit[i].z), Vector3(_lit[i].x, 0.045 + (i % 5) * 0.002, _lit[i].y)))
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; var m := ShaderMaterial.new(); m.shader = _glow_sh(); m.set_shader_parameter("c", Color(th.get("glow", "#ff7a2a"))); o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(o)
static var _gsh: Shader
static func _glow_sh() -> Shader:
	if _gsh == null: _gsh = Shader.new(); _gsh.code = GLOW
	return _gsh
const GLOW := """shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 c : source_color;
void fragment() { float d = length(UV - 0.5) * 2.0; float a = pow(max(0.0, 1.0 - d), 1.7); ALBEDO = c.rgb; ALPHA = a * 0.55; }"""

func _river(day: Dictionary) -> void:  # suối cạn, lội qua được; chỉ dọn cây khỏi lòng suối
	var s := -1.0 if day.get("flip", false) else 1.0; var c := Curve3D.new(); var src: Array = Data.turtle.river
	for i in src.size():
		var a := Vector3(src[maxi(0, i - 1)][0], 0, src[maxi(0, i - 1)][1] * s); var b := Vector3(src[mini(src.size() - 1, i + 1)][0], 0, src[mini(src.size() - 1, i + 1)][1] * s); var t := (b - a) * 0.17
		c.add_point(Vector3(src[i][0], 0, src[i][1] * s), -t, t)
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var len_ := c.get_baked_length(); var n := int(len_ / 0.8)
	for i in n + 1:
		var d := len_ * i / n; var p := c.sample_baked(d); var q := c.sample_baked(minf(len_, d + 0.3)) - c.sample_baked(maxf(0.0, d - 0.3)); var side := Vector3(-q.z, 0, q.x).normalized() * 2.0
		st.set_uv(Vector2(0, d)); st.add_vertex(p - side + Vector3.UP * 0.025); st.set_uv(Vector2(1, d)); st.add_vertex(p + side + Vector3.UP * 0.025)
		if i % 2 == 0: keep(p, 1.5)
	var o := MeshInstance3D.new(); o.mesh = st.commit(); var m := ShaderMaterial.new(); m.shader = load("res://assets/shaders/rua_river.gdshader"); o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(o)

func _walls() -> void:
	wall(Vector3(-31, 0, 4), Vector3(2, 3, 76), 0); wall(Vector3(47, 0, 4), Vector3(2, 3, 100), 0); wall(Vector3(8, 0, -31), Vector3(80, 3, 2), 0)
	if Story.side.is_empty(): wall(Vector3(-2, 0, 31), Vector3(60, 3, 2), 0); wall(Vector3(26.5, 0, 42), Vector3(3, 3, 24), 0); wall(Vector3(37, 0, 47), Vector3(24, 3, 2), 0)

# ---------------- lưng rùa ----------------
func back() -> void:
	tone["rock"] = Color(0.74, 0.76, 0.80); tone["leaf"] = Color(0.80, 0.82, 0.78);  # rêu, đá, đồ gỗ quanh làng bớt gắt
	rng.seed = 99; tone["bld"] = BLD; var k := Tribe.wide(); var big := k > 1.0
	var tent := put("env_chief_tent", Vector3(0, 0, -7.6 if big else -5.4), 0.0, 0.85, 1.95); (w as TurtleWorld).set_tent(tent)
	put("env_brazier", Vector3(0, 0, -1.3), 0.0, 1.0, 0.55); (w as TurtleWorld).hearth = w.last_put; (w as TurtleWorld).add_fire(Vector3(0, 1.3, -1.3), 7.5)
	(w as TurtleWorld).bell_l = Vector3(2.3, 0, -3.4) if big else Vector3(2.7, 0, -4.0); put("env_bell", (w as TurtleWorld).bell_l, -0.4, 0.62, 0.7); (w as TurtleWorld).bell = w.last_put
	var npc: Node3D = Data.model("creatures", "npc_chief_guide").instantiate(); root.add_child(npc); npc.position = Vector3(-2.3, 0, -3.3) if big else Vector3(-2.5, 0, -3.7); npc.rotation.y = 0.35; Toon.calm(Toon.apply(npc, true)); var ap := Toon.anim(npc); Toon.loops(ap, ["idle", "talk"]); ap.play("idle"); wall(npc.position, Vector3(0.8, 2, 0), 0)
	for q: Array in [[-6.1, -6.2, 0.95], [6.1, -6.2, 0.95], [-5.95, 6.7, 0.85], [5.95, 6.7, 0.85], [-2.7, -9.5, 1.1], [2.7, -9.5, 1.1], [-4.6, -8.7, 1.1], [4.6, -8.7, 1.1]] if big else [[-5.25, -1.9, 0.95], [5.25, -1.9, 0.95], [-5.2, 3.1, 0.9], [4.9, -3.7, 1.0], [-4.9, -3.7, 1.0], [4.0, -5.6, 1.2], [-4.0, -5.6, 1.2], [2.7, -7.3, 0.9], [-2.7, -7.3, 0.9]]:  # lấp khe giữa nhà và mép mai, không cho kẹt
		put("env_boulder_moss", Vector3(q[0], 0, q[1]), rng.randf() * TAU, 0.52 * q[2], q[2])
	var n := 40
	for i in n:  # tường vô hình quanh mép mai
		var a := TAU * i / n; var p := Vector3(cos(a) * 6.55, 0, sin(a) * 9.35) * k; var t := Vector3(-sin(a) * 6.55, 0, cos(a) * 9.35) * k
		wall(p, Vector3(t.length() * TAU / n + 0.25, 3, 0.5), atan2(-t.z, t.x))
	for s: float in [-1.0, 1.0]:
		put("env_brazier", Vector3(s * 1.9, 0, 8.3 * k), 0.0, 0.5)
	for i in 9:
		var a := rng.randf_range(PI * 1.08, PI * 1.92); put(["env_fern_cluster", "env_bush_berries", "env_grass_tuft"][i % 3], Vector3(cos(a) * 5.7, 0, sin(a) * 8.4) * k, rng.randf() * TAU, 0.5)

func beast(d: Dictionary) -> void:  # làng trên cự thú khác: sàn, viền đá có sẵn trên model, chỉ đặt đồ của làng
	tone["rock"] = Color(0.74, 0.76, 0.80); tone["leaf"] = Color(0.80, 0.82, 0.78); rng.seed = 99; tone["bld"] = BLD; var t := w as TurtleWorld; var f := ZoneBuilder.v3(d.fire)
	t.set_tent(put("env_chief_tent", ZoneBuilder.v3(d.tent), 0.0, 0.85, 1.95)); put("env_brazier", f, 0.0, 1.0, 0.55); t.hearth = w.last_put; t.add_fire(f + Vector3(0, 1.3, 0), 7.5)
	t.bell_l = ZoneBuilder.v3(d.bell); put("env_bell", t.bell_l, -0.4, 0.62, 0.7); t.bell = w.last_put
	var npc: Node3D = Data.model("creatures", "npc_chief_guide").instantiate(); root.add_child(npc); npc.position = ZoneBuilder.v3(d.npc); npc.rotation.y = 0.35; Toon.calm(Toon.apply(npc, true)); var ap := Toon.anim(npc); Toon.loops(ap, ["idle", "talk"]); ap.play("idle"); wall(npc.position, Vector3(0.8, 2, 0), 0)
	var e := Beast.ring(d, 56)
	for i in e.size():  # tường vô hình quanh mép sàn
		var a := e[i]; var b := e[(i + 1) % e.size()]; var m := (a + b) * 0.5; wall(Vector3(m.x, 0, m.y), Vector3(a.distance_to(b) + 0.3, 3, 0.5), atan2(-(b.y - a.y), b.x - a.x))
	for s: float in [-1.0, 1.0]: put("env_brazier", ZoneBuilder.v3(d.exit) + Vector3(s * 1.7, 0, 0.0), 0.0, 0.5)
	for q: Array in d.fill: put("env_boulder_moss", Vector3(q[0], 0, q[1]), rng.randf() * TAU, 0.52 * float(q[2]), float(q[2]))  # lấp khe giữa nhà và mép, quái không chui vào kẹt
	for q: Array in d.deco:  # tầng trên: chỉ để ngắm
		var o: Node3D = Data.model("env", q[0]).instantiate(); root.add_child(o); o.position = Vector3(q[1], q[2], q[3]); o.scale = Vector3.ONE * float(q[4]); Toon.apply(o, false, 0.8)
