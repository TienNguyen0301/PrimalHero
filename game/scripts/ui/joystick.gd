class_name Joystick
extends Control
## Joystick ảo động: chạm đâu hiện đó, thả tay là dừng. Chơi được bằng một ngón ở bất cứ chỗ nào trên màn.
var value: Vector2 = Vector2.ZERO
var finger: int = -1
var hint: bool = true:  # có vẽ joystick mờ lúc chưa chạm không
	set(v):
		if v != hint:
			hint = v; queue_redraw()
var lift: float = 0.0  # nhấc chỗ vẽ mờ lên khi đáy màn có thanh điều hướng
var _o: Vector2
var _k: Vector2
const R := 110.0
const FULL := 60.0  # kéo chừng này px canvas là chạy hết tốc, không phải vươn ngón xa

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; resized.connect(queue_redraw)

func press(i: int, p: Vector2) -> void:
	finger = i; _o = p; _k = p; value = Vector2.ZERO; queue_redraw()

func drag(p: Vector2) -> void:
	var d := p - _o
	if d.length() > R:  # gốc trôi theo ngón để đổi hướng nhanh
		_o = p - d.normalized() * R
	_k = p; d = p - _o; value = Vector2.ZERO if d.length() < 10.0 else (d / FULL).limit_length(1.0); queue_redraw()

func release() -> void:
	finger = -1; value = Vector2.ZERO; queue_redraw()

func _draw() -> void:
	if finger < 0 and not hint:
		return
	var on := finger >= 0; var c := _o if on else Vector2(196, size.y - 231 - lift - UiKit.safe(self).w); var k := _k if on else c; var a := Color(1, 1, 1, 1.0 if on else 0.6)
	draw_texture_rect(Data.tex("kit/joy_base"), Rect2(c - Vector2(170, 170), Vector2(340, 340)), false, a); draw_texture_rect(Data.tex("kit/joy_knob"), Rect2(k - Vector2(75, 75), Vector2(150, 150)), false, a)
