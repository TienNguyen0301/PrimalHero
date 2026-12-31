class_name TurtleTalk
extends Screen
## Thoại 1–2 câu có chân dung, chạm đâu cũng qua câu; có nút bỏ qua.
const WHO := {"turtle": ["Cụ Rùa", "art/turtle"], "chief": ["Trưởng làng", "art/chief"], "roc": ["Róc", "art/head_roc"], "bup": ["Bụp", "art/head_bup"], "boss": ["Vua Sừng Đá", "art/boss"], "meo": ["Mèo", "art/head_meo"], "thach": ["Thạch Vương", "art/thach"], "veo": ["Vèo", "art/head_veo"], "gam": ["Gầm", "art/head_gam"], "gum": ["Gùm", "art/gum"], "hoagam": ["Hoả Gầm", "art/hoagam"],
	"mammoth": ["Ma Mút Đá", "art/mammoth"], "pangolin": ["Tê Tê Pha Lê", "art/pangolin"], "triceratops": ["Ba Sừng Lửa", "art/triceratops"], "dragon": ["Rồng Sấm", "art/dragon"], "deer": ["Hươu Thần", "art/deer"]}
var lines: Array = []
var then: Callable
var _i: int = 0
var _age: float = 0.0

var light := false  # khoảnh khắc kể chuyện của ba ngày đầu: hình lớn, một câu, chạm đâu cũng đóng
const GUARD := 0.15  # chạm dính từ lúc đang chạy không được đóng mất
func build() -> void:
	if lines.is_empty(): body = UiKit.col(0); add_child(body); close.call_deferred(); return  # khoảnh khắc đã qua ngày khác: không có gì để nói thì đừng giữ game đứng
	light = Story.has()
	if light: _light(); return
	var q: Array = lines[_i]; var w: Array = WHO[q[0]]; var sa := UiKit.safe(self); var bg := ColorRect.new(); bg.color = Color(0.03, 0.05, 0.045, 0.45); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	body = UiKit.col(0); var h := Control.new(); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); h.offset_left = -520; h.offset_right = 520; h.offset_top = -680 - sa.w; h.offset_bottom = -210 - sa.w; add_child(h)
	var im := UiKit.image(w[1], Vector2(320, 320)); im.position = Vector2(20, -210); im.size = Vector2(320, 320); h.add_child(im)
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.card_skin(false, 44)); p.position = Vector2(0, 90); p.size = Vector2(1040, 340); p.custom_minimum_size = p.size; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.add_child(p); p.add_child(body); body.alignment = BoxContainer.ALIGNMENT_CENTER; body.add_child(UiKit.wrap(UiKit.label(NoRead.t(q[1]), 42, UiKit.CREAM, UiKit.bold)))
	var n := PanelContainer.new(); var ns := UiKit.box(Color("#4b4a4c"), 18, 4, Color("#6d6a69"), 0); ns.content_margin_left = 30; ns.content_margin_right = 30; n.add_theme_stylebox_override("panel", ns); n.position = Vector2(350, 56); n.mouse_filter = Control.MOUSE_FILTER_IGNORE; n.add_child(UiKit.label(NoRead.t(w[0]), 42, UiKit.AMBER, UiKit.title)); h.add_child(n)
	var t := UiKit.outlined(UiKit.label(NoRead.t("Chạm để tiếp"), 32, UiKit.SOFT, UiKit.bold, true)); t.position = Vector2(0, 436); t.size = Vector2(1040, 40); h.add_child(t)
	if lines.size() > 1 and _i < lines.size() - 1:
		var b := UiKit.button("Bỏ qua", close); b.position = Vector2(780, -70); b.size = Vector2(260, 132); h.add_child(b)

func _light() -> void:
	var q: Array = lines[_i]; var w: Array = WHO[q[0]]; var sa := UiKit.safe(self); var vs := get_viewport_rect().size
	var bg := ColorRect.new(); bg.color = Color(0.03, 0.05, 0.045, 0.40); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	body = UiKit.col(8); body.alignment = BoxContainer.ALIGNMENT_END; body.position = Vector2(40, sa.y); body.size = Vector2(vs.x - 80, vs.y - sa.y - sa.w - 300); add_child(body)
	var im := UiKit.image(w[1], Vector2(560, 560)); im.name = "who"; im.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; body.add_child(im)
	var say := NoRead.t(String(q[1]))
	if say != "":
		var p := PanelContainer.new(); p.name = "say"; p.add_theme_stylebox_override("panel", UiKit.box(Color(0.045, 0.08, 0.065, 0.86), 44, 0, UiKit.CREAM, 40)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		p.add_child(UiKit.wrap(UiKit.label(say, 52, UiKit.CREAM, UiKit.bold, true))); body.add_child(p)
	var hint := Control.new(); hint.name = "hint"; hint.custom_minimum_size = Vector2(0, 120); hint.mouse_filter = Control.MOUSE_FILTER_IGNORE; body.add_child(hint)
	hint.draw.connect(func() -> void:  # chấm đang gõ: chạm vào đâu cũng được
		var c := hint.size * 0.5; var k := fmod(Time.get_ticks_msec() * 0.001, 1.2) / 1.2
		hint.draw_circle(c, 18.0 - 4.0 * sin(k * PI), Color(UiKit.CREAM, 0.9)); hint.draw_arc(c, 24.0 + 34.0 * k, 0, TAU, 40, Color(UiKit.CREAM, 0.7 * (1.0 - k)), 6.0, true))
	var t := create_tween().set_loops(); t.tween_callback(hint.queue_redraw).set_delay(0.05)

func _enter_tree() -> void: add_to_group("thoai"); get_tree().call_group("nhan_nha", "queue_redraw")
func _process(dt: float) -> void: _age += dt
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and _age > (GUARD if light else 0.35):
		if light: Audio.sfx("ui_bam", 0.4); close()
		else: next()
func next() -> void:
	_age = 0.0; Audio.sfx("ui_bam", 0.4); _i += 1
	if _i >= lines.size(): _i = lines.size() - 1; close()
	else: rebuild()
func close() -> void:
	super()
	if then.is_valid(): then.call()
