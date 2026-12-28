class_name QuestScreen
extends Screen
## Nhiệm vụ: việc đang làm + thưởng, rồi cả chuỗi.
func build() -> void:
	frame("Nhiệm vụ", "quest", true, "quests"); var q := Progress.quest(); var idx := int(Progress.s.quests.index)
	if q.is_empty():
		var c := card(true); var r := UiKit.row(24); c.add_child(r); r.add_child(UiKit.icon("trophy", 170)); r.add_child(UiKit.wrap(UiKit.label("Rừng Sỏi đã yên. Ghé làng gặp trưởng làng để nâng bàn chế tạo.", 40, UiKit.CREAM, UiKit.bold))); body.add_child(c)
	else:
		var c := card(true, 30); var v := UiKit.col(18); c.add_child(v); var r := UiKit.row(24); v.add_child(r); r.add_child(UiKit.icon(icon_of(q), 140)); var rv := UiKit.col(14); rv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; rv.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(rv); rv.add_child(UiKit.wrap(UiKit.label(q.text, 46, UiKit.CREAM, UiKit.title)))
		var n := int(Progress.s.quests.count); var b := Control.new(); b.custom_minimum_size = Vector2(0, 60); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; rv.add_child(b)
		b.draw.connect(func() -> void: UiKit.bar(b, Rect2(Vector2.ZERO, b.size), float(n) / int(q.count), "fill_xp"); b.draw_string_outline(UiKit.bold, Vector2(0, 43), "%d/%d" % [n, int(q.count)], HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 34, 10, Color("#18211e")); b.draw_string(UiKit.bold, Vector2(0, 43), "%d/%d" % [n, int(q.count)], HORIZONTAL_ALIGNMENT_CENTER, b.size.x, 34, UiKit.CREAM))
		v.add_child(rewards(q.reward)); v.add_child(UiKit.button("Đi làm", close, UiKit.AMBER)); body.add_child(c)
	body.add_child(UiKit.button("Xem bản đồ", func() -> void: go.emit("map"), UiKit.MOSS, "map")); head("Hành trình")
	for i in Data.quests.chain.size():
		var d: Dictionary = Data.quests.chain[i]; var c := card(i == idx, 18); var r := UiKit.row(20); c.add_child(r); r.add_child(UiKit.icon(icon_of(d), 90)); var l := UiKit.wrap(UiKit.label("%d. %s" % [i + 1, d.text], 36, UiKit.CREAM if i <= idx else UiKit.SOFT, UiKit.bold)); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(l); r.add_child(UiKit.icon("check" if i < idx else ("flag" if i == idx else "lock"), 84)); body.add_child(c)

static func icon_of(q: Dictionary) -> String: return {"q_kill3": "hit", "q_stone5": "stone", "q_upgrade": "hammer", "q_elite": "armorbreak", "q_boss": "boss"}.get(q.id, "quest")
