extends "res://tests/test_rua.gd"
## B4X dẫn đường ngày 1: một mũi tên, vệt sáng trên đất, bàn tay kéo, ô việc, HUD ngày 1, nhịp chuyển buổi.
## Chạy: tools/ph_test.sh b4x_ui_dan. Chụp ảnh (cần xvfb): … res://tests/test_b4x_ui_dan.tscn -- anh <thư mục>
var shots := ""
const WORDS := {"bui_1": "Bụi rung!", "cuu": "Cứu bạn!", "lon": "Hạ lợn!", "am": "Lấy lửa!", "go": "Chặt gỗ"}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b4x_ui_dan.json"; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	var a := OS.get_cmdline_user_args()
	NoRead.force("khongchu", false)
	if a.size() > 1 and a[0] == "anh": shots = a[1]; await _anh(); get_tree().quit(); return
	await _mui_ten(); await _day_keo(); await _o_viec(); await _ngay_mot(); await _chuyen_buoi()
	print("B4X_UI_DAN: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func moi(day: int, b: Dictionary = {}) -> void:
	pre = {"cal": 2, "story": {"flags": {}}, "traits": {"own": [], "on": []}}
	await fresh(day, b, ["tip:story_open"]); pre = {}; m._due = ""
func xuong() -> void:  # xuống đất, giữ nguyên quái
	tw.leave(); await sec(0.9); await shut(); m._due = ""
	for s: Dictionary in tw.story.steps: s["word"] = WORDS.get(s.id, "")
func buoc(id: String) -> void:  # nhảy thẳng tới bước
	tw.story.idx = tw.story.steps.map(func(s: Dictionary) -> String: return s.id).find(id); tw.story._started = -1
func toi(q: Vector3) -> void:
	p.global_position = Vector3(q.x, 0, q.z); tw._snap_cam()
func hud() -> TurtleHud: return m.hud as TurtleHud
func gd() -> TurtleGuide: return tw.guide as TurtleGuide
func mot_mui() -> bool: return int(gd()._arrow.visible) + int(gd()._home.visible) <= 1

func dat(q: Vector3) -> void:  # đặt đích cố định: một bước "đi tới" ở chỗ q
	tw.story.steps[tw.story.idx] = {"id": "thu", "type": "reach", "at": [q.x, q.z], "r": 0.3, "word": "Tới đó"}; tw.story._started = -1
func trang() -> String: return "dừng=%s mở=%s bước=%s hero=%s vàng=%s xanh=%s đích=%s bao=%d/%d còn=%.0f" % [get_tree().paused, m.open.get_script().resource_path if m.open else "", tw.story.now().get("id"), p.global_position, gd()._arrow.visible, gd()._home.visible, gd().goal.get("p"), tw.bag_n(), Tribe.cap(), tw.cyc.left]
func yen(t: float) -> void:  # đóng thẻ lên cấp chen ngang rồi mới chờ
	Progress.pending_levels = 0; await shut(); await sec(t)
func _mui_ten() -> void:
	await moi(1); await xuong(); Progress.s.level = 60; Progress.pending_levels = 0; await shut(); buoc("go"); tw._clear_enemies(); tw._clusters.clear(); await yen(0.6)
	ok(tw.story.aim().has("p"), "bước gom gỗ có đích")
	var goc := p.global_position + Vector3(-9, 0, -3); dat(goc)
	toi(goc + Vector3(0, 0, 5.0)); await yen(0.8)
	ok(gd()._arrow.visible and not gd()._mark.visible and gd()._ring.visible and mot_mui(), "cách đích 5 m: một mũi tên dưới chân, đích có vành sáng, không mũi tên thứ hai: " + trang())
	ok((gd()._tmesh as ImmediateMesh).get_surface_count() == 2, "vệt dẫn đường và quầng đích: đúng hai lệnh vẽ")
	toi(goc + Vector3(0, 0, 2.2)); await yen(0.6); ok(not gd()._arrow.visible, "cách đích dưới 3 m: tắt mũi tên dưới chân: " + trang()); ok(gd().beacon.distance_to(goc) < 0.2 and gd()._ba > 0.5, "mũi tên tắt mà quầng sáng ở đích vẫn còn")
	toi(goc + Vector3(9, 0, 9)); await yen(0.8); ok(gd()._arrow.visible and not gd()._home.visible, "việc ở xa rùa: chỉ mũi tên vàng: " + trang())
	tw.cyc.start(DayCycle.P.DUSK, 20.0); await yen(0.8); ok(gd()._home.visible and not gd()._arrow.visible, "sắp hết giờ (chuông hoàng hôn): chỉ mũi tên về rùa: " + trang())
	tw.cyc.start(DayCycle.P.DAY, 90.0); await yen(0.5); tw.story.gathered.clear()
	tw.story.steps[tw.story.idx] = {"id": "day_bao", "type": "gather", "target": "wood", "n": 999, "word": "Chặt gỗ"}; tw.story._started = -1; await yen(0.3); tw.bag.wood = Tribe.cap(); await yen(0.8); ok(gd()._home.visible and not gd()._arrow.visible and not gd()._mark.visible, "bao đầy: mũi tên xanh thế chỗ mũi tên vàng: " + trang()); ok(gd()._ring.visible and Vector2(gd()._ring.global_position.x - tw.shell.tail().x, gd()._ring.global_position.z - tw.shell.tail().z).length() < 0.1, "vòng sáng ở chân cầu thang đuôi rùa")
	tw.bag.wood = 0; tw.story.steps[tw.story.idx].n = 10; tw.story.gathered.clear(); tw.story._started = -1; await yen(0.4)
	tw.story.gathered["wood"] = 7; await yen(0.2); ok(hud().pop_text == "7/10", "nhặt gỗ: số nảy trên đầu hero (%s)" % hud().pop_text); await yen(1.3); ok(hud().pop_text == "", "rồi tự tắt")
	tw.story.gathered["wood"] = 10; await yen(0.2); ok(hud().pop_text == "ok", "đủ thì thành dấu tích (%s)" % hud().pop_text)
	dat(goc); await yen(0.3); tw._come("baby_lizard", p.global_position + Vector3(2.5, 0, -1.0)); await yen(1.0)
	if p.combat.target != null: ok(not gd()._mark.visible, "đang đánh: dấu vàng trên đầu quái biến đi")
	await yen(0.1)

func _day_keo() -> void:
	await moi(1); await xuong(); var c := hud()._coach as TurtleCoach; c._step = 0; c.run_t = 0.0; await sec(0.4)
	ok(c.teach, "ngày 1 chưa chạy: có bàn tay kéo")
	m.hud.set_process(false); p.move_input = Vector2(0, -1); await sec(0.7); ok(c.teach, "mới chạy chưa đủ: bàn tay còn đó"); await sec(1.2); ok(not c.teach and c._step != 0, "chạy đủ 1,5 giây: cất bàn tay (%.2f)" % c.run_t)
	p.move_input = Vector2.ZERO; tw._clear_enemies(); tw._clusters.clear(); await sec(7.0); ok(not c.teach, "đứng 7 giây: chưa nhắc"); await sec(6.5); ok(c.teach, "đứng yên quá 12 giây: nhắc lại"); p.move_input = Vector2(0, -1); await sec(0.6); ok(not c.teach, "nhúc nhích là cất ngay"); p.move_input = Vector2.ZERO
	m.hud.set_process(true)
	await moi(2); await xuong(); c = hud()._coach as TurtleCoach; await sec(7.0); ok(not c.teach, "ngày 2 không nhắc")

func _o_viec() -> void:
	await moi(1); await xuong(); var g := hud().goal; buoc("cuu"); tw.story_step.emit(tw.story.now(), 1, 6); await sec(1.2)
	var r := g.plate(); var x := g.global_position.x + r.get_center().x
	ok(g.visible and absf(x - hud().size.x * 0.5) < 2.0 and r.size.y >= 120.0, "ô việc to, nằm giữa phía trên %s" % r)
	ok(g.global_position.y >= hud()._hp.position.y + 225.0, "ô việc nằm dưới thanh máu")
	ok(StoryHud.Goal.word_of(g.step) == "Cứu bạn!", "có chữ ngắn của việc")
	g.put({}, false); g.put(tw.story.now()); await sec(0.3); ok(g.intro > StoryHud.Goal.FLY, "việc mới: hiện to giữa màn"); await sec(1.2); ok(g.intro == 0.0, "rồi bay về chỗ cố định")
	tw.process_mode = Node.PROCESS_MODE_DISABLED
	g.put({"id": "go", "type": "gather", "target": "wood", "n": 10, "word": "Chặt gỗ", "pic": ["wood"]}); ok(g.tick > 0.0 and g.old.id == "cuu" and g.num == "0/10", "xong việc thì tích rồi mới sang việc mới")
	tw.process_mode = Node.PROCESS_MODE_INHERIT
	g.put({"id": "h:x", "word": "Dựng chòi", "pic": ["hammer"]}, false); ok(g.tick == 0.0 and g.num == "", "đổi chỗ đứng không tính là xong việc")

func _ngay_mot() -> void:
	ok(true, "")
	await moi(1); await sec(0.5); var h := hud()
	ok(not m.open is JourneyMapScreen and not h.strip.visible and not h._tools.visible, "ngày 1: không bản đồ, không thanh đường đi, không thanh đáy")
	m.show_screen("journey"); await sec(0.2); ok(m.open == null, "ngày 1 gọi bản đồ cũng không mở")
	await xuong(); await sec(0.3); tw.cyc.left = 80.0; await sec(0.2); ok(not h._clock.visible, "ngày 1 còn nhiều giờ: không đồng hồ")
	tw.cyc.total = 0.0; tw.cyc.left = 0.0; await sec(0.2); ok(not h._clock.visible, "ngày 1 không giới hạn giờ: ẩn đồng hồ, không thanh trống")  # đổi có chủ ý
	tw.cyc.total = 100.0; tw.cyc.left = 25.0; await sec(0.2); ok(h._clock.visible, "ngày có giờ, còn dưới 30 giây: đồng hồ hiện")
	await moi(2); await shut(); var s := JourneyMapScreen.new(); s.mode = "view"; m._show(s); await sec(0.3)
	ok(s.shy() and s.find_child("goal", true, false) == null and (s.find_child("next_name", true, false) as Label).text == String(Journey.stop().name), "ngày 2: bản đồ không Đá Tim, bảng dưới là nơi hôm nay")
	ok(s.find_child("progress", true, false) == null, "không dải chấm đếm tới ngày sau")
	s.close(); await sec(0.1)

func _chuyen_buoi() -> void:
	await moi(1); await sec(0.3); var h := hud(); Notice.q.clear(); tw.mood("night"); await sec(0.3)
	ok(h.dusk.on() and h.dusk.night and not get_tree().paused, "sang đêm: trăng trượt, không dừng game")
	await sec(1.4); ok(not h.dusk.visible, "nhịp chuyển buổi tắt sau 1,5 giây")
	tw.mood("morning"); await sec(0.3); ok(h.dusk.on() and not h.dusk.night, "trời sáng")

# ---------------- chụp ảnh ----------------
var tu: int = 0  # chỉ chụp từ số này (chạy lại một đoạn cho nhanh)
func _chup(ten: String, cho: float = 0.6) -> void:
	if int(ten) < tu: return
	for i in int(cho * 60):  # thẻ lên cấp chen ngang thì đóng, ảnh này soi phần dẫn đường
		Progress.pending_levels = 0
		if m.open is TraitScreen: m.open.close()
		await get_tree().physics_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [shots, ten]); print("ANH ", ten)
func _anh() -> void:
	DirAccess.make_dir_recursive_absolute(shots); TurtleCoach.touch_ = 0
	var a := OS.get_cmdline_user_args(); tu = int(a[2]) if a.size() > 2 else 0
	await moi(1); (hud()._coach as TurtleCoach)._step = 0; await _chup("01_lang_moi_vao", 1.4)
	p.global_position = tw.exit_pos() + Vector3(0, 0, -6.0); tw._snap_cam(); (hud()._coach as TurtleCoach)._step = 2; await _chup("02_lang_gan_cong", 1.0)
	await moi(1); await xuong(); var c := hud()._coach as TurtleCoach; c._step = 0; c.run_t = 0.0; await _chup("03_xuong_dat_may_ban", 1.4)
	TurtleCoach.touch_ = 1; await _chup("04_xuong_dat_cam_ung", 0.55); TurtleCoach.touch_ = 0
	c._step = 2; c.teach = false; c.run_t = 9.0; await _chup("05_viec_dau", 1.2)
	buoc("cuu"); await _chup("06_cuu_ban", 1.6)
	toi(Vector3(12, 0, 12)); await _chup("07_cuu_trong_man", 1.0)
	toi(Vector3(8.5, 0, 9.0)); await _chup("08_dang_danh", 1.2)
	tw._clear_enemies(); tw._clusters.clear(); buoc("go"); toi(Vector3(16, 0, 18)); await _chup("09_chat_go", 1.4); var q: Vector3 = gd().goal.p; toi(q + Vector3(1.0, 0, 4.0)); await _chup("09b_dich_gan", 0.5)
	await sec(0.2); tw.story.gathered["wood"] = 6; tw.bag.wood = 6; await _chup("10_chat_go_6", 0.35)
	var g := hud().goal; g.put({"id": "lon", "type": "lure", "word": "Đá Lửa!", "pic": ["fire"]}); await _chup("11_viec_xong", 0.3); await _chup("12_viec_moi_to", 0.9); await _chup("12b_viec_moi_ve_cho", 1.2)
	toi(Vector3(20, 0, 26)); tw.bag.wood = Tribe.cap(); await _chup("13_bao_day_ve_rua", 1.2)
	tw.bag.wood = 0; tw.cyc.left = 6.0; await _chup("14_sap_het_gio", 1.2); tw.cyc.start(DayCycle.P.DUSK, Beast.dusk()); toi(Vector3(20, 0, 26)); await _chup("14b_hoang_hon_ve_rua", 2.2); toi(tw.shell.tail() + Vector3(1.5, 0, 5.0)); await _chup("14c_chan_thang", 1.5)
	await moi(1); await shut(); tw.mood("night"); await _chup("15_dem_toi", 0.7); await sec(1.0); tw.mood("morning"); await _chup("16_troi_sang", 0.7)
	await moi(2, {"bench": 1}); await shut(); var s := JourneyMapScreen.new(); s.mode = "view"; m._show(s); await _chup("17_ban_do_ngay2", 0.8); s.close()
	await moi(3, {"bench": 1}); await shut(); await _chup("18_lang_ngay3", 1.0)
