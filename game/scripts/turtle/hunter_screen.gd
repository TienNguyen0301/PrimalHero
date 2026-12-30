class_name HunterScreen
extends Screen
## Sáng nay ai đi săn: mỗi người hợp một loại vũ khí, người đi săn thì hôm đó không làm ở công trình.
var on_pick: Callable
func build() -> void:
	frame("Ai đi săn?", "hero", false); var cur := Tribe.hunter()
	for id: String in Tribe.hunters():
		var q: Dictionary = Data.turtle.heroes[id]; var wf := ""
		for w: String in Data.weapons.fam_order: wf = w if Data.weapons.fam[w].hero == id else wf
		var b := UiKit.card_button(id == cur, func() -> void: Audio.sfx("ui_mua"); close(); on_pick.call(id), 300); var h := UiKit.row(28); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 36; h.offset_right = -36; h.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(h); h.add_child(UiKit.portrait(id, 190))
		var v := UiKit.col(2); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v); v.add_child(UiKit.label(q.name + ("  · đang đi săn" if id == cur else ""), 48, UiKit.CREAM, UiKit.title)); v.add_child(UiKit.wrap(UiKit.label("Cầm %s ở ô chính: mạnh hơn 15%%" % Data.weapons.fam[wf].name, 36, UiKit.AMBER, UiKit.bold)))
		var j := Tribe.job_of(id); v.add_child(UiKit.wrap(UiKit.label(String(q.text) + ("" if j == "" else ". Đang làm ở %s, đi săn thì chỗ đó nghỉ" % Tribe.bld(j).name), 32, UiKit.SOFT))); body.add_child(b)
	body.add_child(UiKit.wrap(UiKit.label("Vũ khí, kỹ năng, trang bị và cấp dùng chung cho mọi người.", 32, UiKit.SOFT, null, true)))
