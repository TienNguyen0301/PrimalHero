extends "res://tests/test_rua.gd"
## Test B4.1: thua trùm có đường chuẩn bị thêm, tắt game ở trạng thái nào cũng không bỏ qua trùm và không nhân đôi thưởng,
## không mở lại được bản đồ săn giữa ngày, ghi hỏng thì bản lưu cũ còn nguyên.

var toasts: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b41.json"; Progress.store = SaveStore.new(SV); _xoa()
	Progress.toast.connect(func(t: String, _i: String = "") -> void: toasts.append(t))
	for v in [1, 2, 3, 4]: await _thua(v)
	await _farm_thang(2)
	await _thang_roi_tat(1); await _thang_roi_tat(3)
	await _sap_leu_sau_khi_ha_trum()
	await _luot_cap_cho_chon()
	await _vung5()
	await _tat_mo_lai()
	await _san_lai()
	await _ghi_hong()
	await _luu_mau()
	print("B41: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

# ---------------- đồ nghề ----------------
func _xoa() -> void:
	for e: String in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SV + e))
func dia() -> Dictionary: return SaveStore.new(SV).load_save().data
func dia_prep() -> String:
	var q: Variant = dia().rua.get("prep"); return String(q.s) if q is Dictionary else ""
func vi() -> String: return JSON.stringify([int(dia().wallet.wood), int(dia().wallet.stone), int(dia().wallet.gold), int(dia().wallet.gem), int(dia().wallet.core), dia().weapons, dia().gear])
func ve(t: float = 0.8) -> void: await sec(t); await shut()
func mo_lai() -> void:  # tắt game rồi mở lại: chỉ còn những gì đã ghi xuống đĩa
	if m: m.queue_free()
	get_tree().paused = false; await get_tree().process_frame; await get_tree().process_frame; get_tree().paused = false
	Progress.load_game(); m = TurtleMain.new(); add_child(m); tw = m.tw; w = tw; g = m; p = tw.player; await sec(0.3)
func bam(t: String) -> bool:
	if not m.open: return false
	for b: Button in m.open.find_children("*", "Button", true, false):
		if b.text == t: b.pressed.emit(); return true
	return false
func ngay_trum(v: int) -> void:  # sáng ngày trùm vùng v, Đá Tim còn nằm dưới đất
	var o := BeastTry.make(v); var heart := "heart" if v == 1 else "heart%d" % v; pre = {}
	for k: String in o.rua:
		if k.begins_with("ch"): pre[k] = o.rua[k]
	pre["beast"] = o.rua.get("beast", "turtle"); pre["hunter"] = "roc"; pre["route"] = "safe"; chua = false
	var bl := {}
	for k: String in o.rua.build: bl[k] = o.rua.build[k].lv
	_xoa(); await fresh(int(o.rua.day), bl, o.rua.flags.keys().filter(func(k: String) -> bool: return k != heart), 100, 100); pre = {}
	for id: String in o.weapons: Progress.s.weapons[id] = o.weapons[id]
	Progress.s.wallet.gold = 500; Progress.commit()
func xuong() -> void: Tribe.d().route = "safe"; tw.leave(); await ve(0.9); tw._clear_enemies(); tw._clusters.clear()
func lay_tim() -> void: await xuong(); tw.gain("heart_stone", 1); tw.gain("wood", 7); tw.board(); await ve(0.9)
func vao_dem() -> void: tw.begin_night(); await ve(0.4)
func thua_dem() -> void: tw.tent.health.hit(999999, 1.0, 1.0, false); await sec(TurtleMain.DAWN + 0.5)
func xong_chuong() -> void:  # đi hết đoạn chuyển vùng: lời thoại, ổ quái của Gùm, gặp cự thú, sang ngày
	var day := Tribe.day()
	for i in 40:
		if Tribe.day() != day: break
		if m.open is NestScreen: var q := m.open as NestScreen; q.close(); q.on_pick.call(true)
		elif m.open is ChapterScreen: (m.open as ChapterScreen)._go()
		elif m.open: m.open.close()
		await sec(0.5)
	await ve(1.0)

# ---------------- thua trùm, chuẩn bị thêm ----------------
func _thua(v: int) -> void:
	await ngay_trum(v); var day := Tribe.day(); var c := Tribe.c()
	ok(Tribe.stage() == v and Tribe.want_heart() and Tribe.prep_state() == "", "vùng %d: sáng ngày trùm là ngày bình thường" % v)
	await lay_tim(); ok(dia_prep() == "wait" and dia().rua.flags.has(Tribe.heart_flag()), "vùng %d: Đá Tim về kho là ghi mốc chờ đánh trùm (%s)" % [v, dia_prep()])
	await vao_dem(); ok(dia_prep() == "fight", "vùng %d: vào đêm trùm ghi mốc đang đánh" % v)
	await thua_dem()
	ok(m.open is NightScreen and dia_prep() == "lost", "vùng %d: thua trùm ghi mốc đã thua (%s)" % [v, dia_prep()])
	var texts: Array = m.open.find_children("*", "Button", true, false).map(func(b: Button) -> String: return b.text)
	ok("Đánh lại ngay" in texts and "Chuẩn bị thêm" in texts, "vùng %d: có hai lựa chọn %s" % [v, texts])
	bam("Đánh lại ngay"); await ve(1.0)
	ok(tw.cyc.phase == DayCycle.P.NIGHT and Tribe.boss_night() and Tribe.day() == day and dia_prep() == "retry", "vùng %d: đánh lại ngay vào đúng đêm trùm (%s)" % [v, dia_prep()])
	await thua_dem(); var ch: Array = Tribe.d().flags.keys().filter(func(k: String) -> bool: return k.begins_with("won") or k.begins_with("ch"))
	for i in 3:
		bam("Chuẩn bị thêm"); await ve(1.0)
		ok(tw.cyc.phase == DayCycle.P.MORNING and tw.at == "back" and Tribe.day() == day and Tribe.c() == c and Tribe.stage() == v and Tribe.boss_night(), "vùng %d lần %d: về sáng cùng ngày, trùm vẫn còn" % [v, i + 1])
		ok(dia_prep() == "prep" and int(dia().rua.prep.n) == i + 1 and int(dia().rua.day) == day, "vùng %d lần %d: ghi mốc chuẩn bị (%s, %s)" % [v, i + 1, dia_prep(), dia().rua.prep.get("n")])
		tw.ring_bell(); await ve(3.0); ok(tw.cyc.phase == DayCycle.P.NIGHT and dia_prep() == "retry", "vùng %d lần %d: kéo chuông buổi sáng là đánh sớm (%s)" % [v, i + 1, dia_prep()])
		await thua_dem()
	ok(Tribe.d().flags.keys().filter(func(k: String) -> bool: return k.begins_with("won") or k.begins_with("ch")) == ch, "vùng %d: thua bốn lần không vượt mốc nào" % v)

func _farm_thang(v: int) -> void:
	await ngay_trum(v); await lay_tim(); await vao_dem(); await thua_dem(); var day := Tribe.day()
	var viec := JSON.stringify(Tribe.d().get("tasks", {})); var cua := JSON.stringify(Progress.s.shop)
	bam("Chuẩn bị thêm"); await ve(1.0)
	ok(JSON.stringify(Tribe.d().get("tasks", {})) == viec and JSON.stringify(Progress.s.shop) == cua, "chuẩn bị thêm không làm mới nhiệm vụ, cửa hàng, quà ngày")
	var w0 := Progress.have("wood"); var gd := Progress.have("gold"); var st := Progress.have("stone")
	await mo_lai(); await shut(); await mo_lai(); await shut()
	ok(Progress.have("wood") == w0 and Progress.have("gold") == gd and Progress.have("stone") == st and Tribe.day() == day, "mở lại hai lần lúc chuẩn bị: không thêm quà sáng nào (%d/%d gỗ, %d/%d Vỏ Sò)" % [Progress.have("wood"), w0, Progress.have("gold"), gd])
	await xuong()
	ok(tw.def.has("prep") and not tw._special.has("chest") and not tw._special.has("heart") and tw.crew.is_empty() and tw._nodes.size() >= 6, "bản đồ chuẩn bị: còn mỏ (%d), không rương, không Đá Tim, không dân gom (%d)" % [tw._nodes.size(), tw.crew.size()])
	gd = Progress.have("gold"); tw.count("gather", "wood", 999); tw.count("gather", "stone", 999); tw.count("kill", "any", 999)
	ok(Progress.have("gold") == gd, "không trả thưởng việc ngày lần nữa")
	tw.gain("wood", 9); tw.gain("stone", 8); w0 = Progress.have("wood"); st = Progress.have("stone"); tw.board(); await ve(0.9)
	ok(int(dia().wallet.wood) == w0 + 9 and int(dia().wallet.stone) == st + 8 and dia_prep() == "prep", "đồ mang về được ghi đúng một lần (%d→%d gỗ)" % [w0, int(dia().wallet.wood)])
	await mo_lai(); await shut(); ok(Progress.have("wood") == w0 + 9 and Progress.have("stone") == st + 8 and Tribe.day() == day and Tribe.boss_night(), "mở lại: đồ còn đủ, không nhân đôi, vẫn ngày trùm")
	var up := ""
	for id: String in Data.buildings.order:
		if Tribe.shown(id) and tw.has_plot(id) and Tribe.can_give(id) != "": up = id; break
	var paid := JSON.stringify(Tribe.st(up).paid) if up != "" else ""
	if up != "": Tribe.give(up)
	ok(up != "" and (JSON.stringify(Tribe.st(up).paid) != paid), "nâng được công trình trong lượt chuẩn bị (%s)" % up)
	tw.ring_bell(); await ve(3.0); ok(tw.cyc.phase == DayCycle.P.NIGHT, "kéo chuông đánh boss")
	var gem := Progress.have("gem"); tw.end_night(true); await sec(0.5)
	ok(Tribe.beaten(v) and Tribe.day() == day and dia_prep() == "won" and int(dia().wallet.gem) > gem, "thắng: ghi mốc đã thắng, chưa sang ngày, thưởng đã ghi")
	await xong_chuong(); ok(Tribe.day() == day + 1 and int(dia().rua.day) == day + 1 and not dia().rua.has("prep") and Tribe.stage() == v + 1, "xong chuyển vùng: sang đúng một ngày, hết trạng thái chuẩn bị (ngày %d→%d)" % [day, Tribe.day()])

func _thang_roi_tat(v: int) -> void:
	await ngay_trum(v); await lay_tim(); await vao_dem(); var day := Tribe.day(); tw.end_night(true); await sec(0.3)
	var truoc := vi(); ok(dia_prep() == "won", "vùng %d: tắt ngay sau khi hạ trùm: đĩa đã ghi mốc thắng" % v)
	for i in 2:
		await mo_lai(); await sec(0.5)
		ok(vi() == truoc and Tribe.day() == day and Tribe.beaten(v) and m.open is TurtleTalk, "vùng %d mở lại lần %d: không nhận thưởng trùng, diễn lại đoạn chuyển vùng" % [v, i + 1])
	var gem := Progress.have("gem"); await xong_chuong()
	ok(Tribe.day() == day + 1 and Progress.have("gem") == gem and Tribe.stage() == v + 1 and not Tribe.d().has("prep"), "vùng %d: sang đúng một ngày, không thêm Ngọc trùm" % v)
	await mo_lai(); await shut(); ok(Tribe.day() == day + 1, "vùng %d: mở lại không sang ngày nữa" % v)

func _sap_leu_sau_khi_ha_trum() -> void:  # trùm đã gục mà lều sập trong lúc chờ sang sáng: vẫn là thắng, thưởng trùm chỉ một lần
	await ngay_trum(1); await lay_tim(); await vao_dem(); tw.night_t = 1.4; p.health.immune = true; await sec(3.0)
	ok(tw.boss != null and not tw.boss.health.dead, "trùm đã lên lưng")
	tw.spawn("rock_lizard", TurtleWorld.BACK + Vector3(3, 0, 3))  # còn quái thường thì đêm chưa kết ngay khi trùm gục
	var day := Tribe.day(); tw.boss.health.hit(999999, 1.0, 1.0, false); for i in 3: await get_tree().process_frame
	ok(tw.boss == null and tw.cyc.phase == DayCycle.P.NIGHT, "trùm vừa gục, đêm chưa kết")
	tw.tent.health.hit(999999, 1.0, 1.0, false); await sec(0.5)
	ok(Tribe.beaten(1) and dia_prep() == "won", "hạ trùm rồi lều sập: tính là thắng (%s)" % dia_prep())
	var truoc := vi(); await sec(3.5); ok(vi() == truoc and not (m.open is NightScreen) and Tribe.day() == day, "không có màn thua, không thưởng lần hai")

func _luot_cap_cho_chon() -> void:  # ghi giữa ngày lúc đang chờ chọn nâng cấp: mở lại vẫn còn lượt
	await ngay_trum(1); Progress.pending_levels = 2; Progress.commit(); Progress.pending_levels = 0
	await mo_lai(); ok(Progress.pending_levels == 2, "mở lại còn đủ lượt chọn nâng cấp (%d)" % Progress.pending_levels)
	Progress.pending_levels = 0; await shut(); Progress.commit(); await mo_lai(); ok(Progress.pending_levels == 0, "đã chọn xong và ghi thì không hiện lại")
	await shut()

func _vung5() -> void:
	_xoa(); await land(5, 5); Progress.commit(); var day := Tribe.day()
	ok(Tribe.boss_night() and Tribe.siege() and not Tribe.boss_due(), "vùng 5 đêm trùm thuộc ba đêm liền: không áp luồng mới")
	await vao_dem(); ok(dia_prep() == "", "vùng 5 vào đêm trùm: không ghi mốc chuẩn bị"); await thua_dem()
	var texts: Array = m.open.find_children("*", "Button", true, false).map(func(b: Button) -> String: return b.text) if m.open else []
	ok("Sang ngày mới" in texts and not ("Chuẩn bị thêm" in texts) and not ("Đánh lại ngay" in texts), "vùng 5 thua: như cũ %s" % [texts])
	bam("Sang ngày mới"); await ve(1.2); ok(Tribe.day() == day + 1 and Tribe.siege_n() == 1 and not Tribe.d().has("prep"), "vùng 5: sang ngày, làm lại từ đêm đầu (đêm %d)" % Tribe.siege_n())

# ---------------- tắt game ở từng trạng thái ----------------
func _tat_mo_lai() -> void:
	_xoa(); await land(2, 2); Progress.commit(); var day := Tribe.day(); var g0 := vi()
	await xuong(); tw.gain("wood", 9); tw.board(); await ve(0.9); ok(Progress.have("wood") > int(dia().wallet.wood), "ngày thường: đồ giữa ngày chưa ghi")
	await mo_lai(); await shut(); ok(vi() == g0 and Tribe.day() == day and Tribe.prep_state() == "" and tw.cyc.phase == DayCycle.P.MORNING, "ngày thường: mở lại về đúng sáng đó, không nhân đôi")
	for q: String in ["wait", "fight", "lost", "prep", "retry"]:
		await ngay_trum(2); day = Tribe.day(); await lay_tim()
		if q != "wait": await vao_dem()
		if q in ["lost", "prep", "retry"]: await thua_dem()
		if q in ["prep", "retry"]: bam("Chuẩn bị thêm"); await ve(1.0)
		if q == "retry": tw.ring_bell(); await ve(3.0)
		ok(dia_prep() == q, "đã ghi mốc %s (%s)" % [q, dia_prep()]); var truoc := vi()
		await mo_lai(); await shut()
		ok(vi() == truoc and Tribe.day() == day and Tribe.boss_night() and Tribe.prep_state() == "prep" and tw.cyc.phase == DayCycle.P.MORNING and not Tribe.beaten(2), "tắt ở mốc %s: về sáng cùng ngày, trùm còn, ví nguyên" % q)
		tw.ring_bell(); await ve(3.0); ok(tw.cyc.phase == DayCycle.P.NIGHT and Tribe.boss_night(), "tắt ở mốc %s: vẫn gọi được trùm" % q)

# ---------------- săn lại vô hạn ----------------
func _san_lai() -> void:
	_xoa(); await land(2, 2); Tribe.d().flags["met:mammoth"] = true; Tribe.d().flags[Beast.OPEN.mammoth] = true; Progress.s.wallet.gold = 300; Progress.commit()
	var g0 := vi(); await xuong(); tw.gain("wood", 9); tw.board(); await ve(0.9)
	var h := tw.hunt; var wood := Progress.have("wood"); var bid := Beast.id()
	ok(tw.cyc.phase == DayCycle.P.DAY and not tw.can_rearrange(), "về lưng giữa ngày: không còn dọn làng được")
	toasts.clear(); tw.swap_beast("mammoth"); await ve(1.0)
	ok(Beast.id() == bid and tw.cyc.phase == DayCycle.P.DAY and tw.hunt == h and vi() == g0, "đổi cự thú giữa ngày bị chặn ở logic, bản đồ săn và bản lưu không đổi")
	tw.relay(); await ve(0.5); ok(tw.hunt == h and vi() == g0, "đổi chỗ nhà giữa ngày không ghi bản lưu")
	m._lay(); await sec(0.3); ok(not (m.open is LayScreen), "không mở được màn đổi chỗ giữa ngày"); await shut()
	m.show_screen("turtle"); await sec(0.4); ok(m.open != null and not (m.open as TurtleScreen).can_move, "màn Cự thú: nút dọn làng bị khoá kèm lời giải thích"); await shut()
	await mo_lai(); await shut(); ok(vi() == g0 and Progress.have("wood") == wood - 9, "mở lại: mất chuyến chưa ghi, không cộng dồn")
	Progress.s.rua.erase("lay_free"); var gold := Progress.have("gold"); m._lay(); await sec(0.3); var s := m.open as LayScreen
	var ids: Array = s.ids().filter(func(k: String) -> bool: return Tribe.lv(k) > 0); var cu := JSON.stringify(Beast.lay(Beast.id()))
	s.trade(ids[0], ids[1]); ok(s.changed(), "buổi sáng đổi thử được")
	tw.cyc.phase = DayCycle.P.DAY; s._ok(); await sec(0.3); await shut()
	ok(Progress.have("gold") == gold and JSON.stringify(Beast.lay(Beast.id())) == cu, "hết buổi sáng mới bấm Xong: trả chỗ cũ, không mất phí")
	tw.cyc.phase = DayCycle.P.MORNING; m._lay(); await sec(0.3); s = m.open as LayScreen; s.trade(ids[0], ids[1]); s._ok(); await sec(0.5); await shut()
	ok(Progress.have("gold") == gold - Beast.LAY_COST and int(dia().wallet.gold) == gold - Beast.LAY_COST, "buổi sáng đổi được như cũ, tốn đúng phí")
	tw.swap_beast("mammoth"); await ve(1.0); ok(Beast.id() == "mammoth" and tw.cyc.phase == DayCycle.P.MORNING, "buổi sáng đổi cự thú được")

# ---------------- ghi hỏng ----------------
func _ghi_hong() -> void:
	await ngay_trum(2); await lay_tim(); var truoc := FileAccess.get_file_as_string(SV)
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(SV + ".tmp"))  # chỗ ghi tạm bị chiếm: mọi lần ghi đều hỏng
	toasts.clear(); Progress.s.wallet.wood += 50; var ok_ := Progress.commit()
	ok(not ok_ and FileAccess.get_file_as_string(SV) == truoc, "ghi hỏng: trả về false, bản lưu cũ nguyên từng byte")
	ok(toasts.any(func(t: String) -> bool: return t.begins_with("Chưa ghi được")), "ghi hỏng: có báo cho người chơi")
	await vao_dem(); await thua_dem(); ok(FileAccess.get_file_as_string(SV) == truoc and m.open is NightScreen, "thua trùm khi đĩa hỏng: game vẫn đi tiếp, checkpoint cũ còn")
	await mo_lai(); await shut(); ok(dia_prep() == "wait" and Tribe.boss_night() and Tribe.prep_state() == "prep", "mở lại từ checkpoint cũ: vẫn chờ trùm")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SV + ".tmp")); ok(Progress.commit() and dia_prep() == "prep", "đĩa hết lỗi thì ghi lại được")

# ---------------- bản lưu cũ và 16 bản mẫu ----------------
func _luu_mau() -> void:
	if m: m.queue_free(); m = null
	var l: Array = Array(DirAccess.get_files_at("res://tests/luu_mau")).filter(func(f: String) -> bool: return f.ends_with(".json"))
	ok(l.size() == 16, "đủ 16 bản lưu mẫu (%d)" % l.size())
	for f: String in l:
		_xoa(); FileAccess.open(SV, FileAccess.WRITE).store_string(FileAccess.get_file_as_string("res://tests/luu_mau/" + f))
		var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SV))
		await mo_lai(); var day := int(raw.rua.day); await shut()
		ok(Progress.load_source == "main" and Tribe.day() == day and Tribe.prep_state() == "" and not raw.rua.has("prep") and tw.cyc.phase == DayCycle.P.MORNING, "%s: bản lưu cũ nạp được, không có trạng thái chuẩn bị" % f)
	for bad: Variant in ["lost", 3, {}, {"day": 1}]:
		Progress.s.rua["prep"] = bad; ok(Tribe.prep_state() == "", "trường prep lạ %s: coi như ngày thường" % [bad])
	Progress.s.rua.erase("prep")
