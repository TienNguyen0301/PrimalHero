extends "res://tests/test_b43_save.gd"
## Test ghi thất bại (cổng trước B4.3.2.2). Lỗi đĩa là lỗi thật trên file thật: chỗ ghi tạm bị chiếm, thư mục khoá, không đổi tên được, ổ đĩa đầy. Kết quả đọc lại từ file, có cả tiến trình game mới.
## Không gọi hàm nào chưa có ở 9828377 để chạy được trên code cũ. Tham số nội bộ: con_doc, con_hong, trong.
const A := "sad_red"  # yên 40 Ngọc
var loi := ""
var tb: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b43/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://b43"); var ar := OS.get_cmdline_user_args(); var k: String = ar[0] if ar.size() > 0 else ""
	Progress.toast.connect(func(t: String, _i: Variant = null) -> void: tb.append(t))
	if k == "con_doc": mo(); print("CON %d %d %s" % [Progress.have("gem"), int(Progress.s.own.has(A)), Progress.load_source]); get_tree().quit(); return
	if k == "con_hong": _con_hong(); return
	if k == "trong": _bo("mount"); _sao_luu_khi_doi_ten(); _het_cho(); print("TRONG %d %d" % [n, fails]); get_tree().quit(); return
	_bo("tmp"); _bo("khoa"); _du_lieu(); _goi(); _ngau_nhien(); _tien_trinh(); _doi_ten(); await _man_hinh(); het(); _xoa()
	print("B43_GHI: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func _sh(c: String, a: Array) -> bool: return OS.execute(c, a) == 0
func _that(p_: String) -> String: return ProjectSettings.globalize_path(p_)
func hong(k: String) -> void:  # lỗi giữ nguyên tới khi gọi het()
	loi = k; var ok_ := true
	match k:
		"tmp": DirAccess.remove_absolute(SV + ".tmp"); ok_ = DirAccess.make_dir_absolute(SV + ".tmp") == OK  # không mở được file tạm
		"khoa": ghi(SV + ".tmp", "x"); ok_ = _sh("chmod", ["555", _that("user://b43")])  # mở, ghi được file tạm nhưng không đổi tên được
		"mount": ok_ = _sh("mount", ["--bind", _that(SV), _that(SV)])  # như trên, và vẫn chép được .bak
	if not ok_: ok(false, "không dựng được lỗi %s" % k)
func het() -> void:
	match loi:
		"tmp": DirAccess.remove_absolute(SV + ".tmp")
		"khoa": _sh("chmod", ["755", _that("user://b43")])
		"mount": _sh("umount", [_that(SV)])
	loi = ""
func sang(gem: int) -> void:  # máy sạch, bản lưu buổi sáng có sẵn chừng này Ngọc, đã nằm trên đĩa
	het(); _xoa(); var d := SaveStore.fresh(); d.level = 20; d.rua.day = 9; d.wallet.gem = gem; d.wallet.gold = 300; ghi(SV, JSON.stringify(d, "\t")); mo(); Progress.commit(); Progress.commit(); tb.clear()
func dd() -> Dictionary: return JSON.parse_string(doc(SV))
func gem_dia() -> int: return int(dd().wallet.gem)
func co_dia(id: String = A) -> bool: return dd().own.has(id)
func tong(d: Dictionary) -> int:  # Ngọc cộng giá các món đã mua: mua bán không được làm đổi số này
	var t := int(d.wallet.gem)
	for id: String in d.own: t += Progress.look_cost(id)
	return t
func dong() -> void: Progress._notification(NOTIFICATION_APPLICATION_PAUSED); Progress._notification(NOTIFICATION_WM_CLOSE_REQUEST)
func khop() -> bool: return int(Progress._snap.wallet.gem) == gem_dia() and Progress._snap.own.size() == dd().own.size() and int(Progress._snap.rua.day) == int(dd().rua.day)  # thứ được coi là đã ghi phải đúng bằng file

func _bo(k: String) -> void:
	# chốt buổi sáng thất bại
	sang(50); var a := doc(SV); Progress.reward({"gem": 100}); Progress.s.rua.day = 10; hong(k); var r := Progress.commit()
	ok(not r and doc(SV) == a, "[%s] chốt sáng thất bại: trả false, file cũ nguyên từng chữ" % k); ok(khop(), "[%s] ảnh chụp chưa ghi được không bị coi là đã ghi (coi là %d Ngọc, file %d)" % [k, int(Progress._snap.wallet.gem), gem_dia()]); ok(tb.any(func(t: String) -> bool: return t.begins_with("Chưa ghi được")), "[%s] có báo người chơi" % k)
	Progress.reward({"gem": 30}); dong(); ok(doc(SV) == a, "[%s] đóng app khi đĩa còn lỗi: file cũ nguyên" % k)
	het(); dong(); ok(gem_dia() == 150 and int(dd().rua.day) == 10 and khop(), "[%s] đĩa hết lỗi: ghi bù đúng mốc sáng đã hỏng, không kèm 30 Ngọc nhặt sau đó (%d)" % [k, gem_dia()])
	mo(); ok(Progress.have("gem") == 150 and Progress.load_source == "main", "[%s] mở lại từ file: đúng mốc sáng" % k)
	# hỏng hai mốc liền: chỉ ghi bù mốc mới nhất
	sang(50); hong(k); Progress.s.rua.day = 10; Progress.commit(); Progress.reward({"gem": 5}); Progress.s.rua.day = 11; Progress.commit(); het(); Progress.save(); ok(gem_dia() == 55 and int(dd().rua.day) == 11, "[%s] hỏng hai mốc liền: ghi bù mốc sau cùng" % k)
	# mua bằng Ngọc có từ sáng, ghi thất bại
	sang(50); a = doc(SV); hong(k); r = Progress.buy_look(A); ok(not r and not Progress.s.own.has(A) and Progress.have("gem") == 50, "[%s] mua bằng Ngọc sẵn, ghi thất bại: không nhận món, không mất Ngọc (trả %s, có món %s, %d Ngọc)" % [k, r, Progress.s.own.has(A), Progress.have("gem")])
	ok(doc(SV) == a and khop(), "[%s] mua thất bại: file và ảnh chụp không đổi" % k); dong(); mo(); ok(tong(Progress.s) == 50 and not Progress.s.own.has(A), "[%s] thoát, mở lại: vẫn 50 Ngọc, chưa có món" % k)
	het(); r = Progress.buy_look(A); ok(r and gem_dia() == 10 and co_dia() and Progress.have("gem") == 10, "[%s] thử lại: mua được, trừ đúng một lần" % k); mo(); ok(Progress.have("gem") == 10 and Progress.s.own.has(A) and not Progress.buy_look(A), "[%s] mở lại: còn món, không mua được lần hai" % k)
	# mua bằng Ngọc vừa nhặt
	sang(5); a = doc(SV); Progress.reward({"gem": 35}); hong(k); r = Progress.buy_look(A); ok(r and Progress.have("gem") == 0 and doc(SV) == a, "[%s] mua bằng Ngọc vừa nhặt: chưa ghi file, chờ sang sáng" % k); dong(); mo(); ok(Progress.have("gem") == 5 and not Progress.s.own.has(A), "[%s] thoát ngay: về 5 Ngọc, chưa có món" % k)
	het(); sang(5); Progress.reward({"gem": 35}); Progress.buy_look(A); hong(k); Progress.commit(); dong(); mo(); ok(tong(Progress.s) == 5, "[%s] mua bằng Ngọc vừa nhặt, sáng sau ghi thất bại rồi thoát: về đúng file cũ" % k)
	het(); sang(5); Progress.reward({"gem": 35}); Progress.buy_look(A); hong(k); Progress.commit(); het(); Progress.save(); mo(); ok(Progress.have("gem") == 0 and Progress.s.own.has(A), "[%s] như trên nhưng đĩa hết lỗi trước khi thoát: có món, 0 Ngọc" % k)
	# mốc sáng còn treo rồi mua
	sang(50); a = doc(SV); Progress.reward({"gem": 100}); hong(k); Progress.commit(); r = Progress.buy_look(A); ok(not r and Progress.have("gem") == 150 and not Progress.s.own.has(A) and doc(SV) == a, "[%s] mốc sáng chưa ghi được, mua tiếp: không nhận món" % k)
	het(); r = Progress.buy_look(A); ok(r and tong(dd()) == 150 and co_dia() and khop(), "[%s] hết lỗi rồi mua: file có cả mốc sáng lẫn món, tổng 150 (%d)" % [k, tong(dd())])
	# giữ nguyên tắc lưu buổi sáng
	sang(50); Progress.s.wallet.gold = 999; Progress.reward({"wood": 40}); Progress.s.settings.music = 0.25; Progress.buy_look(A); var d := dd(); ok(int(d.wallet.gold) == 300 and int(d.wallet.wood) == 0 and co_dia() and gem_dia() == 10, "[%s] mua giữa ngày chỉ ghi món và Ngọc, không ghi Vỏ Sò, gỗ trong ngày" % k); ok(is_equal_approx(float(d.settings.music), 0.25), "cài đặt vẫn ghi ngay")
	# chơi lại từ đầu mà ghi thất bại
	sang(50); a = doc(SV); hong(k); Progress.new_game(); ok(doc(SV) == a and khop(), "[%s] chơi lại từ đầu, ghi thất bại: làng cũ còn trên file, không coi làng mới là đã ghi" % k); het(); Progress.save(); ok(int(dd().rua.day) == 1 and gem_dia() == 0, "[%s] hết lỗi thì làng mới được ghi" % k)

func _du_lieu() -> void:
	sang(50); var a := doc(SV); Data.error = "thử"; var r := Progress.buy_look(A); ok(not r and tong(Progress.s) == 50 and doc(SV) == a, "dữ liệu game lỗi: không ghi được thì không bán"); Data.error = ""

func _nhoi(chua: int) -> void:  # lấp ổ đĩa thử, chừa lại chừng này KB
	var f := FileAccess.open("user://b43/lap", FileAccess.WRITE); var o: Array = []; OS.execute("df", ["--output=avail", "-k", _that("user://b43")], o); f.store_buffer(PackedByteArray()); f.close(); var con := int(String(o[0]).split("\n")[1]) - chua
	_sh("dd", ["if=/dev/zero", "of=" + _that("user://b43/lap"), "bs=1k", "count=%d" % con])
func _to() -> void:  # bản lưu buổi sáng khoảng 100 KB để thấy được cảnh ghi dở
	sang(50); for i in 2500: Progress.s.seen["thu:%d" % i] = "xxxxxxxxxxxxxxxxxxxx"
	Progress.commit(); Progress.commit(); tb.clear()
func _het_cho() -> void:  # ổ đĩa 1 MB bị lấp đầy: file tạm mở được, ghi được một phần rồi hết chỗ
	var kb := func() -> int: return doc(SV).length() / 1024
	if not _sh("mount", ["-t", "tmpfs", "-o", "size=1m", "tmpfs", _that("user://b43")]): ok(false, "không gắn được ổ đĩa thử"); return
	_to(); var a := doc(SV); var b := doc(SV + ".bak"); ok(kb.call() > 60 and a == b, "[hết chỗ] bản lưu thử %d KB" % kb.call()); _nhoi(24)
	Progress.s.rua.day = 10; Progress.reward({"gem": 100}); var r := Progress.commit(); ok(not r and doc(SV) == a and doc(SV + ".bak") == b, "[hết chỗ] file tạm ghi dở: chốt sáng trả false, bản chính và sao lưu nguyên từng chữ"); ok(khop(), "[hết chỗ] chốt sáng thất bại: không coi là đã ghi")
	r = Progress.buy_look(A); ok(not r and Progress.have("gem") == 150 and not Progress.s.own.has(A) and doc(SV) == a, "[hết chỗ] mua: không nhận món, không mất Ngọc"); dong(); mo(); ok(Progress.have("gem") == 50 and Progress.load_source == "main", "[hết chỗ] thoát, mở lại: về đúng sáng cũ")
	Progress.reward({"gem": 100}); Progress.s.rua.day = 10; Progress.commit(); DirAccess.remove_absolute("user://b43/lap"); r = Progress.buy_look(A); ok(r and tong(dd()) == 150 and int(dd().rua.day) == 10 and co_dia() and khop(), "[hết chỗ] có chỗ trở lại: mua được, ghi luôn mốc sáng còn nợ"); mo(); ok(Progress.have("gem") == 110 and Progress.s.own.has(A), "[hết chỗ] mở lại: đúng như vậy")
	_to(); b = doc(SV + ".bak"); _nhoi(kb.call() + 40); Progress.reward({"gem": 7}); r = Progress.commit(); ok(r and gem_dia() == 57 and doc(SV + ".bak") == b, "[hết chỗ] đủ chỗ cho bản mới nhưng thiếu cho sao lưu: bản mới ghi được, .bak cũ còn nguyên")
	_sh("umount", [_that("user://b43")])

func _goi() -> void:  # gói mua đang tắt trong Alpha: bật tạm. Tiền thật đã trả thì không được từ chối, phải ghi bù đúng một lần
	sang(10); var cu: bool = Data.shop.sell; Data.shop.sell = true; var q := {"id": "thu", "once": true, "give": {"gem": 50}}; var a := doc(SV); hong("tmp"); var r := Progress.buy_pack(q); ok(r and Progress.have("gem") == 60 and doc(SV) == a and khop(), "gói mua, ghi thất bại: người chơi vẫn có hàng, ảnh chụp chưa coi là đã ghi"); ok(tb.any(func(t: String) -> bool: return t.begins_with("Chưa ghi được")), "gói mua, ghi thất bại: có báo")
	het(); Progress.save(); ok(gem_dia() == 60 and dd().buys.count("thu") == 1, "hết lỗi: ghi bù gói đúng một lần"); mo(); ok(Progress.have("gem") == 60 and not Progress.buy_pack(q), "mở lại: còn gói, không nhận lần hai"); Data.shop.sell = cu

func _ngau_nhien() -> void:  # nhặt, mua, chốt sáng, đĩa hỏng, hết hỏng, thoát mở lại theo thứ tự bất kỳ
	var l: Array = Data.shop.looks.keys(); var rg := RandomNumberGenerator.new(); rg.seed = 11; var bad: Array = []; var lech := 0; var dem := {"mua": 0, "tu_choi": 0, "mo_lai": 0}
	for v in 60:
		sang(rg.randi_range(0, 200)); var tren_dia := tong(dd()); var cho := -1  # cho: tổng của mốc sáng còn treo
		for b in 30:
			var x := rg.randi_range(0, 9); var truoc := tong(Progress.s); var f := doc(SV)
			match x:
				0, 1: Progress.reward({"gem": rg.randi_range(1, 60)}); truoc = -1
				2, 3, 4, 5:
					var id: String = l[rg.randi() % l.size()]; var co_: bool = Progress.s.own.has(id); var r := Progress.buy_look(id); dem["mua" if r else "tu_choi"] += 1
					if tong(Progress.s) != truoc: bad.append("%d.%d mua làm tổng đổi %d>%d" % [v, b, truoc, tong(Progress.s)])
					if not r and (Progress.s.own.has(id) != co_ or doc(SV) != f): bad.append("%d.%d mua hụt mà vẫn đổi gì đó" % [v, b])
					if r and loi != "" and cho < 0 and int(dd().wallet.gem) >= Progress.look_cost(id): lech += 1; dem["ban_khi_hong"] = int(dem.get("ban_khi_hong", 0)) + 1
				6:
					if Progress.commit(): tren_dia = truoc; cho = -1
					else: cho = truoc
				7:
					if loi == "": hong(["tmp", "khoa"][rg.randi() % 2])
					else: het()
				8: Progress.save()
				9: dong(); mo(); dem.mo_lai += 1; truoc = -1
			if doc(SV) != f and cho >= 0: tren_dia = cho; cho = -1  # mốc treo đã được ghi bù
			if tong(dd()) != tren_dia: bad.append("%d.%d (%d) file có tổng %d, mốc sáng %d" % [v, b, x, tong(dd()), tren_dia]); break
			if x == 9: cho = -1
			if x == 9 and tong(Progress.s) != tren_dia: bad.append("%d.%d mở lại ra %d, mốc sáng %d" % [v, b, tong(Progress.s), tren_dia])
			if not khop(): lech += 1
		het()
	ok(bad.is_empty(), "60 ván × 30 bước ngẫu nhiên: không lúc nào có thêm hay mất Ngọc so với mốc sáng (%d lỗi) %s %s" % [bad.size(), dem, bad.slice(0, 4)])
	ok(lech == 0, "như trên: không lúc nào coi thứ chưa ghi là đã ghi, không bán món phải ghi ngay khi đĩa hỏng (%d lần)" % lech)

func _bao() -> String:  # dòng báo đang hiện trên màn đang mở
	var w: Node = m.open.get_node_or_null("warn") if m.open else null; return (w.get_child(0) as Label).text if w and (w as Control).is_visible_in_tree() else ""
func _nut_mua(id: String) -> Button:  # nút mua đang dùng được
	for b: Button in m.open.find_children("*", "Button", true, false):
		if b.name == "mua_" + id: return b
	return null
func _man_hinh() -> void:  # bấm nút mua thật trong màn hình lúc đĩa hỏng
	het(); _xoa(); Progress.store = SaveStore.new(SV); await land(2, 2); await shut(); Progress.s.wallet.gem = 300; Progress.s.own = {}; Progress.commit(); var skin: String = Data.shop.decor.skin[0]; var a := doc(SV)
	for q: Array in [["shop", A], ["hero", skin]]:
		het(); hong("tmp"); var g := Progress.have("gem"); a = doc(SV)
		if q[0] == "shop": m._first = "decor"
		m.show_screen(q[0]); await sec(0.3)
		if q[0] == "hero": (m.open as KitScreen)._info("skin", q[1]); await sec(0.2)
		var b := _nut_mua(q[1]); ok(b != null, "[màn %s] có nút mua" % q[0])
		if b == null: await shut(); continue
		b.pressed.emit(); await sec(0.2); ok(_bao().begins_with("Chưa ghi được") and Progress.have("gem") == g and not Progress.s.own.has(q[1]) and doc(SV) == a, "[màn %s] bấm mua khi ghi hỏng: báo ngay trên màn, không mất Ngọc, không có món (%s)" % [q[0], _bao()])
		het(); b = _nut_mua(q[1]); ok(b != null, "[màn %s] nút mua vẫn còn" % q[0])
		if b: b.pressed.emit(); await sec(0.2); ok(Progress.s.own.has(q[1]) and co_dia(q[1]) and Progress.have("gem") == g - Progress.look_cost(q[1]), "[màn %s] hết lỗi, bấm lại: mua được, trừ một lần" % q[0])
		await shut()
	hong("tmp"); m.show_screen("shop"); await sec(0.2); Progress.commit(); await sec(3.5); await shut(); var con: Array = m.hud._toasts.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text); ok(con.any(func(t: String) -> bool: return t.begins_with("Chưa ghi được")), "chốt sáng hỏng lúc màn khác đang che: đóng màn vẫn thấy lời báo %s" % [con]); het()

func _con(args: Array, qua: String = "") -> String:  # chạy một tiến trình game khác trên cùng thư mục lưu
	var o: Array = []; var l := ["--headless", "--fixed-fps", "60", "--path", _that("res://"), "res://tests/test_b43_ghi.tscn", "--"] + args
	if qua == "": OS.execute(OS.get_executable_path(), l, o, true)
	else: OS.execute(qua, ["-rm", OS.get_executable_path()] + l, o, true)
	return String(o[0]) if not o.is_empty() else ""
func _con_hong() -> void:  # chốt sáng rồi mua khi đĩa hỏng, xong chết ngay không kịp làm gì
	mo(); Progress.reward({"gem": 100}); Progress.commit(); Progress.buy_look(A); OS.kill(OS.get_process_id())
func _tien_trinh() -> void:
	for k: String in ["tmp", "khoa"]:
		sang(50); var a := doc(SV); hong(k); _con(["con_hong"]); var t := _con(["con_doc"]); ok("CON 50 0 main" in t and doc(SV) == a, "[%s] tiến trình khác chốt sáng, mua rồi chết: mở lại ở tiến trình mới còn đúng 50 Ngọc, chưa có món" % k); het()
		_con(["con_hong"]); t = _con(["con_doc"]); ok("CON 110 1 main" in t, "[%s] hết lỗi, làm lại y vậy: tiến trình mới thấy 110 Ngọc và món (%s)" % [k, "".join(Array(t.split("\n")).filter(func(q: String) -> bool: return q.begins_with("CON")))])

func _sao_luu_khi_doi_ten() -> void:  # đổi tên hỏng mà chép .bak vẫn được
	sang(50); Progress.reward({"gem": 7}); Progress.commit(); var a := doc(SV); hong("mount"); Progress.reward({"gem": 9}); for i in 3: Progress.commit()
	ok(doc(SV) == a and not _bak().is_empty() and int(_bak().wallet.gem) in [50, 57], "[mount] đổi tên hỏng ba lần: bản chính nguyên, .bak vẫn đọc được"); het(); ok(Progress.commit() and gem_dia() == 66 and int(_bak().wallet.gem) == 57, "[mount] ghi lại được, .bak là bản ngay trước")
	ghi(SV, HONG); mo(); ok(Progress.load_source == "backup" and Progress.have("gem") == 57, "[mount] bản chính hỏng: quay về .bak")
func _bak() -> Dictionary: var d: Variant = JSON.parse_string(doc(SV + ".bak")); return d if d is Dictionary else {}
func _doi_ten() -> void:  # cần namespace riêng để gắn file lên chính nó; máy không cho thì ghi rõ là bỏ qua
	if not _sh("unshare", ["-rm", "true"]): print("  BO QUA lỗi đổi tên bằng mount và ổ đĩa đầy: máy không cho tạo namespace"); return
	_xoa(); var t := _con(["trong"], "unshare")
	for q in t.split("\n"):
		if q.begins_with("  DAT") or q.begins_with("  HONG"): print(q)
		if q.begins_with("TRONG"): n += int(q.split(" ")[1]); fails += int(q.split(" ")[2])
	if not "TRONG" in t: ok(false, "phần chạy trong namespace không xong: " + t.right(300))
