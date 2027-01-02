class_name HuntPoi
extends Node3D
## Mục tiêu của ngày trên bản đồ săn. B4.3.2.4: theo loại của lối (Tribe.kind_of): D dấu chân, M mạch (vein), R rương (chest), A đầu đàn lớn (alpha).
## Dấu chân (trail): ba vết theo thứ tự → con thú trong lồng → hạ bầy canh có sẵn → lồng vỡ → thú theo hero → hero TỰ về tới cự thú thì nhận.
## Trễ hoặc gục thì hôm đó thôi, sáng mai dấu lại hiện. Trạng thái chỉ nằm trong bộ nhớ, không thêm điểm ghi giữa ngày.
## Mạch, rương, đầu đàn: thưởng và việc ngày do TurtleWorld lo, ở đây chỉ có chỗ đặt, mũi tên, chấm đích. Trễ hoặc gục thì cũng hôm đó thôi.
signal done(kind: String, id: String)  # xong một mục tiêu, phát đúng một lần
const STEP_R := 1.7   # đi ngang chừng này là tính đã thấy vết
const CAGE_R := 2.6   # tới gần chừng này thì lồng vỡ
const BIG := 1.35     # lồng phóng to cho vừa thú
var tw: TurtleWorld
var q: Dictionary = {}
var step: int = 0       # vết kế tiếp; 3 = đã theo hết
var over: bool = false  # hôm nay xong rồi: đã nhận, hoặc đã hỏng
var pet: Node3D         # con thú, trong lồng hoặc đang chạy theo
var cage: Node3D
var _ap: AnimationPlayer
var _at: Array[Vector3] = []  # ba vết
var _cage_at: Vector3
var _marks: MultiMesh
var _guard: Dictionary = {}  # cụm quái canh lồng, là cụm có sẵn của bản đồ
var _t: float = 0.0
var foe: Enemy  # đầu đàn lớn của lối A
var slain: bool = false
var _pos: Vector3  # chỗ của mỏ mạch hoặc rương
var _node: Dictionary = {}  # mỏ mạch: mục trong tw._nodes

## {} hoặc {"kind": "trail"|"vein"|"chest"|"alpha", "id", "pos": [x, z], "icon"}; riêng trail thêm "steps": [[x, z] × 3], "guards": [[x, z]].
## Hàm thuần: xem trước ở màn chọn đường phải ra đúng như lúc xuống đất. Ngày một lối và lượt chuẩn bị đánh trùm không có mục tiêu khi econ bật.
static func plan(def: Dictionary, _day: int, route: String) -> Dictionary:
	if def.has("prep"): return {}
	if not Tribe.econ(): return _trail(def) if route == "safe" and Tribe.needs_route() else {}  # luật .3: lối phù hợp là lối an toàn (lối dữ đã có rương)
	match Tribe.kind_of(route):
		"D": return _trail(def)
		"M": return _vein(def, String(Tribe.today().get("mat", "")))
		"R": return {"kind": "chest", "id": String(Tribe.today().get("slot", "")), "pos": [def.chest[0], def.chest[1]], "icon": "chest"} if def.has("chest") else {}
		"A": return _alpha(def)
	return {}

static func _trail(def: Dictionary) -> Dictionary:
	var id := Progress.trail_today()
	if id == "": return {}
	var at := _cage_spot(def)
	if at == Vector2.INF: return {}
	var guard: Array = []; var bd := 1e9
	for c: Dictionary in def.clusters:
		if c.enemies.has("stone_rhino") and not Tribe.want_rescue(): continue  # cụm này không được dựng
		var d := at.distance_to(_v(c.center))
		if d < bd: bd = d; guard = [[c.center[0], c.center[1]]]
	return {"kind": "trail", "id": id, "pos": [at.x, at.y], "steps": _steps(def, at), "guards": guard, "icon": String(Data.mounts.items[id].icon)}

static func _vein(def: Dictionary, mat: String) -> Dictionary:  # mỏ lớn nhất của loại đó; hai mỏ bằng nhau thì lấy mỏ ghi trước
	var best: Array = []
	for q: Array in def.nodes:
		if q[0] == mat and (best.is_empty() or float(q[3]) > float(best[3])): best = q
	return {} if best.is_empty() else {"kind": "vein", "id": mat, "pos": [best[1], best[2]], "icon": mat}

static func _alpha(def: Dictionary) -> Dictionary:  # quái có sẵn của vùng, đứng ở neo mục tiêu (chỗ lồng của dấu chân)
	var at := _cage_spot(def)
	if at == Vector2.INF: return {}
	return {"kind": "alpha", "id": String(Data.poi.goal.A.kinds["6" if Tribe.stage() == 6 else str(Tribe.here())]), "pos": [at.x, at.y], "icon": "bone"}

static func _v(a: Array) -> Vector2: return Vector2(float(a[0]), float(a[1]))
static func _clear(def: Dictionary, p: Vector2, gap: float, far: Dictionary) -> bool:  # không đè mỏ, rặng và các chỗ đặc biệt
	if p.x < -27.0 or p.x > 28.0 or absf(p.y) > 27.0: return false
	for n: Array in def.nodes:
		if p.distance_to(Vector2(n[1], n[2])) < gap: return false
	for r: Array in def.get("ridges", []):
		for a: Array in r[1]:
			if p.distance_to(_v(a)) < gap: return false
	for k: String in far:
		if def.has(k) and p.distance_to(_v(def[k])) < float(far[k]): return false
	return true

static func _near(path: Array, p: Vector2) -> Array:  # [khoảng cách, đoạn, điểm] gần p nhất trên một lối
	var o: Array = [1e9, 1, _v(path[0])]
	for i in range(1, path.size()):
		var c := Geometry2D.get_closest_point_to_segment(p, _v(path[i - 1]), _v(path[i])); var d := p.distance_to(c)
		if d < float(o[0]): o = [d, i, c]
	return o
static func _off(def: Dictionary, p: Vector2) -> float:  # cách lối đi gần nhất bao xa
	var d := 1e9
	for l: Array in def.paths: d = minf(d, float(_near(l, p)[0]))
	return d

static func _cage_spot(def: Dictionary) -> Vector2:  # ưu tiên chỗ đặt mục tiêu của khung bản đồ (spots không được lật sẵn), rồi quanh các cụm quái
	var far := {"chest": 6.0, "heart": 6.0, "trader": 6.0, "ruin": 8.0, "nest": 4.0, "cage": 5.0}; var l: Array[Vector2] = []
	if def.has("spots"):
		var s := -1.0 if def.get("flip", false) else 1.0
		for k: String in ["goal", "cage"]: l.append(Vector2(def.spots[k][0], float(def.spots[k][1]) * s))
	var cs: Array = []
	for c: Dictionary in def.clusters:
		if not c.enemies.has("stone_rhino") or Tribe.want_rescue(): cs.append(_v(c.center))
	cs.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)  # cụm xa đường cự thú trước
	for c: Vector2 in cs:
		for r: float in [4.0, 6.0]:
			for i in 8: l.append(c + Vector2.from_angle(TAU * i / 8.0) * r)
	for gap: float in [2.5, 1.9]:
		for p in l:
			if _clear(def, p, gap, far) and _off(def, p) <= 7.0: return Vector2(snappedf(p.x, 0.01), snappedf(p.y, 0.01))
	return Vector2.INF

static func _steps(def: Dictionary, at: Vector2) -> Array:  # ba vết chia đều trên đường từ phía cự thú vào tới lồng
	var best: Array = []; var bd := 1e9
	for l: Array in def.paths:
		if float(l[0][0]) < 25.0: continue  # chỉ lối xuất phát từ phía cự thú
		var n := _near(l, at)
		if float(n[0]) < bd: bd = float(n[0]); best = l.slice(0, int(n[1])) + [[n[2].x, n[2].y]]
	var r: Array[Vector2] = []
	for a: Array in best: r.append(_v(a))
	if r.is_empty(): r = [Vector2(27, at.y)]
	r.append(at)
	var total := 0.0; var from := -1.0
	for i in range(1, r.size()):
		var a := r[i - 1]; var b := r[i]; var len_ := a.distance_to(b)
		if from < 0.0 and b.x <= 27.0: from = total + len_ * clampf((a.x - 27.0) / maxf(0.01, a.x - b.x), 0.0, 1.0)  # đoạn dưới bụng cự thú không đặt vết
		total += len_
	from = maxf(0.0, from); var o: Array = []
	for k in 3:
		var s := from + (total - from) * (0.12 + 0.25 * k); var p := at
		for i in range(1, r.size()):
			var len_ := r[i - 1].distance_to(r[i])
			if s <= len_: p = r[i - 1].lerp(r[i], s / maxf(0.01, len_)); break
			s -= len_
		o.append(_shift(def, p))
	return o
static func _shift(def: Dictionary, p: Vector2) -> Array:  # trúng mỏ, rặng thì dịch ra chỗ trống gần nhất
	var far := {"chest": 2.5, "heart": 2.5, "trader": 3.5, "ruin": 4.5, "nest": 2.5, "cage": 2.5}
	for r: float in [0.0, 1.0, 1.8, 2.6, 3.4]:
		for i in (1 if r == 0.0 else 8):
			var c := p + Vector2.from_angle(TAU * i / 8.0) * r
			if _clear(def, c, 1.7, far): return [snappedf(c.x, 0.01), snappedf(c.y, 0.01)]
	return [snappedf(p.x, 0.01), snappedf(p.y, 0.01)]

func setup(world: TurtleWorld, b: TurtleZones, plan_: Dictionary) -> void:
	tw = world; q = plan_; _pos = ZoneBuilder.v3(q.pos)
	match String(q.kind):
		"vein":
			for m_: Dictionary in tw._nodes:
				if m_.kind == q.id and (m_.p as Vector3).distance_to(_pos) < 0.1: _node = m_
			_ring(1.35, Color("#ffd35a"))
		"alpha": _spawn_alpha()
		"trail": _setup_trail(b)

func _setup_trail(b: TurtleZones) -> void:
	_cage_at = _pos
	for a: Array in q.steps: _at.append(ZoneBuilder.v3(a))
	cage = b.put("env_cage", _cage_at, 0.0, BIG, 0.9 * BIG)
	pet = Node3D.new(); tw.hunt.add_child(pet); pet.position = _cage_at; var m := Mounts.make(q.id, ""); pet.add_child(m); pet.scale = Vector3.ONE * 0.8; pet.rotation.y = PI * 0.5; World.smooth(pet)
	_ap = Toon.anim(m)
	for g: Array in q.guards:
		for c: Dictionary in tw._clusters:  # tìm theo tâm cụm, không theo chỉ số
			if (c.c as Vector3).distance_to(ZoneBuilder.v3(g)) < 0.1: _guard = c
	_marks = MultiMesh.new(); _marks.transform_format = MultiMesh.TRANSFORM_3D; _marks.use_colors = true; _marks.mesh = _paw(); _marks.instance_count = 3
	_draw()
	_show_marks()

func _draw() -> void:  # mọi dấu trên đất vẽ chung một lần
	var o := MultiMeshInstance3D.new(); o.multimesh = _marks; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var mat := StandardMaterial3D.new(); mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mat.vertex_color_use_as_albedo = true; mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mat.cull_mode = BaseMaterial3D.CULL_DISABLED; o.material_override = mat; add_child(o)

func _ring(r: float, col: Color) -> void:  # dấu quanh mỏ mạch, dưới chân đầu đàn
	if FxMark.on(): _glow = FxMark.make(FxMark.TOI, col, r); tw.hunt.add_child(_glow); _glow.position = _pos + Vector3.UP * 0.07; return
	var v := PackedVector3Array()
	for i in 24:
		if i % 4 == 3: continue
		var a := Vector3(cos(TAU * i / 24.0), 0, sin(TAU * i / 24.0)); var c := Vector3(cos(TAU * (i + 1) / 24.0), 0, sin(TAU * (i + 1) / 24.0))
		v.append_array([a * r, a * (r + 0.24), c * (r + 0.24), a * r, c * (r + 0.24), c * r])
	_marks = MultiMesh.new(); _marks.transform_format = MultiMesh.TRANSFORM_3D; _marks.use_colors = true; _marks.mesh = _mesh(v); _marks.instance_count = 1
	_marks.set_instance_transform(0, Transform3D(Basis(), _pos + Vector3.UP * 0.07)); _marks.set_instance_color(0, col); _draw()

static func _mesh(v: PackedVector3Array) -> ArrayMesh:
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	return m

## Đầu đàn là quái thường có sẵn, chỉ to hơn một chút; máu nhân thêm goal.A.hp nếu poi.json có ghi.
func _spawn_alpha() -> void:
	foe = tw.spawn(String(q.id), _pos)
	foe._base *= float(Data.poi.goal.A.get("scale", 1.2)); foe._model.scale = Vector3.ONE * foe._base
	var k := float(Data.poi.goal.A.get("hp", 1.0))
	if k != 1.0: foe.health.setup(roundi(float(foe.def.hp) * k), float(foe.def.armor))
	_ring(float(foe.def.radius) * 1.3, Color("#ff6a3a"))

func _alive() -> bool: return is_instance_valid(foe) and not foe.health.dead

var _glow: FxMark
func _paw() -> ArrayMesh:  # một dấu chân ba ngón dựng bằng mã, mũi hướng +Z
	var v := PackedVector3Array()
	for d: Array in [[0.0, -0.16, 0.34, 0.30], [-0.34, 0.24, 0.14, 0.20], [0.0, 0.40, 0.15, 0.22], [0.34, 0.24, 0.14, 0.20]]:
		var c := Vector3(d[0], 0, d[1])
		for i in 12:
			var a := TAU * i / 12.0; var b := TAU * (i + 1) / 12.0
			v.append_array([c, c + Vector3(cos(a) * d[2], 0, sin(a) * d[3]), c + Vector3(cos(b) * d[2], 0, sin(b) * d[3])])
	return _mesh(v)

func _show_marks() -> void:  # chỉ vết kế tiếp sáng; vết đã qua và vết sau mờ
	for i in 3:
		var d := (_cage_at if i == 2 else _at[i + 1]) - _at[i]; var sc := 1.35 if i == step else 0.9
		_marks.set_instance_transform(i, Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)).scaled(Vector3.ONE * sc), _at[i] + Vector3.UP * 0.07))
		_marks.set_instance_color(i, Color(1.0, 0.86, 0.36, 1.0) if i == step else Color(0.86, 0.72, 0.45, 0.28))

func freed() -> bool: return not over and is_instance_valid(pet) and not is_instance_valid(cage)
func guard_alive() -> Enemy:  # con canh còn sống gần lồng nhất; null khi đã hạ hết
	var best: Enemy = null; var bd := 1e9
	for e: Variant in _guard.get("alive", []):
		if not is_instance_valid(e) or (e as Enemy).health.dead: continue
		var d := (e as Enemy).flat_dist(_cage_at)
		if d < bd: bd = d; best = e
	return best

func aim() -> Dictionary:  # chỗ mũi tên vàng nên chỉ; {} khi hôm nay không còn gì
	if over or q.is_empty() or tw.shell == null: return {}
	match String(q.kind):
		"vein": return {} if tw.bag_n() >= Tribe.cap() else tw.nearest_node(q.id, tw.player.global_position)  # bao đầy thì để câu nhắc bao đầy đi trước
		"chest": return {"p": tw.special_pos("chest")} if tw._special.has("chest") else {}
		"alpha": return {"p": foe.global_position, "e": foe} if _alive() else {}
	if freed(): return {"p": tw.shell.tail(), "text": "Đưa %s về %s" % [_name(), Beast.word()]}
	if step < 3: return {"p": _at[step]}
	var e := guard_alive()
	return {"p": e.global_position, "e": e} if e else {"p": _cage_at}

func tick(dt: float, hero: Vector3) -> void:
	if _glow and over: _glow.visible = false
	if over or q.is_empty(): return
	_t += dt
	match String(q.kind):
		"vein": _tick_vein(); return
		"chest":
			if not tw._special.has("chest"): over = true  # mở rồi: thưởng do TurtleWorld trao
			return
		"alpha":
			if _glow:
				_glow.visible = _alive()
				if _glow.visible: _glow.global_position = foe.global_position * Vector3(1, 0, 1) + Vector3.UP * 0.07
			elif _alive(): _marks.set_instance_transform(0, Transform3D(Basis(Vector3.UP, _t), foe.global_position * Vector3(1, 0, 1) + Vector3.UP * 0.07))
			return
	if freed(): _follow(dt, hero); return
	if step < 3:
		_marks.set_instance_color(step, Color(1.0, 0.86, 0.36, 0.75 + 0.25 * sin(_t * 6.0)))
		if _flat_d(hero, _at[step]) < STEP_R:
			tw.vfx.ring(_at[step], 1.4, Color("#ffd35a")); Audio.sfx("do_tui", 0.5, 0.1); step += 1; _show_marks()
			if step == 1: Progress.toast.emit("Dấu chân %s! Lần theo tiếp" % _name(), String(q.icon))
	elif _flat_d(hero, _cage_at) < CAGE_R and guard_alive() == null:
		tw.vfx.burst(_cage_at + Vector3.UP, Color("#9a6a40"), 24, 6.0); Audio.sfx("bom_no", 0.6); _drop_cage(); pet.scale = Vector3.ONE
		Progress.toast.emit("%s chạy theo bạn. Về %s kịp giờ!" % [_name(), Beast.word()], String(q.icon))

func _gathered() -> bool:  # việc ngày gom đúng loại này đã đủ
	var l: Array = tw.def.get("goals", [])
	for k in l.size():
		if l[k].type == "gather" and l[k].target == q.id and int(tw.goal_n.get(k, 0)) >= int(l[k].n): return true
	return false

func _tick_vein() -> void:
	if _gathered() or tw.nearest_node(q.id, _pos).is_empty(): over = true; visible = false; return
	visible = int(_node.get("left", 0)) > 0  # mỏ lớn đã khai hết thì bỏ vành, mũi tên chỉ sang mỏ cùng loại
	if _glow: _glow.visible = visible; return
	_marks.set_instance_color(0, Color(1.0, 0.86, 0.36, 0.7 + 0.3 * sin(_t * 4.0)))

func _follow(dt: float, hero: Vector3) -> void:
	var to := hero - pet.position; to.y = 0.0; var far := to.length()
	if far > 14.0: pet.position = hero + Vector3(1.0, 0, 3.0); pet.reset_physics_interpolation()
	elif far > 2.4:
		pet.position += to / far * minf(maxf(5.0, Progress.move_speed() * 1.05) * dt, far - 2.3)  # hero cưỡi thú nhanh cũng theo kịp
		pet.rotation.y = lerp_angle(pet.rotation.y, atan2(to.x, to.z), 1.0 - exp(-10.0 * dt))
	var anim := "run" if far > 2.4 else "idle"
	if _ap and _ap.current_animation != anim: _ap.play(anim, 0.15)

func _drop_cage() -> void:
	if not is_instance_valid(cage): return
	tw._unblock(cage.position); cage.queue_free(); cage = null

func _end() -> void:  # hôm nay thôi: thú, lồng và dấu chân biến khỏi mặt đất
	over = true; visible = false; _drop_cage()
	if _alive():  # đầu đàn bỏ đi, không rơi gì
		tw.enemies.erase(foe); tw.vfx.burst(foe.global_position, Color("#e8dcc4"), 10, 3.5); foe.queue_free(); foe = null
	if is_instance_valid(pet): pet.queue_free()
	pet = null

func targets() -> Array:  # [{"p": Vector3, "icon": String, "done": bool}]: chấm đích; dấu chân là ba vết rồi tới lồng
	if q.is_empty(): return []
	match String(q.kind):
		"vein": return [] if over and not _gathered() else [{"p": _pos, "icon": q.icon, "done": _gathered()}]
		"chest":
			var open_: bool = not tw._special.has("chest")
			return [] if over and not open_ else [{"p": _pos, "icon": q.icon, "done": open_}]
		"alpha": return [{"p": foe.global_position if _alive() else _pos, "icon": q.icon, "done": slain}] if slain or _alive() else []
	if over: return []
	var o: Array = []
	for i in _at.size(): o.append({"p": _at[i], "icon": q.icon, "done": i < step})
	o.append({"p": _cage_at, "icon": q.icon, "done": freed()})
	return o

func on_board(carried: bool) -> void:  # lên lưng; carried = bị chim cõng về (trễ, gục): không nhận thú
	if over or q.is_empty() or q.kind != "trail": return  # ba loại kia: lên lưng giữa ngày rồi xuống làm tiếp
	if carried: _end(); return
	if not freed(): return  # chưa cứu xong: xuống lại còn đi tiếp được
	var id := String(q.id); _end()
	if Progress.tame(id): done.emit("trail", id)  # tame tự báo bằng thẻ thưởng
func on_died(e: Enemy) -> bool:  # true: e là đầu đàn lớn của lối A vừa gục (TurtleWorld trao thưởng, đúng một lần)
	if slain or foe == null or e != foe: return false
	slain = true; over = true; visible = false; done.emit("alpha", String(q.id))
	return true
func on_late() -> void:
	if not over and not q.is_empty(): _end()

func _name() -> String: return String(Data.mounts.items[q.id].name)
func _flat_d(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
