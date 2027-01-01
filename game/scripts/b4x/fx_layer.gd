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
var _au: Array[AudioStreamPlayer] = []  # tiếng sẵn có chơi ở cao độ khác (Audio chỉ cho nâng nốt)
var _ai: int = 0
var _snd_t: Dictionary = {}       # cùng một tiếng cách nhau ít nhất 45 ms, cả bầy trúng không vỡ tiếng
var _kick := Vector2.ZERO         # máy quay bị đẩy theo hướng đòn rồi bật về (m)
var _kick_w: float = 0.0          # biên độ còn lại
var _pinned_ms: int = -1000       # lúc lao vừa găm vào một con, để khỏi cắm thêm cây dưới đất
var _big_ms: int = -1000           # lúc Sỏi khổng lồ vừa nổ: đòn thường trong 1/3 giây sau bỏ mảnh cho đỡ rối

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
	for i in 8: var a := AudioStreamPlayer.new(); add_child(a); _au.append(a)
	process_priority = 10  # sau World: cộng cú giật máy lên trên cái rung sẵn có

# ---------------- tiếng và cú giật máy ----------------
func snd(n: String, vol: float, pitch: float) -> void:
	var now := Time.get_ticks_msec(); var v := float(Progress.s.settings.sfx) * vol * 0.75
	if v <= 0.001 or now - int(_snd_t.get(n, -1000)) < 45: return
	_snd_t[n] = now
	var i := randi() % int(Audio.VARS.get(n, 1)); var path := "res://assets/audio/sfx/%s.ogg" % (n if i == 0 else "%s_%d" % [n, i + 1])
	if not ResourceLoader.exists(path): return
	var p := _au[_ai]; _ai = (_ai + 1) % _au.size(); p.stream = load(path); p.volume_db = linear_to_db(v); p.pitch_scale = pitch * randf_range(0.97, 1.03); p.play()

## Giật máy theo hướng đòn (ngược hướng khi rời tay), tắt trong chừng 0,18 giây. Không đụng vào độ rung của World.
func kick(dir: Vector3, amp: float) -> void:
	if amp < _kick_w: return
	var d := Vector2(dir.x, -dir.z); _kick = d.normalized() if d.length() > 0.01 else Vector2.DOWN; _kick_w = amp

func _run_kick(dt: float) -> void:
	if _kick_w <= 0.0: return
	_kick_w = _kick_w * exp(-16.0 * dt) if _kick_w > 0.004 else 0.0
	if world.cam: var o := _kick * _kick_w; world.cam.h_offset += o.x; world.cam.v_offset += o.y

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
func chips(p: Vector3, dir: Vector3, n: int, v: float, size: float, life: float, c: Color, spread: float = 0.55) -> void:
	n = mini(n, int(_bud)); _bud -= n
	var cl := c.srgb_to_linear(); var d := Vector3(dir.x, 0, dir.z).normalized()
	for i in n:
		var a := TAU * (i + randf() * 0.8) / maxi(1, n); var side := Vector3(cos(a), 0, sin(a)); var go := side if d == Vector3.ZERO else (d + side * spread).normalized()
		var z := size * randf_range(0.7, 1.3); var l := life * randf_range(0.85, 1.15)
		world.vfx._gem([p, go * v * randf_range(0.45, 1.0) + Vector3.UP * v * randf_range(0.35, 0.75), Vector3(z, z * randf_range(0.65, 0.95), z * randf_range(0.8, 1.2)), l, l, cl * randf_range(0.8, 1.12), world.vfx._rv().normalized(), 0.0, true])

func puff(p: Vector3, n: int, v: float, wide: float, life: float, c: Color) -> void:  # bụi thấp: vệt mềm, ngắn, bay là là
	for i in n:
		var a := TAU * (i + randf()) / n; var go := Vector3(cos(a), randf_range(0.05, 0.3), sin(a))
		dust(p + go * 0.25, go * v * randf_range(0.5, 1.0), wide * randf_range(1.6, 2.6), life * randf_range(1.0, 1.5), c)

# ---------------- đạn ----------------
## Ná: "tách" cao, giòn. Lao: "vù" trầm. Đòn mạnh thêm bụi dưới chân, tiếng trầm và máy giật ngược.
func shot(id: String, from: Vector3, to: Vector3, strong: bool) -> void:
	var dir := (to - from) * Vector3(1, 0, 1); dir = dir.normalized() if dir.length() > 0.01 else Vector3.BACK
	var spear := id == "spear"; var feet := Vector3(from.x, 0.15, from.z) - dir * 0.6
	if spear:
		snd("nem_vut", 0.95, 0.66); snd("vut_lon", 0.35 if strong else 0.22, 1.25 if strong else 1.5)
		puff(feet, 10 if strong else 5, 3.4 if strong else 2.0, 0.3, 0.3, Color(DUST, 0.75))
		kick(-dir, 0.16 if strong else 0.08)
		for i in 3: world.vfx.line(from + dir.cross(Vector3.UP) * (i - 1) * 0.35, dir * randf_range(6.0, 9.0), 1.2, 0.05, 0.16, Color(IVORY, 0.8))
		if strong: snd("dap_da", 0.35, 0.55)
	elif id == "sling":
		if strong:
			snd("ban_na", 0.95, 0.70); snd("vut_lon", 0.45, 1.2); snd("dap_da", 0.5, 0.6)
			scar(feet, 1.5, Color(DUST, 0.9), 0.0, 0.34); puff(feet, 12, 4.2, 0.34, 0.34, Color(DUST, 0.8)); kick(-dir, 0.15)
		else: snd("ban_na", 0.8, 1.18); puff(from, 2, 1.4, 0.12, 0.14, Color(IVORY, 0.5))
	else:
		if strong: puff(feet, 8, 3.0, 0.3, 0.3, Color(DUST, 0.75))
		else: puff(from, 3, 1.6, 0.14, 0.16, Color(IVORY, 0.55))
	if strong: world.vfx.flash(from + dir * 0.35, 0.5, JADE if spear else AMBER, 0.08, IVORY)
	_fly.append({"id": id, "from": from, "strong": strong, "q": null, "fid": 0, "was": from, "dir": dir, "t": 0.0, "tint": Color(Data.weapon(id).get("trail", "#ffd98f"))})

func _find(f: Dictionary) -> void:  # Combat gọi trước hay sau lúc phóng đều được: nhịp vẽ kế mới dò viên đạn vừa rời tay
	for q: Projectile in world._proj:
		if q.active and not q.from_enemy and not q.ally and q.weapon == f.id and q._t < 0.6 and q._a.distance_to(f.from) < 1.2:
			f.q = q; f.fid = q.id; f.was = q.global_position
			var m := 1.45
			if f.id == "sling": m = 2.4 if f.strong else 2.1  # phát mạnh đã to sẵn 1,6 lần trong fire()
			elif f.id == "spear": m = 1.6 if f.strong else 1.3
			elif f.strong: m = 2.3
			for o: Node3D in q._models.values():
				if not o.visible: continue
				o.scale *= m
				if f.id == "sling":  # đá sẫm hơn nền đất: viên sỏi đặc và rõ giữa bầy
					for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false):
						for i in mi.mesh.get_surface_count():
							var sm := mi.get_active_material(i) as ShaderMaterial
							if sm: sm.set_shader_parameter("tint", Color(0.66, 0.56, 0.50))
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
			if f.id == "spear" and Time.get_ticks_msec() - _pinned_ms > 120:  # trượt: cắm xuống đất, "phập"
				stick(q._b - f.dir * _back(q._b), f.dir, Progress.weapon_shot("spear"), 0.4 if f.strong else 0.3, 1.0 if f.strong else 0.55, f.strong); snd("chat_go", 0.5, 0.75)
			continue
		var p := q.global_position; var d: Vector3 = p - f.was
		if d.length() > 0.02:
			var side := d.cross(Vector3.UP).normalized()
			if f.id == "sling":  # đuôi ngắn và đậm, tắt nhanh; bóng đậm trên đất cho thấy viên sỏi đang ở đâu
				if f.strong: world.vfx.trail(f.was, p, Color(AMBER, 0.6), 0.30, 0.10)
				world.vfx.trail(f.was, p, Color(IVORY, 0.95), 0.12 if f.strong else 0.09, 0.09)
				dust(Vector3(p.x, 0.08, p.z), Vector3.ZERO, 0.42 if f.strong else 0.26, 0.05, Color(0.12, 0.08, 0.05, 0.55))
				if f.strong: dust(p - d * 0.5, Vector3.ZERO, 0.4, 0.28, Color(DUST, 0.6))
			elif f.id == "spear":  # lưỡi dao: một sống ngà rất mảnh và dài, hai mép mờ
				world.vfx.trail(f.was, p, Color(IVORY, 1.0), 0.13, 0.30); world.vfx.trail(f.was, p, Color(f.tint, 0.45), 0.30, 0.20)
				for s: float in [-1.0, 1.0]: world.vfx.trail(f.was + side * s * 0.22, p + side * s * 0.22, Color(IVORY, 0.35), 0.03, 0.16 if not f.strong else 0.30)
				dust(Vector3(p.x, 0.08, p.z), Vector3.ZERO, 0.3, 0.05, Color(0.12, 0.08, 0.05, 0.45))
			elif f.strong:
				world.vfx.trail(f.was, p, Color(AMBER, 0.5), 0.30); world.vfx.trail(f.was, p, Color(IVORY, 0.9), 0.12)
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
	var s := _spear_slot(model)
	s.t = 0.0; s.wob = wob; s.stay = stay; s.live = true; s["p"] = p; s["dir"] = Vector3(dir.x, 0, dir.z).normalized(); s["foe"] = null; (s.o as Node3D).visible = true; _place_spear(s)
	if crack:
		scar(p, 1.3, Color("#c9a06a", 0.75), CRACK, stay + 0.9); scar(p, 1.1, Color(DUST, 0.8), 0.0, 0.3)
		chips(p + Vector3.UP * 0.15, s.dir, 7, 4.5, 0.17, 1.2, STONE); puff(p + Vector3.UP * 0.1, 8, 3.0, 0.3, 0.3, Color(DUST, 0.75)); shake(0.16)

func _spear_slot(model: String) -> Dictionary:  # chỗ dùng lại, không đẻ thêm node
	while _spears.size() < SPEARS: _spears.append({"o": null, "key": "", "t": 0.0, "wob": 0.0, "stay": 0.0, "live": false})
	var s: Dictionary = _spears[_spi]; _spi = (_spi + 1) % SPEARS
	if s.key != model:
		if is_instance_valid(s.o): s.o.queue_free()
		var o: Node3D = Data.model("weapons", model).instantiate(); o.top_level = true; add_child(o); Toon.apply(o, false, 0.9); s.o = o; s.key = model
	return s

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
	var pinned: bool = s.get("foe") != null
	if pinned: y = (d * 0.45 + Vector3.DOWN * 0.75 - side * 0.48).normalized().rotated(Vector3.UP, sway * 1.4)  # cán chổng lên, ngả ngang để nhìn từ trên còn thấy cả cây
	var x := y.cross(Vector3.UP).normalized() if absf(y.y) < 0.99 else Vector3.RIGHT
	var k := clampf((s.stay - s.t) / 0.16, 0.01, 1.0) * 1.7
	o.global_transform = Transform3D(Basis(x * k, y * k, x.cross(y) * k), s.p - y * (0.66 * k - (0.35 if pinned else SINK)))  # chỉ mũi ngập xuống đất (hay trong con vật), cả cán còn trên mặt

# ---------------- trúng đòn ----------------
## Một chỗ duy nhất: hình, đứng hình, tiếng, giật máy, quái phản ứng cùng một khung.
func hit(e: Enemy, id: String, p: Vector3, dir: Vector3, strong: bool, crit: bool) -> void:
	var spear := id == "spear"; var ground := Vector3(p.x, 0, p.z)
	var d := Vector3(dir.x, 0, dir.z); d = d.normalized() if d.length() > 0.01 else Vector3.BACK
	var at := p - d * float(e.def.radius) * 0.6 + Vector3.UP * 0.15  # đúng chỗ chạm: mặt quái phía đạn tới
	if spear: _hit_spear(e, at, ground, d, strong, crit)
	elif id == "sling": _hit_sling(e, at, ground, d, strong, crit)
	else:
		world.vfx.flash(at, 0.95 if strong else 0.55, AMBER if crit or strong else Color("#ffd98f"), 0.08, IVORY)
		chips(at, d, 9 if strong else 3, 5.0, 0.23, 0.8, STONE); puff(at - Vector3.UP * 0.2, 4, 2.2, 0.2, 0.18, Color(DUST, 0.8))
		e.freeze(0.06 if strong else 0.035, d, 0.15)

## Ná, nảy và giòn: sao ngà bốn cánh, đá vụn văng tiếp theo hướng bắn, viên sỏi nảy bổng lên.
func _hit_sling(e: Enemy, at: Vector3, ground: Vector3, d: Vector3, strong: bool, crit: bool) -> void:
	if not strong and Time.get_ticks_msec() - _big_ms < 330: snd("da_trung_nguoi", 0.5, 1.22); return
	var top := Vector3(at.x, e.mid * 1.7 + 0.2, at.z)  # nhô khỏi lưng con vật, không bị thân che
	world.vfx.flash(top, (1.6 if strong else (1.25 if crit else 1.0)), AMBER, 0.15 if strong else 0.11, IVORY)  # hình chính: sao bốn cánh lõi ngà viền hổ phách
	if strong:  # đòn mạnh khác HÌNH: bốn tia quạt phóng tiếp theo hướng bắn
		for a: float in [-0.5, -0.17, 0.17, 0.5]:
			var go := d.rotated(Vector3.UP, a); world.vfx.line(at + go * 1.1, go * 5.0, 1.7, 0.13, 0.15, Color(IVORY, 0.95))
	chips(top, d, 12 if strong else 5, 6.5 if strong else 5.5, 0.34 if strong else 0.25, 1.5 if strong else 0.75, DARK_STONE, 0.28)  # đá vụn văng tiếp theo hướng bắn
	if _bud >= 1.0:  # viên sỏi nảy bổng ra: một viên to, thấy rõ đường cong; tính chung trần mảnh đá
		_bud -= 1.0; var side := d.cross(Vector3.UP) * randf_range(-1.0, 1.0)
		world.vfx._gem([at, -d * 1.6 + side * 2.0 + Vector3.UP * 6.0, Vector3(0.26, 0.22, 0.24) * (1.6 if strong else 1.0), 0.55, 0.55, STONE.lightened(0.25).srgb_to_linear(), world.vfx._rv().normalized(), 0.0, true])
	snd("da_trung_nguoi", 0.8, 1.22); snd("dap_da", 0.5, 1.75)
	e.freeze(0.067 if strong else (0.033 if crit else 0.0), d, 0.55 if strong else 0.28)  # Ná thường không khựng: nhịp giòn, quái chỉ giật
	if strong:  # đòn đà chạy: thêm đúng một hình, vòng bụi đá nổ quanh chân; tiếng trầm
		scar(ground, 2.1, Color(DUST, 0.95), 0.0, 0.36)
		for i in 14:
			var a := TAU * (i + randf()) / 14.0; var go := Vector3(cos(a), 0.08, sin(a)); dust(ground + go * 0.5 + Vector3.UP * 0.18, go * 7.0, 0.55, 0.4, Color(DUST, 0.75))
		snd("da_roi", 1.0, 0.62); snd("bom_no", 0.3, 0.75); Audio.buzz(22); shake(0.12); kick(d, 0.16)
	elif crit: kick(d, 0.07)

## Lao, nặng và xuyên: một đường thẳng chọc qua con quái, cán lao găm lại rung, rãnh đất kéo dài sau lưng nó.
func _hit_spear(e: Enemy, at: Vector3, ground: Vector3, d: Vector3, strong: bool, crit: bool) -> void:
	var r := float(e.def.radius); var len_ := 3.6 if strong else 2.4
	var top := Vector3(at.x, e.mid * 1.8 + 0.25, at.z); var mid := top + d * (len_ * 0.5 - 0.2)
	world.vfx.line(mid, d * 0.001, len_ * 1.15, 0.55 if strong else 0.38, 0.22, Color(WOOD, 0.9))  # hình chính: vệt xuyên, viền gỗ sẫm, sống ngà
	world.vfx.line(mid, d * 0.001, len_ * 1.35, 0.24 if strong else 0.16, 0.26, Color(IVORY, 1.0))
	if crit: world.vfx.flash(top, 0.9, AMBER, 0.07, IVORY)
	chips(at + d * r * 1.6, d, 7 if strong else 3, 7.5, 0.18, 0.9, WOOD, 0.25)  # dăm gỗ xuyên ra phía sau lưng
	scar(ground + d * (r + 0.5), 0.95 if strong else 0.65, Color("#8f6a42", 0.8), CRACK, 1.5 if strong else 0.75)
	snd("da_trung_nguoi", 0.9, 0.70); snd("dap_da", 0.65, 0.68)
	e.freeze(0.10 if strong else 0.05, d, 0.80 if strong else 0.45)
	_pin_spear(e, d, 1.1 if strong else 0.65)
	if strong:  # ném nặng: đất cày dài dọc hướng ném, tiếng trầm, máy giật
		for i in 7: dust(ground + d * (r + i * 0.42) + Vector3.UP * 0.12, d * 2.5 + Vector3.UP * 0.8, 0.40 + 0.05 * i, 0.45, Color(DUST, 0.8))
		scar(ground + d * 1.9, 1.6, Color("#8f6a42", 0.85), CRACK, 1.5)
		snd("bom_no", 0.4, 0.62); snd("chat_go", 0.7, 0.62); Audio.buzz(30); shake(0.22); kick(d, 0.28)
	else: shake(0.10); kick(d, 0.10)

## Lao găm trên mình con vật: mũi ngập trong thân, cán chìa ngược về phía người ném, rung rồi mới tan. Con đó đi đâu lao theo đó.
func _pin_spear(e: Enemy, d: Vector3, stay: float) -> void:
	var s := _spear_slot(Progress.weapon_shot("spear"))
	s.t = 0.0; s.wob = minf(stay, 0.55); s.stay = stay; s.live = true; s["dir"] = d; s["foe"] = e
	var r := float(e.def.radius); s["off"] = -d * r * 0.30 + Vector3.UP * (e.mid * 1.5 + 0.2); s["p"] = e.global_position + s.off
	(s.o as Node3D).visible = true; _place_spear(s); _pinned_ms = Time.get_ticks_msec()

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

func crash(e: Enemy, p: Vector3) -> void:  # con húc đâm vào đá: đứng hình dài, đá vụn bắn ngược, một vòng bụi; sao choáng do stagger gọi
	var d := e._dir * Vector3(1, 0, 1); d = d.normalized() if d.length() > 0.01 else Vector3.BACK; var at := Vector3(p.x, 0.5, p.z)
	_bud = CHIP_CAP
	chips(at, -d, 12, 7.0, 0.44, 1.9, STONE, 0.8); chips(at, -d, 8, 9.0, 0.22, 1.3, DARK_STONE, 1.0)
	world.vfx.flash(at + Vector3.UP * 0.4, 1.3, AMBER, 0.12, IVORY)
	scar(Vector3(p.x, 0, p.z), 2.4, Color(DUST, 0.95), 0.0, 0.42)
	for i in 14:  # hai luồng bụi toé sang hai bên chỗ đâm, sát đất
		var go := (d.cross(Vector3.UP) * (1.0 if i % 2 == 0 else -1.0) - d * randf_range(0.0, 0.8) + Vector3.UP * randf_range(0.05, 0.35)).normalized()
		dust(at + go * randf_range(0.2, 0.7), go * randf_range(4.0, 7.5), randf_range(0.5, 0.85), randf_range(0.4, 0.65), Color(DUST, 0.8))
	e.freeze(0.24, -d, 0.6)
	snd("dap_da", 1.0, 0.55); snd("da_roi", 1.0, 0.6); snd("bom_no", 0.35, 0.8); Audio.buzz(35)
	shake(0.24); kick(d, 0.30)

static func big(e: Enemy) -> bool: return e.kind == "wild_boar" or e.def.get("elite", false) or e.get("big") == true  # con đáng một cú kết liễu riêng

## Lợn sắp lao: cào đất, bụi tung ra sau chân (dải báo trên đất do Enemy vẽ).
func paw(e: Enemy) -> void:
	var back := -e._dir * float(e.def.radius) * 1.4; var p := e.global_position + back
	for i in 2: dust(p + e._dir.cross(Vector3.UP) * randf_range(-0.5, 0.5) + Vector3.UP * 0.15, -e._dir * randf_range(2.0, 3.5) + Vector3.UP * randf_range(0.8, 1.6), 0.36, 0.4, Color(DUST, 0.85))
	snd("buoc_co", 0.6, 0.7)

func death(e: Enemy) -> void:  # khoảnh khắc gục: đứng hình, loé ngà một cái, rồi bật cung (Enemy lo). Con to đứng hình lâu hơn hẳn
	var p := e.global_position + Vector3.UP * e.mid; var r := float(e.def.radius)
	if e.has_meta("fx_armor") and is_instance_valid(e.get_meta("fx_armor")): (e.get_meta("fx_armor") as Node3D).visible = false  # xác không còn vành khiên
	if e.def.get("boss", false): scar(e.global_position, r * 1.4, Color(0.55, 0.43, 0.32, 0.6), 5.0, 1.1); return
	var to := big(e)
	e.freeze(0.20 if to else 0.05, Vector3.BACK)
	world.vfx.flash(p, 2.0 if to else 1.1 + r * 0.4, AMBER, 0.26 if to else 0.13, IVORY); world.vfx.ring(Vector3(p.x, 0.05, p.z), r * (4.0 if to else 2.4), Color(IVORY, 0.8), false, 0.34 if to else 0.22)
	if to: snd("dap_da", 1.0, 0.5); snd("bom_no", 0.6, 0.6); snd("da_roi", 1.0, 0.5); Audio.buzz(45); shake(0.24); kick(Vector3.BACK, 0.26)
	else: snd("dap_da", 0.6, 0.9)

func shatter(e: Enemy) -> void:  # xác chạm đất: vỡ thành cụm bụi, mảnh đá và xương nảy ra
	var p := e.global_position; var r := float(e.def.radius); var to := big(e); var n := 22 if to else 11
	_bud = CHIP_CAP if to else minf(CHIP_CAP, _bud + 14.0)
	var huong := Vector3.ZERO if to else e._back_dir  # quái nhỏ: phụt một hướng theo đòn vừa hạ nó; lợn to: vỡ tứ phía
	chips(p + Vector3.UP * 0.4, huong, 14 if to else 6, 8.0 if to else 4.5, 0.40 if to else 0.26, 2.0 if to else 1.1, BONE); chips(p + Vector3.UP * 0.25, Vector3.ZERO, 12 if to else 7, 6.5 if to else 5.5, 0.22 if to else 0.18, 1.5 if to else 1.0, DARK_STONE)
	for i in n:
		var a := TAU * (i + randf()) / n; var go := Vector3(cos(a), randf_range(0.1, 0.9), sin(a))
		dust(p + go * r * 0.6 + Vector3.UP * 0.25, go * (5.5 if to else 3.2), randf_range(0.6, 0.95) * (1.5 if to else 1.0), randf_range(0.4, 0.65) * (1.4 if to else 1.0), Color(0.80, 0.68, 0.50, 0.85))
	scar(p, r * (4.0 if to else 2.2), Color(DUST, 0.9), 0.0, 0.48 if to else 0.34); scar(p, r * 1.4, Color(0.55, 0.43, 0.32, 0.6), 5.0, 1.1)
	if to: scar(p, r * 2.8, Color("#c9a06a", 0.75), CRACK, 2.2); snd("da_roi", 1.0, 0.55); snd("bom_no_to", 0.5, 0.7); shake(0.22); kick(Vector3.BACK, 0.22)
	else: snd("da_roi", 0.7, 0.85); kick(Vector3.BACK, 0.06)

# ---------------- kỹ năng chạm đất ----------------
func land(sid: String, p: Vector3, r: float) -> void:
	var g := Vector3(p.x, 0, p.z)
	match sid:
		"boulder":  # một nhịp tối rồi loé ở giữa, đất nứt và đá vụn nằm lại chừng 2 giây, sóng bụi thấp
			_big_ms = Time.get_ticks_msec()
			scar(g, r * 0.95, Color(0.10, 0.06, 0.05, 0.7), 5.0, 0.30)
			world.vfx.flash(g + Vector3.UP * 2.1, 2.3, AMBER, 0.14, IVORY)
			scar(g, r * 0.95, Color("#c9a06a", 0.7), CRACK, 2.4)
			scar(g, r * 1.25, Color(DUST, 0.6), 0.0, 0.5)
			_bud = CHIP_CAP
			chips(g + Vector3.UP * 0.4, Vector3.ZERO, 12, 8.5, 0.55, 2.3, STONE); chips(g + Vector3.UP * 0.4, Vector3.ZERO, 10, 10.0, 0.24, 2.1, DARK_STONE)
			for i in 26:
				var a := TAU * (i + randf()) / 26.0; var go := Vector3(cos(a), randf_range(0.02, 0.14), sin(a))
				dust(g + go * 0.9 + Vector3.UP * (0.3 + 0.9 * (i % 2)), go * r * randf_range(2.2, 3.6), 0.9, randf_range(0.35, 0.6), Color(DUST, 0.75))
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
		"da_chay":  # đà chạy: vòng bụi bung dưới chân và ba hòn sỏi bật quanh (không dùng hình mũi tên)
			_icon(g, id, AMBER)
			scar(g, 1.5, Color(AMBER, 0.9), 0.0, 0.3)
			for i in 8: var a := TAU * i / 8.0; var go := Vector3(cos(a), 0.1, sin(a)); dust(g + go * 0.6 + Vector3.UP * 0.2, go * 4.0, 0.4, 0.34, Color(DUST, 0.85))
			chips(g + Vector3.UP * 0.3, Vector3.ZERO, 3, 4.0, 0.2, 0.6, STONE)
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
	_run_kick(dt); _run_dust(dt)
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
		if s.get("foe") != null:  # găm trên con vật: đi theo nó; nó gục thì lao rơi ra
			if is_instance_valid(s.foe) and not (s.foe as Enemy).health.dead: s.p = (s.foe as Enemy).global_position + s.off
			else: s.t = maxf(s.t, s.stay - 0.16)
		if s.t >= s.stay: s.live = false; s["foe"] = null; (s.o as Node3D).visible = false; puff(s.p + Vector3.UP * 0.3, 5, 1.2, 0.22, 0.35, Color(DUST, 0.7))
		else: _place_spear(s)
