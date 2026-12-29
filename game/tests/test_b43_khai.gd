extends "res://tests/test_b43_tuyen.gd"
## Test kiểm chứng bổ sung B4.3.2.2: số mỏ và số món thật, chặt rặng mở đường, lưới tìm đường cập nhật đúng sau mỗi mỏ, không có đường thì không được tính là 0 m, cứu người chỉ gỡ đúng cái lồng.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b43_khai.json"; Progress.store = SaveStore.new(SV); _xoa(); bat = Data.layouts.on.duplicate(); var t0 := Time.get_ticks_msec()
	await _khong_duong(); await _so_mo(); await _rang(); await _long(); await _tu_do_toi()
	print("B43_KHAI: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)

func _dung_map() -> void:
	tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw._clear_enemies(); tw.at = "hunt"; tw.zone = "hunt"; tw.root = tw.hunt; tw.solids = tw._hsol; tw._fades = tw._hfade; tw.guide.org = Vector3(8, 0, 5); tw.guide.build()
func _luoi() -> PackedByteArray:  # ô nào đang bị chặn
	var g: AStarGrid2D = tw.guide._grid; var o := PackedByteArray(); var s := g.region.size
	for x in s.x: for y in s.y: o.append(int(g.is_point_solid(Vector2i(x, y))))
	return o
func _dap_het(q: Dictionary) -> int:  # đập tới khi hết, trả về số món văng ra
	var a: int = q.amount; p.global_position = q.p + Vector3(1.2, 0, 0.4)
	while int(q.left) > 0: tw._chop(q)
	return a - int(q.amount)
func _dau_duong() -> Vector3: return tw.shell.tail() + Vector3(-1.0, 0, 2.9)

func _khong_duong() -> void:  # mỏ bị vây kín: phép đo quãng đường phải báo không tới được
	await _vao_vung(4); _ngay_(4, 2); Tribe.d()["route"] = "danger"; await _dung_map(); var q: Dictionary = tw._nodes[0]; var that := _quang(_dau_duong(), q.p)
	for i in 40: var a := TAU * i / 40.0; tw._hsol.append([q.p + Vector3(cos(a), 0, sin(a)) * 4.0, Vector3(1.4, 2, 0), 0.0])
	tw.guide.build(); var kin := _quang(_dau_duong(), q.p); ok(that > 5.0 and that < 200.0 and is_inf(kin), "mỏ bị vây kín thì không có đường, không được tính là 0 m (lúc thoáng %.0f m, lúc kín %s)" % [that, kin])
	ok(is_inf(_chuyen([q.p], _dau_duong())), "chuyến đi có một mỏ không tới được thì cả chuyến là không đi được")

func _so_mo() -> void:  # mọi ngày, mọi lối: số mỏ, tỉ lệ gỗ đá, số món; so bố cục cũ
	var it := 999; var nhieu := 0; var xau: Array = []; var tong := {true: {"wood": 0, "stone": 0}, false: {"wood": 0, "stone": 0}}; var so_ := 0; var hut: Array = []
	for v in range(1, 6):
		await _vao_vung(v)
		for c in range(1, int(Tribe.LENS[v - 1]) + 1):
			_ngay_(v, c)
			for r: String in _cac_loi():
				Tribe.d()["route"] = r; var dem := {}
				for moi: bool in [false, true]:
					_khung(moi); await _dung_map(); var x := {"wood": 0, "stone": 0, "nw": 0, "ns": 0, "lon": tw.def.nodes.size()}
					for q: Dictionary in tw._nodes: x[q.kind] += int(q.amount); x["nw" if q.kind == "wood" else "ns"] += 1
					dem[moi] = x; tong[moi].wood += x.wood; tong[moi].stone += x.stone
				_khung(true); so_ += 1; var a: Dictionary = dem[false]; var b: Dictionary = dem[true]; var sm: int = b.nw + b.ns; it = mini(it, sm); nhieu = maxi(nhieu, sm)
				if b.lon != a.lon or sm > b.lon + int(Data.turtle.more.n) or sm < b.lon + int(Data.turtle.more.n) - 2: xau.append("ngày %d %s: %d mỏ" % [Tribe.day(), r, sm])
				if absi(b.nw - a.nw) > 1 or absi(b.ns - a.ns) > 1: xau.append("ngày %d %s: gỗ %d→%d, đá %d→%d mỏ" % [Tribe.day(), r, a.nw, b.nw, a.ns, b.ns])
				if sm != a.nw + a.ns: hut.append("ngày %d %s %d→%d" % [Tribe.day(), r, a.nw + a.ns, sm])
				if r != "danger":  # đập thật cả bản đồ: số món văng ra đúng bằng số đã ghi
					var ghi := 0; var ra := 0
					for q: Dictionary in tw._nodes: ghi += int(q.amount); ra += _dap_het(q)
					if ghi != ra or ghi != b.wood + b.stone: xau.append("ngày %d %s: ghi %d món, đập ra %d" % [Tribe.day(), r, ghi, ra])
	print("  SO   %d lối: %d tới %d mỏ; lệch số mỏ so bố cục cũ: %s; tổng món cũ gỗ %d đá %d, mới gỗ %d đá %d" % [so_, it, nhieu, hut, tong[false].wood, tong[false].stone, tong[true].wood, tong[true].stone])
	ok(xau.is_empty(), "%d lối: đủ mỏ, đúng tỉ lệ gỗ đá, đập ra đúng số món %s" % [so_, xau.slice(0, 8)])
	for k: String in ["wood", "stone"]: var l: float = float(tong[true][k]) / tong[false][k]; ok(absf(l - 1.0) < 0.02, "tổng %s 45 ngày so bố cục cũ: %.1f%%" % ["gỗ" if k == "wood" else "đá", l * 100.0])

func _than(q: Vector3) -> int: return tw.hunt.get_children().filter(func(c: Node) -> bool: return c is StaticBody3D and not c.is_queued_for_deletion() and _xa(c.position, q) < 0.05).size()
func _rang() -> void:  # chặt từng cây trong mọi rặng của 16 bố cục
	await land(4, 2); get_tree().paused = false; tw.set_physics_process(false); Tribe.d()["route"] = "danger"; var e: Dictionary = Data.layouts.days["27"]; var cu := e.duplicate(); var lech: Array = []; var kin: Array = []; var dai: Array = []; var than: Array = []; var mo_ra: Array = []; var chat := 0
	for k: String in KHUNG:
		for bt: String in ["1", "2"]:
			for l: String in ["", "'"]:
				e["danger"] = k + bt + l; e["safe"] = "X"; await _dung_map(); var ma := k + bt + l; var dau := _dau_duong(); var loi_ := 0.0
				for g: Array in tw.def.ridges:
					var hang: Array = []
					for z: Array in g[1]:
						for q: Dictionary in tw._nodes: if _xa(q.p, Vector3(z[0], 0, z[1])) < 0.05: hang.append(q)
					if hang.size() < 3: continue
					var giua: Vector3 = hang[hang.size() / 2].p; var doc: Vector3 = (hang[-1].p - hang[0].p).normalized(); var ngang := Vector3(-doc.z, 0, doc.x) * 2.4; var truoc := _quang(giua - ngang, giua + ngang)
					for q: Dictionary in hang:
						_dap_het(q); chat += 1; var a := _luoi(); tw.guide.build()
						if a != _luoi(): lech.append("%s mỏ %s" % [ma, q.p])
						if _than(q.p) > 0 or tw._hsol.any(func(s: Array) -> bool: return s[1].z == 0.0 and _xa(s[0], q.p) < 0.05): than.append("%s %s" % [ma, q.p])
						var nay := _quang(giua - ngang, giua + ngang)
						if nay > truoc + 1.0: dai.append("%s %.1f→%.1f" % [ma, truoc, nay])
						loi_ = maxf(loi_, truoc - nay); truoc = minf(truoc, nay)
					if truoc > 9.0: mo_ra.append("%s còn %.1f m" % [ma, truoc])
				for q: Dictionary in tw._nodes: if is_inf(_quang(dau, q.p)): kin.append("%s %s" % [ma, q.p])
				print("  RANG %-3s: chặt xong thì đường qua rặng ngắn đi nhiều nhất %.1f m" % [ma, loi_])
	e.clear(); e.merge(cu)
	ok(lech.is_empty() and chat > 100, "%d mỏ trong rặng: gỡ từng mỏ xong, lưới tìm đường giống hệt dựng lại từ đầu %s" % [chat, lech.slice(0, 4)]); ok(than.is_empty(), "mỏ đổ là gỡ cả khối chặn vô hình %s" % [than.slice(0, 4)])
	ok(dai.is_empty(), "chặt rặng không bao giờ làm đường dài ra %s" % [dai.slice(0, 4)]); ok(mo_ra.is_empty(), "chặt hết rặng thì đi thẳng qua được %s" % [mo_ra.slice(0, 4)]); ok(kin.is_empty(), "sau khi chặt, mọi mỏ vẫn tới được %s" % [kin.slice(0, 4)])

func _long() -> void:  # phá lồng: chỉ đúng cái lồng được gỡ
	for v in [1, 2, 3, 4]:
		await _vao_vung(v)
		for c in range(1, int(Tribe.LENS[v - 1]) + 1):
			_ngay_(v, c)
			if not Tribe.want_rescue(): continue
			Tribe.d()["route"] = "danger" if Tribe.needs_route() else ""; await _dung_map()
			if tw._cage == null: continue
			var c0 := tw.cage_pos(); var vat := tw._hsol.map(func(s: Array) -> String: return str(s)); p.global_position = c0 + Vector3(1.5, 0, 0); tw._bup_follow(0.016); var con := tw._hsol.map(func(s: Array) -> String: return str(s)); var mat: Array = vat.filter(func(s: String) -> bool: return not s in con); var a := _luoi(); tw.guide.build()
			ok(tw._cage == null and mat.size() == 1 and mat[0] in vat and _than(c0) == 0 and a == _luoi(), "vùng %d ngày %d: cứu người chỉ gỡ đúng cái lồng (gỡ %d vật, lồng ở %s: %s)" % [v, Tribe.day(), mat.size(), c0, mat]); break

func _tu_do_toi() -> void:  # sau ngày 45, chỗ test_b43_map chưa quét: mọi mỏ tới được và về được đuôi lúc chuông reo
	await land(5, 1); get_tree().paused = false; tw.set_physics_process(false); var d := Tribe.d(); d.flags["won5"] = true; var xau: Array = []; var so_ := 0
	for i in 16:
		d.day = 46 + i; d.erase("event")
		for r: String in ["safe", "danger"]:
			d["route"] = r; await _dung_map(); so_ += 1; var dau := _dau_duong(); var het := dau - Vector3(0, 0, float(Data.turtle.speed_day) * (float(tw.def.sec) + Beast.day_more()))
			for q: Dictionary in tw._nodes: if is_inf(_quang(dau, q.p)) or is_inf(_quang(q.p, het)): xau.append("ngày %d %s %s" % [d.day, r, q.p])
	ok(xau.is_empty(), "ngày 46 tới 61, %d bản đồ: mọi mỏ tới được và về được %s" % [so_, xau.slice(0, 5)])
