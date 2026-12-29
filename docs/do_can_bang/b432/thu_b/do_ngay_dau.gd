extends "res://tests/test_b43_dinh.gd"
## Gate B: như khai_thac/do_ngay.gd (một người chơi tự chạy cả ngày) nhưng bật dấu chân trong bộ nhớ: đi cứu thú trước rồi mới khai thác, thú đi theo suốt ngày. Ghi thêm số node nằm dưới HuntPoi.
## Tham số: <cự thú> <mau|day> <vùng> <ngày> <lối|-> <sự kiện|-> <bao|vohan> [nhat]. Chạy qua chay_do_ngay.sh (chép vào game/tests rồi gỡ).
func _poi_node() -> int: return 0 if tw.poi == null else 1 + tw.poi.find_children("*", "", true, false).size()
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var ar := OS.get_cmdline_user_args(); var v := int(ar[2]); var c := int(ar[3]); SV = "user://do_ngay_dau.json"; Data.poi.on.trail = true; Progress.store = SaveStore.new(SV); _xoa()
	await _vao(v, ar[0]); var d := Tribe.d()
	if v < 6: _ngay_(v, c)
	else: d.day = 45 + c
	if ar[1] == "day": _day_du()
	d["route"] = "" if ar[4] == "-" else ar[4]; d.erase("event")
	if ar[5] != "-": d["event"] = {"day": Tribe.day(), "kind": ar[5], "got": []}
	var nhanh := ""; for id: String in Data.mounts.items: if nhanh == "" or float(Data.mounts.items[id].speed) > float(Data.mounts.items[nhanh].speed): nhanh = id
	if v > 1: Progress.s.mounts[nhanh] = 5; Progress.s.mount = nhanh
	if Tribe.on("swap"): d["hunter"] = "roc"
	d.erase("trail_on"); Progress.trail_dawn()
	tw._drop_hunt(); tw.at = "back"; tw.cyc.phase = DayCycle.P.MORNING; tw.set_physics_process(true); await get_tree().process_frame; tw.leave(); await sec(0.8); await shut()
	if tw.at != "hunt" or tw.cyc.phase != DayCycle.P.DAY: print("SAI không xuống được đất ", tw.at, " ", tw.cyc.phase); get_tree().quit(1); return
	m.hud.set_process(false); m.hud.set_physics_process(false); p.health.immune = true
	var poi0 := _poi_node(); var dich_thu: String = "" if tw.poi == null else String(tw.poi.q.get("id", "")); var tong_n := _dem()
	for lan in 8:  # đi cứu thú trước
		if tw.poi == null or tw.at != "hunt": break
		var con_: Array = tw.poi.targets().filter(func(q: Dictionary) -> bool: return not bool(q.get("done", false)))
		if con_.is_empty(): break
		var g_: Vector3 = con_[0].p
		for k in 1500:
			await get_tree().physics_frame
			while m.open: m.open.close(); await get_tree().process_frame
			tw._pack_t = 99.0; tw._clear_enemies(); tw._clusters.clear(); p.health.immune = true
			if _xa(p.global_position, g_) < 1.0: break
			if k % 6 == 0:
				var r_ := tw.guide.path(p.global_position, g_); var to_ := (tw.guide.ahead(p.global_position, r_) if r_.size() > 2 else g_) - p.global_position; p.move_input = Vector2(to_.x, to_.z).normalized()
		p.move_input = Vector2.ZERO; await sec(0.8)
	var ghi := 0; for q: Dictionary in tw._nodes: ghi += int(q.amount)
	var kho := Progress.have("wood") + Progress.have("stone") + tw.bag_n(); var dau := _dem(); var dinh := dau; var luc := 0.0; var chuyen := 0; var so_ := tw._nodes.size(); var da := 0; var mon := 0; var het_luc := -1.0; var tong_ := tw.cyc.total; var ket := 0.0; var cu := p.global_position; var chuong := 0; var goal := {}; var i := 0; var hz := 0; var cho := -1.0
	while tw.cyc.phase == DayCycle.P.DAY:
		await get_tree().physics_frame; i += 1
		while m.open: m.open.close(); await get_tree().process_frame; await get_tree().process_frame
		get_tree().paused = false
		if tw.at == "back":
			p.move_input = Vector2.ZERO
			if not tw._busy: chuyen += 1; tw.leave(); await sec(0.5)
			continue
		if tw._busy: continue
		tw._pack_t = 99.0; tw._alpha = true
		if not tw.enemies.is_empty(): tw._clear_enemies()
		tw._clusters.clear()
		if ar[6] == "vohan": tw.bag = {"wood": 0, "stone": 0}
		if i % 10 == 0:
			var x := _dem(); hz = maxi(hz, tw.hazard._hot.size() if tw.hazard else 0)
			if x > dinh: dinh = x; luc = tong_ - tw.cyc.left
		var con: Array = tw._nodes.filter(func(q: Dictionary) -> bool: return int(q.left) > 0)
		if con.is_empty() and het_luc < 0.0: het_luc = tong_ - tw.cyc.left
		var dich := Vector3.INF; var day_ := tw.bag_n() >= Tribe.cap()
		if day_: dich = tw.shell.tail() + Vector3(0, 0, 0.5)
		elif con.is_empty():  # sạch mỏ: đi theo dân tới khi chuông reo, vì cây của dân chỉ tách mảnh khi người chơi ở gần
			var ai := tw.crew.filter(func(q: Variant) -> bool: return is_instance_valid(q)); if ai.is_empty(): p.move_input = Vector2.ZERO; continue
			dich = (ai[0] as Node3D).global_position + Vector3(4.5, 0, 0.0)
			if _xa(p.global_position, dich) < 2.0: p.move_input = Vector2.ZERO; ket = 0.0; continue
		else:
			if "nhat" in ar:  # nhặt đủ đồ vừa rơi rồi mới sang mỏ khác
				if not goal.is_empty() and int(goal.left) <= 0: goal = {}; cho = 0.75
				if cho > 0.0: cho -= 1.0 / 60.0; p.move_input = Vector2.ZERO; continue
				var gan_: Pickup = null
				for x: Pickup in tw._pick: if x.active and not x._pull and x.id in ["wood", "stone"] and _xa(x.global_position, p.global_position) < 6.0 and (gan_ == null or _xa(x.global_position, p.global_position) < _xa(gan_.global_position, p.global_position)): gan_ = x
				if gan_ != null and tw.bag_n() < Tribe.cap(): var t3 := gan_.global_position - p.global_position; p.move_input = Vector2(t3.x, t3.z).normalized() if t3.length() > 0.5 else Vector2.ZERO; continue
				cho = -1.0
			if goal.is_empty() or int(goal.left) <= 0:
				goal = {}; var bd := 1e9
				for q: Dictionary in con:
					var k := _xa(p.global_position, q.p)
					if k < bd: bd = k; goal = q
			dich = goal.p
			if _xa(p.global_position, dich) < 1.5: p.move_input = Vector2.ZERO; ket = 0.0; continue
		if i % 6 == 0:
			var r := tw.guide.path(p.global_position, dich); var to := (tw.guide.ahead(p.global_position, r) if r.size() > 2 else dich) - p.global_position; p.move_input = Vector2(to.x, to.z).normalized()
		ket += 1.0 / 60.0
		if ket > 1.5:
			ket = 0.0
			if _xa(cu, p.global_position) < 0.6 and not day_ and not goal.is_empty(): p.global_position = tw.inside(goal.p + Vector3(1.3, 0, 0.3))  # kẹt góc: nhấc tới nơi, người thật tự lách được
			cu = p.global_position
	for q: Dictionary in tw._nodes: da += int(int(q.left) <= 0); mon += int(q.hits) - maxi(0, int(q.left))
	var cuoi := _dem(); dinh = maxi(dinh, cuoi)
	if Beast.id() != ar[0]: print("SAI đang cưỡi ", Beast.id())
	print("NGAY %s: ngày %d, dài %.0f giây, sức bao %d, %d chuyến về; khai thác hết %d/%d mỏ%s, %d nhát; node đầu ngày %d, ĐỈNH %d (giây %.0f), lúc chuông %d; đĩa lửa cùng lúc %d; cây của dân đã tách mảnh %d/%d; món vào kho và bao %d, ghi trên mỏ %d, dân góp %d, tự hái %d; %s 700" % [" ".join(ar), Tribe.day(), tong_, Tribe.cap(), chuyen, da, so_, "" if het_luc < 0.0 else " (sạch lúc giây %.0f)" % het_luc, mon, dau, dinh, luc, cuoi, hz, tw.work.filter(func(q: Dictionary) -> bool: return (q.n as Harvest)._hinge != null or not (q.n as Harvest)._bits.is_empty()).size(), tw.work.size(), Progress.have("wood") + Progress.have("stone") + tw.bag_n() - kho, ghi, int(tw.crew_got.wood) + int(tw.crew_got.stone), Progress.have("wood") + Progress.have("stone") + tw.bag_n() - kho - int(tw.crew_got.wood) - int(tw.crew_got.stone), "dưới" if dinh < MUC_TIEU else "VƯỢT"]); print("  DAU mục tiêu '%s', node dưới HuntPoi %d lúc xuống đất, %d lúc hết ngày; node cảnh lúc xuống đất %d" % [dich_thu, poi0, _poi_node(), tong_n]); Data.poi.on.trail = false; get_tree().quit()
