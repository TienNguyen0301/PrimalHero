class_name JourneyMapScreen
extends Screen
## Bản đồ hành trình của một chương: nhà cũ chìm khói ở dưới, đường mòn đi lên qua từng nơi, cửa hang mờ sương và Đất Xanh xa tít ở trên. Cự thú đứng ở nơi hôm nay.
## Mọi tên, số nơi, câu chữ đọc từ Journey. Nền ghép từ ảnh các chặng của màn Bản đồ cũ nên đường mòn khớp nhau sẵn (RouteMap).
## mode: "first" (mở đầu) và "move" (mỗi sáng) tự chạy rồi TỰ ĐÓNG, chạm là đóng ngay; "view" chỉ xem, chạm một nơi đã qua để đọc nhật ký; "end" hết bản thử.
## Không đọc chữ vẫn hiểu: Cụ phủ sương đi về phía Đá Tim sáng ấm có bóng trùm canh; nơi kế là cảnh nhỏ dựng từ model thật.
const FAR := 320.0    # dải Đất Xanh trên cùng, tính theo đơn vị ảnh (rộng 1000)
const CAVE := 380.0   # cửa hang mờ sương
const WOOD := 1100.0  # rừng của chương
const HOME := 520.0   # nhà cũ và khoảng trống cho bảng dưới đáy
const Y1 := FAR + CAVE
const TALL := Y1 + WOOD + HOME
const BEATS := {"first": [0.6, 1.7, 0.9], "move": [0.2, 1.3, 0.6]}  # đứng yên, đi, nán lại rồi tự đóng (giây)
const BACKWAY := 210.0  # mở đầu cự thú xuất phát cách nơi đầu chừng này
var mode: String = "view"
var t: float = 0.0
var walking: bool = false
var _z: float = 1.0
var _cam: float = 0.0      # mép trên khung nhìn, đơn vị ảnh
var _map: Control
var _foot: Control
var _head: Control
var _from: float = 0.0     # quãng đường lúc bắt đầu đi
var _to: float = 0.0       # quãng đường nơi hôm nay
var _s: float = 0.0        # quãng đường hiện tại
var _way: Curve2D          # nhà cũ → các nơi trong rừng → cửa hang
var _at_len: Array = []    # quãng đường tới từng nơi
var _drag: bool = false
var _moved: float = 0.0    # quãng ngón tay đã kéo, để phân biệt chạm với kéo
var _panned: bool = false
var _ox: float = 0.0       # lề trái khi phải thu nhỏ bản đồ cho vừa màn thấp
var _diary: Control

func auto() -> bool: return BEATS.has(mode)
## Ba ngày đầu bản đồ chỉ kể chuyện đã tới: nơi đã qua và nơi hôm nay. Không Đá Tim, không bóng trùm, không tên nơi kế (trừ màn hết bản thử, mở sau đêm cuối).
func shy() -> bool: return HudGate.young() and mode != "end"
func build() -> void:
	wallet = false; solid = true; _make_way()
	if HudGate.lite() and mode != "end":  # ngày 1 không có bản đồ nào cả: đóng ngay, việc xếp sau vẫn chạy
		visible = false; walking = false; mode = "view"; body = UiKit.col(0); add_child(body); set_process(false); close.call_deferred(); return
	var vs := get_viewport_rect().size; _z = vs.x / 1000.0; var i := Journey.at() - 1; var n := _at_len.size()
	_to = float(_at_len[clampi(i, 0, n - 1)]); _from = _to
	if mode == "first": _from = maxf(0.0, _to - BACKWAY)
	elif mode == "move": _from = float(_at_len[clampi(i - 1, 0, n - 1)]) if i > 0 else maxf(0.0, _to - BACKWAY)
	walking = auto(); t = 0.0 if walking else 99.0; _s = _from if walking else _to; can_close = mode != "end"
	var bg := ColorRect.new(); bg.color = Color("#0f1a14"); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	_map = Control.new(); _map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _map.mouse_filter = Control.MOUSE_FILTER_IGNORE; _map.draw.connect(_draw_map); add_child(_map)
	_build_head(); _build_foot(); body = UiKit.col(0); add_child(body)
	_frame()

func _make_way() -> void:
	_way = Curve2D.new(); _way.bake_interval = 6.0; _at_len = []
	var home := RouteMap.curve(2); var hl := home.get_baked_length(); var wood := RouteMap.curve(0); var wl := wood.get_baked_length(); var cave := RouteMap.curve(1)
	for i in 12: var p := home.sample_baked(hl - 300.0 + 300.0 * i / 12.0); _way.add_point(p + Vector2(0, Y1 + WOOD))  # đoạn đường rời nhà cũ
	var n := Journey.stops().size(); var k := 0
	for i in 161:  # đường rừng; nhớ quãng tại mỗi nơi dừng
		var l := wl * i / 160.0; _way.add_point(wood.sample_baked(l) + Vector2(0, Y1))
		while k < n and l >= lerpf(70.0, wl - 140.0, float(k) / maxi(1, n - 1)) - 0.01: _at_len.append(_way.get_baked_length()); k += 1
	for i in range(1, 13): var p := cave.sample_baked(cave.get_baked_length() * 0.14 * i / 12.0); _way.add_point(Vector2(p.x, Y1 - (WOOD - p.y)))

static func view_of(day: int) -> Rect2:  # mảnh ảnh rừng quanh nơi dừng của ngày này, để tổng kết đêm cho xem trước
	var c := RouteMap.curve(0); var n := Journey.stops().size(); var p := c.sample_baked(lerpf(70.0, c.get_baked_length() - 140.0, clampf(float(day - 1) / maxi(1, n - 1), 0.0, 1.0)))
	return Rect2(clampf(p.x - 150.0, 0.0, 700.0), clampf(p.y - 150.0, 0.0, 800.0), 300, 300)
func spot(i: int) -> Vector2: return _way.sample_baked(float(_at_len[clampi(i, 0, _at_len.size() - 1)]))  # chỗ nơi thứ i (từ 0), đơn vị ảnh
func turtle_at() -> Vector2: return _way.sample_baked(_s)
func _head_h() -> float: return _head.position.y + _head.size.y + 20.0 if _head else 360.0
func _low() -> float: return (_foot.position.y if _foot else get_viewport_rect().size.y - 420.0) - 20.0
func _cam_max() -> float: return maxf(0.0, TALL - (_low() + 100.0) / _z)  # mép dưới bản đồ được chui dưới bảng, để cự thú ở nơi đầu tiên không bị bảng che
func _glow_at(p: Vector2, r: float) -> void: _map.draw_texture_rect(JourneyScreen._soft(), Rect2(p - Vector2(r, r) * _z, Vector2(r, r) * 2.0 * _z), false, Color(1.0, 0.82, 0.42, 0.7))  # vũng sáng mềm, không vòng kẻ
func _frame() -> void:  # cả chặng rừng, từ chỗ đang đứng tới Đá Tim, gọn giữa hai bảng: nhìn một cái thấy đích
	var vs := get_viewport_rect().size; var top_ := _head_h(); var low := _low()
	var a := spot(_at_len.size() - 1).y - 250.0; var b := spot(0).y + 190.0
	if shy(): a = spot(Journey.at() - 1).y - 330.0; b = maxf(b, a + 900.0)
	_z = minf(vs.x / 1000.0, maxf(200.0, low - top_) / maxf(1.0, b - a)); _ox = (vs.x - 1000.0 * _z) * 0.5
	_cam = clampf((a + b) * 0.5 - (top_ + low) * 0.5 / _z, 0.0, _cam_max())

func _build_head() -> void:
	var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := minf(MAX_W, vs.x); var x := (vs.x - w) * 0.5; var C: Dictionary = Journey.chapter()
	var scrim := Control.new(); scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(scrim)
	_head = UiKit.col(10); _head.position = Vector2(x + 44, 30 + sa.y); _head.size = Vector2(w - 88, 0); add_child(_head)
	var name_ := NoRead.t(String(C.get("name", "")))  # khi có chữ cũng chỉ giữ tên chương, tên nơi
	if mode == "end": name_ = NoRead.t("Cảm ơn bạn đã chơi!")
	var h := UiKit.one(name_, 76, w - (240 if can_close else 88), UiKit.CREAM, UiKit.title, false); h.name = "title"; h.visible = name_ != ""; _head.add_child(UiKit.outlined(h, 14))
	if mode != "end" and not shy():  # hai hình nói thay hai câu: Cụ đang lạnh (need) → Đá Tim ở cuối đường (goal)
		var r := UiKit.row(14); r.alignment = BoxContainer.ALIGNMENT_CENTER; _head.add_child(r)
		var tu := UiKit.icon(StoryHud.beast_icon(), 100); tu.modulate = Color.WHITE.lerp(Color(0.55, 0.85, 1.6), _cold()); r.add_child(tu)
		var ice := UiKit.icon("ice", 84); ice.name = "need"; r.add_child(ice)
		r.add_child(_progress())
		var heart := UiKit.icon("heart_stone", 110); heart.name = "goal"; r.add_child(heart); r.add_child(UiKit.icon("fire", 80))
	scrim.draw.connect(func() -> void:
		var hh := _head.position.y + _head.size.y + 30.0; var a := Color(0.04, 0.07, 0.05, 0.985); var b := Color(0.04, 0.07, 0.05, 0.0)
		scrim.draw_rect(Rect2(0, 0, vs.x, hh - 40.0), a); scrim.draw_polygon(PackedVector2Array([Vector2(0, hh - 40), Vector2(vs.x, hh - 40), Vector2(vs.x, hh + 30), Vector2(0, hh + 30)]), PackedColorArray([a, a, b, b])))
	_head.resized.connect(scrim.queue_redraw)
	if can_close and mode == "view": var c := UiKit.icon_button("close", close, 144); c.name = "X"; c.position = Vector2(x + w - 164, 24 + sa.y); c.size = Vector2(144, 144); add_child(c)

func _progress() -> Control:  # đã đi được bao xa: mỗi nơi một chấm, nơi đã qua sáng, nơi đang ở to và nhấp nháy
	var n := Journey.at() if shy() else Journey.stops().size(); var c := Control.new(); c.name = "progress"; c.custom_minimum_size = Vector2(n * 46, 60); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	c.draw.connect(func() -> void:
		var at_ := Journey.at()
		for i in n:
			var p := Vector2(23 + i * 46, 30); var past := i + 1 < at_ or i + 1 == at_ and mode == "end"; var here := i + 1 == at_ and not past
			c.draw_circle(p, 19.0 if here else 13.0, Color(0.05, 0.06, 0.04, 0.8)); c.draw_circle(p, 15.0 if here else 9.0, Color("#ffd98a") if past or here else Color(0.62, 0.66, 0.62, 0.55))
			if here: c.draw_arc(p, 23.0, 0, TAU, 32, UiKit.CREAM, 4.0, true))
	return c

func _view(S: Dictionary, size_: Vector2i) -> Control:  # cảnh nhỏ dựng từ model thật: tường đá, cầu gãy, lồng nhốt người
	var sc := SubViewportContainer.new(); sc.name = "next_view"; sc.stretch = true; sc.custom_minimum_size = Vector2(size_); sc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var vp := SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_2X; sc.add_child(vp)
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#cfe0dc"); e.ambient_light_energy = 0.45; env.environment = e; vp.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-42, 32, 0); vp.add_child(sun)
	var box := AABB(Vector3(-0.5, 0, -0.5), Vector3(1, 1, 1))
	for q: Array in S.get("view", []):
		if String(q[0]) == "water":
			var w := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(float(q[4]), float(q[5])); w.mesh = pm; var m := StandardMaterial3D.new(); m.albedo_color = Color("#2f86b8"); m.roughness = 0.25; w.material_override = m; w.position = Vector3(q[1], 0.01, q[2]); w.rotation.y = deg_to_rad(float(q[3])); vp.add_child(w); continue
		var kind := String(q[0]).split("/"); var o: Node3D = Data.model(kind[0], kind[1]).instantiate(); vp.add_child(o); o.position = Vector3(q[1], 0, q[2]); o.rotation.y = deg_to_rad(float(q[3])); o.scale = Vector3.ONE * float(q[4]); Toon.apply(o, false, 0.9)
		var ap := Toon.anim(o)
		if ap and ap.has_animation("idle"): ap.play("idle")
		for mi: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false):
			var x := Transform3D.IDENTITY; var up: Node = mi
			while up != vp: x = (up as Node3D).transform * x; up = up.get_parent()
			box = box.merge(x * mi.get_aabb())
	var cam := Camera3D.new(); cam.fov = 30.0; vp.add_child(cam)
	var mid := box.get_center(); var r := maxf(box.size.x * 0.5, maxf(box.size.y * 0.75, box.size.z * 0.45)); var dir := Vector3(0.0, 0.42, 1.0).normalized()
	cam.position = mid + dir * (r / tan(deg_to_rad(15.0)) + box.size.z * 0.3); cam.basis = Basis.looking_at(-dir)
	return sc

func _build_foot() -> void:  # nơi kế tiếp bằng hình: cảnh nhỏ, thứ đang chờ → thứ đi tìm
	var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := minf(MAX_W, vs.x); var N := Journey.next(); var H := Journey.stop(); var S: Dictionary = N if not auto() and not N.is_empty() and not shy() else H  # sáng ra báo nơi hôm nay; xem lại hoặc hết bản thử thì báo nơi kế
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(Color(0.055, 0.095, 0.075, 0.96), 44, 0, UiKit.CREAM, 26)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; _foot = p; add_child(p)
	var v := UiKit.col(14); p.add_child(v)
	if not S.is_empty():
		var r := UiKit.row(24); v.add_child(r); r.add_child(_view(S, Vector2i(400, 290)))
		var c := UiKit.col(8); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; c.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(c)
		var nm := UiKit.one(NoRead.t(String(S.name)), 52, w - 540, UiKit.CREAM, UiKit.title, false); nm.name = "next_name"; nm.visible = not NoRead.on(); c.add_child(nm)
		var ic: Array = S.get("icons", [S.get("icon", "warn"), "target"])
		var line := UiKit.row(16); c.add_child(line)
		var wait := UiKit.icon(String(ic[0]), 128); wait.name = "next_wait"; line.add_child(wait); line.add_child(UiKit.icon("boot", 60))
		var seek := UiKit.icon(String(ic[1]), 128); seek.name = "next_seek"; line.add_child(seek)
	if not auto():  # tự đóng thì không bắt bấm nút
		var go_ := UiKit.button("Đóng" if mode == "view" else "Chơi lại từ đầu", _go, UiKit.AMBER); go_.name = "go"; go_.custom_minimum_size = Vector2(0, 152); v.add_child(go_)
	var x := (vs.x - w) * 0.5
	var fit := func() -> void:
		p.size = Vector2(w - 48, p.get_combined_minimum_size().y); p.position = Vector2(x + 24, vs.y - sa.w - p.size.y - 24.0)
	p.minimum_size_changed.connect(fit); fit.call_deferred(); p.size = Vector2(w - 48, 420); p.position = Vector2(x + 24, vs.y - sa.w - 444.0)

var _sure: bool = false
func _go() -> void:
	if walking: skip(); return
	if mode != "end": close(); return
	var b := _foot.find_child("go", true, false) as Button
	if not _sure: _sure = true; b.text = "Chạm lần nữa: xoá làng này"; return  # xoá bản lưu thì phải bấm hai lần # chu-thiet-yeu
	again()
func again() -> void:
	Progress.new_game(); get_tree().paused = false; get_tree().change_scene_to_file("res://scenes/boot/rua.tscn")

func skip() -> void:  # cự thú nhảy tới nơi hôm nay
	if not walking: return
	walking = false; _s = _to; _map.queue_redraw()
func dismiss() -> void:  # đoạn tự chạy: chạm là đóng ngay
	if not is_queued_for_deletion(): skip(); close()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if auto():
			if e.pressed: accept_event(); dismiss()
			return
		if e.pressed: _drag = true; _moved = 0.0
		elif _drag:
			_drag = false
			if _moved < 24.0 and mode == "view": _tap(e.position)
	elif e is InputEventMouseMotion and _drag:  # kéo lên xuống để ngó cả đường
		_moved += e.relative.length()
		if _moved >= 24.0:
			var vs := get_viewport_rect().size; _panned = true; _cam = clampf(_cam - e.relative.y / _z, 0.0, _cam_max()); _map.queue_redraw()

func _process(dt: float) -> void:
	t += dt
	if auto():
		var b: Array = BEATS[mode]
		if walking:
			var k := clampf((t - float(b[0])) / float(b[1]), 0.0, 1.0); _s = lerpf(_from, _to, smoothstep(0.0, 1.0, k))
			if k >= 1.0: skip()
		if t >= float(b[0]) + float(b[1]) + float(b[2]): dismiss()
	if _map and not _panned: _frame()
	if _map: _map.queue_redraw()

# ---------------- nhật ký: chỗ duy nhất có truyện dài, không bao giờ tự mở ----------------
func diary_of(d: int) -> Array:  # chỉ chuyện đã trải qua: ngày chưa tới thì trống, hôm nay chưa xong việc thì mới có lời mở đầu
	if d > Journey.at(): return []
	var l := Story.diary(d).filter(func(q: Array) -> bool: return q.size() < 3 or Story.ok(String(q[2])))
	if d < Journey.at() or mode == "end": return l
	var done := (Story.day(d).get("steps", []) as Array).all(func(q: Dictionary) -> bool: return not q.has("mark") or Story.flag(q.mark))
	return l if done else l.slice(0, 2)
func _tap(at_: Vector2) -> void:
	for i in mini(_at_len.size(), Journey.at()):
		if _p(spot(i)).distance_to(at_) < maxf(80.0, 110.0 * _z): open_diary(i + 1); return
func open_diary(d: int) -> void:
	var l := diary_of(d)
	if l.is_empty() or NoRead.on() or (_diary and is_instance_valid(_diary)): return
	var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := minf(MAX_W, vs.x) - 80.0
	_diary = Control.new(); _diary.name = "diary"; _diary.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_child(_diary)
	var bg := ColorRect.new(); bg.color = Color(0.02, 0.03, 0.03, 0.72); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _diary.add_child(bg)
	bg.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed: shut_diary())
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(Color(0.055, 0.095, 0.075, 0.98), 44, 3, UiKit.CREAM, 30)); _diary.add_child(p)
	var v := UiKit.col(18); p.add_child(v); v.add_child(UiKit.label(String(Story.day(d).get("place", "")), 52, UiKit.CREAM, UiKit.title, true))  # chu-thiet-yeu: nhật ký, chỉ mở khi tự chạm xem
	var sc := ScrollContainer.new(); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; v.add_child(sc)
	var rows := UiKit.col(22); rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(rows)
	for q: Array in l:
		var r := UiKit.row(18); rows.add_child(r); var im := UiKit.image(TurtleTalk.WHO[q[0]][1], Vector2(120, 120)); im.size_flags_vertical = Control.SIZE_SHRINK_BEGIN; r.add_child(im)
		var tx := UiKit.wrap(UiKit.label(String(q[1]), 38, UiKit.CREAM, UiKit.bold)); tx.custom_minimum_size.x = w - 240.0; tx.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(tx)  # chu-thiet-yeu: nhật ký, chỉ mở khi tự chạm xem
	var ok_ := UiKit.button("Đóng", shut_diary, UiKit.AMBER); ok_.name = "diary_close"; ok_.custom_minimum_size = Vector2(0, 152); v.add_child(ok_)
	var fit := func() -> void:
		var room := vs.y - sa.y - sa.w - 420.0; sc.custom_minimum_size.y = minf(rows.get_combined_minimum_size().y, room)
		p.size = Vector2(w, p.get_combined_minimum_size().y); p.position = Vector2((vs.x - w) * 0.5, maxf(sa.y + 20.0, (vs.y - p.size.y) * 0.5))
	rows.minimum_size_changed.connect(fit); fit.call_deferred(); p.minimum_size_changed.connect(fit)
func shut_diary() -> void:
	if _diary and is_instance_valid(_diary): _diary.queue_free(); _diary = null

# ---------------- vẽ ----------------
func _p(u: Vector2) -> Vector2: return Vector2(u.x * _z + _ox, (u.y - _cam) * _z)
func _img(k: int, y: float, sy: float, h: float, mod: Color) -> void:  # dải [sy, sy+h] của ảnh chặng k đặt ở độ cao y
	var tex := Data.tex("art/" + String(RouteMap.region(k).art)); _map.draw_texture_rect_region(tex, Rect2(_p(Vector2(0, y)), Vector2(1000, h) * _z), Rect2(0, sy, 1000, h), mod)
func _fade_band(y: float, h: float, a: Color, b: Color) -> void:
	_map.draw_polygon(PackedVector2Array([_p(Vector2(0, y)), _p(Vector2(1000, y)), _p(Vector2(1000, y + h)), _p(Vector2(0, y + h))]), PackedColorArray([a, a, b, b]))
func _label(u: Vector2, s: String, fs: int, c: Color, plate_: Color = Color(0.045, 0.08, 0.065, 0.86), side: int = 0) -> void:  # nhãn nền tối; side -1/1: nép trái/phải điểm neo
	s = NoRead.t(s)
	if s == "": return
	var f := UiKit.bold; var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 36.0; var p := _p(u); var x := p.x - w * 0.5 if side == 0 else (p.x if side > 0 else p.x - w)
	x = clampf(x, 12.0, maxf(12.0, _map.size.x - w - 12.0)); _map.draw_style_box(UiKit.box(plate_, int(fs * 0.7), 0), Rect2(x, p.y - fs * 0.86, w, fs * 1.62)); _map.draw_string(f, Vector2(x + 18, p.y + fs * 0.3), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)
func _disc(p: Vector2, r: float, fill: Color, rim: Color, width: float = 6.0) -> void:
	_map.draw_circle(p + Vector2(0, r * 0.14), r + 5.0, Color(0, 0, 0, 0.35)); _map.draw_circle(p, r, fill); _map.draw_arc(p, r, 0, TAU, 48, rim, width, true)
func _icon(n: String, p: Vector2, r: float, mod: Color = Color.WHITE) -> void: _map.draw_texture_rect(Data.icon(n), Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, mod)

func _draw_map() -> void:
	var now := Time.get_ticks_msec() * 0.001; var J: Dictionary = Journey.now(); var from: Dictionary = J.get("from", {}); var goal_: Dictionary = J.get("to", {})
	_img(4, 0.0, 130.0, FAR + 40.0, Color(0.93, 1.0, 0.95))                      # Đất Xanh
	_img(1, FAR, WOOD - CAVE, CAVE, Color(0.62, 0.62, 0.78))                      # hang: đáy ảnh nối đỉnh rừng
	_img(0, Y1, 0.0, WOOD, Color(0.92, 0.95, 0.90))                               # rừng
	_img(2, Y1 + WOOD, 0.0, HOME, Color(0.55, 0.40, 0.36))                        # nhà cũ cháy
	var mist := Color(0.80, 0.90, 0.95, 0.55); var none := Color(0.80, 0.90, 0.95, 0.0)
	_fade_band(FAR - 120.0, 120.0, none, mist); _fade_band(FAR, 160.0, mist, none)  # sương giữa Đất Xanh và hang
	var dark := Color(0.07, 0.10, 0.11, 0.94); var clear := Color(0.07, 0.10, 0.11, 0.0)  # hai phía cùng tan về một màu ở mép ảnh, khỏi lộ đường ghép
	_fade_band(Y1 - 170.0, 170.0, clear, dark); _fade_band(Y1, 190.0, dark, clear)
	var ash := Color(0.13, 0.09, 0.06, 0.94); var noash := Color(0.13, 0.09, 0.06, 0.0)
	_fade_band(Y1 + WOOD - 150.0, 150.0, noash, ash); _fade_band(Y1 + WOOD, 170.0, ash, noash)
	for i in 9:  # khói bốc lên từ nhà cũ
		var ph := fmod(now * 0.12 + i * 0.37, 1.0); var bx := 90.0 + fmod(i * 263.0, 860.0); var u := Vector2(bx + sin(now * 0.7 + i) * 24.0, Y1 + WOOD + 420.0 - ph * 330.0)
		_map.draw_circle(_p(u), (34.0 + 62.0 * ph) * _z, Color(0.16, 0.13, 0.12, 0.34 * sin(ph * PI)))
		if i < 5: _map.draw_circle(_p(Vector2(bx, Y1 + WOOD + 300.0 + fmod(i * 97.0, 160.0))), (16.0 + 4.0 * sin(now * 5.0 + i)) * _z, Color(1.0, 0.45, 0.15, 0.55))
	for i in 7:  # sương ở cửa hang
		var u := Vector2(fmod(i * 197.0 + now * 14.0, 1200.0) - 100.0, FAR + 190.0 + fmod(i * 71.0, 150.0)); _map.draw_circle(_p(u), (70.0 + fmod(i * 23.0, 40.0)) * _z, Color(0.82, 0.86, 0.96, 0.07))
	_trail()
	if not shy():
		_disc(_p(Vector2(500, 150)), 56.0 * _z, Color("#2f7a45"), Color("#bff29a")); _icon("flag", _p(Vector2(500, 148)), 46.0 * _z)
		_label(Vector2(500, 244), String(goal_.get("name", "")), int(46 * _z), Color("#d8ffb8"))
	var hm := _way.sample_baked(0.0); _disc(_p(hm), 46.0 * _z, Color("#4a2620"), Color("#e07a4a")); _icon(String(from.get("icon", "fire")), _p(hm), 40.0 * _z)
	_stops(now); _walker(now)

func _trail() -> void:
	var l := _s if shy() else _way.get_baked_length(); var d := 0.0
	while d < l:
		var u := _way.sample_baked(d); var done := d <= _s
		if u.y > FAR + 120.0:
			_map.draw_circle(_p(u), (13.0 if done else 10.0) * _z, Color(0.05, 0.06, 0.04, 0.55)); _map.draw_circle(_p(u), (9.0 if done else 6.0) * _z, Color("#ffd98a") if done else Color(0.96, 0.93, 0.84, 0.62))
		d += 34.0

func _cold() -> float: return BeastMood.cold_of(Journey.at(), BeastMood.got_day())

func _marks(s: Dictionary, u: Vector2) -> void:  # nơi đã qua: hình việc đã làm được
	var got: Array = (s.get("marks", []) as Array).filter(func(q: Array) -> bool: return Story.flag(q[0]))
	for i in got.size():
		var p := _p(u + Vector2((i - (got.size() - 1) * 0.5) * 66.0, 0)); _disc(p, 32.0 * _z, Color("#f6ebd6"), Color("#8a6a3a"), 3.0); _icon(String(got[i][1]), p, 27.0 * _z)

func _heart(u: Vector2, now: float) -> void:  # Đá Tim sáng ấm cuối đường, bóng trùm đứng canh trước nó
	var c := u + Vector2(0, -105); var beat := 0.5 + 0.5 * sin(now * 2.6)
	for i in 6: _map.draw_circle(_p(c), (230.0 - i * 34.0 + 12.0 * beat) * _z, Color(1.0, 0.62 + 0.05 * i, 0.22, 0.09 + 0.012 * i))
	for i in 10:  # tia nắng quay chậm
		var a := TAU * i / 10.0 + now * 0.25; var d := Vector2(cos(a), sin(a)); var side := Vector2(-d.y, d.x) * 16.0
		_map.draw_polygon(PackedVector2Array([_p(c + d * 70.0 + side), _p(c + d * 70.0 - side), _p(c + d * (205.0 + 25.0 * beat))]), PackedColorArray([Color(1, 0.8, 0.4, 0.55), Color(1, 0.8, 0.4, 0.55), Color(1, 0.8, 0.4, 0.0)]))
	_icon("heart_stone", _p(c + Vector2(0, -14)), 108.0 * _z * (1.0 + 0.05 * beat))
	_icon("fire", _p(c + Vector2(-112, 40)), 52.0 * _z * (1.0 + 0.1 * sin(now * 7.0)))  # đá này sưởi ấm được
	var tex := Data.tex("art/boss"); var sz := Vector2(230, 230.0 * tex.get_height() / tex.get_width()); var at_ := u + Vector2(92, -40)
	_map.draw_texture_rect(tex, Rect2(_p(at_ - sz * Vector2(0.53, 0.56)), sz * 1.07 * _z), false, Color(1.0, 0.16, 0.06, 0.9))  # viền đỏ
	_map.draw_texture_rect(tex, Rect2(_p(at_ - sz * Vector2(0.5, 0.52)), sz * _z), false, Color(0.09, 0.05, 0.08, 0.97))

func _stops(now: float) -> void:
	var l := Journey.stops(); var at_ := Journey.at()
	for i in range(l.size() - 1, -1, -1):
		var s: Dictionary = l[i]; var day_ := i + 1; var u := spot(i); var p := _p(u); var side := 1 if u.x < 500.0 else -1
		if shy() and day_ > at_: continue
		var past := day_ < at_ or day_ == at_ and mode == "end"; var here := day_ == at_ and not past; var next := day_ == at_ + 1 and not auto()  # tự chạy thì chỉ một nơi sáng: nơi đang đi tới
		if s.get("boss", false):
			_heart(u, now); _label(u + Vector2(-110, 40), String(s.name), int(34 * _z), Color("#ffd2c4"), Color(0.25, 0.07, 0.05, 0.9), -1)
		elif past:
			_disc(p, 34.0 * _z, Color("#3d6b34"), Color("#b6e68c")); _icon("check", p, 28.0 * _z)
			if day_ == at_: _marks(s, u + Vector2(0, 92)); continue  # cự thú đứng ngay đó, nhãn sẽ bị che
			var tp := turtle_at(); var near := absf(tp.x - u.x) < 460.0 and absf(tp.y - u.y) < 150.0
			if near: _label(u + Vector2(0, -126), String(s.name), int(29 * _z), UiKit.CREAM); _marks(s, u + Vector2(0, -66))
			else: _label(u + Vector2(52 * side, -16), String(s.name), int(29 * _z), UiKit.CREAM, Color(0.045, 0.08, 0.065, 0.86), side); _marks(s, u + Vector2(86 * side, 46))
		elif here:
			_glow_at(p, 104.0 + 10.0 * sin(now * 3.0))
			if walking: _disc(p, 52.0 * _z, Color("#2d4a38"), UiKit.AMBER, 7.0); _icon(String((s.get("icons", [s.icon]) as Array)[0]), p, 42.0 * _z)  # cự thú chưa tới: vẫn thấy đích
		elif next:
			var tu := turtle_at(); if tu.x > u.x and tu.x - u.x < 340.0 and absf(tu.y - u.y) < 200.0: side = -1  # cự thú đứng bên phải thì nhãn né sang trái
			_glow_at(p, 108.0 + 14.0 * sin(now * 3.0))
			var ic: Array = s.get("icons", [s.icon]); _disc(p, 52.0 * _z, Color("#2d4a38"), UiKit.AMBER, 7.0); _icon(String(ic[0]), p, 42.0 * _z); _label(u + Vector2(68 * side, 0), String(s.name), int(34 * _z), UiKit.AMBER, Color(0.045, 0.08, 0.065, 0.9), side)
			if mode == "end":  # có người bị nhốt đang gọi
				var q := _p(u + Vector2(72 * side, -82)); _disc(q, 46.0 * _z, Color("#f6ebd6"), Color("#c2502f"), 5.0); _icon("heart", q, 34.0 * _z * (1.0 + 0.12 * sin(now * 7.0)))
				_label(u + Vector2(130 * side, -82), "Cứu với!", int(36 * _z), Color("#2a1d0c"), Color("#f6ebd6"), side)
		else:  # nơi xa: chỉ là bóng mờ
			_disc(p, 36.0 * _z, Color(0.08, 0.11, 0.10, 0.80), Color(0.55, 0.58, 0.55, 0.5), 4.0); _icon(String(s.icon), p, 26.0 * _z, Color(0.04, 0.07, 0.07, 0.85))
		if mode == "view" and day_ <= at_ and not NoRead.on():  # nơi này có nhật ký để đọc lại
			var c := _p(u + Vector2(-44 * side, -40)); _disc(c, 26.0 * _z, Color("#f6ebd6"), Color("#8a6a3a"), 3.0); _icon("chat", c, 22.0 * _z)

func _walker(now: float) -> void:  # cự thú đang cưỡi; lạnh thì phủ sương, thở khói, run
	var u := turtle_at(); var moving := walking and t > float(BEATS[mode][0]); var cold := _cold()
	var p := _p(u) + Vector2(sin(now * 40.0) * 3.0 * _z if cold > 0.5 and fmod(now, 2.4) < 0.5 else 0.0, 0.0); var bob := -absf(sin(now * 9.0)) * 9.0 if moving else sin(now * 2.0) * 3.0
	var right := moving and _way.sample_baked(minf(_s + 30.0, _way.get_baked_length())).x > u.x; var w := 250.0 * _z; var face := 1.0 if right else -1.0
	_map.draw_set_transform(p, 0.0, Vector2(1.0, 0.42)); _map.draw_circle(Vector2.ZERO, w * 0.36, Color(0, 0, 0, 0.35))
	_map.draw_set_transform(p + Vector2(0, bob * _z), sin(now * 9.0) * 0.035 if moving else 0.0, Vector2(-1.0 if right else 1.0, 1.0)); _map.draw_texture_rect(Data.icon(StoryHud.beast_icon()), Rect2(-w * 0.5, -w * 0.80, w, w), false, Color.WHITE.lerp(Color(0.48, 0.85, 1.75), cold))
	_map.draw_set_transform(Vector2.ZERO)
	if cold > 0.3:
		_map.draw_circle(p + Vector2(0, -w * 0.34), w * 0.52, Color(0.72, 0.88, 1.0, 0.16 * cold))
		for i in 5:  # bông sương bám quanh mai
			var a := -PI * (0.1 + 0.2 * i); var q := p + Vector2(cos(a) * w * 0.40, -w * 0.34 + sin(a) * w * 0.30 + bob * _z)
			_icon("ice", q, (24.0 + 9.0 * sin(now * 2.0 + i * 1.9)) * _z * cold, Color(1, 1, 1, 0.9))
		for i in 3:  # khói thở
			var k := fmod(now * 0.6 + i * 0.22, 1.0)
			_map.draw_circle(p + Vector2(face * w * (0.40 + 0.34 * k), -w * (0.34 + 0.20 * k)), (10.0 + 26.0 * k) * _z, Color(0.90, 0.96, 1.0, 0.7 * cold * (1.0 - k)))
	var got := BeastMood.got_day()
	if got > 0 and Journey.at() >= got:  # mảnh đá ấm trên mai
		var q := p + Vector2(0, -w * 0.55 + bob * _z); var pw := BeastMood.ember_power(Journey.at(), got)
		_map.draw_circle(q, 34.0 * _z * pw, Color(1.0, 0.55, 0.15, 0.45)); _map.draw_circle(q, 14.0 * _z, Color(1.0, 0.78, 0.35, 0.95))
	if not moving and mode != "end": var s := Journey.stop(); if not s.is_empty() and not s.get("boss", false): _label(u + Vector2(0, 96), String(s.name), int(36 * _z), Color("#2a1d0c"), UiKit.AMBER)
