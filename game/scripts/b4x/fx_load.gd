class_name FxLoad
extends Node3D
## Sỏi bay quanh người: số viên đang bay chính là số viên của phát kế. Dùng cho hai kiểu đánh của Ná và bệ trao kiểu đánh.
const MAX := 4
var n: int = 0
var big: float = 1.0
var _l: Array[Node3D] = []
var _k: Array[float] = []
var _t: float = 0.0

func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for i in MAX:
		var o := Node3D.new(); add_child(o); var m: Node3D = Data.model("weapons", "wp_pebble").instantiate(); o.add_child(m); Toon.apply(m, false, 1.3, false); o.visible = false; _l.append(o); _k.append(0.0)
func put(c: int) -> void: n = clampi(c, 0, MAX)
func _process(dt: float) -> void:
	_t += dt
	for i in MAX:
		var on := i < n; _k[i] = move_toward(_k[i], 1.0 if on else 0.0, dt * (7.0 if on else 16.0)); var o := _l[i]; o.visible = _k[i] > 0.02
		if not o.visible: continue
		var a := _t * 3.4 + TAU * i / maxf(1.0, n); var pop := 1.0 + 0.7 * sin(clampf(_k[i], 0.0, 1.0) * PI)
		o.position = Vector3(cos(a) * 0.82 * big, 1.15 + 0.12 * sin(_t * 5.0 + i * 1.6), sin(a) * 0.82 * big); o.rotation = Vector3(_t * 4.0, _t * 3.0 + i, 0); o.scale = Vector3.ONE * 0.8 * big * _k[i] * pop
