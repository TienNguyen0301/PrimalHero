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
## Chuyện ba ngày đầu: giữ được lều không, hôm nay làm được gì, ngày mai tới đâu. Không quảng cáo, không nhân đôi.
const DEEDS := {"nghe_rung": ["warn", "Đất rung"], "pha_tuong": ["hit", "Phá tường đá"], "du_da": ["stone", "Đủ đá chặn cổng"], "manh_sung": ["tg_horn", "Mảnh sừng"], "cau": ["wood", "Bắc cầu"], "qua_suoi": ["boot", "Qua suối"], "thay_bong": ["boss", "Bóng sừng"], "nghe_keu": ["chat", "Tiếng kêu cứu"]}
static func deeds() -> Array:  # việc hôm nay đã làm xong, theo thứ tự các bước trong chuyện
	return (Story.day().get("steps", []) as Array).map(func(q: Dictionary) -> String: return String(q.get("mark", ""))).filter(func(m: String) -> bool: return DEEDS.has(m) and Story.flag(m))
func _yen() -> String:  # lều còn bao nhiêu thì nói đúng chừng ấy
	var k := float(tw.tent.health.hp) / tw.tent.health.max_hp if tw and is_instance_valid(tw.tent) else 1.0
	return "Làng ngủ yên tới sáng." if k > 0.8 else ("Lều sứt mẻ, nhưng làng vẫn còn đây." if k > 0.4 else "Suýt nữa thì mất lều!")
static func story_night(bn: bool) -> bool: return Story.has() and not bn

func _story() -> void:
	can_close = false; frame("Giữ được lều!" if win else "Lều sập", "trophy" if win else "defeat", false, "none", "plaque_green" if win else "plaque_red")
	var c := card(true); c.name = "tent"; var h := UiKit.row(22); c.add_child(h); h.add_child(UiKit.icon("camp", 120))
	var say := UiKit.wrap(UiKit.label(_yen() if win else "Sáng ra đứng vào ô hỏng là sửa. Làng vẫn đi tiếp.", 36, UiKit.CREAM, UiKit.bold)); say.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(say); h.add_child(UiKit.icon("check" if win else "hammer", 100)); body.add_child(c)
	var done := deeds()
	if not done.is_empty():
		head("Hôm nay")
		var g := GridContainer.new(); g.columns = mini(3, done.size()); g.name = "deeds"; g.mouse_filter = Control.MOUSE_FILTER_IGNORE; g.add_theme_constant_override("h_separation", 12); body.add_child(g)
		for m: String in done:
			var v := UiKit.col(4); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; var i := UiKit.icon(DEEDS[m][0], 116); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(i); var l := UiKit.wrap(UiKit.label(DEEDS[m][1], 30, UiKit.CREAM, UiKit.bold, true)); v.add_child(l); g.add_child(v)
	var N := Journey.next()
	if not N.is_empty():
		head("Ngày mai")
		var p := card(false, 16); p.name = "tomorrow"; var r := UiKit.row(22); p.add_child(r); body.add_child(p)
		var pic := Control.new(); pic.custom_minimum_size = Vector2(230, 230); pic.mouse_filter = Control.MOUSE_FILTER_IGNORE; var tex := JourneyMapScreen.view_of(int(N.day)); r.add_child(pic)
		pic.draw.connect(func() -> void:
			pic.draw_texture_rect_region(Data.tex("art/" + String(RouteMap.region(0).art)), Rect2(Vector2.ZERO, pic.size), tex, Color(0.55, 0.60, 0.62))
			pic.draw_texture_rect(Data.icon(String(N.icon)), Rect2(pic.size * 0.5 - Vector2(80, 80), Vector2(160, 160)), false)
			pic.draw_rect(Rect2(Vector2.ZERO, pic.size), Color(UiKit.AMBER, 0.8), false, 5.0))
		var v := UiKit.col(8); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(v)
		var nm := UiKit.wrap(UiKit.label(String(N.name), 48, UiKit.AMBER, UiKit.title)); nm.name = "next_name"; v.add_child(nm)
		var w := UiKit.wrap(UiKit.label(String(N.wait), 36, UiKit.CREAM, UiKit.bold)); w.name = "next_wait"; v.add_child(w)
	var b := UiKit.button("Đi tiếp", func() -> void: close(); on_next.call(), UiKit.AMBER); b.name = "next"; b.custom_minimum_size.y = 150; body.add_child(b)

func build() -> void:
	if story_night(boss): _story(); return
	can_close = false; frame("Giữ được làng!" if win else "Lều sập", "trophy" if win else "defeat", false, "", "plaque_green" if win else "plaque_red"); var c := card(true); var h := UiKit.row(20); c.add_child(h); h.add_child(UiKit.icon("village" if win else "hammer", 120)); var t := ""
	if win: t = "Đêm %d đã qua. Sáng ra xây thêm nhà rồi xuống đất săn tiếp." % day
	elif tw and tw.siege_lost: t = "Làng vẫn nguyên, nhưng phải giữ ba đêm liền: sáng mai tính lại từ đêm thứ nhất."
	elif boss: t = Tribe.boss_name() + " phá sập lều. Làng vẫn nguyên. Đánh lại ngay, hoặc về sáng hôm nay săn thêm, nâng đồ rồi đánh."
	else: t = "Các công trình bị hỏng. Sửa chỉ tốn một phần tư giá, đứng vào ô là sửa. Không mất cấp, vẫn sang ngày mới."
	h.add_child(UiKit.wrap(UiKit.label(t, 38))); body.add_child(c)
	if tw and win and (int(tw.crew_got.wood) + int(tw.crew_got.stone)) > 0:
		var g := card(false, 20); var r := UiKit.row(14); g.add_child(r); r.add_child(UiKit.icon("village", 84)); r.add_child(UiKit.label(Data.turtle.work.text, 38, UiKit.CREAM, UiKit.bold)); r.add_child(UiKit.gap())
		for k: String in ["wood", "stone"]: r.add_child(UiKit.icon(k, 64)); r.add_child(UiKit.label("+%d" % int(tw.crew_got[k]), 40, UiKit.AMBER, UiKit.bold))
		body.add_child(g); _offer("double", "Nhân đôi đồ dân gom", tw.crew_double)
	if tw and not tw.pay.is_empty():
		var g := card(false, 20); var r := UiKit.row(14); g.add_child(r); r.add_child(UiKit.label("Thưởng giữ đêm", 38, UiKit.CREAM, UiKit.bold)); r.add_child(UiKit.gap())
		for k: String in tw.pay: r.add_child(UiKit.icon(Data.RES_ICON[k], 68)); r.add_child(UiKit.label("+%d" % int(tw.pay[k]), 42, UiKit.AMBER, UiKit.bold))
		body.add_child(g)
	if tw and tw.dropped > 0: _offer("lost", "Nhặt lại %d món đã rơi" % tw.dropped, tw.pick_lost)
	if not win and not boss and not (tw and tw.siege_lost): _offer("mend", "Sửa hết công trình", (func() -> void: Tribe.mend(); tw._show_built()))
	body.add_child(UiKit.button("Đánh lại ngay" if boss and not win else "Sang ngày mới", func() -> void: close(); on_next.call(), UiKit.AMBER))
	if boss and not win: body.add_child(UiKit.button("Chuẩn bị thêm", func() -> void: close(); on_prep.call()))

func _offer(place: String, t: String, cb: Callable) -> void:  # không bao giờ bắt buộc, dùng rồi thì ẩn
	if watch.is_valid() and Tribe.ad_ok(place): body.add_child(ad_button(t, func() -> void: watch.call(place, func() -> void: cb.call(); Audio.sfx("jingle_mo_khoa", 0.7); rebuild())))
