extends "res://tests/test_b44_tmp.gd"
## QA B4.5: thử làm hỏng lại các bản sửa B4.4. Ma trận main/.bak/.tmp, mất điện giữa từng bước chép, vùng chạm ô nhiệm vụ ở chế độ cũ.
const KIEU := ["none", "ok", "bad", "hurt", "newer"]
var loi_qa: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b43/save_rua.json"; T = SV + ".tmp"; BAK = SV + ".bak"; DirAccess.make_dir_recursive_absolute("user://b43")
	_ma_tran(); _mat_dien(); _mat_dien_luc_ghi(); _don()
	await _vung_cham_cu()
	print("B44_QA_D: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func _noi_dung(kieu: String, slot: int) -> String:  # mỗi ô một ngày riêng để biết đang đọc file nào
	match kieu:
		"ok": return ban(11 + slot)
		"bad": return cut(ban(41 + slot))
		"hurt": return hurt(21 + slot)
		"newer":
			var d: Dictionary = JSON.parse_string(ban(31 + slot)); d.schema_version = 4; return JSON.stringify(d, "\t")
	return ""
func _dia() -> Dictionary:
	var r := {}
	for f in DirAccess.get_files_at("user://b43"): r[f] = doc("user://b43/" + f)
	return r
func _gom(ds: Array) -> bool: return ds.all(func(x: String) -> bool: return co(x))
func xet(dung: bool, ten: String) -> void:  # gộp: chỉ in ca hỏng
	if not dung: loi_qa.append(ten)

func _ma_tran() -> void:
	var so := 0
	for m: String in KIEU:
		for b: String in KIEU:
			for t: String in KIEU:
				var f := {}; var goc: Array = []
				for q: Array in [[SV, m, 0], [BAK, b, 1], [T, t, 2]]:
					if q[1] == "none": continue
					f[q[0]] = _noi_dung(q[1], q[2])
					if q[1] in ["bad", "hurt", "newer"] and (q[2] < 2 or q[1] == "newer") or q[2] == 2 and m != "ok": goc.append(f[q[0]])  # đúng lời hứa của save_store: bản lành thì xoay vòng bình thường
				may(f); var truoc := _dia(); mo(); so += 1
				var ten := "main=%s bak=%s tmp=%s" % [m, b, t]; var src: String = Progress.load_source
				var moi_hon := m == "newer" or m != "ok" and (b == "newer" or b != "ok" and t == "newer")
				var muon := "newer"; var ngay := -1
				if not moi_hon:
					if m == "ok": muon = "main"; ngay = 11
					elif b == "ok": muon = "backup"; ngay = 12
					elif t == "ok": muon = "backup"; ngay = 13
					elif "hurt" in [m, b, t]: muon = "partial"; ngay = 21 + [m, b, t].find("hurt")
					else: muon = "new" if m == "none" and b == "none" else "reset"; ngay = 1
				xet(src == muon and (ngay < 0 or day_() == ngay), "%s: nguồn %s ngày %d, muốn %s ngày %d" % [ten, src, day_(), muon, ngay])
				xet(_dia() == truoc, ten + ": mới mở đã đổi file")
				var khoa: bool = Progress.store.locked
				xet(khoa == (muon in ["newer", "partial"]), "%s: khoá=%s" % [ten, khoa])
				if khoa:
					xet(Progress.call("commit") != true and _dia() == truoc, ten + ": đang khoá mà vẫn ghi")
					if muon != "partial": continue
					xet(Progress.store.salvage(), ten + ": salvage hỏng"); Progress.load_game()
				var doc_ngay := day_()
				xet(Progress.call("commit") == true, ten + ": không ghi được")
				xet(_gom(goc), ten + ": mất bản gốc sau lần ghi đầu")
				Progress.call("commit"); xet(_gom(goc), ten + ": mất bản gốc sau lần ghi hai")
				mo(); xet(Progress.load_source == "main" and day_() == doc_ngay and Progress.store._state(SV) == "ok", "%s: mở lại nguồn %s ngày %d, muốn main ngày %d" % [ten, Progress.load_source, day_(), doc_ngay])
	ok(so == 125 and loi_qa.is_empty(), "ma trận %d tổ hợp main/.bak/.tmp: %d chỗ sai %s" % [so, loi_qa.size(), loi_qa.slice(0, 8)])

func _ban_cu(day: int, tame: String) -> String:  # bản trước B4.3 (tame = "") hoặc đàn chưa chuyển: có thêm bản phải cất, nhiều bước hơn
	var d: Dictionary = JSON.parse_string(ban(day))
	if tame == "": d.rua.erase("tame_v")
	else: d.rua.tame_v = 1
	return JSON.stringify(d, "\t")

func _mat_dien() -> void:  # tắt máy sau bước thứ k của _keep(), kèm file .part dở của bước k+1, rồi mở lại
	loi_qa = []; var so := 0; var g := ban(18)
	for q: Array in [["chỉ .tmp", {T: g}], ["chỉ .tmp bản cũ", {T: _ban_cu(18, "")}], ["chỉ .tmp đàn chưa chuyển", {T: _ban_cu(18, "1")}], ["main cụt + .tmp", {SV: cut(ban(9)), T: g}],
			["main cụt + bak cụt + .tmp cũ", {SV: cut(ban(9)), BAK: cut(ban(8)), T: _ban_cu(18, "")}], ["main hurt + bak hurt + .tmp", {SV: hurt(9), BAK: hurt(8), T: _ban_cu(18, "1")}]]:
		var f: Dictionary = q[1]; var goc: Array = f.values()
		may(f); var st := SaveStore.new(SV); st._look(); var buoc: int = st._hold.size()
		for k: int in buoc + 1:
			for part: String in ["không", "cụt", "đủ"]:
				if k == buoc and part != "không": continue
				may(f); st = SaveStore.new(SV); st._look()
				for i: int in k:
					var h: Array = st._hold[i]; xet(st._aside(h[0]) if h[1] == "" else SaveStore._copy(h[0], h[1]), "%s: bước %d không chạy" % [q[0], i])
				if part != "không":
					var h: Array = st._hold[k]; var dich: String = h[1] if h[1] != "" else str(h[0]) + ".bad-2026-12-30-000000"
					var t := doc(h[0]); ghi(dich + ".part", cut(t) if part == "cụt" else t)
				so += 1; var ten := "%s, xong %d/%d bước, .part %s" % [q[0], k, buoc, part]
				mo(); xet(not Progress.store.locked and day_() == 18, "%s: khoá %s ngày %d" % [ten, Progress.store.locked, day_()])
				xet(Progress.call("commit") == true and _gom(goc), ten + ": ghi hỏng hoặc mất bản gốc")
				mo(); xet(Progress.load_source == "main" and day_() == 18, "%s: mở lại nguồn %s ngày %d" % [ten, Progress.load_source, day_()])
	ok(so > 20 and loi_qa.is_empty(), "mất điện giữa các bước cất bản gốc, %d trạng thái: %d chỗ sai %s" % [so, loi_qa.size(), loi_qa.slice(0, 8)])

func _mat_dien_luc_ghi() -> void:  # trạng thái đĩa sau từng bước của save(): ghi .tmp, chép main sang .bak.part, đổi tên .bak, đổi tên .tmp
	loi_qa = []; var cu := ban(17); var moi := ban(18); var truoc := ban(16); var so := 0
	for q: Array in [["đang ghi .tmp", {SV: cu, BAK: truoc, T: cut(moi)}, 17], [".tmp xong", {SV: cu, BAK: truoc, T: moi}, 17], ["đang chép .bak", {SV: cu, BAK: truoc, T: moi, SV + ".bak.part": cut(cu)}, 17],
			["đổi .bak xong, chưa đổi .tmp", {SV: cu, BAK: cu, T: moi}, 17], ["xong", {SV: moi, BAK: cu}, 18]]:
		may(q[1]); mo(); so += 1; xet(Progress.load_source == "main" and day_() == q[2], "%s: nguồn %s ngày %d" % [q[0], Progress.load_source, day_()])
		xet(Progress.call("commit") == true, q[0] + ": không ghi được"); mo(); xet(Progress.load_source == "main" and day_() == q[2], "%s: mở lại sai" % q[0])
	ok(so == 5 and loi_qa.is_empty(), "mất điện giữa các bước ghi: %d chỗ sai %s" % [loi_qa.size(), loi_qa])

func _vung_cham_cu() -> void:  # chế độ cũ: đánh trùm thì ô nhiệm vụ và vùng chạm của nó cùng ẩn (test_b44_ui chỉ chạy HUD Lưng Rùa)
	Progress.mode = "classic"; Progress.store = SaveStore.new("user://b43/save.json"); Progress.load_game()
	var w: Node = load("res://scenes/world/main.tscn").instantiate(); add_child(w)
	for i in 10: await get_tree().process_frame
	var l := w.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is Hud)
	ok(l.size() == 1, "chế độ cũ: dựng được HUD (%d)" % l.size())
	if l.size() == 1:
		var h: Hud = l[0]; var c := h._qbox.get_global_rect().get_center(); ok(h._qzone.is_visible_in_tree() and h._on_button(c), "chưa có trùm: ô nhiệm vụ chạm được")
		var boss := Boss.new(); h._bossref = boss; h._q(); ok(not h._qbox.visible and not h._qzone.visible and not h._on_button(c), "đang đánh trùm: chạm chỗ ô nhiệm vụ không trúng nút nào (ô %s, vùng %s)" % [h._qbox.visible, h._qzone.visible])
		h._bossref = null; h._q(); ok(h._qzone.visible and h._on_button(c), "hết trùm: vùng chạm trở lại"); boss.free()
	w.queue_free(); Progress.mode = "rua"
