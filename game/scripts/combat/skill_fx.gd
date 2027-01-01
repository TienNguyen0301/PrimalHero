class_name SkillFx
extends Node3D
## Kỹ năng của vũ khí ở ô chính. Mỗi kỹ năng dùng đúng vũ khí hoặc đạn của loại đó, đúng hình và hiệu ứng của bậc đang cầm, mạnh theo cấp vũ khí.
## boulder ná: sỏi khổng lồ bắn thẳng · rain cung: bắn lên rồi mưa tên · volley nỏ: loạt tên xuyên hàng · javelins lao: rừng lao · whirl boomerang: vòng xoáy · darts ống thổi: ba hơi phi tiêu độc.
## Mỗi lần tung là một node, xong việc tự biến mất.
var world: World
var id: String
var d: Dictionary
var w: Dictionary        # vũ khí đúng bậc đang có
var fam: String = ""
var k: float = 1.0       # nhân sát thương theo cấp kỹ năng, nâng cấp và cấp vũ khí
var lv: int = 1
var _fk: float = 1.0
var _ngam: float = 1.0  # cháy, độc của kỹ năng ngấm bằng đòn thường của vũ khí đó, không tính cấp kỹ năng
var _t: float = 0.0
var _life: float = 0.0
var _n: int = 0          # đã tới nhịp thứ mấy
var _dir := Vector3.BACK
var _bits: Array[Dictionary] = []  # từng mũi tên, viên sỏi, boomerang đang bay
var _cool: Dictionary = {}         # con nào vừa trúng thì chờ một nhịp
var _bong: MeshInstance3D          # B4X: bóng sỏi khổng lồ trên đất
var _gap: float = 0.10             # nhịp giữa hai cây lao

const DINH := 6.0           # đỉnh đường bay của sỏi khổng lồ (m), chỉ là hình
static func sheets(_sid: String) -> Array: return []  # hình dùng thẳng model vũ khí, không cần nạp ảnh riêng
static func cast(wd: World, sid: String) -> void:
	var f := SkillFx.new(); f.world = wd; f.id = sid; f.d = Data.skills.items[sid]; f.lv = maxi(1, Progress.skill_lv(sid))
	for q: String in Data.weapons.fam_order: f.fam = q if Data.weapons.fam[q].skill == sid else f.fam
	f.w = Data.weapon(f.fam); f._fk = Progress.fam_k(maxi(1, int(Progress.s.weapons.get(f.fam, 1)))); f.k = Progress.skill_mult() * f._fk; f._ngam = Progress.weapon_mult(f.fam); wd.add_child(f)

func _ready() -> void:
	add_to_group("skill_fx"); physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON; var me := _flat(world.player.global_position); var r := float(d.radius)
	match id:
		"boulder":  # bắn thẳng từ ná vào giữa bầy, càng bay càng to
			global_position = _crowd(float(d.use), r); _life = 1.3; Audio.sfx("ban_na", 1.0); Audio.sfx("vut_lon", 0.6); var from := me + (global_position - me).normalized() * 0.6 + Vector3.UP * 1.0
			var bay := clampf(from.distance_to(global_position) / 15.0, 0.16, 0.46)
			if Juice.on():  # bắn vồng lên trời rồi rơi: bóng đậm và to dần chỗ sắp nện, người xem chờ được cú chạm
				bay = 0.72; var q0 := _fly(1.7 if FxStrike.on() else 1.4, from, global_position + Vector3.UP * 0.9, bay, 4.6); q0.merge({"nang": true} if B4x.on("vfx2") else {}); Juice.sound(world, "vut_lon", 0.5, 0.6)
				if FxStrike.on():
					FxStrike.heavy_rise(world, from, global_position + Vector3.UP * DINH, r, bay)
					for m: ShaderMaterial in Toon.apply(q0.o, true, 0.9): m.set_shader_parameter("out_k", Vector3(0.70, 0.65, 0.63)); m.set_shader_parameter("rim", 0.55)  # đá sẫm hơn nền đất, nằm xuống vẫn tách khỏi đường
				_bong = FxLayer.of(world).scar(global_position, 0.3, Color(0.09, 0.06, 0.04, 0.4 if FxStrike.on() else 0.2), 5.0, bay + 0.06)
				if FxStrike.mode == 2 and FxStrike.on(): FxFine.of(world).zone(global_position, r, bay)
				else: world.vfx.fall_mark(global_position, r if B4x.on("vfx2") else r * 0.75, Color("#fff4dc", 0.5 if B4x.on("vfx2") else 1.0), bay)
			else: _fly(1.2, from, global_position + Vector3.UP * 0.9, bay)
		"rain": global_position = _crowd(float(d.use), r); _life = 2.3; _volley_up(5, 1.4); _bao(r); Audio.sfx("ban_cung", 1.0); Audio.sfx("vut_lon", 0.6)
		"volley": global_position = me; _dir = _best_line(); _life = 0.09 * _count() + 0.75
		"javelins":
			global_position = me; _gap = 0.17 if Juice.on() else 0.10; _life = _gap * _count() + (1.9 if Juice.on() else 1.6); _volley_up(3, 2.0)
			if Juice.on(): Juice.sound(world, "nem_vut", 1.0, 0.65); Juice.sound(world, "vut_lon", 0.5, 1.3)
			else: Audio.sfx("nem_vut", 1.0)
		"whirl":
			global_position = me; _life = float(d.time) + 0.3 * (lv - 1); Audio.sfx("nem_vut", 1.0)
			for i in _count(): _bits.append({"o": _model(1.6), "a": TAU * i / _count(), "was": me + Vector3.UP * 0.8})
		"darts": global_position = me; _life = 0.30 * int(d.count) + 0.75

func _bao(r: float) -> void:  # vùng mưa tên
	if FxStrike.on(): FxFine.of(world).zone(global_position, r, 1.45, FxHit._mau(_col()))
	else: world.vfx.ring(global_position, r, _col(), false, 0.5)

static func _flat(v: Vector3) -> Vector3: return Vector3(v.x, 0, v.z)
func _count() -> int: return int(d.count) + int((lv - 1) * float(d.get("more", 0.0)))
func _col() -> Color: return Color(w.trail)
func _look() -> String: return Projectile.LOOK[int(w.tier)]
func _model(sc: float) -> Node3D:
	var o: Node3D = Data.model("weapons", Progress.weapon_shot(fam)).instantiate(); add_child(o); o.top_level = true; Toon.apply(o, false, 0.9); o.scale = Vector3.ONE * sc; return o
func _nen(e: Enemy, tam: Vector3, sec: float, lui: float) -> void: Juice.jolt(e, tam, sec, lui)  # kỹ năng nện trúng: đứng hình rồi giật ra
func _rung(k: float) -> void:  # có lớp cảm giác đòn thì rung theo cú mạnh nhất, không cộng dồn từng cây lao
	if Juice.on(): FxLayer.of(world).shake(k)
	else: world.shake(k)
func _manh(p: Vector3, r: float) -> void:  # đòn mạnh chạm đất: chuyện trong ngày quyết định tường nào vỡ
	var s: Variant = world.get("story")  # chỉ TurtleWorld có; null khi hôm đó không có chuyện
	if s != null and is_instance_valid(s): s.on_strong_hit(p, r)
func _hurt(e: Enemy, n: float) -> void:  # dính luôn hiệu ứng của bậc: chậm, cháy, độc
	Juice.calm(e)
	if w.has("also"): e.health.status.apply(w.also, _ngam)
	e.health.hit(n, k, 1.0, false, w.element, "skill", _ngam)
func _seen_foes(r: float) -> Array[Enemy]: return world.enemies_in(world.player.global_position, r).filter(func(q: Enemy) -> bool: return not q.hidden_now and not q.health.dead)
func _crowd(reach: float, r: float) -> Vector3:  # chỗ quái đứng dày nhất quanh mình
	var best := _flat(world.player.global_position); var top := 0
	for e in _seen_foes(reach + 0.5):
		var c := Vector3.ZERO; var g := world.enemies_in(e.global_position, r * 0.8)
		for q in g: c += _flat(q.global_position)
		if g.size() > top: top = g.size(); best = c / g.size()
	return best if top > 0 else world.inside(best + _face() * 3.0)
func _face() -> Vector3: return Vector3(sin(world.player._yaw_to), 0, cos(world.player._yaw_to))
func _area(p: Vector3, r: float, n: float, knock: float = 0.0) -> void:
	for e in world.enemies_in(p, r):
		_hurt(e, n)
		if knock > 0.0: e.push(p, knock)
func _ground(p: Vector3, r: float) -> void:  # bậc 6 trở lên để lại đất nóng
	if w.has("cloud"): Cloud.drop(world, p, r, float(w.cloud), w.gas, _ngam)

func _in_line(e: Enemy, dir: Vector3, l: float) -> bool:
	var v := _flat(e.global_position) - global_position; var x := v.dot(dir); return x > -0.3 and x < l + 0.3 and absf(v.dot(dir.cross(Vector3.UP))) < float(d.radius) + float(e.def.radius)
func _best_line() -> Vector3:  # hướng trúng nhiều quái nhất: thử từng con và khe giữa hai con
	var o := _face(); var top := 0; var at := _flat(world.player.global_position); var l := float(d.reach); var g := _seen_foes(l); g.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.flat_dist(at) < b.flat_dist(at)); g = g.slice(0, 10); var c: Array[Vector3] = []
	for i in g.size():
		for j in range(i, g.size()): c.append((g[i].global_position + g[j].global_position) * 0.5)
	for p in c:
		var dir := _flat(p) - global_position
		if dir.length() < 0.3: continue
		dir = dir.normalized(); var n := g.filter(func(e: Enemy) -> bool: return _in_line(e, dir, l)).size()
		if n > top: top = n; o = dir
	return o

static func _point(o: Node3D, dir: Vector3) -> void:  # mũi model nằm ở trục Y
	var y := dir.normalized(); var x := y.cross(Vector3.UP).normalized() if absf(y.y) < 0.98 else Vector3.RIGHT; var s := o.scale; o.global_basis = Basis(x, y, x.cross(y)).scaled_local(s)
func _fly(sc: float, a: Vector3, b: Vector3, dur: float, arc: float = 0.0) -> Dictionary:  # món bay từ a tới b
	var o := _model(sc); o.global_position = a; var q := {"o": o, "a": a, "b": b, "t": 0.0, "dur": dur, "arc": arc, "was": a, "done": false}; _point(o, b - a); o.reset_physics_interpolation(); _bits.append(q); return q
func _step(q: Dictionary, dt: float, spin: float = 0.0) -> bool:  # true đúng lúc tới nơi
	if q.done: return false
	var f: Enemy = q.foe if is_instance_valid(q.get("foe")) else null
	if f != null and not f.health.dead: q.b = _flat(f.global_position) + Vector3.UP * 0.4  # sỏi nhỏ đuổi theo con bị hất đi
	q.t = float(q.t) + dt / float(q.dur); var u := minf(float(q.t), 1.0); var p: Vector3 = (q.a as Vector3).lerp(q.b, u); p.y += float(q.arc) * 4.0 * u * (1.0 - u); var o: Node3D = q.o; var wd := 0.7 if id == "boulder" else 0.26
	if q.has("nang"):  # vật nặng: vọt lên, khựng trên đầu bầy quái, rồi lao xuống nhanh dần. Giờ chạm đất không đổi
		var h := 1.0 - (1.0 - minf(1.0, u / 0.66)) ** 2.0; var roi := clampf((u - 0.68) / 0.32, 0.0, 1.0); p = (q.a as Vector3).lerp(q.b, h); p.y = lerpf(lerpf(float(q.a.y), DINH if FxStrike.on() else 4.4, 1.0 - (1.0 - minf(1.0, u / 0.60)) ** 2.0), float(q.b.y), roi ** (3.0 if FxStrike.on() else 2.4)); wd = 0.45; spin *= 1.0 - 0.75 * roi
		if FxStrike.on():
			if roi > 0.0: FxStrike.heavy_fall(world, p, roi, dt)
		elif roi > 0.05: FxImpact.of(world).streak(77, p + Vector3.UP * (0.6 + 3.4 * roi), p, 1.5, Color("#f3dfb4", 0.75), 0.5, 0.05)
	if spin > 0.0:
		var ax := ((q.b as Vector3) - (q.a as Vector3)).cross(Vector3.DOWN); o.global_rotate(ax.normalized() if ax.length() > 0.05 else Vector3.RIGHT, spin * dt)  # lăn về phía trước
	elif p.distance_to(q.was) > 0.01: _point(o, p - (q.was as Vector3))
	if FxStrike.on() and id in ["boulder", "javelins"]:
		if not q.has("nang") and p.distance_to(q.was) > 0.01: FxFine.of(world).tail(p, ((q.was as Vector3) - p).normalized() * (1.1 if id == "boulder" else 1.8 if q.has("up") else 3.0), 0.32 if id == "boulder" else 0.26 if q.has("up") else 0.40, 0.55 if id == "boulder" or q.has("up") else 0.8, FxHit.BUI if id == "boulder" else FxHit.NGA, o.get_instance_id(), 0.0 if id == "boulder" or q.has("up") else 0.35)
	elif FxStrike.on():
		if not q.has("nang") and p.distance_to(q.was) > 0.01: FxHit.fly4(world, {"rain": "bow", "volley": "xbow", "darts": "blow"}.get(id, "bow"), p, (p - (q.was as Vector3)).normalized(), p.distance_to(q.a), 0.0, false, o.get_instance_id(), _col())
	else: world.vfx.trail(q.was, p, Color(_col(), 0.7), wd)
	o.global_position = p; q.was = p
	if q.has("nang") and FxStrike.on():  # kéo dài theo chiều rơi; đầu khung sau o.scale đặt lại từ đầu
		var z := clampf((u - 0.76) / 0.24, 0.0, 1.0); o.global_basis = Basis.from_scale(Vector3(1.0 - 0.10 * z, 1.0 + 0.28 * z, 1.0 - 0.10 * z)) * o.global_basis
	if u >= 1.0: q.done = true; return true
	return false
func _volley_up(n: int, sc: float) -> void:  # bắn hoặc ném lên trời trước, chúng rơi xuống bầy sau
	var a := _flat(world.player.global_position) + Vector3.UP * 1.2; var to := (_crowd(float(d.use), 2.0) - _flat(a)) * 0.45
	for i in n: var side := (i - (n - 1) * 0.5) * 0.5; var q := _fly(sc, a, a + to + to.normalized().cross(Vector3.UP) * side + Vector3.UP * 9.0, 0.26 + 0.03 * i); q["up"] = true
	world.vfx.flash(a, 0.9, _col(), 0.12)
func _spark(p: Vector3, big: bool = false, dir: Vector3 = Vector3.ZERO) -> void:  # chớp và tia theo bậc, không tung bụi đất che mất vũ khí
	if FxStrike.on():
		var chinh := FxLayer.of(world).dau(); var h := dir if dir != Vector3.ZERO else _dir
		if id == "rain": FxHit.arrow_ground(world, p, _col(), true)
		else: FxHit.hit4(world, fam, p - h * 0.5, h, 0.5, false, false, chinh, _col())
		if chinh and _look() != "hit": FxElem.cham(world, p, _look(), false)
		return
	world.vfx.flash(p, 1.0 if big else 0.65, Color(w.hit), 0.13); world.vfx.sparks(p, Color(w.hit), 7 if big else 4, 7.0, 0.09)
	if _look() != "hit": world.vfx.play(_look(), p, 1.2 if big else (0.42 if id in ["whirl", "volley"] else 0.6), true)
func _fade(q: Dictionary, wait: float) -> void:  # cắm lại một chút rồi thu nhỏ
	var o: Node3D = q.o; var tw := o.create_tween(); tw.tween_interval(wait); tw.tween_property(o, "scale", Vector3.ONE * 0.01, 0.16); tw.tween_callback(o.hide)

func _physics_process(dt: float) -> void:
	_t += dt; _life -= dt; call("_do_" + id, dt)
	if _life <= 0.0: queue_free()

func _do_boulder(dt: float) -> void:  # sỏi to lao thẳng vào bầy, vỡ tung, mảnh sỏi bắn ngang vào từng con
	for i in _bits.size():
		var q := _bits[i]; var o: Node3D = q.o
		if i == 0 and not q.done:
			var u := minf(float(q.t), 1.0)
			o.scale = Vector3.ONE * (lerpf(1.4, 4.6, minf(u * 1.4, 1.0)) if Juice.on() else lerpf(1.4, 4.0, minf(u * 1.6, 1.0)))
			if Juice.on() and is_instance_valid(_bong):
				var s := lerpf(0.4, float(d.radius) * 0.7, u * u); _bong.scale = Vector3(s, 1, s)
				var m: ShaderMaterial = _bong.material_override; m.set_shader_parameter("op", 0.25 + 0.6 * u); m.set_shader_parameter("a", Color(0.09, 0.06, 0.04, 0.25 + 0.6 * u))
		if not _step(q, dt, 12.0 if i == 0 else 16.0): continue
		var p := _flat(q.b)
		if i > 0:
			if Juice.on(): _fade(q, 0.5)  # mảnh sỏi cắm vào con, nằm lại nửa giây
			else: o.hide()
			if not Juice.on(): _spark(q.b)
			_area(p, 0.7, float(d.chip)); Audio.sfx("da_trung_nguoi", 0.5, 0.15); continue
		var r := float(d.radius)
		if q.has("nang"): _dung(o, p)
		else: o.hide()
		if Juice.on():
			for e in world.enemies_in(p, r):
				_nen(e, p, 0.117 if e.flat_dist(p) < r * 0.5 else 0.067, 0.9)
				if q.has("nang"): e.squash(e.global_position - p)  # con giữa khựng lâu hơn con rìa
		_area(p, r, float(d.damage), float(d.knock)); _ground(p, 2.0); _manh(p, r); _rung(0.30); Audio.buzz(50)
		if Juice.on():
			Juice.skill(world, "boulder", p, r); Juice.sound(world, "bom_no_to", 0.75, 0.8); Juice.sound(world, "dap_da", 1.0, 0.5); Juice.sound(world, "da_roi", 1.0, 0.55); FxLayer.of(world).kick(Vector3.BACK, 0.34)
		else:
			Audio.sfx("bom_no_to"); _spark(p + Vector3.UP * 0.8, true); world.vfx.crack(p, r * 0.75, _col(), 0.7); world.vfx.ring(p, r, _col(), false, 0.3); world.vfx.dust(p, r * 0.7, 3)
			for j in 14: var a := TAU * (j + randf() * 0.6) / 14.0; world.vfx.line(p + Vector3.UP * 0.4, Vector3(cos(a), 0.06, sin(a)) * randf_range(9.0, 14.0), 0.7, 0.16, randf_range(0.18, 0.28), Color(_col(), 0.9))
		var g := world.enemies_in(p, 5.5); var n := maxi(_count(), 6)
		for j in n:
			var c := _fly(1.5, p + Vector3.UP * 0.6, p + Vector3(cos(TAU * j / n), 0, sin(TAU * j / n)) * 4.2 + Vector3.UP * 0.5, 0.20 + 0.02 * (j % 3))
			if j < g.size(): c["foe"] = g[j]

func _dung(o: Node3D, p: Vector3) -> void:  # tảng đá ĐỨNG LẠI trong hõm: bẹp, nảy về, nằm đó cho mắt thấy sức nặng, rồi mới vỡ
	var s := o.scale; o.global_position = p + Vector3.UP * (0.12 if FxStrike.on() else 0.42); var tw := o.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	if FxStrike.on():
		for mi: MeshInstance3D in Toon.meshes(o):  # nằm trong khói lửa: tối hẳn đi để bóng đen của đá cắt lên quầng sáng, bớt viền
			for i in mi.mesh.get_surface_count(): var m := mi.get_active_material(i) as ShaderMaterial; if m: m.set_shader_parameter("out_k", Vector3(0.50, 0.44, 0.41)); m.set_shader_parameter("rim", 0.22)
	o.global_basis = Basis(Vector3.UP, randf() * TAU).scaled(Vector3(s.x * 1.22, s.y * 0.74, s.z * 1.22)) * (Basis(Vector3.RIGHT, 0.38) if FxStrike.on() else Basis.IDENTITY); o.reset_physics_interpolation(); tw.tween_interval(0.05)
	tw.tween_method(func(k_: float) -> void: o.scale = Vector3(s.x * lerpf(1.22, 1.0, k_), s.y * lerpf(0.74, 1.0, k_), s.z * lerpf(1.22, 1.0, k_)), 0.0, 1.0, 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.27); tw.tween_callback(_vo.bind(o, p))

func _vo(o: Node3D, p: Vector3) -> void:
	o.hide()
	if FxStrike.on(): FxStrike.heavy_break(world, p, 0.75)
	else: FxBlast.crumble(world, p, 0.75)

func _do_rain(dt: float) -> void:  # bắn một chùm lên trời, rồi mỗi nhịp bốn mũi tên cắm xuống, cả vùng dính đòn
	var n := _count(); var r := float(d.radius)
	while _n < n and _t >= 0.30 + 1.05 * _n / n:
		_n += 1; var g := world.enemies_in(global_position, r)
		for j in 4:
			var a := randf() * TAU; var to := global_position + Vector3(cos(a), 0, sin(a)) * r * sqrt(randf())
			if j == 0 and not g.is_empty(): to = _flat((g.pick_random() as Enemy).global_position)
			var lean := (_flat(world.player.global_position) - global_position).limit_length(2.6); var q := _fly(1.4, to + lean + Vector3.UP * 8.0, to + Vector3.UP * 0.35, 0.28 + 0.03 * j); q["hit"] = j == 0
	for q in _bits:
		if not _step(q, dt): continue
		if q.has("up"): (q.o as Node3D).hide(); continue
		_fade(q, 0.55)
		if q.hit: _area(global_position, r, float(d.damage), 0.12); _spark(q.b); _rung(0.05); Audio.sfx("da_trung_nguoi", 0.7, 0.15)
		elif FxStrike.on(): FxHit.arrow_ground(world, q.b, _col(), false)
	if _n >= n and not has_meta("dat"): set_meta("dat", true); _ground(global_position, r * 0.7)

func _do_volley(dt: float) -> void:  # bắn liền một loạt, tên to xuyên qua cả hàng
	var n := _count(); var l := float(d.reach)
	while _n < n and _t >= 0.09 * _n:
		var from := _flat(world.player.global_position) + Vector3.UP * 0.9; var dir := _dir.rotated(Vector3.UP, deg_to_rad([0.0, 5.0, -5.0, 9.0, -9.0][_n % 5])); _n += 1; var q := _fly(1.25, from + dir * 0.7, from + dir * l, l / 23.0); q["hit"] = {}; Audio.sfx("ban_no", 0.9, 0.06); _rung(0.05)
		if FxStrike.on(): FxHit.shot4(world, "xbow", from, dir, false, _col())
		else: world.vfx.flash(from + dir * 0.9, 0.8, _col(), 0.10)
	for q in _bits:
		if q.done: continue
		var end := _step(q, dt); var p: Vector3 = q.was
		for e in world.enemies_in(p, float(d.radius)):
			if q.hit.has(e.get_instance_id()): continue
			q.hit[e.get_instance_id()] = true; _hurt(e, float(d.damage)); e.push(p - _dir, float(d.knock)); _spark(e.global_position + Vector3.UP * e.mid, false, _flat((q.b as Vector3) - (q.a as Vector3)).normalized())
			if q.hit.size() == 1: Audio.sfx("da_trung_nguoi", 0.7, 0.12); _ground(p, 1.3)
		if end: _fade(q, 0.0)

func _rung_can(o: Node3D) -> void:  # cán lao vừa găm rung vài nhịp quanh mũi
	var goc := o.global_transform; var mui := goc * Vector3(0, 0.66, 0); var tw := o.create_tween()
	tw.tween_method(func(u: float) -> void:
		var r := Basis(Vector3.BACK, sin(u * 34.0) * 0.16 * (1.0 - u)); o.global_transform = Transform3D(r * goc.basis, mui + r * (goc.origin - mui)), 0.0, 1.0, 0.45)

func _do_javelins(dt: float) -> void:  # ném một bó lên trời, lao cắm xuống từng con, ghim chân lại
	var n := _count()
	while _n < n and _t >= 0.28 + _gap * _n:
		var g := _seen_foes(float(d.use)); var at := _flat(world.player.global_position); g.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.flat_dist(at) < b.flat_dist(at)); var to := at + Vector3(cos(TAU * _n / n), 0, sin(TAU * _n / n)) * 2.8
		if not g.is_empty(): to = _flat(g[_n % g.size()].global_position) + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
		_n += 1; var lao := _fly(2.5, to + (at - to).limit_length(2.4) + Vector3.UP * 9.0, to + Vector3.UP * 1.8, 0.30)
		if Juice.on(): lao["thu"] = _n; FxLayer.of(world).scar(to, 0.85, Color(0.09, 0.06, 0.04, 0.6), 5.0, 0.34)  # bóng báo chỗ cây kế tiếp cắm
	for q in _bits:
		if not _step(q, dt): continue
		if q.has("up"): (q.o as Node3D).hide(); continue
		var p := _flat(q.b); _rung(0.09); _ground(p, 1.3); _manh(p, float(d.radius))
		if Juice.on():  # lao đứng lại đủ một giây, rung cán rồi tan; mỗi cây một tiếng "phập" cao dần
			var nhip := int(q.get("thu", 1)); _fade(q, 1.1); _rung_can(q.o); Juice.skill(world, "javelins", p, float(d.radius))
			Juice.sound(world, "chat_go", 0.75, 0.62 + 0.06 * nhip); Juice.sound(world, "dap_da", 0.6, 0.6 + 0.04 * nhip); FxLayer.of(world).kick(Vector3.BACK, 0.10)
			if not FxStrike.on(): world.vfx.line(p + Vector3.UP * 1.5, Vector3.UP * 0.001, 2.6, 0.12, 0.18, Color("#fff4dc"))
			for e in world.enemies_in(p, float(d.radius)): _nen(e, p, 0.05, 0.25)
		else: _spark(p + Vector3.UP * 0.5); Audio.sfx("da_trung_nguoi", 0.9, 0.15); _fade(q, 0.85); world.vfx.ring(p, 1.2, _col(), false, 0.3)
		for e in world.enemies_in(p, float(d.radius)):
			_hurt(e, float(d.damage))
			if not e.def.get("boss", false):
				var ghim := 0.5 if e.def.get("elite", false) else float(d.pin)
				e._stun = maxf(e._stun, ghim)
				if not Juice.on() or e.def.get("elite", false): Juice.stun(e, ghim)  # lao cắm và vòng dây đã nói "bị ghim"; sao choáng trên cả bầy chỉ thêm rối

func _do_whirl(dt: float) -> void:  # boomerang bay vòng quanh mình, hết giờ thì bay về tay
	var at := _flat(world.player.global_position); global_position = at; var r := float(d.radius) * minf(smoothstep(0.0, 0.35, _t), smoothstep(0.0, 0.35, _life))
	for i: int in _cool.keys(): _cool[i] = float(_cool[i]) - dt
	for q in _bits:
		q.a = float(q.a) + 7.2 * dt; var p := at + Vector3(cos(q.a) * r, 0.8, sin(q.a) * r); var o: Node3D = q.o; o.global_position = p; o.rotation = Vector3(-PI * 0.5, _t * 24.0, 0)
		if _t < 0.05: o.reset_physics_interpolation()
		elif FxStrike.on(): FxFine.of(world).tail(p, Vector3(sin(q.a), 0, -cos(q.a)) * minf(1.9, r * 1.1) + (at - p) * 0.12, 0.34, 0.95, FxHit._mau(_col()), o.get_instance_id(), 0.0)
		else: world.vfx.trail(q.was, p, Color(_col(), 0.9), 0.46)
		q.was = p
		for e in world.enemies_in(p, 0.85):
			var i := e.get_instance_id()
			if float(_cool.get(i, 0.0)) > 0.0: continue
			_cool[i] = 0.34; _hurt(e, float(d.damage)); e.knock(at, 0.5); _spark(e.global_position + Vector3.UP * e.mid, false, _flat(e.global_position - at).normalized()); Audio.sfx("da_trung_nguoi", 0.6, 0.15)
	if fmod(_t, 0.45) < dt: Audio.sfx("nem_vut", 0.35, 0.1)
	if world.player.health.dead: _life = 0.0

func _do_darts(dt: float) -> void:  # mỗi hơi thổi một chùm phi tiêu xoè quạt, hơi cuối để lại khói độc
	while _n < int(d.count) and _t >= 0.30 * _n:
		var from := _flat(world.player.global_position); global_position = from; _dir = _best_line(); _n += 1; var n := int(d.fan) + lv - 1; Audio.sfx("thoi_ten", 1.0, 0.08); _hoi(from)
		for j in n: var dir := _dir.rotated(Vector3.UP, deg_to_rad(lerpf(-32.0, 32.0, float(j) / (n - 1)))); _fly(1.2, from + dir * 0.7 + Vector3.UP * 0.8, from + dir * float(d.reach) + Vector3.UP * 0.4, float(d.reach) / 17.0)
		if _n == int(d.count): Cloud.drop(world, _crowd(float(d.use), 2.0), 2.2, float(d.gas), "poison", _ngam); Audio.sfx("no_doc", 0.8)
	for q in _bits:
		if q.done: continue
		var end := _step(q, dt); var g := world.enemies_in(q.was, float(d.radius))
		if not g.is_empty(): _hurt(g[0], float(d.damage)); _cham_kim(q.was); q.done = true; end = true; Audio.sfx("da_trung_nguoi", 0.45, 0.15)
		if end: _fade(q, 0.0)

func _hoi(from: Vector3) -> void:  # một hơi thổi: khói độc phụt ra theo hướng quạt
	if not FxStrike.on(): world.vfx.toxic(from + _dir * 1.2, 0.6); return
	var f := FxFine.of(world); var m := from + _dir * 0.8 + Vector3.UP * 0.8; f.flare(m, 0.6, 0.10, 0.8, FxElem.DOC, 0.0, false, 0.4); f.streaks(m, _dir, FxTier.count(6), 13.0, 0.10, 0.16, FxElem.DOC, 0.5)
	for i in 3: f.dust(m + _dir * 0.4 * i, 0.2, 2, 0.8, 0.55 + 0.15 * i, 0.65, 0.46, 0.0, Color("#a9cf48"), 0.3, 0.02 * i, Vector3.INF, _dir.rotated(Vector3.UP, (i - 1) * 0.45) * 4.0)
func _cham_kim(p: Vector3) -> void:
	if FxStrike.on(): FxHit.hit4(world, "blow", p, _dir, 0.5, false, false, FxLayer.of(world).dau(), _col()); return
	world.vfx.flash(p, 0.6, Color("#c8f060"), 0.12); world.vfx.sparks(p, Color("#a6e83a"), 4, 5.5, 0.08)
