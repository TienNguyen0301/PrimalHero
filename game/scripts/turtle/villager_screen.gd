class_name VillagerScreen
extends Screen
## Đặt dân làng: kéo chân dung vào công trình; chạm vào công trình cũng được.
class Face extends Control:
	var who: String
	func _init(w: String, s: float) -> void: who = w; custom_minimum_size = Vector2(s, s); size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	func _draw() -> void: UiKit.draw_portrait(self, who, Rect2(Vector2.ZERO, size))
	func _get_drag_data(_p: Vector2) -> Variant:
		var h := Control.new(); var f := Face.new(who, 230); f.position = Vector2(-115, -115); f.size = Vector2(230, 230); h.add_child(f); set_drag_preview(h)
		return {"who": who}
class Slot extends Button:
	var id: String
	var cb: Callable
	func _can_drop_data(_p: Vector2, d: Variant) -> bool: return d is Dictionary and d.has("who") and not disabled
	func _drop_data(_p: Vector2, d: Variant) -> void: cb.call(d.who, id)
var on_change: Callable
var on_hunt: Callable
var who: String = "bup"

func build() -> void:
	var all := Tribe.people()
	if Tribe.on("swap"): all.push_front("roc")
	if not who in all: who = all[-1]
	var hunting := Tribe.hunter() == who; var can_hunt: bool = Tribe.on("swap") and Data.turtle.heroes.has(who) and not hunting
	var nm: String = Data.turtle.heroes[who].name if Data.turtle.heroes.has(who) else Data.buildings.villagers[who].name; var job := Tribe.job_of(who)
	frame(nm, "", false, "none"); pop_x(close); body.add_theme_constant_override("separation", 16)  # thẻ nổi, làng vẫn thấy phía sau; chân dung nhô lên mép trên và kéo được
	var f: Control = UiKit.portrait("roc", 200) if who == "roc" else Face.new(who, 200); f.position = Vector2(panel.size.x * 0.5 - 100, -6); f.size = Vector2(200, 200); panel.add_child(f)
	var st := "Đang đi săn" if hunting else ("Ở nhà nghỉ" if who == "roc" else ("Đang rảnh" if job == "" else "Đang làm ở " + String(Tribe.bld(job).name))); body.add_child(UiKit.label(st, 34, UiKit.AMBER, UiKit.bold, true))
	if all.size() > 1:  # chọn người bằng hàng chân dung
		var r := UiKit.row(14); r.alignment = BoxContainer.ALIGNMENT_CENTER; body.add_child(r); var z := minf(136.0, (panel.size.x - 104.0 - 14.0 * (all.size() - 1)) / all.size())
		for k: String in all:
			var t := UiKit.card_button(k == who, func() -> void: who = k; rebuild(), z); t.custom_minimum_size = Vector2(z, z); t.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; var q := UiKit.portrait(k, z - 20); q.position = Vector2(10, 10); t.add_child(q); r.add_child(t)
	if who == "roc": body.add_child(UiKit.wrap(UiKit.label("Róc là thợ săn của làng. Người khác đi săn thì Róc ở nhà nghỉ.", 34, UiKit.CREAM, UiKit.bold, true)))
	else:
		var vi: Dictionary = Data.buildings.villagers[who]; body.add_child(UiKit.wrap(UiKit.label(vi.text, 32, UiKit.CREAM, UiKit.bold, true))); body.add_child(UiKit.wrap(UiKit.label("Đang đi săn nên hôm nay không làm việc" if hunting else "Chạm công trình để giao việc, hoặc kéo %s vào" % nm, 29, UiKit.SOFT, null, true)))
		var g := GridContainer.new(); g.columns = 2; g.size_flags_horizontal = Control.SIZE_EXPAND_FILL; g.add_theme_constant_override("h_separation", 16); g.add_theme_constant_override("v_separation", 16); g.mouse_filter = Control.MOUSE_FILTER_IGNORE; body.add_child(g)
		for id: String in Data.buildings.help:
			if Tribe.opened(id): _slot(g, id, vi)
	if can_hunt: var b := UiKit.button("Cho %s đi săn" % nm, func() -> void: _hunt(who), UiKit.AMBER); b.custom_minimum_size = Vector2(0, 120); body.add_child(b)

func _slot(g: GridContainer, id: String, vi: Dictionary) -> void:
	var on := Tribe.job_of(who) == id; var ok := Tribe.lv(id) > 0; var s := Slot.new(); s.id = id; s.cb = _put; s.disabled = not ok; s.focus_mode = Control.FOCUS_NONE; s.custom_minimum_size = Vector2(0, 208); s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k: String in ["normal", "hover", "pressed", "disabled"]: s.add_theme_stylebox_override(k, UiKit.card_skin(on))
	s.pressed.connect(_put.bind(who, id)); g.add_child(s); var v := UiKit.col(0); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_bottom = -8; v.alignment = BoxContainer.ALIGNMENT_CENTER; v.mouse_filter = Control.MOUSE_FILTER_IGNORE; s.add_child(v); var i := UiKit.icon(Tribe.bld(id).icon if ok else "lock", 78); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(i)
	v.add_child(UiKit.label(Tribe.bld(id).name, 36, UiKit.CREAM if ok else UiKit.SOFT, UiKit.bold, true)); var a: Array = Data.buildings.help[id]; var x := maxf(a[0], a[1]) if vi.best == id else minf(a[0], a[1])
	v.add_child(UiKit.label("Chưa xây" if not ok else Tribe.help_word(id, x), 28, UiKit.AMBER if vi.best == id and ok else UiKit.SOFT, null, true))
	var w := Tribe.worker(id)
	if w != "": var p := UiKit.portrait(w, 84); p.position = Vector2(14, 14); p.size = Vector2(84, 84); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; s.add_child(p)  # ai đang làm ở đây

func _hunt(w: String) -> void:
	Audio.sfx("ui_mua"); on_hunt.call(w); rebuild()

func _put(w: String, id: String) -> void:
	if not Tribe.assign(w, id): return
	Tribe.d().flags["seen_job"] = true; Audio.sfx("ui_mua"); rebuild()
	if on_change.is_valid(): on_change.call()
