extends "res://tests/test_b43_dau.gd"
## Test B4.3.2.4-B: mục tiêu theo loại trên bản đồ săn (dấu chân ở đúng lối, mạch, rương, đầu đàn lớn). Công tắc chỉ bật trong bộ nhớ của test.
## Kế hoạch ngày đặt thẳng vào rua.today (phần chọn loại là của luật). Tham số: mã cự thú = chỉ kiểm tới được, về được; "do" = đo giây hạ đầu đàn; "anh" = chụp ảnh; để trống = luật và vòng chơi.
const Q := "safe"
var bao: Array = []  # thông báo "Xong: …", tức lần việc ngày được tính

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var ar := OS.get_cmdline_user_args(); var con: String = ar[0] if ar.size() > 0 else ""; SV = "user://test_b43_poi4_%s.json" % con; Progress.store = SaveStore.new(SV); _xoa(); var t0 := Time.get_ticks_msec()
	Progress.toast.connect(func(t: String, _i: String = "") -> void: if t.begins_with("Xong:"): bao.append(t))
	ok(["vein", "alpha", "chest"].all(func(k: String) -> bool: return not bool(Data.poi.on[k])), "poi.json: vein, alpha, chest đang tắt")
	if con == "do": await _do_giay()
	elif con == "anh": await _anh4()
	elif con != "": await _toi4(con)
	else:
		await _tat(); await _xem4(); await _mach(); await _ruong(); await _dan(); await _dan_tre(); await _dau_loi_du()
	_econ(false); Data.poi.on.trail = false
	print("B43_POI4: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)

func _econ(on_: bool) -> void:
	for k: String in ["vein", "alpha", "chest"]: Data.poi.on[k] = on_
func _kh(kinds: Dictionary, mat: String = "wood") -> void: Tribe.d()["today"] = {"day": Tribe.day(), "kinds": kinds, "mat": mat, "slot": "hat"}
func _viec(g: Dictionary) -> void:  # việc ngày cuối theo loại, phần luật sẽ đặt
	g["text"] = "việc của lối"; tw.def.goals[-1] = g
func _ngay4(route: String, kinds: Dictionary, mat: String = "wood") -> void:  # sáng vùng 2 ngày 2 rồi xuống đất thật
	_econ(true); await _mo_vung(2); _sang(2, 2); Tribe.d()["route"] = route; _kh(kinds, mat); Progress.commit(); xong.clear(); bao.clear(); await _xuong_that()
	if tw.poi: tw.poi.done.connect(func(k: String, i: String) -> void: xong.append([k, i]))
func _loai() -> String: return String(tw.poi.q.kind) if tw.poi else ""
func _pos() -> Vector3: return ZoneBuilder.v3(tw.poi.q.pos)

func _tat() -> void:  # thiếu một công tắc là y như .3
	_econ(true); Data.poi.on.alpha = false; await _mo_vung(2); _sang(2, 2)
	for k: String in ["M", "R", "A", "D"]:
		_kh({"safe": k, "danger": k})
		var a := HuntPoi.plan(Tribe.route_def("safe"), Tribe.day(), "safe"); var b := HuntPoi.plan(Tribe.route_def("danger"), Tribe.day(), "danger")
		ok(String(a.get("kind", "")) == "trail" and b.is_empty(), "econ tắt, kế hoạch ghi %s: vẫn chỉ có dấu chân ở lối an toàn" % k)

func _xem4() -> void:  # mọi ngày hai lối × mọi loại: plan thuần, xem trước khớp lúc xuống đất, không đè mỏ
	_econ(true); var xau: Array = []; var so_ := 0; var them := {}; var v_ := 0
	for q: Array in _ds():
		if q[0] != v_: await _mo_vung(q[0]); v_ = q[0]; tw.set_physics_process(false)
		_sang(q[0], q[1])
		if not Tribe.needs_route():
			_kh({}); if not HuntPoi.plan(Tribe.day_def(), Tribe.day(), "").is_empty(): xau.append("ngày %d một lối mà có mục tiêu" % Tribe.day())
			continue
		for r: String in ["safe", "danger"]:
			for k: String in ["D", "M", "R", "A"]:
				var mat := "stone" if Tribe.day() % 2 else "wood"; _kh({r: k}, mat); Tribe.d()["route"] = ""; var o := Tribe.route_def(r); var chu := JSON.stringify(o)
				seed(9); var a := HuntPoi.plan(o, Tribe.day(), r); var s1 := randi(); seed(9); var ten := "ngày %d %s %s" % [Tribe.day(), r, k]
				if s1 != randi(): xau.append(ten + ": plan đụng số ngẫu nhiên")
				if JSON.stringify(a) != JSON.stringify(HuntPoi.plan(o, Tribe.day(), r)) or chu != JSON.stringify(o): xau.append(ten + ": plan không ổn định hoặc sửa def")
				var p2 := o.duplicate(true); p2["prep"] = true
				if not HuntPoi.plan(p2, Tribe.day(), r).is_empty(): xau.append(ten + ": lượt chuẩn bị trùm mà có mục tiêu")
				if (k == "R" and not o.has("chest")) or (k == "D" and Progress.trail_today() == ""): continue
				var muon: String = {"D": "trail", "M": "vein", "R": "chest", "A": "alpha"}[k]
				if String(a.get("kind", "")) != muon or String(a.get("icon", "")) == "": xau.append(ten + ": plan %s" % a); continue
				if k == "M" and a.id != mat or k == "R" and a.id != "hat" or k == "A" and a.id != String(Data.poi.goal.A.kinds[str(Tribe.here())]): xau.append(ten + ": sai id %s" % a.id)
				Tribe.d()["route"] = r; await _dung(); so_ += 1
				if tw.poi == null or JSON.stringify(tw.poi.q) != JSON.stringify(a): xau.append(ten + ": xem trước khác bản đồ thật"); continue
				var at_ := _pos()
				if k == "M":
					var best := 0; var nay := 0
					for m_: Dictionary in tw._nodes:
						if _xa(m_.p, at_) < 0.05: nay = int(m_.amount); ok_(xau, m_.kind == mat, ten + ": mỏ sai loại")
						elif _xa(m_.p, at_) < 1.9: xau.append(ten + ": mỏ nhỏ mọc đè lên mỏ mạch")
					for q_: Array in tw.def.nodes: if q_[0] == mat: best = maxi(best, Tribe.node_n(tw.def, mat, float(q_[3])))
					ok_(xau, nay == best and best > 0, ten + ": không phải mỏ lớn nhất (%d/%d)" % [nay, best])
				if k == "A":
					ok_(xau, tw.poi.foe != null and tw.poi.foe.kind == a.id and _xa(tw.poi.foe.global_position, at_) < 0.1, ten + ": thiếu đầu đàn")
					for m_: Dictionary in tw._nodes: if _xa(at_, m_.p) < 1.5: xau.append(ten + ": đầu đàn đứng đè mỏ")
					for c_: String in tw._special: if _xa(at_, tw.special_pos(c_)) < 4.0: xau.append(ten + ": đầu đàn chồng lên %s" % c_)
				tw._clear_enemies(); await get_tree().process_frame; var co := _dem_nut()
				_econ(false); Data.poi.on.trail = false; await _dung(); tw._clear_enemies(); await get_tree().process_frame; var khong := _dem_nut(); _econ(true); Data.poi.on.trail = true
				them[k] = maxi(int(them.get(k, 0)), co - khong)
	ok(xau.is_empty() and so_ >= 150, "%d bản đồ có mục tiêu: plan thuần, xem trước khớp, chỗ đặt đúng %s" % [so_, xau.slice(0, 8)])
	ok(them.size() == 4 and int(them.get("M", 99)) <= 12 and int(them.get("R", 99)) <= 12 and int(them.get("A", 99)) <= 12 and int(them.get("D", 99)) <= 40, "node thêm ngoài quái theo loại (D là trọn phần .3, trần 40; .4 cố giữ ≤ 12): %s" % them)
func ok_(xau: Array, c: bool, t: String) -> void:
	if not c: xau.append(t)

# ---------------- ngày thật từng loại ----------------
func _mach() -> void:
	await _ngay4(Q, {"safe": "M", "danger": "R"}, "wood"); ok(_loai() == "vein", "mạch: xuống đất có mục tiêu"); if tw.poi == null: return
	var g := tw.guide as TurtleGuide; var poi := tw.poi; _viec({"type": "gather", "target": "wood", "n": 3})
	var t := poi.targets(); ok(t.size() == 1 and _xa(t[0].p, _pos()) < 0.05 and not t[0].done, "mạch: một chấm đích ở mỏ lớn nhất")
	var gan: Dictionary = tw.nearest_node("wood", p.global_position); ok(g.pick().get("p") == gan.p, "mạch: mũi tên chỉ mỏ gỗ gần nhất")
	tw.bag.stone = Tribe.cap(); ok(poi.aim().is_empty() and String(g.pick().get("text", "")).begins_with("Bao đầy"), "mạch: bao đầy thì nhắc bao đầy trước"); tw.bag.stone = 0
	var co: Array = []; for m_: Dictionary in tw._nodes: if m_.kind == "wood": co.append([m_, m_.left]); m_.left = 0
	ok(poi.aim().is_empty(), "mạch: hết mỏ gỗ thì thôi chỉ"); for q: Array in co: q[0].left = q[1]
	await _toi(gan.p + Vector3(1.3, 0, 0.4), 5.0); ok(int(tw.goal_n.get(tw.def.goals.size() - 1, 0)) >= 3, "mạch: đứng chặt thật là đủ việc")
	await sec(0.2); ok(poi.aim().is_empty() and poi.targets().all(func(q: Dictionary) -> bool: return q.done), "mạch: gom xong thì thôi mũi tên, chấm đích xong")
	ok(bao.size() == 1 and xong.is_empty(), "mạch: việc ngày tính đúng một lần, không phát done")
	await _ngay4(Q, {"safe": "M"}, "stone"); poi = tw.poi; tw.late("thử"); await ve(3.0)
	ok(poi.over and poi.aim().is_empty() and poi.targets().is_empty() and not poi.visible, "mạch: về trễ thì dấu biến mất")

func _ruong() -> void:
	await _ngay4("danger", {"safe": "M", "danger": "R"}); ok(_loai() == "chest" and tw._special.has("chest"), "rương: có rương và mục tiêu"); if tw.poi == null: return
	var g := tw.guide as TurtleGuide; var poi := tw.poi; _viec({"type": "chest", "target": "chest", "n": 1})
	var at_ := tw.special_pos("chest"); var t := poi.targets(); ok(t.size() == 1 and _xa(t[0].p, at_) < 0.05 and not t[0].done and _xa(g.pick().p, at_) < 0.05, "rương: chấm đích và mũi tên chỉ rương")
	await _toi(at_ + Vector3(1.2, 0, 0), 0.4); ok(not tw._special.has("chest") and poi.over, "rương: tới gần là mở, mục tiêu xong")
	ok(poi.aim().is_empty() and poi.targets().all(func(q: Dictionary) -> bool: return q.done), "rương: thôi mũi tên, chấm đích xong")
	await _toi(at_ + Vector3(6, 0, 0)); await _toi(at_ + Vector3(1.2, 0, 0)); ok(bao.size() == 1, "rương: thưởng việc ngày đúng một lần (%d)" % bao.size())
	await _ngay4("danger", {"danger": "R"}); poi = tw.poi; var core := Progress.have("core"); tw.late("thử"); await ve(3.0)
	ok(poi.over and poi.aim().is_empty() and poi.targets().is_empty() and Progress.have("core") == core, "rương: về trễ thì dấu biến mất")

func _dan() -> void:
	await _ngay4(Q, {"safe": "A", "danger": "R"}); ok(_loai() == "alpha", "đầu đàn: có mục tiêu"); if tw.poi == null: return
	var g := tw.guide as TurtleGuide; var poi := tw.poi; _viec({"type": "poi", "target": "alpha", "n": 1}); var e: Enemy = poi.foe
	ok(e != null and e.kind == "beetle_queen" and e.health.max_hp >= int(Data.enemy("beetle_queen").hp) and e in tw.enemies, "đầu đàn: dựng sẵn bằng quái có sẵn của vùng")
	ok(poi.targets().size() == 1 and not poi.targets()[0].done and g.pick().get("e") == e, "đầu đàn: chấm đích, mũi tên chỉ đúng con")
	for k: String in ["boar_alpha", "beetle_queen"]:
		var o := tw.spawn(k, e.global_position + Vector3(9, 0, 0)); o.health.hit(999999, 1.0, 1.0, false); await sec(0.1)
	ok(xong.is_empty() and not poi.over and int(tw.goal_n.get(tw.def.goals.size() - 1, 0)) == 0, "đầu đàn: lợn đầu đàn và con cùng loài không tính")
	await _toi(e.global_position + Vector3(2.5, 0, 0), 0.5); ok(not e.health.dead, "đầu đàn: phải đánh mới hạ")
	e.health.immune = false; e.health.hit(999999, 1.0, 1.0, false); await sec(0.2)
	ok(xong == [["alpha", "beetle_queen"]] and bao.size() == 1 and int(tw.goal_n.get(tw.def.goals.size() - 1, 0)) == 1, "đầu đàn: hạ được thì done và việc ngày đúng một lần")
	ok(not poi.on_died(e) and poi.aim().is_empty() and poi.targets().all(func(q: Dictionary) -> bool: return q.done), "đầu đàn: gọi lại không tính nữa")
	tw.late("thử"); await ve(3.0); ok(xong.size() == 1 and bao.size() == 1, "đầu đàn: về trễ sau khi hạ không mất, không thêm")

func _dan_tre() -> void:  # về trễ, gục khi chưa hạ
	for guc: bool in [false, true]:
		await _ngay4(Q, {"safe": "A"}); if tw.poi == null: return
		var poi := tw.poi; _viec({"type": "poi", "target": "alpha", "n": 1}); var e: Enemy = poi.foe; var ten := "gục" if guc else "về trễ"
		if guc: p.health.immune = false; p.health.hit(999999, 1.0, 1.0, false); await sec(5.0); await shut()
		else: tw.cyc.start(DayCycle.P.DUSK, 0.3); await sec(5.0); await shut()
		ok(tw.at == "back" and poi == null or not is_instance_valid(poi) or poi.over and poi.aim().is_empty() and poi.targets().is_empty() and not poi.visible, "đầu đàn, %s: dấu biến mất" % ten)
		ok(not is_instance_valid(e) and xong.is_empty() and bao.is_empty(), "đầu đàn, %s: con đầu đàn đi mất, không thưởng" % ten)
		if guc:
			await _xuong_that(); ok(tw.poi == poi and poi.targets().is_empty() and tw.enemies.all(func(q: Enemy) -> bool: return not is_instance_valid(q) or q != e), "đầu đàn, gục: xuống lại không còn")

func _dau_loi_du() -> void:  # loại D thì dấu chân ở đúng lối D, kể cả lối dữ
	await _ngay4("danger", {"safe": "R", "danger": "D"}); ok(_loai() == "trail", "dấu chân ở lối dữ"); if tw.poi == null: return
	_viec({"type": "poi", "target": "trail", "n": 1}); _id = String(tw.poi.q.id)
	ok(tw.poi.targets().size() == 4, "lối dữ: ba vết và lồng"); await _cuu(); ok(tw.poi.freed(), "lối dữ: cứu được thú"); tw.board(); await ve(1.2)
	ok(Progress.mount_owned(_id) and xong == [["trail", _id]] and bao.size() == 1, "lối dữ: nhận thú, việc ngày đúng một lần")
	Tribe.d()["route"] = "safe"; _kh({"safe": "R", "danger": "D"}); ok(HuntPoi.plan(Tribe.route_def("safe"), Tribe.day(), "safe").get("kind", "") != "trail", "lối kia không có dấu chân")

# ---------------- tới được, về được trên từng cự thú ----------------
func _toi4(b: String) -> void:
	_econ(true); var bad: Array = []; var so_ := 0; var v_ := 0
	for q: Array in _ds() + [[6, 46], [6, 47], [6, 48], [6, 49], [6, 50], [6, 51], [6, 52], [6, 53]]:
		if q[0] != v_:
			await _mo_vung(mini(q[0], 5)); v_ = q[0]; tw._bid = b; tw._bd = Beast.of(b); tw.set_physics_process(false)
			if v_ == 6: Tribe.d().flags["won5"] = true
		if v_ == 6: Tribe.d().day = q[1]; Tribe.d().erase("event")
		else: _sang(q[0], q[1])
		if not Tribe.needs_route(): continue
		for r: String in ["safe", "danger"]:
			for k: Array in [["M", "wood"], ["M", "stone"], ["A", "wood"]]:
				Tribe.d().route = r; _kh({r: k[0]}, k[1]); await _dung(); so_ += 1; var ten := "ngày %d %s %s %s" % [Tribe.day(), r, k[0], k[1]]
				if tw.poi == null: bad.append(ten + ": không có mục tiêu"); continue
				tw.at = "hunt"; tw.solids = tw._hsol; tw.guide.org = Vector3(8, 0, 5); tw.guide.build()
				var tail := tw.shell.tail() + Vector3(-1.0, 0, 2.9); var het := tail - Vector3(0, 0, float(Data.turtle.speed_day) * (float(tw.def.sec) + Beast.day_more())); var at_ := _pos()
				var di := tw.guide.path(tail, at_); if di.is_empty() or _xa(di[-1], at_) > 2.0: bad.append("%s: không tới được (%s)" % [ten, at_]); continue
				var ve_ := tw.guide.path(at_, het); if ve_.is_empty() or _xa(ve_[-1], het) > 2.5: bad.append(ten + ": không về được")
	for x: String in bad.slice(0, 20): print("  LOI ", x)
	ok(bad.is_empty() and so_ >= 150, "%s: %d bản đồ, mỏ mạch và đầu đàn tới được, về được (%d lỗi)" % [b, so_, bad.size()])

# ---------------- đo giây hạ đầu đàn với đồ của bản lưu mẫu ----------------
func _do_giay() -> void:  # đứng cạnh con đầu đàn (hero bất tử, dọn quái khác), tự đánh tự dùng kỹ năng như lúc chơi
	_econ(true); var hp0: float = float(Data.poi.goal.A.get("hp", 1.0))
	for q: Array in [[10, 2, 5, "05_chuan"], [10, 2, 5, "12_chuan"], [18, 3, 5, "13_chuan"], [18, 3, 5, "24_chuan"], [27, 4, 2, "25_chuan"], [35, 4, 10, "25_chuan"], [35, 4, 10, "39_chuan"], [45, 5, 2, "40_chuan"]]:
		await _mo_vung(q[1]); if q[1] == 5: _ngay_(5, q[2])
		else: _sang(q[1], q[2])
		var rua: Dictionary = Progress.s.rua.duplicate(true)
		var o: Dictionary = SaveStore.validate(JSON.parse_string(FileAccess.get_file_as_string("res://tests/luu_mau/ngay%s.json" % q[3]))); rua.build = o.rua.build; o.rua = rua; o.settings.music = 0.0; o.settings.sfx = 0.0
		Progress.s = o; Progress._auto_equip(); Progress.pending_levels = 0; Progress.commit(); await mo_lai(); await shut()
		Tribe.d()["route"] = "safe"; _kh({"safe": "A"}); await _xuong_that()
		if tw.poi == null or tw.poi.foe == null: ok(false, "ngày %d: không có đầu đàn (%d)" % [q[0], Tribe.day()]); continue
		var e: Enemy = tw.poi.foe
		for x: Enemy in tw.enemies.duplicate(): if x != e: tw.enemies.erase(x); x.queue_free()
		tw._clusters.clear(); tw._alpha = true; e.set_physics_process(true); p.health.immune = true; p.global_position = e.global_position + Vector3(2.5, 0, 0); p.reset_physics_interpolation(); var k := 0
		while k < 60 * 120 and not e.health.dead:
			await get_tree().physics_frame; k += 1; tw._pack_t = 99.0
			if m.open: m.open.close()
			if is_instance_valid(e) and e.flat_dist(p.global_position) > 3.5: p.global_position = e.global_position + (p.global_position - e.global_position).normalized() * 2.5
			if not is_instance_valid(e): break
		var chet: bool = tw.poi.slain
		print("  GIAY ngày %d, đồ %s: %s máu %d giáp %d, hạ %s sau %.1f giây (ngày săn dài %d giây), cấp %d, vũ khí %s" % [Tribe.day(), q[3], tw.poi.q.id, int(Data.enemy(tw.poi.q.id).hp * hp0), int(Data.enemy(tw.poi.q.id).armor), "được" if chet else "KHÔNG được", k / 60.0, int(tw.def.sec), int(Progress.s.level), Progress.s.equipped])
		ok(chet, "ngày %d đồ %s: hạ được trong 120 giây" % [Tribe.day(), q[3]])

func _anh4() -> void:  # chụp ảnh để soát bằng mắt
	await _ngay4(Q, {"safe": "M"}); await _toi(_pos() + Vector3(2.0, 0, 1.0), 1.0); await _chup("p4_mach")
	await _ngay4(Q, {"safe": "A"}); await _toi(_pos() + Vector3(4.0, 0, 1.0), 1.0); await _chup("p4_dan")
