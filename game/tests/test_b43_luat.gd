extends "res://tests/test_b43_map.gd"
## Test B4.3.2.4 (luật mục tiêu và kinh tế): kế hoạch ngày, độ khó/lượng mọc/rương/việc theo loại lối, thưởng R và A.
## Công tắc chỉ bật trong bộ nhớ. Tham số "anh" = chụp thẻ chọn đường (cần cửa sổ).
const BANG := {3: "RM", 7: "DR", 8: "DM", 10: "RA", 11: "DA", 12: "DM", 15: "RM", 16: "DR", 17: "DM", 18: "RA", 20: "DA", 21: "DM", 22: "RM", 23: "DR", 24: "DM", 27: "RA", 28: "DA", 29: "DM", 30: "RM", 31: "DR", 32: "DM", 34: "RA", 35: "DA", 36: "DM", 37: "RM", 38: "DR", 39: "DM", 41: "DR", 42: "DR"}
const FREE := ["DR", "DM", "RA", "DA", "DM", "RM"]
var _v := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b43_luat.json"; Progress.store = SaveStore.new(SV); _xoa(); var t0 := Time.get_ticks_msec()
	if "anh" in OS.get_cmdline_user_args(): await _anh()
	else:
		await _bang(); await _du_phong(); await _tinh_chat(); await _thuong()
	_bat(false); Data.poi.on.trail = false
	print("B43_LUAT: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)

func _bat(on: bool) -> void:
	for k: String in ["vein", "alpha", "chest"]: Data.poi.on[k] = on
func _mo(v: int) -> void:
	if v != _v:
		_v = v
		if v == 1: await fresh(1, {"bench": 1}, [], 100, 100)
		else: await land(v, 1)
		get_tree().paused = false; tw.set_physics_process(false)
	Progress.s.rua.build["pen"] = {"lv": 3, "paid": {}, "broken": false}; Progress.s.gear = {}
func _sang(v: int, c: int) -> void:
	await _mo(v); _ngay_(v, c); Progress.s.mounts = {}; Progress.s.rua.erase("trail_on"); Progress.s.rua.erase("today"); Tribe.d()["route"] = ""; Progress.trail_dawn()
func _tu_do(i: int) -> void:  # ngày 46 + i, đã đi hết năm vùng
	await _mo(5); Tribe.d().flags["won5"] = true; Tribe.d().day = 46 + i; Progress.s.mounts = {}; Tribe.d().erase("event"); Tribe.d().erase("prep"); Progress.s.rua.erase("trail_on"); Progress.s.rua.erase("today"); Tribe.d()["route"] = ""; Progress.trail_dawn()
func _ma(k: Dictionary) -> String: return "" if k.is_empty() else String(k.safe) + String(k.danger)
func _du_kien(code: String, con: bool, o_: bool) -> String:  # dự phòng tính độc lập với code game
	var k := [code[0], code[1]]
	for i in 2: if k[i] == "D" and not con: k[i] = "R" if k[1 - i] == "M" else "M"
	for i in 2: if k[i] == "R" and not o_ and k[1 - i] != "M": k[i] = "M"
	return k[0] + k[1]

func _bang() -> void:  # 45 ngày và 46–75 đúng bảng, plan thuần
	_bat(false); await _sang(2, 2); ok(Tribe.plan_day(Tribe.day()).is_empty() and Tribe.today().is_empty() and Tribe.kind_of("safe") == "", "econ tắt: không có kế hoạch")
	for k: String in ["vein", "alpha", "chest"]:
		_bat(true); Data.poi.on[k] = false; ok(not Tribe.econ() and Tribe.plan_day(Tribe.day()).is_empty(), "thiếu %s: theo luật cũ" % k)
	_bat(true); Data.poi.on.trail = true
	var xau: Array = []; var hai := 0; var dem := {"D": 0, "M": 0, "R": 0, "A": 0}
	for tr: bool in [true, false]:
		Data.poi.on.trail = tr; dem = {"D": 0, "M": 0, "R": 0, "A": 0}; hai = 0
		for v in range(1, 6):
			for c in range(1, int(Tribe.LENS[v - 1]) + 1):
				await _sang(v, c); var sd := Tribe.script_day(); var truoc := JSON.stringify(Progress.s)
				seed(5); var a := Tribe.plan_day(Tribe.day()); var r := randi(); seed(5)
				if r != randi(): xau.append("ngày %d đụng số ngẫu nhiên" % sd)
				if JSON.stringify(a) != JSON.stringify(Tribe.plan_day(Tribe.day())) or truoc != JSON.stringify(Progress.s): xau.append("ngày %d không thuần" % sd)
				var want := "" if not Tribe.needs_route() else _du_kien(String(BANG.get(sd, "--")), Progress.trail_today() != "", a.slot != "")
				if _ma(a.kinds) != want: xau.append("ngày %d trail=%s: %s, cần %s" % [sd, tr, _ma(a.kinds), want])
				if not a.kinds.is_empty(): hai += 1; dem[a.kinds.safe] += 1; dem[a.kinds.danger] += 1
				if not Data.gear.slots.has(a.slot): xau.append("ngày %d slot %s" % [sd, a.slot])
		ok(xau.is_empty(), "45 ngày trail=%s đúng bảng %s" % [tr, xau.slice(0, 6)])
		ok(hai == 29, "29 ngày hai lối (%d)" % hai)
		print("  SO   trail=%s đếm %s" % [tr, dem])
		if not tr: ok(dem.D == 0 and dem.M == 25 and dem.R == 25 and dem.A == 8, "trail tắt: D0 M25 R25 A8 %s" % dem)
	Data.poi.on.trail = false; xau = []
	for i in 30:
		await _tu_do(i); var a := Tribe.plan_day(Tribe.day()); var want := _du_kien(FREE[(46 + i - 47 + 60) % 6], false, true)
		if _ma(a.kinds) != want: xau.append("ngày %d: %s cần %s" % [46 + i, _ma(a.kinds), want])
	ok(xau.is_empty(), "ngày 46–75 theo chu kỳ (trail tắt) %s" % [xau.slice(0, 6)])

func _du_phong() -> void:  # mọi tổ hợp: hai lối khác loại, D không thành A
	await _sang(2, 2); var goc: String = Data.poi.days["7"]; var sd := str(Tribe.script_day()); var cu: Variant = Data.poi.days.get(sd); var xau: Array = []
	for code: String in ["DR", "RD", "DM", "MD", "RA", "AR", "DA", "AD", "RM", "MR", "MA", "AM"]:
		Data.poi.days[sd] = code
		for con: bool in [true, false]:
			for o_: bool in [true, false]:
				Data.poi.on.trail = con; Progress.s.rua.erase("trail_on"); Progress.trail_dawn(); Progress.s.gear = {}
				if not o_:
					for id: String in Data.gear.slots: Progress.s.gear[id] = 10  # đủ cấp 10: chờ tiến hoá
				var k := _ma(Tribe.plan_day(Tribe.day()).kinds)
				if k != _du_kien(code, con, o_) or k[0] == k[1] or k.count("A") != code.count("A"): xau.append("%s con=%s o=%s ra %s" % [code, con, o_, k])
	ok(xau.is_empty(), "48 tổ hợp dự phòng: khác loại, A giữ nguyên, D không thành A %s" % [xau.slice(0, 5)])
	if cu == null: Data.poi.days.erase(sd)
	else: Data.poi.days[sd] = cu
	Data.poi.days["7"] = goc; Data.poi.on.trail = false

func _tong(o: Dictionary, k: String) -> float: return float(Tribe._sum(o, k))
func _tinh_chat() -> void:  # từng lối từng ngày so với lối an toàn thường cùng ngày
	var xau: Array = []; var dm: Array = [9.0, 0.0]; var ra: Array = [9.0, 0.0]; var tot: Array = [9.0, 0.0]; var mm: Array = [9.0, 0.0]; var ml: Array = [9.0, 0.0]; var so_ := 0
	var ds: Array = []
	for v in range(1, 6): for c in range(1, int(Tribe.LENS[v - 1]) + 1): ds.append([v, c])
	for i in 6: ds.append([6, i])
	for q: Array in ds:
		if q[0] == 6: await _tu_do(q[1])
		else: await _sang(q[0], q[1])
		Data.poi.on.trail = true; Progress.s.rua.erase("trail_on"); Progress.trail_dawn()
		_bat(false); var base := Tribe.route_def("safe"); _bat(true)
		if q[0] == 6: base["mult"] = float(base.mult) * float(Tribe.land(5).mult) / 1.15  # sau ngày 45 đồ mọc ngang vùng 5 (.7): chuẩn so sánh nâng theo
		if not Tribe.needs_route(): continue
		for r: String in ["safe", "danger"]:
			var k := Tribe.kind_of(r); var o := Tribe.route_def(r); var ten := "ngày %d %s %s" % [Tribe.day(), r, k]; so_ += 1
			var foe := Tribe.foe_hp(o) / Tribe.foe_hp(base)
			if k in ["D", "M"] and absf(foe - 1.0) > 0.001: xau.append(ten + " máu %.2f" % foe)
			if k in ["R", "A"]:
				ra = [minf(ra[0], foe), maxf(ra[1], foe)]
				if foe < 1.35 - 0.001: xau.append(ten + " máu %.2f" % foe)
			else: dm = [minf(dm[0], foe), maxf(dm[1], foe)]
			if o.has("chest") != (k == "R"): xau.append(ten + " rương sai")
			var g: Dictionary = o.goals[-1]
			var dung: bool = g.type == "chest" if k == "R" else (g.type == "gather" and g.target == Tribe.today().mat if k == "M" else g.type == "poi" and g.target == ("alpha" if k == "A" else "trail"))
			if o.goals.filter(func(x: Dictionary) -> bool: return x.type == "gather").size() > 1: xau.append(ten + " hai việc gom %s" % [o.goals.map(func(x: Dictionary) -> String: return x.text)])
			if not dung or o.goals.filter(func(x: Dictionary) -> bool: return x.type == "chest").size() != (1 if k == "R" else 0): xau.append(ten + " việc %s" % [o.goals])
			if k == "M":
				var mat: String = Tribe.today().mat; var other := "stone" if mat == "wood" else "wood"
				var a := _tong(o, mat) / maxf(1.0, _tong(base, mat)); var b := _tong(o, other) / maxf(1.0, _tong(base, other))
				mm = [minf(mm[0], a), maxf(mm[1], a)]; ml = [minf(ml[0], b), maxf(ml[1], b)]
				if absf(a - 2.0) > 0.1 or absf(b - 0.8) > 0.08: xau.append(ten + " mạch %.2f/%.2f" % [a, b])
				if int(g.n) > _tong(o, mat): xau.append(ten + " việc gom quá lượng mọc")
			else:
				var a := float(Tribe.loot_n(o)) / maxf(1.0, Tribe.loot_n(base)); tot = [minf(tot[0], a), maxf(tot[1], a)]
				if o.has("mats") or absf(a - 1.0) > 0.03: xau.append(ten + " tổng mọc %.3f" % a)
		Tribe.d()["event"] = {"day": Tribe.day(), "kind": "ash", "got": []}
		for r: String in ["safe", "danger"]:
			var o := Tribe.route_def(r); Tribe.d().erase("event"); var p0 := Tribe.route_def(r); Tribe.d()["event"] = {"day": Tribe.day(), "kind": "ash", "got": []}
			if absf(float(o.mult) / float(p0.mult) - 1.5) > 0.001 or o.get("mats") != p0.get("mats"): xau.append("ngày %d %s bão tro" % [Tribe.day(), r])
		Tribe.d().erase("event")
	ok(xau.is_empty() and so_ >= 58, "%d lối: máu, rương, việc, lượng mọc theo loại (%d lỗi) %s" % [so_, xau.size(), xau.slice(0, 8)])
	print("  SO   máu R/A %s, D/M %s; tổng mọc D/R/A %s; mạch nhiều %s, ít %s" % [ra, dm, tot, mm, ml])
	Data.poi.on.trail = false

func _lv() -> int:
	var t := 0
	for id: String in Progress.s.gear: t += int(Progress.s.gear[id])
	return t
func _thuong() -> void:
	_bat(true); await _sang(2, 2); Tribe.set_today(); var t := Tribe.today()
	Data.poi.on.trail = false; Progress.s.rua.erase("today"); await _sang(3, 2); Tribe.set_today(); t = Tribe.today()
	Tribe.d().today.kinds = {"safe": "R", "danger": "A"}; var slot: String = t.slot
	Progress.s.gear = {}; var vk := JSON.stringify(Progress.s.weapons); var w0 := [Progress.have("wood"), Progress.have("stone"), Progress.have("core"), Progress.have("gold")]
	Tribe.d()["route"] = "danger"; ok(Progress.route_pay("R").is_empty(), "đang đi lối A thì không trả R"); Tribe.d()["route"] = "safe"
	var got := Progress.route_pay("R")
	ok(got == [slot, slot] and Progress.s.gear.keys() == [slot], "R: hai lượt vào đúng ô %s -> %s %s" % [slot, got, Progress.s.gear])
	ok(Progress.have("gold") - w0[3] == 20 and Progress.have("wood") == w0[0] and Progress.have("stone") == w0[1] and Progress.have("core") == w0[2] and JSON.stringify(Progress.s.weapons) == vk, "R: 20 Vỏ Sò, không gỗ đá, Lõi, vũ khí")
	ok(bool(Progress.s.rua.today.paid) and Progress.route_pay("R").is_empty() and Progress.route_pay("A").is_empty(), "một lần mỗi ngày")
	Tribe.set_today(); ok(bool(Tribe.d().today.paid), "mở lại cùng ngày giữ cờ đã trả")
	Tribe.d().day = Tribe.day() + 1; Tribe.set_today(); ok(not Tribe.d().today.has("paid"), "sang ngày mới trả được tiếp")
	Tribe.d().today.kinds = {"safe": "R", "danger": "A"}; var c0 := Progress.have("core"); var g0 := Progress.have("gold"); var cards: Array = []
	var cb := func(ic: String, ti: String, _s: String, _c: Color) -> void: cards.append([ic, ti])
	Tribe.d()["route"] = "danger"; Progress.loot.connect(cb); got = Progress.route_pay("A"); Progress.loot.disconnect(cb)
	ok(got == ["core", "core"] and Progress.have("core") - c0 == 2 and Progress.have("gold") == g0 and cards.size() == 1, "A: đúng 2 Lõi, một thẻ báo")
	ok(Progress.route_pay("A").is_empty() and Progress.have("core") - c0 == 2, "A: lần hai không cộng")
	# ô đã ghi đầy lúc mở (mua trong ngày) thì ô khác; hết ô thì Vỏ Sò
	Tribe.d().day = Tribe.day() + 1; Progress.s.gear = {}; Tribe.set_today(); Tribe.d().today.kinds = {"safe": "R", "danger": "M"}; Tribe.d()["route"] = "safe"; slot = Tribe.today().slot; Progress.s.gear = {slot: 10}
	got = Progress.route_pay("R"); ok(got.size() == 2 and not slot in got and int(Progress.s.gear[slot]) == 10, "ô ghi đã đầy: vào ô khác %s" % [got])
	Tribe.d().day = Tribe.day() + 1; Progress.s.gear = {}; Tribe.set_today(); Tribe.d().today.kinds = {"safe": "R", "danger": "M"}; Tribe.d()["route"] = "safe"
	for id: String in Data.gear.slots: Progress.s.gear[id] = 10
	g0 = Progress.have("gold"); var l0 := _lv(); got = Progress.route_pay("R")
	ok(got.is_empty() and _lv() == l0 and Progress.have("gold") - g0 > 20, "hết ô: đổi Vỏ Sò (+%d)" % (Progress.have("gold") - g0))
	ok(Tribe.d().today.kinds.safe == "R", "rương vẫn là R sau khi mua/đầy ô")
	Progress.s.gear = {}; _bat(false); Tribe.d().day = Tribe.day() + 1; ok(Progress.route_pay("R").is_empty() and Progress.route_pay("A").is_empty(), "econ tắt: không thưởng")

func _anh() -> void:
	_bat(true); Data.poi.on.trail = true
	for q: Array in [["DR", 2, 2], ["DM", 2, 3], ["RA", 3, 5], ["DA", 2, 6], ["RM", 4, 3], ["MA", 5, 1]]:
		await _sang(q[1], q[2]); var sd := str(Tribe.script_day()); var cu: Variant = Data.poi.days.get(sd); Data.poi.days[sd] = q[0]; Progress.s.wallet.wood = 100 if q[0] != "MA" else 900
		await shut(); await sec(4.0); m._route(); await sec(1.0); await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("user://the_%s.png" % q[0]); m.open.close(); get_tree().paused = false; await sec(0.2)
		if cu == null: Data.poi.days.erase(sd)
		else: Data.poi.days[sd] = cu
	_bat(false); await _sang(2, 2); await shut(); await sec(4.0); m._route(); await sec(1.0); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("user://the_tat.png"); m.open.close()
