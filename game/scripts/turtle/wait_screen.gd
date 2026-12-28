class_name WaitScreen
extends CanvasLayer
## Màn chờ vào làng: tranh đàn cự thú cõng làng, logo BEASTBACK, thanh tải và mẹo chơi. Bản web nối tiếp trang tải web/trang_tai.html. Nằm ở gốc cây cảnh nên còn nguyên khi đổi cảnh.
## Mỗi khung hình chỉ nạp vài file để thanh chạy thật và màn không đứng hình; nạp xong mới dựng làng, làm nóng xong mới mở ra.
const LIST := "res://data/vao_lang.json"  # ảnh, model, shader, mã nguồn màn làng cần. Mã nguồn phải nạp dần: để dồn vào lúc đổi cảnh thì trình duyệt đứng 5 giây
const TIPS := ["Nghe chuông là chạy về đuôi cự thú ngay", "Bao đầy thì về lưng thú cất đồ rồi đi tiếp", "Kỹ năng tự tung khi có quái ở gần", "Mỗi đêm giữ được làng thì thêm 1 điểm kỹ năng", "Màn Nhân vật có nút Mặc tốt nhất, bấm là mặc đồ mạnh nhất"]
static var now: WaitScreen
static var _again := false  # lần mở đầu trên web: trang tải đã chạy 60% thanh, ở đây chạy nốt phần còn lại
var _from: float = 0.0
var root: Control
var _bg: TextureRect
var _bar: Control
var _say: Label
var _logo: TextureRect
var _low: Control
var _keep: Array = []  # giữ file đã nạp tới khi làng dựng xong
var _k: float = 0.0     # tiến độ thật
var _show: float = 0.0  # tiến độ đang vẽ, đuổi theo cho mượt
var _t: float = 0.0

static func open(tree: SceneTree, scene: String) -> void:
	if now: return
	now = WaitScreen.new(); tree.root.add_child(now); now._run(scene)
static func hold(tree: SceneTree, cb: Callable) -> void:  # che màn trong lúc chờ gói dữ liệu thứ hai, có rồi thì làm tiếp việc đang dở
	if now: return
	now = WaitScreen.new(); tree.root.add_child(now); var was := tree.paused; tree.paused = true; await now._more(0.97); tree.paused = was; cb.call(); now._close()
func _more(top: float) -> void:
	_word("Mở đường xuống đất…")
	while not Late.full: _k = top * Late.got(); await get_tree().process_frame
static func at(k: float, text: String = "") -> void:  # màn chơi báo tiến độ; không có màn chờ thì thôi
	if now: now._k = k; now._word(text)
static func close() -> void:
	if now: now._close()

func _init() -> void: layer = 50; process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	if OS.has_feature("web") and not _again: _from = 0.6
	_again = true
	root = Control.new(); root.theme = UiKit.theme(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_STOP; root.clip_contents = true; add_child(root); var vs := root.get_viewport_rect().size; var sa := UiKit.safe(root)
	_bg = TextureRect.new(); _bg.texture = load("res://assets/ui/lobby/wait_bg.png"); _bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; _bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; _bg.pivot_offset = vs * Vector2(0.5, 0.55); root.add_child(_bg)
	var lw := minf(840.0, vs.x - 160.0); _logo = UiKit.image("lobby/logo_beastback", Vector2.ZERO); _logo.size = Vector2(lw, lw * 0.627); _logo.position = Vector2((vs.x - lw) * 0.5, vs.y * 0.036 + sa.y); _logo.pivot_offset = _logo.size * 0.5; root.add_child(_logo)
	var v := UiKit.col(20); v.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); v.grow_vertical = Control.GROW_DIRECTION_BEGIN; v.offset_bottom = -vs.y * 0.045 - sa.w; root.add_child(v); _low = v
	_say = UiKit.outlined(UiKit.label("Đánh thức cự thú…", 44, UiKit.CREAM, UiKit.title, true), 12); v.add_child(_say)
	_bar = Control.new(); _bar.custom_minimum_size = Vector2(minf(860.0, vs.x - 140.0), 92); _bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; _bar.mouse_filter = Control.MOUSE_FILTER_IGNORE; _bar.draw.connect(_draw_bar); v.add_child(_bar)
	var tip := UiKit.label(TIPS.pick_random(), 32, UiKit.SOFT, UiKit.semi, true); tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; tip.custom_minimum_size.y = 84; v.add_child(tip)

func _word(t: String) -> void:
	if t != "": _say.text = t

func _process(dt: float) -> void:
	dt = minf(dt, 0.05); _t += dt; _show = move_toward(_show, _k, dt * maxf(0.6, (_k - _show) * 9.0)); _bar.queue_redraw()
	_bg.scale = Vector2.ONE * (1.0 + 0.035 * minf(1.0, _t / 8.0)); _logo.scale = Vector2.ONE * (1.0 + 0.008 * sin(_t * 1.6))

func _draw_bar() -> void:
	var r := Rect2(Vector2.ZERO, _bar.size); _bar.draw_style_box(UiKit.k4("wallet_pill", Vector2(70, 0)), r); var g := Rect2(56, 25, r.size.x - 112, r.size.y - 50); var w := g.size.x * lerpf(_from, 1.0, _show)
	if w > 14.0:
		_bar.draw_style_box(UiKit.box(Color("#d9962f"), 14, 0), Rect2(g.position, Vector2(w, g.size.y))); _bar.draw_style_box(UiKit.box(Color(1.0, 0.86, 0.5, 0.55), 8, 0), Rect2(g.position + Vector2(6, 5), Vector2(maxf(2.0, w - 12), 11)))
	var s := 112.0; var p := Vector2(g.position.x + clampf(w, 20.0, g.size.x - 20.0), r.size.y * 0.5 - 6.0 - absf(sin(_t * 6.0)) * 6.0); _bar.draw_set_transform(p, sin(_t * 6.0) * 0.06); _bar.draw_texture_rect(Data.icon("turtle"), Rect2(-s * 0.5, -s * 0.5, s, s), false); _bar.draw_set_transform(Vector2.ZERO)  # Cụ Rùa lạch bạch theo thanh

func _run(scene: String) -> void:
	for i in 2: await get_tree().process_frame
	if OS.has_feature("web"): JavaScriptBridge.eval("window.vaoGame&&vaoGame()")  # màn này đã vẽ xong thì mới gỡ trang tải, khỏi chớp đen
	if not Late.full and not Late.fresh(): await _more(0.36)  # làng cũ có nhà cấp cao, đồ, thú: cần đủ hai gói
	var k0 := _k
	var l: Array = JSON.parse_string(FileAccess.get_file_as_string(LIST)) if FileAccess.file_exists(LIST) else []; var t0 := Time.get_ticks_msec()
	for i in l.size():
		if ResourceLoader.exists(l[i]): _keep.append(load(l[i]))
		_k = lerpf(k0, 0.72, float(i + 1) / l.size())
		if _k > 0.36: _word("Dựng lều, gọi dân làng…")
		if Time.get_ticks_msec() - t0 > 30: await get_tree().process_frame; t0 = Time.get_ticks_msec()
	_k = 0.78; _word("Leo lên lưng cự thú…")
	await get_tree().process_frame
	get_tree().change_scene_to_file(scene)

func _close() -> void:
	_k = 1.0; _word("Tới nơi rồi!")
	while _show < 0.99: await get_tree().process_frame
	print("Vào làng sau %d ms" % Time.get_ticks_msec()); now = null; _keep.clear(); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; var tw := create_tween(); tw.tween_property(_low, "modulate:a", 0.0, 0.15); tw.parallel().tween_property(_logo, "modulate:a", 0.0, 0.15); tw.tween_property(root, "modulate:a", 0.0, 0.35); tw.tween_callback(queue_free)  # chữ đi trước, tranh tan sau, khỏi chồng chữ hai màn
