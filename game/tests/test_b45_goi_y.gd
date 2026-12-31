extends "res://tests/test_b41.gd"
## B4.5: gợi ý theo ngữ cảnh ở thoại sáng: nâng Kho khi một chuyến không đủ, sửa bàn chế tạo khi hỏng làm mất nhiều lực.
## Ngày 20 ở vùng 2 (vào hang hôm 6, đã có Đá Tim): sáng không có thoại truyện, các bài học lần đầu đã bật cờ sẵn.
const F := ["heart", "bup", "meo", "won", "ch2", "heart2", "tip:sp", "tip:tienhoa", "tip:lo", "tip:doi", "tip:loi_D", "tip:loi_M", "tip:loi_R", "tip:loi_A", "tip:duong"]
# làng đã lên đều, Kho còn cấp 1 (mang 50): phần lớn việc nâng kế tiếp phải đi hơn một chuyến
const CHAT := {"bench": 3, "store": 1, "tower": 2, "fence": 2, "home": 1, "pen": 1, "lumber": 1, "quarry": 1}
const THOANG := {"bench": 1, "store": 3}
var noi: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b45_goi_y.json"; Progress.store = SaveStore.new(SV); _xoa()
	for on: bool in [false, true]:
		for k: String in Data.poi.on: Data.poi.on[k] = on
		print("--- bốn công tắc %s" % ("bật" if on else "tắt"))
		await _kho(); await _ban(); await _nhip(); await _nhuong(); await _thiet_yeu(); await _mui_thiet_yeu()
	for k: String in Data.poi.on: Data.poi.on[k] = false
	await _ket_trum(); await _vay(); await _kieu_la(); await _mo_lai_cung_ngay(); await _chu()
	_xoa(); print("B45_GOI_Y: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func shut() -> void:  # ghi lại lời thoại trước khi đóng
	await sec(0.1)
	while m.open:
		if m.open is TurtleTalk: for q: Array in (m.open as TurtleTalk).lines: noi.append(String(q[1]))
		m.open.close(); await get_tree().process_frame; await get_tree().process_frame

func _loai(l: Array) -> String:  # "ban" | "kho" | "" | "cả hai"
	var o: Array = []
	for k: String in ["ban", "kho"]:
		if Data.turtle.talk.get("goi_" + k, [["", "?"]]).any(func(q: Array) -> bool: return String(q[1]) in l): o.append(k)
	return "cả hai" if o.size() > 1 else ("" if o.is_empty() else o[0])

func _sang(b: Dictionary, hong: Array = [], day: int = 20, wood: int = 0, stone: int = 0, them: Array = []) -> String:  # mở game vào sáng này, qua đúng đường thật
	pre = {"ch2": 6}; var bl := b.duplicate(); noi.clear()
	if m: m.queue_free(); m = null
	_hong = hong; await fresh(day, bl, F + them, wood, stone)
	return _loai(noi)

var _hong: Array = []
func fresh(day: int = 1, b: Dictionary = {}, fl: Array = [], wood: int = 0, stone: int = 0) -> void:  # như test_rua nhưng nhà hỏng ngay từ lúc mở
	pre["build"] = {}
	for id: String in b: pre.build[id] = {"lv": b[id], "paid": {}, "broken": id in _hong}
	await super(day, {}, fl, wood, stone)

func _ke(day: int) -> String:  # sang sáng ngày này, người chơi không làm gì
	Tribe.d().day = day
	return _loai(tw._morning_talk().map(func(q: Array) -> String: return String(q[1])))
func _chuoi(tu: int, den: int) -> Array:
	var o: Array = []
	for d: int in range(tu, den + 1):
		var k := _ke(d)
		if k != "": o.append("%s%d" % [k, d])
	return o

func _kho() -> void:
	ok(await _sang(CHAT) == "kho", "đa số việc nâng kế tiếp vượt sức mang: nhắc Kho")
	ok(await _sang(CHAT, [], 20, 900, 900) == "", "kho còn đủ gỗ đá thì không cần đi gom: không nhắc")
	ok(await _sang(CHAT.merged({"store": 3}, true)) == "", "Kho mang được 120, đủ chỗ: không nhắc")
	ok(await _sang(CHAT.merged({"store": 4}, true)) == "", "Kho đã hết cấp của vùng: không nhắc")
	ok(await _sang(CHAT, ["store"]) == "", "Kho đang hỏng (chưa nâng được): không nhắc nâng")
	ok(await _sang(CHAT.merged({"bench": 0}, true)) == "", "chưa có bàn nên ô Kho chưa mở: không nhắc")
	ok(await _sang({"bench": 1, "store": 1}) == "", "làng rẻ, một chuyến đủ: không nhắc")
	await _sang(CHAT); for id: String in Data.buildings.items: if Tribe.shown(id) and not id in ["store", "bench", "tower"]: Tribe.st(id).lv = Tribe.max_lv()
	var con := Tribe.left("tower"); con[con.keys()[0]] = int(con[con.keys()[0]]) - 1; Tribe.st("tower").paid = con
	ok(Tribe.short_of(Tribe.left("tower")) == 1 and Tribe.short_of(Tribe.left("bench")) > Tribe.cap() and not Tribe.cramped(), "đúng một nửa số việc vượt sức mang: chưa phải đa số, không nhắc")
	var dung := CHAT.duplicate(); dung.erase("store")
	ok(await _sang(dung) == "kho", "chưa dựng Kho (mang 30) mà việc đắt: nhắc")
	ok(await _sang({"bench": 4, "store": 2, "tower": 4, "fence": 4, "home": 4}, ["tower", "fence", "home"]) == "", "tiền sửa vượt sức mang nhưng tháp, rào đang hỏng: lo sửa trước, hoãn câu Kho (đổi 31/12/2026 theo chủ dự án)")
	ok(Tribe.cramped(), "vẫn thấy chật, chỉ là chưa nói"); for id: String in ["tower", "fence"]: Tribe.st(id).broken = false
	ok(await _sang({"bench": 1, "store": 1}) == "", "trước khi bao đầy: không nhắc"); Tribe.d().day = 20
	tw.bag = {"wood": Tribe.cap(), "stone": 0}; tw.can_gain("stone"); tw.bag = {"wood": 0, "stone": 0}
	ok(_ke(21) == "kho", "hôm qua phải bỏ lại đồ vì bao đầy: nhắc Kho")
	Tribe.d().day = 20; Tribe.d().flags.erase("goi_kho"); Tribe.d().flags["goi_bao"] = 20; Tribe.st("store").lv = 1; Tribe.st("store").paid = {}; Progress.s.wallet.wood = 999; Progress.s.wallet.stone = 999
	while Tribe.give("store") not in ["done", ""]: pass
	ok(Tribe.lv("store") == 2 and _ke(21) == "", "bao đầy rồi nâng Kho ngay hôm đó: sáng sau không giục nữa"); Tribe.d().flags["goi_bao"] = 20; Tribe.st("store").lv = 1; Progress.s.wallet.wood = 0; Progress.s.wallet.stone = 0; Tribe.d().flags.erase("goi_kho")
	ok(_ke(24) == "", "chuyện bao đầy đã cũ, không còn nhu cầu: thôi")

func _mui_ten() -> String:
	tw.guide.build(); return String((tw.guide as TurtleGuide).pick().get("plot", ""))

func _ban() -> void:
	ok(await _sang(THOANG.merged({"bench": 3}, true), ["bench"]) == "ban", "bàn cấp 3 hỏng: nhắc sửa bàn")
	ok(await _sang(THOANG.merged({"bench": 3}, true)) == "", "bàn lành: không nhắc")
	ok(await _sang(THOANG, ["bench"]) == "", "bàn cấp 1 hỏng không mất lực: không nhắc")
	ok(await _sang(CHAT, ["bench"]) == "ban", "cả hai cùng đúng: bàn trước, chỉ một câu")
	var b := {"bench": 3, "store": 3, "tower": 2, "fence": 2}
	await _sang(b, ["bench", "tower", "fence"], 20, 100, 100); p.global_position = tw.plot_pos("tower") + Vector3(0.5, 0, 0.5)
	ok(_mui_ten() == "bench", "sáng được nhắc và đủ đồ: mũi tên chỉ bàn trước (%s)" % _mui_ten())
	p.global_position = tw.plot_pos("tower") + Vector3(0.5, 0, 0.5); ok(_ke(21) == "" and _mui_ten() == "tower", "sáng sau không nhắc: mũi tên về luật cũ, chỉ ô gần nhất (%s)" % _mui_ten())

func _nhip() -> void:
	await _sang({"bench": 3, "store": 3}, ["bench"]); var l := ["ban20"] + _chuoi(21, 60)
	ok(l == ["ban20", "ban23"], "làm lơ bàn hỏng 41 sáng: nhắc đúng 2 lần, cách 3 ngày %s" % [l])
	Tribe.wreck(); ok(_chuoi(61, 66) == [], "thua đêm nữa khi bàn vẫn hỏng: không đếm lại")
	Tribe.st("bench").broken = false; ok(_chuoi(67, 68) == [], "sửa rồi: không nhắc")
	Tribe.wreck(); Tribe.st("store").broken = false; l = _chuoi(69, 90)
	ok(l == ["ban69", "ban72"], "hỏng lần nữa: nhắc lại, vẫn trần 2 %s" % [l])
	await _sang(CHAT); l = ["kho20"] + _chuoi(21, 60)
	ok(l == ["kho20", "kho23"], "làm lơ Kho: 2 lần rồi thôi %s" % [l])
	Tribe.wreck(); Tribe.mend(); ok(_chuoi(61, 66) == [], "nhà hỏng rồi sửa không phải đã nâng Kho: vẫn thôi")
	Tribe.st("store").lv = 2; for id: String in ["tower", "fence", "home", "pen", "lumber", "quarry"]: Tribe.st(id).lv = 3
	l = _chuoi(67, 90); ok(l == ["kho67", "kho70"], "đã nâng Kho mà vẫn thiếu chỗ: nhắc lại, vẫn trần 2 %s" % [l])
	await _sang(CHAT); Tribe.st("store").lv = 2; for id: String in ["tower", "fence", "home", "pen", "lumber", "quarry"]: Tribe.st(id).lv = 3
	l = _chuoi(21, 24); ok(l == ["kho23"], "nâng ngay hôm sau: vẫn nghỉ đủ 3 ngày %s" % [l])
	await _sang(CHAT, ["bench"]); l = ["ban20"] + _chuoi(21, 80)
	ok(l == ["ban20", "ban23"], "bàn hỏng bỏ mặc 61 sáng: 2 lần rồi thôi, câu Kho nhường việc sửa bàn (đổi 31/12/2026 theo chủ dự án) %s" % [l])
	Tribe.st("bench").broken = false; l = _chuoi(81, 100)
	ok(l == ["kho81", "kho84"], "sửa bàn xong: câu Kho được nói, đủ 2 lượt chưa bị trừ %s" % [l])

func _nhuong() -> void:
	ok(await _sang({"bench": 3}, ["bench"], 9) == "" and String(Data.turtle.talk.c4[0][1]) in noi, "sáng có thoại truyện: nhường")
	ok(_ke(10) == "ban", "sáng trống kế tiếp mới nhắc")
	await _sang({"bench": 3}, [], 20); var f: Dictionary = Tribe.d().flags; f.erase("tip:sp"); Progress.s.sp = 1; Tribe.st("bench").broken = true
	ok(_ke(21) == "" and f.has("tip:sp"), "sáng có bài học lần đầu: nhường")
	ok(_ke(22) == "ban", "hôm sau mới nhắc")

func _thiet_yeu() -> void:  # Alpha: công trình thiết yếu đang hỏng thì hoãn câu nâng Kho, không mất lượt nhắc
	for id: String in ["fence", "tower", "spire"]:
		ok(await _sang(CHAT.merged({id: 1}), [id]) == "" and not Tribe.d().flags.has("goi_kho") and not Tribe.d().flags.has("goi_bao"), "%s hỏng: hoãn câu Kho, không ghi là đã nhắc" % id)
	ok(await _sang(CHAT.merged({"bronze": 1}), ["bronze"]) == "kho", "Tháp đồng hỏng nhưng lưng Rùa không có ô (cất tạm, không sửa được): vẫn nhắc Kho")
	var con := Beast.id(); await _sang(CHAT.merged({"spire": 1, "bronze": 1}), ["spire"]); var tren_rua := Tribe.thiet_yeu_hong(); Tribe.d()["beast"] = "mammoth"
	ok(tren_rua and Beast.id() == "mammoth" and not Tribe.thiet_yeu_hong(), "đổi sang Ma Mút không có ô Đài pha lê: thôi tính là thiết yếu hỏng")
	Tribe.st("bronze").broken = true; Tribe.d()["beast"] = "dragon"; ok(Tribe.thiet_yeu_hong(), "con có ô thì tính lại"); Tribe.d()["beast"] = con
	ok(await _sang(CHAT.merged({"bench": 1}, true), ["bench"]) == "", "bàn cấp 1 hỏng (không đáng nhắc bàn): vẫn hoãn câu Kho")
	ok(await _sang(CHAT, ["fence"]) == "" and _chuoi(21, 30) == [], "rào còn hỏng nhiều sáng: chưa nhắc Kho")
	Tribe.st("fence").broken = false; var l := _chuoi(31, 50)
	ok(l == ["kho31", "kho34"], "sửa rào xong: nói lại ngay, còn đủ 2 lượt %s" % [l])
	ok(await _sang(CHAT.merged({"bench": 3}, true), ["bench", "fence"]) == "ban", "thiết yếu hỏng không chặn câu sửa bàn")
	ok(await _sang(CHAT, ["home"]) == "kho", "Lều hỏng (không thiết yếu): vẫn nhắc Kho")
	ok(await _sang(CHAT, ["pen", "lumber", "quarry", "home"]) == "kho", "nhiều nhà không thiết yếu hỏng: vẫn nhắc Kho")

func _lang(vung: int, b: Dictionary, hong: Array) -> void:  # làng ở vùng 1 (ngày 5) hoặc vùng 2 (ngày 20), đồ trong kho dư dả
	pre = {"ch2": 6} if vung == 2 else {}; noi.clear()
	if m: m.queue_free(); m = null
	_hong = hong; await fresh(20 if vung == 2 else 5, b, F if vung == 2 else F.filter(func(k: String) -> bool: return not k in ["won", "ch2", "heart2"]), 900, 900); Tribe.d().flags.erase("goi_ban")

func _canh(id: String) -> String:  # đứng sát ô này rồi xem mũi tên chỉ đâu
	p.global_position = tw.plot_pos(id) + Vector3(0.3, 0, 0.3); return _mui_ten()

func _mui_thiet_yeu() -> void:  # Alpha: mũi tên ưu tiên công trình thiết yếu đang hỏng mà đủ đồ sửa; chỉ là gợi ý
	await _lang(1, {"bench": 3, "tower": 1, "fence": 1}, ["fence"])
	ok(Tribe.stage() == 1 and Tribe.affordable("tower") and _canh("tower") == "fence", "vùng 1: rào hỏng đi trước việc nâng tháp đứng sát (%s)" % _mui_ten())
	await _lang(1, {"bench": 3, "fence": 1}, ["fence"])
	ok(Tribe.stage() == 1 and _canh("home") == "fence", "vùng 1: rào hỏng đi trước việc xây mới (%s)" % _mui_ten())
	await _lang(1, {"bench": 3, "tower": 1, "fence": 1}, ["tower", "fence"])
	ok(Tribe.stage() == 1 and _canh("tower") == "tower" and _canh("fence") == "fence", "vùng 1: hai thiết yếu hỏng thì chỉ cái gần nhất")
	await _lang(2, {"bench": 3, "home": 2, "tower": 2, "fence": 2}, ["home", "fence"])
	ok(Tribe.stage() >= 2 and _canh("home") == "fence", "vùng 2: rào hỏng đi trước Lều hỏng đứng sát (%s)" % _mui_ten())
	var cap_cu := Tribe.lv("store"); var lam := Tribe.affordable("store")
	while lam and Tribe.give("store") not in ["done", ""]: pass
	ok(lam and Tribe.lv("store") == cap_cu + 1 and Tribe.broken("fence"), "mũi tên chỉ rào nhưng vẫn xây được ô khác")
	lam = Tribe.affordable("home")
	while lam and Tribe.give("home") not in ["done", ""]: pass
	ok(lam and not Tribe.broken("home"), "vẫn sửa được nhà không thiết yếu trước")
	await _lang(2, {"bench": 3, "home": 1, "tower": 4, "fence": 2}, ["home", "tower"])
	var can := Tribe.left("home"); Progress.s.wallet.wood = int(can.get("wood", 0)); Progress.s.wallet.stone = int(can.get("stone", 0))
	ok(Tribe.affordable("home") and not Tribe.affordable("tower") and _canh("tower") == "home", "thiếu đồ sửa tháp: về luật cũ, chỉ ô đủ đồ (%s)" % _mui_ten())
	Progress.s.wallet.wood = 0; Progress.s.wallet.stone = 0
	ok(_mui_ten() == "", "không đủ đồ cho ô nào: chỉ lối xuống đất (%s)" % _mui_ten())

func _shut_ghi() -> String: noi.clear(); await ve(1.0); return _loai(noi)
func _ket_trum() -> void:  # chỗ dễ kẹt nhất: sáng chưa có Đá Tim, và sáng chuẩn bị lại sau khi thua trùm
	pre = {"ch2": 6}; noi.clear(); m.queue_free(); m = null; _hong = ["bench"]; await fresh(14, {"bench": 3}, F.filter(func(k: String) -> bool: return k != "heart2"))
	ok("Thạch Vương vẫn giữ" in "".join(noi) and _loai(noi) == "ban", "sáng 'chưa có Đá Tim': vẫn nhắc sửa bàn, sau câu của Rùa %s" % [noi])
	await ngay_trum(2); for k: String in F: if k.begins_with("tip:"): Tribe.d().flags[k] = true
	Tribe.st("bench").lv = 3; Tribe.st("store").lv = 1; for id: String in ["tower", "fence", "home", "pen"]: Tribe.st(id).lv = 3
	for k: String in ["goi_ban", "goi_kho"]: Tribe.d().flags.erase(k)
	await lay_tim(); Progress.s.wallet.wood = 0; Progress.s.wallet.stone = 0; Tribe.d().flags.erase("goi_bao"); await vao_dem(); await thua_dem(); var day := Tribe.day()
	bam("Chuẩn bị thêm"); ok(await _shut_ghi() == "ban" and Tribe.day() == day and Tribe.prep_state() == "prep", "thua trùm, làng hỏng, chọn chuẩn bị thêm: nhắc sửa bàn ngay sáng đó %s" % [noi])
	await mo_lai(); ok(await _shut_ghi() == "", "mở lại trong lúc chuẩn bị: không nhắc thêm loại nào %s" % [noi])
	var o: Array = []
	for i in 4: tw.ring_bell(); await ve(3.0); await thua_dem(); bam("Chuẩn bị thêm"); o.append(await _shut_ghi())
	ok(o.count("ban") == 0 and o.count("kho") <= 1 and Tribe.day() == day, "thua thêm 4 lần trong cùng ngày: không nhắc lại bàn, Kho nhiều nhất một lần %s" % [o])

func _vay() -> void:  # ba đêm vây ở Đất Xanh: thua là quay về đêm đầu, câu g3 nói lại mỗi sáng
	pre = {"ch2": 6, "ch3": 14, "ch4": 26, "ch5": 41}; noi.clear(); m.queue_free(); m = null; _hong = ["bench"]
	await fresh(43, {"bench": 3}, F + ["heart3", "heart4", "ch3", "ch4", "ch5"]); ok(Tribe.siege() and Tribe.siege_n() == 1 and String(Data.turtle.talk.g3[0][1]) in noi and _loai(noi) == "", "sáng đầu của ba đêm vây: nhường chuyện")
	Tribe.d().day = 44; Tribe.d().ch5 = 42; ok(_loai(tw._morning_talk().map(func(q: Array) -> String: return String(q[1]))) == "ban", "sập lều, về lại đêm đầu: câu cũ lặp lại thì vẫn nhắc sửa bàn")

func _kieu_la() -> void:  # cờ gợi ý bị hỏng kiểu: không lỗi script, không nhắc vô hạn, tự lành ở lần nhắc kế
	for bad: Variant in [null, [], {}, "x", 5, {"d": null}, {"d": 5, "n": 0, "lv": {}}, {"d": [], "p": {}, "n": "a", "lv": null}]:
		await _sang({"bench": 3, "store": 3}, ["bench"]); Tribe.d().flags["goi_ban"] = bad; Tribe.d().flags["goi_kho"] = bad; Tribe.d().flags["goi_bao"] = bad if not bad is int else {}
		_mui_ten(); var l := _chuoi(21, 60); ok(l == ["ban21", "ban24"], "cờ lạ %s: vẫn đúng nhịp, đúng trần %s" % [bad, l])
		Tribe.d().flags["goi_ban"] = bad; Tribe.st("bench").broken = false; Tribe.wreck(); ok(true, "thua đêm với cờ lạ")

func _mo_lai_cung_ngay() -> void:
	ok(await _sang(CHAT, ["bench"]) == "ban", "sáng đầu: nhắc bàn")
	var q: Variant = dia().rua.flags.get("goi_ban"); ok(q is Dictionary and int(q.d) == 20 and int(q.n) == 1, "lần nhắc đã nằm trên đĩa %s" % [q])
	ok(int(dia().schema_version) == 3 and SaveStore.new(SV).load_save().source == "main", "bản lưu vẫn lược đồ 3, đọc được bằng bản chính")
	for i in 2:
		noi.clear(); await mo_lai(); await shut(); ok(_loai(noi) == "", "mở lại cùng sáng lần %d: không nhắc lại, không nhắc loại kia" % (i + 1))
	Progress.commit(); noi.clear(); await mo_lai(); await shut(); ok(_ke(23) == "ban" and int(Tribe.d().flags.goi_ban.n) == 2, "đọc từ đĩa lên vẫn đếm đúng nhịp")

func _chu() -> void:
	get_window().size = Vector2i(360, 640); await get_tree().process_frame
	await _sang({"bench": 1})
	for k: String in ["goi_ban", "goi_kho"]:
		var l: Array = Data.turtle.talk.get(k, [])
		ok(l.size() == 1 and TurtleTalk.WHO.has(l[0][0]), "%s: một câu, người nói có chân dung" % k)
		if l.is_empty(): continue
		await shut(); var s := TurtleTalk.new(); s.lines = l; m._show(s); await get_tree().process_frame; await get_tree().process_frame
		ok((s.body.get_parent() as Control).size.y <= 341.0, "%s: chữ nằm trong khung ở 360×640 (cao %d/340)" % [k, (s.body.get_parent() as Control).size.y])
		m.open.close(); await get_tree().process_frame
