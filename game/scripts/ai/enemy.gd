class_name Enemy
extends CharacterBody3D
## FSM: idle / chase / windup / attack / recover / dead. Chết là hủy mọi đòn đang chờ.
enum St { IDLE, CHASE, WINDUP, ATTACK, RECOVER, DEAD }
var kind: String
var def: Dictionary
var world: World
var health: Health
var state: St = St.IDLE
var home: Vector3
var mid: float = 0.8
var hidden_now: bool = false
var _t: float = 0.0
var _ap: AnimationPlayer
var _mats: Array[ShaderMaterial] = []
var _model: Node3D
var _flash: float = 0.0
var _yaw: float = 0.0
var _dir: Vector3 = Vector3.FORWARD
var _left: float = 0.0
var _struck: bool = false
const KEEP: float = 0.8  # khoảng hở tối thiểu giữa thân quái và tâm hero (m)
var _push: Vector3 = Vector3.ZERO
var _aim: Vector3
var _tg: Telegraph
var _hit_t: float = 0.0
var _roam: Vector3
var _seed: float = randf() * 10.0
var _sum: int = 0
var _sum_t: float = 0.0
var _sum_crit: bool = false
var _fx: Node3D
var _bar: EnemyBar
var _tick: int = randi() % 4
var solid: int = 1  # lớp va chạm tĩnh; quái đêm thêm lớp rào
var _hits: Array = []
var _block: Node3D
var _iced: bool = false  # đang đóng băng
var _punch: float = 0.0  # bẹp người khi trúng đòn
var _stun: float = 0.0   # khựng lại một nhịp ngắn
var _fling: Vector3 = Vector3.ZERO  # văng đi khi chết
var _base: float = 1.0
# --- B4X: khựng hình và giật người khi trúng đòn (chỉ hình, không đổi luật) ---
var _freeze: float = 0.0   # còn đứng hình chừng này giây
var _side: Vector3 = Vector3.RIGHT  # rung ngang theo phương này lúc đứng hình
var _back_dir: Vector3 = Vector3.BACK
var _back_amp: float = 0.0  # mô hình bị đẩy lùi chừng này mét rồi bật về
var _back_t: float = 0.0
var _gone: bool = false     # xác đã vỡ thành bụi
var _paw: float = 0.0       # nhịp cào đất trước khi lao
var _brood: int = 0  # đã gọi con mấy lần
# --- B4X: giáp đá và choáng (chủ: Combat) ---
signal crashed(col: Object, p: Vector3)  # con húc đâm vào vật cứng
const PLATE_TINT := Color(0.42, 0.46, 0.62)
const PLATE := 0.15        # còn giáp thì đòn thường chỉ còn chừng này
const ROCK_WINDUP := 0.9   # con giáp đá gồng lâu hơn để người mới kịp né
const CRASH_STUN := 2.0    # húc vào vật cứng thì choáng chừng này giây
const STUN_K := 1.5        # đang choáng ăn đòn gấp rưỡi
const PIN_REST := 3.0      # vừa bị ghim thì chừng này giây sau mới ghim lại được, không khoá chết một con
var rock: int = 0  # số lớp giáp đá, 0 là không có
var _plates: Array[Node3D] = []
var _stagger: float = 0.0
var _pin_cd: float = 0.0

func give_rock(n: int) -> void:
	if not B4x.on("traits") or n <= 0: return
	rock = n
	if is_node_ready(): _armor()

func _armor() -> void:  # giáp đá: đòn thường cản, và con biết húc thì không gục trước khi kịp húc
	health.plate = PLATE; health.hold = def.ai == "charge"
	if not health.chipped.is_connected(_on_chip): health.chipped.connect(_on_chip)
	var box := AABB(); var first := true
	for m: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		var q := m.get_aabb(); var t := Transform3D.IDENTITY; var x: Node3D = m
		while x != _model: t = x.transform * t; x = x.get_parent() as Node3D
		q = t * q; box = q if first else box.merge(q); first = false
	Juice.armor(self)
	# hai phiến trên lưng, một tấm trên trán: nhìn từ góc máy cao là thấy ngay con này khác
	var h := box.end.y; var w := box.size.x; var c := box.get_center()
	for q: Array in [["env_rock_wall", Vector3(c.x, h * 0.66, c.z - box.size.z * 0.16), Vector3(w * 1.0, h * 0.42, box.size.z * 0.34), Vector3(-0.25, 0.0, 0.0)], ["env_rock_small", Vector3(c.x, h * 0.82, c.z + box.size.z * 0.06), Vector3(w * 0.75, h * 0.36, box.size.z * 0.24), Vector3(0.0, 0.7, 0.0)], ["env_rock_small", Vector3(c.x, h * 0.74, box.end.z - box.size.z * 0.14), Vector3(w * 0.62, h * 0.26, box.size.z * 0.18), Vector3(0.35, 2.1, 0.0)]]:
		var r: Node3D = Data.model("env", q[0]).instantiate(); Toon.apply(r, Juice.on(), 0.9); var rb := AABB(); var one := true
		for m: MeshInstance3D in r.find_children("*", "MeshInstance3D", true, false):
			var b := m.transform * m.get_aabb(); rb = b if one else rb.merge(b); one = false
		var sc := Vector3(q[2].x / maxf(0.01, rb.size.x), q[2].y / maxf(0.01, rb.size.y), q[2].z / maxf(0.01, rb.size.z))
		if Juice.on():  # đá giáp sẫm màu xanh đen: khác hẳn đá trang trí sẵn có trên lưng lợn
			for m: MeshInstance3D in r.find_children("*", "MeshInstance3D", true, false):
				for si in m.mesh.get_surface_count(): (m.get_active_material(si) as ShaderMaterial).set_shader_parameter("tint", PLATE_TINT)
		var pivot := Node3D.new(); pivot.position = q[1]; pivot.rotation = q[3]; _model.add_child(pivot); pivot.add_child(r); r.scale = sc; r.position = -rb.get_center() * sc; _plates.append(pivot)

func _on_chip() -> void: Juice.chip(self, global_position + Vector3.UP * mid)

func stagger(sec: float) -> void:
	if not B4x.on("traits") or health.dead or health.status.has("freeze"): return  # đang đóng băng thì đã đứng sẵn, không chồng thêm
	_stagger = maxf(_stagger, sec); health.stun_k = STUN_K
	if state == St.WINDUP and _tg and _tg.owner_id == get_instance_id(): _tg.stop()  # đá khỉ đã ném đi thì vòng báo vẫn phải ở lại
	if state in [St.WINDUP, St.ATTACK]: _go(St.CHASE, 0.3)
	alert(); play("hit" if _ap and _ap.has_animation("hit") else "idle", 0.6); Juice.stun(self, sec)

func staggered() -> bool: return _stagger > 0.0

func pin(sec: float) -> void:  # lao nặng ghim chân: trùm và con giáp đá không ghim được
	if def.get("boss", false) or rock > 0 or _pin_cd > 0.0 or health.dead: return
	_pin_cd = PIN_REST; stagger(sec)

func peel(sec: float) -> void:  # thú cưỡi húc vỡ: rơi một lớp giáp như khi đâm vào đá
	if rock <= 0 or health.dead: return
	_chip_off(global_position + Vector3.UP * mid)
	if sec > 0.0: stagger(sec)
func _crash(col: Object, p: Vector3) -> void:  # húc vào vật cứng: mẻ một lớp giáp, choáng
	_chip_off(p); stagger(CRASH_STUN); crashed.emit(col, p)
func _chip_off(p: Vector3) -> void:
	if rock > 0:
		rock -= 1; Juice.crash(self, p)
		if rock == 0:
			health.plate = 1.0; health.hold = false
			Juice.rock_break(self)  # juice lấy các phiến mà ném ra; tắt juice thì còn nguyên để dọn ở dòng dưới
			for r in _plates: r.queue_free()
			_plates.clear()
	else: Juice.crash(self, p)

func setup(k: String, w: World, p: Vector3) -> void:
	kind = k; world = w; def = Data.enemy(k); home = p; position = p

func _ready() -> void:
	collision_layer = 4; collision_mask = solid | 4; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON
	var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = def.radius; cy.height = 1.6; cs.shape = cy; cs.position.y = 0.8; add_child(cs)
	_model = Data.model("creatures", def.model).instantiate(); _model.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(_model); _base = float(def.get("scale", 1.0)); _model.scale = Vector3.ONE * _base
	_mats = Toon.apply(_model, true, 0.9); _ap = Toon.anim(_model); _alias(); Toon.loops(_ap, ["idle", "walk", "run", "charge", "recover"])
	health = Health.new(); add_child(health); health.setup(int(def.hp), float(def.armor)); health.tough = def.get("boss", false)
	health.damaged.connect(_on_damaged); health.died.connect(_on_died)
	health.reacted.connect(func(r: Dictionary) -> void: world.on_reaction(self, r))
	mid = float(def.get("mid", 0.6 if def.model == "enemy_rock_lizard" else 0.9))
	_bar = EnemyBar.new(); _bar.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(_bar); _bar.position.y = float(def.get("bar", 2.0)); _bar.setup(health, def.get("elite", false)); _bar.visible = not def.get("boss", false)
	_yaw = randf() * TAU; _roam = home; play("idle")
	if rock > 0: _armor()

func _alias() -> void:  # model lấy từ dự án khác đặt tên clip khác: gắn thêm tên game đang dùng
	if not def.has("clips") or _ap == null: return
	var lib := _ap.get_animation_library(_ap.get_animation_library_list()[0])
	for k: String in def.clips:
		if not lib.has_animation(k): lib.add_animation(k, lib.get_animation(def.clips[k]).duplicate())

func play(n: String, speed: float = 1.0, blend: float = 0.12) -> void:
	if _ap and _ap.has_animation(n) and (_ap.current_animation != n or not _ap.get_animation(n).loop_mode):
		_ap.play(n, blend, speed)

func flat_dist(p: Vector3) -> float: return Vector2(p.x - global_position.x, p.z - global_position.z).length()

## Đứng hình một nhịp ngắn ngay khung trúng đòn rồi giật lùi. Đang gồng hay đang húc thì chỉ mô hình rung, nhịp đòn giữ nguyên để khỏi lệch vùng báo.
func freeze(sec: float, dir: Vector3, back: float = 0.0) -> void:
	if def.get("boss", false): sec = minf(sec, 0.05); back = 0.0
	var d := dir * Vector3(1, 0, 1); _back_dir = d.normalized() if d.length() > 0.01 else Vector3.BACK
	_side = _back_dir.cross(Vector3.UP); _back_amp = maxf(back, _back_amp if _back_t > 0.0 else 0.0); _back_t = 1.0
	_freeze = maxf(_freeze, sec)  # nhiều đòn cùng lúc: lấy cái dài nhất, không cộng
	if _ap and _freeze > 0.0: _ap.speed_scale = 0.0

var _sq: float = 0.0          # bẹp theo hướng đòn rồi bật lại, 9 khung (chỉ hình)
var _sq_dir := Vector3.BACK
const SQ_SEC := 0.15

func squash(dir: Vector3) -> void:
	if def.get("boss", false) or health.dead: return
	_sq = 1.0; _sq_dir = _flat(dir)
	freeze(0.0, dir, clampf(float(def.radius) * 0.65, 0.32, 0.5))  # lùi thấy được chừng 0,3 thân

static func _flat(d: Vector3) -> Vector3:
	var q := d * Vector3(1, 0, 1)
	return q.normalized() if q.length() > 0.01 else Vector3.BACK

func _run_squash(dt: float) -> void:
	_sq = maxf(0.0, _sq - dt / SQ_SEC); var u := 1.0 - _sq; var q := cos(u * PI * 1.5) * (1.0 - u)
	var l := _sq_dir.rotated(Vector3.UP, -_yaw); var lx := absf(l.x); var lz := absf(l.z)
	_model.scale = Vector3(1.0 - 0.36 * q * lx + 0.30 * q * lz, 1.0 + 0.08 * q, 1.0 - 0.36 * q * lz + 0.30 * q * lx) * _base

func _held_still(dt: float) -> bool:  # true: nhịp này đứng yên hẳn
	_freeze -= dt
	var o := _side * sin(_freeze * 150.0) * 0.13 * float(def.radius) / 0.6
	_model.position.x = o.x; _model.position.z = o.z
	_model.scale = Vector3(1.22, 0.80, 1.22) * _base
	if _freeze <= 0.0:
		_punch = 1.0; _model.position.x = 0.0; _model.position.z = 0.0
		if _ap: _ap.speed_scale = 0.0 if _iced else 1.0
		if state == St.DEAD and Juice.on() and not FxLayer.big(self):
			if _fling == Vector3.ZERO: _fling = _back_dir * 4.5
			Juice.burst(self)
	return not (state in [St.WINDUP, St.ATTACK])

func _bounce_back(dt: float) -> void:
	_back_t = maxf(0.0, _back_t - dt * 3.6)
	var o := _back_dir * _back_amp * sin(PI * pow(1.0 - _back_t, 0.45)) if _back_t > 0.0 else Vector3.ZERO
	_model.position.x = o.x; _model.position.z = o.z
	if _back_t <= 0.0: _back_amp = 0.0

func push(from: Vector3, k: float) -> void:
	if health.dead: knock(from, k * 0.3); return
	if def.get("boss", false):
		return
	var d := global_position - from; d.y = 0
	_push = d.normalized() * k * (3.0 if def.get("elite", false) else 6.0)

func knock(from: Vector3, k: float) -> void:  # đòn thường: giật lùi, khựng, bẹp người; trùm chỉ bẹp nhẹ
	var big: bool = def.get("boss", false); _punch = 0.45 if big else 1.0; var d := global_position - from; d.y = 0; d = d.normalized() if d.length() > 0.01 else Vector3.BACK
	if health.dead:
		_fling = Vector3.ZERO if big else d * (2.2 if def.get("elite", false) else 5.0) * (0.7 + k)
		return
	if big or state == St.ATTACK or rock > 0: return  # giáp đá nặng: không giật lùi, không trễ nhịp gồng
	_push = d * k * (3.0 if def.get("elite", false) else 7.0); _stun = 0.07

## Không đứng đè lên hero. Bỏ qua lúc ra đòn vì cú húc phải lướt qua được; vướng tường thì trượt vòng quanh hero.
func _keep_off(pl: Player) -> void:
	if state == St.ATTACK or pl.health.dead:
		return
	var off := global_position - pl.global_position; off.y = 0
	var gap := float(def.radius) + KEEP - off.length()
	if gap > 0.0:
		var dir := off.normalized() if off.length() > 0.01 else Vector3.BACK.rotated(Vector3.UP, _yaw)
		collision_mask = solid  # chỉ vướng tường; nếu tính cả đồng loại thì con phía sau chặn mất đường lùi
		var step := minf(gap, 0.12)
		var hit := move_and_collide(dir * step)
		if hit:
			var side := dir.cross(Vector3.UP)
			if side.dot(hit.get_normal()) < 0.0:
				side = -side
			move_and_collide(side * step)
		global_position.y = 0.0; collision_mask = solid | 4

## Mục tiêu đang nhắm. Quái đêm nhắm cả rào và Lều trưởng.
func prey() -> Node3D: return world.player
func victims(pl: Node3D) -> Array: return [pl]  # những ai trúng nếu đứng trong vùng đòn
func off(o: Node3D) -> Vector3:  # hướng và khoảng cách tới mép mục tiêu
	var q: Vector3 = (o.closest(global_position) if o is Struct else o.global_position) - global_position; q.y = 0
	return q
func _los(pl: Node3D) -> bool: return pl is Struct or world.clear_line(global_position, pl.global_position)

func _go(s: St, t: float = 0.0) -> void:
	state = s; _t = t

func _turn(d: Vector3, dt: float, k: float = 8.0) -> void:
	if d.length_squared() > 0.0001:
		_yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1.0 - exp(-k * dt))

var _crouched: bool = false
func _crouch() -> void:  # sắp ra đòn: thân ép xuống, chồm ngửa ra sau rồi mới bung. Không cần tiếng vẫn thấy
	var k := smoothstep(0.0, 0.6, 1.0 - _t / maxf(0.05, _windup())) if state == St.WINDUP else 0.0
	_crouched = k > 0.0; _model.scale = Vector3(1.0 + 0.22 * k, 1.0 - 0.26 * k, 1.0 - 0.16 * k) * _base  # nhìn từ trên: thấy rõ là bề ngang phình, thân dài co lại
	if state != St.DEAD: _model.rotation.x = -0.20 * k

func _physics_process(dt: float) -> void:
	if _flash > 0.0:
		var soft := B4x.on("juice")  # đòn đọc được: chớp ngắn hơn; màu và độ nhạt do Juice.calm lo
		_flash = maxf(0.0, _flash - dt * (11.0 if soft else 7.0))
		for m in _mats:
			m.set_shader_parameter("flash", _flash * 0.55)
	if _sum > 0:
		_sum_t -= dt
		if _sum_t <= 0.0:
			var read := Juice.on(); var cold := read and health.plate < 1.0; var big := _sum_crit or (read and health.stun_k > 1.0)
			world.vfx.number(global_position + Vector3.UP * (mid * 2.0 + 0.5), _sum, Color("#aab0ba") if cold else (Color("#ffd35a") if big else Color("#fff4dc")), cold, big); _sum = 0; _sum_crit = false
	if _freeze > 0.0 and _held_still(dt): return
	if _back_t > 0.0: _bounce_back(dt)
	if _punch > 0.0:
		_punch = maxf(0.0, _punch - dt * 6.5); var q := sin(_punch * PI) * 0.28; _model.scale = Vector3(1.0 + q, 1.0 - q, 1.0 + q) * _base
	if _crouched or (state == St.WINDUP and Juice.on()): _crouch()
	if _sq > 0.0 and state != St.WINDUP and state != St.DEAD: _run_squash(dt)
	if state == St.DEAD:
		_t += dt
		if _fling != Vector3.ZERO:  # văng một vòng cung rồi tan thành khói
			var juice := Juice.on()
			var bay := 0.42 if not juice or FxLayer.big(self) else 0.27  # quái nhỏ tan ở khoảng 24 khung (60 fps), lợn to khoảng 30
			var k := minf(_t / bay, 1.0); _model.position.y = sin(k * PI) * (1.35 if juice else 0.9); _model.rotation.x = -k * (2.4 if juice else 1.1)
			if juice and not FxLayer.big(self): _model.rotation.z = k * (3.2 if get_instance_id() % 2 == 0 else -3.2)  # lật cả người
			if k < 1.0: global_position += _fling * dt * (1.0 - k * 0.5)
			if juice:  # chạm đất là vỡ ngay thành bụi và mảnh
				if k >= 1.0 and not _gone: _gone = true; Juice.shatter(self)
				if _gone: _model.scale = Vector3.ONE * _base * maxf(0.01, 1.0 - (_t - bay) / 0.06)
				if _t > bay + 0.08: queue_free()
			elif _t > 0.62:
				world.vfx.burst(global_position, Color("#e8dcc4"), 10, 3.5); queue_free()
			return
		if _t > 1.6:
			_model.position.y -= dt * 0.9
		if _t > 2.8:
			queue_free()
		return
	_stun = maxf(0.0, _stun - dt)
	_pin_cd = maxf(0.0, _pin_cd - dt)
	if _stagger > 0.0:
		_stagger = maxf(0.0, _stagger - dt)
		if _stagger <= 0.0: health.stun_k = 1.0
	_hit_t = maxf(0.0, _hit_t - dt)
	var pl := prey()
	var to := off(pl)
	var d := to.length()
	velocity = Vector3.ZERO
	var ice := health.status.has("freeze")
	if ice != _iced:
		_iced = ice
		if ice: _stagger = 0.0; health.stun_k = 1.0
		if _ap: _ap.speed_scale = 0.0 if ice else 1.0
		if _block: _block.queue_free(); _block = null
		if ice and FxStrike.on(): FxElem.dong(world, global_position, float(def.radius), mid * 1.5 + 0.3, float(health.status.left.freeze))
		elif ice:
			_block = Data.model("weapons", "wp_stone_ice").instantiate(); Toon.apply(_block, false, 0.9); add_child(_block); var bs := float(def.radius) * 4.2; _block.scale = Vector3(bs, bs * 0.8, bs * 1.2); _block.position.y = -0.12 * bs; _block.rotation.y = _seed
		if ice and state in [St.WINDUP, St.ATTACK]:
			_go(St.CHASE, 0.4)
			if _tg and _tg.owner_id == get_instance_id(): _tg.stop()
		if not ice and FxStrike.on(): FxElem.vo(world, global_position + Vector3.UP * mid, float(def.radius))
		elif not ice: world.vfx.burst(global_position + Vector3.UP * mid, Color("#c8f2ff"), 8, 4.0)
	if _stun <= 0.0 and _stagger <= 0.0 and not ice: _think(dt, pl, to, d); _paused = false
	elif B4x.cal(): _hold_warning(dt)
	if _push.length() > 0.1:
		velocity += _push; _push = _push.lerp(Vector3.ZERO, 1.0 - exp(-8.0 * dt))
	if velocity.length_squared() > 0.0001:
		move_and_slide(); global_position.y = 0.0
	_keep_off(world.player)
	_model.rotation.y = _yaw
	_status_fx()
func seen() -> Vector3: return get_global_transform_interpolated().origin

## Khựng giữa lúc gồng: vùng báo chờ cùng. Khựng giữa lúc đang húc: nó sẽ húc tiếp, nên vẽ lại dải báo cho quãng còn lại, đầy đúng lúc hết khựng.
var _paused: bool = false
func _hold_warning(dt: float) -> void:
	if state == St.WINDUP:
		for t in world._tele: if t.owner_id == get_instance_id(): t.hold(dt)
	elif state == St.ATTACK and _stun > 0.1 and not _paused:
		_paused = true; _tg = world.telegraph(self); var l := _rush_left()
		if l > 0.5: _tg.line(global_position, _dir, world.free_len(global_position, _dir, l), _rush_wide(), _stun)
func _rush_left() -> float: return _left
func _rush_wide() -> float: return float(def.get("charge_w", 1.0))

func _think(dt: float, pl: Node3D, to: Vector3, d: float) -> void:
	_t -= dt
	var slow := health.status.slow()
	match state:
		St.IDLE:
			_wander(dt, slow)
			if not pl.health.dead and d < float(def.get("aggro", Data.enemies.aggro)) and world.clear_line(global_position, pl.global_position):
				alert()
		St.CHASE:
			if pl.health.dead or flat_dist(home) > float(Data.enemies.leash):
				_roam = home; _go(St.IDLE, 0.5)
				return
			var ai: String = def.ai
			var los := _los(pl) or rock > 0 and has_meta("ram")  # "ram": con giáp đá đang bị nhử, thấy hero nấp sau đá vẫn lao tới
			if d <= float(def.range) and los and _t <= 0.0 and (pl is Struct or world.sees(global_position)):  # ngoài khung hình thì không ra đòn, tránh bị húc mà không thấy
				_begin(pl, to, d)
				return
			var mv := to.normalized()
			if ai == "ranged" and d < float(def.keep):
				mv = -mv
			elif ai == "ranged" and d < float(def.range) * 0.85 and los:
				mv = Vector3.ZERO
			elif d < float(def.radius) + KEEP + 0.1:  # đã sát hero, chờ hồi chiêu tại chỗ
				mv = Vector3.ZERO
			_move(mv, float(def.speed) * slow * (2.0 if rock > 0 and has_meta("ram") and d > 5.0 else 1.0), dt)  # đang bị nhử: chạy tới cho kịp, khỏi bắt người chơi đứng chờ
			_turn(to if mv == Vector3.ZERO or ai == "ranged" else mv, dt)
		St.WINDUP:
			if def.ai == "charge" and Juice.on():
				_paw -= dt
				if _paw <= 0.0: _paw = 0.22; Juice.paw(self)
			if def.ai != "charge" and rock == 0 and _t > float(def.windup) * 0.4:
				_turn(to, dt, 6.0)
			if _t <= 0.0:
				_attack(pl)
		St.ATTACK:
			_attacking(dt, pl)
		St.RECOVER:
			if _t <= 0.0:
				_go(St.CHASE, 0.25)

func alert() -> void:
	if state == St.IDLE:
		_go(St.CHASE, 0.3)
		world.vfx.mark(self, mid * 2.0 + 0.9)

func _wander(dt: float, slow: float) -> void:
	var r := _roam - global_position; r.y = 0
	if r.length() > 0.4:
		_move(r.normalized(), float(def.speed) * 0.45 * slow, dt, "walk"); _turn(r, dt, 5.0)
	else:
		play("idle")
		if _t <= 0.0:
			_t = randf_range(2.0, 4.5); _roam = home + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2))

func _move(dir: Vector3, spd: float, _dt: float, clip: String = "run") -> void:
	if dir == Vector3.ZERO:
		play("idle")
		return
	var sep := Vector3.ZERO  # tách đàn nhẹ để không chồng lên nhau
	for e in world.enemies:
		if e != self and not e.health.dead:
			var q := global_position - e.global_position; q.y = 0
			var l := q.length()
			if l < 1.6 and l > 0.01:
				sep += q / l * (1.6 - l)
	velocity = (dir + sep * 0.8).limit_length(1.0) * spd
	if get_slide_collision_count() > 0 and get_slide_collision(0).get_normal().dot(dir) < -0.6:  # trượt vòng qua vật cản
		var n := get_slide_collision(0).get_normal(); velocity = (Vector3(-n.z, 0, n.x) * (1.0 if sin(_seed) > 0.0 else -1.0) + dir * 0.3).normalized() * spd
	play(clip, clampf(spd / 2.2, 0.7, 1.6))

func _windup() -> float:  # ngày 1 bản mới: con húc nào cũng gồng đủ lâu để người mới đọc được dải báo
	return maxf(ROCK_WINDUP, float(def.windup)) if rock > 0 or String(def.ai) == "charge" and B4x.on("story") and Tribe.day() == 1 else float(def.windup)

func _begin(pl: Node3D, to: Vector3, d: float) -> void:
	_go(St.WINDUP, _windup()); _struck = false; _hits.clear(); _dir = to.normalized(); _yaw = atan2(_dir.x, _dir.z)
	match String(def.ai):
		"melee":
			play("attack", 1.1 / maxf(0.5, float(def.windup) * 2.0)); _tg = world.telegraph(self); _tg.fan(global_position, _dir, float(def.range) + 0.6, 90.0, float(def.windup))
		"charge":
			play("idle", 2.5); _tg = world.telegraph(self); _tg.line(global_position, _dir, minf(float(def.charge_len), world.free_len(global_position, _dir, float(def.charge_len))), float(def.charge_w), _windup())
			if Juice.on() and B4x.on("traits"): Juice.charge_hint(self)
		"ranged":
			_aim = global_position + to; play("attack", 1.0); _tg = world.telegraph(self); _tg.circle(_aim, float(def.aoe), float(def.windup) + d / 9.0)

func _attack(pl: Node3D) -> void:
	match String(def.ai):
		"melee":
			for v: Node3D in victims(pl):
				var q := off(v)
				if q.length() <= float(def.range) + 0.6 + 0.3 and q.normalized().dot(_dir) > cos(deg_to_rad(50.0)):
					v.health.hit(float(def.attack), 1.0, 1.0, false)
			_go(St.RECOVER, float(def.recover))
		"charge":
			_left = float(def.charge_len); _go(St.ATTACK, 2.0); play("run", 1.9); Audio.sfx("canh_bao_bo", 0.5)
		"ranged":
			world.throw_enemy(global_position + Vector3.UP * 1.5, _aim, float(def.attack), float(def.aoe)); Audio.sfx("nem_vut", 0.5); _go(St.RECOVER, float(def.recover))

func _attacking(dt: float, pl: Node3D) -> void:
	var sp := float(def.charge_speed); var first := _left >= float(def.charge_len) - 0.001  # nhịp đầu chưa đi: va chạm còn lại là của lúc đuổi
	velocity = _dir * sp; _left -= sp * dt
	for v: Node3D in victims(pl):
		if not _hits.has(v) and off(v).length() < float(def.charge_w) * 0.5 + 0.45:
			_hits.append(v); v.health.hit(float(def.attack), 1.0, 1.0, false)
	var wall := false; var hard: Object = null; var at := global_position + _dir
	for i in get_slide_collision_count():
		var c := get_slide_collision(i)
		if c.get_normal().dot(_dir) < -0.6 and c.get_collider() is StaticBody3D:
			wall = true
			if (c.get_collider() as StaticBody3D).collision_layer & 1: hard = c.get_collider(); at = c.get_position()
	if first and B4x.on("traits"): wall = false; hard = null
	if _left <= 0.0 or _t <= 0.0 or wall:
		if wall:
			world.vfx.burst(global_position + _dir, Color("#8d8a8e"), 10, 4.0); world.shake(0.1)
		_go(St.RECOVER, float(def.recover)); play("idle", 0.8); health.hold = false  # đã kịp húc một lần
		if hard and B4x.on("traits"): _crash(hard, at)
		elif hard and B4x.cal(): crashed.emit(hard, at)

func _on_damaged(n: int, crit: bool, k: String) -> void:
	_flash = 1.0; _sum += n; _sum_crit = _sum_crit or crit
	if _sum_t <= 0.0:
		_sum_t = 0.08
	if k == "react":
		world.vfx.number(global_position + Vector3.UP * (mid * 2 + 0.9), n, Color("#ff9a3c"), false, true); _sum -= n
	if crit:
		Audio.sfx("chi_mang", 0.6)
	if state == St.IDLE:
		alert()
	if def.has("summon") and not health.dead and _brood < 2 and health.hp < health.max_hp * (0.66 if _brood == 0 else 0.33):  # bọ chúa gọi con ra đỡ
		_brood += 1; world.vfx.ring(global_position, 3.2, Color("#b06aff")); Audio.sfx("canh_bao_bo", 0.8)
		for i in 3: var a := TAU * i / 3.0 + randf(); world.brood(self, def.summon, global_position + Vector3(cos(a), 0, sin(a)) * 2.2)
	if state == St.CHASE and _hit_t <= 0.0 and k != "burn" and not def.get("boss", false) and not health.dead:
		_hit_t = 0.8; play("hit", 1.6)

func _on_died() -> void:
	Audio.sfx("quai_guc", 0.6, 0.1)
	_go(St.DEAD, 0.0); _t = 0.0; velocity = Vector3.ZERO; collision_layer = 0; collision_mask = 0
	if _tg and _tg.owner_id == get_instance_id():
		_tg.stop()
	if _ap: _ap.speed_scale = 1.0
	if _block: _block.queue_free(); _block = null
	if _bar:
		_bar.visible = false
	if _fx:
		_fx.visible = false
	play("death"); world.on_enemy_died(self); Juice.death(self)
	if B4x.on("traits"): Traits.on_death(self)
	if B4x.on("variant"): Side.on_death(self)

func _status_fx() -> void:
	_tick = (_tick + 1) % 6
	if _tick != 0:
		return
	var b := health.status.has("burn"); var o := health.status.has("oil")
	var st := health.status; var cold := Color(0.45, 0.85, 1.6) if st.has("freeze") else (Color(0.72, 0.92, 1.25) if st.has("ice") else (Color(0.72, 1.15, 0.45) if st.has("poison") else Color.WHITE))
	if FxStrike.on(): cold = Color(0.74, 0.98, 1.24) if st.has("freeze") else (Color(0.86, 0.97, 1.14) if st.has("ice") else (Color(0.84, 1.06, 0.62) if st.has("poison") else Color.WHITE))  # sương phủ nhẹ, không nhuộm nhựa
	for m in _mats:
		m.set_shader_parameter("tint", cold if cold != Color.WHITE and not b else (Color(1.03, 0.97, 0.92) if self == world.boss else Color(1.12, 0.92, 0.80)) if b else (Color(0.55, 0.48, 0.52) if o else Color.WHITE))
	if FxStrike.on():
		if b or st.has("poison"): FxElem.am(world, global_position, float(def.radius), mid, b)
	elif st.has("poison"): world.vfx.line(global_position + Vector3(randf_range(-0.4, 0.4), mid, randf_range(-0.4, 0.4)), Vector3.UP * 1.4, 0.16, 0.15, 0.5, Color(0.72, 1.0, 0.25, 0.8))
	if b and not FxStrike.on():
		world.vfx.ember(global_position + Vector3(randf_range(-0.4, 0.4), mid + randf_range(0, 0.6), randf_range(-0.4, 0.4)))
	_bar.set_status(b, o)
