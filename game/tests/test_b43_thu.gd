extends "res://tests/test_b43_save.gd"
## Test B4.3.2.3-A: chuyển bản lưu tame_v 1 → 2 và nền thuần hoá thú. Số ca theo B432_IMPLEMENTATION_REPORT.md mục 7.
## tests/luu_thu/ là 29 bản lưu do CHÍNH code 775b8bc ghi, đi đúng luồng game; du_kien_*.json là đàn người chơi thấy lúc tắt app.
## Công tắc dấu chân chỉ bật trong bộ nhớ của test. Tham số: ca17 (chỉ ca 1 và ca 7, chạy được trên code cũ), cong_a (chỉ F-4323A-02 và 03); để trống là chạy hết.
const LUU := "res://tests/luu_thu/"
const TRAIL14 := ["ankylo", "antelope", "axolotl", "deer", "goat", "hyena", "jaguar", "leafbird", "lizard", "peacock", "phoenix", "skullbird", "tricera", "zebra"]
const STORY7 := ["boar", "emberfox", "icebear", "lavabuffalo", "mammoth", "nghe", "rhino"]
const PRE2 := "user://b43/save_rua.pre_tame2.json"
var the: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b43/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://b43"); Progress.loot.connect(func(_i: String, t: String, _x: String, _c: Color) -> void: if "hú cưỡi" in t: the.append(t))
	var k: String = (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]; ok(Data.poi.on.values().all(func(q: Variant) -> bool: return q == false), "poi.json: mọi công tắc, kể cả trail, đang tắt"); bat(false)
	if k != "cong_a": _ca17()
	if k == "cong_a": _bak_tot(); _thieu_khoa()
	elif k != "ca17": _bang_dong_bang(); _phan_loai(); _chuong_moi(); _ca23(); _ca4(); _ca5(); _ca6(); _ca8(); _khong_thuong(); _cap_chung(); _chon_tay(); _sao_luu(); _sao_luu_hong(); _ghi_hong(); _khoa_xau(); _herd_xau(); _bak_tot(); _thieu_khoa(); _duong_ghi(); await _song()
	bat(false); _xoa(); print("B43_THU: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func bat(on: bool) -> void: Data.poi.on.trail = on
func dan() -> Array: var l: Array = Progress.s.mounts.keys(); l.sort(); return l
func thay() -> Array: return Tribe.mounts()
func thieu(a: Array, b: Array) -> Array: return a.filter(func(q: Variant) -> bool: return not q in b)
func du_kien() -> Dictionary:
	var o := {}
	for v in [1, 2, 3, 4]: o.merge(JSON.parse_string(FileAccess.get_file_as_string("%sdu_kien_%d.json" % [LUU, v])))
	return o
func nap(ten: String) -> String: _xoa(); var t := FileAccess.get_file_as_string(LUU + ten + ".json"); ghi(SV, t); mo(); return t
func lang(pen: int, fl: Array = [], mounts: Dictionary = {}, tv: int = 2) -> Dictionary:  # bản lưu dựng sẵn
	var d := SaveStore.fresh(); d.rua.tame_v = tv; d.rua.day = 30; d.rua.build = {"bench": {"lv": 3, "paid": {}, "broken": false}, "pen": {"lv": pen, "paid": {}, "broken": false}}; for f: String in fl + ["won", "heart", "bup", "ch2"]: d.rua.flags[f] = true
	d.rua["ch2"] = 6  # game ghi cờ vùng và ngày vào vùng cùng lúc
	d.mounts = mounts; return d
func dat(d: Dictionary) -> void: _xoa(); ghi(SV, JSON.stringify(d, "\t")); mo()
func bao() -> Array: the.clear(); var a := int(Progress.s.news); Progress.new_mounts(); return [int(Progress.s.news) - a, the.size()]
func vi_() -> String: return JSON.stringify([Progress.s.wallet, Progress.s.rua.tamed, Progress.s.weapons, Progress.s.gear, Progress.s.tgear, Progress.s.claimed, Progress.s.own, Progress.s.xp, Progress.s.level])

func _ca17() -> void:  # tắt app ngay sau khi hạ trùm (1) hoặc giữa lúc chuồng vừa đủ đồ (7), rồi mở bằng bản có bật dấu chân
	var dk := du_kien(); ok(dk.size() == 29, "đủ 29 bản lưu do code cũ ghi (%d)" % dk.size())
	for ten: String in dk:
		bat(true); nap(ten); var co_ := thay(); var mat := thieu(dk[ten], co_); ok(Progress.load_source == "main" and mat.is_empty(), "ca %s: trước %d con, mở lại %d, mất %s" % [ten.substr(2), dk[ten].size(), co_.size(), mat])
		var them := thieu(co_, dk[ten]); ok(them.is_empty(), "ca %s: không được tặng con nào %s" % [ten.substr(2), them])
	bat(false)

func _bang_dong_bang() -> void:  # đổi bảng chuồng trong dữ liệu không được làm đổi kết quả chuyển
	var dk := du_kien(); var goc: Dictionary = Data.mounts.duplicate(true); var xau: Array = []
	for id: String in Data.mounts.items: if Data.mounts.items[id].has("pen"): Data.mounts.items[id].pen = 1
	bat(true)
	for ten: String in dk: nap(ten); var a := dan(); var b: Array = dk[ten].duplicate(); b.sort(); if a != b: xau.append("%s %s" % [ten, thieu(a, b) + thieu(b, a)])
	Data.mounts = goc; bat(false); ok(xau.is_empty(), "bảng chuồng trong mounts.json hạ hết về 1: chuyển vẫn theo OLD_PEN, đúng từng con %s" % [xau])

func _phan_loai() -> void:
	var a: Array = Data.mounts.items.keys().filter(Tribe.by_trail); a.sort(); var b: Array = Data.mounts.items.keys().filter(func(q: String) -> bool: return not Tribe.by_trail(q)); b.sort()
	ok(a == TRAIL14 and b == STORY7, "đúng 14 thú dấu chân, 7 thú cốt truyện (%d, %d)" % [a.size(), b.size()])
	var goc: Dictionary = Data.mounts.duplicate(true); var sai: Array = []
	for lv in range(0, 6):
		for id: String in Data.mounts.items: Data.mounts.items[id].pen = lv
		for id: String in Data.mounts.items: if Tribe.by_trail(id) != (id in TRAIL14): sai.append([lv, id])
	Data.mounts = goc; ok(sai.is_empty(), "đổi cấp chuồng thành 0 tới 5 thì phân loại không đổi, kể cả goat và leafbird %s" % [sai])

func _chuong_moi() -> void:  # MD-03: chỉ dùng khi dấu chân bật; đang tắt thì mọi thứ như bản cũ
	var het_ := ["meo", "veo", "gam", "won2", "won3", "won4"]; var sai: Array = []; var tuoi := {"goat": 1, "leafbird": 1, "lizard": 2, "hyena": 2, "skullbird": 2, "axolotl": 2, "antelope": 3, "zebra": 3, "phoenix": 3, "ankylo": 3, "jaguar": 3, "peacock": 3, "deer": 3, "tricera": 3}
	for lv in range(0, 6):
		dat(lang(lv, het_))
		for on: bool in [false, true]:
			bat(on)
			for id: String in Data.mounts.items:
				var can_: int = int(tuoi[id]) if on and tuoi.has(id) else int(SaveStore.OLD_PEN[id][0])
				if Tribe.mount_cond(id) != (lv >= can_): sai.append([lv, on, id])
		bat(false)
	ok(sai.is_empty(), "chuồng 0 tới 5: bật thì bậc 1 cần 1, bậc 2–3 cần 2, từ bậc 4 cần 3; tắt thì đúng bảng cũ; con cốt truyện không đổi %s" % [sai])
	dat(lang(1)); ok(not Progress.mount_owned("goat") and not Progress.mount_owned("leafbird"), "tắt, chuồng 1: chưa có goat, leafbird, y như trước"); bat(true); ok(not Progress.mount_owned("goat") and Tribe.mount_cond("goat") and Tribe.mount_cond("leafbird") and Progress.trail_next() == "goat", "bật, chuồng 1: goat và leafbird có dấu để tìm nhưng không tự về")
	Progress.new_mounts(); Progress.commit(); ok(dan() == ["boar"], "bật: sang sáng cũng không tự về %s" % [dan()]); bat(false)

func _ca23() -> void:  # thú cốt truyện: báo đúng một lần, cả khi dấu chân bật lẫn tắt
	for on: bool in [false, true]:
		for ca: Array in [["ca1_trum2_chuong0", "rhino"], ["ca1_trum3_chuong0", "lavabuffalo"], ["ca1_trum4_chuong0", "mammoth"]]:
			bat(on); nap(ca[0]); var co_: bool = Progress.mount_owned(ca[1]); var q := bao(); Progress.commit(); mo(); var con_: bool = Progress.s.mounts.has(ca[1]); var q2 := bao(); Progress.commit(); mo(); var q3 := bao()
			ok(co_ and q == [1, 1] and con_ and q2 == [0, 0] and q3 == [0, 0], "ca 2, 3 (%s, dấu chân %s): %s về, báo %s, mở lại báo %s rồi %s" % [ca[0], "bật" if on else "tắt", ca[1], q, q2, q3])
	bat(false); nap("ca1_trum4_chuong5"); var truoc: int = JSON.parse_string(FileAccess.get_file_as_string(LUU + "ca1_trum4_chuong5.json")).mounts.size(); Progress.commit(); Progress.commit(); mo(); Progress.commit(); var r := bao(); Progress.commit(); mo(); var r2 := bao()
	ok(r == [21 - truoc, 1] and r2 == [0, 0], "ghi ba lần trước khi sang sáng: vẫn báo đủ %d con mới, mỗi con một huy hiệu, gộp một thẻ (%s, lần sau %s)" % [21 - truoc, r, r2])

func _ca4() -> void:  # tải rồi ghi lại năm lần
	var xau: Array = []; var l: Array = du_kien().keys().map(func(q: String) -> String: return LUU + q + ".json") + mau().map(func(q: String) -> String: return DIR + q)
	for on: bool in [false, true]:
		for f: String in l:
			bat(on); _xoa(); ghi(SV, FileAccess.get_file_as_string(f)); var ls: Array = []
			for i in 5: mo(); Progress.commit(); ls.append(doc(SV))
			if ls.any(func(t: String) -> bool: return JSON.parse_string(t) != JSON.parse_string(ls[0])): xau.append([on, f.get_file()])
			var o: Dictionary = JSON.parse_string(ls[0]); if JSON.stringify(SaveStore.validate(SaveStore.validate(o.duplicate(true)))) != JSON.stringify(SaveStore.validate(o.duplicate(true))): xau.append(["chuyển hai lần", f.get_file()])
	bat(false); ok(xau.is_empty(), "ca 4: %d bản lưu, tải và ghi 5 lần, dấu chân tắt và bật: lần 2 tới 5 giống hệt lần 1 %s" % [l.size(), xau])
	var d := lang(3, [], {"boar": 1}); dat(d); bat(true); mo(); ok(not Progress.s.mounts.has("goat") and int(Progress.s.rua.tame_v) == 2, "bản đã là tame_v 2 thì không chuyển nữa, không tặng thêm"); bat(false)

func _ca5() -> void:  # tắt → bật → tắt → bật, ghi giữa mỗi bước
	bat(false); dat(lang(2)); Progress.commit(); var b1 := dan(); mo(); bat(true); Progress.trail_set("lizard"); Tribe.st("pen").lv = 3; Progress.commit(); mo(); var b2 := dan(); var theo: String = Progress.s.rua.trail
	bat(false); mo(); Progress.commit(); mo(); var b3 := dan(); var theo3: String = Progress.s.rua.trail; bat(true); mo(); Progress.commit(); mo(); var b4 := dan(); var co_ := thay()
	ok(b1 == ["boar", "goat", "leafbird"] and thieu(b1, b2).is_empty() and theo == "lizard" and thieu(b2, b3).is_empty() and "lizard" in b3 and "hyena" in b3, "ca 5: tắt %d con → bật %d → tắt %d" % [b1.size(), b2.size(), b3.size()])
	ok(thieu(b3, b4).is_empty() and thieu(b3, co_).is_empty() and theo3 == "" and Progress.s.rua.tamed == [], "ca 5: bật lại còn đủ %d con, con đang theo dấu mà đã có thì thôi theo, không con nào tính là bắt được" % b4.size()); bat(false)

func _ca6() -> void:  # PHẦN FIXTURE: gọi thẳng Progress.tame. Cứu, dắt về, thưởng chờ tích hợp ở .3-B
	bat(true); dat(lang(1)); Progress.new_mounts(); Progress.commit(); ok(Progress.tame("goat") and Progress.s.rua.tamed == ["goat"], "ca 6 (fixture): bắt được goat"); mo(); ok(not Progress.s.mounts.has("goat") and Progress.s.rua.tamed == [], "ca 6 (fixture): tắt app trước mốc ghi: chưa có thú, chưa có dấu đã bắt")
	Progress.trail_set("goat"); Progress.tame("goat"); Progress.commit(); mo(); ok(Progress.s.mounts.has("goat") and Progress.s.rua.tamed == ["goat"] and Progress.s.rua.trail == "", "ca 6 (fixture): tắt app sau mốc ghi: có cả thú lẫn dấu đã bắt, thôi theo dấu"); ok(not Progress.tame("goat") and bao() == [0, 0], "ca 6 (fixture): không bắt được lần hai, không báo lần hai"); bat(false)

func _ca8() -> void:  # bản trước B4.3, .0 (còn herd_new), .1; đàn không nhỏ đi
	var xau: Array = []
	for f: String in mau():
		var t := FileAccess.get_file_as_string(DIR + f); var c: Dictionary = JSON.parse_string(t); bat(false); _xoa(); ghi(SV, t); mo(); var a := thay(); Progress.commit(); bat(true); mo(); var b := thay()
		if not thieu(c.mounts.keys(), b).is_empty() or not thieu(a, b).is_empty(): xau.append(f)
	ok(xau.is_empty(), "ca 8: 16 bản mẫu, nạp lúc tắt rồi mở lúc bật, đàn không nhỏ đi %s" % [xau])
	var d := lang(3, ["meo"], {"boar": 4, "deer": 2}); d.rua.erase("tame_v"); bat(true); dat(d); ok(dan() == ["axolotl", "boar", "deer", "goat", "hyena", "icebear", "leafbird", "lizard"] and int(Progress.s.rua.tame_v) == 2, "ca 8: bản trước B4.3 đi thẳng lên 2, đủ con %s" % [dan()])
	d = lang(2, ["veo"], {"boar": 1, "goat": 1, "leafbird": 1, "emberfox": 1}, 1); d.rua["herd_new"] = ["emberfox"]; dat(d); var q := bao(); ok(q == [1, 1] and "Cáo Than" in String(the[0]), "ca 8: bản .0 còn herd_new: vẫn báo đúng một lần, không báo lại con cũ %s" % [q])
	d = lang(3, ["veo"], {"boar": 1, "goat": 1, "leafbird": 1}, 1); d.rua["herd_new"] = ["goat"]; dat(d); ok(bao()[0] == 4, "ca 8: herd_new cũ và con mới chuyển gộp lại, không trùng"); bat(false)

func _khong_thuong() -> void:  # MD-25 chưa trao ở đợt này; con chuyển sang và con tự mở không được tính
	var xau: Array = []
	for on: bool in [false, true]:
		for ten: String in du_kien():
			var c: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LUU + ten + ".json")); bat(on); nap(ten); var v0 := vi_(); Progress.commit(); Progress.new_mounts(); Progress.commit(); mo()
			if vi_() != v0 or Progress.s.rua.tamed != [] or c.wallet.keys().any(func(q: String) -> bool: return int(c.wallet[q]) != int(Progress.s.wallet[q])): xau.append([on, ten])
	bat(false); ok(xau.is_empty(), "chuyển bản lưu, tự mở, sang sáng: ví, Lõi, trang bị y nguyên, tamed trống %s" % [xau])
	dat(lang(5, ["meo", "veo", "gam", "won2", "won3", "won4"])); var v1 := vi_(); Progress.commit(); Progress.new_mounts(); ok(dan().size() == 21 and vi_() == v1, "dấu chân tắt mà tự mở đủ 21 con: không thưởng gì, không con nào vào tamed")

func _cap_chung() -> void:
	bat(true); dat(lang(3, [], {"boar": 4, "goat": 2}, 1)); ok(Progress.mount_lv() == 4 and int(Progress.s.mounts.boar) == 4 and int(Progress.s.mounts.goat) == 2 and int(Progress.s.mounts.lizard) == 1, "cấp chung vẫn 4, cấp riêng từng con giữ nguyên, con mới vào ở cấp 1"); var c4 := Progress.up_cost("mount", "lizard"); Progress.commit(); mo(); ok(Progress.mount_lv() == 4 and Progress.up_cost("mount", "lizard") == c4, "ghi rồi mở lại: cấp chung và giá nâng không đổi")
	bat(false); dat(lang(4, [], {"boar": 5}, 1)); Progress.commit(); mo(); ok(Progress.mount_lv() == 5 and int(Progress.s.mounts.skullbird) == 1, "đồng bộ lúc ghi: cấp chung 5 không tụt")

func _chon_tay() -> void:
	for on: bool in [false, true]:
		bat(on); var d := lang(4, ["won2", "veo"], {"boar": 1, "goat": 1}, 1); d.mount = "goat"; d.rua.mount_pick = true; dat(d); Progress.commit(); Progress.new_mounts(); Progress.commit(); mo(); ok(Progress.mount_id() == "goat" and Progress.s.rua.mount_pick == true, "đã chọn tay goat: chuyển, ghi, nhận 9 con mới vẫn cưỡi goat (dấu chân %s)" % ("bật" if on else "tắt"))
		d.mount = "off"; dat(d); Progress.commit(); Progress.new_mounts(); Progress.commit(); mo(); ok(Progress.s.mount == "off" and Progress.mount_id() == "", "đã cho thú nghỉ thì vẫn đi bộ (dấu chân %s)" % ("bật" if on else "tắt"))
	bat(false); var e := lang(2, [], {"boar": 1}, 1); e.mount = "boar"; dat(e); Progress.new_mounts(); ok(Progress.mount_id() == "leafbird" and Progress.s.rua.mount_pick == false, "chưa từng chọn tay: vẫn tự cưỡi con chạy nhanh hơn như cũ")

func _sao_luu() -> void:
	bat(false); var goc := nap("ca1_trum2_chuong4"); ok(doc(SV) == goc and not FileAccess.file_exists(PRE2), "mới mở, chưa ghi: file gốc chưa bị đụng"); Progress.commit(); ok(doc(PRE2) == goc and int(JSON.parse_string(doc(SV)).rua.tame_v) == 2, "trước lần ghi đầu: chép đúng từng chữ ra save_rua.pre_tame2.json")
	for i in 3: Progress.s.wallet.gold = i; Progress.commit(); mo()
	ok(doc(PRE2) == goc, "các lần ghi sau không đè bản chép"); var hai := goc.replace("\"level\": ", "\"level\": 1"); ghi(SV, hai); mo(); Progress.commit(); ok(doc(PRE2) == goc and co(hai), "chép tay một bản lưu cũ khác vào rồi chơi tiếp: bản đó cũng được cất riêng, không đè bản đầu"); ghi(SV, hai); mo(); Progress.commit(); ok(Array(DirAccess.get_files_at("user://b43")).filter(func(f: String) -> bool: return "pre_tame2" in f).size() == 2, "gặp lại đúng bản đó thì không chép thêm")
	_xoa(); ghi(SV, HONG); ghi(SV + ".bak", goc); mo(); Progress.commit(); ok(doc(PRE2) == goc and co(HONG), "file chính hỏng, chuyển từ .bak: cất cả bản hỏng lẫn bản .bak gốc")
	_xoa(); ghi(SV, goc); ghi("user://b43/save_rua.pre_b43.json", "ban cu"); mo(); Progress.commit(); ok(doc(PRE2) == goc and doc("user://b43/save_rua.pre_b43.json") == "ban cu", "đã có pre_b43 từ lần chuyển trước: vẫn chép riêng cho lần này, không đụng bản kia")
	_xoa(); mo(); Progress.commit(); ok(not FileAccess.file_exists(PRE2) and int(Progress.s.rua.tame_v) == 2, "làng mới tạo: vào thẳng tame_v 2, không cần chép"); dat(lang(2)); Progress.commit(); ok(not FileAccess.file_exists(PRE2), "bản đã là 2: không chép")
	nap("ca1_trum2_chuong4"); Progress.commit(); ok(int(JSON.parse_string(doc(SV)).schema_version) == 3 and SaveStore.VERSION == 3, "schema_version vẫn là 3")
	ghi(SV, doc(PRE2)); bat(true); mo(); ok(thieu(du_kien()["ca1_trum2_chuong4"], thay()).is_empty(), "quay lui bằng bản đã cất rồi lên lại: vẫn đủ đàn"); bat(false)

func _sao_luu_hong() -> void:  # chưa cất được bản gốc thì không ghi đè
	bat(false); var goc := nap("ca1_trum3_chuong4"); DirAccess.make_dir_absolute(PRE2 + ".part"); ghi(PRE2 + ".part/x", "x"); var r1 := Progress.commit(); var r2 := Progress.save(); Progress._notification(NOTIFICATION_APPLICATION_PAUSED); ok(not r1 and not r2 and doc(SV) == goc and not FileAccess.file_exists(PRE2) and not FileAccess.file_exists(SV + ".bak"), "cất bản gốc thất bại: không ghi, file gốc còn nguyên từng chữ, không để lại bản cụt")
	var a := dan(); DirAccess.remove_absolute(PRE2 + ".part/x"); DirAccess.remove_absolute(PRE2 + ".part"); ok(Progress.commit() and doc(PRE2) == goc and dan() == a, "hết lỗi, chưa tắt app: ghi bù được, đàn không đổi"); mo(); ok(bao()[0] == du_kien()["ca1_trum3_chuong4"].size() - JSON.parse_string(goc).mounts.size(), "ghi bù xong vẫn báo đủ con mới đúng một lần")

func _ghi_hong() -> void:  # file tạm không mở được
	bat(false); dat(lang(1)); Progress.commit(); var a := doc(SV); Tribe.st("pen").lv = 3; _day(SV + ".tmp"); var r := Progress.commit(); Progress.commit(); ok(not r and doc(SV) == a, "ghi hỏng: đĩa vẫn là chuồng 1 và đàn cũ, cùng lùi"); DirAccess.remove_absolute(SV + ".tmp"); r = Progress.save(); mo(); ok(r and Tribe.lv("pen") == 3 and dan() == ["boar", "goat", "hyena", "leafbird", "lizard"] and bao() == [5, 1], "ghi bù: chuồng và thú cùng còn, mỗi con một huy hiệu dù đã thử ghi nhiều lần")
	Progress.commit(); mo(); ok(bao() == [0, 0], "không báo lại")

func _khoa_xau() -> void:  # tame_v sai kiểu coi như chưa chuyển; không bao giờ tụt xuống
	for x: Variant in [null, "abc", [], {}, true, -3, 0, 1.0]:
		var d := lang(2, [], {"boar": 1}); d.rua.tame_v = x; bat(true); dat(d); ok(int(Progress.s.rua.tame_v) == 2 and dan() == ["boar", "goat", "leafbird"], "tame_v là %s: chuyển an toàn, không mất con nào" % JSON.stringify(x))
	var d9 := lang(2, [], {"boar": 1}); d9.rua.tame_v = 9; dat(d9); ok(int(Progress.s.rua.tame_v) == 9 and dan() == ["boar"], "tame_v lớn hơn bản này biết: để nguyên, không chuyển"); bat(false)

func _duong_ghi() -> void:  # lần ghi đầu sau khi chuyển không đi qua commit: mua bằng Ngọc, app xuống nền
	bat(false); var ten := "ca1_trum3_chuong4"
	var goc := FileAccess.get_file_as_string(LUU + ten + ".json").replace("\"gem\": ", "\"gem\": 9"); _xoa(); ghi(SV, goc); mo(); var g := Progress.have("gem"); var mua := Progress.buy_look("sad_red"); bat(true); mo(); ok(mua and Progress.have("gem") == g - 40 and doc(PRE2) == goc and thieu(du_kien()[ten], thay()).is_empty(), "ghi đầu tiên là lúc mua yên (%d Ngọc): đã cất bản gốc, đủ đàn" % g)
	bat(false); goc = nap(ten); Progress._notification(NOTIFICATION_APPLICATION_PAUSED); bat(true); mo(); ok(doc(PRE2) == goc and thieu(du_kien()[ten], thay()).is_empty(), "ghi đầu tiên là lúc app xuống nền: đã cất bản gốc, đủ đàn"); bat(false)

func _herd_xau() -> void:  # herd_new, chuồng, cờ sai kiểu trong bản tame_v 1: vẫn chuyển hết, không dừng giữa chừng
	for x: Variant in [null, "abc", 5, {}, [1, null], ["goat", 3]]:
		var d := lang(3, ["meo"], {"boar": 1}, 1); d.rua["herd_new"] = x; bat(true); dat(d); ok(dan() == ["axolotl", "boar", "goat", "hyena", "icebear", "leafbird", "lizard"] and bao()[0] == 6, "herd_new là %s: chuyển đủ và báo đủ 6 con (%d con)" % [JSON.stringify(x), dan().size()])
	for x: Variant in [null, "3", [], {"lv": null}, {"lv": []}]:
		var d := lang(1, ["meo"], {"boar": 2}, 1); d.rua.build.pen = x; var v := SaveStore.validate(JSON.parse_string(JSON.stringify(d))); ok(int(v.rua.tame_v) == 2 and v.mounts.has("icebear") and int(v.mounts.boar) == 2 and v.mounts.size() == 2, "chuồng là %s: coi như chưa có chuồng, vẫn nhận con cốt truyện" % JSON.stringify(x))
	for on: bool in [true, false]:  # F-4323A-01: cờ sai kiểu; kiểm cả thứ nằm trên đĩa
		for x: Variant in [null, "won", 5, ["won", "meo"], true]:
			_xau_dia("flags", x, on, ["boar", "goat", "leafbird", "lizard"])
	for q: Array in [[1.0, 1], [0, 0], ["abc", 0], [2, 2], [9, 9]]:  # việc chuyển báo chưa xong: không được nâng tame_v
		var k := {"tame_v": q[0], "trail": "", "tamed": [], "today": {}, "mount_pick": false}; SaveStore._rua_keys(k, false); ok(k.tame_v is int and k.tame_v == q[1], "chuyển chưa xong, tame_v %s: giữ %d" % [q[0], q[1]])
	bat(false)
func _bak_tot() -> void:  # F-4323A-02: file chính còn đọc được nhưng cờ, nhà hoặc cả phần rua sai kiểu
	bat(true); var bak := SV + ".bak"
	for tv: int in [1, 2]:
		for q: Array in [["flags", null], ["flags", "won"], ["flags", 5], ["flags", ["won", "meo"]], ["flags", true], ["build", null], ["", null], ["", "abc"], ["flags"], ["build"], [""], ["^mounts", null], ["^mounts", ["boar"]], ["^wallet", "x"], ["^wallet"], ["^weapons", null], ["^gear", []], ["tamed", "goat"]]:  # một phần tử là thiếu hẳn khoá; ^ là khoá ngoài rua
			var g := lang(3, ["meo"], {"boar": 2, "icebear": 1}, tv); g.wallet.gold = 640; g.rua.day = 29; var tot := JSON.stringify(g, "\t"); var h: Dictionary = JSON.parse_string(tot); h.wallet.gold = 777; h.rua.day = 30
			var k: String = "rua" if q[0] == "" else String(q[0]).trim_prefix("^"); var cho: Dictionary = h if q[0] == "" or String(q[0]).begins_with("^") else h.rua; var ten := "tame_v %d, thiếu %s" % [tv, k]
			if q.size() == 1: cho.erase(k)
			else: cho[k] = q[1]; ten = "tame_v %d, %s là %s" % [tv, k, JSON.stringify(q[1])]
			var hong := JSON.stringify(h, "\t")
			_xoa(); ghi(SV, hong); ghi(bak, tot); mo(); ok(Progress.load_source == "backup" and int(Progress.s.wallet.gold) == 640 and int(Progress.s.rua.day) == 29 and Progress.s.rua.flags.has("meo") and Progress.s.rua.flags.has("won"), "%s, .bak tốt: đọc bản sao lưu, đủ cờ trùm (nguồn %s)" % [ten, Progress.load_source])
			ok(doc(SV) == hong and doc(bak) == tot, "%s: mới mở, chưa ghi thì hai file còn nguyên" % ten)
			var r := Progress.commit(); ok(r and doc(bak) == tot and co(hong), "%s: lần ghi đầu không đè .bak tốt, file hỏng được cất riêng" % ten); var d: Dictionary = JSON.parse_string(doc(SV)); ok(d.rua is Dictionary and d.rua.flags is Dictionary and d.rua.flags.has("won") and int(d.rua.tame_v) == 2, "%s: file chính trên đĩa là bản đã khôi phục, còn cờ trùm" % ten)
			mo(); Progress.commit(); mo(); ok(Progress.load_source == "main" and Progress.s.rua.flags.has("meo") and co(hong), "%s: mở lại đọc file chính, file hỏng vẫn còn" % ten)
	for b: Array in [["không có .bak", ""], [".bak ghi dở", HONG], [".bak cũng hỏng cờ", "h"]]:  # không khôi phục được: khoá, không chơi tiếp bằng tiến trình đã mất (đổi từ F-4323A-04; chi tiết ở test_b43_khoa)
		var g := lang(1, ["meo"], {"boar": 2, "icebear": 1}, 2); g.wallet.gold = 777; g.rua.flags = null; var hong := JSON.stringify(g, "\t"); g.wallet.gold = 640; var hong2: String = JSON.stringify(g, "\t") if b[1] == "h" else b[1]
		_xoa(); ghi(SV, hong); if hong2 != "": ghi(bak, hong2)
		var bao_: Array = []; var nghe := func(k: String) -> void: bao_.append(k)
		Progress.save_problem.connect(nghe); mo(); Progress.save_problem.disconnect(nghe)
		ok(Progress.load_source == "partial" and bao_ == ["partial"] and Progress.store.locked, "%s: báo hỏng một phần và khoá ghi (%s)" % [b[0], Progress.load_source])
		for i in 3: Progress.commit()
		ok(doc(SV) == hong and doc(bak) == hong2, "%s: ghi ba lần đều bị chặn, mọi file còn nguyên" % b[0])
	var sai: Array = []; var tep := Array(DirAccess.get_files_at("res://tests/luu_mau")).filter(func(f: String) -> bool: return f.ends_with(".json"))
	for f: String in tep: if SaveStore.new("")._state("res://tests/luu_mau/" + f) != "ok": sai.append(f)
	ok(tep.size() >= 16 and sai.is_empty(), "%d bản lưu mẫu thật đều được coi là lành %s" % [tep.size(), sai])
	var g2 := lang(3); g2.rua.flags = null; var moi_: String = JSON.stringify(g2); _xoa(); ghi(SV, moi_); ghi(bak, mot_ban(9)); var luu_ := SaveStore.new(SV); var r2 := luu_.load_save(); ok(r2.source == "newer" and not luu_.save(r2.data) and doc(SV) == moi_ and doc(bak) == mot_ban(9), "file chính hỏng cờ, .bak do bản game mới hơn ghi: khoá, không đụng file nào")
	bat(false)
func _thieu_khoa() -> void:  # F-4323A-03: việc chuyển hỏng thì trên đĩa không được mang tame_v 2, kể cả bản thiếu hẳn khoá này. Kho lưu thử là chính save_store.gd với _to_herd luôn báo chưa xong
	bat(true); var ma := FileAccess.get_file_as_string("res://scripts/save/save_store.gd"); var i := ma.find("static func _to_herd("); i = ma.find("\n", i); var hong := GDScript.new(); hong.source_code = ma.insert(i, "\n\treturn false").replace("class_name SaveStore\n", ""); ok(hong.reload() == OK, "dựng được kho lưu có bước chuyển hỏng")
	for ca: Array in [["thiếu tame_v", "x", 0], ["tame_v 1", 1, 1], ["tame_v 0", 0, 0], ["tame_v là null", null, 0], ["tame_v là chuỗi", "2", 0], ["thiếu cả rua", "rua", 0]]:
		var d := lang(3, ["meo"], {"boar": 2}, 1)
		if ca[1] is String and ca[1] == "x": d.rua.erase("tame_v")
		elif ca[1] is String and ca[1] == "rua": d.erase("rua")
		else: d.rua.tame_v = ca[1]
		var goc := JSON.stringify(d, "\t"); _xoa(); ghi(SV, goc); var kho: Variant = hong.new(SV); var r: Dictionary = kho.load_save(); var ghi_: bool = kho.save(r.data); var tren: Dictionary = JSON.parse_string(doc(SV))
		if ca[1] is String and ca[1] == "rua": ok(r.source == "partial" and kho.locked and not ghi_ and doc(SV) == goc, "bản 3 thiếu cả rua: khoá, không ghi (F-4323A-04)"); continue
		ok(ghi_ and int(r.data.rua.tame_v) == ca[2] and int(tren.rua.tame_v) == ca[2] and tren.mounts.keys() == ["boar"], "%s, chuyển hỏng: bộ nhớ và đĩa giữ tame_v %d (đĩa ghi %d)" % [ca[0], ca[2], int(tren.rua.tame_v)]); ok(co(goc), "%s: bản gốc còn nguyên" % ca[0])
		mo(); Progress.commit(); var sau: Dictionary = JSON.parse_string(doc(SV)); ok(int(sau.rua.tame_v) == 2 and sau.mounts.size() == 7, "%s: mở lại bằng code lành thì chuyển trọn, %d con" % [ca[0], sau.mounts.size()])
	bat(false)
func _xau_dia(k: String, x: Variant, on: bool, dung: Array) -> void:  # nạp, ghi, đọc lại đĩa, mở lại, khôi phục từ bản đã cất
	var ten := "%s là %s, dấu chân %s" % [k, JSON.stringify(x), "bật" if on else "tắt"]; var d := lang(3, ["meo"], {"boar": 2}, 1); d.rua[k] = x; bat(on); dat(d); var goc := doc(SV); ok(Progress.store.locked and Progress.store.salvage(), "%s: không có .bak thì khoá tới khi chọn phục hồi" % ten); Progress.load_game(); var a := dan(); var r := Progress.commit(); var dia_: Dictionary = JSON.parse_string(doc(SV)); var m_: Array = dia_.mounts.keys(); m_.sort()
	ok(a == dung and int(Progress.s.mounts.get("boar", 0)) == 2, "%s: chuyển đủ trong bộ nhớ %s" % [ten, a])
	ok(r and int(dia_.rua.tame_v) == 2 and m_ == dung and dia_.rua[k] is Dictionary, "%s: trên đĩa tame_v %d, đàn %s, %s %s" % [ten, int(dia_.rua.tame_v), m_, k, JSON.stringify(dia_.rua[k]).left(60)])
	ok(doc(PRE2) == goc, "%s: bản gốc được cất đúng từng chữ" % ten)
	mo(); var b1 := bao(); Progress.commit(); mo(); ok(dan() == dung and b1[0] == dung.size() - 1 and bao() == [0, 0], "%s: mở lại không đổi, báo đủ một lần %s" % [ten, b1])
	ghi(SV, goc); mo(); ok(dan() == dung and Progress.load_source == "backup", "%s: đặt lại bản hỏng cạnh .bak lành thì đọc .bak (F-4323A-02), đàn không đổi" % ten)
	DirAccess.remove_absolute(SV + ".bak"); mo(); ok(Progress.load_source == "partial" and Progress.store.locked and Progress.store.salvage(), "%s: không có .bak thì khoá, người chơi chọn phục hồi mới mở" % ten); Progress.load_game(); ok(dan() == dung, "%s: phục hồi xong ra cùng đàn" % ten)

## tw.ham = {}: né một lỗi có từ trước (đang gõ búa mà vào đêm trùm, sang cự thú mới thì _hammer cầm nhà đã xoá), xem báo cáo .3-A.
func _song() -> void:  # chạy game thật với code này: chuồng lên cấp đúng lúc vào đêm trùm, rồi hạ trùm, rồi mở lại
	SV = "user://b43/song.json"; Progress.store = SaveStore.new(SV)
	for v: int in [2, 4]:
		await ngay_trum(v); Tribe.st("pen").lv = 1; Progress.s.mounts = {}; Progress.new_mounts(); Progress.commit(); await lay_tim(); Progress.s.wallet.wood = 5000; Progress.s.wallet.stone = 5000; var i := 0
		while Tribe.lv("pen") == 1 and i < 3000: i += 1; tw.player.global_position = tw.plot_pos("pen"); await get_tree().physics_frame
		var a := thay(); tw.begin_night(); var d := dia(); ok(Tribe.lv("pen") == 2 and int(d.rua.build.pen.lv) == 2 and thieu(a, d.mounts.keys()).is_empty(), "ca 7 chạy thật, trùm %d: chuồng vừa lên cấp 2 thì vào đêm: đĩa có cả chuồng lẫn %d con" % [v, a.size()]); await ve(0.8)
		tw.end_night(true); await sec(0.3); var b := thay(); d = dia(); ok(d.rua.flags.has("won%d" % v) and thieu(b, d.mounts.keys()).is_empty(), "ca 1 chạy thật, trùm %d: hạ trùm xong đĩa có đủ %d con" % [v, b.size()])
		the.clear(); var moi: Array = Progress.s.rua.get("herd_new", []).duplicate(); tw.ham = {}; await xong_chuong(); await sec(0.4); ok(not Progress.s.rua.has("herd_new") and moi.size() > 0 and moi.all(func(q: String) -> bool: return Progress.s.seen.has("new:" + q)), "sáng hôm sau báo đủ %s rồi xoá" % [moi])
		bat(true); await mo_lai(); await shut(); ok(thieu(b, thay()).is_empty(), "trùm %d: mở lại với dấu chân bật còn đủ %d con" % [v, b.size()]); bat(false)
	if m: m.queue_free(); m = null
	get_tree().paused = false; await get_tree().process_frame; _xoa()
