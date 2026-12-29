extends "res://tests/test_b41.gd"
## Test B4.3.2.6, phần dạy chơi: mũi tên vàng từ vùng 2 (MD-34), ẩn đường vào quầy Nạp tới khi hạ trùm đầu, huy hiệu ở tab Thú.
## Tham số: mui | nap | huy để chạy riêng từng phần; trống là chạy hết.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var part := (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]; SV = "user://test_b43_day%s.json" % part; Progress.store = SaveStore.new(SV); _xoa()
	for k: String in ["mui", "nap", "huy"]:
		if part in ["", k]: await call("_" + k)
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
