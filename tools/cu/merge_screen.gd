class_name MergeScreen
extends Board
## Ghép vũ khí ở bàn chế tạo: sáu công thức bày sẵn bằng hình, chạm một công thức rồi bấm Ghép. Có thêm món mới, hai món cũ vẫn giữ.
var pick: String = ""    # công thức đang chọn
var _made: String = ""   # món vừa ghép ra

func build() -> void:
	if pick == "": pick = _first()
	frame("Ghép vũ khí", "merge", false); pop_x(close); var w := panel.size.x - 104.0; var s := 220.0; var d := Data.weapon(pick); var own: bool = Progress.s.weapons.has(pick); var miss := lack(pick)
	var r := UiKit.row(18); r.name = "o"; r.alignment = BoxContainer.ALIGNMENT_CENTER; body.add_child(r)
	r.add_child(_cell("o_a", d.mix[0], s)); r.add_child(_sign("+", 70)); r.add_child(_cell("o_b", d.mix[1], s)); r.add_child(_sign("=", 70)); r.add_child(_cell("o_c", pick, s, true))
	var v := UiKit.col(0); body.add_child(v); v.add_child(UiKit.label(d.name, 48, hue(4), UiKit.title, true)); var t := UiKit.wrap(UiKit.label(d.desc, 34, UiKit.CREAM, null, true)); t.custom_minimum_size.y = 92; v.add_child(t)
	if own: body.add_child(big_button("Ghép xong!" if _made == pick else "Đã có món này", Callable(), UiKit.MOSS, true))
	elif not miss.is_empty(): var nm := " và ".join(miss.map(func(q: String) -> String: return String(Data.weapon(q).name))); body.add_child(block(big_button("Chưa có " + nm, Callable()), "Cần có %s trước. Xem cách lấy ở màn Nhân vật" % nm))
	else: var go_ := pay_button("Ghép", Data.weapons.mix_cost, _fuse); go_.name = "ghep"; body.add_child(go_)
	head("Chọn món muốn ghép"); var g := grid(2, 16)
	for id: String in Data.weapons.mixes: g.add_child(_way(id, (w - 16.0) * 0.5))

static func lack(id: String) -> Array: return (Data.weapon(id).mix as Array).filter(func(q: String) -> bool: return not Progress.s.weapons.has(q))
func _first() -> String:  # món ghép được ngay, rồi tới món chưa có
	for id: String in Data.weapons.mixes:
		if not Progress.s.weapons.has(id) and lack(id).is_empty(): return id
	for id: String in Data.weapons.mixes:
		if not Progress.s.weapons.has(id): return id
	return Data.weapons.mixes[0]

func _way(id: String, w: float) -> Button:  # một công thức: hình + hình = hình; món chưa có thì tối đi
	var m: Array = Data.weapon(id).mix; var own: bool = Progress.s.weapons.has(id); var b := UiKit.card_button(id == pick, _choose.bind(id), 150); b.name = "ct_" + id; b.custom_minimum_size = Vector2(w, 150)
	var r := UiKit.row(4); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); r.alignment = BoxContainer.ALIGNMENT_CENTER; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(r)
	r.add_child(_pic(m[0], 104)); r.add_child(_sign("+", 44)); r.add_child(_pic(m[1], 104)); r.add_child(_sign("=", 44)); r.add_child(_pic(id, 124, true))
	if own: _mark(b, "badge_check", Rect2(w - 50, 6, 44, 44))
	elif not lack(id).is_empty(): _mark(b, "badge_lock", Rect2(w - 48, 6, 42, 42))
	return b
func _pic(id: String, s: float, out: bool = false) -> TextureRect:
	var i := UiKit.icon("lock", s); i.texture = Data.icon(Data.weapon(id).icon); i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not out and not Progress.s.weapons.has(id): i.modulate = Color(0.30, 0.36, 0.34)
	return i
func _cell(n: String, id: String, s: float, out: bool = false) -> Button:
	var own: bool = Progress.s.weapons.has(id); var c := tile(Data.icon(Data.weapon(id).icon), int(Data.weapon(id).tier), int(Progress.s.weapons.get(id, 0)), false, own or out, false, Callable(), s); c.name = n; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; return c
func _sign(t: String, s: int) -> Label: var l := UiKit.label(t, s, UiKit.SOFT, UiKit.title, true); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; return l

func _choose(id: String) -> void: pick = id; _made = ""; Audio.sfx("ui_bam", 0.7); rebuild()
func _fuse() -> void:
	var m: Array = Data.weapon(pick).mix
	if Progress.fuse(m[0], m[1]) == "": return
	_made = pick; Audio.sfx("ren_xong", 1.0, 0.0); Audio.sfx("jingle_mo_khoa", 0.8); Audio.buzz(40); rebuild()
	var c: Control = body.get_node("o/o_c"); c.pivot_offset = Vector2(110, 110); c.scale = Vector2(0.4, 0.4); c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
