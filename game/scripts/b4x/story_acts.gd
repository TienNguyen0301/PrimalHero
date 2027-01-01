class_name StoryActs
extends Node3D
## Việc riêng của ngày 4 tới 7 trên đất săn (chủ: Level). StoryDay giữ chuỗi bước và gọi vào đây cho các kiểu bước trong TYPES:
##   cage {at, r}: lồng nhốt Bụp, đứng cạnh một nhịp thì mở; từ đó Bụp chạy theo và tự ném đá.
##   chase {from, to, gap, k, halls: [[x, z]], into}: Vua Sừng Đá húc vỡ vách phía sau rồi rượt; đứng cạnh đá tảng HALL giây thì ôm được.
##   smash {at: [...], door: {id, p}, hill}: đập mấy cụm đá sáng, tuỳ thứ tự; mỗi cụm thắp một ấn, đủ thì cửa đá mở.
##   choice {a: [x, z], b: [x, z], statue}: a là con non, b là trụ đá; đứng cạnh thứ nào một nhịp là chọn thứ ấy.
##   heart {at, r}: ba con non đang sưởi quanh Đá Tim; nhấc đá lên thì ánh trên lưng chúng tắt dần.
## Mọi việc "đứng một nhịp" dùng chung _hold: rời ra là tụt về, không bấm nút.
const TYPES := ["cage", "chase", "smash", "choice", "heart"]
const HALL := 2.4          # giây ôm tảng đá trong hốc
const TEAL := Color("#5cf0e0")
const WARM := Color(1.0, 0.66, 0.26)
var sd: StoryDay
var tw: TurtleWorld
var ter: Terrain
var ring: HoldRing
var _h: Dictionary = {}    # đang đứng chờ: {id, t}
var _hp: Vector3
var _rng := RandomNumberGenerator.new()
# lồng
var _cage_at := Vector3.INF
var _sign: Sprite3D
var _call_t: float = 0.0
var _throw_t: float = 1.0
# rượt đuổi
var run: Dictionary = {}
var _halls: Array = []     # [{p, n, halo}]
var _fill: MultiMesh
var _fq: Array = []        # đá đang rơi: [ô, xform đích, t]
var _fn: int = 0
var load_: Node3D          # thứ đang vác trên lưng hero
# đập đá, cửa
var _gems: Array = []      # [{n: nút mỏ, halo, lit}]
var _door: Dictionary = {}
var _seals: Array = []
var _hill: Node3D
var _eye: Node3D
var _shut: float = 0.0
# lựa chọn
var _pick: Dictionary = {}
var cub: Node3D            # con non đang theo
var _cub_ap: AnimationPlayer
# ổ
var nest: Dictionary = {}

func setup(s: StoryDay, z: TurtleZones) -> void:
	sd = s; tw = s.tw; ter = s.terrain; _rng.seed = 97; name = "acts"
	ring = HoldRing.new(); add_child(ring)
	for q: Dictionary in s.steps:
		match String(q.type):
			"cage": _make_cage(q, z)
			"chase": _make_chase(q, z)
			"smash": _make_smash(q, z)
			"choice": _make_choice(q, z)
			"heart": _make_heart(q, z)

static func _v(a: Array) -> Vector3: return Vector3(float(a[0]), 0, float(a[1]))
static func _flat(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
func _model(parent: Node3D, kind: String, id: String, p: Vector3, sc: float, yaw: float = 0.0, tint: Color = Color.WHITE, glow: float = 0.8, unique: bool = false) -> Node3D:
	var n: Node3D = Data.model(kind, id).instantiate(); parent.add_child(n); n.position = p; n.scale = Vector3.ONE * sc; n.rotation.y = yaw
	n.set_meta("mats", Toon.apply(n, unique, glow, true, tint)); return n
static func _play(n: Node3D, clip: String, sp: float = 1.0) -> AnimationPlayer:
	var ap := Toon.anim(n)
	if ap and ap.has_animation(clip): Toon.loops(ap, [clip]); ap.play(clip, 0.15, sp)
	return ap
func _mark(ic: String, p: Vector3, size: float) -> Sprite3D:  # hình nổi trên một vật
	var m := Sprite3D.new(); m.texture = Data.icon(ic); m.billboard = BaseMaterial3D.BILLBOARD_ENABLED; m.no_depth_test = true; m.render_priority = 6; m.pixel_size = size / maxf(1.0, m.texture.get_width()); add_child(m); m.position = p; return m

## Đứng cạnh một chỗ: trả true đúng một lần khi đủ giờ. Đang bị rượt hay đang đánh vẫn tính.
func _hold(id: String, at: Vector3, r: float, sec: float, p: Vector3, dt: float, size: float = 1.5) -> bool:
	if _flat(p, at) > r:
		if _h.get("id", "") == id: _h = {}; ring.off()
		return false
	if _h.get("id", "") != id: _h = {"id": id, "t": 0.0}; Audio.sfx("chat_go", 0.3)
	_h.t = float(_h.t) + dt; ring.put(at, size, clampf(float(_h.t) / sec, 0.0, 1.0))
	if float(_h.t) < sec: return false
	_h = {}; ring.off(); return true
func held(id: String) -> float: return float(_h.t) if _h.get("id", "") == id else 0.0

# ---------------- StoryDay gọi vào ----------------
func goal(s: Dictionary, o: Dictionary) -> void:
	o.type = String(s.type)
	if o.type == "smash": o.n = _gems.size(); o.have = lit()
func aim(s: Dictionary, p: Vector3) -> Dictionary:
	if not _h.is_empty() or float(nest.get("t", -1.0)) >= 0.0: return {}  # đang giữ chân ở đúng chỗ, hoặc đang xem cảnh: cất mũi tên và vòng đích, chừa vòng tiến độ
	match String(s.type):
		"cage", "heart": return {"p": _v(s.at)}
		"smash":
			var best := Vector3.INF
			for g: Dictionary in _gems:
				if int(g.n.left) > 0 and (best == Vector3.INF or _flat(g.n.p, p) < _flat(best, p)): best = g.n.p
			return {"p": best} if best != Vector3.INF else {"p": _v(s.door.p) + Vector3(0, 0, 2.5)}
		"chase": return {"p": _v(s.out)} if p.z > float(s.to) else {}  # qua cửa hẻm rồi: đang xem nó đâm vào đống đá, cất mũi tên
	return {}  # lựa chọn: hai bên đều sáng, không mũi tên nào đẩy về một phía
func step(s: Dictionary, p: Vector3, dt: float) -> bool:  # true: bước này xong
	match String(s.type):
		"cage":
			if not is_instance_valid(tw._cage): return true
			if _hold("cage", _cage_at, float(s.get("r", 2.7)), 0.8, p, dt, 1.9): open_cage(Vector3.ZERO); return true
		"chase": return _chase(s, p, dt)
		"smash": return _door.is_empty() or _door.get("open", false)
		"choice": return _choose(s, p, dt)
		"heart": return _nest(s, p, dt)
	return false
func tick(dt: float, p: Vector3) -> void:  # mỗi nhịp, dù đang ở bước nào
	if _cage_at != Vector3.INF: _caged(dt, p)
	_gem(dt, p); _breath(dt, p); _falls(dt)
	if not _pick.is_empty(): _pick_idle(p)
	if is_instance_valid(cub): follow(cub, _cub_ap, p, dt)
	if not nest.is_empty(): _nest_idle(dt)
func on_board() -> void:
	if is_instance_valid(load_): load_.queue_free()
	load_ = null

# ---------------- ngày 4: lồng và Bụp ----------------
func _make_cage(s: Dictionary, z: TurtleZones) -> void:
	_cage_at = _v(s.at); tw._cage = z.put("env_cage", _cage_at, 0.35, 1.15, 0.9); z.keep(_cage_at, 3.4); tw._make_bup(tw.hunt, _cage_at, "bup")
	# tấm gỗ khắc hình người trên lồng: có ai đó đã đóng cái lồng này. Không ai nói ra.
	var b := Node3D.new(); tw._cage.add_child(b); b.position = Vector3(0, 1.05, 1.12); b.rotation.x = -0.35
	Terrain._box(b, Terrain._mat("wood_end"), Vector3(0.95, 0.72, 0.09), Vector3.ZERO)
	for x: float in [-0.25, 0.08, 0.34]:
		var k := 1.0 if x < 0.3 else 0.62; var head := SphereMesh.new(); head.radius = 0.075 * k; head.height = 0.15 * k; head.radial_segments = 8; head.rings = 4
		Terrain._mesh(b, head, Terrain._mat("crack"), false).position = Vector3(x, 0.19 * k, 0.05)
		for q: Array in [[Vector3(0.05, 0.24, 0.03), Vector3(0, 0.0, 0), 0.0], [Vector3(0.24, 0.045, 0.03), Vector3(0, 0.05, 0), 0.0], [Vector3(0.045, 0.22, 0.03), Vector3(-0.055, -0.2, 0), -0.3], [Vector3(0.045, 0.22, 0.03), Vector3(0.055, -0.2, 0), 0.3]]:
			Terrain._box(b, Terrain._mat("crack"), (q[0] as Vector3) * k, Vector3(x, 0, 0.05) + (q[1] as Vector3) * k, 0.0, float(q[2]))
	_sign = _mark("warn", _cage_at + Vector3.UP * 4.1, 1.7); _sign.visible = false
func _caged(dt: float, p: Vector3) -> void:
	if is_instance_valid(tw._cage):
		var far := _flat(p, _cage_at); var fight: bool = tw.in_fight(); _call_t -= dt
		if _call_t <= 0.0 and not fight:  # kêu theo nhịp; càng gần càng thưa, tới nơi thì chỉ lắc lồng
			_call_t = 2.6; _sign.visible = true; _sign.scale = Vector3.ONE * 0.2
			var t := _sign.create_tween(); t.tween_property(_sign, "scale", Vector3.ONE * 1.1, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_interval(0.7); t.tween_property(_sign, "scale", Vector3.ONE * 0.01, 0.2)
			if far < 34.0: Audio.sfx("pet_khi_keu", clampf(1.1 - far / 40.0, 0.25, 0.9), 0.25)
			var c: Node3D = tw._cage; var w := c.create_tween()
			for a: float in [0.07, -0.06, 0.04, 0.0]: w.tween_property(c, "rotation:z", a, 0.07)
			if far < 20.0: FxFine.of(tw).dust(_cage_at, 1.1, 5, 1.0, 0.7, 0.5, 0.3)
		return
	if not is_instance_valid(tw.bup): return
	_throw_t -= dt  # Bụp thấy quái gần là ném, không cần ai bảo
	if _throw_t > 0.0: return
	var e := tw.enemies.filter(func(q: Enemy) -> bool: return is_instance_valid(q) and not q.health.dead and q.state != Enemy.St.IDLE and q.flat_dist(tw.bup.global_position) < 9.0)
	if e.is_empty(): return
	e.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.flat_dist(tw.bup.global_position) < b.flat_dist(tw.bup.global_position))
	var pr := tw._free_proj()
	if pr == null: return
	var at: Vector3 = tw.bup.global_position + Vector3.UP * 1.2; var d: Vector3 = (e[0] as Enemy).global_position - at
	_throw_t = 1.5; tw.bup_busy = 0.55; tw.bup.rotation.y = atan2(d.x, d.z); tw._bup_ap.play("Throw", 0.05, 1.7)
	pr.from_enemy = false; pr.ally = true; pr.hot = false; pr.power = 12.0; pr.fire("", "wp_pebble", at, (e[0] as Enemy).global_position + Vector3.UP * (e[0] as Enemy).mid, 15.0, 0.8, e[0]); Audio.sfx("nem_vut", 0.4)
func open_cage(d: Vector3) -> void:  # d: hướng bị húc; ZERO là tự tay mở
	if not is_instance_valid(tw._cage): return
	var c: Node3D = tw._cage; var at := _cage_at + Vector3.UP; var im := FxImpact.of(tw); var f := FxFine.of(tw)
	im.debris("go", at, d, 16, 6.0, 0.62, 1.2, 1.0, 0.9, true); im.debris("go", at + Vector3.UP * 0.8, d, 10, 4.5, 0.30, 1.0, 1.0, 1.0); f.dust(_cage_at, 1.2, 12, 2.6, 1.5, 0.8, 0.42); f.flare(at, 2.0, 0.13, 1.0)
	tw.shake(0.3); Audio.sfx("do_go", 1.0); Audio.sfx("jingle_mo_khoa", 0.9); Audio.buzz(40); _sign.visible = false
	tw._unblock(c.position); c.queue_free(); tw._cage = null; tw.count("rescue", "bup", 1); Story.mark("cuu_bup")
	if is_instance_valid(tw.bup): tw.bup_busy = 1.5; tw._bup_ap.play("Celebrate", 0.1); tw.vfx.burst(tw.bup.global_position + Vector3.UP * 1.6, Color("#ffd35a"), 14, 4.0)

static func follow(n: Node3D, ap: AnimationPlayer, p: Vector3, dt: float) -> void:
	var to := p - n.global_position; to.y = 0.0
	if to.length() > 15.0: n.global_position = p + Vector3(1.2, 0, 2.6); return
	if to.length() > 2.1:
		n.global_position += to.normalized() * minf(4.7 * dt, to.length() - 2.0); n.rotation.y = lerp_angle(n.rotation.y, atan2(to.x, to.z), 1.0 - exp(-9.0 * dt))
		if ap and ap.current_animation != "run": ap.play("run", 0.12, 1.3)
	elif ap and ap.current_animation != "idle": ap.play("idle", 0.2)
func carry(n: Node3D, size: float, y: float = 2.15) -> void:  # vật đang nằm dưới đất bay lên lưng hero
	var from := n.global_position; var to: Node3D = tw.player._model; n.get_parent().remove_child(n); to.add_child(n); n.global_position = from; load_ = n
	var t := n.create_tween(); t.tween_property(n, "position", Vector3(0, y, -0.45), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(n, "scale", Vector3.ONE * size, 0.45)
	Audio.sfx("jingle_mo_khoa", 0.8); Audio.buzz(35)

# ---------------- ngày 5: hẻm đá lở ----------------
func _make_chase(s: Dictionary, z: TurtleZones) -> void:
	for a: Array in s.halls:
		var p := _v(a); var n := _model(self, "weapons", "wp_stone_boulder", p, 2.1); n.position.y = 0.55; z.keep(p, 2.4)
		_halls.append({"p": p, "n": n, "halo": StoryDay._halo(self, Color(1.0, 0.82, 0.40, 0.55), 3.4, p + Vector3.UP * 0.5, false), "ic": _mark("stone", p + Vector3.UP * 2.6, 1.1)})
	_fill = MultiMesh.new(); _fill.transform_format = MultiMesh.TRANSFORM_3D; var src := Terrain.merged(self, "env_boulder_moss", [Transform3D.IDENTITY], true, Color(1.0, 0.94, 0.88)); var mi: MeshInstance3D = src[0]
	_fill.mesh = mi.mesh; _fill.instance_count = 96; _fill.visible_instance_count = 0; var o := MultiMeshInstance3D.new(); o.multimesh = _fill; o.material_override = mi.material_override if mi.material_override else mi.get_surface_override_material(0); add_child(o); o.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 30, 120)); mi.queue_free()

## Vua Sừng Đá bằng model thật, đầu sừng trái mẻ đúng chỗ mảnh nhặt ở ngày 2.
static func king(parent: Node3D, sc: float, tint: Color = Color.WHITE) -> Node3D:
	var o := Node3D.new(); parent.add_child(o); var m: Node3D = Data.model("creatures", "boss_stonehorn_king").instantiate(); o.add_child(m); m.scale = Vector3.ONE * sc; chip(m); o.set_meta("mats", Toon.apply(m, true, 0.9, true, tint)); o.set_meta("model", m); o.set_meta("ap", Toon.anim(m)); return o
static var _cut: Dictionary = {}
static func chip(m: Node3D) -> void:  # gãy ngọn sừng trái: dồn các đỉnh ở ngọn về mặt gãy, không thêm lưới nào
	for q in Toon.meshes(m):
		if not _cut.has(q.mesh):
			var am := ArrayMesh.new(); var src := q.mesh as ArrayMesh
			if src == null: continue
			for i in src.get_surface_count():
				var a := src.surface_get_arrays(i); var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var box := src.get_aabb(); var y := box.position.y + box.size.y * 0.855; var x := box.position.x + box.size.x * 0.66
				for k in vs.size():
					if vs[k].x > x and vs[k].y > y: vs[k] = Vector3(vs[k].x - (vs[k].y - y) * 0.35, y + 0.05 * sin(vs[k].z * 31.0 + vs[k].x * 17.0), vs[k].z)
				a[Mesh.ARRAY_VERTEX] = vs; am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, src.surface_get_format(i) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS); am.surface_set_material(i, src.surface_get_material(i))
			_cut[q.mesh] = am
		q.mesh = _cut[q.mesh]

func _chase(s: Dictionary, p: Vector3, dt: float) -> bool:
	if run.is_empty():
		run = {"z": float(s.from), "t": 0.0, "beat": 0, "stun": 0.0, "row": float(s.from) + 4.0, "hits": 0, "end": -1.0}
		var k := king(self, 0.92); run["k"] = k; k.position = Vector3(float(s.side), 0, float(s.from)); k.rotation.y = -PI * 0.5; k.visible = false
		tw.rumble.emit(0.8); tw.shake(0.5); Audio.sfx("rua_buoc", 1.0, 0.0); Audio.sfx("da_roi", 0.9); Audio.buzz(80)
	var t: float = float(run.t) + dt; run["t"] = t; var kg: Node3D = run.k; var ap: AnimationPlayer = kg.get_meta("ap"); var f := FxFine.of(tw); var im := FxImpact.of(tw)
	if float(run.end) >= 0.0: return _shut_in(s, dt)
	if t < 1.9:  # vách phía sau vỡ tung, nó chui ra, gầm
		sd.look = Vector3(p.x * 0.5, 0, minf(p.z + 4.5, float(s.from) - 3.0))
		if t >= 0.55 and int(run.beat) == 0:
			run["beat"] = 1; kg.visible = true; var at := Vector3(float(s.side), 1.5, float(s.from)); im.debris("tang", at, Vector3(-signf(float(s.side)), 0, 0), 16, 9.0, 0.95, 1.5, 0.9, 0.7, true); f.dust(at * Vector3(1, 0, 1), 1.6, 18, 4.0, 2.6, 1.2, 0.5); f.flare(at, 3.2, 0.15, 1.1); tw.shake(0.7); Audio.sfx("vo_da", 1.0); Audio.sfx("bom_no_to", 0.9); Audio.buzz(90); _wake_play(ap, "charge", 1.4)
		if t >= 0.55:
			var u := clampf((t - 0.55) / 0.55, 0.0, 1.0); kg.position.x = lerpf(float(s.side), 0.0, smoothstep(0.0, 1.0, u)); kg.rotation.y = lerp_angle(-PI * 0.5 * signf(float(s.side)), PI, smoothstep(0.5, 1.0, u))
		if t >= 1.15 and int(run.beat) == 1: run["beat"] = 2; _wake_play(ap, "stomp", 1.5); Audio.sfx("boss_xuat_hien", 1.0, 0.0); tw.shake(0.5)
		return false
	sd.look = Vector3.INF
	var z: float = run.z; var goal_z := maxf(p.z + 1.9, float(s.to) + 1.0); run["stun"] = maxf(0.0, float(run.stun) - dt)
	if float(run.stun) <= 0.0:
		z = maxf(goal_z, z - Progress.move_speed() * float(s.get("k", 0.82)) * dt * (1.25 if z - p.z > 13.0 else 1.0)); run["z"] = z  # tụt quá xa thì nó tăng tốc: lúc nào cũng thấy nó phía sau
		_wake_play(ap, "charge", 1.35); kg.position = Vector3(lerpf(kg.position.x, clampf(p.x * 0.6, -2.0, 2.0), 1.0 - exp(-3.0 * dt)), 0, z); kg.rotation.y = PI + sin(t * 7.0) * 0.05
		if Engine.get_physics_frames() % 18 == 0: f.dust(kg.position, 1.2, 5, 1.6, 1.3, 0.6, 0.4); tw.shake(0.09); Audio.sfx("rua_buoc", 0.45, 0.1)
		if z <= p.z + 2.0: _caught(p, kg)
	while z < float(run.row) - 5.0:  # sau lưng nó vách sập kín
		run["row"] = float(run.row) - 1.35
		for x: float in [-3.0, 0.0, 3.0]: _drop(Vector3(x + _rng.randf_range(-0.9, 0.9), 0, float(run.row) + _rng.randf_range(-0.4, 0.4)), _rng.randf_range(0.75, 1.15))
	if _rng.randf() < dt * 2.4:  # hai mép vách rơi vụn ngay cạnh hero: hẻm đang sập
		var sd_ := -1.0 if _rng.randf() < 0.5 else 1.0; var q := Vector3(sd_ * 4.3, 2.2, p.z + _rng.randf_range(-7.0, 1.0)); im.debris("da", q, Vector3(-sd_, 0, 0), 4, 2.5, 0.28, 0.9, 0.8, 0.3)
	if absf(p.x) < 11.0 and p.z > z - 0.9 and p.z < z + 4.0: tw.player.global_position.z = z - 0.9
	for h: Dictionary in _halls:
		if h.has("got") or load_ != null: continue
		var n: Node3D = h.n
		if _hold("hall%d" % _halls.find(h), h.p, 2.0, HALL, p, dt, 1.8):
			h["got"] = true; h.halo.visible = false; h.ic.visible = false; Story.mark("da_tang"); carry(n, 1.35)
			for o: Dictionary in _halls: if not o.has("got"): o.ic.visible = false
		else:
			var k := held("hall%d" % _halls.find(h)) / HALL; n.position = (h.p as Vector3) + Vector3(sin(t * 46.0) * 0.05 * k, 0.55 + 0.9 * k, 0)
			if k > 0.0 and Engine.get_physics_frames() % 15 == 0: f.dust(h.p, 0.7, 3, 0.9, 0.6, 0.4, 0.3)
	if p.z < float(s.to):
		run["end"] = 0.0; run["beat"] = 0; ring.off(); _h = {}
	return false

static func _wake_play(ap: AnimationPlayer, clip: String, sp: float) -> void:
	if ap == null or not ap.has_animation(clip) or ap.current_animation == clip: return
	if clip in ["charge", "run", "walk", "idle"]: Toon.loops(ap, [clip])
	ap.play(clip, 0.12, sp)

func _caught(p: Vector3, kg: Node3D) -> void:  # đuổi kịp: bị hất lên trước, đau nhẹ, không bao giờ chết; nó khựng lại cho kịp chạy
	run["hits"] = int(run.hits) + 1; run["stun"] = 1.5; var pl := tw.player; _h = {}; ring.off()
	if pl.health.hp > 1: pl.health.hit(minf(pl.health.max_hp * 0.10, pl.health.hp - 1), 1.0, 1.0, false)
	var to := Vector3(clampf(p.x * 0.45, -3.0, 3.0), 0, p.z - 3.6); var t := pl.create_tween(); t.tween_method(func(k: float) -> void:
		var q := p.lerp(to, k); q.x = lerpf(p.x, to.x, minf(1.0, k * 1.6)); pl.global_position = Vector3(q.x, 0, q.z), 0.0, 1.0, 0.28)
	FxHit.crash(tw, kg.position + Vector3(0, 0, -2.0), Vector3.FORWARD); tw.shake(0.5); Audio.sfx("bom_no", 0.9); Audio.buzz(60); _wake_play(kg.get_meta("ap"), "recover", 1.2)

func _shut_in(s: Dictionary, dt: float) -> bool:  # thoát: cửa hẻm sập, nó kẹt lại, thò đầu qua khe rồi lùi
	var t: float = float(run.end) + dt; run["end"] = t; var kg: Node3D = run.k; var ap: AnimationPlayer = kg.get_meta("ap"); var z := float(s.to)
	if int(run.beat) == 0:
		run["beat"] = 1; sd.look = Vector3(0, 0, z + 0.5); kg.position = Vector3(0, 0, z + 9.0)
		for i in 11: _drop(Vector3(-5.0 + i, 0, z + 1.9 + _rng.randf_range(-0.5, 0.5)), _rng.randf_range(0.85, 1.25), i * 0.03)
		for i in 7: _drop(Vector3(-4.5 + i * 1.5, 1.1, z + 2.6), _rng.randf_range(0.7, 1.0), 0.28 + i * 0.03)
		tw.shake(0.7); Audio.sfx("vo_da", 1.0); Audio.sfx("bom_no_to", 0.8); Audio.buzz(90); _block(Vector3(0, 0, z + 2.2), Vector3(12.0, 2.5, 2.6))
	kg.position.z = lerpf(z + 9.0, z + 4.0, smoothstep(0.3, 0.85, t)) + 5.0 * smoothstep(2.9, 3.6, t); kg.position.y = 0.9 * smoothstep(0.6, 0.9, t)
	if t >= 0.85 and int(run.beat) == 1: run["beat"] = 2; FxHit.crash(tw, Vector3(0, 0, z + 1.6), Vector3.BACK); FxImpact.of(tw).debris("tang", Vector3(0, 2.0, z + 1.5), Vector3.FORWARD, 8, 5.0, 0.6, 1.2, 0.9, 0.7, true); tw.shake(0.6); Audio.sfx("bom_no", 1.0); _wake_play(ap, "stomp", 0.8); Audio.sfx("boss_xuat_hien", 1.0, 0.0)
	if t >= 1.35 and int(run.beat) == 2:  # chỗ mẻ trên sừng loé lên: đúng mảnh mình đã nhặt
		run["beat"] = 3; var at: Vector3 = kg.position + Vector3(-1.5, 4.0, -0.4); FxFine.of(tw).flare(at, 1.5, 0.5, 0.9, Color(1.0, 0.92, 0.72)); FxFine.of(tw).sparks(at, 12, 3.0, 0.06, 0.7); sd._say("mun")
	if t >= 2.9 and int(run.beat) == 3: run["beat"] = 4; _wake_play(ap, "walk", 1.0)
	if t < 3.6: return false
	sd.look = Vector3.INF; kg.visible = false; kg.queue_free(); run["k"] = null
	if s.has("into") and ter: ter.open_pile(String(s.into))
	return true
func _block(p: Vector3, size: Vector3) -> void:
	if ter: ter._add({"type": "rubble"}, p, size, 0.0, 1, null); tw.guide.build()
func _drop(p: Vector3, sc: float, wait: float = 0.0) -> void:  # một tảng đá từ vách rơi xuống và nằm lại
	if _fill == null: return
	var i := _fn % _fill.instance_count; _fn += 1; _fill.visible_instance_count = mini(_fn, _fill.instance_count); var b := Basis.from_euler(Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf() * TAU, 0)).scaled(Vector3.ONE * sc)
	_fq.append([i, Transform3D(b, p - Vector3.UP * 0.2), -wait]); _fill.set_instance_transform(i, Transform3D(b, p + Vector3.UP * 40.0))
func _falls(dt: float) -> void:
	for q: Array in _fq.duplicate():
		q[2] += dt; var k := clampf(float(q[2]) / 0.34, 0.0, 1.0); var x: Transform3D = q[1]
		if q[2] < 0.0: continue
		_fill.set_instance_transform(q[0], Transform3D(x.basis.rotated(Vector3.RIGHT, (1.0 - k) * 1.4), x.origin + Vector3.UP * 8.0 * (1.0 - k * k)))
		if k >= 1.0:
			_fq.erase(q)
			if int(q[0]) % 2 == 0: FxFine.of(tw).dust(x.origin * Vector3(1, 0, 1), 0.7, 4, 1.8, 1.3, 0.6, 0.42)
			if int(q[0]) % 5 == 0: Audio.sfx("da_roi", 0.4, 0.15)

# ---------------- ngày 6: cửa đá, ngọn đồi biết thở ----------------
func _make_smash(s: Dictionary, z: TurtleZones) -> void:
	for a: Array in s.at:
		var p := _v(a); var h := Harvest.make(z, "stone", p, p.x, 1.25, 0.9, true); tw.add_node("stone", h, 3); z.keep(p, 2.2); var n: Dictionary = tw._nodes[-1]; n["left"] = 3; n["hits"] = 3; n["free"] = true
		_gems.append({"n": n, "halo": StoryDay._halo(self, Color(TEAL, 0.6), 4.2, p + Vector3.UP * 0.8, false), "lit": false})
	var d := Node3D.new(); add_child(d); d.position = _v(s.door.p); _model(d, "env", "env_boss_gate", Vector3.ZERO, 1.0, 0.0, Color(1.05, 1.0, 0.92))
	var slab := Node3D.new(); d.add_child(slab); slab.name = "canh"
	for i in 2: Terrain._box(slab, Terrain._mat("wall2" if i else "wall"), Vector3(2.15, 3.3, 0.7), Vector3(-1.08 + i * 2.16, 1.6, 0.1), 0.0, 0.0, true)
	for i in _gems.size():
		var at := Vector3((i - (_gems.size() - 1) * 0.5) * 1.35, 1.9, 0.75); var bed := CylinderMesh.new(); bed.top_radius = 0.50; bed.bottom_radius = 0.50; bed.height = 0.12; bed.radial_segments = 14
		var m := Terrain._mesh(slab, bed, Terrain._mat("crack"), false); m.position = at - Vector3(0, 0, 0.26); m.rotation.x = PI * 0.5
		var q := StoryDay._halo(slab, Color(0.55, 0.62, 0.62, 0.55), 0.75, at, false); q.render_priority = 3; _seals.append(q)
	_door = {"n": d, "slab": slab, "p": d.position, "open": false}
	if ter: _door["o"] = ter._add({"type": "door", "id": String(s.door.id)}, d.position, Vector3(float(s.door.get("w", 7.4)), 2.5, 1.7), 0.0, 1, d)
	z.keep(d.position, 4.0)
	if s.has("hill"): _make_hill(_v(s.hill), float(s.hill[2]), z)
func lit() -> int: return _gems.filter(func(g: Dictionary) -> bool: return g.lit).size()
func _gem(_dt: float, _p: Vector3) -> void:
	var k := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.004)
	for g: Dictionary in _gems:
		if int(g.n.left) > 0: g.halo.modulate.a = 0.55 + 0.45 * k; continue
		if g.has("fly"): continue
		g["fly"] = true; g.halo.visible = false; _spark(g)
func _spark(g: Dictionary) -> void:  # cụm đá vỡ: một đốm sáng bay về cửa, thắp một ấn
	var i := lit_order; lit_order += 1; var from: Vector3 = g.n.p + Vector3.UP * 1.0; var seal: Sprite3D = _seals[i]; var to: Vector3 = seal.global_position; var f := FxFine.of(tw); var col := Color(0.42, 1.0, 0.92)
	f.burst(from, 1.8, Vector3.ZERO, col, 0.9); f.motes(from, 1.0, 10, 0.8, col); Audio.sfx("vo_da", 0.9); tw.shake(0.18); Audio.buzz(30)
	var o := StoryDay._halo(self, Color(0.55, 1.0, 0.95, 1.0), 1.5, from, true); var len_ := from.distance_to(to); var was := [from]
	var t := o.create_tween(); t.tween_interval(0.15); t.tween_method(func(k: float) -> void:
		var q := from.lerp(to, k) + Vector3.UP * sin(k * PI) * (2.5 + len_ * 0.12); f.tail(q, (was[0] - q).limit_length(2.2), 0.42, 0.9, col, 900 + i, 0.0); was[0] = was[0].lerp(q, 0.25); o.position = q, 0.0, 1.0, clampf(len_ / 24.0, 0.7, 1.5)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func() -> void:
		o.queue_free(); g["lit"] = true; seal.modulate = Color(0.5, 3.0, 2.8, 1.0); seal.scale = Vector3.ONE * 1.35; f.flare(to, 1.6, 0.22, 1.0, col); Audio.note("gop_da", lit() * 3, 1.0, 62)
		if lit() >= _gems.size(): _open_door())
var lit_order: int = 0
func _open_door() -> void:
	if _door.get("open", false) or _door.get("go", false): return
	_door["go"] = true; var c: Vector3 = _door.p; var f := FxFine.of(tw); sd.look = c + Vector3(0, 0, 1.5); tw.rumble.emit(0.5); Audio.sfx("rua_buoc", 1.0, 0.0); Audio.sfx("da_roi", 0.8); Audio.buzz(60)
	var t := (_door.slab as Node3D).create_tween(); t.tween_interval(0.45); t.tween_callback(func() -> void: f.dust(c + Vector3(0, 0, 0.8), 2.0, 14, 2.2, 1.5, 1.1, 0.45); tw.shake(0.35)); t.tween_property(_door.slab, "position:y", -3.4, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void:
		if ter and _door.has("o"): ter._remove(_door.o)
		f.dust(c, 2.4, 14, 3.0, 1.6, 0.9, 0.45); tw.shake(0.4); Audio.sfx("vo_da", 0.9); Audio.sfx("jingle_mo_khoa", 0.9); _door["open"] = true; sd.look = Vector3.INF)

func _make_hill(p: Vector3, sc: float, z: TurtleZones) -> void:  # ngọn đồi rêu: phập phồng theo nhịp thở, "miệng hang" khép lại khi có người tới gần
	_hill = Node3D.new(); add_child(_hill); _hill.position = p; z.keep(p, sc * 2.0)
	for q: Array in [[Vector3.ZERO, 1.0, 0.0], [Vector3(-1.15, 0, -0.35), 0.66, 1.9], [Vector3(1.2, 0, -0.3), 0.6, 4.0], [Vector3(0.1, 0, -0.8), 0.85, 2.7]]: _model(_hill, "env", "env_boulder_moss", (q[0] as Vector3) * sc, sc * float(q[1]), float(q[2]), Color(0.92, 1.04, 0.84))
	for i in 9: var a := TAU * i / 9.0; _model(_hill, "env", "env_fern_cluster", Vector3(cos(a) * sc * 1.5, 0, sin(a) * sc * 1.15), 1.1 + 0.3 * (i % 3), a)
	_eye = Node3D.new(); _hill.add_child(_eye); _eye.position = Vector3(0.0, sc * 0.52, sc * 1.02); _eye.rotation.x = -0.55
	var hole := SphereMesh.new(); hole.radius = 1.0; hole.height = 2.0; hole.radial_segments = 20; hole.rings = 10
	var rim := Terrain._mesh(_eye, hole, Terrain._mat("moss"), false); rim.scale = Vector3(sc * 0.50, sc * 0.33, 0.35); rim.position.z = -0.12
	var dark := StandardMaterial3D.new(); dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; dark.albedo_color = Color("#0d1210"); var d := MeshInstance3D.new(); d.mesh = hole; d.material_override = dark; _eye.add_child(d); d.scale = Vector3(sc * 0.42, sc * 0.25, 0.4)
	var glow := StandardMaterial3D.new(); glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; glow.albedo_color = Color("#d9a23a"); var g := MeshInstance3D.new(); g.mesh = hole; g.material_override = glow; _eye.add_child(g); g.scale = Vector3(sc * 0.15, sc * 0.15, 0.25); g.position.z = 0.26
	var slit := MeshInstance3D.new(); slit.mesh = hole; slit.material_override = dark; _eye.add_child(slit); slit.scale = Vector3(sc * 0.035, sc * 0.13, 0.16); slit.position.z = 0.42
	if ter: ter._add({"type": "hill", "id": "doi"}, p, Vector3(sc * 3.0, 2.5, 0), 0.0, 1, null)
func _breath(dt: float, p: Vector3) -> void:
	if _hill == null: return
	var t := Time.get_ticks_msec() * 0.001; var k := sin(t * 1.15); _hill.scale = Vector3(1.0 + 0.012 * k, 1.0 + 0.05 * k, 1.0 + 0.012 * k)
	var near := _flat(p, _hill.position) < 12.5; var was := _shut; _shut = move_toward(_shut, 1.0 if near else 0.0, dt * (5.0 if near else 1.2)); _eye.scale = Vector3(1.0, maxf(0.06, 1.0 - _shut), 1.0)
	if near and was < 0.2 and _shut >= 0.2 and not has_meta("gio"):  # lần đầu: thở ra một hơi dài, lá rung, đất trầm
		set_meta("gio", true); Audio.sfx("rua_buoc", 0.9, 0.0); tw.shake(0.15); var at := _hill.position + Vector3(0, 0.3, 6.0)
		FxFine.of(tw).dust(at, 1.4, 12, 1.0, 1.7, 1.3, 0.34, 0.0, FxFine.DUST, 0.3, 0.0, Vector3.INF, Vector3(0, 0, 4.0))

# ---------------- ngày 6: đón con non hay vác trụ đá ----------------
func _make_choice(s: Dictionary, z: TurtleZones) -> void:
	var a := _v(s.a); var b := _v(s.b); var c := _model(self, "creatures", "con_non", a, 1.0, 0.5); _play(c, "idle", 1.8); var pil := _model(self, "env", "env_ley_pillar", b, 0.92)
	for q: Vector3 in [a, b]: z.keep(q, 3.0)
	for i in 5: var g := TAU * i / 5.0; _model(self, "env", "env_rock_small", a + Vector3(cos(g) * 1.9, -0.1, sin(g) * 1.5 - 0.6), 0.45, g)
	_pick = {"a": a, "b": b, "cub": c, "pil": pil, "ha": StoryDay._halo(self, Color(1.0, 0.75, 0.45, 0.5), 3.6, a + Vector3.UP * 0.4, false), "hb": StoryDay._halo(self, Color(0.75, 0.70, 1.0, 0.5), 3.6, b + Vector3.UP * 0.6, false), "ia": _mark("heart", a + Vector3.UP * 2.5, 1.5), "ib": _mark("shield", b + Vector3.UP * 3.7, 1.5)}
	if s.has("statue"): _statue(_v(s.statue), z)
func _statue(p: Vector3, z: TurtleZones) -> void:  # bia đá: con thú sừng lớn ôm viên sáng, mấy con nhỏ nép quanh. Ai nhìn thì thấy, không ai đọc hộ
	var o := Node3D.new(); add_child(o); o.position = p; z.wall(p, Vector3(4.4, 2.5, 0), 0.0); z.keep(p, 4.0)
	for q: Array in [[4.2, 0.55, 0.0], [3.3, 0.5, 0.5]]: var cy := CylinderMesh.new(); cy.top_radius = float(q[0]) * 0.5; cy.bottom_radius = float(q[0]) * 0.55; cy.height = float(q[1]); cy.radial_segments = 12; Terrain._mesh(o, cy, Terrain._mat("wall2"), true).position = Vector3(0, float(q[2]) + float(q[1]) * 0.5, 0)
	var k := king(o, 0.62); k.position = Vector3(0, 1.0, -0.3); var ap: AnimationPlayer = k.get_meta("ap")
	if ap: ap.play("recover"); ap.seek(0.6, true); ap.pause()
	var gray := Terrain._mat("cliff"); var l: Array = Toon.meshes(k)
	for i in 3: var c := _model(o, "creatures", "con_non", Vector3(-1.15 + i * 1.15, 1.0, 1.05), 0.50, (i - 1) * -0.6); l.append_array(Toon.meshes(c))
	for m: MeshInstance3D in l: m.material_override = gray
	StoryDay._halo(o, Color(0.5, 1.0, 0.92, 0.95), 1.5, Vector3(0, 2.3, 0.95), true); StoryDay._halo(o, Color(0.35, 0.95, 0.9, 0.45), 4.4, Vector3(0, 2.3, 0.9), false)
func _pick_idle(p: Vector3) -> void:
	if _pick.has("done"): return
	var t := Time.get_ticks_msec() * 0.001; var c: Node3D = _pick.cub; c.position = (_pick.a as Vector3) + Vector3(sin(t * 38.0) * 0.022, 0, 0); var d := p - c.position; c.rotation.y = lerp_angle(c.rotation.y, atan2(d.x, d.z), 0.05)
	for k: String in ["ia", "ib"]: _pick[k].position.y = (2.5 if k == "ia" else 3.7) + sin(t * 3.0 + (0.0 if k == "ia" else 1.5)) * 0.12
func _choose(_s: Dictionary, p: Vector3, dt: float) -> bool:
	if _pick.has("done"): _pick.done = float(_pick.done) - dt; return float(_pick.done) <= 0.0
	var a := _hold("con", _pick.a, 2.3, 0.9, p, dt, 1.7); var b := not a and _hold("tru", _pick.b, 2.5, 0.9, p, dt, 1.7)
	if not a and not b: return false
	_pick["done"] = 1.5; for k: String in ["ha", "hb", "ia", "ib"]: _pick[k].visible = false
	var c: Node3D = _pick.cub; var pil: Node3D = _pick.pil; var f := FxFine.of(tw)
	if a:  # con non: nó dụi vào, trụ đá bên kia nứt và đổ
		Story.mark("con_non"); cub = c; _cub_ap = Toon.anim(c); tw.vfx.burst(c.position + Vector3.UP * 1.4, Color("#ff9a8a"), 14, 3.5); Audio.sfx("pet_khi_keu", 0.7, 0.4); Audio.sfx("jingle_mo_khoa", 0.9); sd._say("con")
		var t := pil.create_tween(); t.tween_interval(0.35); t.tween_property(pil, "rotation:x", -1.45, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.tween_callback(func() -> void: FxHit.big_fall(tw, pil.position + Vector3(0, 0, -1.2), 1.1); tw.shake(0.3); Audio.sfx("vo_da", 1.0); pil.queue_free())
	else:  # trụ đá: vác lên lưng, con non sợ chạy mất
		Story.mark("tru_da"); f.dust(pil.position, 1.2, 12, 2.0, 1.2, 0.8, 0.42); FxImpact.of(tw).debris("da", pil.position + Vector3.UP * 0.4, Vector3.ZERO, 9, 4.0, 0.3); carry(pil, 0.62, 1.75); pil.create_tween().tween_property(pil, "rotation:z", 1.35, 0.45); Audio.sfx("vo_da", 0.8); tw.shake(0.25); sd._say("tru")
		var ap := _play(c, "run", 1.6); var to := c.position + Vector3(-9.0, 0, -7.0); c.rotation.y = atan2(-9.0, -7.0); var t := c.create_tween(); t.tween_property(c, "position", to, 2.0); t.tween_callback(c.queue_free); Audio.sfx("pet_khi_keu", 0.5, 0.4)
		if ap == null: pass
	return false

# ---------------- ngày 7: ổ ấm ----------------
func _make_heart(s: Dictionary, z: TurtleZones) -> void:
	var at := _v(s.at); z.keep(at, 5.0); var st := _model(self, "env", "env_heart_stone", at, 0.85, 0.3, Color.WHITE, 1.3, true); var l: Array = []; var n := 2 if Story.flag("con_non") else 3
	for i in 14: var g := TAU * i / 14.0; _model(self, "env", "env_rock_small" if i % 3 else "env_grass_tuft", at + Vector3(cos(g) * 3.3, -0.1, sin(g) * 2.9), 0.7 + 0.2 * (i % 2), g, Color(1.0, 0.94, 0.86))
	for i in n:
		var g := PI * 0.5 + TAU * (i + 0.5) / n if n == 2 else PI * 0.5 + TAU * i / 3.0 + 0.45; var p := at + Vector3(cos(g) * 2.2, -0.12, sin(g) * 1.9); var c := _model(self, "creatures", "con_non", p, 0.95, atan2(at.x - p.x, at.z - p.z), Color(1, 0.98, 0.95), 0.8, true); var ap := _play(c, "idle", 0.5)
		if ap: ap.seek(i * 0.7)
		l.append({"n": c, "p": p, "ap": ap, "halo": StoryDay._halo(c, Color(1.0, 0.74, 0.34, 0.85), 2.3, Vector3(0, 1.35, 0.1), false), "on": 1.0})
	nest = {"at": at, "st": st, "l": l, "t": -1.0, "beat": 0, "glow": StoryDay._halo(self, Color(1.0, 0.72, 0.34, 0.55), 8.0, at + Vector3.UP * 0.5, false), "core": StoryDay._halo(self, Color(1.0, 0.93, 0.72, 0.8), 2.2, at + Vector3.UP * 1.0, false)}
func _nest_idle(_dt: float) -> void:
	var t := Time.get_ticks_msec() * 0.001; var k := 0.85 + 0.15 * sin(t * 2.0)
	if float(nest.t) < 0.0: nest.glow.modulate.a = k; nest.core.modulate.a = k
	for c: Dictionary in nest.l: (c.halo as Sprite3D).modulate.a = float(c.on) * k
	if float(nest.t) < 0.0 and Engine.get_physics_frames() % 40 == 0: FxFine.of(tw).embers((nest.at as Vector3) + Vector3.UP * 0.6, 1.2, 3, 1.6, WARM, 0.5)
func _nest(s: Dictionary, p: Vector3, dt: float) -> bool:
	var at: Vector3 = nest.at
	if float(nest.t) < 0.0:
		if not _hold("da", at, float(s.get("r", 2.9)), 1.3, p, dt, 2.2): return false
		nest["t"] = 0.0; tw.carry_heart = true; Story.mark("lay_da"); tw._unblock(at); carry(nest.st, 0.42, 2.3); nest.core.visible = false
		FxFine.of(tw).flare(at + Vector3.UP, 2.4, 0.3, 1.0, WARM); Audio.buzz(50)
	var t: float = float(nest.t) + dt; nest["t"] = t; var l: Array = nest.l; var b: int = nest.beat
	sd.look = at + Vector3(0, 0, 0.8); nest.glow.modulate.a = maxf(0.0, 1.0 - t * 0.8)
	if b == 0 and t > 0.5: nest["beat"] = 1; _dim(0.62, 2.8)  # trời tối đi một nấc
	for i in l.size():  # ánh trên lưng chúng tắt từng con
		var c: Dictionary = l[i]; c["on"] = 1.0 - smoothstep(0.9 + i * 0.75, 1.3 + i * 0.75, t)
		if t > 0.95 + i * 0.75 and not c.has("off"): c["off"] = true; Audio.note("gop_da", 4 - i * 2, 0.8, 62); var m: Array = c.n.get_meta("mats"); var tn := (c.n as Node3D).create_tween(); tn.tween_method(func(k: float) -> void: for q: ShaderMaterial in m: q.set_shader_parameter("tint", Color.WHITE.lerp(Color(0.52, 0.56, 0.74), k)), 0.0, 1.0, 0.5)
	var u := smoothstep(2.5, 3.6, t)
	if u > 0.0:  # rồi rúc vào nhau cho đỡ lạnh
		for i in l.size():
			var c: Dictionary = l[i]; var g := PI * 0.5 + TAU * i / l.size(); var q := at + Vector3(cos(g) * 0.62, -0.1, sin(g) * 0.5); c.n.position = (c.p as Vector3).lerp(q, u) + Vector3(sin(t * 40.0 + i) * 0.018 * u, 0, 0); c.n.rotation.y = lerp_angle(atan2(at.x - c.p.x, at.z - c.p.z), -g + PI * 0.5 + PI, u)
	if b == 1 and t > 3.9: nest["beat"] = 2; Audio.sfx("boss_xuat_hien", 0.75, 0.0); tw.rumble.emit(0.7); tw.shake(0.45); Audio.buzz(80)  # tiếng rống từ xa: nó biết rồi
	if t < 4.8: return false
	sd.look = Vector3.INF; return true
func _dim(k: float, sec: float) -> void:
	var a := tw._light.light_energy; var b := tw._env.ambient_light_energy; var c := tw._light.light_color; var t := create_tween(); t.tween_method(func(u: float) -> void: tw._light.light_energy = lerpf(a, a * k, u); tw._env.ambient_light_energy = lerpf(b, b * 0.9, u); tw._light.light_color = c.lerp(Color("#a9b8ea"), u * 0.7), 0.0, 1.0, sec)


## Vành tiến độ nằm trên đất: nét mảnh màu hổ phách, chạy vòng theo phần đã đứng đủ.
class HoldRing extends MeshInstance3D:
	static var sh: Shader
	var _m: ShaderMaterial
	var _k: float = 0.0
	func _init() -> void:
		if sh == null:
			sh = Shader.new(); sh.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform float k = 0.0; uniform float a = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p); float g = fract(atan(p.x, -p.y) / 6.28318 + 1.0);
	float line = smoothstep(0.030, 0.006, abs(r - 0.86)); float soft = smoothstep(0.30, 0.0, abs(r - 0.80)) * step(r, 1.0);
	float on = smoothstep(0.012, 0.0, g - k); float head = smoothstep(0.05, 0.0, abs(g - k)) * step(0.01, k);
	float fill = smoothstep(0.86, 0.1, r) * 0.10 * k;
	ALBEDO = mix(vec3(0.98, 0.56, 0.14), vec3(1.0, 0.80, 0.42), head);  // hổ phách đặc, không cộng sáng: nền sáng cũng không hoá vòng trắng
	ALPHA = clamp(line * (0.16 + 0.80 * on + head) + soft * (0.03 + 0.14 * on) + fill * 1.6, 0.0, 1.0) * a;
}"""
		var q := PlaneMesh.new(); q.size = Vector2(2, 2); mesh = q; _m = ShaderMaterial.new(); _m.shader = sh; _m.render_priority = 2; material_override = _m; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; visible = false
	func put(at: Vector3, r: float, k: float) -> void: visible = true; global_position = Vector3(at.x, at.y + 0.07, at.z); scale = Vector3(r, 1, r); _m.set_shader_parameter("k", k)
	func off() -> void: visible = false
