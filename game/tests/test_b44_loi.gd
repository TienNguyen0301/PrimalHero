extends "res://tests/test_b41.gd"
## B4.4: đang gõ búa mà làng bị dựng lại (thắng trùm, sang cự thú mới); icon thông báo phải có file; đá ném của mai rùa rơi sau khi con quái bị nhắm đã biến mất.
## Đếm mọi dòng lỗi của engine và của script bằng Logger.
class Bat extends Logger:
	var l: Array = []
	func _log_error(_f: String, file: String, line: int, code: String, why: String, _n: bool, _t: int, _s: Array) -> void: l.append("%s %s (%s:%d)" % [code, why, file, line])
var bat := Bat.new()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b44.json"; Progress.store = SaveStore.new(SV); _xoa(); OS.add_logger(bat)
	_icon()
	await _nem_da()
	await _bua()
	await _len_lung()
	OS.remove_logger(bat); _xoa()
	print("B44_LOI: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func _doi_cuoi(t: String, i: int) -> String:  # đối số cuối của lời gọi có dấu "(" ở vị trí i
	var sau := 1; var chuoi := false; var cuoi := i + 1
	for k in range(i + 1, t.length()):
		var c := t[k]
		if c == "\"" and t[k - 1] != "\\": chuoi = not chuoi
		if chuoi: continue
		if c in "([{": sau += 1
		elif c in ")]}": sau -= 1
		elif c == "," and sau == 1: cuoi = k + 1
		if sau == 0: return t.substr(cuoi, k - cuoi).strip_edges()
	return ""
func _file(d: String) -> Array:
	var l: Array = Array(DirAccess.get_files_at(d)).filter(func(f: String) -> bool: return f.ends_with(".gd")).map(func(f: String) -> String: return d + "/" + f)
	for c in DirAccess.get_directories_at(d): l.append_array(_file(d + "/" + c))
	return l
func _icon() -> void:
	var rx := RegEx.create_from_string("(?<!func )(?<!signal )\\btoast(\\.emit)?\\("); var thieu: Array = []; var dem := 0
	for f: String in _file("res://scripts"):
		var t := FileAccess.get_file_as_string(f)
		for q in rx.search_all(t):
			var a := _doi_cuoi(t, q.get_end() - 1); var ten: Array = []
			if a.begins_with("\"") and a.ends_with("\""): ten = [a.trim_prefix("\"").trim_suffix("\"")]
			elif a.begins_with("Data.RES_ICON."):
				for rua: bool in [false, true]: Data.set_mode(rua); ten.append(Data.RES_ICON[a.get_slice(".", 2)])
			else: continue  # lấy từ dữ liệu (icon của món), không soát ở đây
			for x: String in ten:
				dem += 1
				if not ResourceLoader.exists("res://assets/ui/icons2/%s.png" % x): thieu.append("%s: %s" % [f.get_file(), x])
	Data.set_mode(true)
	ok(dem > 10 and thieu.is_empty(), "mọi icon viết trong mã truyền vào toast đều có file (%d lời gọi, thiếu %s)" % [dem, thieu])

func _nem_da() -> void:
	_xoa(); await fresh(20); Progress.s.tgear = {"back_catapult": 1}; Progress.s.tworn.back = "back_catapult"; tw.dress_turtle(); Tribe.d().route = "safe"
	tw.begin_night(); await sec(0.4); tw.waves.clear(); tw._clear_enemies()
	var o := TurtleWorld.BACK + Vector3(2.5, 0, 3.0); tw.spawn("rock_lizard", o); tw.spawn("rock_lizard", o + Vector3(0.6, 0, 0.0)); var a: Enemy = tw.enemies[0]; var b: Enemy = tw.enemies[1]; for e: Enemy in tw.enemies: e.set_physics_process(false)
	b.health.max_hp = 999999; b.health.hp = 999999; a.health.max_hp = 999999; a.health.hp = 999999
	p.health.immune = true; p.global_position = TurtleWorld.BACK + Vector3(-5, 0, 5); p.combat.cancel(); bat.l.clear()
	ok(tw.cyc.phase == DayCycle.P.NIGHT and tw.arms._boulder(), "đang đêm, mai rùa ném được đá")
	var nham := tw.arms._crowd(tw.arms._live(), 2.6); var con: Enemy = b if nham == a else a; tw.enemies.erase(nham); nham.queue_free(); var hp := con.health.hp; await sec(2.0)
	var loi := bat.l.filter(func(x: String) -> bool: return "Lambda capture" in x)
	ok(loi.is_empty(), "con bị nhắm biến mất trước khi đá rơi: không dòng lỗi lambda (%d)" % loi.size())
	ok(con.health.hp < hp, "đá vẫn rơi đúng chỗ cũ, con đứng cạnh vẫn trúng (%d→%d)" % [hp, con.health.hp])

func _bua() -> void:
	await ngay_trum(1); await lay_tim(); await vao_dem(); await thua_dem(); bam("Chuẩn bị thêm"); await ve(1.0)
	var id := ""
	for q: String in Data.buildings.order:
		if q != "fence" and Tribe.shown(q) and tw.has_plot(q) and Tribe.can_give(q) != "": id = q; break
	Progress.s.wallet.wood = 400; Progress.s.wallet.stone = 400
	if id == "": ok(false, "không có ô nào góp được"); return
	p.global_position = tw.plot_pos(id); p.velocity = Vector3.ZERO
	for i in 90:
		await get_tree().physics_frame
		if not tw.ham.is_empty(): break
	ok(tw.ham.get("id", "") == id, "đứng trong ô %s: đang gõ búa" % id)
	tw.ring_bell()
	for i in 180:
		await get_tree().physics_frame
		if tw.cyc.phase == DayCycle.P.NIGHT: break
	ok(tw.cyc.phase == DayCycle.P.NIGHT and not tw.ham.is_empty(), "kéo chuông lúc búa còn trong tay")
	var lang := JSON.stringify(Tribe.d().build); var day := Tribe.day(); bat.l.clear(); tw.end_night(true)
	for i in 900:  # người chơi bấm qua từng màn ngay khi nó hiện, như luồng thật; đợi lâu giữa hai màn thì búa tự buông
		if Tribe.day() != day: break
		if m.open is NestScreen: var z := m.open as NestScreen; z.close(); z.on_pick.call(true)
		elif m.open is ChapterScreen: (m.open as ChapterScreen)._go()
		elif m.open: m.open.close()
		await get_tree().process_frame
	await sec(1.0)
	await shut(); await sec(0.5)
	ok(Tribe.stage() == 2 and Tribe.day() == day + 1, "thắng trùm, sang cự thú mới (vùng %d)" % Tribe.stage())
	ok(bat.l.is_empty(), "không dòng lỗi nào (%d) %s" % [bat.l.size(), bat.l.slice(0, 2)])
	ok(tw.ham.is_empty() or is_instance_valid(tw.ham.get("site")), "búa không còn trỏ vào nhà đã bị xoá")
	ok(JSON.stringify(Tribe.d().build) == lang, "vật liệu đã góp và cấp nhà giữ nguyên, không nhân đôi")

func _len_lung() -> void:  # nhặt thêm đúng lúc màn tối dần và đúng khung cất đồ: kho tăng bằng túi, không sót, không nhân đôi
	await fresh(3); Tribe.d().route = "safe"; tw.leave(); await sec(1.5); await shut(); tw._clear_enemies()
	if tw.at != "hunt": ok(false, "xuống đất được"); return
	tw.bag = {"wood": 5, "stone": 2}; var g := Progress.have("wood"); var d := Progress.have("stone"); var cuoi := {}
	var nhin := func() -> void: if tw.at == "hunt": cuoi.merge(tw.bag, true)
	tw.bag_changed.connect(nhin); tw.fade_request.connect(func(_f: Callable) -> void: tw.gain("wood", 1), CONNECT_ONE_SHOT)
	tw.board(); tw.gain("wood", 1); await sec(1.5); await shut()
	ok(tw.at == "back" and int(cuoi.wood) == 7 and Progress.have("wood") - g == 7 and Progress.have("stone") - d == 2 and tw.bag_n() == 0, "nhặt đúng lúc lên lưng: túi %s, kho gỗ +%d, đá +%d" % [cuoi, Progress.have("wood") - g, Progress.have("stone") - d])
