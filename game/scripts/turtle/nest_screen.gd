class_name NestScreen
extends Screen
## Hai ngã rẽ: lũ quái con ở Hang Pha Lê, và Gùm sau khi thua. Cho ở lại hay đuổi đi.
var gum: bool = false
var on_pick: Callable
func build() -> void:
	var g: Dictionary = Data.turtle.gum if gum else Data.turtle.nest; can_close = false; frame("Gùm xin ở lại" if gum else "Ổ quái con", "paw", false)
	if Story.late(): _hinh(g); return
	body.add_child(UiKit.wrap(UiKit.label("Gùm ngồi phịch xuống, ôm đầu. Hắn cũng mất nhà vì núi lửa." if gum else "Ba con quái nhỏ run rẩy trong ổ. Mẹ chúng không còn quanh đây.", 40, UiKit.CREAM, UiKit.bold, true))); var more := roundi((float(g.keep.grow) - 1.0) * 100); var less := roundi((1.0 - float(g.chase.grow)) * 100)
	for q: Array in ([[true, "Cho Gùm ở lại", "Từ vùng sau, đêm nào Gùm cũng đấm quái cùng làng. Nhưng đêm có thêm %d%% quái." % more, "heart"], [false, "Để Gùm đi", "Quái đêm bớt %d%%. Không nhận quái nào thì dân tị nạn tới canh cùng." % less, "shield"]] if gum else [[true, "Cho lên lưng", "Mỗi sáng tha về %d gỗ, %d đá, từ vùng 4 biết canh đêm. Nhưng đêm có thêm %d%% quái." % [int(g.keep.wood), int(g.keep.stone), more], "heart"], [false, "Đuổi đi", "Quái đêm bớt %d%% vì biết sợ làng ta." % less, "shield"]]):
		var b := UiKit.card_button(q[0], func() -> void: close(); on_pick.call(q[0]), 280); var h := UiKit.row(28); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 36; h.offset_right = -36; h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h); h.add_child(UiKit.icon(q[3], 160))
		var v := UiKit.col(2); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v); v.add_child(UiKit.label(q[1], 52, UiKit.CREAM, UiKit.title)); v.add_child(UiKit.wrap(UiKit.label(q[2], 36, UiKit.SOFT))); body.add_child(b)
	body.add_child(UiKit.wrap(UiKit.label("Chọn rồi là giữ luôn tới hết cuộc hành trình.", 32, UiKit.AMBER, null, true)))
## Lịch mới: hai thẻ hình to, mỗi thẻ hai chữ và con số được/mất; không câu giải thích.
func _hinh(g: Dictionary) -> void:
	var more := roundi((float(g.keep.grow) - 1.0) * 100); var less := roundi((1.0 - float(g.chase.grow)) * 100)
	for q: Array in [[true, "Giữ lại", "heart", [["shield", ""]] if gum else [["wood", "+%d" % int(g.keep.wood)], ["stone", "+%d" % int(g.keep.stone)]], "+%d%%" % more, Color("#ff8a78")], [false, "Thả đi", "go_village", [], "-%d%%" % less, Color("#a7e06a")]]:
		var b := UiKit.card_button(q[0], func() -> void: close(); on_pick.call(q[0]), 300); var h := UiKit.row(28); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 40; h.offset_right = -40; h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h); h.add_child(UiKit.icon(q[2], 168))
		var v := UiKit.col(14); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v); v.add_child(UiKit.label(q[1], 60, UiKit.CREAM, UiKit.title)); var r := UiKit.row(14); v.add_child(r)
		for o: Array in q[3]: r.add_child(UiKit.icon(o[0], 64)); if o[1] != "": r.add_child(UiKit.label(o[1], 44, UiKit.CREAM, UiKit.bold))
		r.add_child(UiKit.icon("ev_moon", 64)); r.add_child(UiKit.icon("paw", 64)); r.add_child(UiKit.label(q[4], 44, q[5], UiKit.bold)); body.add_child(b)
