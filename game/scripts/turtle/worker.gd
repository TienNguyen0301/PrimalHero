class_name Worker
extends Node3D
## Dân làng tự đi khai thác: từ đuôi rùa ra cây hoặc mỏ gần nhất, làm một lúc, vác về, bỏ vào kho. Quái không đụng tới họ.
enum S { GO, WORK, BACK, IDLE }
var tw: TurtleWorld
var job: String = "lumber"
var idx: int = 0
var st: S = S.GO
var spot: Dictionary = {}
var _t: float = 0.0
var _hit: float = 0.0
var _ap: AnimationPlayer
var _pack: Node3D
var _yaw: float = 0.0
var _tool: Node3D  # rìu hoặc cuốc, chỉ cầm lúc đang làm
const NEAR := 2.0

func kind() -> String: return "wood" if job == "lumber" else "stone"

func _ready() -> void:
	var m: Node3D = Data.model("creatures", "npc_villager_a" if job == "lumber" else "npc_villager_b").instantiate(); add_child(m); Toon.calm(Toon.apply(m, true, 0.8)); _ap = Toon.anim(m); Toon.loops(_ap, ["idle", "walk", "run", "attack"]); _play("idle")
	_grip(m)
	_pack = Node3D.new(); add_child(_pack); _pack.position = Vector3(0, 0.82, -0.30); _pack.visible = false
	for i in 4: var o := MeshInstance3D.new(); o.mesh = Carry.mesh(kind()); o.material_override = Carry.mat(); _pack.add_child(o); o.position = Vector3(0, i * 0.12, 0); o.rotation.y = 0.25 * (i % 2)

func _grip(m: Node3D) -> void:
	var sk: Skeleton3D = m.find_children("*", "Skeleton3D", true, false)[0]; var b := sk.find_bone("HandR")
	if b < 0: return
	var at := BoneAttachment3D.new(); sk.add_child(at); at.bone_name = "HandR"; _tool = Data.model("weapons", Held.TOOL[kind()]).instantiate(); at.add_child(_tool); Toon.calm(Toon.apply(_tool, false)); _tool.visible = false
	var y := Vector3(0, 0.45, 0.9).normalized(); var x := Vector3(0, -0.9, 0.45).normalized(); _tool.transform = Transform3D(sk.get_bone_global_rest(b).basis.orthonormalized().inverse() * Basis(x, y, x.cross(y)).scaled(Vector3.ONE * 0.95), Vector3.ZERO)

func _play(n: String, k: float = 1.0) -> void:
	if _ap.current_animation != n: _ap.play(n, 0.15, k)

func _walk(to: Vector3, dt: float, v: float) -> bool:  # đi thẳng, tới nơi thì trả về đúng
	var d := to - position; d.y = 0
	if d.length() < 0.25: return true
	position += d.normalized() * minf(v * dt, d.length()); _yaw = atan2(d.x, d.z); rotation.y = lerp_angle(rotation.y, _yaw, 1.0 - exp(-10.0 * dt)); _play("walk" if v < 3.2 else "run", 1.2); return false

func _door() -> Vector3: return tw.shell.tail() + Vector3(-1.6 - 0.5 * (idx % 3), 0, 0.6 + 0.5 * (idx % 2))

func _pick() -> void:  # chỗ còn trống, ở phía sau đuôi rùa cho khỏi đi xuyên người rùa
	var best := {}; var bd := 1e9; var z := tw.shell.tail().z
	for q in tw.work:
		if q.job != job or (is_instance_valid(q.who) and q.who != self): continue
		var d := absf(q.p.z - z) + (30.0 if q.p.z < z - 5.0 else 0.0)
		if d < bd: bd = d; best = q
	if best.is_empty(): return
	if not spot.is_empty(): spot.who = null
	spot = best; spot.who = self; st = S.GO

func tick(dt: float, dusk: bool) -> void:
	var v := float(Data.turtle.work.trip)
	if _tool: _tool.visible = st == S.WORK and not dusk
	if dusk:  # chuông reo là chạy về, có gì nộp nấy
		if visible and _walk(_door(), dt, 4.2): _drop(); visible = false
		return
	match st:
		S.IDLE: _pick()
		S.GO:
			if spot.is_empty(): _pick(); return
			if _walk(spot.p + Vector3(0.95, 0, 0.35), dt, v): st = S.WORK; _t = float(Data.turtle.work.chop); _hit = 0.5
		S.WORK:
			var d: Vector3 = spot.p - position; rotation.y = lerp_angle(rotation.y, atan2(d.x, d.z), 1.0 - exp(-10.0 * dt)); _play("attack"); _t -= dt; _hit -= dt
			if _hit <= 0.0:
				_hit = 0.8
				if tw.at == "hunt" and position.distance_to(tw.player.global_position) < 13.0:
					(spot.n as Harvest).hit(position, 9, 9); Audio.sfx("chat_go" if job == "lumber" else "dap_da", 0.25)
			if _t <= 0.0: st = S.BACK; _pack.visible = true
		S.BACK:
			if _walk(_door(), dt, v): _drop(); _pick()

func _drop() -> void:
	if not _pack.visible: return
	_pack.visible = false; tw.crew_give(kind(), Tribe.haul(job), global_position)

func _exit_tree() -> void:
	if not spot.is_empty(): spot.who = null
