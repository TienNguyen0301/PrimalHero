class_name FxReady
extends Node3D
## Thế đang tích, hai món khác hẳn nhau. Ná (đang chạy): vệt gió dài và mũi mác >>> đuổi sau lưng, đứng lại là tắt.
## Lao (đứng): vòng dưới chân đầy dần như đồng hồ, mũi lao sáng dần, người ngả ra lấy đà; chạy giữa chừng thì vòng vỡ vụn.
## Combat gọi mỗi khung hình nên ở đây không cấp phát gì: mười sáu vệt, một vòng, một đốm sáng dựng sẵn, chỉ đổi vị trí.
const N := 16
const RING_R := 1.45
const BREAK_AT := 0.2  # tích quá mức này mà bỏ chạy thì thấy vòng vỡ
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
var broke: int = 0      # số lần vòng vỡ, test đọc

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
	if kind != "still": _pose(0.0)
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
	var base := _p.seen(); var full := _k >= 0.999; var still := _kind == "still"; var accent := FxLayer.JADE if still else FxLayer.AMBER
	at = _tip()
	_glow.global_position = at; var beat := 1.0 + (0.14 * sin(_t * 14.0) if full else 0.0)
	_glow.scale = Vector3.ONE * (0.10 + (0.34 if still else 0.24) * _k * _k + (0.05 if full else 0.0)) * beat
	_gm.set_shader_parameter("a", accent if _k > 0.45 else FxLayer.DUST); _gm.set_shader_parameter("seed", _t * (1.5 if full else 0.6))
	var cam := get_viewport().get_camera_3d(); var eye := cam.global_position if cam else base + Vector3(0, 10, 6)
	_pose(_k if still else 0.0)
	_pad.visible = still
	if still:
		_pad.global_position = Vector3(base.x, 0.045, base.z); _pad.scale = Vector3(RING_R, 1, RING_R) * (beat if full else 1.0)
		_pm.set_shader_parameter("solid", 8.0); _pm.set_shader_parameter("a", accent); _pm.set_shader_parameter("t", _k)
		_mm.visible_instance_count = 8 if _k > 0.15 else 0
		for i in _mm.visible_instance_count:  # hạt ngọc bị hút vào mũi lao
			var u := fposmod(_t * (1.4 + _k) + i * 0.29, 1.0); var a := i * 2.39996 + _t * 1.3
			var d := Vector3(cos(a), 0.35 * sin(a * 1.7), sin(a)) * (1.0 - u) * 0.95
			_line(i, at + d, -d.normalized() if d.length() > 0.01 else Vector3.UP, 0.34 * _k + 0.08, 0.09, eye)
			var c: Color = FxLayer.IVORY if i % 3 == 0 else FxLayer.JADE; c.a = _k * minf(1.0, u * 2.0)
			_mm.set_instance_color(i, c)
	else:
		var v := _p.velocity * Vector3(1, 0, 1)
		if v.length() > 0.4: _dir = v.normalized()
		var side := _dir.cross(Vector3.UP)
		_mm.visible_instance_count = N
		for i in 10:  # vệt gió trắng dài, ngang thân: nhìn là thấy đang lướt
			var u := fposmod(_t * 2.8 + i * 0.37, 1.0); var s := (float((i * 7) % 10) / 10.0 - 0.45) * 1.7
			var p := base - _dir * (0.45 + u * (1.1 + 1.0 * _k)) + side * s + Vector3.UP * (0.20 + 0.45 * float(i % 3))
			_line(i, p, _dir, (0.7 + 1.0 * _k) * (1.0 - u * 0.5), 0.11 * (1.0 - u * 0.4), eye)
			var c: Color = FxLayer.IVORY if i % 3 else FxLayer.AMBER; c.a = (0.45 + 0.5 * _k) * (1.0 - u)
			_mm.set_instance_color(i, c)
		for i in 3:  # ba mũi mác hổ phách nối đuôi nhau sau gót: nhịp nhanh lên theo đà
			var u := fposmod(_t * (1.6 + 1.4 * _k) + i / 3.0, 1.0); var tip := base - _dir * (0.6 + u * 1.5) + Vector3.UP * 0.12
			var c := FxLayer.AMBER; c.a = (0.35 + 0.65 * _k) * (1.0 - u)
			for j in 2:
				var arm := (-_dir + side * (1.0 if j == 0 else -1.0)).normalized()
				_line(10 + i * 2 + j, tip + arm * 0.34, arm, 0.72, 0.17, eye); _mm.set_instance_color(10 + i * 2 + j, c)
	if full and not _full:  # vừa đầy: một nhịp chớp và vòng bung ra, liếc qua là biết
		_full = true; world.vfx.flash(at, 0.75 if still else 0.55, accent, 0.14, FxLayer.IVORY)
		if still: world.vfx.ring(base, 2.1, accent, false, 0.3)  # Ná không bung vòng: vòng là dấu riêng của Lao
	elif _k < 0.8: _full = false

func _pose(k: float) -> void:  # ngả người lấy đà: thân nghiêng ra sau, tay đưa lao về (Held lo phần tay)
	if not is_instance_valid(_p): return
	_p.lean = k
	if _p._held: _p._held.charge = k

func _shatter() -> void:  # vòng vỡ thành mảnh ngọc văng ra: "mất rồi, đứng lại mới có"
	broke += 1; var g := _p.seen() * Vector3(1, 0, 1); var f := FxLayer.of(world)
	for i in 10:
		var a := TAU * i / 10.0; var d := Vector3(cos(a), 0, sin(a))
		f.chips(g + d * RING_R * 0.87 + Vector3.UP * 0.1, d, 1, 3.4, 0.30, 0.55, FxLayer.JADE)
	world.vfx.ring(g, RING_R * 1.15, Color(FxLayer.JADE, 0.7), false, 0.22)

func _line(i: int, p: Vector3, dir: Vector3, len_: float, wide: float, eye: Vector3) -> void:
	var z := (eye - p).normalized(); var y := z.cross(dir).normalized()
	_mm.set_instance_transform(i, Transform3D(Basis(dir * len_, y * wide, z), p))

func _off() -> void:
	_pose(0.0); visible = false; set_process(false); _kind = ""; _full = false; _k = 0.0

func _process(dt: float) -> void:
	_ttl -= dt
	if not is_instance_valid(_p) or _p.health.dead: _off(); return
	var moving := (_p.velocity * Vector3(1, 0, 1)).length() > 0.4
	if _kind == "still" and moving:
		if _k > BREAK_AT: _shatter()
		_off(); return
	if _kind == "run" and not moving and _p.move_input == Vector2.ZERO and _ttl < TTL - 0.03: _off(); return  # đứng lại là tắt ngay, không chờ đà tụt hết
	if _ttl <= 0.0: _off(); return
	_draw(dt)
