class_name Boss
extends Enemy
## Vua Sừng Đá: chuỗi đòn theo phase, mỗi chuỗi xong nghỉ 2 giây. Phase 2 thêm vòng đập đất, không tăng tốc báo đòn.
signal phase_changed(p: int)
var phase: int = 1
var chain: Array[String] = []
var move: String = ""
var _chase_t: float = 0.0
var active: bool = false

func start() -> void:
	active = true; _go(St.CHASE, 0.6); _new_chain()

func _new_chain() -> void:
	chain.assign(def.chains[phase - 1] if def.has("chains") else (["sweep", "charge", "stomp"] if phase == 2 else ["sweep", "charge"]))
	_chase_t = 0.0

func alert() -> void: pass

func _think(dt: float, pl: Node3D, to: Vector3, d: float) -> void:
	_t -= dt
	if phase == 1 and health.hp <= float(health.max_hp) * float(def.phase2):
		phase = 2; phase_changed.emit(2); world.vfx.ring(global_position, 5.0, Color("#ff7a1a")); Audio.sfx("canh_bao_bo")
	if not active or pl.health.dead:
		play("idle")
		return
	match state:
		St.CHASE:
			_chase_t += dt
			var nx := chain[0]
			var ok := (nx == "sweep" and d < float(def.range)) or (nx == "stomp" and d < float(def.stomp.outer) - 0.5) or (nx == "charge" and d > 3.0) or (nx == "spikes" and d < 12.0)
			if _t <= 0.0 and (ok or _chase_t > 3.0):
				_start(chain.pop_front(), pl, to)
				return
			if nx == "charge" and d <= 3.0:
				play("idle"); _turn(to, dt, 3.0)
			else:
				velocity = to.normalized() * float(def.speed) * health.status.slow() * (1.25 if d > 7.0 else 1.0); play("walk", 1.2); _turn(to, dt, 4.0)
		St.WINDUP:
			if _t <= 0.0:
				_resolve(world.player)
		St.ATTACK:
			_attacking_boss(dt, world.player)
		St.RECOVER:
			if _t <= 0.0:
				_go(St.CHASE, 0.2); _chase_t = 0.0
				if chain.is_empty():
					_new_chain()

func _start(m: String, _pl: Node3D, to: Vector3) -> void:
	move = m; _struck = false; _dir = to.normalized(); _yaw = atan2(_dir.x, _dir.z)
	var c: Dictionary = def[m]; var w := float(c.windup)
	_go(St.WINDUP, w); _tg = world.telegraph(self); Audio.sfx("canh_bao_bo", 0.6)
	match m:  # clip chạm đất ở 50%: chỉnh tốc độ cho khớp lúc hết báo đòn
		"sweep": _tg.fan(global_position, _dir, float(c.radius), float(c.angle), w); play("sweep", 1.6 * 0.5 / w)
		"charge": _tg.line(global_position, _dir, world.free_len(global_position, _dir, float(c.len)), float(c.width), w); play("recover", 1.6)
		"spikes":  # gai pha lê trồi lên: một cái dưới chân hero, các cái khác vây quanh
			_spots.clear(); var n := int(c.n if phase == 1 else c.n2); var o := world.player.global_position; play("spikes", 1.4 * 0.5 / w)
			for i in n:
				var a := TAU * i / maxi(1, n - 1) + randf() * 0.4; var q := world.inside(o + (Vector3.ZERO if i == 0 else Vector3(cos(a), 0, sin(a)) * randf_range(2.6, 4.2))); _spots.append(q)
				if i > 0: _tg = world.telegraph(self)
				_tg.circle(q, float(c.radius), w)
		"stomp": _tg.ring(global_position, float(c.inner), float(c.outer), w); play("stomp", 1.8 * 0.5 / w)

func _resolve(pl: Player) -> void:
	var c: Dictionary = def[move]
	var q := pl.global_position - global_position; q.y = 0
	var l := q.length()
	match move:
		"sweep":
			if l <= float(c.radius) + 0.2 and rad_to_deg(q.normalized().angle_to(_dir)) <= float(c.angle) * 0.5:
				pl.health.hit(float(def.attack), 1.0, 1.0, false)
			world.vfx.burst(global_position + _dir * 3.0, Color("#9a7b52"), 16, 6.0); Audio.sfx("bom_no", 0.7); world.shake(0.2); _done(0.7)
		"spikes":
			for q2 in _spots:
				if Vector2(pl.global_position.x - q2.x, pl.global_position.z - q2.z).length() < float(c.radius) + 0.2: pl.health.hit(float(def.attack) * 0.8, 1.0, 1.0, false)
				_spike(q2)
			Audio.sfx("bom_no", 0.8); world.shake(0.3); _done(0.6)
		"stomp":
			if l >= float(c.inner) - 0.1 and l <= float(c.outer) + 0.2:
				pl.health.hit(float(def.attack), 1.0, 1.0, false)
			world.vfx.ring(global_position, float(c.outer), Color("#e0a050")); world.vfx.burst(global_position, Color("#7a6a58"), 26, 7.0); Audio.sfx("bom_no_to"); Audio.buzz(60); world.shake(0.4); _done(0.8)
		"charge":
			_left = world.free_len(global_position, _dir, float(c.len)); _go(St.ATTACK, 2.5); play("charge", 1.3); Audio.sfx("canh_bao_bo", 0.8)

var _spots: Array[Vector3] = []
func _spike(p: Vector3) -> void:
	var hot: bool = def.get("spike", "") == "ember"; var n: Node3D = Data.model("env", "env_basalt_spire" if hot and ResourceLoader.exists("res://assets/models/env/env_basalt_spire.glb") else "env_quartz").instantiate(); Toon.apply(n, false, 1.0); world.add_child(n); n.global_position = Vector3(p.x, 0.0, p.z); n.rotation.y = randf() * TAU; n.scale = Vector3(0.75, 0.05, 0.75)
	world.vfx.burst(p, Color("#ff7a2a") if hot else Color("#b06aff"), 10, 6.0); world.vfx.ring(p, float(def.spikes.radius), Color("#ffb04a") if hot else Color("#c99bff"), false, 0.35); var tw := n.create_tween()
	tw.tween_property(n, "scale", Vector3(0.85, 1.25, 0.85), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); tw.tween_interval(0.7); tw.tween_property(n, "scale", Vector3(0.6, 0.02, 0.6), 0.3); tw.tween_callback(n.queue_free)

func _done(rest: float) -> void:
	var end := chain.is_empty()
	_go(St.RECOVER, float(def.chain_rest) if end else rest)
	if end:
		get_tree().create_timer(rest, false).timeout.connect(func() -> void:
			if state == St.RECOVER:
				play("recover", 1.0, 0.25))

func _attacking_boss(dt: float, pl: Player) -> void:
	var c: Dictionary = def.charge; var sp := float(c.speed)
	velocity = _dir * sp; _left -= sp * dt
	if not _struck and flat_dist(pl.global_position) < float(c.width) * 0.5 + 0.3:
		_struck = true; pl.health.hit(float(def.attack), 1.0, 1.0, false)
	if _left <= 0.4 or _t <= 0.0:
		world.vfx.burst(global_position + _dir * 1.6, Color("#8d8a8e"), 18, 5.0); world.shake(0.3); Audio.sfx("bom_no", 0.6); play("idle"); _done(0.8)
func _rush_wide() -> float: return float(def.charge.width)
