extends "res://tests/chup_ngay.gd"
## Audit hình ảnh: chụp mọi màn ở một mốc ngày, lượt chơi lịch mới (rua.cal = 2). Chỉ để NHÌN, không đụng bản lưu thật.
## tu=<1..60> out=<thư mục> nh=<nhãn> [nhom=chinh|popup|thieu|max|dai]
var n_ := 0
var K0 := func() -> void: pass
var K1 := func(_x: Variant) -> void: pass
func _shot(ten: String) -> void:
	RenderingServer.render_loop_enabled = true; for i in 4: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_jpg("%s/%s_%s.jpg" % [a.out, a.nh, ten], 0.9); print("CHUP ", ten); n_ += 1; RenderingServer.render_loop_enabled = false
func tat_() -> void:
	for i in 20:
		if g.open == null and g._wait.is_empty(): return
		if g.open: _screen()
		if g.open and g.open.can_close: g.open.close()
		await _cho(0.12)
func mo_man(ten: String, n: String, mo: Callable = Callable()) -> void:
	await tat_(); if g.open: print("KET man ", g.open.get_script().resource_path); g.open.queue_free(); g.open = null; get_tree().paused = false
	tw._busy = false; g.show_screen(n); await _cho(0.7)
	if g.open == null: print("KHONG MO ", ten); return
	if mo.is_valid(): await mo.call()
	await _shot(ten)
func cuon_() -> void:
	if g.open and g.open.body and g.open.body.get_parent() is ScrollContainer: (g.open.body.get_parent() as ScrollContainer).scroll_vertical = 99999; await _cho(0.3)
func hien_s(ten: String, s: Variant, dai: float = 0.8) -> void:
	await tat_(); if g.open: g.open.queue_free(); g.open = null; get_tree().paused = false
	g._show(s); await _cho(dai); await _shot(ten); if is_instance_valid(s): s.queue_free()
	g.open = null; get_tree().paused = false; await _cho(0.1)
func _sau45(d: int) -> void:
	var r: Dictionary = Tribe.d(); r.day = d; r.nights = d - 1; for i in range(1, 6): r.flags[Tribe.won_flag(i)] = true; r.flags["heart" if i == 1 else "heart%d" % i] = true
	for id: String in Beast.OPEN: r.flags["met:" + id] = true
func _kq() -> void:
	var s: Variant = Late.make("turtle/night_screen"); s.win = true; s.day = Tribe.day(); s.tw = tw; s.watch = g.ad; s.on_next = K0; s.on_prep = s.on_next; tw.dropped = 8; tw.crew_got = {"wood": 12, "stone": 9}; tw.pay = {"gold": 33}; await hien_s("11_dem_thang", s)
	s = Late.make("turtle/night_screen"); s.win = false; s.day = Tribe.day(); s.tw = tw; s.watch = g.ad; s.on_next = K0; s.on_prep = s.on_next; await hien_s("11_dem_thua", s)
	s = Late.make("turtle/night_screen"); s.win = false; s.boss = true; s.day = Tribe.day(); s.tw = tw; s.watch = g.ad; s.on_next = K0; s.on_prep = s.on_next; await hien_s("11_trum_thua", s)
	s = Late.make("turtle/chapter_screen"); s.beast = String(Tribe.d().get("beast", "mammoth")); s.on_next = K0; await hien_s("12_gap_cu_thu", s, 1.4)
	s = Late.make("turtle/route_screen"); s.on_pick = K1; await hien_s("13_chon_duong", s)
	s = Late.make("turtle/hunter_screen"); s.on_pick = K1; await hien_s("13_tho_san", s)
	s = Late.make("turtle/nest_screen"); s.on_pick = K1; await hien_s("13_to_trung", s)
	s = Late.make("turtle/nest_screen"); s.gum = true; s.on_pick = K1; await hien_s("13_gum", s)
	s = ConfirmScreen.new(); s.text = "Xóa bản lưu đang chơi và bắt đầu lại từ ngày 1?"; s.on_yes = K0; await hien_s("15_xac_nhan", s)
	s = StoryEnd.new(); s.on_more = K0; await hien_s("15_het_ban", s)
func _ready() -> void:
	super()
func _lam() -> void:
	set_process(false); set_physics_process(false); await _cho(1.2); await tat_(); g.hud.set_process(true); tw.player.health.immune = true
	if a.has("sau"): _sau45(int(a.sau)); tw.cyc.start(DayCycle.P.MORNING); await _cho(0.5); await tat_()
	print("NGAY ", Tribe.day(), " vung ", Tribe.stage(), " thu ", Tribe.d().get("beast")); await _cho(1.0); await tat_(); g.hud._loot.clear(); await _cho(3.0)
	match String(a.get("nhom", "chinh")):
		"chinh":
			await _shot("00_hud_lang")
			for q: String in ["wp", "gear", "mount", "skin"]:
				g._first = q; await mo_man("01_hero_" + q, "hero"); await cuon_(); await _shot("01_hero_%s_b" % q)
			await mo_man("02_village", "village"); await cuon_(); await _shot("02_village_b")
			await mo_man("03_villager", "villager"); await mo_man("04_journey", "journey")
			await mo_man("05_beast", "turtle"); await mo_man("05_beast_gear", "turtle", func() -> void: g.open.gear = true; g.open.rebuild(); await _cho(0.6))
			for q: String in ["day", "chest", "decor", "pack"]: g._first = q; await mo_man("06_shop_" + q, "shop"); 
			for q: String in ["tasks", "event", "offer", "profile", "settings"]: await mo_man("07_" + q, q)
			await mo_man("08_evolve", "evolve"); await tat_(); g._side({}); await _cho(0.9); await _shot("09_cong_da")
		"popup":
			for q: Array in [["wp", "sling"], ["wp", "xbow"], ["gear", "hat"], ["mount", "boar"], ["mount", "phoenix"], ["skin", "jade"]]:
				g._first = q[0]; await mo_man("10_the_%s_%s" % q, "hero", func() -> void: g.open._info(q[0], q[1]); await _cho(0.5))
			await mo_man("10_the_do_thu", "turtle", func() -> void: g.open.gear = true; g.open.rebuild(); g.open._info("back_ballista"); await _cho(0.5))
			await _kq(); var s: Variant
			s = Late.make("turtle/lay_screen"); s.on_done = tw.relay; s.can = tw.can_rearrange; await hien_s("13_sap_nha", s)
			s = Late.make("turtle/trader_screen"); await hien_s("13_lai_buon", s)
			s = Late.make("ui/level_up_screen"); s.level = 12; await hien_s("14_len_cap", s)
			s = Late.make("b4x/trait_screen"); s.level = 4; await hien_s("14_the_net", s)
			s = UnlockScreen.new(); s.id = "fence"; await hien_s("14_mo_cong_trinh", s, 1.2)
			s = UnlockScreen.new(); s.id = "spear"; await hien_s("14_mo_vu_khi", s, 1.2)
			s = TurtleTalk.new(); s.lines = [["turtle", "Hang Pha Lê đây rồi. Tối lắm, cháu nhớ bám theo ánh pha lê mà đi."]]; await hien_s("16_thoai", s)
		"hud":
			await _shot("00_hud_lang"); tw.leave(); await _cho(1.5); await tat_()
			if tw.at != "hunt": tw.leave(); await _cho(1.5); await tat_()
			await _cho(1.5); await _shot("00_hud_san"); tw.board(); await _cho(1.5); await tat_(); tw.begin_night(); await _cho(7.0); await tat_(); await _shot("00_hud_dem")
		"popup2":  # chỉ các popup kết quả, gặp cự thú, chọn đường
			await _kq()
		"thieu":  # thiếu tài nguyên, chưa mở khoá, người mới
			for k: String in Progress.s.wallet: Progress.s.wallet[k] = 0
			Progress.stats_changed.emit(); await _cho(0.4); await _shot("20_hud_0")
			g._first = "wp"; await mo_man("20_the_thieu", "hero", func() -> void: g.open._info("wp", "sling"); await _cho(0.5))
			g._first = "wp"; await mo_man("20_the_khoa", "hero", func() -> void: g.open._info("wp", "blow"); await _cho(0.5))
			g._first = "gear"; await mo_man("20_do_trong", "hero"); await mo_man("20_lang_thieu", "village")
			g._first = "day"; await mo_man("20_shop_thieu", "shop"); await mo_man("20_cu_thu_khoa", "turtle", func() -> void: g.open._who("dragon"); await _cho(0.6))
			for id: String in ["tower", "fence", "store"]: if Tribe.lv(id) > 0: Tribe.st(id)["broken"] = true
			await tat_(); tw._show_built(); await _cho(1.5); await _shot("20_nha_hong"); await mo_man("20_lang_hong", "village")
		"max":  # tối đa và số dài
			for id: String in Data.weapons.fam_order: Progress.s.weapons[id] = 80
			for id: String in Data.gear.slots: Progress.s.gear[id] = 80
			for id: String in Data.mounts.items: Progress.s.mounts[id] = 5
			for id: String in Data.tgear.items: Progress.s.tgear[id] = 5
			for id: String in Data.skills.items: Progress.s.skills[id] = 5
			for id: String in Data.buildings.items: Tribe.d().build[id] = {"lv": 5, "paid": {}, "broken": false}
			Progress._fit(); Progress.s.level = 128; Progress.s.wallet.merge({"gold": 1234567, "gem": 99999, "wood": 15400000, "stone": 9999, "core": 999}, true); Progress.weapons_changed.emit(); Progress.stats_changed.emit(); tw._show_built(); await _cho(2.0); await tat_(); await _shot("30_hud_max")
			for q: String in ["wp", "gear", "mount", "skin"]: g._first = q; await mo_man("30_hero_" + q, "hero"); await cuon_(); await _shot("30_hero_%s_b" % q)
			g._first = "wp"; await mo_man("30_the_wp", "hero", func() -> void: g.open._info("wp", "rang"); await _cho(0.5))
			g._first = "gear"; await mo_man("30_the_gear", "hero", func() -> void: g.open._info("gear", "body"); await _cho(0.5))
			g._first = "mount"; await mo_man("30_the_mount", "hero", func() -> void: g.open._info("mount", "mammoth"); await _cho(0.5))
			await mo_man("30_village", "village"); await cuon_(); await _shot("30_village_b"); await mo_man("30_evolve", "evolve"); await mo_man("30_beast_gear", "turtle", func() -> void: g.open.gear = true; g.open.rebuild(); await _cho(0.6)); await mo_man("30_profile", "profile"); g._first = "chest"; await mo_man("30_shop_chest", "shop")
		"dai":  # thông báo dài, tên dài
			tw.hint.emit("Còn thiếu 24 gỗ và 18 đá để nâng Lều trưởng"); await _cho(0.4); await _shot("40_bao_dai"); tw.banner.emit("Đã sửa bàn chế tạo · Cấp 3", "Mở thêm đồ mới, chế nhanh hơn và rẻ hơn một phần tư"); await _cho(0.5); await _shot("40_bang_dai")
	print("CHUP XONG ", n_); get_tree().quit(0)
