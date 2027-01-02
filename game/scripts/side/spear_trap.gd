class_name SpearTrap
extends Node3D
## Lao chông: cây lao ném nặng cắm lại trên đất; con nào chạy vào thì ăn một phần đòn lao, mỗi con một lần.
var world: World
var weapon: String
var r: float = 0.9
var left: float = 3.0
var _dmg: float = 0.0
var _dir := Vector3.BACK
var _in: Dictionary = {}  # con đã tính: đứng sẵn ở đó lúc cắm (đã ăn cú ném), hoặc đã giẫm rồi
var _t: float = 0.0

static func plant(w: World, id: String, at: Vector3, dir: Vector3) -> SpearTrap:
	var q := Side.kind(id, "chong"); var o := SpearTrap.new(); o.world = w; o.weapon = id; o.r = float(q.r); o.left = float(q.sec); o._dir = (dir * Vector3(1, 0, 1)).normalized()
	o._dmg = float(Data.weapon(id).base_damage) * float(q.trap); w.add_child(o); o.global_position = Vector3(at.x, 0, at.z)
	for e in w.enemies_in(o.global_position, o.r): o._in[e.get_instance_id()] = true
	Juice.plant(w, o.global_position, o.r, o.left)
	return o

func _ready() -> void:
	add_to_group("chong"); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var m: Node3D = Data.model("weapons", Progress.weapon_shot(weapon)).instantiate(); add_child(m); Toon.apply(m, false, 1.2)  # model dựng với mũi ở trục Y: cắm chúi xuống, đuôi ngả ngang cho máy quay thấy cả cây
	var side := _dir.cross(Vector3.UP).normalized(); side = -side if side.x < 0.0 else side
	var y := (Vector3.DOWN * 0.72 + _dir * 0.15 - side * 0.72).normalized(); var x := y.cross(Vector3.UP).normalized(); var k := 2.3
	m.transform = Transform3D(Basis(x * k, y * k, x.cross(y) * k), -y * (0.66 * k - 0.16))  # chỉ mũi ngập đất, cả cán còn trên mặt

func _physics_process(dt: float) -> void:
	left -= dt; _t -= dt
	if left <= 0.0: queue_free(); return
	if _t <= 0.0: _t = 0.3; Juice.trap_idle(world, global_position, r)
	for e in world.enemies_in(global_position, r):
		if _in.has(e.get_instance_id()) or e.hidden_now: continue
		_in[e.get_instance_id()] = true
		var d := Data.weapon(weapon); var k := Progress.weapon_mult(weapon)
		e.health.hit(_dmg, k * Traits.damage_mult(world), 1.0, false, String(d.element), "hit", k)
		Juice.sprung(e)
