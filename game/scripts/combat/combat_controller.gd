class_name CombatController
extends Node
## Chiến đấu tự động hoàn toàn: vũ khí nào có là tự đánh theo hồi chiêu riêng, kỹ năng tự tung khi có lợi.
## Người chơi chỉ cần một ngón để di chuyển.
const SHOT := {"sling": "ban_na", "bow": "ban_cung", "xbow": "ban_no", "blow": "thoi_ten", "mix_bow": "ban_cung", "mix_xbow": "ban_no", "pebble": "ban_na", "stone_ice": "ban_cung", "stone_thunder": "ban_cung", "stone_boulder": "ban_no", "stone_lava": "ban_no", "bomb_poison": "thoi_ten", "oil_flask": "quay_day"}  # tiếng bắn theo món
var player: Player
var world: World
var target: Enemy
var cd: Dictionary = {}  # mã vũ khí -> giây còn lại
var aim_time: float = 0.0
var shots: int = 0
var _wind: float = -1.0
var _wind_id: String = ""
var _wind_target: Enemy
const WINDUP := 0.16
const EARLY := 0.6  # chạm sớm hơn chừng này giây thì nhớ lại, vừa hồi xong là ném
var _free: bool = false  # đòn chạm tay lúc không có quái
var _want: String = ""  # món người chơi vừa chạm

func use(id: String) -> bool:  # người chơi chạm ô vũ khí: ném ngay món đó, không có quái thì ném thẳng về phía trước
	if player.health.dead or not Progress.s.equipped.has(id) or float(cd.get(id, 0.3)) > EARLY: return false
	_want = id; return true

func _begin(id: String, t: Enemy) -> void:
	cd[id] = Progress.weapon_cd(id); _wind = WINDUP; _wind_id = id; _wind_target = t; aim_time = 0.45
const FIRE_WAIT := 0.7  # lửa chờ dầu tối đa chừng này giây để tự ra phản ứng

func cancel() -> void:
	_wind = -1.0; _wind_id = ""; _wind_target = null; target = null; aim_time = 0.0; _want = ""

func _reachable() -> Array[Enemy]:  # trong tầm, không bị che, gần trước
	var out: Array[Enemy] = []
	var r := float(Data.prog.target_range)
	for e in world.enemies:
		if e.health.dead or e.hidden_now or _dist(e) >= r:
			continue
		if world.can_throw(player.global_position, e.global_position):
			out.append(e)
	out.sort_custom(func(a: Enemy, b: Enemy) -> bool: return _dist(a) < _dist(b))
	return out

func _dist(e: Enemy) -> float: return e.flat_dist(player.global_position) - float(e.def.radius) * 0.5

## Dầu ưu tiên con chưa dính dầu, lửa ưu tiên con đang dính dầu, còn lại đánh con gần nhất.
func pick(id: String, list: Array[Enemy]) -> Enemy:
	if list.is_empty():
		return null
	var el: String = Data.weapon(id).element
	for e in list:
		if (el == "oil" and not e.health.status.has("oil")) or (el == "fire" and e.health.status.has("oil")):
			return e
	return list[0]

func _physics_process(dt: float) -> void:
	aim_time = maxf(0.0, aim_time - dt)
	if player.health.dead:
		return
	var list := _reachable()
	target = list[0] if not list.is_empty() else null
	for id: String in Progress.s.equipped:
		cd[id] = maxf(0.0, float(cd.get(id, 0.3)) - dt)
	_auto_skill()
	if _wind >= 0.0:
		_wind -= dt
		if _wind < 0.0:
			_release()
		return
	if _want != "" and float(cd.get(_want, 0.0)) <= 0.0:
		_free = list.is_empty(); _begin(_want, pick(_want, list)); _want = ""
		return
	if list.is_empty():
		return
	for id: String in ready_order():
		var t := pick(id, list)
		if Data.weapon(id).element == "fire" and not t.health.status.has("oil") and Progress.s.equipped.has("oil_flask") and float(cd.get("oil_flask", 9.0)) < FIRE_WAIT:
			continue  # dầu sắp ném, đợi để lửa nổ to hơn
		_free = false; _begin(id, t)
		return

func ready_order() -> Array:  # hồi chiêu dài đánh trước để không bị đá cuội chen mất lượt
	var out: Array = Progress.s.equipped.filter(func(id: String) -> bool: return id != "" and float(cd.get(id, 9.0)) <= 0.0)
	out.sort_custom(func(a: String, b: String) -> bool: return float(Data.weapon(a).cooldown) > float(Data.weapon(b).cooldown))
	return out

func _release() -> void:
	var id := _wind_id; var t := _wind_target
	_wind = -1.0; _wind_id = ""; _wind_target = null
	if not is_instance_valid(t) or t.health.dead:
		t = target
	if t == null and not _free:  # mục tiêu mất trong lúc vung tay: không bắn vào chỗ trống
		return
	shots += 1
	if t == null: world.throw_ahead(id, player.hand_pos(), player.global_position + Vector3(sin(player._yaw_to), 0, cos(player._yaw_to)) * 6.0)
	else: world.throw_weapon(id, player.hand_pos(), t)
	player._held.fire()
	Audio.sfx(String(SHOT.get(id, "nem_vut")), 0.7)
	if id in ["fire_bomb", "stone_lava"] or String(Data.weapon(id).element) == "fire": Audio.sfx("ti_lua", 0.45)

## Tung kỹ năng khi trúng từ 2 con, hoặc trúng elite/boss, hoặc đang nguy.
func _auto_skill() -> void:
	if player.skill_left > 0.0:
		return
	var near := world.enemies_in(player.global_position, float(Progress.skill_def().get("use", float(Data.prog.skill.radius) * 0.9)))
	var big := near.any(func(e: Enemy) -> bool: return e.def.get("elite", false) or e.def.get("boss", false))
	if near.size() >= 2 or big or (near.size() == 1 and player.health.hp < player.health.max_hp * 0.4):
		player.use_skill()
