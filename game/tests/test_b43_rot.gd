extends "res://tests/b4324_anh.gd"
## Test B4.3.2.4: bảng luân phiên D/M/R/A, dự phòng, chốt kế hoạch ngày, công tắc và bản lưu hỏng.
## Tham số: bang | tu_do | du_phong | mat | chot | cong_tac | hong (trống = tất cả).
## Bảng chép tay từ docs/B4324_PLAN.md mục 1.1, KHÔNG đọc poi.json. Chữ đầu là lối safe, chữ sau là lối danger.
const BANG := {3: "RM", 7: "DR", 8: "DM", 10: "RA", 11: "DA", 12: "DM", 15: "RM", 16: "DR", 17: "DM", 18: "RA", 20: "DA", 21: "DM", 22: "RM", 23: "DR", 24: "DM",
	27: "RA", 28: "DA", 29: "DM", 30: "RM", 31: "DR", 32: "DM", 34: "RA", 35: "DA", 36: "DM", 37: "RM", 38: "DR", 39: "DM", 41: "DR", 42: "DR"}
const CY := ["DR", "DM", "RA", "DA", "DM", "RM"]  # mục 1.3: CY[posmod(day - 47, 6)]

func _ready() -> void:
	_mo("test_b43_rot_" + _phan()); var t0 := Time.get_ticks_msec(); bat()
	for q: String in ["bang", "tu_do", "du_phong", "mat", "chot", "cong_tac", "hong"]:
		if _phan() in ["", q]: print("-- ", q); bat(); await call("_p_" + q)
	tat(); print("B43_ROT: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)
func _phan() -> String: var a := OS.get_cmdline_user_args(); return a[0] if a.size() > 0 else ""

func gon(k: Dictionary) -> String: return "%s%s" % [k.get("safe", "-"), k.get("danger", "-")]  # {safe, danger} -> "RM"; ngày một lối -> "--"
func ke_hoach() -> Dictionary: return Tribe.plan_day(Tribe.day())
func loai_hom_nay() -> String: return gon(ke_hoach().get("kinds", {}))
func du_phong(ma: String, khong_thu: bool, day_o: bool) -> String:  # mục 1.4: D trước, R sau; hai lối luôn khác nhau
	var a := ma[0]; var b := ma[1]
	if khong_thu:
		if a == "D": a = "M" if b != "M" else "R"
		if b == "D": b = "M" if a != "M" else "R"
	if day_o:
		if a == "R" and b != "M": a = "M"
		if b == "R" and a != "M": b = "M"
	return a + b
func o_trang_bi() -> Array: return Data.gear.slots.keys()
func day_o(tru: String = "") -> void:  # mọi ô (trừ ô tru) đủ cấp 10, chờ tiến hoá
	Progress.s.gear = {}
	for id: String in o_trang_bi():
		if id != tru: Progress.s.gear[id] = int(Data.weapons.fam_rule.step)
func het_thu() -> void:
	for id: String in Data.mounts.items: Progress.s.mounts[id] = 1
	Progress.s.rua.erase("trail_on"); Progress.trail_dawn()
func chua_chuong() -> void: Tribe.d().build["pen"] = {"lv": 0, "paid": {}, "broken": false}; Progress.s.rua.erase("trail_on"); Progress.trail_dawn()

func _p_bang() -> void:
	var sai: Array = []; var sai_today: Array = []; var dem := {"D": 0, "M": 0, "R": 0, "A": 0}; var hai := 0; var mot_sai: Array = []; var khoa: Array = []; var ngau: Array = []; var chuoi := {"D": 0, "M": 0, "R": 0, "A": 0}; var dai := chuoi.duplicate(); var trung: Array = []
	for sd in range(1, 46):
		await dat(sd)
		if Tribe.script_day() != sd: sai.append("ngày %d: dựng trạng thái ra script_day %d" % [sd, Tribe.script_day()]); continue
		var truoc := JSON.stringify(Progress.s)
		seed(9); var k := ke_hoach(); var r1 := randi(); seed(9)
		if r1 != randi(): ngau.append(sd)
		var k2 := ke_hoach(); var t := Tribe.today()
		if JSON.stringify(k) != JSON.stringify(k2): ngau.append("%d không ổn định" % sd)
		if JSON.stringify(Progress.s) != truoc: ngau.append("%d ghi vào bản lưu" % sd)
		var co: bool = BANG.has(sd); var can: String = BANG.get(sd, "--")
		if co != Tribe.needs_route(): sai.append("ngày %d: needs_route %s, bảng %s" % [sd, Tribe.needs_route(), can])
		if int(k.get("day", 0)) != Tribe.day() or not k.has("kinds") or not k.has("mat") or not k.has("slot"): khoa.append(sd); continue
		if gon(k.kinds) != can: sai.append("ngày %d: %s, bảng %s" % [sd, gon(k.kinds), can])
		if not co and not (k.kinds as Dictionary).is_empty(): mot_sai.append(sd)
		if JSON.stringify(t) != JSON.stringify(k) or Tribe.kind_of("safe") != String(k.kinds.get("safe", "")) or Tribe.kind_of("danger") != String(k.kinds.get("danger", "")): sai_today.append(sd)
		if co:
			hai += 1
			for c: String in gon(k.kinds): if dem.has(c): dem[c] += 1
			if k.kinds.get("safe") == k.kinds.get("danger"): trung.append(sd)
			if sd <= 39:
				for c: String in chuoi:
					chuoi[c] = int(chuoi[c]) + 1 if c in gon(k.kinds) else 0; dai[c] = maxi(dai[c], chuoi[c])
	ok(khoa.is_empty(), "45 ngày: plan_day trả đủ {day, kinds, mat, slot} (thiếu ở %s)" % [khoa.slice(0, 8)])
	ok(sai.is_empty(), "45 ngày khớp bảng từng ô (%d ô lệch: %s)" % [sai.size(), sai.slice(0, 6)])
	ok(sai_today.is_empty(), "today() và kind_of() khớp plan_day khi chưa chốt (lệch %s)" % [sai_today.slice(0, 8)])
	ok(hai == 29, "29 ngày hai lối (%d)" % hai)
	ok(dem == {"D": 20, "M": 14, "R": 16, "A": 8}, "đếm 20 D, 14 M, 16 R, 8 A (%s)" % dem)
	ok(mot_sai.is_empty(), "16 ngày một lối: kinds rỗng (%s)" % [mot_sai])
	ok(trung.is_empty() and hai > 0, "hai lối luôn khác loại (%s)" % [trung])
	ok(dai.values().all(func(x: int) -> bool: return x > 0 and x <= 2), "ngày 3–39: không loại nào quá 2 ngày chọn đường liền, loại nào cũng có (%s)" % dai)
	ok(ngau.is_empty(), "plan_day thuần: gọi lại như nhau, không ghi, không đụng số ngẫu nhiên chung (%s)" % [ngau.slice(0, 6)])
	# khoá theo script_day, không theo ngày chơi: vào vùng 2 trễ ba ngày, ngày thứ 3 của vùng là bước 8 (DM), ngày chơi 11 (ô 11 là DA)
	await dat(8); Tribe.d()["ch2"] = 9; Tribe.d().day = 11; lam_sach()
	ok(Tribe.script_day() == 8 and Tribe.day() == 11 and loai_hom_nay() == "DM", "khoá theo script_day (ngày chơi %d, bước %d): %s, cần DM" % [Tribe.day(), Tribe.script_day(), loai_hom_nay()])
	Tribe.d()["ch2"] = 6; _v = 0

func _p_tu_do() -> void:
	var sai: Array = []; var chuoi := {"D": 0, "M": 0, "R": 0, "A": 0}; var dai := chuoi.duplicate()
	for sd in [38, 39, 41, 42]:  # chuỗi D của cuối bảng không được kéo dài sang vùng tự do
		await dat(sd); chuoi.D = int(chuoi.D) + 1 if "D" in loai_hom_nay() else 0
	var d_cuoi: int = chuoi.D
	for sd in range(46, 76):
		await dat(sd); var can: String = CY[posmod(sd - 47, 6)]; var co := loai_hom_nay()
		if Tribe.stage() != 6 or not Tribe.needs_route(): sai.append("ngày %d: không phải ngày tự do hai lối" % sd); continue
		if co != can: sai.append("ngày %d: %s, cần %s" % [sd, co, can])
		for c: String in chuoi:
			if sd == 46 and c == "D": chuoi.D = d_cuoi
			chuoi[c] = int(chuoi[c]) + 1 if c in co else 0; dai[c] = maxi(dai[c], chuoi[c])
	ok(sai.is_empty(), "ngày 46–75 theo chu kỳ CY (%d lệch: %s)" % [sai.size(), sai.slice(0, 6)])
	ok(int(dai.D) <= 4 and dai.M > 0 and int(dai.M) <= 2 and dai.R > 0 and int(dai.R) <= 2 and dai.A > 0 and int(dai.A) <= 2, "46–75: M, R, A không quá 2 liền; D nối từ ngày 38 không quá 4 (%s)" % dai)
	# vùng tự do trước khi vào Hang Pha Lê (hạ trùm vùng 1, lỡ cứu Bụp rồi cứu sau)
	sai.clear(); _v = 0
	for day_ in range(6, 13):
		await fresh(day_, {"bench": 1}, ["won", "heart", "bup"], 100, 100); get_tree().paused = false; tw.set_physics_process(false)
		Progress.s.rua.erase("ch2"); Progress.s.rua.flags.erase("ch2"); lam_sach()  # lúc mở màn đã tự vào Hang Pha Lê: lùi lại đúng trạng thái còn ở vùng 1
		var can2: String = CY[posmod(day_ - 47, 6)]; var co2 := loai_hom_nay()
		if not Tribe.needs_route() or co2 != can2: sai.append("ngày %d: %s, cần %s" % [day_, co2, can2])
	ok(sai.is_empty(), "vùng tự do vùng 1 dùng cùng công thức chu kỳ (%s)" % [sai.slice(0, 7)])

func _p_du_phong() -> void:
	var ca := {"dấu chân tắt": [true, false], "hết thú": [true, false], "chưa chuồng": [true, false], "bốn ô chờ tiến hoá": [false, true], "tắt + đầy ô": [true, true], "hết thú + đầy ô": [true, true], "chưa chuồng + đầy ô": [true, true]}
	var sai := {}; var trung := {}; var d_a := {}; var slot_sai := {}
	for k: String in ca: sai[k] = []; trung[k] = []; d_a[k] = []; slot_sai[k] = []
	for sd: int in ds_buoc():
		await dat(sd)
		if not Tribe.needs_route(): continue
		var goc: String = BANG[sd] if sd <= 45 else CY[posmod(sd - 47, 6)]
		for k: String in ca:
			bat(); lam_sach()
			if k.begins_with("dấu chân tắt") or k.begins_with("tắt"): Data.poi.on.trail = false; Progress.s.rua.erase("trail_on")
			if k.begins_with("hết thú"): het_thu()
			if k.begins_with("chưa chuồng"): chua_chuong()
			if bool(ca[k][1]): day_o()
			var co := loai_hom_nay(); var can := du_phong(goc, ca[k][0], ca[k][1])
			if co != can: sai[k].append("%d: %s cần %s" % [sd, co, can])
			if co[0] == co[1]: trung[k].append(sd)
			for i in 2:
				if goc[i] == "D" and co[i] == "A": d_a[k].append(sd)
			if bool(ca[k][1]) and String(ke_hoach().get("slot", "?")) != "": slot_sai[k].append(sd)
	bat()
	for k: String in ca:
		ok(sai[k].is_empty(), "%s: đúng loại dự phòng mọi ngày (%d lệch: %s)" % [k, sai[k].size(), sai[k].slice(0, 5)])
		ok(trung[k].is_empty() and d_a[k].is_empty(), "%s: hai lối khác loại, D không thành A (trùng %s, D→A %s)" % [k, trung[k].slice(0, 6), d_a[k].slice(0, 6)])
		if bool(ca[k][1]): ok(slot_sai[k].is_empty(), "%s: slot rỗng vì không còn ô nhận (%s)" % [k, slot_sai[k].slice(0, 6)])

func _kho(w_: int, s_: int) -> void: Progress.s.wallet.wood = w_; Progress.s.wallet.stone = s_
func _p_mat() -> void:
	var sai: Array = []
	for sd: int in [3, 8, 15, 22, 30, 39, 50]:
		await dat(sd)
		for q: Array in [[5, 90, "wood"], [90, 5, "stone"], [40, 40, "wood"], [0, 0, "wood"], [41, 40, "stone"], [40, 41, "wood"]]:
			_kho(q[0], q[1]); var m_ := String(ke_hoach().get("mat", ""))
			if m_ != q[2]: sai.append("ngày %d kho %d/%d: '%s'" % [sd, q[0], q[1], m_])
	ok(sai.is_empty(), "mat là loại kho đang thiếu, bằng nhau thì gỗ (%d lệch: %s)" % [sai.size(), sai.slice(0, 5)])
	# slot: ô còn chỗ, chọn thuần
	sai.clear()
	for sd: int in [3, 10, 22, 34, 46]:
		await dat(sd)
		var o := String(ke_hoach().get("slot", ""))
		if not o in o_trang_bi(): sai.append("ngày %d: đồ trống mà slot '%s'" % [sd, o])
		for id: String in o_trang_bi():
			day_o(id); var k := ke_hoach()
			if String(k.get("slot", "")) != id: sai.append("ngày %d: chỉ còn %s mà slot '%s'" % [sd, id, k.get("slot", "")])
	ok(sai.is_empty(), "slot là ô trang bị còn nhận được (%d lệch: %s)" % [sai.size(), sai.slice(0, 5)])
	# mat và slot tính theo kho SAU mọi quà sáng: quái con tha gỗ đá, chuồng tha trang bị
	var g: Dictionary = Data.turtle.nest.keep
	await dat(8); Tribe.d().day = Tribe.day() - 1; Tribe.d().flags["nest"] = "keep"; _kho(20, 20 - int(g.wood) + int(g.stone) - 1); var truoc := String(ke_hoach().get("mat", ""))
	tw.morning(false); await shut()
	var w_ := Progress.have("wood"); var s_ := Progress.have("stone"); var t: Dictionary = Tribe.d().get("today", {})
	ok(Tribe.day() == 8 and String(t.get("mat", "")) == ("wood" if w_ <= s_ else "stone"), "mat chốt theo kho sau quà sáng (kho %d/%d, mat '%s', trước quà '%s')" % [w_, s_, t.get("mat", ""), truoc])
	ok(String(t.get("slot", "")) in o_trang_bi() and (not Progress.s.gear.has(String(t.get("slot", ""))) or int(Progress.s.gear[t.slot]) % int(Data.weapons.fam_rule.step) != 0), "slot chốt sau quà chuồng còn nhận được (%s, đồ %s)" % [t.get("slot", ""), Progress.s.gear])
	Tribe.d().flags.erase("nest"); _v = 0

func _doi_dau_ngay() -> void:  # mọi thứ plan_day phụ thuộc đổi hết giữa ngày
	_kho(0 if Progress.have("wood") > Progress.have("stone") else 999, 999 if Progress.have("wood") > Progress.have("stone") else 0); day_o()
	for id: String in Data.mounts.items: Progress.s.mounts[id] = 1
func _p_chot() -> void:
	for sd: int in [8, 10, 22, 50]:
		await dat(sd); _kho(50, 80); tw.morning(true); await shut()
		var t := JSON.stringify(Tribe.d().get("today", {})); var can: String = BANG[sd] if sd <= 45 else CY[posmod(sd - 47, 6)]
		ok(gon(Tribe.d().get("today", {}).get("kinds", {})) == can and gon(dia().rua.get("today", {}).get("kinds", {})) == can, "ngày %d: sáng chốt %s vào rua.today, đã xuống đĩa" % [sd, can])
		Progress.give_gear(String(Tribe.d().get("today", {}).get("slot", "hat")), 3); _doi_dau_ngay()  # mua rương, tiêu gỗ, bắt thú; chưa có lần ghi nào
		ok(JSON.stringify(Tribe.today()) == t, "ngày %d: giữa ngày đổi kho, đồ, đàn thú mà today() y nguyên" % sd)
		await mo_lai(); await shut()
		ok(t != "{}" and JSON.stringify(Tribe.d().get("today", {})) == t, "ngày %d: tắt mở lại cùng ngày, rua.today y nguyên (%s)" % [sd, JSON.stringify(Tribe.d().get("today", {}))])
		Progress.give_gear("hat", 3); _doi_dau_ngay(); Progress.commit()  # ca ngặt hơn: có lần ghi giữa ngày
		await mo_lai(); await shut()
		ok(t != "{}" and JSON.stringify(Tribe.d().get("today", {})) == t and JSON.stringify(Tribe.today()) == t, "ngày %d: đã ghi giữa ngày rồi mở lại, rua.today vẫn y nguyên (%s / %s)" % [sd, t, JSON.stringify(Tribe.d().get("today", {}))])
		tw.morning(true); await shut(); ok(t != "{}" and JSON.stringify(Tribe.today()) == t, "ngày %d: gọi sáng lại cùng ngày không đổi" % sd)
		_v = 0
	await dat(10); tw.morning(true); await shut(); tw.morning(false); await shut()
	var t2: Dictionary = Tribe.d().get("today", {}); ok(int(t2.get("day", 0)) == Tribe.day() and gon(t2.get("kinds", {})) == BANG[11], "sang ngày mới thì chốt kế hoạch mới (%s)" % t2); _v = 0

func _xuong_thu(ten: String) -> void:  # xuống đất cả hai lối, không được hỏng
	for r: String in loi_cua_ngay():
		tw._drop_hunt(); await get_tree().process_frame; Tribe.d().route = r; var o := Tribe.day_def(); tw._build_hunt()
		if not o.has("goals") or tw.hunt == null or tw._nodes.is_empty(): ok(false, "%s lối %s: dựng được bản đồ" % [ten, r]); return
	ok(true, "%s: dựng được mọi lối" % ten); tw._drop_hunt(); await get_tree().process_frame
func _p_cong_tac() -> void:
	var bo := {"tắt hết": [false, false, false, false], "tắt trail": [false, true, true, true], "tắt vein": [true, false, true, true], "tắt alpha": [true, true, false, true], "tắt chest": [true, true, true, false]}
	for sd: int in [8, 11]:  # ngày 8 DM, ngày 11 DA: đều có D đã chốt
		for k: String in bo:
			bat(); _v = 0; await dat(sd); tw.morning(true); await shut(); var goc := gon(Tribe.today().get("kinds", {}))
			cong_tac.callv(bo[k]); await mo_lai(); await shut()
			var kh := Tribe.today(); var ten := "ngày %d chốt %s, %s" % [sd, goc, k]
			if not Tribe.econ(): ok(kh.is_empty() and Tribe.kind_of("safe") == "" and Tribe.kind_of("danger") == "" and ke_hoach().is_empty(), "%s: thiếu một công tắc là luật cũ, không có loại (%s)" % [ten, kh])
			else: ok(gon(kh.get("kinds", {})) == du_phong(goc, true, false) if goc != "--" else false, "%s: lối D không còn thú thì tính lại (%s)" % [ten, gon(kh.get("kinds", {}))])
			await _xuong_thu(ten)
			bat(); await mo_lai(); await shut(); var lai := gon(Tribe.today().get("kinds", {}))
			ok(goc == BANG[sd] and lai.length() == 2 and lai[0] != lai[1] and lai != "--", "%s rồi bật lại: có kế hoạch hợp lệ (%s)" % [ten, lai])
	_v = 0

func _p_hong() -> void:
	var xau := {"chuỗi": "abc", "số": 7, "null": null, "mảng cũ rỗng": [], "mảng cũ": ["D", "M"], "rỗng": {}, "chỉ có day": {"day": 0}, "thiếu day": {"kinds": {"safe": "A", "danger": "A"}}, "kinds sai kiểu": {"day": 0, "kinds": "x"}, "kinds là mảng": {"day": 0, "kinds": ["D"]},
		"day sai kiểu": {"day": "x", "kinds": {"safe": "A", "danger": "R"}}, "ngày cũ": {"day": 1, "kinds": {"safe": "A", "danger": "R"}, "mat": "wood", "slot": "hat"}}
	for k: String in xau:
		_v = 0; await dat(10); tw.morning(true); await shut()
		var v: Variant = xau[k]
		if v is Dictionary and v.has("day") and v.day is int and v.day == 0: v = (v as Dictionary).duplicate(); v.day = Tribe.day()
		var d: Dictionary = JSON.parse_string(doc_()); d.rua["today"] = v; var f := FileAccess.open(SV, FileAccess.WRITE); f.store_string(JSON.stringify(d)); f.close()
		await mo_lai(); await shut()
		var t := Tribe.today()
		ok(Progress.load_source == "main" and gon(t.get("kinds", {})) == BANG[10] and Tribe.kind_of("safe") == "R" and Tribe.kind_of("danger") == "A", "today trên đĩa %s: mở lại tính lại đúng RA (%s, nguồn %s)" % [k, gon(t.get("kinds", {})), Progress.load_source])
	_v = 0; await dat(10)
	for k: String in ["chuỗi", "mảng cũ", "rỗng", "chỉ có day", "ngày cũ"]:  # trong bộ nhớ: today() và set_today() không được vỡ
		var v2: Variant = xau[k]
		if k == "chỉ có day": v2 = {"day": Tribe.day()}
		Tribe.d()["today"] = v2; var a := gon(Tribe.today().get("kinds", {})); Tribe.set_today(); var b: Variant = Tribe.d().get("today")
		ok(a == "RA" and b is Dictionary and gon((b as Dictionary).get("kinds", {})) == "RA", "today trong bộ nhớ %s: tính tại chỗ rồi chốt lại RA (%s, %s)" % [k, a, b])
func doc_() -> String: return FileAccess.get_file_as_string(SV)
