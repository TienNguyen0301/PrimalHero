class_name SideRail
extends Control
## Cột nút dọc mép màn hình: mỗi nút một hình và tên ngắn, chấm đỏ khi có thứ để nhận. Tay nắm đứng yên trên đầu cột: bấm thì cả cột cuộn gọn lên dưới tay nắm, bấm lần nữa thì thả xuống; nhớ trạng thái.
signal pick(n: String)
const W := 124.0
const H := 128.0
const TOP := 66.0  # chỗ của tay nắm trên đầu cột
const PAD := 14.0  # chừa chỗ cho chấm đỏ nhô ra ngoài nút
var right: bool = false
var shut: bool = false
var _items: Array = []  # [tên màn, hình, chữ, số chấm đỏ]
var _clip: Control  # khung cắt: các nút trượt lên khuất sau mép trên
var _col: Control
var _k: float = 1.0  # 1 mở hết, 0 gọn hết
var _grip: Button
var _tw: Tween

func box() -> Rect2: return Rect2(position, Vector2(W, (TOP + _items.size() * (H + 10.0) * _k) if not _items.is_empty() else 0.0))  # vùng cột đang chiếm trên màn
func _key() -> String: return "rail_r" if right else "rail_l"
func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; size = Vector2(W, 0); shut = bool(Progress.s.settings.get(_key(), false)); _k = 0.0 if shut else 1.0; _clip = Control.new(); _clip.clip_contents = true; _clip.mouse_filter = MOUSE_FILTER_IGNORE; _clip.position = Vector2(-PAD, TOP - PAD); add_child(_clip); _col = Control.new(); _col.mouse_filter = MOUSE_FILTER_IGNORE; _clip.add_child(_col)
	_grip = UiKit.icon_button("", _flip, 60); _grip.name = "grip"; add_child(_grip); _grip.draw.connect(_draw_grip); _lay()

func show_items(l: Array) -> void:  # đổi thì mới dựng lại
	if l == _items: return
	_items = l; _grip.visible = not l.is_empty()
	for c in _col.get_children(): _col.remove_child(c); c.queue_free()
	for i in l.size():
		var q: Array = l[i]; var b := Button.new(); b.name = "rail_" + q[0]; b.focus_mode = FOCUS_NONE; b.position = Vector2(0, i * (H + 10)); b.size = Vector2(W, H); _col.add_child(b)
		for k: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, UiKit.box(Color(0.045, 0.08, 0.065, 0.74) if k != "pressed" else Color("#3b4a2a"), 26, 0))
		b.pressed.connect(func() -> void: Audio.sfx("ui_bam", 0.7); pick.emit(q[0]))
		var im := UiKit.icon(q[1], 88); im.position = Vector2((W - 88) * 0.5, 4); im.size = Vector2(88, 88); b.add_child(im); var t := UiKit.outlined(UiKit.one(q[2], 27, W - 20, UiKit.CREAM, UiKit.bold), 9); t.position = Vector2(0, 88); t.size = Vector2(W, 36); b.add_child(t)  # chu-thiet-yeu (nhãn nút)
		if int(q[3]) > 0:
			var d := UiKit.label(str(mini(int(q[3]), 9)), 26, Color.WHITE, UiKit.bold, true); d.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; d.add_theme_stylebox_override("normal", UiKit.box(UiKit.RED, 23, 4, UiKit.CREAM, 0)); d.position = Vector2(W - 40, -8); d.size = Vector2(46, 46); b.add_child(d)
	_lay()

func _lay(slide: bool = false) -> void:
	var to := 0.0 if shut else 1.0
	for b: Button in _col.get_children(): b.disabled = shut; b.mouse_filter = MOUSE_FILTER_IGNORE if shut else MOUSE_FILTER_STOP
	if _tw: _tw.kill()
	if slide: _tw = create_tween(); _tw.tween_method(_roll, _k, to, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	else: _roll(to)

func _roll(k: float) -> void:
	_k = k; var h := _items.size() * (H + 10.0); _clip.visible = k > 0.01; _clip.size = Vector2(W + PAD * 2, PAD + h * k); _col.position = Vector2(PAD, PAD - h * (1.0 - k)); _col.modulate.a = clampf(k * 1.6, 0.0, 1.0)
	_grip.custom_minimum_size = Vector2(92, 56); _grip.size = Vector2(92, 56); _grip.position = Vector2((W - 92.0) * 0.5, 0); _grip.queue_redraw()

func _flip() -> void: shut = not shut; Progress.s.settings[_key()] = shut; Progress.save(); _lay(true)

func _draw_grip() -> void:
	var s := _grip.size; _grip.draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.74), 22, 0), Rect2(Vector2.ZERO, s)); var c := s * 0.5; var d := 1.0 if shut else -1.0  # gọn thì mũi tên chỉ xuống, mở thì chỉ lên
	_grip.draw_polyline(PackedVector2Array([c + Vector2(-16, -8 * d), c + Vector2(0, 8 * d), c + Vector2(16, -8 * d)]), UiKit.AMBER, 7, true)
	if shut and _items.any(func(q: Array) -> bool: return int(q[3]) > 0): var p := Vector2(s.x - 8, 8); _grip.draw_circle(p, 15, UiKit.CREAM); _grip.draw_circle(p, 11, UiKit.RED)
