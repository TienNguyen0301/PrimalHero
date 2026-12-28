extends Node
## Game chơi màn hình dọc. Điện thoại và máy tính bảng dọc: vẽ đầy màn hình.
## Cửa sổ rộng (máy tính, điện thoại xoay ngang): giữ khung dọc 9:16 ở giữa, hai bên là viền đen.
const WIDE: float = 0.8  # rộng / cao; máy tính bảng 3:4 vẫn là 0,75

static func aspect_for(win: Vector2) -> Window.ContentScaleAspect:
	return Window.CONTENT_SCALE_ASPECT_KEEP if win.x > win.y * WIDE else Window.CONTENT_SCALE_ASPECT_EXPAND

func _ready() -> void:
	# hoãn tới cuối khung hình: đổi ngay trong size_changed thì Godot ghi đè lại bằng kích thước cũ
	get_window().size_changed.connect(_fit, CONNECT_DEFERRED); _fit()

func _fit() -> void:
	var w := get_window(); var a := aspect_for(Vector2(w.size))
	if w.content_scale_aspect != a:
		w.content_scale_aspect = a
