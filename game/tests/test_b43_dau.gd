extends "res://tests/test_b43_map.gd"
## Test B4.3.2.3-B: vòng thuần hoá bằng dấu chân. Công tắc trail chỉ bật trong bộ nhớ của test.
## Tham số: mã cự thú = chỉ kiểm tới được, về được trên con đó; "anh" = chụp ảnh (cần cửa sổ); để trống = luật và vòng chơi.
var xong: Array = []
var _id := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var ar := OS.get_cmdline_user_args(); var con: String = ar[0] if ar.size() > 0 else ""; SV = "user://test_b43_dau_%s.json" % con; Progress.store = SaveStore.new(SV); _xoa(); var t0 := Time.get_ticks_msec()
	ok(not bool(Data.poi.on.trail), "poi.json: trail đang tắt")
	if con == "anh": await _anh()
	elif con != "": await _toi_duoc(con)
	else:
		await _thuan(); await _xem_truoc(); await _tu_do(); await _nhan(); await _len_giua_chung(); await _hoang_hon(); await _tre(); await _guc(false); await _guc(true); await _tat_giua(); await _tat_cong_tac()
	Data.poi.on.trail = false
	print("B43_DAU: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)

# ---------------- đồ nghề ----------------
func _mo_vung(v: int) -> void:
	Data.poi.on.trail = true
	if v == 1: await fresh(1, {"bench": 1}, [], 100, 100)
	else: await land(v, 1)
	get_tree().paused = false; Progress.s.rua.build["pen"] = {"lv": 3, "paid": {}, "broken": false}
func _sang(v: int, c: int) -> void:  # sáng ngày c vùng v, đã chốt con của ngày
	_ngay_(v, c); Progress.s.rua.erase("trail_on"); Tribe.d()["route"] = "safe"; Progress.trail_dawn()
func _ds() -> Array:  # mọi ngày hai lối trong 45 ngày
	var o: Array = []
	for v in range(1, 6): for c in range(1, int(Tribe.LENS[v - 1]) + 1): o.append([v, c])
	return o
func _dung() -> void:  # dựng bản đồ của ngày như lúc xuống đất
	tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt()
func _dem_nut() -> int: return tw.hunt.find_children("*", "", true, false).size()
func _xuong_that() -> void:
	tw.leave(); await ve(0.9); p.health.immune = true; tw.enemies.map(func(e: Enemy) -> void: e.set_physics_process(false))
func _toi(at: Vector3, t: float = 0.2) -> void:
	p.global_position = at; p.reset_physics_interpolation(); await sec(t); await shut()
func _diet_canh() -> void:
	for e: Variant in tw.poi._guard.alive: if is_instance_valid(e): e.health.immune = false; e.health.hit(999999, 1.0, 1.0, false)
	await sec(0.1)
func _theo_vet() -> void:
	for i in 3: await _toi(tw.poi.targets()[i].p)
func _cuu() -> void:
	await _theo_vet(); await _diet_canh(); await _toi(tw.poi._cage_at + Vector3(1.8, 0, 0))
func _co_thu() -> bool: return tw.hunt != null and tw.hunt.find_children("*", "", true, false).any(func(q: Node) -> bool: return tw.poi != null and q == tw.poi.pet and not q.is_queued_for_deletion())
func _bat_dau() -> void:  # ngày chuẩn cho các ca chơi: vùng 2, ngày 2, lối an toàn
	await _mo_vung(2); _sang(2, 2); Progress.commit(); _id = Progress.trail_today(); xong.clear(); await _xuong_that()
	ok(tw.poi != null and tw.poi.q.id == _id, "xuống đất: có dấu chân của %s" % _id)
	if tw.poi: tw.poi.done.connect(func(k: String, i: String) -> void: xong.append([k, i]))
func _chua_nhan(ten: String) -> void:
	ok(not Progress.mount_owned(_id) and not _id in Progress.s.rua.tamed and xong.is_empty(), "%s: không nhận %s" % [ten, _id])
func _mai_con(ten: String) -> void:
	Tribe.d().day = Tribe.day() + 1; Progress.s.rua.erase("trail_on"); Progress.trail_dawn(); ok(Progress.trail_today() == _id, "%s: sáng mai dấu %s lại hiện" % [ten, _id]); Tribe.d().day = Tribe.day() - 1

# ---------------- luật ----------------
func _thuan() -> void:  # plan thuần, chỉ có ở lối an toàn của ngày hai lối
	var xau: Array = []; var co := 0; var mot := 0
	for q: Array in _ds():
		if q[1] == 1 or q[0] != _v_nay: await _mo_vung(q[0]); _v_nay = q[0]
		_sang(q[0], q[1]); var hai := Tribe.needs_route(); var truoc := JSON.stringify(Progress.s)
		for r: String in ["safe", "danger"] if hai else [""]:
			Tribe.d()["route"] = r; var o := Tribe.day_def(); var chu := JSON.stringify(o)
			seed(9); var a := HuntPoi.plan(o, Tribe.day(), r); var s1 := randi(); seed(9)
			if s1 != randi(): xau.append("ngày %d: plan đụng số ngẫu nhiên" % Tribe.day())
			if JSON.stringify(a) != JSON.stringify(HuntPoi.plan(o, Tribe.day(), r)) or chu != JSON.stringify(o): xau.append("ngày %d: plan không ổn định hoặc sửa def" % Tribe.day())
			if r == "safe" and Progress.trail_today() != "":
				if a.is_empty() or a.id != Progress.trail_today() or a.steps.size() != 3 or a.guards.size() != 1: xau.append("ngày %d: thiếu kế hoạch %s" % [Tribe.day(), a])
				else: co += 1
			elif not a.is_empty(): xau.append("ngày %d lối %s: không được có dấu" % [Tribe.day(), r])
			if not hai: mot += 1
		Tribe.d()["route"] = "safe"
		if JSON.stringify(Progress.s) != truoc: xau.append("ngày %d: plan ghi vào bản lưu" % Tribe.day())
	ok(xau.is_empty() and co >= 20 and mot >= 10, "45 ngày: %d ngày hai lối có dấu ở lối an toàn, %d ngày một lối không có %s" % [co, mot, xau.slice(0, 6)])
var _v_nay := 0

func _khop(ten: String, xau: Array) -> int:  # xem trước = lúc xuống đất; trả số node thêm so với tắt công tắc
	Tribe.d()["route"] = ""; var xt := JSON.stringify(HuntPoi.plan(Tribe.route_def("safe"), Tribe.day(), "safe")); Tribe.d()["route"] = "safe"
	await _dung()
	if xt == "{}" or tw.poi == null or JSON.stringify(tw.poi.q) != xt: xau.append(ten + ": xem trước khác bản đồ thật"); return 0
	var s := -1.0 if tw.def.get("flip", false) else 1.0
	if tw.def.has("spots") and Vector2(tw.poi.q.pos[0], tw.poi.q.pos[1]).distance_to(Vector2(tw.def.spots.goal[0], tw.def.spots.goal[1] * s)) < 0.1: _o_goal += 1
	if tw.def.get("flip", false): _lat += 1
	if tw.poi._guard.is_empty() or tw.poi.guard_alive() == null: xau.append(ten + ": không tìm thấy bầy canh có sẵn")
	var cho: Array = [tw.poi._cage_at] + tw.poi._at
	for i in cho.size():
		for m_: Dictionary in tw._nodes:
			if _xa(cho[i], m_.p) < (1.5 if i == 0 else 0.9): xau.append("%s: %s đè lên mỏ" % [ten, "lồng" if i == 0 else "vết"])
		for k: String in tw._special:
			if i == 0 and _xa(cho[0], tw.special_pos(k)) < 4.0: xau.append("%s: lồng chồng lên %s" % [ten, k])
	for g: Array in tw.def.get("ridges", []):
		for a: Array in g[1]:
			if _xa(tw.poi._cage_at, Vector3(a[0], 0, a[1])) < 1.8: xau.append(ten + ": lồng nằm trên rặng")
	tw._clear_enemies(); await get_tree().process_frame; var co := _dem_nut()
	Data.poi.on.trail = false; await _dung(); tw._clear_enemies(); await get_tree().process_frame; var khong := _dem_nut()
	if tw.poi != null: xau.append(ten + ": tắt công tắc mà còn mục tiêu")
	Data.poi.on.trail = true
	return co - khong
var _o_goal := 0
var _lat := 0

func _xem_truoc() -> void:
	var xau: Array = []; var so_ := 0; var them := 0; var v_ := 0
	for q: Array in _ds():
		if q[0] != v_: await _mo_vung(q[0]); v_ = q[0]; tw.set_physics_process(false)
		_sang(q[0], q[1])
		if not Tribe.needs_route() or Progress.trail_today() == "": continue
		for e: String in ["", "trader", "ruin"] if q[0] > 1 and q[1] == 2 else [""]:
			Tribe.d().erase("event")
			if e != "": Tribe.d()["event"] = {"day": Tribe.day(), "kind": e, "got": []}
			them = maxi(them, await _khop("ngày %d %s" % [Tribe.day(), e], xau)); so_ += 1
	ok(xau.is_empty(), "%d bản đồ trong 45 ngày: xem trước khớp lúc xuống đất, không chồng mỏ, rặng, rương (%d lồng ở chỗ goal, %d bản lật) %s" % [so_, _o_goal, _lat, xau.slice(0, 8)])
	ok(so_ >= 25 and _lat >= 5, "đủ bản đồ có lật")
	ok(them > 0 and them <= 40, "số node thêm lúc đông nhất: %d (trần 40)" % them)

func _tu_do() -> void:
	await _mo_vung(5); tw.set_physics_process(false); var d := Tribe.d(); d.flags["won5"] = true; var xau: Array = []; var them := 0; var so_ := 0
	for i in 12:
		d.day = 46 + i; d.erase("event"); Progress.s.rua.erase("trail_on"); Progress.trail_dawn()
		if Progress.trail_today() == "": continue
		them = maxi(them, await _khop("ngày tự do %d" % d.day, xau)); so_ += 1
	ok(so_ >= 10 and xau.is_empty(), "%d ngày tự do (lối an toàn có rương): xem trước khớp, lồng tránh rương, node thêm %d %s" % [so_, them, xau.slice(0, 8)])
	ok(them <= 40, "ngày tự do: node thêm %d ≤ 40" % them)

# ---------------- vòng chơi ----------------
func _nhan() -> void:
	await _bat_dau(); var poi := tw.poi; var g := tw.guide as TurtleGuide
	var t := poi.targets(); ok(t.size() == 4 and not t.any(func(q: Dictionary) -> bool: return q.done), "bốn mục tiêu: ba vết và lồng")
	ok(g.pick().p == t[0].p, "mũi tên chỉ vết đầu")
	await _toi(t[1].p); await _toi(t[2].p); ok(poi.step == 0, "đi vết 2, 3 trước thì không tính")
	await _toi(poi._cage_at + Vector3(1.8, 0, 0)); ok(is_instance_valid(poi.cage) and not poi.freed(), "chưa theo dấu thì lồng không vỡ")
	await _toi(t[0].p); ok(poi.step == 1 and g.pick().p == t[1].p, "vết 1 xong, mũi tên sang vết 2")
	await _toi(t[1].p); await _toi(t[2].p); ok(poi.step == 3, "đi đúng thứ tự ba vết")
	ok(poi.guard_alive() != null and g.pick().get("e") != null, "còn bầy canh: mũi tên chỉ con canh")
	await _toi(poi._cage_at + Vector3(1.8, 0, 0), 0.5); ok(is_instance_valid(poi.cage) and not poi.freed(), "bầy canh còn sống thì lồng không vỡ")
	await _toi(Vector3(20, 0, -20)); await _diet_canh(); ok(poi.guard_alive() == null and g.pick().p == poi._cage_at, "hạ hết: mũi tên chỉ lồng")
	Progress.s.wallet.wood = 100; await _toi(poi._cage_at + Vector3(1.8, 0, 0)); ok(poi.freed() and not is_instance_valid(poi.cage), "tới gần: lồng vỡ, thú ra")
	ok(g.pick().get("p") == tw.shell.tail() or _xa(g.pick().p, tw.shell.tail()) < 2.0, "đang dắt thú: mũi tên chỉ về cự thú")
	var cu := poi.pet.position; await _toi(cu + Vector3(8, 0, 2), 1.5); ok(_xa(poi.pet.position, p.global_position) < 3.0 and _xa(poi.pet.position, cu) > 4.0, "thú chạy theo (cách %.1f m)" % _xa(poi.pet.position, p.global_position))
	await _toi(Vector3(20, 0, 20), 0.3); ok(_xa(poi.pet.position, p.global_position) < 4.0, "tụt quá xa thì được kéo lại")
	ok(not Progress.mount_owned(_id), "chưa về tới thì chưa nhận"); var pet := poi.pet
	await _toi(tw.shell.tail(), 0.1); await ve(1.2)
	ok(tw.at == "back" and Progress.mount_owned(_id) and _id in Progress.s.rua.tamed, "tự đi về tới đuôi: nhận %s" % _id)
	ok(xong == [["trail", _id]] and not is_instance_valid(pet), "done phát đúng một lần, thú không còn dưới đất")
	poi.on_board(false); ok(xong.size() == 1 and Progress.s.rua.tamed.count(_id) == 1, "gọi lại on_board không nhận thêm")
	ok(not dia().mounts.has(_id), "giữa ngày chưa ghi đĩa"); await _xuong_that(); ok(tw.poi == poi and poi.targets().is_empty() and g.pick() != {} and xong.size() == 1, "xuống lại trong ngày: không còn dấu")
	Progress.commit(); ok(dia().mounts.has(_id), "mốc sáng ghi thú xuống đĩa")

func _len_giua_chung() -> void:  # lên lưng khi chưa cứu xong: không nhận gì, xuống lại đi tiếp
	await _bat_dau(); var poi := tw.poi
	await _toi(poi.targets()[0].p); await _toi(poi.targets()[1].p); tw.board(); await ve(0.9); _chua_nhan("lên lưng giữa chừng")
	await _xuong_that(); ok(tw.poi == poi and poi.step == 2, "xuống lại đi tiếp từ vết 3")
	await _toi(poi.targets()[2].p); await _diet_canh(); await _toi(poi._cage_at + Vector3(1.8, 0, 0)); tw.board(); await ve(0.9)
	ok(Progress.mount_owned(_id) and xong.size() == 1, "làm nốt rồi về thì nhận")

func _hoang_hon() -> void:  # về kịp trong hoàng hôn vẫn tính; quái canh chết từ trước cũng tính
	await _bat_dau(); await _diet_canh(); await _theo_vet(); await _toi(tw.poi._cage_at + Vector3(1.8, 0, 0)); ok(tw.poi.freed(), "bầy canh bị hạ từ trước: lồng vẫn vỡ")
	tw.cyc.start(DayCycle.P.DUSK, 60.0); tw.board(); await ve(1.2); ok(Progress.mount_owned(_id) and xong.size() == 1, "về trong hoàng hôn: nhận")

func _tre() -> void:
	await _bat_dau(); await _cuu(); var poi := tw.poi; ok(poi.freed(), "đã dắt được thú")
	tw.cyc.start(DayCycle.P.DUSK, 0.3); await sec(5.0); await shut()
	_chua_nhan("về trễ, chim cõng"); ok(tw.at == "back" and (not is_instance_valid(poi) or poi.over and poi.targets().is_empty() and not is_instance_valid(poi.pet)), "thú không theo nữa"); _mai_con("về trễ")

func _guc(truoc_khi_vo: bool) -> void:
	await _bat_dau(); var poi := tw.poi
	if truoc_khi_vo: await _theo_vet()
	else: await _cuu()
	var at_ := poi._cage_at; p.health.immune = false; p.health.hit(999999, 1.0, 1.0, false); await sec(5.0); await shut()
	var ten := "gục %s" % ["trước khi vỡ lồng" if truoc_khi_vo else "khi đang dắt thú"]
	ok(tw.at == "back" and tw.cyc.phase == DayCycle.P.DAY, ten + ": được chim cõng về giữa ngày"); _chua_nhan(ten)
	await _xuong_that(); ok(tw.poi == poi and poi.targets().is_empty() and not is_instance_valid(poi.pet) and not is_instance_valid(poi.cage) and not poi.visible, ten + ": xuống lại không còn thú, lồng, dấu")
	ok(not tw._hsol.any(func(s: Array) -> bool: return _xa(s[0], at_) < 0.05), ten + ": không còn khối chặn vô hình")
	await _toi(at_ + Vector3(1.8, 0, 0)); tw.board(); await ve(0.9); _chua_nhan(ten + ", xuống lại"); _mai_con(ten)

func _tat_giua() -> void:
	await _bat_dau(); await _cuu(); await mo_lai(); await shut()
	ok(not Progress.mount_owned(_id) and not _id in Progress.s.rua.tamed and Progress.trail_today() == _id, "tắt game khi đang dắt: mở lại chưa có %s, dấu còn nguyên" % _id)

func _tat_cong_tac() -> void:
	await _mo_vung(2); _sang(2, 2); Data.poi.on.trail = false
	ok(HuntPoi.plan(Tribe.route_def("safe"), Tribe.day(), "safe").is_empty(), "tắt công tắc: plan rỗng")
	await _xuong_that(); ok(tw.poi == null and (tw.guide as TurtleGuide).pick() != null, "tắt công tắc: không có mục tiêu")

# ---------------- tới được, về được trên từng cự thú ----------------
func _toi_duoc(b: String) -> void:
	var bad: Array = []; var so_ := 0; var v_ := 0; var days := _ds() + [[6, 46], [6, 47], [6, 48], [6, 49], [6, 50], [6, 51], [6, 52], [6, 53]]
	for q: Array in days:
		if q[0] != v_:
			await _mo_vung(mini(q[0], 5)); v_ = q[0]; tw._bid = b; tw._bd = Beast.of(b); tw.set_physics_process(false)
			if v_ == 6: Tribe.d().flags["won5"] = true
		if v_ == 6: Tribe.d().day = q[1]; Tribe.d().route = "safe"; Tribe.d().erase("event"); Progress.s.rua.erase("trail_on"); Progress.trail_dawn()
		else: _sang(q[0], q[1])
		if not Tribe.needs_route() or Progress.trail_today() == "": continue
		await _dung(); so_ += 1; var ten := "ngày %d" % Tribe.day()
		if tw.poi == null: bad.append(ten + ": không có mục tiêu"); continue
		tw.at = "hunt"; tw.solids = tw._hsol; tw.guide.org = Vector3(8, 0, 5); tw.guide.build()
		var tail := tw.shell.tail() + Vector3(-1.0, 0, 2.9); var het := tail - Vector3(0, 0, float(Data.turtle.speed_day) * (float(tw.def.sec) + Beast.day_more()))
		var t := tw.poi.targets()
		for i in t.size():
			var at_: Vector3 = t[i].p; var gan := 2.6 if i == 3 else 1.2  # vết chạm trong 1,7 m; lồng trong 2,6 m
			var di := tw.guide.path(tail, at_); if di.is_empty() or _xa(di[-1], at_) > gan: bad.append("%s: không tới được mục tiêu %d (%s)" % [ten, i, at_]); continue
			var ve_ := tw.guide.path(at_, het); if ve_.is_empty() or _xa(ve_[-1], het) > 2.5: bad.append("%s: từ mục tiêu %d không về được" % [ten, i])
	for x: String in bad.slice(0, 20): print("  LOI ", x)
	ok(bad.is_empty() and so_ >= 30, "%s: %d bản đồ, mọi vết và lồng tới được, về được (%d lỗi)" % [b, so_, bad.size()])

func _anh() -> void:  # chụp ảnh để soát bằng mắt
	await _bat_dau(); await _toi(tw.poi._at[0] + Vector3(2.5, 0, 0), 1.0); await _chup("vet")
	await _toi(tw.poi._cage_at + Vector3(0, 0, 3.5), 1.0); await _chup("long")
	await _theo_vet(); await _diet_canh(); await _toi(tw.poi._cage_at + Vector3(1.8, 0, 0)); await _toi(tw.poi._cage_at + Vector3(5, 0, 2), 1.5); await _chup("theo")
func _chup(t: String) -> void:
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("user://dau_%s.png" % t)
