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
	if world.player.health.dead or _turns % 3 == 2:
		var f := tw.fence_at("S", global_position)
		return f if f and off(f).length() < 3.0 else tw.tent
	return world.player

func _new_chain() -> void:
	super(); _turns += 1

func _physics_process(dt: float) -> void:
	if _climb > 0.0:
		_climb -= dt; var k := 1.0 - maxf(0.0, _climb) / CLIMB; var up := smoothstep(0.0, 0.75, k); var over := smoothstep(0.68, 1.0, k)
		position = top + out * lerpf(1.6, -1.6, over) + Vector3.UP * (-6.0 * (1.0 - up) + sin(over * PI) * 0.9); _model.rotation = Vector3(-1.0 * (1.0 - over), _yaw, sin(k * 20.0) * 0.08 * (1.0 - over)); play("walk", 1.6)
		if _climb <= 0.0:
			position.y = 0.0; _model.rotation = Vector3(0, _yaw, 0); collision_layer = 4; hidden_now = false; world.shake(0.5); world.vfx.ring(global_position, 5.0, Color("#e0a050")); world.vfx.burst(global_position, Color("#7a6a58"), 26, 7.0); Audio.sfx("bom_no_to"); start(); world.boss_started.emit(self)
		return
	super(dt)

func _resolve(pl: Player) -> void:
	super(pl); var c: Dictionary = def[move]
	if move == "charge":
		return
	if move == "spikes":
		for s in (world as TurtleWorld).structs():
			for q in _spots:
				if Vector2(s.closest(q).x - q.x, s.closest(q).z - q.z).length() < float(c.radius) * 0.7: s.health.hit(float(def.attack) * float(def.tent) * 0.5, 1.0, 1.0, false); break
		return
	for s in (world as TurtleWorld).structs():
		var o := off(s)
		if o.length() <= float(c.get("radius", c.get("outer", 5.0))) and (move != "sweep" or o.length() < 0.5 or rad_to_deg(o.normalized().angle_to(_dir)) <= float(c.angle) * 0.5 + 8.0):
			s.health.hit(float(def.attack) * float(def.tent), 1.0, 1.0, false)

func _attacking_boss(dt: float, pl: Player) -> void:
	super(dt, pl)
	for s in (world as TurtleWorld).structs():
		if not _hits.has(s) and off(s).length() < 1.9:
			_hits.append(s); s.health.hit(float(def.attack) * float(def.tent), 1.0, 1.0, false)

func _start(m: String, pl: Node3D, to: Vector3) -> void:
	_hits.clear(); super(m, pl, to if to.length() > 0.1 else -out)
