class_name FxLayer
extends Node3D
## Một lớp hiệu ứng cho mỗi World, dựng lúc Juice gọi lần đầu. Mảnh đá và vệt dùng lại MultiMesh của Vfx (không thêm lượt vẽ);
## riêng vết nứt, dấu thẻ, lao cắm thì có chỗ dùng lại cố định để đòn dồn dập cũng không đẻ thêm node.
const IVORY := Color("#fff4dc")
const JADE := Color("#37d0c2")
const AMBER := Color("#ffd35a")
const STONE := Color("#d2c2ab")
const DARK_STONE := Color("#948577")
const BONE := Color("#efe2c0")
const WOOD := Color("#a8763f")
const DUST := Color("#d9b98c")
const SHAKE_MAX := 0.30
const CRACK_K := 0.62
const CRACK := 9.0  # kiểu "đất vỡ mảng" trong shader mặt đất
const SCARS := 12
const MARKS := 4
const SPEARS := 4
const SINK := 0.16  # mũi lao ngập chừng này mét
const CHIP_RATE := 150.0  # mảnh đá mỗi giây, trần cho lúc cả bầy cùng trúng
const CHIP_CAP := 48.0
const DUSTS := 80  # cụm bụi tròn cùng lúc; đầy thì bỏ cụm cũ nhất
var _dm: MultiMesh
var _ds: Array = []  # [vị trí, vận tốc, cỡ, sống, tổng, màu]
var world: World
var _ready_node: FxReady
var _scars: Array[Dictionary] = []
var _si: int = 0
var _marks: Array[Sprite3D] = []
var _mi: int = 0
var _spears: Array[Dictionary] = []
var _spi: int = 0
var _fly: Array[Dictionary] = []  # đạn mạnh đang bay cần vẽ vệt gió
var _bud: float = CHIP_CAP
var _chip_t: Dictionary = {}      # mỗi con giáp đá mẻ tối đa một lần mỗi 0,12 giây

static func of(w: World) -> FxLayer:
	if w.has_meta("fx_layer"):
		var o: Variant = w.get_meta("fx_layer")
		if is_instance_valid(o): return o
	Juice.san = w
	var f := FxLayer.new(); f.world = w; w.add_child(f); w.set_meta("fx_layer", f); return f

func _ready() -> void:
	var sh: Shader = (world.vfx._rings[0].material_override as ShaderMaterial).shader
	var pl := PlaneMesh.new(); pl.size = Vector2(2, 2)
	for i in SCARS:
		var m := ShaderMaterial.new(); m.shader = sh
		var o := MeshInstance3D.new(); o.mesh = pl; o.material_override = m; o.visible = false; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o)
		_scars.append({"o": o, "t": 0.0, "dur": 0.0})
	var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = dust_mat()
	_dm = MultiMesh.new(); _dm.transform_format = MultiMesh.TRANSFORM_3D; _dm.use_colors = true; _dm.mesh = q; _dm.instance_count = DUSTS; _dm.visible_instance_count = 0
	var d := MultiMeshInstance3D.new(); d.multimesh = _dm; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; d.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800)); add_child(d)

static var _dust_mat: StandardMaterial3D
static func dust_mat() -> StandardMaterial3D:  # đốm tròn mép mềm, luôn quay về máy quay (warm.gd vẽ thử một lần)
	if _dust_mat == null:
		var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.55, 0.8, 1.0]); g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
		var t := GradientTexture2D.new(); t.gradient = g; t.width = 32; t.height = 32; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(1.0, 0.5)
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; m.billboard_keep_scale = true; m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.disable_fog = true; m.albedo_texture = t; _dust_mat = m
	return _dust_mat

func dust(p: Vector3, v: Vector3, size: float, life: float, c: Color) -> void:
	if _ds.size() >= DUSTS: _ds.pop_front()
	_ds.append([p, v, size, life, life, c])

func _run_dust(dt: float) -> void:
	var keep: Array = []; var n := 0
	for q: Array in _ds:
		q[3] -= dt
		if q[3] <= 0.0: continue
		keep.append(q); q[0] += q[1] * dt; q[1] *= exp(-5.0 * dt)
		var u: float = 1.0 - q[3] / q[4]; var s: float = q[2] * (0.7 + 0.8 * sqrt(u)); var c: Color = q[5]; c.a *= 1.0 - u * u
		_dm.set_instance_transform(n, Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, s)), q[0])); _dm.set_instance_color(n, c); n += 1
	_ds = keep; _dm.visible_instance_count = n

func ready_fx() -> FxReady:
	if _ready_node == null: _ready_node = FxReady.new(); _ready_node.world = world; add_child(_ready_node)
	return _ready_node

# ---------------- đồ dùng chung ----------------
func shake(k: float) -> void:  # lấy cái mạnh nhất, không cộng dồn khi trúng nhiều con cùng lúc
	world._shake = maxf(world._shake, minf(k, SHAKE_MAX))

## Vết trên đất. kind: 0 sóng bụi, 2 nứt, 4 vòng bóng rơi, 5 đốm bụi hay bóng tối, 6 vòng dây co. Alpha tự tan ở cuối.
func scar(p: Vector3, r: float, c: Color, kind: float, dur: float) -> MeshInstance3D:
	var q: Dictionary = _scars[_si]; _si = (_si + 1) % SCARS; var o: MeshInstance3D = q.o; var m: ShaderMaterial = o.material_override
	o.global_position = Vector3(p.x, 0.022 + 0.002 * _si + (0.012 if kind == CRACK else 0.0), p.z); if kind == CRACK: r *= CRACK_K  # mảng đất vỡ đặc hơn vệt chân chim cũ: thu nhỏ để không phủ kín sân
	o.scale = Vector3(r, 1, r); o.rotation.y = randf() * TAU; o.visible = true
	m.set_shader_parameter("a", c); m.set_shader_parameter("solid", kind); m.set_shader_parameter("seed", randf() * 40.0); m.set_shader_parameter("t", 0.0); m.set_shader_parameter("op", c.a)
	q.t = 0.0; q.dur = dur; return o

## Mảnh đá có khối: văng theo hướng dir (ZERO là toả tròn), rơi, không nảy, nằm lại tới hết đời.
func chips(p: Vector3, dir: Vector3, n: int, v: float, size: float, life: float, c: Color) -> void:
	n = mini(n, int(_bud)); _bud -= n
	var cl := c.srgb_to_linear(); var d := Vector3(dir.x, 0, dir.z).normalized()
	for i in n:
		var a := TAU * (i + randf() * 0.8) / maxi(1, n); var side := Vector3(cos(a), 0, sin(a)); var go := side if d == Vector3.ZERO else (d + side * 0.55).normalized()
		var z := size * randf_range(0.7, 1.3); var l := life * randf_range(0.85, 1.15)
		world.vfx._gem([p, go * v * randf_range(0.45, 1.0) + Vector3.UP * v * randf_range(0.35, 0.75), Vector3(z, z * randf_range(0.65, 0.95), z * randf_range(0.8, 1.2)), l, l, cl * randf_range(0.8, 1.12), world.vfx._rv().normalized(), 0.0, true])

func puff(p: Vector3, n: int, v: float, wide: float, life: float, c: Color) -> void:  # bụi thấp: vệt mềm, ngắn, bay là là
	for i in n:
		var a := TAU * (i + randf()) / n; var go := Vector3(cos(a), randf_range(0.05, 0.3), sin(a))
		dust(p + go * 0.25, go * v * randf_range(0.5, 1.0), wide * randf_range(1.6, 2.6), life * randf_range(1.0, 1.5), c)

# ---------------- đạn ----------------
func shot(id: String, from: Vector3, to: Vector3, strong: bool) -> void:
	var dir := (to - from) * Vector3(1, 0, 1); dir = dir.normalized() if dir.length() > 0.01 else Vector3.BACK
	var spear := id == "spear"
	if strong:
		world.vfx.flash(from + dir * 0.35, 0.45, JADE if spear else AMBER, 0.10, IVORY)
		for i in 5: world.vfx.line(from + Vector3(randf_range(-0.2, 0.2), randf_range(-0.2, 0.2), randf_range(-0.2, 0.2)), dir * randf_range(5.0, 9.0), 0.9, 0.09, 0.18, Color(IVORY, 0.85))
		puff(Vector3(from.x, 0.15, from.z), 8, 3.0, 0.3, 0.3, Color(DUST, 0.75))
	else: puff(from, 3, 1.6, 0.14, 0.16, Color(IVORY, 0.55))
	_fly.append({"id": id, "from": from, "strong": strong, "q": null, "fid": 0, "was": from, "dir": dir, "t": 0.0})

func _find(f: Dictionary) -> void:  # Combat gọi trước hay sau lúc phóng đều được: nhịp vẽ kế mới dò viên đạn vừa rời tay
	for q: Projectile in world._proj:
		if q.active and not q.from_enemy and not q.ally and q.weapon == f.id and q._t < 0.6 and q._a.distance_to(f.from) < 1.2:
			f.q = q; f.fid = q.id; f.was = q.global_position
			var m := 2.3 if f.strong else 1.45
			if f.id != "spear" or f.strong:
				for o: Node3D in q._models.values():
					if o.visible: o.scale *= m if f.id != "spear" else 1.3
			return

func _run_shots(dt: float) -> void:
	var keep: Array[Dictionary] = []
	for f in _fly:
		f.t += dt
		if f.q == null:
			_find(f)
			if f.q == null:
				if f.t < 0.12: keep.append(f)
				continue
		var q: Projectile = f.q
		if not q.active or q.id != f.fid:
			if f.id == "spear": stick(q._b - f.dir * _back(q._b), f.dir, Progress.weapon_shot("spear"), 0.4 if f.strong else 0.3, 1.0 if f.strong else 0.55, f.strong)  # cắm lùi về phía người ném để thân lao không chìm trong con vật
			continue
		var p := q.global_position; var d: Vector3 = p - f.was
		if d.length() > 0.02:
			if f.strong:
				world.vfx.trail(f.was, p, Color(JADE if f.id == "spear" else AMBER, 0.5), 0.30); world.vfx.trail(f.was, p, Color(IVORY, 0.9), 0.12)
				var side := d.cross(Vector3.UP).normalized() * randf_range(0.3, 0.55) * (1.0 if randf() < 0.5 else -1.0)
				world.vfx.line(p + side, -d.normalized() * 2.0, 1.4, 0.05, 0.22, Color(IVORY, 0.7))
			elif f.id == "sling": world.vfx.trail(f.was, p, Color(STONE, 0.9), 0.30)
		f.was = p; keep.append(f)
	_fly = keep

func _back(at: Vector3) -> float:  # cắm trước mặt con vật vừa trúng, con càng to càng lùi: không chìm vào hông nó
	var back := 0.8
	for e in world.enemies:
		var r := float(e.def.radius)
		if e.flat_dist(at) < r + 0.6: back = maxf(back, r * 1.6 + 0.7)
	return back

## Cây lao cắm nghiêng xuống đất, rung đuôi wob giây, đứng đủ stay giây rồi tan thành bụi.
func stick(at: Vector3, dir: Vector3, model: String, wob: float, stay: float, crack: bool) -> void:
	var p := _clear_of_walls(Vector3(at.x, 0, at.z), Vector3(dir.x, 0, dir.z).normalized())
	while _spears.size() < SPEARS: _spears.append({"o": null, "key": "", "t": 0.0, "wob": 0.0, "stay": 0.0, "live": false})
	var s: Dictionary = _spears[_spi]; _spi = (_spi + 1) % SPEARS
	if s.key != model:
		if is_instance_valid(s.o): s.o.queue_free()
		var o: Node3D = Data.model("weapons", model).instantiate(); o.top_level = true; add_child(o); Toon.apply(o, false, 0.9); s.o = o; s.key = model
	s.t = 0.0; s.wob = wob; s.stay = stay; s.live = true; s["p"] = p; s["dir"] = Vector3(dir.x, 0, dir.z).normalized(); (s.o as Node3D).visible = true; _place_spear(s)
	if crack:
		scar(p, 1.3, Color("#c9a06a", 0.75), CRACK, stay + 0.9); scar(p, 1.1, Color(DUST, 0.8), 0.0, 0.3)
		chips(p + Vector3.UP * 0.15, s.dir, 7, 4.5, 0.17, 1.2, STONE); puff(p + Vector3.UP * 0.1, 8, 3.0, 0.3, 0.3, Color(DUST, 0.75)); shake(0.16)

func _clear_of_walls(p: Vector3, d: Vector3) -> Vector3:  # chỗ cắm lọt trong vách, đá thì lùi về phía người ném tới khi ra ngoài
	var space := world.get_world_3d().direct_space_state; var q := PhysicsShapeQueryParameters3D.new(); var ball := SphereShape3D.new(); ball.radius = 0.45; q.shape = ball; q.collision_mask = 1
	for i in 6:
		q.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * 0.5)
		if space.intersect_shape(q, 1).is_empty(): break
		p -= d * 0.35
	return p

func _place_spear(s: Dictionary) -> void:  # đuôi ngả sang ngang: máy quay nhìn chéo xuống, cắm thẳng theo hướng ném thì chỉ còn thấy một chấm
	var o: Node3D = s.o; var d: Vector3 = s.dir; var side := d.cross(Vector3.UP).normalized(); var sway := sin(s.t * 62.0) * 0.20 * maxf(0.0, 1.0 - s.t / maxf(0.01, s.wob))
	if side.x < 0.0: side = -side
	var y := (Vector3.DOWN * 0.82 + d * 0.30 - side * 0.52).normalized().rotated(Vector3.UP, sway * 0.6).rotated(d if d != Vector3.ZERO else Vector3.BACK, sway)
	var x := y.cross(Vector3.UP).normalized() if absf(y.y) < 0.99 else Vector3.RIGHT
	var k := clampf((s.stay - s.t) / 0.16, 0.01, 1.0) * 1.7
	o.global_transform = Transform3D(Basis(x * k, y * k, x.cross(y) * k), s.p - y * (0.66 * k - SINK))  # chỉ mũi ngập xuống đất, cả cán còn trên mặt

# ---------------- trúng đòn ----------------
func hit(e: Enemy, id: String, p: Vector3, dir: Vector3, strong: bool, crit: bool) -> void:
	var spear := id == "spear"; var ground := Vector3(p.x, 0, p.z)
	var d := Vector3(dir.x, 0, dir.z); d = d.normalized() if d.length() > 0.01 else Vector3.BACK
	var at := p - d * float(e.def.radius) * 0.6 + Vector3.UP * 0.15  # đúng chỗ chạm: mặt quái phía đạn tới
	var accent := AMBER if crit or strong else (JADE if spear else Color("#ffd98f"))
	world.vfx.flash(at, 0.95 if strong else (0.66 if crit else 0.52), accent, 0.08, IVORY)
	if strong:
		chips(at, d, 9, 7.0, 0.23, 1.6, BONE if spear else STONE); chips(at, d, 3, 4.0, 0.30, 1.8, DARK_STONE)
		scar(ground, 1.7, Color("#c9a06a", 0.75), CRACK, 2.0); scar(ground, 1.6, Color(DUST, 0.85), 0.0, 0.32)
		puff(ground + Vector3.UP * 0.12, 10, 3.5, 0.34, 0.34, Color(DUST, 0.75))
		for i in 4: world.vfx.line(at, (d + d.cross(Vector3.UP) * (i - 1.5) * 0.55).normalized() * 8.0, 0.8, 0.14, 0.14, Color(IVORY, 0.95))
		if spear:  # ném nặng phải nặng hơn sỏi mạnh: nứt rộng, đất văng dọc hướng ném, tiếng trầm. Không dừng hình: quay chậm chỉ dành cho hạ trùm
			scar(ground + d * 0.5, 2.5, Color("#8f6a42", 0.85), CRACK, 2.4); scar(ground, 2.7, Color(DUST, 0.7), 0.0, 0.42); chips(ground + Vector3.UP * 0.2, d, 6, 9.0, 0.32, 2.2, STONE)
			for i in 6: puff(ground + d * (0.5 + i * 0.45), 2, 1.8, 0.36, 0.4, Color(DUST, 0.7))
			Audio.sfx("dap_da", 1.0, 0.04); Audio.buzz(26); shake(0.30)
		else: shake(0.18)
	else:
		chips(at, d, 5 if crit else 3, 4.8, 0.23, 0.7, BONE if spear else STONE)
		scar(ground - d * float(e.def.radius) * 1.5, 0.6, Color(DUST, 0.8), 5.0, 0.6); puff(at - Vector3.UP * 0.2, 4, 2.2, 0.2, 0.18, Color(DUST, 0.8))
		if crit: shake(0.08)

func armor_ring(e: Enemy) -> void:
	var m := ShaderMaterial.new(); m.shader = (world.vfx._rings[0].material_override as ShaderMaterial).shader; m.set_shader_parameter("solid", 10.0); m.set_shader_parameter("a", Color("#c4cad8"))
	var pl := PlaneMesh.new(); pl.size = Vector2(2, 2)
	var o := MeshInstance3D.new(); o.mesh = pl; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; e.add_child(o); e.set_meta("fx_armor", o)
	var r := float(e.def.radius) * 1.9 + 0.35; o.scale = Vector3(r, 1, r); o.position.y = 0.05

func stomp(e: Enemy) -> void:
	var p := e.global_position; var r := float(e.def.radius)
	for i in 5:
		var a := TAU * (i + randf()) / 5.0; var go := Vector3(cos(a), 0.1, sin(a))
		dust(p + go * r * 1.3 + Vector3.UP * 0.2, go * 2.6, randf_range(0.95, 1.35), 0.65, Color(DUST.lightened(0.15), 1.0))
	scar(p, r * 1.6, Color(DUST, 0.7), 5.0, 0.7)

func chip(e: Enemy, p: Vector3) -> void:  # không ăn thua: dăm xám rơi ngay chân, tia xám toé ngược, không chớp màu
	var id := e.get_instance_id(); var now := Time.get_ticks_msec()
	if now - int(_chip_t.get(id, -1000)) < 120: return
	if _chip_t.size() > 60: _chip_t.clear()
	_chip_t[id] = now
	var back := (p - e.global_position) * Vector3(1, 0, 1); back = back.normalized() if back.length() > 0.01 else Vector3.BACK
	var at := Vector3(p.x, maxf(p.y, e.mid), p.z) + back * 0.35
	world.vfx.flash(at, 0.42, Color("#9aa0aa"), 0.07, Color("#e6e8ee"))  # tia xám nhỏ: "cạch", không phải "bốp"
	chips(at, back, 4, 3.2, 0.22, 0.6, Color("#b9bcc4"))
	for i in 5: world.vfx.line(at, (back + world.vfx._rv() * 1.1).normalized() * randf_range(5.0, 8.0), 0.6, 0.09, 0.14, Color(0.90, 0.91, 0.95, 1.0))
	var cam := get_viewport().get_camera_3d()  # vành xám quay về máy quay: hình "bị cản", không phải "trúng"
	var z := (cam.global_position - at).normalized() if cam else Vector3.UP; var x := z.cross(Vector3.BACK if absf(z.z) < 0.9 else Vector3.RIGHT).normalized(); var y := z.cross(x)
	for i in 10:
		var a0 := TAU * i / 10.0; var a1 := a0 + TAU / 10.0
		_bolt(at + (x * cos(a0) + y * sin(a0)) * 0.55, at + (x * cos(a1) + y * sin(a1)) * 0.55, 0.14, 0.18, Color(0.82, 0.84, 0.90, 1.0))

func ping(p: Vector3) -> void:  # "cạch": không ăn thua với vật này, cần thứ khác
	var from: Vector3 = world.player.global_position if is_instance_valid(world.player) else p + Vector3.BACK
	var back := (from - p) * Vector3(1, 0, 1); back = back.normalized() if back.length() > 0.01 else Vector3.BACK
	var at := Vector3(p.x, maxf(p.y, 1.1), p.z) + back * 0.4
	world.vfx.flash(at, 0.55, Color("#aab0ba"), 0.09, Color("#ffffff"))
	world.vfx.ring(at - Vector3.UP * 0.05, 1.0, Color("#b9bcc4"), false, 0.34)
	world.vfx._gem([at, back * 4.2 + back.cross(Vector3.UP) * randf_range(-1.2, 1.2) + Vector3.UP * 4.6, Vector3(0.34, 0.28, 0.32), 0.9, 0.9, STONE.lightened(0.2).srgb_to_linear(), world.vfx._rv().normalized(), 0.0, true])  # viên sỏi: một viên to, nhìn thấy đường nảy
	for i in 6: world.vfx.line(at, (back + world.vfx._rv() * 0.9).normalized() * randf_range(5.0, 8.0), 0.55, 0.08, 0.16, Color(1, 1, 1, 0.95))
	Audio.sfx("dap_da", 0.35, 0.02)

func rock_break(e: Enemy) -> void:  # phiến đá bung ra bốn phía, vòng bụi: từ giờ đánh đau được
	var p := e.global_position; var r := float(e.def.radius)
	_shed(e)
	_bud = CHIP_CAP
	chips(p + Vector3.UP * e.mid, Vector3.ZERO, 8, 6.0, 0.52, 2.0, STONE); chips(p + Vector3.UP * (e.mid + 0.3), Vector3.ZERO, 10, 8.0, 0.24, 1.5, DARK_STONE)
	scar(p, r * 2.6, Color(DUST, 0.95), 0.0, 0.45); scar(p, r * 1.9, Color(DUST, 0.75), 5.0, 0.9)
	puff(p + Vector3.UP * 0.2, 14, 5.0, 0.42, 0.45, Color(DUST, 0.8))
	world.vfx.flash(p + Vector3.UP * e.mid, 0.95, AMBER, 0.09, IVORY); shake(0.14)

func _shed(e: Enemy) -> void:  # chính các phiến giáp trên lưng bay ra, nằm lại một lúc: thấy tận mắt giáp đã rời khỏi con vật
	if e.has_meta("fx_armor"):
		var ring_: Variant = e.get_meta("fx_armor")
		if is_instance_valid(ring_): (ring_ as Node).queue_free()
		e.remove_meta("fx_armor")
	var i := 0
	for o in e._plates:
		if not is_instance_valid(o) or o.is_queued_for_deletion(): continue
		var t := o.global_transform; o.get_parent().remove_child(o); add_child(o); o.global_transform = t; o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		var a := TAU * i / maxf(1.0, e._plates.size()) + randf(); var to := e.global_position + Vector3(cos(a), 0, sin(a)) * (float(e.def.radius) + 1.3 + randf() * 0.5) + Vector3.UP * 0.15
		var from := o.global_position; var spin := Vector3(randf_range(-2.5, 2.5), randf_range(-3.0, 3.0), randf_range(-2.5, 2.5)); var r0 := o.rotation
		var tw := o.create_tween()
		tw.tween_method(func(u: float) -> void: o.global_position = from.lerp(to, u) + Vector3.UP * sin(u * PI) * 1.8; o.rotation = r0 + spin * u, 0.0, 1.0, 0.45)
		tw.parallel().tween_property(o, "scale", o.scale * 0.6, 0.45); tw.tween_interval(1.1); tw.tween_property(o, "scale", Vector3.ONE * 0.05, 0.3); tw.tween_callback(o.queue_free)
		i += 1
	e._plates.clear()

func crash(e: Enemy, p: Vector3) -> void:  # bụi lớn bốc theo hướng húc
	var d := e._dir * Vector3(1, 0, 1); d = d.normalized() if d.length() > 0.01 else Vector3.BACK; var at := Vector3(p.x, 0.3, p.z)
	chips(at, -d, 9, 6.0, 0.40, 1.8, STONE); chips(at, Vector3.ZERO, 7, 7.0, 0.24, 1.2, DARK_STONE)
	for i in 22:  # hai luồng bụi toé sang hai bên chỗ đâm, sát đất
		var go := (d.cross(Vector3.UP) * (1.0 if i % 2 == 0 else -1.0) - d * randf_range(-0.1, 0.9) + Vector3.UP * randf_range(0.05, 0.45)).normalized()
		dust(at + go * randf_range(0.2, 0.7), go * randf_range(3.0, 7.0), randf_range(0.45, 0.85), randf_range(0.35, 0.65), Color(DUST, 0.75))
	scar(Vector3(p.x, 0, p.z), 1.7, Color("#c9a06a", 0.75), CRACK, 1.8); scar(Vector3(p.x, 0, p.z) - d * 0.4, 1.3, Color(DUST, 0.55), 5.0, 0.5); scar(Vector3(p.x, 0, p.z), 1.9, Color(DUST, 0.9), 0.0, 0.36)
	shake(0.24)

func death(e: Enemy) -> void:  # tro bụi nhẹ bay lên, không mảng trắng; cú văng cũ của quái giữ nguyên
	var p := e.global_position + Vector3.UP * e.mid * 0.6; var r := float(e.def.radius)
	if e.has_meta("fx_armor") and is_instance_valid(e.get_meta("fx_armor")): (e.get_meta("fx_armor") as Node3D).visible = false  # xác không còn vành khiên
	for i in 10:
		var go := Vector3(randf_range(-1, 1), randf_range(0.1, 0.8), randf_range(-1, 1))
		dust(p + go * r * 0.8, go * 0.7 + Vector3.UP * randf_range(1.0, 2.0), 0.42, randf_range(0.5, 0.85), Color(0.66, 0.58, 0.50, 0.8))
	scar(e.global_position, r * 1.4, Color(0.55, 0.43, 0.32, 0.6), 5.0, 1.1)

# ---------------- kỹ năng chạm đất ----------------
func land(sid: String, p: Vector3, r: float) -> void:
	var g := Vector3(p.x, 0, p.z)
	match sid:
		"boulder":  # một nhịp tối rồi loé ở giữa, đất nứt và đá vụn nằm lại chừng 2 giây, sóng bụi thấp
			scar(g, r * 0.95, Color(0.10, 0.06, 0.05, 0.7), 5.0, 0.30)
			world.vfx.flash(g + Vector3.UP * 0.7, 1.35, AMBER, 0.09, IVORY)
			scar(g, r * 0.95, Color("#c9a06a", 0.7), CRACK, 2.4)
			scar(g, r * 1.25, Color(DUST, 0.6), 0.0, 0.5)
			_bud = CHIP_CAP
			chips(g + Vector3.UP * 0.4, Vector3.ZERO, 10, 7.5, 0.55, 2.3, STONE); chips(g + Vector3.UP * 0.4, Vector3.ZERO, 18, 9.0, 0.24, 2.1, DARK_STONE); chips(g + Vector3.UP * 0.6, Vector3.ZERO, 8, 4.0, 0.34, 2.3, STONE)
			for i in 34:
				var a := TAU * (i + randf()) / 34.0; var go := Vector3(cos(a), randf_range(0.02, 0.14), sin(a))
				dust(g + go * 0.6 + Vector3.UP * 0.15, go * r * randf_range(2.2, 3.6), 0.7, randf_range(0.3, 0.55), Color(DUST, 0.55))
			shake(0.30)
		"javelins":  # mỗi cây một vết nứt nhỏ và vòng dây ngọc quấn chân
			scar(g, 0.8, Color("#c9a06a"), CRACK, 1.1); scar(g, 1.0, Color(JADE, 0.9), 6.0, 0.9)
			chips(g + Vector3.UP * 0.2, Vector3.ZERO, 3, 3.5, 0.15, 0.9, STONE); puff(g + Vector3.UP * 0.1, 4, 2.2, 0.24, 0.3, Color(DUST, 0.7))
			shake(0.12)
		_:
			scar(g, r * 0.8, Color(DUST, 0.8), 0.0, 0.35); puff(g + Vector3.UP * 0.1, 6, 3.0, 0.3, 0.3, Color(DUST, 0.6)); shake(0.08)

# ---------------- dấu thẻ nét ----------------
func _icon(p: Vector3, id: String, c: Color) -> void:  # hình thẻ bật lên trên đầu rồi trôi đi: biết ngay thẻ nào vừa ăn
	var n: String = String(Traits.def(id).get("icon", ""))
	if n == "": return
	while _marks.size() < MARKS:
		var s := Sprite3D.new(); s.billboard = BaseMaterial3D.BILLBOARD_ENABLED; s.no_depth_test = true; s.shaded = false; s.visible = false; s.render_priority = 3; add_child(s); _marks.append(s)
	var o := _marks[_mi]; _mi = (_mi + 1) % MARKS; world.vfx._stop(o)
	o.texture = Data.icon(n); o.pixel_size = 0.75 / o.texture.get_width(); o.global_position = p + Vector3.UP * 2.6; o.modulate = Color.WHITE; o.scale = Vector3.ONE * 0.3; o.visible = true
	world.vfx.flash(o.global_position, 0.75, c, 0.16, IVORY)
	var tw := create_tween(); o.set_meta("tw", tw)
	tw.tween_property(o, "scale", Vector3.ONE * 1.15, 0.10); tw.tween_property(o, "scale", Vector3.ONE, 0.08); tw.tween_interval(0.25)
	tw.tween_property(o, "global_position:y", o.global_position.y + 0.6, 0.3); tw.parallel().tween_property(o, "modulate:a", 0.0, 0.3); tw.tween_callback(o.hide)

func _bolt(a: Vector3, b: Vector3, wide: float, life: float, c: Color) -> void:  # một nét thẳng đứng yên
	var d := b - a
	if d.length() > 0.01: world.vfx.line((a + b) * 0.5, d.normalized() * 0.001, d.length(), wide, life, c)

func trait_mark(id: String, p: Vector3) -> void:
	var g := Vector3(p.x, 0, p.z); var up := g + Vector3.UP * 1.0; var r := float(Traits.def(id).get("radius", 1.4))
	match id:
		"da_chay":  # đà chạy: ba vệt gió hình mũi mác chồng lên nhau
			_icon(g, id, AMBER)
			for i in 3:
				var y := 0.35 + i * 0.45
				_bolt(g + Vector3(-0.8, y, 0.35), g + Vector3(0, y + 0.35, -0.35), 0.16, 0.35, AMBER); _bolt(g + Vector3(0.8, y, 0.35), g + Vector3(0, y + 0.35, -0.35), 0.16, 0.35, AMBER)
		"dung_vung":  # đứng vững: năm phiến đá dựng quanh người đỡ đòn
			_icon(g, id, IVORY)
			for i in 5: var a := TAU * i / 5.0; world.vfx._gem_up(g + Vector3(cos(a), 0, sin(a)) * 0.95, Vector3(cos(a), 0, sin(a)) * 0.18, 0.85, 0.34, 0.6, STONE)
			scar(g, 1.35, Color(IVORY, 0.9), 0.0, 0.35)
		"no_xac":  # nổ xác: mảnh xương bắn ra đúng bán kính nổ
			_icon(g, id, AMBER)
			chips(up, Vector3.ZERO, 12, 7.5, 0.24, 1.2, BONE); scar(g, r, Color(AMBER, 0.95), 0.0, 0.42); scar(g, r * 0.7, Color("#c9a06a"), CRACK, 1.1)
			for i in 10: var a := TAU * i / 10.0; _bolt(up + Vector3(cos(a), 0, sin(a)) * 0.4, up + Vector3(cos(a), 0, sin(a)) * 1.3, 0.12, 0.2, IVORY)
			shake(0.10)
		"choang_lan":  # choáng lan: ba tia gãy khúc hổ phách chạy sang bên cạnh
			_icon(g, id, AMBER)
			for i in 3:
				var a := TAU * i / 3.0 + 0.5; var d := Vector3(cos(a), 0, sin(a)); var s := d.cross(Vector3.UP) * 0.3
				var m1 := up + d * r * 0.33 + s; var m2 := up + d * r * 0.62 - s
				_bolt(up, m1, 0.18, 0.3, AMBER); _bolt(m1, m2, 0.16, 0.3, AMBER); _bolt(m2, up + d * r * 0.95, 0.13, 0.3, IVORY)
				chips(up + d * r * 0.95, Vector3.ZERO, 2, 2.0, 0.2, 0.6, AMBER)
			scar(g, r * 0.95, Color(AMBER, 0.6), 0.0, 0.4)
		"ne_sat":  # né sát: lưỡi liềm ngọc quét ngang người
			_icon(g, id, JADE)
			for i in 12:
				var a0 := -0.3 + i * 0.3; var a1 := a0 + 0.32
				_bolt(up + Vector3(cos(a0), 0, sin(a0)) * 1.15, up + Vector3(cos(a1), 0, sin(a1)) * 1.15, 0.05 + 0.02 * i, 0.30, JADE if i < 9 else IVORY)
		"vet_do":  # vét đồ: đốm ngà bay xoắn lên
			for i in 8:
				var a := TAU * i / 8.0
				world.vfx.line(g + Vector3(cos(a) * 0.7, 0.2 + i * 0.11, sin(a) * 0.7), Vector3(-sin(a), 2.6, cos(a)), 0.45, 0.22, 0.45, AMBER if i % 2 else JADE)
		"pha_don":  # phá đòn: hai khúc xương chém chéo đè lên đòn đang gồng
			_icon(g, id, IVORY)
			var c := g + Vector3.UP * 1.3
			_bolt(c + Vector3(-0.9, 0.5, -0.5), c + Vector3(0.9, -0.5, 0.5), 0.34, 0.28, BONE); _bolt(c + Vector3(0.9, 0.5, -0.5), c + Vector3(-0.9, -0.5, 0.5), 0.34, 0.28, BONE)
			chips(c, Vector3.ZERO, 6, 5.0, 0.18, 0.7, BONE); shake(0.10)
		"giu_leu":  # giữ lều: bốn cọc gỗ cắm quanh, buộc vòng hổ phách
			_icon(g, id, AMBER)
			for i in 4: var a := TAU * i / 4.0 + 0.785; world.vfx._gem_up(g + Vector3(cos(a), 0, sin(a)) * 1.3, Vector3.ZERO, 1.1, 0.2, 0.8, WOOD)
			scar(g, 1.5, Color(AMBER, 0.9), 6.0, 0.8)
		_: scar(g, 1.0, Color(IVORY, 0.8), 0.0, 0.35)

func _process(dt: float) -> void:
	_run_dust(dt)
	_bud = minf(CHIP_CAP, _bud + CHIP_RATE * dt)
	for e in world.enemies: Juice.calm(e)  # cả con bị văng lây cũng chớp nhẹ; gọi lại thì về ngay
	if not _fly.is_empty(): _run_shots(dt)
	for q in _scars:
		var o: MeshInstance3D = q.o
		if not o.visible: continue
		q.t += dt / maxf(0.05, q.dur)
		if q.t >= 1.0: o.visible = false
		else: (o.material_override as ShaderMaterial).set_shader_parameter("t", q.t)
	for s in _spears:
		if not s.live: continue
		s.t += dt
		if s.t >= s.stay: s.live = false; (s.o as Node3D).visible = false; puff(s.p + Vector3.UP * 0.3, 5, 1.2, 0.22, 0.35, Color(DUST, 0.7))
		else: _place_spear(s)
