class_name UiKit
extends RefCounted
## Bộ giao diện chung theo design system của GDD. Canvas 1080×1920; vùng chạm ≥ 48 dp ≈ 132 px.
const BG := Color("#202B29")
const MOSS := Color("#527B55")
const AMBER := Color("#E4B15B")
const CREAM := Color("#F6EBD6")
const RED := Color("#C94D43")
const SOFT := Color("#cfd8c2")  # chữ phụ trên nền tối
const TOUCH := 132.0
static var _theme: Theme
static var bold: Font = preload("res://assets/fonts/BeVietnamPro-Bold.ttf")
static var semi: Font = preload("res://assets/fonts/BeVietnamPro-SemiBold.ttf")
static var title: Font

static func box(c: Color, r: int = 26, border: int = 0, bc: Color = CREAM, pad: int = 24, depth: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(r); s.set_border_width_all(border); s.border_color = bc; s.set_content_margin_all(pad); s.corner_detail = 6
	if depth > 0:
		s.border_width_bottom = depth; s.border_color = c.darkened(0.35)
	return s

## Hộp 9 mảnh lấy từ bộ UI Kit V0.3. m = lề giữ nguyên hoạ tiết (ngang, dọc), pad = lề nội dung.
static func skin(n: String, m: Vector2, pad: Vector2, mod: Color = Color.WHITE) -> StyleBoxTexture:
	return _box(Data.tex("kit/" + n), m, pad, mod)

static func _box(t: Texture2D, m: Vector2, pad: Vector2, mod: Color) -> StyleBoxTexture:
	var s := StyleBoxTexture.new(); s.texture = t; s.modulate_color = mod
	s.texture_margin_left = m.x; s.texture_margin_right = m.x; s.texture_margin_top = m.y; s.texture_margin_bottom = m.y
	s.content_margin_left = pad.x; s.content_margin_right = pad.x; s.content_margin_top = pad.y; s.content_margin_bottom = pad.y
	return s

## Khung của bộ kit V0.4 (assets/ui/kit4). m = 0 thì kéo cả hình.
static func k4(n: String, m: Vector2 = Vector2.ZERO, pad: Vector2 = Vector2.ZERO, mod: Color = Color.WHITE) -> StyleBoxTexture:
	return _box(Data.tex("kit4/" + n), m, pad, mod)

## Nền phẳng không viền (24/12/2026): khung đá chỉ còn ở dải trên, dải tab dưới, thẻ nổi và nút chính; phần bên trong để thoáng.
const PLATE := Color("#22332c")
const INK := Color("#0c1511")
static func card_skin(on: bool = false, pad: float = 28.0) -> StyleBoxFlat:
	return box(Color("#3b4a2a"), 26, 5, AMBER, int(pad)) if on else box(PLATE, 26, 0, CREAM, int(pad))
static func pill() -> StyleBoxFlat:
	var s := box(INK, 28, 0, CREAM, 6); s.content_margin_left = 14; s.content_margin_right = 14; return s

## Viền độ hiếm quanh ô vuông: bậc 1 đứng yên, bậc 2 một vệt sáng chạy, bậc 3 hai vệt.
static var _rar: Dictionary = {}
const WP := 10  # bậc vũ khí 1..8 truyền thành 11..18 để dùng tám màu riêng, không lẫn với ba bậc của trang bị
static func tier_hue(t: int) -> Color: return Color(Data.weapons.fam_set[clampi(t - WP, 1, 8) - 1].color) if t > WP else Color(Data.gear.colors[clampi(t, 1, 4) - 1])
static func rarity(tier: int) -> ColorRect:
	if not _rar.has(tier):
		var m := ShaderMaterial.new(); m.shader = preload("res://assets/shaders/rarity.gdshader"); m.set_shader_parameter("col", tier_hue(tier)); m.set_shader_parameter("run", 1.0 if tier > 1 and tier != WP + 1 else 0.0); m.set_shader_parameter("heads", 2.0 if tier > WP + 4 or tier > 2 and tier < WP else 1.0); _rar[tier] = m
	var r := ColorRect.new(); r.material = _rar[tier]; r.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); r.anchor_left = -0.06; r.anchor_top = -0.06; r.anchor_right = 1.06; r.anchor_bottom = 1.06; return r

static func tile_skin(on: bool) -> StyleBoxFlat:
	var s := card_skin(on, 14); s.content_margin_bottom = 24; return s

static func plus(c: CanvasItem, p: Vector2, r: float) -> void:  # dấu cộng nạp thêm ở cuối ô tiền
	c.draw_style_box(box(Color("#5f8a38"), int(r * 0.6), 0, CREAM, 0), Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0)); var a := r * 0.55; var t := r * 0.17
	c.draw_rect(Rect2(p - Vector2(a, t), Vector2(a, t) * 2.0), CREAM); c.draw_rect(Rect2(p - Vector2(t, a), Vector2(t, a) * 2.0), CREAM)
static func dec(x: float) -> String: return ("%.1f" % x).replace(".", ",")  # số thập phân kiểu Việt

static func _btn(b: Control, n: String) -> void:
	for k: Array in [["normal", n, 1.0], ["hover", n, 1.06], ["pressed", n + "_down", 1.0]]:
		b.add_theme_stylebox_override(k[0], k4(k[1], Vector2(66, 0), Vector2(50, 12), Color(k[2], k[2], k[2])))

static func theme() -> Theme:
	if _theme:
		return _theme
	var v := FontVariation.new(); v.base_font = preload("res://assets/fonts/Baloo2-Variable.ttf"); v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): 800}; title = v
	var t := Theme.new(); t.default_font = semi; t.default_font_size = 38
	t.set_color("font_color", "Label", CREAM)
	for k: Array in [["normal", "btn_green", 1.0], ["hover", "btn_green", 1.06], ["pressed", "btn_green_down", 1.0], ["disabled", "btn_grey", 0.78]]:
		t.set_stylebox(k[0], "Button", k4(k[1], Vector2(66, 0), Vector2(50, 12), Color(k[2], k[2], k[2])))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for k: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(k, "Button", CREAM)
	t.set_color("font_disabled_color", "Button", Color("#d5d6cd")); t.set_color("font_outline_color", "Button", Color("#1c2420")); t.set_constant("outline_size", "Button", 10)
	t.set_font("font", "Button", bold); t.set_font_size("font_size", "Button", 42)
	t.set_stylebox("panel", "PanelContainer", skin("frame", Vector2(152, 98), Vector2(52, 52)))
	var g := box(Color("#121917"), 14, 4, Color("#6f6d70"), 0); g.content_margin_top = 16; g.content_margin_bottom = 16; t.set_stylebox("slider", "HSlider", g)
	var f := box(AMBER, 12, 4, Color("#6f6d70"), 0); f.content_margin_top = 16; f.content_margin_bottom = 16; t.set_stylebox("grabber_area", "HSlider", f); t.set_stylebox("grabber_area_highlight", "HSlider", f)
	for k: String in ["grabber", "grabber_highlight"]:
		t.set_icon(k, "HSlider", Data.tex("kit/knob"))
	t.set_stylebox("panel", "ScrollContainer", StyleBoxEmpty.new())
	for k: String in ["scroll", "scroll_focus"]:
		t.set_stylebox(k, "VScrollBar", box(Color(0, 0, 0, 0.25), 6, 0, CREAM, 6))
	for k: String in ["grabber", "grabber_highlight", "grabber_pressed"]:
		t.set_stylebox(k, "VScrollBar", box(Color("#7f8f6a"), 6, 0, CREAM, 6))
	_theme = t
	return t

static func label(s: String, size: int = 38, c: Color = CREAM, f: Font = null, center: bool = false) -> Label:
	var l := Label.new(); l.text = s; l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", c); l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if f:
		l.add_theme_font_override("font", f)
	if center:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

static func wrap(l: Label) -> Label:
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func icon(n: String, s: float) -> TextureRect:
	var t := TextureRect.new(); t.texture = Data.icon(n); t.custom_minimum_size = Vector2(s, s); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.mouse_filter = Control.MOUSE_FILTER_IGNORE; t.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return t

static func button(s: String, cb: Callable, c: Color = MOSS, ic: String = "") -> Button:
	var b := Button.new(); b.text = s; b.custom_minimum_size = Vector2(TOUCH, TOUCH); b.focus_mode = Control.FOCUS_NONE
	if c == AMBER or c == RED:
		_btn(b, "btn_gold" if c == AMBER else "btn_red")
	if ic != "":
		b.icon = Data.icon(ic); b.expand_icon = true; b.add_theme_constant_override("icon_max_width", 84)
	b.pressed.connect(func() -> void: Audio.sfx("ui_bam", 0.7); cb.call())
	return b

## Thẻ bấm được (thẻ nâng cấp, tab): nền card, nội dung tự xếp bên trong.
static func card_button(on: bool, cb: Callable, h: float) -> Button:
	var b := Button.new(); b.custom_minimum_size = Vector2(0, h); b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", card_skin(on)); b.add_theme_stylebox_override("hover", card_skin(on)); b.add_theme_stylebox_override("pressed", card_skin(true)); b.add_theme_stylebox_override("disabled", card_skin(on))
	b.pressed.connect(func() -> void: Audio.sfx("ui_bam", 0.7); cb.call())
	return b

static func tab_button(on: bool, cb: Callable, n: String = "tab") -> Button:  # n = "tab" hoặc "nav"
	var b := Button.new(); b.focus_mode = Control.FOCUS_NONE; var a: StyleBox = box(Color("#5b7a35"), 26, 0, CREAM, 8); var o: StyleBox = StyleBoxEmpty.new() if n == "nav" else box(PLATE, 26, 0, CREAM, 8)
	b.add_theme_stylebox_override("normal", a if on else o); b.add_theme_stylebox_override("hover", a if on else o); b.add_theme_stylebox_override("pressed", a); b.add_theme_stylebox_override("disabled", a if on else o)
	b.pressed.connect(func() -> void: Audio.sfx("ui_bam", 0.7); cb.call())
	return b

static func image(p: String, size: Vector2) -> TextureRect:
	var t := TextureRect.new(); t.texture = Data.tex(p); t.custom_minimum_size = size; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return t

## Chân dung hero trong vòng đá sừng.
static func portrait(hero: String, s: float, dim: bool = false) -> Control:
	var c := Control.new(); c.custom_minimum_size = Vector2(s, s); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.draw.connect(draw_portrait.bind(c, hero, Rect2(0, 0, s, s), dim))
	return c

static func draw_portrait(c: Control, hero: String, r: Rect2, dim: bool = false) -> void:
	var m := Color(0.55, 0.58, 0.56) if dim else Color.WHITE; c.draw_texture_rect(Data.tex("kit/ring"), r, false, m); c.draw_texture_rect(Data.tex("art/face_" + hero), r.grow(-r.size.x * 0.128), false, m)

## Ô vật phẩm: icon + tên + số, dùng cho phần thưởng và túi.
static func tile(ic: String, name_: String, num: String, s: float = 168.0) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", tile_skin(false)); p.custom_minimum_size = Vector2(s, 0); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v := col(0); p.add_child(v); var i := icon(ic, s * 0.55); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(i)
	if num != "":
		v.add_child(label(num, 40, CREAM, bold, true))
	v.add_child(label(name_, 28, SOFT, null, true))
	return p

static func one(s: String, size: int, w: float, c: Color = CREAM, f: Font = null, center: bool = true) -> Label:  # chữ luôn nằm gọn một dòng: dài quá thì nhỏ bớt
	var q := f if f else semi; var n := size
	while n > 20 and q.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, n).x > w: n -= 1
	return label(s, n, c, q, center)

const EDGE := 50.0  # hai đầu đá của nút, chữ không được lấn vào
static func snug(b: Button, v: Control) -> void:  # nội dung nút rộng quá thì hình và chữ cùng nhỏ lại cho vừa
	var fit := func() -> void:
		if not is_instance_valid(v): return
		var w := b.size.x - EDGE * 2.0; var need := v.get_combined_minimum_size().x
		if w <= 0.0 or need <= w: return
		var k := w / need * 0.98
		for n: Control in v.find_children("*", "Control", true, false):
			if n is Label: n.add_theme_font_size_override("font_size", int(n.get_theme_font_size("font_size") * k))
			elif n is TextureRect: n.custom_minimum_size *= k
			elif n is BoxContainer: n.add_theme_constant_override("separation", int(n.get_theme_constant("separation") * k))
	b.resized.connect(fit); b.ready.connect(fit, CONNECT_DEFERRED)  # lúc đổi cỡ có khi chữ bên trong chưa tính xong

static func outlined(l: Label, w: int = 10) -> Label:
	l.add_theme_constant_override("outline_size", w); l.add_theme_color_override("font_outline_color", Color("#18211e"))
	return l

static func bar(c: Control, r: Rect2, k: float, fill: String) -> void:  # khung đá đầu nhọn + ruột màu
	c.draw_style_box(skin("bar", Vector2(30, 0), Vector2.ZERO), r)
	if k > 0.0:
		var g := Rect2(r.position + r.size * Vector2(0, 0.2) + Vector2(14, 0), Vector2(r.size.x - 30, r.size.y * 0.6)); g.size.x = maxf(36.0, g.size.x * clampf(k, 0, 1)); c.draw_style_box(skin(fill, Vector2(16, 0), Vector2.ZERO), g)

static func icon_button(ic: String, cb: Callable, s: float = TOUCH) -> Button:
	var b := Button.new(); b.icon = Data.icon(ic) if ic != "" else null; b.expand_icon = true; b.custom_minimum_size = Vector2(s, s); b.flat = true; b.focus_mode = Control.FOCUS_NONE; b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	for k: String in ["normal", "hover", "pressed"]:
		b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
	b.pressed.connect(func() -> void: Audio.sfx("ui_bam", 0.7); cb.call())
	return b

static func row(gap: int = 18) -> HBoxContainer:
	var h := HBoxContainer.new(); h.add_theme_constant_override("separation", gap); h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return h

static func col(gap: int = 18) -> VBoxContainer:
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", gap); v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return v

static func gap() -> Control:
	var c := Control.new(); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c

static func cost_row(cost: Dictionary) -> HFlowContainer:  # có / cần; thiếu thì vừa đỏ vừa ghi "thiếu"
	var h := HFlowContainer.new(); h.add_theme_constant_override("h_separation", 16); h.mouse_filter = Control.MOUSE_FILTER_IGNORE; h.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for k: String in cost:
		var r := row(4); var ok := Progress.have(k) >= int(cost[k]); r.add_child(icon(Data.RES_ICON[k], 46))
		r.add_child(label("%s/%d" % [TurtleHud._short(Progress.have(k)), int(cost[k])] + ("" if ok else " thiếu"), 29, CREAM if ok else Color("#ff9a8c"), bold)); h.add_child(r)
	return h

static var thu_le := Vector4.ZERO  # test đặt để giả máy tai thỏ; game thật luôn để trống
static func safe(root: Control) -> Vector4:  # lề an toàn: trái, trên, phải, dưới theo toạ độ canvas
	if thu_le != Vector4.ZERO: return thu_le
	var win := Vector2(DisplayServer.window_get_size()); var sa := DisplayServer.get_display_safe_area(); var k := root.get_viewport_rect().size.x / maxf(1.0, win.x)
	if not OS.has_feature("mobile") or sa.size.x <= 0:
		return Vector4(0, 0, 0, 0)
	return Vector4(sa.position.x, sa.position.y, maxf(0, win.x - sa.end.x), maxf(0, win.y - sa.end.y)) * k
