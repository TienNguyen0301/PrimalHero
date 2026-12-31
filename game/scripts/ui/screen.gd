class_name Screen
extends Control
## Khung chung theo ui_screens_board: ví trên cùng, bảng tiêu đề đá sừng, khung đá rêu, thanh tab dưới. Mở là tạm dừng trận.
signal closed
signal go(tab: String)
const TABS := [["hero", "hero", "Hero"], ["inventory", "bag", "Túi đồ"], ["craft", "hammer", "Chế tạo"], ["quests", "quest", "Nhiệm vụ"]]
const TABS_RUA := [["hero", "hero", "Nhân vật"], ["turtle", "turtle", "Cự thú"], ["village", "village", "Làng"], ["journey", "map", "Bản đồ"], ["shop", "shop", "Cửa hàng"]]
const MAX_W := 1080.0
const TOP := {"plaque": ["scr_top", 495.0, 268.0, 418.0], "plaque_green": ["scr_top_green", 697.0, 455.0, 625.0], "plaque_red": ["scr_top_red", 654.0, 395.0, 565.0]}  # ảnh, cao, mép trên và dưới của vùng chữ
static var swap: bool = false  # đang đổi tab: màn mới hiện liền, không mờ dần, khỏi chớp
var body: VBoxContainer
var panel: Control
var can_close: bool = true
var solid: bool = false  # nền che kín màn hình: phía sau khỏi cần vẽ
var top: Control            # phần đứng yên phía trên vùng cuộn, chỉ màn Lưng Rùa
var top_h: float = 0.0
var wallet: bool = true     # hiện hai ô tiền trên dải đầu
var coins: Array = ["wood", "stone"]  # hai thứ hiện dưới tên thẻ nhỏ

func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; theme = UiKit.theme(); set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_STOP

## Khung đá cắt từ concept: phần đầu có bảng tiêu đề, giữa kéo giãn, đáy đá rêu. full: cao hết màn, có ví và 4 tab. Không full: cao vừa nội dung.
func frame(t: String, ic: String, full: bool = true, tab: String = "", tone: String = "plaque") -> void:
	solid = full
	if full and tab != "none" and Progress.mode == "rua":
		_frame_rua(t, ic, tab)
		return
	if not full and Progress.mode == "rua":
		_frame_pop(t, ic, tab, tone)
		return
	var bg := ColorRect.new(); bg.color = Color(0.03, 0.05, 0.045, 1.0 if full else 0.72); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := minf(MAX_W, vs.x); var tp: Array = TOP[tone]; var nav := full and tab != "none"; var bn := "scr_bot" if nav else "scr_bot_short"; var bh := 537.0 if nav else 298.0
	panel = Control.new(); panel.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(panel); panel.size = Vector2(w, vs.y - sa.y - sa.w); panel.position = Vector2((vs.x - w) * 0.5, sa.y)
	panel.draw.connect(func() -> void:
		var h := panel.size.y; panel.draw_texture_rect(Data.tex("kit/scr_mid"), Rect2(0, tp[1] - 2, w, h - tp[1] - bh + 4), false); panel.draw_texture_rect(Data.tex("kit/" + tp[0]), Rect2(0, 0, w, tp[1]), false); panel.draw_texture_rect(Data.tex("kit/" + bn), Rect2(0, h - bh, w, bh), false))
	var l := UiKit.outlined(UiKit.label(t.to_upper(), 40, UiKit.CREAM, UiKit.title, true), 16); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.position = Vector2(230, tp[2]); l.size = Vector2(w - 460, tp[3] - tp[2]); var fs := 96
	while fs > 40 and UiKit.title.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - 500:
		fs -= 4
	l.add_theme_font_size_override("font_size", fs); panel.add_child(l)
	if ic != "" and tone == "plaque":
		var i := UiKit.icon(ic, 176); i.position = Vector2(w * 0.5 - 77, 112); i.size = Vector2(176, 176); panel.add_child(i)
	if tab != "none":
		var x := 178.0
		for k: String in (["wood", "stone"] if Progress.mode == "rua" else ["gold", "gem"]):
			var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(Color("#0b1310"), 26, 3, Color("#39423c"), 4)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.position = Vector2(x, 36); p.custom_minimum_size = Vector2(340, 84); panel.add_child(p); var r := UiKit.row(14); p.add_child(r); r.add_child(UiKit.icon(Data.RES_ICON[k], 74)); r.add_child(UiKit.label(str(Progress.have(k)), 44, UiKit.CREAM, UiKit.bold)); x += 362
	if full and can_close:
		var c := UiKit.icon_button("close", close, 132); c.position = Vector2(w - 156, 14); panel.add_child(c)
	body = UiKit.col(20); body.size_flags_horizontal = Control.SIZE_EXPAND_FILL; var y0: float = tp[3] + (50.0 if tone == "plaque" else 90.0); var pad := 52.0
	if not full:
		var box := ScrollContainer.new(); box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; box.position = Vector2(pad, y0); box.size = Vector2(w - pad * 2, 0); panel.add_child(box); box.add_child(body)
		var fit := func() -> void:  # cao vừa nội dung; dài hơn màn hình thì cuộn chứ không tràn ra ngoài
			var need := ceilf(body.get_combined_minimum_size().y); var room := vs.y - sa.y - sa.w - y0 - 176.0; box.size.y = minf(need, room); box.clip_contents = need > room
			panel.size.y = maxf(tp[1] + bh, y0 + box.size.y + 176.0); panel.position.y = maxf(sa.y, (vs.y - panel.size.y) * 0.5); panel.queue_redraw()
		body.minimum_size_changed.connect(fit); fit.call_deferred()
		return
	var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.position = Vector2(pad, y0); sc.size = Vector2(w - pad * 2, panel.size.y - y0 - (356.0 if nav else 120.0)); panel.add_child(sc); sc.add_child(body)
	if not nav:
		return
	var n := UiKit.row(14); n.position = Vector2(40, panel.size.y - 292); n.size = Vector2(w - 80, 246); panel.add_child(n)
	for q: Array in (TABS_RUA if Progress.mode == "rua" else TABS):
		var on: bool = q[0] == tab; var b := UiKit.tab_button(on, func() -> void: go.emit(q[0])); b.disabled = on; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; n.add_child(b)
		var v := UiKit.col(0); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(v); var i := UiKit.icon(q[1], 132); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(i); v.add_child(UiKit.label(q[2].to_upper(), 33, UiKit.CREAM, UiKit.bold, true))

## Khung gọn của chế độ Lưng Rùa: một dải tên và ví phía trên, năm tab dưới đáy, chừa chỗ cho nội dung.
func _frame_rua(t: String, ic: String, tab: String) -> void:
	var bg := ColorRect.new(); bg.color = Color("#16211c"); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := minf(MAX_W, vs.x); panel = Control.new(); panel.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(panel); panel.size = Vector2(w, vs.y - sa.y - sa.w); panel.position = Vector2((vs.x - w) * 0.5, sa.y); var h := panel.size.y
	panel.draw.connect(func() -> void: panel.draw_texture_rect(Data.tex("kit4/header_bar"), Rect2(0, 0, w, 156), false); panel.draw_texture_rect(Data.tex("kit4/nav_slim"), Rect2(0, h - NAV_H, w, NAV_H), false))
	var i := UiKit.icon(ic, 104); i.position = Vector2(26, 22); i.size = Vector2(104, 104); panel.add_child(i); var l := UiKit.outlined(UiKit.label(t, 60, UiKit.CREAM, UiKit.title), 14); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.position = Vector2(144, 20); l.size = Vector2(300, 112); panel.add_child(l)
	var x := w - 160.0
	for k: String in ([] if not wallet else ["stone", "wood"] if tab in ["village", "jobs"] else ["gem", "gold"]):
		if HudGate.young() and k in ["gold", "gem"]: continue
		x -= 242.0; var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.pill()); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.position = Vector2(x, 38); p.custom_minimum_size = Vector2(236, 80); panel.add_child(p); _plus(k, p.position); var r := UiKit.row(6); p.add_child(r); r.add_child(UiKit.icon(Data.RES_ICON[k], 66)); _roll(r, k)
	if can_close: var c := UiKit.icon_button("close", close, 132); c.position = Vector2(w - 146, 10); panel.add_child(c)
	top = Control.new(); top.position = Vector2(40, 170); top.size = Vector2(w - 80, top_h); top.mouse_filter = Control.MOUSE_FILTER_IGNORE; panel.add_child(top)
	body = UiKit.col(18); body.size_flags_horizontal = Control.SIZE_EXPAND_FILL; var y0 := 170.0 + top_h + (12.0 if top_h > 0.0 else 0.0); var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; sc.position = Vector2(40, y0); sc.size = Vector2(w - 80, h - y0 - NAV_H + 10); panel.add_child(sc); sc.add_child(body)
	var n := nav(panel, w, h, tab, func(q: String) -> void: go.emit(q))
	if Progress.gift_ready(): badge(n.get_node("tab_shop"), "!")
	if int(Progress.s.sp) > 0: badge(n.get_node("tab_hero"), "!")
	if Progress.tg_ready() > 0: badge(n.get_node("tab_turtle"), "!")

var _seen := {}  # số tiền đang hiện trên dải đầu, giữ qua các lần dựng lại màn
func _roll(r: Control, k: String) -> void:  # mua xong thì số chạy dần tới số mới, không nhảy một phát
	var to := Progress.have(k); var from := float(_seen.get(k, to)); var l := UiKit.label(TurtleHud._short(roundi(from)), 36 if TurtleHud._short(maxi(to, roundi(from))).length() < 5 else 32, UiKit.CREAM, UiKit.bold); l.name = "sum_" + k; r.add_child(l); _seen[k] = from
	if roundi(from) == to: return
	var t := l.create_tween().set_parallel(); t.tween_method(func(v: float) -> void: _seen[k] = v; l.text = TurtleHud._short(roundi(v)), from, float(to), clampf(absf(to - from) * 0.02, 0.45, 0.9)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	l.modulate = Color("#ffb0a2") if to < from else Color("#ffe27a"); t.tween_property(l, "modulate", Color.WHITE, 0.3).set_delay(0.5)
func _plus(k: String, at_: Vector2) -> void:  # dấu cộng mở quầy Nạp, chỉ có ở Vỏ Sò và Ngọc
	if k not in ["gold", "gem"] or k == "gem" and not bool(Data.shop.sell): return  # tắt mua gói thì Ngọc chỉ kiếm bằng chơi
	if Progress.mode == "rua" and bool(Data.shop.sell) and not Tribe.done(): return  # đang bán gói thì chưa hạ trùm đầu chưa dẫn vào quầy Nạp
	var ad := UiKit.icon_button("", func() -> void: go.emit("topup"), 80); ad.name = "plus_" + k; ad.position = at_; ad.size = Vector2(236, 80); panel.add_child(ad); ad.draw.connect(func() -> void: UiKit.plus(ad, Vector2(206, 40), 19.0))

## Hàng 5 nút điều hướng, nằm trong khung đá nav_slim ở đáy. Màn chơi và các màn mở ra dùng chung nên thanh đứng yên một chỗ.
const NAV_H := 196.0
static func nav(p: Control, w: float, h: float, tab: String, cb: Callable) -> HBoxContainer:
	var up := 8.0 if B4x.on("hud") else 0.0  # hình tab cao 126, vùng chạm cao thêm 8 cho đủ 48 dp
	var n := UiKit.row(8); n.position = Vector2(58, h - 162 - up); n.size = Vector2(w - 116, 126 + up); p.add_child(n)
	for q: Array in TABS_RUA:
		var on: bool = q[0] == tab; var b := UiKit.tab_button(on, cb.bind(q[0]), "nav"); b.disabled = on; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.name = "tab_" + q[0]; n.add_child(b)
		if not HudGate.tab(q[0]): b.visible = false; b.disabled = true  # ba ngày đầu: tab chưa mọc thì không có mặt, các tab còn lại dàn đều
		if up > 0.0:
			for k: String in ["normal", "hover", "pressed", "disabled"]:
				var sb := b.get_theme_stylebox(k) as StyleBoxFlat
				if sb: sb.expand_margin_top = -up
		var v := UiKit.col(-4); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_top = up; v.offset_bottom = -4; v.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(v); var ti := UiKit.icon(q[1], 82); ti.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(ti); v.add_child(UiKit.outlined(UiKit.label(q[2], 26, UiKit.CREAM, UiKit.bold, true), 8))
	return n

## Bảng nhỏ của chế độ Lưng Rùa: khung góc xương V0.4, hình nhô lên mép trên, cao vừa nội dung.
func _frame_pop(t: String, ic: String, tab: String, tone: String) -> void:
	var bg := ColorRect.new(); bg.color = Color(0.03, 0.05, 0.045, 0.72); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := minf(MAX_W, vs.x) - 40.0; var up := 96.0; panel = Control.new(); panel.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(panel); panel.size = Vector2(w, 600); panel.position = Vector2((vs.x - w) * 0.5, sa.y)
	panel.draw.connect(func() -> void: panel.draw_style_box(UiKit.k4("popup", Vector2(56, 56)), Rect2(0, up, w, panel.size.y - up)))
	if ic != "": var i := UiKit.icon(ic, 190); i.position = Vector2(w * 0.5 - 95, 0); i.size = Vector2(190, 190); panel.add_child(i)
	var l := UiKit.outlined(UiKit.label(t, 70, {"plaque_green": Color("#a8ec74"), "plaque_red": Color("#ff927c")}.get(tone, UiKit.CREAM), UiKit.title, true), 16); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.position = Vector2(50, 190); l.size = Vector2(w - 100, 90); panel.add_child(l); var y0 := 300.0
	if tab != "none":
		var x := w * 0.5 - 222.0
		for k: String in coins:
			var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.pill()); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.position = Vector2(x, y0); p.custom_minimum_size = Vector2(212, 80); panel.add_child(p); var r := UiKit.row(6); p.add_child(r); r.add_child(UiKit.icon(Data.RES_ICON[k], 66)); r.add_child(UiKit.label(TurtleHud._short(Progress.have(k)), 36, UiKit.CREAM, UiKit.bold)); x += 232.0
		y0 += 104.0
	_pop_body(y0)

func _pop_body(y0: float, low: float = 0.0) -> void:  # ruột thẻ nổi: cao vừa nội dung nhưng không thấp hơn low, dài quá màn hình thì cuộn
	var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := panel.size.x; body = UiKit.col(20); body.size_flags_horizontal = Control.SIZE_EXPAND_FILL; var bx := ScrollContainer.new(); bx.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; bx.position = Vector2(52, y0); bx.size = Vector2(w - 104, 0); panel.add_child(bx); bx.add_child(body)
	var fit := func() -> void:
		var need := maxf(low, ceilf(body.get_combined_minimum_size().y)); var room := vs.y - sa.y - sa.w - y0 - 80.0; bx.size.y = minf(need, room); bx.clip_contents = need > room; panel.size.y = y0 + bx.size.y + 64.0; panel.position.y = maxf(sa.y, (vs.y - panel.size.y) * 0.5); panel.queue_redraw()
	body.minimum_size_changed.connect(fit); fit.call_deferred()

## Thẻ người chơi có hai tab gắn trên mép: Người chơi và Cài đặt. Hai tab cao bằng nhau nên đổi qua lại thẻ đứng yên.
const DUO := [["profile", "Người chơi"], ["settings", "Cài đặt"]]
const DUO_H := 1004.0
func frame_duo(on: String) -> void:
	solid = false; var bg := ColorRect.new(); bg.color = Color(0.03, 0.05, 0.045, 0.72); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := minf(MAX_W, vs.x) - 40.0; var up := 92.0; panel = Control.new(); panel.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(panel); panel.size = Vector2(w, 600); panel.position = Vector2((vs.x - w) * 0.5, sa.y)
	panel.draw.connect(func() -> void: panel.draw_style_box(UiKit.k4("popup", Vector2(56, 56)), Rect2(0, up, w, panel.size.y - up)))
	for i in 2:
		if HudGate.young() and DUO[i][0] == "profile": continue
		var q: Array = DUO[i]; var sel: bool = q[0] == on; var b := UiKit.tab_button(sel, func() -> void: go.emit(q[0])); b.name = "sec_" + q[0]; b.disabled = sel; b.position = Vector2(w * 0.5 - 385.0 + 390.0 * i, 0); b.size = Vector2(380, 118); panel.add_child(b)
		for k: String in ["normal", "hover", "pressed", "disabled"]: b.add_theme_stylebox_override(k, UiKit.k4("tab_on" if sel else "tab_off", Vector2(56, 40)))
		var l := UiKit.outlined(UiKit.label(q[1], 40, UiKit.CREAM if sel else UiKit.SOFT, UiKit.title, true), 12); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); b.add_child(l)
	_pop_body(up + 74.0, DUO_H); pop_x(close, up - 52.0)

func pop_x(cb: Callable, y: float = 112.0) -> void:  # nút đóng ở góc phải thẻ nổi
	var x := UiKit.icon_button("close", cb, 116); x.name = "X"; x.position = Vector2(panel.size.x - 132, y); panel.add_child(x)

func ad_button(t: String, cb: Callable) -> Button:  # nút nhận thưởng: hình quảng cáo đứng trước chữ; đã mua gỡ quảng cáo thì chỉ còn chữ
	var b := UiKit.button("", cb, UiKit.MOSS); b.custom_minimum_size = Vector2(0, 128); var r := UiKit.row(16); r.alignment = BoxContainer.ALIGNMENT_CENTER; r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); b.add_child(r)
	if not Tribe.no_ads(): var i := UiKit.icon("ad", 84); i.name = "ad"; i.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(i)
	r.add_child(UiKit.outlined(UiKit.label(t, 42, UiKit.CREAM, UiKit.bold), 10)); UiKit.snug(b, r); return b

func badge(b: Control, t: String, at_: Vector2 = Vector2(-52, -10)) -> void:  # chấm đỏ góc phải trên
	if t == "!": var i := UiKit.image("kit4/badge_new", Vector2(56, 56)); i.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); i.offset_left = at_.x - 2; i.offset_right = at_.x + 54; i.offset_top = at_.y; i.offset_bottom = at_.y + 56; b.add_child(i); return
	var l := UiKit.label(t, 29, Color.WHITE, UiKit.bold, true); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.add_theme_stylebox_override("normal", UiKit.box(UiKit.RED, 26, 4, UiKit.CREAM, 0)); l.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); l.offset_left = at_.x; l.offset_right = at_.x + 52; l.offset_top = at_.y; l.offset_bottom = at_.y + 52; b.add_child(l)

static var tap: Vector2  # chỗ vừa chạm trên màn, để hình tiền bay ra từ đúng nút
func _input(e: InputEvent) -> void:
	if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed: tap = e.position

func _ready() -> void:
	build(); _pass(body)
	if not swap: modulate.a = 0.0; create_tween().tween_property(self, "modulate:a", 1.0, 0.12)

func _pass(n: Node) -> void:  # nút trong vùng cuộn vẫn cho kéo để cuộn
	if n is BaseButton:
		n.mouse_filter = Control.MOUSE_FILTER_PASS
	for c in n.get_children():
		_pass(c)

func build() -> void: pass

func rebuild() -> void:
	for c in get_children():
		remove_child(c); c.queue_free()
	build(); _pass(body)

func close() -> void:
	closed.emit(); queue_free()

func card(on: bool = false, pad: float = 26.0) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.card_skin(on, pad)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return p

func head(t: String) -> void:  # tiêu đề mục nhỏ trong khung
	body.add_child(plate(t))

func plate(t: String) -> Control:  # nhãn đá nhỏ giữa hai gạch, như "REWARDS" trong concept
	var r := UiKit.row(12); r.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		if i == 1:
			var p := PanelContainer.new(); var b := StyleBoxEmpty.new(); p.add_theme_stylebox_override("panel", b); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_child(UiKit.label(t.to_upper(), 34, UiKit.CREAM, UiKit.title, true)); r.add_child(p)
		else:
			var c := ColorRect.new(); c.color = Color("#5c6660"); c.custom_minimum_size.y = 4; c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; c.size_flags_vertical = Control.SIZE_SHRINK_CENTER; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.add_child(c)
	return r
func rewards(q: Dictionary, s: float = 150.0) -> HBoxContainer:
	var r := UiKit.row(14)
	for k: String in q:
		r.add_child(UiKit.tile(Data.RES_ICON[k], Data.RES_NAME[k], "×%d" % int(q[k]), s))
	return r

## Nút chưa bấm được vẫn chạm được: trông xám như nút khóa, chạm vào thì hiện dòng báo vì sao ngay trên nút.
func block(b: Button, why: String) -> Button:
	for c: Dictionary in b.pressed.get_connections(): b.pressed.disconnect(c.callable)
	b.disabled = false; b.set_meta("why", why); b.pressed.connect(func() -> void: warn(why, b))
	b.tree_entered.connect(func() -> void:
		var x := b.get_theme_stylebox("disabled"); var c := b.get_theme_color("font_disabled_color")
		for n: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(n, x)
		for n: String in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]: b.add_theme_color_override(n, c), CONNECT_ONE_SHOT)
	return b
func short(b: Button, cost: Dictionary) -> Button:  # thiếu tiền hoặc nguyên liệu thì báo thiếu bao nhiêu
	return b if Progress.can_pay(cost) else block(b, lack_text(cost))
static func lack_text(cost: Dictionary) -> String:
	var a: Array[String] = []
	for k: String in cost:
		var n := int(cost[k]) - Progress.have(k)
		if n > 0: a.append("%d %s" % [n, Data.RES_NAME[k]])
	return "Còn thiếu " + " và ".join(a)
func warn(t: String, at: Control) -> void:
	var old := get_node_or_null("warn")
	if old: remove_child(old); old.queue_free()
	Audio.sfx("ui_khong_duoc", 0.8); var vs := get_viewport_rect().size; var p := PanelContainer.new(); p.name = "warn"; p.add_theme_stylebox_override("panel", UiKit.box(Color("#7a2f27"), 28, 0, UiKit.CREAM, 26)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.z_index = 50; add_child(p)
	var l := UiKit.label(t, 38, UiKit.CREAM, UiKit.bold, true); p.add_child(l); var most := minf(vs.x, MAX_W) - 160.0
	if UiKit.bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x > most: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = most
	p.reset_size(); var r := at.get_global_rect(); var x := clampf(r.get_center().x - p.size.x * 0.5, (vs.x - MAX_W) * 0.5 + 24.0 if vs.x > MAX_W else 24.0, vs.x - p.size.x - 24.0); p.position = Vector2(x, maxf(r.position.y - p.size.y - 16.0, 24.0))
	var y := p.position.y; p.position.y = y + 18.0; var tw := p.create_tween(); tw.tween_property(p, "position:y", y, 0.12).set_ease(Tween.EASE_OUT); tw.tween_interval(1.8); tw.tween_property(p, "modulate:a", 0.0, 0.25); tw.tween_callback(p.queue_free)
