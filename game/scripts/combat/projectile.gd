class_name Projectile
extends Node3D
## Đạn dùng lại từ pool. Mỗi lần phóng có ID và danh sách đã trúng để không tính trùng một mục tiêu.
static var _next: int = 1
static var next: Dictionary = {}  # B4X: phần thưởng thế đánh cho phát sắp bắn (Stance.take), fire() nhận rồi xoá
var boost: float = 1.0  # nhân sát thương của phát này
const HEAVY_SIDE := 1.3
var _pin: float = 0.0
var _heavy: bool = false  # ném nặng: chạm đất, tường thì báo cho chuyện
var kieu: bool = false   # phát của kiểu đánh: to hơn, đuôi đậm
var active: bool = false
var id: int = 0
var weapon: String = ""
var from_enemy: bool = false
var ally: bool = false  # đạn của chòi: bám mục tiêu, sát thương cố định
var hot: bool = false
var power: float = 0.0
var aoe: float = 1.0
var _a: Vector3
var _b: Vector3
var _t: float
var _dur: float
var _arc: float
var _hit: Dictionary = {}
var _follow: Enemy
var bounce: int = 0      # đá nảy sang con khác thêm mấy lần (bàn chế tạo cấp 2, 3)
var _k: float = 1.0      # đòn nảy yếu hơn đòn chính
var _goc: bool = true    # phát ném ra từ tay; lần nảy là false, không tính vào "phát thứ 5", "cứ 6 phát"
var _models: Dictionary = {}
var _stone: bool = false
var _def: Dictionary = {}
var _bomblet: bool = false  # trái con của bom chùm
var _spin: Vector3
var _fly: String = "tumble"  # arrow: mũi theo hướng bay; spin: lộn vòng tới trước; whirl: xoay ngang; flat: boomerang bay vòng; tumble: lăn tự do
var _side: float = 0.0
var world: World
var _back: bool = false        # boomerang đang bay về tay
var tint := Color(1.0, 0.95, 0.80, 0.75)  # màu vệt của đạn chòi, viên ngọc
static var _shots: Dictionary = {}  # loại -> đã bắn mấy phát, để đếm "phát thứ 5", "cứ 6 phát"
const LOOK := ["hit", "hit", "hit", "icehit", "thunder", "lava", "lava", "hit", "hit"]  # hình trúng đòn theo bậc

func _ready() -> void: physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON

func _show(key: String, sc: float) -> void:
	for k: String in _models:
		_models[k].visible = k == key
	if not _models.has(key):
		var m: Node3D = Data.model("weapons", key).instantiate()
		Toon.apply(m, false, 0.9); add_child(m); _models[key] = m
	_models[key].scale = Vector3.ONE * sc

func fire(w: String, model: String, a: Vector3, b: Vector3, speed: float, arc: float, follow: Enemy = null) -> void:
	id = _next; _next += 1; weapon = w; _a = a; _b = b; _follow = follow; _t = 0.0; _arc = arc; _hit.clear(); active = true; visible = true; _back = false; tint = Color(1.0, 0.95, 0.80, 0.75)
	_dur = clampf(a.distance_to(b) / speed, 0.12, 1.2); _spin = Vector3(randf_range(6, 11), randf_range(2, 5), 0)
	boost = float(next.get("mult", 1.0)); _pin = float(next.get("pin", 0.0)); _heavy = bool(next.get("heavy", false)); var twin := bool(next.get("twin", false)); kieu = twin or next.has("pair") or next.has("style"); next = {}
	if w != "" and not from_enemy and not ally and not Data.is_stone(w) and B4x.cal(): b = world.wall_stop(a, b); _b = b; _dur = clampf(a.distance_to(b) / speed, 0.12, 1.2)
	_k = 1.0; _goc = not twin; bounce = 0; _stone = Data.is_stone(w); _def = Data.weapon(w) if w != "" else {}; _bomblet = false; _show(model, float(_def.get("size", 0.85)) * (1.0 if boost <= 1.0 else 1.25 if FxStrike.on() and not Juice.own(w) else 1.6)); _fly = String(_def.get("fly", "tumble")); _side = (1.5 if randf() < 0.5 else -1.5) if _fly == "flat" else 0.0; global_position = a; rotation = Vector3.ZERO; _aim((b - a).normalized() + Vector3.UP * arc * 4.0 / maxf(1.0, a.distance_to(b)), 0.0); reset_physics_interpolation()

func _aim(d: Vector3, dt: float) -> void:  # model vũ khí dựng với mũi ở trục Y
	match _fly:
		"arrow":
			if d.length() > 0.001:
				var y := d.normalized(); var x := y.cross(Vector3.UP).normalized() if absf(y.y) < 0.98 else Vector3.RIGHT; global_basis = Basis(x, y, x.cross(y))
		"spin":  # rìu: lộn quanh trục ngang, lưỡi quay về phía bay
			var f := Vector3(_b.x - _a.x, 0, _b.z - _a.z).normalized(); var t := _t * _dur * 17.0; var up := Vector3.UP * cos(t) + f * sin(t); var fw := f * cos(t) - Vector3.UP * sin(t); global_basis = Basis(fw, up, fw.cross(up))
		"whirl": rotation = Vector3(-PI * 0.5, _t * _dur * 19.0, 0)
		"flat": rotation = Vector3(-PI * 0.5 + 0.25, _t * _dur * 24.0, 0)
		_: rotation += _spin * dt

func _physics_process(dt: float) -> void:
	if not active:
		return
	_t += dt / _dur
	if _follow != null and is_instance_valid(_follow) and not _follow.health.dead and (_stone or ally):
		_b = _follow.global_position + Vector3.UP * _follow.mid
	var p := _a.lerp(_b, minf(_t, 1.0)); p.y += _arc * 4.0 * _t * (1.0 - _t)
	if _side != 0.0: var q := _b - _a; p += Vector3(-q.z, 0, q.x).normalized() * _side * sin(PI * minf(_t, 1.0))
	if _stone and world.stone_blocked(global_position, p):
		world.vfx.burst(world.wall_stop(global_position, p) if B4x.cal() else p, Color("#8d8a8e"), 5, 2.5); stop()
		return
	var big := weapon != "" and not _stone
	if _back:  # lượt về: trúng thêm lần nữa trên đường bay
		_b = world.player.global_position + Vector3.UP * 0.9
		for e in world.enemies_in(global_position, 0.9):
			if not _hit.has(e.get_instance_id()):
				_strike(e, _def, Progress.weapon_mult(weapon) * float(_def.passive.mult), false); e.knock(_a, 0.3)
				if not FxStrike.on(): world.vfx.impact(e.global_position + Vector3.UP * e.mid, false, Color(_def.hit))
	if Juice.own(weapon) or weapon != "" and FxStrike.on() and not _bomblet: pass  # đuôi do FxLayer vẽ
	elif _def.has("fam"):  # vệt màu theo bậc, từ cấp 5 trở lên thì đậm và to hơn
		var lit := Progress.sub_lv(weapon) >= int(Progress.rule().glow); var wd := (0.36 if lit else 0.24) * (1.15 if weapon == "xbow" else 1.0); world.vfx.trail(global_position, p, Color(Color(_def.trail), 0.85 if lit else 0.5), wd); world.vfx.trail(global_position, p, Color(1, 1, 0.94, 0.95), wd * 0.36)
	elif weapon != "":  # đồ hero ném: vệt màu ngoài, lõi trắng trong cho dễ nhìn hướng bay
		var wd := 0.40 if weapon in ["stone_boulder", "mix_xbow"] else (0.34 if big else 0.27); var tc := Color(_def.trail) if _def.has("trail") else (Color(1.0, 0.55, 0.18) if big else Color("#ffd98f")); world.vfx.trail(global_position, p, Color(tc, 0.80), wd); world.vfx.trail(global_position, p, Color(1, 1, 0.94, 0.95), wd * 0.38)
	else: world.vfx.trail(global_position, p, Color(1.0, 0.55, 0.18, 0.85) if big or hot and ally else (Color(1.0, 0.45, 0.35, 0.7) if from_enemy else tint), 0.30 if big else 0.20)
	_aim(p - global_position, dt); global_position = p
	if _t >= 1.0:
		_land()

func _land() -> void:
	stop()
	if _back: _back = false; return
	if from_enemy:
		world.vfx.burst(_b, Color("#8d8a8e"), 7, 3.0); Audio.sfx("da_roi", 0.9)
		world.enemy_impact(_b, power, aoe)
		var pl := world.player
		if pl and Vector2(pl.global_position.x - _b.x, pl.global_position.z - _b.z).length() <= aoe:
			pl.health.hit(power, 1.0, 1.0, false)
		return
	if ally:
		world.vfx.impact(_b, hot, Color("#ffb04a") if hot else Color("#fff0b8")); Audio.sfx("da_trung_nguoi", 0.45, 0.12)
		if is_instance_valid(_follow) and not _follow.health.dead:
			_follow.health.hit(power, 1.0, 1.0, false, "fire" if hot else ""); _follow.knock(_a, 0.35)
		return
	if _heavy: _ground_hit()
	elif weapon == Progress.main_weapon() and Stance.kind() == "still": _light_hit()
	if _def.has("fam"): _land_fam(); return
	var d := Data.weapon(weapon); var like := String(d.get("as", weapon))  # món ghép mượn hiệu ứng của món gốc
	var mult := Progress.weapon_mult(weapon)
	var crit := randf() < Progress.crit()
	if _stone:
		var e := _follow; var hc := Color(_def.get("hit", "#fff0b8"))
		if e != null and is_instance_valid(e) and not e.health.dead and e.flat_dist(_b) < float(e.def.radius) + 0.6:
			_strike(e, d, mult * _k, crit); e.knock(_a, float(_def.get("knock", 0.75 if crit else 0.5))); world.shake(0.06 if crit else 0.025)
			if _def.has("chain"): _chain(e, mult * _k)
		if float(_def.radius) > 0.0:  # đá tảng, nham thạch: văng ra xung quanh
			var sr := Progress.weapon_radius(weapon); world.shake(0.05)
			if weapon == "stone_boulder": world.vfx.quake(_b, sr, Color("#ffcf7a"))
			else: world.vfx.ring(_b, sr, hc, false, 0.3); world.vfx.crack(_b, sr, hc, 0.9)
			for o in world.enemies_in(_b, sr):
				if o != e: _strike(o, d, mult * _k * 0.6, false); o.knock(_b, float(_def.get("knock", 0.4)))
		if not (FxStrike.on() and Juice.own(weapon)) or like in ["stone_ice", "stone_thunder", "stone_lava"]:  # Ná, Lao đã có Juice.hit vẽ ngay chỗ trúng: thêm chớp ở đây là hai điểm sáng lạc nhau
			world.vfx.impact(_b, crit or weapon == "stone_boulder", hc, String({"stone_ice": "icehit", "stone_thunder": "thunder", "stone_lava": "lava"}.get(like, "hit")))
		Audio.sfx("da_trung_nguoi", 0.8, 0.10); _again(e if is_instance_valid(e) else null)
		if like in ["stone_ice", "stone_thunder"]: Audio.sfx("bang_vo" if like == "stone_ice" else "set_danh", 0.35, 0.1)
		return
	var r := Progress.weapon_radius(weapon)
	if _bomblet: r *= 0.75; mult *= 0.6
	var fire := String(d.element) in ["fire", ""]
	if d.has("cloud") and not _bomblet: var c := Cloud.new(); c.world = world; c.r = r; c.left = float(d.cloud); c.gas = String(d.get("gas", "poison")); world.add_child(c); c.global_position = Vector3(_b.x, 0, _b.z)
	match like:
		"mix_steam": world.vfx.frost(_b, r * 0.7); world.vfx.stomp(_b, r); world.vfx.burst(_b, Color("#eaf7ff"), 12, 5.0); Audio.sfx("bang_vo", 0.7); Audio.sfx("bom_no", 0.5); world.shake(0.14)
		"bomb_ice": world.vfx.frost(_b, r); Audio.sfx("bang_vo", 1.0); Audio.sfx("bom_no", 0.25); world.shake(0.1)
		"bomb_poison":
			world.vfx.toxic(_b, r); Audio.sfx("no_doc", 0.9)
		"bomb_cluster":
			if not _bomblet: _split(int(d.split))
	if like == "bomb_cluster":  # boomerang đập mạnh rồi vỡ mảnh, không nổ lửa
		if _bomblet: world.vfx.impact(_b, false, Color("#ffe9b8")); Audio.sfx("da_trung_nguoi", 0.45, 0.16)
		else: world.vfx.quake(_b, r, Color("#ffcf7a")); Audio.sfx("da_trung_nguoi", 0.95); world.shake(0.1)
	elif like in ["bomb_ice", "bomb_poison", "mix_steam"]: pass
	elif fire:
		world.vfx.explosion(_b, r); Audio.sfx("bom_no", 0.45 if _bomblet else 0.8, 0.12); world.shake(0.05 if _bomblet else 0.12)
	else:
		world.vfx.splash(_b, r); Audio.sfx("nuoc_ban", 0.9)
	for e in world.enemies_in(_b, r):
		_strike(e, d, mult, crit); e.knock(_b, float(d.get("knock", 0.9 if fire else 0.3)))
	if d.has("chain") and not _bomblet:  # rìu sấm: sét nhảy từ con gần tâm nhất ra ngoài
		var near: Enemy = null
		for e in world.enemies_in(_b, r + 1.0):
			if near == null or e.flat_dist(_b) < near.flat_dist(_b): near = e
		if near: _chain(near, mult); Audio.sfx("set_danh", 0.5, 0.1)

## Vũ khí 6 loại × 8 bậc: đòn chính, rồi hiệu ứng của bậc, rồi nội tại của loại.
func _land_fam() -> void:
	var d := _def; var t := int(d.tier); var hc := Color(d.hit); var mult := Progress.weapon_mult(weapon); var crit := randf() < Progress.crit(); var n := int(_shots.get(weapon, 0)) + (1 if _goc else 0); _shots[weapon] = n
	var ps: Dictionary = d.passive; var kn := float(d.get("knock", 0.5)) + (float(ps.add) if ps.k == "push" else 0.0) + (0.25 if crit else 0.0); var r := Progress.weapon_radius(weapon) if float(d.radius) > 0.0 else 0.0; var e: Enemy = _follow if _follow != null and is_instance_valid(_follow) and not _follow.health.dead else null; var hits: Array[Enemy] = []
	if _stone:
		if e != null and e.flat_dist(_b) < float(e.def.radius) + 0.6:
			_strike(e, d, mult * _k, crit); e.knock(_a, kn); hits.append(e)
			if not Juice.own(weapon): world.shake(0.06 if crit else 0.025)  # Ná, Lao: rung do FxLayer quyết, lấy mức lớn nhất
		if r > 0.0:
			for o in world.enemies_in(_b, r):
				if o != e: _strike(o, d, mult * _k * 0.6, false); o.knock(_b, kn * 0.8); hits.append(o)
		if t > 2 or not Juice.own(weapon) and not FxStrike.on(): world.vfx.impact(_b, crit or r > 0.0, hc, LOOK[t])
		if not Juice.own(weapon): Audio.sfx("da_trung_nguoi", 0.8, 0.10)
		if weapon == "xbow": world.vfx.smack(_b, r, hc); world.shake(0.05)
		elif r > 0.0:
			if FxStrike.on(): FxFine.of(world).haze(Vector3(_b.x, 0, _b.z), r, 0.30, 0.8, hc.lightened(0.3), hc.darkened(0.25))
			else: world.vfx.ring(_b, r, hc, false, 0.3)
	else:
		for o in world.enemies_in(_b, r):
			var big: bool = ps.k == "big" and (o.def.get("elite", false) or o.def.get("boss", false)); _strike(o, d, mult * (float(ps.mult) if big else 1.0), crit); o.knock(_b, kn); hits.append(o)
		if weapon == "blow": world.vfx.toxic(_b, r); Audio.sfx("no_doc", 0.7)
		elif t in [5, 6]: world.vfx.explosion(_b, r)
		elif t != 3: world.vfx.smack(_b, r, hc, weapon != "rang")
		if weapon != "blow": Audio.sfx("bom_no" if t in [5, 6] else "da_trung_nguoi", 0.7, 0.12); world.shake(0.1)
	match t:  # tiếng và hình riêng của bậc
		3:
			if not _stone: world.vfx.frost(_b, r)
			Audio.sfx("bang_vo", 0.4 if _stone else 0.8, 0.1)
		4: Audio.sfx("set_danh", 0.35, 0.1)
	if d.has("chain") and not hits.is_empty(): _chain(hits[0], mult * _k)
	if d.has("cloud"): Cloud.drop(world, _b, maxf(1.3, r * 0.8), float(d.cloud), d.gas, mult)
	if d.has("jade"): _jade(e, float(d.base_damage) * mult * _k * 0.35)
	if d.has("spirit") and _goc and n % int(d.spirit) == 0: Spirit.rush(world, weapon, world.player.global_position, _b, float(d.base_damage) * mult * 2.5)
	match String(ps.k):
		"stun":
			if _goc and n % int(ps.every) == 0 and e != null and not e.health.dead and not e.def.get("boss", false) and e.rock == 0: e._stun = maxf(e._stun, float(ps.sec)); world.vfx.flash(e.global_position + Vector3.UP * (e.mid + 0.6), 1.0, Color("#fff3a0"), 0.2)
		"pierce":
			if e != null: _pierce(e, d, mult * _k * float(ps.mult))
	if weapon == "rang": _go_home()
	elif _stone: _again(e)

func _pierce(e: Enemy, d: Dictionary, mult: float) -> void:  # tên xuyên qua, trúng con đứng sau
	var dir := Vector3(_b.x - _a.x, 0, _b.z - _a.z).normalized(); var best: Enemy = null; var bd := 4.5
	for o in world.enemies_in(_b, 4.5):
		var v := o.global_position - _b; v.y = 0.0
		if o != e and not _hit.has(o.get_instance_id()) and not o.hidden_now and v.length() < bd and v.normalized().dot(dir) > 0.6: bd = v.length(); best = o
	if best == null: return
	var to := best.global_position + Vector3.UP * best.mid; _strike(best, d, mult, false); best.knock(_b, 0.3)
	if FxStrike.on(): FxFine.of(world).lance(to, (to - _b).normalized(), _b.distance_to(to) * 1.1, 0.24, 0.20, FxHit._mau(Color(d.trail)), 1.1, 0.0); return
	world.vfx.trail(_b, to, Color(Color(d.trail), 0.9), 0.24); world.vfx.trail(_b, to, Color(1, 1, 0.94, 0.95), 0.09); world.vfx.impact(to, false, Color(d.hit))

func _jade(e: Enemy, n: float) -> void:  # viên ngọc bay theo, tự tìm con gần nhất khác con vừa trúng
	var best: Enemy = e if e != null and not e.health.dead else null; var bd := 6.0
	for o in world.enemies_in(_b, 6.0):
		if o != e and not o.hidden_now and o.flat_dist(_b) < bd: bd = o.flat_dist(_b); best = o
	if best == null: return
	for q in world._proj:
		if q.active or q == self: continue
		q.from_enemy = false; q.ally = true; q.hot = false; q.power = n; q.fire("", "pr_ball_7", _b + Vector3.UP * 0.5, best.global_position + Vector3.UP * best.mid, 11.0, 1.1, best); q.tint = Color(0.37, 0.90, 0.72, 0.85); return

func _go_home() -> void:  # boomerang quay về tay
	var from := _b; var w := weapon; fire(w, Progress.weapon_shot(w), from + Vector3.UP * 0.5, world.player.global_position + Vector3.UP * 0.9, 13.0, 3.0 if B4x.cal() and world.stone_blocked(from, world.player.global_position) else 0.4); _back = true  # có vách chắn giữa thì bay vồng qua đỉnh vách

func _chain(e: Enemy, mult: float) -> void:  # đá sét: giật lần lượt sang con gần nhất
	var from := e; var at := _b
	for i in int(_def.chain):
		var best: Enemy = null; var bd := 4.2
		for o in world.enemies_in(from.global_position, 4.2):
			if not o.health.dead and not o.hidden_now and not _hit.has(o.get_instance_id()) and o.flat_dist(from.global_position) < bd: bd = o.flat_dist(from.global_position); best = o
		if best == null: return
		var to := best.global_position + Vector3.UP * best.mid; world.vfx.lightning(at, to, Color("#ffd93a")); world.vfx.sparks(to, Color("#fff27a"), 5, 6.0); _strike(best, _def, mult * 0.6, false); best.knock(from.global_position, 0.25); from = best; at = to

func _split(n: int) -> void:  # bom chùm: trái con văng ra bốn phía
	var free := world._proj.filter(func(o: Projectile) -> bool: return not o.active and o != self)  # quả vừa nổ cũng đang "trống", đừng lấy trúng chính nó
	for i in mini(n, free.size()):
		var q: Projectile = free[i]
		var a := TAU * (i + randf() * 0.5) / n; var to := world.inside(Vector3(_b.x, 0, _b.z) + Vector3(cos(a), 0, sin(a)) * randf_range(1.6, 2.4)); q.from_enemy = false; q.ally = false; q.fire(weapon, "pr_shard", _b + Vector3.UP * 0.3, to + Vector3.UP * 0.1, 6.0, 1.5); q._bomblet = true; q._fly = "tumble"; q._side = 0.0

func _again(e: Enemy) -> void:  # nảy sang con gần nhất chưa trúng
	if bounce <= 0: return
	var best: Enemy = null; var bd := 4.5
	for o in world.enemies_in(_b, 4.5):
		if o != e and not o.health.dead and not o.hidden_now and not _hit.has(o.get_instance_id()) and o.flat_dist(_b) < bd: bd = o.flat_dist(_b); best = o
	if best == null: return
	var left := bounce - 1; var k := _k * 0.65; var old := _hit.duplicate(); fire(weapon, Progress.weapon_shot(weapon), _b, best.global_position + Vector3.UP * best.mid, 20.0, 0.08, best); bounce = left; _k = k; _goc = false; _hit = old

func _strike(e: Enemy, d: Dictionary, mult: float, crit: bool) -> void:
	if _hit.has(e.get_instance_id()):
		return
	_hit[e.get_instance_id()] = true
	var manh := boost if not _heavy or e == _follow or _follow == null and _hit.size() == 1 else minf(boost, HEAVY_SIDE)  # ném nặng: chỉ con giữa tâm ăn trọn, để Lao không áp đảo khi đánh đàn
	mult *= manh * Traits.damage_mult(world)
	var ngam := Progress.weapon_mult(weapon) if d.has("fam") else 1.0  # cháy, độc ngấm theo đúng hệ số sát thương của vũ khí này
	if d.has("also"): e.health.status.apply(d.also, ngam)
	var gong := e.state == Enemy.St.WINDUP  # nhìn trước khi đánh: đòn này có thể huỷ cú gồng
	e.health.hit(float(d.base_damage), mult, 1.0, crit, d.element, "hit", ngam)
	Juice.hit(e, weapon, e.global_position + Vector3.UP * e.mid, Vector3(_b.x - _a.x, 0, _b.z - _a.z).normalized(), boost > 1.0, crit)
	if kieu and FxStrike.on(): var ff := FxFine.of(world); var at := e.global_position + Vector3.UP * e.mid; ff.flare(at, 1.25, 0.14, 0.9, FxLayer.LUA_VANG, 0.0, false, 0.6); ff.sparks(at, FxTier.count(7), 6.0, 0.06, 0.34, FxLayer.LUA_VANG, Vector2(0.1, 1.0), Vector3(_b.x - _a.x, 0, _b.z - _a.z).normalized(), 0.8)
	if e.health.dead: return
	if _pin > 0.0: e.pin(_pin)
	if gong and Progress.weapon_radius(weapon) > 0.0 and e.rock == 0 and not e.def.get("boss", false) and Traits.on("pha_don"):
		e.stagger(float(Traits.def("pha_don").sec)); Juice.trait_fx(world, "pha_don", e.global_position)

func _ground_hit() -> void:  # B4X: Level quyết định tường nào vỡ, thân gỗ nào đổ
	var st: Variant = world.get("story")
	if st != null: st.on_strong_hit(_b, maxf(1.0, Progress.weapon_radius(weapon)))

func _light_hit() -> void:  # lao thường vẫn làm tường nứt thêm, ném nặng chỉ là nhanh hơn
	var st: Variant = world.get("story")
	if st != null: st.on_light_hit(_b)

func stop() -> void:
	active = false; visible = false; scale = Vector3.ONE
