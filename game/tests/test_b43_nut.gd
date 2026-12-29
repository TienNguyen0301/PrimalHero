extends "res://tests/test_b43_dinh.gd"
## Test B4.3.2.4: số node của từng loại mục tiêu so với công tắc .4 tắt, đếm theo cách của test_b43_dinh (không kể quái; "0" = lúc đầu ngày, "100+dan" = khai thác hết, dân cũng tách mảnh).
## Tham số: <cự thú> [vùng đầu] [vùng cuối] (trống = cả sáu). "Tắt" là vein, alpha, chest tắt còn trail BẬT: đúng bản .3 có dấu chân, nên chênh lệch chỉ là phần .4 thêm.
const THEM := 30
const DAU_VUNG := {"turtle": 1, "mammoth": 2, "pangolin": 3, "triceratops": 4, "dragon": 5, "deer": 6}

func _bat(co: bool) -> void:
	Data.poi.on.trail = true
	for k: String in ["vein", "alpha", "chest"]: Data.poi.on[k] = co
func _ban(co: bool) -> Dictionary:
	_bat(co); Tribe.d()["today"] = {}; Progress.s.rua.erase("trail_on"); Progress.trail_dawn()
	await _dung()
	if tw._nodes.any(func(q: Dictionary) -> bool: return not gia.has(_loai(q.n))): await _do_gia(); await _dung()
	var x := _tinh(); x["k"] = Tribe.kind_of(String(Tribe.d().route)); x["poi"] = String(tw.poi.q.get("kind", "")) if tw.poi else ""; return x

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var ar := OS.get_cmdline_user_args(); if ar.size() > 0 and ar[0] == "": ar.clear()  # ph_test.sh truyền một tham số rỗng
	var t0 := Time.get_ticks_msec()
	SV = "user://test_b43_nut_%s.json" % "_".join(ar); Progress.store = SaveStore.new(SV); _xoa()
	for b: String in [ar[0]] if ar.size() > 0 else DAU_VUNG.keys():
		var tu := int(ar[1]) if ar.size() > 1 else int(DAU_VUNG[b]); var den := int(ar[2]) if ar.size() > 2 else 6
		var top := {}; var so_ := [0]; var sai_poi: Array = []
		for v in range(maxi(tu, int(DAU_VUNG[b])), den + 1):
			_bat(false); await _vao(v, b); gia = {}
			await _moi_ngay(v, true, func(ten: String) -> void:
				var tat_ := await _ban(false); var bat_ := await _ban(true); so_[0] += 1
				var k: String = bat_.k if bat_.k != "" else "một lối"
				if k != "một lối" and bat_.poi != {"D": "trail", "M": "vein", "R": "chest", "A": "alpha"}[k]: sai_poi.append("%s %s: %s" % [ten, k, bat_.poi])
				if not top.has(k): top[k] = {"dau": 0, "dau_tat": 0, "het": 0, "het_tat": 0, "them": -999, "o": "", "o_them": ""}
				var t: Dictionary = top[k]
				for m_: Array in [["dau", "0"], ["het", "100+dan"]]:
					if int(bat_[m_[1]]) > int(t[m_[0]]): t[m_[0]] = int(bat_[m_[1]]); t["o"] = ten if m_[0] == "het" else t["o"]
					t[m_[0] + "_tat"] = maxi(int(t[m_[0] + "_tat"]), int(tat_[m_[1]]))
					if int(bat_[m_[1]]) - int(tat_[m_[1]]) > int(t.them): t.them = int(bat_[m_[1]]) - int(tat_[m_[1]]); t.o_them = ten)
		for k: String in ["D", "M", "R", "A", "một lối"]:
			if not top.has(k):
				if tu <= int(DAU_VUNG[b]) and den == 6 and not (k == "một lối" and int(DAU_VUNG[b]) == 6): ok(false, "%s: có bản đồ loại %s để đo" % [b, k])
				continue
			var t: Dictionary = top[k]
			print("  SO   %s %s: đầu ngày %d (tắt %d), khai thác hết %d (tắt %d), thêm nhiều nhất trên một bản đồ %+d (%s), nặng nhất %s" % [b, k, t.dau, t.dau_tat, t.het, t.het_tat, t.them, t.o_them, t.o])
			var them: int = maxi(int(t.them), maxi(int(t.dau) - int(t.dau_tat), int(t.het) - int(t.het_tat)))
			ok(them <= THEM, "%s loại %s: .4 thêm %d node (trần %d)" % [b, k, them, THEM])
			ok(int(t.dau) < MUC_TIEU and int(t.het) < MUC_TIEU, "%s loại %s: đầu ngày %d, khai thác hết %d < %d%s" % [b, k, t.dau, t.het, MUC_TIEU, "" if int(t.het_tat) < MUC_TIEU else " (bản tắt .4 cũng đã %d)" % t.het_tat])
		ok(sai_poi.is_empty() and so_[0] > 0, "%s: %d bản đồ đo với mục tiêu đúng loại đã dựng (%d sai: %s)" % [b, so_[0], sai_poi.size(), sai_poi.slice(0, 4)])
	_bat(false); Data.poi.on.trail = false
	print("B43_NUT: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)
