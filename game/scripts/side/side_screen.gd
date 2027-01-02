class_name SideScreen
extends Screen
## Màn của cổng đá: đi tiếp hành trình, chọn một chuyến phụ, chọn cách đánh. Ra khỏi chuyến thì chính màn này báo kết quả (r khác rỗng).
## Thẻ chuyến: nơi đã mở, và đúng một nơi sắp mở kế tiếp kèm thứ nhận được và còn thiếu gì.
var tw: TurtleWorld
var r: Dictionary = {}
const KEY := {"nap": ["exit", "Qua giếng"], "doi": ["chest", "Rương kín"]}
static func clock(t: float) -> String: return "%d:%02d" % [int(t) / 60, int(t) % 60]

func build() -> void:
	wallet = false
	if not r.is_empty(): _over(); return
	frame("Cổng Đá", "gate", false, "none")
	for id: String in shown(): _run_card(id)
	var t := UiKit.label("Cách đánh", 44, UiKit.AMBER, UiKit.title, true); body.add_child(t); _kinds()
	var b := UiKit.button("Đi tiếp hành trình", func() -> void: close(); tw.leave.call_deferred(), UiKit.MOSS, "map"); b.name = "on"; b.custom_minimum_size.y = 128; body.add_child(b)

static func shown() -> Array:
	var o: Array = []
	for id: String in Side.ids():
		o.append(id)
		if Side.wait(id) != "" and not Side.won(id): break
	return o
func _stars(id: String, v: int, fresh: int, s: float) -> HBoxContainer:
	var h := UiKit.row(22); h.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		var on := v & (1 << i) != 0; var c := UiKit.col(4); c.name = "sao%d" % i; h.add_child(c); var st := UiKit.icon("star" if on else "star_off", s); st.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; c.add_child(st); var p := UiKit.icon(String(Side.def(id).why[i][0]), s * 0.62); p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; p.modulate.a = 1.0 if on else 0.55; c.add_child(p)
		if fresh & (1 << i) != 0: st.pivot_offset = Vector2.ONE * s * 0.5; st.scale = Vector2.ONE * 0.05; var tn := st.create_tween(); tn.tween_interval(0.35 + 0.3 * i); tn.tween_callback(func() -> void: Audio.sfx("ui_mua", 0.8)); tn.tween_property(st, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return h

func _run_card(id: String) -> void:
	var w := Side.wait(id); var d := Side.def(id); var b := UiKit.card_button(w == "", func() -> void: if Side.wait(id) == "": close(); tw.side_enter.call_deferred(id) else: warn(w, find_child("vao_" + id, true, false)), 232); b.name = "vao_" + id; body.add_child(b)
	var h := UiKit.row(24); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 20; h.offset_right = -24; h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h)
	var im := TextureRect.new(); im.texture = Data.tex("art/side_" + id); im.custom_minimum_size = Vector2(232, 194); im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; im.size_flags_vertical = Control.SIZE_SHRINK_CENTER; im.mouse_filter = Control.MOUSE_FILTER_IGNORE; im.modulate = Color.WHITE if w == "" else Color(0.45, 0.48, 0.48); h.add_child(im)
	var v := UiKit.col(6); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v); v.add_child(UiKit.one(String(d.name), 48, 380.0, UiKit.CREAM, UiKit.title))
	if w != "":
		var q := UiKit.row(10); q.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(q); q.add_child(UiKit.icon("lock", 48)); var l := UiKit.label(w, 38, UiKit.AMBER, UiKit.bold); l.name = "cho"; q.add_child(l)
	else: v.add_child(_stars(id, Side.stars(id), 0, 62))
	var best := float(Side.rec(id).get("best", 0.0)); var p := UiKit.col(4); p.name = "qua"; p.alignment = BoxContainer.ALIGNMENT_CENTER; p.custom_minimum_size.x = 210; h.add_child(p)  # bên phải: thứ sẽ nhận, qua rồi thì là giờ nhanh nhất
	var ic := UiKit.icon("cooldown" if Side.won(id) else String(d.prize[0]), 92); ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; p.add_child(ic); p.add_child(UiKit.one(clock(best) if Side.won(id) else String(d.prize[1]), 34, 206.0, UiKit.CREAM if Side.won(id) else UiKit.AMBER, UiKit.bold))

func _kinds() -> void: body.add_child(KindsPanel.new(self, not r.is_empty()))
func use(v: String) -> void: (find_child("chon", true, false) as KindsPanel).use(v)

func _over() -> void:
	can_close = false; var win: bool = r.win; var id := String(r.id); var d := Side.def(id); frame(String(d.win if win else d.lose), "trophy" if win else "retry", false, "none", "plaque_green" if win else "")
	if win:
		body.add_child(_stars(id, int(r.stars), int(r.stars), 170)); var t := UiKit.row(12); t.alignment = BoxContainer.ALIGNMENT_CENTER; body.add_child(t); t.add_child(UiKit.icon("cooldown", 64)); t.add_child(UiKit.label(clock(float(r.time)), 56, UiKit.CREAM, UiKit.title))
		if float(r.was) > 0.0 and float(r.time) < float(r.was): t.add_child(UiKit.label("Kỷ lục!", 46, UiKit.AMBER, UiKit.title))
		var fresh: Array = (r.got as Array).filter(func(v: String) -> bool: return v != "" and Side.worn(Side.weapon_of(v)) != v)
		if not fresh.is_empty() and (r.first or int(r["new"]) & 2 != 0): _kinds()
		if d.has("bond") and r.first:
			var g := UiKit.row(16); g.alignment = BoxContainer.ALIGNMENT_CENTER; body.add_child(g); g.add_child(UiKit.icon(String(d.prize[0]), 130)); g.add_child(UiKit.label(String(d.prize[1]), 48, UiKit.AMBER, UiKit.title))
	else: body.add_child(UiKit.wrap(UiKit.label("Còn nguyên buổi sáng, không mất gì", 42, UiKit.CREAM, UiKit.bold, true)))
	var h := UiKit.row(20); body.add_child(h)
	for q: Array in [["Vào lại", UiKit.MOSS if win else UiKit.AMBER, "retry", func() -> void: close(); tw.side_enter.call_deferred(id)], ["Về làng", UiKit.AMBER if win else UiKit.MOSS, "go_village", close]]:
		var b := UiKit.button(q[0], q[3], q[1], q[2]); b.name = "lai" if q[0] == "Vào lại" else "ve"; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.custom_minimum_size.y = 130; h.add_child(b)
