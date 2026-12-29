extends "res://tests/test_b41.gd"
## Test B4.3.2.6, phần thoại sáng: bài học về đường và các hệ khác, mỗi bài đúng một lần, cờ xuống đĩa cùng mốc sáng nên tắt mở lại không lặp.
var noi: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b43_thoai.json"; Progress.store = SaveStore.new(SV); _xoa()
	await _loi(); await _tat(); await _khac(); await _cuoi(); _cong([]); _xoa()
	print("B43_THOAI: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)
func _cong(l: Array) -> void:
	for k: String in Data.poi.on: Data.poi.on[k] = k in l
func shut() -> void:  # như test_rua, nhưng ghi lại lời thoại trước khi đóng
	await sec(0.1)
	while m.open:
		if m.open is TurtleTalk: for q: Array in (m.open as TurtleTalk).lines: noi.append(String(q[1]))
		m.open.close(); await get_tree().process_frame; await get_tree().process_frame
func _sang(day: int, kinds: Dictionary = {}, b: Dictionary = {"bench": 1}, them: Array = []) -> Array:  # mở game vào sáng ngày này của vùng 1, 2 hoặc sau ngày 45
	var fl := them.duplicate(); pre = {}
	if day > 5: fl.append_array(["heart", "bup", "won", "ch2"]); pre["ch2"] = 6
	if day > 9: fl.append("meo")
	if day > 45: fl.append_array(["veo", "gam", "won2", "won3", "won4", "won5", "heart2", "heart3", "heart4"]); pre.merge({"ch3": 14, "ch4": 26, "ch5": 41, "beast": "deer"})
	if not kinds.is_empty(): pre["today"] = {"day": day, "kinds": kinds, "mat": "wood", "slot": "hat"}
	noi.clear(); await fresh(day, b, fl); return noi.duplicate()
func _lai() -> Array: noi.clear(); await mo_lai(); await shut(); return noi.duplicate()  # tắt giữa ngày rồi mở lại
func _co(l: Array, k: String) -> bool: return Data.turtle.talk[k].all(func(q: Array) -> bool: return String(q[1]) in l)
func _it(l: Array, dau: String) -> Array: return Data.turtle.talk.keys().filter(func(k: String) -> bool: return k.begins_with(dau) and _co(l, k))
func _co_dia(k: String) -> bool: return dia().rua.flags.has(k)

func _loi() -> void:
	_cong(["trail", "vein", "alpha", "chest"]); var l: Array = await _sang(3, {"safe": "R", "danger": "M"})
	ok(_co(l, "m3_loi") and not _co(l, "m3") and _it(l, "loi_") == ["loi_M", "loi_R"], "ngày 3, luật mới: câu hai lối mới, rồi vì sao chọn mạch, rương %s" % [_it(l, "loi_")]); ok(_co_dia("tip:loi_R") and _co_dia("tip:loi_M") and _co_dia("tip:duong"), "cờ đã nằm trên đĩa ngay sáng đó"); l = await _lai(); ok(_it(l, "loi_").is_empty() and not _co(l, "m3_loi"), "tắt mở lại: không nói lại %s" % [_it(l, "loi_")])
	l = await _sang(7, {"safe": "D", "danger": "R"}, {"bench": 1, "pen": 1}, ["tip:loi_R", "tip:loi_M", "tip:duong"]); ok(_it(l, "loi_") == ["loi_D"], "ngày 7: chỉ dạy loại mới là dấu chân %s" % [_it(l, "loi_")])
	Tribe.d().day = 9; var o: Array = tw._morning_talk(); ok(not o.any(func(q: Array) -> bool: return q in Data.turtle.talk.loi_D), "ngày sau gặp lại dấu chân: không dạy lại")
	l = await _sang(10, {"safe": "R", "danger": "A"}, {"bench": 1, "pen": 1}, ["tip:loi_R"]); ok(_it(l, "loi_") == ["loi_A"], "ngày 10: dạy đầu đàn lớn %s" % [_it(l, "loi_")])
	l = await _sang(8, {}, {"bench": 1}, []); ok(_it(l, "loi_").size() <= 2, "chưa chốt kế hoạch thì không lỗi")

func _tat() -> void:
	_cong([]); var l: Array = await _sang(3); ok(_co(l, "m3") and not _co(l, "m3_loi") and _it(l, "loi_").is_empty(), "tắt hết: câu cũ của ngày 3, không dạy thứ chưa có %s" % [_it(l, "loi_")]); l = await _sang(7, {}, {"bench": 1, "pen": 1}); ok(_it(l, "loi_").is_empty(), "tắt hết: ngày 7 không có bài nào về đường")
	_cong(["trail"]); l = await _sang(7, {}, {"bench": 1, "pen": 1}); ok(_it(l, "loi_") == ["loi_D"], "chỉ bật dấu chân (.3): chỉ dạy dấu chân %s" % [_it(l, "loi_")]); l = await _lai(); ok(_it(l, "loi_").is_empty(), "tắt mở lại: không lặp"); l = await _sang(7, {}, {"bench": 1}); ok(_it(l, "loi_").is_empty(), "chưa có chuồng, hôm đó không có dấu: chưa dạy")
	_cong(["trail", "vein", "alpha"]); l = await _sang(3); ok(_co(l, "m3") and not _co(l, "m3_loi"), "thiếu một công tắc: vẫn câu cũ"); _cong([])

func _khac() -> void:  # điểm kỹ năng, tiến hoá, lò rèn, đổi cự thú: mỗi sáng nhiều nhất một câu
	_cong([]); await _sang(7, {}, {"bench": 1}); var f: Dictionary = Tribe.d().flags; for k: String in ["sp", "tienhoa", "lo", "doi"]: f.erase("tip:" + k)
	Progress.s.sp = 2; Progress.s.weapons.sling = 10; var nghe: Array = []
	for i in 5: Tribe.d().day = 7; var o: Array = tw._morning_talk(); var co_: Array = _it(o.map(func(q: Array) -> String: return String(q[1])), "tip_"); nghe.append(co_); 
	ok(nghe.all(func(q: Array) -> bool: return q.size() <= 1) and nghe[0] == ["tip_sp"] and nghe[4].is_empty(), "mỗi sáng một câu, hết thì thôi %s" % [nghe]); ok(f.has("tip:doi"), "có hai cự thú thì được nhắc đổi")
	await _sang(2); ok(_it(noi, "tip_").is_empty(), "mấy ngày đầu chưa nói tới hệ khác")

func _cuoi() -> void:
	for on: bool in [false, true]:
		_cong(["trail", "vein", "alpha", "chest"] if on else []); var l: Array = await _sang(46); ok(_co(l, "g9") and _co_dia("tip:g9"), "sáng 46: lời hoàn thành hành trình (công tắc %s)" % on); l = await _lai(); ok(not _co(l, "g9"), "mở lại sáng 46: không nói lại")
