class_name SettingsScreen
extends Screen
## Cài đặt (ở Lưng Rùa là tab trong thẻ mở từ chân dung): âm lượng, rung, chất lượng hình, ngôn ngữ (hiện chỉ có tiếng Việt), chơi lại từ đầu. Mở là trận đứng yên như mọi màn khác.
signal quality_changed
signal quit_to_title
var in_game: bool = true
const LANGS := [["vi", "Tiếng Việt"]]
var _menu: Control

func build() -> void:
	wallet = false
	if Progress.mode == "rua" and in_game: frame_duo("settings")  # tab thứ hai của thẻ người chơi
	else: frame("Cài đặt", "gear", true, "" if in_game else "none")
	body.add_theme_constant_override("separation", 11)
	_slider("Nhạc nền", "music", "music"); _slider("Âm thanh", "sfx", "sound")
	var on: bool = Progress.s.settings.vibrate; _opt("vibrate", "Rung", "Bật" if on else "Tắt", UiKit.MOSS if on else UiKit.RED, func() -> void: Progress.s.settings.vibrate = not Progress.s.settings.vibrate; Audio.buzz(30); rebuild())
	var qr := _line("star", "Chất lượng hình"); var qn := UiKit.row(12); qr.add_child(qn)
	for k: Array in [[1, "Vừa"], [2, "Cao"]]:
		var sel: bool = int(Progress.s.settings.quality) == k[0]; var b := UiKit.button(k[1], func() -> void: _quality(k[0]), UiKit.MOSS); b.custom_minimum_size.x = 220; qn.add_child(b)
		if not sel: UiKit._btn(b, "btn_grey"); b.add_theme_color_override("font_color", UiKit.SOFT)
	var cur := LANGS[0]
	for k: Array in LANGS:
		if k[0] == Progress.s.settings.lang: cur = k
	var dd := UiKit.button(cur[1], func() -> void: pass, UiKit.MOSS); dd.name = "Lang"; dd.custom_minimum_size = Vector2(452, 108); dd.alignment = HORIZONTAL_ALIGNMENT_LEFT
	for k: String in ["normal", "hover", "pressed"]: var sb := UiKit.box(UiKit.INK, 24, 0, UiKit.CREAM, 16); sb.content_margin_left = 34; dd.add_theme_stylebox_override(k, sb)
	dd.draw.connect(func() -> void: var c := Vector2(dd.size.x - 52, dd.size.y * 0.5); var d := -1.0 if is_instance_valid(_menu) else 1.0; dd.draw_colored_polygon(PackedVector2Array([c + Vector2(-19, -11 * d), c + Vector2(19, -11 * d), c + Vector2(0, 14 * d)]), UiKit.AMBER))
	dd.pressed.connect(_langs.bind(dd)); _line("globe", "Ngôn ngữ").add_child(dd)
	if in_game: body.add_child(UiKit.button("Chơi lại từ đầu", _ask, UiKit.RED) if Progress.mode == "rua" else UiKit.button("Thoát về màn đầu", func() -> void: Progress.save(); quit_to_title.emit(), UiKit.MOSS, "exit"))

func _quality(q: int) -> void:
	if int(Progress.s.settings.quality) == q: return
	Progress.s.settings.quality = q; quality_changed.emit(); rebuild()

func _langs(dd: Button) -> void:  # danh sách xổ ngay dưới ô, chạm ra ngoài thì đóng
	_menu = Control.new(); _menu.name = "LangMenu"; _menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(_menu); dd.queue_redraw()
	var shut := func() -> void: _menu.queue_free(); _menu = null; dd.queue_redraw()
	_menu.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed: shut.call())
	var r := dd.get_global_rect(); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(UiKit.INK, 24, 3, UiKit.AMBER.darkened(0.35), 12)); p.position = r.position - global_position + Vector2(0, r.size.y + 8); p.custom_minimum_size.x = r.size.x; _menu.add_child(p)
	var v := UiKit.col(8); p.add_child(v)
	for k: Array in LANGS:
		var on: bool = k[0] == Progress.s.settings.lang or LANGS.size() == 1; var b := UiKit.button(k[1], func() -> void: Progress.s.settings.lang = k[0]; shut.call(); dd.text = k[1], UiKit.MOSS); b.name = "lang_" + k[0]; b.custom_minimum_size.y = 104; b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		for q: String in ["normal", "hover", "pressed"]: var sb := UiKit.box(Color("#3b4a2a") if on else UiKit.PLATE, 18, 0, UiKit.CREAM, 14); sb.content_margin_left = 22; b.add_theme_stylebox_override(q, sb)
		v.add_child(b)
		if on: var c := UiKit.icon("check", 56); c.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT); c.position += Vector2(-76, -28); b.add_child(c)

func _ask() -> void:  # xóa làng phải hỏi lại một lần
	var s := ConfirmScreen.new(); s.text = "Chơi lại sẽ xóa ngôi làng hiện tại trên máy này (ngày %d, cấp %d)." % [Tribe.day(), int(Progress.s.level)]
	s.on_yes = func() -> void: Progress.new_game(); get_tree().paused = false; WaitScreen.open(get_tree(), "res://scenes/world/rua.tscn")
	add_child(s)

func _line(ic: String, t: String) -> HBoxContainer:
	var p := card(false, 14); var r := UiKit.row(20); p.add_child(r); r.add_child(UiKit.icon(ic, 84)); r.add_child(UiKit.label(t, 38)); r.add_child(UiKit.gap()); body.add_child(p); return r

func _opt(ic: String, t: String, v: String, c: Color, cb: Callable) -> void:
	var b := UiKit.button(v, cb, c); b.custom_minimum_size.x = 260; _line(ic, t).add_child(b)

func _slider(t: String, k: String, ic: String) -> void:
	var p := card(false, 14); var r := UiKit.row(20); p.add_child(r); r.add_child(UiKit.icon(ic, 84)); var l := UiKit.label(t, 38); l.custom_minimum_size.x = 210; r.add_child(l)
	var s := HSlider.new(); s.min_value = 0; s.max_value = 1; s.step = 0.05; s.value = float(Progress.s.settings[k]); s.custom_minimum_size = Vector2(0, UiKit.TOUCH); s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.value_changed.connect(func(x: float) -> void: Progress.s.settings[k] = x; Audio.refresh()); r.add_child(s); body.add_child(p)

func close() -> void:
	Progress.save(); super()
