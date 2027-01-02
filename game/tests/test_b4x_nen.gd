extends Node3D
## Nền B4X: lịch theo bản lưu, công tắc, Journey, luật chuyện, thẻ nét. Vùng 2 trở đi lịch mới phải trùng số cân bằng với lịch cũ.
var n: int = 0
var fails: int = 0
func ok(c: bool, t: String) -> void:
	n += 1; fails += 0 if c else 1; print(("  DAT  " if c else "  HONG  ") + t)

func _ready() -> void:
	seed(5); Progress.mode = "rua"; Progress.store = SaveStore.new("user://b4x_nen.json"); _xoa()
	_lich(); _luot_moi(); _ban_cu(); _luu(); _tat(); _hanh_trinh(); _chuyen(); _the()
	_xoa(); print("B4X_NEN: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)
func _xoa() -> void:
	for f in DirAccess.get_files_at("user://"): if f.begins_with("b4x_nen"): DirAccess.remove_absolute("user://" + f)

func _dat(v: int, c: int, cal: bool) -> void:  # đặt bản lưu ở ngày thứ c của vùng v
	Progress.s = SaveStore.fresh(); var r: Dictionary = Progress.s.rua; var l: Array = [7, 8, 12, 13, 5] if cal else [5, 8, 12, 15, 5]
	if cal: B4x.begin(Progress.s)
	var o := 0
	for k in range(1, v): r.flags["won" if k == 1 else "won%d" % k] = true; r.flags["heart" if k == 1 else "heart%d" % k] = true; o += int(l[k - 1]); r["ch%d" % (k + 1)] = o + 1; r.flags["ch%d" % (k + 1)] = true
	for q: Array in [[1, "bup"], [2, "meo"], [3, "veo"], [4, "gam"]]: if q[0] < v: r.flags[q[1]] = true
	r.day = o + c

func _anh() -> String:  # mọi con số của ngày này
	var o: Array = [Tribe.stage(), Tribe.c(), Tribe.needs_route(), Tribe.night_def(), Tribe.foe_k(), Tribe.today(), Tribe.boss_night(), Tribe.night_kind(Tribe.day()), Data.unlocks.items.map(func(u: Dictionary) -> bool: return Tribe.on(u.id)), Data.tgear.items.keys().map(func(k: String) -> bool: return Progress.tg_open(k))]
	for rt: String in ["safe", "danger"]:
		if Tribe.needs_route(): Tribe.d().route = rt; o.append(_can(Tribe.route_def(rt)))
	Tribe.d().route = ""
	var t: Dictionary = (o[5] as Dictionary).duplicate(true); t.erase("day"); o[5] = t
	return JSON.stringify(o)
func _can(q: Dictionary) -> Dictionary:  # chương 2 tới 5 của lịch mới đổi HÌNH đường và chỗ đặt, không được đổi số: bao nhiêu quái loài gì, bao nhiêu mỏ mỗi loại, giờ, hệ số, việc, hiểm hoạ
	var bay: Array = []; for c: Dictionary in q.get("clusters", []): bay.append_array(c.enemies)
	bay.sort(); var mo: Array = q.get("nodes", []).map(func(n_: Variant) -> String: return String(n_[0])); mo.sort()
	var o := {"bay": bay, "mo": mo}
	for k: String in ["sec", "mult", "goals", "hazard", "theme", "after"]: if q.has(k): o[k] = q[k]
	for k: String in ["cage", "heart", "chest", "trader", "ruin", "nest"]: o["co_" + k] = q.has(k)
	return o
func _khac(a: String, b: String) -> String:
	var x: Variant = JSON.parse_string(a); var y: Variant = JSON.parse_string(b); var l: Array = []
	for i in mini(x.size(), y.size()): if str(x[i]) != str(y[i]): l.append("mục %d: %s | %s" % [i, str(x[i]).left(260), str(y[i]).left(260)])
	return "" if a == b else " ".join(l)
func _lich() -> void:
	for v in range(2, 6):
		for c in range(1, mini(13 if v == 4 else 99, int(Tribe.LENS[v - 1])) + (0 if v == 4 else 1)):  # vùng 4 rút còn 13 ngày: so 12 ngày đầu
			_dat(v, c, false); var a := _anh(); var sa := Tribe.script_day(); _dat(v, c, true); var b := _anh()
			ok(a == b, "vùng %d ngày %d: số cân bằng hai lịch bằng nhau %s" % [v, c, _khac(a, b)])
			ok(Tribe.script_day() == sa + (2 if v < 5 else 0), "vùng %d ngày %d: ngày hiện ra lệch đúng (%d, %d)" % [v, c, sa, Tribe.script_day()])
	var het := 0
	for x: int in Journey.lens(): het += x
	ok(het == 45, "hành trình đầu dài 45 ngày")

func _luot_moi() -> void:
	_xoa(); Progress.load_game(); ok(B4x.cal() and Tribe.last() == 7 and Story.has(), "máy sạch: lượt mới theo lịch 7 ngày, có chuyện ngày 1")
	Progress.s.rua.day = 5; Progress.new_game(); ok(B4x.cal() and Tribe.day() == 1 and Progress.s.schema_version == 3, "chơi lại: vẫn lịch mới, schema 3")
	for c in range(1, 8):
		_dat(1, c, true); ok(Tribe.at_end() == (c == 7) and not Tribe.needs_route(), "ngày %d: %s" % [c, "có trùm" if c == 7 else "chưa tới trùm"])
		ok(not Tribe.night_def().is_empty() and not Tribe.day_def().is_empty(), "ngày %d có đất săn và đêm" % c)
	_dat(1, 5, true); Tribe.d().flags["heart"] = true; ok(Tribe.at_end() and Tribe.boss_night(), "lỡ cầm Đá Tim sớm (bản 1.5 mở bản lưu mới): vẫn gặp trùm, không kẹt")
func _ban_cu() -> void:
	for c in range(1, 6):
		_dat(1, c, false); ok(not B4x.cal() and not Story.on() and Tribe.last() == 5 and ["story", "terrain", "traits", "juice", "quiet", "hud", "journey"].all(func(k: String) -> bool: return not B4x.on(k)), "bản lưu cũ ngày %d: không dính thứ mới nào" % c)
		ok(Tribe.at_end() == (c == 5), "bản lưu cũ ngày %d: trùm vẫn ngày 5" % c)
func _luu() -> void:
	_dat(1, 3, true); Story.mark("cau"); Traits.take("da_chay"); Progress.s.wallet.wood = 77; Progress.store.save(Progress.s)
	Progress.load_game(); ok(Progress.load_source == "main" and B4x.cal() and Story.flag("cau") and Traits.own("da_chay") and Progress.have("wood") == 77, "ghi rồi đọc lại: còn lịch, cờ chuyện, thẻ nét, kho")
	for xau: Array in [["cal", "x"], ["cal", 9], ["story", 5], ["story", {"flags": 3}], ["traits", []], ["traits", {"own": "a", "on": [4, "khong_co"]}]]:
		_xoa(); _dat(1, 3, true); Progress.s.rua[xau[0]] = xau[1]; Progress.s.wallet.wood = 31; Progress.store.save(Progress.s); Progress.load_game()
		ok(Progress.have("wood") == 31 and not Tribe.day_def().is_empty() and Traits.choices().size() == 3, "khoá %s sai kiểu %s: vẫn mở được, không mất kho" % [xau[0], JSON.stringify(xau[1])])
func _tat() -> void:
	var g: Dictionary = Data.b4x.on; Data.b4x["on"] = g.duplicate(); Data.b4x.on.cal = false; _xoa(); Progress.load_game(); ok(not B4x.cal() and Tribe.last() == 5, "tắt công tắc cal: lượt mới y như bản 1.5"); Data.b4x["on"] = g
func _hanh_trinh() -> void:
	_dat(1, 1, true); ok(Journey.stops().size() == 7 and Journey.stop().id == "bia_rung" and Journey.next().id == "mo_da" and Journey.next_chapter().id == "hang_pha_le", "ngày 1: biết mình ở đâu, nơi kế, chương kế")
	_dat(1, 7, true); ok(Journey.next().is_empty() and bool(Journey.stop().get("boss", false)), "ngày 7 là tổ trùm")
	_dat(2, 1, true); ok(Journey.chapter().id == "hang_pha_le" and Journey.stops().size() == 8 and int(Journey.stop().get("day", 0)) == 1, "chương 2 có đủ tám nơi dừng")
func _chuyen() -> void:
	_dat(1, 3, true); var a := Story.night().size(); Story.mark("cau"); ok(Story.night().size() < a, "hạ cầu thì đêm 3 bớt đợt quái"); ok(Story.ok("") and Story.ok("cau") and not Story.ok("!cau") and not Story.ok("cau&x") and Story.ok("cau&!x"), "luật cờ")
	_dat(1, 1, true); ok(not Tribe.shown("bench"), "ngày 1 chưa bày bàn chế tạo"); _dat(1, 2, true); ok(Tribe.shown("bench") and Tribe.lv("fence") == 0, "ngày 2 bày bàn"); Tribe.st("bench").lv = 1; ok(not Tribe.shown("fence"), "ngày 2 chưa bày rào"); Progress.s.rua.day = 3; Progress.s.wallet.wood = 0; ok(not Tribe.shown("fence"), "ngày 3 chưa có gỗ: chưa bày rào"); Progress.s.wallet.wood = 3; ok(Tribe.shown("fence"), "ngày 3 có gỗ: bày rào")
func _the() -> void:
	_dat(1, 1, true); ok(Traits.choices().size() == 3, "có ba thẻ để chọn"); for id: String in ["da_chay", "dung_vung", "no_xac", "ne_sat"]: Traits.take(id)
	ok(Traits.st().on.size() == Traits.MAX and Traits.st().own.size() == 4 and not Traits.on("ne_sat"), "mang tối đa ba, học thì giữ hết"); Traits.wear(["ne_sat", "khong_co", "da_chay"]); ok(Traits.on("ne_sat") and Traits.on("da_chay") and not Traits.on("no_xac"), "đổi thẻ: bỏ mã lạ, chỉ nhận thẻ đã học")
