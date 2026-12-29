extends "res://tests/test_b43_map.gd"
## Test B4.3.2.2: bố cục bán ngẫu nhiên. Luật bảng ngày, thưởng và quái không đổi so với bố cục cũ, xem trước khớp bản đồ thật, khác biệt đi đứng đo bằng đường tìm được trên bản đồ dựng thật.
const KHUNG := ["A", "B", "C", "F"]
var bat: Dictionary

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b43_tuyen.json"; Progress.store = SaveStore.new(SV); _xoa(); bat = Data.layouts.on.duplicate(); var t0 := Time.get_ticks_msec()
	await _bang(); await _thuong(); await _tu_do(); await _ket_lai(); await _xem_truoc(); await _di_dung(); await _gop(); await _luu_lai()
	print("B43_TUYEN: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)

func _vao_vung(v: int) -> void:
	if v == 1: await fresh(1, {"bench": 1}, [], 100, 100)
	else: await land(v, 1)
	get_tree().paused = false; tw.set_physics_process(false)
func _cac_loi() -> Array: return ["safe", "danger"] if Tribe.needs_route() else [""]
func _dau(k: String) -> String: return k[0] + ("'" if k.ends_with("'") else "") if k != "" else ""  # khung kèm lật, bỏ biến thể
func _hinh(o: Dictionary) -> String: return JSON.stringify([o.paths, o.get("ridges", [])])

func _bang() -> void:  # 45 ngày theo bảng: hai lối khác khung, hai ngày liền không trùng, mỗi vùng từ ba khung và khác vùng trước
	var truoc := {}; var vung_truoc := {}; var xau: Array = []; var dem := {}; var hai := 0; var ngay_hai: Array = []
	for v in range(1, 6):
		await _vao_vung(v); var bo := {}
		for c in range(1, int(Tribe.LENS[v - 1]) + 1):
			_ngay_(v, c); var nay := {}; var hinh := {}; var ngay := Tribe.day()
			for r: String in _cac_loi():
				Tribe.d()["route"] = r; var o := Tribe.day_def(); var k: String = o.get("map", ""); var ten: String = k if k != "" else {"danger": "B", "safe": "A", "": "A"}[r]  # ngày 1 và 3 giữ bố cục viết tay cũ, cùng hình với khung A và B
				if k == "" and not ngay in [1, 3]: xau.append("ngày %d %s chưa có khung" % [ngay, r])
				nay[_dau(ten + "1") if k == "" else _dau(k)] = true; bo[ten[0]] = true; hinh[_hinh(o)] = true; dem[ten] = int(dem.get(ten, 0)) + 1
			if _cac_loi().size() == 2:
				hai += 1; ngay_hai.append(ngay)
				if hinh.size() != 2 or nay.keys()[0][0] == nay.keys()[-1][0]: xau.append("ngày %d: hai lối cùng khung %s" % [ngay, nay.keys()])
				if Tribe.route_def("safe").name == Tribe.route_def("danger").name: xau.append("ngày %d: hai lối cùng tên" % ngay)
			for q: String in nay: if truoc.has(q): xau.append("ngày %d trùng ngày trước: %s" % [ngay, q])
			truoc = nay
		ok(bo.size() >= 3, "vùng %d dùng %d khung %s" % [v, bo.size(), bo.keys()]); ok(bo.keys().any(func(q: String) -> bool: return not vung_truoc.has(q)) or v == 1, "vùng %d có ít nhất một khung vùng trước không dùng" % v); vung_truoc = bo
	ok(xau.is_empty(), "45 ngày: hai lối khác khung, khác tên; hai ngày liền không trùng %s" % [xau.slice(0, 6)]); ok(hai == 29 and 41 in ngay_hai and 42 in ngay_hai and not 43 in ngay_hai, "29 ngày có hai lối, thêm ngày 41 và 42 (%d)" % hai)
	ok(dem.size() >= 14, "số tổ hợp khung, biến thể, lật đã dùng: %d %s" % [dem.size(), dem])

func _tong(o: Dictionary) -> String:  # mọi thứ thuộc về thưởng, độ khó
	var mo := {}
	for q: Array in o.nodes: var k := "%s %s" % [q[0], q[3]]; mo[k] = int(mo.get(k, 0)) + 1
	var ks := mo.keys(); ks.sort(); return JSON.stringify([ks.map(func(k: String) -> int: return mo[k]), ks, o.clusters.map(func(c: Dictionary) -> Array: return [c.enemies, c.radius]), snappedf(float(o.get("mult", 1.0)), 0.0001), o.goals, o.get("sec"), o.get("hazard", {}), o.seed, o.theme, Tribe.loot_n(o), Tribe.foe_hp(o), o.has("chest"), o.has("heart"), o.has("cage"), o.has("nest"), o.has("trader"), o.has("ruin")])
func _khung(on: bool) -> void:
	for k: String in KHUNG: Data.layouts.on[k] = on and bool(bat[k])
func _thuong() -> void:  # bật tắt khung: chỉ hình đường và chỗ đặt khác, thưởng và quái y nguyên; tắt hết thì về đúng bố cục cũ
	var xau: Array = []; var so_ := 0; var cu: Array = []
	for v in range(1, 6):
		await _vao_vung(v)
		for c in range(1, int(Tribe.LENS[v - 1]) + 1):
			_ngay_(v, c)
			for r: String in _cac_loi():
				for e: String in ["", "trader", "ruin", "ash", "moon"] if r != "" and v in [2, 3, 4] else [""]:
					Tribe.d()["route"] = r; Tribe.d().erase("event")
					if e != "": Tribe.d()["event"] = {"day": Tribe.day(), "kind": e, "got": []}
					var goc := JSON.stringify(Data.turtle).hash(); var moi := Tribe.day_def(); _khung(false); var o := Tribe.day_def(); _khung(true); so_ += 1
					if _tong(moi) != _tong(o): xau.append("ngày %d %s %s" % [Tribe.day(), r, e])
					if o.has("map") or o.has("ridges"): cu.append(Tribe.day())
					if JSON.stringify(Data.turtle).hash() != goc: xau.append("ngày %d sửa vào dữ liệu gốc" % Tribe.day())
	ok(xau.is_empty(), "%d bản đồ: số mỏ, số món, quái, việc ngày, rương, Đá Tim, lồng, ổ giữ nguyên khi bật khung %s" % [so_, xau.slice(0, 5)]); ok(cu.is_empty(), "tắt công tắc thì mọi ngày về bố cục cũ")

func _tu_do() -> void:  # sau ngày 45
	await land(5, 1); get_tree().paused = false; tw.set_physics_process(false); var d := Tribe.d(); d.flags["won5"] = true; var truoc := {}; var xau: Array = []
	for i in 30:
		d.day = 46 + i; d.erase("event"); var nay := {}
		if Tribe.stage() != 6 or not Tribe.needs_route(): xau.append("ngày %d không ở vùng tự do" % d.day)
		for r: String in ["safe", "danger"]:
			var o := Tribe.route_def(r); nay[_dau(o.get("map", ""))] = true; _khung(false)
			if _tong(o) != _tong(Tribe.route_def(r)): xau.append("ngày %d %s đổi thưởng" % [d.day, r])
			_khung(true)
		if nay.size() != 2 or nay.has(""): xau.append("ngày %d: %s" % [d.day, nay.keys()])
		for q: String in nay: if truoc.has(q): xau.append("ngày %d trùng hôm trước %s" % [d.day, q])
		truoc = nay
	ok(xau.is_empty(), "ngày 46 tới 75: hai lối khác nhau, không trùng hôm trước, thưởng không đổi %s" % [xau.slice(0, 5)])

func _ket_lai() -> void:  # chưa hạ được trùm: ở lại ngày kịch bản, bản đồ vẫn đổi biến thể
	for v in range(1, 5):
		await _vao_vung(v); _ngay_(v, int(Tribe.LENS[v - 1])); var truoc := ""; var xau := 0
		for i in 5:
			var o := Tribe.day_def(); xau += int(_hinh(o) == truoc) + int(not o.has("heart") or not Tribe.want_heart()); truoc = _hinh(o); Tribe.d().day = int(Tribe.d().day) + 1
		ok(xau == 0, "vùng %d kẹt ở ngày trùm 5 hôm: vẫn có Đá Tim, hai hôm liền không y hệt" % v)
	await land(5, 3); var d := Tribe.d(); var h0 := _hinh(Tribe.day_def()); Tribe.siege_back(); d.day = int(d.day) + 1; ok(Tribe.siege() and _hinh(Tribe.day_def()) != h0, "sập lều đêm vây đầu, sáng sau bản đồ khác hôm trước")
	await _vao_vung(1); d = Tribe.d(); d.day = 7; d.flags["won"] = true; d.flags.erase("bup"); var o2 := Tribe.day_def(); ok(Tribe.want_rescue() and o2.has("cage") and o2.get("map", "")[0] == "B", "lỡ chưa cứu Bụp: vẫn còn lồng (%s)" % o2.get("map", ""))

func _xem_truoc() -> void:  # màn chọn đường, luật ngày và bản đồ dựng thật phải là một; xem trước không đụng số ngẫu nhiên chung
	var xau: Array = []; var so_ := 0
	for v in range(1, 6):
		await _vao_vung(v)
		for c in range(1, int(Tribe.LENS[v - 1]) + 1):
			_ngay_(v, c)
			for r: String in _cac_loi():
				if r == "": continue
				Tribe.d()["route"] = ""; seed(77); var a := JSON.stringify(Tribe.route_def(r)); var s1 := randi(); seed(77); if s1 != randi(): xau.append("ngày %d: xem trước đụng số ngẫu nhiên" % Tribe.day())
				Tribe.d()["route"] = r; tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); so_ += 1
				if JSON.stringify(tw.def) != a: xau.append("ngày %d %s: bản đồ thật khác xem trước" % [Tribe.day(), r])
				var thay := tw._nodes.map(func(q: Dictionary) -> Vector2: return Vector2(q.p.x, q.p.z)); var mat := 0; var ho := 0
				for q: Array in tw.def.nodes: mat += int(not thay.any(func(z: Vector2) -> bool: return z.distance_to(Vector2(q[1], q[2])) < 0.05))
				for g: Array in tw.def.get("ridges", []):
					for q: Array in g[1]: ho += int(not thay.any(func(z: Vector2) -> bool: return z.distance_to(Vector2(q[0], q[1])) < 0.05))
				if mat > 0 or ho > (2 if Data.turtle.themes[tw.def.theme].get("river", false) else 0):  # cây không mọc giữa lòng suối nên suối được mở lối qua rặng
					xau.append("ngày %d %s: mất %d mỏ lớn, hở %d chỗ trong rặng" % [Tribe.day(), r, mat, ho])
	ok(xau.is_empty(), "%d lối: xem trước khớp bản đồ thật, rặng liền không hở %s" % [so_, xau.slice(0, 8)])

func _quang(a: Vector3, b: Vector3) -> float:  # INF khi không có đường hoặc đường dừng cách đích quá 2,6 m
	var r := tw.guide.path(a, b); var t := 0.0
	if r.is_empty() or _xa(r[-1], b) > 2.6: return INF
	for i in range(1, r.size()): t += r[i - 1].distance_to(r[i])
	return t
func _chuyen(diem: Array, dau: Vector3) -> float:  # đi hết mỏ lớn, mỗi lần tới chỗ gần nhất, rồi về đuôi
	var con := diem.duplicate(); var o := dau; var t := 0.0
	while not con.is_empty():
		var bi := 0; var bd := INF
		for i in con.size(): var k := _quang(o, con[i]); if k < bd: bd = k; bi = i
		t += bd; o = con[bi]; con.remove_at(bi)
	return t + _quang(o, dau)
func _di_dung() -> void:  # khác biệt đi đứng thật, đo trên bản đồ dựng xong (cùng một ngày, chỉ đổi khung)
	await land(4, 2); get_tree().paused = false; tw.set_physics_process(false); Tribe.d()["route"] = "danger"; var e: Dictionary = Data.layouts.days["27"]; var cu := e.duplicate(); var toi := {}; var chuyen := {}; var vong := {}; var o_dat := {}
	for k: String in KHUNG:
		for bt: String in ["1", "2"]:
			for l: String in ["", "'"]:
				e["danger"] = k + bt + l; e["safe"] = "X"; tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw._clear_enemies(); tw.at = "hunt"; tw.solids = tw._hsol; tw.guide.org = Vector3(8, 0, 5); tw.guide.build(); var ma := k + bt + l; var dau := tw.shell.tail() + Vector3(-1.0, 0, 2.9); var mo: Array = tw._nodes.slice(0, 10).map(func(q: Dictionary) -> Vector3: return q.p); var dich := tw.special_pos("chest")
				toi[ma] = _quang(dau, dich); chuyen[ma] = _chuyen(mo + [dich], dau); var c0 := {}
				mo.append(dich)
				for i in mo.size(): for j in range(i + 1, mo.size()): c0[[i, j]] = _quang(mo[i], mo[j])
				var ra: Array = []
				for g: Array in tw.def.ridges: ra.append_array(g[1])
				for q: Array in ra: tw._hsol = tw._hsol.filter(func(s: Array) -> bool: return s[1].z != 0.0 or Vector2(s[0].x - q[0], s[0].z - q[1]).length() > 0.05)
				tw.solids = tw._hsol; tw.guide.build(); var xa := 0.0; var cap := 0
				for i in mo.size(): for j in range(i + 1, mo.size()): var them: float = c0[[i, j]] - _quang(mo[i], mo[j]); xa = maxf(xa, them); cap += int(them > 2.0)
				vong[ma] = xa; var ph := {}
				for x in range(-30, 34): for z in range(-30, 34): for pl: Array in tw.def.paths: for i in range(1, pl.size()): if Vector2(x, z).distance_to(Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(pl[i - 1][0], pl[i - 1][1]), Vector2(pl[i][0], pl[i][1]))) < 2.0: ph[Vector2i(x, z)] = true
				o_dat[ma] = ph; print("  DO   khung %-3s tới mục tiêu %5.1f m, đi hết mỏ lớn và về %5.1f m, rặng bắt vòng thêm nhiều nhất %4.1f m, đổi đường %d cặp mỏ" % [ma, toi[ma], chuyen[ma], xa, cap])
	ok((toi.values() + chuyen.values()).all(func(q: float) -> bool: return is_finite(q)), "mọi quãng đường dùng để so đều có thật")
	e.clear(); e.merge(cu); var tv := toi.values(); tv.sort(); var cv := chuyen.values(); cv.sort()
	ok(tv[-1] / tv[0] >= 1.25, "quãng tới mục tiêu khác nhau: %.0f tới %.0f m" % [tv[0], tv[-1]]); ok(cv[-1] / cv[0] >= 1.10, "chuyến đi hết mỏ lớn khác nhau: %.0f tới %.0f m" % [cv[0], cv[-1]])
	ok(vong.values().all(func(q: float) -> bool: return q >= 6.0), "khung nào cũng có rặng bắt đi vòng từ 6 m trở lên %s" % [vong]); var giong := 0.0; var cap2 := ""; var ds := o_dat.keys()
	for a: String in ds:
		for b: String in ds:
			if a[0] == b[0]: continue
			var chung := 0
			for q: Vector2i in o_dat[a]: chung += int(o_dat[b].has(q))
			var g: float = float(chung) / (o_dat[a].size() + o_dat[b].size() - chung)
			if g > giong: giong = g; cap2 = a + " " + b
	ok(giong < 0.5, "hai khung khác nhau giống nhất cũng chỉ chung %d%% mặt đường (%s)" % [roundi(giong * 100), cap2])

func _luu_lai() -> void:  # lưu buổi sáng, chết app giữa ngày, mở lại: vẫn đúng bản đồ của ngày và chọn lại được lối
	for v in [2, 4, 5]:
		await _vao_vung(v); _ngay_(v, 2); Tribe.d()["route"] = ""; Tribe.d()["ev_next"] = 9999; Progress.commit(); var a := [JSON.stringify(Tribe.route_def("safe")), JSON.stringify(Tribe.route_def("danger"))]; Tribe.d()["route"] = "danger"; await mo_lai()
		ok(Tribe.stage() == v and Tribe.needs_route() and [JSON.stringify(Tribe.route_def("safe")), JSON.stringify(Tribe.route_def("danger"))] == a, "vùng %d: mở lại game vẫn ra đúng hai bản đồ của ngày" % v)
	await _vao_vung(2); _ngay_(2, 8); var o := Tribe.day_def(); Tribe.d().flags["heart2"] = true; Tribe.d().flags["won2"] = true; Tribe.d().day = 14; var vao := Tribe.enter_land(); var o2 := Tribe.day_def(); ok(vao == 3 and Tribe.c() == 1 and _hinh(o) != _hinh(o2) and o2.has("map"), "qua vùng 3: bố cục mới ngay ngày đầu")

func _tam_giac(x: Node, bo: Array) -> int:
	var t := 0
	for q in Toon.meshes(x): if not q.name in bo: t += q.mesh.surface_get_array_index_len(0) / 3
	return t
func _mo(h: Harvest) -> bool: return Toon.meshes(h).all(func(q: MeshInstance3D) -> bool: return (q.get_surface_override_material(0) as ShaderMaterial).shader == preload("res://assets/shaders/toon_fade.gdshader"))
func _gop() -> void:  # cây đá chưa ai đụng là một lưới gộp; nhát đầu đổi sang model có mảnh rời; đang mờ vì che người thì vẫn mờ
	await _vao_vung(5); _ngay_(5, 5); Tribe.d()["route"] = ""; tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw._clear_enemies(); tw.at = "hunt"; tw.zone = "hunt"; tw.root = tw.hunt; tw.solids = tw._hsol; tw._fades = tw._hfade
	var ds: Array = tw.hunt.find_children("*", "", true, false).filter(func(q: Node) -> bool: return q is Harvest); var xau: Array = []; var lau := 0.0
	for id: String in ["env_chop_tree", "env_chop_rock", "env_chop_quartz"]:
		var g := Harvest._whole(id); var m: Node3D = Data.model("env", id).instantiate(); var hop := AABB(); var co := false
		for q in Toon.meshes(m):
			if q.name == "cut": continue
			hop = hop.merge(q.get_aabb()) if co else q.get_aabb(); co = true
		if g.get_surface_count() != 1 or g.surface_get_array_index_len(0) / 3 != _tam_giac(m, ["cut"]) or not g.get_aabb().is_equal_approx(hop): xau.append([id, g.surface_get_array_index_len(0) / 3, _tam_giac(m, ["cut"]), g.get_aabb(), hop])
		if g.surface_get_material(0) != Toon.meshes(m)[0].mesh.surface_get_material(0): xau.append(id + " khác vật liệu")
		m.free()
	ok(xau.is_empty() and ds.size() >= 30 and ds.all(func(h: Harvest) -> bool: return Toon.meshes(h).size() == 1), "%d cây đá chưa chặt: mỗi thứ một lưới, đủ tam giác, đúng khung bao và vật liệu %s" % [ds.size(), xau])
	var cay: Harvest = ds.filter(func(h: Harvest) -> bool: return h.kind == "wood")[0]; var da: Harvest = ds.filter(func(h: Harvest) -> bool: return h.kind == "stone")[0]
	p.global_position = cay.global_position - Vector3(0, 0, 1.5); tw._fade_blockers(); var truoc := _mo(cay); var t0 := Time.get_ticks_usec(); cay.hit(p.global_position, 4, 5); lau = (Time.get_ticks_usec() - t0) / 1000.0; var trong := _mo(cay); var mieng := Toon.meshes(cay).size()
	p.global_position = cay.global_position + Vector3(0, 0, 9); tw._fade_blockers(); ok(truoc and trong and mieng == 3 and not _mo(cay) and cay._hinge != null and cay._cut.visible, "nhát đầu vào cây đang mờ: đổi sang ba mảnh, vẫn mờ, đi ra thì rõ lại (%.2f ms)" % lau)
	da.hit(p.global_position, 4, 5); var bon := da._bits.size(); for i in 4: da.hit(p.global_position, 3 - i, 5)
	for i in 90: await get_tree().process_frame
	ok(bon == 6 and da.gone and da._bits.all(func(b: Variant) -> bool: return not is_instance_valid(b)) and Toon.meshes(da)[0].visible, "tảng đá: sáu mảnh rời, vỡ hết thì chỉ còn đá vụn")
