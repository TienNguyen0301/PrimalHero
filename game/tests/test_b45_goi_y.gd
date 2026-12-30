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
		await _kho(); await _ban(); await _nhip(); await _nhuong()
	for k: String in Data.poi.on: Data.poi.on[k] = false
	await _ket_trum(); await _mo_lai_cung_ngay(); await _chu()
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
	var dung := CHAT.duplicate(); dung.erase("store")
	ok(await _sang(dung) == "kho", "chưa dựng Kho (mang 30) mà việc đắt: nhắc")
	ok(await _sang({"bench": 4, "store": 2, "tower": 4, "fence": 4, "home": 4}, ["tower", "fence", "home"]) == "kho", "tiền sửa nhà hỏng vượt sức mang: nhắc Kho")
	ok(await _sang({"bench": 1, "store": 1}) == "", "trước khi bao đầy: không nhắc"); Tribe.d().day = 20
	tw.bag = {"wood": Tribe.cap(), "stone": 0}; tw.can_gain("stone"); tw.bag = {"wood": 0, "stone": 0}
	ok(_ke(21) == "kho", "hôm qua phải bỏ lại đồ vì bao đầy: nhắc Kho")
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
	ok(l == ["ban20", "kho22", "ban24", "kho26"], "làm lơ cả hai 61 sáng: tổng 4 lần, không hai sáng liền nhau %s" % [l])

func _nhuong() -> void:
	ok(await _sang({"bench": 3}, ["bench"], 9) == "" and String(Data.turtle.talk.c4[0][1]) in noi, "sáng có thoại truyện: nhường")
	ok(_ke(10) == "ban", "sáng trống kế tiếp mới nhắc")
	await _sang({"bench": 3}, [], 20); var f: Dictionary = Tribe.d().flags; f.erase("tip:sp"); Progress.s.sp = 1; Tribe.st("bench").broken = true
	ok(_ke(21) == "" and f.has("tip:sp"), "sáng có bài học lần đầu: nhường")
	ok(_ke(22) == "ban", "hôm sau mới nhắc")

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
