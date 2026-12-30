extends "res://tests/test_b41.gd"
## Test B4.3.2.0, phần bản lưu: hỏng hay khác phiên bản thì không bao giờ đè lên file gốc; 16 bản lưu mẫu không mất gì; khoá mới sai kiểu không gây lỗi.
## Chỉ gọi hàm có từ trước B4.3 (hoặc hỏi has_method) để chạy được cả trên code cũ.
const DIR := "res://tests/luu_mau/"
const HONG := "{\"schema_version\": 3, \"level\": 31, \"wallet\": {\"gold\": 90"  # ghi dở giữa chừng

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b43/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://b43")
	_mau(); _luu_truoc(); _hong_mot(); _hong_ca_hai(); _ban_moi_hon(); _khoa_sai(); _chuyen_thu(); _bao_thu(); _dia_day(); _chep_do(); _du_lieu_loi(); await _khoi_dong(); await _tra_lai(); _xoa()
	print("B43_SAVE: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func _xoa() -> void:
	for f in DirAccess.get_files_at("user://b43"): DirAccess.remove_absolute("user://b43/" + f)
func ghi(p_: String, t: String) -> void: var f := FileAccess.open(p_, FileAccess.WRITE); f.store_string(t); f.close()
func doc(p_: String) -> String: return FileAccess.get_file_as_string(p_) if FileAccess.file_exists(p_) else ""
func co(t: String) -> bool:  # nội dung này còn nằm nguyên trong một file nào đó
	return Array(DirAccess.get_files_at("user://b43")).any(func(f: String) -> bool: return doc("user://b43/" + f) == t)
func cat_giu() -> int: return Array(DirAccess.get_files_at("user://b43")).filter(func(f: String) -> bool: return ".bad-" in f).size()
func mau() -> Array: return Array(DirAccess.get_files_at(DIR)).filter(func(f: String) -> bool: return f.ends_with(".json"))
func mo() -> void: Progress.store = SaveStore.new(SV); Progress.load_game()
func mot_ban(ver: int = 3) -> String:
	var d := SaveStore.fresh(); d.schema_version = ver; d.level = 31; d.wallet.gold = 905; d.rua.day = 30; return JSON.stringify(d, "\t")

func _hut(cu: Variant, moi: Variant, at: String, bad: Array) -> void:  # mọi thứ bản cũ có thì bản mới phải còn, số không giảm
	if cu is Dictionary:
		for k: String in cu:
			if at + k in ["/schema_version", "/equipped"]: continue
			if not moi is Dictionary or not (moi as Dictionary).has(k): bad.append(at + k); continue
			_hut(cu[k], moi[k], at + k + "/", bad)
	elif cu is float or cu is int:
		if not (moi is float or moi is int) or float(moi) < float(cu) - 0.0001: bad.append("%s %s>%s" % [at, cu, moi])
	elif cu is Array:
		if not moi is Array or JSON.stringify((moi as Array).map(func(x: Variant) -> Variant: return float(x) if x is int else x)) != JSON.stringify(cu): bad.append(at)
	elif cu != moi: bad.append(at)

func _mau() -> void:
	var l := mau(); ok(l.size() == 16, "đủ 16 bản lưu mẫu (%d)" % l.size())
	for f: String in l:
		_xoa(); var goc := FileAccess.get_file_as_string(DIR + f); ghi(SV, goc); mo(); Progress.save(); var d: Dictionary = JSON.parse_string(doc(SV)); var bad: Array = []; _hut(JSON.parse_string(goc), d, "/", bad)
		ok(bad.is_empty() and Progress.load_source == "main" and int(d.schema_version) == 3, "%s: nạp, chuyển, ghi lại không mất gì %s" % [f, bad.slice(0, 5)])
		var lan1 := doc(SV); mo(); Progress.save(); ok(doc(SV) == lan1, "%s: nạp lần hai không đổi thêm" % f)
		ok(co(goc), "%s: bản gốc trước khi chuyển còn nguyên từng chữ" % f)

func _luu_truoc() -> void:
	_xoa(); var goc := mot_ban().replace("\"tame_v\": 2", "\"cu\": 1"); ghi(SV, goc); mo(); Progress.commit(); var pre_ := "user://b43/save_rua.pre_b43.json"
	ok(doc(pre_) == goc, "trước lần ghi đầu có chép save_rua.pre_b43.json"); Progress.s.wallet.gold = 1; Progress.commit(); mo(); Progress.commit(); ok(doc(pre_) == goc, "các lần ghi sau không đè bản chép đó")
	ghi(SV, goc.replace("905", "777")); mo(); Progress.commit(); ok(doc(pre_) == goc, "đã có bản chép thì không đè bằng bản khác")
	_xoa(); mo(); ok(Progress.load_source == "new", "máy mới: nguồn là new"); Progress.commit(); ok(not FileAccess.file_exists(pre_) and int(Progress.s.rua.get("tame_v", 0)) == 2, "làng mới tạo thì không cần chép, coi như đã chuyển")

func _hong_mot() -> void:
	_xoa(); var tot := mot_ban(); ghi(SV, HONG); ghi(SV + ".bak", tot); mo(); ok(Progress.load_source == "backup" and int(Progress.s.wallet.gold) == 905, "file chính hỏng: dùng bản sao lưu")
	for i in 3: Progress.s.wallet.gold = i; Progress.commit()
	ok(co(HONG) and cat_giu() == 1, "ghi ba lần: file hỏng vẫn được cất lại đúng một bản"); mo(); ok(Progress.load_source == "main" and int(Progress.s.wallet.gold) == 2, "lần mở sau đọc bản vừa ghi")
	_xoa(); ghi(SV, ""); ghi(SV + ".bak", tot); mo(); ok(Progress.load_source == "backup", "file rỗng cũng coi là hỏng")

func _hong_ca_hai() -> void:
	var h2 := HONG + "7"
	_xoa(); ghi(SV, HONG); ghi(SV + ".bak", h2); mo(); ok(Progress.load_source == "reset", "hỏng cả hai: bắt đầu làng mới"); ok(doc(SV) == HONG and doc(SV + ".bak") == h2, "mới mở, chưa ghi thì chưa đụng file nào")
	for i in 2: Progress.commit(); mo(); Progress.save()
	ok(co(HONG) and co(h2), "khởi động rồi lưu hai lần: cả hai file hỏng còn nguyên")
	ghi(SV, h2 + "8"); mo(); Progress.commit(); ok(co(HONG) and co(h2) and co(h2 + "8"), "hỏng lần nữa: cất thêm, không đè bản đã cất")
	_xoa(); ghi(SV, "[1, 2]"); mo(); Progress.commit(); ok(co("[1, 2]"), "file là JSON nhưng không phải bản lưu: cũng cất")

func _ban_moi_hon() -> void:
	var v4 := mot_ban(4); var bak := mot_ban().replace("905", "44"); _xoa(); ghi(SV, v4); ghi(SV + ".bak", bak); mo()
	ok(Progress.load_source == "newer", "bản lưu của phiên bản mới hơn: trạng thái newer (%s)" % Progress.load_source)
	var viec := {"commit": func() -> void: Progress.commit(), "save": func() -> void: Progress.save(), "claim_once": func() -> void: Progress.claim_once("thu_b43", {"gold": 5}), "settle": func() -> void: Progress.settle({"gem": 1}, ["skin_x"]),
		"buy_pack": func() -> void: Progress.buy_pack({"id": "thu", "give": {"gem": 5}}), "app xuống nền": func() -> void: Progress._notification(NOTIFICATION_APPLICATION_PAUSED), "đóng app": func() -> void: Progress._notification(NOTIFICATION_WM_CLOSE_REQUEST), "chơi mới": func() -> void: Progress.new_game()}
	for k: String in viec:
		(viec[k] as Callable).call(); ok(doc(SV) == v4 and doc(SV + ".bak") == bak, "newer: %s không ghi đè" % k)
		if doc(SV) != v4: ghi(SV, v4); ghi(SV + ".bak", bak); mo()
	_xoa(); ghi(SV, HONG); ghi(SV + ".bak", v4); mo(); Progress.commit(); ok(Progress.load_source == "newer" and doc(SV + ".bak") == v4 and doc(SV) == HONG, "file chính hỏng, sao lưu là bản mới hơn: cũng khoá")
	_xoa(); ghi(SV, bak); ghi(SV + ".bak", v4); mo(); for i in 2: Progress.commit()
	ok(Progress.load_source == "main" and co(v4), "file chính dùng được, sao lưu mới hơn: chơi tiếp, bản mới hơn được cất riêng")
	_xoa(); var st := SaveStore.new(SV); ghi(SV, v4); ok(not st.save(SaveStore.fresh()) and doc(SV) == v4, "chưa nạp mà ghi thẳng cũng không đè được bản mới hơn")

func _khoa_sai() -> void:
	var dung := {"tame_v": 1, "trail": "goat", "tamed": ["goat"], "today": {"day": 4, "kinds": {"safe": "D", "danger": "M"}, "mat": "wood", "slot": "hat"}, "mount_pick": true}
	var d := SaveStore.fresh(); d.rua.merge(dung, true); var o := SaveStore.validate(JSON.parse_string(JSON.stringify(d)))
	ok(o.rua.trail == "goat" and o.rua.tamed == ["goat"] and o.rua.mount_pick == true and o.rua.today.get("mat", "") == "wood" and o.rua.today.day is int, "khoá mới đúng kiểu thì giữ nguyên")
	for sai: Variant in [null, 7, -3.5, "abc", "", [], [1, null, {"a": 1}], {}, {"x": []}, true]:
		d = SaveStore.fresh(); for k: String in dung: d.rua[k] = sai
		o = SaveStore.validate(JSON.parse_string(JSON.stringify(d))); var r: Dictionary = o.get("rua", {})
		ok(r.get("tame_v") is int and r.get("trail") is String and (r.trail == "" or Data.mounts.items.has(r.trail)) and r.get("tamed") is Array and (r.tamed as Array).all(func(x: Variant) -> bool: return x is String and Data.mounts.items.has(x)) and r.get("today") is Dictionary and r.get("mount_pick") is bool, "khoá mới là %s: về mặc định, không lỗi" % JSON.stringify(sai))

func _chuyen_thu() -> void:  # bản lưu cũ chưa có tame_v
	var d := SaveStore.fresh(); d.rua.erase("tame_v"); d.rua.build["pen"] = {"lv": 3, "paid": {}, "broken": true}; d.rua.flags = {"won": true, "meo": true}; d.mounts = {"boar": 4, "deer": 2}; d.mount = "boar"
	var o := SaveStore.validate(JSON.parse_string(JSON.stringify(d))); var co_: Array = o.mounts.keys(); co_.sort()
	ok(co_ == ["axolotl", "boar", "deer", "goat", "hyena", "icebear", "leafbird", "lizard"] and int(o.mounts.boar) == 4 and int(o.mounts.deer) == 2, "chuyển thú: đủ con theo chuồng 3 và cờ, giữ cấp, giữ cả con đang có mà chưa đủ điều kiện %s" % [co_])
	ok(o.rua.get("tamed") == [] and int(o.rua.get("tame_v", 0)) == 2, "con có từ bản cũ không tính là bắt bằng dấu chân")
	o.mounts.erase("goat"); o = SaveStore.validate(JSON.parse_string(JSON.stringify(o))); ok(not o.mounts.has("goat"), "chuyển đúng một lần")

func _khoi_dong() -> void:  # mở game thật: bản mới hơn thì dừng ở màn báo, không vào làng
	var that := "user://save_rua.json"; var v4 := mot_ban(4)
	if FileAccess.file_exists(that): ok(false, "đang có bản lưu thật ở %s: chạy qua tools/ph_test.sh hoặc đặt XDG_DATA_HOME riêng" % OS.get_user_data_dir()); return
	ghi(that, v4); Progress.mode = "classic"; var b: Node = load("res://scenes/boot/rua.tscn").instantiate(); add_child(b); await get_tree().process_frame; await get_tree().process_frame
	var chu := b.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text)
	ok(WaitScreen.now == null and doc(that) == v4 and not chu.is_empty() and "mới hơn" in " ".join(chu), "mở game với bản lưu mới hơn: chỉ có màn báo %s" % [chu])
	b.queue_free(); if WaitScreen.now: WaitScreen.now.queue_free(); WaitScreen.now = null
	for e: String in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(that + e)
	Progress.mode = "rua"

func _bao_thu() -> void:  # hạ trùm xong tắt game rồi mới lên bản mới: vẫn được báo và đối xử với thú mới đúng như bản cũ
	var d := SaveStore.fresh(); d.rua.erase("tame_v"); d.rua.day = 30; d.rua.build["pen"] = {"lv": 1, "paid": {}, "broken": false}; d.rua.flags = {"won": true, "heart": true, "bup": true, "ch2": true, "veo": true}; d.rua["ch2"] = 6; d.mounts = {"boar": 4}; d.mount = "boar"; _xoa(); ghi(SV, JSON.stringify(d)); mo()
	var the: Array = []
	var nghe := func(_i: String, t: String, _x: String, _c: Color) -> void: the.append(t)
	Progress.loot.connect(nghe); var n0 := int(Progress.s.news); Progress.new_mounts()
	ok(the.size() == 1 and "Cáo Than" in String(the[0]) and int(Progress.s.news) == n0 + 1, "chuyển bản lưu: con vừa đủ điều kiện vẫn được báo đúng một lần %s" % [the]); ok(Progress.mount_id() == "emberfox" and int(Progress.s.mounts.boar) == 4, "luật tự cưỡi vẫn chạy cho con mới (%s)" % Progress.mount_id())
	the.clear(); Progress.new_mounts(); Progress.commit(); mo(); Progress.new_mounts(); ok(the.is_empty(), "mở lại không báo lần hai"); Progress.loot.disconnect(nghe)

func _day(p_: String) -> void: OS.execute("ln", ["-sfn", "/dev/full", ProjectSettings.globalize_path(p_)])  # Godot từ chối mở file kiểu này nên đây là lỗi KHÔNG MỞ ĐƯỢC; đĩa đầy thật thử ở test_b43_ghi
func _dia_day() -> void:
	_xoa(); var goc := mot_ban(); ghi(SV, goc); mo(); Progress.commit(); Progress.s.wallet.gold = 500; Progress.commit(); var a := doc(SV); var b := doc(SV + ".bak"); _day(SV + ".tmp"); Progress.s.wallet.gold = 7; var duoc := Progress.commit()
	ok(not duoc and doc(SV) == a and doc(SV + ".bak") == b and a != "", "không mở được file tạm: báo không ghi được, bản chính và sao lưu còn nguyên (trả %s, bản chính %d chữ)" % [duoc, doc(SV).length()])
	DirAccess.remove_absolute(SV + ".tmp"); duoc = Progress.commit(); mo(); ok(duoc and Progress.load_source == "main" and int(Progress.s.wallet.gold) == 7, "hết lỗi thì ghi được")

func _chep_do() -> void:  # tắt máy giữa lúc chép bản dự phòng
	_xoa(); var goc := mot_ban().replace("\"tame_v\": 2", "\"cu\": 1"); var pre_ := "user://b43/save_rua.pre_b43.json"; ghi(SV, goc); mo(); _day(pre_ + ".part"); ok(not Progress.commit() and doc(SV) == goc and not FileAccess.file_exists(pre_), "chưa chép xong bản dự phòng thì không ghi, không để lại bản cụt mang tên thật")
	DirAccess.remove_absolute(pre_ + ".part"); mo(); ok(Progress.commit() and doc(pre_) == goc, "lần sau chép lại đủ từng chữ")
	_xoa(); for i in 3: ghi(SV, HONG); mo(); Progress.commit()
	ok(cat_giu() == 1, "cùng một file hỏng gặp nhiều lần thì chỉ cất một bản (%d)" % cat_giu())

func _du_lieu_loi() -> void:  # file dữ liệu của game hỏng: không được đụng bản lưu
	_xoa(); var goc := mot_ban(); ghi(SV, goc); mo(); Data.error = "thử"; Progress.commit(); Progress.save(); Progress._notification(NOTIFICATION_APPLICATION_PAUSED); ok(doc(SV) == goc, "dữ liệu game lỗi thì không ghi bản lưu"); Data.error = ""

func _tra_lai() -> void:  # bản lưu thật từng được cất lúc còn mục chơi thử
	var that := "user://save_rua.json"; var cat := "user://save_rua_that.json"
	if FileAccess.file_exists(that) or FileAccess.file_exists(cat): return
	for ca: Array in [["mới hơn", mot_ban(4)], ["hỏng", HONG], ["đang chơi", mot_ban().replace("905", "44")]]:
		var kia := mot_ban(); ghi(that, ca[1]); ghi(cat, kia); Progress.mode = "classic"; var b: Node = load("res://scenes/boot/rua.tscn").instantiate(); add_child(b); await get_tree().process_frame; b.queue_free(); if WaitScreen.now: WaitScreen.now.queue_free(); WaitScreen.now = null
		var l: Array = Array(DirAccess.get_files_at("user://")).filter(func(f: String) -> bool: return f.begins_with("save_rua")); ok(l.any(func(f: String) -> bool: return doc("user://" + f) == ca[1]) and l.any(func(f: String) -> bool: return doc("user://" + f) == kia), "trả lại bản cất khi bản hiện có là %s: cả hai còn nguyên %s" % [ca[0], l]); ok(ca[0] != "mới hơn" or doc(that) == ca[1], "không đè bản %s" % ca[0])
		for f: String in l: DirAccess.remove_absolute("user://" + f)
	Progress.mode = "rua"
