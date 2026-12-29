extends "res://tests/test_b43_map.gd"
## Cổng 700 node lúc KHAI THÁC, không chỉ lúc đầu ngày: làng nâng hết trần của vùng, cự thú mặc đủ đồ, người chơi đập hết mỏ và đứng gần nên cây của dân cũng tách mảnh. Mức này người chơi đạt được thật (do_ngay.gd). Không kể quái, như mọi số node trước nay.
## Không tham số: sáu vùng, mọi ngày, mọi lối, mọi sự kiện với cự thú nặng nhất, rồi các cự thú khác đã mở trên bản đồ nặng nhất. Dòng nào CHƯA ĐẠT là chưa đạt thật, không nới 700.
## Có tham số thì chỉ đo: <cự thú> <mau|day> <vùng 1..6> [số ngày sau ngày 45, mặc định 16]. "mau" = làng mẫu như test_b43_map. "stress" là phép thử nhân tạo (mọi cây đá bị đúng một nhát rồi bỏ), người chơi không làm vậy nên không tính vào cổng.
const NANG := ["", "turtle", "turtle", "turtle", "triceratops", "dragon", "deer"]
var ngay6 := 16  # số ngày sau ngày 45 cần đo
var gia := {}  # loại -> [thêm khi bị nhát đầu, thêm khi đã đổ]
func _dem() -> int:
	var n_ := 0; var st: Array = [tw.hunt]
	while not st.is_empty():
		for c: Node in (st.pop_back() as Node).get_children(true): if not c.is_queued_for_deletion() and not c is Enemy: n_ += 1; st.append(c)
	return n_
func _day_du() -> void:  # làng và đồ cự thú nhiều nhất mà vùng này cho phép
	for q: Dictionary in tw._plots:
		if Tribe.opened(q.id): Tribe.st(q.id).lv = Tribe.max_lv(); Tribe.st(q.id).broken = false
	for id: String in Data.tgear.items:
		if Progress.tg_open(id): Progress.s.tgear[id] = 1; Progress.s.tworn[Data.tgear.items[id].slot] = id
func _dung() -> void:
	tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw.at = "hunt"; tw.zone = "hunt"; tw.root = tw.hunt; tw.solids = tw._hsol; tw._fades = tw._hfade; tw._clear_enemies(); await get_tree().process_frame
func _loai(h: Harvest) -> String: return "wood" if h.kind == "wood" else ("quartz" if h.cave else "stone")
func _thu_tu(da_truoc: bool) -> Array:  # đi tới mỏ gần nhất tiếp theo; da_truoc: hết đá mới tới cây (nặng node nhất)
	var con: Array = tw._nodes.duplicate(); var o: Array = []; var at := tw.shell.tail()
	while not con.is_empty():
		var b: Dictionary = con[0]; var bd := 1e9
		for q: Dictionary in con: var k := _xa(at, q.p) + (1000.0 if da_truoc and q.kind == "wood" else 0.0); if k < bd: bd = k; b = q
		o.append(b); con.erase(b); at = b.p
	return o
func _dap(q: Dictionary) -> void:
	p.global_position = q.p + Vector3(1.2, 0, 0.4)
	while int(q.left) > 0: tw._chop(q)
func _yen() -> void:  # chờ cây đổ, đá văng xong
	for i in 100: await get_tree().process_frame
func _do_gia() -> void:  # đo thật mỗi loại cây đá đang có trên bản đồ này
	for q: Dictionary in tw._nodes:
		var k := _loai(q.n)
		if gia.has(k): continue
		var a := _dem(); p.global_position = q.p + Vector3(1.2, 0, 0.4); tw._chop(q); var b := _dem(); _dap(q); await _yen(); gia[k] = [b - a, _dem() - a]
func _tinh() -> Dictionary:
	var x := {"0": _dem(), "mo": tw._nodes.size(), "dan": tw.work.size()}
	for da: bool in [false, true]:
		var tt := _thu_tu(da); var n_: int = x["0"]
		for i in tt.size():
			n_ += int(gia[_loai(tt[i].n)][1])
			for k: int in [25, 50, 75, 100]: if i + 1 == ceili(tt.size() * k / 100.0): x["%d%s" % [k, "d" if da else ""]] = n_
	var w_ := 0; var s := 0
	for q: Dictionary in tw.work: w_ += int(gia[_loai(q.n)][0])
	for q: Dictionary in tw._nodes: s += int(gia[_loai(q.n)][0])
	x["100+dan"] = int(x["100"]) + w_; x["stress"] = int(x["0"]) + s + w_; return x
func _that(x: Dictionary) -> String:  # chặt thật, trả về chỗ lệch với phép cộng
	var l := "" if _dem() == x["0"] else " đầu"; var tt := _thu_tu(true)
	for i in tt.size():
		_dap(tt[i])
		for k: int in [25, 50, 75, 100]:
			if i + 1 != ceili(tt.size() * k / 100.0): continue
			await _yen(); if _dem() != x["%dd" % k]: l += " %dd %d≠%d" % [k, _dem(), x["%dd" % k]]
	for q: Dictionary in tw.work: (q.n as Harvest).hit(q.p + Vector3(1, 0, 0), 9, 9)
	for i in 90: await get_tree().process_frame
	if _dem() != x["100+dan"]: l += " +dân %d≠%d" % [_dem(), x["100+dan"]]
	await _dung()
	for q: Dictionary in tw._nodes: p.global_position = q.p + Vector3(1.2, 0, 0.4); tw._chop(q)
	for q: Dictionary in tw.work: (q.n as Harvest).hit(q.p + Vector3(1, 0, 0), 9, 9)
	if _dem() != x["stress"]: l += " stress %d≠%d" % [_dem(), x["stress"]]
	return "khớp" if l == "" else "LỆCH" + l
func _moi_ngay(v: int, day_: bool, lam: Callable) -> void:  # gọi lam trên từng bản đồ có thể gặp thật của vùng v; vùng 6 là ngày 46–61
	for c in range(1, (int(Tribe.LENS[v - 1]) if v < 6 else ngay6) + 1):
		var d := Tribe.d()
		if v < 6: _ngay_(v, c)
		else: d.day = 45 + c; d.erase("event")
		if Tribe.stage() != v: print("SAI trạng thái ", v, " ", c)
		if day_: _day_du()
		for r: String in ["safe", "danger"] if Tribe.needs_route() else [""]:
			for e: String in ["", "trader", "ruin", "ash"] if r != "" and v != 5 and Tribe.on("event") else [""]:  # Đất Xanh trước khi thắng không có sự kiện
				d["route"] = r; d.erase("event")
				if e != "": d["event"] = {"day": Tribe.day(), "kind": e, "got": []}
				await lam.call("ngày %d %s %s" % [Tribe.day(), r, e])
func _vao(v: int, b: String) -> void:
	if v == 1: await fresh(1, {"bench": 1}, [], 100, 100)
	else: await land(mini(v, 5), 1)
	if v == 6: Tribe.d().flags["won5"] = true
	get_tree().paused = false; Tribe.d()["beast"] = b
	if Beast.id() != b: print("SAI ", b, " chưa mở ở vùng ", v); get_tree().quit(1)
	tw._move_in(); tw.set_physics_process(false); await shut()  # dời cả làng sang đúng con này như lúc người chơi đổi, không chỉ thay hình
func _nang_nhat(v: int, b: String, day_: bool) -> Dictionary:  # {top: số lớn nhất từng mốc, x, ten, d: bản đồ nặng nhất, so: số bản đồ}
	await _vao(v, b); var top := {}; var nang := {"x": {"100+dan": 0}}; var so_ := [0]; gia = {}
	await _moi_ngay(v, day_, func(ten: String) -> void:
		await _dung(); so_[0] += 1
		if tw._nodes.any(func(q: Dictionary) -> bool: return not gia.has(_loai(q.n))): await _do_gia(); await _dung()
		var x := _tinh()
		for k: String in x: if not top.has(k) or x[k] > top[k][0]: top[k] = [x[k], ten]
		if x["100+dan"] > nang.x["100+dan"]: nang.merge({"x": x, "ten": ten, "d": Tribe.d().duplicate(true)}, true))
	Progress.s.rua = nang.d; await _dung(); nang["top"] = top; nang["so"] = so_[0]; return nang
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var ar := OS.get_cmdline_user_args(); SV = "user://test_b43_dinh.json"; Progress.store = SaveStore.new(SV); _xoa(); var t0 := Time.get_ticks_msec()
	if ar.size() >= 3:
		if ar.size() > 3: ngay6 = int(ar[3])
		var o := await _nang_nhat(int(ar[2]), ar[0], ar[1] == "day"); print("KHAI %s %s vùng %s: %d bản đồ, giá %s, %s; chặt thật %s: %s" % [ar[0], ar[1], ar[2], o.so, JSON.stringify(gia), JSON.stringify(o.top), o.ten, await _that(o.x)]); get_tree().quit(); return
	for v in range(1, 7):
		var o := await _nang_nhat(v, NANG[v], true); var kho: String = await _that(o.x); ok(kho == "khớp", "vùng %d, %s: chặt thật từng mỏ khớp phép tính (%s)" % [v, o.ten, kho]); var so2 := {NANG[v]: int(o.top["100+dan"][0])}
		for b: String in Data.beasts.order:
			if b == NANG[v] or not Beast.owned(b): continue
			Tribe.d()["beast"] = b; tw._move_in(); tw.set_physics_process(false); await _dung(); so2[b] = int(_tinh()["100+dan"])
		var cao: int = so2.values().max(); ok(cao < MUC_TIEU, "MỤC TIÊU %d node khi khai thác hết, vùng %d (%d bản đồ, nặng nhất %s): %s, còn dư %d, %s" % [MUC_TIEU, v, o.so, o.ten, so2, MUC_TIEU - 1 - cao, "ĐẠT" if cao < MUC_TIEU else "CHƯA ĐẠT"])
	print("B43_DINH: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)
