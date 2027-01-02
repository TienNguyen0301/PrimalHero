class_name JourneyScreen
extends Screen
## Bản đồ: 45 ngày qua năm chặng, chặng cuối là Đất Xanh. Mỗi chặng là một khung cảnh dựng từ model trong game, đường đi nối liền từ dưới lên;
## ghim có ảnh người chơi đứng đúng ngày hiện tại. Vùng chưa tới thì tối và có ổ khóa.
const COL := [Color("#6f9a45"), Color("#7a5fd0"), Color("#a8764a"), Color("#c0502f"), Color("#3f9a52")]
const FACE := {5: "ava_boss", 13: "ava_thach", 25: "ava_gum", 40: "ava_hoagam", 45: "ava_hoagam", 4: "ava_bup", 9: "ava_meo", 19: "ava_veo", 33: "ava_gam"}
const FACE2 := {7: "ava_boss", 15: "ava_thach", 27: "ava_gum", 40: "ava_hoagam", 45: "ava_hoagam", 4: "ava_bup", 11: "ava_meo", 21: "ava_veo", 35: "ava_gam"}  # lịch mới
const SHARE := 0.7  # chặng đang đi chiếm 7 phần khung nhìn, 3 phần trên hé chặng sau
var _m: Control
var _pin: Control
var _line: PackedVector2Array  # điểm rải đều dọc đường, từ ngày 1 tới Đất Xanh
var _cut: int = 0  # số điểm đã đi qua

static func hush(d: int) -> bool: return B4x.cal() and B4x.on("story") and d > Tribe.script_day()  # bản mới: ngày chưa tới chỉ là một chấm đường, không lộ mặt ai, không lộ tên trùm
static func _face() -> Dictionary: return FACE2 if B4x.cal() else FACE
static func locked(k: int) -> bool: return k > RouteMap.stage_of(Tribe.script_day())  # vùng chưa tới thì khóa
static func here_note() -> String: return "Chơi tự do" if Tribe.stage() == 6 else "Đang ở đây"  # nhãn vùng đang đứng; đi hết hành trình thì không còn "đang đi" đâu nữa

func build() -> void:
	wallet = false; frame("Bản đồ", "map", true, "journey"); RouteMap.zoom = clampf((body.get_parent() as Control).size.y * SHARE / 1100.0, 1.0, 1.3); var day := Tribe.script_day()
	_line = PackedVector2Array(); var dot := RouteMap.spot(day); var best := 1e9
	for k in 5:
		var c := RouteMap.curve(k); var l := c.get_baked_length(); var n := int(l / 27.0)
		for i in n: _line.append(RouteMap.place(k, c.sample_baked(l * i / n)))
	for i in _line.size():
		if _line[i].distance_to(dot) < best: best = _line[i].distance_to(dot); _cut = i
	_m = Control.new(); _m.custom_minimum_size = Vector2(1000, RouteMap.height()); _m.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; _m.mouse_filter = Control.MOUSE_FILTER_IGNORE; _m.clip_contents = true; _m.draw.connect(_map); body.add_child(_m)
	_pin = Control.new(); _pin.mouse_filter = Control.MOUSE_FILTER_IGNORE; _pin.position = dot; _m.add_child(_pin); _pin.draw.connect(_draw_pin); _to_me.call_deferred()

func _to_me() -> void:
	await get_tree().process_frame
	if not is_instance_valid(_pin): return
	var sc := body.get_parent() as ScrollContainer; var k := RouteMap.stage_of(Tribe.script_day()); _scroll(RouteMap.top(k) + RouteMap.tall(k) - sc.size.y * 0.5)  # đáy chặng đang đi nằm sát đáy khung
func _scroll(y: float) -> void:  # đưa điểm y của bản đồ vào giữa khung nhìn
	var sc := body.get_parent() as ScrollContainer; sc.scroll_vertical = int(clampf(y - sc.size.y * 0.5, 0.0, maxf(0.0, RouteMap.height() - sc.size.y)))

func _process(_dt: float) -> void:
	if is_instance_valid(_pin): _pin.queue_redraw()

func _map() -> void:
	var day := Tribe.script_day(); var here := RouteMap.stage_of(day)
	for k in 5:
		var r := Rect2(500.0 - 500.0 * RouteMap.zoom, RouteMap.top(k), 1000.0 * RouteMap.zoom, RouteMap.tall(k)); var off := locked(k); _m.draw_texture_rect(Data.tex("art/" + String(RouteMap.region(k).art)), r, false, Color(0.30, 0.33, 0.35) if off else Color.WHITE)
		if off: _m.draw_rect(r, Color(0.07, 0.10, 0.10, 0.55))
	for k in range(0, 4):  # mép giữa hai chặng tối dần cho liền mạch
		var y := RouteMap.top(k); var no := Color(0.04, 0.06, 0.05, 0.0); var dk := Color(0.04, 0.06, 0.05, 0.85)
		_m.draw_polygon(PackedVector2Array([Vector2(0, y - 46), Vector2(1000, y - 46), Vector2(1000, y), Vector2(0, y)]), PackedColorArray([no, no, dk, dk])); _m.draw_polygon(PackedVector2Array([Vector2(0, y), Vector2(1000, y), Vector2(1000, y + 46), Vector2(0, y + 46)]), PackedColorArray([dk, dk, no, no]))
	var open_y := RouteMap.top(here)
	for i in _line.size():
		if _line[i].y < open_y: continue  # đường trong vùng khóa thì chưa hiện
		_m.draw_circle(_line[i], 10.0 if i < _cut else 7.0, Color(0.05, 0.07, 0.06, 0.55)); _m.draw_circle(_line[i], 7.0 if i < _cut else 4.5, Color("#d9c08c") if i < _cut else Color(0.93, 0.9, 0.82, 0.5))
	for d in range(1, int(RouteMap.seg(here).to) + 1): _node(d, day)
	for k in 5: _plate(k, here)

func _node(d: int, day: int) -> void:
	var p := RouteMap.spot(d); var k := RouteMap.stage_of(d); var s: Dictionary = RouteMap.seg(k); var big := d == int(s.to); var mid := d == int(s.mid); var off := false; var r := 54.0 if big else (42.0 if mid else 33.0); var past := d < day
	if hush(d) and mid and not big: r = 33.0
	var c: Color = Color("#3d6b34") if past else (COL[k].darkened(0.35) if not off else Color("#3a3738")); var rim := UiKit.AMBER if d == day else (Color("#86b45c") if past else (Color("#e9dcc2") if not off else Color("#7d7672")))
	_m.draw_circle(p + Vector2(0, 5), r + 6, Color(0, 0, 0, 0.4)); _m.draw_circle(p, r + 5, Color("#141b17")); _m.draw_circle(p, r, c)
	if hush(d): mid = false
	if _face().has(d) and not hush(d): _m.draw_texture_rect(Data.tex("art/" + _face()[d]), Rect2(p - Vector2(r, r) * 0.94, Vector2(r, r) * 1.88), false)
	elif big or mid: var e := r * 0.72; _m.draw_texture_rect(Data.icon("boss" if big else "target"), Rect2(p - Vector2(e, e), Vector2(e, e) * 2), false, Color(0.62, 0.6, 0.6) if off else Color.WHITE)
	elif past: _m.draw_texture_rect(Data.icon("check"), Rect2(p - Vector2(26, 26), Vector2(52, 52)), false)
	else: _t(_m, p + Vector2(-34, 12), str(d), 34, UiKit.CREAM if not off else Color("#b4aca6"), 68)
	_m.draw_arc(p, r, 0, TAU, 40, rim, 6, true)
	if past and _face().has(d): _m.draw_texture_rect(Data.icon("check"), Rect2(p + Vector2(r * 0.35, r * 0.25), Vector2(44, 44)), false)
	if big: _tag(p + Vector2(r + 9, -34), "Ngày %d" % d if hush(d) else "Trùm ngày %d" % d, "Trùm" if hush(d) else String(s.boss), off)
	elif mid: _tag(p + Vector2(-74, r + 12), "Ngày %d" % d, "Cứu " + String(s.save), off)

func _tag(p: Vector2, a: String, b: String, off: bool) -> void:  # nhãn hai dòng cạnh trùm và người cần cứu
	var w := maxf(UiKit.bold.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x, UiKit.bold.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x) + 20.0; p.x = clampf(p.x, 8.0, 992.0 - w)
	_m.draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.82), 16, 0), Rect2(p, Vector2(w, 72))); _t(_m, p + Vector2(0, 27), a, 21, UiKit.AMBER if not off else UiKit.SOFT, w); _t(_m, p + Vector2(0, 59), b, 26, UiKit.CREAM if not off else UiKit.SOFT, w)

func _plate(k: int, here: int) -> void:  # biển tên chặng ở góc trái trên mỗi khung cảnh
	if locked(k): _lock(k); return
	var y := RouteMap.top(k) + 22.0; var nm := String(Data.turtle.stages[k].name); var a := "Chặng %d · ngày %d–%d" % [k + 1, int(RouteMap.seg(k).from), int(RouteMap.seg(k).to)]
	var st := here_note() if k == here else "Đã qua"; var w := maxf(UiKit.title.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x, UiKit.bold.get_string_size(a, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x) + 56.0
	_m.draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.86), 24, 0), Rect2(22, y, w, 112)); _m.draw_style_box(UiKit.box(COL[k], 6, 0), Rect2(22, y + 18, 10, 76))
	_m.draw_string(UiKit.bold, Vector2(50, y + 38), a, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, UiKit.SOFT); _m.draw_string(UiKit.title, Vector2(50, y + 90), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 48, UiKit.CREAM)
	var sw := UiKit.bold.get_string_size(st, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x + 32.0; _m.draw_style_box(UiKit.box(UiKit.AMBER if k == here else Color("#3d6b34"), 18, 0), Rect2(22, y + 122, sw, 44)); _m.draw_string(UiKit.bold, Vector2(38, y + 153), st, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color("#2a1d0c") if k == here else UiKit.CREAM)

func _lock(k: int) -> void:  # vùng chưa tới: ổ khóa, tên vùng và cách mở, đặt ở nửa dưới để lúc hé 3 phần vẫn đọc được
	var c := Vector2(500, RouteMap.top(k) + RouteMap.tall(k) - 330.0); _m.draw_circle(c, 78, Color(0.03, 0.05, 0.045, 0.8)); _m.draw_arc(c, 78, 0, TAU, 48, Color("#7d7672"), 6, true); _m.draw_texture_rect(Data.icon("beast_" + String(Data.beasts.order[k])), Rect2(c - Vector2(66, 66), Vector2(132, 132)), false, Color(0.02, 0.03, 0.03)); _m.draw_texture_rect(Data.icon("lock"), Rect2(c + Vector2(28, 28), Vector2(56, 56)), false)  # hình đen: con sẽ gặp khi mở vùng này
	var nm := String(Data.turtle.stages[k].name); var t := "Hạ trùm để mở" if hush(99) else "Hạ %s để mở" % Data.turtle.stages[k - 1].boss; var w := maxf(UiKit.title.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x, UiKit.bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x) + 56.0
	_m.draw_style_box(UiKit.box(Color(0.03, 0.05, 0.045, 0.85), 24, 0), Rect2(c.x - w * 0.5, c.y + 98, w, 122)); _m.draw_string(UiKit.title, Vector2(c.x - w * 0.5, c.y + 152), nm, HORIZONTAL_ALIGNMENT_CENTER, w, 50, UiKit.CREAM); _m.draw_string(UiKit.bold, Vector2(c.x - w * 0.5, c.y + 200), t, HORIZONTAL_ALIGNMENT_CENTER, w, 30, UiKit.AMBER)

static var _glow: GradientTexture2D
static func _soft() -> GradientTexture2D:  # vũng sáng mềm dưới chân ghim
	if _glow == null:
		var q := Gradient.new(); q.offsets = PackedFloat32Array([0.0, 0.45, 1.0]); q.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.42), Color(1, 1, 1, 0)]); _glow = GradientTexture2D.new(); _glow.gradient = q; _glow.fill = GradientTexture2D.FILL_RADIAL; _glow.fill_from = Vector2(0.5, 0.5); _glow.fill_to = Vector2(0.5, 0.0); _glow.width = 96; _glow.height = 96
	return _glow
func _draw_pin() -> void:  # ghim ảnh người chơi, nhún nhẹ, đứng trên vũng sáng mềm
	var t := Time.get_ticks_msec() * 0.001; var g := 92.0 + 10.0 * sin(t * 2.2)
	_pin.draw_texture_rect(_soft(), Rect2(Vector2(-g, -g * 0.62), Vector2(g * 2.0, g * 1.24)), false, Color(1.0, 0.82, 0.42, 0.75))
	_pin.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * 0.84); var o := Vector2(0, -132 - 7.0 * absf(sin(t * 2.6))); _pin.draw_colored_polygon(PackedVector2Array([o + Vector2(-30, 52), o + Vector2(30, 52), o + Vector2(0, 96)]), Color("#1c1712")); _pin.draw_colored_polygon(PackedVector2Array([o + Vector2(-22, 50), o + Vector2(22, 50), o + Vector2(0, 84)]), UiKit.AMBER)
	_pin.draw_circle(o, 68, Color("#1c1712")); _pin.draw_circle(o, 63, UiKit.AMBER); _pin.draw_circle(o, 54, Color("#16302b")); _pin.draw_texture_rect(Data.tex(Progress.avatar_tex()), Rect2(o - Vector2(52, 52), Vector2(104, 104)), false)

func _t(c: Control, p: Vector2, s: String, f: int, col: Color, w: float) -> void:
	c.draw_string_outline(UiKit.bold, p, s, HORIZONTAL_ALIGNMENT_CENTER, w, f, 8, Color("#121a16")); c.draw_string(UiKit.bold, p, s, HORIZONTAL_ALIGNMENT_CENTER, w, f, col)
