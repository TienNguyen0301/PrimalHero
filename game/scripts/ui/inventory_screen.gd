class_name InventoryScreen
extends Screen
## Túi đồ theo concept: vũ khí hai bên, giáp ở giữa, bùa kèm tác dụng, lưới tài nguyên. Mọi thứ có là tự dùng, không phải xếp ô.
func build() -> void:
	frame("Túi đồ", "bag", true, "inventory"); var top := UiKit.row(16); body.add_child(top)
	_weapon(top, "pebble"); _gear(top, "armor"); _weapon(top, "fire_bomb"); var two := UiKit.row(16); body.add_child(two); _weapon(two, "oil_flask"); _gear(two, "charm")
	var info := UiKit.col(8); info.size_flags_horizontal = Control.SIZE_EXPAND_FILL; info.alignment = BoxContainer.ALIGNMENT_CENTER; two.add_child(info)
	for slot: String in ["armor", "charm"]:
		var id := Progress.worn(slot); info.add_child(UiKit.label(Data.gear.items[id].name if id != "" else ("Chưa có giáp" if slot == "armor" else "Chưa có bùa"), 36, UiKit.CREAM, UiKit.title)); info.add_child(UiKit.wrap(UiKit.label(Progress.gear_desc(id) if id != "" else ("Mở rương gần lều" if slot == "armor" else "Hạ Tê giác giáp đá"), 29, Color("#a6d85a") if id != "" else UiKit.SOFT)))
	head("Tài nguyên"); var g := GridContainer.new(); g.columns = 5; g.add_theme_constant_override("h_separation", 12); g.mouse_filter = Control.MOUSE_FILTER_IGNORE; body.add_child(g)
	for k: String in ["gold", "stone", "wood", "bone", "gem"]:
		g.add_child(UiKit.tile(Data.RES_ICON[k], Data.RES_NAME[k], "×%d" % Progress.have(k), 176))
	body.add_child(UiKit.wrap(UiKit.label("Có món nào là hero tự dùng món đó.", 32, UiKit.SOFT, null, true)))

func _slot(p: Control, ic: String, t: String, sub: String, on: bool, h: float) -> void:
	var c := card(on, 14); c.custom_minimum_size = Vector2(0, h); p.add_child(c); var v := UiKit.col(0); v.alignment = BoxContainer.ALIGNMENT_CENTER; c.add_child(v); var i := UiKit.icon(ic, h * 0.48); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(i)
	if not on:
		i.modulate = Color(0.4, 0.46, 0.42)
	v.add_child(UiKit.label(t, 34, UiKit.CREAM, UiKit.title, true)); v.add_child(UiKit.label(sub, 28, UiKit.AMBER if on else UiKit.SOFT, UiKit.bold, true))

func _weapon(p: Control, id: String) -> void:
	var own: bool = Progress.s.weapons.has(id); var d: Dictionary = Data.weapon(id)
	_slot(p, d.icon if own else "lock", d.name, "Cấp %d · %d ST" % [int(Progress.s.weapons[id]), roundi(float(d.base_damage) * Progress.weapon_mult(id))] if own else ("Đạt cấp 2" if id == "fire_bomb" else "Rèn ở lều"), own, 290)

func _gear(p: Control, slot: String) -> void:
	var id := Progress.worn(slot); var n := "Giáp" if slot == "armor" else "Bùa"
	_slot(p, Data.gear.items[id].icon if id != "" else "lock", n, String(Data.gear.items[id].rarity) if id != "" else "Trống", id != "", 290)
