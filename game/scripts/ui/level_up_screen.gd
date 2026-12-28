class_name LevelUpScreen
extends Screen
## 3 thẻ nâng cấp. Chạm một thẻ là chọn và chơi tiếp; bấm nhanh hai lần chỉ tính một.
var ids: Array[String] = []
var level: int = 1
var _done: bool = false
static var _rng := RandomNumberGenerator.new()

func build() -> void:
	can_close = false; frame("Lên cấp %d" % level, "levelup", false)
	body.add_child(UiKit.label("Chạm một thẻ để mạnh hơn!", 44, UiKit.CREAM, UiKit.bold, true))
	if ids.is_empty():
		ids = Progress.upgrade_choices(_rng)
	for id in ids:
		var u: Dictionary = Data.prog.upgrades[id]; var n := int(Progress.s.upgrades.get(id, 0))
		var b := UiKit.card_button(false, _pick.bind(id), 260); var h := UiKit.row(28); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 34; h.offset_right = -34; b.add_child(h); var ti := PanelContainer.new(); ti.add_theme_stylebox_override("panel", UiKit.box(Color("#17201c"), 30, 8, Color("#57565a"), 14)); ti.size_flags_vertical = Control.SIZE_SHRINK_CENTER; ti.mouse_filter = Control.MOUSE_FILTER_IGNORE; ti.add_child(UiKit.icon(u.icon, 156)); h.add_child(ti)
		var v := UiKit.col(6); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.add_child(UiKit.label(String(u.name).to_upper(), 52, UiKit.CREAM, UiKit.title)); v.add_child(UiKit.wrap(UiKit.label(u.desc, 38)))
		var s := UiKit.row(4); v.add_child(s)
		for i in int(u.max):
			s.add_child(UiKit.icon("star" if i <= n else "star_off", 50))
		h.add_child(v); body.add_child(b)

func _pick(id: String) -> void:
	if _done:
		return
	_done = true
	if Progress.choose_upgrade(id):
		if id == "hp":
			Progress.toast.emit("Máu tối đa +20", "heart")
		Audio.sfx("ui_mua")
	close()
