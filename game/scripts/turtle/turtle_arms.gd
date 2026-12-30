class_name TurtleArms
extends Node3D
## Trang bị của cự thú: gắn model lên mai, đầu, chân, lưng; ban đêm tự đánh. Mỗi món đổi hẳn một kiểu chống quái.
const RIM := Vector2(8.1, 11.0)  # vành mai ở cỡ 1, đo từ tâm rùa
const SC := 1.25          # cỡ vũ khí lưng, đứng trên cổ rùa sau lều cho dễ thấy
const DIM := Color(0.86, 0.85, 0.88)
var tw: TurtleWorld
var weapon: Node3D          # máy bắn đá hoặc nỏ trên lưng
var _t: Dictionary = {}
var _hp: float = -1.0
var _aim: float = 0.0

static func _bone(t: Turtle, b: String, id: String, p: Vector3, bs: Basis) -> void:
	var sk: Skeleton3D = t.model.find_children("*", "Skeleton3D", true, false)[0]; var i := sk.find_bone(b)
	if i < 0: return
	var a := BoneAttachment3D.new(); sk.add_child(a); a.bone_name = b; var o: Node3D = Data.model("env", id).instantiate(); a.add_child(o); Toon.apply(o, false, 0.9, true, DIM); var rel := Transform3D.IDENTITY; var n: Node = sk
	while n != t.model: rel = (n as Node3D).transform * rel; n = n.get_parent()
	o.transform = (rel * sk.get_bone_global_rest(i)).affine_inverse() * Transform3D(bs, p); t.worn.append(a)

static func wear(t: Turtle) -> void:  # toạ độ trong model rùa: đầu ở +Z, trái phải theo X
	for n in t.worn: n.queue_free()
	t.worn.clear()
	if not t.bd.is_empty(): _wear_on(t, t.bd.wear, Progress.s.tworn); return
	t.look(String(Progress.s.look.shell)); var w: Dictionary = Progress.s.tworn
	match String(w.head):
		"head_horn": _bone(t, "Head", "tg_horn", Vector3(0, 8.05, 14.4), Basis.from_scale(Vector3.ONE * 1.5))
		"head_crown": _bone(t, "Head", "tg_crown", Vector3(0, 7.9, 13.9), Basis.from_scale(Vector3.ONE * 1.9))
	if w.feet != "":
		for b: String in ["FL", "FR", "BL", "BR"]:
			var s := 1.0 if b.ends_with("L") else -1.0; _bone(t, b + "_Low", "tg_cuff_spike" if w.feet == "feet_spike" else "tg_cuff_stone", Vector3(8.1 * s, 2.5, 7.4 if b.begins_with("F") else -7.4), Basis.from_scale(Vector3.ONE * 2.25))
	if w.shell != "":
		var spike: bool = w.shell == "shell_spike"; var n := 14 if spike else 10
		for i in n:
			var a := TAU * (i + 0.5) / n
			if absf(angle_difference(a, -PI / 2)) < 0.35 or absf(angle_difference(a, PI / 2)) < 0.30: continue  # chừa đuôi và cổ
			var o: Node3D = Data.model("env", "tg_spike" if spike else "tg_plate").instantiate(); t.model.add_child(o); Toon.apply(o, false, 0.9, true, DIM); o.position = Vector3(cos(a) * RIM.x, 5.35 if spike else 4.7, sin(a) * RIM.y); o.rotation.y = atan2(cos(a) / RIM.x, sin(a) / RIM.y); o.scale = Vector3.ONE * (1.15 if spike else 1.05); t.worn.append(o)

const RING := {"feet_spike": 1.06, "feet_stone": 1.42}  # lòng vòng chân ở cỡ 1
static func _wear_on(t: Turtle, q: Dictionary, w: Dictionary) -> void:  # con khác Cụ Rùa: chỗ gắn đo sẵn trong beasts.json, tính bằng tools/gan_do
	if w.head != "": var h: Array = q.horn if w.head == "head_horn" else q.crown; _bone(t, "Head", "tg_horn" if w.head == "head_horn" else "tg_crown", Vector3(h[0], h[1], h[2]), Basis(Vector3.RIGHT, float(h[4])).scaled(Vector3.ONE * float(h[3])))
	if w.feet != "":
		for f: Array in q.feet:
			var k := 1.0 / float(RING[w.feet]); var b := ("F" if f[2] > 0 else "B") + ("L" if f[0] > 0 else "R"); _bone(t, b + "_Foot", Data.tgear.items[w.feet].icon, Vector3(f[0], f[1], f[2]), Basis.from_scale(Vector3(float(f[3]) * k, (float(f[3]) + float(f[4])) * 0.42 * k, float(f[4]) * k)))
	if w.shell != "":
		var o: Node3D = Data.model("env", Data.tgear.items[w.shell].icon).instantiate(); var mi: MeshInstance3D = Toon.meshes(o)[0]; var src := mi.mesh; var st := SurfaceTool.new()  # gộp cả vành thành một lưới, chỉ vẽ một lượt
		for r: Array in (q.spike if w.shell == "shell_spike" else q.plate): st.append_from(src, 0, Transform3D(Basis(Vector3.UP, float(r[3])).scaled(Vector3.ONE * 1.3), Vector3(r[0], r[1], r[2])) * mi.transform)
		mi.transform = Transform3D.IDENTITY; mi.mesh = st.commit(); mi.mesh.surface_set_material(0, src.surface_get_material(0)); t.model.add_child(o); Toon.apply(o, false, 0.9, true, DIM); t.worn.append(o)

func dress() -> void:
	wear(tw.ride)
	if weapon: weapon.queue_free(); weapon = null
	var id: String = Progress.s.tworn.back
	if id == "": return
	weapon = Data.model("env", Data.tgear.items[id].icon).instantiate(); add_child(weapon); Toon.apply(weapon, false, 0.9); weapon.position = Vector3(0, 0.5, -10.0 * tw._w); weapon.scale = Vector3.ONE * SC; weapon.rotation.y = PI
	if not tw._bd.is_empty(): var p: Array = tw._bd.wear.arm; weapon.position = Vector3(p[0], p[1], p[2]); weapon.scale = Vector3.ONE * float(p[3])

func ready_night() -> void:
	_t = {"head": 5.0, "feet": 6.0, "back": 1.0}; _hp = -1.0
	var h := tw.tent.health; h.max_hp = Progress.tent_hp(); h.hp = h.max_hp; h.changed.emit()

func climb_k() -> float: return float(Data.tgear.items.shell_plate.climb) if Progress.tg_on("shell_plate") else 1.0
func _dmg(id: String) -> float: return float(Data.tgear.items[id].dmg) * Progress.tg_k(id)
func _live(all: bool = false) -> Array: return tw.enemies.filter(func(e: Enemy) -> bool: return is_instance_valid(e) and not e.health.dead and (all or not e.hidden_now))

func climbed(e: NightEnemy) -> void:  # vừa lên tới mặt lưng
	if not Progress.tg_on("feet_spike") or e.def.get("boss", false): return
	var h := e.health; var k := (1.35 if h.status.has("freeze") else 1.0) * h.guard / (1.0 + h.armor / 100.0)  # giống cách Health.hit tính giáp, giòn, khiên
	var base := minf(h.max_hp * float(Data.tgear.items.feet_spike.part) * Progress.tg_k("feet_spike"), BeastPower.pct_room(e, tw.night_t) / k); var before := h.hp
	if base * k >= 1.0: h.hit(base, 1.0, 1.0, false, "", "skill"); BeastPower.pct_took(e, before - h.hp)
	tw.vfx.burst(e.global_position + Vector3.UP * 0.4, Color("#f0dcb0"), 8, 4.5); tw.vfx.impact(e.global_position + Vector3.UP * e.mid, false)

func tick(dt: float) -> void:
	for k: String in _t: _t[k] = float(_t[k]) - dt
	var w: Dictionary = Progress.s.tworn
	if w.shell == "shell_spike": _thorn()
	if w.head != "" and float(_t.get("head", 1.0)) <= 0.0:
		_t.head = 1.0
		if (_horn() if w.head == "head_horn" else _frost()): _t.head = float(Data.tgear.items[w.head].every)
	if w.feet == "feet_stone" and float(_t.get("feet", 1.0)) <= 0.0: _t.feet = float(Data.tgear.items.feet_stone.every) if _stomp() else 1.0
	if w.back != "" and weapon:
		weapon.rotation.y = lerp_angle(weapon.rotation.y, _aim, 1.0 - exp(-8.0 * dt))
		if float(_t.get("back", 1.0)) <= 0.0: _t.back = float(Data.tgear.items[w.back].every) if (_boulder() if w.back == "back_catapult" else _bolt()) else 0.4

func _thorn() -> void:  # lều hay rào vừa mất máu thì con đứng sát nhất bị đâm
	var now := 0.0
	for s in tw.structs(): now += s.health.hp if s.id == "tent" or s == tw.fences[0] else 0
	if _hp >= 0.0 and now < _hp:
		var best: Enemy = null; var bd := 2.6
		for s in tw.structs():
			for e: Enemy in _live():
				var d := s.closest(e.global_position).distance_to(e.global_position)
				if d < bd: bd = d; best = e
		if best:
			best.health.hit(_dmg("shell_spike"), 1.0, 1.0, false, "", "skill"); best.knock(tw.tent.global_position, 0.5)
			for i in 4: tw.vfx.line(best.global_position + Vector3(randf_range(-0.4, 0.4), 0.0, randf_range(-0.4, 0.4)), Vector3.UP * randf_range(4.0, 6.5), 0.8, 0.13, 0.28, Color("#ffeec4"))
	_hp = now

func _crowd(list: Array, r: float) -> Enemy:  # con có nhiều đồng bọn quanh mình nhất
	var best: Enemy = null; var bn := 0
	for e: Enemy in list:
		var n := list.filter(func(q: Enemy) -> bool: return q.flat_dist(e.global_position) < r).size()
		if n > bn: bn = n; best = e
	return best

func _horn() -> bool:  # húc về phía đông quái nhất
	var c := _crowd(_live(), 4.0)
	if c == null: return false
	var p := c.global_position; tw.ride.act("call"); tw.ride.gaze(p, 1.6); tw.shake(0.4); Audio.sfx("bom_no_to", 0.8); Audio.buzz(40); tw.vfx.ring(p, 4.4, Color("#ffd35a")); tw.vfx.burst(p, Color("#e8dcc4"), 24, 7.5)
	var from := TurtleWorld.BACK + Vector3(0, 1.4, -11.0 * tw._w)
	for i in 5: tw.vfx.trail(from.lerp(p, i / 5.0) + Vector3.UP * 0.8, from.lerp(p, (i + 1) / 5.0) + Vector3.UP * 0.8, Color(1.0, 0.85, 0.4, 0.9), 0.9 - i * 0.1)
	for e: Enemy in _live():
		if e.flat_dist(p) < 4.4: e.health.hit(_dmg("head_horn"), 1.0, 1.0, false, "", "skill"); e.knock(from, 3.2)
	return true

func _frost() -> bool:
	var l := _live()
	if l.size() < 2 and tw.boss == null or l.is_empty(): return false
	tw.ride.act("call"); Audio.sfx("bom_no", 0.6); tw.vfx.ring(TurtleWorld.BACK, 9.5 * tw._w, Color("#9fe8ff")); tw.shake(0.15)
	for e: Enemy in l: e.health.hit(_dmg("head_crown"), 1.0, 1.0, false, "freeze", "skill"); tw.vfx.burst(e.global_position + Vector3.UP * e.mid, Color("#c8f4ff"), 10, 4.0)
	return true

func _stomp() -> bool:  # dậm chân: con đang leo rơi xuống, con trên lưng lùi ra
	var l := _live(true)
	if l.is_empty(): return false
	tw.shake(0.45); Audio.sfx("rua_buoc", 1.0); Audio.buzz(35); tw.vfx.ring(TurtleWorld.BACK, 9.0 * tw._w, Color("#d8c8a0"))
	for e: Enemy in l:
		if e.def.get("boss", false): continue
		if e.hidden_now and e is NightEnemy: (e as NightEnemy).slip()
		elif not e.hidden_now: e.health.hit(_dmg("feet_stone"), 1.0, 1.0, false, "", "skill"); e.knock(tw.tent.global_position, 1.8)
	return true

func _shoot_from() -> Vector3: return weapon.global_position + Vector3.UP * 1.9
func _boulder() -> bool:
	var e := _crowd(_live(), 2.6); var p := tw._free_proj()
	if e == null or p == null: return false
	var from := _shoot_from(); var d := e.global_position - from; _aim = atan2(d.x, d.z); p.from_enemy = false; p.ally = true; p.hot = true; p.power = 1.0; p.fire("", "wp_stone_boulder", from, e.global_position + Vector3.UP * 0.4, 12.0, 2.6, e); Audio.sfx("nem_vut", 0.6); _punch()
	var t := get_tree().create_timer(p._dur, false); var r := float(Data.tgear.items.back_catapult.radius); var last: Vector3 = e.global_position; var who := e.get_instance_id()  # giữ mã chứ không giữ con quái: nó chết trước khi đá rơi thì engine báo lỗi lambda
	t.timeout.connect(func() -> void:
		if not is_inside_tree() or tw.cyc.phase != DayCycle.P.NIGHT: return
		var q: Vector3 = (instance_from_id(who) as Node3D).global_position if is_instance_id_valid(who) else last; tw.vfx.ring(q, r, Color("#ffb04a")); tw.vfx.burst(q + Vector3.UP * 0.3, Color("#a89a86"), 16, 6.0); tw.shake(0.12); Audio.sfx("bom_no", 0.5)
		for z: Enemy in _live():
			if z.flat_dist(q) < r: z.health.hit(_dmg("back_catapult"), 1.0, 1.0, false, "", "skill"); z.knock(q, 0.8))
	return true

func _bolt() -> bool:  # tên bay thẳng, xuyên hết hàng
	var l := _live()
	if l.is_empty(): return false
	var from := _shoot_from(); from.y = 0.9; var best := Vector3.ZERO; var hit: Array = []
	for e: Enemy in l:
		var d := e.global_position - from; d.y = 0; d = d.normalized(); var on := l.filter(func(q: Enemy) -> bool: return _inline(q.global_position - from, d))
		if on.size() > hit.size(): hit = on; best = d
	_aim = atan2(best.x, best.z); var end := from + best * 19.0; tw.vfx.trail(from, end, Color(0.55, 1.0, 0.94, 0.95), 0.45); tw.vfx.trail(from, end, Color(1, 1, 1, 0.95), 0.16); Audio.sfx("nem_vut", 0.7); _punch()
	for e: Enemy in hit: e.health.hit(_dmg("back_ballista"), 1.0, 1.0, false, "", "skill"); tw.vfx.impact(e.global_position + Vector3.UP * e.mid, false)
	return true

func _inline(o: Vector3, d: Vector3) -> bool:
	o.y = 0; return absf(o.cross(d).y) < 0.9 and o.dot(d) > 0.0
func _punch() -> void:
	var s := Vector3.ONE * (SC if tw._bd.is_empty() else float(tw._bd.wear.arm[3])); var t := create_tween(); t.tween_property(weapon, "scale", Vector3(s.x * 1.10, s.x * 0.86, s.x * 1.10), 0.06); t.tween_property(weapon, "scale", Vector3.ONE * s.x, 0.20)
