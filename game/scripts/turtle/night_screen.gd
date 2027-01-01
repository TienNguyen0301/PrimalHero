class_name NightScreen
extends Screen
## Kết quả một đêm: giữ được làng, hoặc lều sập và phải sửa nhà.
var win: bool = false
var boss: bool = false
var day: int = 1
var on_next: Callable
var on_prep: Callable  # thua trùm vùng 1–4: về sáng cùng ngày chuẩn bị thêm
var watch: Callable
var tw: TurtleWorld
## Chuyện ba ngày đầu: một liếc là hiểu. Lều nguyên hay sứt, việc đã làm bằng hình, ngày mai tới đâu. Không quảng cáo, không nhân đôi.
const DEEDS := {"cuu_dan": ["heart", "Cứu bạn"], "manh_am": ["fire", "Lửa"], "dung_tower": ["target", "Chòi gác"], "pha_tuong": ["hit", "Phá tường"], "du_da": ["stone", "Chặn cổng"], "manh_sung": ["tg_horn", "Mảnh sừng"], "cau": ["wood", "Bắc cầu"], "qua_suoi": ["boot", "Qua suối"], "thay_tui": ["bag", "Túi nhỏ"], "thay_bong": ["boss", "Bóng sừng"], "nghe_keu": ["heart", "Kêu cứu"], "dung_fence": ["shield", "Hàng rào"],
	"giap_vo": ["armorbreak", "Vỡ giáp"], "cuu_bup": ["heart", "Cứu Bụp"], "thoat_hem": ["boot", "Thoát hẻm"], "da_tang": ["stone", "Đá tảng"], "may_ban": ["tg_catapult", "Máy bắn đá"], "mo_cua": ["check", "Mở cửa"], "con_non": ["con_non", "Con non"], "tru_da": ["shield", "Trụ đá"], "lay_da": ["heart_stone", "Đá Tim"]}
static func deeds() -> Array:  # việc hôm nay đã làm xong, theo thứ tự các bước trong chuyện
	var all: Array = Story.day().get("deeds", (Story.day().get("steps", []) as Array).map(func(q: Dictionary) -> String: return String(q.get("mark", ""))))
	var l: Array = all.filter(func(m: String) -> bool: return DEEDS.has(m) and Story.flag(m))
	if "cau" in l: l.erase("qua_suoi")  # bắc cầu rồi thì qua suối là đương nhiên
	return l
func tent_k() -> float: return clampf(float(tw.tent.health.hp) / tw.tent.health.max_hp, 0.0, 1.0) if tw and is_instance_valid(tw.tent) else 1.0
func _yen(k: float) -> String:  # lều còn bao nhiêu thì nói đúng chừng ấy
	return "Làng ngủ yên" if k > 0.8 else ("Lều sứt mẻ" if k > 0.4 else "Suýt mất lều!")
static func story_night(bn: bool) -> bool: return Story.has() and not bn

func _tent_pic(k: float) -> Control:  # lều nguyên, sứt hay sập; thanh máu dưới chân đúng mức còn lại
	var c := Control.new(); c.custom_minimum_size = Vector2(0, 250); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.set_meta("cracks", 0 if win and k > 0.8 else (1 if win and k > 0.4 else (2 if win else 3)))
	c.draw.connect(func() -> void:
		var mid := c.size.x * 0.5; var n: int = c.get_meta("cracks"); var col := Color("#62b22f") if k > 0.4 and win else Color("#d8432f")
		c.draw_circle(Vector2(mid, 110), 112, Color(col, 0.16)); c.draw_set_transform(Vector2(mid, 196), deg_to_rad(-9.0 if not win else 0.0), Vector2(1, 0.62 if not win else 1.0))
		c.draw_texture_rect(Data.icon("camp"), Rect2(-100, -196, 200, 200), false, Color.WHITE if win else Color(0.62, 0.55, 0.52)); c.draw_set_transform(Vector2.ZERO)
		var L := [[Vector2(-30, 40), Vector2(-8, 74), Vector2(-34, 100), Vector2(-14, 136)], [Vector2(46, 60), Vector2(22, 96), Vector2(44, 122), Vector2(30, 160)], [Vector2(2, 20), Vector2(14, 60), Vector2(-4, 92), Vector2(10, 130)]]
		for i in n:
			var pts := PackedVector2Array(); for p: Vector2 in L[i]: pts.append(p + Vector2(mid, 14))
			c.draw_polyline(pts, Color("#1a120c"), 12.0, true); c.draw_polyline(pts, Color("#ff7a50"), 4.0, true)
		c.draw_style_box(UiKit.box(Color("#0b1310"), 14, 0), Rect2(mid - 170, 214, 340, 30))
		if k > 0.0 and win: c.draw_style_box(UiKit.box(col, 12, 0), Rect2(mid - 166, 218, maxf(24.0, 332.0 * k), 22))
		c.draw_texture_rect(Data.icon("check" if win and n == 0 else "hammer"), Rect2(mid + 100, 110, 100, 100), false))
	return c

func _story() -> void:
	can_close = false; var k := tent_k(); frame(NoRead.t("Giữ được lều!" if win else "Lều sập"), "trophy" if win else "defeat", false, "none", "plaque_green" if win else "plaque_red")
	var c := UiKit.col(4); c.name = "tent"; c.add_child(_tent_pic(k)); body.add_child(c)
	var say := NoRead.t(_yen(k) if win else "Sáng ra sửa lại")
	if say != "": c.add_child(UiKit.label(say, 40, UiKit.CREAM, UiKit.bold, true))
	var done := deeds()
	if not done.is_empty():
		var g := GridContainer.new(); g.columns = mini(3, done.size()); g.name = "deeds"; g.mouse_filter = Control.MOUSE_FILTER_IGNORE; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); body.add_child(g)
		for m: String in done:
			var p := PanelContainer.new(); p.name = m; p.add_theme_stylebox_override("panel", UiKit.box(Color("#22332c"), 30, 0, UiKit.CREAM, 10)); p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; g.add_child(p)
			var v := UiKit.col(0); p.add_child(v); var i := UiKit.icon(DEEDS[m][0], 116); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(i)
			i.draw.connect(func() -> void: i.draw_texture_rect(Data.icon("check"), Rect2(i.size - Vector2(46, 46), Vector2(50, 50)), false))
			var word := NoRead.t(DEEDS[m][1])
			if word != "": v.add_child(UiKit.wrap(UiKit.label(word, 30, UiKit.CREAM, UiKit.bold, true)))
	var N := {} if Story.rule("dawn") != null else Journey.next()  # ngày 1 đã lướt máy quay tới nơi kế lúc trời sáng
	if not N.is_empty():
		var v := UiKit.col(8); v.name = "tomorrow"; body.add_child(v)
		var pic := Control.new(); pic.name = "next_pic"; pic.custom_minimum_size = Vector2(0, 260); pic.mouse_filter = Control.MOUSE_FILTER_IGNORE; var tex := JourneyMapScreen.view_of(int(N.day)); v.add_child(pic)
		pic.draw.connect(func() -> void:
			var r := Rect2(pic.size.x * 0.5 - 130, 0, 260, 260); pic.draw_texture_rect_region(Data.tex("art/" + String(RouteMap.region(0).art)), r, tex, Color(0.62, 0.66, 0.68))
			pic.draw_texture_rect(Data.icon(String(N.icon)), Rect2(r.get_center() - Vector2(90, 90), Vector2(180, 180)), false)
			pic.draw_rect(r, Color(UiKit.AMBER, 0.8), false, 5.0)
			var a := Vector2(r.position.x - 70, 130); pic.draw_polyline(PackedVector2Array([a + Vector2(-20, -40), a + Vector2(24, 0), a + Vector2(-20, 40)]), UiKit.AMBER, 16.0, true))
		var word := NoRead.t(String(N.name))
		if word != "": var nm := UiKit.wrap(UiKit.label(word, 48, UiKit.AMBER, UiKit.title, true)); nm.name = "next_name"; v.add_child(nm)
	var b := UiKit.button("Đi tiếp", func() -> void: close(); on_next.call(), UiKit.AMBER); b.name = "next"; b.custom_minimum_size.y = 150; body.add_child(b)

func build() -> void:
	if story_night(boss): _story(); return
	can_close = false; frame("Giữ được làng!" if win else "Lều sập", "trophy" if win else "defeat", false, "", "plaque_green" if win else "plaque_red"); var c := card(true); var h := UiKit.row(20); c.add_child(h); h.add_child(UiKit.icon("village" if win else "hammer", 120)); var t := ""
	if win: t = "Đêm %d đã qua. Sáng ra xây thêm nhà rồi xuống đất săn tiếp." % day
	elif tw and tw.siege_lost: t = "Làng vẫn nguyên, nhưng phải giữ ba đêm liền: sáng mai tính lại từ đêm thứ nhất."
	elif boss: t = Tribe.boss_name() + " phá sập lều. Làng vẫn nguyên. Đánh lại ngay, hoặc về sáng hôm nay săn thêm, nâng đồ rồi đánh."
	else: t = "Các công trình bị hỏng. Sửa chỉ tốn một phần tư giá, đứng vào ô là sửa. Không mất cấp, vẫn sang ngày mới."
	h.add_child(UiKit.wrap(UiKit.label(NoRead.t(t), 38))); body.add_child(c)
	if tw and win and (int(tw.crew_got.wood) + int(tw.crew_got.stone)) > 0:
		var g := card(false, 20); var r := UiKit.row(14); g.add_child(r); r.add_child(UiKit.icon("village", 84)); r.add_child(UiKit.label(NoRead.t(Data.turtle.work.text), 38, UiKit.CREAM, UiKit.bold)); r.add_child(UiKit.gap())
		for k: String in ["wood", "stone"]: r.add_child(UiKit.icon(k, 64)); r.add_child(UiKit.label("+%d" % int(tw.crew_got[k]), 40, UiKit.AMBER, UiKit.bold))
		body.add_child(g); _offer("double", "Nhân đôi đồ dân gom", tw.crew_double)
	if tw and not tw.pay.is_empty():
		var g := card(false, 20); var r := UiKit.row(14); g.add_child(r); r.add_child(UiKit.label(NoRead.t("Thưởng giữ đêm"), 38, UiKit.CREAM, UiKit.bold)); r.add_child(UiKit.gap())
		for k: String in tw.pay: r.add_child(UiKit.icon(Data.RES_ICON[k], 68)); r.add_child(UiKit.label("+%d" % int(tw.pay[k]), 42, UiKit.AMBER, UiKit.bold))
		body.add_child(g)
	if tw and tw.dropped > 0: _offer("lost", "Nhặt lại %d món đã rơi" % tw.dropped, tw.pick_lost)
	if not win and not boss and not (tw and tw.siege_lost): _offer("mend", "Sửa hết công trình", (func() -> void: Tribe.mend(); tw._show_built()))
	body.add_child(UiKit.button("Đánh lại ngay" if boss and not win else "Sang ngày mới", func() -> void: close(); on_next.call(), UiKit.AMBER))
	if boss and not win: body.add_child(UiKit.button("Chuẩn bị thêm", func() -> void: close(); on_prep.call()))

func _offer(place: String, t: String, cb: Callable) -> void:  # không bao giờ bắt buộc, dùng rồi thì ẩn
	if watch.is_valid() and Tribe.ad_ok(place): body.add_child(ad_button(t, func() -> void: watch.call(place, func() -> void: cb.call(); Audio.sfx("jingle_mo_khoa", 0.7); rebuild())))
