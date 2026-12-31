class_name TraitScreen
extends Screen
## Lên cấp kiểu thẻ nét: ba thẻ to, mỗi thẻ một hình đang cử động, tên, một câu. Chạm là chọn.
## Lượt thẻ nét: ba ngày đầu cấp nào cũng có; sau đó cấp chẵn, cấp lẻ là thẻ số cũ; học hết thẻ nét thì chỉ còn thẻ số.
var level: int = 2
var fresh_id: String = ""  # thẻ vừa học khi đã đủ ba: đang hỏi bỏ thẻ nào
var _done: bool = false

static func turn(lv: int) -> bool: return B4x.on("traits") and (HudGate.young() or lv % 2 == 0) and not Traits.choices().is_empty()  # ba ngày đầu lần nào cũng là thẻ nét: đang học cách đánh, chưa phải lúc cộng số

func build() -> void:
	can_close = false
	if fresh_id != "": _swap(); return
	frame("Lên cấp %d" % level, "levelup", false, "none")
	var ids := Traits.choices()
	for id: String in ids:
		var d := Traits.def(id); var b := UiKit.card_button(false, pick.bind(id), 300); b.name = "trait_" + id; body.add_child(b)
		var h := UiKit.row(24); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 20; h.offset_right = -26; b.add_child(h)
		var stage := PanelContainer.new(); stage.add_theme_stylebox_override("panel", UiKit.box(Color("#14201a"), 24, 0, UiKit.CREAM, 6)); stage.size_flags_vertical = Control.SIZE_SHRINK_CENTER; stage.mouse_filter = Control.MOUSE_FILTER_IGNORE; stage.add_child(StickArt.new(id, 246.0 * _k())); h.add_child(stage)
		var v := UiKit.col(10); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v)
		v.add_child(UiKit.wrap(UiKit.label(String(d.name), 50, UiKit.AMBER, UiKit.title))); var l := UiKit.wrap(UiKit.label(String(d.desc), 34, UiKit.CREAM, UiKit.bold)); l.name = "desc"; v.add_child(l)
func _k() -> float: return 1.0

func pick(id: String) -> void:
	if _done or Progress.pending_levels <= 0: return
	Progress.pending_levels -= 1; Traits.take(id); Progress.save(); Audio.sfx("ui_mua")
	if id in Traits.st().on: _done = true; close(); return
	fresh_id = id; rebuild()

func _swap() -> void:
	frame("Mang thẻ mới?", "levelup", false, "none", "plaque_green")
	body.add_child(_row(fresh_id, "Mới học", Callable(), true))
	body.add_child(UiKit.wrap(UiKit.label("Chỉ mang được %d thẻ. Bỏ thẻ nào?" % Traits.MAX, 36, UiKit.SOFT, UiKit.bold, true)))
	for id: String in Traits.st().on: body.add_child(_row(id, "Bỏ", replace.bind(id), false))
	var keep := UiKit.button("Giữ ba thẻ cũ", replace.bind("")); keep.name = "keep"; body.add_child(keep)
func _row(id: String, tag: String, cb: Callable, on: bool) -> Button:
	var d := Traits.def(id); var b := UiKit.card_button(on, cb if cb.is_valid() else func() -> void: pass, 168); b.name = "swap_" + id
	var h := UiKit.row(22); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 26; h.offset_right = -30; b.add_child(h); h.add_child(UiKit.icon(String(d.icon), 108))
	var v := UiKit.col(0); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v); v.add_child(UiKit.label(String(d.name), 42, UiKit.CREAM, UiKit.title)); v.add_child(UiKit.wrap(UiKit.label(String(d.desc), 28, UiKit.SOFT)))
	var l := UiKit.label(tag, 32, UiKit.AMBER, UiKit.bold); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(l)
	return b
func replace(old: String) -> void:  # "" là giữ nguyên ba thẻ cũ; thẻ mới vẫn nằm trong số đã học
	if _done: return
	_done = true
	if old != "": Traits.wear(Traits.st().on.map(func(q: String) -> String: return fresh_id if q == old else q)); Progress.save()
	close()
