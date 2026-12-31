extends "res://tests/test_b44_ui.gd"
## B4X giao diện: HUD mọc dần, hàng đợi thông báo, bản đồ hành trình, thẻ nét, cảnh nhận món, tổng kết đêm, hết bản thử, và 5 cỡ máy không tràn.
## Chạy: tools/ph_test.sh b4x_ui. Chụp ảnh (cần xvfb): … res://tests/test_b4x_ui.tscn -- anh <thư mục> (cỡ cửa sổ do --resolution)
const CO5 := ["360x640", "390x844", "412x915", "540x960", "768x1024"]
var shots := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b4x_ui.json"; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	var a := OS.get_cmdline_user_args()
	if a.size() > 1 and a[0] == "anh": shots = a[1]; await _anh(); get_tree().quit(); return
	await _cu(); await _hud(); await _bao(); await _bando(); await _net(); await _mon(); await _dem(); await _co()
	print("B4X_UI: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func moi(day: int, b: Dictionary = {}, cal: bool = true) -> void:  # một làng ở ngày cho trước, lịch mới hoặc bản lưu cũ
	pre = {"cal": 2, "story": {"flags": {}}, "traits": {"own": [], "on": []}} if cal else {}
	await fresh(day, b)
	pre = {}
var giu := false  # giữ lại màn tự mở để soi
func shut() -> void:
	if giu: await sec(0.1); return
	await super()
func het_thoai() -> void:  # chỉ đóng thoại, màn xếp sau thoại thì để nguyên
	await sec(0.1)
	while m.open is TurtleTalk: m.open.close(); await get_tree().process_frame; await get_tree().process_frame
func danh(on: bool) -> void:  # giả trận đang diễn: đêm còn quái chưa leo lên
	if on: tw.night_t = 0.0; tw.waves = [{"t": 9999.0, "kind": "baby_lizard", "dir": "W", "i": 0}]; tw.cyc.start(DayCycle.P.NIGHT, 0.0)
	else: tw.waves.clear(); tw.cyc.phase = DayCycle.P.MORNING
func _xong_man() -> void:  # đóng các màn tự mở, không đụng cờ
	await shut(); await sec(0.2)
func _tab_hien() -> Array: return Screen.TABS_RUA.filter(func(q: Array) -> bool: var x := m.hud._nav.get_node("tab_" + q[0]) as Button; return (m.hud as TurtleHud)._tools.visible and x.visible and not x.disabled).map(func(q: Array) -> String: return q[0])

func _cu() -> void:  # bản lưu cũ: y như bản 1.5
	await moi(1, {}, false); var h := m.hud as TurtleHud
	ok(not B4x.cal() and h.note == null and h.gear == null and h.strip == null and Notice.view == null, "bản lưu cũ: không có hàng đợi, nút bánh răng, dải chương")
	ok(m.open == null or not m.open is JourneyMapScreen, "bản lưu cũ: ngày 1 không tự mở bản đồ hành trình"); await _xong_man()
	ok(_tab_hien().size() == 5 and h._slots.visible and h._spot_of(2).y > 40.0, "bản lưu cũ: đủ năm tab, bốn ô tiền hai hàng")
	m.show_screen("journey"); ok(m.open is JourneyScreen, "bản lưu cũ: tab Bản đồ là bản đồ 45 ngày"); await _xong_man()
	Progress.pending_levels = 1; Progress.s.level = 2; m._try_level(); ok(m.open is LevelUpScreen, "bản lưu cũ: lên cấp 2 vẫn là thẻ số"); Progress.pending_levels = 0; await _xong_man()
	h.toast("thử", "info"); ok(h._toasts.get_child_count() == 1, "bản lưu cũ: dòng báo kiểu cũ")
	var nt := NightScreen.new(); nt.win = true; nt.day = 1; nt.tw = tw; m._show(nt); await get_tree().process_frame; ok(nt.body.find_child("tomorrow", true, false) == null, "bản lưu cũ: tổng kết đêm kiểu cũ"); await _xong_man()

func _hud() -> void:
	giu = true; await moi(1); giu = false; await het_thoai(); ok(m.open is JourneyMapScreen and (m.open as JourneyMapScreen).mode == "first", "ngày 1: bản đồ tự mở, đi từ nhà cũ"); await _xong_man(); await sec(0.6); var h := m.hud as TurtleHud
	ok(_tab_hien() == ["journey"], "ngày 1 sau bản đồ: chỉ tab Bản đồ: %s" % [_tab_hien()])
	ok(h.gear.visible and not h._slots.visible == false and not HudGate.res(2) and not HudGate.res(0), "ngày 1: có bánh răng, chưa có gỗ đá Vỏ Sò")
	ok(not h._rails[0].visible and not h._rails[1].visible and not HudGate.slots(), "ngày 1: không cột nút, không ô vũ khí")
	ok(h._tap[0].is_visible_in_tree(), "ngày 1: vòng kỹ năng vẫn chạm được")
	ok((h._hp.get_child(0) as Button).visible == false, "ngày 1: chạm chân dung chưa mở hồ sơ")
	ok(h.strip.visible and not h.goal.visible, "ở làng: có dải chương, chưa có việc thì không có ô việc")
	Progress.s.wallet.wood = 3; await sec(0.3); ok(HudGate.res(2) and not HudGate.res(3), "nhặt gỗ lần đầu: ô gỗ mọc, ô đá chưa")
	tw.story_step.emit({"id": "a", "type": "lure", "text": "Đứng trước tảng đá, đợi lợn húc rồi né", "alt": "Hoặc đi vòng"}, 0, 3); await sec(0.4)
	ok(not h.goal.visible, "đang ở làng: ô việc của đất săn không hiện"); tw.at = "hunt"; h._grow(0.0); tw.at = "back"
	ok(h.goal.visible and h.goal.step.id == "a" and h.goal.age < h.goal.ALT_AT, "có việc: ô việc hiện")
	h.goal.age = 13.0; h.goal.queue_redraw(); await sec(0.1); ok(h.goal.age >= h.goal.ALT_AT, "quá 12 giây")
	tw.story_step.emit({"id": "b", "type": "gather", "target": "wood", "text": "Gom 10 gỗ"}, 1, 3); ok(h.goal.tick > 0.0 and h.goal.old.id == "a", "đổi bước: bước cũ được tích")
	tw.story_step.emit({}, 2, 3); await sec(1.2); ok(not h.goal.visible, "hết việc thì ô biến mất")
	danh(true); await sec(0.8); ok(h._tools.modulate.a < 0.5 and not h.strip.visible, "đang đánh: thanh dưới mờ, dải chương cất"); danh(false); await sec(0.5)
	m.show_screen("journey"); ok(m.open is JourneyMapScreen and (m.open as JourneyMapScreen).mode == "view", "bấm tab Bản đồ: bản đồ hành trình"); await _xong_man()
	giu = true; await moi(2, {"bench": 1}); giu = false; await het_thoai(); await sec(0.8)
	ok(m.open is UnlockScreen and (m.open as UnlockScreen).id == "spear", "ngày 2 có lao: cảnh nhận Lao"); ok(HudGate.tab("village"), "dựng công trình đầu: tab Làng mọc")
	await _xong_man(); await sec(0.5); ok("hero" in _tab_hien() and not "shop" in _tab_hien() and not "turtle" in _tab_hien(), "nhận lao: tab Nhân vật sáng, Cửa hàng Cự thú vẫn ẩn: %s" % [_tab_hien()])
	ok(HudGate.slots() and m.open == null, "có lao: ô vũ khí hiện; cảnh không lặp lại")
	m.show_screen("hero"); await sec(0.2); var nv := m.open.find_children("tab_shop", "Button", true, false); ok(nv.size() == 1 and not (nv[0] as Button).visible, "thanh tab trong màn cũng ẩn Cửa hàng"); ok(m.open.find_child("sum_gem", true, false) == null, "trong màn không có ô Ngọc"); await _xong_man()
	await moi(2); await _xong_man(); Tribe.st("bench").lv = 1; await sec(1.0); ok(HudGate.spear(), "dựng bàn ngày 2: có lao ngay")
	await moi(4, {"bench": 1}); await _xong_man(); await sec(0.3); ok(_tab_hien().size() == 5 and HudGate.res(0) and not (m.hud as TurtleHud).gear.visible, "sau ba ngày: đủ tab, đủ ô")

func _bao() -> void:
	await moi(1); await _xong_man(); var v := (m.hud as TurtleHud).note; Notice.q.clear(); v.now = {}
	ok(v != null and Notice.view == v, "lịch mới: có hàng đợi")
	tw.banner.emit("Ngày 1", "Sáng: xây làng, rồi xuống đất"); await sec(0.1); ok(v.now.title == "Bìa Rừng" and v.now.text == "Ngày 1", "banner ngày đổi thành tên nơi: %s / %s" % [v.now.get("title"), v.now.get("text")])
	await sec(1.3); ok(v.now.is_empty(), "banner tự mờ sau 1,2 giây")
	danh(true); Notice.say("toast", "tin thường", "", "info", 1); Notice.say("loot", "Đồ mới", "mô tả", "bag", 1); Notice.say("toast", "Sắp hoàng hôn!", "", "warn", 2); await sec(0.2)
	ok(v.now.title == "Sắp hoàng hôn!", "đang đánh chỉ tin khẩn lọt qua"); await sec(2.4); ok(v.now.is_empty() and Notice.q.size() == 2, "tin thường nằm đợi, không mất (%d)" % Notice.q.size())
	danh(false); await sec(0.2); ok(v.now.title == "tin thường" and Notice.q.size() == 1, "hết đánh thì hiện lần lượt, mỗi lúc một khối")
	danh(true); await sec(0.1); ok(v.now.is_empty() and Notice.q.size() == 2 and Notice.q[0].title == "tin thường", "trận nổ ra giữa chừng: cất lại đầu hàng"); danh(false); await sec(0.1)
	m.show_screen("settings"); var t0 := v.t; await sec(2.6); ok(v.t == t0 and not v.visible and v.now.title == "tin thường", "màn khác che: đứng yên"); await _xong_man()
	Notice.say("toast", "tin thường", "", "info", 1); ok(Notice.q.filter(func(q: Dictionary) -> bool: return q.title == "tin thường").size() == 0, "tin trùng không xếp hai lần")
	Progress.loot.emit("paw", "Quái con tha đồ về", "+5 gỗ", Color.WHITE); ok(Notice.q.any(func(q: Dictionary) -> bool: return q.kind == "loot" and q.title == "Quái con tha đồ về"), "thẻ nhận đồ vào chung hàng")
	Progress.pending_levels = 1; Progress.s.level = 2; danh(true); m._try_level(); ok(m.open == null, "lên cấp lúc đang đánh: chưa mở thẻ"); danh(false); await sec(0.6); ok(m.open is TraitScreen, "hết đánh thì thẻ mở")
	Progress.pending_levels = 0; await _xong_man()

func _bando() -> void:
	giu = true; await moi(1); giu = false; await het_thoai(); var s := m.open as JourneyMapScreen; ok(s != null and s.walking, "bản đồ ngày 1 đang đi"); await sec(1.0); ok(s.walking and s.turtle_at().distance_to(s.spot(0)) > 100.0, "cự thú còn trên đường")
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; s._gui_input(e); ok(not s.walking and s.turtle_at().distance_to(s.spot(0)) < 1.0, "chạm là bỏ qua, cự thú đứng ở nơi hôm nay")
	for k: String in ["title", "goal", "need", "next_name", "next_wait", "next_seek"]: ok(s.find_child(k, true, false) != null, "bản đồ có " + k)
	ok((s.find_child("goal", true, false) as Label).text == String(Journey.chapter().goal) and (s.find_child("next_name", true, false) as Label).text == "Mỏ Đá Cũ", "chữ đọc từ Journey")
	ok(s._at_len.size() == Journey.stops().size() and range(1, s._at_len.size()).all(func(i: int) -> bool: return s.spot(i).y < s.spot(i - 1).y + 60.0 and s.spot(i).distance_to(s.spot(i - 1)) > 150.0), "bảy nơi cách nhau, đi dần lên trên")
	await sec(0.2); await _xong_man()
	await moi(1); await _xong_man(); Progress.s.rua.day = 2; var mv := JourneyMapScreen.new(); mv.mode = "move"; m._show(mv); await sec(0.1); ok(mv.turtle_at().distance_to(mv.spot(0)) < 120.0, "sau đêm: đi từ nơi cũ"); await sec(2.6); ok(not mv.walking and mv.turtle_at().distance_to(mv.spot(1)) < 1.0, "tới nơi mới"); await _xong_man()
	ok(Late.SCREENS.has("b4x/journey_map_screen") and Late.SCREENS.has("b4x/trait_screen") and Late.SCREENS.has("b4x/unlock_screen"), "màn mới khai trong Late")

func _net() -> void:
	await moi(1); await _xong_man(); Progress.s.level = 2; Progress.pending_levels = 1; m._try_level(); ok(m.open is TraitScreen, "cấp 2: thẻ nét")
	var s := m.open as TraitScreen; ok(s.body.get_children().filter(func(c: Node) -> bool: return c.name.begins_with("trait_")).size() == 3 and s.find_child("trait_da_chay", true, false) != null, "ba thẻ, thẻ đầu trong danh sách")
	(s.find_child("trait_da_chay", true, false) as Button).pressed.emit(); await get_tree().process_frame; ok(Progress.pending_levels == 0 and Traits.on("da_chay") and m.open == null, "chạm là học, trừ một lượt")
	ok(TraitScreen.turn(3), "ba ngày đầu: cấp lẻ cũng ra thẻ nét"); Progress.s.rua.day = 4; Progress.s.level = 3; Progress.pending_levels = 1; m._try_level(); ok(m.open is LevelUpScreen and TraitScreen.turn(4), "từ ngày 4: cấp lẻ là thẻ số, cấp chẵn là thẻ nét"); Progress.pending_levels = 0; await _xong_man(); Progress.s.rua.day = 1
	Traits.take("dung_vung"); Traits.take("no_xac"); Progress.s.level = 4; Progress.pending_levels = 1; m._try_level(); s = m.open as TraitScreen; var id: String = Traits.choices()[0]; s.pick(id); await get_tree().process_frame
	ok(m.open == s and s.fresh_id == id and not Traits.on(id) and s.find_child("keep", true, false) != null and Progress.pending_levels == 0, "đủ ba thẻ: hỏi bỏ thẻ nào")
	(s.find_child("swap_dung_vung", true, false) as Button).pressed.emit(); await get_tree().process_frame; ok(Traits.on(id) and not Traits.on("dung_vung") and Traits.own("dung_vung") and Traits.st().on.size() == 3 and m.open == null, "thay đúng thẻ chọn bỏ")
	for q: String in Traits.order(): Traits.take(q)
	ok(not TraitScreen.turn(6), "học hết thẻ nét: chỉ còn thẻ số")
	m.show_screen("hero"); await sec(0.2); var k := m.open as KitScreen; ok(k.can_trait and k.find_child("trait_slot_0", true, false) != null, "màn Nhân vật có ba ô thẻ")
	(k.find_child("trait_slot_1", true, false) as Button).pressed.emit(); await sec(0.2); var p := k._pop.find_children("put_*", "Button", true, false); ok(p.size() >= 2, "chạm ô: chọn thẻ khác (%d)" % p.size())
	var moi_id: String = String(p[0].name).trim_prefix("put_"); (p[0] as Button).pressed.emit(); await sec(0.2); ok(Traits.on(moi_id) and Traits.st().on[1] == moi_id, "đổi thẻ ở làng ban ngày"); await _xong_man()
	danh(true); m.show_screen("hero"); await sec(0.2); k = m.open as KitScreen; k._trait_tap(0); await sec(0.2); ok(not k.can_trait and k._pop.find_children("put_*", "Button", true, false).is_empty(), "ban đêm không đổi được"); await _xong_man()

func _mon() -> void:
	giu = true; await moi(2, {"bench": 1}); giu = false; await het_thoai(); await sec(0.8); var s := m.open as UnlockScreen
	ok(s != null and s.find_child("why", true, false) != null and s.find_child("main_sling", true, false) != null and s.find_child("main_spear", true, false) != null, "cảnh Lao có vì sao và hai cách đánh")
	(s.find_child("main_spear", true, false) as Button).pressed.emit(); await sec(0.2); ok(Progress.main_weapon() == "spear", "chọn lao cầm chính")
	(s.find_child("main_sling", true, false) as Button).pressed.emit(); await sec(0.2); ok(Progress.main_weapon() == "sling", "đổi lại ná"); await _xong_man()
	await moi(3, {"bench": 1}); await _xong_man(); await sec(0.3); HudGate.see("lao"); Tribe.st("fence").lv = 1; await sec(0.8); ok(m.open is UnlockScreen and (m.open as UnlockScreen).id == "fence", "công trình mới: cảnh nhận")
	await _xong_man(); await sec(0.8); ok(m.open == null, "mỗi công trình một lần")
	await moi(2); await _xong_man(); p.global_position = tw.plot_pos("bench") + Vector3(0, 0, 3.0); tw._snap_cam(); await sec(0.8); (m.hud as TurtleHud).why_box = Rect2(); (m.hud as TurtleHud)._names.queue_redraw(); await sec(0.2); ok((m.hud as TurtleHud).why_box.size.x > 100.0, "ô đất bàn chế tạo có dòng vì sao")

func _dem() -> void:
	await moi(2, {"bench": 1}); await _xong_man(); Story.mark("pha_tuong"); Story.mark("du_da")
	m._night(true, false); await sec(0.2); var s := m.open as NightScreen
	ok(s != null and s.find_child("tent", true, false) != null and s.find_child("deeds", true, false) != null and s.find_child("deeds", true, false).get_child_count() == 2, "tổng kết: lều, hai việc đã làm")
	ok((s.find_child("next_name", true, false) as Label).text == "Suối Gãy Cầu" and s.find_child("ad", true, false) == null, "tổng kết: ngày mai là Suối Gãy Cầu, không quảng cáo")
	(s.find_child("next", true, false) as Button).pressed.emit(); await sec(1.2); ok(Tribe.day() == 3 and m.open is JourneyMapScreen and (m.open as JourneyMapScreen).mode == "move", "đi tiếp: sang ngày rồi bản đồ nhích (%d)" % Tribe.day()); await _xong_man()
	Data.b4x["stop"] = 3
	m._night(false, false); await sec(0.2); s = m.open as NightScreen; (s.find_child("next", true, false) as Button).pressed.emit(); await sec(0.6)
	ok(m.open is JourneyMapScreen and (m.open as JourneyMapScreen).mode == "end" and Tribe.day() == 3, "hết đêm 3: màn cảm ơn, không sang ngày 4")
	var e := m.open as JourneyMapScreen; ok(not e.can_close and e.find_child("X", true, false) == null and (e.find_child("next_name", true, false) as Label).text == "Trảng Tê Giác", "màn hết: không đóng được, hé nơi kế")
	var b := e.find_child("go", true, false) as Button; b.pressed.emit(); ok(b.text.contains("xoá") and Progress.s.rua.day == 3, "bấm một lần chưa xoá"); m.open.queue_free(); m.open = null; get_tree().paused = false
	await moi(2); await _xong_man(); m._after_night(); await sec(1.0); ok(Tribe.day() == 3, "đêm 2: chưa dừng"); await _xong_man()
	Data.b4x["stop"] = 0; await moi(3); await _xong_man(); m._after_night(); await sec(1.0); ok(Tribe.day() == 4, "stop = 0: không chặn"); Data.b4x["stop"] = 3; await _xong_man()

# ---------------- năm cỡ máy ----------------
func _to48(root: Node, tag: String) -> void:  # nút của màn mới: cạnh ngắn ≥ 48 dp (132 px canvas)
	for b: Button in root.find_children("*", "Button", true, false):
		if not b.is_visible_in_tree() or b.disabled or b.modulate.a < 0.1 or String(b.name).begins_with("tab_"): continue  # thanh dưới giữ cỡ của bản 1.5 (126 px)
		var r := _rect(b)
		if minf(r.size.x, r.size.y) < 131.0: loi.get_or_add("vùng chạm [%s] %dx%d" % [_ten(b), r.size.x, r.size.y], tag)

func _man_moi(tag: String) -> void:
	giu = true; await moi(1); giu = false; await het_thoai(); var s := m.open as JourneyMapScreen; s.skip(); await sec(0.4); await _xem(s, tag + " bản đồ ngày 1"); _to48(s, tag + " bản đồ"); _trong(s, tag); await _xong_man()
	var h := m.hud as TurtleHud; Progress.s.wallet.wood = 98888; Progress.s.wallet.stone = 98888; Story.mark("nghe_rung")
	tw.story_step.emit({"id": "x", "type": "lure", "text": "Đứng yên ném lao thật mạnh vào tường nứt", "alt": "Hoặc đi vòng lối mòn phía nam"}, 0, 3); h.goal.age = 13.0; await sec(0.8); await _hud_xem(tag + " HUD ngày 1"); _chong(h, tag); _to48(h, tag + " HUD")
	Progress.s.level = 2; Progress.pending_levels = 1; m._try_level(); await sec(0.2); await _xem(m.open, tag + " thẻ nét"); _to48(m.open, tag + " thẻ nét"); Progress.pending_levels = 0; await _xong_man()
	for q: String in ["da_chay", "choang_lan", "pha_don"]: Traits.take(q)
	var t := TraitScreen.new(); t.level = 4; t.fresh_id = "giu_leu"; await shut(); m._show(t); await sec(0.3); await _xem(t, tag + " thay thẻ"); _to48(t, tag + " thay thẻ"); await _xong_man()
	for d in [1, 2, 3]:
		Progress.s.rua.day = d
		for q: Dictionary in Story.day().steps: Story.mark(String(q.get("mark", "x")))
		for win: bool in [true, false]:
			var nt := NightScreen.new(); nt.win = win; nt.day = d; nt.tw = tw; await shut(); m._show(nt); await sec(0.3); await _xem(nt, tag + " đêm %d %s" % [d, win]); _to48(nt, tag + " đêm"); await _xong_man()
		var mv := JourneyMapScreen.new(); mv.mode = "view"; await shut(); m._show(mv); await sec(0.3); await _xem(mv, tag + " bản đồ ngày %d" % d); _trong(mv, tag); await _xong_man()
	var e := JourneyMapScreen.new(); e.mode = "end"; m._show(e); await sec(0.3); await _xem(e, tag + " hết bản thử"); _to48(e, tag + " hết"); _trong(e, tag); m.open.queue_free(); m.open = null; get_tree().paused = false
	await moi(2, {"bench": 1}); await _xong_man(); Progress.unlock_weapons()
	for id: String in ["spear", "bench", "fence"]:
		var u := UnlockScreen.new(); u.id = id; await shut(); m._show(u); await sec(0.3); await _xem(u, tag + " nhận " + id); _to48(u, tag + " nhận " + id); _trong(u, tag + " " + id); await _xong_man()
	for q: String in ["da_chay", "choang_lan"]: Traits.take(q)
	m.show_screen("hero"); await sec(0.3); await _xem(m.open, tag + " Nhân vật có thẻ"); (m.open as KitScreen)._trait_tap(0); await sec(0.3); await _xem(m.open, tag + " đổi thẻ"); await _xong_man()

func _trong(s: Screen, tag: String) -> void:  # bảng trên và bảng dưới không đè nhau, không lòi khỏi vùng an toàn
	var vr := get_viewport().get_visible_rect()
	if s is JourneyMapScreen:
		var j := s as JourneyMapScreen; var a := _rect(j._head); var b := _rect(j._foot)
		if a.end.y + 300.0 > b.position.y: loi.get_or_add("bản đồ chỉ còn %d px cho đường đi" % (b.position.y - a.end.y), tag)
		if b.end.y > vr.size.y - sa.w + 1.0 or a.position.y < sa.y - 1.0: loi.get_or_add("bảng ngoài vùng an toàn", tag)
		var u := j._p(j.turtle_at())
		if j.mode != "end" and (u.y < a.end.y + 80.0 or u.y > b.position.y): loi.get_or_add("cự thú bị bảng che: %d trong %d..%d" % [u.y, a.end.y, b.position.y], tag)
	else:
		var r := _rect(s.body)
		if r.size.y > vr.size.y - sa.y - sa.w + 1.0: loi.get_or_add("cảnh nhận món cao quá màn %d" % r.size.y, tag)

func _chong(h: TurtleHud, tag: String) -> void:  # mảnh mới của HUD không đè nhau, không đè máu, đồng hồ, ô tiền
	var L: Array = [["máu", Rect2(h._hp.global_position, Vector2(600, 230))], ["đồng hồ", _rect(h._clock)], ["gỗ đá", Rect2(_rect(h._purse).position, Vector2(424, 68))], ["bánh răng", _rect(h.gear)], ["dải", _rect(h.strip)], ["việc", Rect2(_rect(h.goal).position, Vector2(520, 170))]]
	var vr := get_viewport().get_visible_rect()
	for i in L.size():
		var a: Rect2 = L[i][1]
		if a.position.x < -1.0 or a.end.x > vr.size.x + 1.0: loi.get_or_add("HUD %s lòi ngang %s" % [L[i][0], a], tag)
		for j in range(i + 1, L.size()):
			var g := a.intersection(L[j][1])
			if g.size.x > 8.0 and g.size.y > 8.0: loi.get_or_add("HUD %s đè %s %dx%d" % [L[i][0], L[j][0], g.size.x, g.size.y], tag)

func _co() -> void:
	for co: String in CO5:
		var c: Array = CO[co]; get_window().size = Vector2i(c[0], c[1]); await get_tree().process_frame; await get_tree().process_frame
		var k := get_viewport().get_visible_rect().size.x / float(c[0]); UiKit.thu_le = Vector4(0, c[2], 0, c[3]) * k; sa = UiKit.thu_le
		loi.clear(); await _man_moi(co)
		for x: String in loi: print("  HONG ", x, "  <", loi[x], ">")
		ok(loi.is_empty(), "%s: màn mới không tràn, không đè, vùng chạm đủ to (%d chỗ)" % [co, loi.size()])
	UiKit.thu_le = Vector4.ZERO

# ---------------- chụp ảnh ----------------
func _chup(ten: String, cho: float = 0.6) -> void:
	await sec(cho); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [shots, ten]); print("ANH ", ten)
func _anh() -> void:
	DirAccess.make_dir_recursive_absolute(shots)
	giu = true; await moi(1); giu = false; await het_thoai(); await _chup("01_ban_do_luot", 0.5); await _chup("02_ban_do_dang_di", 1.4); (m.open as JourneyMapScreen).skip(); await _chup("03_ban_do_ngay1"); await _xong_man(); var h := m.hud as TurtleHud
	Notice.q.clear(); tw.banner.emit("Ngày 1", ""); await _chup("04_hud_ngay1_banner", 0.4); await sec(1.0)
	Progress.s.wallet.wood = 6; tw.story_step.emit({"id": "x", "type": "gather", "target": "wood", "text": "Gom 10 gỗ"}, 0, 3); await _chup("05_hud_viec", 1.0)
	Notice.say("toast", "Còn thiếu 4 gỗ", "", "info"); await _chup("06_hud_bao", 0.5)
	Progress.s.level = 2; Progress.pending_levels = 1; m._try_level(); await _chup("07_the_net", 1.0); await _chup("07b_the_net_sau", 0.7); Progress.pending_levels = 0; await _xong_man()
	for q: String in ["da_chay", "dung_vung", "no_xac"]: Traits.take(q)
	var t := TraitScreen.new(); t.level = 4; t.fresh_id = "choang_lan"; m._show(t); await _chup("08_thay_the"); await _xong_man()
	for q: Dictionary in Story.day().steps: Story.mark(String(q.get("mark", "x")))
	var nt := NightScreen.new(); nt.win = true; nt.day = 1; nt.tw = tw; m._show(nt); await _chup("09_dem_thang"); await _xong_man()
	var ml := JourneyMapScreen.new(); Progress.s.rua.day = 3; ml.mode = "view"; m._show(ml); await _chup("10_ban_do_ngay3"); await _xong_man()
	var nl := NightScreen.new(); Progress.s.rua.day = 3; Story.mark("cau"); Story.mark("thay_bong"); Story.mark("nghe_keu"); nl.win = false; nl.day = 3; nl.tw = tw; m._show(nl); await _chup("11_dem_thua_3"); await _xong_man()
	var e := JourneyMapScreen.new(); e.mode = "end"; m._show(e); await _chup("12_het_ban_thu"); m.open.queue_free(); m.open = null; get_tree().paused = false
	giu = true; await moi(2, {"bench": 1}); giu = false; await het_thoai(); await _chup("13_nhan_lao", 1.8); await _xong_man()
	m.show_screen("hero"); Traits.take("da_chay"); Traits.take("pha_don"); (m.open as KitScreen).rebuild(); await _chup("14_nhan_vat", 1.0); await _xong_man()
	var uf := UnlockScreen.new(); Progress.s.rua.day = 3; uf.id = "fence"; m._show(uf); await _chup("15_nhan_rao", 1.0); await _xong_man()
	await moi(2); await _xong_man(); p.global_position = tw.plot_pos("bench") + Vector3(0, 0, 3.0); tw._snap_cam(); await _chup("16_o_dat_vi_sao", 1.6)
	await moi(2, {"bench": 1}); await _xong_man(); Progress.unlock_weapons(); await sec(0.8); await _xong_man(); Progress.s.wallet.wood = 14; Progress.s.wallet.stone = 9; Data.b4x.on["story"] = false; await down(); Data.b4x.on["story"] = true; await _xong_man(); tw.story_step.emit({"id": "w", "type": "break", "text": "Đứng yên ném lao thật mạnh vào tường nứt", "alt": "Hoặc đi vòng lối mòn phía nam"}, 0, 5); (m.hud as TurtleHud).goal.age = 13.0; await _chup("17_hud_san_ngay2", 2.0)
