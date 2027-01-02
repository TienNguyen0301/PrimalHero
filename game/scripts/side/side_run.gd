class_name SideRun
extends Node3D
## Một chuyến phụ đang chạy dưới đất (con của tw.hunt). Chuỗi việc do StoryDay diễn theo data/side.json; ở đây chỉ lo phần riêng của chuyến:
## làn đá lăn, phòng kín, trao kiểu đánh, cửa đá mở theo việc, đếm giờ và sao.
const ROLL := 7.2       # đá lăn nhanh chừng này mét một giây
const WARN := 0.95      # bụi và sỏi nhảy trước khi đá ló ra
const R := 0.95
const CRUSH := 60.0     # quái đứng trên đường đá lăn cũng bị cán
const ACTS := {"heo": "hunt_boar", "ham": "light_vault"}  # chuyến có màn diễn riêng
var tw: TurtleWorld
var act: Node3D
var id: String
var q: Dictionary
var time: float = 0.0
var hits: int = 0       # số lần trúng đá lăn
var chest: bool = false # đã mở rương kín
var got: Array = []     # kiểu đánh lấy được trong chuyến này
var ended: bool = false
var _keep: Dictionary = {}
var _of: Dictionary  # bản lưu lúc vào chuyến: đã đổi sang lượt khác thì không trả gì vào đó
var _lanes: Array = []
var _chest: Node3D
var _gift: Node3D
var _safe: float = 0.0
var _heo: float = 0.0
var _rng := RandomNumberGenerator.new()

static func build_def(run: Dictionary) -> Dictionary:  # đúng dạng bản đồ của Tribe.day_def(), nhưng không mỏ, không mục tiêu thưởng
	var o: Dictionary = (run.map as Dictionary).duplicate(true); o["name"] = String(run.place); o["story"] = true; o["side"] = true; o["sec"] = 0; o["after"] = ""; return o

func setup(t: TurtleWorld, k: String, z: TurtleZones) -> void:
	tw = t; id = k; q = Side.def(k); name = "side"; _rng.seed = 7; _keep = {"load": Progress.s.load.duplicate(), "pick": Progress.s.pick.duplicate()}; _of = Progress.s
	tw.story_done.connect(_done)
	if q.has("secret"): _make_chest(z)
	if q.has("take"): _make_gift()
	if q.has("lanes"): _make_lanes(z)
	if ACTS.has(k): act = (load("res://scripts/side/%s.gd" % ACTS[k]) as GDScript).new(); add_child(act); act.setup(self)
	if q.has("ride"): _keep["mount"] = Progress.s.mount; Progress.s.mount = String(q.ride)
func step_id() -> String: return String(tw.story.now().get("id", "")) if tw.story else ""
func _make_chest(z: TurtleZones) -> void:
	var c: Dictionary = q.secret
	_chest = z.put("env_chest", StoryDay._v(c.at), 0.0, 0.85, 0.7); StoryDay._halo(self, Color(1.0, 0.80, 0.42, 0.55), 3.2, StoryDay._v(c.at) + Vector3.UP * 0.6, false)
func _make_gift() -> void:
	_gift = Node3D.new(); add_child(_gift); _gift.position = _at(String(q.take)); var b: Node3D = Data.model("env", "env_monolith").instantiate(); _gift.add_child(b); b.scale = Vector3.ONE * 0.5; b.position.z = -1.1; Toon.apply(b, false, 1.2)
	var w := Side.weapon_of(String(q.gives))
	if w == "sling" or w == "": var l := FxLoad.new(); _gift.add_child(l); l.position = Vector3(0, 0.1, 0); l.put(4); l.big = 1.5
	else: var m: Node3D = Data.model("weapons", String(Data.weapon(w).model)).instantiate(); _gift.add_child(m); m.position = Vector3(0, 1.1, 0.2); m.scale = Vector3.ONE * 2.0; m.rotation = Vector3(0.0, 0.0, -PI * 0.3); Toon.apply(m, false, 1.3)
	StoryDay._halo(_gift, Color(0.45, 1.0, 0.92, 0.6), 3.4, Vector3(0, 1.1, 0), false)

func _at(step: String) -> Vector3:
	for s: Dictionary in q.steps: if s.id == step: return StoryDay._v(s.at)
	return Vector3.ZERO

func tick(dt: float, p: Vector3) -> void:
	if ended or tw.player.health.dead: return
	time += dt; _safe = maxf(0.0, _safe - dt); _roll(dt, p)
	if q.has("secret"): _secret(dt, p)
	if act: act.tick(dt, p)
	_follow(dt, p)
	if is_instance_valid(_gift): _gift.rotation.y += dt * 0.6

# ---------------- việc xong thì mở cửa, trao đồ ----------------
func _done(step: String) -> void:
	if (q.get("open", {}) as Dictionary).has(step):
		var g := tw.terrain.find(String(q.open[step]))
		if not g.is_empty(): tw.terrain._open_gate(g); tw.shake(0.35); Audio.sfx("vo_da", 1.0); Audio.sfx("bom_no", 0.6)
	if step == "cuu": _pet = tw.story.acts.o[step].pet; tw.vfx.ring(_pet.n.global_position, 1.6, Color("#ffd35a"))
	if step == String(q.get("take", "?")): _gift.queue_free(); _learn(String(q.gives), _at(step))
	if step == String(q.end): finish()

func _open_chest(v: String, at: Vector3) -> void:
	if v != "": _learn(v, at); return
	FxFine.of(tw).flare(at + Vector3.UP, 2.4, 0.35, 1.0, Color(1.0, 0.82, 0.42)); FxFine.of(tw).motes(at + Vector3.UP * 0.6, 1.0, 16, 1.0, Color(1.0, 0.86, 0.5)); Audio.sfx("jingle_mo_khoa", 1.0); Audio.buzz(40)
	for i in 3: tw.drop("heart", 1, at + Vector3(i - 1, 0, 1.0))
func _learn(v: String, p: Vector3) -> void:  # lấy được kiểu đánh: cầm Ná và dùng thử ngay
	if not v in got: got.append(v)
	var w := Side.weapon_of(v)
	if Progress.main_weapon() != w and Progress.s.weapons.has(w): Progress.carry_at("stone", w)
	Stance.trial = v; tw.player.combat.cancel()
	FxFine.of(tw).flare(p + Vector3.UP * 1.2, 2.6, 0.35, 1.1, Color(1.0, 0.82, 0.42)); FxFine.of(tw).motes(p + Vector3.UP * 0.6, 1.2, 18, 1.1, Color(1.0, 0.86, 0.5)); Audio.sfx("jingle_mo_khoa", 1.0); Audio.buzz(50); tw.shake(0.15)
	var say := func() -> void: if not ended and is_instance_valid(tw): tw.banner.emit(String(Side.kind(w, v).name) + "!", String(Side.kind(w, v).say))
	create_tween().tween_callback(say).set_delay(1.7 if v == String(q.get("gives", "")) else 0.05)  # việc kế cũng vừa hiện to giữa màn: chờ nó thu về góc rồi mới nói tên kiểu

func finish() -> void:
	if ended: return
	ended = true; var s := 1 | (2 if (chest or String(q.secret.get("gives", "?")) in got if q.has("secret") else act.clean) else 0) | (4 if (time <= float(q.par) if q.has("par") else hits == 0) else 0); tw.side_end({"id": id, "win": true, "time": time, "stars": s, "got": got.duplicate()})
func fail() -> void:
	if ended: return
	ended = true; tw.side_end({"id": id, "win": false, "time": time, "stars": 0, "got": []})
func give_back() -> void:  # trả đúng món người chơi đang cầm trước chuyến
	Stance.trial = ""
	if _keep.is_empty() or not is_same(_of, Progress.s): return
	if _keep.has("mount"): Progress.s.mount = _keep.mount
	if is_instance_valid(tw) and is_instance_valid(tw.player) and tw.player.is_inside_tree(): tw.player.set_mount(false)
	Progress.s.load = _keep.load; Progress.s.pick = _keep.pick; _keep = {}; Progress._fit(); Progress.weapons_changed.emit()
func _exit_tree() -> void: give_back()

# ---------------- thú con vừa cứu: chạy theo, lúc đá đuổi thì chạy trước ----------------
var _pet: Dictionary = {}
func _follow(dt: float, p: Vector3) -> void:
	if _pet.is_empty(): return
	var n: Node3D = _pet.n; var run: Dictionary = tw.story.acts.run; var to := p + Vector3(1.3, 0, 1.0) if run.is_empty() else Vector3(13.3, 0, p.z + 3.4); var d := (to - n.global_position) * Vector3(1, 0, 1); var far := d.length()
	if far > 0.5:
		var r := tw.guide.path(n.global_position, to) if far > 3.5 and run.is_empty() else PackedVector3Array()
		if r.size() > 3: d = ((tw.guide as TurtleGuide).ahead(n.global_position, r) - n.global_position) * Vector3(1, 0, 1)
		n.global_position += d.normalized() * minf(far, dt * (4.0 + far * 1.1)); n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), dt * 10.0)
	StoryLate._clip(_pet.ap, "run" if far > 0.5 else "idle", 1.5)

# ---------------- phòng kín sau tường nứt ----------------
func _secret(dt: float, p: Vector3) -> void:
	var c: Dictionary = q.secret
	if _chest and Vector2(p.x - _chest.position.x, p.z - _chest.position.z).length() < 1.9:
		for n in _chest.find_children("*", "Node3D", true, false):
			if String(n.name).to_lower().contains("lid"): tw._lid_open(n)
		var at := _chest.position; _chest = null; chest = true; _open_chest(String(c.get("gives", "")), at); return
	if not c.has("wall") or tw.terrain.find(String(c.wall)).is_empty(): return
	var wl := tw.terrain.find(String(c.wall))
	for e: Enemy in tw.enemies:  # đang lao mà sượt tới sát tường là tính húc trúng, không bắt canh từng phân
		if is_instance_valid(e) and e.state == Enemy.St.ATTACK and tw.terrain.dist(wl, e.global_position) < float(e.def.radius) + 0.9: e.stagger(1.5); tw.terrain.break_wall(String(c.wall)); return
	_heo -= dt; var m: Array = c.room  # [x0, z1, x1, z0]: hốc trước tường; ổ dập rồi mà tường còn nguyên thì vẫn có một con giáp đá để dụ
	if _heo > 0.0 or p.x < float(m[0]) or p.x > float(m[2]) or p.z > float(m[1]) or p.z < float(m[3]) or tw.story.idx < 2: return
	_heo = 2.0
	if tw.enemies.any(func(e: Enemy) -> bool: return is_instance_valid(e) and not e.health.dead and e.kind == "wild_boar" and e.flat_dist(p) < 14.0): return
	tw.story._spawn("wild_boar", Vector3(float(m[2]) - 1.2, 0, float(m[1]) - 1.8), 1)

# ---------------- đá lăn ----------------
func _make_lanes(z: TurtleZones) -> void:
	var w := float(q.lanes.x)
	for l: Dictionary in q.lanes.l:
		var at := float(l.z)
		_groove(w, at)
		for s: float in [-1.0, 1.0]:
			Terrain._box(self, Terrain._mat("crack"), Vector3(0.5, 2.3, 2.5), Vector3(s * (w - 1.05), 1.1, at))
			for d: float in [-1.55, 1.55]: Terrain._box(self, Terrain._mat("wall2"), Vector3(0.9, 2.6, 0.55), Vector3(s * (w - 1.1), 1.25, at + d), 0.0, 0.0, true)
			Terrain._box(self, Terrain._mat("wall"), Vector3(1.0, 0.6, 3.8), Vector3(s * (w - 1.1), 2.7, at), 0.0, 0.0, true)
		z.keep(Vector3(0, 0, at), 2.0); _lanes.append({"z": at, "dir": float(l.dir), "every": float(l.every), "t": float(l.off), "balls": [], "told": false})
static var _gt: GradientTexture2D
func _groove(w: float, at: float) -> void:  # rãnh mòn mép mềm và sỏi vụn hai bên: nhìn là biết thứ gì vẫn lăn qua đây
	if _gt == null:
		var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.22, 0.36, 0.5, 0.64, 0.78, 1.0]); var c := Color("#33291f"); g.colors = PackedColorArray([Color(c, 0.0), Color(c, 0.16), Color(c, 0.50), Color(c, 0.34), Color(c, 0.50), Color(c, 0.16), Color(c, 0.0)])
		_gt = GradientTexture2D.new(); _gt.gradient = g; _gt.width = 4; _gt.height = 128; _gt.fill_from = Vector2(0, 0); _gt.fill_to = Vector2(0, 1)
	var q := PlaneMesh.new(); q.size = Vector2(w * 2.0 - 1.2, 2.5); var m := StandardMaterial3D.new(); m.albedo_texture = _gt; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.disable_fog = true; m.render_priority = -1
	var o := MeshInstance3D.new(); o.mesh = q; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o); o.position = Vector3(0, 0.035, at)
	var l: Array = []
	for i in 22: l.append(Vector3(_rng.randf_range(-w + 1.2, w - 1.2), 0.0, at + (1.15 if i % 2 else -1.15) + _rng.randf_range(-0.2, 0.2)))
	var src: Node3D = Data.model("weapons", "wp_pebble").instantiate(); var mi: MeshInstance3D = Toon.meshes(src)[0]; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mi.mesh; mm.instance_count = l.size()
	for i in l.size(): mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3.ONE * _rng.randf_range(0.5, 1.1)), l[i]))
	var mu := MultiMeshInstance3D.new(); mu.multimesh = mm; mu.material_override = Terrain._mat("wall2"); mu.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mu); src.free()
func _roll(dt: float, p: Vector3) -> void:
	if _lanes.is_empty(): return
	var live: bool = p.z < float(q.lanes.z0) and p.z > float(q.lanes.z1); var w := float(q.lanes.x)
	for l: Dictionary in _lanes:
		var z := float(l.z); var dir := float(l.dir)
		if live:
			l["t"] = float(l.t) + dt; var u := fmod(float(l.t), float(l.every))
			if u < WARN:
				if not l.told: l["told"] = true; l["shot"] = false; Audio.sfx("da_roi", 0.5, 0.1)
				if Engine.get_physics_frames() % 6 == 0: FxFine.of(tw).dust(Vector3(-dir * (w - 1.4), 0.2, z + _rng.randf_range(-0.8, 0.8)), 0.5, 3, 1.2, 0.8, 0.5, 0.42)
				if Engine.get_physics_frames() % 20 == 0: FxImpact.of(tw).debris("da", Vector3(-dir * (w - 1.6), 1.6, z), Vector3.ZERO, 3, 2.4, 0.22, 0.6, 0.8, 0.3)
			elif not l.get("shot", true): l["shot"] = true; l["told"] = false; (l.balls as Array).append(_ball(-dir * (w + 0.4), z)); tw.shake(0.1)
		for b: Dictionary in (l.balls as Array).duplicate():
			var n: Node3D = b.n; n.position.x += dir * ROLL * dt; n.rotation.z -= dir * ROLL * dt / R; var at := n.position * Vector3(1, 0, 1)
			if Engine.get_physics_frames() % 5 == 0: FxFine.of(tw).dust(at - Vector3(dir * 0.8, 0, 0), 0.4, 2, 1.0, 0.8, 0.5, 0.36)
			if _safe <= 0.0 and Vector2(at.x - p.x, at.z - p.z).length() < R + 0.38: _safe = 1.1; hits += 1; (tw.story.acts as StoryLate)._bumped(p, 1.0 if p.z >= z else -1.0)
			for e: Enemy in tw.enemies_in(at, R - 0.15):
				if b.hit.has(e.get_instance_id()): continue
				b.hit[e.get_instance_id()] = true; e.health.hit(CRUSH, 1.0, 1.0, false); e.knock(at, 1.0)
			if at.x * dir > w - 0.9:
				(l.balls as Array).erase(b); n.queue_free(); FxImpact.of(tw).debris("tang", Vector3(at.x - dir * 0.6, 0.9, z), Vector3(-dir * 2.0, 0, 0), 7, 4.5, 0.32, 0.9, 1.0, 0.8, true); FxFine.of(tw).dust(Vector3(at.x - dir * 0.6, 0, z), 0.9, 8, 1.8, 1.2, 0.7, 0.42); tw.shake(0.14 if live else 0.0); Audio.sfx("vo_da", 0.45, 0.12)
func _ball(x: float, z: float) -> Dictionary:
	var n := Node3D.new(); add_child(n); n.position = Vector3(x, R, z); var m: Node3D = Data.model("env", "env_boulder_moss").instantiate(); n.add_child(m); m.scale = Vector3.ONE * 0.88; m.position.y = -R; Toon.apply(m, false, 0.8, true, Color(1.06, 1.0, 0.92)); return {"n": n, "hit": {}}
