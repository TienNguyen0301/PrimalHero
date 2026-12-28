class_name TasksScreen
extends Screen
## Thẻ Nhiệm vụ ngày và thẻ sự kiện Bảy đêm giữ làng, mở từ cột nút bên trái.
var view: String = "quest"  # quest, event

func build() -> void:
	if view == "quest": _quests()
	else: _nights()

func _ok(g: Dictionary) -> void:
	Audio.sfx("jingle_mo_khoa" if not g.is_empty() else "ui_khong_duoc", 0.7)
	if not g.is_empty(): Audio.buzz(20)
	rebuild()

static func gives(g: Dictionary, s: float = 52.0) -> HBoxContainer:  # hình tiền kèm số
	var r := UiKit.row(6); r.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	for k: String in g: r.add_child(UiKit.icon(Data.RES_ICON[k], s)); r.add_child(UiKit.label(str(int(g[k])), 34, UiKit.AMBER, UiKit.bold))
	return r

func _quests() -> void:
	frame("Nhiệm vụ ngày %d" % Tribe.day(), "quest", false, "none"); pop_x(close); body.add_theme_constant_override("separation", 14); var l := Tasks.list(); var ok := l.filter(func(q: Dictionary) -> bool: return Tasks.done(q)).size()
	for q: Dictionary in l: _line(q.id, q.icon, Tasks.text(q), Tasks.have(q), Tasks.goal(q), q.give)
	_line("all", "chest", "Xong cả ba việc", ok, l.size(), Data.shop.tasks_all)

func _line(id: String, ic: String, t: String, n: int, m: int, g: Dictionary) -> void:
	var got := Tasks.got(id); var full := n >= m; var c := card(full and not got, 20); body.add_child(c); var r := UiKit.row(20); r.custom_minimum_size.y = 124; c.add_child(r); r.add_child(UiKit.icon(ic, 100))
	var v := UiKit.col(12); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(v); v.add_child(UiKit.one(t, 36, 420, UiKit.CREAM, UiKit.bold, false))
	var b := Control.new(); b.custom_minimum_size.y = 36; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(b)
	b.draw.connect(func() -> void:
		b.draw_style_box(UiKit.box(UiKit.INK, 18), Rect2(Vector2.ZERO, b.size))
		if n > 0: b.draw_style_box(UiKit.box(Color("#62b22f") if full else Color("#e3a02c"), 14), Rect2(4, 4, maxf(28.0, (b.size.x - 8) * n / m), 28))
		b.draw_string_outline(UiKit.bold, Vector2(0, 28), "%d / %d" % [n, m], HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 27, 8, UiKit.INK); b.draw_string(UiKit.bold, Vector2(0, 28), "%d / %d" % [n, m], HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 27, UiKit.CREAM))
	if got: r.add_child(UiKit.icon("check", 84)); c.modulate = Color(1, 1, 1, 0.55); return
	r.add_child(gives(g))
	if full: var y := UiKit.button("Nhận", func() -> void: _ok(Tasks.take(id)), UiKit.AMBER); y.name = "take_" + id; y.custom_minimum_size = Vector2(212, 116); y.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(y)

func _nights() -> void:
	frame("Bảy đêm giữ làng", "camp", false, "none"); pop_x(close); body.add_child(UiKit.label("Giữ được một đêm thì mở một ô · %d / 7" % Tasks.nights(), 33, UiKit.SOFT, UiKit.bold, true))
	var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 14); body.add_child(g)
	for i in 6: g.add_child(_night(i, 236))
	body.add_child(_night(6, 230))

func _night(i: int, h: float) -> Button:
	var q: Dictionary = Data.shop.seven[i]; var got := Tasks.night_got(i); var can := Tasks.night_ready(i); var b := UiKit.card_button(can, func() -> void: _ok(Tasks.night_take(i)), h); b.name = "night_%d" % i; b.disabled = got; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := UiKit.col(4); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(v); v.add_child(UiKit.label("Đêm %d" % (i + 1), 30, UiKit.AMBER if can else UiKit.SOFT, UiKit.bold, true)); var r := UiKit.row(14); r.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(r)
	if q.has("chest"): r.add_child(UiKit.icon(Data.shop.chests[q.chest].icon, 124)); r.add_child(UiKit.label("%s\n%d trang bị" % [Data.shop.chests[q.chest].name, int(Data.shop.chests[q.chest].n)], 34, UiKit.CREAM, UiKit.bold))
	else:
		for k: String in q: var c := UiKit.col(0); r.add_child(c); c.add_child(UiKit.icon(Data.RES_ICON[k], 92 if q.size() == 1 else 78)); c.add_child(UiKit.label(str(int(q[k])), 34, UiKit.CREAM, UiKit.bold, true))
	v.add_child(UiKit.label("Chạm để nhận" if can else ("Đã nhận" if got else " "), 26, UiKit.CREAM, UiKit.bold, true))
	if not can and not got: block(b, "Giữ làng qua đêm %d thì nhận được" % (i + 1))
	if got: v.modulate = Color(1, 1, 1, 0.4); var m := UiKit.icon("check", 64); m.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); m.offset_left = -72; m.offset_right = -8; m.offset_top = 8; m.offset_bottom = 72; b.add_child(m)
	return b
