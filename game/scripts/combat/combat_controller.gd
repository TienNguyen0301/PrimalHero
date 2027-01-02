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
# --- B4X: thế đánh và thẻ nét ---
const SKILL_WAIT := 0.6  # đủ điều kiện rồi còn chờ chừng này giây cho người chơi kịp thấy đàn
const NO_WALL := Vector3.INF
var _wall: Vector3 = NO_WALL  # tường đang nhắm khi quanh đó không có quái
var _sk_t: float = 0.0
var _still_t: float = 0.0
var _seen_t: float = 0.0     # còn "đang nhắm" thêm chừng này giây: quái ra vào mép tầm không làm tay giật
const SEEN_HOLD := 0.25
var _ward_cd: float = 0.0
var _warding: bool = false  # lớp đỡ đang bật là của thẻ Đứng vững
var _near: Dictionary = {}   # vùng đỏ đang phủ hero lúc sắp nổ
var _pulled: Dictionary = {} # món đồ đang bay về
var _vet: float = 0.0

func _ready() -> void:
	Stance.reset(); Juice.san = world
	player.health.warded.connect(func() -> void:
		if _warding: _warding = false; _ward_cd = float(Traits.def("dung_vung").cd); Juice.trait_fx(world, "dung_vung", player.global_position))

func moving() -> bool: return player.velocity.length() > 0.2
func aiming() -> bool: return _seen_t > 0.0 or _wind >= 0.0  # có thứ để ném: chỉ lúc này người mới lấy đà

func use(id: String) -> bool:  # người chơi chạm ô vũ khí: ném ngay món đó, không có quái thì ném thẳng về phía trước
	if player.health.dead or not Progress.s.equipped.has(id) or float(cd.get(id, 0.3)) > EARLY: return false
	_want = id; return true

func _begin(id: String, t: Enemy) -> void:
	var xa := Stance.burst(id); cd[id] = Stance.gap() if xa and Stance.loaded() > 1 else Progress.weapon_cd(id); _wind = 0.03 if xa else WINDUP; _wind_id = id; _wind_target = t; aim_time = 0.45
	if id == Progress.main_weapon() and Stance.kind() == "still" and Stance.k() >= 1.0: Juice.glint(player)  # ném nặng: mũi lao loé một nhịp trước khi rời tay
const FIRE_WAIT := 0.7  # lửa chờ dầu tối đa chừng này giây để tự ra phản ứng

func cancel() -> void:
	Stance.reset(); _wall = NO_WALL; _sk_t = 0.0; _still_t = 0.0; _near.clear(); _pulled.clear(); _seen_t = 0.0
	if _warding: player.health.ward = false; _warding = false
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
	_seen_t = SEEN_HOLD if target != null else maxf(0.0, _seen_t - dt)
	var mv := moving(); var mode := B4x.on("traits")
	if mode: _nets(dt, mv)
	for id: String in Progress.s.equipped:
		cd[id] = maxf(0.0, float(cd.get(id, 0.3)) - dt * (Stance.rate(id, mv) if mode else 1.0))
	_auto_skill(dt)
	if _wind >= 0.0:
		_wind -= dt
		if _wind < 0.0:
			_release()
		return
	if _want != "" and float(cd.get(_want, 0.0)) <= 0.0:
		_free = list.is_empty(); _begin(_want, pick(_want, list)); _want = ""
		return
	if list.is_empty():
		if mode: _aim_wall()
		return
	for id: String in ready_order():
		var t := pick(id, list)
		if Data.weapon(id).element == "fire" and not t.health.status.has("oil") and Progress.s.equipped.has("oil_flask") and float(cd.get("oil_flask", 9.0)) < FIRE_WAIT:
			continue  # dầu sắp ném, đợi để lửa nổ to hơn
		_free = false; _begin(id, t)
		return

## Sỏi đôi: viên thứ hai bay sang con khác gần đó; chỉ có một con thì cả hai vào nó.
func _second(id: String, from: Vector3, t: Enemy, k: float) -> void:
	var o := t
	for e in _reachable():
		if e != t: o = e; break
	var side := Vector3(cos(player._yaw_to), 0, -sin(player._yaw_to)) * 0.45; Projectile.next = {"mult": k, "twin": true}
	if o == null: world.throw_ahead(id, from + side, player.global_position + Vector3(sin(player._yaw_to), 0, cos(player._yaw_to)) * 6.0 + side * 2.0)
	else: world.throw_weapon(id, from + side, o)
func _puddle() -> void:  # Vệt độc: một vũng khói độc nhỏ ngay sau chân người đang chạy
	var w := Progress.main_weapon(); var back := Vector3(player.velocity.x, 0, player.velocity.z).normalized()
	var c := Cloud.new(); c.world = world; c.r = Stance.num("r"); c.left = Stance.num("life"); c.k = Progress.weapon_mult(w); c.dmg = float(Data.weapon(w).base_damage) * c.k * Stance.num("puddle"); world.add_child(c)
	c.global_position = world.wall_stop(player.global_position, player.global_position - back * 0.9) * Vector3(1, 0, 1)
	Juice.puddle(world, c.global_position, c.r, c.left)
var _load: FxLoad
func _orbit() -> void:
	var n := Stance.orbit()
	if _load == null or not is_instance_valid(_load):
		if n == 0: return
		_load = FxLoad.new(); player.add_child(_load)
	_load.put(n)

func _wait_close(id: String) -> bool:  # Xoáy quanh không bay xa: chưa con nào đủ gần thì giữ lại, khỏi quay vào chỗ trống
	return id == Progress.main_weapon() and Stance.style() == "quy" and world.enemies_in(player.global_position, Projectile.orbit_r()).is_empty()

func ready_order() -> Array:  # hồi chiêu dài đánh trước để không bị đá cuội chen mất lượt
	var out: Array = Progress.s.equipped.filter(func(id: String) -> bool: return id != "" and float(cd.get(id, 9.0)) <= 0.0 and not Stance.holding(id, moving()) and not _wait_close(id) and (Stance.trial == "" or id == Progress.main_weapon()))  # đang thử kiểu đánh mới: chỉ Ná bắn cho rõ
	out.sort_custom(func(a: String, b: String) -> bool: return float(Data.weapon(a).cooldown) > float(Data.weapon(b).cooldown))
	var m := Progress.main_weapon()
	if Stance.special(moving()) and float(cd.get(m, 9.0)) < LEAD and not _wait_close(m): return out.filter(func(id: String) -> bool: return id == m)  # phát của kiểu đánh ra liền mạch, món phụ nhường một nhịp (hồi chiêu của nó vẫn chạy)
	return out
const LEAD := 0.25

func _release() -> void:
	var id := _wind_id; var t := _wind_target
	_wind = -1.0; _wind_id = ""; _wind_target = null
	if not is_instance_valid(t) or t.health.dead:
		t = target
	var wall := _wall; _wall = NO_WALL
	if t == null and not _free:  # mục tiêu mất trong lúc vung tay: không bắn vào chỗ trống
		return
	shots += 1
	var from := player.hand_pos(); var goal := wall if wall != NO_WALL else player.global_position + Vector3(sin(player._yaw_to), 0, cos(player._yaw_to)) * 6.0
	Projectile.next = Stance.take(id, moving()); var strong := not Projectile.next.is_empty(); var dash := Projectile.next.has("dash"); var pair := float(Projectile.next.get("pair", 0.0))
	var mode_ := Stance.style() if id == Progress.main_weapon() else ""
	if mode_ in Projectile.MODES: Projectile.next["mode"] = mode_
	var mark := pair > 0.0 or Projectile.next.has("style")
	if pair > 0.0: strong = dash; Projectile.next["mult"] = float(Projectile.next.get("mult", 1.0)) * pair
	if t == null: world.throw_ahead(id, from, goal)
	else: goal = t.global_position; world.throw_weapon(id, from, t)
	if pair > 0.0: _second(id, from, t, pair)
	Projectile.next = {}  # hết đạn trống thì không để phần thưởng rơi sang phát khác
	Juice.shot(world, id, from, goal, strong)
	if mark: Juice.style_shot(world, from, goal, Stance.loaded() if Stance.style() == "nap" else 1)
	if mode_ in ["xau", "quy", "ep"]: Juice.kind_shot(world, mode_, from, goal)
	if dash: Juice.trait_fx(world, "da_chay", player.global_position)
	if Traits.damage_mult(world) > 1.0: Juice.trait_fx(world, "giu_leu", player.global_position)
	player._held.fire()
	if not Juice.own(id): Audio.sfx(String(SHOT.get(id, "nem_vut")), 0.7)
	if id in ["fire_bomb", "stone_lava"] or String(Data.weapon(id).element) == "fire": Audio.sfx("ti_lua", 0.45)

## Tung kỹ năng khi trúng từ 2 con, hoặc trúng elite/boss, hoặc đang nguy.
## Có thẻ nét (B4X) thì kén hơn và biết chờ, để người chơi kịp thấy đàn trước khi nó bị dọn.
func _auto_skill(dt: float = 0.0) -> void:
	if player.skill_left > 0.0:
		return
	var near := world.enemies_in(player.global_position, float(Progress.skill_def().get("use", float(Data.prog.skill.radius) * 0.9)))
	var big := near.any(func(e: Enemy) -> bool: return e.def.get("elite", false) or e.def.get("boss", false))
	if not B4x.on("traits"):
		if near.size() >= 2 or big or (near.size() == 1 and player.health.hp < player.health.max_hp * 0.4):
			player.use_skill()
		return
	_sk_t = _sk_t + dt if _worth(near) else 0.0
	if _sk_t >= SKILL_WAIT and player.use_skill(): _sk_t = 0.0

func _worth(near: Array[Enemy]) -> bool:
	if near.is_empty() or near.size() == 1 and near[0].rock > 0: return false  # con giáp đá đứng một mình: để địa hình lo
	if near.size() >= 3 or player.health.hp < player.health.max_hp * 0.4: return true
	if near.any(func(e: Enemy) -> bool: return (e.def.get("elite", false) or e.def.get("boss", false)) and e.rock == 0): return true
	if near.size() < 2: return false
	var tw := world as TurtleWorld
	if tw and tw.at == "back" and tw.cyc.phase == DayCycle.P.NIGHT and tw.tent and near.any(func(e: Enemy) -> bool: return e.flat_dist(tw.tent.global_position) < 4.0): return true  # quái đã tới lều thì khỏi kén
	for i in near.size():
		for j in range(i + 1, near.size()):
			if near[i].flat_dist(near[j].global_position) <= 2.5: return true
	return false

# --- B4X ---
func _break_at(reach: float) -> Vector3:  # tường nứt của bước chuyện đang làm, nếu trong tầm
	var st: Variant = world.get("story")
	if st == null: return NO_WALL
	var q: Dictionary = st.now()
	if String(q.get("type", "")) != "break" or not q.has("at"): return NO_WALL
	var p := Vector3(float(q.at[0]), 0, float(q.at[1]))
	return p if Vector2(p.x - player.global_position.x, p.z - player.global_position.z).length() <= reach else NO_WALL

func _aim_wall() -> void:  # không có quái mà ở gần tường nứt: lao tự ném vào tường
	var id := Progress.main_weapon()
	if Stance.kind() != "still" or float(cd.get(id, 9.0)) > 0.0: return  # tới gần là ném, không bắt đứng gồng; đứng yên thì ném nặng, vỡ ngay
	var p := _break_at(float(Data.prog.target_range))
	if p == NO_WALL: return
	_wall = p; _free = true; player.face(p); _begin(id, null)

func _nets(dt: float, mv: bool) -> void:  # thế đánh và các thẻ cần nhìn từng nhịp
	Stance.step(mv, dt)
	if Stance.style() == "nap" and not mv and Stance.loaded() > 0 and cd.get(Progress.main_weapon(), 0.0) > Stance.gap(): cd[Progress.main_weapon()] = 0.0  # vừa dừng chân là xả ngay
	_orbit()
	if Stance.drop(): _puddle()
	if Stance.kind() == "run" and aiming(): Juice.ready(player, "run", Stance.k())  # không có quái thì chạy bình thường; Lao không có dấu tích
	if Traits.on("dung_vung"):
		_ward_cd = maxf(0.0, _ward_cd - dt); _still_t = 0.0 if mv else _still_t + dt
		if mv and _warding: player.health.ward = false; _warding = false
		elif not mv and _still_t >= float(Traits.def("dung_vung").sec) and _ward_cd <= 0.0 and not player.health.ward:
			player.health.ward = true; _warding = true; Juice.trait_fx(world, "dung_vung", player.global_position)
	if Traits.on("ne_sat"): _dodge()
	if Traits.on("vet_do"): _scoop(dt)

func _dodge() -> void:  # bị vùng đỏ phủ lúc sắp nổ mà thoát ra được
	var p := player.global_position
	for t: Telegraph in world._tele:
		var id := t.get_instance_id()
		if t.active and t._dur - t._t <= float(Traits.def("ne_sat").window) and t.covers(p): _near[id] = t.owner_id
		elif _near.has(id) and not t.covers(p):
			_near.erase(id); player.skill_left = maxf(0.0, player.skill_left - float(Traits.def("ne_sat").back)); Juice.trait_fx(world, "ne_sat", p)
		elif not t.active: _near.erase(id)

func _scoop(dt: float) -> void:  # đếm món vừa bay tới tay; cả đống rơi cùng lúc thì tính giãn ra
	_vet = maxf(0.0, _vet - dt)
	for q: Pickup in world._pick:
		if q.active and q._pull: _pulled[q] = true
		elif _pulled.has(q):
			_pulled.erase(q)
			if q.active or _vet > 0.0 or player.skill_left <= 0.0: continue
			var d := Traits.def("vet_do"); _vet = float(d.gap); player.skill_left = maxf(0.0, player.skill_left - float(d.back)); Juice.trait_fx(world, "vet_do", player.global_position)
