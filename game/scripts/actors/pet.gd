class_name Pet
extends Node3D
## Khỉ Nhặt Đá: theo chủ, tự nhặt vật liệu trong 4 m, không va chạm, cách chủ hơn 12 m thì dịch chuyển về gần.
const PICK := 4.0
const FAR := 12.0
var world: World
var _ap: AnimationPlayer
var _yaw: float = PI
var _job: Pickup
var _busy: float = 0.0
var picked: int = 0

func _ready() -> void:
	var m: Node3D = Data.model("creatures", "pet_stone_monkey").instantiate(); add_child(m); m.scale = Vector3.ONE * 1.02
	Toon.calm(Toon.apply(m, true)); _ap = Toon.anim(m); Toon.loops(_ap, ["idle", "run"]); _ap.play("idle")

func _process(dt: float) -> void:
	var pl := world.player
	if pl == null:
		return
	if _busy > 0.0:
		_busy -= dt
		return
	var home := pl.global_position + Vector3(1.3, 0, 1.1)
	if global_position.distance_to(pl.global_position) > FAR:
		global_position = pl.global_position + Vector3(3.0, 0, 9.0)  # phía sau máy quay nhìn xuống, ngoài vùng nhìn gần
		_job = null
	if _job == null or not _job.active:
		_job = world.nearest_material(pl.global_position, PICK)
	var goal := _job.global_position if _job else home
	var to := goal - global_position; to.y = 0
	if to.length() > (0.35 if _job else 0.6):
		var sp := 6.5 if _job else clampf(to.length() * 2.6, 1.5, 6.5)
		global_position += to.normalized() * minf(sp * dt, to.length()); _yaw = lerp_angle(_yaw, atan2(to.x, to.z), 1.0 - exp(-10.0 * dt))
		if _ap.current_animation != "run":
			_ap.play("run", 0.12)
	elif _job:
		_job.take(); _job = null; picked += 1; _busy = 0.35; _ap.play("pickup", 0.08, 2.6)
		if randf() < 0.25:
			Audio.sfx("pet_khi_keu", 0.4)
	elif _ap.current_animation != "idle":
		_ap.play("idle", 0.2)
	rotation.y = _yaw
