class_name World
extends Node3D
## Quản lý vùng, sinh quái, cổng, điểm tương tác, pool đạn/vật rơi/báo đòn. Trong một thời điểm chỉ có một vùng.
signal enemy_died(kind: String)
signal spot_changed(kind: String)
signal zone_changed(zone: String)
signal boss_started(b: Boss)
signal boss_ended(win: bool, first: bool)
signal player_died
signal hint(text: String)

const MAX_PROJ := 40
const CAM_PITCH := 42.0  # GDD: khoảng 45°
const ARENA_PITCH := 53.0  # boss cao gấp 3 hero: nhìn dốc hơn để nó không che hero
const CAM_DIST := {"forest": 10.4, "village": 10.4, "arena": 15.5}
var zone: String = ""
var root: Node3D
var player: Player
var pet: Pet
var vfx: Vfx
var enemies: Array[Enemy] = []
var boss: Boss
var cam: Camera3D
var last_put: Node3D
var near_spot: String = ""
var _proj: Array[Projectile] = []
var _pick: Array[Pickup] = []
var _tele: Array[Telegraph] = []
var _spots: Array[Dictionary] = []
var _gates: Array[Dictionary] = []
var _clusters: Array[Dictionary] = []
var _fades: Array[Node3D] = []
var _shake: float = 0.0
var _gate_msg: float = 0.0
var _q := PhysicsRayQueryParameters3D.new()
var _busy: bool = false
var _tick: int = 0
var _light: DirectionalLight3D
var _env: Environment
var guide: Guide
var solids: Array = []  # vật cản tĩnh của vùng, để mũi tên tìm đường vòng
var _forge_t: float = 0.0

func _ready() -> void:
	get_tree().physics_interpolation = true; Engine.physics_jitter_fix = 0.0; Engine.max_physics_steps_per_frame = 4; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # chỉ hero, quái, đạn, rùa bật nội suy; phần còn lại vốn đã chạy theo khung hình
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("#3b5a3a"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#b9c9d8"); e.ambient_light_energy = 0.42
	e.fog_enabled = true; e.fog_light_color = Color("#9fbf8a"); e.fog_density = 0.0; e.fog_mode = Environment.FOG_MODE_DEPTH; e.fog_depth_begin = 20.0; e.fog_depth_end = 46.0; e.fog_density = 0.55
	env.environment = e; _env = e; add_child(env)
	_light = DirectionalLight3D.new(); _light.rotation_degrees = Vector3(-52, -38, 0); _light.light_color = Color("#fff0d6"); _light.light_energy = 1.12; add_child(_light); apply_quality()
	cam = Camera3D.new(); cam.fov = 34.0; cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.far = 46.0; add_child(cam); cam.rotation_degrees.x = -CAM_PITCH
	vfx = Vfx.new(); add_child(vfx); get_window().size_changed.connect(_fit3d)
	guide = _make_guide(); guide.world = self; add_child(guide)
	for i in MAX_PROJ:
		var p := Projectile.new(); p.world = self; p.visible = false; add_child(p); _proj.append(p)
	for i in 60:
		var p := Pickup.new(); p.world = self; p.visible = false; add_child(p); _pick.append(p)
	for i in 14:
		var t := Telegraph.new(); add_child(t); _tele.append(t)
	_q.collision_mask = 1

func _make_guide() -> Guide: return Guide.new()
func gain(id: String, n: int) -> void: Progress.add_item(id, n)
func brood(_e: Enemy, kind_: String, p: Vector3) -> void: spawn(kind_, p).alert()  # quái mẹ gọi con
func can_gain(_id: String) -> bool: return true
func enemy_impact(_p: Vector3, _dmg: float, _r: float) -> void: pass  # đá của khỉ rơi trúng công trình (chế độ Lưng Rùa)

## Độ nét 3D: tính theo số điểm ảnh thật của máy, đủ nét rồi thì thôi. Máy vẫn không kịp 45 hình/giây thì hạ thêm từng nấc; hạ mà không nhanh hơn thì trả lại.
var _wide: float = 800.0
var _cut: float = 1.0
var _gt: float = 0.0
var _gn: int = 0
var _gbad: int = 0
var _gwas: float = 0.0
var _gdone: bool = false
var _dt: bool = OS.has_feature("web_android") or OS.has_feature("web_ios")  # chơi trên trình duyệt điện thoại
var _bo_bong: bool = OS.has_feature("web_android")  # mức Vừa: Android bỏ bóng đổ từ đầu (bỏ giữa chừng thì khựng gần 1 giây vì dịch lại shader), iPhone chỉ bỏ khi dưới 33 hình/giây; muốn có bóng thì chọn Cao
func _nhe() -> bool: return _dt and int(Progress.s.settings.quality) == 1  # điện thoại, mức Vừa: vẽ nhẹ hơn. Đo trên Redmi Note 8 (31/12/2026) thì khử răng cưa, độ nét và bóng đổ là ba thứ tốn nhất
func _fit3d() -> void:
	var px := float(mini(DisplayServer.window_get_size().x, int(DisplayServer.window_get_size().y * 0.6)))
	var k := clampf(_wide / maxf(1.0, px), 0.5, 0.98) * _cut  # không để đúng 1.0: từ 1.0 xuống dưới 1.0 là Godot đổi đường vẽ, trình duyệt dịch lại hết shader giữa trận
	if absf(get_viewport().scaling_3d_scale - k) > 0.01: get_viewport().scaling_3d_scale = k
func _govern(dt: float) -> void:
	if _gdone or dt > 0.25: return  # khung bị khựng do tải thì không tính
	_gt += dt; _gn += 1
	if _gt < 2.0: return
	var ms := _gt * 1000.0 / _gn; _gt = 0.0; _gn = 0
	if _gwas > 0.0:  # vừa hạ một nấc: xem có đáng không
		if ms > _gwas * 0.93: _cut = minf(1.0, _cut + 0.12); _gdone = true
		_gwas = 0.0; _fit3d(); return
	_gbad = _gbad + 1 if ms > 22.0 else 0
	if _gbad >= 2 and ms > 30.0 and _nhe() and not _bo_bong: _gbad = 0; _bo_bong = true; apply_quality(); return
	if _gbad >= 2 and _cut > 0.70: _gbad = 0; _gwas = ms; _cut -= 0.12; _fit3d()
func apply_quality() -> void:
	var q := int(Progress.s.settings.quality)
	_light.shadow_enabled = q > 0 and not (_nhe() and _bo_bong); _light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; _light.directional_shadow_max_distance = 26.0; _light.shadow_bias = 0.06; _light.shadow_normal_bias = 1.4; _light.shadow_opacity = 0.8
	_wide = 600.0 if _nhe() else float([540, 800, 1100][q]); _fit3d()
	RenderingServer.directional_shadow_atlas_set_size(1024 if _nhe() else 2048, true)
	get_viewport().msaa_3d = Viewport.MSAA_2X if q > 0 and not _nhe() else Viewport.MSAA_DISABLED

# ---------------- vùng ----------------
func enter(z: String, from: String = "") -> void:
	if root:
		root.queue_free()
	for e in enemies:
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear(); _spots.clear(); _gates.clear(); _clusters.clear(); _fades.clear(); boss = null; near_spot = ""; spot_changed.emit("")
	for p in _proj: p.stop()
	for p in _pick:
		if p.active and p.is_material():  # đồ chưa nhặt khi rời vùng vẫn thuộc về người chơi
			Progress.add_item(p.id, p.n)
		p.active = false; p.visible = false
	for t in _tele: t.stop()
	zone = z; solids.clear(); root = Node3D.new(); add_child(root)
	var b := ZoneBuilder.new(self, root); b.call(z); _fades = b.fades
	var start := Vector3(0, 0, 20.0)
	match z:
		"forest":
			start = Vector3(0, 0, -22.0) if from == "arena" else (Vector3(0, 0, 26.0) if from == "village" else ZoneBuilder.v3(Data.areas.forest.checkpoint) + Vector3(0.6, 0, 1.0))
			for c: Dictionary in Data.areas.forest.clusters:
				if c.get("once", false) and int(Progress.s.stats.kills) >= c.enemies.size():
					continue
				var cl := {"once": c.get("once", false), "c": ZoneBuilder.v3(c.center), "r": float(c.radius), "list": c.enemies, "alive": [], "t": 0.0}
				_clusters.append(cl); _spawn_cluster(cl)
		"arena":
			start = Vector3(0, 0, 8.0)
			boss = Boss.new(); boss.setup("stonehorn_king", self, Vector3(0, 0, -5.0)); root.add_child(boss); boss._yaw = 0.0; enemies.append(boss)
		"village":
			start = Vector3(0, 0, 8.6) if from != "load" else Vector3(2.6, 0, 4.6)
	if player == null:
		player = Player.new(); player.setup(self, Progress.s.hero); player.position = start; add_child(player); player.died.connect(_on_player_died)
	else:
		player.global_position = start; player.combat.cancel(); player.health.status.clear()
	_spawn_pet()
	guide.build(); cam.rotation_degrees.x = -(ARENA_PITCH if z == "arena" else CAM_PITCH); cam.position = _cam_goal(); Audio.music({"forest": "bgm_rung", "arena": "bgm_boss", "village": "bgm_trai"}[z]); zone_changed.emit(z)
	if z == "arena":
		get_tree().create_timer(1.2, false).timeout.connect(func() -> void:
			if boss and is_instance_valid(boss) and not boss.active:
				boss.start(); boss_started.emit(boss); Audio.sfx("boss_xuat_hien"))

func _spawn_pet() -> void:
	if Progress.s.unlocks.pet and pet == null:
		pet = Pet.new(); pet.world = self; add_child(pet)
	if pet and player:
		pet.global_position = player.global_position + Vector3(1.4, 0, 1.0)

func add_gate(p: Vector3, to: String) -> void: _gates.append({"p": p, "to": to})
func add_spot(kind: String, n: Node3D, r: float) -> void: _spots.append({"kind": kind, "n": n, "p": n.position, "r": r, "t": 0.0, "used": false})

func gate_lock(to: String) -> String:
	if to == "village" and not Progress.s.unlocks.village:
		return "Cổng làng còn khóa. Hạ Vua Sừng Đá để mở."
	if to == "arena" and int(Progress.s.quests.index) < 4:
		return "Cổng đá chưa mở. Hoàn thành: %s" % Progress.quest().text
	if zone == "arena" and boss and is_instance_valid(boss) and not boss.health.dead:
		return ""
	return "ok"

func _spawn_cluster(cl: Dictionary) -> void:
	cl.alive = []; var n: int = cl.list.size()
	for i in n:
		var a := TAU * i / n + 0.5; var p: Vector3 = cl.c + Vector3(cos(a), 0, sin(a)) * (float(cl.r) * 0.6 if n > 1 else 0.0)
		cl.alive.append(spawn(cl.list[i], p))

func spawn(kind: String, p: Vector3) -> Enemy:
	var e := Enemy.new(); e.setup(kind, self, p); root.add_child(e); enemies.append(e)
	return e

# ---------------- vòng lặp ----------------
func _physics_process(dt: float) -> void:
	if player == null or _busy:
		return
	_tick += 1
	for cl in _clusters:
		var live := false
		for e: Variant in cl.alive:
			if is_instance_valid(e) and not e.health.dead:
				live = true
		if live:
			cl.t = 0.0
		else:
			cl.t += dt
			if not cl.once and cl.t > float(Data.enemies.respawn_sec) and player.global_position.distance_to(cl.c) > 13.0:
				cl.t = 0.0; _spawn_cluster(cl)
	if _tick % 6 == 0:
		_check_spots(dt * 6.0); _check_gates(dt * 6.0); _fade_blockers()

func _process(dt: float) -> void:
	if player == null:
		return
	cam.position = cam.position.lerp(_cam_goal(), 1.0 - exp(-7.0 * dt))
	_shake = maxf(0.0, _shake - dt * 1.6)
	cam.h_offset = sin(Time.get_ticks_msec() * 0.071) * _shake * 0.5; cam.v_offset = cos(Time.get_ticks_msec() * 0.083) * _shake * 0.5

func _cam_goal() -> Vector3:
	var c := player.seen()
	if zone == "arena" and boss and is_instance_valid(boss) and not boss.health.dead:  # nhìn lệch về phía boss để thấy cả hai
		c += (boss.global_position - c).limit_length(9.0) * 0.45
	var a := deg_to_rad(ARENA_PITCH if zone == "arena" else CAM_PITCH)  # nhìn chếch lên trước một chút để thấy đường đi
	return c + Vector3(0, 0.6, -0.7) + Vector3(0, sin(a), cos(a)) * float(CAM_DIST[zone])
func sees(p: Vector3) -> bool: return cam.is_position_in_frustum(p + Vector3.UP * 0.5)
func shake(k: float) -> void: _shake = minf(0.5, _shake + k)

func _fade_blockers() -> void:  # cây che hero thì đổi sang vật liệu lấm chấm
	var who: Array[Vector3] = [player.global_position]
	if boss and is_instance_valid(boss) and not boss.health.dead:
		who.append(boss.global_position)
	for n in _fades:
		var on := false
		for p in who:
			var d := n.global_position - p
			on = on or (d.z > 0.4 and d.z < (12.5 if zone == "arena" else float(n.get_meta("fz", 9.0))) and absf(d.x) < float(n.get_meta("fx", 2.8)))
		if on != bool(n.get_meta("f", false)):
			n.set_meta("f", on)
			for m in Toon.meshes(n):
				var sm: ShaderMaterial = m.get_surface_override_material(0)
				if on:
					var k := sm.duplicate() as ShaderMaterial; k.shader = preload("res://assets/shaders/toon_fade.gdshader"); m.set_meta("o", sm); m.set_surface_override_material(0, k)
				else:
					m.set_surface_override_material(0, m.get_meta("o"))

func _check_spots(dt: float) -> void:
	var near := ""
	for s in _spots:
		s.t = maxf(0.0, float(s.t) - dt)
		var d := Vector2(player.global_position.x - s.p.x, player.global_position.z - s.p.z).length()
		if d > float(s.r) or player.health.dead:
			s["in"] = false
			continue
		match String(s.kind):
			"checkpoint":
				near = "checkpoint"
				if not s.get("in", false):
					s["in"] = true; Progress.s.checkpoint = zone if zone == "village" else "forest"; player.health.heal(9999); Progress.s.hp = player.health.hp; Progress.save(); vfx.ring(s.p, 2.2, Color("#37d0c2")); Audio.sfx("hoi_mau", 0.6); Progress.toast.emit("Đã lưu tại checkpoint, hồi đầy máu", "check")
			"bench": near = "bench"
			"npc": near = "npc"
			"chest":
				if not Progress.s.claimed.has("chest:forest_1") and not s.used:
					s.used = true; _open_chest(s)
			"deposit", "wood":
				if float(s.t) <= 0.0:
					s.t = float(Data.loot[String(s.kind) + "_respawn"]); drop_table(s.kind, s.p); vfx.burst(s.p + Vector3.UP * 0.4, Color("#8d8a8e") if s.kind == "deposit" else Color("#9a6a40"), 14, 4.5); Audio.sfx("da_trung_nguoi", 0.8)
	_forge_t -= dt
	if near in ["checkpoint", "bench"] and _forge_t <= 0.0 and Progress.auto_forge():
		_forge_t = 0.9; vfx.ring(player.global_position, 1.8, Color("#E4B15B")); vfx.burst(player.global_position + Vector3.UP, Color("#ffd35a"), 14, 4.5); Audio.sfx("ui_mua")
	if near != near_spot:
		near_spot = near; spot_changed.emit(near)

func _open_chest(s: Dictionary) -> void:
	var lid: Node3D = null
	for c in (s.n as Node).find_children("*", "Node3D", true, false):
		if String(c.name).to_lower().contains("lid"):
			lid = c
	if lid:
		_lid_open(lid)
	Audio.sfx("jingle_mo_khoa", 0.8)
	Progress.claim_once("chest:forest_1", _table_reward("chest")); vfx.ring(s.p, 1.8, Color("#E4B15B")); Progress.toast.emit("Mở rương: +40 vàng, +5 đá, +5 gỗ", "chest"); give_gear("chest", s.p); Progress.event("collect", "stone", 5)

func _lid_open(lid: Node3D) -> void:  # quay quanh bản lề phía sau nắp (Blender y=0.42 z=0.55 → Godot z=-0.42 y=0.55)
	var h := Vector3(0, 0.55, -0.42); var base := lid.transform
	create_tween().tween_method(func(a: float) -> void:
		var r := Transform3D(Basis(Vector3.RIGHT, -a), Vector3.ZERO)
		lid.transform = Transform3D(Basis(), h) * r * Transform3D(Basis(), -h) * base, 0.0, 1.75, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _table_reward(t: String) -> Dictionary:
	var o := {}
	for d: Dictionary in Data.loot.tables[t].drops:
		o[d.id] = int(d.n)
	return o

func _check_gates(dt: float) -> void:
	_gate_msg = maxf(0.0, _gate_msg - dt)
	for g in _gates:
		if player.health.dead or Vector2(player.global_position.x - g.p.x, player.global_position.z - g.p.z).length() > 1.5:
			continue
		var l := gate_lock(g.to)
		if l == "ok":
			travel(g.to)
			return
		if l != "" and _gate_msg <= 0.0:
			_gate_msg = 3.0; hint.emit(l); Audio.sfx("ui_khong_duoc", 0.6)

func travel(to: String) -> void:
	if _busy:
		return
	_busy = true
	var from := zone; Progress.s.hp = player.health.hp
	fade_request.emit(func() -> void:
		enter(to, from); _busy = false
		if to == "village":
			Progress.s.checkpoint = "village"
		Progress.save())
signal fade_request(cb: Callable)

# ---------------- chiến đấu ----------------
func clear_line(a: Vector3, b: Vector3) -> bool:
	_q.from = a + Vector3.UP * 0.7; _q.to = b + Vector3.UP * 0.7
	return get_world_3d().direct_space_state.intersect_ray(_q).is_empty()

func stone_blocked(a: Vector3, b: Vector3) -> bool: return blocked(a, b)
func can_throw(a: Vector3, b: Vector3) -> bool: return clear_line(a, b)  # đường ném của hero

func blocked(a: Vector3, b: Vector3) -> bool:
	if a.distance_squared_to(b) < 0.0001:
		return false
	_q.from = Vector3(a.x, 0.7, a.z); _q.to = Vector3(b.x, 0.7, b.z)
	return not get_world_3d().direct_space_state.intersect_ray(_q).is_empty()

func wall_stop(a: Vector3, b: Vector3) -> Vector3:  # vật ném gặp vách thì dừng ở mặt vách, không chui sang bên kia
	if Vector2(a.x - b.x, a.z - b.z).length() < 0.05: return b
	_q.from = Vector3(a.x, 0.7, a.z); _q.to = Vector3(b.x, 0.7, b.z); var r := get_world_3d().direct_space_state.intersect_ray(_q)
	if r.is_empty(): return b
	var d := (_q.to - _q.from).normalized(); return Vector3(r.position.x, b.y, r.position.z) - d * minf(0.3, _q.from.distance_to(r.position) * 0.5)

func free_len(p: Vector3, d: Vector3, l: float) -> float:
	_q.from = p + Vector3.UP * 0.7; _q.to = _q.from + d * l
	var r := get_world_3d().direct_space_state.intersect_ray(_q)
	return l if r.is_empty() else maxf(1.0, _q.from.distance_to(r.position) - 0.6)

func enemies_in(p: Vector3, r: float) -> Array[Enemy]:
	var o: Array[Enemy] = []
	for e in enemies:
		if not e.health.dead and e.flat_dist(p) <= r + float(e.def.radius):
			o.append(e)
	return o

func _free_proj() -> Projectile:
	for p in _proj:
		if not p.active:
			return p
	return null

func throw_ahead(id: String, from: Vector3, goal: Vector3) -> void:  # ném về phía trước khi quanh đó không có quái
	var p := _free_proj()
	if p == null: return
	var d := Data.weapon(id); p.from_enemy = false; p.ally = false; p.fire(id, Progress.weapon_shot(id), from, inside(goal) * Vector3(1, 0, 1) + Vector3.UP * 0.15, float(d.speed), float(d.arc)); vfx.sparks(from, Color(1, 0.95, 0.8, 0.8), 4, 3.0, 0.06)
func throw_weapon(id: String, from: Vector3, t: Enemy) -> void:
	var p := _free_proj()
	if p == null:
		return
	var d := Data.weapon(id); p.from_enemy = false; p.ally = false
	var goal := t.global_position + (Vector3.UP * t.mid if Data.is_stone(id) else Vector3.UP * 0.1)
	p.fire(id, Progress.weapon_shot(id), from, goal, float(d.speed), float(d.arc), t)
	if Data.is_stone(id) and Progress.mode == "rua": p.bounce = maxi(0, Tribe.works("bench") - 1)
	vfx.sparks(from, Color(1, 0.95, 0.8, 0.8), 4, 3.0, 0.06)

func throw_enemy(from: Vector3, to: Vector3, dmg: float, aoe: float) -> void:
	var p := _free_proj()
	if p:
		p.from_enemy = true; p.ally = false; p.power = dmg; p.aoe = aoe; p.fire("", "wp_pebble", from, to, 9.0, 1.4)

func on_reaction(e: Enemy, r: Dictionary) -> void:
	vfx.reaction(e.global_position, float(r.radius)); Audio.sfx("bom_no_to", 0.9); Audio.buzz(35); shake(0.2)
	Progress.event("reaction", r.id, 1)
	for t in enemies_in(e.global_position, float(r.radius)):
		t.health.reaction_hit(int(r.damage))

func telegraph(o: Node) -> Telegraph:
	for t in _tele:
		if not t.active:
			t.owner_id = o.get_instance_id()
			return t
	return _tele[0]

func on_enemy_died(e: Enemy) -> void:
	enemies.erase(e); Progress.s.stats.kills += 1
	vfx.burst(e.global_position + Vector3.UP * 0.5, Color("#d8c8a0"), 12, 4.5); enemy_died.emit(e.kind)
	drop_table(e.def.loot, e.global_position); give_gear(e.kind, e.global_position); Progress.event("kill", e.kind, 1)
	Services.track("enemy_died", {"kind": e.kind})
	if e == boss:
		_boss_win()

func drop_table(t: String, p: Vector3) -> void:
	var tb: Dictionary = Data.loot.tables[t]
	if int(tb.xp) > 0:
		drop("xp", int(tb.xp), p)
	for d: Dictionary in tb.drops:
		if randf() <= float(d.p):
			var n := int(d.n); var k := clampi(n, 1, 5)
			for i in k:
				drop(d.id, n / k + (1 if i < n % k else 0), p)

func give_gear(source: String, p: Vector3) -> void:  # cấp và lưu ngay, hình món đồ bay về hero sau
	var id := Progress.next_gear(source)
	if Progress.grant_gear(id):
		drop(id, 1, p)

func inside(p: Vector3) -> Vector3:  # giữ đồ rơi trong vùng đi được
	if zone == "forest":
		return Vector3(clampf(p.x, -28.5, 28.5), p.y, clampf(p.z, -27.0, 28.0))
	var f := Vector2(p.x, p.z).limit_length(12.0)
	return Vector3(f.x, p.y, f.y)

func drop(id: String, n: int, p: Vector3, reach: float = 0.0) -> void:
	for q in _pick:
		if not q.active:
			q.drop(id, n, p, reach)
			return
	if id == "xp":  # hết chỗ hiển thị thì cộng thẳng, không để mất đồ
		Progress.add_xp(n)
	else:
		gain(id, n)

func nearest_material(p: Vector3, r: float) -> Pickup:
	var b: Pickup = null; var bd := r
	for q in _pick:
		if q.active and q._age > 0.6 and q.is_material() and not q._pull:
			var d := Vector2(q.global_position.x - p.x, q.global_position.z - p.z).length()
			if d < bd:
				bd = d; b = q
	return b

func _boss_win() -> void:
	Audio.sfx("boss_ha"); shake(0.5)
	var first := Progress.claim_once("boss:stonehorn_king", Data.loot.boss_first_clear, ["village", "pet"])
	Progress.s.hp = player.health.hp; Progress.save()
	get_tree().create_timer(2.4, false).timeout.connect(func() -> void:
		_spawn_pet(); Audio.sfx("jingle_thang"); boss_ended.emit(true, first))

func _on_player_died() -> void:
	Progress.s.stats.deaths += 1
	get_tree().create_timer(1.6, false).timeout.connect(func() -> void:
		Audio.sfx("jingle_thua")
		if zone == "arena":
			boss_ended.emit(false, false)
		else:
			player_died.emit())

func respawn() -> void:  # về checkpoint, giữ tài nguyên, boss đặt lại
	fade_request.emit(func() -> void:
		var z: String = Progress.s.checkpoint
		player.health.dead = false; enter(z, "load"); player.revive(player.global_position); Progress.s.hp = player.health.hp; Progress.save())

static func smooth(n: Node3D) -> void:  # vật đi theo nhịp vật lý: nội suy vị trí của nó, còn thân và hoạt ảnh bên trong giữ nguyên
	n.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	for c in n.get_children(): c.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
