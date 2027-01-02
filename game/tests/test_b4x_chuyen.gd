extends "res://tests/b4x_level.gd"
## Chạy trọn chuỗi ba ngày: cứu người, mảnh ấm, đá lở, hốc bí mật, lure trúng và hụt; đi vòng; hết giờ; đêm; bản lưu cũ.

const NHOM := {"1": ["_ngay1", "_cuu_sau", "_hut1", "_bo_qua_da"], "2": ["_ngay2", "_soi", "_cat_lao", "_tay"], "2b": ["_hoc", "_lo_da", "_vong2"], "3": ["_ngay3", "_hut3", "_vong3", "_ket"], "dem": ["_dem", "_qua_dem", "_bo", "_cu", "_than"], "gio": ["_gio"], "di": ["_di_bo", "_mui_goc", "_ve_xong"]}

func _ready() -> void:  # tham số: 1 | 2 | 2b | 3 | dem | gio | di (mỗi phần chạy độc lập, song song được); không có thì chạy hết
	var p_ := (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]
	bat_dau("b4x_chuyen" + p_); Data.b4x["stop"] = 7  # bài này soi cả màn hết bản thử; game thật không dừng (stop = 0)
	for k: String in ([p_] if p_ != "" else NHOM.keys()):
		for f: String in NHOM[k]: await call(f)
	het("B4X_CHUYEN " + p_)

func _goi_lon() -> Array:  # tới gần khối để lợn chạy ra; có cú húc hụt cho xem thì chờ diễn xong
	var o := tw.terrain.find(tw.story.now().into)
	await dat(o.solid[0] + Vector3(0, 0, 4.0)); xong_noi()
	if tw.story._st.has("demo"): await sec(1.7)
	var l := foes()
	for e: Enemy in l: e.set_physics_process(false)
	return l
func _huc(e: Enemy) -> void:  # Combat phát tín hiệu này khi con thú đâm vào vật cứng
	var o := tw.terrain.find(tw.story.now().into)
	e.crashed.emit(o.body, o.solid[0]); await sec(0.3)
func _truot(e: Enemy) -> void:  # một cú húc hụt: đang lao rồi đứng lại mà không trúng gì
	e.state = Enemy.St.ATTACK; await sec(0.1); e.state = Enemy.St.RECOVER; await sec(0.1)
func ha() -> void:  # hạ quái của bước đang làm, chừa vòng vây quanh người
	for e: Enemy in foes(): e.health.hold = false; e.health.plate = 1.0; e.health.hit(99999, 1.0, 1.0, false)
	await sec(0.1)
func _vay() -> Array: return tw.story.res.foes.filter(func(e: Variant) -> bool: return is_instance_valid(e) and not e.health.dead)
func _len_rua() -> void: tw.board(); await sec(1.0); await shut()
func _nghe() -> Array:  # nghe tín hiệu mang đồ về
	var l: Array = []
	tw.back_home.connect(func(c: Dictionary) -> void: l.append(c))
	return l

func _ngay1() -> void:
	await ngay(1)
	var ve := _nghe()
	ok(tw.story != null and buoc() == "cuu" and tw.goal_now().word == "Cứu bạn!", "ngày 1: mở ra là việc cứu bạn")
	var dan := get_tree().get_first_node_in_group("noi:dan") as Node3D
	ok(tw.enemies.size() == 4 and dan != null and foes().is_empty(), "ba con vây người, một con lợn đứng sẵn ở xa")
	ok(tw.shell.speed == 0.0 and not Tribe.shown("tower"), "Cụ nằm nghỉ không trôi, chưa bày chòi")
	var cap := int(Progress.s.level)
	await dat(dan.global_position + Vector3(4.0, 0, 0))
	for e: Enemy in _vay(): e.health.hold = false; e.health.hit(99999, 1.0, 1.0, false)
	await sec(0.3); xong_noi()
	ok(Story.flag("cuu_dan") and buoc() == "go" and int(Progress.s.level) == cap + 1, "cứu xong: cờ, lên cấp, sang chặt gỗ (%s)" % buoc())
	var d0 := dan.global_position.distance_to(p.global_position)
	await dat(Vector3(12, 0, 18)); await canh(3.0)
	ok(dan.global_position.distance_to(p.global_position) < 9.0, "bạn đi cùng tới trảng gỗ (%.1f → %.1f)" % [d0, dan.global_position.distance_to(p.global_position)])
	tw.story.gathered = {}; tw.count("gather", "wood", 6); await sec(0.1); ok(buoc() == "go" and tw.goal_now().have == 6, "gom dở: HUD đếm 6/10")
	tw.count("gather", "wood", 4); await sec(0.3); ok(buoc() == "da_lua" and tw.goal_now().word == "Hạ lợn", "đủ gỗ thì tới đá lửa")
	await dat(Vector3(0, 0, 6)); await sec(0.2)
	var l := foes()
	ok(l.size() == 1 and l[0].kind == "wild_boar" and l[0].rock == 0 and l[0].health.max_hp > 300, "lợn canh: không giáp đá, máu riêng (%d)" % (l[0].health.max_hp if l else 0))
	var lon: Enemy = l[0]; lon.set_physics_process(false); var o := tw.terrain.find("boulder")
	lon.crashed.emit(o.body, o.solid[0]); await sec(0.2)
	ok(lon.staggered() and buoc() == "da_lua", "lao trúng đá thì choáng, bước chưa xong")
	var ng: Node3D = tw.story.ember
	ok(ng != null and not Story.flag("manh_am"), "cục lửa chưa nhặt được")
	var da := int(tw.bag.get("stone", 0))
	lon.health.hit(99999, 1.0, 1.0, false); await sec(0.4)
	ok(buoc() == "am" and ng.visible and int(tw.bag.stone) == da + 15, "lợn gục: đá vỡ, lộ lửa, 15 đá vào bao (%s, %d)" % [buoc(), tw.bag.stone])
	await sec(1.5); await dat(Vector3(ng.global_position.x, 0, ng.global_position.z)); await sec(0.5)
	ok(Story.flag("manh_am") and tw.story.done() and ng.get_parent() == p._model, "nhặt cục lửa: hết chuỗi, lửa trên lưng hero")
	tw.bag = {"wood": 10, "stone": 15}; await _len_rua()
	ok(ve.size() == 1 and ve[0].ember and ve[0].npc, "về làng: báo mang lửa và bạn %s" % [ve])
	await sec(4.6); xong_noi()  # cảnh lửa và Cụ mở mắt dài hơn bốn giây
	ok(Story.flag("lua_bep") and Tribe.shown("tower") and not Tribe.shown("bench") and not Tribe.shown("fence"), "lửa vào bếp: chỉ bày ô chòi")
	var h := tw.home_goal(); ok(h.get("word", "") == "Dựng chòi", "đích trong làng là dựng chòi (%s)" % [h.get("word", "")])

func _cuu_sau() -> void:  # về làng tay không: đích là ra cổng, chuỗi còn nguyên
	await ngay(1)
	var ve := _nghe()
	await _len_rua()
	ok(not Story.flag("cuu_dan") and ve.size() == 1 and not ve[0].npc and tw.home_goal().get("word", "") != "", "không cứu thì về tay không, vẫn có đích")
	tw.leave(); await sec(1.0); await shut(); ok(buoc() == "cuu", "xuống lại: chuyện còn nguyên (%s)" % buoc())

func _hut1() -> void:  # đánh sớm con lợn trước khi tới bước: tới bước thì xong ngay, không kẹt
	await ngay(1)
	await dat(Vector3(0, 0, 6)); await sec(0.2)
	for e: Enemy in tw.enemies.duplicate():
		if e.kind == "wild_boar": e.health.hit(99999, 1.0, 1.0, false)
	await sec(0.2); tw.story.idx = 2; await sec(0.5)
	ok(buoc() == "am" and tw.story.ember.visible and int(tw.bag.get("stone", 0)) >= 15, "lợn gục từ trước: đá vỡ, lửa lộ (%s)" % buoc())

func _bo_qua_da() -> void:  # cục lửa chỉ có sau khi đá vỡ
	await ngay(1)
	await dat(Vector3(-4, 0, 2.0)); await sec(1.5)
	ok(not Story.flag("manh_am") and not tw.terrain.find("boulder").is_empty(), "chưa phá đá thì không nhặt được gì")

func _ngay2() -> void:
	await ngay(2, {"bench": 1})
	var ve := _nghe()
	ok(buoc() == "tuong", "ngày 2 mở đầu ở tường nứt")
	Progress.carry_at("stone", "sling"); var c0: String = tw.story.goal().text; Progress.carry_at("stone", "spear"); var c1: String = tw.story.goal().text
	ok(c0 == "Nhử lợn" and c1 == "Phá đá", "tay chưa cầm lao thì việc là nhử lợn, cầm rồi thì phá đá (%s, %s)" % [c0, c1])
	var n0 := tw.solids.size()
	p.combat.set_physics_process(false); await dat(Vector3(11.5, 0, 9.5)); await sec(9.0); ok(foes().is_empty(), "có lao thì không gọi lợn chen vào"); p.combat.set_physics_process(true)
	tw.story.on_strong_hit(Vector3(8, 0, 6), 1.2); await sec(0.3); xong_noi()
	ok(tw.terrain.find("nut").is_empty() and tw.solids.size() == n0 - 1, "lao mạnh làm vỡ tường, gỡ khỏi vật cản")
	ok(Story.flag("pha_tuong") and buoc() == "da", "cờ pha_tuong, sang việc gom đá")
	ok(tw.guide.path(Vector3(11, 0, 9), Vector3(4, 0, 3)).size() < 24, "mũi tên dựng lại lưới, đi thẳng qua chỗ tường cũ")
	for e: Enemy in tw.enemies.duplicate():
		if e.kind != "boar_alpha": e.health.hit(99999, 1.0, 1.0, false)
	tw.count("gather", "stone", 10); await sec(0.3); ok(Story.flag("du_da") and buoc() == "dau_dan", "đủ đá: cờ du_da")
	await dat(Vector3(-13.7, 0, -10.5))
	ok(foes().size() == 1 and foes()[0].kind == "boar_alpha" and foes()[0].rock == 1, "lợn đầu đàn giáp đá ra chắn lối")
	var cap := int(Progress.s.level); await diet(); ok(buoc() == "sung" and int(Progress.s.level) >= cap + 1, "hạ đầu đàn: lên cấp (%s)" % buoc()); xong_noi()
	await dat(Vector3(-6, 0, -23)); ok(Story.flag("manh_sung") and buoc() == "mo" and not tw.terrain.find("da_duong").is_empty(), "nhặt mảnh sừng: cờ manh_sung, tới cảnh mở đường (%s)" % buoc())
	var z0 := tw.shell.position.z
	for i in 60:
		await sec(0.25); xong_noi()
		if tw.story.done(): break
	ok(tw.story.done() and Story.flag("mo_duong") and tw.terrain.find("da_duong").is_empty() and tw.story.look == Vector3.INF, "đống đá chắn đường sập, máy quay trả về, hết chuỗi")
	await sec(1.5); ok(tw.shell.position.z < z0 - 1.0, "Cụ Rùa đứng dậy bước lên (%.1f → %.1f)" % [z0, tw.shell.position.z])
	for i in 40:
		await sec(0.25); xong_noi()
		if tw.story.slide.has("t"): break
	ok(tw.story.slide.has("t"), "đóng khoảnh khắc rồi thì đá lở")
	ok(not Story.flag("chan_cong"), "chưa mang đá về thì chưa có cờ chan_cong")
	tw.bag = {"wood": 0, "stone": 6}; await _len_rua(); ok(not Story.flag("chan_cong"), "mang về 6 đá: chưa đủ")
	ok(ve.size() == 1 and ve[0].stone == 6 and ve[0].horn and not ve[0].ember, "back_home ngày 2: 6 đá và mảnh sừng %s" % [ve])
	ok(tw._pile.is_empty() and tw.story.slide.is_empty(), "chưa có đống đá; lên lưng rồi thì đá lở dừng")
	tw.leave(); await sec(1.0); await shut(); tw.bag = {"wood": 0, "stone": 4}; await _len_rua()
	ok(Story.flag("chan_cong") and not ve[1].horn, "cộng dồn hai chuyến đủ 10 đá: cờ chan_cong")
	ok(not tw._pile.is_empty(), "đống đá hiện ở cổng đông")

func _soi() -> void:  # chưa có lao: sỏi nảy khỏi tường, một lúc sau mới có con lợn
	await ngay(2)
	var n0 := tw.story.get_child_count()
	await dat(Vector3(10.5, 0, 8.5))
	ok(tw.story.get_child_count() > n0 and not tw.terrain.find("nut").is_empty(), "đứng gần tường: viên sỏi bay ra, tường không sao")
	await sec(2.0); ok(foes().is_empty(), "mấy giây đầu chỉ có sỏi nảy")
	await sec(6.0); ok(foes().size() == 1, "rồi con lợn tới: đường thứ hai cho người chưa có lao")

func _cat_lao() -> void:  # có lao mà tay cầm ná (đổi lại, hay dựng bàn xong chạy thẳng xuống đất): vẫn phải có đường qua tường
	await ngay(2, {"bench": 1}); Progress.carry_at("stone", "sling")
	await dat(Vector3(10.5, 0, 8.5)); await sec(9.0); ok(foes().size() == 1, "có lao trong túi mà cầm ná: con lợn vẫn tới")

func _tay() -> void:  # vừa có lao là lên tay ngay, kể cả khi đang chạy
	await ngay(2); await _len_rua(); Tribe.st("bench").lv = 1
	for i in 10:
		tw.player.move_input = Vector2(0.0, 0.6 if i % 2 else -0.6); await sec(0.1)
	tw.player.move_input = Vector2.ZERO; ok(Progress.main_weapon() == "spear", "dựng bàn rồi chạy ngay: lao đã trên tay (%s)" % Progress.main_weapon())

func _hoc() -> void:  # hốc bí mật: không bước, không mũi tên; ném lao vỡ ra thì có mỏ đá
	await ngay(2, {"bench": 1})
	var mo: Array = tw._nodes.filter(func(n: Dictionary) -> bool: return Vector2(n.p.x + 23.0, n.p.z + 14.3).length() < 0.5)
	ok(not tw.terrain.find("hoc").is_empty() and mo.size() == 1, "có vách nứt nhỏ, sau nó là mỏ đá")
	ok(tw.story.steps.all(func(q: Dictionary) -> bool: return String(q.get("into", "")) != "hoc"), "hốc không phải một bước")
	var tong := 0; for q: Array in tw.def.nodes: if q[0] == "stone": tong += int(q[3])
	ok(tong == 36, "tổng đá trên bản đồ không đổi (%d)" % tong)
	tw._clear_enemies(); tw._clusters.clear()
	Progress.unlock_weapons()
	await dat(Vector3(-23, 0, -8.5))
	if Stance.kind() == "still":
		await sec(5.0)
		ok(tw.terrain.find("hoc").is_empty(), "có lao đứng yên trước hốc: tự ném, vách vỡ")
	else: ok(false, "ngày 2 có bàn thì lao phải ở tay chính (%s)" % Progress.main_weapon())
	ok(not Story.flag("pha_tuong") and not tw.terrain.find("nut").is_empty(), "phá hốc không đụng tới tường lớn")

func _lo_da() -> void:  # đá lở: đứng ì thì trúng mà không chết, chạy thì thoát
	for kieu in ["dung", "chay", "mau1"]:
		await ngay(2); tw._clear_enemies(); tw._clusters.clear(); tw.story.idx = 4
		await dat(Vector3(-6, 0, -23)); await sec(0.3); xong_noi(); tw._clear_enemies()
		p.health.immune = false; p.combat.set_physics_process(false)
		if kieu == "mau1": p.health.hp = 1
		for i in 420:
			await get_tree().physics_frame
			xong_noi()
			if tw.story.slide.has("t"): break
		ok(tw.story.slide.has("t"), "đá lở bắt đầu sau khoảnh khắc")
		var trung := 0; var dai := 0.0; var vong := 0
		while not tw.story.slide.is_empty() and dai < 12.0:
			if kieu == "chay":
				var q := p.global_position; var to := tw.shell.tail() + Vector3(0, 0, 2.0); var r := tw.guide.path(q, to); var nx := tw.guide.ahead(q, r) if r.size() > 2 else to
				p.move_input = Vector2(nx.x - q.x, nx.z - q.z).normalized()
			if int(tw.story.slide.get("hits", 0)) > trung: print("    trúng ở %s giây %.1f đang đi %s" % [p.global_position, dai, p.velocity])
			trung = int(tw.story.slide.get("hits", 0)); vong = int(tw.story.slide.get("n", 0))
			await get_tree().physics_frame; dai += 1.0 / 60.0
		p.move_input = Vector2.ZERO; p.combat.set_physics_process(true); p.health.immune = true
		ok(dai >= 5.0 and dai <= 7.5 and vong >= 10, "%s: đá lở kéo dài %.1f giây, %d vòng báo" % [kieu, dai, vong])
		ok(not p.health.dead and p.health.hp >= 1, "%s: không chết vì đá (máu %d)" % [kieu, p.health.hp])
		if kieu == "dung": ok(trung >= 1 and p.health.hp > p.health.max_hp * 0.5, "đứng ì thì trúng, đau nhẹ (%d lần, máu %d/%d)" % [trung, p.health.hp, p.health.max_hp])
		if kieu == "chay": ok(trung == 0, "chạy về thì né hết (%d lần)" % trung)

func _vong2() -> void:
	await ngay(2)
	await dat(Vector3(-6, 0, 2))  # đi lối mòn phía nam tới bậc hai, không phá tường
	ok(buoc() == "da", "đi vòng: bỏ qua tường (%s)" % buoc())
	ok(not Story.flag("pha_tuong") and not tw.terrain.find("nut").is_empty(), "không phá thì không có cờ, tường còn nguyên")
	await dat(Vector3(-6, 0, -23)); ok(Story.flag("manh_sung") and buoc() == "mo" and not Story.flag("du_da"), "lên thẳng gờ đá: nhặt sừng được, việc gom đá không tính")

func _ngay3() -> void:
	await ngay(3, {"bench": 1, "fence": 1})
	ok(buoc() == "cau", "ngày 3 mở đầu ở cầu")
	ok(Story.night().size() == 8, "chưa hạ cầu: đêm có 8 đợt, hai phía")
	var l := await _goi_lon()
	ok(l.size() == 3 and l.all(func(e: Enemy) -> bool: return e.rock == 1), "ba lợn đá")
	ok(not Story.flag("cau"), "cầu chưa hạ thì chưa có cờ")
	await _huc(l[0]); await sec(0.3); xong_noi()
	ok(not Story.flag("cau") and not tw.terrain.find("log").is_empty() and buoc() == "cau", "cú húc đầu: gỗ nghiêng, chưa đổ")
	await _huc(l[0]); ok(not Story.flag("cau"), "hai cú sát nhau chỉ tính một")
	await sec(0.8); var z0 := tw.shell.position.z; await _huc(l[1]); await sec(1.0)
	ok(l.filter(func(e: Variant) -> bool: return is_instance_valid(e) and not e.health.dead).all(func(e: Enemy) -> bool: return e.rock == 0 and e.has_meta("retired") and e.health.plate == 1.0), "cầu đổ: đàn lợn còn lại rơi giáp, thôi bám theo")
	ok(Story.flag("cau") and tw.terrain.find("log").is_empty() and tw.terrain.find("cau_nuoc").is_empty(), "lợn húc đổ gỗ: cầu hạ thật, cờ cau")
	await sec(5.0); ok(tw.shell.position.z < z0 - 1.0 and tw.shell.position.z >= 12.9, "Cụ Rùa bước lại cầu (%.1f → %.1f)" % [z0, tw.shell.position.z])
	ok(buoc() == "qua", "sang bước qua suối")
	ok(Story.night().size() == 5 and Story.night().all(func(q: Dictionary) -> bool: return q.dir == "E"), "có cầu: đêm chỉ còn phía đông")
	await diet(); xong_noi()
	var cap := int(Progress.s.level); await dat(Vector3(2, 0, -5.5)); xong_noi()
	ok(Story.flag("qua_suoi") and buoc() == "tui" and int(Progress.s.level) == cap + 1, "qua bờ bên kia: cờ qua_suoi, lên cấp (%s)" % buoc())
	await dat(Vector3(-13.5, 0, -23.6)); var dai := 0.0; var truoc := tw.player.global_position; for q: Vector3 in tw.guide.way_to(truoc, tw.guide._tail()): dai += q.distance_to(truoc); truoc = q
	print("  đường về làng ngày 3: %.1f m " % dai, tw.guide.way_to(tw.player.global_position, tw.guide._tail()), " đuôi ", tw.guide._tail(), " Cụ ", tw.shell.position, tw.guide._body()); ok(dai > 20.0 and dai < 68.0, "đường về làng không lê thê (%.1f m)" % dai); xong_noi(); ok(buoc() == "bong" and Story.flag("thay_tui"), "nhặt được túi của Bụp (%s)" % buoc())
	Tribe.st("fence").lv = 0; Progress.s.wallet.wood = 0; tw.bag.wood = 0
	await sec(1.5); ok(tw.story.look != Vector3.INF, "vừa nhặt túi: máy quay lướt lên gờ đá, thấy bóng thú")
	await canh(4.0); ok(Story.flag("thay_bong") and buoc() == "go" and tw.story.look == Vector3.INF, "cảnh bóng sừng xong, sang gom gỗ (%s)" % buoc())
	Tribe.st("fence").lv = 0; Progress.s.wallet.wood = 4; tw.bag.wood = 3; ok(int(tw.story.goal().have) == 7 and int(tw.story.goal().n) == 15, "gom gỗ tính cả gỗ ở kho (%d/%d)" % [tw.story.goal().have, tw.story.goal().n])
	tw.bag.wood = 11; await sec(0.3); ok(tw.story.done(), "đủ gỗ dựng rào thì hết chuỗi")
	await sec(3.0); ok(tw.enemies.filter(func(e: Enemy) -> bool: return not e.health.dead and not e.has_meta("retired")).size() <= 9, "hết việc: không thêm tốp quái")

func _hut3() -> void:
	await ngay(3)
	var l := await _goi_lon()
	for k in 3: await _truot(l[0])
	await sec(3.6); ok(Story.flag("cau") and tw.terrain.find("log").is_empty(), "hụt 3 lần ở suối: con lợn lao vào gỗ, gỗ đổ, không kẹt")

func _vong3() -> void:
	await ngay(3)
	var cap := int(Progress.s.level); await dat(Vector3(25.5, 0, -6)); xong_noi()
	ok(int(Progress.s.level) == cap + 1, "đường lội cũng được thẻ nét ở bờ bên kia")
	ok(buoc() == "tui" and not Story.flag("cau"), "lội bãi cạn: bỏ qua cầu, không có cờ cau (%s)" % buoc())
	ok(Story.flag("qua_suoi") and Story.night().size() == 8, "lội qua vẫn tính đã qua suối; đêm vẫn hai phía")

func _phuc_kich(id: String, so: int) -> void:
	ok(buoc() == id, "đang ở bước %s (%s)" % [id, buoc()])
	await dat(StoryDay._spots(tw.story.now())[0] + Vector3(0, 0, 1.5))
	ok(foes().size() == so, "%s: %d con nhảy ra (%d)" % [id, so, foes().size()])
	await ha()
	ok(buoc() != id, "%s: hạ hết thì sang bước kế" % id)

func _sang_sau(d: int) -> void:  # hoàng hôn hết giờ -> chim cõng về -> đêm -> sáng
	if tw.cyc.total <= 0.0:  # ngày không giới hạn giờ: tự về rồi mới gọi đêm
		tw.board(); await sec(1.5); await shut(); tw.ring_bell(); await sec(3.5); await shut()
	else:
		tw.cyc.left = 0.05; await sec(0.3); tw.cyc.left = 0.05; await sec(5.0); await shut()
	ok(tw.at == "back" and tw.cyc.phase == DayCycle.P.NIGHT, "ngày %d: về được lưng rùa và vào đêm" % d)
	tw.waves.clear(); await sec(TurtleMain.DAWN + 0.5)
	ok(tw.get_node_or_null("dawn") != null and m.open == null, "ngày %d: qua đêm thì diễn cảnh sáng" % d)
	if d < B4x.stop():  # cảnh sáng xong thì vào thẳng ngày mới
		await sec(7.5); ok(tw.awake and tw.home_goal().is_empty(), "ngày %d: Cụ đứng dậy, không còn đích nào trong làng" % d); await sec(7.0); await shut()
		ok(not m.open is NightScreen and not m.open is JourneyMapScreen and tw.cine.is_empty() and not tw.halt, "ngày %d: không bảng tổng kết, không bản đồ, máy đã trả" % d)
	else:
		await sec(7.5); ok(tw.awake and tw.home_goal().is_empty(), "Cụ mở mắt đứng dậy, không còn đích nào trong làng"); await sec(5.5)
		ok(m.open is StoryEnd and Tribe.day() == d and m.open.find_child("go", true, false) != null, "bản thử dừng sau đêm %d: có nút chơi lại" % d)
		ok(tw.home_goal().is_empty() and tw.cine.is_empty() and not tw.halt, "màn hết bản thử: không đích Đêm tới!, máy đã trả")
		(m.open.find_child("more", true, false) as Button).pressed.emit(); await sec(1.5); await shut()
	ok(Tribe.day() == d + 1 and tw.cyc.phase == DayCycle.P.MORNING, "sang được ngày %d" % (d + 1))
	ok(tw.story == null and tw.terrain == null and tw.hunt == null, "đất săn hôm trước đã dọn")
	tw.leave(); await sec(1.0); await shut(); ok(tw.at == "hunt" and (tw.story != null) == Story.has(), "ngày %d xuống đất được" % (d + 1))

func _gio() -> void:
	await ngay(1)
	await dat(Vector3(0, 0, 6)); ok(buoc() == "cuu", "đi thẳng qua con lợn khi chưa tới bước: chuỗi giữ nguyên")
	p.health.immune = false; p.health.hit(99999, 1.0, 1.0, false); await sec(5.0); await shut()
	ok(tw.at == "back" and not p.health.dead, "gục giữa bước: được đưa về lưng rùa")
	tw.leave(); await sec(1.0); await shut(); p.health.immune = true
	ok(tw.at == "hunt" and tw.story != null and buoc() == "cuu", "xuống lại: chuyện còn nguyên chỗ (%s)" % buoc())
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
	for x: Enemy in tw.enemies.duplicate(): x.health.hit(99999, 1.0, 1.0, false)
	tw.waves.clear(); tw.waves.append({"t": 24.0, "kind": "wild_monkey", "dir": "W", "i": 0, "big": 1.0, "blind": false, "atk": 0.0}); tw.night_t = 6.0
	var cho := 0.0
	while tw.waves.size() > 0 and cho < 12.0: await sec(0.1); cho += 0.1
	ok(cho < 7.0, "dọn sạch đợt trước thì đợt sau tới luôn (chờ %.1f giây, lịch cũ 18)" % cho)

func _qua_dem() -> void:  # đi qua đêm thật (không vào thẳng ngày): sáng ra phải có chỗ để đi, tên nơi chỉ báo một lần
	for d in [1, 2]:
		await ngay(d, {"tower": 1, "bench": 1}); Story.mark("mo_duong"); tw.board(); await sec(1.0); await shut(); tw.begin_night(); await shut(); tw.waves.clear()
		for e: Enemy in tw.enemies.duplicate(): e.health.hit(99999, 1.0, 1.0, false)
		tw.bubble.emit(Story.pic("night")); var xem := false
		for i in 900:
			var da: Node = tw.get_node_or_null("dawn"); xem = xem or da != null
			if da and da.t > 10.0 and not da.is_queued_for_deletion(): da._done()
			if Tribe.day() == d + 1 and tw.cyc.phase == DayCycle.P.MORNING and not tw._busy: break
			await sec(0.1)
		await sec(1.0); ok(xem and Tribe.day() == d + 1, "đêm %d thắng: có cảnh sáng rồi vào thẳng ngày %d" % [d, Tribe.day()])
		var h := tw.home_goal(); ok(h.has("p") and String(h.get("word", "")) != "", "sáng ngày %d có việc và chỗ để đi: %s" % [d + 1, h.get("word", "KHÔNG")])
		ok(not tw.awake and not tw.told and (m.hud as TurtleHud).note.now.get("kind", "") != "banner", "tên nơi chỉ báo một lần")
		ok(m.bub.q.is_empty(), "lời đêm qua không lọt sang sáng")

func _cu() -> void:  # bản lưu không có rua.cal: đúng như 1.5
	for d in [1, 2, 3]:
		pre = {}; await fresh(d); Tribe.d().route = "safe" if Tribe.needs_route() else ""; tw.leave(); await sec(0.8); await shut()
		ok(tw.story == null and tw.terrain == null and not tw.def.has("blocks") and not tw.def.get("story", false), "bản cũ ngày %d: không chuyện, không địa hình" % d)
		ok(p.collision_mask == 1 and not tw._clusters.is_empty(), "bản cũ ngày %d: mask và tốp quái như cũ" % d)
		ok(tw.def.name == Tribe.day_def().name and tw.goal_now().text == Tribe.day_def().goals[0].text, "bản cũ ngày %d: đúng bản đồ và việc cũ" % d)

func _bo() -> void:  # bỏ dở giữa ngày rồi mở lại: về đúng sáng hôm đó, cờ trong ngày chưa xuống đĩa
	await ngay(1); Progress.commit(); Progress.save(); await _sang_sau(1)
	tw.story.on_strong_hit(Vector3(8, 0, 6), 1.2); await sec(0.3)
	ok(Story.flag("pha_tuong"), "đã phá tường giữa ngày")
	Progress.load_game()
	ok(Tribe.day() == 2 and not Story.flag("pha_tuong"), "mở lại: vẫn ngày 2, cờ giữa ngày không còn (ngày %d)" % Tribe.day())
	await ngay(2); ok(buoc() == "tuong" and not tw.terrain.find("nut").is_empty(), "chơi lại ngày đó từ đầu, không kẹt")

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
		var dung := float(tw.cyc.total - tw.cyc.left) if tw.cyc.total > 0.0 else float(tw.cyc.went)
		print("    ngày %d: %.0f s trên %.0f s, trận đầu %.1f s, từng bước %s" % [d, dung, tw.cyc.total, dau, ke.keys().map(func(k: String) -> String: return "%s %.0f" % [k, ke[k]])])
		ok(tw.story.done(), "ngày %d: đi bộ làm trọn chuỗi" % d)
		ok(dung >= 20.0 and dung <= 80.0, "ngày %d: chuỗi không cụt cũng không lê thê (%.0f s)" % [d, dung])
		ok(tw.cyc.total <= 0.0 or dung <= tw.cyc.total - 15.0, "ngày %d: còn dư ít nhất 15 giây (dùng %.0f/%.0f)" % [d, dung, tw.cyc.total])
		if d == 1: ok(dau >= 0.0 and dau <= 5.0, "ngày 1: trận đầu trong 5 giây (%.1f)" % dau)

func _than() -> void:  # cự thú có hồn: buổi sáng đi chậm, dừng, rẽ; dưới đất dừng đúng chỗ
	for d in [1, 2, 3]:
		pre = {"cal": 2, "story": {"flags": {}}, "traits": {"own": [], "on": []}}; await fresh(d)
		if d == 1:
			await sec(1.0); ok(tw.ride.speed < 0.05, "ngày 1: Cụ nằm nghỉ, không đi (%.2f)" % tw.ride.speed)
			tw.leave(); await sec(0.8); await shut(); var z := tw.shell.position.z; await sec(3.0); ok(tw.shell.position.z == z, "ngày 1: dưới đất Cụ cũng không trôi"); continue
		await sec(1.0); ok(tw.ride.speed < 0.05, "ngày %d: Cụ nằm trước thứ chắn đường, không đi (%.2f)" % [d, tw.ride.speed])
		tw.leave(); await sec(0.8); await shut(); p.health.immune = true; var z := tw.shell.position.z; await sec(2.0)
		ok(tw.shell.position.z == z, "ngày %d: đường chưa thông thì Cụ nằm yên" % d)
		Story.mark(String(Story.rule("come_on"))); await sec(8.0); var to := float(Story.rule("come"))
		ok(absf(tw.shell.position.z - to) < 0.1 and tw.shell.speed == 0.0, "ngày %d: đường thông thì Cụ bước tới z=%.0f rồi dừng (%.2f)" % [d, to, tw.shell.position.z])

func _ket() -> void:  # lợn giáp đá bên kia suối: không tới được thì không giữ "đang đánh", cảnh vẫn chạy
	await ngay(3)
	tw._clear_enemies(); tw._clusters.clear(); var l := await _goi_lon()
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
	await ngay(3); tw._clear_enemies(); tw._clusters.clear(); l = await _goi_lon()
	for e: Enemy in l: e.set_physics_process(true)
	await dat(Vector3(25.5, 0, -6)); xong_noi(); await sec(1.0)
	ok(l.all(func(e: Variant) -> bool: return not is_instance_valid(e) or e.health.dead or e.rock == 0 and e.has_meta("retired") and e.state == Enemy.St.IDLE), "bỏ bước dụ: đàn lợn rơi giáp và quay về")

func _mui_goc() -> void:  # từ chỗ xuống đất chạy chéo tới bụi cỏ đầu tiên: mũi tên không được quay ngược khi lách góc
	await ngay(1); tw.board(); await sec(1.0); await shut(); tw.leave(); await sec(1.5); await shut(); m.hud.set_process(false)
	var lech := 0.0; var gan := 0
	for i in 150:
		tw.player.move_input = Vector2(-0.7, -0.7); await get_tree().physics_frame
		var gd := tw.guide; var q := tw.player.seen()
		if i > 20 and gd.goal.has("p") and q.distance_to(gd.goal.p) > 6.0: lech = maxf(lech, absf(angle_difference(gd._yaw, atan2(gd.goal.p.x - q.x, gd.goal.p.z - q.z))))
		if gd._arrow.visible and gd._home.visible and gd.home_m < 14.0: gan += 1
	tw.player.move_input = Vector2.ZERO
	ok(lech < 1.2, "chạy lách góc: mũi tên lệch hướng đích nhiều nhất %.2f" % lech)
	ok(gan == 0, "còn quanh rùa thì chỉ một mũi tên (%d khung có hai)" % gan)

func _ve_xong() -> void:  # xong chuyện hôm nay, còn giờ mà về làng: mũi tên phải chỉ tới chuông, không đuổi người chơi ra cổng rồi lại gọi về
	await ngay(2, {"bench": 1}); tw.board(); await sec(1.0); await shut(); await sec(0.5)
	ok(tw.guide.goal.has("p") and tw.guide.goal.p.distance_to(tw.exit_pos()) < 0.1 or tw.guide.goal.has("plot"), "chưa xong việc: trong làng vẫn chỉ ra cổng hoặc ô xây")
	tw.story.idx = tw.story.steps.size(); Progress.s.wallet.wood = 0; Progress.s.wallet.stone = 0; await sec(0.6)
	var g: Dictionary = tw.guide.goal
	ok(not g.has("p") or g.p.distance_to(tw.exit_pos()) > 2.0 and g.p.distance_to(tw.BACK + tw.bell_l) > 1.0, "xong việc: không chỉ ra cổng, không chỉ tới chuông")
	for i in 60:
		await sec(0.25); await shut()
		if tw.cyc.phase == DayCycle.P.NIGHT: break
	ok(tw.cyc.phase == DayCycle.P.NIGHT, "xong việc ở làng: trời tự tối, khỏi rung chuông")
