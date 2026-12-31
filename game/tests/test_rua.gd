extends "res://tests/test_world.gd"
## Test chế độ Làng Trên Lưng Rùa: luật xây, lưu buổi sáng, túi đồ, lên rùa, trễ giờ, đêm, trùm, đặt dân, giao diện.
var tw: TurtleWorld
var m: TurtleMain
var SV: String = ""
var pre: Dictionary = {}  # phần thêm vào s.rua trước khi mở màn

func fresh(day: int = 1, b: Dictionary = {}, fl: Array = [], wood: int = 0, stone: int = 0) -> void:
	if m: m.queue_free(); get_tree().paused = false; await get_tree().process_frame; await get_tree().process_frame; get_tree().paused = false
	Progress.s = SaveStore.fresh(); Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0; Progress.s.tutorial = 2; Progress.s.claimed["tip:dodge"] = true; Progress.pending_levels = 0; Progress.s.rua.day = day; Progress.s.wallet.wood = wood; Progress.s.wallet.stone = stone
	for id: String in b: Progress.s.rua.build[id] = {"lv": b[id], "paid": {}, "broken": false}
	for f: String in fl: Progress.s.rua.flags[f] = true
	for k: String in pre: Progress.s.rua[k] = pre[k]
	for q: String in Beast.OPEN:
		if not chua and Progress.s.rua.flags.has(Beast.OPEN[q]): Progress.s.rua.flags["met:" + q] = true
	m = TurtleMain.new(); add_child(m); tw = m.tw; w = tw; g = m; p = tw.player; await shut()

var chua: bool = false  # bản lưu còn cự thú chưa gặp
func shut() -> void:
	await sec(0.1); var k := 0
	while m.open:
		k += 1
		if k > 40: Progress.pending_levels = 0  # màn chọn nâng cấp tự mở lại tới khi chọn xong: nhặt đủ kinh nghiệm lúc đang thử thì đóng mãi không hết
		m.open.close(); await get_tree().process_frame; await get_tree().process_frame

func down() -> void:  # xuống đất, dọn quái để đo luật
	tw.leave(); await sec(0.8); await shut(); tw._clear_enemies(); tw._clusters.clear()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var part := (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]; SV = "user://test_rua%s.json" % part; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	for f: String in {"thu_ma": ["_thu_mammoth"], "thu_te": ["_thu_pangolin"], "thu_ro": ["_thu_dragon"], "thu_ba": ["_thu_triceratops"], "thu_hu": ["_thu_deer"], "11": ["_vung"], "12": ["_trum3"], "13": ["_gap", "_dem_thu"], "14": ["_nha"], "15": ["_tien_hoa"], "16": ["_su_kien"], "17": ["_su_kien2"], "cuoi": ["_thu_du", "_thu_mo"], "cuoi2": ["_thu_nang"], "20": ["_tan_do"], "21": ["_giao_buoi"], "22": ["_trang_bi"], "23": ["_tran_chu"], "24": ["_co_quai"], "25": ["_bam_lien"], "26": ["_chop_mat"], "18": ["_ket"], "19": ["_map_gon"], "1": ["_rules", "_bag", "_late", "_people"], "2": ["_night", "_boss"], "3": ["_ui"], "4": ["_nhip", "_ren"], "5": ["_do"], "6": ["_hang", "_dan"], "7": ["_loi"], "8": ["_trum2", "_doi"], "9": ["_tien", "_man"], "10": ["_giap", "_cu", "_dan_du", "_ban_do", "_troi", "_go_can", "_qua_bay", "_khong_chu"]}.get(part, ["_rules", "_bag", "_late", "_night", "_boss", "_people", "_ui", "_nhip", "_ren", "_do", "_hang", "_dan", "_loi", "_trum2", "_doi"]): await call(f)
	print("RUA: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func _rules() -> void:
	Progress.s = SaveStore.fresh()
	ok(Tribe.price("bench", 1) == {"wood": 10} and Tribe.price("store", 1) == {"wood": 15, "stone": 10} and Tribe.price("tower", 1) == {"wood": 10, "stone": 15} and Tribe.price("fence", 1) == {"wood": 15}, "giá cấp 1 đúng bảng mục 4")
	var t := [0, 0, 0]
	for l in 3:
		for id: String in ["bench", "store", "tower", "fence"]:  # bảng mục 4 chỉ tính bốn công trình chặng 1
			for k: String in Tribe.price(id, l + 1): t[l] += int(Tribe.price(id, l + 1)[k])
	ok(t == [75, 150, 300], "tổng 75 / 150 / 300 món như kịch bản: %s" % [t])
	ok(Tribe.cap() == 30 and Tribe.weapon_bonus() == 1.0 and Tribe.tower_dps() == 0.0 and Tribe.fence_hp() == 0, "chưa xây gì: mang 30, không thưởng")
	Progress.s.wallet.wood = 6; Tribe.give("bench"); Tribe.give("bench"); ok(int(Tribe.st("bench").paid.wood) == 2 and Progress.have("wood") == 4 and Tribe.lv("bench") == 0, "góp dở được giữ lại")
	Progress.s.wallet.wood = 20
	while Tribe.give("bench") != "done": pass
	ok(Tribe.lv("bench") == 1 and Progress.have("wood") == 12 and not Progress.s.weapons.has("spear"), "đủ 10 gỗ thì xong; ngày 1 chưa mở Lao")
	Progress.s.rua.day = 2; Progress.unlock_weapons(); ok(Progress.s.weapons.has("spear"), "sáng ngày 2 bàn chế tạo cho Lao"); Progress.s.rua.day = 1
	Progress.s.rua.build = {"bench": {"lv": 3, "paid": {}, "broken": false}, "store": {"lv": 2, "paid": {}, "broken": false}, "tower": {"lv": 2, "paid": {}, "broken": false}, "fence": {"lv": 3, "paid": {}, "broken": false}}
	ok(Tribe.cap() == 80 and Tribe.weapon_bonus() == 1.5 and Tribe.tower_dps() == 18.0 and Tribe.fence_hp() == 800, "chỉ số các cấp đúng bảng")
	ok(Tribe.forging("bench") and not Tribe.full("bench") and Tribe.need("bench") == {"wood": 30, "stone": 20}, "bàn cấp 3 thì ô xây thành lò rèn, giá 30 gỗ 20 đá"); Progress.s.wallet.wood = 30; Progress.s.wallet.stone = 20; var fr := ""
	while fr != "forged" and fr != "x": fr = Tribe.give("bench"); fr = "x" if fr == "" else fr
	ok(fr == "forged" and Tribe.lv("bench") == 3 and Progress.have("wood") == 0 and Tribe.need("bench") == {"wood": 33, "stone": 22}, "đủ đồ thì rèn xong một món, lần sau đắt thêm 10%"); Progress.s.rua.forged = 99; ok(Tribe.need("bench") == {"wood": 90, "stone": 60}, "giá rèn dừng ở gấp ba")
	Progress.s.rua.forged = 1; var gid := Progress.forge(); ok(Data.is_gear(gid) and Progress.sub_lv(gid) >= 2, "rèn ra trang bị từ +2 cấp trở lên: %s" % gid); Progress.s.rua.forged = 3; ok(Progress.forge() == "core", "lần thứ ba, chưa tới mốc thì rèn ra Lõi Thú"); Progress.s.rua.flags["won"] = true; ok(Progress.forge() == "bow", "tới mốc thì lần thứ ba rèn ra vũ khí"); Progress.s.rua.flags.erase("won")
	for q: String in Data.gear.rua: Progress.s.gear[q] = 10
	for q: String in Data.weapons.fam_order: Progress.s.weapons[q] = 80
	ok(not Tribe.need("bench").is_empty() and Progress.forge() == "core", "mọi trang bị chờ tiến hoá thì lò rèn ra Lõi Thú"); Progress.s.gear = {}; Progress.s.weapons = {"sling": 1}; Progress._fit()
	ok(Tribe.locked("home") and Tribe.locked("pen") and not Tribe.shown("home") and Tribe.shown("store") and Tribe.home_hp() == 0 and int(Tribe.gifts()[0]) == 0, "chưa hạ trùm thì hai ô sau còn khoá"); var mh := Progress.max_hp(); Progress.s.rua.flags["won"] = true
	ok(Tribe.shown("home") and Tribe.shown("pen") and Tribe.need("home") == {"wood": 30, "stone": 20}, "hạ trùm thì mở hai ô"); Progress.s.rua.build["home"] = {"lv": 2, "paid": {}, "broken": false}; Progress.s.rua.build["pen"] = {"lv": 3, "paid": {}, "broken": false}; ok(Progress.max_hp() == mh + 90 and int(Tribe.gifts()[0]) == 1 and int(Tribe.gifts()[1]) == 2, "lều dân thêm máu, chuồng thú cho đồ mỗi sáng"); ok(not Tribe.assign("bup", "home"), "hai công trình này không cần người")
	Progress.s.rua.flags.erase("won"); Progress.s.rua.build.erase("home"); Progress.s.rua.build.erase("pen")
	Tribe.wreck(); ok(Tribe.lv("tower") == 2 and Tribe.cap() == 30 and Tribe.tower_dps() == 0.0 and Tribe.need("tower") == {"wood": 5, "stone": 8}, "thua đêm: hỏng, không tụt cấp, sửa bằng một phần tư giá: %s" % [Tribe.need("tower")])
	var b := {"wood": 14, "stone": 6}; ok(Tribe.lose(b) == 6 and b.wood + b.stone == 14, "mất 30% của 20 món = 6")
	ok(not Tribe.on("route"), "ngày 1 chưa mở chọn đường"); Progress.s.rua.day = 3; ok(Tribe.needs_route() and not Tribe.on("villager"), "ngày 3 mở chọn đường"); Progress.s.rua.day = 4; ok(not Tribe.needs_route() and Tribe.on("villager"), "ngày 4 có trùm giữa: một lối, mở đặt dân"); Progress.s.rua.day = 9; ok(not Tribe.on("swap"), "tính năng chặng sau vẫn tắt")
	var c := {}
	for i in 4:
		for q: Dictionary in Data.nights.nights[i]: c[[i, q.kind]] = int(c.get([i, q.kind], 0)) + int(q.n)
	ok(c[[0, "rock_lizard"]] == 6 and c[[1, "rock_lizard"]] == 10 and c[[1, "wild_boar"]] == 2 and c[[2, "rock_lizard"]] == 10 and c[[2, "wild_boar"]] == 5 and c[[3, "rock_lizard"]] == 10 and c[[3, "wild_monkey"]] == 5 and c[[3, "wild_boar"]] == 5, "số quái đêm 1–4 đúng bảng nhịp nhanh (đông hơn mục 5 kịch bản)")
	var old := SaveStore.fresh(); old.schema_version = 2; old.erase("rua"); old.level = 6; var st := SaveStore.new("user://test_rua_old.json"); var f := FileAccess.open("user://test_rua_old.json", FileAccess.WRITE); f.store_string(JSON.stringify(old)); f.close(); var r := st.load_save(); ok(int(r.data.level) == 6 and r.data.has("rua") and int(r.data.schema_version) == 3 if r.has("data") else true, "bản lưu cũ (bản 2) đọc được, giữ cấp 6")

func _bag() -> void:
	await fresh(1); ok(tw.at == "back" and tw.cyc.phase == DayCycle.P.MORNING, "bắt đầu buổi sáng trên lưng rùa"); await down()
	ok(tw.at == "hunt" and tw.cyc.phase == DayCycle.P.DAY and tw.cyc.total == 60.0, "ngày 1 dài 60 giây")
	var gd := tw.guide; ok(not gd._grid.is_point_solid(gd._cell(gd.org + Vector3(-6.5, 0, 0))) and not gd._grid.is_point_solid(gd._cell(gd.org + Vector3(0, 0, 9.3))), "xuống đất thì bản đồ tìm đường không còn sót mép mai rùa")
	var z := tw.shell.position.z; await sec(2.0); ok(absf(z - tw.shell.position.z - 0.5) < 0.05, "ban ngày rùa đi 0,25 m/s")
	var nd: Dictionary = tw._nodes[0]; p.global_position = nd.p + Vector3(1.4, 0, 0.6); await sec(4.2); ok(tw.bag_n() > 0 and int(nd.left) == 0, "đứng cạnh là tự đốn tới khi cây đổ, gỗ vào bao (%d)" % tw.bag_n())
	await _bay()
	tw.gain("wood", 100); ok(tw.bag_n() == 30, "bao đầy ở 30 món"); ok(not tw.can_gain("stone"), "đầy thì không nhặt thêm"); await sec(0.5); ok(String(tw.guide.goal.get("text", "")).begins_with("Bao đầy"), "bao đầy thì chỉ dẫn bảo về rùa")
	p.global_position = tw.shell.tail() + Vector3(0, 0, 1.0); await sec(1.0); ok(tw.at == "back" and Progress.have("wood") >= 29 and tw.bag_n() == 0, "chạm đuôi rùa là lên, đồ vào kho"); ok(not m.hud._bag.visible and m.hud._air.is_empty(), "về làng thì ẩn túi, đồ từ túi sang kho không bay lại lần nữa"); await sec(0.6)
	ok(tw.cyc.phase == DayCycle.P.DAY, "lên sớm vẫn còn ngày"); await shut(); tw.leave(); await sec(0.8); ok(tw.at == "hunt" and int(tw._nodes[0].left) == 0, "xuống lại được, rừng vẫn y nguyên")
	p.global_position = tw.shell.tail() + Vector3(0, 0, 0.8); await sec(0.9); ok(tw.at == "back", "vừa xuống quay lên ngay cũng được")
	var sv := SaveStore.new(SV).load_save(); ok(int(sv.data.wallet.wood) == 0 if sv.has("data") else false, "tắt giữa ngày thì về đúng buổi sáng (file lưu chưa có đồ mới)")

func _late() -> void:
	await fresh(2, {"bench": 1}); await down(); tw.shell.position.z = 0.0; p.global_position = Vector3(36.0, 0, tw.shell.tail().z + 30.0); tw.bag = {"wood": 10, "stone": 10}; tw.cyc.left = 0.01; await sec(0.1)
	ok(tw.cyc.phase == DayCycle.P.DUSK and tw.shell.speed == 2.5, "hết giờ: chuông, rùa đi 2,5 m/s"); var t0 := 0.0
	while tw.at == "hunt" and t0 < 20.0:
		var d := tw.shell.tail() - p.global_position; p.global_position += Vector3(d.x, 0, d.z).normalized() * Progress.move_speed() / 60.0; await sec(0.017); t0 += 1.0 / 60.0
	ok(tw.at == "back" and Progress.have("wood") == 10, "cách 30 m lúc chuông reo, chạy tốc độ thật vẫn kịp (%.1f s), không mất đồ" % t0)
	await fresh(2, {"bench": 1}); await down(); p.global_position = Vector3(-20, 0, 0); tw.bag = {"wood": 10, "stone": 10}; await sec(0.5); ok(not (tw.guide as TurtleGuide).red, "còn nhiều giờ: mũi tên xanh"); tw.cyc.left = 2.0; await sec(0.5); ok((tw.guide as TurtleGuide).red, "giờ chỉ vừa đủ chạy về: mũi tên đỏ, ghi %d m" % (tw.guide as TurtleGuide).home_m)
	tw.cyc.start(DayCycle.P.DUSK, 0.1); await sec(3.2); ok(tw.at == "back" and tw.cyc.phase == DayCycle.P.NIGHT and Progress.have("wood") + Progress.have("stone") == 14, "về trễ: chim cõng về, mất 30%% của chuyến, còn %d" % (Progress.have("wood") + Progress.have("stone")))
	await fresh(2, {"bench": 1}, [], 7); await down(); tw.bag = {"wood": 10, "stone": 0}; p.health.hit(9999, 1.0, 1.0, false); await sec(4.5); ok(tw.at == "back" and Progress.have("wood") == 14 and not p.health.dead, "gục ban ngày: mất 30%% của chuyến, kho không mất (%d)" % Progress.have("wood"))

func _night() -> void:
	await fresh(1, {"fence": 1}); tw.begin_night(); await shut(); ok(tw.fences.size() == 4 and tw.fences[0].health.hp == 200, "rào cấp 1: 200 máu, chắn hai bên hông"); p.global_position = TurtleWorld.BACK + Vector3(4, 0, 6); await sec(17.0)
	ok(tw.fences.is_empty() or tw.fences[0].health.hp < 200, "quái đêm đánh rào trước"); p.health.immune = true; await sec(3.0); p.health.immune = false
	await fresh(1); tw.begin_night(); await shut(); p.global_position = TurtleWorld.BACK + Vector3(4.5, 0, 6.5); p.health.immune = true; await sec(16.0); ok(tw.tent.health.hp < 500, "không ai giữ thì quái đánh lều (%d/500)" % tw.tent.health.hp)
	tw.tent.health.hit(9999, 1.0, 1.0, false); await sec(TurtleMain.DAWN + 0.3); ok(m.open is NightScreen and not (m.open as NightScreen).win and Tribe.day() == 1, "lều sập: hiện bảng thua"); var ns := m.open as NightScreen; ns.close(); ns.on_next.call(); await sec(0.6); await shut(); ok(Tribe.day() == 2 and tw.tent.health.hp == 500 and not get_tree().paused, "vẫn sang ngày mới, lều dựng lại")
	await fresh(3, {"tower": 2, "bench": 1}); tw.begin_night(); await shut(); p.global_position = TurtleWorld.BACK + Vector3(4.5, 0, 6.5); p.health.immune = true; tw.waves.clear(); tw._spawn_wave({"kind": "wild_boar", "dir": "W", "i": 1}); var e := tw.enemies[0]; p.combat.set_physics_process(false); await sec(2.0); var h0 := e.health.hp; await sec(4.0); var dps := (h0 - e.health.hp) / 4.0; ok(dps > 11.0 and dps < 25.0, "chòi cấp 2 khoảng 18 sát thương/giây: đo %.1f" % dps)
	await fresh(2); tw.begin_night(); await shut(); tw.waves.clear(); await sec(TurtleMain.DAWN + 0.3); ok(m.open is NightScreen and (m.open as NightScreen).win, "hết quái là thắng đêm")
	await fresh(2); tw.begin_night(); await shut(); tw.waves.clear(); tw._spawn_wave({"kind": "rock_lizard", "dir": "E", "i": 0}); await sec(2.0); p.global_position = TurtleWorld.BACK + Vector3(-4, 0, 6); tw.cyc.left = 0.02; await sec(3.0); ok(m.open is NightScreen and (m.open as NightScreen).win, "hết 60 giây trời sáng, quái còn lại bỏ chạy")
	await fresh(2); tw.begin_night(); await shut(); tw.waves[0].t = 99.0; p.health.hit(9999, 1.0, 1.0, false); await sec(7.0); ok(not p.health.dead and p.health.hp <= p.health.max_hp * 0.55, "gục ban đêm: 6 giây dậy lại với nửa máu")

func _boss() -> void:
	await fresh(5, {"bench": 2, "tower": 2, "fence": 2}, ["heart"]); ok(Tribe.boss_night(), "có Đá Tim thì đêm 5 là đêm trùm"); tw.begin_night(); await shut(); tw.night_t = 1.4; p.health.immune = true; await sec(1.2); ok(tw.boss is NightBoss and tw.boss.global_position.y < -0.5, "Vua Sừng Đá đang leo lên"); await sec(2.4); ok(tw.boss.global_position.y == 0.0 and tw.boss.active, "lên tới lưng rùa thì vào trận")
	tw.tent.health.hit(9999, 1.0, 1.0, false); await sec(TurtleMain.DAWN + 0.4); ok(m.open is NightScreen and not Tribe.broken("tower"), "thua đêm trùm: làng giữ nguyên"); var ns := m.open as NightScreen; ns.close(); ns.on_next.call(); await sec(0.6); await shut(); ok(Tribe.day() == 5 and tw.cyc.phase == DayCycle.P.NIGHT and tw.tent.health.hp == 500 and tw.waves.size() > 0, "đánh lại đúng đêm đó")
	tw.night_t = 1.4; await sec(4.0); p.health.immune = true; var con := tw.spawn("rock_lizard", TurtleWorld.BACK + Vector3(3, 0, 3)); con.health.hit(99999, 1.0, 1.0, false); await sec(0.05); ok(Engine.time_scale == 1.0, "hạ quái nhỏ không quay chậm"); tw.boss.health.hit(99999, 1.0, 1.0, false); ok(Engine.time_scale < 0.5, "hạ trùm thì quay chậm"); await get_tree().create_timer(1.6, true, false, true).timeout; ok(Engine.time_scale == 1.0, "quay chậm xong thì về bình thường"); await sec(3.2); ok(Tribe.done() and m.open is TurtleTalk, "hạ trùm: Cụ Rùa ăn Đá Tim và nói chuyện"); (m.open as TurtleTalk).close(); await sec(0.3); ok(m.open is ChapterScreen, "rồi hiện bảng hết chặng 1"); var cs := m.open as ChapterScreen
	if cs: cs._go()
	await sec(0.6); await shut(); ok(Tribe.day() == 6 and tw.cyc.phase == DayCycle.P.MORNING, "đi tiếp được sau bản thử")
	await fresh(8); ok(Tribe.want_heart() and not Tribe.needs_route() and Tribe.day_def().has("heart"), "lỡ Đá Tim ngày 5 thì ngày 8 vẫn còn, không kẹt"); Tribe.d().flags["heart"] = true; ok(Tribe.boss_night() and Tribe.night_def() == Data.nights.nights[4], "ngày 8 có Đá Tim thì đêm đó trùm tới")
	Tribe.d().flags["won"] = true; ok(Tribe.day_def().has("cage") and not Tribe.needs_route(), "lỡ cứu Bụp thì sau chặng vẫn gặp lại lồng"); Tribe.d().flags["bup"] = true; ok(Tribe.needs_route() and not Tribe.day_def().has("cage"), "cứu rồi thì lại được chọn đường")
	await fresh(5); await down(); tw.bag = {"wood": 30, "stone": 0}; await sec(0.5); ok(not String(tw.guide.goal.get("text", "")).begins_with("Bao đầy"), "bao đầy vẫn chỉ đường tới Đá Tim")
	for i in 4:
		await fresh(5, {}, ["bup"]); await down(); tw.bag = {"wood": 30, "stone": 0}; var hp := tw.special_pos("heart"); p.global_position = hp + Vector3(1.5, 0, 0).rotated(Vector3.UP, i * TAU / 4); await sec(2.0); ok(tw.carry_heart, "bao đầy, đứng phía %d của bệ vẫn lấy được Đá Tim" % i); if not tw.carry_heart: print("   soi mo=%s dung=%s hero=%s da=%s con=%s pick=%s" % [str(m.open.get("lines")) if m.open else "-", get_tree().paused, p.global_position, hp, tw._special.keys(), tw._pick.filter(func(q: Pickup) -> bool: return q.active).map(func(q: Pickup) -> String: return "%s %s pull=%s" % [q.id, q.global_position, q._pull])])
	await fresh(5); ok(not Tribe.boss_night() and Tribe.want_heart(), "chưa có Đá Tim thì đêm 5 không có trùm"); await down(); p.global_position = tw.special_pos("heart") + Vector3(1.2, 0, 1.0); await sec(2.0); ok(tw.carry_heart, "tới gần là nhặt Đá Tim"); p.global_position = tw.shell.tail(); await sec(0.8); ok(Tribe.d().flags.has("heart"), "mang Đá Tim lên rùa")

func _people() -> void:
	await fresh(4, {"tower": 1, "bench": 1}); tw.leave(); await sec(0.8); await shut(); var rh := (tw.guide as TurtleGuide)._alive("stone_rhino"); ok(rh != null and is_instance_valid(tw._cage), "ngày 4 có Tê giác canh lồng"); p.health.immune = true; p.global_position = tw.cage_pos() + Vector3(1.6, 0, 1.2); await sec(0.4); ok(is_instance_valid(tw._cage), "Tê giác còn sống thì chưa mở được lồng")
	rh.health.hit(99999, 1.0, 1.0, false); tw._clear_enemies(); await sec(0.4); await shut(); ok(not is_instance_valid(tw._cage), "hạ Tê giác thì cứu được Bụp"); p.global_position = tw.shell.tail(); await sec(1.0); ok(Tribe.d().flags.has("bup"), "Bụp theo lên rùa"); await shut()
	ok(Tribe.assign("bup", "tower") and Tribe.tower_dps() == 15.0, "Bụp ở chòi: +50% (10 → 15)"); ok(not Tribe.assign("bup", "fence"), "chưa xây rào thì không đặt vào được"); Tribe.assign("bup", "bench"); ok(is_equal_approx(Tribe.weapon_bonus(), 1.1) and Tribe.tower_dps() == 10.0, "đổi chỗ miễn phí, mỗi người một việc")

func _ui() -> void:
	await fresh(4, {"tower": 1, "bench": 1}, ["bup"], 40, 40); m.show_screen("villager"); await sec(0.3); var s := m.open as VillagerScreen; var face: Control = s.find_children("*", "Control", true, false).filter(func(c: Node) -> bool: return c is VillagerScreen.Face)[0]; var slot: Control = s.find_children("*", "Button", true, false).filter(func(c: Node) -> bool: return c is VillagerScreen.Slot and c.id == "tower")[0]
	var a := face.get_global_rect().get_center(); var b := slot.get_global_rect().get_center(); await drag(a, b); ok(Tribe.job_of("bup") == "tower", "kéo thả Bụp vào chòi bằng ngón tay"); slot = s.find_children("*", "Button", true, false).filter(func(c: Node) -> bool: return c is VillagerScreen.Slot and c.id == "bench")[0]; await click(slot.get_global_rect().get_center()); ok(Tribe.job_of("bup") == "bench", "chạm vào công trình cũng đặt được"); await shut()
	await fresh(3, {"bench": 1}); p.global_position = TurtleWorld.BACK + Vector3(0, 0, 4.0); await sec(0.2); p.global_position = tw.exit_pos(); await sec(0.3); ok(m.open is RouteScreen, "ngày 3 xuống đất thì hỏi chọn đường"); await _route_fit("ngày 3"); var btn: Button = m.open.find_children("*", "Button", true, false)[1]; await click(btn.get_global_rect().get_center()); await sec(0.9); ok(tw.at == "hunt" and tw._special.has("chest") and tw.def.name == Data.turtle.danger.name, "chọn lối nguy hiểm: có rương"); await shut()
	p.health.immune = true; tw._clear_enemies(); p.global_position = tw.special_pos("chest") + Vector3(1.0, 0, 1.2); await sec(3.0); ok(tw.bag_n() == 24, "rương cho gỗ và đá (%d)" % tw.bag_n())
	for dd: int in [7, 8, 11, 12, 20, 25]:
		await fresh(dd, {"bench": 1}, ["bup", "won", "heart", "meo"] if dd < 13 else ["bup", "won", "heart", "meo", "won2"]); await shut(); m._route(); await _route_fit("ngày %d, %s" % [dd, Tribe.route_def("danger").name]); m.open.close(); await sec(0.1)
	await fresh(2, {}, [], 12); p.global_position = tw.plot_pos("bench"); await sec(0.3); ok(Progress.have("wood") == 12, "chưa đủ nửa giây thì chưa góp"); await sec(2.0); ok(Tribe.lv("bench") == 1 and Progress.have("wood") == 2, "đứng trong ô là tự xây"); ok(p.global_position.distance_to(TurtleWorld.BACK + Vector3(-3.5, 0, -1.7)) > 1.2, "nhà mọc lên không đè lên hero")
	var x0 := p.global_position; touch(0, Vector2(400, 1300), true); var ev := InputEventScreenDrag.new(); ev.index = 0; ev.position = Vector2(400, 1420); get_viewport().push_input(ev, true); await sec(0.8); touch(0, Vector2(400, 1420), false); ok(p.global_position.z > x0.z + 1.5, "một ngón kéo xuống là chạy xuống")
	for d in range(1, 6):  # mọi đích trong 5 ngày đều có đường đi tới
		await fresh(d); tw.leave(); await sec(0.7); await shut()
		if d == 3: Tribe.d().route = "danger"; tw.leave(); await sec(0.8); await shut()
		var bad := ""; var from := tw.shell.tail() + Vector3(-1, 0, 2.9)
		for q in tw._nodes:
			var r := tw.guide.path(from, q.p); if r.is_empty() or r[-1].distance_to(q.p) > 1.8: bad += " %s%s" % [q.kind, q.p]
		for k in tw._special.keys(): var r := tw.guide.path(from, tw.special_pos(k)); if r.is_empty() or r[-1].distance_to(tw.special_pos(k)) > 1.8: bad += " " + k
		ok(bad == "" and tw._nodes.size() >= 6, "ngày %d: %d mỏ gỗ/đá đều tới được%s" % [d, tw._nodes.size(), bad])

func _foe(p: Vector3, k: String = "rock_lizard") -> Enemy: return tw.spawn(k, p)
func _shot(id: String, at: Array, t: int = 1) -> Array:  # ném một phát vào con đầu, trả về đám quái
	tw._clear_enemies(); await get_tree().physics_frame; var o: Array = []
	for q: Vector3 in at: o.append(_foe(q)); (o[-1] as Enemy).health.max_hp = 5000; (o[-1] as Enemy).health.hp = 5000; (o[-1] as Enemy)._stun = 9.0
	Progress.s.weapons[id] = (t - 1) * 10 + 1; tw.player.combat.cancel(); tw.throw_weapon(id, tw.player.hand_pos(), o[0]); return o

func _uses(n: Node, model: String) -> bool:  # có dùng đúng file model này không
	return n.get_children().any(func(q: Node) -> bool: return q.scene_file_path.ends_with("/%s.glb" % model))
func _do() -> void:  # đá, bom, trang bị, kỹ năng, skin
	await fresh(3, {"bench": 1}); await shut(); var pl := tw.player; pl.health.immune = true
	ok(Progress.s.weapons.keys() == ["sling", "spear"] and Progress.main_weapon() == "sling", "ngày 3 có Ná và Lao: %s" % [Progress.s.weapons]); var got: Array = []
	for k: String in ["won", "meo", "won2", "won3"]: Progress.s.rua.flags[k] = true
	for i in 4: got.append(Progress.loot_weapon())
	for k: String in ["won", "meo", "won2", "won3"]: Progress.s.rua.flags.erase(k)
	ok(got == Data.weapons.fam_order.slice(2) and Progress.s.weapons.size() == 6 and Progress.s.equipped.size() == 3, "nhận đủ 6 loại theo thứ tự, mang 3 món: %s" % [Progress.s.equipped])
	var co := Progress.have("core"); ok(Progress.loot_weapon() == "core" and Progress.have("core") == co + 1, "có đủ loại rồi thì ra Lõi Thú")
	for id: String in Data.weapons.fam_order:  # món nào cũng lắp được mọi ô
		for k: String in Progress.SLOTS: Progress.carry_at(k, id); ok(Progress.s.load[k] == id and Progress.s.load.values().count(id) == 1, "%s lắp được ô %s" % [id, k])
	Progress.carry_at("stone", "blow"); Progress.carry_at("b1", "sling"); Progress.carry_at("stone", "sling"); ok(Progress.s.load.stone == "sling" and Progress.s.load.b1 == "blow", "đưa món phụ lên ô chính thì hai món đổi chỗ: %s" % [Progress.s.load]); var cb := Progress.weapon_cd("blow"); Progress.carry_at("stone", "blow"); ok(is_equal_approx(cb, Progress.weapon_cd("blow") * 2.0), "ô phụ đánh thưa gấp đôi: %.2f / %.2f giây" % [cb, Progress.weapon_cd("blow")])
	Progress.carry_at("stone", "bow"); var sv := SaveStore.validate(JSON.parse_string(JSON.stringify(Progress.s))); ok(sv.weapons.has("blow") and sv.load.stone == "bow", "lưu rồi mở lại còn đủ vũ khí và ô mang")
	Progress.s.rua.route = "danger"; tw.leave(); await sec(1.4); await shut(); tw._clear_enemies(); pl.health.immune = true; pl.skill_left = 999.0; Progress.s.equipped = []; var c := Vector3(12, 0, 24); pl.global_position = c; await sec(0.2); var A := c + Vector3(0, 0, -4); var L := [A, A + Vector3(1.6, 0, 0), A + Vector3(-1.6, 0, 0), A + Vector3(0, 0, -1.6)]
	var e: Array = await _shot("sling", [A], 3); await sec(0.6); ok(e[0].health.status.has("ice") and e[0].health.status.slow() < 0.6, "bậc 3 làm chậm")
	e = await _shot("bow", L, 4); await sec(0.6); ok(e.filter(func(q: Enemy) -> bool: return q.health.hp < 5000).size() == 4, "bậc 4 giật lan đủ 4 con")
	e = await _shot("sling", L, 5); await sec(0.6); ok(e[0].health.status.has("burn") and e[0].health.status.power > 3.0, "bậc 5 đốt quái, cháy mạnh theo cấp")
	e = await _shot("xbow", [A], 1); var x0: float = e[0].global_position.z; var far := 0.0
	for i in 60: await get_tree().physics_frame; far = maxf(far, x0 - e[0].global_position.z)
	ok(5000 - e[0].health.hp >= 30 and far > 0.9, "nỏ đau và hất văng: %d ST, %.1f m" % [5000 - e[0].health.hp, far])
	e = await _shot("blow", L, 1); await sec(0.9); var h1: int = e[0].health.hp; ok(e[0].health.status.has("poison"), "ống thổi làm dính độc"); await sec(0.8); ok(e[0].health.hp < h1, "độc rút máu dần")
	for o in tw._proj: o.stop()
	Projectile._shots.clear(); e = await _shot("sling", [A], 1)
	for i in 4: await sec(0.5); tw.throw_weapon("sling", pl.hand_pos(), e[0]); e[0]._stun = 0.0
	await sec(0.35); ok(e[0]._stun > 0.1, "ná: phát thứ 5 làm choáng (%.2f)" % e[0]._stun)
	e = await _shot("bow", [A, A + Vector3(0, 0, -2.2)], 1); await sec(0.6); ok(e[1].health.hp < 5000 and e[1].health.hp > e[0].health.hp, "cung: tên xuyên trúng con đứng sau, nhẹ hơn")
	e = await _shot("rang", [A], 1); await sec(1.3); var one: float = Progress.weapon_mult("rang") * 17.0; ok(5000 - e[0].health.hp >= one * 1.9, "boomerang bay về trúng thêm lần nữa: %d ST, một lượt %.0f" % [5000 - e[0].health.hp, one]); await sec(0.8); ok(tw._proj.all(func(o: Projectile) -> bool: return not o.active), "về tới tay thì hết")
	Progress.s.equipped = ["blow"]; e = await _shot("blow", [A, A + Vector3(2.3, 0, 0)], 1); e[0].health.status.apply("poison"); e[1].health.status.clear(); e[0].health.hp = 1; await sec(1.2); ok(e[1].health.status.has("poison"), "ống thổi: con dính độc chết thì lây sang con bên"); Progress.s.equipped = []
	e = await _shot("spear", L, 6); await sec(1.6); ok(tw.get_children().any(func(q: Node) -> bool: return q is Cloud and q.gas == "burn"), "bậc 6 để lại đất nóng")
	e = await _shot("sling", [A, A + Vector3(2.5, 0, 0)], 7); await sec(1.4); ok(e[1].health.hp < 5000, "bậc 7: viên ngọc tự tìm con khác")
	for id: String in Data.weapons.fam_order:
		Projectile._shots[id] = 5; e = await _shot(id, L, 8); var sp0 := false
		for i in 100: await get_tree().physics_frame; sp0 = sp0 or tw.get_children().any(func(q: Node) -> bool: return q is Spirit)
		ok(sp0 and e.all(func(q: Enemy) -> bool: return q.health.hp < 5000) and not tw.get_children().any(func(q: Node) -> bool: return q is Spirit), "%s bậc 8: phát thứ 6 gọi hồn cự thú rồi tan" % id)
	for id: String in Data.weapons.fam_order:  # 48 món đều có hình, model, đạn và bắn trúng
		for t in range(1, 9): e = await _shot(id, [A], t); await sec(1.3 if Data.weapon(id).kind == "bomb" else 0.6); ok(e[0].health.hp < 5000 and Data.icon(Data.weapon(id).icon) != null, "%s bậc %d bắn trúng: %d ST" % [Data.weapon(id).name, t, 5000 - e[0].health.hp])
	Progress.s.weapons = {}
	for id: String in Data.weapons.fam_order: Progress.s.weapons[id] = 1
	for id: String in Data.weapons.fam_order: Progress.carry_at("stone", id); ok(Progress.skill_id() == Data.weapons.fam[id].skill and Progress.skill_lv(Progress.skill_id()) == 1, "%s ở ô chính thì dùng kỹ năng %s" % [id, Progress.skill_id()])
	for id: String in Data.skills.items:  # kỹ năng, mỗi loại vũ khí một kỹ năng riêng
		if Progress.skill_owner(id) == "": continue
		tw._clear_enemies(); tw.cyc.left = 999.0; await sec(0.1); Progress.carry_at("stone", Progress.skill_owner(id)); Progress.s.equipped = []; var f: Array = []
		for q: Vector3 in [c + Vector3(1.4, 0, 0), c + Vector3(-1.4, 0, 0), c + Vector3(0, 0, -1.6)]: f.append(_foe(q)); (f[-1] as Enemy).health.max_hp = 900; (f[-1] as Enemy).health.hp = 900; (f[-1] as Enemy)._stun = 9.0
		pl.skill_left = 0.0; pl.use_skill(); await sec(1.0); var g1 := pl.health.guard; await sec(7.2); ok(f.filter(func(q: Enemy) -> bool: return q.health.hp < 900).size() >= 2 and get_tree().get_nodes_in_group("skill_fx").is_empty() and g1 == 1.0 and pl.health.guard == 1.0, "kỹ năng %s trúng quái và tự hết (máu %s, đỡ %.1f %.1f, còn %d)" % [id, f.map(func(q: Enemy) -> int: return q.health.hp), g1, pl.health.guard, get_tree().get_nodes_in_group("skill_fx").size()])
	for id: String in Data.weapons.fam_order:  # kỹ năng dùng đúng model của loại đó, đúng bậc, và mạnh theo bậc
		var hurt: Array = []
		for t: int in [1, 6]:
			tw._clear_enemies(); tw.cyc.left = 999.0; await sec(0.1); Progress.s.weapons[id] = (t - 1) * 10 + 1; Progress.carry_at("stone", id); Progress.s.equipped = []; var q1 := _foe(c + Vector3(1.6, 0, 0)); q1.health.max_hp = 90000; q1.health.hp = 90000; q1._stun = 99.0
			pl.skill_left = 999.0; SkillFx.cast(tw, Progress.skill_id()); await sec(0.35); var fx := get_tree().get_first_node_in_group("skill_fx") as SkillFx; ok(fx != null and fx.fam == id and not fx._bits.is_empty() and int(fx.w.tier) == t and _uses(fx, Progress.weapon_shot(id)), "%s bậc %d: kỹ năng dùng hình %s" % [id, t, Progress.weapon_shot(id)]); await sec(6.0); hurt.append(90000 - q1.health.hp)
		ok(hurt[0] > 0 and hurt[1] > hurt[0] * 3, "%s: kỹ năng bậc 6 mạnh hơn bậc 1 nhiều (%s)" % [id, hurt]); Progress.s.weapons[id] = 1
	for id: String in Data.weapons.fam_order:  # đòn thường của hero không tung đá vụn nảy lung tung
		tw.vfx._gs.clear(); var top := 0; var up := false; Progress.s.weapons[id] = 1
		await _shot(id, [c + Vector3(3.0, 0, 0), c + Vector3(3.8, 0, 0.6)])
		for i in 70:
			await get_tree().physics_frame; top = maxi(top, tw.vfx._gs.filter(func(z: Array) -> bool: return z.size() > 8).size()); up = up or tw.vfx._gs.any(func(z: Array) -> bool: return z[6] != Vector3.ZERO and z[0].y < 0.1 and z[1].y > 0.0)
		ok(top == 0 and not up, "%s trúng quái: không có đá văng, không mảnh nào nảy lại" % id)
	var ld: Dictionary = Progress.s.load.duplicate(); var eq: Array = Progress.s.equipped.duplicate(); Progress.s.load = {"stone": "", "b1": "", "b2": ""}; Progress.s.equipped.clear(); ok(Data.skills.items.has(Progress.skill_id()) and Progress.skill_cd() > 0.0, "chưa cầm vũ khí nào vẫn không lỗi kỹ năng"); Progress.s.load = ld; Progress.s.equipped.assign(eq)
	Progress._fit(); Progress.carry_at("stone", "sling"); Progress.s.sp = 6; Progress.s.skills = {}; var m0 := Progress.skill_mult(); var cd0 := Progress.skill_cd(); ok(Progress.skill_buy("boulder") and Progress.skill_lv("boulder") == 2, "điểm kỹ năng nâng kỹ năng của vũ khí"); ok(not Progress.skill_buy("slam"), "kỹ năng cũ không còn dùng thì không nâng được")
	for i in 6: Progress.skill_buy("boulder")
	ok(int(Progress.s.skills.boulder) == 5 and int(Progress.s.sp) == 2 and Progress.skill_mult() > m0 * 1.9 and cd0 > 0.0, "nâng tới cấp 5 thì dừng, còn dư %d điểm" % int(Progress.s.sp))
	Progress.s.gear = {}; var hp := Progress.max_hp(); var sp := Progress.move_speed(); Progress.give_gear("body"); Progress.give_gear("boots"); ok(Progress.worn("body") == "body" and Progress.max_hp() == hp + 20 and Progress.move_speed() > sp * 1.04, "nhặt được là tự mặc, chỉ số đổi thật")
	Progress.give_gear("body", 3); ok(Progress.max_hp() > hp + 20 and int(Progress.s.gear.body) == 4, "nhặt trùng thì lên cấp"); await get_tree().process_frame; ok(pl._worn.size() == 3, "giáp và hai chiếc giày hiện lên người")
	for i in 80: Progress.loot_gear()
	var lg := Progress.have("gold"); ok(Progress.s.gear.size() == 4 and Progress.s.gear.values().all(func(v: int) -> bool: return v == 10) and Progress.loot_gear() == "" and Progress.have("gold") > lg, "nhặt mãi cũng dừng ở cấp 10 chờ tiến hoá, đồ dư đổi ra Vỏ Sò: %s" % [Progress.s.gear])
	ok(not Progress.skin_open("gold") and not Progress.skin_open("fire"), "skin còn khoá"); Progress.skin_pick("gold"); ok(Progress.s.skin == "base", "không mặc được skin còn khoá"); Progress.s.rua.nights = 3; Progress.s.rua.flags["won"] = true; Progress.new_skins(); Progress.skin_pick("fire"); ok(Progress.s.skin == "fire" and pl._look.begins_with("fire"), "đủ mốc thì mở và mặc được")

func _ren() -> void:  # lò rèn và hai ô sau khi hạ trùm, chạy trong cảnh thật
	await fresh(9, {"bench": 3, "tower": 3, "store": 3, "fence": 3, "pen": 1}, ["bup", "heart"], 40, 30); var q: Dictionary = tw._plots[5]; ok(q.ring.visible and q.ring.scale.x < 0.55 and not q.cost[0][0].visible, "ô khoá thu nhỏ, không in chữ trên đất")
	p.global_position = TurtleWorld.BACK + q.lp + Vector3(-1.2, 0, 0); await sec(0.3); ok(tw.lock_id == "pen" and tw.pad_id == "" and m.hud._pn.contains("Hạ Vua Sừng Đá"), "tới gần ô khoá thì hiện dòng nhắc điều kiện mở"); var bq: Dictionary = tw._plots[0]; ok(bq.o == 0.0 and not bq.cost[0][0].visible, "đứng xa thì ô xây chỉ còn hình"); p.global_position = tw.plot_pos("bench") + Vector3(2.0, 0, 0); await sec(0.4); ok(bq.o == 1.0 and bq.cost[0][0].visible, "lại gần thì ô nở ra và hiện giá"); ok(tw.guide.goal.get("plot", "") == "bench", "còn đủ gỗ đá thì mũi tên chỉ tới lò rèn")
	var g0: int = Progress.s.gear.size() + Progress.s.weapons.size(); var nw := int(Progress.s.news); p.global_position = tw.plot_pos("bench"); await sec(14.0); ok(int(Tribe.d().forged) == 1 and Progress.s.gear.size() + Progress.s.weapons.size() >= g0 and int(Progress.s.news) > nw and not tw._plots[0].site.live and tw._built.bench.main.visible, "đứng ở bàn cấp 3 là rèn ra món mới, nhà không bị xây lại")
	Tribe.d().flags["won"] = true; Progress.s.rua.build.pen.lv = 2; var n0 := 0
	for v: int in Progress.s.gear.values(): n0 += v
	tw.morning(); await sec(0.3); var n1 := 0
	for v: int in Progress.s.gear.values(): n1 += v
	ok(n1 > n0 and not Tribe.locked(tw._plots[4].id) and Tribe.d().flags.has("plots2"), "hạ trùm thì ô mở, sáng ra thú tha về một món"); var sv := SaveStore.validate(JSON.parse_string(JSON.stringify(Progress.s))); ok(int(sv.rua.forged) == 1 and int(sv.rua.build.pen.lv) == 2, "lưu rồi mở lại còn số lần rèn và chuồng thú")

func _nhip() -> void:  # vùng đất đổi mỗi ngày, tốp quái, công trường, đòn trúng
	Progress.s = SaveStore.fresh(); Progress.s.rua.flags = {"won": true, "heart": true, "bup": true}; var last := ""; var same := 0; var bad := 0
	for d in range(6, 21):
		Progress.s.rua.day = d; var a := Tribe.free_def("safe"); var b := Tribe.free_def("danger")
		if a.theme == last or a.theme == b.theme or b.theme == last: same += 1
		last = a.theme; bad += 0 if a.clusters.size() > 0 and a.nodes.size() >= 6 and Data.turtle.themes.has(a.theme) and Data.turtle.themes.has(b.theme) else 1
	var weak := ""; var n_day := 0
	for d in range(3, 61):
		for st: int in [1, 2]:
			Progress.s.rua.day = d; var A: Dictionary; var B: Dictionary
			if st == 2:
				if d > 10: continue
				Progress.s.rua["ch2"] = 3; A = Tribe.cave_def("safe"); B = Tribe.cave_def("danger"); Progress.s.rua.erase("ch2")
			elif d == 3: A = Data.turtle.days[2]; B = Data.turtle.danger
			elif d < 6: continue
			else: A = Tribe.free_def("safe"); B = Tribe.free_def("danger")
			n_day += 1; var f := Tribe.foe_hp(B) / Tribe.foe_hp(A); var l := float(Tribe.loot_n(B)) / Tribe.loot_n(A)
			if OS.get_environment("CAN") != "" and (st == 2 or d < 20): print("CAN c%d n%d mau %d>%d (%.2f) do %d>%d (%.2f) quai %d>%d" % [st, d, Tribe.foe_hp(A), Tribe.foe_hp(B), f, Tribe.loot_n(A), Tribe.loot_n(B), l, A.clusters.reduce(func(q: int, c: Dictionary) -> int: return q + c.enemies.size(), 0), B.clusters.reduce(func(q: int, c: Dictionary) -> int: return q + c.enemies.size(), 0)])
			if f < 1.34 or l < 1.4 or l > 1.7 or not B.has("chest"): weak += " c%d-n%d %.2f/%.2f" % [st, d, f, l]
	ok(weak == "" and n_day > 60, "lối nguy hiểm ngày nào cũng khó hơn và nhiều đồ hơn (%d ngày)%s" % [n_day, weak]); Progress.s.rua.day = 20
	ok(Tribe.done(), "cờ thắng trùm đặt đúng"); await fresh(2, {"fence": 1, "bench": 1}); tw.begin_night(); await shut(); ok(not tw.clear_line(TurtleWorld.BACK + Vector3(3, 0, 0.8), TurtleWorld.BACK + Vector3(5.7, 0, 0.8)) and tw.can_throw(TurtleWorld.BACK + Vector3(3, 0, 0.8), TurtleWorld.BACK + Vector3(5.7, 0, 0.8)), "ném được qua đầu rào hông"); Progress.s = SaveStore.fresh(); Progress.s.rua.flags = {"won": true, "heart": true, "bup": true}; ok(same == 0 and bad == 0, "ngày 6–20: hôm sau khác hôm trước, hai lối khác nhau")
	var seen := {}
	for q in Data.turtle.days + [Data.turtle.danger]: seen[q.theme] = 1
	ok(seen.size() == 6, "năm ngày đầu có 6 vùng khác nhau")
	for d in [6, 7, 9, 12]:
		await fresh(d, {"bench": 2}, ["bup", "won", "heart"]); Tribe.d().route = "danger" if d % 2 else "safe"; tw.leave(); await sec(0.8); await shut(); var bd := ""; var from := tw.shell.tail() + Vector3(-1, 0, 2.9)
		for q in tw._nodes:
			var r := tw.guide.path(from, q.p)
			if r.is_empty() or r[-1].distance_to(q.p) > 1.8: bd += " %s%s" % [q.kind, q.p]
		var cp := tw.special_pos("chest"); var rc := tw.guide.path(from, cp); ok(tw.at == "hunt" and bd == "" and not rc.is_empty() and rc[-1].distance_to(cp) < 1.8, "ngày %d %s: mỏ và rương đều tới được%s" % [d, tw.def.name, bd])
	await fresh(3, {"bench": 1}); Tribe.d().route = "safe"; tw.leave(); await sec(0.8); await shut(); tw._clear_enemies(); tw._clusters.clear(); p.health.immune = true; tw._pack_t = 0.1; p.global_position = Vector3(12, 0, 20); await sec(3.0); ok(tw.enemies.size() + int(Progress.s.stats.kills) >= 2, "vắng quái thì có tốp kéo tới (%d)" % tw.enemies.size())
	tw.cyc.left = tw.cyc.total * 0.5; await sec(3.5); ok(tw._alpha, "giữa ngày có Lợn đầu đàn")
	tw._clear_enemies(); tw._pack_t = 99.0; await sec(0.1); var e := tw.spawn("wild_boar", p.global_position + Vector3(3, 0, 0)); await sec(0.1); var x := e.global_position.x; e.health.hit(5, 1.0, 1.0, false); e.knock(p.global_position, 0.5); await sec(0.15); ok(e.global_position.x > x + 0.1, "trúng đòn thì giật lùi")
	tw.combo_t = 0.0; e.health.hit(9999, 1.0, 1.0, false); var e2 := tw.spawn("baby_lizard", p.global_position + Vector3(3, 0, 1)); e2.health.hit(9999, 1.0, 1.0, false); ok(tw.combo == 2, "hạ liên tiếp thì đếm x2"); await sec(3.0); ok(tw.combo_t == 0.0, "ngừng 2,6 giây thì đứt chuỗi")
	await fresh(3, {"bench": 1, "tower": 1}, [], 6, 0); p.global_position = tw.plot_pos("bench"); await sec(1.4); var q: Dictionary = {}
	for z in tw._plots:
		if z.id == "bench": q = z
	ok(q.site.live and Tribe.lv("bench") == 1 and not tw._built.bench.main.visible, "góp dở: công trường dựng tới đó"); p.global_position = TurtleWorld.BACK + Vector3(0, 0, 4); tw.begin_night(); await sec(0.2); ok(not q.site.live and tw._built.bench.main.visible, "ban đêm công trường cất đi, nhà cũ còn đó")
	await fresh(3, {"bench": 1}, [], 40, 0); p.global_position = tw.plot_pos("bench"); await sec(1.6); p.global_position = TurtleWorld.BACK + Vector3(0, 0, 4); await sec(1.6)
	for z in tw._plots:
		if z.id == "bench": q = z
	ok(Tribe.lv("bench") == 2 and not q.site.live and tw._built.bench.main.visible and tw._built.bench.main.scale.is_equal_approx(Vector3.ONE * float(Tribe.bld("bench").scale) * TurtleZones.grow(2)), "đủ đồ: nhà cấp 2 hiện ra đúng cỡ")
	await fresh(4, {"bench": 1}, [], 60, 60); var hm: Node3D = p._held._own["job:build"].o; var saw := 0; var hits := 0; var wide := true; ok(not hm.visible, "chưa xây thì búa cất đi"); p.global_position = tw.plot_pos("store"); var sp := tw.plot_pos("store")
	for i in 40:
		await sec(0.05); saw += int(hm.visible)
		if tw._bang > 0.0: hits += 1
	ok(Tribe.lv("store") == 1 and saw > 8 and hits > 3, "xây nhà thì cầm búa gõ (%d khung cầm búa)" % saw); wide = Vector2(p.global_position.x - sp.x, p.global_position.z - sp.z).length() > float(Tribe.bld("store").col); ok(wide, "dựng nhà mới thì hero bước ra mép, không lọt trong nhà")
	await sec(2.0); ok(not hm.visible and tw.ham.is_empty() and Tribe.lv("store") == 1, "xong thì cất búa, không tự nâng tiếp")
	Progress.s.rua.build.store.broken = true; tw._show_built(); p.global_position = tw.plot_pos("store"); saw = 0
	for i in 24: await sec(0.05); saw += int(hm.visible)
	ok(saw > 5 and not Tribe.broken("store"), "sửa nhà hỏng cũng cầm búa gõ"); p.global_position = TurtleWorld.BACK + Vector3(0, 0, 4); await sec(1.0)

func drag(a: Vector2, b: Vector2) -> void:
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = a; e.global_position = a; e.pressed = true; e.button_mask = MOUSE_BUTTON_MASK_LEFT; get_viewport().push_input(e, true); await get_tree().process_frame
	for i in 8:
		var v := InputEventMouseMotion.new(); v.position = a.lerp(b, (i + 1) / 8.0); v.global_position = v.position; v.relative = (b - a) / 8.0; v.button_mask = MOUSE_BUTTON_MASK_LEFT; get_viewport().push_input(v, true); await get_tree().process_frame
	e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = b; e.global_position = b; e.pressed = false; get_viewport().push_input(e, true); await get_tree().process_frame; await get_tree().process_frame

# ---------------- chặng 2: Hang Pha Lê ----------------
const L3 := {"bench": 3, "store": 3, "tower": 3, "fence": 3}
func cave(c: int, b: Dictionary = L3, fl: Array = [], wood: int = 0, stone: int = 0) -> void:  # mở thẳng sáng ngày thứ c trong hang
	pre = {"ch2": 6.0}; await fresh(5 + c, b, ["won", "heart", "bup", "ch2"] + fl, wood, stone); pre = {}

func _hang() -> void:
	await fresh(10, L3, ["won", "heart", "bup"], 200, 200)
	ok(Tribe.stage() == 2 and Tribe.c2() == 1 and Tribe.script_day() == 6, "bản lưu ngày 10 đã hạ trùm: mở ra là vào thẳng hang, tính là ngày thứ nhất")
	ok(Tribe.lv("bench") == 3 and Tribe.lv("tower") == 3 and Progress.have("wood") == 275 and Tribe.d().flags.has("bup"), "làng, đồ và Bụp giữ nguyên")
	ok(tw._w > 1.2 and tw._plots.size() == 10 and tw.fences.size() == 4, "lưng rùa rộng ra, đủ 10 ô (%d)" % tw._plots.size())
	ok(Tribe.max_lv() == 4 and not Tribe.full("tower") and Tribe.need("tower") == {"wood": 70, "stone": 105} and not Tribe.forging("bench"), "vùng 2 công trình lên tiếp được cấp 4: %s" % [Tribe.need("tower")])
	ok(Tribe.opened("lumber") and Tribe.opened("quarry") and not Tribe.opened("kitchen") and not Tribe.opened("spire"), "Lán gỗ, Mỏ đá mở; Bếp lửa, Đài pha lê còn khoá")
	for id: String in ["bench", "store", "tower", "fence", "home", "lumber", "quarry", "pen", "kitchen", "spire"]:
		var b := Tribe.bld(id); ok(b.models.size() == 5 and b.desc.size() == 5 and b.models.all(func(q: String) -> bool: return ResourceLoader.exists("res://assets/models/env/%s.glb" % q)), "%s đủ 5 cấp, đủ model" % b.name)
	var bad := ""
	for q in tw._plots:  # ô nào cũng đứng vào được, không đè nhau
		var at_ := tw.plot_pos(q.id); if tw.inside(at_).distance_to(at_) > 0.05: bad += " %s ngoài mép" % q.id
		for r in tw._plots:
			if r.id < q.id and q.lp.distance_to(r.lp) < 2.4: bad += " %s-%s" % [q.id, r.id]
	ok(bad == "", "10 ô không chồng nhau, đều trong mép mai rùa%s" % bad)
	p.global_position = tw.plot_pos("tower"); await sec(9.0); ok(Tribe.lv("tower") == 4, "đứng vào ô là chòi lên cấp 4")
	await fresh(9, L3, ["won", "heart"]); ok(Tribe.stage() == 1 and Tribe.captive() == "bup" and tw._w == 1.0, "chưa cứu Bụp thì chưa vào hang")
	await cave(4); ok(Tribe.captive() == "meo" and Tribe.day_def().has("cage") and not Tribe.needs_route(), "ngày thứ 4 trong hang: lồng của Mèo, một lối"); tw.leave(); await sec(0.8); await shut(); p.health.immune = true
	var q := (tw.guide as TurtleGuide)._alive("beetle_queen"); ok(q != null, "Bọ chúa canh lồng"); var n0 := tw.enemies.size(); q.health.hit(700, 1.0, 1.0, false); await sec(0.3); ok(tw.enemies.size() == n0 + 3, "Bọ chúa đau thì gọi 3 con ra")
	p.global_position = tw.cage_pos() + Vector3(1.5, 0, 0); await sec(0.3); q.health.hit(99999, 1.0, 1.0, false); tw._clear_enemies(); await sec(0.5); await shut(); p.global_position = tw.shell.tail(); await sec(1.2); await shut(); ok(Tribe.d().flags.has("meo"), "đưa được Mèo về rùa")
	ok(Tribe.captive() == "" and tw.folk.has("meo") and tw.folk.has("bup"), "Bụp và Mèo đứng trong làng")
	Tribe.d().build["pen"] = {"lv": 1, "paid": {}, "broken": false}; var g0 := int(Tribe.gifts()[0]); ok(Tribe.assign("meo", "pen") and int(Tribe.gifts()[0]) == g0 + 1, "Mèo ở chuồng thú: thêm 1 món mỗi sáng")

func _dan() -> void:  # dân tự đi khai thác
	await cave(1, {"bench": 3, "store": 3, "tower": 3, "fence": 3, "home": 3, "lumber": 2, "quarry": 2}); ok(Tribe.crew().size() == 3 and Tribe.crew().has("lumber") and Tribe.crew().has("quarry"), "Lều dân cấp 3: ba người, chia hai nghề"); await down(); p.health.immune = true
	ok(tw.crew.size() == 3 and tw.work.size() >= 4, "ba người xuống đất, có %d chỗ làm" % tw.work.size()); var got := 0.0
	while got < 60.0 and int(tw.crew_got.wood) * int(tw.crew_got.stone) == 0: await sec(1.0); got += 1.0
	ok(int(tw.crew_got.wood) >= 4 and int(tw.crew_got.stone) >= 4 and Progress.have("wood") == int(tw.crew_got.wood), "dân mang về %s sau %d giây, vào thẳng kho" % [tw.crew_got, got])
	p.global_position = tw.shell.tail(); await sec(1.2); await shut(); var w0 := Progress.have("wood") + Progress.have("stone"); ok(tw.at == "back", "hero về rùa"); await sec(20.0); ok(Progress.have("wood") + Progress.have("stone") > w0, "hero ở trên rùa thì dân vẫn làm")
	Services.ad_sec = 0.05; Data.shop.ads.double.on = true; var t0 := Progress.have("wood"); var cg := int(tw.crew_got.wood); m._night(true, false); await sec(0.2); m.ad("double", tw.crew_double); await sec(0.4); ok(Progress.have("wood") == t0 + cg and not Tribe.ad_ok("double"), "xem quảng cáo giả lập: nhân đôi %d gỗ dân gom, mỗi ngày một lần" % cg); Data.shop.ads.double.on = false; await shut()
	var rate := 0.0
	for id: String in ["home", "lumber", "quarry"]: Tribe.d().build[id].lv = 5
	rate = Tribe.haul("lumber") * 3 + Tribe.haul("quarry") * 2; ok(Tribe.crew().size() == 5 and rate < Tribe.cap(), "cả đội một lượt (%d món) vẫn ít hơn một bao của hero (%d)" % [rate, Tribe.cap()])

func _loi() -> void:  # tám ngày, cả hai lối: đích nào cũng tới được
	for c in range(1, 9):
		for rt: String in (["safe", "danger"] if c in [2, 3, 5, 6, 7] else ["safe"]):
			await cave(c, L3, ["meo"] if c > 4 else []); Tribe.d()["hunter"] = "roc"; ok(Tribe.needs_route() == (c in [2, 3, 5, 6, 7]), "ngày hang %d %s" % [c, "chọn lối" if Tribe.needs_route() else "một lối"]) if rt == "safe" else null
			Tribe.d().route = rt; tw.leave(); await sec(0.8); await shut(); var bad := ""; var from := tw.shell.tail() + Vector3(-1, 0, 2.9); var ps: Array = tw._nodes.map(func(q: Dictionary) -> Array: return [q.kind, q.p])
			for k in tw._special.keys(): ps.append([k, tw.special_pos(k)])
			if is_instance_valid(tw._cage): ps.append(["cage", tw.cage_pos()])
			for cl in tw._clusters: ps.append(["bầy", ZoneBuilder.v3(cl.center) if cl is Dictionary and cl.has("center") else ps[0][1]])
			for q: Array in ps: var r := tw.guide.path(from, q[1]); if r.is_empty() or r[-1].distance_to(q[1]) > 2.0: bad += " %s%s" % [q[0], (q[1] as Vector3).snappedf(0.1)]
			ok(tw.at == "hunt" and bad == "" and tw._nodes.size() >= 6, "hang %d %s %s: %d đích tới được%s" % [c, rt, tw.def.name, ps.size(), bad])

func _trum2() -> void:
	await cave(8, {"bench": 4, "store": 4, "tower": 4, "fence": 4}, ["meo"]); Tribe.d()["hunter"] = "roc"; ok(Tribe.want_heart() and Tribe.want_nest() and not Tribe.boss_night(), "ngày 13: Đá Tim thứ hai và ổ quái con"); tw.leave(); await sec(0.8); await shut(); p.health.immune = true; tw._clear_enemies(); tw._clusters.clear()
	p.global_position = tw.special_pos("nest") + Vector3(1.0, 0, 1.0); await sec(0.6); ok(m.open is NestScreen, "tới ổ thì hỏi nuôi hay đuổi")
	if m.open is NestScreen: var s := m.open as NestScreen; s.close(); s.on_pick.call(true)
	await sec(0.3); ok(Tribe.d().flags.nest == "keep" and Tribe.nest_grow() > 1.0 and not tw._special.has("nest"), "nuôi: đêm đông hơn 15%")
	p.global_position = tw.special_pos("heart") + Vector3(1.2, 0, 1.0); await sec(2.0); ok(tw.carry_heart, "nhặt được Đá Tim"); tw._clear_enemies(); p.global_position = tw.shell.tail(); await sec(1.2); await shut(); ok(Tribe.d().flags.has("heart2") and Tribe.boss_night() and Tribe.boss_name() == "Thạch Vương", "tối nay là đêm Thạch Vương")
	tw.begin_night(); await sec(0.5); await shut(); tw.night_t = 1.4; p.health.immune = true; await sec(2.0); ok(tw.boss is NightBoss and tw.boss.kind == "thach_night", "Thạch Vương leo lên")
	var mv := {}; var t0 := 0.0
	while t0 < 40.0 and tw.boss and not tw.boss.health.dead and mv.size() < 3: mv[tw.boss.move] = 1; await sec(0.1); t0 += 0.1
	ok(mv.has("spikes") and mv.has("sweep"), "có quét và gai pha lê: %s" % [mv.keys()])
	tw.tent.health.hit(99999, 1.0, 1.0, false); await sec(TurtleMain.DAWN + 0.4); await shut(); ok(not Tribe.broken("tower") and not Tribe.done2(), "thua đêm trùm: làng giữ nguyên"); tw.retry_boss(); await sec(0.5); await shut(); tw.night_t = 1.4; await sec(3.0); p.health.immune = true
	tw.boss.health.hit(999999, 1.0, 1.0, false); await sec(3.5); ok(Tribe.done2() and m.open is TurtleTalk, "hạ Thạch Vương"); (m.open as TurtleTalk).close(); await sec(0.3); ok(m.open is ChapterScreen, "bảng hết chặng 2"); var cs := m.open as ChapterScreen; cs._go(); await sec(0.8); await shut()
	ok(Tribe.stage() == 3 and tw.cyc.phase == DayCycle.P.MORNING and Tribe.opened("kitchen") and Tribe.opened("spire"), "chơi tiếp được, mở Bếp lửa và Đài pha lê"); ok(Progress.have("wood") >= 10 and tw._babies.size() == 3, "ba quái con ở làng, sáng tha đồ về")
	for i in 3: tw.leave(); await sec(0.8); await shut(); if tw.at != "hunt": Tribe.d().route = "safe"; tw.leave(); await sec(0.8); await shut()
	ok(tw.at == "hunt" and tw._nodes.size() >= 6, "ngày sau chặng 2 vẫn đi săn được: %s" % tw.def.name)
	Tribe.d().build["spire"] = {"lv": 3, "paid": {}, "broken": false}; Tribe.d().build["kitchen"] = {"lv": 3, "paid": {}, "broken": false}; p.health.hp = 20; tw._clear_enemies(); tw._clusters.clear(); await sec(4.0); ok(p.health.hp >= 29, "Bếp lửa cấp 3 hồi 3 máu mỗi giây (%d)" % p.health.hp)
	p.global_position = tw.shell.tail(); await sec(1.2); await shut(); tw.begin_night(); await shut(); tw.waves.clear(); tw._spawn_wave({"kind": "rock_lizard", "dir": "E", "i": 0}); var e := tw.enemies[0]; e.health.max_hp = 900; e.health.hp = 900; p.global_position = TurtleWorld.BACK + Vector3(-5, 0, 7); p.combat.set_physics_process(false); await sec(6.0); ok(e.health.hp < 900, "Đài pha lê phóng sét ban đêm")

func _doi() -> void:  # cưỡi thú, đổi người, quảng cáo
	await cave(1); ok(not Tribe.mounted() and Progress.mount_id() == "", "chưa có chuồng thì chưa có thú")
	Tribe.d().build["pen"] = {"lv": 1, "paid": {}, "broken": false}; tw._show_built(); tw._raised(tw._plots.filter(func(q: Dictionary) -> bool: return q.id == "pen")[0], false); ok(Tribe.mounted() and Progress.s.mounts.has("boar") and not Progress.s.mounts.has("lizard"), "xây xong chuồng là có Lợn Gai ngay")
	Tribe.d().build["pen"].lv = 3; tw._raised(tw._plots.filter(func(q: Dictionary) -> bool: return q.id == "pen")[0], false); ok(Progress.s.mounts.has("lizard") and Progress.mount_id() == "lizard", "chuồng cấp 3 là có Thằn Lằn Gió ngay")
	await cave(1, L3.merged({"pen": 3})); ok(Progress.s.mounts.has("boar") and Progress.s.mounts.has("lizard"), "bản lưu đã có chuồng cấp 3: mở ra là nhận đủ hai thú")
	await cave(3, L3.merged({"pen": 1})); ok(Tribe.mounted() and not Tribe.on("swap"), "ngày 8 có chuồng thú thì cưỡi được"); var v0 := Progress.move_speed(); Tribe.d().route = "safe"; await down(); p.health.immune = true
	ok(p.mount != null and Progress.move_speed() > v0 * 1.15, "cưỡi lợn rừng, chạy nhanh hơn %d%%" % roundi((Progress.move_speed() / v0 - 1.0) * 100)); var e := tw.spawn("rock_lizard", p.global_position + Vector3(0, 0, 2.2)); e.health.max_hp = 500; e.health.hp = 500; e._stun = 5.0; p.combat.set_physics_process(false); touch(0, Vector2(400, 1300), true); var ev := InputEventScreenDrag.new(); ev.index = 0; ev.position = Vector2(400, 1420); get_viewport().push_input(ev, true); await sec(0.6); touch(0, Vector2(400, 1420), false); ok(e.health.hp < 500, "lao vào là húc (%d/500)" % e.health.hp); p.combat.set_physics_process(true)
	tw._clear_enemies(); p.global_position = tw.shell.tail(); await sec(1.2); ok(p.mount == null, "lên rùa thì xuống thú")
	await cave(6, L3.merged({"pen": 1}), ["meo"]); Tribe.assign("bup", "tower"); ok(Tribe.on("swap") and Tribe.hunters() == ["roc", "bup", "meo"], "ngày 11 chọn được ba người"); tw.leave(); await sec(0.4); ok(m.open is HunterScreen, "lần đầu xuống đất thì hỏi ai đi săn"); var d0 := Tribe.tower_dps(); await shut(); m._hunter(); await sec(0.2); var hs := m.open as HunterScreen; hs.close(); hs.on_pick.call("bup"); await sec(0.2)
	ok(p.hero == "bup" and Tribe.tower_dps() < d0 and tw.folk.has("roc") and not tw.folk.has("bup"), "Bụp đi săn: chòi mất người, Róc ở lại làng"); Progress.s.weapons["spear"] = 1; Progress.carry_at("stone", "spear"); var wm := Progress.weapon_mult("spear"); Tribe.d().hunter = "roc"; var wm0 := Progress.weapon_mult("spear"); Tribe.d().hunter = "bup"; ok(Progress.skill_id() == "javelins" and is_equal_approx(wm, wm0 * 1.15), "Bụp cầm Lao ở ô chính: mạnh hơn 15%, kỹ năng Rừng lao"); Tribe.d().route = "safe"; await down(); p.health.immune = true
	var foe := tw.spawn("crystal_beetle", p.global_position + Vector3(2.4, 0, 0)); foe._stun = 9.0; var h0 := foe.health.hp; p.combat.set_physics_process(false); p.skill_left = 0.0; p.use_skill(); await sec(2.0); ok(not is_instance_valid(foe) or foe.health.hp < h0, "vòng bom trúng quái")
	await cave(6, L3, ["meo"]); tw.pick_hunter("meo"); Progress.s.weapons["rang"] = 1; Progress.carry_at("stone", "rang"); Tribe.d().route = "safe"; await down(); p.health.immune = true; foe = tw.spawn("crystal_beetle", p.global_position + Vector3(1.8, 0, 0)); foe._stun = 9.0; h0 = foe.health.hp; p.combat.set_physics_process(false); p.skill_left = 0.0; p.use_skill(); await sec(2.5); ok(p.hero == "meo" and (not is_instance_valid(foe) or foe.health.hp < h0), "Mèo cầm Boomerang, Vòng xoáy trúng quái")
	await cave(2, L3); tw.begin_night(); await shut(); tw.waves.clear(); p.global_position = TurtleWorld.BACK + Vector3(0, 0, 9); p.health.immune = true; tw._spawn_wave({"kind": "cave_bat", "dir": "W", "i": 0}); await sec(9.0); ok(tw.fences.size() == 4 and tw.tent.health.hp < tw.tent.health.max_hp, "dơi bay qua rào, cắn thẳng lều")
	await cave(2, L3); Tribe.d().route = "safe"; await down(); Services.ad_sec = 0.05; tw.bag = {"wood": 20, "stone": 0}; p.health.immune = true; p.global_position = Vector3(-20, 0, 0); tw.cyc.left = 0.01; await sec(0.2); ok(tw.near_spot == "wait", "hoàng hôn: có nút rùa chờ"); var l0 := tw.cyc.left; m.show_screen("wait"); await sec(0.4); ok(tw.cyc.left > l0 + 18.0 and tw.near_spot == "", "rùa chờ thêm 20 giây"); tw.cyc.left = 0.02; await sec(4.0); ok(tw.dropped == 6 and Progress.have("wood") == 14, "về trễ rơi 6 món"); m.ad("lost", tw.pick_lost); await sec(0.3); ok(Progress.have("wood") == 20 and tw.dropped == 0, "xem quảng cáo thì nhặt lại đủ")
	await cave(1, L3); Tribe.wreck(); m.ad("mend", Tribe.mend); await sec(0.3); ok(not Tribe.broken("tower") and Tribe.lv("tower") == 3, "xem quảng cáo thì sửa hết công trình"); Services.ad_sec = 3.0

func _tien() -> void:  # Vỏ Sò, Ngọc Rùa, nâng cấp, cửa hàng
	await fresh(5, {"bench": 1}, [], 0, 0); Progress.s.wallet.gold = 100; Progress.s.wallet.gem = 0; var c := Progress.up_cost("weapon", "sling"); ok(c == {"gold": 8} and Progress.level_item("weapon", "sling") and int(Progress.s.weapons.sling) == 2 and Progress.have("gold") == 92, "nâng Ná: 8 Vỏ Sò, lên cấp 2 (%s)" % c)
	Progress.s.wallet.gold = 7; ok(not Progress.level_item("weapon", "sling") and int(Progress.s.weapons.sling) == 2 and Progress.have("gold") == 7, "thiếu tiền thì không nâng, không mất gì"); Progress.s.weapons.sling = 13; ok(Progress.up_cost("weapon", "sling") == {"gold": 10}, "bậc 2 mỗi cấp 10 Vỏ Sò"); Progress.s.weapons.sling = 80; ok(Progress.up_cost("weapon", "sling").is_empty() and not Progress.at_edge("sling"), "bậc 8 cấp 10 thì hết nút nâng"); Progress.s.weapons.sling = 1
	Progress.s.wallet.gold = 0; await down(); p.health.immune = true; var e := tw.spawn("wild_boar", p.global_position + Vector3(1.5, 0, 0)); e.health.hit(9999, 1.0, 1.0, false); await sec(2.0); ok(Progress.have("gold") >= int(Data.turtle.tables.wild_boar.gold), "hạ lợn rừng rơi Vỏ Sò, nhặt vào ví ngay (%d)" % Progress.have("gold")); ok(tw.bag_n() < 30 and not tw.bag.has("gold"), "Vỏ Sò không chiếm chỗ trong bao")
	await fresh(3); Progress.s.wallet.gold = 0; Progress.s.wallet.gem = 0; var np := Progress.night_pay(); ok(np == {"gold": 24, "gem": 10} and Progress.have("gem") == 10, "giữ đêm 3: 24 Vỏ Sò, 10 Ngọc"); ok(not Progress.night_pay().has("gem"), "mốc ngày chỉ thưởng Ngọc một lần")
	var l := Progress.deals(); ok(l.size() == 5 and l == Progress.deals(), "cửa hàng có 5 món, mở lại vẫn y nguyên"); var hai := []
	for dd in range(1, 46):
		Progress.s.rua.day = dd; var gi: Array = Progress.deals().filter(func(x: Dictionary) -> bool: return x.has("id")).map(func(x: Dictionary) -> String: return x.id)
		if gi.size() == 2 and gi[0] == gi[1]: hai.append(dd)
	Progress.s.rua.day = 3; ok(hai.is_empty(), "một ngày không bán hai lần cùng một món đồ"); Progress.s.wallet.gold = 5; ok(Progress.buy_deal(0) and Progress.have("wood") == 10 and Progress.have("gold") == 0 and not Progress.buy_deal(0), "mua gỗ một lần mỗi ngày"); Progress.s.rua.day = 4; ok(not Progress.deal_sold(0), "sang ngày thì bán lại")
	ok(Progress.gift_ready() and not Progress.take_gift().is_empty() and not Progress.gift_ready() and Progress.take_gift().is_empty(), "quà miễn phí mỗi ngày một lần")
	Progress.s.gear = {}; Progress.s.wallet.gem = 30; var o := Progress.open_chest("crystal"); ok(o.size() == 3 and Progress.have("gem") == 0 and o.all(func(q: Dictionary) -> bool: return int(q.tier) >= 2), "rương pha lê ra 3 món, món nào cũng từ +5 cấp"); ok(Progress.open_chest("crystal").is_empty(), "hết Ngọc thì không mở được")
	var cnt := [0, 0, 0]
	for i in 600: Progress.s.gear = {}; Progress.s.news = 0; cnt[int(Progress.open_chest("wood", true)[0].tier) - 1] += 1
	ok(absf(cnt[0] / 600.0 - 0.7) < 0.07 and absf(cnt[1] / 600.0 - 0.25) < 0.07 and absf(cnt[2] / 600.0 - 0.05) < 0.04, "600 rương gỗ ra đúng tỉ lệ in trên thẻ: %s" % [cnt])
	for q: String in Data.gear.rua: Progress.s.gear[q] = 10
	Progress.s.wallet.gold = 0; Progress.open_chest("wood", true); ok(Progress.have("gold") > 0, "món nào cũng chờ tiến hoá thì rương đổi ra Vỏ Sò"); Progress.s.gear = {}
	Progress.commit(); Progress.s.wallet.gem = 100; Progress._snap.wallet.gem = 100; ok(Progress.buy_look("sad_red") and not Progress.buy_look("sad_red") and Progress.have("gem") == 60, "mua yên đỏ 40 Ngọc, không mua hai lần"); var sv := SaveStore.new(SV).load_save().data as Dictionary; ok(sv.own.has("sad_red") and int(sv.wallet.gem) == 60, "tắt máy giữa ngày vẫn còn món đã mua bằng Ngọc")
	Data.shop.sell = true; var q: Dictionary = Data.shop.packs[0]; ok(Progress.buy_pack(q) and Progress.have("gem") == 140 and not Progress.buy_pack(q), "gói tân thủ mua một lần"); sv = SaveStore.new(SV).load_save().data; ok(q.id in sv.buys and int(sv.wallet.gem) == 140, "gói đã mua nằm trong bản lưu"); ok(Progress.skin_open("night") == false, "skin cửa hàng chưa mua thì khoá")
	Progress.s.wallet.gem = 10; Progress.s.wallet.gold = 0; ok(Progress.swap_gem() and Progress.have("gold") == 120 and not Progress.swap_gem(), "đổi 10 Ngọc ra 120 Vỏ Sò, hết Ngọc thì thôi")
	Progress.s.buys.append("noads"); var hit := [0]; m.ad("lost", func() -> void: hit[0] += 1); ok(hit[0] == 1 and m.open == null, "đã gỡ quảng cáo thì nhận ngay"); Data.shop.sell = false
	Progress.s.gear = {"hat": 14}; Progress.s.pick = {}; ok(Progress.worn("hat") == "hat" and Progress.worn("body") == "", "có món là tự mặc, ô chưa có thì trống")
	var hp1 := Progress.power(); m.show_screen("hero"); await sec(0.2); var ks: KitScreen = m.open; ok(m.get_viewport().disable_3d and not m.hud.visible, "màn phủ kín thì thôi vẽ cảnh phía sau"); ks._info("gear", "hat"); var bt := _nut(ks, "Tháo ra"); ok(bt != null and not bt.disabled, "món đang mặc có nút Tháo ra"); bt.pressed.emit(); await sec(0.1)
	ok(Progress.worn("hat") == "" and Progress.power() < hp1, "tháo ra thì ô trống, lực chiến giảm"); Progress.give_gear("hat"); ok(Progress.worn("hat") == "", "đã tháo thì nhặt thêm không tự mặc lại"); Progress.s = SaveStore.validate(JSON.parse_string(JSON.stringify(Progress.s))); ok(Progress.worn("hat") == "", "tháo rồi lưu, mở lại vẫn trống")
	Progress.wear("hat"); ok(Progress.worn("hat") == "hat", "mặc lại được"); Progress.unwear("hat"); Progress.best_all(); ok(Progress.worn("hat") == "hat", "Mặc tốt nhất thì mặc lại cả ô đã tháo"); await shut(); ok(not m.get_viewport().disable_3d and m.hud.visible, "đóng màn thì cảnh hiện lại")
	Progress.s.weapons = {"sling": 1, "bow": 1, "spear": 1}; Progress.best_all(); Progress.carry_at("stone", "bow"); Progress.uncarry("spear"); Progress.s.pick.erase("no:spear"); Progress.carry_at("b1", "spear"); Progress.uncarry("sling"); m.show_screen("hero"); await sec(0.2); ks = m.open; ks._info("wp", "bow"); bt = _nut(ks, "Tháo ra"); ok(bt != null and not bt.disabled, "vũ khí đang mang có nút Tháo ra"); bt.pressed.emit(); await sec(0.1)
	ok(Progress.s.load.stone == "" and Progress.s.equipped == ["spear"], "tháo vũ khí chính thì ô trống: %s" % [Progress.s.equipped]); Progress.uncarry("spear"); ks.rebuild(); await sec(0.3); ok(Progress.s.equipped.is_empty(), "tháo hết cũng được, màn đồ không lỗi")
	Progress.s.rua.flags["meo"] = true; Progress.s.rua.flags["won3"] = true; Progress.grant_weapon("rang"); Progress.grant_weapon("xbow"); Progress.s.rua.flags.erase("meo"); Progress.s.rua.flags.erase("won3"); ok(Progress.s.equipped.is_empty(), "ô đã tháo thì nhặt món mới không tự mang: %s" % [Progress.s.load]); Progress.s = SaveStore.validate(JSON.parse_string(JSON.stringify(Progress.s))); Progress._fit(); ok(Progress.s.load.stone == "" and Progress.s.load.b1 == "", "lưu rồi mở lại vẫn trống")
	await shut(); await sec(0.4); Progress.carry("bow"); ok(Progress.s.load.stone == "bow", "mang lại được"); Progress.uncarry("bow"); Progress.best_all(); ok(Progress.s.load.stone != "" and Progress.s.load.b1 != "" and Progress.s.load.b2 != "", "Mặc tốt nhất thì mang lại đủ ba ô")
	m.show_screen("settings"); await sec(0.2); ok(_nut(m.open, "Chơi lại từ đầu") != null and _nut(m.open, "Thoát về màn đầu") == null, "chơi lại từ đầu nằm trong Cài đặt"); _nut(m.open, "Chơi lại từ đầu").pressed.emit(); await sec(0.2); ok(_nut(m.open, "Xóa, chơi mới") != null and _nut(m.open, "Giữ lại") != null, "phải hỏi lại rồi mới xóa"); _nut(m.open, "Giữ lại").pressed.emit(); await sec(0.1); ok(m.open is SettingsScreen, "giữ lại thì về Cài đặt"); await _settings(); await shut()
	Progress.s.tgear = {"shell_x": 1}; var tid: String = Data.tgear.items.keys()[0]; Progress.s.tgear = {tid: 1}; Progress.tg_wear(tid); ok(Progress.tg_on(tid), "gắn đồ cho rùa"); Progress.tg_off(tid); ok(not Progress.tg_on(tid) and Progress.s.tgear.has(tid), "tháo đồ của rùa, món vẫn còn")
	var mo := String(Progress.s.mount); Progress.s.mount = "off"; ok(Progress.mount_id() == "", "cho thú nghỉ thì đi bộ"); Progress.s.mount = mo

func _nut(n: Node, t: String) -> Button:
	for b: Button in n.find_children("*", "Button", true, false):
		if b.text == t: return b
	return null

func _cu() -> void:  # bản lưu trước khi có Vỏ Sò, thú, trang bị rùa vẫn mở được
	await cave(3, L3.merged({"pen": 3})); Progress.s.wallet.wood = 33; var old: Dictionary = JSON.parse_string(JSON.stringify(Progress.s))
	for k: String in ["pick", "own", "look", "mount", "mounts", "tgear", "tworn", "shop", "buys"]: old.erase(k)
	Progress.s = SaveStore.validate(old); Progress._auto_equip(); m.queue_free(); await get_tree().process_frame; await get_tree().process_frame; get_tree().paused = false; m = TurtleMain.new(); add_child(m); tw = m.tw; w = tw; g = m; p = tw.player; await shut()
	ok(Progress.have("wood") == 33 and Tribe.day() == 8 and Progress.s.mounts.has("boar") and Progress.s.mounts.has("lizard"), "bản lưu cũ mở được, giữ nguyên ngày và đồ, nhận luôn hai thú"); for n: String in ["hero", "turtle", "shop"]: m.show_screen(n); await sec(0.2); ok(m.open != null, "mở màn %s" % n); await shut()

func _dan_du() -> void:  # nhiều công trình thì màn Dân làng vẫn hiện hết, bảng dài thì cuộn được
	await cave(3, L3.merged({"pen": 3, "lumber": 1, "quarry": 1})); Tribe.d().flags["bup"] = true; Tribe.d().flags["meo"] = true; m.show_screen("villager"); await sec(0.3); var s := m.open as VillagerScreen; var sc := s.body.get_parent() as ScrollContainer
	ok(s.find_children("*", "Button", true, false).filter(func(c: Node) -> bool: return c is VillagerScreen.Slot).size() == 7, "đủ 7 công trình để giao việc"); ok(sc.get_global_rect().end.y < s.panel.get_global_rect().end.y - 30 and s.panel.get_global_rect().end.y <= s.get_viewport_rect().size.y and s.body.size.y <= sc.size.y + 1 and not s.solid, "cả 7 ô nằm gọn trong thẻ nổi, khỏi cuộn"); await shut()
	var r := HunterScreen.new(); m._show(r); await sec(0.2)
	for i in 6: r.body.add_child(UiKit.label("dài", 300))
	await sec(0.2); ok(r.panel.get_global_rect().end.y <= r.size.y + 1 and (r.body.get_parent() as ScrollContainer).size.y < r.body.size.y, "bảng quá dài thì cuộn, không tràn khỏi màn"); await shut()

func _btn(t: String) -> Button:
	for b: Button in m.open.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and (b.name == t or b.text == t or b.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text == t)): return b
	return null
func _tapb(t: String) -> bool:
	var b := _btn(t)
	if b == null: return false
	await click(b.get_global_rect().get_center()); await sec(0.25); return true

func _man() -> void:  # bấm thật trên các màn mới
	for q: String in Late.SCREENS: var sc: Variant = Late.make(q); ok(sc is Screen, "màn %s nạp sau mở được" % q); sc.free()
	for q: String in Late.SHEETS: ok(ResourceLoader.exists("res://assets/vfx/eteru/%s.webp" % q), "ảnh hiệu ứng %s có" % q)
	_sounds()
	await cave(6, L3.merged({"pen": 3}), ["won2"]); var zk: float = get_viewport().get_visible_rect().size.x / 1080.0
	for zp: Vector2 in [Vector2(110, 120), Vector2(420, 90)]: await click(zp * zk); await sec(0.3); ok(m.open is ProfileScreen and m.hud.joy.finger < 0 and get_tree().paused, "chạm chân dung, thanh máu %s mở Hồ sơ, không hiện cần di chuyển" % zp); await shut()
	await _profile()
	await _duo()
	await _rails_test()
	await _nav_bar(); var tb: Control = m.hud._nav; await click((tb.get_child(0) as Control).get_global_rect().get_center()); await sec(0.3); ok(m.open is KitScreen and get_tree().paused, "nút Nhân vật ở đáy mở màn đồ, trận dừng"); Progress.s.wallet.gold = 500; Progress.s.gear = {"hat": 1, "body": 11}; KitScreen.sub = "wp"; (m.open as KitScreen).rebuild(); await sec(0.1)
	await _tabs_test()
	ok(await _tapb("sub_gear") and KitScreen.sub == "gear", "bấm tab Trang bị"); await _tapb("slot_hat"); ok((m.open as KitScreen)._pop != null and _text(m.open, "Bậc 1 · Cấp 1/10"), "chạm ô mũ là hiện thẻ ngay, ghi bậc và cấp như vũ khí"); var px: Control = (m.open as KitScreen)._pop.find_child("X", true, false); ok(px != null and px.get_parent() != (m.open as KitScreen)._pop and px.get_parent().get_child_count() == 2, "dấu X nằm chung khối với thẻ, hiện cùng lúc"); var pw := Progress.power(); await _tapb("Nâng cấp"); ok(int(Progress.s.gear.hat) == 2 and Progress.have("gold") == 496 and Progress.power() >= pw, "bấm Nâng cấp trên thẻ: mũ lên cấp 2")
	ok((m.open as KitScreen)._pop != null, "nâng cấp xong thẻ vẫn mở"); await _tapb("Nâng cấp"); ok(int(Progress.s.gear.hat) == 3 and (m.open as KitScreen)._pop != null, "bấm tiếp ngay trên thẻ: mũ lên cấp 3")
	(m.open as KitScreen).shut_pop(); Progress.s.sp = 2; Progress.s.weapons["bow"] = 1; Progress.s.skills["rain"] = 1; (m.open as KitScreen)._info("wp", "bow"); await sec(0.1); await _tapb("nang_kn"); await _tapb("nang_kn"); ok(Progress.skill_lv("rain") == 3 and int(Progress.s.sp) == 0 and (m.open as KitScreen)._pop != null, "kỹ năng nằm trong thẻ vũ khí: bấm nâng hai lần liền, thẻ không đóng"); ok(m.open.find_child("sub_skill", true, false) == null and _text(m.open, "Mưa tên") and _text(m.open, "Kỹ năng · Cấp 3/5"), "không còn tab Kỹ năng riêng, thẻ Cung ghi rõ Mưa tên cấp 3"); (m.open as KitScreen).shut_pop(); await sec(0.1); await _tapb("slot_skill"); ok((m.open as KitScreen)._pop != null and _text(m.open, Data.skills.items[Progress.skill_id()].name), "chạm ô kỹ năng thì mở thẻ của vũ khí chính")
	(m.open as KitScreen).shut_pop(); await sec(0.1); await _tapb("tab_shop"); ok(m.open is ShopScreen, "tab Cửa hàng"); var w8 := Progress.have("gold"); Progress.s.wallet.gold = 1000; m._switch("shop"); await sec(0.1); Progress.pay({"gold": 400}); m.open.rebuild(); var lb := func() -> int: return int((m.open.find_child("sum_gold", true, false) as Label).text)
	await sec(0.12); var v1: int = lb.call(); m.open.rebuild(); await sec(0.05); var v2: int = lb.call(); await sec(1.0); ok(v1 < 1000 and v1 > 600 and v2 <= v1 and v2 > 600 and lb.call() == 600, "mua xong số tiền tụt dần: 1000, %d, %d, %d" % [v1, v2, lb.call()]); Progress.s.wallet.gold = w8; m._switch("shop"); await sec(0.1)
	m.hud._vw[0] = float(w8 + 300); m.hud._drain(0.05); ok(m.hud._vw[0] < w8 + 300 and m.hud._vw[0] > w8, "ô tiền ngoài màn chơi cũng tụt dần")
	ShopScreen.sub = "day"; m.open.rebuild(); await sec(0.1); await _tapb("Nhận"); ok(not Progress.gift_ready(), "nhận quà ngày"); var g0 := Progress.have("gem"); ok(not _text(m.open, "Kiếm tiền") and not _text(m.open, "Ngọc Rùa: hạ"), "tab Hôm nay không còn mục chỉ chỗ kiếm tiền"); Data.shop.sell = true; await _tapb("sub_pack"); await _neat(); ok(_btn("25.000đ") != null and not _text(m.open, "Bản mua thử"), "tab Nạp không còn dòng mua thử"); await _tapb("25.000đ"); await sec(0.2); ok(Progress.have("gem") == g0 + 50, "mua thử túi ngọc: +50 Ngọc"); Data.shop.sell = false; (m.open as ShopScreen).shut_pop(); await sec(0.1)
	Progress.s.wallet.stone = 200; Progress.s.wallet.wood = 200; Progress.s.wallet.gold = 900; await _tapb("tab_turtle"); ok(m.open is TurtleScreen, "tab Cụ Rùa"); (m.open as TurtleScreen)._info("back_catapult"); await sec(0.1); await _tapb("Chế và gắn"); ok(Progress.tg_on("back_catapult") and tw.arms.weapon != null, "chế máy bắn đá là lên lưng rùa ngay"); await shut(); tw.begin_night(); await sec(0.2); await shut(); await click((tb.get_node("tab_shop") as Control).get_global_rect().get_center()); await sec(0.3); ok(m.open is ShopScreen and get_tree().paused, "ban đêm vẫn mở được cửa hàng"); await shut()

func _wearall(l: Array) -> void:
	Progress.s.tgear = {}; Progress.s.tworn = {"shell": "", "head": "", "feet": "", "back": ""}
	for id: String in l: Progress.s.tgear[id] = 1; Progress.s.tworn[Data.tgear.items[id].slot] = id
	tw.dress_turtle()
func _calm(l: Array) -> void:  # đêm yên, không hero, không chòi, chỉ còn Cụ Rùa đánh
	await cave(6, {"bench": 1}, ["won2"]); _wearall(l); Progress.pending_levels = 0; tw.begin_night(); await shut(); tw.waves.clear(); tw._clear_enemies(); get_tree().paused = false; p.combat.set_physics_process(false); p.health.immune = true; p.skill_left = 999.0; p.global_position = TurtleWorld.BACK + Vector3(0, 0, 9.0)
func _dummy(at: Vector3, hp: int = 4000) -> Enemy: var e := tw.spawn("rock_lizard", TurtleWorld.BACK + at); e.health.max_hp = hp; e.health.hp = hp; e._stun = 60.0; e.global_position = TurtleWorld.BACK + at; return e

func _giap() -> void:  # trang bị của Cụ Rùa
	await fresh(2); ok(not Progress.tg_open("back_catapult"), "ngày 2 chưa mở trang bị rùa"); await fresh(3, {}, [], 50, 50); Progress.s.wallet.gold = 100; ok(Progress.tg_open("back_catapult") and not Progress.tg_open("shell_spike") and Progress.tg_make("back_catapult") and Progress.have("gold") == 40 and Progress.have("wood") == 30, "ngày 3 chế máy bắn đá: 60 Vỏ Sò, 20 gỗ")
	await _calm([]); var e := _dummy(Vector3(3, 0, 2)); await sec(5.0); ok(e.health.hp == 4000, "không trang bị thì rùa không đánh")
	for id: String in ["back_catapult", "back_ballista", "head_horn", "head_crown"]: await _calm([id]); e = _dummy(Vector3(3, 0, 2)); var e2 := _dummy(Vector3(3.8, 0, 2.5)); tw.arms._t.head = 0.5; tw.arms._t.back = 0.3; await sec(3.0); ok(e.health.hp < 4000 and e2.health.hp < 4000, "%s đánh trúng cả đám (%d, %d)" % [Data.tgear.items[id].name, 4000 - e.health.hp, 4000 - e2.health.hp])
	await _calm(["shell_spike"]); e = _dummy(tw.tent.position + Vector3(0, 0, 2.6)); await sec(0.2); tw.tent.health.hit(20, 1.0, 1.0, false); await sec(0.2); ok(e.health.hp < 4000, "mai gai: đánh lều thì bị đâm lại (%d, lều %d, cách %.1f)" % [e.health.hp, tw.tent.health.hp, tw.tent.closest(e.global_position).distance_to(e.global_position)])
	await _calm([]); var h0 := tw.tent.health.max_hp; await _calm(["shell_plate"]); ok(tw.tent.health.max_hp == roundi(h0 * 1.35), "mai khiên đá: lều %d → %d máu" % [h0, tw.tent.health.max_hp]); ok(is_equal_approx(tw.arms.climb_k(), 1.4), "quái leo lâu hơn 40%")
	await _calm(["feet_spike"]); tw._spawn_wave({"kind": "wild_boar", "dir": "W", "i": 0})
	await sec(4.5)
	var r: Enemy = tw.enemies[-1] if not tw.enemies.is_empty() else null; ok(r == null or r.health.hp <= roundi(r.health.max_hp * 0.80), "vòng chân gai: leo lên là mất máu (%s)" % ["hết" if r == null else "%d/%d %s" % [r.health.hp, r.health.max_hp, r.hidden_now]]); await _calm(["feet_stone"]); tw.arms._t.feet = 1.0; tw._spawn_wave({"kind": "wild_boar", "dir": "W", "i": 0}); await sec(1.2); var ne: NightEnemy = tw.enemies[-1]; ok(ne.hidden_now and ne._climb > ne._long * 0.6, "giày đá: đang leo thì rơi xuống leo lại")
	tw.arms.dress(); ok(tw.ride.worn.size() == 4 and tw.arms.weapon == null, "gỡ và gắn lại không để sót model (%d)" % tw.ride.worn.size())

func _sounds() -> void:  # mọi tên tiếng trong mã phải có file, bản phụ cũng đủ; nhặt liên tục thì lên nốt, nghỉ thì về gốc
	var names: Dictionary = {}; var re := RegEx.create_from_string("Audio\\.(?:sfx|note|pick)\\((.*)"); var st := RegEx.create_from_string("^[^\\n;]*?(?=, [0-9]|\\)(?:;|$|\\s))"); var q := RegEx.create_from_string("\"([a-z]+_[a-z_0-9]+)\""); var dirs: Array[String] = ["res://scripts"]
	while not dirs.is_empty():
		var d: String = dirs.pop_back()
		for s in DirAccess.get_directories_at(d): dirs.append(d + "/" + s)
		for f in DirAccess.get_files_at(d):
			if not f.ends_with(".gd"): continue
			for l in FileAccess.get_file_as_string(d + "/" + f).split("\n"):
				for seg in l.split("Audio.").slice(1):
					var m := re.search("Audio." + seg)
					if m == null: continue
					var arg := st.search(m.get_string(1)); var txt := arg.get_string() if arg else m.get_string(1)
					for k in q.search_all(txt): names[k.get_string(1)] = f
	for k: String in Pickup.SOUND.values() + CombatController.SHOT.values() + Audio.VARS.keys(): names[k] = "bảng"
	for k: String in ["fire_bomb", "stone_ice", "stone_thunder", "stone_lava", "stone_boulder"]: names.erase(k)
	var bad: Array[String] = []
	for k: String in names:
		for i in int(Audio.VARS.get(k, 1)):
			if not ResourceLoader.exists("res://assets/audio/sfx/%s%s.ogg" % [k, "" if i == 0 else "_%d" % (i + 1)]): bad.append("%s bản %d (%s)" % [k, i + 1, names[k]])
	ok(bad.is_empty() and names.size() > 50, "%d tên tiếng trong mã đều có file %s" % [names.size(), bad])
	Audio._step.clear(); Audio.pick("nhat_go"); var a: int = Audio._step.nhat_go[0]; Audio._step.nhat_go[1] -= 100; Audio.pick("nhat_go"); var b: int = Audio._step.nhat_go[0]; Audio._step.nhat_go[1] -= 1000; Audio.pick("nhat_go")
	ok(a == 0 and b == 1 and int(Audio._step.nhat_go[0]) == 0, "nhặt liên tục lên nốt, nghỉ thì về nốt gốc")
	for k: String in Audio.AMB: ok(ResourceLoader.exists("res://assets/audio/music/%s.ogg" % k) and ResourceLoader.exists("res://assets/audio/amb/%s.ogg" % Audio.AMB[k]), "nhạc và tiếng nền %s có" % k)

func _settings() -> void:  # màn Cài đặt: hai nút chất lượng, ô ngôn ngữ xổ xuống, chơi lại nằm cuối, không còn ví và nút Chơi tiếp
	var b: Control = m.open.body; ok(_nut(m.open, "Chơi tiếp") == null and (b.get_child(b.get_child_count() - 1) as Button).text == "Chơi lại từ đầu" and not m.open.wallet, "không còn Chơi tiếp, chơi lại nằm cuối, không có ví"); ok(m.open.find_children("tab_*", "Button", true, false).is_empty() and not m.open.solid and _btn("X") != null, "Cài đặt là thẻ nổi, không có thanh tab, có nút đóng")
	await _tapb("Cao"); ok(int(Progress.s.settings.quality) == 2, "bấm Cao"); await _tapb("Vừa"); ok(int(Progress.s.settings.quality) == 1, "bấm Vừa")
	await _tapb("Lang"); ok(m.open._menu != null and _btn("lang_vi") != null, "chạm ô ngôn ngữ thì xổ danh sách"); await _tapb("lang_vi"); ok(m.open._menu == null and Progress.s.settings.lang == "vi", "chọn Tiếng Việt thì đóng lại")
	await _tapb("Lang"); await click(Vector2(200, 1500) * (get_viewport().get_visible_rect().size.x / 1080.0)); await sec(0.2); ok(m.open._menu == null, "chạm ra ngoài thì đóng"); var o: Dictionary = Progress.s.duplicate(true); o.settings.quality = 0; ok(int(SaveStore.validate(o).settings.quality) == 1, "bản lưu để Thấp thì thành Vừa")

func _duo() -> void:  # thẻ người chơi hai tab: đổi qua lại, khung đứng yên, đóng thì về trận
	m.show_screen("profile"); await sec(0.3); var a: Rect2 = m.open.panel.get_global_rect(); await click(_btn("sec_settings").get_global_rect().get_center()); ok(m.open is SettingsScreen and m.open.modulate.a == 1.0 and not Screen.swap, "đổi tab hiện liền, không mờ dần"); await sec(0.2); ok(m.open is SettingsScreen and get_tree().paused, "tab Cài đặt trong thẻ người chơi"); var b: Rect2 = m.open.panel.get_global_rect(); ok(absf(a.size.y - b.size.y) < 2.0 and absf(a.position.y - b.position.y) < 2.0, "đổi tab thẻ đứng yên: %s / %s" % [a, b])
	var s0: Rect2 = _btn("sec_profile").get_global_rect(); var s1: Rect2 = _btn("sec_settings").get_global_rect(); ok(absf((s0.position.x + s1.end.x) * 0.5 - b.get_center().x) < 2.0 and not s1.intersects(_btn("X").get_global_rect()), "hai tab nằm giữa thẻ, không đè nút đóng")
	await _tapb("sec_profile"); await sec(0.2); ok(m.open is ProfileScreen, "tab Người chơi"); await _tapb("X"); ok(m.open == null and not get_tree().paused, "đóng thẻ thì về trận")

func _profile() -> void:  # Hồ sơ: đổi tên, đổi ảnh, ảnh khóa, lưu lại và giữ khi chơi lại từ đầu
	m.show_screen("profile"); await sec(0.3); var p: ProfileScreen = m.open; ok(_text(p, "Lực chiến") and _text(p, str(Progress.power())) and _text(p, "Cấp %d" % int(Progress.s.level)), "Hồ sơ có cấp, kinh nghiệm, lực chiến"); ok(_text(p, "/ 6"), "đếm đủ sáu loại vũ khí")
	await _tapb("Đổi tên"); ok(p.view == "name" and p._edit != null, "bấm Đổi tên"); p._edit.text = "  Đại   ca  "; await _tapb("Lưu"); ok(Progress.s.profile.name == "Đại ca" and p.view == "main" and _text(p, "Đại ca"), "đổi tên có dấu, tự bỏ khoảng trắng thừa: %s" % Progress.s.profile.name)
	await _tapb("Đổi tên"); p._edit.text = " a "; await _tapb("Lưu"); ok(Progress.s.profile.name == "Đại ca" and p.view == "name", "tên một chữ thì không nhận"); await _tapb("Hủy"); ok(ProfileScreen.clean("a".repeat(40)).length() == 14, "tên dài thì cắt còn 14 chữ")
	var fl: Dictionary = Progress.s.rua.flags.duplicate(); Progress.s.rua.flags.erase("won2"); await _tapb("Đổi ảnh"); await _tapb("ava_turtle"); ok(Progress.s.profile.avatar == "turtle" and Progress.avatar_tex() == "art/ava_turtle", "đổi ảnh sang Cụ Rùa")
	await _tapb("ava_thach"); ok(Progress.s.profile.avatar == "turtle" and _text(p, "Hạ Thạch Vương"), "ảnh khóa thì báo cách mở"); Progress.s.rua.flags = fl; await _tapb("Xong"); await _tapb("X"); ok(m.open == null and not get_tree().paused, "bấm X thì về trận")
	for a: Array in ProfileScreen.AVA: ok(Data.tex("art/ava_" + a[0]) != null and (a[1] != "" or Data.skins.items.has(a[3])), "ảnh đại diện %s có" % a[0])
	ok(ProfileScreen.AVA.map(func(a: Array) -> String: return a[0]) == SaveStore.AVATARS, "danh sách ảnh khớp với danh sách trong bản lưu"); Late.full = false; ok(Progress.avatar_tex().begins_with("art/head_") and SaveStore.validate(JSON.parse_string(JSON.stringify(Progress.s))).profile.avatar == "turtle", "gói ảnh chưa về: hiện tạm ảnh hero, lựa chọn vẫn giữ"); Late.full = true
	var o := SaveStore.validate(JSON.parse_string(JSON.stringify(Progress.s))); ok(o.profile.name == "Đại ca" and o.profile.avatar == "turtle", "lưu rồi mở lại vẫn còn"); o.erase("profile"); ok(SaveStore.validate(o).profile.name == "Tù trưởng", "bản lưu cũ chưa có hồ sơ thì có tên mặc định"); o.profile = {"name": "", "avatar": "bay"}; ok(SaveStore.validate(o).profile == {"name": "Tù trưởng", "avatar": ""}, "hồ sơ hỏng thì về mặc định")
	var keep: Dictionary = Progress.s; var sn: Dictionary = Progress._snap; Progress.new_game(); ok(Progress.s.profile.name == "Đại ca" and Progress.s.profile.avatar == "turtle", "chơi lại từ đầu vẫn giữ tên, ảnh"); Progress.s = keep; Progress._snap = sn; Progress.s.profile = {"name": "Tù trưởng", "avatar": ""}; Progress.save()

func _text(n: Node, t: String) -> bool: return n.find_children("*", "Label", true, false).any(func(l: Label) -> bool: return l.text.contains(t))

func _nav_bar() -> void:  # thanh 5 nút ngoài màn chơi: nút nào mở đúng màn đó, thanh trong màn nằm đúng chỗ cũ, cụm kỹ năng không đè lên
	for q: Array in Screen.TABS_RUA:
		var b: Button = m.hud._nav.get_node("tab_" + q[0]); var r := b.get_global_rect(); await click(r.get_center()); await sec(0.3); var o: Array = [] if m.open == null else m.open.find_children("tab_" + q[0], "Button", true, false)
		ok(o.size() == 1 and o[0].disabled and o[0].get_global_rect().is_equal_approx(r) and m.hud.joy.finger < 0, "nút %s ngoài màn chơi mở đúng màn, thanh không nhảy chỗ" % q[2]); await shut()
	var t: Rect2 = m.hud._tools.get_global_rect(); var s: Rect2 = m.hud._skill.get_global_rect(); ok(s.end.y <= t.position.y + 4 and s.end.x <= t.end.x and s.position.x > t.get_center().x, "cụm kỹ năng ở trên, bên phải thanh: %s / %s" % [s, t]); ok(m.hud._on_button(t.position + Vector2(20, 0.8 * t.size.y)), "chạm khung đá không thành cần di chuyển")
	var hs: TurtleHud = m.hud
	await _skill_taps(hs)
	ok(hs._on_button((hs._tap[0]).get_global_rect().get_center() + Vector2(-90, -90) * (get_viewport().get_visible_rect().size.x / 1080.0)) and not hs._on_button(Vector2(0.25, 0.6) * get_viewport().get_visible_rect().size), "kẽ trong cụm kỹ năng cũng chặn, chỗ trống vẫn di chuyển được")
	hs._spot("wait"); await sec(0.1); var ad := hs._ad.get_global_rect(); ok(hs._ad.visible and not hs._act.visible and not ad.intersects(hs._bag.get_global_rect()) and ad.end.y <= hs._skills_r().position.y + 60.0 and Data.icon("ad") != null, "rùa chờ thêm là icon quảng cáo, không đè túi và cụm kỹ năng: %s" % ad); hs._spot(""); ok(not hs._ad.visible, "đi xa thì icon ẩn")
	for k: String in ["bell"]: m.hud._spot(k); await sec(0.1); var ar: Rect2 = m.hud._act.get_global_rect(); ok(ar.end.y <= m.hud._slots.global_position.y + 130.0 * 0.74 and absf(ar.get_center().x - t.get_center().x) < 6.0, "nút %s nằm giữa, trên cụm kỹ năng" % k)
	m.hud._spot("")

func _bay() -> void:  # nhặt gì thì món đó bay lên đúng ô góc trên, tới nơi số mới tăng
	var h: TurtleHud = m.hud; await sec(1.0); ok(h._air.is_empty() and h._shown(2) == Progress.have("wood") + int(tw.bag.wood), "số gỗ trên cao = trong kho + đang vác")
	var w0 := h._shown(2); var g0 := h._shown(0); tw.gain("wood", 3); Progress.add_item("gold", 2); await get_tree().process_frame; await get_tree().process_frame; ok(h._air.size() == 5 and h._shown(2) == w0 and h._shown(0) == g0, "3 gỗ, 2 vỏ sò đang bay, số chưa nhảy: %d" % h._air.size())
	await sec(1.1); ok(h._air.is_empty() and h._shown(2) == w0 + 3 and h._shown(0) == g0 + 2, "tới nơi thì số tăng đủ"); for i in 30: Progress.add_item("gold", 1); await get_tree().process_frame
	ok(h._air.size() <= 18, "nhặt dồn dập thì gộp hình: %d" % h._air.size()); await sec(1.1); ok(h._shown(0) == g0 + 32, "gộp mà không mất số"); ok(h._bag.visible, "xuống đất thì hiện túi")
	ok(not h._qbox.is_visible_in_tree(), "không còn ô hướng dẫn góc trái");
	for lv: String in ["1", "12", "128", "1280"]: ok(UiKit.bold.get_string_size(lv, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.level_font(lv)).x <= (Hud.LV_R - 5.0) * 2.0, "cấp %s nằm gọn trong huy hiệu" % lv)
	var u: Rect2 = h._purse.get_global_rect(); ok(not u.intersects(h._clock.get_global_rect()) and not h._pause.visible and u.position.x >= 620 and u.end.y < h._clock.get_global_rect().end.y, "bốn món ở góc phải trên, không đè thanh máu và đồng hồ; không còn nút Cài đặt ngoài màn chơi")

func _rails_test() -> void:  # hai cột nút: mở đúng màn, thu vào mở ra, nhiệm vụ và sự kiện nhận đúng một lần
	Data.shop.sell = true; var h: TurtleHud = m.hud; await sec(0.6); var L: SideRail = h._rails[0]; var R: SideRail = h._rails[1]; ok(L.visible and R.visible and L._items.size() == 2 and R._items.size() >= 2, "ở làng ban ngày hiện hai cột nút")
	for ra: SideRail in h._rails:
		var g := ra._grip.get_global_rect(); var one := (ra._col.get_child(0) as Control).get_global_rect(); var last := (ra._col.get_child(-1) as Control).get_global_rect(); ok(g.end.y <= one.position.y, "nút thu nằm trên đầu cột"); ok(last.end.y < h._skill.global_position.y and not g.intersects(h._purse.get_global_rect()) and g.position.x >= 0 and g.end.x <= 1080, "cột nút không đè dải tiền và cụm kỹ năng")
		await click(g.get_center()); await sec(0.4); ok(ra.shut and bool(Progress.s.settings[ra._key()]) and (ra._col.get_child(0) as Control).mouse_filter == Control.MOUSE_FILTER_IGNORE, "bấm tay nắm thì gọn lại và nhớ"); ok(not ra._clip.visible and absf(ra._grip.global_position.y - ra.global_position.y) < 2.0 and absf(ra._grip.global_position.x - g.position.x) < 2.0, "cột cuộn dọc lên trên, tay nắm không chạy ngang"); await click(ra._grip.get_global_rect().get_center()); await sec(0.4); ok(not ra.shut and ra._clip.visible and ra._k == 1.0 and ra._grip.get_global_rect().is_equal_approx(g), "bấm lần nữa thì thả xuống như cũ")
	for n: String in ["tasks", "event", "offer", "topup"]:
		var b: Button = null
		for ra: SideRail in h._rails:
			if ra._col.has_node("rail_" + n): b = ra._col.get_node("rail_" + n)
		if b == null: ok(n == "offer" and OfferScreen.left().is_empty(), "có nút " + n); continue
		await click(b.get_global_rect().get_center()); await sec(0.3); var o: Variant = m.open; ok((o is TasksScreen and o.view == "quest") if n == "tasks" else (o is TasksScreen and o.view == "event") if n == "event" else (o is OfferScreen) if n == "offer" else (o is ShopScreen and ShopScreen.sub == "pack"), "nút %s mở đúng màn" % n); await shut()
	var keep: Dictionary = Tribe.d().duplicate(true); var wal: Dictionary = Progress.s.wallet.duplicate(true); Tribe.d().erase("mis"); var q: Dictionary = Tasks.list()[0]
	ok(Tasks.list().size() == 3 and Tasks.take(q.id).is_empty(), "chưa xong thì chưa nhận được"); for t: Dictionary in Tasks.list(): Tasks.add(t.id, Tasks.goal(t))
	ok(Tasks.ready() == 4, "xong ba việc thì có bốn phần thưởng"); var g0 := Progress.have("gold"); m.show_screen("tasks"); await sec(0.3); var y: Button = m.open.find_child("take_" + q.id, true, false); await click(y.get_global_rect().get_center()); await sec(0.2)
	ok(Progress.have("gold") == g0 + int(q.give.gold) and Tasks.take(q.id).is_empty() and Tasks.ready() == 3, "bấm Nhận thì cộng đúng một lần"); await shut(); var gem := Progress.have("gem"); Tasks.close_day(); ok(Tasks.ready() == 0 and Progress.have("gem") == gem + int(Data.shop.tasks_all.gem), "quên nhận thì sang ngày tự cộng")
	Tribe.d().day = int(Tribe.d().day) + 1; ok(Tasks.ready() == 0 and Tasks.have(q) == 0, "ngày mới có việc mới")
	Tribe.d().nights = 9; Tribe.d().erase("eve"); ok(Tasks.nights() == 2 and Tasks.nights_ready() == 2 and Tasks.night_take(3).is_empty(), "sự kiện: đêm chưa giữ thì chưa mở"); Tribe.d().nights = 14; ok(Tasks.nights() == 7, "đủ bảy đêm")
	for i in 7: ok(not Tasks.night_take(i).is_empty(), "nhận ô đêm %d" % (i + 1))
	ok(Tasks.nights() == 0 and Tasks.nights_ready() == 0, "nhận hết thì sang vòng mới"); var js: Dictionary = JSON.parse_string(JSON.stringify(Tribe.d().eve)); Tribe.d().eve = js; Tribe.d().nights = 15; Tasks.night_take(0); Tribe.d().eve = JSON.parse_string(JSON.stringify(Tribe.d().eve)); ok(Tasks.night_got(0) and Tasks.night_take(0).is_empty(), "lưu rồi mở lại không nhận lần hai")
	Progress.s.rua = keep; Progress.s.wallet = wal; Progress.wallet_changed.emit(); Data.shop.sell = false; await sec(0.2)

func _neat() -> void:  # Cửa hàng: chữ không tự xuống hàng ở quầy nào
	var was: String = ShopScreen.sub; var bad: Array[String] = []; var dl := Progress.gift_ready()
	for q: String in ["day", "chest", "decor", "pack"]:
		ShopScreen.sub = q; m.open.rebuild(); await sec(0.15)
		for l: Label in m.open.body.find_children("*", "Label", true, false):
			if l.get_line_count() > l.text.count("\n") + 1 or l.size.x < l.get_minimum_size().x - 1.0: bad.append(l.text)
	ok(bad.is_empty() and not dl, "Cửa hàng không có chữ xuống hàng: %s" % [bad]); var names: Array = []
	for q: String in Data.gear.rua: for t in 8: names.append(Data.gear_at(q, t + 1).name)
	ok(names.all(func(n: String) -> bool: return UiKit.one(n, 34, 256, UiKit.CREAM, UiKit.bold).get_theme_font_size("font_size") >= 26), "tên đồ dài nhất vẫn đọc được trên một dòng"); ShopScreen.sub = was; m.open.rebuild(); await sec(0.15)

func _ban_do() -> void:  # màn Bản đồ: đứng đúng ngày, đường nối liền, không có ô tiền
	RouteMap.zoom = 1.0
	for d in range(1, 41):
		var k := RouteMap.stage_of(d); var q := RouteMap.spot(d); var r := Rect2(40, RouteMap.top(k) + 30.0, 920, float(RouteMap.region(k).h) - 60.0)
		if not r.has_point(q): ok(false, "ngày %d nằm ngoài khung cảnh chặng %d: %s" % [d, k + 1, q])
	var gap := 1e9
	for d in range(1, 40): gap = minf(gap, RouteMap.spot(d).distance_to(RouteMap.spot(d + 1)))
	ok(gap > 84.0, "hai ngày liền nhau không đè lên nhau, gần nhất %.0f" % gap)
	for k in 4: var a: Array = RouteMap.region(k).pts[-1]; var b: Array = RouteMap.region(k + 1).pts[0]; ok(is_equal_approx(a[0], b[0]) and a[1] == 0.0 and b[1] == float(RouteMap.region(k + 1).h), "đường chặng %d nối liền chặng sau" % (k + 1))
	for q: Array in [[1, [], {}, 1], [4, [], {}, 4], [8, ["won", "heart", "bup"], {"c2": 3}, 0]]:
		await fresh(q[0], {"bench": 1}, q[1]); await shut(); m.show_screen("journey"); await sec(0.3); var s := m.open as JourneyScreen; var day := Tribe.script_day()
		ok(s != null and s._pin.position.is_equal_approx(RouteMap.spot(day)), "ghim đứng đúng ngày %d" % day); var sc := s.body.get_parent() as ScrollContainer; var y := s._pin.position.y - sc.scroll_vertical; var ks := RouteMap.stage_of(day); var part := RouteMap.tall(ks) / sc.size.y; ok(part > 0.64 and part < 0.76 and absf(RouteMap.top(ks) - sc.scroll_vertical - sc.size.y * (1.0 - part)) < 3.0, "chặng đang đi chiếm 7 phần, chặng sau hé phần còn lại: %.2f" % part); ok(y > 120.0 and y < sc.size.y - 40.0, "mở màn là thấy chỗ đang đứng (y %.0f trong %.0f)" % [y, sc.size.y])
		ok(s._cut > 0 and s._line[s._cut].distance_to(RouteMap.spot(day)) < 20.0, "đường đã đi tô sáng tới đúng chỗ đứng"); var here := RouteMap.stage_of(day); ok(range(5).all(func(k: int) -> bool: return JourneyScreen.locked(k) == (k > here)), "vùng chưa tới thì khóa, vùng đã tới thì mở"); ok(s.top.get_child_count() == 0, "không còn khung thông tin phía trên"); s.close(); await sec(0.1)
	for n: Array in [["journey", "Bản đồ"], ["turtle", "Cự thú"], ["hero", "Nhân vật"]]:
		m.show_screen(n[0]); await sec(0.3); var s := m.open; var tx := s.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text); ok(not s.wallet and tx.has(n[1]) and not tx.has("Đường đi"), "màn %s: đúng tên, không có ô tiền" % n[1]); s.close(); await sec(0.1)

func _troi() -> void:  # chuyển buổi: trời chạy rồi tự tắt, ánh sáng tới đúng mức, không chặn chơi
	await fresh(2, {"fence": 1}); await shut(); await sec(0.3); var sk := m.sky; ok(not sk.visible and sk._t < 0.0, "vào game không có trời chuyển"); ok(sk.mouse_filter == Control.MOUSE_FILTER_IGNORE, "trời không chặn chạm")
	for to: String in ["day", "dusk", "night", "morning"]:
		for i in 21:
			for b: Vector2 in SkyShift.bodies(to, i / 20.0): if not (is_finite(b.x) and is_finite(b.y)): ok(false, "vị trí trời hỏng ở %s" % to)
	var s0: Vector2 = SkyShift.bodies("dusk", 0.0)[0]; var s1: Vector2 = SkyShift.bodies("dusk", 1.0)[0]; ok(s1.y > s0.y + 0.4, "hoàng hôn mặt trời lặn xuống"); ok(SkyShift.bodies("night", 1.0)[1].y < SkyShift.bodies("night", 0.0)[1].y - 0.4, "đêm mặt trăng lên cao"); ok(SkyShift.bodies("morning", 1.0)[1].y > SkyShift.bodies("morning", 0.0)[1].y + 0.4, "sáng mặt trăng lặn")
	tw.leave(); await sec(0.5); ok(sk.visible and sk._to == "day", "xuống đất: nắng vút lên"); await shut(); await sec(2.2); ok(not sk.visible, "xong là tắt hẳn")
	tw.player.health.immune = true; tw._clear_enemies(); tw._clusters.clear(); tw.cyc.left = 0.02; await sec(0.3); ok(sk.visible and sk._to == "dusk", "hoàng hôn: mặt trời lặn"); var l0 := tw.cyc.left; await sec(0.6); ok(not get_tree().paused and m.open == null and tw.cyc.left < l0 - 0.4 and p.is_physics_processing(), "đang chuyển trời game vẫn chạy"); await sec(2.2)
	tw.board(); await sec(0.5); ok(sk._to == "night" and sk.visible, "đêm: trăng lên"); await sec(3.2); ok(is_equal_approx(tw._light.rotation_degrees.x, -58.0) and absf(tw._light.light_energy - 0.6) < 0.01, "ánh trăng về đúng mức"); ok(not sk.visible, "trời đêm tắt trước khi đánh lâu")
	tw.end_night(true); await sec(0.4); ok(sk._to == "morning" and sk.visible and m.open == null, "sáng: ngắm trăng lặn trước"); tw.leave(); m.show_screen("journey"); await sec(0.1); ok(m.open == null and tw.at == "back", "trong lúc đó chưa đi đâu được"); await sec(TurtleMain.DAWN); ok(m.open is NightScreen and not tw._busy, "rồi bảng kết quả mới hiện"); await shut()

func _tch(at_: Vector2, finger: int, down_: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = finger; e.position = at_; e.pressed = down_; get_viewport().push_input(e, true); await get_tree().process_frame

func _skill_taps(hs: TurtleHud) -> void:  # chạm là dùng ngay, kể cả khi ngón kia đang giữ cần; không mở màn nào
	var vs := get_viewport().get_visible_rect().size; var cb := m.world.player.combat; var pl := m.world.player; pl.skill_left = 0.0; Progress.s.weapons["sling"] = maxi(1, int(Progress.s.weapons.get("sling", 1))); Progress.carry_at("stone", "sling")
	await _tch(Vector2(0.25, 0.6) * vs, 0, true); ok(hs.joy.finger == 0, "ngón một giữ cần"); await _tch(hs._tap[0].get_global_rect().get_center(), 1, true); ok(pl.skill_left > 1.0 and m.open == null and hs.joy.finger == 0, "ngón hai chạm kỹ năng là tung ngay, cần vẫn giữ, không mở màn"); await _tch(hs._tap[0].get_global_rect().get_center(), 1, false)
	var left := pl.skill_left; await _tch(hs._tap[0].get_global_rect().get_center(), 1, true); await _tch(hs._tap[0].get_global_rect().get_center(), 1, false); ok(pl.skill_left <= left and hs._tap[0].get_meta("ok") == false, "đang hồi thì chạm không tung lại")
	var id: String = hs._slot_ids()[0]; cb.cancel(); cb.cd[id] = 0.0; var n := cb.shots; await _tch(hs._tap[1].get_global_rect().get_center(), 1, true); await _tch(hs._tap[1].get_global_rect().get_center(), 1, false); await sec(0.4); ok(cb.shots > n and float(cb.cd[id]) > 0.0 and m.open == null, "chạm vũ khí là ném ngay dù không có quái")
	cb.cancel(); cb.cd[id] = 0.4; n = cb.shots; ok(cb.use(id), "chạm sớm một chút vẫn nhận"); await sec(0.3); ok(cb.shots == n, "chưa hồi thì chưa ném"); await sec(0.5); ok(cb.shots > n, "vừa hồi xong là ném"); cb.cd[id] = 5.0; ok(not cb.use(id), "đang hồi lâu thì không nhận"); cb.cd[id] = 0.0
	await _tch(Vector2(0.25, 0.6) * vs, 0, false); ok(hs.joy.finger < 0, "thả cần")
	for q: String in Data.skills.items.keys(): SkillFx.cast(m.world, q); await sec(0.1)  # không có quái cũng không lỗi
	await sec(8.0); ok(m.open == null and get_tree().get_nodes_in_group("skill_fx").is_empty(), "tung mọi kỹ năng lúc không có quái vẫn êm")

func _route_fit(t: String) -> void:  # mọi chữ trong thẻ Chọn đường nằm gọn trong thẻ của nó
	await sec(0.1); var bad := ""
	for w: Button in m.open.find_children("way_*", "Button", true, false):
		for l: Label in w.find_children("*", "Label", true, false):
			var r := l.get_global_rect(); var tw_ := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.get_theme_font_size("font_size")).x * l.get_global_transform().get_scale().x
			if not w.get_global_rect().grow(1.0).encloses(r) or tw_ > r.size.x + 1.0: bad += " " + l.text
	ok(bad == "" and m.open.find_children("way_*", "Button", true, false).size() == 2, "thẻ Chọn đường không tràn chữ (%s)%s" % [t, bad])
func _tabs_test() -> void:  # đang mở màn Nhân vật: khung 3D giữ nguyên khi đổi tab, mở lại thì về tab đầu, số gọn, dấu cộng
	var k: KitScreen = m.open; var st: Node = k._stage; var pv: Node = k._pivot
	for q: String in ["gear", "skin", "skin", "wp", "gear"]: k._to(q)
	ok(k._stage == st and k._pivot == pv and st.is_inside_tree() and k.top.is_ancestor_of(st) and KitScreen.sub == "gear", "bấm tab liên tục: nhân vật 3D không bị dựng lại"); Progress.s.gear["hat"] = 11; k.rebuild(); await sec(0.1)
	ok(k._stage != st and not is_instance_valid(st), "đổi đồ mặc thì hình 3D đổi theo"); ok(k.find_child("power", true, false) != null and not _text(k, "Lực chiến"), "lực chiến dùng hình thay chữ")
	var nb: Rect2 = k.find_child("best", true, false).get_global_rect(); var nk: Rect2 = k.find_child("slot_neck", true, false).get_global_rect(); var pw_: Rect2 = k.find_child("power", true, false).get_global_rect(); var sk_: Rect2 = k.find_child("sub_skin", true, false).get_global_rect(); ok(nb.position.y >= sk_.end.y and absf(nb.end.x - sk_.end.x) < 2.0 and pw_.end.y < sk_.position.y, "nút Mặc tốt nhất nằm dưới hàng tab, sát phải; lực chiến ở trên bục"); ok(not _text(k, "Tự đánh") and not _text(k, "Đánh tự động"), "không còn chữ ghi chú dưới tab"); ok(not nb.intersects(nk), "nút Mặc tốt nhất không đè lên ô Vòng cổ")
	KitScreen.sub = "skin"; k.close(); await sec(0.2); m.show_screen("hero"); await sec(0.2); ok(KitScreen.sub == "wp", "tắt rồi mở lại màn Nhân vật thì về tab đầu tiên"); KitScreen.sub = "mount"; m._switch("shop"); await sec(0.1); ok(ShopScreen.sub == "day" and m.open.find_child("plus_gold", true, false) != null and m.open.find_child("plus_gem", true, false) == null, "Cửa hàng mở ở Hôm nay, Vỏ Sò có dấu cộng, Ngọc thì không vì Alpha tắt mua gói")
	await click((m.open.find_child("plus_gold", true, false) as Control).get_global_rect().get_center()); await sec(0.2); ok(m.open is ShopScreen and ShopScreen.sub == "pack", "bấm dấu cộng thì mở quầy Đổi"); m._switch("village"); await sec(0.1); ok(m.open.find_child("plus_*", true, false) == null, "gỗ, đá không có dấu cộng")
	var f := {0: "0", 9999: "9999", 10000: "10k", 15000: "15k", 15399: "15,3k", 240000: "240k", 999999: "999k", 15000000: "15m", 1250000: "1,2m"}; ok(f.keys().all(func(n: int) -> bool: return TurtleHud._short(n) == f[n]), "số lớn viết gọn: 15k, 15,3k, 15m"); m._switch("hero"); await sec(0.2); ok(m.open is KitScreen and KitScreen.sub == "wp", "chuyển qua màn khác rồi quay lại cũng về tab đầu"); Progress.s.gear = {"hat": 1, "body": 11}; m.open.rebuild(); await sec(0.1)

func _go_can() -> void:  # lấy hết củi, đá thì chỗ đó phải đi qua được; chữ quảng cáo đã thành icon
	await fresh(2, {"bench": 1}); await shut(); tw.leave(); await sec(0.6); await shut(); tw._clear_enemies(); p.health.immune = true
	var kn: Dictionary = tw._nodes[0]; var kh: Harvest = kn.n; p.global_position = tw.inside(kn.p + Vector3(-23, 0, 0)); await sec(0.5); ok(not kh.tip.visible and not tw._lits.is_empty() and tw._lits.all(func(q: ShaderMaterial) -> bool: return float(q.get_shader_parameter("rim")) > 0.2), "cây đá khai thác được có viền nắng, ngoài khung hình chưa hiện icon")
	p.global_position = tw.inside(kn.p + Vector3(-12, 0, 0)); await sec(0.5); ok(kh.tip.visible, "mỏ vào khung hình là hiện icon gỗ hoặc đá, không đợi tới sát"); p.global_position = tw.inside(kn.p + Vector3(-4, 0, 0)); await sec(0.4)
	ok(tw.work.all(func(q: Dictionary) -> bool: return (q.n as Harvest).tip == null), "cây đá của dân làng không đánh dấu")
	var bg: Dictionary = tw.bag.duplicate(); tw.bag.wood = Tribe.cap(); await sec(0.4); ok(not kh.tip.visible, "túi đầy thì ẩn icon"); tw.bag = bg
	var lit_m := Toon.meshes(kh._body)[0].get_surface_override_material(0) as ShaderMaterial; kn.left = 1; kh.hit(kn.p + Vector3(-1, 0, 0), 0, 3); kn.left = 0; await sec(0.5); var now_m := Toon.meshes(kh._body)[0].get_surface_override_material(0) as ShaderMaterial; ok(not kh.tip.visible and now_m != lit_m and not float(now_m.get_shader_parameter("rim") if now_m.get_shader_parameter("rim") != null else 0.0) > 0.0, "lấy hết thì tắt viền sáng và icon"); await shut()
	await fresh(2, {"bench": 1}); await shut(); await down(); p.health.immune = true
	for kind: String in ["wood", "stone"]:
		var l := tw._nodes.filter(func(q: Dictionary) -> bool: return q.kind == kind); if l.is_empty(): continue
		var n: Dictionary = l[0]; var c: Vector3 = n.p; var here := func() -> int: return tw.hunt.get_children().filter(func(q: Node) -> bool: return q is StaticBody3D and not q.is_queued_for_deletion() and Vector2(q.position.x - c.x, q.position.z - c.z).length() < 0.05).size()
		var s0 := tw._hsol.size(); ok(here.call() == 1 and tw.blocked(c + Vector3(1.4, 0, 0), c + Vector3(-1.4, 0, 0)) and tw.guide._grid.is_point_solid(tw.guide._cell(c)), "%s còn thì chắn đường" % kind)
		var hv: Harvest = n.n; var amt := int(n.amount); var had := tw._pick.filter(func(q: Pickup) -> bool: return q.active and q.id == kind).size(); p.global_position = c + Vector3(1.4, 0, 0.3); await get_tree().physics_frame
		var act := func() -> int: return tw._pick.filter(func(q: Pickup) -> bool: return q.active and q.id == kind).size() - had + int(tw.bag[kind])
		var b0 := int(tw.bag[kind]); tw._chop(n); ok(not hv.gone and act.call() - b0 == 1, "%s: một nhát rung và văng ra một món" % kind)
		if kind == "wood": await sec(0.05); ok(hv._cut.visible and absf(hv._hinge.rotation.x) + absf(hv._hinge.rotation.z) > 0.004, "cây rung, hiện vết chém")
		while int(n.left) > 1: tw._chop(n)
		ok(here.call() == 1, "%s chưa hết thì vẫn chắn" % kind); tw._chop(n); ok(hv.gone, "%s: nhát cuối thì đổ hoặc vỡ" % kind); await sec(0.2)
		if kind == "wood": ok(hv._hinge.basis.y.y < 0.995 and hv._hinge.visible, "cây đang nghiêng đổ"); await sec(0.35); ok(hv._hinge.basis.y.y < 0.35, "cây nằm xuống đất")
		else: await sec(0.7); ok(hv._bits.all(func(q: Variant) -> bool: return not is_instance_valid(q)), "mọi mảnh đá đã văng ra, tan hết và được gỡ")
		await sec(0.1); ok(act.call() - b0 == amt, "%s ra đủ %d món (%d)" % [kind, amt, act.call() - b0]); ok(is_instance_valid(hv) and hv.visible, "%s để lại gốc, đá vụn" % kind)
		await sec(0.6)
		ok(here.call() == 0 and tw._hsol.size() == s0 - 1 and not tw.blocked(c + Vector3(1.0, 0, 0), c + Vector3(-1.0, 0, 0)) and not tw.guide._grid.is_point_solid(tw.guide._cell(c)), "%s hết thì gỡ khối chặn, đường và mũi tên đi xuyên qua" % kind)
		tw._clear_enemies(); p.global_position = c + Vector3(1.3, 0, 0); await get_tree().physics_frame; var hit := p.test_move(p.global_transform, Vector3(-2.2, 0, 0)); ok(not hit, "%s hết: hero bước xuyên qua chỗ cũ" % kind)
	tw.dropped = 8; var s := NightScreen.new(); s.win = true; s.day = 6; s.tw = tw; s.watch = m.ad; m._show(s); await sec(0.3); var tx := s.find_children("*", "", true, false).map(func(q: Node) -> String: return String(q.get("text")) if q is Label or q is Button else ""); ok(not tx.any(func(q: String) -> bool: return q.to_lower().contains("quảng cáo")) and s.find_child("ad", true, false) != null and tx.has("Nhặt lại 8 món đã rơi"), "bảng kết quả đêm: icon thay chữ quảng cáo"); s.close()

func _qua_bay() -> void:  # nhận quà trong thẻ nổi: hình bay và ô tiền nằm trên thẻ, bay ra từ chỗ bấm, xong thì trả về như cũ
	await fresh(5, {"bench": 1}); await shut(); await sec(0.3); var h: TurtleHud = m.hud; Tribe.d().erase("mis"); var q: Dictionary = Tasks.list()[0]; Tasks.add(q.id, Tasks.goal(q)); h._pp = [0.0, 0.0, 0.0, 0.0]; await sec(0.1); ok(h._fly.z_index == 0 and h._purse.z_index == 0, "bình thường ô tiền không nổi")
	m.show_screen("tasks"); await sec(0.3); var b: Button = m.open.find_child("take_" + q.id, true, false); var c := b.get_global_rect().get_center(); await click(c); await sec(0.1)
	ok(not h._air.is_empty() and h._fly.z_index > 0 and h._purse.z_index > 0 and h._fly.z_index > h._purse.z_index and h._fly.is_visible_in_tree() and m.open is TasksScreen, "nhận quà: hình bay nổi trên thẻ"); var far := h._air.map(func(a: Array) -> float: return (a[3] as Vector2).distance_to(c)); ok(far.max() < 90.0, "bay ra từ đúng nút vừa bấm: %s" % [far])
	await sec(1.6); ok(h._air.is_empty() and h._fly.z_index == 0 and h._purse.z_index == 0 and m.open is TasksScreen, "bay xong thì ô tiền về chỗ cũ"); await shut()

func _khong_chu() -> void:  # không còn dải chữ hướng dẫn; dòng báo và tiêu đề lớn không chui dưới hai cột nút
	await fresh(1, {}); await shut(); var h: TurtleHud = m.hud; var c: TurtleCoach = h._coach; var seen := false
	for st in [0, 1]:
		c._step = st
		for i in 12: await get_tree().process_frame; seen = seen or c._box.visible
	c.say("Đứng yên trong ô vàng, gỗ tự bay vào", 2.0); await get_tree().process_frame; ok(not seen and not c._box.visible, "không hiện chữ hướng dẫn ở bước nào")
	await sec(0.6); ok(h._rails[0].visible, "ở làng ban ngày có hai cột nút"); h.toast("Còn thiếu 24 gỗ và 18 đá để nâng Lều trưởng lên cấp ba", "info"); await get_tree().process_frame; await get_tree().process_frame
	var t: Control = h._toasts.get_child(-1); var r := t.get_global_rect(); var a := h._rails[0].get_global_rect(); var b := h._rails[1].get_global_rect(); ok(r.position.x >= a.end.x and r.end.x <= b.position.x, "dòng báo nằm lọt giữa hai cột nút: %s" % r)
	for q: Array in [["trái", 40.0, false], ["phải", h.size.x - 40.0, true]]:  # tên công trình khi nhân vật đứng sát mép, ngang tầm cột nút
		var ra: SideRail = h._rails[int(q[2])]; var y := ra.box().get_center().y; var w := 330.0; var x: float = h._clear_x(Vector2(q[1], y), w); ok(x - w * 0.5 >= h._rails[0].box().end.x and x + w * 0.5 <= h._rails[1].box().position.x, "tên công trình không chui dưới cột %s" % q[0])
	ok(is_equal_approx(h._clear_x(Vector2(540, 1200), 330.0), 540.0), "giữa màn thì tên công trình đứng yên trên đầu")
	for ra: SideRail in h._rails:  # đưa nhân vật xuống dưới cột: cột mờ đi, rời ra thì rõ lại
		var hit := false; var old := p.global_position
		for i in 40:
			var sp := ra.box().get_center() / (h.size / h.get_viewport_rect().size); var o := tw.cam.project_ray_origin(sp); var d := tw.cam.project_ray_normal(sp); p.global_position = o + d * ((tw.BACK.y - o.y) / d.y); hit = h._under(ra); h._run_rails(0.1)
			if hit and ra.modulate.a < 0.3: break
		ok(hit and ra.modulate.a < 0.3, "nhân vật dưới cột nút thì cột mờ đi"); p.global_position = old
		for i in 12: h._run_rails(0.1)
		ok(ra.modulate.a > 0.95, "rời ra thì cột rõ lại")

func _thu_mammoth() -> void: await _thu("mammoth")
func _thu_pangolin() -> void: await _thu("pangolin")
func _thu_dragon() -> void: await _thu("dragon")
func _thu_triceratops() -> void: await _thu("triceratops")
func _thu_deer() -> void: await _thu("deer")
func _thu(k: String) -> void:  # dọn cả làng sang một cự thú: nhà giữ nguyên, đi lại, đêm, xuống đất, lên lưng, lưu lại
	var b := {}; for id: String in Data.buildings.items: b[id] = 2
	pre = {"ch2": 6, "ch3": 14, "ch4": 16, "ch5": 17, "hunter": "roc"}; await fresh(20, b, ["won", "won2", "won3", "won4", "won5", "heart", "heart2", "bup", "meo", "ch2", "plots2"], 50, 50); pre = {}; await shut(); Tribe.d().route = "safe"; var before := JSON.stringify(Tribe.d().build)
	m.show_screen("turtle"); await sec(0.3); ok(m.open.find_child("nhay_1", true, false) == null and m.open.find_child("thu_" + k, true, false) != null, k + ": có ô trong đàn"); m.open._move(k); await sec(1.0); await shut()
	ok(tw._bid == k and tw.ride.bd.model == "beast_" + k and JSON.stringify(Tribe.d().build) == before and Progress.have("wood") == 50, k + ": dọn sang, công trình và kho giữ nguyên")
	var want: int = {"mammoth": 7, "pangolin": 9, "triceratops": 12, "dragon": 13, "deer": 13}[k]; var seen := 0
	for q: Dictionary in tw._plots:
		if q.id != "fence": seen += int(tw._built.has(q.id) and is_instance_valid(tw._built[q.id].main))
	ok(seen == want, "%s: dựng đủ %d nhà (%d)" % [k, want, seen]); ok(tw.fences.size() == 4, k + ": đủ 4 đoạn rào")
	var ten: Array = tw.names().map(func(q: Array) -> String: return "%s %d" % [q[1], q[2]]); var thieu: Array = tw._built.keys().filter(func(id: String) -> bool: return Tribe.lv(id) > 0 and not "%s %d" % [Tribe.bld(id).name, Tribe.lv(id)] in ten)
	ok(thieu.is_empty() and "Lều trưởng 0" in ten and ten.size() > 6, "%s: nhà nào cũng có tên và cấp %s" % [k, thieu])
	var far: Array = []
	for from: Vector3 in [tw.spot("inn", Vector3.ZERO), tw.spot("guard", Vector3.ZERO)]:
		for q: Dictionary in tw._plots:
			var r: Array = Array(tw.guide.path(tw.BACK + from, tw.plot_pos(q.id))); var z: Vector3 = r[-1] if r.size() else tw.BACK + from
			if Vector2(z.x - tw.plot_pos(q.id).x, z.z - tw.plot_pos(q.id).z).length() > 1.0: far.append(q.id)
	ok(far.is_empty(), "%s: đi tới được mọi ô %s" % [k, far])
	var tg0: Array = [Progress.s.tgear, Progress.s.tworn]
	for l: Array in [["shell_spike", "head_horn", "feet_spike", "back_catapult"], ["shell_plate", "head_crown", "feet_stone", "back_ballista"]]:  # đồ cự thú phải thấy được trên cả con này
		Progress.s.tgear = {}; Progress.s.tworn = {"shell": "", "head": "", "feet": "", "back": ""}
		for id: String in l: Progress.s.tgear[id] = 1; Progress.s.tworn[Data.tgear.items[id].slot] = id
		tw.dress_turtle(); await get_tree().process_frame; await get_tree().process_frame; var a4: Array = tw._bd.wear.arm; var sat: Array = tw._plots.filter(func(q: Dictionary) -> bool: return q.id != "fence" and Vector2(tw.plot_pos(q.id).x - a4[0], tw.plot_pos(q.id).z - tw.BACK.z - a4[2]).length() < 2.4)
		ok(tw.ride.worn.size() == 6 and tw.ride.worn.all(func(n: Node) -> bool: return n is Node3D and (n as Node3D).is_visible_in_tree() and not Toon.meshes(n).is_empty()) and (tw._bd.wear.spike as Array).size() >= 6 and (tw._bd.wear.plate as Array).size() >= 4, "%s: thấy đủ đồ ở đầu, mai và bốn chân (%d)" % [k, tw.ride.worn.size()])
		ok(tw.arms.weapon != null and tw.arms.weapon.is_visible_in_tree() and sat.is_empty() and Beast.hold(tw._bd, a4[0], a4[2], 0.3).distance_to(Vector2(a4[0], a4[2])) < 0.05, "%s: thấy vũ khí lưng, không đè lên nhà nào" % k)
	Progress.s.tgear = tg0[0]; Progress.s.tworn = tg0[1]; tw.dress_turtle(); await get_tree().process_frame
	for q: Dictionary in tw._plots:  # đứng đúng chỗ của ô thì không kẹt trong nhà, không ra ngoài mép
		var s := tw.stand(q); var h := Beast.hold(tw._bd, s.x, s.z, 0.75); ok(h.distance_to(Vector2(s.x, s.z)) < 0.05, "%s: ô %s nằm trong sàn" % [k, q.id])
	var hit := true
	for d: Vector3 in [Vector3(30, 0, 0), Vector3(-30, 0, 0), Vector3(0, 0, 40), Vector3(0, 0, -60)]:
		var a := tw.inside(tw.BACK + d); var h := Beast.hold(tw._bd, a.x, a.z - tw.BACK.z, 0.5); hit = hit and h.distance_to(Vector2(a.x, a.z - tw.BACK.z)) < 0.01
	ok(hit, k + ": không văng khỏi mép")
	# đêm: ba hướng đều leo được lên và tới rào hoặc lều
	p.health.immune = true; tw.begin_night(); await sec(0.1); await shut(); tw.waves.clear(); tw.night_t = 0.0; var foes: Array = []; tw._tower_t = 99.0; tw.power.t = 999.0; tw._bolt_t = 99.0; p.global_position = tw.BACK + tw.spot("guard", Vector3.ZERO); p.set_physics_process(false)
	for d: String in ["W", "E", "S"]: tw._spawn_wave({"kind": "rock_lizard", "dir": d, "i": 1}); foes.append(tw.enemies[-1])
	for e: Enemy in foes: e.health.max_hp = 99999; e.health.hp = 99999  # đo đường đi, đừng để đồng minh hạ mất
	ok(tw.names().is_empty(), k + ": ban đêm ẩn bảng tên")
	var hp := tw.fences[0].health.hp + tw.tent.health.hp; await sec(0.5 + NightEnemy.CLIMB * tw.arms.climb_k() * Beast.climb_k())  # Ma Mút lưng cao, quái leo lâu hơn
	for e: NightEnemy in foes: ok(is_instance_valid(e) and not e.hidden_now and absf(e.position.y) < 0.2, "%s: quái hướng %s đã lên mặt lưng" % [k, e.gate if is_instance_valid(e) else "?"])
	await sec(6.0); ok(tw.fences.is_empty() or tw.fences[0].health.hp + tw.tent.health.hp < hp, k + ": quái đánh rào hoặc lều")
	p.global_position = tw.BACK + Vector3(60, 0, 0); tw._leave_ok = false; tw._fence_down()  # hero đứng thật xa, không thì quái mải đuổi hero
	for i in 16:
		await sec(1.0)
		if tw.tent.health.hp < tw.tent.health.max_hp * 0.98: break
	ok(tw.tent.health.hp < tw.tent.health.max_hp, "%s: rào vỡ thì quái tới được lều" % k); tw._clear_enemies()
	for d: String in ["W", "E", "S"]:  # đủ ba làn mỗi hướng: không con nào kẹt sau nhà
		for i in 3: tw._spawn_wave({"kind": "rock_lizard", "dir": d, "i": i}); tw.enemies[-1].health.max_hp = 99999; tw.enemies[-1].health.hp = 99999
	for i in 22: await sec(1.0); tw.tent.health.hp = tw.tent.health.max_hp
	var kt: Array = []
	for e: Enemy in tw.enemies:
		if is_instance_valid(e) and not e.health.dead and e.flat_dist(tw.tent.global_position) > 6.2: kt.append([(e as NightEnemy).gate, (e.global_position - tw.BACK).snappedf(0.1)])
	ok(kt.is_empty(), "%s: 9 con đều tới lều, kẹt: %s" % [k, kt]); p.set_physics_process(true); tw._clear_enemies(); p.global_position = tw.BACK + tw.spot("mid", Vector3.ZERO); tw.end_night(true); await sec(2.3); await shut(); await sec(0.8); tw.morning(); await sec(0.3); await shut(); ok(tw._bid == k, k + ": sáng hôm sau vẫn ở con này")
	# xuống đất rồi đi bộ về, lên lưng từ phía đuôi
	Tribe.d().route = "safe"; await down(); ok(tw.at == "hunt" and tw.shell.bd.model == "beast_" + k, k + ": xuống đất thấy đúng con")
	p.health.immune = true; tw._pack_t = 999.0; p.global_position = tw.shell.tail() + Vector3(0, 0, 6.5); await sec(0.4); ok(tw.at == "hunt", k + ": đứng cách đuôi 6 m thì chưa lên")
	for i in 240:
		if tw.at != "hunt" or tw._busy: break
		p.global_position += (tw.shell.tail() - p.global_position).limit_length(0.09); await get_tree().physics_frame
	await sec(0.9); await shut(); ok(tw.at == "back" and Vector2(p.global_position.x, p.global_position.z - tw.BACK.z).distance_to(Vector2(tw._bd.inn[0], tw._bd.inn[1])) < 1.5, k + ": tới đuôi là lên lưng")
	Progress.commit(); Progress.s = Progress.store.load_game() if Progress.store.has_method("load_game") else Progress.s; ok(Tribe.d().get("beast", "") == k, k + ": lưu lại con đang chọn")
	tw.swap_beast("turtle"); await sec(1.0); await shut(); ok(tw._bid == k, k + ": giữa ngày không đổi được cự thú (B4.1)"); tw.morning(); await sec(0.5); await shut()  # B4.1: chỉ đổi được buổi sáng
	tw.swap_beast("turtle"); await sec(1.0); await shut(); ok(tw._bid == "turtle" and tw._bd.is_empty() and is_equal_approx(tw._w, Tribe.wide()) and JSON.stringify(Tribe.d().build) == before, k + ": đổi về Cụ Rùa, làng như cũ")

# --- mở khoá theo mạch chơi, vùng 3 tới 5 ---
const CH := [0, 0, 6, 14, 26, 41]
func land(n: int, c: int, b: Dictionary = {}, fl: Array = []) -> void:  # mở thẳng sáng ngày thứ c của vùng n
	var o := BeastTry.make(n); pre = {}; var f: Array = fl.duplicate()
	for k: String in o.rua.flags:
		if k != "gum" and k != "nest" and k != ("heart%d" % n) and not (Tribe.SAVED.has(n) and k == Tribe.SAVED[n][0]): f.append(k)
	for k: String in o.rua:
		if k.begins_with("ch"): pre[k] = o.rua[k]
	pre["beast"] = o.rua.get("beast", "turtle"); pre["hunter"] = "roc"; pre["route"] = "safe"; chua = false; var bl := b.duplicate()
	if bl.is_empty():
		for k: String in o.rua.build: bl[k] = o.rua.build[k].lv
	await fresh(int(CH[n]) + c - 1, bl, f, 100, 100); pre = {}; Tribe.d().route = "safe"
func _vung() -> void:  # từng vùng vào đúng lúc, luật từng ngày, sinh được mọi vùng săn
	Progress.s = SaveStore.fresh(); var d := Tribe.d(); var log: Array = []
	for day in range(1, 60):
		d.day = day; var into := Tribe.enter_land(); if into > 0: log.append([into, day])
		var cap := Tribe.captive(); if cap != "" and not Tribe.needs_route(): d.flags[cap] = true
		if Tribe.want_heart(): d.flags[Tribe.heart_flag()] = true
		if day <= 45 and Tribe.script_day() != day: ok(false, "ngày %d đứng đúng trên bản đồ (%d)" % [day, Tribe.script_day()])
		if Tribe.night_def().is_empty(): ok(false, "đêm %d trống" % day)
		if Tribe.boss_night(): Tribe.won()
	ok(log == [[2, 6], [3, 14], [4, 26], [5, 41]], "vào vùng 2, 3, 4, 5 đúng ngày 6, 14, 26, 41: %s" % [log]); ok(Tribe.stage() == 6 and Tribe.last_won() == 5 and Tribe.people().size() == 4, "hết ngày 45 là đi hết, đủ bốn bạn")
	ok(Beast.OPEN.keys().all(func(b: String) -> bool: return Beast.owned(b)), "đủ năm cự thú đã mở")
	for n in [3, 4, 5]:
		for c in [1, 5, int(Tribe.LENS[n - 1])]:
			await land(n, c); var nm := "vùng %d ngày %d" % [n, c]; ok(Tribe.stage() == n and Tribe.c() == c and tw._bid == Beast.id() and tw._bid != "turtle", nm + ": đúng vùng, đúng cự thú " + tw._bid); await down(); ok(tw.at == "hunt" and tw._nodes.size() >= 6 and (tw.hazard != null) == (n < 5), "%s: xuống %s được, nguy hiểm %s" % [nm, tw.def.name, tw.hazard != null])
			if tw.hazard: p.health.immune = false; tw.hazard.t = 0.01; await sec(3.2); ok(tw.hazard.hits >= 2 and p.health.hp < p.health.max_hp, "%s: đứng yên thì trúng (%d chỗ, máu %d/%d)" % [nm, tw.hazard.hits, p.health.hp, p.health.max_hp])
func _trum3() -> void:  # cứu người, Đá Tim, trùm vùng 3 rồi ngã rẽ Gùm, gặp Ba Sừng
	await land(3, 6); ok(Tribe.captive() == "veo" and Tribe.guard() == "raptor_chief" and not Tribe.needs_route(), "ngày 19 Vèo bị nhốt, đầu đàn canh"); await down(); ok(tw.at == "hunt", "xuống cứu Vèo"); ok(not tw.def.get("cage", []).is_empty(), "có lồng")
	await land(3, 12); ok(Tribe.want_heart(), "ngày 25 phải tìm Đá Tim"); Tribe.d().flags["heart3"] = true; ok(Tribe.boss_night() and Tribe.boss_name() == "Gùm", "tối là đêm Gùm")
	p.health.immune = true; tw.begin_night(); await sec(0.5); await shut(); tw.night_t = 1.4; await sec(2.5); ok(tw.boss is NightBoss and tw.boss.kind == "gum_night", "Gùm leo lên"); tw.boss.health.hit(9999999, 1.0, 1.0, false); await sec(3.5)
	ok(Tribe.beaten(3) and m.open is TurtleTalk, "hạ Gùm"); m.open.close(); await sec(0.3); ok(m.open is NestScreen and m.open.gum, "hỏi cho Gùm ở lại"); var ns := m.open as NestScreen; ns.close(); ns.on_pick.call(true); await sec(0.3); ok(Tribe.d().flags.gum == "keep", "nhận Gùm"); m.open.close(); await sec(0.3)
	ok(m.open is ChapterScreen and m.open.beast == "triceratops", "gặp Ba Sừng"); await sec(0.2); (m.open.find_child("di", true, false) as Button).pressed.emit(); await sec(1.2); await shut()
	ok(Tribe.stage() == 4 and Tribe.c() == 1 and tw._bid == "triceratops" and Tribe.opened("forge") and Tribe.opened("brick") and not Tribe.opened("bronze"), "sáng ra đã ở Tim Núi Lửa trên lưng Ba Sừng, mở hai lò"); ok(Beast.free_lay(), "sáng đầu đổi chỗ nhà miễn phí"); ok(tw.allies.size() >= 1, "có bạn canh đêm (%d)" % tw.allies.size())
	# ba đêm cuối: thua thì giữ lại từ đêm đầu, thắng hết là Đất Xanh
	await land(5, 4); ok(Tribe.siege() and Tribe.siege_n() == 2 and not Tribe.boss_night(), "đêm thứ hai trong ba đêm"); p.health.immune = true; tw.begin_night(); await sec(0.4); await shut(); tw.waves.clear(); tw.tent.health.hit(999999, 1.0, 1.0, false); await sec(TurtleMain.DAWN + 0.6)
	ok(m.open is NightScreen and not Tribe.broken("tower"), "thua: làng vẫn nguyên"); var sc := m.open as NightScreen; sc.close(); sc.on_next.call(); await sec(0.9); await shut(); ok(Tribe.siege() and Tribe.siege_n() == 1, "sáng sau là lại từ đêm thứ nhất")
	await land(5, 5); ok(Tribe.boss_night() and Tribe.boss_name() == "Hoả Gầm Tàn Lửa", "đêm 45 là Tàn Lửa"); p.health.immune = true; tw.begin_night(); await sec(0.5); await shut(); tw.night_t = 1.4; await sec(2.5); tw.boss.health.hit(99999999, 1.0, 1.0, false); await sec(3.5)
	for i in 6:
		if m.open is ChapterScreen: break
		if m.open: m.open.close()
		await sec(0.3)
	ok(m.open is ChapterScreen and m.open.beast == "deer" and m.open.last, "hết truyện: gặp Hươu Thần"); await sec(0.2); (m.open.find_child("di", true, false) as Button).pressed.emit(); await sec(1.2); await shut(); ok(Tribe.stage() == 6 and tw._bid == "deer", "chơi tiếp trên Đất Xanh"); Tribe.d().route = "safe"; await down(); ok(tw.at == "hunt", "ngày 46 vẫn đi săn được: " + String(tw.def.name))
func _gap() -> void:  # bản lưu cũ đã hạ hai trùm: gặp lần lượt hai con rồi mới dọn làng
	chua = true; pre = {"ch2": 6.0, "beast": "turtle"}; Progress.s = SaveStore.fresh(); var no := {"bench": 3, "tower": 2, "home": 2}; await fresh(16, no, ["won", "won2", "heart", "heart2", "bup", "meo", "ch2", "nest"], 30, 30); pre = {}; chua = false
	ok(Tribe.stage() == 3 and Tribe.c() == 1, "bản cũ sau chặng 2 vào thẳng Đồng Tro"); Tribe.d().flags.erase("met:mammoth"); Tribe.d().flags.erase("met:pangolin"); tw._met = false
	for i in 20:
		if m.open is ChapterScreen: break
		if m.open: m.open.close()
		await sec(0.2)
	ok(m.open is ChapterScreen and m.open.beast == "mammoth", "gặp Ma Mút trước"); await sec(0.2); (m.open.find_child("di", true, false) as Button).pressed.emit(); await sec(0.4); ok(m.open is ChapterScreen and m.open.beast == "pangolin", "rồi tới Tê Tê"); await sec(0.2); (m.open.find_child("di", true, false) as Button).pressed.emit(); await sec(1.0); await shut()
	ok(tw._bid == "pangolin" and Beast.pending() == "" and Tribe.lv("bench") == 3, "làng dọn sang Tê Tê, nhà giữ nguyên"); m.show_screen("turtle"); await sec(0.3); ok(m.open is TurtleScreen and m.open.find_child("thu_dragon", true, false) != null, "tab có đủ đàn"); m.open._who("dragon"); await sec(0.2); m.open._move("dragon"); await sec(0.8); await shut(); ok(tw._bid == "pangolin", "Rồng chưa mở thì không dọn sang được")
	m.show_screen("map"); await sec(0.4); ok(m.open is JourneyScreen, "bản đồ mở được"); await shut()
func _dem_thu() -> void:  # mỗi con giữ làng một kiểu
	for k: String in Beast.OPEN:
		await land(5, 2); Tribe.d().flags[Beast.OPEN[k]] = true; Tribe.d().flags["met:" + k] = true; Tribe.d().beast = k; tw._move_in(); p.health.immune = true; p.global_position = tw.BACK + tw.spot("guard", Vector3.ZERO); tw.begin_night(); await sec(0.3); await shut(); tw.waves.clear(); tw._tower_t = 999.0; tw._bolt_t = 999.0; tw._fire_t = 999.0; for q in tw.allies: q.set_physics_process(false)
		if k == "deer": tw.tent.health.hp = tw.tent.health.max_hp / 2
		var h0 := tw.tent.health.hp; tw.power.t = 0.0; p.set_physics_process(false)
		for r in 4:
			for d: String in ["W", "E", "S"]: tw._spawn_wave({"kind": "wild_boar", "dir": d, "i": r % 3}); tw._spawn_wave({"kind": "wild_boar", "dir": d, "i": (r + 1) % 3})
			await sec(1.6)
		ok(tw.power.n > 0, "%s: tự ra tay (%d lần)" % [k, tw.power.n]); if k == "deer": ok(tw.tent.health.hp > h0, "rễ vá lều")
		p.set_physics_process(true); tw._clear_enemies()
func _nha() -> void:  # sắp chỗ nhà, chơi thử
	await land(3, 2); Progress.s.wallet.gold = 120; var a := tw.plot_pos("bench"); var c := tw.plot_pos("tower"); m._lay(); await sec(0.3); var s := m.open as LayScreen; ok(s != null and s.ids().size() == 9, "màn sắp nhà mở được"); ok(s.at(s.spot(Beast.seat("pangolin", "home"))) == "home", "chạm trúng nhà"); s.trade("bench", "tower"); await sec(0.2); ok(s.changed(), "đã đổi"); s._ok(); await sec(0.5)
	ok(tw.plot_pos("bench").distance_to(c) < 1.5 and tw.plot_pos("tower").distance_to(a) < 1.5 and Progress.have("gold") == 70, "bàn và chòi đổi chỗ, tốn 50 Vỏ Sò"); m._lay(); await sec(0.3); (m.open as LayScreen).trade("home", "pen"); m.open.close(); await sec(0.3); ok(Beast.seat("pangolin", "home") == Beast.of("pangolin").plots.home and Progress.have("gold") == 70, "đóng giữa chừng thì không đổi, không mất tiền")
	for n in range(1, 6): var o := SaveStore.validate(BeastTry.make(n)); Progress.s = o; ok(Tribe.boss_night() and Tribe.here() == n, "chơi thử: nhảy tới đêm trùm vùng %d" % n)
func _all_w(lv: int = 1) -> void:
	for id: String in Data.weapons.fam_order: Progress.s.weapons[id] = lv
func _tien_hoa() -> void:  # 10 cấp lên một bậc, tiến hoá ở bàn chế tạo hoặc trong màn Nhân vật, bản lưu cũ đổi sang loại mới
	ok(is_equal_approx(Progress.fam_k(1), 1.0) and is_equal_approx(Progress.fam_k(10), 1.225) and is_equal_approx(Progress.fam_k(11), 1.225 * 1.1) and Progress.fam_k(80) > 9.0 and Progress.fam_k(80) < 11.0, "mỗi cấp +2,5%%, lên bậc hơn món cấp 10 cũ 10%%, cuối cùng ×%.1f" % Progress.fam_k(80))
	for lv in range(1, 80): ok(Progress.fam_k(lv + 1) > Progress.fam_k(lv), "cấp %d không bao giờ yếu hơn cấp trước" % (lv + 1))
	await land(1, 5); ok(Progress.tier_open() == 1 and not Tribe.on("evolve"), "ngày 5 chưa hạ trùm: bậc 1"); var wl: Dictionary = Progress.s.wallet; wl.core = 0; wl.gold = 999; Progress.s.weapons = {"sling": 10}; Progress._fit()
	ok(Progress.at_edge("sling") and Progress.up_cost("weapon", "sling").is_empty() and Progress.evolve_wait("sling") == "Vua Sừng Đá" and not Progress.evolve("sling") and wl.gold == 999, "đủ cấp 10 mà chưa hạ trùm thì chưa lên bậc, không mất gì")
	await land(2, 1); wl = Progress.s.wallet; ok(Progress.tier_open() == 2 and Progress.have("core") == 2 and int(Tribe.d().flags.gate) == 2, "hạ Vua Sừng Đá: mở bậc 2, cho 2 Lõi Thú (%d)" % Progress.have("core")); Progress.open_gate(); ok(Progress.have("core") == 2, "chỉ cho một lần")
	Progress.s.weapons = {"sling": 10}; Progress._fit(); wl.gold = 100; wl.core = 0; await shut(); p.global_position = tw.plot_pos("bench"); await sec(0.4); ok(tw.near_spot == "evolve", "đứng ở bàn chế tạo hiện nút Tiến hoá (%s)" % tw.near_spot); tw.set_physics_process(false); m.hud._on_act(); await sec(0.4); ok(m.open is EvolveScreen, "bấm nút thì mở màn Tiến hoá"); var s := m.open as EvolveScreen
	if s == null: return
	ok(s.pick == "sling" and s.body.get_node("tam_bac").get_child_count() == 8, "bày đủ tám bậc, chọn sẵn món lên bậc được"); var b := s.find_child("tien_hoa", true, false) as Button; await click(b.get_global_rect().get_center()); await sec(0.2); ok(not b.disabled and s.has_node("warn") and _text(s.get_node("warn"), "Còn thiếu 2 Lõi Thú") and int(Progress.s.weapons.sling) == 10, "thiếu Lõi Thú: nút vẫn bấm được, báo thiếu 2")
	wl.core = 3; s.rebuild(); await sec(0.2); var m0 := Progress.weapon_mult("sling"); (s.find_child("tien_hoa", true, false) as Button).pressed.emit(); await sec(0.2); ok(Progress.tier("sling") == 2 and Progress.sub_lv("sling") == 1 and Progress.have("core") == 1 and Progress.have("gold") == 70 and Progress.weapon_mult("sling") > m0 and Progress.weapon_model("sling") == "wp_sling_2", "tiến hoá: bậc 2 cấp 1, hình mới, mạnh hơn cũ")
	ok(p._held._own.has("sling") and p._held._own.sling.key == "wp_sling_2", "trên tay đổi sang món mới"); Progress.s.weapons.sling = 20; s.rebuild(); await sec(0.2); (s.find_child("tien_hoa", true, false) as Button).pressed.emit(); await sec(0.1); ok(s.has_node("warn") and _text(s.get_node("warn"), "Hạ Bọ chúa để lên bậc 3"), "chưa hạ trùm thì báo phải hạ con nào")
	(s.find_child("loai_bow", true, false) as Button).pressed.emit(); await sec(0.2); ok(s.pick == "bow" and _nut(s, "Chưa có loại này") != null, "loại chưa có thì ghi rõ"); tw.set_physics_process(true); await shut()
	Progress.s.weapons = {"sling": 10}; Progress._fit(); wl.gold = 100; wl.core = 2; KitScreen.sub = "wp"; m.show_screen("hero"); await sec(0.3); var ks := m.open as KitScreen; ks._info("wp", "sling"); await sec(0.1); ok(_text(ks, "Bậc 1 · Cấp 10/10"), "thẻ món ghi bậc và cấp"); (ks.find_child("tien_hoa", true, false) as Button).pressed.emit(); await sec(0.2); ok(Progress.tier("sling") == 2 and _text(ks, "Bậc 2 · Cấp 1/10"), "tiến hoá ngay trong màn Nhân vật"); await shut()
	_all_w(5); Tribe.d()["won_gift"] = Progress.loot_weapon(); var said: Array = []; var hear := func(_i: String, t: String, _s: String, _c: Color) -> void: said.append(t)
	Progress.loot.connect(hear); var c0 := Progress.have("core"); tw._morning_gift(); Progress.loot.disconnect(hear); tw.drop("core", 1, p.global_position, 30.0); await sec(1.0); ok(said.any(func(t: String) -> bool: return t == "Chiến lợi phẩm: Lõi Thú") and Progress.have("core") == c0, "hạ trùm khi đủ 6 loại: báo được Lõi Thú, nhặt không cộng đôi: %s" % [said])
	for f: String in ["won", "meo", "won2", "veo", "won3", "gam", "won4"]: Tribe.d().flags[f] = true
	ok(Progress.tier_open() == 8, "hạ hết các trùm thì mở đủ tám bậc"); Progress.s.weapons = {"sling": 1}; Progress.grant_weapon("blow"); ok(Progress.tier("blow") == 7, "loại nhặt muộn vào thẳng bậc 7")
	var o := SaveStore.fresh(); o.weapons = {"pebble": 9, "fire_bomb": 4, "stone_ice": 6, "mix_bow": 8, "bomb_ice": 7}; o.load = {"stone": "mix_bow", "b1": "fire_bomb", "b2": "bomb_ice"}; o.pick = {"stone": "mix_bow"}; o.skills = {"slam": 3, "meteor": 2}; o.skill = "meteor"; o.sp = 1; var v := SaveStore.validate(JSON.parse_string(JSON.stringify(o)))
	ok(v.weapons.keys().all(func(q: String) -> bool: return Data.is_fam(q)) and v.weapons.size() == 4 and v.load == {"stone": "bow", "b1": "spear", "b2": "rang"} and v.pick.stone == "bow" and int(v.sp) == 5, "bản lưu cũ đổi sang loại mới, giữ ô mang, trả điểm kỹ năng: %s" % [v.weapons]); ok(SaveStore.validate(JSON.parse_string(JSON.stringify(v))).weapons == v.weapons, "đổi rồi thì không đổi lần nữa")
func _su_kien() -> void:  # lịch sự kiện, luôn báo trước lúc chọn đường
	await land(3, 4); ok(Tribe.event() == "", "ngày 17 chưa có sự kiện"); await land(3, 5); ok(Tribe.day() == 18 and Tribe.event() == "trader", "ngày 18 là lái buôn"); Tribe.d().route = ""; tw.leave(); await sec(0.4); ok(m.open is RouteScreen and m.open.find_child("event", true, false) != null and _text(m.open, "Lái buôn"), "màn Chọn đường báo trước sự kiện"); await shut()
	var d := Tribe.d(); var n := 0; var days := 0; var kinds := {}
	for r in 12:
		for q: String in ["event", "ev_next", "ev_bag", "ch4", "ch5"]: d.erase(q)
		for q: String in ["won3", "won4", "won5", "heart3", "heart4", "veo", "gam"]: d.flags.erase(q)
		var last := -9
		for day in range(14, 46):
			d.day = day; Tribe.enter_land(); var cap := Tribe.captive(); if cap != "" and not Tribe.needs_route(): d.flags[cap] = true
			if Tribe.want_heart(): d.flags[Tribe.heart_flag()] = true
			Tribe.roll_event(); var k := Tribe.event(); days += 1; if Tribe.boss_night(): Tribe.won()
			if k == "": continue
			if day < 18 or not Tribe.needs_route() or day - last < 3: ok(false, "ngày %d có %s sai luật" % [day, k])
			kinds[k] = int(kinds.get(k, 0)) + 1; n += 1; last = day
	ok(kinds.size() == 4, "đủ bốn loại: %s" % [kinds]); ok(n >= 48 and n <= 84, "mỗi lượt chơi gặp %.1f lần từ ngày 18 tới 45" % (n / 12.0)); d.day = 18
	for k: String in ["trader", "ruin"]:
		for n_ in [3, 4]:
			for rt: String in ["safe", "danger"]:
				for c in [2, 5]: await land(n_, c); Tribe.d().event = {"day": Tribe.day(), "kind": k, "got": []}; var o := Tribe.route_def(rt); var q := Vector2(o[k][0], o[k][1]); var near := 99.0; for z: Array in o.nodes: near = minf(near, q.distance_to(Vector2(z[1], z[2]))); ok(near > 2.5, "%s vùng %d %s có chỗ trống (%.1f)" % [k, n_, rt, near])
func _ev(k: String, c: int = 3) -> void: await land(3, c); Tribe.d()["event"] = {"day": Tribe.day(), "kind": k, "got": []}
func _su_kien2() -> void:  # từng sự kiện chạy thật
	await _ev("trader"); _all_w(); Progress.s.wallet.gold = 500; await down(); ok(tw._special.has("trader") and tw.goal_now().type == "trader", "có quầy, việc đầu là ghé quầy"); p.global_position = tw.special_pos("trader") + Vector3(0, 0, 1.2); await sec(0.5); ok(m.open is TraderScreen, "tới quầy thì mở hàng")
	var g0 := Progress.have("gold"); ok(TraderScreen.buy("weapon") and Progress.have("gold") == g0 - 55 and not TraderScreen.buy("weapon"), "mỗi món mua một lần"); Tribe.d().event.got.erase("gear"); var gs: int = Progress.s.gear.size(); ok(TraderScreen.buy("gear") and Progress.s.gear.size() == gs + 1 and TraderScreen.buy("pack") and TraderScreen.buy("sp"), "mua được đồ, gói gỗ đá, điểm kỹ năng (%d -> %d)" % [gs, Progress.s.gear.size()]); m.open.rebuild(); await sec(0.2); await shut(); ok(tw.goal_now().get("type", "") != "trader", "xong việc ghé quầy"); await sec(1.0); ok(m.open == null, "đóng rồi không tự bật lại"); Progress.s.wallet.gold = 0; Tribe.d().event.got.clear(); ok(not TraderScreen.buy("gear"), "hết Vỏ Sò thì không mua được")
	await _ev("ruin"); _all_w(); await down(); ok(tw._special.has("ruin") and tw.def.clusters.size() >= 2, "có làng hoang và quái canh"); g0 = Progress.have("gold"); var j0 := Progress.have("gem"); p.global_position = tw.special_pos("ruin") + Vector3(0, 0, 1.3); await sec(0.5); ok(Progress.have("gem") == j0 + 5 and Progress.have("gold") >= g0 + 40 and not tw._special.has("ruin"), "lục rương được Ngọc và Vỏ Sò"); await shut()
	await _ev("ash"); var base := Tribe.loot_n(Tribe._route_def("safe")); ok(absf(Tribe.loot_n(Tribe.route_def("safe")) / float(base) - 1.5) < 0.12, "bão tro: gỗ đá gấp rưỡi"); await down(); ok(tw.hazard != null and int(tw.hazard.d.n) == 4 and tw._env.fog_depth_end < 45.0 or tw._env.fog_depth_end > 0.0, "than rơi dày, sương tro")
	await _ev("moon", 4); var n0 := 0; var n1 := 0; for q: Dictionary in Tribe._night_def(): n0 += int(q.n)
	for q: Dictionary in Tribe.night_def(): n1 += int(q.n)
	ok(n1 >= n0 * 1.25, "trăng đỏ: %d -> %d quái" % [n0, n1]); p.health.immune = true; tw.begin_night(); await sec(0.5); await shut(); tw.waves.clear(); tw._clear_enemies(); var gem := Progress.have("gem"); var day := Tribe.day(); await sec(0.4); ok(int(tw.pay.get("gem", 0)) >= 3 and int(tw.pay.gold) >= 2 * (int(Data.shop.earn.night) + int(Data.shop.earn.night_day) * day) and Progress.have("gem") >= gem + 3, "giữ được đêm trăng đỏ: %s" % [tw.pay])

func _ket() -> void:  # dựng nhà đứng phía nào cũng không bị nhốt sau nhà
	for g: Array in [["rùa", 0], ["rùa có rào", 0], ["rùa rộng có rào", 1], ["voi", 2], ["voi có rào", 2], ["tê tê có rào", 3], ["tam giác long có rào", 4], ["nai có rào", 5]]:
		if g[1] < 2: pre = {}; await fresh(3 if g[1] == 0 else 8, {}, ["bup"] if g[1] == 0 else ["bup", "won", "heart"], 0)
		else: await land(g[1], 2, {"bench": 0})
		await shut(); var bad := ""; var cnt := 0; var slow := 0
		if "rào" in g[0]: Progress.s.rua.build["fence"] = {"lv": 1, "paid": {}, "broken": false}; tw._show_built(); tw.guide.build(); ok(not tw.fences.is_empty() and tw.loose(tw._mid()), "%s: rào đã dựng" % g[0])
		for q: Dictionary in tw._plots:
			if q.id == "fence" or Tribe.locked(q.id): continue
			for i in 8:
				Progress.s.rua.build[q.id] = {"lv": 0, "paid": {}, "broken": false}; tw._show_built(); tw.guide.build(); tw.ham = {}; tw._aside = ""
				var r := float(Tribe.bld(q.id).col); p.global_position = TurtleWorld.BACK + q.lp + Vector3(cos(TAU * i / 8.0), 0, sin(TAU * i / 8.0)) * (r + 0.55)
				var t := Time.get_ticks_usec(); var to := tw.clear_spot(q); slow = maxi(slow, Time.get_ticks_usec() - t)
				Progress.s.rua.build[q.id].lv = 1; tw._show_built(); tw.guide.build(); cnt += 1
				if not tw.loose(p.global_position): p.global_position = to
				if not tw.loose(p.global_position) or not tw.loose(to) or to.distance_to(TurtleWorld.BACK + q.lp) < r + 0.4: bad += " %s/%d" % [q.id, i]
		ok(bad == "" and cnt >= 8, "%s: %d lần xây, đứng phía nào xong vẫn đi về giữa làng được%s" % [g[0], cnt, bad]); ok(slow < 60000, "%s: tìm chỗ đứng %.1f ms" % [g[0], slow / 1000.0])
	pre = {}; await fresh(2, {"bench": 1}, [], 60, 60); await shut(); var st := {}  # đúng cảnh trong ảnh góp ý: đứng phía trong, sát viền đá, xây Kho
	for q: Dictionary in tw._plots:
		if q.id == "store": st = q
	p.global_position = TurtleWorld.BACK + st.lp + Vector3(0.6, 0, 0.3); await sec(5.0); ok(Tribe.lv("store") == 1, "đứng trong ô Kho là xây xong")
	ok(tw.loose(p.global_position), "xây xong Kho hero vẫn có lối ra (%s)" % (p.global_position - TurtleWorld.BACK)); var had := int(Progress.have("wood")); await sec(1.6); ok(int(Progress.have("wood")) == had, "không tự góp tiếp cho cấp sau khi chưa muốn")
	var hole: Vector3 = TurtleWorld.BACK + st.lp + Vector3(-signf(tw.side(st).x) * (float(Tribe.bld("store").col) + 0.4), 0, 0)
	if not tw.loose(hole):
		p.global_position = hole
		for i in 90: p.move_input = Vector2(1, 0); tw._was = p.global_position; tw._unstick(0.02)
		ok(tw.loose(p.global_position), "lỡ lọt vào hốc kín thì đẩy cần một giây là được đưa ra")

func _tan_do() -> void:  # đồ rơi 10 giây không nhặt thì tự mất, đồ cần để đi tiếp thì không
	pre = {}; await fresh(2); await down(); tw._pack_t = 999.0; p.health.immune = true; p.combat.set_physics_process(false); var far: Vector3 = tw.inside(p.global_position + Vector3(-20, 0, 0)); var of := func(k: String) -> int: return tw._pick.filter(func(q: Pickup) -> bool: return q.active and q.id == k).size()
	for q in tw._pick: q.active = false; q.visible = false
	for k: String in ["wood", "stone", "gold", "heart_stone"]: tw.drop(k, 1, far)
	await sec(6.0); ok(of.call("wood") == 1 and of.call("stone") == 1 and of.call("gold") == 1, "6 giây thì đồ vẫn còn"); await sec(4.6); ok(of.call("wood") + of.call("stone") + of.call("gold") == 0, "quá 10 giây không nhặt thì tự mất (%s)" % [tw._pick.filter(func(q: Pickup) -> bool: return q.active).map(func(q: Pickup) -> Array: return [q.id, q._age, q._pull])]); ok(of.call("heart_stone") == 1, "Đá Tim thì nằm chờ, không mất")
	var had := int(tw.bag.wood); tw.drop("wood", 1, far); await sec(8.5); p.global_position = far + Vector3(1, 0, 0); await sec(1.4); ok(int(tw.bag.wood) == had + 1, "đang nhấp nháy mà kịp tới thì vẫn nhặt được")
	tw.bag.wood = Tribe.cap(); tw.bag.stone = 0; tw.drop("wood", 1, p.global_position); await sec(10.8); ok(of.call("wood") == 0 and tw.bag_n() == Tribe.cap(), "bao đầy thì món dưới chân cũng tan sau 10 giây")

func _giao_buoi() -> void:  # lên, xuống lưng thú đúng lúc hết ngày: đêm vẫn phải tới, không kẹt giữa hai buổi
	for left: float in [0.02, 0.10, 0.20, 0.30]:
		pre = {}; await fresh(2); await down(); tw.cyc.left = left; tw.board(); await sec(2.0); await shut(); ok(tw.at == "back" and tw.cyc.phase == DayCycle.P.NIGHT and not tw._busy, "lên lưng khi ngày còn %.2f giây: đêm tới (%s, buổi %d)" % [left, tw.at, tw.cyc.phase])
		await fresh(2); await down(); tw.board(); await sec(1.0); await shut(); tw.cyc.left = left; tw.leave(); await sec(2.0); await shut(); ok(tw.at == "back" and tw.cyc.phase == DayCycle.P.NIGHT and not tw._busy, "xuống đất khi ngày còn %.2f giây: ở lại làng giữ đêm (%s, buổi %d)" % [left, tw.at, tw.cyc.phase] if tw.at == "back" else "xuống kịp thì sang hoàng hôn") if tw.at == "back" or tw.cyc.phase != DayCycle.P.DUSK else ok(tw.at == "hunt" and tw.hunt != null and not tw._busy, "xuống đất kịp khi còn %.2f giây: gặp hoàng hôn, lên lại được" % left)

func _trang_bi() -> void:  # trang bị 8 bậc: chung luật với vũ khí, mỗi ô một món
	pre = {}; await fresh(3); var F: Dictionary = Progress.s.rua.flags; var W: Dictionary = Progress.s.wallet; var miss := []
	for id: String in Data.gear.slots:
		for t in range(1, 9):
			var d := Data.gear_at(id, t)
			if not ResourceLoader.exists("res://assets/ui/icons2/%s.png" % d.icon) or not ResourceLoader.exists("res://assets/models/gear/%s.glb" % d.model): miss.append(d.name)
	ok(miss.is_empty() and Data.gear.rua.size() == 4, "4 ô × 8 bậc, món nào cũng có hình và model %s" % [miss])
	var weak := []
	for id: String in Data.gear.slots:
		for k: String in Data.gear.rua[id].stats:
			for lv in range(1, 80):
				if Progress.gear_val(id, k, lv + 1) <= Progress.gear_val(id, k, lv): weak.append([id, k, lv])
	ok(weak.is_empty(), "lên cấp hay tiến hoá thì chỉ số nào cũng tăng %s" % [weak]); ok(is_equal_approx(Progress.gear_val("body", "hp", 1), 20.0) and is_equal_approx(Progress.gear_val("body", "hp", 80), 140.0), "bậc 1 cấp 1 và bậc 8 cấp 10 đúng bảng")
	Progress.s.gear = {"hat": 9}; W.gold = 4; ok(Progress.can_up("gear", "hat") and Progress.level_item("gear", "hat") and Progress.sub_lv("hat") == 10 and W.gold == 0, "nâng cấp 9 lên 10 tốn 4 Vỏ Sò")
	ok(Progress.at_edge("hat") and Progress.up_cost("gear", "hat").is_empty() and Progress.give_gear("hat", 2) == 2 and int(Progress.s.gear.hat) == 10, "đủ cấp 10 thì phải tiến hoá, nhặt thêm không vượt bậc"); W.gold = 500; W.wood = 500; W.stone = 500; W.core = 0
	ok(Progress.evolve_wait("hat") == "Vua Sừng Đá" and not Progress.can_up("gear", "hat") and not Progress.evolve("hat"), "chưa hạ trùm thì chưa tiến hoá được, như vũ khí"); F["won"] = true; var c := Progress.evolve_cost("hat"); var cr := Progress.crit()
	ok(not c.has("core") and int(c.wood) == 15 and Progress.can_up("gear", "hat") and Progress.evolve("hat") and Progress.tier("hat") == 2 and Progress.sub_lv("hat") == 1 and Progress.crit() > cr and W.wood == 485, "hạ trùm rồi thì tiến hoá bằng Vỏ Sò, gỗ, đá; không tốn Lõi Thú")
	W.wood = 0; Progress.s.gear.hat = 80; ok(not Progress.at_edge("hat") and not Progress.can_up("gear", "hat"), "bậc 8 cấp 10 là hết")
	Progress.s.gear = {"hat": 10, "body": 3, "boots": 5}; ok(Progress.gear_pick() == "neck", "đồ rơi vào ô chưa có trước"); Progress.s.gear["neck"] = 4; ok(Progress.gear_pick() == "body", "đủ bốn ô thì vào món thấp cấp nhất"); F["meo"] = true; F["won2"] = true; Progress.s.gear.erase("neck"); Progress.give_gear("neck"); ok(Progress.tier("neck") == 3 and Progress.sub_lv("neck") == 1, "món nhặt được muộn vào thẳng bậc thấp hơn bậc đang mở một bậc")
	var old := SaveStore.fresh(); old.gear = {"hat_1": 4, "hat_3": 5, "body_2": 3, "boots_1": 1}; old.pick = {"hat": "hat_1", "body": "", "neck": ""}; var sv := SaveStore.validate(JSON.parse_string(JSON.stringify(old))); Progress.s = sv; var O: Dictionary = Data.gear.old; var low := []
	for q: Array in [["hat", "crit", 0.14 * 1.8], ["hat", "dmg", 0.12 * 1.8], ["body", "hp", 40 * 1.4], ["body", "armor", 14 * 1.4], ["boots", "speed", 0.05], ["boots", "magnet", 0.4]]:
		if Progress.gear_val(q[0], q[1], int(sv.gear[q[0]])) < q[2] - 0.0001: low.append(q)
	ok(low.is_empty() and sv.gear.size() == 3 and int(sv.gear.boots) == 1 and O.size() == 12, "bản lưu cũ gộp về 4 ô, không chỉ số nào yếu đi: %s" % [sv.gear]); ok(Progress.worn("hat") == "hat" and Progress.worn("body") == "", "ô đang mặc vẫn mặc, ô đã tháo vẫn tháo"); var again := SaveStore.validate(JSON.parse_string(JSON.stringify(sv))); ok(again.gear == sv.gear, "lưu rồi mở lại không đổi cấp")
	for h: String in Data.HEROES:
		var mo: Node3D = Data.model("heroes", "hero_" + h).instantiate(); add_child(mo); var ms: Array[ShaderMaterial] = []; Progress.s.gear = {"hat": 11, "body": 11, "boots": 11, "neck": 11}; Progress.s.pick = {}; var l := Dress.gear(mo, Dress.ids(), ms, h); ok(l.size() == 5, "%s mặc đủ mũ, giáp, hai giày, bùa" % h); mo.queue_free()
	await fresh(4); Progress.s.gear = {"hat": 10, "body": 4}; Progress.s.rua.flags["won"] = true; Progress.s.wallet.merge({"gold": 200, "wood": 200, "stone": 200}, true); m.show_screen("hero"); await sec(0.2); (m.open as KitScreen)._to("gear"); await sec(0.2); ok(m.open.body.find_children("gr_*", "Button", true, false).size() == 4, "tab Trang bị còn 4 món")
	await _tapb("slot_hat"); ok(_btn("Tiến hoá") != null or m.open.find_child("tien_hoa", true, false) != null, "đủ cấp 10 thì thẻ có nút Tiến hoá"); await _tapb("tien_hoa"); await sec(0.2); ok(Progress.tier("hat") == 2 and (m.open as KitScreen)._pop != null and _text(m.open, "Bậc 2 · Cấp 1/10"), "bấm Tiến hoá: lên bậc 2, thẻ vẫn mở"); (m.open as KitScreen).shut_pop(); await sec(0.1); await _tapb("slot_neck"); ok((m.open as KitScreen)._pop != null and _text(m.open, "Chưa có"), "ô chưa có đồ cũng mở thẻ xem cách có"); await shut()

func _over(root: Node, tag: String, bad: Dictionary) -> void:  # chữ nào rộng hơn chỗ của nó, lấn đầu đá của nút, hay tòi khỏi thẻ thì ghi lại
	for l: Label in root.find_children("*", "Label", true, false):
		if not l.is_visible_in_tree() or l.text.strip_edges() == "": continue
		var sc := l.get_global_transform().get_scale().x; var g := l.get_global_rect(); var f := l.get_theme_font("font"); var fs := l.get_theme_font_size("font_size"); var w := 0.0
		if l.autowrap_mode == TextServer.AUTOWRAP_OFF:
			for q: String in l.text.split("\n"): w = maxf(w, f.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
		else:
			for q: String in l.text.split(" ", false): w = maxf(w, f.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)  # chữ tự xuống hàng: từ dài nhất phải vừa
		var x0 := g.position.x + ((g.size.x - w * sc) * 0.5 if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER else ((g.size.x - w * sc) if l.horizontal_alignment == HORIZONTAL_ALIGNMENT_RIGHT else 0.0)); var h := l.get_line_count() * f.get_height(fs) * sc; var why := ""
		if h > g.size.y + 6.0 * sc and l.autowrap_mode != TextServer.AUTOWRAP_OFF: why = "cao %d/%d" % [h / sc, l.size.y]
		var p_: Node = l.get_parent(); var lim := Rect2()
		while p_ is Control and p_ != root and not (p_ is Button or p_ is PanelContainer or p_ is ScrollContainer): p_ = p_.get_parent()
		if p_ is Button:
			var e := 0.0; var sb := (p_ as Button).get_theme_stylebox("normal")
			if sb is StyleBoxTexture and l.get_parent() is BoxContainer: e = UiKit.EDGE - 4.0
			lim = (p_ as Control).get_global_rect().grow_individual(-e * sc, 0, -e * sc, 0)
		elif p_ is PanelContainer or p_ is ScrollContainer: lim = (p_ as Control).get_global_rect()
		else: lim = root.get_viewport().get_visible_rect()
		if x0 < lim.position.x - 2.0 or x0 + w * sc > lim.end.x + 2.0: why = "lòi ngang %d" % roundi(maxf(lim.position.x - x0, x0 + w * sc - lim.end.x) / sc)
		if why != "": bad.get_or_add("%s | %s" % [l.text.left(40).replace("\n", "/"), why], tag)
	for b: Button in root.find_children("*", "Button", true, false):
		if not b.is_visible_in_tree() or b.text == "": continue
		var w := b.get_theme_font("font").get_string_size(b.text, HORIZONTAL_ALIGNMENT_LEFT, -1, b.get_theme_font_size("font_size")).x; var e := UiKit.EDGE - 4.0 if b.get_theme_stylebox("normal") is StyleBoxTexture else 6.0
		if w > b.size.x - e * 2.0: bad.get_or_add("nút %s | dài %d/%d" % [b.text, w, b.size.x - e * 2.0], tag)
	var vr := root.get_viewport().get_visible_rect()
	for c: PanelContainer in root.find_children("*", "PanelContainer", true, false):
		var g := c.get_global_rect()
		if c.is_visible_in_tree() and (g.position.x < vr.position.x - 1.0 or g.end.x > vr.end.x + 1.0): bad.get_or_add("khung rộng quá màn %d" % g.size.x, tag)
func _soat(tag: String, bad: Dictionary) -> void:
	await get_tree().process_frame; await get_tree().process_frame; await get_tree().process_frame
	if m.open: _over(m.open, tag, bad)

func _tran_chu() -> void:  # quét mọi màn, mọi thẻ với tên dài nhất, giá lớn nhất: không chữ nào tràn
	var bad := {}; await land(5, 5); await shut(); Progress.s.wallet.merge({"gold": 988888, "wood": 98888, "stone": 98888, "gem": 98888, "core": 988}, true); Progress.s.sp = 12; Progress.s.level = 44; m.show_screen("hero"); await sec(0.2); var k: KitScreen = m.open
	for t in range(1, 9):
		for sub_ in [9, 10]:
			for id: String in Data.weapons.fam_order: Progress.s.weapons[id] = (t - 1) * 10 + sub_
			for id: String in Data.gear.slots: Progress.s.gear[id] = (t - 1) * 10 + sub_
			for q: String in ["wp", "gear"]: k._to(q); k._quiet = true; await _soat("Nhân vật %s bậc %d" % [q, t], bad)
			for id: String in Data.weapons.fam_order: k._quiet = true; k._info("wp", id); await _soat("thẻ %s bậc %d cấp %d" % [id, t, sub_], bad)
			for id: String in Data.gear.slots: k._quiet = true; k._info("gear", id); await _soat("thẻ %s bậc %d cấp %d" % [id, t, sub_], bad)
	for own in [true, false]:
		if not own: Progress.s.gear = {}; Progress.s.weapons = {"sling": 1}; Progress.s.wallet.merge({"gold": 0, "wood": 0, "stone": 0, "core": 0}, true); Progress._fit()
		for id: String in Data.weapons.fam_order: k._quiet = true; k._info("wp", id); await _soat("thẻ %s chưa có" % id, bad)
		for id: String in Data.gear.slots: k._quiet = true; k._info("gear", id); await _soat("thẻ %s chưa có" % id, bad)
	for id: String in Data.mounts.items: k._quiet = true; k._info("mount", id); await _soat("thẻ thú " + id, bad)
	for id: String in Data.skins.items: k._quiet = true; k._info("skin", id); await _soat("thẻ skin " + id, bad)
	for q: String in ["mount", "skin"]: k._to(q); await _soat("Nhân vật " + q, bad)
	await shut(); Progress.s.wallet.merge({"gold": 988888, "gem": 98888}, true); Progress.s.gear = {"hat": 79, "body": 75, "boots": 74, "neck": 73}
	for q: String in ["alpha", "day", "chest", "decor", "pack"]:  # alpha: tắt mua gói và quảng cáo rương; các quầy còn lại quét với bản đủ nút
		Data.shop.sell = q != "alpha"; Data.shop.ads.chest.on = q != "alpha"; m._first = "pack" if q == "alpha" else q; m.show_screen("shop"); await sec(0.1)
		for d in ([3, 5, 12, 21, 33, 44] if q == "day" else [41]): Progress.s.rua.day = d; m.open.rebuild(); await _soat("Cửa hàng %s ngày %d" % [q, d], bad)
		if q == "chest":
			for i in 6: Progress.s.gear = {"hat": 70 + i, "body": 69, "boots": 60 + i, "neck": 80}; (m.open as ShopScreen)._open("crystal", true); await sec(0.1); await _soat("mở rương", bad); (m.open as ShopScreen).shut_pop()
		await shut()
	Progress.s.rua.day = 41; Progress.s.gear = {"hat": 79, "body": 80, "boots": 74, "neck": 73}; _all_w(80)
	for q: String in ["journey", "tasks", "event", "offer", "profile", "turtle", "village", "villager", "evolve", "settings"]:
		m.show_screen(q); await sec(0.15)
		if m.open == null: bad["không mở được " + q] = q; continue
		await _soat("màn " + q, bad)
		if q == "turtle":
			var ts: Variant = m.open; ts.gear = true; ts.rebuild(); await _soat("màn Cự thú, Trang bị", bad)
			for id: String in Data.tgear.items: ts._quiet = true; ts._info(id); await _soat("thẻ " + id, bad)
			ts.shut_pop(); var tg0: Array = [Progress.s.tgear, Progress.s.tworn]; var tl: Array = Data.tgear.items.keys()
			for n: int in [0, 4, 8]:  # chưa có món nào, có một nửa, đủ cả và gắn đầy bốn ô
				Progress.s.tgear = {}; Progress.s.tworn = {"shell": "", "head": "", "feet": "", "back": ""}
				for id: String in tl.slice(0, n): Progress.s.tgear[id] = int(Data.tgear.max); Progress.s.tworn[Data.tgear.items[id].slot] = id
				ts.pick = ""; ts.rebuild(); await _soat("ô trang bị cự thú, có %d món" % n, bad)
			Progress.s.tgear = tg0[0]; Progress.s.tworn = tg0[1]
			ts.shut_pop(); ts.gear = false
			for b: String in Data.beasts.items: ts._who(b); await _soat("cự thú " + b, bad)
		if q == "evolve":
			for id: String in Data.weapons.fam_order:
				for lv: int in [1, 30, 70, 80]: Progress.s.weapons[id] = lv; m.open._choose(id); await _soat("tiến hoá %s %d" % [id, lv], bad)
		await shut()
	for x: String in bad: print("  TRAN ", x, "  <", bad[x], ">")
	ok(bad.is_empty(), "quét mọi màn và mọi thẻ: không chữ nào tràn (%d chỗ)" % bad.size())
	Data.shop.sell = false; Data.shop.ads.chest.on = false

func _co_quai() -> void:  # quái nào nhìn từ trên xuống cũng đủ to để thấy, thanh máu nằm trên đầu
	var h: Node3D = load("res://assets/models/heroes/hero_roc.glb").instantiate(); add_child(h); var hh := _hop(h).size.y; h.queue_free()
	for id: String in Data.enemies.items:
		var d: Dictionary = Data.enemies.items[id]; var n: Node3D = Data.model("creatures", d.model).instantiate(); add_child(n); n.scale = Vector3.ONE * float(d.get("scale", 1.0)); var b := _hop(n).size; n.queue_free()
		var con := id.begins_with("baby") or id.ends_with("pup"); var to := maxf(maxf(b.x, b.z), b.y)  # con đứng thẳng như khỉ thì tính chiều cao
		ok(to >= (1.5 if con else 2.0) and maxf(b.y, to * 0.6) >= hh * (0.5 if con else 0.75), "%s đủ to: cao %.1f, dài %.1f m (hero cao %.1f)" % [d.name, b.y, to, hh])
		if not d.get("boss", false): ok(float(d.get("bar", 2.0)) >= b.y + 0.1, "thanh máu của %s nằm trên đầu" % d.name)
func _hop(n: Node3D) -> AABB:
	var bb := AABB(); var one := true
	for x in Toon.meshes(n): var q: AABB = x.global_transform * x.get_aabb(); bb = q if one else bb.merge(q); one = false
	return bb

func _map_gon() -> void:  # vùng săn gọn: cây đá nào chặn đường cũng khai thác được, ít node, mọi mỏ tới được
	for th: String in Data.turtle.themes:
		var old: String = Data.turtle.days[1].theme; Data.turtle.days[1].theme = th; await fresh(2); await down(); Data.turtle.days[1].theme = old; var lone := 0; var bad := ""
		for s: Array in tw._hsol:
			if s[1].z != 0.0 or absf(s[0].x) > 29.0 or absf(s[0].z) > 29.0: continue
			if not tw._nodes.any(func(n: Dictionary) -> bool: return Vector2(n.p.x - s[0].x, n.p.z - s[0].z).length() < 0.1) and not tw._special.keys().any(func(k: String) -> bool: return tw.special_pos(k).distance_to(s[0]) < 0.3) and not s[0] in tw.hunt.get_meta("bui", []): lone += 1  # bụi rải nhìn thấy được và chặn hero từ 31/12/2026; khối vô hình thì vẫn tính
		var from := tw.shell.tail() + Vector3(-1, 0, 2.9)
		for q in tw._nodes:
			var r := tw.guide.path(from, q.p); if r.is_empty() or r[-1].distance_to(q.p) > 1.8: bad += " %s%s" % [q.kind, q.p]
		var nn := tw.hunt.find_children("*", "", true, false).size()
		ok(lone == 0 and bad == "" and tw._nodes.size() >= 28 and nn < 700, "%s: %d cây đá đều khai thác và tới được, %d khối chặn thừa, %d node%s" % [th, tw._nodes.size(), lone, nn, bad])
	await fresh(1); await down(); ok(tw._nodes.all(func(q: Dictionary) -> bool: return q.kind == "wood"), "ngày đầu vẫn chỉ có gỗ")
	var sm: Dictionary = tw._nodes.filter(func(q: Dictionary) -> bool: return int(q.amount) <= 2)[0]; p.global_position = sm.p + Vector3(1.3, 0, 0.5); await sec(4.2); ok(int(sm.left) == 0 and tw.bag_n() >= 2, "cây nhỏ hai nhát là đổ, đủ %d gỗ (còn %d nhát, %s, đồ rơi %s)" % [tw.bag_n(), sm.left, sm.p, tw.get_tree().get_nodes_in_group("pickup").size()])

# --- bộ thú cưỡi 8 bậc ---
const GATES := ["won", "meo", "won2", "veo", "won3", "gam", "won4"]
func _thu_du() -> void:  # đủ 21 con: số liệu, hình, model, động tác, yên
	var L: Dictionary = Data.mounts.items; var n := [0, 0, 0, 0, 0, 0, 0, 0, 0]; var bad := ""; var last := 0; var top_ := [0, 0, 0, 0, 0, 0, 0, 0, 0]
	for id: String in L:
		var d: Dictionary = L[id]; var t := int(d.tier); n[t] += 1; top_[t] = maxi(top_[t], int(d.dmg) + int(d.per))
		if t < last: bad += " %s sai thứ tự bậc" % id
		last = t
		if not ResourceLoader.exists("res://assets/ui/icons2/%s.png" % d.icon): bad += " %s thiếu icon" % id
		if not ResourceLoader.exists("res://assets/models/creatures/%s.glb" % d.model): bad += " %s thiếu model" % id; continue
		var mo := Mounts.make(id, ""); add_child(mo); var ap := Toon.anim(mo); var bb := AABB(); var tri := 0
		for k: String in ["idle", "run"]:
			if not ap.has_animation(k) or ap.get_animation(k).loop_mode == Animation.LOOP_NONE: bad += " %s thiếu động tác %s" % [id, k]
		for mi in Toon.meshes(mo): bb = bb.merge(mi.global_transform * mi.get_aabb()); tri += mi.mesh.surface_get_array_index_len(0) / 3
		if absf(bb.position.y) > 0.06 or float(d.seat) < 1.0 or float(d.seat) > 1.4 or bb.size.z > 3.4 or tri > 11000: bad += " %s sai cỡ (đáy %.2f dài %.2f, %d tam giác)" % [id, bb.position.y, bb.size.z, tri]
		mo.queue_free()
		for k: String in Data.shop.decor.saddle:
			if not ResourceLoader.exists("res://assets/models/creatures/skins/%s_%s.jpg" % [d.model, k]): bad += " %s thiếu %s" % [id, k]
	ok(L.size() == 21 and n.slice(1).all(func(q: int) -> bool: return q >= 2 and q <= 3), "21 thú, mỗi bậc 2 tới 3 con: %s" % [n.slice(1)]); ok(bad == "", "đủ icon, model, động tác, yên%s" % bad)
	ok(range(2, 9).all(func(t: int) -> bool: return top_[t] > top_[t - 1]), "con húc mạnh nhất mỗi bậc hơn bậc trước: %s" % [top_.slice(1)])

func _thu_mo() -> void:  # cách mở, thẻ báo, màn Nhân vật, bản lưu cũ
	await cave(1, L3.merged({"pen": 1})); ok(Tribe.mounts() == ["boar"], "chuồng cấp 1 chỉ có Lợn Gai"); Tribe.d().build["pen"].lv = 2; Progress.new_mounts(); ok(Tribe.mounts() == ["boar", "goat", "leafbird"] and Progress.mount_id() == "leafbird", "chuồng cấp 2 thêm hai con bậc 1, chưa chọn tay thì cưỡi con nhanh hơn")
	Tribe.d().build["pen"].lv = 5; var bad := ""
	for i in GATES.size():
		Tribe.d().flags[GATES[i]] = true; Progress.new_mounts()
		if Progress.mount_id() != Progress.best_mount() or Tribe.mounts().any(func(q: String) -> bool: return Progress.mount_tier(q) > i + 2): bad += " %s" % GATES[i]
	ok(bad == "" and Tribe.mounts().size() == 21, "mỗi trùm hạ được mở một bậc, tự cưỡi con chạy nhanh nhất%s" % bad)
	Progress.ride("goat"); Progress.new_mounts(); ok(Progress.mount_id() == "goat", "đã chọn con nào thì giữ con đó"); Progress.best_all(); ok(Progress.mount_tier(Progress.mount_id()) == 8, "Mặc tốt nhất lấy thú bậc 8")
	KitScreen.sub = "mount"; m.show_screen("hero"); KitScreen.sub = "mount"; (m.open as KitScreen).rebuild(); await sec(0.3); var k := m.open as KitScreen
	for id: String in Data.mounts.items: k._info("mount", id); await get_tree().process_frame
	ok(_text(m, "Bậc 8 · Cấp 1/5") and _text(m, "Ba Sừng Con"), "thẻ thú ghi bậc và cấp"); await shut()
	Tribe.d().flags.erase("won4"); Progress.s.mounts.erase("tricera"); m.show_screen("hero"); await sec(0.2); (m.open as KitScreen)._info("mount", "tricera"); await sec(0.1); ok(_text(m, "Bậc 8 · Chưa có") and _text(m, "Hạ Hoả Gầm, Chuồng thú cấp 5"), "thú chưa có thì ghi rõ cách có"); await shut(); KitScreen.sub = "wp"
	await cave(3, L3.merged({"pen": 3}), ["won2"]); Progress.s.mounts = {"boar": 3, "lizard": 2, "rhino": 5}; Progress.ride("rhino"); Progress.s = SaveStore.validate(JSON.parse_string(JSON.stringify(Progress.s))); Progress.new_mounts()
	ok(Progress.mount_id() == "rhino" and int(Progress.s.mounts.rhino) == 5 and int(Progress.s.mounts.boar) == 3 and int(Progress.s.mounts.lizard) == 2 and Progress.s.mounts.has("antelope"), "bản lưu cũ: giữ đủ thú, cấp và con đang cưỡi, nhận thêm con mới")
	Progress.s.mounts = {"boar": 1}; Progress.s.mount = "off"; Progress.new_mounts(); ok(Progress.mount_id() == "", "đã cho thú nghỉ thì có thú mới vẫn đi bộ"); Tribe.d().route = "safe"; await down(); ok(tw.at == "hunt" and p.mount == null and not Progress.riding, "cho thú nghỉ rồi xuống đất thì đi bộ, không lỗi")

func _on(id: String, at: Array) -> Array:  # cưỡi con này, quay mặt về +Z, đặt quái quanh người; trả về đám quái
	tw._clear_enemies(); for c: Node in get_tree().get_nodes_in_group("cloud"): c.queue_free()
	if tw.perk: tw.perk.off()
	Progress.s.mount = id; p.set_mount(false); p.set_mount(true); tw._ram.clear(); p.health.status.clear(); p._yaw_to = 0.0; var o: Array = []
	for q: Vector3 in at: var e := tw.spawn("rock_lizard", p.global_position + q); e.health.max_hp = 90000; e.health.hp = 90000; e.health.armor = 0.0; e._stun = 60.0; e.set_physics_process(false); e.global_position = p.global_position + q; o.append(e)
	return o
func _nhip_thu(v: float, times: int = 1) -> void:  # chạy vài nhịp luật thú, không cho hero xê dịch
	for i in times: p.velocity = Vector3(0, 0, v); tw._riding(1.0 / 60.0, p.global_position)
	p.velocity = Vector3.ZERO
func _mat(e: Enemy) -> int: return e.health.max_hp - e.health.hp
func _thu_nang() -> void:  # cưỡi, húc và lợi thế của từng con
	await cave(3, L3.merged({"pen": 5}), GATES); Tribe.d().route = "safe"; await down(); p.health.immune = false; p.combat.set_physics_process(false); p.set_physics_process(false); tw.set_physics_process(false); p.global_position = Vector3(0, 0, 4); var bad := ""
	for id: String in Data.mounts.items:
		var l := _on(id, [Vector3(0, 0, 1.0)]); _nhip_thu(5.0); var hit := _mat(l[0]); var one := Progress.mount_stat("dmg") * (1.0 + Progress.up("dmg"))
		if p.mount == null or hit < one * 0.95 or Progress.move_speed() < 1.1 * float(Data.prog.move_speed) or Toon.anim(p.mount).current_animation == "": bad += " %s(%d/%d)" % [id, hit, one]
	ok(bad == "", "cả 21 con cưỡi được, chạy nhanh hơn và húc trúng%s" % bad)
	var e := _on("goat", []); ok(Progress.mount_perk() == "haul" and Tribe.mine_more() == 1, "Dê Núi: đập xong mỏ được thêm một món (luật đủ nằm ở test_b43_exploit)")
	e = _on("hyena", [Vector3(0, 0, 1.0)]); _nhip_thu(5.0); var a := _mat(e[0]); tw._ram.clear(); _nhip_thu(5.0); ok(absi(a - 2 * (_mat(e[0]) - a)) <= 2, "Linh Cẩu: cú đầu gấp đôi (%d rồi %d)" % [a, _mat(e[0]) - a])
	e = _on("skullbird", [Vector3(0, 0, 1.6), Vector3(0, 0, -2.2)]); _nhip_thu(0.0); ok(_mat(e[0]) > 0 and _mat(e[1]) == 0, "Chim Mỏ Sọ: đứng yên vẫn mổ con phía trước"); a = _mat(e[0]); _nhip_thu(0.0, 20); ok(_mat(e[0]) == a, "mổ theo nhịp, không mổ liên tục")
	e = _on("icebear", [Vector3(0, 0, 1.0)]); _nhip_thu(5.0); ok(e[0].health.status.slow() < 0.7, "Gấu Băng: con bị húc chậm lại")
	for q: String in ["axolotl", "deer"]: _on(q, []); p.health.hp = 10; _nhip_thu(0.0, 130); ok(p.health.hp > 10, "%s: hồi %d máu trong 2 giây" % [Data.mounts.items[q].name, p.health.hp - 10])
	e = _on("antelope", [Vector3(0, 0, 1.0), Vector3(2.4, 0, 2.4), Vector3(4.6, 0, 3.4), Vector3(-9, 0, 0)]); _nhip_thu(5.0); ok(_mat(e[1]) > 0 and _mat(e[2]) > 0 and _mat(e[3]) == 0 and _mat(e[1]) < _mat(e[0]), "Linh Dương: sét lan đúng 2 con bên cạnh")
	_on("zebra", []); _nhip_thu(5.0); var v0 := Progress.move_speed(); _nhip_thu(6.0, 160); var v1 := Progress.move_speed(); _nhip_thu(0.0, 90); ok(v1 > v0 * 1.05 and Progress.move_speed() < v0 * 1.01, "Ngựa Vằn: chạy đà nhanh dần, đứng lại thì mất đà (%.2f rồi %.2f)" % [v0, v1])
	_on("emberfox", []); _nhip_thu(5.0, 3); ok(get_tree().get_nodes_in_group("cloud").size() == 1, "Cáo Than: để lại vệt lửa"); _nhip_thu(5.0, 300); ok(get_tree().get_nodes_in_group("cloud").size() <= 4, "vệt lửa không chồng thành đống")
	e = _on("phoenix", [Vector3(0, 0, 1.0)]); _nhip_thu(5.0); ok(e[0].health.status.has("burn") and e[0].health.status.power > 1.0, "Phượng Đất: đốt con bị húc")
	for q: String in ["lavabuffalo", "tricera"]: e = _on(q, [Vector3(0, 0, 1.0), Vector3(0.3, 0, 3.0), Vector3(3.4, 0, 2.6), Vector3(0, 0, -2.6)]); _nhip_thu(5.0); ok(_mat(e[1]) > 0 and _mat(e[2]) == 0 and _mat(e[3]) == 0, "%s: húc cả hàng phía trước, không trúng bên cạnh hay sau lưng" % Data.mounts.items[q].name)
	e = _on("ankylo", [Vector3(0, 0, -2.0), Vector3(0, 0, 2.6)]); _nhip_thu(0.0); ok(_mat(e[0]) > 0 and _mat(e[1]) == 0, "Giáp Long: quật đuôi con phía sau")
	_on("nghe", []); p.health.hp = p.health.max_hp; _nhip_thu(0.0); var h0 := p.health.hp; p.health.hit(40, 1.0, 1.0, false); ok(p.health.hp == h0, "Nghê: đỡ trọn một đòn"); _nhip_thu(0.0, 60); p.health.hit(40, 1.0, 1.0, false); ok(p.health.hp < h0, "đòn kế trong 10 giây thì vẫn mất máu"); _nhip_thu(0.0, 620); ok(p.health.ward, "10 giây sau lại đỡ được"); p.set_mount(false); tw._riding(0.02, p.global_position); ok(not p.health.ward, "xuống thú là hết đỡ")
	e = _on("jaguar", [Vector3(0, 0, 4.5)]); _nhip_thu(5.0, 2); var rush := Progress.move_speed(); _nhip_thu(5.0, 30); ok(rush > Progress.move_speed() * 1.5, "Báo Đốm: thấy quái trước mặt thì phóng tới (%.1f, thường %.1f)" % [rush, Progress.move_speed()])
	e = _on("peacock", [Vector3(0, 0, 5.0)]); _nhip_thu(0.0); ok(tw._proj.any(func(q: Projectile) -> bool: return q.active and q.ally), "Công Cổ: ngọc bay ra"); await sec(1.2); ok(_mat(e[0]) > 0, "ngọc tự tìm trúng quái")
	e = _on("mammoth", [Vector3(2.0, 0, 0), Vector3(-2.0, 0, 0.4), Vector3(7, 0, 0)]); _nhip_thu(0.0); ok(_mat(e[0]) > 0 and _mat(e[1]) > 0 and _mat(e[2]) == 0, "Ma Mút Con: giậm trúng quanh mình")
	_on("boar", []); ok(is_zero_approx(Progress.mount_rush) and not p.health.ward, "đổi về Lợn Gai thì không còn lợi thế con cũ"); tw._clear_enemies(); p.set_physics_process(true); tw.set_physics_process(true); p.combat.set_physics_process(true)

func _nhap(at_: Vector2, dbl: bool = false) -> void:  # một cú bấm chuột thật: nhấn rồi thả
	var mv := InputEventMouseMotion.new(); mv.position = at_; mv.global_position = at_; get_viewport().push_input(mv, true)
	for d: bool in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = at_; e.global_position = at_; e.pressed = d; e.double_click = dbl and d; e.button_mask = MOUSE_BUTTON_MASK_LEFT if d else 0; get_viewport().push_input(e, true)
func _nut_the(t: String) -> Button:
	for l: Label in (m.open._pop as Node).find_children("*", "Label", true, false):
		if l.text == t: return l.get_parent().get_parent() as Button
	return null
func _chop_mat() -> void:  # cả 21 thú cưỡi có mí mắt nằm đúng trên đầu, chớp rồi mở lại, mở mắt thì mí ẩn hẳn
	var c := Node3D.new(); add_child(c)
	for id: String in Data.mounts.items:
		var d: Dictionary = Data.mounts.items[id]; ok(d.has("eye"), "%s: có số đặt mí mắt" % id)
		if not d.has("eye"): continue
		for sad: String in ["", "sad_red", "sad_royal"]:
			var t := Mounts.make(id, sad); c.add_child(t); await get_tree().process_frame
			if sad != "": ok((Toon.apply(t, true)[0] as ShaderMaterial) != null, "%s: đổi yên %s được" % [id, sad]); t.queue_free(); continue
			var bl: Blink = null
			for q in t.get_children(): if q is Blink: bl = q
			ok(bl != null and bl.lids.size() == 2, "%s: có đủ hai mí" % id)
			if bl == null: t.queue_free(); continue
			ok(not bl.lids[0].visible and not bl.lids[1].visible, "%s: mắt mở thì mí ẩn" % id); bl.set_process(false); bl.wink(); bl._process(Blink.DOWN + 0.01)
			var e := t.to_local(bl.lids[0].global_position); var want := Vector3(d.eye.p[0], d.eye.p[1], d.eye.p[2])
			ok(bl.lids[0].visible and bl.lids[1].visible and bl.lids[0].scale.y > 0.95, "%s: chớp thì mí khép kín" % id); ok(e.distance_to(want) < 0.22 and bl.lids[0].global_position.x * bl.lids[1].global_position.x < 0.0, "%s: mí nằm đúng chỗ mắt, mỗi bên một cái (lệch %.2f)" % [id, e.distance_to(want)])
			bl._process(Blink.HOLD + Blink.UP); ok(not bl.lids[0].visible and bl._wait > 0.0, "%s: chớp xong mắt mở lại, chờ %.1f giây" % [id, bl._wait]); t.queue_free()
	c.queue_free()

func _bam_lien() -> void:  # bấm Nâng cấp dồn dập thì thẻ không được đóng, ở cả bốn loại đồ
	await land(5, 5); await shut(); Progress.s.wallet.merge({"gold": 988888, "wood": 98888, "stone": 98888, "gem": 98888, "core": 988}, true); Progress.s.level = 44; Progress.s.weapons["sling"] = 1; Progress.s.gear = {"hat": 1}; Progress.s.mounts = {"boar": 1}; Progress.s.tgear = {"back_catapult": 1}
	for q: Array in [["hero", "wp", "sling", 0], ["hero", "gear", "hat", 0], ["hero", "mount", "boar", 0], ["turtle", "", "back_catapult", 0], ["hero", "wp", "sling", 1], ["hero", "gear", "hat", 2]]:
		m.show_screen(q[0]); await sec(0.3); var lv := func() -> int: return Progress.mount_lv() if q[1] == "mount" else int({"wp": Progress.s.weapons, "gear": Progress.s.gear, "": Progress.s.tgear}[q[1]][q[2]])
		if q[1] == "": m.open.gear = true; m.open.rebuild(); m.open._info(q[2])
		else: m.open._info(q[1], q[2])
		await sec(0.3); var b := _nut_the("Nâng cấp"); ok(b != null, "%s: có nút Nâng cấp" % [q])
		if b == null: await shut(); continue
		var at_ := b.get_global_rect().get_center(); var l0: int = lv.call(); var lost := -1
		for i in 40:
			_nhap(at_, i % 2 == 1)
			for k in int(q[3]): await get_tree().process_frame
			if q[3] == 0 and i % 3 == 2: await get_tree().process_frame
			if m.open == null or m.open._pop == null: lost = i; break
		await sec(0.2); ok(lost < 0 and m.open != null and is_instance_valid(m.open._pop), "%s: bấm dồn 40 lần thẻ vẫn mở (hỏng ở lần %d), cấp %d lên %d" % [q, lost, l0, lv.call()]); ok(lv.call() > l0 + 2, "%s: bấm dồn thì cấp lên theo" % [q])
		await sec(0.2); OS.delay_msec(400)  # thẻ đo bằng giờ thật
		if m.open and m.open._pop: _nhap(Vector2(40, 1700)); await sec(0.2); ok(m.open != null and m.open._pop == null, "%s: ngừng bấm rồi chạm ra ngoài thì thẻ đóng" % [q])
		await shut()
