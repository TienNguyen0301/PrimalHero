class_name Telegraph
extends MeshInstance3D
## Vùng cảnh báo đòn đánh trên mặt đất, dùng lại từ pool.
var active: bool = false
var owner_id: int = 0
var _t: float = 0.0
var _dur: float = 1.0
var _m: ShaderMaterial
var _chop: float = 0.0  # B4x juice: chớp ngà đúng lúc đòn đánh xuống

func _ready() -> void:
	var pm := PlaneMesh.new(); pm.size = Vector2(2, 2); mesh = pm
	_m = ShaderMaterial.new(); _m.shader = preload("res://assets/shaders/telegraph.gdshader"); _m.render_priority = 1
	material_override = _m; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; visible = false

func _start(p: Vector3, dir: Vector3, shape: int, size: Vector2, dur: float, half: float) -> void:
	(mesh as PlaneMesh).size = Vector2(half * 2, half * 2)
	global_position = Vector3(p.x, 0.06, p.z); rotation.y = atan2(dir.x, dir.z); _t = 0.0; _dur = dur; active = true; visible = true; _chop = 0.0; _m.set_shader_parameter("chop", 0.0); _m.set_shader_parameter("run", 1.0 if Juice.on() else 0.0)
	_m.set_shader_parameter("shape", shape); _m.set_shader_parameter("size", size); _m.set_shader_parameter("prog", 0.0)
	if FxStrike.on(): _m.set_shader_parameter("mem", 1.0); _m.set_shader_parameter("nhieu", FxFine._noise()); _m.set_shader_parameter("ke", FxMark.ke())

func circle(p: Vector3, r: float, dur: float) -> void: _start(p, Vector3.BACK, 0, Vector2(r, r), dur, r)
func fan(p: Vector3, d: Vector3, r: float, deg: float, dur: float) -> void:
	_start(p, d, 1, Vector2(r, r), dur, r); _m.set_shader_parameter("half_ang", deg_to_rad(deg * 0.5))
func line(p: Vector3, d: Vector3, l: float, w: float, dur: float) -> void: _start(p, d, 2, Vector2(w, l), dur, l)
func ring(p: Vector3, a: float, b: float, dur: float) -> void:
	_start(p, Vector3.BACK, 3, Vector2(b, b), dur, b); _m.set_shader_parameter("inner", a)

## Điểm này có nằm trong vùng sắp trúng đòn không (nới 0,35 m theo thân hero).
func covers(p: Vector3) -> bool:
	var q := p - global_position; q.y = 0; var f := Vector3(sin(rotation.y), 0, cos(rotation.y)); var z: Vector2 = _m.get_shader_parameter("size"); var l := q.length()
	match int(_m.get_shader_parameter("shape")):
		1: return l < z.x + 0.35 and q.normalized().angle_to(f) < float(_m.get_shader_parameter("half_ang")) + 0.2
		2: return q.dot(f) > -0.4 and q.dot(f) < z.y + 0.4 and (q - f * q.dot(f)).length() < z.x * 0.5 + 0.35
		3: return l < z.x + 0.35 and l > float(_m.get_shader_parameter("inner")) - 0.35
	return l < z.x + 0.35

func _process(dt: float) -> void:
	if not active:
		_t += dt
		if _chop > 0.0:
			_chop -= dt
			if _chop <= 0.0: visible = false
		return
	_t += dt; _m.set_shader_parameter("prog", clampf(_t / _dur, 0.0, 1.0))
	if _t >= _dur:
		stop(); _t = _dur
		if Juice.on(): _chop = 0.08; visible = true; _m.set_shader_parameter("chop", 1.0)

func stop() -> void:
	active = false; visible = false; _chop = 0.0; _t = INF

## Con quái đang gồng thì khựng: vùng báo đứng lại cùng nó, khỏi tắt trước khi đòn ra. Vừa tắt trong 0,1 giây (khựng đúng khung cuối) thì sáng lại.
func hold(dt: float) -> void:
	if active: _t = maxf(0.0, _t - dt)
	elif _t < _dur + 0.1: active = true; visible = true; _chop = 0.0; _m.set_shader_parameter("chop", 0.0); _t = _dur - dt
