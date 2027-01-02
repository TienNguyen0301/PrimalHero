extends "res://tests/test_rua.gd"
## Test B2: mốc mở 6 vũ khí, mọi nguồn nhận đều tôn trọng mốc, đồ có từ trước giữ nguyên, giao diện báo điều còn thiếu.

const FLAG := {"bow": "won", "rang": "meo", "blow": "won2", "xbow": "won3"}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b2.json"; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	_moc(); _nguon(); _lich(); _luu_cu_b2(); _gia_va_qua(); await _sang(); await _giao_dien()
	print("B2: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func _moi(day: int = 1, b: Dictionary = {}, fl: Array = []) -> void:  # bản lưu trắng, không dựng cảnh
	Progress.s = SaveStore.fresh(); Progress.s.rua.day = day
	for id: String in b: Progress.s.rua.build[id] = {"lv": b[id], "paid": {}, "broken": false}
	for f: String in fl: Progress.s.rua.flags[f] = true

func _co() -> Array: return Data.weapons.fam_order.filter(func(q: String) -> bool: return Progress.s.weapons.has(q))

func _moc() -> void:  # trước, đúng và sau mốc
	_moi(1, {"bench": 1}); Progress.unlock_weapons(); ok(not Progress.weapon_open("spear") and _co() == ["sling"], "Lao: ngày 1 dù có bàn vẫn chưa mở")
	_moi(2, {"bench": 1}); Progress.unlock_weapons(); ok(_co() == ["sling", "spear"], "Lao: ngày 2 có bàn thì nhận")
	_moi(5); Progress.unlock_weapons(); ok(_co() == ["sling"], "Lao: ngày 5 chưa có bàn thì chưa trao")
	_moi(6); Progress.unlock_weapons(); ok(_co() == ["sling", "spear"], "Lao: ngày 6 trao cả khi chưa có bàn")
	for id: String in FLAG:
		_moi(100); ok(not Progress.weapon_open(id) and not Progress.grant_weapon(id), "%s: chưa có cờ %s thì ngày 100 vẫn khoá" % [id, FLAG[id]])
		_moi(1, {}, [FLAG[id]]); ok(Progress.weapon_open(id) and Progress.grant_weapon(id) and not Progress.grant_weapon(id), "%s: có cờ thì nhận đúng một lần" % id)
		ok(Progress.weapon_need(id) != "", "%s: có câu báo điều kiện" % id)
	ok(FLAG.bow == Tribe.won_flag(1) and FLAG.blow == Tribe.won_flag(2) and FLAG.xbow == Tribe.won_flag(3) and FLAG.rang == Tribe.SAVED[2][0], "cờ mở khớp cờ cốt truyện")
	_moi(); Progress.s.weapons = {"sling": 1}; ok(Progress.next_weapon() == "spear", "kế tiếp của bản mới là Lao")
	_moi(8, {"bench": 1}); Progress.unlock_weapons(); ok(Progress.next_weapon() == "bow" and Progress.ready_weapon() == "", "trùm đến muộn: ngày 8 chưa hạ Vua Sừng Đá thì chưa có Cung")
	ok(Progress.weapon_gain_text().contains("Lõi Thú") and Progress.weapon_gain_text().contains("Vua Sừng Đá"), "cửa hàng nói trước: ra Lõi Thú (%s)" % Progress.weapon_gain_text())

func _nguon() -> void:  # không nguồn nào đi vòng được mốc, 20 hạt giống
	var lo := 0; var loi := 0; var n_core := 0
	for sd in 20:
		seed(100 + sd); _moi(1, {"bench": 1, "forge": 1}); Progress.s.wallet.merge({"gold": 99999, "gem": 9999, "wood": 9999, "stone": 9999}, true)
		var c0 := Progress.have("core")
		for i in 6: if Progress.loot_weapon() != "core": lo += 1
		n_core += Progress.have("core") - c0
		for i in 9: Progress.s.rua.forged = i; var got := Progress.forge(); if Data.has_weapon(got): lo += 1
		for day in range(1, 2):
			var d := Progress.deals()
			for i in d.size(): Progress.buy_deal(i)
		for kind: String in Data.shop.chests: Progress.open_chest(kind)
		for id: String in Data.weapons.fam_order: if id != "sling" and Progress.grant_weapon(id): lo += 1
		if _co() != ["sling"]: loi += 1
	ok(lo == 0 and loi == 0, "ngày 1: loot, lò rèn, cửa hàng, rương, grant đều không ra vũ khí sớm (%d lọt)" % (lo + loi))
	ok(n_core == 120, "mỗi lần chưa tới mốc bù đúng 1 Lõi Thú (%d/120)" % n_core)
	_moi(1); Tribe.d()["event"] = {"kind": "trader", "day": 1, "got": []}; Progress.s.wallet.gold = 9999
	var ok_buy := TraderScreen.buy("weapon"); ok(ok_buy and _co() == ["sling"] and Progress.have("core") == 1, "lái buôn bán 'Vũ khí' khi chưa tới mốc chỉ ra 1 Lõi Thú (%s)" % ok_buy)
	for id: String in ["bow", "xbow"]:
		var g := Progress.have("gold"); ok(not Progress.level_item("weapon", id) and not Progress.evolve(id) and Progress.have("gold") == g and not Progress.s.weapons.has(id), "%s chưa có: không nâng, không tiến hoá, không mất tiền" % id)
		Progress.carry(id); Progress.carry_at("stone", id); ok(not id in Progress.s.load.values(), "%s chưa có: không mang được" % id)

func _lich() -> void:  # đi đủ 45 ngày theo mốc cốt truyện: không loại nào bị kẹt
	for bench: bool in [true, false]:
		_moi(); var at := {}
		for day in range(1, 46):
			Progress.s.rua.day = day
			if bench: Progress.s.rua.build["bench"] = {"lv": 1, "paid": {}, "broken": false}
			for q: Array in [["won", 6], ["won2", 14], ["won3", 26]]:
				if day >= q[1]: Progress.s.rua.flags[q[0]] = true
			if day >= 9: Progress.s.rua.flags["meo"] = true
			Progress.unlock_weapons()
			for id: String in _co(): if not at.has(id): at[id] = day
		ok(at == {"sling": 1, "spear": 2 if bench else 6, "bow": 6, "rang": 9, "blow": 14, "xbow": 26}, "lịch nhận (%s bàn): %s" % ["có" if bench else "không", at])
	ok(_co().size() == 6 and Progress.loot_weapon() == "core" and Progress.next_weapon() == "", "đủ 6 loại thì rương ra Lõi Thú")
	_moi(30, {}, ["won", "won2", "meo"]); Progress.unlock_weapons(); ok(not Progress.s.weapons.has("xbow") and Progress.next_weapon() == "xbow", "kẹt ở trùm 3 thì Nỏ chờ, không tự mở theo ngày")
	ok(Progress.s.weapons.size() == 5, "nhưng 5 loại còn lại đủ để đánh tiếp")

func _luu_cu_b2() -> void:  # đồ có từ trước B2: giữ nguyên, dùng được, nâng được
	var dir := "res://tests/luu_mau"; var bad: Array = []; var som := 0
	for f: String in Array(DirAccess.get_files_at(dir)).filter(func(q: String) -> bool: return q.ends_with(".json")):
		var v := SaveStore.validate(JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + f))); Progress.s = v
		var had: Dictionary = v.weapons.duplicate(); var load_: Dictionary = v.load.duplicate(); var w: Dictionary = v.wallet.duplicate()
		for id: String in had: if not Progress.weapon_open(id): som += 1
		Progress.unlock_weapons()
		for id: String in had: if int(Progress.s.weapons.get(id, -1)) != int(had[id]): bad.append("%s %s đổi" % [f, id])
		for k: String in load_: if load_[k] != "" and Progress.s.load[k] != load_[k]: bad.append("%s ô %s đổi" % [f, k])
		for k: String in w: if k != "core" and int(Progress.s.wallet[k]) != int(w[k]): bad.append("%s ví %s đổi" % [f, k])
	ok(bad.is_empty(), "16 bản lưu mẫu: vũ khí, ô mang, ví giữ nguyên %s" % [bad])
	print("     (trong bản lưu mẫu có %d món đã sở hữu trước mốc mới)" % som)
	_moi(3, {"bench": 1}); Progress.s.weapons = {"sling": 12, "xbow": 22, "bow": 5}; Progress.carry_at("stone", "xbow"); Progress.carry_at("b1", "bow"); Progress.s.wallet.gold = 500
	var sv := SaveStore.validate(JSON.parse_string(JSON.stringify(Progress.s))); Progress.s = sv; Progress.unlock_weapons()
	ok(int(Progress.s.weapons.xbow) == 22 and int(Progress.s.weapons.bow) == 5 and Progress.s.load.stone == "xbow" and Progress.s.load.b1 == "bow", "Nỏ, Cung có từ trước mốc: còn nguyên cấp và ô mang")
	ok(Progress.level_item("weapon", "xbow") and int(Progress.s.weapons.xbow) == 23, "và vẫn nâng cấp được")
	Progress.uncarry("xbow"); Progress.carry("xbow"); ok("xbow" in Progress.s.load.values(), "tháo ra mang lại được")
	ok(Progress.weapon_open("xbow") == false and Progress.weapon_mult("xbow") > 1.0, "điều kiện mở chỉ áp cho việc nhận thêm, không áp cho việc dùng")

func _gia_va_qua() -> void:
	ok(Data.gear.rule.cost.map(func(x: Variant) -> int: return int(x)) == [4, 5, 8, 15, 18, 24, 26, 26], "giá nâng trang bị theo bậc đúng bảng B2")
	var want := [[1, 1], [1, 1], [1, 2], [2, 1], [2, 2]]; var got: Array = []
	for lv in range(1, 6): _moi(10, {"pen": lv}, ["won"]); got.append([int(Tribe.gifts()[0]), int(Tribe.gifts()[1])])
	ok(got == want, "quà chuồng thú cấp 1–5: %s" % [got])

func _sang() -> void:  # qua game thật: sáng ngày, đổi vùng, cứu người, bàn lên cấp
	await fresh(1, {"bench": 1}); ok(_co() == ["sling"], "vào ngày 1 chỉ có Ná")
	tw.morning(); await shut(); ok(Tribe.day() == 2 and _co() == ["sling", "spear"], "sáng ngày 2 nhận Lao")
	await fresh(5, {"bench": 1}); ok(_co() == ["sling", "spear"], "ngày 5: chưa có Cung"); tw.morning(); await shut(); ok(not Progress.s.weapons.has("bow"), "sáng 6 chưa hạ trùm: vẫn chưa có")
	Progress.s.rua.flags["won"] = true; tw.morning(); await shut(); ok(Progress.s.weapons.has("bow") and "bow" in Progress.s.load.values(), "hạ Vua Sừng Đá rồi: sáng ra có Cung, tự mang vào ô trống")
	for q: Array in [[9, ["won", "meo"], "rang"], [14, ["won", "meo", "won2"], "blow"], [26, ["won", "meo", "won2", "won3"], "xbow"]]:
		await fresh(q[0], {"bench": 1}, q[1]); ok(Progress.s.weapons.has(q[2]), "mở bản lưu ngày %d đã qua mốc: có %s" % [q[0], q[2]])
		var t := Progress.tier(q[2]); ok(t == maxi(1, Progress.tier_open() - 1), "%s vào bậc %d" % [q[2], t])
	await fresh(8, {"bench": 1}, [], 200, 200); var c0 := Progress.have("core"); var w0: Dictionary = Progress.s.weapons.duplicate(); p.global_position = tw.plot_pos("bench"); await sec(4.0)
	ok(Tribe.lv("bench") >= 2 and Progress.s.weapons == w0 and Progress.have("core") >= c0 + 1, "bàn lên cấp %d: ra Lõi Thú (%d), không ra vũ khí" % [Tribe.lv("bench"), Progress.have("core") - c0])

func _giao_dien() -> void:
	await fresh(3, {"bench": 1}); await shut()
	m.show_screen("hero"); await sec(0.3); var ks := m.open as KitScreen
	ok(_text(ks.find_child("wp_bow", true, false), "Hạ Vua Sừng Đá") and _text(ks.find_child("wp_xbow", true, false), "Chưa mở"), "màn Nhân vật luôn hiện mục tiêu kế tiếp, ngay trên thẻ của món đó")
	for id: String in FLAG:
		ks._quiet = true; ks._info("wp", id); await sec(0.15); ok(_text(ks, Progress.weapon_need(id)) and _nut(ks, "Mang") == null and _nut(ks, "Nâng cấp") == null, "thẻ %s khoá: báo '%s', không có nút mang/nâng" % [id, Progress.weapon_need(id)]); ks.shut_pop()
	await shut()
	m.show_screen("evolve"); await sec(0.3); (m.open as EvolveScreen)._choose("xbow"); await sec(0.2); var nb := _nut(m.open, "Chưa có loại này"); ok(nb != null and nb.get_meta("why", "") == "Hạ Gùm" and m.open.find_child("tien_hoa", true, false) == null, "màn tiến hoá: loại khoá không tiến hoá được, bấm thì báo mốc")
	await shut()
	Tribe.d()["event"] = {"kind": "trader", "day": Tribe.day(), "got": []}; Progress.s.wallet.gold = 999; m._show(Late.make("turtle/trader_screen")); await sec(0.3); ok(_text(m.open, "Ra 1 Lõi Thú. Cung: Hạ Vua Sừng Đá"), "lái buôn ghi rõ sẽ ra gì")
	await shut()
	ShopScreen.sub = "day"; var co_vk := false
	for d in range(3, 14):
		Progress.s.rua.day = d
		if Progress.deals().any(func(q: Dictionary) -> bool: return q.k == "weapon"): co_vk = true; break
	m.show_screen("shop"); await sec(0.3); ok(co_vk and _text(m.open, "Chưa tới mốc mở") and _text(m.open, "1 Lõi Thú"), "cửa hàng ghi Lõi Thú khi chưa tới mốc")
