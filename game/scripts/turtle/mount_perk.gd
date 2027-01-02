class_name MountPerk
extends RefCounted
## Lợi thế riêng của từng con thú cưỡi, đọc từ ô "perk" trong mounts.json. TurtleWorld gọi step() mỗi nhịp lúc đi săn và ram() khi thú húc trúng.
var tw: TurtleWorld
var _id: String = ""
var _q: Dictionary = {}
var _t: float = 0.0       # đếm tới lần dùng kế
var _far: float = 0.0     # đã chạy liền bao xa
var _leap: float = 0.0
var _seen: Dictionary = {}
var dealt: int = 0        # tổng sát thương thú gây ra, để bot đo cân bằng
const JADE := Color("#5fe6b8")

func _init(w: TurtleWorld) -> void: tw = w

func kind() -> String: return String(_q.get("k", ""))
func _dmg() -> float: return Progress.mount_stat("dmg") * float(_q.get("mul", 1.0))
func _hit(e: Enemy, n: float, el: String = "", ngam: float = 1.0) -> void: var h := e.health.hp; e.health.hit(n, 1.0 + Progress.up("dmg"), 1.0, false, el, "skill", ngam); dealt += h - e.health.hp
func _foes(p: Vector3, r: float) -> Array: return tw.enemies_in(p, r).filter(func(e: Enemy) -> bool: return not e.hidden_now)
func _near(p: Vector3, r: float, skip: Array = []) -> Enemy:
	var best: Enemy = null; var bd := 99.0
	for e: Enemy in _foes(p, r):
		if not skip.has(e) and e.flat_dist(p) < bd: bd = e.flat_dist(p); best = e
	return best
func _dir() -> Vector3:  # hướng đang chạy, đứng yên thì theo hướng mặt
	var v := tw.player.velocity; v.y = 0.0
	return v.normalized() if v.length() > 0.5 else Vector3(sin(tw.player._yaw_to), 0, cos(tw.player._yaw_to))

func off() -> void:  # xuống thú hoặc đổi con: xoá mọi thứ còn treo
	_id = ""; _q = {}; _t = 0.0; _far = 0.0; _leap = 0.0; _seen.clear(); Progress.mount_rush = 0.0
	if tw.player and is_instance_valid(tw.player): tw.player.health.ward = false

func step(dt: float, p: Vector3) -> void:
	var id := Progress.mount_id() if tw.player.mount != null else ""
	if id != _id:
		off(); _id = id
		if id != "": _q = Data.mounts.items[id].get("perk", {})
	if _q.is_empty(): return
	_t = maxf(0.0, _t - dt); var v := tw.player.velocity.length(); var fast := v > 2.4
	match kind():
		"heal":
			if _t <= 0.0: _t = 1.0; tw.player.health.heal(maxi(1, roundi(tw.player.health.max_hp * float(_q.pct))))
		"rush":
			_far = _far + v * dt if fast else maxf(0.0, _far - dt * 20.0); Progress.mount_rush = float(_q.speed) * charge()
		"trail":
			if fast and _t <= 0.0: _t = float(_q.every); Cloud.drop(tw, p - _dir() * 1.3, float(_q.r), float(_q.sec), "burn", _burn())
		"peck":
			if _t > 0.0 or fast: return
			var e := _near(p + _dir() * 1.0, float(_q.r) - 0.6)
			if e: _t = float(_q.every); _hit(e, _dmg()); e.knock(p, 0.6); tw.vfx.impact(e.global_position + Vector3.UP * e.mid, false); Audio.sfx("da_trung_nguoi", 0.6, 0.1)
		"tail":
			if _t > 0.0: return
			var d := _dir(); var l := _foes(p - d * 1.2, float(_q.r) - 0.8).filter(func(e: Enemy) -> bool: return (e.global_position - p).dot(d) < 0.0)
			if l.is_empty(): return
			_t = float(_q.every); tw.vfx.smack(p - d * 1.7, 1.8, Color("#ffb070")); Audio.sfx("vut_lon", 0.6, 0.1)
			for e: Enemy in l: _hit(e, _dmg()); e.knock(p, 1.8)
		"stomp":
			if _t > 0.0 or _foes(p, float(_q.r) - 0.6).is_empty(): return
			_t = float(_q.every); tw.vfx.smack(p, float(_q.r), Color("#ffe0a0")); tw.shake(0.12); Audio.sfx("bom_no", 0.35, 0.1)
			for e: Enemy in _foes(p, float(_q.r)): _hit(e, _dmg()); e.push(p, 2.4)
		"gem":
			if _t > 0.0: return
			var e := _near(p, float(_q.r)); var o := tw._free_proj()
			if e == null or o == null: return
			_t = float(_q.every); o.from_enemy = false; o.ally = true; o.hot = false; o.power = _dmg(); o.fire("", "pr_ball_7", p + Vector3.UP * 2.0 - _dir() * 0.8, e.global_position + Vector3.UP * e.mid, 11.0, 1.1, e); o.tint = Color(JADE, 0.85)
		"ward":
			if _t <= 0.0 and not tw.player.health.ward: tw.player.health.ward = true; tw.vfx.ring(p, 1.5, JADE, false, 0.4)
		"leap":
			_leap = maxf(0.0, _leap - dt); Progress.mount_rush = float(_q.speed) if _leap > 0.0 else 0.0
			if _t > 0.0 or not fast: return
			var d := _dir()
			for e: Enemy in _foes(p, float(_q.far)):
				var to := e.global_position - p; to.y = 0.0
				if to.length() < float(_q.near) or to.normalized().dot(d) < 0.85: continue
				_t = float(_q.every); _leap = float(_q.sec); tw.vfx.ring(p, 1.3, JADE, false, 0.3); Audio.sfx("vut_lon", 0.5, 0.1); return

func charge() -> float: return clampf(_far / float(_q.get("far", 1.0)), 0.0, 1.0)
func _burn() -> float: return maxf(1.0, _dmg() / float(Data.statuses.items.burn.tick_damage))
func warded() -> void:  # vừa đỡ hộ một đòn
	_t = float(_q.get("every", 10.0)); var p := tw.player.global_position; tw.vfx.ring(p, 1.8, JADE, false, 0.35); tw.vfx.sparks(p + Vector3.UP * 1.2, JADE, 8, 7.0); Audio.sfx("da_trung_nguoi", 0.7, 0.0)

func _break(e: Enemy) -> void:  # Lợn Gai đã liên kết với Heo Đá Già: húc là rơi giáp đá; trong chính chuyến săn ấy thì được dùng thử
	if tw.trip and tw.trip.act is HuntBoar and e == tw.trip.act.e: tw.trip.act.peel(); return
	if Side.on() and Side.bond(Progress.mount_id()): e.peel(1.2); tw._ram[e.get_instance_id()] = 1.3
func ram(e: Enemy, p: Vector3, big: bool = true) -> void:  # cú húc: sát thương gốc rồi cộng nét riêng của con thú
	var n := Progress.mount_stat("dmg"); var el := ""; var kn := 1.5; var i := e.get_instance_id(); var c := Color("#fff0b8")
	match kind():
		"first":
			if not _seen.has(i): _seen[i] = true; n *= float(_q.mul); c = Color("#ffd35a")
		"ice": el = "ice"; c = Color("#a8ecff")
		"burn": el = "fire"; c = Color("#ff9a3c")
		"rush": n *= 1.0 + float(_q.mul) * charge()
		"leap": if _leap > 0.0: n *= 1.0 + float(_q.mul); c = JADE
		"line": kn = float(_q.knock)
	if e.rock > 0 and big: _break(e)
	_hit(e, n, el, _burn() if el == "fire" else 1.0); e.knock(p, kn); tw.vfx.impact(e.global_position + Vector3.UP * e.mid, true, c)
	if not big: return
	match kind():
		"spark":
			var from: Enemy = e; var l: Array = [e]
			for k in int(_q.n):
				var o := _near(from.global_position, float(_q.r), l)
				if o == null: break
				l.append(o); tw.vfx.lightning(from.global_position + Vector3.UP * from.mid, o.global_position + Vector3.UP * o.mid, Color("#ffd93a")); _hit(o, n * float(_q.mul)); o.knock(from.global_position, 0.4); from = o
			if l.size() > 1: Audio.sfx("set_danh", 0.4, 0.1)
		"line":
			var d := _dir()
			for o: Enemy in _foes(p + d * float(_q.len) * 0.5, float(_q.len) * 0.5 + 0.4):
				var to := o.global_position - p; to.y = 0.0
				if o == e or tw._ram.has(o.get_instance_id()) or to.dot(d) < 0.0 or (to - d * to.dot(d)).length() > float(_q.wide) + float(o.def.radius): continue
				tw._ram[o.get_instance_id()] = Progress.mount_stat("cd"); ram(o, p, false)
			tw.vfx.crack(p + d * float(_q.len) * 0.6, 1.3, Color("#ff9a4a"), 0.5)
