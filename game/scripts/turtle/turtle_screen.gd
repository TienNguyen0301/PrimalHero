class_name TurtleScreen
extends Board
## Màn Cự thú: khung lớn cho con đang xem, hai tab con. "Đàn": sáu con, ba nét riêng, dọn làng sang. "Trang bị": bốn ô quanh con thú và các món chế được.
const SLOTS := [["head", "tg_horn"], ["shell", "tg_spike"], ["feet", "tg_cuff_spike"], ["back", "tg_catapult"]]
const S := 152.0
const YAW := -0.66  # đứng chéo 3/4 để thấy trọn thân
const VIEW := {"turtle": [-1.4, -1.2, 80.0], "mammoth": [-3.2, 0.8, 124.8], "pangolin": [-1.2, -0.5, 71.9], "triceratops": [-3.2, 0.8, 94.0], "dragon": [-2.3, 0.7, 95.7], "deer": [-4.2, 3.5, 158.5]}  # chỗ đặt máy quay từng con (ngang, cao, xa), đo bằng tests/canh_thu.gd: chân đứng giữa sân
const H := 640.0  # chiều cao khung thú
var on_change: Callable
var on_beast: Callable  # đổi con chở làng
var on_lay: Callable    # mở màn sắp chỗ nhà
var can_move: bool = false  # đang ở trên lưng, buổi sáng, chưa xuống đất
var pick: String = ""
var see: String = ""    # con đang xem
var gear: bool = false  # đang ở tab Trang bị

func _met(b: String) -> bool: return b == "turtle" or Beast.owned(b) and Tribe.d().flags.has("met:" + b)
func _pic(b: String) -> Texture2D: return Data.icon("beast_" + b)  # hình nguyên con
func _lands(b: String) -> int: return (10 if Tribe.stage() >= 2 else 8) if b == "turtle" else (Beast.of(b).plots as Dictionary).size()

func build() -> void:
	if see == "" or gear: see = Beast.id()
	wallet = false; top_h = H + 104.0; frame("Cự thú", "turtle", true, "turtle"); var w := top.size.x; var bg := UiKit.k4("stage_turtle"); panel_at(Rect2(0, 0, w, H), bg)
	var sh := TextureRect.new(); var gt := GradientTexture2D.new(); var gr := Gradient.new(); gr.colors = [Color(0.10, 0.06, 0.04, 0.55), Color(0.10, 0.06, 0.04, 0.0)]; gt.gradient = gr; gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(1.0, 0.5); gt.width = 128; gt.height = 128; sh.texture = gt; sh.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; sh.position = Vector2(w * 0.5 - 310, H * 0.575 - 88); sh.size = Vector2(620, 176); sh.mouse_filter = Control.MOUSE_FILTER_IGNORE; top.add_child(sh)  # bóng dưới chân
	_turtle(w); _title(w)
	if gear: _slots(w)
	var r := UiKit.row(12); r.position = Vector2(0, H + 12); r.size = Vector2(w, 84); top.add_child(r)
	for q: Array in [["Đàn cự thú", false, "tab_dan"], ["Trang bị", true, "tab_do"]]:
		var b := UiKit.tab_button(gear == q[1], func() -> void: gear = q[1]; pick = ""; see = ""; (body.get_parent() as ScrollContainer).scroll_vertical = 0; rebuild()); b.name = q[2]; b.text = q[0]; b.disabled = gear == q[1]; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.custom_minimum_size.y = 84; b.add_theme_font_override("font", UiKit.bold); b.add_theme_font_size_override("font_size", 36); r.add_child(b)
		for c: String in ["font_color", "font_disabled_color", "font_hover_color", "font_pressed_color"]: b.add_theme_color_override(c, UiKit.CREAM if gear == q[1] else UiKit.SOFT)
		if q[1] and Progress.tg_ready() > 0 and not gear: _mark(b, "badge_up", Rect2(w * 0.5 - 66, 20, 44, 44))
	if gear: _gears()
	else: _herd()

func _shade(r: Rect2, up: bool) -> void:  # dải tối mờ dần để chữ trên tranh dễ đọc
	var g := TextureRect.new(); var gt := GradientTexture2D.new(); var gr := Gradient.new(); gr.offsets = [0.0, 1.0]; gr.colors = [Color(0.05, 0.09, 0.08, 0.86 if up else 0.0), Color(0.05, 0.09, 0.08, 0.0 if up else 0.9)]; gt.gradient = gr; gt.fill_to = Vector2(0, 1); gt.width = 8; gt.height = 64; g.texture = gt; g.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; g.position = r.position; g.size = r.size; g.mouse_filter = Control.MOUSE_FILTER_IGNORE; top.add_child(g)
func _title(w: float) -> void:
	var met := _met(see); var here := Beast.id() == see; _shade(Rect2(0, 0, w, 170), true); text_at(Rect2(0, 10, w, 76), Beast.title(see), 62, UiKit.CREAM, UiKit.title)
	if gear: text_at(Rect2(0, 82, w, 44), "Tự đánh ban đêm" if Tribe.on("turtle_fight") else "Trang bị mở từ ngày 3", 32, UiKit.AMBER); return
	text_at(Rect2(0, 82, w, 44), "Đang chở làng" if here else ("Đã vào đàn" if met else "Chưa gặp"), 32, Color("#a8ec74") if here else (UiKit.CREAM if met else UiKit.AMBER))
	_shade(Rect2(0, H - 150, w, 150), false)
	if not met: var k := UiKit.image("kit4/badge_lock", Vector2(60, 60)); k.position = Vector2(w * 0.5 - 30, H - 140); k.size = Vector2(60, 60); top.add_child(k)
	text_at(Rect2(30, H - 82, w - 60, 66), ("“%s”" % ("Leo lên lưng ta đi, các cháu. Núi lửa kệ nó." if see == "turtle" else String(Beast.of(see).hello))) if met else Beast.how(see), 32 if met else 38, UiKit.CREAM if met else UiKit.AMBER).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _herd() -> void:
	var g := grid(6, 10); var cw := (top.size.x - 50.0) / 6.0; var ch := cw + 44.0
	for b: String in Data.beasts.order:
		var met := _met(b); var on := see == b; var c := Button.new(); c.name = "thu_" + b; c.focus_mode = Control.FOCUS_NONE; c.custom_minimum_size = Vector2(cw, ch); g.add_child(c); var bx := UiKit.box(Color("#5b7a35") if on else UiKit.PLATE, 24, 0, UiKit.CREAM, 0)
		for k: String in ["normal", "hover", "pressed", "disabled"]: c.add_theme_stylebox_override(k, bx)
		c.pressed.connect(func() -> void: Audio.sfx("ui_bam", 0.7); _who(b)); var i := UiKit.icon("lock", cw - 8); i.texture = _pic(b); i.position = Vector2(4, 8); i.size = Vector2(cw - 8, cw - 8); c.add_child(i)
		if not met: _mark(c, "badge_lock", Rect2(cw - 48, 4, 44, 44))
		if Beast.id() == b: _mark(c, "badge_check", Rect2(4, 4, 46, 46))
		var l := UiKit.outlined(UiKit.one(Beast.short(b), 28, cw - 10, UiKit.CREAM if met or on else UiKit.SOFT, UiKit.bold), 8); l.position = Vector2(5, ch - 46); l.size = Vector2(cw - 10, 36); c.add_child(l)
	var tr: Array = [["village", "Lưng có %d ô" % _lands("turtle"), "Ngôi làng đầu tiên của bộ lạc"], ["paw", "Thay được kiểu mai", "Mai mới mua trong Cửa hàng, đổi là thấy ngay"], ["boot", "Đuôi rất dài", "Dễ leo lên lưng lúc hoàng hôn"]] if see == "turtle" else Beast.of(see).traits
	for q: Array in tr:
		var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(UiKit.PLATE, 24, 0, UiKit.CREAM, 12)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; body.add_child(p); var r := UiKit.row(22); p.add_child(r); r.add_child(UiKit.icon(q[0], 82)); var v := UiKit.col(-2); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(v)
		v.add_child(UiKit.label(q[1], 38, UiKit.CREAM, UiKit.bold)); v.add_child(UiKit.wrap(UiKit.label(q[2], 30, UiKit.SOFT)))
	if not _met(see): return
	var here := Beast.id() == see; var no := Beast.fits(see)
	if not no.is_empty() and not here: note("Lưng này thiếu ô: %s cất tạm, công dụng vẫn giữ." % ", ".join(no))
	if here and see != "turtle": body.add_child(_day(big_button("Đổi chỗ nhà", func() -> void: close(); on_lay.call())))
	elif not here: body.add_child(_day(big_button("Dọn làng sang", _move.bind(see), UiKit.AMBER)))
	for bt: Node in body.get_children():
		if bt is Button: bt.custom_minimum_size.y = 124
	if not can_move and (see != "turtle" or not here): note("Chỉ dọn được buổi sáng, trước khi xuống đất.")

func _tier(id: String) -> int: return UiKit.WP + int(Data.tgear.items[id].tier) if id != "" else 0  # cùng bảng màu bậc với vũ khí và trang bị của hero

func _slots(w: float) -> void:  # bốn ô quanh con thú, cùng khung với màn Nhân vật; chạm ô nào thì bên dưới chỉ còn món của ô đó
	for i in 4:
		var q: Array = SLOTS[i]; var id: String = Progress.s.tworn[q[0]]; var d: Dictionary = Data.tgear.items.get(id, {})
		var b := tile(Data.icon(d.get("icon", q[1])), _tier(id), int(Progress.s.tgear.get(id, 0)), pick == q[0], id != "", id != "" and Progress.can_up("tgear", id), func() -> void: _tap(q[0], id), S, "" if id != "" else ("Lưng" if q[0] == "back" else String(Data.tgear.slots[q[0]])))
		b.name = "o_" + q[0]; b.position = Vector2(14 if i < 2 else w - S - 14, 146 + (i % 2) * (S + 24)); b.size = Vector2(S, S); top.add_child(b)

func _gears() -> void:  # cùng ô với tab Vũ khí: hình, viền bậc, cấp, dấu đang gắn, mũi tên khi nâng hoặc chế được
	var g := grid(5); var cs := (top.size.x - 48.0) / 5.0
	for id: String in Data.tgear.items:
		var d: Dictionary = Data.tgear.items[id]
		if pick != "" and d.slot != pick: continue
		var own: bool = Progress.s.tgear.has(id); var open := Progress.tg_open(id); var can: bool = Progress.can_up("tgear", id) if own else open and Progress.can_pay(d.cost)
		var b := tile(Data.icon(d.icon), _tier(id) if own or not open else 0, int(Progress.s.tgear.get(id, 0)), Progress.tg_on(id), own, can, func() -> void: _info(id), cs, "" if own else ("Chế được" if open else _short(d))); b.name = "mon_" + id; g.add_child(b)
		if not own and open: (b.get_child(0) as CanvasItem).modulate = Color(0.78, 0.84, 0.82)  # chế được thì hình sáng hơn món còn khoá
	note("Mỗi ô gắn một món. Chạm món để chế hoặc nâng cấp." if pick == "" else "Chạm lại ô đang chọn để xem hết.")
func _short(d: Dictionary) -> String:  # chữ trên ô hẹp chừng một trăm rưỡi; câu đầy đủ nằm trong thẻ
	if d.has("c2"): return "Ngày %d" % (int(Tribe.LENS[0]) + int(d.c2))
	return "Ngày %d" % int(d.day) if d.has("day") else "Hạ trùm"

func _who(b: String) -> void: gear = false; see = b; rebuild()  # xem một con ngay trên khung lớn
func _move(b: String) -> void:
	if b == Beast.id(): return
	close(); on_beast.call(b)
func _beast(w: float, d: Dictionary) -> void:  # con khác: thu về cùng khung, chỉ đặt lều cho dễ so cỡ
	var vp := stage3d(Rect2(0, 0, w, H), Vector3(0, 24.0, 42.0), -28.5, 26.0); vp.name = "turtle"; _pivot.rotation.y = YAW
	var t := Turtle.new(); t.bd = d; _pivot.add_child(t); t.rotation.y = PI; t.scale = Vector3.ONE * 34.0 / (float(d.front) + float(d.tail)); var tent: Node3D = Data.model("env", "env_chief_tent").instantiate(); t.deck.add_child(tent); tent.position = ZoneBuilder.v3(d.tent); Toon.apply(tent, true); TurtleArms.wear(t); var bk: String = Progress.s.tworn.back
	if bk != "": var o: Node3D = Data.model("env", Data.tgear.items[bk].icon).instantiate(); t.deck.add_child(o); Toon.apply(o); o.position = Vector3(d.wear.arm[0], d.wear.arm[1], d.wear.arm[2]); o.rotation.y = PI; o.scale = Vector3.ONE * float(d.wear.arm[3])
	_fit()
func _turtle(w: float) -> void:
	if keep_stage(str([see, Progress.s.look, Progress.s.tworn])): return
	if see != "turtle": _beast(w, Beast.of(see)); return
	var vp := stage3d(Rect2(0, 0, w, H), Vector3(0, 24.0, 42.0), -28.5, 26.0); vp.name = "turtle"
	_pivot.rotation.y = YAW; var t := Turtle.new(); _pivot.add_child(t); t.rotation.y = PI; TurtleArms.wear(t); TurtleZones.surface(t.deck, 0, Vector2(13.4, 19.0)); var tent: Node3D = Data.model("env", "env_chief_tent").instantiate(); t.deck.add_child(tent); tent.position = Vector3(0, 0, -3.0); var tm := Toon.apply(tent, true)
	if Progress.s.look.tent != "":
		for m in tm: m.set_shader_parameter("tint", Color(Data.shop.looks[Progress.s.look.tent].tint))
	var bk: String = Progress.s.tworn.back
	if bk != "": var o: Node3D = Data.model("env", Data.tgear.items[bk].icon).instantiate(); t.deck.add_child(o); Toon.apply(o); o.position = Vector3(0, 0, -7.6); o.rotation.y = PI; o.scale = Vector3.ONE * 1.4
	_fit()
func _fit() -> void:
	var cam: Camera3D = _pivot.get_parent().find_children("*", "Camera3D", false, false)[0]; var v: Array = VIEW[see]; cam.far = 600.0; cam.global_position = cam.global_basis * Vector3(v[0], v[1], v[2])

func _tap(slot: String, id: String) -> void:
	if pick == slot and id != "": _info(id); return
	pick = "" if pick == slot else slot; rebuild()
func _process(_dt: float) -> void:
	if _pivot and is_instance_valid(_pivot) and not _drag: _pivot.rotation.y = YAW + sin(Time.get_ticks_msec() * 0.0004) * 0.22

func _how(d: Dictionary) -> String: return d.need if d.has("need") else "Tới ngày %d" % int(d.day)
func _info(id: String) -> void:
	var d: Dictionary = Data.tgear.items[id]; var own: bool = Progress.s.tgear.has(id); var lv := int(Progress.s.tgear.get(id, 0)); var L: Array = []; var A: Array = []
	for t: String in Progress.tg_text(id).split(", "): L.append([t.substr(0, 1).to_upper() + t.substr(1), "", UiKit.CREAM])
	if own:
		var on := Progress.tg_on(id); A.append(big_button("Tháo ra" if on else "Gắn", func() -> void: (Progress.tg_off(id) if on else Progress.tg_wear(id)); _did(true), UiKit.RED if on else UiKit.MOSS)); var c := Progress.up_cost("tgear", id)
		if not c.is_empty(): L.append(["Cấp %d: %s" % [lv + 1, Progress.tg_text(id, lv + 1)], "", Color("#8ef06a")])
		A.append(big_button("Cấp tối đa" if lv >= int(Data.tgear.max) else "Vùng sau nâng tiếp", func() -> void: pass, UiKit.AMBER, true) if c.is_empty() else pay_button("Nâng cấp", c, func() -> void: _did(Progress.level_item("tgear", id)); _quiet = true; _info(id)))
	elif Progress.tg_open(id): A.append(pay_button("Chế và gắn", d.cost, func() -> void: _did(Progress.tg_make(id)); _quiet = true; _info(id)))
	else: L.append(["Mở khoá: " + _how(d), "", UiKit.AMBER])
	popup(Data.icon(d.icon), _tier(id), d.name, ("%s · Cấp %d/%d" % [Data.tgear.slots[d.slot], lv, int(Data.tgear.max)]) if own else "%s · chưa có" % Data.tgear.slots[d.slot], d.desc, L, A)
func _did(ok: bool) -> void:
	Audio.sfx("xay_xong" if ok else "ui_khong_duoc", 0.7)
	if ok and on_change.is_valid(): on_change.call()
	rebuild()
func _day(b: Button) -> Button: return b if can_move else block(b, TurtleWorld.REARRANGE)
