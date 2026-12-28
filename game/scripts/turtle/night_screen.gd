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
func build() -> void:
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
