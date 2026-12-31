class_name Coach
extends Control
## Dạy chơi từng bước, mỗi lúc một câu: kéo để chạy → lại gần quái → né vùng đỏ.
var world: World
var _step: int = -1  # 0 chạy, 1 đánh, 2 xong phần đầu
var _run: float = 0.0
var _last: Vector3
var _t0: int = 0
var _box: PanelContainer
var _lab: Label
var _say: String = ""
var _hold: float = 0.0
var _tele: bool = false
var _hp0: int = 0
var _tries: int = 0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE; draw.connect(_hand)
	_box = PanelContainer.new(); _box.add_theme_stylebox_override("panel", UiKit.box(Color(0.07, 0.11, 0.095, 0.88), 34, 4, UiKit.AMBER, 24)); _box.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_box)
	_lab = UiKit.label("", 48, UiKit.CREAM, UiKit.bold, true); _box.add_child(_lab); _box.visible = false
	_step = int(Progress.s.tutorial); _t0 = Time.get_ticks_msec()


func say(t: String, hold: float = 0.0) -> void:
	if t != "":
		_hold = hold
	if t == _say:
		return
	_say = t; _lab.text = NoRead.t(t); _box.visible = _lab.text != ""
	var long := _lab.get_theme_font("font").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x > size.x - 130  # câu dài thì xuống dòng, không tràn mép
	_lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if long else TextServer.AUTOWRAP_OFF; _lab.custom_minimum_size.x = size.x - 130 if long else 0.0; _box.reset_size(); _place.call_deferred()

func _place() -> void: _box.position = Vector2((size.x - _box.size.x) * 0.5, size.y * 0.62)

func _done(id: String, next: int) -> void:
	Services.track("tutorial_step", {"step_id": id, "duration": (Time.get_ticks_msec() - _t0) / 1000.0, "result": "done"}); _t0 = Time.get_ticks_msec(); _step = next; Progress.s.tutorial = next

func _process(dt: float) -> void:
	visible = not get_tree().paused
	if not visible or world.player == null:
		return
	var p := world.player.global_position; var d := p.distance_to(_last) if _last != Vector3.ZERO else 0.0; _last = p
	_run += d if d < 1.0 else 0.0
	_hold = maxf(0.0, _hold - dt)
	if _dodge(p):
		return
	if _hold > 0.0:
		return
	match _step:
		0:
			say("Giữ và kéo ngón tay để chạy")
			if _run > 2.0:
				_done("move", 1)
		1:
			say("Đi theo mũi tên, lại gần là hero tự đánh")
			if int(Progress.s.stats.kills) > 0:
				_done("fight", 2); say("Giỏi lắm! Đồ rơi tự bay về hero", 2.6)
		_: say("")
	queue_redraw()

## Dạy né: vùng đỏ sắp trúng hero thì nhắc chạy ra. Né được một lần, hoặc đã thử 3 lần, là thôi.
func _dodge(p: Vector3) -> bool:
	if Progress.s.claimed.has("tip:dodge"):
		return false
	var hit := world._tele.any(func(t: Telegraph) -> bool: return t.active and t.covers(p))
	var any := world._tele.any(func(t: Telegraph) -> bool: return t.active)
	if hit and not _tele:
		_tele = true; _hp0 = world.player.health.hp; _tries += 1
	if _tele and any:
		say("Vùng đỏ sắp trúng đòn. Chạy ra ngoài!", 0.1)
		return true
	if _tele:  # đòn vừa xong
		_tele = false
		var ok := world.player.health.hp >= _hp0
		if ok or _tries >= 3:
			Progress.s.claimed["tip:dodge"] = true; _done("dodge", _step)
		if ok:
			say("Né đẹp!", 1.4)
	return false

func _lift() -> float: return 0.0
func _hand() -> void:  # bàn tay kéo mẫu ngay chỗ joystick, lặp tới khi người chơi tự chạy
	if _step != 0:
		return
	var c := Vector2(size.x * 0.5, size.y - 420 - _lift()); var t := fmod(Time.get_ticks_msec() / 1500.0, 1.0); var k := smoothstep(0.15, 0.7, t); var a := 1.0 - smoothstep(0.85, 1.0, t); var o := Vector2(0, -130) * k
	draw_texture_rect(Data.tex("kit/joy_base"), Rect2(c - Vector2(150, 150), Vector2(300, 300)), false, Color(1, 1, 1, 0.9)); draw_texture_rect(Data.tex("kit/joy_knob"), Rect2(c + o * 0.75 - Vector2(66, 66), Vector2(132, 132)), false, Color(1, 1, 1, a))
	draw_texture_rect(Data.tex("kit/hand"), Rect2(c + o * 0.75 + Vector2(-80, -10), Vector2(180, 210)), false, Color(1, 1, 1, a))
