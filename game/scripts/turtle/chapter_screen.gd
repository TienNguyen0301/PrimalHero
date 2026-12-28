class_name ChapterScreen
extends Board
## Hạ trùm xong thì gặp cự thú mới: hình 3D xoay được, lời chào, ba nét riêng, nút đưa Đá Tim. Bản lưu cũ đã hạ trùm mà chưa gặp thì cũng mở màn này.
var beast: String = ""
var last: bool = false  # vừa hết vùng cuối
var on_next: Callable

func build() -> void:
	can_close = false; solid = true; var d := Beast.of(beast); var bg := ColorRect.new(); bg.color = Color("#101a17"); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := minf(MAX_W, vs.x); top = Control.new(); top.mouse_filter = Control.MOUSE_FILTER_IGNORE; top.size = Vector2(w, vs.y - sa.y - sa.w); top.position = Vector2((vs.x - w) * 0.5, sa.y); add_child(top)
	body = UiKit.col(16); body.position = Vector2(48, 0); body.size = Vector2(w - 96, 0); top.add_child(body)
	for q: Array in d.traits:
		var c := card(false, 18); body.add_child(c); var r := UiKit.row(22); c.add_child(r); r.add_child(UiKit.icon(q[0], 88)); var v := UiKit.col(-2); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(v)
		v.add_child(UiKit.label(q[1], 40, UiKit.CREAM, UiKit.title)); v.add_child(UiKit.wrap(UiKit.label(q[2], 32, UiKit.SOFT)))
	var b := big_button("Đưa Đá Tim, dọn làng sang", _go, UiKit.AMBER); b.name = "di"; body.add_child(b)
	var n := int(Beast.BOSS[beast]); text_at(Rect2(0, 22, w, 50), ("Đất Xanh của muôn loài" if Tribe.kin() else "Đất Xanh của riêng ta") if last else "Hết vùng %d: %s" % [n, Data.turtle.stages[n - 1].name], 38, UiKit.AMBER)
	text_at(Rect2(0, 70, w, 104), Beast.title(beast), 84, UiKit.CREAM, UiKit.title)
	var fit := func() -> void:
		body.reset_size(); body.size.x = w - 96; body.position.y = top.size.y - body.size.y - 34; _scene(Rect2(0, 180, w, maxf(300.0, body.position.y - 180 - 150)), d); _hello(Rect2(60, body.position.y - 146, w - 120, 130), d)
	fit.call_deferred()

func _scene(r: Rect2, d: Dictionary) -> void:
	if ResourceLoader.exists("res://assets/ui/art/meet_%s.jpg" % beast):  # có tranh thì dùng tranh, phủ ngang màn, mép dưới tan vào nền
		var im := TextureRect.new(); im.name = "tranh"; im.texture = load("res://assets/ui/art/meet_%s.jpg" % beast); im.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; im.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; im.mouse_filter = Control.MOUSE_FILTER_IGNORE; im.size = Vector2(top.size.x, minf(top.size.x * 1.5, r.end.y + 170.0)); im.position.y = 62.0; top.add_child(im); top.move_child(im, 0)
		var g := TextureRect.new(); var gt := GradientTexture2D.new(); var gr := Gradient.new(); gr.offsets = [0.0, 0.16, 0.55, 0.98]; gr.colors = [Color(0.063, 0.102, 0.09, 1.0), Color(0.063, 0.102, 0.09, 0.0), Color(0.063, 0.102, 0.09, 0.0), Color(0.063, 0.102, 0.09, 1.0)]; gt.gradient = gr; gt.fill_to = Vector2(0, 1); gt.width = 8; gt.height = 256; g.texture = gt; g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; g.size = im.size; g.position = im.position; g.mouse_filter = Control.MOUSE_FILTER_IGNORE; top.add_child(g); top.move_child(g, 1); return
	if keep_stage(beast): return
	var vp := stage3d(r, Vector3(0, 21.0, 46.0), -20.0, 40.0); vp.name = "beast"; _pivot.rotation.y = -0.6; var t := Turtle.new(); t.bd = d; _pivot.add_child(t); t.rotation.y = PI; t.scale = Vector3.ONE * 32.0 / (float(d.front) + float(d.tail)); t.act("call")
func _hello(r: Rect2, d: Dictionary) -> void:
	var l := text_at(r, "“%s”" % d.hello, 38, Color("#ffe9b8"), UiKit.bold); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
func _process(_dt: float) -> void:
	if _pivot and is_instance_valid(_pivot) and not _drag: _pivot.rotation.y = -0.6 + sin(Time.get_ticks_msec() * 0.00045) * 0.45
func _go() -> void: Beast.meet(beast); Audio.sfx("jingle_mo_khoa"); close(); on_next.call()
