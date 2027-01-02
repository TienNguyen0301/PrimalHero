class_name Guide
extends Node3D
## Dẫn đường: mũi tên quanh chân hero chỉ lối đi (tìm đường vòng vật cản) kèm số mét, và dấu nảy trên mục tiêu.
const CELL := 0.5
const NEAR := 3.2  # gần hơn chừng này thì chỉ cần dấu trên mục tiêu
var world: World
var half: float = 33.0  # nửa cạnh lưới tìm đường và tâm lưới
var org: Vector3 = Vector3.ZERO
var goal: Dictionary = {}  # p: vị trí, text: câu trên bảng nhiệm vụ (nếu khác nhiệm vụ), e: quái đang chỉ
var dist: float = 0.0
var next: Vector3  # điểm sắp tới trên đường đi
var lane: PackedVector3Array  # đường đã kéo thẳng: chỉ còn các góc phải vòng và đích ở cuối. Mũi tên và vệt sáng đi theo đường này
const LOOK := 2.6  # mũi tên ngắm điểm cách hero chừng này mét dọc theo đường: qua góc thì xoay dần, không giật
var _grid := AStarGrid2D.new()
var _t: float = 0.0
var _yaw: float = PI
var _arrow: Node3D
var _mark: Node3D
var _ring: MeshInstance3D
var _lab: Label3D
var _me: Node3D  # dấu xanh trên đầu hero khi bị boss che
var _mats: Array[StandardMaterial3D] = []

func _ready() -> void:
	_arrow = Node3D.new(); add_child(_arrow); var pts := PackedVector2Array([Vector2(0, 0.62), Vector2(0.50, 0.02), Vector2(0.20, 0.02), Vector2(0.20, -0.42), Vector2(-0.20, -0.42), Vector2(-0.20, 0.02), Vector2(-0.50, 0.02)])
	_flat(_arrow, pts, 0.10, Color("#2a1d10"), 0.0, 3); _flat(_arrow, pts, 0.0, Color("#ffc94d"), 0.01, 4)
	_mark = Node3D.new(); add_child(_mark); var m := Node3D.new(); m.rotation_degrees.x = 90.0 - World.CAM_PITCH; _mark.add_child(m); _flat(m, pts, 0.10, Color("#2a1d10"), 0.0, 5); _flat(m, pts, 0.0, Color("#ffc94d"), 0.01, 6)
	_me = Node3D.new(); add_child(_me); var k := Node3D.new(); k.rotation_degrees.x = 90.0 - World.ARENA_PITCH; k.scale = Vector3.ONE * 0.7; _me.add_child(k); _flat(k, pts, 0.10, Color("#0d2a27"), 0.0, 5); _flat(k, pts, 0.0, Color("#37d0c2"), 0.01, 6)
	if FxMark.on(): _ring = FxMark.make(FxMark.TOI, Color("#ffc94d")); add_child(_ring)
	else: _ring = MeshInstance3D.new(); var tm := TorusMesh.new(); tm.inner_radius = 0.92; tm.outer_radius = 1.08; tm.rings = 32; tm.ring_segments = 4; _ring.mesh = tm; _ring.scale.y = 0.2; _ring.material_override = _mat(Color("#ffc94d"), 2); _ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_ring)
	_lab = Label3D.new(); _lab.font = UiKit.bold; _lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED; _lab.no_depth_test = true; _lab.pixel_size = 0.0075; _lab.font_size = 52; _lab.outline_size = 16; _lab.modulate = Color("#fff0c8"); _lab.outline_modulate = Color("#202B29"); _lab.render_priority = 8; _lab.outline_render_priority = 7; add_child(_lab)

func ring_tint(c: Color) -> void:
	if _ring is FxMark: (_ring as FxMark).tint(c)
	else: (_ring.material_override as StandardMaterial3D).albedo_color = c

func _mat(c: Color, pr: int) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.no_depth_test = true; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.render_priority = pr; m.disable_fog = true; _mats.append(m)
	return m

func _flat(p: Node3D, pts: PackedVector2Array, grow: float, c: Color, y: float, pr: int) -> void:  # hình phẳng trên mặt đất, mũi hướng +Z
	var q := pts if grow == 0.0 else Geometry2D.offset_polygon(pts, grow, Geometry2D.JOIN_ROUND)[0]; var v := PackedVector3Array()
	for a in q:
		v.append(Vector3(a.x, y, a.y))
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = Geometry2D.triangulate_polygon(q); var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	var o := MeshInstance3D.new(); o.mesh = am; o.material_override = _mat(c, pr); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; p.add_child(o)

# ---------------- tìm đường ----------------
func build() -> void:
	var n := int(half * 2 / CELL); _grid.region = Rect2i(0, 0, n, n); _grid.cell_size = Vector2.ONE; _grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; _grid.update(); _grid.fill_solid_region(_grid.region, false); goal = {}; _t = 0.0; lane = PackedVector3Array()
	for s: Array in world.solids: _block(s)

func open(p: Vector3, r: float = 1.6) -> void:  # một vật cản vừa biến mất: chỉ tính lại mấy ô quanh đó, khỏi dựng lại cả bản đồ
	var a := _cell(p - Vector3(r, 0, r)); var b := _cell(p + Vector3(r, 0, r)); _grid.fill_solid_region(Rect2i(a, b - a + Vector2i.ONE), false); _t = 0.0
	for s: Array in world.solids:
		if Vector2(s[0].x - p.x, s[0].z - p.z).length() < r * 1.5 + Vector2(s[1].x, s[1].z).length() * 0.5 + 1.0: _block(s)

func _block(s: Array) -> void:
	var r: float = (s[1].x * 0.5 if s[1].z == 0.0 else Vector2(s[1].x, s[1].z).length() * 0.5) + 0.5; var a := _cell(s[0] - Vector3(r, 0, r)); var b := _cell(s[0] + Vector3(r, 0, r))
	for i in range(a.x, b.x + 1):
		for j in range(a.y, b.y + 1):
			var d := _pos(Vector2i(i, j)) - (s[0] as Vector3); d.y = 0
			if s[1].z == 0.0:
				if d.length() < s[1].x * 0.5 + 0.45: _grid.set_point_solid(Vector2i(i, j))
			else:
				d = d.rotated(Vector3.UP, -float(s[2]))
				if absf(d.x) < s[1].x * 0.5 + 0.42 and absf(d.z) < s[1].z * 0.5 + 0.42: _grid.set_point_solid(Vector2i(i, j))

func _cell(p: Vector3) -> Vector2i:
	var n := int(half * 2 / CELL) - 1; p -= org; return Vector2i(clampi(int((p.x + half) / CELL), 0, n), clampi(int((p.z + half) / CELL), 0, n))
func _pos(c: Vector2i) -> Vector3: return Vector3((c.x + 0.5) * CELL - half, 0, (c.y + 0.5) * CELL - half) + org

func _frees(c: Vector2i) -> Array:  # ô trống quanh c, gần trước; ô đi thẳng tới được xếp trên ô bên kia bức tường
	if _grid.is_in_boundsv(c) and not _grid.is_point_solid(c):
		return [c]
	var o: Array = []
	for i in range(-4, 5):
		for j in range(-4, 5):
			var q := c + Vector2i(i, j)
			if _grid.is_in_boundsv(q) and not _grid.is_point_solid(q):
				o.append([i * i + j * j, q])
	o.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var near: Array = []; var far: Array = []
	for k in mini(14, o.size()):
		(near if world.clear_line(_pos(c), _pos(o[k][1])) else far).append(o[k][1])
	return near + far

func path(a: Vector3, b: Vector3) -> PackedVector3Array:
	var o := PackedVector3Array(); var fa := _frees(_cell(a)); var fb := _frees(_cell(b))
	for i in mini(3, fa.size()):  # ô gần nhất có thể là hốc kín, khi đó thử ô kế tiếp
		for c0: Vector2i in fb:
			var ids := _grid.get_id_path(c0, fa[i])  # tìm ngược từ đích: hốc kín thì dừng ngay, không quét cả bản đồ
			if not ids.is_empty():
				ids.reverse()
				for c in ids:
					o.append(_pos(c))
				return o
	return o

func ahead(p: Vector3, r: PackedVector3Array) -> Vector3:  # điểm xa nhất (tối đa 6 ô) còn đi thẳng tới được, không chỉ xuyên góc vật cản
	for k in range(mini(6, r.size() - 1), 1, -1):
		var free := true; var n := ceili(p.distance_to(r[k]) / (CELL * 0.5))
		for i in range(2, n):
			free = free and not _grid.is_point_solid(_cell(p.lerp(r[k], float(i) / n)))
		if free: return r[k]
	return r[1]

func _clear(a: Vector3, b: Vector3) -> bool:  # chạy thẳng từ a tới b được không
	var n := ceili(a.distance_to(b) / (CELL * 0.5))
	for i in range(2, n):
		if _grid.is_point_solid(_cell(a.lerp(b, float(i) / n))): return false
	return true

func way_to(a: Vector3, b: Vector3) -> PackedVector3Array: return path(a, b)

## Kéo thẳng đường lưới. Đường lưới chỉ có tám hướng, ngắm theo nó thì mũi tên lệch tới 45 độ và đổi hướng liên tục trên đất trống.
func pull(p: Vector3, r: PackedVector3Array, goto: Vector3) -> PackedVector3Array:
	var o := PackedVector3Array(); p.y = 0.0; goto.y = 0.0
	if r.size() <= 2: return PackedVector3Array([goto])
	var q := r.duplicate(); q.append(goto); var a := p; var i := 0; var last := q.size() - 1
	while i < last and o.size() < 10:
		var best := last if _clear(a, q[last]) else -1
		if best < 0:
			best = i + 1; var miss := 0; var k := i + 2
			while k < last and miss < 7:
				if _clear(a, q[k]): best = k; miss = 0
				else: miss += 1
				k += 1 if k - i < 12 else 3
		o.append(q[best]); a = q[best]; i = best
	return o

static func lane_len(p: Vector3, l: PackedVector3Array) -> float:
	var s := 0.0; var a := Vector3(p.x, 0, p.z)
	for q in l: s += a.distance_to(q); a = q
	return s

static func along(p: Vector3, l: PackedVector3Array, m: float) -> Vector3:  # điểm cách p chừng m mét dọc theo đường
	var a := Vector3(p.x, 0, p.z)
	for q in l:
		var d := a.distance_to(q)
		if d >= m: return a.lerp(q, m / d)
		m -= d; a = q
	return a

## Tính lại đường tới đích. Hai lối vòng dài gần bằng nhau thì giữ lối đang chỉ, mũi tên không nhảy qua nhảy lại.
func plan(p: Vector3, goto: Vector3, old: PackedVector3Array) -> PackedVector3Array:
	var l := pull(p, way_to(p, goto), goto)
	if old.size() > 1 and old[-1].distance_to(l[-1]) < 0.8 and lane_len(p, old) <= lane_len(p, l) + 1.0 and _clear(p, old[0]): old[-1] = l[-1]; return old
	return l

static func trim(p: Vector3, l: PackedVector3Array) -> PackedVector3Array:  # bỏ góc đã tới
	while l.size() > 1 and Vector2(l[0].x - p.x, l[0].z - p.z).length() < 0.9: l.remove_at(0)
	return l

static func turn(now: float, want: float, dt: float, fresh: bool) -> float:  # vừa hiện ra hoặc đích đổi hẳn phía: chỉ đúng ngay, không quét qua các hướng sai
	return want if fresh or absf(angle_difference(now, want)) > 1.9 else lerp_angle(now, want, 1.0 - exp(-12.0 * dt))

# ---------------- chọn mục tiêu ----------------
func pick() -> Dictionary:
	var f: Dictionary = Data.areas.forest; var q := Progress.quest()
	if world.zone == "arena":
		return {} if world.boss and is_instance_valid(world.boss) and not world.boss.health.dead else {"p": Vector3(0, 0, -13.0), "text": "Qua cổng vào làng"}
	var forge := not Progress.next_forge().is_empty()
	if world.zone == "village":
		if not Progress.s.claimed.has("talk:chief"):
			return {"p": _spot("npc"), "text": "Nói chuyện với trưởng làng"}
		if forge:
			return {"p": _spot("bench"), "text": "Tới bàn chế tạo"}
		return {"p": Vector3(0, 0, 12.4), "text": _need_text()} if int(Progress.s.bench) == 0 else {}
	var tent := ZoneBuilder.v3(f.checkpoint)
	if world.player.health.hp < world.player.health.max_hp * 0.35:
		return {"p": tent, "text": "Về lều để hồi máu"}
	if q.is_empty():
		if not Progress.s.claimed.has("talk:chief"):
			return {"p": Vector3(0, 0, 28.8), "text": "Về làng gặp trưởng làng"}
		if forge:
			return {"p": tent, "text": "Về lều để rèn đồ"}
		return _gather(Data.prog.recipes.bench.cost, _need_text()) if int(Progress.s.bench) == 0 else {}
	match String(q.type):
		"collect":
			return _source(q.target)
		"upgrade":
			return {"p": tent} if forge else _gather(Progress.upgrade_cost("pebble"), "")
	if q.target == "any":
		return _enemy("")
	if not Progress.s.claimed.has("chest:forest_1"):
		return {"p": ZoneBuilder.v3(f.chest), "text": "Mở rương gần lều"}
	if int(Progress.s.level) < int(q.get("level", 1)):
		var g := _enemy(""); g["text"] = "Đánh quái lên cấp %d (đang cấp %d)" % [int(q.level), int(Progress.s.level)]
		return g
	if q.target == "stonehorn_king":
		if forge:
			return {"p": tent, "text": "Về lều nâng đồ trước khi đánh boss"}
		return {"p": ZoneBuilder.v3(f.boss_gate) + Vector3(0, 0, -0.4), "text": "Vào cổng đá, hạ Vua Sừng Đá"}
	return _enemy(q.target)

func _need_text() -> String:
	var o: Array[String] = []
	for k: String in Data.prog.recipes.bench.cost:
		o.append("%d/%d %s" % [mini(Progress.have(k), int(Data.prog.recipes.bench.cost[k])), int(Data.prog.recipes.bench.cost[k]), String(Data.RES_NAME[k]).to_lower()])
	return "Nâng bàn: " + ", ".join(o)

func _spot(kind: String) -> Vector3:
	for s: Dictionary in world._spots:
		if s.kind == kind:
			return s.p
	return Vector3.ZERO

func _gather(cost: Dictionary, text: String) -> Dictionary:  # còn thiếu gì thì chỉ tới chỗ có thứ đó
	for k: String in ["stone", "wood", "gold"]:
		if Progress.have(k) < int(cost.get(k, 0)):
			var g := _source(k)
			g["text"] = text if text != "" else "Kiếm %s để nâng vũ khí (%d/%d)" % [String(Data.RES_NAME[k]).to_lower(), Progress.have(k), int(cost[k])]
			return g
	return {}

func _source(k: String) -> Dictionary:
	var p := world.player.global_position; var m := world.nearest_material(p, 7.0)
	if m and m.id == k:
		return {"p": m.global_position}
	if k == "gold":
		return _enemy("")
	var kind := "deposit" if k == "stone" else "wood"; var best := {}; var bd := 1e9
	for s: Dictionary in world._spots:
		if s.kind == kind:
			var d := p.distance_to(s.p) + float(s.t) * 4.0  # điểm đang hồi thì coi như xa hơn
			if d < bd:
				bd = d; best = {"p": s.p}
	return best

func _enemy(kind: String) -> Dictionary:  # giữ con đang chỉ, chỉ đổi khi có con gần hơn hẳn
	var p := world.player.global_position; var best: Enemy = null; var bd := 1e9
	for e in world.enemies:
		if e.health.dead or (e.kind != kind if kind != "" else bool(e.def.get("elite", false))):
			continue
		var d := e.flat_dist(p) - (3.35 if goal.get("e") == e else 0.0)
		if d < bd:
			bd = d; best = e
	if best:
		return {"p": best.global_position, "e": best}
	var at := p
	for c: Dictionary in world._clusters:  # đã hạ hết, chờ hồi: chỉ về cụm sẽ ra lại
		if not c.once and (kind == "" or c.list.has(kind)):
			var d := p.distance_to(c.c)
			if d < bd:
				bd = d; at = c.c
	return {"p": at}

func _process(dt: float) -> void:
	if world.player == null or world.root == null:
		return
	var pl := world.player; var p := pl.seen(); _t -= dt
	_me.visible = false
	if world.boss and is_instance_valid(world.boss) and not world.boss.health.dead:
		var o := world.boss.global_position - p; _me.visible = o.z > 0.3 and o.z < 4.5 and absf(o.x) < 2.4; _me.global_position = p + Vector3.UP * 2.7
	if goal.has("e") and not is_instance_valid(goal.e):
		goal = {}; _t = 0.0
	if _t <= 0.0:
		_t = 0.3; goal = pick() if not pl.health.dead else {}
		if goal.has("p"):
			lane = plan(p, goal.p, lane); dist = lane_len(p, lane)
		else: lane = PackedVector3Array()
	var on := goal.has("p"); var e: Enemy = goal.get("e")
	if e and not e.health.dead:
		goal.p = e.seen()
		if not lane.is_empty(): lane[-1] = goal.p * Vector3(1, 0, 1)
	var far := on and Vector2(goal.p.x - p.x, goal.p.z - p.z).length() > NEAR; var beat := sin(Time.get_ticks_msec() * 0.006)
	var was := _arrow.visible; _arrow.visible = far; _lab.visible = far; _mark.visible = on; _ring.visible = on and e == null
	if not on:
		return
	if lane.is_empty(): lane = PackedVector3Array([goal.p * Vector3(1, 0, 1)])
	lane = trim(p, lane); next = along(p, lane, LOOK); var d := next - p; _yaw = turn(_yaw, atan2(d.x, d.z), dt, not was); var f := Vector3(sin(_yaw), 0, cos(_yaw))
	_arrow.global_position = p + f * ((2.5 if f.z < -0.5 else 1.6) + beat * 0.10) + Vector3.UP * 0.08; _arrow.rotation.y = _yaw
	_lab.global_position = p + f * (3.35 if f.z < -0.5 else 2.5) + Vector3.UP * 0.25; _lab.text = "%d m" % roundi(dist)
	var h := 1.9 if e == null else e.mid * 2.0 + 1.1
	_mark.global_position = goal.p + Vector3.UP * (h + absf(beat) * 0.35); _ring.global_position = goal.p + Vector3.UP * 0.06; _ring.scale = Vector3.ONE * 1.1 if _ring is FxMark else Vector3(1.25 + beat * 0.12, 0.2, 1.25 + beat * 0.12)
	var a := 0.45 if pl.combat.target != null else 1.0  # đang đánh thì mũi tên mờ đi cho đỡ rối
	_lab.modulate.a = a; _lab.outline_modulate.a = a
	_mats[0].albedo_color.a = a; _mats[1].albedo_color.a = a
