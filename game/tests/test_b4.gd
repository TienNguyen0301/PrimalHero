extends "res://tests/test_rua.gd"
## Test B4: trần cấp theo vùng không hạ đồ đã có, mốc mở đồ cự thú, Tháp đồng ngày 34, lực chiến đi đúng công thức đánh thật.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b4.json"; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	_tran(); _do_cu_thu(); _thap_dong(); _len_cap(); _luc_chien(); _luu_cu_b4(); await _sang_b4(); await _giao_dien_b4()
	print("B4: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func _o_vung(v: int, b: Dictionary = {}, them: int = 0) -> void:  # bản lưu trắng ở ngày thứ them+1 của vùng v, không dựng cảnh
	Progress.s = SaveStore.fresh(); var r: Dictionary = Progress.s.rua; r.day = int(BeastTry.START[v - 1]) + them
	for k in range(1, v):
		r.flags[Tribe.won_flag(k)] = true; r["ch%d" % (k + 1)] = int(BeastTry.START[k]); r.flags["ch%d" % (k + 1)] = true
	for id: String in b: r.build[id] = {"lv": b[id], "paid": {}, "broken": false}

func _tran() -> void:
	for q: Array in [[1, 3, 2], [2, 4, 3], [3, 5, 4], [4, 5, 5], [5, 5, 5]]:
		_o_vung(q[0]); ok(Tribe.stage() == q[0] and Tribe.max_lv() == q[1] and Progress.tg_max() == q[2], "vùng %d: công trình tới cấp %d, đồ cự thú tới cấp %d (%d, %d)" % [q[0], q[1], q[2], Tribe.max_lv(), Progress.tg_max()])
	_o_vung(2, {"bench": 4, "tower": 5, "fence": 5}); var dps := Tribe.tower_dps()
	ok(Tribe.lv("tower") == 5 and Tribe.full("tower") and Tribe.need("tower").is_empty() and dps == 68.0, "Chòi cấp 5 có từ trước ở vùng 2: giữ cấp 5 và sức 68, không nâng tiếp (%s)" % dps)
	Tribe.wreck(); ok(Tribe.lv("tower") == 5 and not Tribe.need("tower").is_empty(), "công trình vượt trần bị hỏng vẫn sửa được")
	Progress.s.wallet.merge({"wood": 9999, "stone": 9999}, true); while Tribe.can_give("tower") != "": if Tribe.give("tower") == "done": break
	ok(Tribe.lv("tower") == 5 and not Tribe.broken("tower"), "sửa xong vẫn cấp 5")
	_o_vung(2, {"tower": 3}); ok(not Tribe.full("tower") and not Tribe.need("tower").is_empty(), "vùng 2 nâng tiếp được từ cấp 3")
	_o_vung(1); Progress.s.wallet.gold = 9999; Progress.s.wallet.stone = 999; Progress.s.tgear = {"back_catapult": 2}; var g := Progress.have("gold")
	ok(not Progress.level_item("tgear", "back_catapult") and Progress.have("gold") == g, "vùng 1: đồ cự thú cấp 2 không nâng tiếp, không mất Vỏ Sò")
	Progress.s.tgear.back_catapult = 5; ok(Progress.tg_k("back_catapult") == 2.0 and Progress.up_cost("tgear", "back_catapult").is_empty(), "cấp 5 có từ trước ở vùng 1 giữ nguyên sức")
	_o_vung(2); Progress.s.wallet.gold = 9999; Progress.s.wallet.stone = 999; Progress.s.tgear = {"back_catapult": 2}
	ok(Progress.level_item("tgear", "back_catapult") and int(Progress.s.tgear.back_catapult) == 3, "sang vùng 2 thì lên cấp 3")

func _mo(id: String, day: int) -> bool:
	var v := 1
	for i in 5:
		if day >= BeastTry.START[i]: v = i + 1
	_o_vung(v, {}, day - int(BeastTry.START[v - 1])); return Progress.tg_open(id)

func _do_cu_thu() -> void:
	for q: Array in [["feet_stone", 14], ["back_ballista", 20], ["head_crown", 26]]:
		ok(not _mo(q[0], q[1] - 1) and _mo(q[0], q[1]), "%s mở đúng ngày %d" % [q[0], q[1]])
		ok(String(Data.tgear.items[q[0]].need).contains(str(q[1])), "%s: thẻ ghi đúng ngày" % q[0])
	_o_vung(2, {}, 7); Progress.s.rua.day = 99; ok(Tribe.day() == 99 and not Progress.tg_open("feet_stone"), "kẹt ở trùm 2 thì không tự mở theo số ngày sống")
	_o_vung(2, {}, 4); Progress.s.tgear = {"feet_stone": 2, "back_ballista": 1, "head_crown": 1}; Progress.s.tworn = {"shell": "", "head": "head_crown", "feet": "feet_stone", "back": "back_ballista"}
	var v := SaveStore.validate(Progress.s.duplicate(true)); ok(v.tgear.keys().size() == 3 and v.tworn.feet == "feet_stone" and v.tworn.head == "head_crown", "món chế từ trước mốc mới vẫn giữ và vẫn gắn")
	Progress.s = v; ok(Progress.tg_on("back_ballista") and Progress.village_dps() > 0, "và vẫn đánh")

func _thap_dong() -> void:
	ok(String(Data.buildings.items.bronze.open) == "gam", "Tháp đồng mở khi cứu Gầm")
	_o_vung(4, {"bench": 1}); ok(not Tribe.opened("bronze"), "vùng 4 chưa cứu Gầm: còn khoá")
	Progress.s.rua.flags["gam"] = true; ok(Tribe.opened("bronze") and not Tribe.opened("heart"), "cứu Gầm: mở Tháp đồng, Tượng Tim vẫn khoá")
	_o_vung(5, {"bench": 1, "bronze": 3}); Progress.s.rua.flags["won4"] = true; Progress.s.rua.flags.erase("gam"); ok(Tribe.opened("bronze") and Tribe.works("bronze") == 3, "bản lưu trước B4 đã qua trùm 4 mà không có cờ gam: Tháp đồng vẫn hoạt động")
	for b: String in ["triceratops", "dragon", "deer"]: ok(Beast.of(b).plots.has("bronze"), "%s có ô Tháp đồng" % b)
	for b: String in ["mammoth", "pangolin"]: ok(not Beast.of(b).plots.has("bronze"), "%s không có ô, như Lò rèn" % b)

func _len_cap() -> void:
	_o_vung(1); Progress.s.upgrades = {}; var seen := {}; var r := RandomNumberGenerator.new(); r.seed = 5
	for i in 200:
		for id in Progress.upgrade_choices(r): seen[id] = true
	ok(seen.has("area") and not Progress.s.weapons.has("fire_bomb"), "'Nổ rộng' hiện được, không cần bom lửa")
	var r0 := Progress.weapon_radius("rang"); Progress.s.upgrades["area"] = 3; ok(Progress.weapon_radius("rang") > r0, "và nới tầm nổ thật")
	for k: String in Data.prog.upgrades: Progress.s.upgrades[k] = int(Data.prog.upgrades[k].max)
	var g := Progress.have("gold"); Progress.pending_levels = 2; ok(Progress.upgrade_choices(r).is_empty(), "đã đủ mọi nét"); Progress.spare_levels()
	ok(Progress.pending_levels == 0 and Progress.have("gold") == g + 40, "hai cấp dư đổi 40 Vỏ Sò")

func _luc_chien() -> void:
	_o_vung(3, {"bench": 2}); Progress.s.weapons = {"sling": 30, "spear": 30}; Progress._auto_equip(); var p0 := Progress.power(); var d0 := Progress.hero_dps()
	var w := 0.0
	for id: String in Progress.s.equipped: w += float(Data.weapon(id).base_damage) * Progress.weapon_mult(id) / Progress.weapon_cd(id) * (1.0 + 0.35 * Progress.weapon_radius(id))
	ok(is_equal_approx(d0, w * (1.0 + Progress.crit() * (float(Data.weapons.crit_mult) - 1.0))), "sát thương trong lực chiến đi đúng hệ số và nhịp đánh thật")
	Progress.s.gear = {"neck": 40}; ok(Progress.power() > p0 and Progress.hero_dps() > d0, "đeo bùa: lực chiến tăng"); var p1 := Progress.power()
	Progress.s.gear["body"] = 40; ok(Progress.power() > p1, "mặc áo: lực chiến tăng"); var p2 := Progress.power()
	Progress.s.weapons.sling = 40; ok(Progress.power() > p2, "nâng Ná: lực chiến tăng"); var p3 := Progress.power()
	Progress.s.rua.build["bench"] = {"lv": 5, "paid": {}, "broken": false}; ok(Progress.power() > p3, "bàn chế tạo cấp cao: lực chiến tăng"); var p4 := Progress.power()
	var v0 := Progress.village_dps(); var h0 := Progress.village_hp()
	for id: String in ["tower", "fence", "spire", "bronze"]: Progress.s.rua.build[id] = {"lv": 3, "paid": {}, "broken": false}
	Progress.s.tgear = {"back_catapult": 3, "shell_plate": 1}; Progress.s.tworn = {"shell": "shell_plate", "head": "", "feet": "", "back": "back_catapult"}
	ok(Progress.power() == p4, "chòi, rào, đài, tháp, đồ cự thú không cộng vào lực chiến của hero")
	ok(Progress.village_dps() > v0 and Progress.village_hp() > h0, "mà cộng vào phòng thủ làng (%d sát thương/giây, %d máu)" % [Progress.village_dps(), Progress.village_hp()])
	var vd := Progress.village_dps(); Progress.s.rua.build["heart"] = {"lv": 5, "paid": {}, "broken": false}
	ok(Progress.power() == p4 and Progress.village_dps() > vd, "Tượng Tim: làng mạnh thêm, sát thương hero không đổi")
	Progress.s.rua.build["pen"] = {"lv": 5, "paid": {}, "broken": false}; Progress.s.rua.flags["gam"] = true; Progress.s.mounts = {"boar": 5}; Progress.s.mount = "boar"
	var pw := Progress.power(); Progress.riding = true; ok(Progress.power() == pw, "cưỡi thú hay đi bộ lực chiến như nhau"); Progress.riding = false

func _luu_cu_b4() -> void:  # 16 bản lưu mẫu và một bản vượt trần: không món nào tụt
	var dir := "res://tests/luu_mau"; var bad: Array = []; var num := 0
	for f: String in Array(DirAccess.get_files_at(dir)).filter(func(q: String) -> bool: return q.ends_with(".json")):
		var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + f)); Progress.s = SaveStore.validate(raw.duplicate(true)); num += 1
		for k: String in ["weapons", "gear", "tgear"]:
			for id: String in raw[k]: if int(Progress.s[k].get(id, -1)) != int(raw[k][id]): bad.append(f + " " + k + " " + id)
		for id: String in raw.rua.build: if Tribe.lv(id) != int(raw.rua.build[id].lv): bad.append(f + " công trình " + id)
		for q: String in raw.tworn: if String(Progress.s.tworn[q]) != String(raw.tworn[q]): bad.append(f + " gắn " + q)
	ok(num == 16 and bad.is_empty(), "16 bản lưu mẫu nạp lại giữ nguyên vũ khí, trang bị, đồ cự thú, công trình %s" % [bad.slice(0, 5)])
	_o_vung(2, {"bench": 5, "tower": 5, "store": 5, "fence": 5, "home": 5, "pen": 5, "lumber": 5, "quarry": 5}, 3); Progress.s.tgear = {"back_catapult": 5, "head_horn": 5}; var had := JSON.stringify(Progress.s.rua.build)
	Progress.unlock_weapons(); Progress.new_mounts(); Progress.new_tgear(); var v := SaveStore.validate(JSON.parse_string(JSON.stringify(Progress.s))); Progress.s = v
	ok(Data.buildings.items.keys().all(func(id: String) -> bool: return Tribe.lv(id) == (5 if had.contains('"%s":{' % id) else 0)) and int(v.tgear.back_catapult) == 5 and int(v.tgear.head_horn) == 5, "bản lưu vượt trần: lưu rồi nạp lại không hạ cấp nào")
	ok(Tribe.gifts()[0] >= 2 and Tribe.mount_open("zebra") == Progress.s.rua.flags.has("won2") and Tribe.cap() >= 240, "quà chuồng, kho vẫn theo cấp đang có")

func _sang_b4() -> void:
	pre = {"ch2": 6, "ch3": 14, "ch4": 26, "beast": "triceratops"}
	await fresh(33, {"bench": 1}, ["won", "won2", "won3", "bup", "meo", "veo", "gam", "plots2", "heart", "heart2", "heart3", "ch2", "ch3", "ch4", "met:mammoth", "met:pangolin", "met:triceratops"], 999, 999); await shut(); pre = {}
	ok(tw._bid == "triceratops" and tw.has_plot("bronze") and Tribe.opened("bronze"), "trên Ba Sừng ở vùng 4 có ô Tháp đồng đang mở (%s)" % tw._bid)
	if tw.has_plot("bronze"):
		p.global_position = tw.plot_pos("bronze"); await sec(20.0); ok(Tribe.lv("bronze") >= 1, "đứng vào ô thì dựng được (cấp %d, đã góp %s)" % [Tribe.lv("bronze"), Tribe.st("bronze").paid])

func _giao_dien_b4() -> void:
	pre = {"ch2": 6}; await fresh(8, {"bench": 3, "tower": 5, "fence": 2}, ["won", "bup", "heart", "ch2", "plots2"]); await shut(); pre = {}
	m.show_screen("village"); await sec(0.3); ok(Tribe.stage() == 2 and _text(m.open, "Phòng thủ làng:"), "màn Làng có dòng phòng thủ làng")
	await shut()
	Progress.s.tgear = {"back_catapult": 3}; Progress.s.wallet.gold = 999; m.show_screen("turtle"); await sec(0.3); (m.open as TurtleScreen)._info("back_catapult"); await sec(0.2)
	ok(_nut(m.open, "Vùng sau nâng tiếp") != null, "đồ cự thú hết trần vùng: ghi rõ là vùng sau nâng tiếp"); await shut()
