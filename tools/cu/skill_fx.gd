class_name SkillFx
extends Node3D
## Kỹ năng tự tung của chế độ Lưng Rùa, đi theo vũ khí ở ô chính. Hình lấy từ Eteru (xem flip.gd), ở đây chỉ lo chỗ đặt và lúc trúng đòn.
## Mỗi lần tung là một node, xong việc tự biến mất. Mốc giờ (giây) đo theo khung hình có va chạm.
const SHEETS := {"slam": ["rift_e", "rift_se", "rift_s", "rift_ne", "rift_n"], "meteor": ["quills"], "roll": ["orbit"], "shield": ["bone"], "claws": ["claws"], "bombs": ["nails"], "spikes": ["briar"]}
var world: World
var id: String
var d: Dictionary
var k: float = 1.0       # nhân sát thương theo cấp và nâng cấp
var lv: int = 1
var _t: float = 0.0
var _life: float = 0.0
var _hit: float = 0.0
var _n: int = 0          # đã tới nhịp thứ mấy
var _dir := Vector3.BACK
var _seen: Array[Enemy] = []
var _bub: Flip

static func sheets(sid: String) -> Array: return SHEETS.get(sid, [])
static func cast(w: World, sid: String) -> void:
	var f := SkillFx.new(); f.world = w; f.id = sid; f.d = Data.skills.items[sid]; f.lv = Progress.skill_lv(sid); f.k = Progress.skill_mult(); w.add_child(f)

func _ready() -> void:
	global_position = _flat(world.player.global_position); add_to_group("skill_fx"); var r := float(d.radius)
	match id:
		"slam": _life = 0.75; _crack()
		"meteor":
			_life = 1.75; global_position = _crowd(float(d.use), r); world.vfx.skill("quills", global_position, r / 2.35); Audio.sfx("vut_lon", 0.9)
		"roll":
			_life = 1.4; global_position = _crowd(float(d.use), r); world.vfx.fall_mark(global_position, r, Color("#ff8a3a"), 0.64); world.vfx.skill("orbit", global_position, r / 2.2); Audio.sfx("rua_buoc", 0.7)
		"claws":
			_life = 0.8; var e := _near(); _dir = Vector3(sin(world.player._yaw_to), 0, cos(world.player._yaw_to)) if e == null else _flat(e.global_position - global_position).normalized()
			global_position = world.inside(global_position + _dir * (1.6 if e == null else clampf(e.flat_dist(global_position), 1.2, 3.2))); global_position.y = 0.0; world.vfx.skill("claws", global_position + Vector3.DOWN * 1.7, r / 2.45, 1.0, 0.0, 1.0); Audio.sfx("vut_lon", 1.0)
		"bombs": _life = 1.5; world.vfx.skill("nails", global_position, r / 1.98); Audio.sfx("nem_vut", 0.8)
		"spikes": _life = 2.0 + 0.12 * (lv - 1); world.vfx.skill("briar", global_position, r / 1.75, 1.0, 0.0, 0.0, 0.86); Audio.sfx("gai_moc", 1.0)
		"shield":
			_life = float(d.time) + 0.5 * (lv - 1); world.player.health.guard = 0.5; _bub = Flip.new(); _bub.loop = true; add_child(_bub); _bub.skill("bone", global_position, 0.72); _bub.alpha(0.0); world.vfx.ring(global_position, r, Color("#f2e3bd")); Audio.sfx("khien_xuong", 1.0, 0.0)

static func _flat(v: Vector3) -> Vector3: return Vector3(v.x, 0, v.z)
func _hurt(e: Enemy, n: float) -> void: e.health.hit(n, k, 1.0, false, "", "skill")
func _seen_foes(r: float) -> Array[Enemy]: return world.enemies_in(world.player.global_position, r).filter(func(q: Enemy) -> bool: return not q.hidden_now and not q.health.dead)
func _near() -> Enemy:
	var o: Enemy = null
	for e in _seen_foes(9.0):
		if o == null or e.flat_dist(world.player.global_position) < o.flat_dist(world.player.global_position): o = e
	return o
func _crowd(reach: float, r: float) -> Vector3:  # chỗ quái đứng dày nhất quanh mình
	var best := _flat(world.player.global_position); var top := 0
	for e in _seen_foes(reach + 0.5):
		var c := Vector3.ZERO; var g := world.enemies_in(e.global_position, r * 0.8)
		for q in g: c += _flat(q.global_position)
		if g.size() > top: top = g.size(); best = c / g.size()
	return best
func _area(n: float, knock: float = 0.0) -> void:
	for e in world.enemies_in(global_position, float(d.radius)):
		_hurt(e, n)
		if knock > 0.0: e.push(global_position, knock)

const CRACK := 5.0  # đường nứt trong ảnh dài 5 m
func _crack() -> void:  # ảnh có năm hướng, bên trái lấy ảnh lật, phần lệch còn lại quay thêm trên màn hình
	_dir = _best_line()
	var mir := -1.0 if _dir.x < 0.0 else 1.0; var a := atan2(_dir.z, absf(_dir.x)); var i := clampi(roundi(a / (PI * 0.25)), -2, 2); var b := i * PI * 0.25; var q := sin(deg_to_rad(50.0)); var rot := (atan2(-sin(a) * q, cos(a)) - atan2(-sin(b) * q, cos(b))) * mir
	var z := float(d.reach) / CRACK; world.vfx.skill(["rift_n", "rift_ne", "rift_e", "rift_se", "rift_s"][i + 2], global_position + _dir * (float(d.reach) * 0.5 + 0.2), z, mir, rot, -1.0)
	world.vfx.dust(global_position, 1.0); world.vfx.rocks(global_position, Vfx.ROCK, 6, 6.0, 0.8); Audio.sfx("bom_no_to"); Audio.buzz(40); world.shake(0.24)
	for f in world.enemies_in(global_position, 1.9): _strike(f, global_position)  # con đang bám sát chân cũng dính

func _in_line(e: Enemy, dir: Vector3, l: float) -> bool:
	var v := _flat(e.global_position) - global_position; var x := v.dot(dir); return x > -0.3 and x < l + 0.3 and absf(v.dot(dir.cross(Vector3.UP))) < float(d.radius) * 0.75 + float(e.def.radius)
func _best_line() -> Vector3:  # hướng trúng nhiều quái nhất: thử từng con và khe giữa hai con
	var o := Vector3(sin(world.player._yaw_to), 0, cos(world.player._yaw_to)); var top := -1; var g := _seen_foes(float(d.reach)); g.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.flat_dist(global_position) < b.flat_dist(global_position)); g = g.slice(0, 10); var c: Array[Vector3] = []
	for i in g.size():
		for j in range(i, g.size()): c.append((g[i].global_position + g[j].global_position) * 0.5)
	for p in c:
		var dir := _flat(p) - global_position
		if dir.length() < 0.3: continue
		dir = dir.normalized(); var n := g.filter(func(e: Enemy) -> bool: return _in_line(e, dir, float(d.reach))).size()
		if n > top: top = n; o = dir
	return o

func _strike(e: Enemy, from: Vector3) -> void:
	if _seen.has(e): return
	_seen.append(e); _hurt(e, float(d.damage)); e.push(from, float(d.knock)); world.vfx.impact(e.global_position + Vector3.UP * e.mid, false)

func _physics_process(dt: float) -> void:
	_t += dt; _life -= dt; _hit -= dt; var pl := world.player
	match id:
		"slam":
			var l := clampf(_t / 0.46, 0.0, 1.0) * float(d.reach)
			for e in world.enemies.duplicate():
				if e.health.dead or _seen.has(e): continue
				if _in_line(e, _dir, l): _strike(e, _flat(e.global_position) - _dir)
		"meteor":  # tên chạm đất từ giây 0,38 tới 1,45
			var n := int(d.count) + lv - 1
			while _n < n and _t >= 0.38 + 1.07 * _n / n: _n += 1; _area(float(d.damage), 0.12); world.shake(0.05); Audio.sfx("da_trung_nguoi", 0.7, 0.15)
		"roll":
			if _n == 0 and _t >= 0.64: _n = 1; _area(float(d.damage), float(d.knock)); world.vfx.rocks(global_position, Color("#7d5a48"), 14, 9.0, 1.4); world.vfx.flash(global_position + Vector3.UP * 0.6, 2.2, Color("#ffd08a"), 0.16); world.shake(0.34); Audio.sfx("bom_no_to"); Audio.buzz(50)
		"claws":
			if _n == 0 and _t >= 0.10: _n = 1; _area(float(d.damage)); world.shake(0.10); Audio.sfx("da_trung_nguoi", 1.0)
			elif _n == 1 and _t >= 0.28: _n = 2; _area(float(d.damage)); world.shake(0.12); Audio.sfx("da_trung_nguoi", 1.0); Audio.sfx("nem_vut", 0.8)
			elif _n == 2 and _t >= 0.42: _n = 3; _area(float(d.damage) * 1.4, float(d.knock)); world.shake(0.22); Audio.sfx("bom_no", 0.9); Audio.buzz(35)
		"bombs":  # năm cọc cắm lần lượt, cọc cuối xuống thì sét đánh
			while _n < 5 and _t >= 0.22 + 0.14 * _n:
				var a := TAU * _n / 5.0; var p := global_position + Vector3(cos(a), 0, sin(a)) * float(d.radius) * 0.76; _n += 1; world.vfx.dust(p, 0.7); Audio.sfx("da_trung_nguoi", 0.6, 0.15); world.shake(0.04)
				for e in world.enemies_in(p, 1.0): _hurt(e, float(d.stake))
			if _n == 5 and _t >= 0.91: _n = 6; _area(float(d.damage), 1.6); world.vfx.flash(global_position + Vector3.UP, 2.4, Color("#fff3c0"), 0.14); world.shake(0.30); Audio.sfx("set_danh", 1.0); Audio.sfx("bom_no_to", 0.7); Audio.buzz(45)
		"spikes":  # gai mọc: trói chân, đâm từng nhịp, hồi máu
			var n := int(d.count) + lv - 1
			while _n < n and _t >= 0.45 + 1.35 * _n / n:
				_n += 1; var g := world.enemies_in(global_position, float(d.radius))
				for e in g:
					_hurt(e, float(d.damage))
					if not e.def.get("boss", false): e._stun = maxf(e._stun, 0.45 if e.def.get("elite", false) else 0.8)
				if not g.is_empty() and not pl.health.dead: pl.health.heal(1)
				Audio.sfx("da_trung_nguoi", 0.5, 0.15)
		"shield":
			global_position = pl.global_position; _bub.global_position = _flat(global_position); _bub.alpha(minf(_t / 0.25, clampf(_life / 0.4, 0.0, 1.0)) * (0.42 + maxf(0.0, _hit) * 0.9))
			if _hit <= 0.0:
				var g := world.enemies_in(global_position, float(d.radius)); _hit = 0.35 if not g.is_empty() else 0.0
				for e in g: _hurt(e, float(d.damage)); e.knock(global_position, 0.6); world.vfx.impact(e.global_position + Vector3.UP * e.mid, false)
			if pl.health.dead: _life = 0.0
	if _life <= 0.0: queue_free()

func _exit_tree() -> void:
	if id == "shield" and is_instance_valid(world.player): world.player.health.guard = 1.0
