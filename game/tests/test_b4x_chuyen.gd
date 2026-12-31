extends "res://tests/b4x_level.gd"
## Chạy trọn chuỗi ba ngày; lure trúng và hụt; đi vòng; hết giờ; gục giữa bước; sáng sau; cờ; đêm; bản lưu cũ.

func _ready() -> void:
	bat_dau("b4x_chuyen")
	var p_ := (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]
	for f: String in ([p_] if p_ != "" else ["_ngay1", "_ngay2", "_ngay3", "_di_bo", "_ket", "_than", "_hut", "_vong", "_gio", "_dem", "_cu", "_bo"]): await call(f)
	het("B4X_CHUYEN")

func _phuc_kich(id: String, so: int) -> void:
	ok(buoc() == id, "đang ở bước %s (%s)" % [id, buoc()])
	await dat(StoryDay._spots(tw.story.now())[0] + Vector3(0, 0, 1.5))
	ok(foes().size() == so, "%s: %d con nhảy ra (%d)" % [id, so, foes().size()])
	await diet()
	ok(buoc() != id, "%s: hạ hết thì sang bước kế" % id)

func _goi_lon() -> Array:  # tới gần khối để lợn chạy ra
	var o := tw.terrain.find(tw.story.now().into)
	await dat(o.solid[0] + Vector3(0, 0, 4.0)); xong_noi()
	var l := foes()
	for e: Enemy in l: e.set_physics_process(false)
	return l
func _huc(e: Enemy) -> void:  # Combat phát tín hiệu này khi con thú đâm vào vật cứng
	var o := tw.terrain.find(tw.story.now().into)
	e.crashed.emit(o.body, o.solid[0]); await sec(0.3)
func _truot(e: Enemy) -> void:  # một cú húc hụt: đang lao rồi đứng lại mà không trúng gì
	e.state = Enemy.St.ATTACK; await sec(0.1); e.state = Enemy.St.RECOVER; await sec(0.1)

func _ngay1() -> void:
	await ngay(1)
	ok(tw.story != null and tw.goal_now().text == "Lại gần bụi cỏ đang rung", "ngày 1: HUD lấy việc từ chuyện")
	ok(tw._clusters.is_empty() and tw.enemies.is_empty(), "ngày chuyện: không có tốp quái rải sẵn")
	await _phuc_kich("bui_1", 1); await _phuc_kich("bui_2", 2)
	var cap := int(Progress.s.level); await _phuc_kich("bui_3", 3)
	ok(int(Progress.s.level) == cap + 1, "bước có learn: xong là lên đúng một cấp (%d → %d)" % [cap, Progress.s.level]); xong_noi()
	var l := await _goi_lon()
	ok(buoc() == "lon" and l.size() == 1 and l[0].rock == 1, "lợn đá chạy ra, có giáp đá")
	await _huc(l[0])
	ok(buoc() == "go", "lợn húc vào đá thì xong bước dụ (%s)" % buoc())
	await diet()
	tw.count("gather", "wood", 6); await sec(0.1); ok(buoc() == "go" and tw.goal_now().have == 6, "gom dở thì chưa xong, HUD đếm 6/10")
	tw.count("gather", "wood", 4); await sec(0.3); ok(buoc() == "rung", "đủ 10 gỗ thì sang cảnh đất rung")
	ok(not Story.flag("nghe_rung"), "cảnh chưa xong thì chưa đặt cờ")
	await canh(3.0)
	ok(buoc() == "chay" and Story.flag("nghe_rung"), "cảnh đất rung xong: đặt cờ nghe_rung, tới đàn thú chạy")
	var n0 := tw.story.get_child_count(); await sec(1.5); xong_noi(); await sec(0.3)
	ok(tw.story.get_child_count() > n0 and tw.enemies.is_empty(), "đàn thú chạy ngang chỉ để nhìn, không phải quái")
	await canh(3.0); ok(buoc() == "gay", "xong cảnh thì đi xem cây gãy (%s)" % buoc())
	await dat(Vector3(22, 0, -19)); xong_noi(); ok(buoc() == "lac" and Story.flag("thay_cay"), "tới chỗ cây gãy (%s)" % buoc())
	await _phuc_kich("lac", 2); ok(tw.story.done(), "hết chuỗi ngày 1")
	await sec(8.0); ok(tw.enemies.is_empty() and tw.goal_now() == {}, "hết việc: đạo diễn không chen thêm quái hay đầu đàn")

func _ngay2() -> void:
	await ngay(2, {"bench": 1})
	ok(buoc() == "vet_1", "ngày 2 mở đầu bằng vết móng")
	await dat(Vector3(17, 0, 15)); xong_noi(); ok(buoc() == "tuong", "tới vết móng thì sang tường nứt")
	var lao_: Variant = Progress.s.weapons.get("spear"); Progress.s.weapons.erase("spear"); var c0: String = tw.story.goal().text; Progress.s.weapons["spear"] = lao_ if lao_ != null else 1; var c1: String = tw.story.goal().text
	ok(not "lao" in c0 and "lợn" in c0 and "lao" in c1, "chưa có lao thì việc là nhử lợn, có rồi mới bảo ném")
	if lao_ == null: Progress.s.weapons.erase("spear")
	var w_ := tw.terrain.find("nut"); var n0 := tw.solids.size()
	await dat(Vector3(11.5, 0, 9.5)); tw.story.on_strong_hit(Vector3(8, 0, 6), 1.2); await sec(0.3); xong_noi()
	ok(tw.terrain.find("nut").is_empty() and tw.solids.size() == n0 - 1, "lao mạnh làm vỡ tường, gỡ khỏi vật cản")
	ok(Story.flag("pha_tuong") and buoc() == "da", "cờ pha_tuong, sang việc gom đá")
	ok(tw.guide.path(Vector3(11, 0, 9), Vector3(4, 0, 3)).size() < 24, "mũi tên dựng lại lưới, đi thẳng qua chỗ tường cũ")
	await diet()
	tw.count("gather", "stone", 10); await sec(0.3); ok(Story.flag("du_da") and buoc() == "dau_dan", "đủ đá: cờ du_da")
	await dat(Vector3(-13.7, 0, -10.5))
	ok(foes().size() == 1 and foes()[0].kind == "boar_alpha" and foes()[0].rock == 1, "lợn đầu đàn giáp đá ra chắn lối")
	var cap := int(Progress.s.level); await diet(); ok(buoc() == "lo_da" and int(Progress.s.level) >= cap + 1, "hạ đầu đàn: lên cấp, lên gờ trên (%s)" % buoc()); xong_noi()
	await _phuc_kich("lo_da", 2)
	await dat(Vector3(-6, 0, -23)); xong_noi(); ok(buoc() == "nhin" and Story.flag("manh_sung"), "nhặt mảnh sừng: cờ manh_sung")
	await dat(Vector3(-24, 0, -24)); xong_noi(); ok(tw.story.done() and Story.flag("thay_suoi"), "ra mép gờ thấy suối phía trước")
	ok(not Story.flag("chan_cong"), "chưa mang đá về thì chưa có cờ chan_cong")
	tw.bag = {"wood": 0, "stone": 6}; tw.board(); await sec(1.0); await shut(); ok(not Story.flag("chan_cong"), "mang về 6 đá: chưa đủ")
	ok(tw._pile.is_empty(), "chưa có đống đá")
	tw.leave(); await sec(1.0); await shut(); tw.bag = {"wood": 0, "stone": 4}; tw.board(); await sec(1.0); await shut()
	ok(Story.flag("chan_cong"), "cộng dồn hai chuyến đủ 10 đá: cờ chan_cong")
	ok(not tw._pile.is_empty(), "đống đá hiện ở cổng đông")

func _ngay3() -> void:
	await ngay(3, {"bench": 1, "fence": 1})
	ok(buoc() == "bo_suoi", "ngày 3 mở đầu ở bờ suối")
	ok(Story.night().size() == 8, "chưa hạ cầu: đêm có 8 đợt, hai phía")
	await dat(Vector3(2, 0, 9)); ok(buoc() == "cau", "tới bờ suối thì tới bước hạ cầu")
	var l := await _goi_lon()
	ok(l.size() == 3 and l.all(func(e: Enemy) -> bool: return e.rock == 1), "ba lợn đá")
	ok(not Story.flag("cau"), "cầu chưa hạ thì chưa có cờ")
	await _huc(l[0]); await sec(0.3); xong_noi()
	ok(not Story.flag("cau") and not tw.terrain.find("log").is_empty() and buoc() == "cau", "cú húc đầu: gỗ nghiêng, chưa đổ")
	await _huc(l[0]); ok(not Story.flag("cau"), "hai cú sát nhau chỉ tính một")
	await sec(0.8); await _huc(l[1]); await sec(1.0)
	ok(l.filter(func(e: Variant) -> bool: return is_instance_valid(e) and not e.health.dead).all(func(e: Enemy) -> bool: return e.rock == 0 and e.has_meta("retired") and e.health.plate == 1.0), "cầu đổ: đàn lợn còn lại rơi giáp, thôi bám theo")
	ok(Story.flag("cau") and tw.terrain.find("log").is_empty() and tw.terrain.find("cau_nuoc").is_empty(), "lợn húc đổ gỗ: cầu hạ thật, cờ cau")
	ok(buoc() == "qua", "sang bước qua suối")
	ok(Story.night().size() == 5 and Story.night().all(func(q: Dictionary) -> bool: return q.dir == "E"), "có cầu: đêm chỉ còn phía đông")
	await diet(); xong_noi()
	var cap := int(Progress.s.level); await dat(Vector3(2, 0, -5.5)); xong_noi()
	ok(Story.flag("qua_suoi") and buoc() == "dau_nho" and int(Progress.s.level) == cap + 1, "qua bờ bên kia: cờ qua_suoi, lên cấp (%s)" % buoc())
	await dat(Vector3(-18, 0, -7)); xong_noi(); ok(buoc() == "dau_re", "lần theo dấu chân nhỏ (%s)" % buoc())
	await diet(); await dat(Vector3(-27, 0, -15)); xong_noi(); ok(buoc() == "tui", "dấu chân rẽ về phía đá (%s)" % buoc())
	await diet(); await dat(Vector3(-22, 0, -24)); xong_noi(); ok(buoc() == "giu_do" and Story.flag("thay_tui"), "nhặt được túi của Bụp (%s)" % buoc())
	await _phuc_kich("giu_do", 2)
	await diet(); await dat(Vector3(18, 0, -19)); xong_noi(); ok(buoc() == "bong", "lên chỗ cao rồi mới tới bóng sừng")
	await sec(1.5); ok(tw.story.look != Vector3.INF, "máy quay lướt tới bóng thú")
	await canh(4.0); ok(Story.flag("thay_bong") and tw.story.look == Vector3.INF, "cảnh bóng sừng xong, máy quay trả về hero")
	await canh(4.0); ok(Story.flag("nghe_keu") and tw.story.done(), "nghe tiếng kêu: chuỗi ngày 3 xong")

func _hut() -> void:
	await ngay(1)
	tw.story.idx = 3; var l := await _goi_lon()
	l[0].health.hold = false; l[0].health.plate = 1.0; l[0].health.hit(99999, 1.0, 1.0, false); await sec(2.0)
	ok(buoc() == "lon" and foes().size() == 1, "giết lợn trước khi húc: có con khác chạy ra")
	var e: Enemy = foes()[0]; e.set_physics_process(false); await _truot(e); ok(buoc() == "lon", "hụt lần 2 vẫn còn")
	await _truot(e); await sec(0.3)
	ok(buoc() == "go" and e.rock == 0, "hụt đủ 3 lần: đá tự vỡ giáp, bước qua được")
	await ngay(3)
	tw.story.idx = 1; l = await _goi_lon()
	for k in 3: await _truot(l[0])
	await sec(1.2); ok(Story.flag("cau") and tw.terrain.find("log").is_empty(), "hụt 3 lần ở suối: gỗ tự đổ, không kẹt")

func _vong() -> void:
	await ngay(2)
	await dat(Vector3(-6, 0, 2))  # đi lối mòn phía nam tới bậc hai, không ghé vết móng, không phá tường
	ok(buoc() == "da", "đi vòng: bỏ qua vết móng và tường (%s)" % buoc())
	ok(not Story.flag("pha_tuong") and not tw.terrain.find("nut").is_empty(), "không phá thì không có cờ, tường còn nguyên")
	await dat(Vector3(-6, 0, -23)); ok(Story.flag("manh_sung") and buoc() == "nhin" and not Story.flag("du_da"), "lên thẳng gờ đá: nhặt sừng được, việc gom đá không tính")
	await ngay(3)
	var cap := int(Progress.s.level); await dat(Vector3(25.5, 0, -6)); xong_noi()
	ok(int(Progress.s.level) == cap + 1, "đường lội cũng được thẻ nét ở bờ bên kia")
	ok(buoc() == "dau_nho" and not Story.flag("cau"), "lội bãi cạn: bỏ qua cầu, không có cờ cau (%s)" % buoc())
	ok(Story.flag("qua_suoi") and Story.night().size() == 8, "lội qua vẫn tính đã qua suối; đêm vẫn hai phía")

func _sang_sau(d: int) -> void:  # hoàng hôn hết giờ -> chim cõng về -> đêm -> sáng
	tw.cyc.left = 0.05; await sec(0.3); tw.cyc.left = 0.05; await sec(5.0); await shut()
	ok(tw.at == "back" and tw.cyc.phase == DayCycle.P.NIGHT, "ngày %d: trễ giờ vẫn về được lưng rùa và vào đêm" % d)
	tw.waves.clear(); await sec(TurtleMain.DAWN + 0.5)
	ok(m.open is NightScreen and m.open.win, "ngày %d: qua đêm" % d)
	var s: NightScreen = m.open; s.close(); s.on_next.call(); await sec(1.5); await shut()
	if d == B4x.stop(): ok(Tribe.day() == d, "bản thử dừng sau đêm %d, không sang ngày" % d); return
	ok(Tribe.day() == d + 1 and tw.cyc.phase == DayCycle.P.MORNING, "sang được ngày %d" % (d + 1))
	ok(tw.story == null and tw.terrain == null and tw.hunt == null, "đất săn hôm trước đã dọn")
	tw.leave(); await sec(1.0); await shut(); ok(tw.at == "hunt" and (tw.story != null) == Story.has(), "ngày %d xuống đất được" % (d + 1))

func _gio() -> void:
	await ngay(1)
	await dat(Vector3(23, 0, 25.5)); ok(foes().size() == 1, "đang giữa bước phục kích")
	p.health.immune = false; p.health.hit(99999, 1.0, 1.0, false); await sec(5.0); await shut()
	ok(tw.at == "back" and not p.health.dead, "gục giữa bước: được đưa về lưng rùa")
	tw.leave(); await sec(1.0); await shut(); p.health.immune = true
	ok(tw.at == "hunt" and tw.story != null and buoc() == "bui_1", "xuống lại: chuyện còn nguyên chỗ")
	await diet(); await sec(0.3); ok(buoc() == "bui_2", "làm tiếp được")
	await _sang_sau(1)
	await _sang_sau(2)
	await _sang_sau(3)

func _dem() -> void:
	await ngay(2, {}, {"chan_cong": true, "manh_sung": true})
	tw.board(); await sec(1.0); await shut(); tw.begin_night(); await shut()
	ok(tw._pile.get("dir", "") == "E", "đêm có đống đá ở cổng đông")
	tw.waves.clear(); tw._spawn_wave({"kind": "rock_lizard", "dir": "E", "i": 0})
	var e: NightEnemy = tw.enemies[-1]; var v0 := float(e.def.speed)
	for i in 400:
		await get_tree().physics_frame
		if not e.climbing(): break
	e.set_physics_process(false); e.global_position = tw._pile.p; await sec(0.1)
	ok(e.drag < 0.6 and is_equal_approx(float(e.def.speed), v0), "đi qua đống đá thì chậm (hệ số %.2f)" % e.drag)
	e.global_position = tw._pile.p + Vector3(-6, 0, 0); await sec(0.1)
	ok(e.drag == 1.0, "ra khỏi đống đá thì nhanh lại như cũ")
	ok(is_equal_approx(float(Data.enemy("rock_lizard").speed), v0), "số gốc trong dữ liệu không bị sửa")

func _cu() -> void:  # bản lưu không có rua.cal: đúng như 1.5
	for d in [1, 2, 3]:
		pre = {}; await fresh(d); Tribe.d().route = "safe" if Tribe.needs_route() else ""; tw.leave(); await sec(0.8); await shut()
		ok(tw.story == null and tw.terrain == null and not tw.def.has("blocks") and not tw.def.get("story", false), "bản cũ ngày %d: không chuyện, không địa hình" % d)
		ok(p.collision_mask == 1 and not tw._clusters.is_empty(), "bản cũ ngày %d: mask và tốp quái như cũ" % d)
		ok(tw.def.name == Tribe.day_def().name and tw.goal_now().text == Tribe.day_def().goals[0].text, "bản cũ ngày %d: đúng bản đồ và việc cũ" % d)

func _bo() -> void:  # bỏ dở giữa ngày rồi mở lại: về đúng sáng hôm đó, cờ trong ngày chưa xuống đĩa
	await ngay(1); Progress.commit(); Progress.save(); await _sang_sau(1)
	await dat(Vector3(17, 0, 15)); xong_noi(); tw.story.on_strong_hit(Vector3(8, 0, 6), 1.2); await sec(0.3)
	ok(Story.flag("pha_tuong"), "đã phá tường giữa ngày")
	Progress.load_game()
	ok(Tribe.day() == 2 and not Story.flag("pha_tuong"), "mở lại: vẫn ngày 2, cờ giữa ngày không còn (ngày %d)" % Tribe.day())
	await ngay(2); ok(buoc() == "vet_1" and not tw.terrain.find("nut").is_empty(), "chơi lại ngày đó từ đầu, không kẹt")

func _di_bo() -> void:  # đi thật bằng chân theo mũi tên, đánh bằng vũ khí thật: đo lộ trình và trận đầu
	for d in [1, 2, 3]:
		await ngay(d, {} if d == 1 else ({"bench": 1} if d == 2 else {"bench": 1, "fence": 1}))
		var dau := -1.0; var t := 0.0; var ke := {}; var dung_yen := 0.0; var so_man := 0
		while not tw.story.done() and t < 200.0 and tw.cyc.phase == DayCycle.P.DAY:
			if m.open:
				so_man += 1
				if so_man > 20: break  # màn mở lại mãi: dừng để báo hỏng
				if m.open is TraitScreen:  # chọn thẻ thật như người chơi
					var sc: TraitScreen = m.open
					if sc.fresh_id != "": sc.replace("")
					else: sc.pick(Traits.choices()[0])
				else: m.open.close()
				await get_tree().process_frame; await get_tree().process_frame
				if Progress.pending_levels <= 0: ok(m.open == null or not m.open is TraitScreen, "ngày %d: chọn thẻ xong màn đóng hẳn" % d)
				continue
			if get_tree().paused: get_tree().paused = false
			var lure: bool = tw.story.now().get("type", "") == "lure"
			p.combat.set_physics_process(not lure)  # đang dụ húc: người chơi né, không giết con lợn
			var a := tw.story.aim(); var dich: Vector3 = a.get("p", p.global_position); var q := p.global_position
			var gan := tw.enemies.filter(func(e: Enemy) -> bool: return not e.health.dead and e.flat_dist(q) < 4.5)
			if dau < 0.0 and not gan.is_empty(): dau = t
			var di := Vector2.ZERO
			if (gan.is_empty() or lure) and Vector2(dich.x - q.x, dich.z - q.z).length() > 0.6:
				var r := tw.guide.path(q, dich); var n_ := tw.guide.ahead(q, r) if r.size() > 2 else dich
				di = Vector2(n_.x - q.x, n_.z - q.z).normalized()
			p.move_input = di
			if tw.story.now().get("type", "") == "break" and di == Vector2.ZERO and a.has("p") and Vector2(dich.x - q.x, dich.z - q.z).length() <= 0.6:  # đứng yên trước tường: cú lao mạnh (Combat gọi on_strong_hit)
				dung_yen += 1.0 / 60.0
				if dung_yen > 2.0: dung_yen = 0.0; tw.story.on_strong_hit(tw.terrain.find("nut").solid[0], 1.2)
			if lure:  # Combat phát crashed: ở đây phát thay khi con thú đâm vào khối
				var o := tw.terrain.find(tw.story.now().into)
				for e: Enemy in foes():
					if e.state == Enemy.St.ATTACK and tw.terrain.dist(o, e.global_position) < float(e.def.radius) + 0.3: e.crashed.emit(o.body, e.global_position); break
			await get_tree().physics_frame; t += 1.0 / 60.0
			ke[buoc()] = float(ke.get(buoc(), 0.0)) + 1.0 / 60.0
		p.move_input = Vector2.ZERO; p.combat.set_physics_process(true)
		var dung := float(tw.cyc.total - tw.cyc.left)
		print("    ngày %d: %.0f s trên %.0f s, trận đầu %.1f s, từng bước %s" % [d, dung, tw.cyc.total, dau, ke.keys().map(func(k: String) -> String: return "%s %.0f" % [k, ke[k]])])
		ok(tw.story.done(), "ngày %d: đi bộ làm trọn chuỗi" % d)
		ok(dung >= (35.0 if d == 1 else (45.0 if d == 2 else 40.0)) and dung <= (60.0 if d == 1 else 85.0), "ngày %d: chuỗi đủ dày (%.0f s)" % [d, dung])
		ok(dung <= tw.cyc.total - 15.0, "ngày %d: còn dư ít nhất 15 giây (dùng %.0f/%.0f)" % [d, dung, tw.cyc.total])
		if d == 1: ok(dau >= 0.0 and dau <= 5.0, "ngày 1: trận đầu trong 5 giây (%.1f)" % dau)

func _than() -> void:  # cự thú có hồn: buổi sáng đi chậm, dừng, rẽ; dưới đất dừng đúng chỗ
	for d in [1, 2, 3]:
		pre = {"cal": 2, "story": {"flags": {}}, "traits": {"own": [], "on": []}}; await fresh(d)
		if tw.cyc.phase != DayCycle.P.MORNING: tw.cyc.start(DayCycle.P.MORNING)
		var v_: Array = []
		for t: float in [0.5, 7.5, 13.0]:
			while tw.cyc.went < t:
				if m.open: m.open.close()
				get_tree().paused = false; await get_tree().process_frame; tw.cyc.went += 0.25
			await get_tree().process_frame; v_.append(tw.ride.speed)
		if d == 1: ok(v_[0] > 0.8 and v_[1] < 0.05 and v_[2] > 0.4, "ngày 1: đi, nghỉ một nhịp, đi tiếp %s" % [v_])
		if d == 2: ok(v_[0] > 0.8 and v_[1] < 0.05 and v_[2] < 0.05, "ngày 2: chậm lại rồi dừng hẳn %s" % [v_])
		if d == 3: ok(tw._under_g != null and absf(tw._under_g.rotation.y - TurtleWorld.TURN) < 0.02 and v_[1] > 0.3, "ngày 3: cảnh dưới chân xoay đủ góc rẽ (%.2f)" % tw._under_g.rotation.y)
		tw.leave(); await sec(0.8); await shut(); p.health.immune = true
		var halt := float(tw.def.halt_z); tw.shell.position.z = halt + 0.4; await sec(6.0)
		ok(is_equal_approx(tw.shell.position.z, halt) and tw.shell.speed == 0.0, "ngày %d: rùa dừng ở z=%.0f (%.2f)" % [d, halt, tw.shell.position.z])
		tw.cyc.left = 0.02; await sec(8.0)
		var end := float(tw.def.get("end_z", -999.0))
		ok(tw.cyc.phase == DayCycle.P.DUSK and tw.shell.position.z >= end - 0.01 and (tw.shell.position.z < halt - 0.5 or end > -900.0), "ngày %d: hoàng hôn đi tiếp, không quá mốc (%.1f)" % [d, tw.shell.position.z])

func _ket() -> void:  # lợn giáp đá bên kia suối: không tới được thì không giữ "đang đánh", cảnh vẫn chạy
	await ngay(3)
	tw._clear_enemies(); tw._clusters.clear(); tw.story.idx = 1; var l := await _goi_lon()
	tw.story.idx = tw.story.steps.size(); tw.story._extra = true  # chuyện đứng yên, lợn không bị cho về: chỉ đo luật "đang đánh"
	for e: Enemy in l: e.set_physics_process(true); e.global_position = Vector3(4 + l.find(e) * 1.5, 0, 4.5)
	await dat(Vector3(4, 0, -5)); p.combat.set_physics_process(false)
	for e: Enemy in l: e.alert()
	await sec(1.5)
	ok(not tw.in_fight(), "quái đuổi từ bên kia nước sâu: không tính là đang đánh")
	await dat(Vector3(4, 0, 9)); for e: Enemy in l: e.def = e.def.duplicate(); e.def.attack = 0; e.def.speed = 0.0; e.def.charge_speed = 0.0; e.def.range = 0.0; e.alert()
	await sec(1.0); ok(tw.in_fight(), "quái mới xông tới cùng bờ: đang đánh")
	await sec(8.0); ok(not tw.in_fight(), "đuổi hoài không ai trúng ai: hết tính là đang đánh")
	l[0].health.hit(1, 1.0, 1.0, false); await sec(0.3); ok(tw.in_fight(), "đánh trúng lại thì lại tính")
	p.combat.set_physics_process(true)
	await ngay(3); tw._clear_enemies(); tw._clusters.clear(); tw.story.idx = 1; l = await _goi_lon()
	for e: Enemy in l: e.set_physics_process(true)
	await dat(Vector3(25.5, 0, -6)); xong_noi(); await sec(1.0)
	ok(l.all(func(e: Variant) -> bool: return not is_instance_valid(e) or e.health.dead or e.rock == 0 and e.has_meta("retired") and e.state == Enemy.St.IDLE), "bỏ bước dụ: đàn lợn rơi giáp và quay về")
