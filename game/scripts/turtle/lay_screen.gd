class_name LayScreen
extends Screen
## Đổi chỗ nhà: nhìn lưng cự thú từ trên xuống, chạm nhà này rồi chạm nhà kia (hoặc kéo thả) là đổi. Sáng đầu trên lưng con mới miễn phí, về sau tốn Vỏ Sò.
const H := 1040.0
var on_done: Callable
var can: Callable  # còn được dọn không (buổi sáng); trống = được
var _pad: Control
var _was: Dictionary = {}
var _pick: String = ""
var _drag_at: Vector2 = Vector2.INF
var _b: String = ""

func build() -> void:
	if _b == "": _b = Beast.id(); _was = Beast.lay(_b).duplicate()
	var free := Beast.free_lay(); frame("Sắp chỗ nhà", "village", false, "none"); body.add_child(UiKit.wrap(UiKit.label("Chạm hai nhà để đổi chỗ, hoặc kéo nhà này thả lên nhà kia.", 34, UiKit.SOFT, null, true)))
	_pad = Control.new(); _pad.name = "pad"; _pad.custom_minimum_size = Vector2(0, H); _pad.mouse_filter = Control.MOUSE_FILTER_STOP; _pad.draw.connect(_paint); _pad.gui_input.connect(_input_pad); body.add_child(_pad)
	var r := UiKit.row(16); body.add_child(r); var n := changed(); var cost := {"gold": Beast.LAY_COST}
	var a := UiKit.button("Để như cũ" if not n else "Bỏ, về chỗ cũ", _cancel); var ok := UiKit.button("Xong" if free or not n else "Đổi: %d Vỏ Sò" % Beast.LAY_COST, _ok, UiKit.AMBER); ok.name = "ok"; ok = short(ok, cost) if n and not free else ok
	for q: Button in [a, ok]: q.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(q)
	body.add_child(UiKit.wrap(UiKit.label("Sáng nay đổi miễn phí. Từ mai mỗi lần đổi tốn %d Vỏ Sò." % Beast.LAY_COST if free else "Đổi bao nhiêu nhà trong một lần cũng chỉ tốn %d Vỏ Sò." % Beast.LAY_COST, 30, UiKit.AMBER, null, true)))

func changed() -> bool:
	var now := Beast.lay(_b)
	for q: String in ids():
		if now.get(q, q) != _was.get(q, q): return true
	return false
func ids() -> Array: return (Beast.of(_b).plots as Dictionary).keys().filter(func(k: String) -> bool: return k != "fence")
func _k() -> float: var d := Beast.of(_b); return minf((H - 40.0) / (float(d.rim[1]) * 2.0), (_pad.size.x - 40.0) / (float(d.rim[0]) * 2.0))
func spot(p: Array) -> Vector2: return Vector2(_pad.size.x * 0.5 + float(p[0]) * _k(), H * 0.5 + float(p[1]) * _k())
func _side() -> float: return clampf(_k() * 2.75, 84.0, 128.0)

func _paint() -> void:
	var d := Beast.of(_b); var k := _k(); var o := PackedVector2Array(); var s := _side()
	for q in Beast.ring(d, 72): o.append(Vector2(_pad.size.x * 0.5, H * 0.5) + q * k)
	_pad.draw_colored_polygon(o, Color("#3b4a35")); o.append(o[0]); _pad.draw_polyline(o, Color("#8a7a55"), 8.0, true)
	for g: String in d.gates: _pad.draw_line(spot(d.gates[g]), spot(d.tent), Color(0.72, 0.60, 0.40, 0.45), 26.0)
	var t := spot(d.tent); _pad.draw_circle(t, s * 0.52, Color("#6b5637")); _icon("flag", t, s * 0.72); _name("Lều", t, s); _name("Đầu", Vector2(_pad.size.x * 0.5, 0.0), 30.0); _name("Đuôi", Vector2(_pad.size.x * 0.5, H - 62.0), 30.0)
	for id: String in ids():
		var p := spot(Beast.seat(_b, id)); var on := id == _pick; var own := Tribe.lv(id) > 0
		if on and _drag_at != Vector2.INF: p = _drag_at
		_pad.draw_style_box(UiKit.box(Color("#e3a02c") if on else (Color("#24352c") if own else Color(0.10, 0.14, 0.12, 0.75)), 24, 4, UiKit.CREAM if on else Color("#5c6d55")), Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s))); _icon(Tribe.bld(id).icon, p - Vector2(0, s * 0.08), s * 0.62, 1.0 if own else 0.45); _name(Tribe.bld(id).name, p, s)
func _icon(n: String, p: Vector2, s: float, a: float = 1.0) -> void: _pad.draw_texture_rect(Data.icon(n), Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, a))
func _name(t: String, p: Vector2, s: float) -> void:
	var q := p + Vector2(-90, s * 0.5 - 6); _pad.draw_string_outline(UiKit.bold, q, t, HORIZONTAL_ALIGNMENT_CENTER, 180, 24, 8, Color("#121a16")); _pad.draw_string(UiKit.bold, q, t, HORIZONTAL_ALIGNMENT_CENTER, 180, 24, UiKit.CREAM)

func at(p: Vector2) -> String:
	for id: String in ids():
		var c := spot(Beast.seat(_b, id)); var s := _side() * 0.5
		if absf(p.x - c.x) <= s and absf(p.y - c.y) <= s: return id
	return ""
func _input_pad(e: InputEvent) -> void:
	if e is InputEventMouseMotion and e.button_mask & MOUSE_BUTTON_MASK_LEFT and _pick != "": _drag_at = e.position; _pad.queue_redraw()
	if not e is InputEventMouseButton or e.button_index != MOUSE_BUTTON_LEFT: return
	var id := at(e.position)
	if e.pressed:
		if _pick != "" and id != "" and id != _pick: trade(_pick, id)
		elif id == _pick: _pick = ""
		else: _pick = id; Audio.sfx("ui_bam", 0.6)
	elif _drag_at != Vector2.INF:
		var a := _pick; _drag_at = Vector2.INF
		if a != "" and id != "" and id != a: trade(a, id)
		elif id != a: _pick = ""
	_pad.queue_redraw()
func _allowed() -> bool: return not can.is_valid() or bool(can.call())
func trade(a: String, b: String) -> void:
	if not _allowed(): return
	Beast.swap(_b, a, b); _pick = ""; _drag_at = Vector2.INF; Audio.sfx("len_do", 0.8); rebuild()
func _cancel() -> void:
	var all: Dictionary = Tribe.d().get("lay", {}); all[_b] = _was.duplicate(); Tribe.d()["lay"] = all
	if changed(): rebuild()
	else: close()
func _ok() -> void:
	if changed() and not _allowed(): _cancel(); return  # hết buổi sáng: trả về chỗ cũ, không thu phí
	if changed():
		if not Beast.free_lay() and not Progress.pay({"gold": Beast.LAY_COST}): return
		_was = Beast.lay(_b).duplicate(); on_done.call(); Audio.sfx("xay_xong")
	close()
func close() -> void:  # đóng bằng dấu X thì coi như không đổi
	if _b != "": var all: Dictionary = Tribe.d().get("lay", {}); all[_b] = _was.duplicate(); Tribe.d()["lay"] = all
	super()
