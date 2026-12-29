extends "res://tests/test_b41.gd"
## Test B4.3.2.6, phần dạy chơi: mũi tên vàng từ vùng 2 (MD-34), ẩn đường vào quầy Nạp tới khi hạ trùm đầu, huy hiệu ở tab Thú, nút Nhân vật và thẻ chọn đường.
## Tham số: mui | nap | huy | hud | duong để chạy riêng từng phần; trống là chạy hết; anh = chụp ảnh (cần cửa sổ, thư mục ở biến ANH_OUT).

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var part := (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]; SV = "user://test_b43_day%s.json" % part; Progress.store = SaveStore.new(SV); _xoa()
	if part == "anh": await _anh()
	for k: String in ["mui", "nap", "huy", "hud", "duong"]:
		if part in ["", k]: Progress.pending_levels = 0; await call("_" + k)
	_cong([]); Data.shop.sell = false; _xoa()
	print("B43_DAY: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)
func _cong(l: Array) -> void:
	for k: String in Data.poi.on: Data.poi.on[k] = k in l

# ---------------- mũi tên vàng ----------------
func _du() -> Dictionary:  # công trình nào cũng đã dựng cấp 1
	var o := {}
	for id: String in Data.buildings.items: o[id] = 1
	return o
func _chi() -> Dictionary: return (tw.guide as TurtleGuide).pick()
func _dung_o(id: String) -> Dictionary: p.global_position = tw.plot_pos(id); return _chi()  # hỏi ngay, chưa qua khung hình nào nên đứng trong ô chưa góp gì
func _kho(go: int, da: int) -> void: Progress.s.wallet.wood = go; Progress.s.wallet.stone = da

func _mui() -> void:
	await fresh(4, {"bench": 1}); _kho(999, 999); var g := _dung_o("store")
	ok(Tribe.stage() == 1 and g.get("plot", "") == "bench" and String(g.text).begins_with("Nâng"), "vùng 1 giữ thứ tự cũ: đứng đâu cũng chỉ bàn chế tạo trước (%s)" % g.get("plot"))
	await fresh(4, {"bench": 3, "tower": 1}); _kho(999, 999); g = _dung_o("store")
	ok(g.get("plot", "") == "tower" and String(g.text).begins_with("Nâng"), "vùng 1 vẫn gợi ý nâng cấp theo thứ tự cũ (%s)" % g.get("plot"))
	await cave(2, L3, [], 0, 0); _kho(999, 999)
	ok(Tribe.stage() == 2 and tw.has_plot("lumber") and tw.has_plot("quarry") and Tribe.affordable("tower"), "vùng 2: Lán gỗ, Mỏ đá chưa dựng, chòi đủ tiền nâng")
	g = _dung_o("quarry"); ok(g.get("plot", "") == "quarry" and String(g.text).begins_with("Xây"), "chỉ ô mới gần nhất: đứng ở Mỏ đá (%s)" % g.get("plot"))
	g = _dung_o("lumber"); ok(g.get("plot", "") == "lumber", "không ép thứ tự: đứng ở Lán gỗ thì chỉ Lán gỗ (%s)" % g.get("plot"))
	g = _dung_o("tower"); ok(g.get("plot", "") != "tower" and Tribe.lv(String(g.get("plot", "bench"))) == 0, "đứng cạnh chòi còn nâng được vẫn chỉ ô chưa dựng (%s)" % g.get("plot"))
	_kho(0, 0); g = _chi(); ok(not g.has("plot") and g.get("p") == tw.exit_pos(), "không đủ đồ thì chỉ lối xuống đất")
	await cave(2, _du(), [], 0, 0); _kho(999, 999); g = _dung_o("tower")
	ok(Tribe.affordable("tower") and not g.has("plot") and g.get("p") == tw.exit_pos(), "chỉ còn việc nâng cấp thì mũi tên chỉ xuống đất (%s)" % g.get("plot"))
	Progress.s.rua.build.tower.broken = true; g = _dung_o("store"); ok(g.get("plot", "") == "tower" and String(g.text).begins_with("Sửa"), "công trình hỏng vẫn được chỉ (%s)" % g.get("text"))
	var b := _du(); b.erase("bronze"); await land(4, 3, b, ["gam"]); _kho(999, 999); g = _dung_o("store")
	ok(tw.has_plot("bronze") and g.get("plot", "") == "bronze", "Tháp đồng vừa mở cũng được chỉ (%s)" % g.get("plot"))

# ---------------- quầy Nạp ----------------
func _co_nut(ten: String) -> bool: return m.open != null and m.open.find_child(ten, true, false) != null
func _mo(q: String) -> void: await shut(); m.show_screen(q); await sec(0.2)

func _nap() -> void:
	Data.shop.sell = true; await fresh(9, {"bench": 1}); await _mo("shop")
	ok(not Tribe.done() and m.open is ShopScreen and not _co_nut("plus_gold") and not _co_nut("plus_gem"), "đang bán gói, chưa hạ trùm: ô tiền trên đầu màn không có dấu cộng")
	await _mo("topup"); ok(m.open == null, "chưa hạ trùm: lệnh mở Nạp không làm gì")
	await _mo("gift"); ok(m.open is ShopScreen and ShopScreen.sub == "day", "quà mỗi ngày vẫn mở được")
	await fresh(9, {"bench": 1}, ["won"]); await _mo("shop"); ok(Tribe.done() and _co_nut("plus_gold") and _co_nut("plus_gem"), "hạ trùm rồi: hai dấu cộng hiện")
	await _mo("topup"); ok(m.open is ShopScreen and ShopScreen.sub == "pack", "hạ trùm rồi: mở được Nạp")
	Data.shop.sell = false; await fresh(9, {"bench": 1}); await _mo("shop"); ok(_co_nut("plus_gold") and not _co_nut("plus_gem"), "không bán gói: dấu cộng Vỏ Sò vẫn dẫn tới Đổi")
	await _mo("topup"); ok(m.open is ShopScreen and ShopScreen.sub == "pack", "không bán gói: quầy Đổi mở được từ đầu"); await shut()

# ---------------- huy hiệu tab Thú ----------------
func _moi() -> bool: return m.open is KitScreen and m.open.find_child("sub_mount", true, false).find_child("theo_moi", false, false) != null
func _the(tab: String) -> void: var b: Button = m.open.find_child("sub_" + tab, true, false); b.pressed.emit(); await sec(0.15)
func _xem() -> bool: return Tribe.d().flags.has("tip:theo_xem")

func _huy() -> void:
	_cong(["trail"]); await cave(2, {"bench": 1, "pen": 1}); ok(int(Tribe.d().flags.get("tip:loi_D", 0)) == Tribe.day(), "sáng được dạy dấu chân")
	await _mo("hero"); ok(_moi() and not _xem(), "tab Thú có huy hiệu, đang ở tab Vũ khí thì chưa tính là đã xem")
	await shut(); await mo_lai(); await shut(); await _mo("hero"); ok(_moi(), "tắt mở lại cùng ngày, chưa xem: huy hiệu còn")
	var truoc := FileAccess.get_file_as_string(SV); await _the("mount")
	ok(not _moi() and _xem() and KitScreen.sub == "mount", "mở tab Thú thì huy hiệu mất")
	ok(FileAccess.get_file_as_string(SV) == truoc and not dia().rua.flags.has("tip:theo_xem"), "xem huy hiệu không ghi đĩa giữa ngày")
	await _the("wp"); ok(not _moi(), "quay lại tab khác: không hiện lại")
	Progress.commit(); await shut(); await mo_lai(); await shut(); await _mo("hero"); ok(not _moi() and dia().rua.flags.has("tip:theo_xem"), "qua mốc ghi rồi mở lại: không hiện lại")
	Tribe.d().flags.erase("tip:theo_xem"); (m.open as KitScreen).rebuild(); await sec(0.1); ok(_moi(), "cờ số ngày đọc từ đĩa về vẫn so đúng")
	Tribe.d().day = Tribe.day() + 1; (m.open as KitScreen).rebuild(); await sec(0.1); ok(not _moi() and not _xem(), "sang ngày khác: hết huy hiệu")
	Tribe.d().flags.erase("tip:loi_D"); (m.open as KitScreen).rebuild(); await sec(0.1); ok(not _moi(), "chưa được dạy thì không có huy hiệu")
	Tribe.d().flags["tip:loi_D"] = Tribe.day(); (m.open as KitScreen)._tap("mount", ""); await sec(0.15); ok(not _moi() and _xem(), "chạm ô thú cũng tính là đã xem"); await shut()

# ---------------- HUD ngoài màn chơi ----------------
func _cot() -> Array: await sec(0.6); return ["offer", "topup", "gift"].filter(func(q: String) -> bool: return m.hud._rails[1]._col.has_node("rail_" + q) and not m.hud._rails[1]._col.get_node("rail_" + q).is_queued_for_deletion())
func _bam_o_tien() -> void: var r: Rect2 = m.hud._purse.get_global_rect(); await click(r.position + Vector2(r.size.x * 0.25, r.size.y * 0.23)); await sec(0.3)  # ô Vỏ Sò
func _cham_hero() -> String: return String(m.hud._cham()[0][1])

func _hud() -> void:
	Data.shop.sell = true; await fresh(9, {"bench": 1}); var l: Array = await _cot()
	ok(not Tribe.done() and l == ["gift"], "đang bán gói, chưa hạ trùm: cột nút chỉ còn quà ngày %s" % [l]); ok(not m.hud._mo_nap(), "ô tiền không vẽ dấu cộng")
	await _bam_o_tien(); ok(m.open == null, "chạm ô Vỏ Sò không mở gì"); await shut(); await sec(1.5)
	var ve_ := [0]; m.hud._purse.draw.connect(func() -> void: ve_[0] += 1); await sec(0.3); var truoc: int = ve_[0]
	for q: String in Beast.OPEN: if Beast.OPEN[q] == "won": Tribe.d().flags["met:" + q] = true  # đã gặp cự thú mới, kẻo màn gặp mặt bật lên giữa lúc đo
	Tribe.d().flags["won"] = true; await sec(0.2); ok(ve_[0] > truoc and m.hud._mo_nap(), "vừa hạ trùm đầu là ô tiền vẽ lại, có dấu cộng (%d > %d)" % [ve_[0], truoc])
	l = await _cot(); ok(l == ["offer", "topup", "gift"], "hạ trùm rồi: hiện đủ Ưu đãi, Nạp ngọc, quà %s" % [l])
	await _bam_o_tien(); ok(m.open is ShopScreen and ShopScreen.sub == "pack", "chạm ô Vỏ Sò mở quầy Nạp"); await shut()
	Data.shop.sell = false; await fresh(9, {"bench": 1}); l = await _cot(); ok(l == ["gift"] and m.hud._mo_nap(), "không bán gói: không có Ưu đãi, Nạp; ô tiền giữ dấu cộng %s" % [l])
	await _bam_o_tien(); ok(m.open is ShopScreen and ShopScreen.sub == "pack", "không bán gói: chạm ô Vỏ Sò vẫn sang Đổi"); await shut()
	Progress.s.news = 0; Progress.s.sp = 0; Tribe.d().flags.erase("tip:loi_D"); ok(_cham_hero() == "", "chưa có gì mới: nút Nhân vật trơn (%s)" % _cham_hero())
	Tribe.d().flags["tip:loi_D"] = Tribe.day(); ok(_cham_hero() == "!", "sáng được dạy dấu chân: nút Nhân vật có !")
	Progress.s.sp = 2; Progress.s.news = 1; ok(_cham_hero() == "3" and m.hud._cham().filter(func(q: Array) -> bool: return q[0] == "hero").size() == 1, "đang có số thì giữ số, một chấm duy nhất")
	Progress.s.sp = 0; Progress.s.news = 0; Tribe.d().flags["tip:theo_xem"] = true; ok(_cham_hero() == "", "đã mở tab Thú thì hết")
	Tribe.d().flags.erase("tip:theo_xem"); Tribe.d().day = Tribe.day() + 1; ok(_cham_hero() == "", "sang ngày khác thì hết")

# ---------------- thẻ chọn đường ----------------
func _the_duong(day_kinds: Dictionary = {}, hoc: Array = [], cu: Array = []) -> RouteScreen:  # hoc: loại được dạy hôm nay, cu: được dạy hôm trước
	await shut(); var f: Dictionary = Tribe.d().flags
	for k: String in ["D", "M", "R", "A"]: f.erase("tip:loi_" + k)
	for k: String in hoc: f["tip:loi_" + k] = Tribe.day()
	for k: String in cu: f["tip:loi_" + k] = Tribe.day() - 1
	if not day_kinds.is_empty(): Tribe.d()["today"] = {"day": Tribe.day(), "kinds": day_kinds, "mat": "wood", "slot": "hat"}
	m._route(); await sec(0.3); return m.open as RouteScreen
func _dau(s: RouteScreen) -> Array: return ["safe", "danger"].filter(func(w_: String) -> bool: return s.find_child("way_" + w_, true, false).find_child("moi", false, false) != null)
func _gon(s: RouteScreen, ten: String) -> void:  # không chữ nào tràn; "!" nằm trong thẻ, không đè chữ
	var bad := {}; await _soat(ten, bad)
	for i: Control in s.find_children("moi", "", true, false):
		var r := i.get_global_rect(); var the: Control = i.get_parent()
		if not the.get_global_rect().encloses(r): bad["! lòi khỏi thẻ"] = ten
		for l: Label in the.find_children("*", "Label", true, false):
			var t := l.get_global_rect(); var wd := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x * l.get_global_transform().get_scale().x
			if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER: t = Rect2(t.position.x + (t.size.x - wd) * 0.5, t.position.y, wd, t.size.y)
			if t.intersects(r): bad["! đè chữ " + l.text] = ten
		if i.mouse_filter != Control.MOUSE_FILTER_IGNORE: bad["! chặn chạm"] = ten
	ok(bad.is_empty(), "%s: gọn trong khung %s" % [ten, bad])

func _duong() -> void:
	_cong(["trail", "vein", "alpha", "chest"]); await cave(2, {"bench": 3, "pen": 3}); var k: Dictionary = Tribe.today().kinds
	m._route(); await sec(0.3); var s := m.open as RouteScreen; ok(Tribe.needs_route() and _dau(s) == ["safe", "danger"], "sáng đầu gặp hai loại %s: cả hai thẻ có !" % [k])
	for q: Array in [[{"safe": "R", "danger": "A"}, ["R"], ["safe"]], [{"safe": "R", "danger": "A"}, ["A"], ["danger"]], [{"safe": "D", "danger": "M"}, ["D", "M"], ["safe", "danger"]], [{"safe": "D", "danger": "M"}, ["R", "A"], []]]:
		s = await _the_duong(q[0], q[1]); ok(_dau(s) == q[2], "lối %s, dạy %s: ! ở %s (được %s)" % [q[0].values(), q[1], q[2], _dau(s)]); await _gon(s, "thẻ %s dạy %s" % [q[0].values(), q[1]])
	s = await _the_duong({"safe": "R", "danger": "A"}, [], ["R", "A"]); ok(_dau(s).is_empty(), "dạy từ hôm trước: không còn !")
	_cong(["trail"]); await cave(2, {"bench": 3, "pen": 3}); s = await _the_duong({}, ["D", "M", "R", "A"])
	var co := ["safe", "danger"].filter(func(w_: String) -> bool: return s.find_child("trail_" + w_, true, false) != null)
	ok(co.size() == 1 and _dau(s) == co, "chỉ bật dấu chân: đúng thẻ có dấu chân mang ! (%s, %s)" % [co, _dau(s)]); await _gon(s, "thẻ cũ có dấu chân")
	s = await _the_duong({}, ["M", "R", "A"]); ok(_dau(s).is_empty(), "chỉ bật dấu chân, chưa dạy dấu chân: không !")
	_cong([]); s = await _the_duong({}, ["D", "M", "R", "A"]); ok(_dau(s).is_empty() and s.find_child("trail_*", true, false) == null, "tắt hết công tắc: thẻ y như cũ"); await shut()

# ---------------- ảnh soát bằng mắt ----------------
func _chup(ten: String) -> void:
	await sec(0.6); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [OS.get_environment("ANH_OUT"), ten]); print("ANH ", ten)
func _anh() -> void:
	_cong(["trail", "vein", "alpha", "chest"]); Data.shop.sell = true
	await fresh(4, {"bench": 1}); Progress.s.news = 0; Progress.s.sp = 0; await sec(8.0); await _chup("hud_truoc_trum")  # vùng 1, chưa hạ trùm; chờ thẻ quà sáng tắt
	for q: String in Beast.OPEN: if Beast.OPEN[q] == "won": Tribe.d().flags["met:" + q] = true
	Tribe.d().flags["won"] = true; await sec(1.0); await _chup("hud_sau_trum")
	await cave(2, {"bench": 3, "pen": 3}); Progress.s.news = 0; Progress.s.sp = 0; await sec(8.0); await _chup("hud_huy_hieu")
	m.show_screen("hero"); await _chup("tab_thu"); await shut()
	m._route(); await _chup("the_luat_moi"); await shut()
	_cong(["trail"]); await cave(2, {"bench": 3, "pen": 3}); await sec(3.0); m._route(); await _chup("the_dau_chan"); await shut()
	Data.shop.sell = false; _cong([])
