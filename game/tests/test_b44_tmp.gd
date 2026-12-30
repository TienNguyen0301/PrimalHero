extends "res://tests/test_b43_save.gd"
## B4.4: chỉ còn <bản lưu>.tmp lành (tắt máy giữa chừng) thì không được coi là máy mới rồi đè mất. Đọc file thật trên đĩa và md5.
## Chỉ gọi hàm có từ .1 để chạy được trên code gốc. Tham số "ghi <thư mục>" / "doc <thư mục>": kiểm quay lui, code cũ mở bản đã phục hồi.
var T: String = ""
var BAK: String = ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b43/save_rua.json"; T = SV + ".tmp"; BAK = SV + ".bak"; DirAccess.make_dir_recursive_absolute("user://b43")
	var ar := OS.get_cmdline_user_args()
	if ar.size() > 1:
		if ar[0] == "ghi": _ghi_lui(ar[1])
		else: _doc_lui(ar[1])
	else:
		_chi_tmp(); _tmp_thay_ban_hong(); _tmp_cut(); _tmp_hurt(); _tmp_moi_hon(); _ban_lanh_thang(); _tat_giua_chung(); _loi_ghi(); _duong_ghi_khac(); _don()
	print("B44_TMP: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func ban(day: int, gold: int = 905) -> String:
	var d := SaveStore.fresh(); d.level = 31; d.wallet.gold = gold; d.rua.day = day; return JSON.stringify(d, "\t")
func hurt(day: int) -> String:  # đọc được nhưng mất Vỏ Sò trong ví
	var d: Dictionary = JSON.parse_string(ban(day)); d.wallet.erase("gold"); return JSON.stringify(d, "\t")
func newer() -> String:
	var d: Dictionary = JSON.parse_string(ban(40)); d.schema_version = 4; return JSON.stringify(d, "\t")
func cut(t: String) -> String: return t.left(t.length() / 2)
func _that(p_: String) -> String: return ProjectSettings.globalize_path(p_)
func _sh(c: String, a: Array) -> void: OS.execute(c, a)
func _don() -> void:
	_sh("chmod", ["-R", "u+w", _that("user://b43")])
	for f in DirAccess.get_files_at("user://b43"): DirAccess.remove_absolute("user://b43/" + f)
	for f in DirAccess.get_directories_at("user://b43"): DirAccess.remove_absolute("user://b43/" + f)
func may(files: Dictionary) -> void:
	_don()
	for p_: String in files: ghi(p_, files[p_])
func day_() -> int: return int(Progress.s.rua.day)
func dia_day(p_: String = "") -> int:
	var d: Variant = JSON.parse_string(doc(SV if p_ == "" else p_)); return int(d.rua.day) if d is Dictionary else -1
func lai_main(day: int, t: String) -> void:  # sau phục hồi: chốt sáng được, mở lại là bản chính lành
	var r: Variant = Progress.call("commit"); mo(); ok(r and Progress.load_source == "main" and day_() == day and Progress.store._state(SV) == "ok", "%s: chốt rồi mở lại là bản chính lành, ngày %d (chốt %s, nguồn %s, ngày %d)" % [t, day, r, Progress.load_source, day_()])

func _chi_tmp() -> void:
	var g := ban(18); var md: String
	may({T: g}); md = FileAccess.get_md5(T); mo()
	ok(day_() == 18 and Progress.load_source != "new" and not Progress.store.locked, "chỉ .tmp lành: đọc ra ngày 18, không báo máy mới (nguồn %s, ngày %d)" % [Progress.load_source, day_()])
	ok(FileAccess.get_md5(T) == md and DirAccess.get_files_at("user://b43").size() == 1, "chỉ .tmp lành: mới mở thì chưa đụng file nào")
	Progress.commit(); ok(co(g) and cat_giu() >= 1, "chỉ .tmp lành: bản gốc .tmp được cất riêng trước khi ghi"); ok(dia_day() == 18, "chỉ .tmp lành: file chính giữ ngày 18 (%d)" % dia_day())
	mo(); lai_main(18, "chỉ .tmp lành")
	may({T: g}); var st := SaveStore.new(SV); st.save(SaveStore.fresh()); ok(co(g), "chỉ .tmp lành, ghi thẳng không nạp trước: bản .tmp vẫn còn")

func _tmp_thay_ban_hong() -> void:
	var g := ban(18)
	for q: Array in [["main cụt", {SV: cut(ban(9))}], ["main cụt + bak hurt", {SV: cut(ban(9)), BAK: hurt(8)}], ["chỉ bak hurt", {BAK: hurt(8)}], ["main hurt", {SV: hurt(9)}], ["main cụt + bak cụt", {SV: cut(ban(9)), BAK: cut(ban(8))}]]:
		var f: Dictionary = q[1]; var goc := f.values(); f[T] = g; may(f); mo()
		ok(day_() == 18 and not Progress.store.locked, ".tmp lành + %s: dùng .tmp, ngày %d (nguồn %s, khoá %s)" % [q[0], day_(), Progress.load_source, Progress.store.locked])
		Progress.commit(); ok(co(g) and goc.all(func(x: String) -> bool: return co(x)), ".tmp lành + %s: mọi bản gốc còn nguyên từng chữ" % q[0])
		mo(); lai_main(18, ".tmp lành + " + q[0])

func _tmp_cut() -> void:
	for q: Array in [["cụt", cut(ban(18))], ["rỗng", ""]]:
		may({T: q[1]}); mo(); ok(Progress.load_source == "new" and not Progress.store.locked and day_() == 1, "chỉ .tmp %s: cho chơi mới, không khoá (nguồn %s)" % [q[0], Progress.load_source])
		var r: Variant = Progress.call("commit"); ok(r and co(q[1]) and cat_giu() == 1, "chỉ .tmp %s: cất riêng rồi mới ghi làng mới (%s, cất %d)" % [q[0], r, cat_giu()])
		mo(); ok(Progress.load_source == "main", "chỉ .tmp %s: mở lại là bản chính" % q[0])

func _tmp_hurt() -> void:
	var h := hurt(18); may({T: h}); var md := FileAccess.get_md5(T); mo()
	ok(Progress.load_source == "partial" and Progress.store.locked and day_() == 18, "chỉ .tmp hỏng một phần: hỏi người chơi (nguồn %s, khoá %s)" % [Progress.load_source, Progress.store.locked])
	ok(Progress.call("commit") != true and FileAccess.get_md5(T) == md and DirAccess.get_files_at("user://b43").size() == 1, "chỉ .tmp hỏng một phần: chưa chọn thì không ghi gì")
	var r: Variant = Progress.store.call("salvage"); Progress.load_game(); ok(r and day_() == 18 and co(h), "chỉ .tmp hỏng một phần: phục hồi được sau khi cất bản gốc")
	Progress.commit(); mo(); ok(Progress.load_source == "main" and day_() == 18 and Progress.store._state(SV) == "ok" and co(h), "chỉ .tmp hỏng một phần: ghi xong là bản chính lành")
	may({SV: cut(ban(9)), T: h}); mo(); ok(Progress.load_source == "partial" and Progress.store.locked and day_() == 18, "main cụt + .tmp hỏng một phần: hỏi phục hồi từ .tmp (nguồn %s)" % Progress.load_source)
	may({SV: hurt(9), T: h}); mo(); ok(Progress.load_source == "partial" and day_() == 9, "main hurt + .tmp hurt: giữ thứ tự cũ, lấy từ main")

func _tmp_moi_hon() -> void:
	var v4 := newer()
	for q: Array in [["chỉ .tmp", {}], ["main cụt + .tmp", {SV: cut(ban(9))}], ["bak hurt + .tmp", {BAK: hurt(9)}]]:
		var f: Dictionary = q[1]; f[T] = v4; may(f); var md := FileAccess.get_md5(T); mo(); var r: Variant = Progress.call("commit")
		ok(Progress.load_source == "newer" and Progress.store.locked and r != true and FileAccess.get_md5(T) == md and DirAccess.get_files_at("user://b43").size() == f.size(), "%s của bản mới hơn: khoá, không đụng gì (nguồn %s)" % [q[0], Progress.load_source])
	for q: Array in [["bak lành", {}], ["main cụt + bak lành", {SV: cut(ban(8))}]]:  # bản đã chốt còn lành thì file tạm không được khoá người chơi
		var f: Dictionary = q[1]; f[BAK] = ban(9); f[T] = v4; may(f); mo(); ok(Progress.load_source == "backup" and day_() == 9 and not Progress.store.locked, "%s + .tmp mới hơn: chơi từ bak (nguồn %s)" % [q[0], Progress.load_source]); Progress.commit(); ok(co(v4), "%s + .tmp mới hơn: .tmp được cất riêng" % q[0]); lai_main(9, q[0] + " + .tmp mới hơn")
	may({SV: ban(9), T: v4}); mo(); ok(Progress.load_source == "main" and day_() == 9, "main lành + .tmp mới hơn: chơi main"); Progress.commit(); ok(co(v4), "main lành + .tmp mới hơn: .tmp được cất riêng trước khi bị ghi đè")

func _ban_lanh_thang() -> void:
	for q: Array in [["cũ hơn", 3], ["mới hơn", 30]]:
		may({SV: ban(9), T: ban(q[1])}); mo(); ok(Progress.load_source == "main" and day_() == 9, ".tmp %s + main lành: main thắng" % q[0]); lai_main(9, ".tmp %s + main lành" % q[0])
		may({BAK: ban(9), T: ban(q[1])}); mo(); ok(Progress.load_source == "backup" and day_() == 9, ".tmp %s + chỉ bak lành: bak thắng (ngày %d)" % [q[0], day_()]); Progress.commit(); ok(co(ban(q[1])), ".tmp %s + chỉ bak lành: .tmp vẫn được cất riêng" % q[0])

func _tat_giua_chung() -> void:  # tắt máy sau từng bước của lần ghi đầu, rồi mở lại
	var g := ban(18); var bad := T + ".bad-2026-12-30-010203"
	may({T: g, bad: g}); mo(); ok(day_() == 18, "tắt sau khi cất: vẫn ngày 18"); lai_main(18, "tắt sau khi cất"); ok(cat_giu() == 1, "tắt sau khi cất: không cất lặp bản y hệt (%d)" % cat_giu())
	may({T: g, bad: g, SV + ".part": cut(g)}); mo(); ok(day_() == 18, "tắt lúc đang chép sang file chính: vẫn ngày 18"); lai_main(18, "tắt lúc đang chép")
	may({SV: g, T: cut(ban(19)), bad: g}); mo(); ok(Progress.load_source == "main" and day_() == 18, "tắt lúc đang ghi .tmp mới: file chính đã giữ ngày 18"); lai_main(18, "tắt lúc đang ghi .tmp mới")
	may({SV: cut(ban(9)), BAK: cut(ban(8)), T: g}); mo(); Progress.commit(); var dau := cat_giu()
	for i in 6: mo(); Progress.commit()
	ok(dau == 3 and cat_giu() == dau, "mở và ghi thêm sáu lần: số bản cất riêng không tăng (%d, %d)" % [dau, cat_giu()])

func _loi_ghi() -> void:
	var g := ban(18)
	may({T: g}); var md := FileAccess.get_md5(T); mo(); _sh("chmod", ["555", _that("user://b43")])
	var r: Variant = Progress.call("commit"); ok(r != true and FileAccess.get_md5(T) == md and not FileAccess.file_exists(SV), "không cất được (thư mục khoá): không ghi, .tmp nguyên")
	_sh("chmod", ["755", _that("user://b43")]); mo(); ok(day_() == 18, "không cất được: mở lại vẫn ngày 18"); lai_main(18, "hết lỗi thư mục")
	may({T: g}); md = FileAccess.get_md5(T); DirAccess.make_dir_absolute(SV + ".part"); mo(); r = Progress.call("commit")
	ok(r != true and FileAccess.get_md5(T) == md and not FileAccess.file_exists(SV), "cất được nhưng chưa đưa được .tmp sang file chính: không ghi, .tmp nguyên"); mo(); ok(day_() == 18, "chưa đưa được: mở lại vẫn ngày 18")
	DirAccess.remove_absolute(SV + ".part"); lai_main(18, "hết lỗi chép")
	may({T: g}); mo(); _sh("chmod", ["444", _that(T)]); Progress.s.rua.day = 19; r = Progress.call("commit")
	ok(r != true and dia_day() == 18, "ghi file tạm mới bị lỗi: file chính đã giữ ngày 18 (%d)" % dia_day())
	_sh("chmod", ["644", _that(T)]); DirAccess.remove_absolute(T); mo(); ok(Progress.load_source == "main" and day_() == 18, "lỗi ghi rồi .tmp bị xoá: vẫn còn ngày 18 (nguồn %s, ngày %d)" % [Progress.load_source, day_()])

func _duong_ghi_khac() -> void:
	var g: Dictionary = JSON.parse_string(ban(18)); g.wallet.gem = 100; var t := JSON.stringify(g, "\t")
	may({T: t}); mo(); var r: Variant = Progress.call("buy_look", "sad_red"); ok(r and dia_day() == 18 and JSON.parse_string(doc(SV)).own.has("sad_red") and co(t), "mua bằng Ngọc ngay sau phục hồi: file giữ ngày 18 và món")
	may({T: ban(18), SV + ".that": ban(25)}); var st := SaveStore.new(SV); st.put_back(SV + ".that"); ok(dia_day() == 25 and co(ban(18)), "put_back khi chỉ có .tmp: trả bản thật, .tmp vẫn còn một bản")
	Progress.mode = "classic"; var c := SaveStore.fresh(); c.level = 12; var ct := JSON.stringify(c, "\t"); var cp := "user://b43/save.json"
	may({cp + ".tmp": ct}); st = SaveStore.new(cp); var d := st.load_save(); ok(int(d.data.level) == 12 and d.source != "new", "chế độ cũ: chỉ .tmp lành cũng đọc lại được (%s)" % d.source)
	st.save(d.data); ok(SaveStore.new(cp).load_save().source == "main" and co(ct), "chế độ cũ: ghi xong là bản chính, bản gốc còn")
	Progress.mode = "rua"

func _ghi_lui(out: String) -> void:  # code mới: ba kiểu phục hồi, ghi ra thư mục cho code cũ mở
	var k := {"chi_tmp": {T: ban(18)}, "tmp_main_cut": {SV: cut(ban(9)), T: ban(18)}, "tmp_hurt": {T: hurt(18)}}
	for f: String in k:
		may(k[f]); mo(); if Progress.store.locked: Progress.store.salvage(); Progress.load_game()
		ok(Progress.call("commit") == true and dia_day() == 18, "%s: phục hồi rồi ghi" % f); ghi(out + "/" + f + ".json", doc(SV))
func _doc_lui(out: String) -> void:
	for f: String in ["chi_tmp", "tmp_main_cut", "tmp_hurt"]:
		may({SV: doc(out + "/" + f + ".json")}); mo(); ok(Progress.load_source == "main" and day_() == 18 and Progress.store._state(SV) == "ok", "%s: code cũ mở được, ngày %d, nguồn %s" % [f, day_(), Progress.load_source])
		Progress.call("commit"); mo(); ok(Progress.load_source == "main" and day_() == 18, "%s: code cũ ghi lại được" % f)
	_don()
