class_name Struct
extends Node3D
## Thứ quái đêm có thể đánh: Lều trưởng, một đoạn rào, chòi. Nhiều đoạn rào dùng chung một Health.
var health: Health
var id: String = ""
var radius: float = 0.5
var half_w: float = 0.0  # rào là một đoạn thẳng dài 2 × half_w theo trục X của nó
var body: Node3D
var _shake: float = 0.0
var _base: Vector3

func setup(i: String, h: Health, r: float, w: float = 0.0) -> void:
	id = i; health = h; radius = r; half_w = w
	h.damaged.connect(func(_n: int, _c: bool, _k: String) -> void: _shake = 0.25)

func closest(p: Vector3) -> Vector3:  # điểm trên mép công trình gần p nhất
	var c := global_position
	if half_w > 0.0:
		var x := global_transform.basis.x.normalized(); c += x * clampf((p - c).dot(x), -half_w, half_w)
	var o := p - c; o.y = 0
	return p if o.length() <= radius else c + o.normalized() * radius

func _process(dt: float) -> void:
	if body == null or _shake <= 0.0:
		return
	if _base == Vector3.ZERO:
		_base = body.position
	_shake -= dt; body.position = _base + (Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)) * 0.06 if _shake > 0.0 else Vector3.ZERO)
