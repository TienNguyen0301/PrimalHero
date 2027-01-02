class_name NightBoss
extends Boss
## Trùm leo lên lưng rùa: xen kẽ nhắm hero và làng; đòn quét, đập đất, húc đều phá công trình trong tầm.
const CLIMB := 2.6
var top: Vector3
var out: Vector3
var _climb: float = CLIMB
var _turns: int = 0

func setup_gate(p: Vector3, n: Vector3) -> void:
	top = p; out = n; position = p + n * 1.6 - Vector3.UP * 6.0

func _ready() -> void:
	super(); collision_layer = 0; hidden_now = true; _yaw = atan2(-out.x, -out.z)
	health.max_hp = roundi(health.max_hp * float(Data.nights.hard.boss.get(str(Tribe.stage()), 1.0))); health.hp = health.max_hp  # vùng sau trâu hơn cho kịp vũ khí bậc cao

func prey() -> Node3D:
	var tw := world as TurtleWorld
	if not world.player.health.dead and not _bait().is_empty(): return world.player  # người chơi đứng sau cọc gọi nó: bỏ lều, lao vào người
	if world.player.health.dead or _turns % 3 == 2:
		var f := tw.fence_at("S", global_position)
		return f if f and off(f).length() < 3.0 else tw.tent
	return world.player

var _post: Dictionary = {}       # cọc đang nằm trên đường lao
var _calm := Vector3.INF         # đang nhìn về phía con non
func _bait() -> Dictionary:  # cọc đang chắn giữa nó và người chơi, {} là không có
	var h := _home()
	if h == null or h.posts.is_empty(): return {}
	var to := world.player.global_position - global_position; to.y = 0.0; var d := to.length()
	return h.post_on(global_position, to / d, d, 1.3) if d > 3.5 and d < float(def.charge.len) + 1.5 else {}
func _windup() -> float: return float(def[move].windup) if def.has(move) else 1.2
func _home() -> StoryHome: var h: StoryHome = (world as TurtleWorld).home; return h if h and is_instance_valid(h) else null

func hush(p: Vector3, sec: float) -> void:  # con non gọi: bỏ dở đòn, quay đầu nhìn
	_calm = p; stagger(sec); play("idle", 0.7)

## Lối giữa hai nhà hẹp hơn thân nó (lưng Tê Tê): giậm chân tại chỗ một nhịp thì nó xô qua, không đứng kẹt tới sáng.
var _jam: float = 0.0
var _jam_p := Vector3.INF
var _thru: float = 0.0
func _shove(dt: float) -> void:
	if _thru > 0.0:
		_thru -= dt
		if _thru <= 0.0: collision_mask = solid
		return
	if state != St.CHASE or staggered() or off(prey()).length() < float(def.range): _jam = 0.0; _jam_p = global_position; return
	_jam += dt
	if _jam < (4.0 if flat_dist(world.player.global_position) < 7.5 else 1.5): return  # đang giáp mặt thì cứ đánh ở đó, bỏ mặc nó thì nó xô vào
	if global_position.distance_to(_jam_p) < 0.5: _thru = 1.6; collision_mask = 0; world.shake(0.2); Audio.sfx("chat_go", 0.9); FxFine.of(world).dust(global_position, 1.3, 10, 2.2, 1.2, 0.7, 0.4)
	_jam = 0.0; _jam_p = global_position
func topple(sec: float) -> void:  # hơi phụt, nước dội: bỏ dở mọi đòn, khuỵu xuống
	velocity = Vector3.ZERO; chain.clear(); _post = {}; _done(0.3); stagger(sec); play("recover", 0.5)

func _on_died() -> void:
	super()
	if B4x.cal() and Tribe.stage() == 1 and kind == "stonehorn_night": play("recover", 0.5)  # không chết: quỵ xuống, cảnh sau nó đứng dậy bỏ đi

func _new_chain() -> void:
	super(); _turns += 1

func _think(dt: float, pl: Node3D, to: Vector3, d: float) -> void:
	if chain.is_empty() and state == St.CHASE: _new_chain()  # bị choáng đúng lúc vừa dùng hết chuỗi đòn
	if state == St.CHASE and chain[0] != "charge" and not _bait().is_empty(): chain.erase("charge"); chain.push_front("charge")  # đứng sau cọc là nó húc, lần nào cũng vậy: làm đúng mũi tên thì phải ăn
	super(dt, pl, to, d)

func _physics_process(dt: float) -> void:
	if _climb > 0.0:
		_climb -= dt; var k := 1.0 - maxf(0.0, _climb) / CLIMB; var up := smoothstep(0.0, 0.75, k); var over := smoothstep(0.68, 1.0, k)
		position = top + out * lerpf(1.6, -1.6, over) + Vector3.UP * (-6.0 * (1.0 - up) + sin(over * PI) * 0.9); _model.rotation = Vector3(-1.0 * (1.0 - over), _yaw, sin(k * 20.0) * 0.08 * (1.0 - over)); play("walk", 1.6)
		if _climb <= 0.0:
			position.y = 0.0; _model.rotation = Vector3(0, _yaw, 0); collision_layer = 4; hidden_now = false; world.shake(0.5); world.vfx.ring(global_position, 5.0, Color("#e0a050")); world.vfx.burst(global_position, Color("#7a6a58"), 26, 7.0); Audio.sfx("bom_no_to"); start(); world.boss_started.emit(self)
		return
	super(dt)
	if B4x.cal(): _shove(dt)
	if _calm != Vector3.INF:
		if not staggered(): _calm = Vector3.INF
		else: var d := _calm - global_position; _yaw = lerp_angle(_yaw, atan2(d.x, d.z), 1.0 - exp(-7.0 * dt)); _model.rotation.y = _yaw

func _resolve(pl: Player) -> void:
	super(pl); var c: Dictionary = def[move]
	if move == "charge":
		var h := _home(); _post = h.post_on(global_position, _dir, float(c.len) + 1.0, 1.5) if h else {}
		if not _post.is_empty(): _left = maxf(0.6, StoryActs._flat(global_position, _post.p) - 1.3)
		return
	if move == "spikes":
		if _home() is BossHome: (_home() as BossHome).grow(_spots, pl.global_position)
		for s in (world as TurtleWorld).structs():
			for q in _spots:
				if Vector2(s.closest(q).x - q.x, s.closest(q).z - q.z).length() < float(c.radius) * 0.7: s.health.hit(float(def.attack) * float(def.tent) * 0.5, 1.0, 1.0, false); break
		return
	for s in (world as TurtleWorld).structs():
		var o := off(s)
		if o.length() <= float(c.get("radius", c.get("outer", 5.0))) and (move != "sweep" or o.length() < 0.5 or rad_to_deg(o.normalized().angle_to(_dir)) <= float(c.angle) * 0.5 + 8.0):
			s.health.hit(float(def.attack) * float(def.tent), 1.0, 1.0, false)

func _attacking_boss(dt: float, pl: Player) -> void:
	if not _post.is_empty() and _left - float(def.charge.speed) * dt <= 0.4:  # đâm sầm vào cọc: mẻ thêm sừng, choáng
		var q := _post; _post = {}; var h := _home(); velocity = Vector3.ZERO
		if h and q in h.posts:
			h.hit_post(q, true); FxHit.crash(world, (q.p as Vector3) - _dir * 0.7 + Vector3.UP * 1.2, _dir); FxImpact.of(world).debris("xuong", global_position + _dir * 1.4 + Vector3.UP * 2.4, -_dir, 6, 5.5, 0.4, 1.2, 0.8, 0.9, true); world.shake(0.6); Audio.sfx("bom_no_to", 1.0); Audio.buzz(80)
			chain.clear(); _done(0.3); stagger(StoryHome.STUN); play("recover", 0.5); return
	super(dt, pl)
	for s in (world as TurtleWorld).structs():
		if not _hits.has(s) and off(s).length() < 1.9:
			_hits.append(s); s.health.hit(float(def.attack) * float(def.tent), 1.0, 1.0, false)

func _start(m: String, pl: Node3D, to: Vector3) -> void:
	_hits.clear(); super(m, pl, to if to.length() > 0.1 else -out)
	if m == "charge" and _home() and _tg:  # vệt báo dừng ngay ở cọc: nhìn là biết nó sẽ đâm vào đâu
		var q := _home().post_on(global_position, _dir, float(def.charge.len) + 1.0, 1.5)
		if not q.is_empty(): _tg.line(global_position, _dir, StoryActs._flat(global_position, q.p), float(def.charge.width), float(def.charge.windup))
