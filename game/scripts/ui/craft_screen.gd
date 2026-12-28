class_name CraftScreen
extends Screen
## Chế tạo theo concept: danh sách bên trên, bảng công thức của món đang chọn, một nút lớn. Đứng cạnh lều thì hero tự rèn, màn này để xem và chọn trước.
var near: bool = true
var sel: String = ""

func _items() -> Array[Dictionary]:
	var o: Array[Dictionary] = []
	for id: String in Data.weapons.items:
		var d: Dictionary = Data.weapon(id); var own: bool = Progress.s.weapons.has(id); var lv := int(Progress.s.weapons.get(id, 0))
		if own:
			var mx := lv >= int(Data.weapons.max_level); var cap := lv >= Progress.upgrade_cap(); var b := float(d.base_damage) * (1.0 + Progress.up("dmg") + Progress.gear_sum("dmg")); var pl := float(Data.weapons.per_level)
			o.append({"id": id, "icon": d.icon, "name": "%s · cấp %d" % [d.name, lv], "sub": "Đã tối đa" if mx else ("Cần nâng bàn chế tạo" if cap else "Sát thương %d → %d" % [roundi(b * CombatMath.weapon_mult(lv, pl)), roundi(b * CombatMath.weapon_mult(lv + 1, pl))]), "cost": Progress.upgrade_cost(id), "act": "Nâng cấp", "open": not cap, "f": Progress.upgrade_weapon.bind(id)})
		elif Data.prog.recipes.has(id):
			o.append({"id": id, "icon": d.icon, "name": d.name, "sub": d.desc, "cost": Data.prog.recipes[id].cost, "act": "Chế tạo", "open": true, "f": Progress.craft.bind(id)})
		else:
			o.append({"id": id, "icon": d.icon, "name": d.name, "sub": "Đạt cấp 2 là có", "cost": {}, "act": "Đạt cấp 2", "open": false, "f": Callable()})
	var done := int(Progress.s.bench) >= 1; o.append({"id": "bench", "icon": "crate", "name": "Bàn chế tạo", "sub": "Đã nâng" if done else "Rèn được vũ khí cấp 5 trở lên", "cost": {} if done else Data.prog.recipes.bench.cost, "act": "Đã nâng" if done else "Nâng bàn", "open": not done, "f": Progress.craft.bind("bench")})
	return o

func build() -> void:
	frame("Chế tạo", "hammer", true, "craft"); body.add_theme_constant_override("separation", 14); var list := _items(); var cur: Dictionary = list[0]
	for q in list:
		if q.id == sel:
			cur = q
	for q in list:
		var b := UiKit.card_button(q.id == cur.id, func() -> void: sel = q.id; rebuild(), 154); body.add_child(b); var r := UiKit.row(22); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); r.offset_left = 30; r.offset_right = -30; b.add_child(r); r.add_child(UiKit.icon(q.icon, 118))
		var v := UiKit.col(-2); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(v); v.add_child(UiKit.label(q.name, 42, UiKit.CREAM, UiKit.title)); v.add_child(UiKit.label(q.sub, 31, UiKit.SOFT))
		if q.open and Progress.can_pay(q.cost):
			r.add_child(UiKit.icon("up", 76))
	head("Cần có"); var c := UiKit.row(14); body.add_child(c)
	for k: String in cur.cost:
		var ok := Progress.have(k) >= int(cur.cost[k]); var t := card(false, 14); var h := UiKit.row(12); h.alignment = BoxContainer.ALIGNMENT_CENTER; t.add_child(h); h.add_child(UiKit.icon(Data.RES_ICON[k], 84)); var v := UiKit.col(-6); h.add_child(v); v.add_child(UiKit.label(Data.RES_NAME[k], 30, UiKit.CREAM, UiKit.bold)); v.add_child(UiKit.label("%d/%d%s" % [Progress.have(k), int(cur.cost[k]), "" if ok else " thiếu"], 36, Color("#a6d85a") if ok else Color("#ff9a8c"), UiKit.bold)); c.add_child(t)
	var go_b := UiKit.button(cur.act if near or not cur.open else "Về lều để rèn", func() -> void:
		if cur.f.is_valid() and cur.f.call():
			Audio.sfx("ui_mua"); rebuild()
		else:
			Audio.sfx("ui_khong_duoc"), UiKit.AMBER); go_b.name = "Forge"; go_b.disabled = not (near and cur.open and Progress.can_pay(cur.cost)); go_b.add_theme_font_size_override("font_size", 50); body.add_child(go_b)
