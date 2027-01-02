class_name Board
extends Screen
## Phần chung của màn Nhân vật và Cụ Rùa: ô viền màu theo bậc, bàn đứng 3D ở giữa, thẻ chi tiết khi chạm một món.
const RAR := ["Thường", "Hiếm", "Quý"]
var _pop: Control
var _pivot: Node3D
var _drag: bool = false
var tiers: bool = false  # màn có món tám bậc thì ô nào cũng mang dấu số bậc ở góc

static func hue(tier: int) -> Color: return UiKit.tier_hue(tier)

## Ô vuông: hình, cấp ở góc dưới, mũi tên xanh khi đủ tiền nâng. tier 0 = ô trống hoặc còn khoá.
func tile(ic: Texture2D, tier: int, lv: int, on: bool, own: bool, up: bool, cb: Callable, s: float, cap: String = "") -> Button:
	var b := Button.new(); b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = Vector2(s, s)
	var bc := UiKit.INK if not own or tier == 0 else UiKit.INK.lerp(hue(tier), 0.10 if tier in [1, UiKit.WP + 1] else 0.24); var r := int(s * 0.13); var bx := UiKit.box(bc, r, 0, UiKit.CREAM, 0); var pr := UiKit.box(bc.lightened(0.18), r, 0, UiKit.CREAM, 0)
	for k: String in ["normal", "hover", "disabled"]: b.add_theme_stylebox_override(k, bx)
	b.add_theme_stylebox_override("pressed", pr); b.pressed.connect(func() -> void: Audio.sfx("ui_bam", 0.7); cb.call())
	var i := UiKit.icon("lock", s * 0.70); i.texture = ic; i.position = Vector2(s * 0.15, s * (0.06 if cap != "" or lv > 0 else 0.15)); i.size = Vector2(s, s) * 0.70; b.add_child(i)
	if not own: i.modulate = Color(0.30, 0.36, 0.34)
	if own and tier > 0: b.add_child(UiKit.rarity(tier))
	if cap != "": var l := UiKit.outlined(UiKit.label(cap, 25, UiKit.SOFT if not own else UiKit.CREAM, UiKit.bold, true), 8); l.position = Vector2(0, s - 48); l.size = Vector2(s, 32); b.add_child(l)
	elif lv > 0: var l := UiKit.outlined(UiKit.label("Cấp %d" % lv, 27, UiKit.CREAM, UiKit.bold, true), 9); l.position = Vector2(0, s - 52); l.size = Vector2(s, 34); b.add_child(l)
	if up: _mark(b, "badge_up", Rect2(s - 50, 2, 48, 48))
	elif not own and tier > 0: _mark(b, "badge_lock", Rect2(s - 50, 4, 44, 44))
	var nb := tiers and tier > UiKit.WP
	if nb: var q := KitParts.Chip.new(tier - UiKit.WP, maxf(50.0, s * 0.34)); q.position = Vector2(-6, -6); b.add_child(q)
	if on: _mark(b, "badge_check", Rect2(s - 46, s - 48, 46, 46) if nb else Rect2(3, 3, 46, 46))
	return b
func _mark(b: Control, n: String, r: Rect2) -> void: var i := UiKit.image("kit4/" + n, r.size); i.stretch_mode = TextureRect.STRETCH_SCALE; i.position = r.position; i.size = r.size; b.add_child(i)

func grid(n: int, gap: int = 12) -> GridContainer:
	var g := GridContainer.new(); g.columns = n; g.add_theme_constant_override("h_separation", gap); g.add_theme_constant_override("v_separation", gap); g.mouse_filter = Control.MOUSE_FILTER_IGNORE; body.add_child(g); return g
func note(t: String) -> void: body.add_child(UiKit.wrap(UiKit.label(t, 30, UiKit.SOFT, null, true)))

var _stage: SubViewportContainer
var _look: String = ""   # dáng đang hiện trong khung 3D
func keep_stage(k: String) -> bool:  # đúng: dáng y như cũ, gắn lại khung đang có; sai: phải dựng khung mới
	if is_instance_valid(_stage):
		if k == _look and _stage.get_parent() == null: top.add_child(_stage); return true
		_stage.queue_free()
	_look = k; return false
func _exit_tree() -> void:
	if is_instance_valid(_stage) and _stage.get_parent() == null: _stage.queue_free()
func stage3d(r: Rect2, cam_at: Vector3, tilt: float, fov: float) -> SubViewport:  # khung nhìn 3D, kéo ngang để xoay
	var sc := SubViewportContainer.new(); sc.stretch = true; sc.position = r.position; sc.size = r.size; top.add_child(sc); _stage = sc; var vp := SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_2X; sc.add_child(vp); _pivot = Node3D.new(); vp.add_child(_pivot)
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#cfe0dc"); e.ambient_light_energy = 0.42; env.environment = e; vp.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-42, 32, 0); sun.light_energy = 0.98; vp.add_child(sun); var cam := Camera3D.new(); cam.fov = fov; cam.far = 200.0; cam.position = cam_at; cam.rotation_degrees.x = tilt; vp.add_child(cam)
	sc.mouse_filter = Control.MOUSE_FILTER_PASS; sc.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseMotion and ev.button_mask & MOUSE_BUTTON_MASK_LEFT or ev is InputEventScreenDrag: _pivot.rotation.y += ev.relative.x * 0.012; _drag = true)
	return vp

func panel_at(r: Rect2, bx: StyleBox) -> void:
	var p := Panel.new(); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.add_theme_stylebox_override("panel", bx); p.position = r.position; p.size = r.size; top.add_child(p)
func text_at(r: Rect2, t: String, s: int, c: Color = UiKit.CREAM, f: Font = null, center: bool = true) -> Label:
	var l := UiKit.outlined(UiKit.label(t, s, c, f if f else UiKit.bold, center), 10); l.position = r.position; l.size = r.size; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; top.add_child(l); return l

## Thẻ chi tiết. lines: [[chữ, số, màu]…]; acts: các nút dựng sẵn. Chạm ra ngoài là đóng.
var _quiet: bool = false  # thẻ mở lại ngay sau khi nâng cấp thì hiện liền, không nảy
func popup(ic: Texture2D, tier: int, nm: String, sub_: String, desc: String, lines: Array, acts: Array, mid: Control = null) -> void:
	shut_pop(); _pop = Control.new(); _pop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _pop.mouse_filter = Control.MOUSE_FILTER_STOP; add_child(_pop); var bg := ColorRect.new(); bg.color = Color(0.02, 0.03, 0.03, 0.66); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _pop.add_child(bg)
	bg.gui_input.connect(func(e: InputEvent) -> void:
		if not (e is InputEventMouseButton and e.pressed): return
		if _hot < 0 or Time.get_ticks_msec() - _hot < CALM: _hot = Time.get_ticks_msec() if _hot >= 0 else _hot
		else: shut_pop())
	_arm()
	var c := hue(tier); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.k4("popup", Vector2(56, 56), Vector2(58, 58))); p.mouse_filter = Control.MOUSE_FILTER_STOP; p.custom_minimum_size.x = 900; var all := Control.new(); all.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); all.mouse_filter = Control.MOUSE_FILTER_IGNORE; _pop.add_child(all); all.add_child(p); var v := UiKit.col(18); p.add_child(v)
	var r := UiKit.row(26); v.add_child(r); var bx := PanelContainer.new(); bx.add_theme_stylebox_override("panel", UiKit.box(UiKit.INK.lerp(c, 0.10 if tier in [0, 1, UiKit.WP + 1] else 0.24), 30, 0, UiKit.CREAM, 24)); bx.mouse_filter = Control.MOUSE_FILTER_IGNORE; bx.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; r.add_child(bx); var i := UiKit.icon("lock", 190); i.texture = ic; bx.add_child(i); var rf := Control.new(); rf.mouse_filter = Control.MOUSE_FILTER_IGNORE; bx.add_child(rf); var rr := UiKit.rarity(maxi(1, tier)); rf.add_child(rr); rr.offset_left = -24; rr.offset_top = -24; rr.offset_right = 24; rr.offset_bottom = 24
	var t := UiKit.col(0); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; t.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(t); t.add_child(UiKit.wrap(UiKit.label(nm, 52, c, UiKit.title))); t.add_child(UiKit.label(sub_, 34, UiKit.CREAM, UiKit.bold)); t.add_child(UiKit.wrap(UiKit.label(desc, 32, UiKit.SOFT)))
	for q: Array in lines:
		var h := UiKit.row(12); v.add_child(h); h.add_child(UiKit.label(q[0], 34, UiKit.SOFT)); var val := UiKit.label(q[1], 36, q[2], UiKit.bold)
		if UiKit.bold.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x > 560.0: UiKit.wrap(val).size_flags_horizontal = Control.SIZE_EXPAND_FILL; val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT  # câu dài không xuống dòng thì đẩy thẻ rộng ra, nút X lọt ngoài màn
		else: h.add_child(UiKit.gap())
		h.add_child(val)
	if mid: v.add_child(mid)
	var b := UiKit.row(16); v.add_child(b)
	for a: Control in acts: a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_child(a)
	var x := UiKit.icon_button("close", shut_pop, 110); x.name = "X"; all.add_child(x)  # dấu X nằm chung khối với thẻ nên hiện và nở cùng lúc
	var fit := func() -> void:
		if _pop == null or not is_instance_valid(p): return
		p.reset_size(); p.position = (_pop.size - p.size) * 0.5; x.position = p.position + Vector2(p.size.x - 84, -30); all.pivot_offset = _pop.size * 0.5
	p.minimum_size_changed.connect(fit); fit.call_deferred()
	if not _quiet: all.scale = Vector2(0.92, 0.92); all.modulate.a = 0.0; var tw := all.create_tween().set_parallel(); tw.tween_property(all, "scale", Vector2.ONE, 0.12); tw.tween_property(all, "modulate:a", 1.0, 0.10)
	_quiet = false
const CALM := 350  # đang bấm dồn trên thẻ mà lỡ trúng nền thì bỏ qua; ngừng tay chừng này mili giây rồi chạm ra ngoài mới đóng
var _hot: int = -1  # lúc thẻ xếp xong chỗ, -1 là chưa xong
func _arm() -> void:  # thẻ mới dựng cần hai khung hình mới nằm đúng chỗ, cú bấm rơi vào lúc đó không được tính là chạm ra ngoài
	_hot = -1; var mine := _pop
	for i in 2: await get_tree().process_frame
	if is_instance_valid(mine) and mine == _pop: _hot = Time.get_ticks_msec()
func shut_pop() -> void:
	if _pop and is_instance_valid(_pop): _pop.queue_free()
	_pop = null

func pay_button(t: String, cost: Dictionary, cb: Callable, tone: Color = UiKit.AMBER) -> Button:  # nút có giá: hình tiền và số nằm ngay trên nút
	var b := UiKit.button("", cb, tone); b.custom_minimum_size = Vector2(0, 150); short(b, cost); var v := UiKit.col(-6); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(v); v.add_child(UiKit.outlined(UiKit.label(t, 38, UiKit.CREAM, UiKit.bold, true)))
	var r := UiKit.row(6); r.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(r)
	for k: String in cost: r.add_child(UiKit.icon(Data.RES_ICON[k], 50)); r.add_child(UiKit.outlined(UiKit.label(str(int(cost[k])), 36, UiKit.CREAM if Progress.have(k) >= int(cost[k]) else Color("#ffb0a2"), UiKit.bold)))
	UiKit.snug(b, v); return b
func evolve_button(id: String, cb: Callable) -> Button:  # nút Tiến hoá: chưa hạ trùm thì vẫn bấm được, báo phải hạ con nào
	var w := Progress.evolve_wait(id); var b := pay_button("Tiến hoá", Progress.evolve_cost(id), cb); b.name = "tien_hoa"; return b if w == "" else block(b, "Hạ %s để lên bậc %d" % [w, Progress.tier(id) + 1])
func big_button(t: String, cb: Callable, tone: Color = UiKit.MOSS, off: bool = false) -> Button:
	var b := UiKit.button(t, cb, tone); b.custom_minimum_size = Vector2(0, 150); b.disabled = off; return b

func rebuild() -> void:  # giữ nguyên chỗ đang cuộn, góc xoay và cả khung 3D: không dựng lại nên nhân vật không chớp
	if is_instance_valid(_stage) and _stage.get_parent(): _stage.get_parent().remove_child(_stage)
	var y := (body.get_parent() as ScrollContainer).scroll_vertical; var yaw := _pivot.rotation.y if _pivot else 0.0; _pop = null; super()
	if _pivot: _pivot.rotation.y = yaw
	await get_tree().process_frame
	if is_instance_valid(body): (body.get_parent() as ScrollContainer).scroll_vertical = y
