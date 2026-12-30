extends "res://tests/test_b43_reward.gd"
## F-4324-01: thưởng mục tiêu lối R (rương) và A (đầu đàn lớn) của ngày N chỉ trao một lần, kể cả khi công tắc tắt rồi bật hay bản lưu bị code cũ bỏ kế hoạch ngày.
## Bất biến trên đĩa: thưởng ngày N có trong kho thì dấu ngày N cũng có. Mất thưởng CHƯA ghi (tắt game trước mốc) là đúng thiết kế, khác với nhân đôi thưởng ĐÃ ghi.
## Tham số: moc | tat | bo | cu | sau | sai | tam | ghi (trống = tất cả); lui_ghi, lui_lai <thư mục> là hai đầu của quay lui thật, xem b43_lui_thuong.gd. Chỉ đọc khoá thô và hàm đã có ở a01ac32 để chạy đỏ được trên code gốc.
const NGAY_RA := 10  # bảng .4: ngày 10 lối an toàn R, lối dữ A; ngày 11 "DA"

func _ready() -> void:
	_mo("test_b43_thuong_" + _phan()); var t0 := Time.get_ticks_msec(); bat()
	for q: String in ["moc", "tat", "bo", "cu", "sau", "sai", "tam", "ghi"]:
		if _phan() in ["", q]: print("-- ", q); bat(); _v = 0; await call("_k_" + q)
	if _phan() in ["lui_ghi", "lui_lai"]: await call("_k_" + _phan())
	tat(); print("B43_THUONG: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)

# ---------------- đồ nghề ----------------
var _ngay_sau: Dictionary  # kho ngay lúc đầu đàn gục: chờ thêm thì đồ rơi vương vãi tự bay về làm nhiễu
func nhan(k: String) -> Dictionary:  # xuống lối, lấy thưởng; trả phần chênh trong kho
	var a := vi_(); var a2: Array = []
	if k == "R": await xuong_("safe"); don_sach(); a = vi_(); await mo_ruong()
	else: await xuong_("danger"); await toi_alpha(); tw._nodes.clear(); tw.work.clear(); a = vi_(); a2 = ha_dau_dan(); await sec(1.0); await shut()
	var b: Dictionary = vi_() if k == "R" else _ngay_sau; var xong := 0
	for i: int in tw.def.goals.size(): if int(tw.goal_n.get(i, 0)) >= int(tw.def.goals[i].n): xong += 1
	return {"gold": int(b.gold) - int(a.gold), "core": int(b.core) - int(a.core), "news": int(b.news) - int(a.news), "cap": cap_do(b.gear) - cap_do(a.gear), "a": a2.size(), "xong": xong}
func ha_dau_dan() -> Array:  # chỉ hạ đầu đàn: quái khác rơi đồ, Vỏ Sò ngẫu nhiên làm nhiễu phép đếm
	for e: Variant in tw.enemies.duplicate():
		if is_instance_valid(e) and not (e as Enemy).health.dead and tw.poi and e.kind == String(tw.poi.q.get("id", "")):
			var a := vi_(); giet(e); _ngay_sau = vi_(); var b := _ngay_sau; tw._clear_enemies(); tw._clusters.clear(); return thuong_a([[e.kind, int(b.core) - int(a.core), a.gear != b.gear, a.weapons != b.weapons]])
	_ngay_sau = vi_(); return []
func du(k: String, q: Dictionary) -> bool:  # đúng một phần thưởng trọn, gồm 8 Vỏ Sò mỗi việc ngày xong
	if k == "R": return q.news == 2 and q.cap >= 2 and q.core == 0 and q.gold == 20 + 8 and q.xong >= 1
	return q.a == 1 and q.cap == 0 and q.gold == 8 * int(q.xong) and q.xong >= 1
func khong(k: String, q: Dictionary) -> bool:  # không trao gì của mục tiêu, không trao lại 8 Vỏ Sò
	return q.gold == 0 and (q.news == 0 and q.cap == 0 and q.core == 0 if k == "R" else q.a == 0)
func dau(ngay: int) -> bool:  # trên đĩa có dấu đã nhận của ngày này
	var r: Dictionary = _dia().rua; var t: Variant = r.get("today"); var g: Variant = r.get("goal_paid")
	return t is Dictionary and t.get("paid") == true and int(t.get("day", 0)) == ngay or (g is float or g is int) and int(g) == ngay
func sua(lam: Callable) -> void:  # sửa thẳng file trên đĩa rồi mở lại
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SV)); lam.call(d.rua); var f := FileAccess.open(SV, FileAccess.WRITE); f.store_string(JSON.stringify(d, "\t")); f.close(); await mo_lai(); await shut()
func kho_dia() -> String: var d := _dia(); return JSON.stringify([int(d.wallet.gold), int(d.wallet.core), d.gear])
func da_ghi(k: String) -> Dictionary:  # nhận trọn rồi có một lần ghi giữa ngày (như đổi chỗ nhà, đổi cự thú), mở lại
	await sang_luu(NGAY_RA); var q := await nhan(k); Progress.commit(); await mo_lai(); await shut(); return q

# ---------------- trước và sau mốc ghi ----------------
func _k_moc() -> void:
	for k: String in ["R", "A"]:
		await sang_luu(NGAY_RA); var d0 := kho_dia(); var q := await nhan(k)
		ok(du(k, q), "%s: nhận trọn một lần %s" % [k, q])
		ok(kho_dia() == d0 and not dau(NGAY_RA), "%s trước mốc: đĩa chưa có thưởng và chưa có dấu" % k)
		await mo_lai(); await shut(); var q2 := await nhan(k)
		ok(du(k, q2) and kho_dia() == d0, "%s trước mốc: tắt app thì mất cả thưởng lẫn dấu, được nhận lại (đúng thiết kế) %s" % [k, q2])
		Progress.commit(); var d1 := kho_dia()
		ok(d1 != d0 and dau(NGAY_RA), "%s sau mốc: thưởng và dấu cùng xuống đĩa" % k)
		for lan in 2:
			await mo_lai(); await shut(); var q3 := await nhan(k)
			ok(khong(k, q3), "%s sau mốc, mở lại lần %d: không nhận lần hai, kể cả 8 Vỏ Sò %s" % [k, lan + 1, q3])
			ok(Progress.route_pay("R").is_empty() and Progress.route_pay("A").is_empty(), "%s: route_pay gọi thẳng cũng không trao" % k)
	# đường thật: nhận xong, qua đêm, sáng mai mới ghi. Thưởng ngày 10 xuống đĩa cùng dấu ngày 10
	await sang_luu(NGAY_RA); var q4 := await nhan("R"); var g := cap_do(Progress.s.gear); Tribe.d().build["pen"] = {"lv": 0, "paid": {}, "broken": false}; tw.morning(false); await shut()
	ok(du("R", q4) and int(_dia().rua.day) == NGAY_RA + 1 and cap_do(_dia().gear) == g and dau(NGAY_RA), "R qua đêm: đĩa sang ngày 11 có thưởng và dấu ngày 10 (goal_paid %s)" % str(_dia().rua.get("goal_paid")))

# ---------------- công tắc tắt rồi bật lại cùng ngày ----------------
func _k_tat() -> void:
	for k: String in ["R", "A"]:
		for tat_: Array in [["vein", "alpha", "chest"], ["vein"], ["alpha"], ["chest"], ["trail"], ["trail", "vein", "alpha", "chest"]]:
			bat(); _v = 0; await da_ghi(k); var d0 := kho_dia()
			for c: String in tat_: Data.poi.on[c] = false
			await mo_lai(); await shut(); ok(dau(NGAY_RA), "%s, tắt %s: mở lại (có ghi) đĩa vẫn còn dấu" % [k, tat_])
			await mo_lai(); await shut(); ok(dau(NGAY_RA) and kho_dia() == d0, "%s, tắt %s: ghi rồi nạp lần nữa vẫn còn, kho không đổi" % [k, tat_])
			bat(); await mo_lai(); await shut(); ok(dau(NGAY_RA), "%s, bật lại: dấu còn trên đĩa" % k)
			var q := await nhan(k)
			ok(khong(k, q) and Progress.route_pay(k).is_empty(), "%s: tắt %s rồi bật lại cùng ngày không nhận lần hai %s" % [k, tat_, q])

# ---------------- bản lưu bị bỏ today như code cũ .1, .3 ----------------
func _k_bo() -> void:
	for k: String in ["R", "A"]:
		for kieu in 3:
			await da_ghi(k)
			await sua(func(r: Dictionary) -> void:
				if kieu == 0: r.erase("today")
				elif kieu == 1: r["today"] = {}
				else: r["today"] = {"day": NGAY_RA, "kinds": ["M", "R"], "mat": "wood", "slot": "hat"})
			var q := await nhan(k); ok(khong(k, q), "%s, today %s: không nhận lần hai %s" % [k, ["bị xoá", "rỗng", "kiểu cũ"][kieu], q])

# ---------------- bản lưu của a01ac32: chỉ có today.paid ----------------
func bo_khoa(r: Dictionary) -> void: r.erase("goal_paid"); r.erase("goal_got")
func _k_cu() -> void:
	for k: String in ["R", "A"]:
		await da_ghi(k); await sua(bo_khoa); var q := await nhan(k)
		ok(khong(k, q), "%s, bản a01ac32 (chỉ today.paid): không nhận lần hai, kể cả 8 Vỏ Sò %s" % [k, q])
		await da_ghi(k); Data.poi.on.merge({"vein": false, "alpha": false, "chest": false}, true); await sua(bo_khoa)
		ok(dau(NGAY_RA), "%s, bản a01ac32 mở lúc công tắc tắt: dấu được chuyển sang khoá riêng trước khi today bị thay" % k)
		bat(); await mo_lai(); await shut(); var q2 := await nhan(k)
		ok(khong(k, q2), "%s, bản a01ac32 qua tắt rồi bật: không nhận lần hai %s" % [k, q2])

# ---------------- sang ngày mới ----------------
func _k_sau() -> void:
	for k: String in ["R", "A"]:
		await da_ghi(k); Tribe.d().build["pen"] = {"lv": 0, "paid": {}, "broken": false}; tw.morning(false); await shut()
		var q := await nhan("A"); ok(Tribe.day() == NGAY_RA + 1 and du("A", q), "nhận %s ngày 10, ngày 11 lối A nhận bình thường %s" % [k, q])
		Progress.commit(); ok(dau(NGAY_RA + 1), "ngày 11: dấu mới xuống đĩa")

# ---------------- khoá sai kiểu ----------------
func _k_sai() -> void:
	var l: Array = [["10", "x"], [[], []], [{}, {}], [true, 7], [null, null], [9, {"day": 9, "got": ["chest:chest"]}], [11, {"day": "10", "got": []}], [10.7e9, {"day": NGAY_RA, "got": 5}], [-10, {"day": NGAY_RA}], [false, {"day": NGAY_RA, "got": [1, null, {}]}]]
	for q: Array in l:
		await sang_luu(NGAY_RA)
		await sua(func(r: Dictionary) -> void: r["goal_paid"] = q[0]; r["goal_got"] = q[1])
		var a := await nhan("R"); ok(du("R", a), "goal_paid=%s goal_got=%s: coi như chưa nhận, nhận đúng một lần %s" % [str(q[0]), str(q[1]), a])
		Progress.commit(); await mo_lai(); await shut(); var b := await nhan("R"); ok(khong("R", b), "rồi ghi và mở lại: không nhận nữa %s" % [b])
	await sang_luu(NGAY_RA); await sua(func(r: Dictionary) -> void: r["goal_paid"] = NGAY_RA; r.erase("today"))
	ok(Progress.route_pay("R").is_empty() and Progress.route_pay("A").is_empty(), "chỉ có goal_paid đúng ngày (JSON đọc ra số thực) là đã nhận")

# ---------------- 8 Vỏ Sò mỗi việc ngày ----------------
func viec() -> int:  # làm xong mọi việc của bản đồ đang đứng, trả Vỏ Sò nhận được
	var a := int(vi_().gold)
	for g: Dictionary in tw.def.get("goals", []): tw.count(g.type, g.target, int(g.n))
	return int(vi_().gold) - a
func _k_tam() -> void:
	var trung: Array = []
	var on: Dictionary = Data.poi.on.duplicate()
	for bat_: bool in [true, false]:  # cả cấu hình đang phát hành (tắt hết)
		for q: String in on: Data.poi.on[q] = bat_
		for sd: int in ds_buoc():
			await dat(sd)
			for r: String in loi_cua_ngay():
				for e: String in sk_cua_ngay():
					su_kien(e); Tribe.d().route = r; var ten: Array = Tribe.day_def().get("goals", []).map(func(g: Dictionary) -> String: return "%s:%s" % [g.type, g.target])
					for x: String in ten: if ten.count(x) > 1: trung.append([bat_, sd, r, e, x])
	for q: String in on: Data.poi.on[q] = on[q]
	ok(trung.is_empty(), "trong một bản đồ không có hai việc cùng loại:đích (khoá dấu 8 Vỏ Sò) %s" % [trung.slice(0, 6)])
	_v = 0
	for loi: String in ["safe", "danger"]:
		await sang_luu(NGAY_RA); await xuong_(loi); don_sach(); var so_viec: int = tw.def.goals.size(); var a := viec()
		ok(so_viec > 0 and a == 8 * so_viec, "lối %s: %d việc, +%d Vỏ Sò" % [loi, so_viec, a])
		await mo_lai(); await shut(); await xuong_(loi); don_sach(); ok(viec() == a, "lối %s trước mốc: tắt app thì làm lại, nhận lại (đúng thiết kế)" % loi)
		Progress.commit(); await mo_lai(); await shut(); await xuong_(loi); don_sach(); var b := viec()
		ok(b == 0, "lối %s sau mốc: mở lại làm lại mọi việc không thêm Vỏ Sò (+%d)" % [loi, b])
		Data.poi.on.merge({"vein": false, "alpha": false, "chest": false}, true); await mo_lai(); await shut(); bat(); await mo_lai(); await shut(); await xuong_(loi); don_sach(); b = viec()
		ok(b == 0, "lối %s qua tắt rồi bật công tắc: không thêm (+%d)" % [loi, b])
		Tribe.d().build["pen"] = {"lv": 0, "paid": {}, "broken": false}; tw.morning(false); await shut(); await xuong_("safe"); don_sach(); b = viec()
		ok(b == 8 * tw.def.goals.size() and b > 0, "sang ngày 11 việc mới trả bình thường (+%d)" % b)

# ---------------- mốc ghi giữa ngày có thật: ngày trùm ----------------
func _k_ghi() -> void:
	tat()
	for v: int in [1, 2]:
		await ngay_trum(v); await xuong(); don_sach(); var a := viec(); var c := int(Progress.s.wallet.gold)
		ok(a > 0, "vùng %d ngày trùm: việc trả +%d Vỏ Sò" % [v, a])
		tw.gain("heart_stone", 1); c = int(Progress.s.wallet.gold); tw.board(); await ve(0.9)
		ok(dia_prep() == "wait" and int(dia().wallet.gold) == c, "vùng %d: Đá Tim về kho ghi cả Vỏ Sò của việc đã xong" % v)
		await mo_lai(); await shut(); tw.ring_bell(); await ve(0.5); await mo_lai(); await shut(); await xuong(); don_sach(); var b := viec()
		ok(tw.def.has("prep") and b == 0 and int(Progress.s.wallet.gold) == c, "vùng %d: mở lại chỉ còn lượt chuẩn bị, không trả việc ngày lần nữa (+%d)" % [v, b])

# ---------------- quay lui thật: cây mới ghi, code cũ mở rồi ghi lại (b43_lui_thuong), cây mới mở lại ----------------
func _k_lui_ghi() -> void:
	var out: String = OS.get_cmdline_user_args()[1]; DirAccess.make_dir_recursive_absolute(out)
	for k: String in ["R", "A"]:
		_v = 0; await sang_luu(NGAY_RA); var q := await nhan(k); var ok_ := Progress.commit()
		ok(ok_ and du(k, q) and dau(NGAY_RA), "%s: nhận trọn, đã ghi %s" % [k, q]); DirAccess.copy_absolute(SV, out + "/" + k + ".json")
func _k_lui_lai() -> void:
	var dir: String = OS.get_cmdline_user_args()[1]
	for k: String in ["R", "A"]:
		_xoa(); ok(DirAccess.copy_absolute(dir + "/" + k + ".json.cu", SV) == OK, "%s: có bản code cũ đã ghi" % k)
		var goc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + k + ".json")); await mo_lai(); await shut()
		var d := _dia(); ok(cap_do(d.gear) >= cap_do(goc.gear) and int(d.wallet.core) >= int(goc.wallet.core) and int(d.wallet.gold) >= int(goc.wallet.gold), "%s: thưởng đã nhận còn trong kho" % k)
		var q := await nhan(k); ok(dau(NGAY_RA) and khong(k, q) and Progress.route_pay(k).is_empty(), "%s: thử nhận lần hai không được gì, dấu còn trên đĩa %s" % [k, q])
