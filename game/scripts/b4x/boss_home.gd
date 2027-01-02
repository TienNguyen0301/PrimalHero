class_name BossHome
extends StoryHome
## Đêm trùm của chương 2 tới 5: thứ trên lưng thú người chơi dùng để quật ngã nó. Mỗi trùm một trò, không đổi máu hay đòn của trùm.
##   2 Thạch Vương: gai pha lê nó đâm lên ở lại thành trụ, đứng sau trụ thì nó húc vào gai của chính nó.
##   3 Gùm: hai miệng hơi, nó đi hay húc ngang qua miệng đang sáng thì hơi phụt hất nó.
##   4 Hoả Gầm: hai chum nước, chạm là vác, tới gần nó thì tự dội, lửa tắt.
##   5 Tàn Lửa: một chum nước và một cột đá, hai trò đã quen.
const TOP := {2: 4, 3: 5, 4: 6, 5: 6}  # mỗi đêm ngần ấy lần ngã; đêm trùm đầu là 4 (hai cọc, hai tiếng gọi), trùm sau trâu hơn nên đánh lâu hơn
const REST := 12.0        # miệng hơi, chum nước nghỉ ngần này rồi sẵn lại
const HIT := 2.1          # thân nó rộng 1,5: mép chân chạm miệng hơi là dính
const NEAR := 5.2         # cách trùm chừng này thì tự dội
const ICE := Color(0.50, 0.95, 1.0)
const STEAM := Color("#f3e6d2")
var n_: int = 0           # đã ngã mấy lần đêm nay
var vents: Array = []     # [{n, p, mark, cd}]
var jars: Array = []      # [{n, p, mark, cd}]
var held: Node3D          # chum đang trên lưng hero
var _wisp: float = 0.0
var _st: int = 2

static func want() -> bool: return B4x.on("story") and Tribe.stage() in [2, 3, 4, 5] and Tribe.boss_night()
func top() -> int: return int(TOP[_st])
func setup(t: TurtleWorld) -> void:
	tw = t; name = "boss_home"; _st = Tribe.here(); ring = StoryActs.HoldRing.new(); add_child(ring); var s := spots(tw)
	match _st:
		3: for p: Vector3 in s: _vent(p)
		4: for p: Vector3 in s: _jar(p)
		5: _jar(s[0]); _rock(s[1])

## Hai chỗ trống trên đường từ cổng vào lều: xa nhà, xa bếp, xa mép. Cự thú nào cũng tự tìm được, không phải kê tay.
static func spots(w: TurtleWorld) -> Array:
	var tent: Vector3 = w.spot("tent", Vector3(0, 0, -5.4)); var gate: Vector3 = ZoneBuilder.v3(w.gates()["S"].p) * w._w; var mid := tent.lerp(gate, 0.74 if Tribe.here() == 3 else 0.45); var obs: Array = [[tent, 2.9], [w.spot("fire", Vector3(0, 0, -1.3)), 1.9], [w.bell_l, 1.5], [gate, 3.0], [SideGate.place(w) if B4x.on("side") else Vector3(99, 0, 0), 1.3]]
	for q: Dictionary in w._plots: if String(q.id) != "fence": obs.append([w.plot_pos(q.id) - TurtleWorld.BACK, float(Tribe.bld(q.id).col) + (1.0 if Tribe.here() == 5 else 0.35)])
	var all: Array = []
	for i in range(-18, 19):
		for j in range(-44, 45):
			var p := Vector3(i * 0.5, 0, j * 0.5)
			if p.distance_to(mid) > 9.0 or (w.inside(TurtleWorld.BACK + p * 1.12) - TurtleWorld.BACK - p * 1.12).length() > 0.02: continue
			var c := 9.0
			for o: Array in obs: c = minf(c, Vector2(p.x - o[0].x, p.z - o[0].z).length() - float(o[1]))
			all.append([p, p.distance_to(mid) + maxf(0.0, 0.35 - c) * 30.0])
	all.sort_custom(func(a: Array, b: Array) -> bool: return a[1] < b[1]); var out: Array = [all[0][0]]
	for q: Array in all: if (q[0] as Vector3).distance_to(out[0]) > 4.0: out.append(q[0]); break
	return out if out.size() == 2 else [out[0], out[0] + Vector3(0, 0, 3)]

func refill() -> void:
	n_ = 0; _drop()
	for q: Dictionary in vents + jars: q.cd = 0.0
	if _st == 5 and posts.is_empty(): _rock(spots(tw)[1])
	tw._resolid()

# ---------------- trùm ngã ----------------
func _fell(b: NightBoss, how: String) -> void:
	n_ += 1; b.topple(STUN); var at := b.global_position; tw.shake(0.5); Audio.buzz(70)
	if how == "hoi": Audio.sfx("bom_no_to", 0.9); Audio.sfx("no_doc", 0.9, 0.0)
	else: Audio.sfx("nuoc_ban", 1.0); Audio.sfx("bang_vo", 0.5)
	_steam(at, 1.9 if how == "hoi" else 1.5, how == "hoi")
func _steam(p: Vector3, r: float, up: bool) -> void:  # cột hơi trắng cao hơn đầu nó: một cột chính lệch về phía máy quay, chân hơi xoè ra, nước và đá bắn
	var f := FxFine.of(tw); var g := Vector3(p.x, 0.05, p.z); var m := g + Vector3(0, 0, 1.3)
	f.flare(m + Vector3.UP * 1.6, r * 1.7, 0.18, 0.95, Color(1.0, 0.92, 0.80)); f.crown(m, r * 1.15, 0.55, 1.7 if up else 1.0, 1.0, STEAM, 0.0, Vector3.UP, 0.12); f.lamp(m + Vector3.UP * 2.0, 8.0, 0.5, 1.6)
	for i in 6: f.dust(m + Vector3.UP * (0.4 + i * (0.85 if up else 0.5)), 0.5 + i * 0.10, 5, 0.9 + i * 0.25, 1.5 + i * 0.28, 0.90 + i * 0.08, 0.50 - i * 0.03, 0.0, STEAM, 2.6 if up else 1.5, i * 0.05)
	f.dust(g, r * 1.2, 12, 3.8, 1.5, 0.95, 0.50, 0.0, STEAM, 0.4, 0.03); f.sparks(m + Vector3.UP * 1.0, FxTier.count(22), 8.0, 0.085, 0.65, Color(0.85, 0.95, 1.0), Vector2(0.6, 1.6))
	if up: FxImpact.of(tw).debris("da", m + Vector3.UP * 0.4, Vector3.UP, 12, 7.5, 0.34, 1.0, 0.7, 1.6, true)

# ---------------- 2: pha lê của nó ở lại ----------------
func grow(l: Array, hero: Vector3) -> void:  # gai vừa đâm lên: cái gần hero nhất mà không đè hero thì ở lại
	if _st != 2 or n_ + posts.size() >= top() or posts.size() >= 2: return
	var best := Vector3.INF; var bd := 6.5
	for p: Vector3 in l:
		var d := StoryActs._flat(p, hero); var free := d > 1.5 and posts.all(func(q: Dictionary) -> bool: return StoryActs._flat(q.p, p) > 2.6)
		for s: Node3D in tw.structs(): free = free and StoryActs._flat((s as Struct).closest(p), p) > 1.4
		if free and d < bd: bd = d; best = p
	if best == Vector3.INF: return
	var at := Vector3(best.x, 0, best.z) - TurtleWorld.BACK; var n := Node3D.new(); add_child(n); n.position = Vector3(at.x, 0, at.z)
	for q: Array in [[0.0, 0.0, 1.15, 0.2], [0.5, 0.3, 0.72, 1.7], [-0.46, 0.34, 0.62, 3.1]]: var m: Node3D = Data.model("env", "env_quartz").instantiate(); n.add_child(m); m.position = Vector3(q[0], 0, q[1]); m.scale = Vector3.ONE * float(q[2]); m.rotation.y = q[3]; Toon.apply(m, false, 1.5)
	n.scale = Vector3(0.7, 0.05, 0.7); var t := n.create_tween(); t.tween_property(n, "scale", Vector3(1.0, 1.15, 1.0), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(n, "scale", Vector3.ONE, 0.12)
	var mk := FxMark.make(FxMark.TOI, ICE, 1.0, 8); n.add_child(mk); mk.position.y = 0.06; mk.scale = Vector3.ONE * 1.15
	posts.append({"p": TurtleWorld.BACK + n.position, "n": n, "body": _body(n.position), "hp": 1, "i": 9, "ice": true}); tw._resolid()
func hit_post(q: Dictionary, big: bool) -> void:
	if not big: return super(q, big)
	n_ += 1
	if not q.get("ice", false): return super(q, big)
	var at: Vector3 = q.p; posts.erase(q); q.body.queue_free(); q.n.queue_free(); var f := FxFine.of(tw); Audio.sfx("bang_vo", 1.0)
	f.flare(at + Vector3.UP * 1.0, 2.4, 0.16, 1.1, ICE); f.crown(at, 1.7, 0.42, 1.0, 1.0, ICE, 0.0, Vector3.UP, 0.25); f.sparks(at + Vector3.UP * 0.8, FxTier.count(22), 8.0, 0.075, 0.6, ICE); f.dust(at, 0.7, 8, 2.4, 1.1, 0.7, 0.34, 0.0, Color("#cfeaf2")); FxImpact.of(tw).debris("da", at + Vector3.UP * 0.9, Vector3.ZERO, 16, 6.5, 0.36, 1.1, 1.2, 1.0, true, Color("#8fe4f2")); tw._resolid()

# ---------------- 3: miệng hơi ----------------
func _vent(p: Vector3) -> void:
	var n := Node3D.new(); add_child(n); n.position = p; var m: Node3D = Data.model("env", "env_steam_vent").instantiate(); n.add_child(m); m.scale = Vector3(0.62, 0.34, 0.62); Toon.apply(m, false, 1.3)
	var k := FxMark.make(FxMark.TOI, Color(1.0, 0.62, 0.26), 1.0, 10); n.add_child(k); k.position.y = 0.06; k.scale = Vector3.ONE * 1.5; vents.append({"n": n, "p": TurtleWorld.BACK + p, "mark": k, "cd": 0.0})
# ---------------- 4: chum nước ----------------
static var _pot: ArrayMesh
static func pot() -> Node3D:  # chum đất nung miệng loe, thân phình, mặt nước xanh bên trong
	if _pot == null:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var pr := [[0.0, 0.0], [0.30, 0.0], [0.46, 0.22], [0.50, 0.44], [0.42, 0.66], [0.29, 0.78], [0.36, 0.88], [0.30, 0.88], [0.25, 0.76], [0.0, 0.74]]; var n := 12; st.set_smooth_group(-1)
		for i in pr.size() - 1:
			for j in n:
				var a := TAU * j / n; var b := TAU * (j + 1) / n; var v := func(k: int, g: float) -> Vector3: return Vector3(cos(g) * pr[k][0], pr[k][1], sin(g) * pr[k][0])
				var l := [v.call(i, a), v.call(i + 1, a), v.call(i + 1, b), v.call(i, b)]
				for x: int in [0, 2, 1, 0, 3, 2]: st.set_uv(Vector2(float(j) / n, float(i) / pr.size())); st.add_vertex(l[x])
		st.generate_normals(); _pot = st.commit()
	var o := Node3D.new(); Terrain._mesh(o, _pot, Terrain._mat("pot"), true); var c := CylinderMesh.new(); c.top_radius = 0.27; c.bottom_radius = 0.27; c.height = 0.02; c.radial_segments = 14; c.rings = 1; Terrain._mesh(o, c, Terrain.water_mat(false), false).position.y = 0.80
	for y: float in [0.30, 0.58]: var b := TorusMesh.new(); b.inner_radius = 0.44 if y < 0.4 else 0.42; b.outer_radius = b.inner_radius + 0.07; b.rings = 14; b.ring_segments = 5; Terrain._mesh(o, b, Terrain._mat("wood"), false).position.y = y
	return o
func _jar(p: Vector3) -> void:
	var n := Node3D.new(); add_child(n); n.position = p; var m := pot(); m.name = "pot"; n.add_child(m); m.scale = Vector3.ONE * 1.35
	var k := FxMark.make(FxMark.TOI, Color(0.42, 0.86, 1.0), 1.0, 7); n.add_child(k); k.position.y = 0.06; k.scale = Vector3.ONE * 1.2; jars.append({"n": n, "p": TurtleWorld.BACK + p, "mark": k, "cd": 0.0})
func _rock(p: Vector3) -> void:
	var n := Node3D.new(); add_child(n); n.position = p
	for k in 3: Terrain._box(n, Terrain._mat("wall" if k % 2 else "wall2"), Vector3(1.15 - k * 0.14, 0.76, 1.1 - k * 0.14), Vector3(0, 0.38 + k * 0.74, 0), 0.35 * k, 0.04 * (1 - k), true)
	posts.append({"p": TurtleWorld.BACK + p, "n": n, "body": _body(p), "hp": POST_HP, "i": 0})
func _drop() -> void:
	if is_instance_valid(held): held.queue_free()
	held = null
func _take(q: Dictionary) -> void:
	q.cd = REST; held = pot(); var to: Node3D = tw.player._model; to.add_child(held); held.global_position = q.p; Audio.sfx("nuoc_ban", 0.5, 0.2); Audio.buzz(30)
	var t := held.create_tween(); t.tween_property(held, "position", Vector3(0, 2.0, -0.1), 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(held, "scale", Vector3.ONE * 1.1, 0.32)
func _splash(b: NightBoss) -> void:  # dội: chum bay vòng vào lưng nó
	var o := held; held = null; var a := o.global_position; o.reparent(tw); Audio.sfx("nem_vut", 1.0); var t := o.create_tween()
	t.tween_method(func(k: float) -> void:
		if is_instance_valid(b): o.global_position = a.lerp(b.global_position + Vector3.UP * 1.9, k) + Vector3.UP * sin(k * PI) * 1.3; o.rotation.x = k * 5.0, 0.0, 1.0, 0.34)
	t.tween_callback(func() -> void:
		o.queue_free()
		if not is_instance_valid(b) or b.health.dead: return
		FxImpact.of(tw).debris("da", b.global_position + Vector3.UP * 1.8, Vector3.ZERO, 10, 5.0, 0.24, 0.9, 1.0, 1.0, true, Color("#b5653a")); FxFine.of(tw).sparks(b.global_position + Vector3.UP * 1.8, FxTier.count(20), 6.5, 0.085, 0.6, Color(0.55, 0.88, 1.0)); _fell(b, "nuoc"))

# ---------------- mỗi nhịp ----------------
func _physics_process(dt: float) -> void:
	if tw == null or tw.at != "back" or tw.player == null: return
	var b := _live_boss(); var left := n_ < top(); _wisp -= dt
	if held and (tw.cyc.phase != DayCycle.P.NIGHT or tw.player.health.dead): _drop()
	for q: Dictionary in vents:
		q.cd = maxf(0.0, float(q.cd) - dt); var ok: bool = left and q.cd <= 0.0; q.mark.visible = ok
		if ok and _wisp <= 0.0: FxFine.of(tw).dust(q.p + Vector3.UP * 0.35, 0.18, 2, 0.5, 0.55, 1.0, 0.26, 0.0, STEAM, 1.3)
		if ok and b and not b.staggered() and b.flat_dist(q.p) < HIT: q.cd = REST; _fell(b, "hoi")
	for q: Dictionary in jars:
		q.cd = maxf(0.0, float(q.cd) - dt); var ok: bool = left and q.cd <= 0.0; (q.n as Node3D).visible = ok
		if ok and held == null and b and StoryActs._flat(q.p, tw.player.global_position) < 1.35: _take(q)
	if _wisp <= 0.0: _wisp = 0.45
	if held and b and not b.staggered() and held.position.y > 1.9 and b.flat_dist(tw.player.global_position) < NEAR: _splash(b)
	for q: Dictionary in posts.duplicate():  # trụ pha lê đứng lâu quá thì tan, để sân không đầy
		if q.get("ice", false): q["t"] = float(q.get("t", 0.0)) + dt; if q.t > 20.0 and (b == null or b.state != Enemy.St.ATTACK): posts.erase(q); q.body.queue_free(); var t := (q.n as Node3D).create_tween(); t.tween_property(q.n, "scale", Vector3(0.6, 0.02, 0.6), 0.35); t.tween_callback((q.n as Node3D).queue_free); tw._resolid()

func goal() -> Dictionary:
	if tw.cyc.phase != DayCycle.P.NIGHT: return {}
	var b := _live_boss()
	if b == null: return {}
	if b.staggered(): return {"p": b.global_position, "word": "Đánh!", "pic": ["hit"]}
	if held: return {"p": b.global_position, "word": "Dội nước", "pic": ["water"]}
	if n_ >= top(): return {"p": b.global_position, "word": "Đánh!", "pic": ["hit"]}
	var hero := tw.player.global_position; var q := _nearest(jars.filter(func(x: Dictionary) -> bool: return x.cd <= 0.0), hero)
	if not q.is_empty(): return {"p": q.p, "word": "Lấy nước", "pic": ["water"]}
	q = _nearest(vents.filter(func(x: Dictionary) -> bool: return x.cd <= 0.0), b.global_position)
	if not q.is_empty(): return {"p": _behind(q.p, b.global_position, 4.4), "word": "Nhử qua hơi", "pic": ["steam"]}
	q = _nearest(posts, hero)
	if not q.is_empty(): return {"p": _behind(q.p, b.global_position, 1.9), "word": "Nhử vào pha lê" if q.get("ice", false) else "Nhử vào đá", "pic": ["boss"]}
	return {"p": b.global_position, "word": "Đánh!", "pic": ["hit"]}
static func _nearest(l: Array, p: Vector3) -> Dictionary:
	var o := {}
	for q: Dictionary in l: if o.is_empty() or StoryActs._flat(q.p, p) < StoryActs._flat(o.p, p): o = q
	return o
func _behind(p: Vector3, from: Vector3, far: float) -> Vector3:  # chỗ đứng để thứ kia nằm giữa mình và nó; sát mép thì xoay dần
	var d := (p - from) * Vector3(1, 0, 1); d = d.normalized() if d.length() > 0.1 else Vector3.FORWARD; var best := tw.inside(p + d * far); var bd := -1.0
	for a: float in [0.0, 0.35, -0.35, 0.7, -0.7]:
		var q := tw.inside(p + d.rotated(Vector3.UP, a) * far); var k := StoryActs._flat(q, p) - absf(a) * 1.2
		if k > bd: bd = k; best = q
	return best
