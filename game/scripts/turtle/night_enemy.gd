class_name NightEnemy
extends Enemy
## Quái đêm: leo từ dưới bụng rùa lên mép mai, đánh rào chắn lối của nó, rồi tới Lều trưởng. Hero đứng sát thì quay sang hero.
const CLIMB := 1.5
const DEEP := 4.2
var gate: String = "W"
var top: Vector3   # chỗ đặt chân lên mai
var out: Vector3   # hướng ra ngoài mép
var _climb: float = CLIMB
var _long: float = CLIMB  # mai khiên đá làm leo lâu hơn
var _flee: bool = false
var big: bool = false   # con to của đợt (story.json khai "big"): bước nào cũng tung bụi
var _sized: bool = false
var _stomp: float = 0.0
var drag: float = 1.0  # B4X: Level đặt < 1 khi đang trèo qua đống đá, ra khỏi thì trả về 1

func setup_gate(g: String, p: Vector3, n: Vector3) -> void:
	gate = g; top = p; out = n; position = p + n * 0.9 - Vector3.UP * DEEP

func _ready() -> void:
	_long = CLIMB * (world as TurtleWorld).arms.climb_k() * Beast.climb_k(); _climb = _long; solid = 0 if def.get("fly", false) else 1 | 8; super(); _grow(); collision_layer = 0; hidden_now = true; _bar.visible = false; _yaw = atan2(-out.x, -out.z); home = top

func _grow() -> void:  # qua chặng 1, mỗi ngày quái đêm khoẻ thêm một chút cho kịp đồ người chơi nâng
	var k := Tribe.foe_k()
	if is_equal_approx(k[0], 1.0): return
	health.max_hp = roundi(health.max_hp * k[0]); health.hp = health.max_hp; def = def.duplicate(); def.attack = float(def.attack) * k[1]
func climbing() -> bool: return _climb > 0.0 and state != St.DEAD
func prey() -> Node3D:
	var tw := world as TurtleWorld; var pl := world.player
	if not pl.health.dead and flat_dist(pl.global_position) < (6.0 if def.ai == "ranged" else 3.0) and world.clear_line(global_position, pl.global_position):
		return pl
	if def.get("fly", false): return tw.tent  # dơi bay qua rào, sà thẳng xuống lều
	var f := tw.fence_at(gate, global_position)
	return f if f else tw.tent

func victims(pl: Node3D) -> Array:
	return [pl] if pl == world.player else [pl, world.player]

func slip() -> void: _climb = _long + randf() * 0.4; world.vfx.burst(TurtleWorld.BACK + top, Color("#8d8a8e"), 8, 4.0)  # Cụ Rùa dậm chân: rơi xuống leo lại

func dawn() -> void: _flee = true  # trời sáng: chạy ra mép rồi nhảy xuống

func _size() -> void:  # TurtleWorld phóng to sau _ready: nhớ cỡ đó làm gốc, không thì cú đánh đầu tiên co nó về cỡ thường
	_sized = true
	if _model.scale.x > _base * 1.15: big = true; _base = _model.scale.x

func _steps(dt: float) -> void:
	if not big or not Juice.on() or velocity.length() < 0.4: return
	_stomp -= dt
	if _stomp <= 0.0: _stomp = 0.34; Juice.stomp(self)

func _physics_process(dt: float) -> void:
	if not _sized: _size()
	if state == St.DEAD:
		super(dt)
		return
	if _climb > 0.0:
		_climb -= dt; var k := 1.0 - maxf(0.0, _climb) / _long; var up := smoothstep(0.0, 0.78, k); var over := smoothstep(0.7, 1.0, k)
		position = top + out * lerpf(0.9, -0.5, over) + Vector3.UP * (-DEEP * (1.0 - up) + sin(over * PI) * 0.5)
		_model.rotation = Vector3(-1.25 * (1.0 - over), _yaw, sin(k * 26.0) * 0.10 * (1.0 - over)); play("run", 1.3)
		if _climb <= 0.0:
			position.y = 0.0; _model.rotation = Vector3(0, _yaw, 0); collision_layer = 4; hidden_now = false; _bar.visible = true; _go(St.CHASE, 0.2); world.vfx.burst(global_position, Color("#8d8a8e"), 8, 3.0); (world as TurtleWorld).arms.climbed(self)
		return
	if _flee:
		var to := top + out * 2.0 - position; to.y = 0; collision_layer = 0; collision_mask = 0; hidden_now = true; _bar.visible = false
		position += to.normalized() * 5.0 * dt; _turn(to, dt); _model.rotation.y = _yaw; play("run", 1.5)
		if (position - top).dot(out) > 0.6:
			position.y -= 7.0 * dt
		if position.y < -5.0 or to.length() < 0.3:
			world.enemies.erase(self); queue_free()
		return
	super(dt)
	_steps(dt)

func _think(dt: float, pl: Node3D, to: Vector3, d: float) -> void:
	home = global_position  # không có dây xích, không quay về
	if state == St.IDLE:
		_go(St.CHASE, 0.2)
	super(dt, pl, to, d)

var _still: float = 0.0  # đang đuổi mà đứng im bao lâu
var _was: Vector3
var _way: PackedVector3Array
func _move(dir: Vector3, spd: float, dt: float, clip: String = "run") -> void:  # thường đi thẳng; bị đẩy lệch, mắc sau nhà quá 0,8 giây thì tìm đường vòng
	spd *= drag
	if state != St.CHASE or dir == Vector3.ZERO or def.get("fly", false): _still = 0.0; _way.clear(); super(dir, spd, dt, clip); return
	if _way.is_empty():
		_still = _still + dt if global_position.distance_to(_was) < spd * dt * 0.35 else maxf(0.0, _still - dt); _was = global_position
		if _still > 0.8:
			_still = -1.0; _way = (world as TurtleWorld).guide.path(global_position, prey().global_position)
	while not _way.is_empty() and flat_dist(_way[0]) < 0.45: _way.remove_at(0)
	if not _way.is_empty():
		_still += dt; dir = _way[0] - global_position; dir.y = 0.0; dir = dir.normalized()
		if _still > 6.0: _way.clear(); _still = 0.0
	super(dir, spd, dt, clip)

func route(w: Array) -> void: _way = PackedVector3Array(w); _still = -4.0  # lối định sẵn, khỏi kẹt sau nhà

func alert() -> void: pass
