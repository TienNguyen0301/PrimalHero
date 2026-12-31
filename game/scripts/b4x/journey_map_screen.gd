class_name JourneyMapScreen
extends Screen
## Bản đồ hành trình của một chương: nhà cũ chìm khói ở dưới, đường mòn đi lên qua từng nơi, cửa hang mờ sương và Đất Xanh xa tít ở trên. Cự thú đứng ở nơi hôm nay.
## Mọi tên, số nơi, câu chữ đọc từ Journey. Nền ghép từ ảnh các chặng của màn Bản đồ cũ nên đường mòn khớp nhau sẵn (RouteMap).
## mode: "first" đi từ nhà cũ lên nơi đầu; "move" nhích từ nơi hôm qua sang hôm nay; "view" chỉ xem; "end" hết bản thử.
const FAR := 320.0    # dải Đất Xanh trên cùng, tính theo đơn vị ảnh (rộng 1000)
const CAVE := 380.0   # cửa hang mờ sương
const WOOD := 1100.0  # rừng của chương
const HOME := 520.0   # nhà cũ và khoảng trống cho bảng dưới đáy
const Y1 := FAR + CAVE
const TALL := Y1 + WOOD + HOME
const PAN := 1.3      # giây máy quay lướt từ Đất Xanh xuống nhà cũ
const WALK := 2.3     # giây cự thú đi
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

func build() -> void:
	wallet = false; solid = true; _make_way()
	var vs := get_viewport_rect().size; _z = vs.x / 1000.0; var i := Journey.at() - 1; var n := _at_len.size()
	_to = float(_at_len[clampi(i, 0, n - 1)]); _from = _to
	if mode == "first": _from = 0.0
	elif mode == "move": _from = float(_at_len[clampi(i - 1, 0, n - 1)]) if i > 0 else 0.0
	walking = mode in ["first", "move"]; t = 0.0 if walking else 99.0; _s = _from if walking else _to; can_close = mode != "end"
	var bg := ColorRect.new(); bg.color = Color("#0f1a14"); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	_map = Control.new(); _map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _map.mouse_filter = Control.MOUSE_FILTER_IGNORE; _map.draw.connect(_draw_map); add_child(_map)
	_build_head(); _build_foot(); body = UiKit.col(0); add_child(body)
	_cam = 0.0 if mode == "first" else _follow(); if not walking: _cam = _follow()
	_foot.modulate.a = 0.0 if walking else 1.0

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
func _head_h() -> float: return _head.size.y if _head else 360.0
func _follow() -> float:  # cự thú đứng ở khoảng 62% phần trống giữa hai bảng
	var vs := get_viewport_rect().size; var sa := UiKit.safe(self); var top_ := _head_h(); var low := vs.y - sa.w - (_foot.size.y if _foot else 420.0)
	return clampf(turtle_at().y - lerpf(top_, low, 0.66) / _z, 0.0, maxf(0.0, TALL - vs.y / _z))

func _build_head() -> void:
	var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := minf(MAX_W, vs.x); var x := (vs.x - w) * 0.5; var J: Dictionary = Journey.now(); var C: Dictionary = Journey.chapter()
	var scrim := Control.new(); scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(scrim)
	_head = UiKit.col(10); _head.position = Vector2(x + 44, 30 + sa.y); _head.size = Vector2(w - 88, 0); add_child(_head)
	var cap := String(J.get("name", "")); var name_ := String(C.get("name", "")); var sub_ := String(C.get("title", ""))
	if mode == "end": cap = "Hết bản thử"; name_ = "Cảm ơn bạn đã chơi!"; sub_ = ""
	_head.add_child(UiKit.outlined(UiKit.label(cap, 34, UiKit.SOFT, UiKit.bold), 8))
	var h := UiKit.one(name_, 76, w - (240 if can_close else 88), UiKit.CREAM, UiKit.title, false); h.name = "title"; _head.add_child(UiKit.outlined(h, 14))
	if sub_ != "": _head.add_child(UiKit.outlined(UiKit.label(sub_, 38, UiKit.AMBER, UiKit.bold), 9))
	if mode != "end":
		for q: Array in [["heart_stone", String(C.get("goal", "")), "goal", UiKit.CREAM], ["ice", String(J.get("need", "")), "need", UiKit.SOFT]]:
			if q[1] == "": continue
			var r := UiKit.row(20); r.add_child(UiKit.icon(q[0], 76)); var l := UiKit.wrap(UiKit.outlined(UiKit.label(q[1], 36, q[3], UiKit.bold), 9)); l.name = q[2]; l.custom_minimum_size.x = w - 190; l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(l); _head.add_child(r)
	scrim.draw.connect(func() -> void:
		var hh := _head.position.y + _head.size.y + 30.0; var a := Color(0.04, 0.07, 0.05, 0.985); var b := Color(0.04, 0.07, 0.05, 0.0)
		scrim.draw_rect(Rect2(0, 0, vs.x, hh - 40.0), a); scrim.draw_polygon(PackedVector2Array([Vector2(0, hh - 40), Vector2(vs.x, hh - 40), Vector2(vs.x, hh + 110), Vector2(0, hh + 110)]), PackedColorArray([a, a, b, b])))
	_head.resized.connect(scrim.queue_redraw)
	if can_close and mode == "view": var c := UiKit.icon_button("close", close, 144); c.name = "X"; c.position = Vector2(x + w - 164, 24 + sa.y); c.size = Vector2(144, 144); add_child(c)

func _build_foot() -> void:  # nơi kế tiếp: tên, thứ đang chờ, thứ đi tìm; một nút lớn để đi tiếp
	var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := minf(MAX_W, vs.x); var N := Journey.next(); var H := Journey.stop(); var S: Dictionary = N if not N.is_empty() else H
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(Color(0.055, 0.095, 0.075, 0.96), 44, 0, UiKit.CREAM, 30)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; _foot = p; add_child(p)
	var v := UiKit.col(18); p.add_child(v)
	if not S.is_empty():
		var r := UiKit.row(26); v.add_child(r); var badge_ := PanelContainer.new(); badge_.add_theme_stylebox_override("panel", UiKit.box(Color("#7a2f27") if S.get("boss", false) else Color("#2d4a38"), 90, 0, UiKit.CREAM, 24)); badge_.size_flags_vertical = Control.SIZE_SHRINK_CENTER; badge_.mouse_filter = Control.MOUSE_FILTER_IGNORE; badge_.add_child(UiKit.icon(String(S.icon), 120)); r.add_child(badge_)
		var c := UiKit.col(4); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(c)
		c.add_child(UiKit.label("Phía trước" if not N.is_empty() else "Đang ở đây", 30, UiKit.SOFT, UiKit.bold))
		var nm := UiKit.one(String(S.name), 58, w - 330, UiKit.CREAM, UiKit.title, false); nm.name = "next_name"; c.add_child(nm)
		for q: Array in [["warn", "wait", UiKit.CREAM], ["target", "seek", UiKit.AMBER]]:
			var txt := String(S.get(q[1], "")); if txt == "": continue
			var line := UiKit.row(14); line.add_child(UiKit.icon(q[0], 52)); var l := UiKit.wrap(UiKit.label(txt, 36, q[2], UiKit.bold)); l.name = "next_" + q[1]; l.custom_minimum_size.x = w - 400; l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; line.add_child(l); c.add_child(line)
	var go_ := UiKit.button("Đóng" if mode == "view" else ("Chơi lại từ đầu" if mode == "end" else "Đi tiếp"), _go, UiKit.AMBER); go_.name = "go"; go_.custom_minimum_size = Vector2(0, 152); v.add_child(go_)
	var x := (vs.x - w) * 0.5
	var fit := func() -> void:
		p.size = Vector2(w - 48, p.get_combined_minimum_size().y); p.position = Vector2(x + 24, vs.y - sa.w - p.size.y - 24.0)
	p.minimum_size_changed.connect(fit); fit.call_deferred(); p.size = Vector2(w - 48, 420); p.position = Vector2(x + 24, vs.y - sa.w - 444.0)

var _sure: bool = false
func _go() -> void:
	if walking: skip(); return
	if mode != "end": close(); return
	var b := _foot.find_child("go", true, false) as Button
	if not _sure: _sure = true; b.text = "Chạm lần nữa: xoá làng này"; return  # xoá bản lưu thì phải bấm hai lần
	again()
func again() -> void:
	Progress.new_game(); get_tree().paused = false; get_tree().change_scene_to_file("res://scenes/boot/rua.tscn")

func skip() -> void:  # chạm là bỏ qua đoạn đi
	if not walking: return
	walking = false; t = 99.0; _s = _to; _cam = _follow(); create_tween().tween_property(_foot, "modulate:a", 1.0, 0.2); _map.queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed and walking: skip(); accept_event()
		_drag = e.pressed and not walking
	elif e is InputEventMouseMotion and _drag:  # kéo lên xuống để ngó cả đường
		var vs := get_viewport_rect().size; _cam = clampf(_cam - e.relative.y / _z, 0.0, maxf(0.0, TALL - vs.y / _z)); _map.queue_redraw()

func _process(dt: float) -> void:
	if walking:
		t += dt
		var pan := PAN if mode == "first" else 0.0; var k := clampf((t - pan) / WALK, 0.0, 1.0); _s = lerpf(_from, _to, smoothstep(0.0, 1.0, k))
		if mode == "first" and t < PAN: _cam = lerpf(0.0, _follow(), smoothstep(0.15, 1.0, t / PAN))
		else: _cam = lerpf(_cam, _follow(), 1.0 - exp(-8.0 * dt))
		if k >= 1.0: skip()
	elif t < 100.0 and not _drag: t = 100.0; _cam = _follow()
	else: t += dt
	if _map: _map.queue_redraw()

# ---------------- vẽ ----------------
func _p(u: Vector2) -> Vector2: return Vector2(u.x, u.y - _cam) * _z
func _img(k: int, y: float, sy: float, h: float, mod: Color) -> void:  # dải [sy, sy+h] của ảnh chặng k đặt ở độ cao y
	var tex := Data.tex("art/" + String(RouteMap.region(k).art)); _map.draw_texture_rect_region(tex, Rect2(_p(Vector2(0, y)), Vector2(1000, h) * _z), Rect2(0, sy, 1000, h), mod)
func _fade_band(y: float, h: float, a: Color, b: Color) -> void:
	_map.draw_polygon(PackedVector2Array([_p(Vector2(0, y)), _p(Vector2(1000, y)), _p(Vector2(1000, y + h)), _p(Vector2(0, y + h))]), PackedColorArray([a, a, b, b]))
func _label(u: Vector2, s: String, fs: int, c: Color, plate_: Color = Color(0.045, 0.08, 0.065, 0.86), side: int = 0) -> void:  # nhãn nền tối; side -1/1: nép trái/phải điểm neo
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
		var u := Vector2(fmod(i * 197.0 + now * 14.0, 1200.0) - 100.0, FAR + 190.0 + fmod(i * 71.0, 150.0)); _map.draw_circle(_p(u), (70.0 + fmod(i * 23.0, 40.0)) * _z, Color(0.82, 0.86, 0.96, 0.13))
	_trail()
	var nx := Journey.next_chapter()
	_disc(_p(Vector2(500, 150)), 56.0 * _z, Color("#2f7a45"), Color("#bff29a")); _icon("flag", _p(Vector2(500, 148)), 46.0 * _z)
	_label(Vector2(500, 244), String(goal_.get("name", "")), int(46 * _z), Color("#d8ffb8"))
	if not nx.is_empty(): _label(Vector2(330, FAR + 250.0), String(nx.get("name", "")), int(38 * _z), Color("#d9dcff"), Color(0.10, 0.09, 0.22, 0.82)); _label(Vector2(330, FAR + 312.0), String(nx.get("tease", "")), int(27 * _z), Color("#c6c8ea"), Color(0.10, 0.09, 0.22, 0.6))
	var hm := _way.sample_baked(0.0); _disc(_p(hm), 46.0 * _z, Color("#4a2620"), Color("#e07a4a")); _icon(String(from.get("icon", "fire")), _p(hm), 40.0 * _z)
	_label(hm + Vector2(-62, -18), String(from.get("name", "")), int(38 * _z), Color("#ffd9c2"), Color(0.16, 0.07, 0.05, 0.88), -1); _label(hm + Vector2(-62, 40), String(from.get("note", "")), int(27 * _z), Color("#e8b8a4"), Color(0.16, 0.07, 0.05, 0.7), -1)
	_stops(now); _walker(now)

func _trail() -> void:
	var l := _way.get_baked_length(); var d := 0.0
	while d < l:
		var u := _way.sample_baked(d); var done := d <= _s
		if u.y > FAR + 120.0:
			_map.draw_circle(_p(u), (13.0 if done else 10.0) * _z, Color(0.05, 0.06, 0.04, 0.55)); _map.draw_circle(_p(u), (9.0 if done else 6.0) * _z, Color("#ffd98a") if done else Color(0.96, 0.93, 0.84, 0.62))
		d += 34.0

func _stops(now: float) -> void:
	var l := Journey.stops(); var at_ := Journey.at()
	for i in range(l.size() - 1, -1, -1):
		var s: Dictionary = l[i]; var day_ := i + 1; var u := spot(i); var p := _p(u); var side := 1 if u.x < 500.0 else -1
		var past := day_ < at_ or day_ == at_ and mode == "end"; var here := day_ == at_ and not past; var next := day_ == at_ + 1
		if s.get("boss", false):
			var r := 84.0 * _z * (1.0 + 0.04 * sin(now * 2.4)); _map.draw_circle(p, r * 1.45, Color(1.0, 0.35, 0.25, 0.20)); _disc(p, r, Color("#4a1f1c"), Color("#ff7a5c"), 9.0)
			_map.draw_texture_rect(Data.tex("art/ava_boss"), Rect2(p - Vector2(r, r) * 0.95, Vector2(r, r) * 1.9), false); _label(u + Vector2(-104, 6), String(s.name), int(34 * _z), Color("#ffd2c4"), Color(0.25, 0.07, 0.05, 0.9), -1)
		elif past:
			_disc(p, 34.0 * _z, Color("#3d6b34"), Color("#b6e68c")); _icon("check", p, 28.0 * _z)
			if day_ == at_: continue  # cự thú đứng ngay đó, nhãn sẽ bị che
			var tp := turtle_at(); if absf(tp.x - u.x) < 460.0 and absf(tp.y - u.y) < 150.0:  # cự thú vừa rời nơi này: nhãn lên trên chấm, khỏi đè nhãn nơi đang đứng
				_label(u + Vector2(0, -112), String(s.name), int(29 * _z), UiKit.CREAM); _label(u + Vector2(0, -62), String(s.get("done", "")), int(26 * _z), Color("#c9f0a4"), Color(0.045, 0.08, 0.065, 0.72)); continue
			_label(u + Vector2(52 * side, -16), String(s.name), int(29 * _z), UiKit.CREAM, Color(0.045, 0.08, 0.065, 0.86), side); _label(u + Vector2(52 * side, 34), String(s.get("done", "")), int(26 * _z), Color("#c9f0a4"), Color(0.045, 0.08, 0.065, 0.72), side)
		elif here:
			_map.draw_circle(p, (70.0 + 10.0 * sin(now * 3.0)) * _z, Color(1.0, 0.85, 0.4, 0.24)); _map.draw_arc(p, 62.0 * _z, 0, TAU, 48, UiKit.AMBER, 8.0, true)
			if walking: _disc(p, 46.0 * _z, Color("#2d4a38"), UiKit.AMBER, 6.0); _icon(String(s.icon), p, 36.0 * _z)  # cự thú chưa tới: vẫn thấy đích
		elif next:
			var tu := turtle_at(); if tu.x > u.x and tu.x - u.x < 340.0 and absf(tu.y - u.y) < 200.0: side = -1  # cự thú đứng bên phải thì nhãn né sang trái
			var f := fmod(now * 0.8, 1.0); _map.draw_arc(p, (54.0 + 34.0 * f) * _z, 0, TAU, 48, Color(1.0, 0.85, 0.4, 1.0 - f), 7.0, true)
			_disc(p, 52.0 * _z, Color("#2d4a38"), UiKit.AMBER, 7.0); _icon(String(s.icon), p, 42.0 * _z); _label(u + Vector2(68 * side, 0), String(s.name), int(34 * _z), UiKit.AMBER, Color(0.045, 0.08, 0.065, 0.9), side)
			if mode == "end": _label(u + Vector2(68 * side, -62), "Cứu với!", int(36 * _z), Color("#2a1d0c"), Color("#f6ebd6"), side)
		else:  # nơi xa: chỉ là bóng mờ
			_disc(p, 36.0 * _z, Color(0.08, 0.11, 0.10, 0.80), Color(0.55, 0.58, 0.55, 0.5), 4.0); _icon(String(s.icon), p, 26.0 * _z, Color(0.04, 0.07, 0.07, 0.85))

func _walker(now: float) -> void:  # cự thú đang cưỡi; chân chạm đúng nơi đứng
	var u := turtle_at(); var p := _p(u); var moving := walking and t > (PAN if mode == "first" else 0.0); var bob := -absf(sin(now * 9.0)) * 9.0 if moving else sin(now * 2.0) * 3.0
	var right := moving and _way.sample_baked(minf(_s + 30.0, _way.get_baked_length())).x > u.x; var w := 250.0 * _z
	_map.draw_set_transform(p, 0.0, Vector2(1.0, 0.42)); _map.draw_circle(Vector2.ZERO, w * 0.36, Color(0, 0, 0, 0.35))
	_map.draw_set_transform(p + Vector2(0, bob * _z), sin(now * 9.0) * 0.035 if moving else 0.0, Vector2(-1.0 if right else 1.0, 1.0)); _map.draw_texture_rect(Data.icon(StoryHud.beast_icon()), Rect2(-w * 0.5, -w * 0.80, w, w), false)
	_map.draw_set_transform(Vector2.ZERO)
	if not moving and mode != "end": var s := Journey.stop(); if not s.is_empty() and not s.get("boss", false): _label(u + Vector2(0, 96), String(s.name), int(36 * _z), Color("#2a1d0c"), UiKit.AMBER)
