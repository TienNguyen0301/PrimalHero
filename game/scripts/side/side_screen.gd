class_name SideScreen
extends Screen
## Màn của cổng đá: đi tiếp hành trình, vào Giếng Đá, chọn cách bắn. Bước ra khỏi giếng thì chính màn này báo kết quả (r khác rỗng).
var tw: TurtleWorld
var r: Dictionary = {}
const ID := "gieng"
const WHY := [["exit", "Ra khỏi giếng"], ["chest", "Mở rương kín"], ["stone", "Không trúng đá"]]
const KEY := {"nap": ["exit", "Qua giếng"], "doi": ["chest", "Rương kín"]}
static func clock(t: float) -> String: return "%d:%02d" % [int(t) / 60, int(t) % 60]

func build() -> void:
	wallet = false
	if not r.is_empty(): _over(); return
	frame("Cổng Đá", "gate", false, "none"); _run_card()
	var t := UiKit.label("Cách đánh", 44, UiKit.AMBER, UiKit.title, true); body.add_child(t); _kinds()
	var b := UiKit.button("Đi tiếp hành trình", func() -> void: close(); tw.leave.call_deferred(), UiKit.MOSS, "map"); b.name = "on"; b.custom_minimum_size.y = 128; body.add_child(b)

func _stars(v: int, fresh: int, s: float) -> HBoxContainer:
	var h := UiKit.row(22); h.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		var on := v & (1 << i) != 0; var c := UiKit.col(4); c.name = "sao%d" % i; h.add_child(c); var st := UiKit.icon("star" if on else "star_off", s); st.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; c.add_child(st); var p := UiKit.icon(WHY[i][0], s * 0.62); p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; p.modulate.a = 1.0 if on else 0.55; c.add_child(p)
		if fresh & (1 << i) != 0: st.pivot_offset = Vector2.ONE * s * 0.5; st.scale = Vector2.ONE * 0.05; var tn := st.create_tween(); tn.tween_interval(0.35 + 0.3 * i); tn.tween_callback(func() -> void: Audio.sfx("ui_mua", 0.8)); tn.tween_property(st, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	return h

func _run_card() -> void:
	var w := Side.wait(ID); var b := UiKit.card_button(w == "", func() -> void: if Side.wait(ID) == "": close(); tw.side_enter.call_deferred(ID), 330); b.name = "vao"; body.add_child(b)
	var h := UiKit.row(28); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 24; h.offset_right = -28; h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h)
	var im := TextureRect.new(); im.texture = Data.tex("art/side_gieng"); im.custom_minimum_size = Vector2(300, 282); im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; im.size_flags_vertical = Control.SIZE_SHRINK_CENTER; im.mouse_filter = Control.MOUSE_FILTER_IGNORE; im.modulate = Color.WHITE if w == "" else Color(0.45, 0.48, 0.48); h.add_child(im)
	var v := UiKit.col(8); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v); v.add_child(UiKit.label(String(Side.def(ID).name), 56, UiKit.CREAM, UiKit.title, true)); v.add_child(_stars(Side.stars(ID), 0, 84))
	var q := UiKit.row(10); q.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(q); var best := float(Side.rec(ID).get("best", 0.0))
	if w != "": q.add_child(UiKit.icon("lock", 56)); var l := UiKit.label(w, 44, UiKit.AMBER, UiKit.bold); l.name = "cho"; q.add_child(l)
	elif best > 0.0: q.add_child(UiKit.icon("cooldown", 52)); q.add_child(UiKit.label(clock(best), 42, UiKit.CREAM, UiKit.bold))
	else: q.add_child(UiKit.label("Chạm để vào", 42, UiKit.AMBER, UiKit.bold))

func _kinds() -> void: body.add_child(KindsPanel.new(self, not r.is_empty()))
func use(v: String) -> void: (find_child("chon", true, false) as KindsPanel).use(v)

func _over() -> void:
	can_close = false; var win: bool = r.win; frame("Qua Giếng Đá!" if win else "Lên khỏi giếng", "trophy" if win else "retry", false, "none", "plaque_green" if win else "")
	if win:
		body.add_child(_stars(int(r.stars), int(r.stars), 170)); var t := UiKit.row(12); t.alignment = BoxContainer.ALIGNMENT_CENTER; body.add_child(t); t.add_child(UiKit.icon("cooldown", 64)); t.add_child(UiKit.label(clock(float(r.time)), 56, UiKit.CREAM, UiKit.title))
		if float(r.was) > 0.0 and float(r.time) < float(r.was): t.add_child(UiKit.label("Kỷ lục!", 46, UiKit.AMBER, UiKit.title))
		var fresh: Array = (r.got as Array).filter(func(v: String) -> bool: return v != "" and Side.worn("sling") != v)
		if not fresh.is_empty() and (r.first or int(r["new"]) & 2 != 0): _kinds()
	else: body.add_child(UiKit.wrap(UiKit.label("Còn nguyên buổi sáng, không mất gì", 42, UiKit.CREAM, UiKit.bold, true)))
	var h := UiKit.row(20); body.add_child(h)
	for q: Array in [["Vào lại", UiKit.MOSS if win else UiKit.AMBER, "retry", func() -> void: close(); tw.side_enter.call_deferred(ID)], ["Về làng", UiKit.AMBER if win else UiKit.MOSS, "go_village", close]]:
		var b := UiKit.button(q[0], q[3], q[1], q[2]); b.name = "lai" if q[0] == "Vào lại" else "ve"; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.custom_minimum_size.y = 130; h.add_child(b)
