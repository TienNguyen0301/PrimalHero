class_name FxReady
extends Node3D
## Thế đang tích. Ná (đang chạy): vệt gió bụi dưới chân, túi ná sáng dần. Lao (đứng): vòng đất co lại, mũi lao tụ ngọc.
## Combat gọi mỗi khung hình nên ở đây không cấp phát gì: mười vệt, một vòng, một đốm sáng dựng sẵn, chỉ đổi vị trí.
const N := 10
const TTL := 0.12  # ngừng được gọi chừng này giây thì tắt
var world: World
var _p: Player
var _kind: String = ""
var _k: float = 0.0
var _ttl: float = 0.0
var _t: float = 0.0
var _full: bool = false
var _dir := Vector3.FORWARD
var _mm: MultiMesh
var _lines: MultiMeshInstance3D
var _pad: MeshInstance3D
var _glow: MeshInstance3D
var _pm: ShaderMaterial
var _gm: ShaderMaterial
var at := Vector3.ZERO  # chỗ đốm tụ, test đọc

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_mm = MultiMesh.new(); _mm.transform_format = MultiMesh.TRANSFORM_3D; _mm.use_colors = true; _mm.mesh = world.vfx._lm.mesh; _mm.instance_count = N; _mm.visible_instance_count = 0
	_lines = MultiMeshInstance3D.new(); _lines.multimesh = _mm; _lines.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _lines.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800)); add_child(_lines)
	var pl := PlaneMesh.new(); pl.size = Vector2(2, 2)
	_pm = ShaderMaterial.new(); _pm.shader = (world.vfx._rings[0].material_override as ShaderMaterial).shader
	_pad = MeshInstance3D.new(); _pad.mesh = pl; _pad.material_override = _pm; _pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_pad)
	_gm = ShaderMaterial.new(); _gm.shader = (world.vfx._stars[0].material_override as ShaderMaterial).shader
	var q := QuadMesh.new(); q.size = Vector2(2, 2)
	_glow = MeshInstance3D.new(); _glow.mesh = q; _glow.material_override = _gm; _glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_glow)
	_gm.set_shader_parameter("seed", 0.0); _gm.set_shader_parameter("t", 0.25); _gm.set_shader_parameter("core", Color("#fff4dc"))
	visible = false; set_process(false)

func feed(p: Player, kind: String, k: float) -> void:
	if kind != _kind: _full = false
	_p = p; _kind = kind; _k = k; _ttl = TTL
	if not visible: visible = true; set_process(true); _draw(0.0)

func _tip() -> Vector3:  # mũi lao hoặc túi ná đang cầm
	var h: Held = _p._held
	if h == null or not h._own.has(h._main): return _p.seen() + Vector3.UP * 1.1
	var q: Dictionary = h._own[h._main]
	if _kind == "run" and q.str.has("s"): return (q.str.s as Node3D).global_position
	return (q.o as Node3D).global_transform * Vector3(0, 0.66, 0)

func _draw(dt: float) -> void:
	_t += dt
	var base := _p.seen(); var full := _k >= 0.999; var accent := FxLayer.AMBER if _kind == "run" else FxLayer.JADE
	at = _tip()
	_glow.global_position = at; var beat := 1.0 + (0.14 * sin(_t * 14.0) if full else 0.0)
	_glow.scale = Vector3.ONE * (0.10 + 0.34 * _k * _k + (0.08 if full else 0.0)) * beat
	_gm.set_shader_parameter("a", accent if _k > 0.45 else FxLayer.DUST); _gm.set_shader_parameter("seed", _t * (1.5 if full else 0.6))
	var cam := get_viewport().get_camera_3d(); var eye := cam.global_position if cam else base + Vector3(0, 10, 6)
	if _kind == "run":
		var v := _p.velocity * Vector3(1, 0, 1)
		if v.length() > 0.4: _dir = v.normalized()
		var side := _dir.cross(Vector3.UP)
		_pad.visible = full
		if full:
			_pad.global_position = Vector3(base.x, 0.045, base.z); _pad.scale = Vector3(1.25, 1, 1.25); _pad.rotation.y = atan2(_dir.x, _dir.z)
			_pm.set_shader_parameter("solid", 7.0); _pm.set_shader_parameter("a", accent)  # lưỡi liềm sau gót: khác hẳn vòng của Lao
		_mm.visible_instance_count = 2 + int(_k * 8.0)
		for i in _mm.visible_instance_count:
			var u := fposmod(_t * 3.2 + i * 0.37, 1.0); var s := (float((i * 7) % 10) / 10.0 - 0.45) * 1.5
			var p := base - _dir * (0.25 + u * (0.9 + 0.9 * _k)) + side * s + Vector3.UP * (0.10 + 0.22 * float(i % 3))
			var dust := i % 2 == 0
			_line(i, p, _dir, (0.35 + 0.75 * _k) * (1.0 - u * 0.5), (0.16 if dust else 0.07) * (1.0 - u * 0.4), eye)
			var c: Color = FxLayer.DUST if dust else (FxLayer.AMBER if full else FxLayer.IVORY); c.a = (0.35 + 0.6 * _k) * (1.0 - u)
			_mm.set_instance_color(i, c)
	else:
		_pad.visible = true; _pad.global_position = Vector3(base.x, 0.045, base.z); var r := 2.05 - 0.75 * _k; _pad.scale = Vector3(r, 1, r)
		_pm.set_shader_parameter("solid", 6.0); _pm.set_shader_parameter("a", accent); _pm.set_shader_parameter("t", _k)
		_mm.visible_instance_count = 8 if _k > 0.15 else 0
		for i in _mm.visible_instance_count:  # hạt ngọc bị hút vào mũi lao
			var u := fposmod(_t * (1.4 + _k) + i * 0.29, 1.0); var a := i * 2.39996 + _t * 1.3
			var d := Vector3(cos(a), 0.35 * sin(a * 1.7), sin(a)) * (1.0 - u) * 0.95
			_line(i, at + d, -d.normalized() if d.length() > 0.01 else Vector3.UP, 0.34 * _k + 0.08, 0.09, eye)
			var c: Color = FxLayer.IVORY if i % 3 == 0 else FxLayer.JADE; c.a = _k * minf(1.0, u * 2.0)
			_mm.set_instance_color(i, c)
	if full and not _full:  # vừa đầy: một nhịp chớp và vòng bung ra, liếc qua là biết
		_full = true; world.vfx.flash(at, 0.9, accent, 0.14, FxLayer.IVORY); world.vfx.ring(base, 1.9, accent, false, 0.28)
	elif _k < 0.8: _full = false

func _line(i: int, p: Vector3, dir: Vector3, len_: float, wide: float, eye: Vector3) -> void:
	var z := (eye - p).normalized(); var y := z.cross(dir).normalized()
	_mm.set_instance_transform(i, Transform3D(Basis(dir * len_, y * wide, z), p))

func _process(dt: float) -> void:
	_ttl -= dt
	if _ttl <= 0.0 or not is_instance_valid(_p) or _p.health.dead: visible = false; set_process(false); _kind = ""; _full = false; return
	_draw(dt)
