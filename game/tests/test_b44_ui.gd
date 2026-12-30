extends "res://tests/test_rua.gd"
## B4.4 giao diện: mở từng màn ở từng cỡ máy, kiểm bằng máy. Chạy: tham số 1 = cỡ (360x640 540x960 360x800 412x915 390x844 768x1024), tham số 2 = man | tran (không ghi = man).
## "man": mọi màn ở ván mới và bản lưu đầy đồ, công tắc tắt và bật. "tran": quét tên dài nhất, số lớn nhất của test_rua ở cỡ máy này.
const CO := {"360x640": [360, 640, 0, 0], "540x960": [540, 960, 0, 0], "360x800": [360, 800, 0, 0], "412x915": [412, 915, 0, 0], "390x844": [390, 844, 47, 34], "768x1024": [768, 1024, 0, 0]}  # ngang, cao (điểm), tai thỏ, thanh home
const Boot := preload("res://scripts/turtle/turtle_boot.gd")
const NHO := 108.0  # 36 dp ở màn rộng 360 (canvas 1080, 1 dp = 3): nút phụ nhỏ nhất
var loi := {}      # mô tả -> màn gặp đầu tiên
var canh := {}     # nút dưới 36 dp: chỉ cảnh báo, đổi cỡ là đổi bố cục, chờ người chơi thật
var sa := Vector4.ZERO
var da := {}       # màn nổi đã mở thật, để test không lặng lẽ bỏ sót

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"
	var a := OS.get_cmdline_user_args(); var co: String = a[0] if a.size() > 0 else "360x640"; var che: String = a[1] if a.size() > 1 else "man"; var c: Array = CO[co]
	SV = "user://b44_ui_%s_%s.json" % [co, che]; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	get_window().size = Vector2i(c[0], c[1]); await get_tree().process_frame; await get_tree().process_frame
	var k := get_viewport().get_visible_rect().size.x / float(c[0]); UiKit.thu_le = Vector4(0, c[2], 0, c[3]) * k; sa = UiKit.thu_le
	print("B44_UI phần " + che + " cỡ %s canvas %s lề trên %d dưới %d" % [co, get_viewport().get_visible_rect().size, sa.y, sa.w])
	if not che in ["man", "tran", "boot"]: ok(false, "chế độ lạ: " + che)
	elif che == "tran": await _tran_chu()
	elif che == "boot": await fresh(1); await _boot()
	else: await _man_het()
	for x: String in canh: print("  CANH ", x, "  <", canh[x], ">")
	for x: String in loi: print("  HONG ", x, "  <", loi[x], ">")
	ok(loi.is_empty(), "%s %s: nút và thẻ nằm trong vùng an toàn, đủ to, không đè nhau (%d chỗ)" % [co, che, loi.size()])
	UiKit.thu_le = Vector4.ZERO; print("B44_UI: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

# Lambda viết cùng dòng nuốt luôn các câu sau dấu ";" nên dùng hàm rỗng
func _bo0() -> void: pass
func _plan_dai(_d: Dictionary, _day: int, way: String) -> Dictionary: return {"kind": "trail", "id": "axolotl"} if Tribe.kind_of(way) == "D" else {}
func _bo1(_a: Variant) -> void: pass
func _bo2(_a: Variant, _b: Variant) -> void: pass

# --- kiểm một gốc ---
func _rect(q: Control) -> Rect2: return q.get_global_transform() * Rect2(Vector2.ZERO, q.size)
func _ten(q: Node) -> String:
	if q is Button and (q as Button).text != "": return (q as Button).text
	var l := q.find_children("*", "Label", true, false)
	return (l[0] as Label).text.left(30).replace("\n", " ") if not l.is_empty() and not String(q.name).contains("_") else String(q.name)
func _hien(q: CanvasItem) -> bool:  # nút đang mờ hẳn (cột nút gọn) coi như không có
	if not q.is_visible_in_tree(): return false
	var p: Node = q
	while p is Control and not p is Screen:
		if (p as Control).modulate.a < 0.05: return false
		p = p.get_parent()
	return true
func _cham(root: Node, tag: String) -> void:
	var vr := get_viewport().get_visible_rect(); var an := Rect2(0, sa.y, vr.size.x, vr.size.y - sa.y - sa.w)
	var goc: Node = root
	if root is Board and (root as Board)._pop != null and is_instance_valid((root as Board)._pop): goc = (root as Board)._pop  # thẻ chi tiết đang che: chỉ còn nút trên thẻ bấm được
	if root.has_node("LangMenu"): goc = root.get_node("LangMenu")
	if goc != root:
		for p: Control in goc.find_children("*", "PanelContainer", true, false):
			if p.size.x > 700.0 and not an.grow(1.0).encloses(_rect(p)): loi.get_or_add("thẻ cao quá vùng an toàn: %s" % _rect(p), tag)
	var L: Array = []
	for b: Control in goc.find_children("*", "BaseButton", true, false) + goc.find_children("*", "Slider", true, false):
		if not _hien(b) or b.mouse_filter == Control.MOUSE_FILTER_IGNORE or b.is_queued_for_deletion(): continue
		var r := _rect(b); var cat := vr; var cuon := false; var p: Node = b.get_parent()
		while p is Control:
			if p is ScrollContainer: cat = cat.intersection(_rect(p)); cuon = true
			elif (p as Control).clip_contents: cat = cat.intersection(_rect(p))
			p = p.get_parent()
		if r.position.x < -1.0 or r.end.x > vr.size.x + 1.0: loi.get_or_add("nút [%s] lòi ngang %s" % [_ten(b), r], tag)
		if cuon:
			if cat.size.y > 0.0 and not an.grow(1.0).encloses(cat): loi.get_or_add("vùng cuộn lấn ngoài vùng an toàn %s" % cat, tag)
		elif r.position.y < an.position.y - 1.0 or r.end.y > an.end.y + 1.0: loi.get_or_add("nút [%s] ngoài vùng an toàn dọc %s" % [_ten(b), r], tag)
		if minf(r.size.x, r.size.y) < NHO - 0.5: canh.get_or_add("nút [%s] nhỏ %dx%d" % [_ten(b), r.size.x, r.size.y], tag)
		var v := r.intersection(cat)
		if v.size.x > 2.0 and v.size.y > 2.0: L.append([b, v])
	for i in L.size():
		for j in range(i + 1, L.size()):
			var x: Control = L[i][0]; var y: Control = L[j][0]
			if x.is_ancestor_of(y) or y.is_ancestor_of(x): continue
			var g: Rect2 = (L[i][1] as Rect2).intersection(L[j][1])
			if g.size.x > 4.0 and g.size.y > 4.0: loi.get_or_add("nút [%s] đè [%s] %dx%d" % [_ten(x), _ten(y), g.size.x, g.size.y], tag)

func _soat(tag: String, bad: Dictionary) -> void:
	await super(tag, bad)
	if m and m.open: _cham(m.open, tag)

func _xem(s: Node, tag: String) -> void:  # một màn bất kỳ đang mở
	for i in 4: await get_tree().process_frame
	await sec(0.25)
	_over(s, tag, loi); _cham(s, tag)

func _mo(s: Screen, tag: String) -> void:
	da[s.get_script().resource_path.get_file()] = true
	await shut(); m._show(s); await _xem(s, tag); s.queue_free(); m.open = null; get_tree().paused = false; await get_tree().process_frame

# --- HUD ---
func _hud_xem(tag: String) -> void:
	await sec(0.6); await shut(); await sec(0.2); var h: TurtleHud = m.hud
	var cho := Vector2(300, 320 + sa.y)  # dưới chân dung không vẽ gì: chạm vào đó không được mở màn nào
	for b: Button in h.find_children("*", "Button", true, false):
		if b.is_visible_in_tree() and b.text == "" and b.name.begins_with("@") and _rect(b).has_point(cho): loi.get_or_add("HUD có vùng chạm ẩn %s" % _rect(b), tag)
	_over(h, tag, loi); _cham(h, tag)
	var vr := get_viewport().get_visible_rect(); var O := {"tiền": h._purse, "đồng hồ": h._clock, "túi": h._bag, "lều": h._tent, "máu": h._hp, "trùm": h._boss, "thanh dưới": h._tools, "nút giữa": h._act, "nút chờ": h._ad, "cột trái": h._rails[0], "cột phải": h._rails[1]}
	var L: Array = []
	for t: String in O:
		var q: Control = O[t]
		if not q.visible or (t == "lều" and tw.tent == null) or (t == "lều" and tw.cyc.phase != DayCycle.P.NIGHT): continue
		var r := _rect(q)
		if q is SideRail:
			var bx := (q as SideRail).box(); r = Rect2(q.global_position, bx.size)
		if t == "túi": r = Rect2(r.position, Vector2(r.size.x, 300))
		if r.size.x <= 1.0 or r.size.y <= 1.0: continue
		if r.position.x < -1.0 or r.end.x > vr.size.x + 1.0: loi.get_or_add("HUD %s lòi ngang %s" % [t, r], tag)
		if r.position.y < sa.y - 1.0 or r.end.y > vr.size.y - sa.w + 1.0: loi.get_or_add("HUD %s ngoài vùng an toàn %s" % [t, r], tag)
		L.append([t, r])
	for i in L.size():
		for j in range(i + 1, L.size()):
			var g: Rect2 = (L[i][1] as Rect2).intersection(L[j][1])
			if g.size.x > 8.0 and g.size.y > 8.0: loi.get_or_add("HUD %s đè %s %dx%d" % [L[i][0], L[j][0], g.size.x, g.size.y], tag)

# --- các màn ---
func _cong_tac(on: bool) -> void:
	for k: String in ["trail", "vein", "alpha", "chest"]: Data.poi.on[k] = on

func _tab_chinh(t: String) -> void:
	for q: String in ["hero", "turtle", "village", "journey", "tasks", "event", "profile", "settings", "shop"]:
		await shut(); m.show_screen(q); await sec(0.2)
		if m.open == null: loi.get_or_add("không mở được " + q, t); continue
		await _xem(m.open, t + " " + q)
		if q == "hero":
			for s: String in ["wp", "gear", "mount", "skin"]:
				(m.open as KitScreen)._to(s); await _xem(m.open, t + " hero " + s)
			var k := m.open as KitScreen; k._quiet = true; k._info("wp", Data.weapons.fam_order[0]); await _xem(k, t + " thẻ vũ khí")
			k._quiet = true; k._info("mount", "boar"); await _xem(k, t + " thẻ thú")
		if q == "profile":
			var p := m.open as ProfileScreen
			for v: String in ["ava", "name"]: p._go(v); await _xem(p, t + " hồ sơ " + v)
		if q == "settings":
			var s := m.open as SettingsScreen; var dd := s.find_child("Lang", true, false) as Button; dd.pressed.emit(); await _xem(s, t + " chọn ngôn ngữ")
		if q == "shop":
			for s: String in ["day", "chest", "decor", "pack"]:
				ShopScreen.sub = s; (m.open as ShopScreen).rebuild(); await _xem(m.open, t + " cửa hàng " + s)
		if q == "turtle":
			var ts := m.open as TurtleScreen; ts.gear = true; ts.rebuild(); await _xem(ts, t + " trang bị cự thú"); ts._quiet = true; ts._info(Data.tgear.items.keys()[0]); await _xem(ts, t + " thẻ đồ cự thú")
	await shut()

func _the(t: String) -> void:  # thẻ nổi của cốt truyện, chọn đường, đêm
	var r := RouteScreen.new(); r.on_pick = _bo1; await _mo(r, t + " chọn đường")
	await _mo(HunterScreen.new(), t + " ai đi săn")
	if not Tribe.people().is_empty(): var v := VillagerScreen.new(); v.on_change = _bo0; v.who = Tribe.people()[-1]; await _mo(v, t + " dân làng")  # chưa cứu ai thì game không mở được màn này
	var vl := VillageScreen.new(); vl.can_jobs = true; await _mo(vl, t + " làng có nút đổi việc")
	for g: bool in [false, true]: var e := NestScreen.new(); e.gum = g; await _mo(e, t + (" Gùm" if g else " ổ quái"))
	for b: String in ["mammoth", "deer"]: var c := ChapterScreen.new(); c.beast = b; c.last = b == "deer"; await _mo(c, t + " gặp " + b)
	for q: Array in [[true, false, false], [false, false, false], [false, true, false], [false, true, true]]:  # thắng, lều sập, trùm, vây hãm
		tw.dropped = 12; tw.pay = {"gold": 120, "gem": 3, "core": 2}; tw.crew_got = {"wood": 40, "stone": 35}; tw.siege_lost = q[2]
		var nt := NightScreen.new(); nt.win = q[0]; nt.boss = q[1]; nt.day = 44; nt.tw = tw; nt.watch = _bo2; await _mo(nt, t + " kết quả đêm %s" % [q])
	tw.siege_lost = false
	await _mo(TraderScreen.new(), t + " lái buôn")
	Data.shop.sell = true; await _mo(OfferScreen.new(), t + " ưu đãi"); Data.shop.sell = false
	if Beast.id() != "turtle": var ly := LayScreen.new(); ly.on_done = _bo0; await _mo(ly, t + " sắp nhà")  # lưng Cụ Rùa không sắp được
	var lv := LevelUpScreen.new(); lv.level = 44; await _mo(lv, t + " lên cấp")
	var cf := ConfirmScreen.new(); cf.text = "Chơi lại sẽ xóa ngôi làng hiện tại trên máy này (ngày 45, cấp 99)."; await _mo(cf, t + " hỏi chơi lại")
	await _mo(EvolveScreen.new(), t + " tiến hoá")
	var rs := ResultScreen.new(); rs.win = true; rs.first = true; await _mo(rs, t + " kết quả trùm")

func _thoai() -> void:  # mọi câu thoại: khung cao cố định, chữ dài quá là đè dòng "Chạm để tiếp"
	for k: String in Data.turtle.talk:
		for q: Array in Data.turtle.talk[k]:
			await shut(); var s := TurtleTalk.new(); s.lines = [q, q]; m._show(s); await get_tree().process_frame; await get_tree().process_frame
			var p := s.body.get_parent() as Control
			if p.size.y > 341.0: loi.get_or_add("thoại %s cao %d/340" % [k, p.size.y], "thoại")
			_over(s, "thoại " + k, loi); _cham(s, "thoại " + k); s.queue_free(); m.open = null; get_tree().paused = false

func _boot() -> void:  # hai màn bản lưu không vào được
	await shut()
	for torn: bool in [false, true]:
		Progress.load_source = "partial" if torn else "newer"; var nen := Node.new(); add_child(nen); Boot.stop(nen); await _boot_xem(nen, "bản lưu " + ("hỏng" if torn else "mới hơn"))
		if torn:
			var ph := nen.find_children("*", "Button", true, false)[1] as Button; var cu := _rect(ph); var thay := 0; ph.pressed.emit(); await _boot_xem(nen, "bản lưu hỏng, hỏi lại")
			for b: Button in nen.find_children("*", "Button", true, false):
				if b.text.begins_with("Cất") and not b.is_queued_for_deletion(): thay += 1; ok(not _rect(b).intersects(cu), "bấm đúp vào 'Phục hồi' không rơi trúng nút xác nhận (%s đè %s)" % [_rect(b), cu])
			ok(thay == 1, "tìm thấy đúng một nút xác nhận (%d)" % thay)
		nen.queue_free(); await get_tree().process_frame
	Progress.load_source = "new"

func _boot_xem(nen: Node, tag: String) -> void:
	for i in 4: await get_tree().process_frame
	_over(nen, tag, loi); _cham(nen, tag)
	var l: Array = nen.find_children("*", "Button", true, false).filter(func(b: Button) -> bool: return not b.is_queued_for_deletion() and b.is_visible_in_tree())
	for i in l.size():
		var a := _rect(l[i])
		print("  BOOT %s: [%s] %s" % [tag, (l[i] as Button).text, a])
		if a.size.y < 132.0: loi.get_or_add("màn phục hồi: nút [%s] thấp %d (dưới 44 dp)" % [(l[i] as Button).text, a.size.y], tag)

func _nap_mau(ten: String) -> void:
	if m: m.queue_free(); get_tree().paused = false; await get_tree().process_frame; await get_tree().process_frame; get_tree().paused = false
	var f := FileAccess.open(SV, FileAccess.WRITE); f.store_string(FileAccess.get_file_as_string("res://tests/luu_mau/%s.json" % ten)); f.close()
	for x: String in [".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SV + x))
	Progress.load_game(); Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0; Progress.pending_levels = 0
	m = TurtleMain.new(); add_child(m); tw = m.tw; w = tw; g = m; p = tw.player; await shut()

func _man_het() -> void:
	for on: bool in [false, true]:
		var t := "bật" if on else "tắt"; _cong_tac(on)
		await fresh(1); await _hud_xem(t + " HUD ngày 1"); await _tab_chinh(t + " mới"); await _the(t + " mới")
		if on: Tribe.d().day = 3; Progress.trail_dawn(); var r := RouteScreen.new(); r.on_pick = _bo1; await _mo(r, t + " chọn đường ngày 3")
		await _nap_mau("ngay45_max"); Progress.s.wallet.merge({"gold": 15000000, "wood": 15000000, "stone": 15000000, "gem": 15000000, "core": 15000000}, true); Progress.wallet_changed.emit(); Progress.s.level = 99
		await _hud_xem(t + " HUD đầy đồ"); await _tab_chinh(t + " đầy"); await _the(t + " đầy")
		await shut(); tw.leave(); await sec(0.8); await shut(); tw._clear_enemies(); tw.bag = {"wood": 15, "stone": 15}; await _hud_xem(t + " HUD đi săn")
		tw.cyc.start(DayCycle.P.DUSK, 30.0); await _hud_xem(t + " HUD hoàng hôn")
		await _nap_mau("ngay45_max"); tw.begin_night(); await shut(); p.health.immune = true; await _hud_xem(t + " HUD đêm")
	await _nap_mau("ngay40_chuan"); _cong_tac(true); Progress.trail_dawn()
	for e: String in ["", "trader", "ruin", "ash"]:
		Tribe.d().erase("event")
		if e != "": Tribe.d()["event"] = {"day": Tribe.day(), "kind": e, "got": []}
		var r := RouteScreen.new(); r.on_pick = _bo1; await _mo(r, "chọn đường sự kiện " + e)
	for q: Array in [["D", "M", "wood"], ["R", "A", "stone"], ["M", "R", "stone"]]:  # thẻ theo mục tiêu (bốn loại), thú tên dài nhất
		Tribe.d().erase("event"); Tribe.d()["today"] = {"day": Tribe.day(), "kinds": {"safe": q[0], "danger": q[1]}, "mat": q[2], "slot": "hat"}
		var r := RouteScreen.new(); r.on_pick = _bo1; r.plan_of = _plan_dai; await shut(); m._show(r); await sec(0.3); var thay := r.find_child("kind", true, false) != null; ok(thay, "thẻ có mục tiêu %s %s" % [q[0], q[1]]); await _xem(r, "thẻ mục tiêu %s%s" % [q[0], q[1]]); r.queue_free(); m.open = null; get_tree().paused = false; await get_tree().process_frame
	_cong_tac(false); await _thoai()
	for f: String in ["route_screen.gd", "hunter_screen.gd", "villager_screen.gd", "village_screen.gd", "nest_screen.gd", "chapter_screen.gd", "night_screen.gd", "trader_screen.gd", "offer_screen.gd", "lay_screen.gd", "level_up_screen.gd", "confirm_screen.gd", "evolve_screen.gd", "result_screen.gd"]: ok(da.has(f), "đã mở " + f)
