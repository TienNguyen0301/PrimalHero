extends "res://tests/test_b43_thu.gd"
## Test F-4323A-04: bản lưu đã qua B4.3 (có khoá của B4.3 trong rua) mà mất mounts, tgear hay rua.tamed, hoặc tamed không tin được, là hỏng một phần.
## Còn .bak lành thì đọc .bak và không đè nó. Không còn bản nào lành thì khoá ghi, không vào chơi; chỉ mở khoá khi người chơi bấm phục hồi và đã cất xong bản gốc.
## Mọi ca đều đọc lại nội dung file thật trên đĩa.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b43/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://b43"); bat(false)
	_con_bak(); _ban_cu(); _moc_thuong(); _khong_bak(); _mo_khoa(); _ban_that(); _cat_hong(); await _man_bao(); await _chep_that()
	_xoa(); print("B43_KHOA: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func _goc(tv: Variant = 2) -> Dictionary:  # bản lành: đã bắt goat, lizard bằng dấu chân
	var g := lang(3, ["meo"], {"boar": 2, "icebear": 1, "goat": 1, "lizard": 1}, 2); g.wallet.gold = 640; g.rua.day = 29; g.rua.tamed = ["goat", "lizard"]; g.tgear = {}; g.rua.tame_v = tv; return g
func _sai() -> Array:  # [khoá, có giá trị hay thiếu hẳn, giá trị]; ^ là khoá ngoài rua
	return [["^mounts"], ["^tgear"], ["tamed"], ["^mounts", null], ["^mounts", ["boar"]], ["^tgear", null], ["^tgear", []], ["tamed", null], ["tamed", "goat"], ["tamed", {"goat": 1}],
		["tamed", ["goat", 5]], ["tamed", ["goat", null]], ["tamed", ["goat", "goat", "goat", "lizard"]], ["tamed", ["goat", "khong_co"]], ["tamed", ["goat", "boar"]], ["tamed", ["goat", "deer"]],
		["day"], ["day", null], ["day", []], ["day", 0], ["^wallet", {}], ["^wallet", {"gold": null}],
		["^wallet", {"gold": 777, "core": null}], ["^gear", {"hat": null}], ["^weapons", {"sling": "x"}], ["^mounts", {"goat": 1, "lizard": 1, "icebear": []}], ["^upgrades", {"dmg": null}]]
func _pha(g: Dictionary, q: Array) -> Dictionary:
	var h: Dictionary = JSON.parse_string(JSON.stringify(g)); h.wallet.gold = 777; h.rua.day = 30; var k := String(q[0]).trim_prefix("^"); var cho: Dictionary = h if String(q[0]).begins_with("^") else h.rua
	if q.size() == 1: cho.erase(k)
	else: cho[k] = q[1]
	return h
func _ten(q: Array) -> String: return "%s %s" % [String(q[0]).trim_prefix("^"), "thiếu" if q.size() == 1 else "là " + JSON.stringify(q[1])]

func _con_bak() -> void:
	for tv: int in [1, 2]:
		for q: Array in _sai():
			var tot := JSON.stringify(_goc(tv), "\t"); var hong := JSON.stringify(_pha(_goc(tv), q), "\t"); var ten := "tame_v %d, %s, .bak tốt" % [tv, _ten(q)]
			_xoa(); ghi(SV, hong); ghi(SV + ".bak", tot); mo()
			ok(Progress.load_source == "backup" and int(Progress.s.wallet.gold) == 640 and Progress.s.rua.tamed == ["goat", "lizard"] and Progress.s.mounts.has("icebear"), "%s: đọc bản sao lưu (nguồn %s)" % [ten, Progress.load_source])
			ok(doc(SV) == hong and doc(SV + ".bak") == tot, "%s: mới mở thì hai file còn nguyên" % ten)
			Progress.commit(); ok(doc(SV + ".bak") == tot and co(hong), "%s: lần ghi đầu không đè .bak tốt, bản hỏng được cất riêng" % ten)
			var d: Variant = JSON.parse_string(doc(SV)); ok(d is Dictionary and d.get("mounts") is Dictionary and d.mounts.has("icebear") and d.rua.get("tamed") == ["goat", "lizard"] and d.get("tgear") is Dictionary, "%s: file chính trên đĩa là bản đã khôi phục" % ten)
			mo(); ok(Progress.load_source == "main", "%s: lần mở sau đọc file chính" % ten)

func _ban_cu() -> void:  # bản trước B4.3 thiếu các khoá thêm sau thì vẫn lành, không rơi về .bak
	for bo: Array in [["mounts"], ["tgear"], ["mounts", "tgear"]]:
		var d := _goc(); for k: String in ["tame_v", "trail", "tamed", "today", "mount_pick"]: d.rua.erase(k)
		for k: String in bo: d.erase(k)
		d.wallet.gold = 777; var t := JSON.stringify(d, "\t"); _xoa(); ghi(SV, t); ghi(SV + ".bak", JSON.stringify(_goc(), "\t")); mo(); ok(Progress.load_source == "main" and int(Progress.s.wallet.gold) == 777, "bản trước B4.3 thiếu %s: vẫn lành (%s)" % [bo, Progress.load_source])
		Progress.commit(); ok(co(t) and int(JSON.parse_string(doc(SV)).rua.tame_v) == 2, "bản trước B4.3 thiếu %s: chuyển được, bản gốc còn nguyên" % [bo])
	var g := _goc(); g.rua.tamed = []; g.mounts = {}; dat(g); ok(Progress.load_source == "main", "làng mới chưa có thú nào: đàn trống, tamed trống vẫn là lành")
	var xau: Array = []
	for p: String in [DIR, LUU]:
		for f: String in DirAccess.get_files_at(p):
			if f.ends_with(".json") and not f.begins_with("du_kien") and SaveStore.new("")._state(p + f) != "ok": xau.append(f)
	ok(xau.is_empty(), "16 bản mẫu và 29 bản do code cũ ghi đều lành %s" % [xau])

func _moc_thuong() -> void:  # tamed sai làm lệch mốc 4, 8, 12 con: bắt thêm một con phải ra đúng số thật
	bat(true)
	for q: Array in [["tamed", ["goat", "goat", "goat", "lizard"]], ["tamed", ["goat", "lizard", "khong_co"]], ["tamed"], ["tamed", ["goat", "lizard", "boar"]]]:
		_xoa(); ghi(SV, JSON.stringify(_pha(_goc(), q))); ghi(SV + ".bak", JSON.stringify(_goc())); mo(); var c := Progress.have("core"); Progress.tame("leafbird"); ok(Progress.s.rua.tamed.size() == 3 and Progress.have("core") == c, "%s: bắt con thứ ba, không nhận nhầm Lõi mốc 4 (%s)" % [_ten(q), Progress.s.rua.tamed])
		Progress.tame("hyena"); ok(Progress.s.rua.tamed.size() == 4 and Progress.have("core") == c + 1, "%s: con thứ tư mới được 1 Lõi" % _ten(q)); Progress.commit(); mo(); ok(Progress.s.rua.tamed.size() == 4 and Progress.have("core") == c + 1, "%s: mở lại vẫn đúng 4 con, 1 Lõi" % _ten(q))
	bat(false)

func _khong_bak() -> void:  # khoá: không ghi bằng đường nào, không đụng file nào
	var viec := {"commit": func() -> void: Progress.commit(), "save": func() -> void: Progress.save(), "app xuống nền": func() -> void: Progress._notification(NOTIFICATION_APPLICATION_PAUSED), "đóng app": func() -> void: Progress._notification(NOTIFICATION_WM_CLOSE_REQUEST), "chơi mới": func() -> void: Progress.new_game(), "mua bằng Ngọc": func() -> void: Progress.settle({"gem": 1}, ["skin_x"])}
	for q: Array in _sai() + [["flags", null], ["build"], ["^wallet", "x"]]:
		for b: Array in [["không có .bak", ""], [".bak ghi dở", HONG], [".bak hỏng y như vậy", "h"]]:
			var hong := JSON.stringify(_pha(_goc(), q), "\t"); var hai: String = hong.replace("777", "640") if b[1] == "h" else b[1]; var ten := "%s, %s" % [_ten(q), b[0]]
			_xoa(); ghi(SV, hong); if hai != "": ghi(SV + ".bak", hai)
			mo(); ok(Progress.load_source == "partial" and Progress.store.locked, "%s: khoá ghi (nguồn %s)" % [ten, Progress.load_source])
			var so := DirAccess.get_files_at("user://b43").size(); var xau: Array = []
			for k: String in viec:
				(viec[k] as Callable).call(); if doc(SV) != hong or doc(SV + ".bak") != hai: xau.append(k); ghi(SV, hong); mo()
			ok(xau.is_empty() and DirAccess.get_files_at("user://b43").size() == so, "%s: không đường nào ghi được, không sinh file %s" % [ten, xau])
	_xoa(); var hong2 := JSON.stringify(_pha(_goc(), ["tamed"])); ghi(SV + ".bak", hong2); mo(); ok(Progress.load_source == "partial" and Progress.store.locked and not Progress.save() and not FileAccess.file_exists(SV), "mất hẳn file chính, .bak hỏng một phần: cũng khoá")
	var st := SaveStore.new(SV); ghi(SV, hong2); ok(not st.save(SaveStore.fresh()) and doc(SV) == hong2, "chưa nạp mà ghi thẳng cũng không đè được bản hỏng một phần")

func _mo_khoa() -> void:  # người chơi bấm phục hồi: cất hết bản gốc xong mới mở khoá
	if not Progress.store.has_method("salvage"): ok(false, "chưa có SaveStore.salvage"); return
	for hai: String in ["", HONG, "h"]:
		var hong := JSON.stringify(_pha(_goc(), ["tamed"]), "\t"); var b := hong.replace("777", "640") if hai == "h" else hai; _xoa(); ghi(SV, hong); if b != "": ghi(SV + ".bak", b)
		mo(); var r: bool = Progress.store.call("salvage"); ok(r and co(hong) and cat_giu() == (1 if b == "" else 2) and doc(SV) == hong, "phục hồi: cất đủ %d bản gốc trước, chưa ghi gì" % cat_giu())
		Progress.load_game(); ok(Progress.load_source == "partial" and not Progress.store.locked and int(Progress.s.wallet.gold) == 777 and Progress.s.mounts.has("icebear"), "phục hồi xong: chơi bằng phần còn đọc được"); ok(Progress.commit() and Progress.commit(), "phục hồi xong thì ghi được")
		mo(); ok(Progress.load_source == "main" and co(hong) and (b == "" or co(b)), "mở lại bình thường, các bản gốc vẫn còn nguyên từng chữ")
	_xoa(); ghi(SV, mot_ban(4)); mo(); ok(not Progress.store.call("salvage") and Progress.store.locked and doc(SV) == mot_ban(4), "bản của game mới hơn thì không phục hồi kiểu này được")

func _ban_that() -> void:  # còn bản lưu thật cất riêng từ thời mục chơi thử: bản chính hỏng một phần thì trả bản thật về, không khoá người chơi
	var that := "user://b43/that.json"; var tot := JSON.stringify(_goc(), "\t")
	for b: String in ["", HONG]:
		var hong := JSON.stringify(_pha(_goc(), ["tamed"]), "\t"); _xoa(); ghi(SV, hong); ghi(that, tot)
		if b != "": ghi(SV + ".bak", b)
		var st := SaveStore.new(SV); st.put_back(that); ok(doc(SV) == tot and not FileAccess.file_exists(that) and co(hong) and (b == "" or co(b)), "có bản thật cất riêng: trả về chỗ cũ, các bản hỏng cất đủ (.bak %s)" % ("không có" if b == "" else "hỏng"))
		mo(); ok(Progress.load_source == "main" and not Progress.store.locked and int(Progress.s.wallet.gold) == 640, "mở lên bằng bản thật, không khoá (%s)" % Progress.load_source)
	_xoa(); ghi(SV, mot_ban(4)); ghi(that, tot); SaveStore.new(SV).put_back(that); ok(doc(SV) == mot_ban(4) and FileAccess.file_exists(that), "bản chính của game mới hơn: không đụng tới"); DirAccess.remove_absolute(that)

func _cat_hong() -> void:  # không cất được bản gốc thì không mở khoá, không nói là đã cất
	if not Progress.store.has_method("salvage"): return
	var hong := JSON.stringify(_pha(_goc(), ["^mounts"]), "\t"); _xoa(); ghi(SV, hong); mo(); var kho: Variant = _kho_khong_cat(); kho.load_save(); ok(not kho.salvage() and kho.locked and not kho.save(SaveStore.fresh()) and doc(SV) == hong and cat_giu() == 0, "cất bản gốc thất bại: vẫn khoá, file gốc còn nguyên")
	_xoa(); ghi(SV, HONG); kho = _kho_khong_cat(); kho.load_save(); ok(not kho.save(SaveStore.fresh()) and not kho.kept() and doc(SV) == HONG, "file hỏng hẳn mà chưa cất được: chưa ghi, kho báo là chưa cất"); mo(); ok(not Progress.store.call("kept"), "file hỏng hẳn, mới mở: chưa cất thì chưa nói đã cất"); Progress.save(); ok(Progress.store.call("kept") and co(HONG), "ghi lần đầu xong: đã cất thật")
func _kho_khong_cat() -> Variant:  # chính save_store.gd, chỉ khác là _aside luôn hỏng
	var ma := FileAccess.get_file_as_string("res://scripts/save/save_store.gd"); var i := ma.find("func _aside("); i = ma.find("\n", i); var g := GDScript.new(); g.source_code = ma.insert(i, "\n\treturn false").replace("class_name SaveStore\n", ""); g.reload(); return g.new(SV)

func _boot() -> Node: Progress.mode = "classic"; var b: Node = load("res://scenes/boot/rua.tscn").instantiate(); add_child(b); await get_tree().process_frame; await get_tree().process_frame; return b
func _dep(b: Node) -> void:
	b.queue_free(); if WaitScreen.now: WaitScreen.now.queue_free(); WaitScreen.now = null
	Progress.mode = "rua"; await get_tree().process_frame
func _nut(b: Node, chu: String) -> Button:
	for x: Button in b.find_children("*", "Button", true, false): if chu in x.text and x.is_visible_in_tree() and not x.is_queued_for_deletion(): return x
	return null
func _chu(b: Node) -> String: return " ".join(b.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return not l.is_queued_for_deletion()).map(func(l: Label) -> String: return l.text))
func _man_bao() -> void:  # mở game thật: dừng ở màn báo, không vào làng, bấm hai lần mới phục hồi
	var that := "user://save_rua.json"
	if FileAccess.file_exists(that): ok(false, "đang có bản lưu thật: đặt XDG_DATA_HOME riêng"); return
	var hong := JSON.stringify(_pha(_goc(), ["tamed"]), "\t"); ghi(that, hong); var b := await _boot(); var t := _chu(b)
	ok(WaitScreen.now == null and doc(that) == hong and "hỏng" in t and not "đã cất" in t.to_lower(), "bản hỏng một phần: chỉ có màn báo, không nói đã cất (%s)" % t); var p := _nut(b, "Phục hồi"); ok(_nut(b, "Thử lại") != null and p != null, "có nút Thử lại và Phục hồi")
	if p:
		p.pressed.emit(); await get_tree().process_frame; ok(WaitScreen.now == null and doc(that) == hong and Array(DirAccess.get_files_at("user://")).filter(func(f: String) -> bool: return ".bad-" in f).is_empty(), "bấm Phục hồi lần đầu: mới hỏi lại, chưa làm gì")
		var c := _nut(b, "Cất bản gốc"); ok(c != null, "hỏi lại bằng nút nói rõ việc sẽ làm")
		if c: c.pressed.emit(); await get_tree().process_frame; await get_tree().process_frame; var l := Array(DirAccess.get_files_at("user://")).filter(func(f: String) -> bool: return f.begins_with("save_rua.json.bad-")); ok(l.size() == 1 and doc("user://" + l[0]) == hong and WaitScreen.now != null, "đồng ý: bản gốc đã nằm trong %s rồi mới vào làng" % [l])
	await _dep(b); for f: String in DirAccess.get_files_at("user://"): if f.begins_with("save_rua"): DirAccess.remove_absolute("user://" + f)
func _chep_that() -> void:  # chép bản lành trở lại rồi bấm Thử lại thì vào bình thường
	var that := "user://save_rua.json"; if FileAccess.file_exists(that): return
	ghi(that, JSON.stringify(_goc(), "\t")); var b := await _boot(); ok(WaitScreen.now != null and Progress.load_source == "main", "bản lành: vào làng như thường"); await _dep(b); for f: String in DirAccess.get_files_at("user://"): if f.begins_with("save_rua"): DirAccess.remove_absolute("user://" + f)
