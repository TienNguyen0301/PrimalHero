class_name FxReady
extends Node3D
## Dấu lấy đà của Ná, chỉ hiện khi có quái trong tầm (Combat quyết): bụi bốc dưới gót từng nhịp và viên sỏi trong tay sáng to dần.
## Không có vệt hay mũi mác sau lưng (trên đất săn hình ">>>" đọc thành mũi tên chỉ ngược đường).
## Lao không có dấu đứng chờ: không vòng, không hạt. Lấy đà của Lao là động tác ném (Held lo), cú nặng loé mũi lao (Juice.glint).
## Combat gọi mỗi khung hình nên ở đây không cấp phát gì: bốn vệt, một đốm sáng dựng sẵn, chỉ đổi vị trí.
const N := 4
const TTL := 0.12  # ngừng được gọi chừng này giây thì tắt
var world: World
var _p: Player
var _k: float = 0.0
var _ttl: float = 0.0
var _t: float = 0.0
var _full: bool = false
var _mm: MultiMesh
var _lines: MultiMeshInstance3D
var _glow: MeshInstance3D
var _gm: ShaderMaterial
var at := Vector3.ZERO  # chỗ đốm tụ, test đọc
var _puff_t: float = 0.0  # nhịp bụi dưới gót

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_mm = MultiMesh.new(); _mm.transform_format = MultiMesh.TRANSFORM_3D; _mm.use_colors = true; _mm.mesh = world.vfx._lm.mesh; _mm.instance_count = N; _mm.visible_instance_count = 0
	_lines = MultiMeshInstance3D.new(); _lines.multimesh = _mm; _lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _lines.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800)); add_child(_lines)
	_gm = ShaderMaterial.new(); _gm.shader = FxFire.sh("min_loe") if FxStrike.on() else (world.vfx._stars[0].material_override as ShaderMaterial).shader
	_gm.render_priority = 5; _gm.set_shader_parameter("nhieu", FxFine._noise()); _gm.set_shader_parameter("day", 0.3)
	var q := QuadMesh.new(); q.size = Vector2(2, 2)
	_glow = MeshInstance3D.new(); _glow.mesh = q; _glow.material_override = _gm; _glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_glow)
	_gm.set_shader_parameter("seed", 0.0); _gm.set_shader_parameter("t", 0.30 if FxStrike.on() else 0.25); _gm.set_shader_parameter("core", Color("#fff4dc"))
	visible = false; set_process(false)

func feed(p: Player, kind: String, k: float) -> void:
	if kind != "run":
		if visible: _off()
		return
	_p = p; _k = k; _ttl = TTL
	if not visible: visible = true; set_process(true); _draw(0.0)

func _tip() -> Vector3:  # túi ná đang cầm
	var h: Held = _p._held
	if h == null or not h._own.has(h._main): return _p.seen() + Vector3.UP * 1.1
	var q: Dictionary = h._own[h._main]
	if q.str.has("s"): return (q.str.s as Node3D).global_position
	return (q.o as Node3D).global_transform * Vector3(0, 0.66, 0)

func _draw(dt: float) -> void:
	_t += dt
	var base := _p.seen(); var full := _k >= 0.999
	at = _tip()
	_glow.global_position = at; var beat := 1.0 + (0.14 * sin(_t * 14.0) if full else 0.0)
	_glow.scale = Vector3.ONE * (0.10 + 0.34 * _k * _k + (0.05 if full else 0.0)) * beat * (2.3 if FxStrike.on() else 1.0)  # viên sỏi trong tay sáng to dần
	_gm.set_shader_parameter("mau", FxFine.GOLD); _gm.set_shader_parameter("manh", 0.45 + 0.6 * _k)
	_gm.set_shader_parameter("a", FxLayer.AMBER if _k > 0.45 else FxLayer.DUST); _gm.set_shader_parameter("seed", _t * (0.05 if FxStrike.on() else 1.5 if full else 0.6))
	var cam := get_viewport().get_camera_3d(); var eye := cam.global_position if cam else base + Vector3(0, 10, 6)
	_mm.visible_instance_count = 0
	_puff_t -= dt
	if _puff_t <= 0.0 and (_p.velocity * Vector3(1, 0, 1)).length() > 0.4:  # mỗi bước một cụm bụi nhỏ bật lên hai bên gót, đà càng đầy bụi càng to
		_puff_t = 0.15; var f := FxLayer.of(world)
		for i in 2:
			var a := randf() * TAU; var go := Vector3(cos(a), 0, sin(a))
			f.dust(base + go * 0.35 + Vector3.UP * 0.14, go * 0.9 + Vector3.UP * 0.7, 0.22 + 0.26 * _k, 0.36, Color(FxLayer.DUST.lightened(0.12), 0.55 + 0.3 * _k))
	if full:  # đầy: hai hòn sỏi con xoay quanh túi ná, "sẵn rồi"
		_mm.visible_instance_count = 4
		for i in 4:
			var a := _t * 7.0 + PI * (i / 2); var o := Vector3(cos(a), 0.25 * sin(a), sin(a)) * 0.42
			_line(i, at + o, Vector3(1, 0, 0) if i % 2 == 0 else Vector3(0, 0, 1), 0.24, 0.07, eye); _mm.set_instance_color(i, FxLayer.IVORY)
	if full and not _full:  # vừa đầy: một nhịp chớp và tiếng sỏi
		_full = true; world.vfx.flash(at, 0.55, FxLayer.AMBER, 0.14, FxLayer.IVORY); FxLayer.of(world).snd("nhat_soi", 0.7, 1.35)
	elif _k < 0.8: _full = false

func _line(i: int, p: Vector3, dir: Vector3, len_: float, wide: float, eye: Vector3) -> void:
	var z := (eye - p).normalized(); var y := z.cross(dir).normalized()
	_mm.set_instance_transform(i, Transform3D(Basis(dir * len_, y * wide, z), p))

func _off() -> void:
	visible = false; set_process(false); _full = false; _k = 0.0

func _process(dt: float) -> void:
	_ttl -= dt
	if not is_instance_valid(_p) or _p.health.dead: _off(); return
	var moving := (_p.velocity * Vector3(1, 0, 1)).length() > 0.4
	if not moving and _p.move_input == Vector2.ZERO and _ttl < TTL - 0.03: _off(); return  # đứng lại là tắt ngay, không chờ đà tụt hết
	if _ttl <= 0.0: _off(); return
	_draw(dt)
