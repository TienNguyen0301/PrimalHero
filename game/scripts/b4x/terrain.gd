class_name Terrain
extends RefCounted
## Khối chắn khai trong story.json "map.blocks" (chủ: Level). Đất vẫn phẳng: vách, tường, nước chỉ là hình + khối chặn.
## Loại có khối chặn: cliff, perch (vách liền, chặn cả đạn), wall (tường nứt phá được), water (nước sâu, lớp 16: chặn đi, không chặn đạn), boulder, log.
## gate: đống đá lấp đường tắt, tự mở khi khối "open_with" vỡ. boulder có "look": "da_lua" là mốc Đá Lửa của ngày 1.
## Loại chỉ để nhìn: stream, ford, step (nền bậc trên), posts (cọc cầu gãy).
const WATER := 16          # lớp va chạm của nước sâu; hero và quái trên đất săn thêm bit này vào mask
const DROP := 0.9          # giây thân gỗ đổ
const CHAR := Color(0.50, 0.38, 0.36)  # đá bị lửa ám
signal blasted(id: String, p: Vector3)  # tảng đá mốc vừa vỡ tung: cảnh dựng quanh nó (khói, đuốc) đổi theo
var tw: TurtleWorld
var root: Node3D
var blocks: Array = []     # mỗi khối chặn: {type, id, solid: Array, body, node, def}
var _cliffs: SurfaceTool
var _tops: SurfaceTool
var _rocks: Array = []
var _line_rocks: Array = []
var _rng := RandomNumberGenerator.new()

static var _mats: Dictionary = {}

static func _v(a: Array) -> Vector3: return Vector3(float(a[0]), 0, float(a[1]))
static func solid_type(t: String) -> bool: return t in ["cliff", "perch", "wall", "water", "boulder", "log", "gate", "rocks", "pile"]

## Chừa chỗ trước khi rải bụi, cỏ, mỏ: không để gì mọc đè lên vách, suối.
func reserve(z: ZoneBuilder, list: Array) -> void:
	for q: Dictionary in list:
		if q.has("a"):
			var a := _v(q.a); var b := _v(q.b); var w := float(q.get("w", q.get("t", 1.4))) * 0.5 + 0.7; var n := maxi(1, ceili(a.distance_to(b) / 1.2))
			if String(q.type) != "step":
				for i in n + 1: z.keep(a.lerp(b, float(i) / n), w)
		elif q.has("p") and String(q.type) != "step": z.keep(_v(q.p), 2.2)

func build(t: TurtleWorld, z: TurtleZones, list: Array) -> void:
	tw = t; root = z.root; _rng.seed = 77; sac = String(z.th.get("kit", ""))
	_cliffs = SurfaceTool.new(); _cliffs.begin(Mesh.PRIMITIVE_TRIANGLES); _tops = SurfaceTool.new(); _tops.begin(Mesh.PRIMITIVE_TRIANGLES)
	var made := false
	for q: Dictionary in list:
		match String(q.type):
			"cliff": _cliff(q); made = true
			"perch": _perch(q); made = true
			"wall": _wall(q)
			"water": _solid(q, _v(q.a), _v(q.b), float(q.w), WATER, null)
			"stream": _water(q, false)
			"ford": _water(q, true); _ford(z, q)
			"boulder": _boulder(z, q)
			"log": _log(q)
			"step": _step(q)
			"posts": _posts(q)
			"gate": _gate(q)
			"pile": _pile(q)
			"rocks": _rock_line(q)
	if made:
		_cliffs.generate_normals(); _tops.generate_normals()
		_mesh(root, _cliffs.commit(), _mat("cliff"), true); _mesh(root, _tops.commit(), _reu(t), false)
	if not _rocks.is_empty(): z.mass("env_rock_wall", _rocks, false)
	if not _line_rocks.is_empty(): z.mass("env_rock_wall", _line_rocks, false)
	_line_rocks = []
	_cliffs = null; _tops = null; _rocks = []

func _reu(t: TurtleWorld) -> Material:  # rêu trên đỉnh vách: mỗi đất săn một sắc cho hợp cỏ quanh đó
	var k := String((t.def.get("san", {}) as Dictionary).get("reu", "")); if k == "" or SAC.has(sac): return _mat("moss")
	var m := Toon.make(null, 0.0); m.set_shader_parameter("tex", _tex(Color(k), 0.02, 0.10)); return m

# ---------------- khối chặn ----------------
func _body(p: Vector3, size: Vector3, yaw: float, layer: int) -> StaticBody3D:  # size.z == 0 → trụ tròn đường kính size.x, giống ZoneBuilder.wall
	var b := StaticBody3D.new(); b.collision_layer = layer; b.collision_mask = 0; var c := CollisionShape3D.new()
	if size.z == 0.0:
		var s := CylinderShape3D.new(); s.radius = size.x * 0.5; s.height = size.y; c.shape = s
	else:
		var s := BoxShape3D.new(); s.size = size; c.shape = s
	c.position.y = size.y * 0.5; b.add_child(c); root.add_child(b); b.position = p; b.rotation.y = yaw
	return b
func _add(q: Dictionary, p: Vector3, size: Vector3, yaw: float, layer: int, node: Node3D) -> Dictionary:
	var s: Array = [p, size, yaw]; tw.solids.append(s)  # vào solids để mũi tên và quái tìm đường vòng
	var o := {"type": String(q.type), "id": String(q.get("id", "")), "solid": s, "body": _body(p, size, yaw, layer), "node": node, "def": q}
	blocks.append(o); return o
func _solid(q: Dictionary, a: Vector3, b: Vector3, thick: float, layer: int, node: Node3D) -> Dictionary:
	var d := b - a; return _add(q, (a + b) * 0.5, Vector3(d.length(), 2.5, thick), atan2(-d.z, d.x), layer, node)

func find(id: String) -> Dictionary:
	for o: Dictionary in blocks:
		if o.id == id: return o
	return {}
func dist(o: Dictionary, p: Vector3) -> float:  # từ một điểm trên đất tới mép khối
	var s: Array = o.solid; var d := p - (s[0] as Vector3); d.y = 0.0
	if s[1].z == 0.0: return maxf(0.0, d.length() - s[1].x * 0.5)
	d = d.rotated(Vector3.UP, -float(s[2]))
	return Vector2(maxf(0.0, absf(d.x) - s[1].x * 0.5), maxf(0.0, absf(d.z) - s[1].z * 0.5)).length()
func inside(p: Vector3, grow: float = 0.0) -> bool: return blocks.any(func(o: Dictionary) -> bool: return dist(o, p) <= grow)
func by_body(col: Object) -> Dictionary:
	for o: Dictionary in blocks:
		if o.body == col: return o
	return {}

func _remove(o: Dictionary) -> void:  # gỡ khối: va chạm mất ngay trong khung này, lưới tìm đường dựng lại
	blocks.erase(o)
	for i in range(tw.solids.size() - 1, -1, -1):
		if is_same(tw.solids[i], o.solid): tw.solids.remove_at(i)
	(o.body as StaticBody3D).collision_layer = 0; o.body.queue_free()
	if tw.at == "hunt": tw.guide.build()

# ---------------- phá tường, đổ cầu ----------------
func strong_hit(p: Vector3, r: float) -> String:  # đòn mạnh chạm gần tường nứt thì vỡ; trả mã tường vừa vỡ
	for o: Dictionary in blocks:
		if o.type == "wall" and dist(o, p) <= r + 0.4:
			break_wall(o.id); return o.id
	return ""

## Lao thường cắm vào tường nứt: trả 1 là nứt thêm, 2 là đủ cú nên vỡ, 0 là không trúng tường nào. Ném nặng thì strong_hit cho vỡ ngay.
const CHIP := 3
func chip(p: Vector3) -> Array:
	for o: Dictionary in blocks:
		if o.type != "wall" or dist(o, p) > 0.7: continue
		o["hits"] = int(o.get("hits", 0)) + 1
		if int(o.hits) >= CHIP: break_wall(o.id); return [2, o.id]
		var node: Node3D = o.node; var t := node.create_tween()
		for d: float in [0.12, -0.09, 0.05, 0.0]: t.tween_property(node, "position", Vector3(d, 0, 0), 0.04)
		var q := Vector3(p.x, 0.9, p.z)  # mảng tường bong ra ở đúng chỗ lao cắm, càng sát vỡ càng nhiều
		FxImpact.of(tw).debris("tang", q, Vector3.ZERO, 2 + int(o.hits) * 2, 3.6, 0.34, 0.7, 1.0, 0.8, true); FxFine.of(tw).dust(q * Vector3(1, 0, 1), 0.3, 5, 1.4, 1.1, 0.5, 0.4)
		tw.shake(0.12 * int(o.hits)); Audio.sfx("vo_da", 0.45 + 0.2 * int(o.hits)); Audio.buzz(18)
		return [1, o.id]
	return [0, ""]

func break_wall(id: String) -> bool:
	var o := find(id)
	if o.is_empty() or o.type != "wall": return false
	var c: Vector3 = o.solid[0]; var half: float = o.solid[1].x * 0.5; var ax := Vector3.RIGHT.rotated(Vector3.UP, float(o.solid[2]))
	if o.node: o.node.queue_free()
	_remove(o)
	for i in 5:
		var at := c + ax * lerpf(-half, half, (i + 0.5) / 5.0)
		tw.vfx.burst(at + Vector3.UP * 0.9, Color("#c2a476"), 12, 5.5); tw.vfx.burst(at + Vector3.UP * 0.3, Color("#8d8a8e"), 8, 3.0)
	for s: float in [-1.0, 1.0]:  # đá vụn dạt hai bên lối, thấp, không chắn
		for i in 2:
			var n: Node3D = Data.model("env", "env_rock_small").instantiate(); root.add_child(n); Toon.apply(n, false, 0.8, false, Color(1.15, 1.0, 0.78)); n.position = c + ax * s * (half - 0.2 - i * 0.45) + Vector3(0, 0, _rng.randf_range(-0.7, 0.7)); n.rotation.y = _rng.randf() * TAU; n.scale = Vector3.ONE * _rng.randf_range(0.5, 0.75)
	tw.vfx.rocks(c + Vector3.UP * 0.8, Color("#c2a476"), 14, 6.0, 1.2); tw.vfx.dust(c, half + 1.0, 3)
	tw.shake(0.4); Audio.sfx("vo_da", 1.0); Audio.sfx("bom_no", 0.7); Audio.buzz(40)
	return true

func hit_log(id: String) -> int:  # một cú húc vào gỗ: 0 bỏ qua, 1 nghiêng và nứt, 2 đổ
	var o := find(id)
	if o.is_empty() or o.type != "log": return 0
	var now := Engine.get_physics_frames()
	if now - int(o.get("hit_at", -999)) < 48: return 0  # hai con đâm gần như cùng lúc chỉ tính một cú
	o["hit_at"] = now; o["hits"] = int(o.get("hits", 0)) + 1
	if int(o.hits) >= int(o.def.get("hits", 2)): return 2 if drop_log(id) else 0
	var node: Node3D = o.node; var dir := _v(o.def.get("fall", [0, -1])).normalized(); var from := node.quaternion
	var t := node.create_tween(); t.tween_property(node, "quaternion", Quaternion(Vector3.UP.cross(dir).normalized(), 0.26) * from, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var at: Vector3 = node.position
	tw.vfx.burst(at + Vector3.UP * 0.5, Color("#d8b27c"), 18, 5.0); tw.vfx.burst(at + Vector3.UP * 2.6, Color("#8fbf4a"), 14, 4.0); tw.shake(0.3); Audio.sfx("chat_go", 1.0, 0.0); Audio.sfx("do_go", 0.5); Audio.buzz(30)
	return 1

func drop_log(id: String) -> bool:  # thân gỗ đổ ngang suối: khúc nước dưới cầu đi được
	var o := find(id)
	if o.is_empty() or o.type != "log": return false
	var node: Node3D = o.node; var q: Dictionary = o.def
	_remove(o)
	var gap := find(String(q.get("open", "")))
	if not gap.is_empty(): _remove(gap)
	var dir := _v(q.get("fall", [0, -1])).normalized(); var axis := Vector3.UP.cross(dir).normalized(); var from := node.quaternion; var reach := float(q.get("len", 6.6)) / STAND
	var done := func() -> void:
		for i in 5: var at: Vector3 = node.position + dir * (1.0 + i * 1.3); tw.vfx.burst(at + Vector3.UP * 0.2, Color("#bfeee6"), 10, 4.0); tw.vfx.burst(at + Vector3.UP * 0.4, Color("#9a6a40"), 6, 3.0)
		_deck(Vector3(node.position.x, 0.0, node.position.z), dir, float(q.get("len", 6.4)))
		tw.shake(0.45); Audio.sfx("do_go", 1.0, 0.0); Audio.sfx("nuoc_ban", 0.9); Audio.buzz(45)
	var t := node.create_tween(); t.tween_method(func(k: float) -> void: node.basis = Basis(Quaternion(axis, k * PI * 0.5) * from) * Basis.from_scale(Vector3(1.0, lerpf(1.0, reach, k), 1.0)); node.position.y = lerpf(0.0, -0.18, k), 0.0, 1.0, DROP).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.tween_callback(done)
	Audio.sfx("chat_go", 1.0)
	return true

func _deck(p: Vector3, dir: Vector3, len_: float) -> void:  # thân thứ ba và ván lát vắt ngang: nhìn là biết đi được
	var side := Vector3(-dir.z, 0, dir.x); var yaw := atan2(dir.x, dir.z)
	var cm := CylinderMesh.new(); cm.bottom_radius = 0.46; cm.top_radius = 0.40; cm.height = len_; cm.radial_segments = 9; cm.rings = 1
	var mid := _mesh(root, cm, _mat("wood"), true); mid.position = p + dir * len_ * 0.5 + Vector3.UP * -0.24; mid.basis = Basis(side, dir, side.cross(dir))
	var n := int(len_ / 0.62)
	for i in n:
		var b := _box(root, _mat("wood_end" if i % 3 else "wall"), Vector3(2.7 + (0.25 if i % 2 else 0.0), 0.1, 0.46), p + dir * (0.45 + i * 0.6) + Vector3.UP * 0.14, yaw + _rng.randf_range(-0.07, 0.07), _rng.randf_range(-0.03, 0.03), true)
		b.scale = Vector3(0.01, 1, 1); var t := b.create_tween(); t.tween_interval(i * 0.03); t.tween_property(b, "scale", Vector3.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Một cú húc vào tảng đá mốc. Trả 1: nứt thêm, rung, vụn rơi; 2: vỡ (tự gọi shatter); 0: đã vỡ rồi, hoặc hai cú sát nhau tính một.
func hit_boulder(id: String) -> int:
	var o := find(id)
	if o.is_empty() or o.type != "boulder": return 0
	var now := Engine.get_physics_frames()
	if now - int(o.get("hit_at", -999)) < 20: return 0
	o["hit_at"] = now; o["hits"] = int(o.get("hits", 0)) + 1
	if int(o.hits) >= int(o.def.get("hits", 2)): shatter(id); return 2
	var c: Vector3 = o.solid[0]; var node: Node3D = o.node
	if node:
		var t := node.create_tween()
		for d: float in [0.24, -0.18, 0.12, -0.07, 0.0]: t.tween_property(node, "position", c + Vector3(d, 0, 0), 0.05)
		if node.has_method("crack"): node.call("crack")
	tw.vfx.burst(c + Vector3(0, 2.6, 1.6), Color("#ffb048"), 22, 6.0); tw.vfx.burst(c + Vector3(0, 1.0, 2.6), Color("#8d8a8e"), 18, 5.0); tw.vfx.rocks(c + Vector3(0, 2.4, 1.4), Color("#6a5550"), 10, 5.5, 0.9); tw.vfx.dust(c + Vector3(0, 0, 2.4), 2.2, 2)
	tw.shake(0.35); Audio.sfx("vo_da", 1.0); Audio.buzz(30)
	return 1

## Vỡ tung: mảnh to bay ra nằm lại hai bên (mỗi mảnh vẫn chặn), khối chặn đường tắt ("open_with" trỏ tới id này) mở theo, lưới tìm đường tính lại.
## Gọi lại khi đã vỡ thì không làm gì.
func shatter(id: String) -> void:
	var o := find(id)
	if o.is_empty() or o.type != "boulder": return
	var c: Vector3 = o.solid[0]; var def: Dictionary = o.def
	if o.node: o.node.queue_free()
	_remove(o)
	var i := 0
	for m: Array in def.get("chunks", []):  # [x, z, cỡ]
		var to := Vector3(float(m[0]), 0, float(m[1])); var sc := float(m[2]); var chunk := Node3D.new(); root.add_child(chunk); chunk.position = to
		var n: Node3D = Data.model("env", "env_boulder_moss" if i % 2 == 0 else "env_lava_wall").instantiate(); chunk.add_child(n); n.scale = Vector3.ONE * sc; n.rotation.y = i * 2.3; Toon.apply(n, false, 0.8, true, CHAR if i % 2 == 0 else Color(0.92, 0.80, 0.78))
		_fly(n, c + Vector3(0, 2.0, 0) - to, i * 0.02)
		_add({"type": "boulder", "id": "manh"}, to, Vector3(sc * 1.1, 2.5, 0), 0.0, 1, chunk); i += 1
	if String(def.get("look", "")) == "da_lua":
		var core := DaLua.Core.new(); root.add_child(core); core.position = c * Vector3(1, 0, 1)
		_burst(c)
	for g: Dictionary in blocks.duplicate():
		if g.type == "gate" and String(g.def.get("open_with", "")) == id: _open_gate(g)
	if tw.at == "hunt": tw.guide.build()
	for k in 3: tw.vfx.burst(c + Vector3(0, 1.0 + k, 0), Color("#ffb048"), 18, 8.0); tw.vfx.burst(c + Vector3(k - 1.0, 0.5, 0), Color("#6a5550"), 14, 6.0)
	tw.vfx.rocks(c + Vector3.UP * 2.0, Color("#6a5550"), 24, 8.0, 1.4); tw.vfx.dust(c, 4.5, 3); tw.vfx.ring(c, 6.5, Color("#ff9a3a")); tw.shake(0.65); Audio.sfx("vo_da", 1.0); Audio.sfx("bom_no", 0.9); Audio.buzz(70)
	blasted.emit(id, c)

func _burst(c: Vector3) -> void:  # thêm bốn mảng to bung ra rồi lún mất (bốn mảnh kia nằm lại)
	for i in 4:
		var a := 0.35 + i * 1.6; var to := c * Vector3(1, 0, 1) + Vector3(cos(a), 0, sin(a)) * 5.2
		var n: Node3D = Data.model("env", "env_lava_wall" if i % 2 else "env_boulder_moss").instantiate(); root.add_child(n); n.scale = Vector3.ONE * (1.15 if i % 2 else 0.95); Toon.apply(n, false, 0.8, false, CHAR)
		var from := c * Vector3(1, 0, 1) + Vector3.UP * 1.5
		var t := n.create_tween()
		t.tween_method(func(k: float) -> void: n.position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * 3.6; n.rotation = Vector3(k * 2.6, i * 1.9, k * 1.4), 0.0, 1.0, 0.6)
		t.tween_interval(1.8); t.tween_property(n, "position:y", -2.5, 0.8); t.tween_callback(n.queue_free)

func _fly(n: Node3D, from: Vector3, wait: float) -> void:  # mảnh bay vòng cung từ lõi tảng đá ra chỗ nằm
	var lay := func(k: float) -> void: n.position = from * (1.0 - k) + Vector3.UP * sin(k * PI) * 2.2
	lay.call(0.0); var t := n.create_tween(); t.tween_interval(wait); t.tween_method(lay, 0.0, 1.0, 0.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

## Gộp nhiều bản của một model thành một lưới liền (một lượt vẽ): at là các vị trí, xoay, cỡ.
static func merged(parent: Node3D, id: String, at: Array, shadow: bool, tint: Color) -> Array:  # trả [MeshInstance3D, vật liệu]
	var src: Node3D = Data.model("env", id).instantiate(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var mat: Material
	for q in Toon.meshes(src):
		var own := q.transform; var up := q.get_parent()
		while up != src and up is Node3D: own = (up as Node3D).transform * own; up = up.get_parent()
		for x: Transform3D in at: st.append_from(q.mesh, 0, x * own)
		mat = q.mesh.surface_get_material(0)
	src.free()
	var mesh := st.commit(); mesh.surface_set_material(0, mat); var o := MeshInstance3D.new(); o.mesh = mesh; parent.add_child(o)
	return [o, Toon.apply(o, false, 0.8, shadow, tint)]
static func _xf(p: Vector3, rot: Vector3, sc: float) -> Transform3D: return Transform3D(Basis.from_euler(rot).scaled(Vector3.ONE * sc), p)

## Rặng đá thấp viền đường tắt: đá tảng rời, không mặt phẳng, hero đứng sau vẫn thấy.
func _rock_line(q: Dictionary) -> void:
	var a := _v(q.a); var b := _v(q.b); var len_ := a.distance_to(b); var ax := (b - a) / len_; var yaw := atan2(-ax.z, ax.x); var k := 0.5
	while k < len_:
		_line_rocks.append(_xf(a + ax * k + Vector3(0, -0.12, 0), Vector3(0, yaw + _rng.randf_range(-0.4, 0.4), 0), _rng.randf_range(0.62, 0.92)))
		k += 1.25
	_solid(q, a, b, float(q.get("t", 1.2)), 1, null)

## Đống đá và thân cây cháy lấp ngang đường tắt: nhìn là biết chặn.
func _gate(q: Dictionary) -> void:
	var a := _v(q.a); var b := _v(q.b); var d := b - a; var len_ := d.length(); var ax := d / len_; var node := Node3D.new(); root.add_child(node)
	var n := maxi(2, ceili(len_ / 1.1)); var at: Array = []; var logs: Array = []
	for i in n:
		for j in (2 if i % 2 == 0 else 1):
			at.append(_xf(a + ax * (len_ * (i + 0.5) / n) + Vector3(_rng.randf_range(-0.25, 0.25), j * 0.75, _rng.randf_range(-0.2, 0.2)), Vector3(0, _rng.randf() * TAU, 0), _rng.randf_range(0.75, 0.95) * (1.0 - j * 0.3)))
	for s: Array in [[0.3, 0.5, 1.35], [0.68, -0.6, 1.0]]: logs.append(_xf(a + ax * len_ * float(s[0]) + Vector3(0, float(s[2]), 0), Vector3(0, atan2(-ax.z, ax.x) + float(s[1]), 0), 1.1))
	merged(node, "env_boulder_moss", at, true, CHAR.lerp(Color.WHITE, 0.35)); merged(node, "env_burnt_trunk", logs, false, Color.WHITE)
	_solid(q, a, b, float(q.get("t", 1.6)), 1, node)

func _open_gate(o: Dictionary) -> void:  # đống đá bị sức vỡ hất tung rồi lún mất
	var node: Node3D = o.node; var c: Vector3 = o.solid[0]
	_remove(o)
	if node == null: return
	var t := node.create_tween(); t.tween_property(node, "position:y", 0.5, 0.15); t.tween_property(node, "position:y", -2.4, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.tween_callback(node.queue_free)
	for i in 4: tw.vfx.rocks(c + Vector3(0, 1.0, -2.1 + i * 1.4), Color("#8d8a8e"), 6, 6.0, 1.1)
	tw.vfx.dust(c, 3.0, 3)

func split(id: String) -> void:  # tảng đá lớn nứt đôi: hai nửa đổ ra hai bên, giữa hở lối vào chỗ mảnh đá ấm
	var o := find(id)
	if o.is_empty() or o.type != "boulder": return
	if String(o.def.get("look", "")) == "da_lua": shatter(id); return
	var c: Vector3 = o.solid[0]; var sc := float(o.def.get("sc", 1.2))
	if o.node: o.node.queue_free()
	_remove(o)
	for s: float in [-1.0, 1.0]:
		var half := Node3D.new(); root.add_child(half); half.position = c + Vector3(s * 0.35, 0, 0)
		var n: Node3D = Data.model("env", "env_boulder_moss").instantiate(); half.add_child(n); n.scale = Vector3(sc * 0.46, sc * 0.95, sc * 0.95); n.position.x = s * sc * 0.55; Toon.apply(n, false, 0.8, true, Color(1.08, 1.04, 0.98))
		var t := half.create_tween(); t.tween_property(half, "position", c + Vector3(s * 1.5, 0, 0), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(half, "rotation:z", -s * 0.22, 0.35)
		_add({"type": "rubble"}, c + Vector3(s * 2.0, 0, 0), Vector3(1.3, 2.5, 0), 0.0, 1, half)
	tw.vfx.burst(c + Vector3.UP, Color("#8d8a8e"), 36, 8.0); tw.vfx.burst(c + Vector3.UP * 0.4, Color("#e8dcc4"), 20, 5.0); tw.shake(0.5); Audio.sfx("vo_da", 1.0); Audio.sfx("bom_no", 0.8); Audio.buzz(60)

static func _lamp_mat() -> StandardMaterial3D:  # khe nứt ửng sáng: không bóng, không đèn thật
	if not _mats.has("lamp"):
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = Color(1.0, 0.66, 0.22); _mats["lamp"] = m
	return _mats["lamp"]

# ---------------- hình ----------------
static func _tex(base: Color, bands: float, noise: float) -> ImageTexture:  # vân đá tự sinh: vệt ngang đậm nhạt + lấm tấm
	var img := Image.create(32, 32, false, Image.FORMAT_RGB8); var r := RandomNumberGenerator.new(); r.seed = 9
	var row := 0.0
	for y in 32:
		if y % 5 == 0: row = r.randf_range(-bands, bands)
		for x in 32:
			var k := 1.0 + row + r.randf_range(-noise, noise) - (bands * 2.2 if y % 5 == 0 else 0.0)
			img.set_pixel(x, y, Color(clampf(base.r * k, 0, 1), clampf(base.g * k, 0, 1), clampf(base.b * k, 0, 1)))
	return ImageTexture.create_from_image(img)
static var sac: String = ""  # bộ màu của vùng: hang, tro/lửa; "" là rừng của chương 1
const SAC := {"cave": {"cliff": [Color("#3e4a69"), 0.14, 0.07], "moss": [Color("#2f4a63"), 0.03, 0.14], "wall": [Color("#9fb0cc"), 0.0, 0.16], "wall2": [Color("#7f90b0"), 0.0, 0.16], "crack": [Color("#131a2c"), 0.0, 0.02]},
	"fire": {"cliff": [Color("#57494a"), 0.14, 0.07], "moss": [Color("#75605a"), 0.02, 0.10], "wall": [Color("#a58a78"), 0.0, 0.16], "wall2": [Color("#85695c"), 0.0, 0.16]}}
static func _mat(name_: String) -> ShaderMaterial:  # dùng shader toon sẵn có, không thêm shader mới
	var k := name_ + sac if SAC.get(sac, {}).has(name_) else name_
	if not _mats.has(k):
		var d: Array = SAC[sac][name_] if k != name_ else {"cliff": [Color("#8a7a68"), 0.14, 0.07], "moss": [Color("#7d9445"), 0.02, 0.10], "wall": [Color("#c3b196"), 0.0, 0.16], "wall2": [Color("#a8937a"), 0.0, 0.16], "crack": [Color("#2b1d14"), 0.0, 0.02], "wood": [Color("#8a5a36"), 0.12, 0.08], "wood_end": [Color("#d8b27c"), 0.10, 0.05], "ledge": [Color("#93a056"), 0.0, 0.05], "pot": [Color("#b5653a"), 0.05, 0.08]}[name_]
		var m := Toon.make(null, 0.0); m.set_shader_parameter("tex", _tex(d[0], d[1], d[2])); _mats[k] = m
	return _mats[k]
static func _mesh(parent: Node3D, mesh: Mesh, mat: Material, shadow: bool) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.mesh = mesh; o.material_override = mat; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; parent.add_child(o); return o

static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, u: float, v: float) -> void:  # a-b mép dưới, d-c mép trên, nhìn từ ngoài vào theo chiều kim đồng hồ
	for q: Array in [[a, Vector2(0, v)], [d, Vector2(0, 0)], [c, Vector2(u, 0)], [a, Vector2(0, v)], [c, Vector2(u, 0)], [b, Vector2(u, v)]]:
		st.set_uv(q[1]); st.add_vertex(q[0])

## Dải vách liền: các đốt chung đỉnh nên không hở khe; chân hơi xoè, đỉnh so le, mặt trên phủ rêu.
func _ridge(a: Vector3, b: Vector3, thick: float, h: float) -> void:
	var d := b - a; var len_ := d.length(); var ax := d / len_; var side := Vector3(-ax.z, 0, ax.x); var n := maxi(1, ceili(len_ / 1.15))
	var sec: Array = []
	for i in n + 1:
		var p := a + ax * (len_ * i / n); var hh := h * _rng.randf_range(0.82, 1.18); var lo := thick * 0.5 + _rng.randf_range(-0.02, 0.22); var hi := thick * 0.5 * _rng.randf_range(0.62, 0.86)
		sec.append([p + side * lo, p + side * hi + Vector3.UP * hh, p - side * hi + Vector3.UP * hh, p - side * lo])  # chân A, đỉnh A, đỉnh B, chân B
	for i in n:
		var s: Array = sec[i]; var e: Array = sec[i + 1]; var u := len_ / n / 2.4
		_quad(_cliffs, s[0], e[0], e[1], s[1], u, h / 1.8)
		_quad(_cliffs, e[3], s[3], s[2], e[2], u, h / 1.8)
		_quad(_tops, s[1], e[1], e[2], s[2], u, 1.0)
	var f: Array = sec[0]; var l: Array = sec[n]
	_quad(_cliffs, f[3], f[0], f[1], f[2], thick / 2.4, h / 1.8); _quad(_cliffs, l[0], l[3], l[2], l[1], thick / 2.4, h / 1.8)
	var k := 0.9  # tảng đá tựa chân vách, so le hai bên cho bớt thẳng đuột
	var i := 0
	while k < len_ - 0.6:
		var p := a + ax * k + side * (thick * 0.5 - 0.15) * (1.0 if i % 2 == 0 else -1.0)
		_rocks.append(Transform3D(Basis(Vector3.UP, atan2(-ax.z, ax.x) + _rng.randf_range(-0.3, 0.3)).scaled(Vector3(0.55, _rng.randf_range(0.5, 0.95), 0.42)), p))
		k += 2.3; i += 1

func _cliff(q: Dictionary) -> void:
	var a := _v(q.a); var b := _v(q.b); var t := float(q.get("t", 1.4))
	_ridge(a, b, t, float(q.get("h", 1.5)))
	_solid(q, a, b, t, 1, null)

func _perch(q: Dictionary) -> void:  # mỏm đá cao cho bóng sừng đứng
	var p := _v(q.p); var w := float(q.get("w", 7.0)); var t := float(q.get("t", 3.0)); var h := float(q.get("h", 2.4))
	var a := p - Vector3(w * 0.5, 0, 0); var b := p + Vector3(w * 0.5, 0, 0)
	_ridge(a, b, t, h); _ridge(a + Vector3(1.2, 0, -0.4), b - Vector3(1.2, 0, 0.4), t * 0.6, h * 1.5)
	_solid(q, a, b, t, 1, null)

static func _box(parent: Node3D, mat: Material, size: Vector3, p: Vector3, yaw: float = 0.0, roll: float = 0.0, shadow: bool = false) -> MeshInstance3D:
	var bm := BoxMesh.new(); bm.size = size; var o := _mesh(parent, bm, mat, shadow); o.position = p; o.rotation = Vector3(0, yaw, roll); return o

## Tường nứt: đá tảng vàng cát xếp chồng, vết nứt đen ngoằn ngoèo ở mặt trước và trên đỉnh. Màu ấm khác hẳn vách xám và mỏ đá để nhìn là biết phá được.
## Đống đá lớn bịt ngang đường Cụ đi. open_pile: khối giữa bị hất tung sang hai bên, nằm lại ven đường, giữa trống cho Cụ bước qua.
const PILE := [[-4.2, 0.0, 0.3, 2.9], [-1.5, 0.0, -0.2, 3.3], [1.6, 0.0, 0.2, 3.4], [4.3, 0.0, -0.1, 2.8], [-2.9, 1.7, 0.1, 2.5], [0.1, 2.0, 0.0, 2.9], [2.9, 1.7, -0.1, 2.4], [-0.9, 3.4, 0.1, 2.0], [1.5, 3.3, 0.0, 1.8]]
func _pile(q: Dictionary) -> void:
	var a := _v(q.a); var b := _v(q.b); var node := Node3D.new(); root.add_child(node); node.position = (a + b) * 0.5
	for i in PILE.size():
		var d: Array = PILE[i]; var n: Node3D = Data.model("env", "env_boulder_moss" if i % 3 else "env_rock_wall").instantiate(); node.add_child(n); Toon.apply(n, false, 0.8, i < 7, Color(1.1, 1.0, 0.9))
		n.position = Vector3(d[0], d[1], d[2]); n.scale = Vector3.ONE * float(d[3]) * 0.72; n.rotation.y = i * 1.7
	_solid(q, a, b, float(q.get("t", 2.8)), 1, node)

func open_pile(id: String) -> bool:
	var o := find(id)
	if o.is_empty() or o.type != "pile": return false
	var node: Node3D = o.node; var c: Vector3 = node.position; var half: float = o.solid[1].x * 0.5; _remove(o)
	var l := node.get_children()
	for i in l.size():
		var n: Node3D = l[i]; var side := 1.0 if n.position.x >= 0.0 else -1.0; var from := n.position; var turn := n.rotation
		var to := Vector3(side * (half - 0.3 - (i % 3) * 0.55), -0.15, lerpf(-3.4, 3.6, float(i) / l.size()))  # dồn sát hai mép, giữa trống hẳn
		var wait := 0.05 * (l.size() - i); var t := n.create_tween(); t.tween_interval(wait)
		t.tween_method(func(k: float) -> void: n.position = from.lerp(to, k) + Vector3.UP * sin(k * PI) * (1.6 + from.y * 0.3); n.rotation = turn + Vector3(k * 2.1, k * 0.6, -side * k * 2.6), 0.0, 1.0, 0.62).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
		t.tween_callback(func() -> void: FxFine.of(tw).dust(c + to, 0.5, 5, 1.8, 1.5, 0.7, 0.42); tw.shake(0.16); Audio.sfx("da_roi", 0.5))
	FxFine.of(tw).dust(c, 2.4, 22, 3.4, 2.6, 1.3, 0.5); FxFine.of(tw).crack(c, 3.6, 2.2, 0.0)
	for x: float in [-2.6, 0.0, 2.6]: FxImpact.of(tw).debris("tang", c + Vector3(x, 1.4, 0), Vector3.ZERO, 5, 6.5, 0.6, 1.1, 1.0, 1.1, true)
	tw.shake(0.6); Audio.sfx("vo_da", 1.0); Audio.sfx("bom_no", 0.8); Audio.buzz(70)
	return true

func _wall(q: Dictionary) -> void:
	var a := _v(q.a); var b := _v(q.b); var t := float(q.get("t", 1.5)); var h := float(q.get("h", 1.7)); var d := b - a; var len_ := d.length(); var ax := d / len_; var yaw := atan2(-ax.z, ax.x)
	var face := Vector3(-ax.z, 0, ax.x)
	if face.z < 0.0: face = -face  # mặt quay về phía máy quay
	var node := Node3D.new(); root.add_child(node)
	var row := h / 3.0
	for j in 3:
		var x := 0.0; var i := 0
		while x < len_ - 0.05:
			var w := minf(len_ - x, _rng.randf_range(0.8, 1.35) if i > 0 or j % 2 == 0 else 0.55)
			_box(node, _mat("wall" if (i + j) % 2 == 0 else "wall2"), Vector3(w - 0.13, row - 0.09, t * _rng.randf_range(0.82, 1.0)), a + ax * (x + w * 0.5) + Vector3(0, row * (j + 0.5) + _rng.randf_range(-0.04, 0.04), 0), yaw + _rng.randf_range(-0.09, 0.09), _rng.randf_range(-0.05, 0.05), j == 2)
			x += w; i += 1
	var mid := (a + b) * 0.5
	var crack := [Vector2(-0.45, h * 0.96), Vector2(0.25, h * 0.70), Vector2(-0.3, h * 0.48), Vector2(0.4, h * 0.27), Vector2(0.0, 0.06)]
	for i in crack.size() - 1:
		var u: Vector2 = crack[i]; var v: Vector2 = crack[i + 1]; var s := v - u
		var bar := _box(node, _mat("crack"), Vector3(s.length() + 0.08, 0.17, 0.06), mid + ax * (u.x + v.x) * 0.5 + face * (t * 0.5 + 0.01) + Vector3.UP * (u.y + v.y) * 0.5, yaw, 0.0)
		bar.basis = Basis(ax, Vector3.UP, ax.cross(Vector3.UP)) * Basis(Vector3.BACK, atan2(s.y, s.x))
	var seam := Node3D.new(); node.add_child(seam)  # khe nứt ửng sáng, thở chậm: chỗ này yếu
	for i in crack.size() - 1:
		var u: Vector2 = crack[i]; var v: Vector2 = crack[i + 1]; var s := v - u
		var bar := _box(seam, _lamp_mat(), Vector3(s.length() + 0.04, 0.09, 0.02), mid + ax * (u.x + v.x) * 0.5 + face * (t * 0.5 + 0.05) + Vector3.UP * (u.y + v.y) * 0.5, yaw, 0.0)
		bar.basis = Basis(ax, Vector3.UP, ax.cross(Vector3.UP)) * Basis(Vector3.BACK, atan2(s.y, s.x))
	var top := [Vector2(-0.35, t * 0.5), Vector2(0.25, t * 0.12), Vector2(-0.15, -t * 0.15), Vector2(0.2, -t * 0.5)]
	var sg := 1.0 if ax.cross(Vector3.UP).dot(face) > 0.0 else -1.0
	for i in top.size() - 1:
		var u: Vector2 = top[i]; var v: Vector2 = top[i + 1]; var p0 := mid + ax * u.x + face * u.y * 1.0; var p1 := mid + ax * v.x + face * v.y; var s := p1 - p0
		_box(node, _mat("crack"), Vector3(s.length() + 0.08, 0.05, 0.19), (p0 + p1) * 0.5 + Vector3.UP * (h + 0.01), atan2(-s.z, s.x))
		_box(node, _lamp_mat(), Vector3(s.length(), 0.02, 0.07), (p0 + p1) * 0.5 + Vector3.UP * (h + 0.045), atan2(-s.z, s.x))
	for i in 7:  # đá vụn dưới chân: tường này đã lung lay
		var r: Node3D = Data.model("env", "env_rock_small").instantiate(); node.add_child(r); Toon.apply(r, false, 0.8, false, Color(1.1, 1.0, 0.86)); r.position = a + ax * _rng.randf_range(0.3, len_ - 0.3) + face * (t * 0.5 + _rng.randf_range(0.1, 0.55)); r.rotation.y = _rng.randf() * TAU; r.scale = Vector3.ONE * _rng.randf_range(0.22, 0.4)
	_solid(q, a, b, t, 1, node)

func _boulder(z: TurtleZones, q: Dictionary) -> void:  # tảng đá lớn đơn độc: điểm dụ húc
	var p := _v(q.p); var sc := float(q.get("sc", 1.2))
	if String(q.get("look", "")) == "da_lua":
		var d := DaLua.new(); root.add_child(d); d.position = p; d.build(sc)
		_add(q, p, Vector3(float(q.get("r", 2.8)) * 2.0, 2.5, 0), 0.0, 1, d); return
	var n: Node3D = Data.model("env", "env_boulder_moss").instantiate(); root.add_child(n); n.position = p; n.scale = Vector3.ONE * sc; Toon.apply(n, false, 0.8, true, Color(1.08, 1.04, 0.98))
	_add(q, p, Vector3(float(q.get("r", 1.35)) * 2.0, 2.5, 0), 0.0, 1, n)

const STAND := 3.3  # chiều cao thân cây còn đứng
func _log(q: Dictionary) -> void:  # cây khô chẻ đôi đứng trên bờ, còn tán lá trên ngọn để nhìn ra là đang đứng; gốc đã mục một bên, húc là đổ làm cầu
	var p := _v(q.p); var node := Node3D.new(); root.add_child(node); node.position = p
	var dir := _v(q.get("fall", [0, -1])).normalized(); var side := Vector3(-dir.z, 0, dir.x)
	for s: float in [-1.0, 1.0]:
		var at := side * s * 0.62
		var cm := CylinderMesh.new(); cm.bottom_radius = 0.6; cm.top_radius = 0.42; cm.height = STAND; cm.radial_segments = 9; cm.rings = 1
		var trunk := _mesh(node, cm, _mat("wood"), true); trunk.position = at + Vector3.UP * STAND * 0.5; trunk.rotation.z = s * 0.04
		var cap := CylinderMesh.new(); cap.bottom_radius = 0.44; cap.top_radius = 0.40; cap.height = 0.1; cap.radial_segments = 9
		_mesh(node, cap, _mat("wood_end"), false).position = at + Vector3.UP * (STAND + 0.03)
		_box(node, _mat("wood"), Vector3(1.0, 0.2, 0.22), at + Vector3(s * 0.55, STAND * 0.62, 0.0), 0.0, s * 0.7)  # cành gãy
		var leaf: Node3D = Data.model("env", "env_bush_berries").instantiate(); node.add_child(leaf); Toon.apply(leaf, false, 0.8, true, Color(0.95, 1.1, 0.8)); leaf.position = at + Vector3(s * 0.35, STAND - 0.15, 0.0); leaf.scale = Vector3.ONE * (1.25 if s > 0 else 0.95)
		_box(node, _mat("crack"), Vector3(0.62, 0.2, 0.1), at + Vector3(0, 0.34, 0.56), 0.0, s * 0.45)  # vết mục ở gốc
		_box(node, _mat("wood_end"), Vector3(0.5, 0.16, 0.12), at + Vector3(0.05, 0.52, 0.54), 0.0, -s * 0.25)
	_add(q, p, Vector3(float(q.get("r", 1.2)) * 2.0, 2.5, 0), 0.0, 1, node)

static func _ribbon(a: Vector3, b: Vector3, w: float, y: float, fade: float = 0.0) -> ArrayMesh:  # dải phẳng dọc a→b: UV.x ngang lòng suối, UV.y theo mét, đúng ý shader rua_river
	var d := b - a; var len_ := d.length(); var ax := d / len_; var side := Vector3(-ax.z, 0, ax.x) * w * 0.5
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := maxi(1, ceili(len_ / (1.5 if fade <= 0.0 else 0.5)))
	for i in n + 1:
		var k := len_ * i / n; var p := a + ax * k + Vector3.UP * y; var u := a.x * ax.x + a.z * ax.z + k
		if fade > 0.0: st.set_color(Color(clampf(minf(k, len_ - k) / fade, 0.0, 1.0), 1, 1))
		st.set_uv(Vector2(0, u)); st.add_vertex(p - side); st.set_uv(Vector2(1, u)); st.add_vertex(p + side)
	return st.commit()
static func water_mat(deep: bool) -> ShaderMaterial:
	var k := ("deep" if deep else "shallow") + sac
	if not _mats.has(k):
		var m := ShaderMaterial.new(); m.shader = load("res://assets/shaders/rua_river.gdshader")
		var c: Array = {"cave": [Color(0.03, 0.10, 0.24), Color(0.10, 0.30, 0.48), Color(0.16, 0.30, 0.42), Color(0.30, 0.50, 0.60)], "fire": [Color(0.07, 0.13, 0.19), Color(0.20, 0.32, 0.38), Color(0.36, 0.38, 0.36), Color(0.56, 0.56, 0.48)]}.get(sac, [Color(0.04, 0.17, 0.33), Color(0.16, 0.45, 0.62), Color(0.42, 0.62, 0.52), Color(0.74, 0.82, 0.62)])
		m.set_shader_parameter("deep", c[0] if deep else c[2]); m.set_shader_parameter("pale", c[1] if deep else c[3]); m.set_shader_parameter("blend", 0.0 if deep else 1.0); _mats[k] = m
	return _mats[k]
func _water(q: Dictionary, shallow: bool) -> void:
	var a := _v(q.a); var b := _v(q.b); var w := float(q.w)
	var ra := a; var rb := b
	if shallow: var o := (b - a).normalized() * 1.6; ra -= o; rb += o  # bãi cạn lấn sang suối sâu rồi nhạt dần, khỏi lộ mép cắt thẳng
	_mesh(root, _ribbon(ra, rb, w + 1.1, 0.04 if shallow else 0.03, 3.0 if shallow else 0.0), water_mat(not shallow), false)
	if shallow: return
	var d := b - a; var len_ := d.length(); var ax := d / len_; var side := Vector3(-ax.z, 0, ax.x); var k := 0.6; var i := 0
	while k < len_:  # đá bờ, thấp: nhìn ra mép nước mà không che người
		for s: float in [-1.0, 1.0]:
			_rocks.append(Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(0.34, 0.26, 0.34) * _rng.randf_range(0.8, 1.25)), a + ax * (k + (0.8 if s > 0 else 0.0)) + side * s * (w * 0.5 + 0.35)))
		k += 2.1; i += 1
func _ford(z: TurtleZones, q: Dictionary) -> void:  # bãi cạn: đá bước thẳng hàng qua lòng suối
	var a := _v(q.a); var b := _v(q.b); var mid := (a + b) * 0.5; var w := float(q.w); var st: Array = []
	for i in 4: st.append(Transform3D(Basis(Vector3.UP, _rng.randf_range(-0.4, 0.4)).scaled(Vector3(0.85, 1.0, 0.85)), mid + Vector3(_rng.randf_range(-0.5, 0.5), 0.02, -w * 0.5 + (i + 0.5) * w / 4.0)))
	z.mass("env_stepping_stone", st)

func _step(q: Dictionary) -> void:  # nền bậc trên: mảng cỏ sáng hơn, cho thấy đã lên một nấc
	var pts: PackedVector2Array = PackedVector2Array()
	for p: Array in q.pts: pts.append(Vector2(p[0], p[1]))
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var idx := Geometry2D.triangulate_polygon(pts)
	for i in range(0, idx.size(), 3):
		var tri: Array = [pts[idx[i]], pts[idx[i + 1]], pts[idx[i + 2]]]
		if (tri[1] - tri[0]).cross(tri[2] - tri[0]) < 0.0: tri = [tri[0], tri[2], tri[1]]  # mặt phải ngửa lên
		for v: Vector2 in tri: st.set_uv(v * 0.08); st.set_normal(Vector3.UP); st.add_vertex(Vector3(v.x, float(q.get("y", 0.012)), v.y))
	var m := StandardMaterial3D.new(); m.albedo_color = Color(q.get("color", "#d8d090")); m.albedo_color.a = float(q.get("alpha", 0.22)); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh(root, st.commit(), m, false)

func _posts(q: Dictionary) -> void:  # cọc và dầm của cầu cũ đã gãy: chỗ này từng qua được
	for p: Array in q.at:
		var at := _v(p)
		_box(root, _mat("wood"), Vector3(0.36, 1.35, 0.36), at + Vector3.UP * 0.6, _rng.randf(), _rng.randf_range(-0.18, 0.18), true)
		_box(root, _mat("wood_end"), Vector3(0.4, 0.08, 0.4), at + Vector3.UP * 1.28, 0.4)
	for p: Array in q.get("planks", []):
		_box(root, _mat("wood"), Vector3(0.5, 0.09, 1.5), _v(p) + Vector3.UP * 0.12, _rng.randf_range(-0.5, 0.5), 0.12)
