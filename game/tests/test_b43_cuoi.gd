extends "res://tests/test_b41.gd"
## Test B4.3.2.7, phần sau ngày 45: báo hoàn thành hành trình, chơi tự do không cụt, đồ mọc ngang vùng cuối, thưởng đêm có trần, thú còn bắt được.
## Tham số chia phần: 1 lời thoại và bản đồ, 2 ngày 46–55, 3 đồ mọc và đêm, 4 thú và mở lại. Không có tham số thì chạy hết.
const DU: Array = ["trail", "vein", "alpha", "chest"]
const PHAN := {"1": ["_c_g9", "_c_ket_thuc", "_c_nhan"], "2": ["_c_muoi_ngay"], "3": ["_c_do_moc", "_c_vung_mot", "_c_tran_dem", "_c_dem"], "4": ["_c_thu", "_c_mo_lai"]}
var noi: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var part := (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]; SV = "user://test_b43_cuoi%s.json" % part; Progress.store = SaveStore.new(SV); _xoa()
	for f: String in PHAN.get(part, PHAN["1"] + PHAN["2"] + PHAN["3"] + PHAN["4"]): _cong([]); await call(f)
	_cong([]); _xoa()
	print("B43_CUOI: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

# ---------------- đồ nghề ----------------
func _cong(l: Array) -> void:
	for k: String in Data.poi.on: Data.poi.on[k] = k in l
func shut() -> void:  # như test_rua, nhưng ghi lại lời thoại trước khi đóng
	Progress.pending_levels = 0; await sec(0.1)  # còn lượt chọn nâng cấp thì màn chọn mở lại mãi
	while m.open:
		if m.open is TurtleTalk: for q: Array in (m.open as TurtleTalk).lines: noi.append(String(q[1]))
		m.open.close(); await get_tree().process_frame; await get_tree().process_frame
func _co(k: String) -> bool: return Data.turtle.talk[k].all(func(q: Array) -> bool: return String(q[1]) in noi)
func _co_flags() -> Array: return ["bup", "meo", "veo", "gam", "won", "won2", "won3", "won4", "won5", "heart", "heart2", "heart3", "heart4", "plots2", "ch2", "ch3", "ch4", "ch5"]
func _moc() -> Dictionary: return {"ch2": 6, "ch3": 14, "ch4": 26, "ch5": 41, "beast": "deer", "hunter": "roc", "route": "safe"}
func xong(day: int, them: Array = []) -> void:  # mở game vào sáng một ngày sau khi đã đi hết năm vùng
	_xoa(); pre = _moc(); await fresh(day, {"bench": 3, "pen": 3}, _co_flags() + them); pre = {}
func gon(day: int) -> void:  # chỉ bản lưu, không dựng màn: đo luật thuần
	Progress.s = SaveStore.fresh(); var d: Dictionary = Progress.s.rua; d.day = day; d.merge(_moc(), true)
	for f: String in _co_flags(): d.flags[f] = true
	d.build["pen"] = {"lv": 3, "paid": {}, "broken": false}
func moc(o: Dictionary) -> int:  # gỗ đá mọc sẵn theo hệ số chung, không tính mats của lối mạch
	var t := 0
	for z: Array in o.nodes: t += roundi(float(z[3]) * float(o.mult)) if z[0] in ["wood", "stone"] else 0
	return t

# ---------------- lời thoại, bản đồ ----------------
func _c_g9() -> void:
	for on: bool in [false, true]:
		_cong(DU if on else []); var fl := _co_flags(); fl.erase("won5"); _xoa(); pre = _moc(); noi.clear(); await fresh(45, {"bench": 3, "pen": 3}, fl); pre = {}
		ok(Tribe.stage() == 5 and not _co("g9"), "công tắc %s: ngày 45 chưa báo hoàn thành" % on)
		Tribe.won(); Tribe.d().flags["met:deer"] = true; noi.clear(); tw.morning(); await sec(0.3); await shut()
		ok(Tribe.stage() == 6 and Tribe.day() == 46 and _co("g9") and dia().rua.flags.has("tip:g9"), "công tắc %s: sáng 46 báo hoàn thành, cờ đã xuống đĩa" % on)
		noi.clear(); await mo_lai(); await shut(); ok(not _co("g9"), "công tắc %s: mở lại sáng 46 không nói lại" % on)
		noi.clear(); tw.morning(); await sec(0.3); await shut(); ok(Tribe.day() == 47 and not _co("g9"), "công tắc %s: sáng 47 không nói lại" % on)

func _c_ket_thuc() -> void:  # end_all chỉ khi nhận quái ở cả hai ngã rẽ
	for q: Array in [["keep", "keep", "end_all"], ["keep", "chase", "end_ours"], ["chase", "keep", "end_ours"], ["chase", "chase", "end_ours"]]:
		await xong(45); Tribe.d().flags["nest"] = q[0]; Tribe.d().flags["gum"] = q[1]; Tribe.d().flags.erase("met:deer"); noi.clear(); m._chapter(); await sec(0.3); await shut()
		ok(_co("win5") and _co(q[2]) and not _co("end_ours" if q[2] == "end_all" else "end_all"), "ổ %s, Gùm %s: %s" % q)

func _c_nhan() -> void:  # nhãn vùng đang đứng trên bản đồ
	var fl := _co_flags(); fl.erase("won5"); _xoa(); pre = _moc(); await fresh(44, {"bench": 3}, fl); pre = {}
	ok(Tribe.stage() == 5 and JourneyScreen.here_note() == "Đang ở đây", "vùng 5 chưa xong: Đang ở đây")
	await xong(46); ok(JourneyScreen.here_note() == "Chơi tự do", "đi hết hành trình: Chơi tự do")
	m.show_screen("journey"); await sec(0.4); ok(m.open is JourneyScreen, "mở được Bản đồ ở ngày 46")

# ---------------- ngày 46–55 ----------------
func _c_muoi_ngay() -> void:
	for on: bool in [false, true]:
		_cong(DU if on else []); await xong(46); var cut := ""; var chu := ""; var ruong := ""
		for day in range(46, 56):
			if Tribe.day() != day or Tribe.stage() != 6 or not Tribe.needs_route(): cut += " %d" % day
			for r: String in ["safe", "danger"]:
				var o := Tribe.route_def(r)
				if o.clusters.is_empty() or o.nodes.size() < 6 or o.goals.is_empty(): cut += " %d-%s" % [day, r]
				if on and o.has("chest") != (Tribe.kind_of(r) == "R"): ruong += " %d-%s" % [day, r]
			if on:  # hai lối theo đúng chu kỳ tự do trong poi.json
				var c := String(Data.poi.free[posmod(day - 47, 6)]); var co_ := Tribe.kind_of("safe") + Tribe.kind_of("danger")
				if co_ != c: chu += " %d:%s/%s" % [day, co_, c]
			if Tribe.night_def().is_empty(): cut += " đêm%d" % day
			Tribe.d().route = "safe" if day % 2 == 0 else "danger"; tw.leave(); await sec(0.8); await shut(); tw._clear_enemies(); tw._clusters.clear()
			if tw.at != "hunt" or tw._nodes.size() < 6: cut += " xuống%d" % day
			tw.board(); await sec(0.8); await shut(); tw.morning(); await sec(0.3); await shut()
		ok(cut == "", "công tắc %s: ngày 46–55 ngày nào cũng có hai lối, xuống được, đêm có quái%s" % [on, cut])
		if on: ok(chu == "", "ngày 46–55 mục tiêu xoay theo chu kỳ%s" % chu); ok(ruong == "", "chỉ lối rương có rương%s" % ruong)

# ---------------- đồ mọc, đêm ----------------
func _c_do_moc() -> void:
	var vung := 0.0
	for c in range(1, 6): gon(45); Progress.s.rua.ch5 = 46 - c; Progress.s.rua.flags.erase("won5"); vung += moc(Tribe.cave_def("safe")) / 5.0
	for on: bool in [false, true]:
		_cong(DU if on else []); var k := float(Tribe.land(5).mult) if on else 1.15; var sai := ""; var tong := 0.0; var yeu := ""
		for day in range(46, 76):
			gon(day); var a := Tribe.free_def("safe"); var b := Tribe.free_def("danger"); tong += moc(a) / 30.0
			var goc := Tribe._free("safe", "")  # lối an toàn thường cùng ngày, chưa chia theo loại mục tiêu
			if not is_equal_approx(float(goc.mult), k): sai += " %d:%.2f" % [day, goc.mult]
			if on:  # MD-29: trừ lối mạch, hai lối mọc bằng nhau và bằng chuẩn; mạch nhiều loại thiếu hơn chuẩn
				for r: String in ["safe", "danger"]:
					var o := a if r == "safe" else b; if HuntPoi.plan(o, day, r).is_empty(): yeu += " %d%s:không có chỗ đặt mục tiêu" % [day, r]
					var ti := float(Tribe.loot_n(o)) / float(Tribe.loot_n(goc)); var mat: String = Tribe.today().mat
					if Tribe.kind_of(r) == "M":
						if absf(float(Tribe._sum(o, mat)) / float(Tribe._sum(goc, mat)) - 2.0) > 0.16: yeu += " %d%s:mạch %.2f" % [day, r, float(Tribe._sum(o, mat)) / float(Tribe._sum(goc, mat))]
					elif absf(ti - 1.0) > 0.03: yeu += " %d%s:%.3f" % [day, r, ti]
			elif moc(b) < moc(a): yeu += " %d" % day
		ok(sai == "", "công tắc %s: chuẩn lối thường mọc hệ số %.2f%s" % [on, k, sai.left(60)]); ok(yeu == "", "công tắc %s: hai lối mọc đúng luật của ngày%s" % [on, yeu])
		if on: ok(absf(tong - vung) <= vung * 0.05, "đồ mọc ngày 46+ ngang vùng 5: %d so với %d" % [tong, vung])
		else: ok(tong < vung * 0.6, "tắt: giữ mức .3 (%d, vùng 5 là %d)" % [tong, vung])

func _c_vung_mot() -> void:  # vùng tự do của stage 1 (đã hạ trùm, chưa vào hang) không được hưởng mức vùng cuối
	for on: bool in [false, true]:
		_cong(DU if on else []); Progress.s = SaveStore.fresh(); Progress.s.rua.day = 8; Progress.s.rua.flags = {"won": true, "heart": true, "bup": true}
		var a := Tribe.free_def("safe"); ok(Tribe.stage() == 1 and is_equal_approx(float(a.mult), 1.15), "công tắc %s: vùng 1 tự do vẫn hệ số 1,15 (%.2f)" % [on, a.mult])

func _dem_tra(day: int) -> Dictionary: gon(day); return Progress.night_pay()
func _c_tran_dem() -> void:
	var e: Dictionary = Data.shop.earn; ok(int(e.night_cap) == 45, "trần thưởng đêm khai ở ngày 45")
	ok(int(_dem_tra(45).gold) == 150 and int(_dem_tra(60).gold) == 195 and int(_dem_tra(300).gold) == 915, "tắt: thưởng đêm như .3")
	_cong(DU); var l: Array = [44, 45, 46, 60, 300, 1000].map(func(day: int) -> int: return int(_dem_tra(day).gold))
	ok(l == [147, 150, 150, 150, 150, 150], "bật: Vỏ Sò đêm chặn ở mức ngày 45 %s" % [l])
	gon(50); var a := Progress.night_pay(); var b := Progress.night_pay(); ok(int(a.get("gem", 0)) == int(e.mile_gem) and not b.has("gem"), "mốc Ngọc ngày 50 vẫn trả đúng một lần")

func _c_dem() -> void:  # quái đêm sau ngày 45 dừng ở một mức
	var so := func(day: int) -> int: gon(day); return Tribe.night_def().reduce(func(t: int, q: Dictionary) -> int: return t + int(q.n), 0)
	var a: int = so.call(46); var b: int = so.call(55); var c: int = so.call(300); ok(a > 0 and a <= b and b == c, "số quái đêm: ngày 46 %d, ngày 55 %d, ngày 300 %d" % [a, b, c])
	gon(46); var k := Tribe.foe_k(); gon(500); ok(Tribe.foe_k() == k, "máu, đòn quái đêm không tăng theo ngày %s" % [k])
	gon(60); Progress.s.rua["event"] = {"kind": "moon", "day": 60}; var moon: int = Tribe.night_def().reduce(func(t: int, q: Dictionary) -> int: return t + int(q.n), 0); ok(Tribe.event() == "moon" and moon >= b, "đêm trăng đỏ sau ngày 45 vẫn chạy (%d quái)" % moon)
	for f: String in ["nest", "gum"]: Progress.s.rua.flags[f] = "keep"
	var nuoi: int = Tribe.night_def().reduce(func(t: int, q: Dictionary) -> int: return t + int(q.n), 0); ok(nuoi >= moon and nuoi < c * 3, "nuôi quái con và nhận Gùm: đông hơn nhưng có giới hạn (%d)" % nuoi)

# ---------------- thú, mở lại ----------------
func _c_thu() -> void:
	var ids: Array = Data.mounts.items.keys().filter(Tribe.by_trail)
	_cong(["trail"]); gon(46); var thieu: Array = ids.filter(func(id: String) -> bool: return not Tribe.mount_cond(id))
	ok(ids.size() == 14 and thieu.is_empty(), "đi hết hành trình, chuồng cấp 3: 14 thú dấu chân đều đủ điều kiện %s" % [thieu])
	_cong([]); gon(46); Progress.s.rua.build.pen.lv = Tribe.max_lv(); thieu = ids.filter(func(id: String) -> bool: return not Tribe.mount_open(id)); ok(thieu.is_empty(), "tắt dấu chân: chuồng nâng hết cấp thì cả 14 con tự về được %s" % [thieu])
	_cong(["trail"]); gon(46); Progress.trail_dawn(); var dau := Progress.trail_today(); ok(dau != "", "ngày 46 có dấu chân")
	var p_ := HuntPoi.plan(Tribe.route_def("safe"), 46, "safe"); ok(p_.get("kind", "") == "trail" and p_.get("id", "") == dau, "bản đồ ngày 46 đặt dấu chân của %s" % dau)
	Progress.s.rua.day = 47; Progress.trail_dawn(); ok(Progress.trail_today() == dau, "để hụt thì hôm sau dấu vẫn còn")
	var bat: Array = []
	for i in 20:
		Progress.s.rua.day = 48 + i; Progress.trail_dawn(); var id := Progress.trail_today()
		if id == "": break
		if Progress.tame(id): bat.append(id)
	ok(bat.size() == 14 and Progress.trail_today() == "", "sau ngày 45 vẫn bắt được đủ 14 con (%d), hết thì thôi để dấu" % bat.size())
	gon(46); Progress.s.rua.build.pen.lv = 1; Progress.trail_dawn(); ok(Progress.trail_today() != "" and Tribe.stage() == 6, "chuồng cấp 1, chưa đủ thú: hành trình vẫn xong và vẫn có dấu")

func _c_mo_lai() -> void:
	_cong(DU)
	for day: int in [46, 60]:
		await xong(day); Progress.commit()
		var anh := func() -> String: var dan: Array = Progress.s.mounts.keys(); dan.sort(); return JSON.stringify([Tribe.stage(), Tribe.day(), Tribe.needs_route(), Tribe.today().get("kinds", {}), Tribe.route_def("safe").name, Tribe.route_def("danger").name, int(Progress.s.wallet.gold), int(Progress.s.wallet.wood), dan])
		var truoc: String = anh.call(); await mo_lai(); await shut(); var sau: String = anh.call()
		ok(Tribe.stage() == 6 and truoc == sau, "mở lại ở ngày %d giữ nguyên %s / %s" % [day, truoc, sau]); await xuong(); ok(tw.at == "hunt", "ngày %d mở lại vẫn đi săn được" % day)
