extends "res://tests/test_b44_ui.gd"
## B4X giao diện: HUD mọc dần, ô việc không chữ, bong bóng, hàng đợi thông báo, bản đồ, thẻ nét, khoảnh khắc kể chuyện, tổng kết đêm, ít chữ, và 5 cỡ máy không tràn.
## Chạy: tools/ph_test.sh b4x_ui. Chụp ảnh (cần xvfb): … res://tests/test_b4x_ui.tscn -- anh <thư mục> (cỡ cửa sổ do --resolution)
const CO5 := ["360x640", "390x844", "412x915", "540x960", "768x1024"]
var shots := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b4x_ui.json"; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	var a := OS.get_cmdline_user_args()
	if a.size() > 1 and a[0] == "anh": shots = a[1]; await _anh(); get_tree().quit(); return
	await _cu(); await _hud(); await _bao(); await _bando(); await _net(); await _mon(); await _viec(); await _bong(); await _thoai(); await _dem(); await _it_chu(); await _co()
	print("B4X_UI: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

var _giu_chuyen: Dictionary = {}
func bo_chuyen(on: bool) -> void:  # on: gỡ chuyện ngày 4 tới 7 để thử "ngày không có chuyện thì y như cũ"; off: trả lại
	if on: _giu_chuyen = Data.story.days; Data.story.days = _giu_chuyen.duplicate(); for k: String in ["4", "5", "6", "7"]: Data.story.days.erase(k)
	else: Data.story.days = _giu_chuyen
func moi(day: int, b: Dictionary = {}, cal: bool = true) -> void:  # một làng ở ngày cho trước, lịch mới hoặc bản lưu cũ
	pre = {"cal": 2, "story": {"flags": {}}, "traits": {"own": [], "on": []}} if cal else {}
	await fresh(day, b)
	pre = {}; m._due = ""  # khoảnh khắc mở ngày tự chen vào giữa các ca: ca nào soi thì tự gọi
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

class Spy extends Teach:  # ghi lại thứ được bảo "vừa có"
	var got: Array = []
	func made(id: String) -> void: got.append(id)
func _spy() -> Spy:
	var s := Spy.new(); s.tw = tw; tw.add_child(s); m.teach = s; return s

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
	giu = true; await moi(1); giu = false; await het_thoai(); ok(not m.open is JourneyMapScreen, "ngày 1: không bản đồ nào tự mở"); await _xong_man(); await sec(0.6); var h := m.hud as TurtleHud
	ok(_tab_hien() == [] and not h._tools.visible, "ngày 1: không tab, không thanh đáy: %s" % [_tab_hien()])
	ok(h.gear.visible and not h._slots.visible == false and not HudGate.res(2) and not HudGate.res(0), "ngày 1: có bánh răng, chưa có gỗ đá Vỏ Sò")
	ok(not h._rails[0].visible and not h._rails[1].visible and not HudGate.slots(), "ngày 1: không cột nút, không ô vũ khí")
	ok(h._tap[0].is_visible_in_tree(), "ngày 1: vòng kỹ năng vẫn chạm được")
	ok((h._hp.get_child(0) as Button).visible == false, "ngày 1: chạm chân dung chưa mở hồ sơ")
	ok(not h.strip.visible and not h._clock.visible and (not h.goal.visible or String(h.goal.step.id).begins_with("h:")), "ở làng ngày 1: không dải chương, không đồng hồ, ô việc chỉ là việc trên lưng")
	Progress.s.wallet.wood = 3; await sec(0.3); ok(HudGate.res(2) and not HudGate.res(3), "nhặt gỗ lần đầu: ô gỗ mọc, ô đá chưa")
	bo_chuyen(true); Progress.s.rua.day = 4; h.goal.put({}, false); await sec(0.1)  # ba ngày đầu có việc trên lưng giành ô
	tw.story_step.emit({"id": "a", "type": "lure", "text": "Đứng trước tảng đá, đợi lợn húc rồi né", "alt": "Hoặc đi vòng"}, 0, 3); await sec(0.4)
	ok(not h.goal.visible, "đang ở làng: ô việc của đất săn không hiện"); tw.at = "hunt"; h._grow(0.0); tw.at = "back"
	ok(h.goal.visible and h.goal.step.id == "a" and h.goal.age < h.goal.ALT_AT, "có việc: ô việc hiện")
	h.goal.age = 13.0; h.goal.queue_redraw(); await sec(0.1); ok(h.goal.age >= h.goal.ALT_AT, "quá 12 giây")
	tw.story_step.emit({"id": "b", "type": "gather", "target": "wood", "text": "Gom 10 gỗ"}, 1, 3); ok(h.goal.tick > 0.0 and h.goal.old.id == "a", "đổi bước: bước cũ được tích")
	tw.story_step.emit({}, 2, 3); await sec(1.2); ok(not h.goal.visible, "hết việc thì ô biến mất"); bo_chuyen(false)
	danh(true); await sec(0.8); ok(h._tools.modulate.a < 0.5 and not h.strip.visible, "đang đánh: thanh dưới mờ, dải chương cất"); danh(false); await sec(0.5); Progress.s.rua.day = 1
	giu = true; await moi(2, {"bench": 1}); giu = false; await het_thoai(); await sec(0.8)
	ok(not m.open is UnlockScreen and HudGate.seen("lao"), "ngày 2 có lao: không mở màn che game, lao đã lên tay")
	Tribe.d().flags.erase("ui:lao"); var sp := _spy(); await sec(0.8); ok(sp.got.count("spear") == 1, "phần dạy được báo đúng một lần: vừa có lao %s" % [sp.got]); ok(HudGate.lite() and not HudGate.tab("village") and not HudGate.tab("journey"), "ngày 2 màn gọn: chưa có tab Làng, Bản đồ")
	await _xong_man(); await sec(0.5); ok("hero" in _tab_hien() and not "shop" in _tab_hien() and not "turtle" in _tab_hien(), "nhận lao: tab Nhân vật sáng, Cửa hàng Cự thú vẫn ẩn: %s" % [_tab_hien()])
	ok(HudGate.slots() and m.open == null, "có lao: ô vũ khí hiện; cảnh không lặp lại")
	m.show_screen("hero"); await sec(0.2); var nv := m.open.find_children("tab_shop", "Button", true, false); ok(nv.size() == 1 and not (nv[0] as Button).visible, "thanh tab trong màn cũng ẩn Cửa hàng"); ok(m.open.find_child("sum_gem", true, false) == null, "trong màn không có ô Ngọc"); await _xong_man()
	await _xong_man()
	await moi(2); await _xong_man(); Tribe.st("bench").lv = 1; await sec(1.0); ok(HudGate.spear(), "dựng bàn ngày 2: có lao ngay")
	await moi(4, {"bench": 1}); await _xong_man(); await sec(0.3); ok(HudGate.young() and not HudGate.res(0) and not "journey" in _tab_hien(), "ngày 4 có chuyện: màn vẫn gọn, không bản đồ: %s" % [_tab_hien()])
	bo_chuyen(true); await moi(4, {"bench": 1}); await _xong_man(); await sec(0.3); ok(_tab_hien().size() == 5 and HudGate.res(0) and not (m.hud as TurtleHud).gear.visible, "sau ba ngày: đủ tab, đủ ô"); m.show_screen("journey"); await sec(0.1); ok(m.open is JourneyMapScreen and (m.open as JourneyMapScreen).mode == "view", "ngày 4 bấm tab Bản đồ: bản đồ hành trình"); await _xong_man(); bo_chuyen(false)

func _bao() -> void:
	await moi(1); await _xong_man(); var v := (m.hud as TurtleHud).note  # ngày 1 thẻ chỉ mở sau khi dựng chòi, phần thẻ thử ở ngày 2; Notice.q.clear(); v.now = {}
	ok(v != null and Notice.view == v, "lịch mới: có hàng đợi")
	tw.banner.emit("Ngày 1", "Sáng: xây làng, rồi xuống đất"); await sec(0.1); ok(v.now.title == "Bìa Rừng" and v.now.text == "Ngày 1", "banner ngày đổi thành tên nơi: %s / %s" % [v.now.get("title"), v.now.get("text")])
	await sec(1.3); ok(v.now.is_empty(), "banner tự mờ sau 1,2 giây")
	danh(true); Notice.say("toast", "tin thường", "", "info", 1); Notice.say("loot", "Đồ mới", "mô tả", "bag", 1); Notice.say("toast", "Sắp hoàng hôn!", "", "warn", 2); await sec(0.2)
	ok(v.now.title == "Sắp hoàng hôn!", "đang đánh chỉ tin khẩn lọt qua"); await sec(2.4); ok(v.now.is_empty() and Notice.q.size() == 2, "tin thường nằm đợi, không mất (%d)" % Notice.q.size())
	danh(false); await sec(0.2); ok(v.now.title == "tin thường" and Notice.q.size() == 1, "hết đánh thì hiện lần lượt, mỗi lúc một khối")
	danh(true); await sec(0.1); ok(v.now.is_empty() and Notice.q.size() == 2 and Notice.q[0].title == "tin thường", "trận nổ ra giữa chừng: cất lại đầu hàng"); danh(false); await sec(0.1)
	m.show_screen("settings"); var t0 := v.t; await sec(2.6); ok(v.t == t0 and not v.visible and v.now.title == "tin thường", "màn khác che: đứng yên"); await _xong_man()
	Notice.say("toast", "tin thường", "", "info", 1); ok(Notice.q.filter(func(q: Dictionary) -> bool: return q.title == "tin thường").size() == 0, "tin trùng không xếp hai lần")
	Progress.loot.emit("paw", "Quái con tha đồ về", "+5 gỗ", Color.WHITE); ok(Notice.q.any(func(q: Dictionary) -> bool: return q.kind == "pic" and q.title == "paw|wood +5"), "đồ nhận được vào chung hàng, chỉ hình và số")
	Progress.s.rua.day = 2; Progress.pending_levels = 1; Progress.s.level = 2; danh(true); m._try_level(); ok(m.open == null, "lên cấp lúc đang đánh: chưa mở thẻ"); danh(false); await sec(0.6); ok(m.open is TraitScreen, "hết đánh thì thẻ mở")
	Progress.pending_levels = 0; await _xong_man()

func _bando() -> void:
	giu = true; await moi(1); giu = false; await het_thoai(); ok(not m.open is JourneyMapScreen, "ngày 1 bản mới: không màn Bản đồ")
	await _xong_man(); Data.b4x.on["hud"] = false  # bản đồ đầy đủ (sau ba ngày đầu) vẫn phải chạy đúng
	var s := JourneyMapScreen.new(); s.mode = "first"; m._show(s); await sec(0.1); ok(s.walking, "bản đồ mở đầu đang đi"); await sec(1.0); ok(s.walking and s.turtle_at().distance_to(s.spot(0)) > 100.0, "cự thú còn trên đường")
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; s._gui_input(e); ok(not s.walking and s.turtle_at().distance_to(s.spot(0)) < 1.0, "chạm là bỏ qua, cự thú đứng ở nơi hôm nay")
	for k: String in ["title", "goal", "need", "next_name", "next_wait", "next_seek"]: ok(s.find_child(k, true, false) != null, "bản đồ có " + k)
	ok((s.find_child("next_name", true, false) as Label).text == String(Journey.stop(1).name), "sáng ra bảng dưới báo nơi hôm nay, chữ đọc từ Journey")
	ok(s._at_len.size() == Journey.stops().size() and range(1, s._at_len.size()).all(func(i: int) -> bool: return s.spot(i).y < s.spot(i - 1).y + 60.0 and s.spot(i).distance_to(s.spot(i - 1)) > 150.0), "bảy nơi cách nhau, đi dần lên trên")
	await sec(0.2); await _xong_man()
	await moi(1); await _xong_man(); Progress.s.rua.day = 2; var mv := JourneyMapScreen.new(); mv.mode = "move"; m._show(mv); await sec(0.1); ok(mv.turtle_at().distance_to(mv.spot(0)) < 120.0, "sau đêm: đi từ nơi cũ"); await sec(1.6); ok(not mv.walking and mv.turtle_at().distance_to(mv.spot(1)) < 1.0, "tới nơi mới"); await _xong_man()
	Data.b4x.on["hud"] = true
	ok(Late.SCREENS.has("b4x/journey_map_screen") and Late.SCREENS.has("b4x/trait_screen") and Late.SCREENS.has("b4x/unlock_screen"), "màn mới khai trong Late")

func _net() -> void:
	await moi(2, {"bench": 1}); await _xong_man(); await sec(2.4); Progress.s.level = 2; Progress.pending_levels = 1; m._try_level(); ok(m.open is TraitScreen, "cấp 2: thẻ nét")
	var s := m.open as TraitScreen; ok(s.body.get_children().filter(func(c: Node) -> bool: return c.name.begins_with("trait_")).size() == 3 and s.find_child("trait_da_chay", true, false) != null, "ba thẻ, thẻ đầu trong danh sách")
	var st := s.body.find_children("stage", "", true, false); ok(st.size() == 3 and st.all(func(x: Node) -> bool: return x is TraitScreen.TraitStage and x.hero != null), "mỗi thẻ một cảnh dựng từ model thật")
	var a0: int = st[0].renders; var x0: float = st[0].hero.position.x; await sec(0.6); var dn: int = st[0].renders - a0
	ok(dn >= 6 and dn <= 14 and st[0].hero.position.x != x0, "cảnh đang diễn, vẽ thưa (%d hình trong 0,6 giây) dù game tạm dừng" % dn)
	ok(st.all(func(x: Node) -> bool: return x.vp.size.x <= 600 and x.vp.size.y <= 300), "khung vẽ nhỏ")
	for id: String in Traits.order():  # đủ tám cảnh chạy hết một vòng không lỗi
		var one := TraitScreen.TraitStage.new(id); one.size = Vector2(400, 262); m.open.add_child(one); await get_tree().process_frame
		for i in 27: one._beat(i * 0.1); one.over.queue_redraw()
		ok(not one.foes.is_empty() or id == "vet_do", "cảnh thẻ %s dựng được" % id); one.queue_free()
	(s.find_child("trait_da_chay", true, false) as Button).pressed.emit(); await get_tree().process_frame; ok(not is_instance_valid(st[0]) or st[0].is_queued_for_deletion() or not st[0].is_inside_tree(), "chọn xong thì cảnh đóng theo màn"); ok(Progress.pending_levels == 0 and Traits.on("da_chay") and m.open == null, "chạm là học, trừ một lượt")
	ok(TraitScreen.turn(3), "ba ngày đầu: cấp lẻ cũng ra thẻ nét"); Progress.s.rua.day = 4; Progress.s.level = 3; Progress.pending_levels = 1; m._try_level(); ok(m.open is LevelUpScreen and TraitScreen.turn(4), "từ ngày 4: cấp lẻ là thẻ số, cấp chẵn là thẻ nét"); Progress.pending_levels = 0; await _xong_man(); Progress.s.rua.day = 2
	Traits.take("dung_vung"); Traits.take("no_xac"); Progress.s.level = 4; Progress.pending_levels = 1; m._try_level(); s = m.open as TraitScreen; var id: String = Traits.choices()[0]; s.pick(id); await get_tree().process_frame
	ok(m.open == s and s.fresh_id == id and not Traits.on(id) and s.find_child("keep", true, false) != null and Progress.pending_levels == 0, "đủ ba thẻ: hỏi bỏ thẻ nào")
	(s.find_child("swap_dung_vung", true, false) as Button).pressed.emit(); await get_tree().process_frame; ok(Traits.on(id) and not Traits.on("dung_vung") and Traits.own("dung_vung") and Traits.st().on.size() == 3 and m.open == null, "thay đúng thẻ chọn bỏ")
	for q: String in Traits.order(): Traits.take(q)
	ok(not TraitScreen.turn(6), "học hết thẻ nét: chỉ còn thẻ số")
	m.show_screen("hero"); await sec(0.2); var k := m.open as KitScreen; ok(k.can_trait and k.find_child("trait_slot_0", true, false) != null, "màn Nhân vật có ba ô thẻ")
	(k.find_child("trait_slot_1", true, false) as Button).pressed.emit(); await sec(0.2); var p := k._pop.find_children("put_*", "Button", true, false); ok(p.size() >= 2, "chạm ô: chọn thẻ khác (%d)" % p.size())
	var moi_id: String = String(p[0].name).trim_prefix("put_"); (p[0] as Button).pressed.emit(); await sec(0.2); ok(Traits.on(moi_id) and Traits.st().on[1] == moi_id, "đổi thẻ ở làng ban ngày"); await _xong_man()
	danh(true); m.show_screen("hero"); await sec(0.2); k = m.open as KitScreen; k._trait_tap(0); await sec(0.2); ok(not k.can_trait and k._pop.find_children("put_*", "Button", true, false).is_empty(), "ban đêm không đổi được"); await _xong_man()

func _mon() -> void:  # món mới, công trình mới: không còn màn che game, phần dạy diễn tại chỗ
	await moi(3, {"bench": 1}); await _xong_man(); await sec(0.3); HudGate.see("lao"); var sp := _spy(); Tribe.st("fence").lv = 1; await sec(1.0)
	ok(sp.got == ["fence"] and m.open == null, "công trình mới: báo phần dạy, không mở màn %s" % [sp.got]); await sec(0.8); ok(sp.got.size() == 1, "mỗi công trình một lần")
	await moi(2); await _xong_man(); p.global_position = tw.plot_pos("bench") + Vector3(0, 0, 3.0); tw._snap_cam(); Progress.s.wallet.wood = 0; Progress.s.wallet.stone = 0; await sec(0.8)
	var h := m.hud as TurtleHud; h.why_box = Rect2(); h._names.queue_redraw(); await sec(0.2); ok(h.why_box.size.x > 100.0, "ô đất bàn chế tạo có hàng hình")
	var top := tw.cam.unproject_position(tw.plot_pos("bench") + Vector3.UP * 2.0) * (h._names.size / get_viewport().get_visible_rect().size); ok(h.why_box.end.y <= top.y, "hàng hình treo trên đầu bóng công trình, không che ô xây %d / %d" % [h.why_box.end.y, top.y])
	var l := TurtleHud.why_icons("bench"); ok(not l.is_empty() and l.all(func(q: Array) -> bool: return String(q[1]).is_valid_int() and int(q[1]) == int(Tribe.left("bench").values()[l.find(q)])), "thiếu đồ: hình từng món kèm đúng số thiếu %s" % [l])
	Progress.s.wallet.wood = 999; Progress.s.wallet.stone = 999; ok(TurtleHud.why_icons("bench") == [["hammer", ""], ["wp_spear_1", ""]], "đủ đồ: búa và cây lao")

# ---------------- ô việc, bong bóng, khoảnh khắc ----------------
func _viec() -> void:
	await moi(1); await _xong_man(); var h := m.hud as TurtleHud; var g := h.goal; tw.process_mode = Node.PROCESS_MODE_DISABLED; tw.at = "hunt"  # đứng yên thế giới: chỉ soi ô việc
	g.put({"id": "cuu", "type": "rescue", "text": "Dân làng bị vây", "pic": ["mt_lizard", "target"]}); await sec(0.4)
	ok(StoryHud.Goal.icons_of(g.step) == ["mt_lizard", "target"] and g.num == "", "ô việc đọc hình của bước, không phải gom thì không có số")
	var w := g.plate().size; ok(w.x > 150.0 and w.x < 700.0 and w.y < 150.0 and absf(g.plate().get_center().x - g.size.x * 0.5) < 1.0, "ô việc gọn, nằm giữa %s" % w)
	g.put({"id": "go", "type": "gather", "target": "wood", "n": 10, "text": "Gom 10 gỗ", "pic": ["wood"]}); ok(g.tick > 0.0 and g.old.id == "cuu" and g.num == "0/10", "xong bước thì tích; bước gom có số %s" % g.num)
	await sec(1.0); ok(g.tick <= 0.0 and g.plate().size.x > 0.0, "tích xong thì tới ô mới")
	var wall := {"id": "tuong", "type": "break", "pic": ["wp_spear_1", "hit"], "pic_tay": ["mt_boar", "hit"], "alt": "đi vòng"}
	ok(StoryHud.Goal.icons_of(wall) == (["wp_spear_1", "hit"] if HudGate.spear() else ["mt_boar", "hit"]), "chưa có lao thì không vẽ lao")
	g.put(wall); ok(not g.alt_on(), "mới vào chưa mách đường vòng"); g.age = 13.0; g.tick = 0.0; ok(g.alt_on(), "quá 12 giây: mách đường vòng bằng hình"); tw.at = "back"; tw.process_mode = Node.PROCESS_MODE_INHERIT

func _bong() -> void:
	await moi(1); await _xong_man(); await sec(2.8); var b := m.bub as Bubble; b.clear(); Notice.q.clear(); (m.hud as TurtleHud).note.now = {}
	ok(b.mouse_filter == Control.MOUSE_FILTER_IGNORE, "bong bóng không chặn chạm")
	b.put(Story.pic("am")); await sec(0.5)  # người nói là chính hero
	var hero := b.avoid()[0]; ok(b.box.size.x > 100.0 and b.box.intersection(hero).get_area() <= 1.0, "bong bóng không che hero: %s / %s" % [b.box, hero])
	ok(not b.off and b.tip.distance_to(hero.get_center()) < 340.0 and b.tip.distance_to(hero.get_center()) < b.box.get_center().distance_to(hero.get_center()), "đuôi trỏ về người nói")
	ok(Rect2(Vector2.ZERO, b.size).encloses(b.box), "bong bóng nằm trong màn")
	var far := Node3D.new(); tw.add_child(far); far.global_position = p.global_position + Vector3(40, 0, 0); far.add_to_group("noi:xa"); b.clear(); b.put({"who": "xa", "pics": ["warn"]}); await sec(0.5)
	ok(b.off and Rect2(Vector2.ZERO, b.size).encloses(b.box) and b.box.get_center().x > b.size.x * 0.6 and b.tip.x > b.box.end.x - 1.0, "người nói ngoài khung: nép mép phải, mũi chỉ ra phía đó %s %s" % [b.box, b.tip])
	ok(b.tip.distance_to(b.tip.clamp(b.box.position, b.box.end)) <= 50.0, "đuôi ngắn, không kéo thành cái gai dài")
	await sec(Bubble.SEC); ok(b.q.is_empty(), "bong bóng tự tắt")

func _cham_vao(s: Control) -> void:
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; s._gui_input(e)
func _thoai() -> void:
	await moi(1); await _xong_man(); await sec(0.3); var done := [0]
	m._say([["turtle", "Ta lạnh quá…"]], func() -> void: done[0] += 1); await get_tree().process_frame; var s := m.open as TurtleTalk
	ok(s != null and s.light and s.find_child("who", true, false) != null and s.find_child("hint", true, false) != null and s.find_children("*", "Button", true, false).is_empty(), "ngày chuyện: hình lớn, dấu gợi chạm, không nút")
	ok((m.bub as Bubble).is_in_group("nhan_nha") and get_tree().get_first_node_in_group("thoai") == s, "đang kể chuyện thì bong bóng được bảo vẽ lại để tự ẩn")
	s._age = 0.05; _cham_vao(s); ok(m.open == s, "chạm dính ngay lúc mở không đóng mất")
	s._age = 0.2; _cham_vao(s); await get_tree().process_frame; ok(m.open == null and done[0] == 1 and not get_tree().paused, "chạm đâu cũng đóng ngay, game chạy tiếp")
	m._say([], Callable()); await sec(0.2); ok(m.open == null and not get_tree().paused, "lời rỗng không giữ game đứng")
	bo_chuyen(true); Progress.s.rua.day = 5; m._say([["turtle", "một"], ["chief", "hai"]], Callable()); await get_tree().process_frame; s = m.open as TurtleTalk; ok(not s.light, "ngày sau giữ hộp thoại cũ"); s.close(); await _xong_man(); bo_chuyen(false)

func _dem() -> void:
	await moi(1); await _xong_man(); for q: String in ["cuu_dan", "manh_am", "nghe_rung"]: Story.mark(q)
	ok(NightScreen.deeds() == ["cuu_dan", "manh_am"], "đêm 1: việc đã làm là cứu người và đá ấm %s" % [NightScreen.deeds()])
	for q: Array in [[1.0, true, 0], [0.6, true, 1], [0.2, true, 2], [0.0, false, 3]]:
		tw.tent.health.hp = roundi(tw.tent.health.max_hp * float(q[0])); var nk := NightScreen.new(); nk.win = q[1]; nk.tw = tw; m._show(nk); await get_tree().process_frame
		ok(int(nk.body.find_child("tent", true, false).get_child(0).get_meta("cracks")) == int(q[2]), "lều còn %.1f: %d vết nứt" % [q[0], q[2]]); await _xong_man()
	Data.b4x["stop"] = 3
	await moi(2, {"bench": 1}); await _xong_man(); m._night(true, false); await sec(1.4)
	ok(Tribe.day() == 3 and not m.open is NightScreen and not m.open is JourneyMapScreen, "thắng đêm 2: cảnh sáng xong vào thẳng ngày 3, không bảng, không bản đồ (%d)" % Tribe.day()); await _xong_man()
	await moi(2, {"bench": 1}); await _xong_man(); m._night(false, false); await sec(0.2); var s := m.open as NightScreen
	ok(s != null and s.find_child("tent", true, false) != null and s.find_child("ad", true, false) == null, "thua đêm 2: có bảng tổng kết, không quảng cáo")
	(s.find_child("next", true, false) as Button).pressed.emit(); await sec(1.2); ok(Tribe.day() == 3, "thua vẫn sang ngày 3 (%d)" % Tribe.day()); await _xong_man()
	await moi(3, {"bench": 1}); await _xong_man(); m._night(true, false); await sec(0.3); ok(m.open is StoryEnd and not m.open.can_close and Tribe.day() == 3, "hết đêm 3: màn cảm ơn, không sang ngày 4")
	ok((m.open.find_child("more", true, false) as Button).text.contains("ngày 4"), "nút xem tiếp ghi đúng ngày kế"); m.open.queue_free(); m.open = null; get_tree().paused = false
	await moi(2); await _xong_man(); m._after_night(); await sec(1.0); ok(Tribe.day() == 3, "đêm 2: chưa dừng"); await _xong_man()
	Data.b4x["stop"] = 0; await moi(3); await _xong_man(); m._after_night(); await sec(1.0); ok(Tribe.day() == 4, "stop = 0: không chặn"); Data.b4x["stop"] = 3; await _xong_man()

# ---------------- ít chữ ----------------
func _chu(root: Node) -> Array:  # chữ (có chữ cái) đang hiện trong các nhãn và nút; thanh tab là nhãn nút nên không tính
	var out: Array = []
	for c: Node in root.find_children("*", "Control", true, false):
		if not (c is Label or c is Button) or not _hien(c as Control): continue
		var t := String((c as Label).text if c is Label else (c as Button).text)
		var up: Node = c
		while up and not String(up.name).begins_with("tab_"): up = up.get_parent()
		if up == null and RegEx.create_from_string("\\p{L}{2,}").search(t): out.append(t)
	return out
static func _co_chu(t: String) -> bool: return RegEx.create_from_string("\\p{L}{2,}").search(t) != null

func _it_chu() -> void:
	ok(TurtleHud.pictures("Còn thiếu 4 gỗ, 2 đá", "info") == "wood 4|stone 2", "báo thiếu đồ thành hình và số: %s" % TurtleHud.pictures("Còn thiếu 4 gỗ, 2 đá", "info"))
	ok(TurtleHud.pictures("+12 gỗ", "paw") == "paw|wood +12" and TurtleHud.pictures("Ba quái con theo về làng", "paw") == "paw", "tin có icon giữ icon")
	ok(TurtleHud.pictures("Chỗ này chưa đổi được", "info") == "", "câu không có gì để vẽ thì bỏ")
	for d in [1, 2, 3]:
		await moi(d); await _xong_man(); await sec(0.3); var h := m.hud as TurtleHud; Notice.q.clear(); h.note.now = {}
		h.toast("Cất vào kho 6 món. Lưu khi sang sáng", "crate"); h.toast("Đang nói một câu dài không cần thiết", "info"); tw.banner.emit("Hoàng hôn!", "Về làng ngay"); tw.banner.emit("Đêm %d" % d, "Giữ lều")
		Progress.loot.emit("paw", "Quái con tha đồ về", "+5 gỗ", Color.WHITE); h._lost_items(3, "Hết giờ")
		var l: Array = Notice.q.duplicate(); if not h.note.now.is_empty(): l.append(h.note.now)
		ok(l.size() == 4 and l.all(func(q: Dictionary) -> bool: return q.kind == "pic" and q.text == "" and Array(String(q.title).split("|")).all(func(x: String) -> bool: return ResourceLoader.exists("res://assets/ui/icons2/%s.png" % x.get_slice(" ", 0)) and not (x.contains(" ") and _co_chu(x.get_slice(" ", 1))))), "ngày %d: thông báo chỉ còn hình và số %s" % [d, l.map(func(q: Dictionary) -> String: return q.title)])
		var chu := _chu(h); ok(chu.is_empty(), "ngày %d đang chơi: HUD không có câu chữ nào %s" % [d, chu])
	NoRead.force("khongchu", true)
	for d in [1, 2, 3]:
		await moi(d); await _xong_man(); await sec(0.3); var h := m.hud as TurtleHud; Notice.q.clear(); h.note.now = {}
		tw.banner.emit("Ngày %d" % d, "Sáng: xây làng"); await sec(0.1); ok(h.note.now.kind == "pic" and h.note.now.title == "map %d" % d, "không chữ: đầu ngày chỉ có cuộn bản đồ và số")
		var chu := _chu(h); ok(chu.is_empty(), "không chữ, ngày %d: HUD %s" % [d, chu])
		for q: Dictionary in Story.day().steps: Story.mark(String(q.get("mark", "x")))
		var nt := NightScreen.new(); nt.win = true; nt.day = d; nt.tw = tw; m._show(nt); await get_tree().process_frame; chu = _chu(nt); ok(chu == ["Đi tiếp"], "không chữ: tổng kết đêm %d chỉ còn nút %s" % [d, chu]); await _xong_man()
		for k: String in (Story.day().moment as Dictionary).keys():
			m._say(Story.moment(k), Callable()); await get_tree().process_frame; chu = _chu(m.open); ok(chu.is_empty() and m.open.find_child("who", true, false) != null, "không chữ: khoảnh khắc ngày %d chỉ có hình %s" % [d, chu]); await _xong_man()
	await moi(2, {"bench": 1}); await _xong_man(); await sec(2.4); Progress.s.level = 2; Progress.pending_levels = 1; m._try_level(); await sec(0.2); var chu := _chu(m.open.body); ok(chu.is_empty(), "không chữ: ba thẻ không còn chữ %s" % [chu]); Progress.pending_levels = 0; await _xong_man()
	NoRead.force("khongchu", false)

# ---------------- năm cỡ máy ----------------
func _to48(root: Node, tag: String) -> void:  # nút của màn mới: cạnh ngắn ≥ 48 dp (132 px canvas)
	for b: Button in root.find_children("*", "Button", true, false):
		if not b.is_visible_in_tree() or b.disabled or b.modulate.a < 0.1 or String(b.name).begins_with("tab_"): continue  # thanh dưới giữ cỡ của bản 1.5 (126 px)
		var r := _rect(b)
		if minf(r.size.x, r.size.y) < 131.0: loi.get_or_add("vùng chạm [%s] %dx%d" % [_ten(b), r.size.x, r.size.y], tag)

func _man_moi(tag: String) -> void:
	await moi(4, {"bench": 1}); await _xong_man(); Data.b4x.on["hud"] = false; var s := JourneyMapScreen.new(); s.mode = "view"; m._show(s); await sec(0.4); await _xem(s, tag + " bản đồ sáng"); _to48(s, tag + " bản đồ"); _trong(s, tag); await _xong_man(); Data.b4x.on["hud"] = true  # chương 1 không có màn bản đồ, tắt tầng che để vẫn soát chữ
	await moi(2, {"bench": 1}); await _xong_man(); await sec(2.4)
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
		Data.b4x.on["hud"] = false  # ba ngày đầu màn gọn không có bản đồ; vẫn soi bố cục của nó
		if d > 1: var mv := JourneyMapScreen.new(); mv.mode = "view"; await shut(); m._show(mv); await sec(0.3); await _xem(mv, tag + " bản đồ ngày %d" % d); _trong(mv, tag); await _xong_man()  # ngày 1 không có bản đồ
		Data.b4x.on["hud"] = true
	var e := JourneyMapScreen.new(); e.mode = "end"; m._show(e); await sec(0.3); await _xem(e, tag + " hết bản thử"); _to48(e, tag + " hết"); _trong(e, tag); m.open.queue_free(); m.open = null; get_tree().paused = false
	for d in [1, 2, 3]:  # khoảnh khắc kể chuyện và bong bóng của từng ngày
		await moi(d); await _xong_man(); await sec(0.3)
		for k: String in (Story.day().moment as Dictionary).keys():
			m._say(Story.moment(k), Callable()); await sec(0.3); await _xem(m.open, tag + " chuyện %d %s" % [d, k])
			for c: Control in [m.open.find_child("who", true, false), m.open.find_child("say", true, false), m.open.find_child("hint", true, false)]:
				var r := _rect(c); if r.position.y < sa.y - 1.0 or r.end.y > get_viewport().get_visible_rect().size.y - sa.w + 1.0: loi.get_or_add("chuyện ngày %d: %s ngoài màn %s" % [d, c.name, r], tag)
			await _xong_man()
		var b := m.bub as Bubble
		for k: String in (Story.day().pics as Dictionary).keys():
			b.clear(); b.put(Story.pic(k)); await sec(0.3)
			if not Rect2(Vector2.ZERO, b.size).encloses(b.box): loi.get_or_add("bong bóng %s ngày %d lòi khỏi màn %s" % [k, d, b.box], tag)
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
	var L: Array = [["máu", Rect2(h._hp.global_position, Vector2(600, 230))], ["đồng hồ", _rect(h._clock)], ["gỗ đá", Rect2(_rect(h._purse).position, Vector2(424, 68))], ["bánh răng", _rect(h.gear)], ["dải", _rect(h.strip)], ["việc", Rect2(h.goal.global_position + h.goal.plate().position, h.goal.plate().size)]]
	L = L.filter(func(q: Array) -> bool: return not (q[0] == "dải" and not h.strip.visible or q[0] == "đồng hồ" and not h._clock.visible))  # màn gọn: dải và đồng hồ tắt thì không đè được ai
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
	giu = true; await moi(2); giu = false; await het_thoai(); var md := JourneyMapScreen.new(); md.mode = "move"; m._show(md); await _chup("01_ban_do_luot", 0.5); await _chup("02_ban_do_dang_di", 1.4); (m.open as JourneyMapScreen).skip(); await _chup("03_ban_do_ngay1"); await _xong_man(); var h := m.hud as TurtleHud
	Notice.q.clear(); tw.banner.emit("Ngày 1", ""); await _chup("04_hud_ngay1_banner", 0.4); await sec(1.0)
	Progress.s.wallet.wood = 6; tw.story_step.emit({"id": "x", "type": "gather", "target": "wood", "text": "Gom 10 gỗ"}, 0, 3); await _chup("05_hud_viec", 1.0)
	h.toast("Còn thiếu 4 gỗ", "info"); await _chup("06_hud_bao", 0.5)
	Progress.s.level = 2; Progress.pending_levels = 1; m._try_level(); await _chup("07_the_net", 1.0); await _chup("07b_the_net_sau", 0.7); Progress.pending_levels = 0; await _xong_man()
	for q: String in ["da_chay", "dung_vung", "no_xac"]: Traits.take(q)
	var t := TraitScreen.new(); t.level = 4; t.fresh_id = "choang_lan"; m._show(t); await _chup("08_thay_the"); await _xong_man()
	Progress.s.level = 4; Progress.pending_levels = 1; m._try_level(); await _chup("08b_canh_the_4_6", 1.2); await _chup("08c_canh_the_4_6_sau", 0.5); Progress.pending_levels = 0; await _xong_man()
	for q: String in ["choang_lan", "ne_sat", "vet_do"]: Traits.take(q)
	Progress.s.weapons["spear"] = 1; Progress.s.level = 5; Progress.pending_levels = 1; m._try_level(); await _chup("08d_canh_the_7_8", 1.1); await _chup("08e_canh_the_7_8_sau", 0.5); Progress.pending_levels = 0; await _xong_man()
	for q: Dictionary in Story.day().steps: Story.mark(String(q.get("mark", "x")))
	var nt := NightScreen.new(); nt.win = true; nt.day = 1; nt.tw = tw; m._show(nt); await _chup("09_dem_thang"); await _xong_man()
	var ml := JourneyMapScreen.new(); Progress.s.rua.day = 3; ml.mode = "view"; m._show(ml); await _chup("10_ban_do_ngay3"); await _xong_man()
	var nl := NightScreen.new(); Progress.s.rua.day = 3; Story.mark("cau"); Story.mark("thay_bong"); Story.mark("nghe_keu"); nl.win = false; nl.day = 3; nl.tw = tw; m._show(nl); await _chup("11_dem_thua_3"); await _xong_man()
	var e := JourneyMapScreen.new(); e.mode = "end"; m._show(e); await _chup("12_het_ban_thu"); m.open.queue_free(); m.open = null; get_tree().paused = false
	await moi(1); await _xong_man(); await sec(0.3); m._say(Story.moment("open"), Callable()); await _chup("13_chuyen_ngay1", 0.5); await _xong_man()
	var hh := m.hud as TurtleHud; Notice.q.clear(); hh.note.now = {}; tw.process_mode = Node.PROCESS_MODE_DISABLED; tw.at = "hunt"; hh.goal.put({"id": "c", "type": "rescue", "pic": ["mt_lizard", "target"], "text": "x"}); (m.bub as Bubble).put(Story.pic("am")); await _chup("13b_bong_bong_va_viec", 0.8)
	hh.goal.put({"id": "g", "type": "gather", "target": "wood", "n": 10, "pic": ["wood"], "text": "x"}); await _chup("13c_viec_vua_xong", 0.15); hh.toast("Cất vào kho 6 món", "crate"); await _chup("13d_gom_va_bao", 1.0)
	var far := Node3D.new(); tw.add_child(far); far.global_position = p.global_position + Vector3(30, 0, 0); far.add_to_group("noi:xa"); (m.bub as Bubble).clear(); (m.bub as Bubble).put({"who": "xa", "pics": ["warn", "heart"]}); await _chup("13e_bong_ngoai_khung", 0.6); tw.at = "back"; tw.process_mode = Node.PROCESS_MODE_INHERIT
	m.show_screen("hero"); Traits.take("da_chay"); Traits.take("pha_don"); (m.open as KitScreen).rebuild(); await _chup("14_nhan_vat", 1.0); await _xong_man()
	await moi(2); await _xong_man(); p.global_position = tw.plot_pos("bench") + Vector3(0, 0, 3.0); tw._snap_cam(); await _chup("16_o_dat_vi_sao", 1.6)
	await moi(2, {"bench": 1}); await _xong_man(); Progress.unlock_weapons(); await sec(0.8); await _xong_man(); Progress.s.wallet.wood = 14; Progress.s.wallet.stone = 9; Data.b4x.on["story"] = false; await down(); Data.b4x.on["story"] = true; await _xong_man(); tw.story_step.emit({"id": "w", "type": "break", "pic": ["wp_spear_1", "hit"], "text": "Đứng yên ném lao thật mạnh vào tường nứt", "alt": "Hoặc đi vòng lối mòn phía nam"}, 0, 5); (m.hud as TurtleHud).goal.age = 13.0; await _chup("17_hud_san_ngay2", 2.0)
