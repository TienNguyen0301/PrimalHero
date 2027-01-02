extends Node
## Chuyến Giếng Đá và kiểu bắn Ná: lối vào, kết cục, không rơi đồ, lưu, hai kiểu bắn. KHÔNG chứng minh vui.
var g: TurtleMain
var tw: TurtleWorld
var n := 0
var hong := 0
func ok(b: bool, t: String) -> void:
	n += 1
	if not b: hong += 1; print("HONG: ", t)
func _cho(s: float) -> void:
	for i in int(s * 60.0): await get_tree().physics_frame
func _ready() -> void: process_mode = Node.PROCESS_MODE_ALWAYS; _lam.call_deferred()
func _mo(d: int) -> void:
	if g: g.queue_free(); await get_tree().process_frame; await get_tree().process_frame
	get_tree().paused = false; Progress.mode = "rua"; Progress.store = SaveStore.new("user://test_gieng_%d.json" % d); Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); Progress.s.tutorial = 2
	preload("res://scripts/b4x/vao_ngay.gd").dung(d); Progress.load_source = "main"; g = TurtleMain.new(); add_child(g); tw = g.tw; await _cho(2.0); await _dong()
func _dong() -> void:
	for i in 8:
		if g.open == null: return
		var s: Variant = g.open; s.close()
		if s is TurtleTalk and (s.then as Callable).is_valid(): s.then.call()
		await _cho(0.1)
func _vi() -> Dictionary: return {"w": Progress.s.wallet.duplicate(), "xp": Progress.s.xp, "lv": Progress.s.level, "k": Progress.s.stats.kills, "d": Progress.s.stats.deaths, "g": Progress.s.gear.duplicate(true), "wp": Progress.s.weapons.duplicate(true), "day": Tribe.day(), "fl": Story.st().flags.duplicate(), "load": Progress.s.load.duplicate(), "pick": Progress.s.pick.duplicate()}
func _lam() -> void:
	# --- luật mở ---
	await _mo(8); ok(Side.shown() and Side.wait("gieng") == "Ngày 9", "ngày 8: cổng đứng sẵn, còn niêm"); tw.side_enter("gieng"); await _cho(0.8); ok(tw.trip == null, "ngày 8 không vào được")
	g._side({}); await _cho(0.3); ok(g.open is SideScreen and g.open.find_child("cho", true, false) != null, "màn cổng ghi còn chờ gì"); ok(g.open.find_child("k_doi", true, false) != null, "thấy trước kiểu sắp mở"); await _dong()
	await _mo(15); ok(Side.wait("gieng") != "", "ngày trùm không vào được")
	await _mo(9); ok(Side.wait("gieng") == "", "ngày 9 vào được"); var gate: SideGate = tw.get_node("side_gate"); await _cho(2.0); ok(gate.visible and gate._up >= 1.0, "cổng nhô lên buổi sáng"); ok(tw.night_look == Vector3.INF or gate._look < 3.0, "máy quay trả về")
	for q: Dictionary in tw._plots: ok(Vector2(tw.plot_pos(q.id).x - gate.global_position.x, tw.plot_pos(q.id).z - gate.global_position.z).length() > 1.5, "cổng không đè ô %s" % q.id)
	# --- đi bộ vào cổng ---
	await _cho(2.0); gate.ok = true; tw.player.global_position = gate.global_position; await _cho(0.3); ok(g.open is SideScreen, "bước vào cổng thì mở màn"); await _dong(); var inside := tw.loose(SideGate.out(tw) + TurtleWorld.BACK); ok(inside, "trước cổng đi về giữa làng được")
	# --- gục ---
	Progress.carry_at("stone", "spear"); var t0 := _vi(); tw.side_enter("gieng"); await _cho(1.0); ok(tw.trip != null and tw.at == "hunt" and tw.shell == null, "vào giếng"); ok(tw.cyc.phase == DayCycle.P.MORNING, "vẫn là buổi sáng"); ok(tw.hunt.find_children("*", "", true, false).size() < 700, "dưới 700 node")
	ok(not (g.hud as TurtleHud)._purse.visible and not (g.hud as TurtleHud)._tools.visible, "trong giếng không ví, không tab"); tw.trip._learn("nap", tw.player.global_position); ok(Progress.main_weapon() == "sling" and Stance.style() == "nap", "nhặt kiểu thì cầm Ná dùng thử")
	tw.player.health.hit(99999, 1.0, 1.0, false); await _cho(2.4); ok(tw.trip == null and tw.at == "back" and tw.player.health.hp == tw.player.health.max_hp, "gục: về lưng đầy máu"); ok(_vi() == t0, "gục: không mất, không được gì, trả đúng vũ khí"); ok(Stance.style() == "" and not Side.has("nap"), "gục: không giữ kiểu vừa thử"); ok(g.open is SideScreen and not g.open.r.win, "báo kết quả"); await _dong(); ok(Story.side.is_empty() and Story.late(), "chuyện của ngày trở lại")
	# --- bỏ giữa chừng ---
	tw.side_enter("gieng"); await _cho(1.0); tw.side_quit(); await _cho(1.0); ok(tw.trip == null and _vi() == t0, "bỏ: y như chưa vào"); await _dong()
	# --- hạ quái không có thưởng, qua giếng thì ghi ---
	tw.side_enter("gieng"); await _cho(1.0); var e := tw.spawn("wild_boar", tw.player.global_position + Vector3(0, 0, -3)); e.health.hit(99999, 1.0, 1.0, false); await _cho(0.5); ok(tw._pick.all(func(p: Variant) -> bool: return not p.active or p.id == "heart"), "quái trong giếng không rơi đồ, trừ tim")
	tw.trip._learn("doi", tw.player.global_position); tw.trip._learn("nap", tw.player.global_position); tw.trip.finish(); await _cho(1.0); ok(Side.stars("gieng") == 7 and Side.has("doi") and Side.has("nap"), "qua giếng: ba sao, hai kiểu"); var t1 := _vi(); ok(t1 == t0, "qua giếng: không gỗ đá, kinh nghiệm, đồ"); await _dong()
	# --- đang trong giếng thì chơi lại từ đầu ---
	tw.side_enter("gieng"); await _cho(1.0); tw.trip._learn("nap", tw.player.global_position); var s0 := Progress.s; await _mo(10); ok(Story.side.is_empty() and Stance.trial == "" and tw.at == "back" and not is_same(s0, Progress.s), "nạp lại cảnh giữa chuyến: không sót gì"); ok(not Side.has("nap"), "lượt mới không có kiểu thử")
	await _mo(9); tw.side_enter("gieng"); await _cho(1.0); tw.trip.got.append("doi"); tw.trip.got.append("nap"); tw.trip.finish(); await _cho(1.0); await _dong()
	# --- lưu ---
	var f: Dictionary = SaveStore.new("user://test_gieng_9.json").load_save().data as Dictionary; ok(f.rua.has("side") and int(f.rua.side.gieng.stars) == 7 and f.rua.variant.own.size() == 2 and int(f.schema_version) == 3, "xuống đĩa đủ, schema 3")
	var xau := {"side": {"gieng": 5, "b": {"stars": 1.0, "best": 2.0, "n": 1.0}}, "variant": {"own": ["doi", 4], "on": {"sling": 3}}}; Side.clean(xau); ok(not xau.side.has("gieng") and xau.side.has("b") and xau.variant.own == ["doi"] and xau.variant.on.is_empty(), "bản lưu sai kiểu thì bỏ phần sai")
	# --- kiểu bắn ---
	Side.wear("sling", "doi"); Progress.carry_at("stone", "sling"); ok(Stance.style() == "doi", "đeo Sỏi đôi"); Stance.reset(); for i in 70: Stance.step(true, 1.0 / 60.0)
	ok(Stance.orbit() == 2 and float(Stance.take("sling", true).get("pair", 0.0)) > 0.0, "chạy đủ một giây thì bắn đôi"); ok(not Stance.take("sling", false).has("pair"), "đứng thì bắn một viên"); ok(Stance.rate("sling", false) < 1.0, "đứng bắn chậm hơn")
	Side.wear("sling", "nap"); Stance.reset(); ok(Stance.holding("sling", true) and not Stance.holding("sling", false) and not Stance.holding("spear", true), "Sỏi nạp: chạy thì giữ, món khác vẫn đánh"); for i in 1200: Stance.step(true, 1.0 / 60.0)
	ok(Stance.loaded() == 4, "nạp tối đa bốn viên"); for i in 4: Stance.take("sling", false)
	ok(Stance.loaded() == 0 and not Stance.burst("sling"), "xả hết bốn viên")
	# ba kiểu đau xấp xỉ nhau khi mỗi kiểu được chơi đúng cách (gốc và đôi: chạy suốt; nạp: chạy tới đầy thì dừng xả)
	for the: bool in [false, true]:
		(Traits.st().on as Array).erase("da_chay"); var l: Dictionary = {}
		if the: Traits.st().on.append("da_chay")
		for v: String in ["goc", "doi", "nap"]: Side.wear("sling", v); l[v] = [await _suc(true, the), await _suc(false, the)]
		print("SUC thẻ Đà chạy %s: %s nhịp %.2f" % [the, l, Progress.weapon_cd("sling")]); var g0: float = l.goc[0]
		ok(absf(l.doi[0] / g0 - 1.0) < 0.15 and absf(l.nap[0] / g0 - 1.0) < 0.15, "ba kiểu chơi đúng cách chênh dưới 15%%: %s" % l)
	# --- đêm và hệ tắt ---
	gate = tw.get_node("side_gate"); tw.begin_night(); await _cho(1.5); ok(not gate.visible, "đêm cổng lặn")
	Data.b4x.on["side"] = false; Data.b4x.on["variant"] = false; ok(not Side.shown() and Stance.style() == "", "tắt công tắc là hết"); Data.b4x.on["side"] = true; Data.b4x.on["variant"] = true
	print("test_gieng: %d test, %d hong" % [n, hong]); get_tree().quit(1 if hong else 0)
func _suc(run: bool, the: bool) -> float:  # số viên quy về sức gốc trong 40 giây, 1.0 là đứng bắn thường
	Stance.reset(); var cd := 0.0; var sum := 0.0; var base := Progress.weapon_cd("sling"); var tt := 0.0; var mv := run
	while tt < 40.0:
		var dt := 1.0 / 60.0; tt += dt
		if run and Stance.style() == "nap": mv = Stance.loaded() < 4 if mv else Stance.loaded() == 0
		Stance.step(mv, dt); cd -= dt * Stance.rate("sling", mv)
		if Stance.style() == "nap" and not mv and Stance.loaded() > 0 and cd > Stance.gap(): cd = 0.0
		if cd > 0.0 or Stance.holding("sling", mv): continue
		var many := Stance.burst("sling") and Stance.loaded() > 1; cd = Stance.gap() if many else base; var o := Stance.take("sling", mv); sum += float(o.get("pair", 0.5)) * 2.0 * float(o.get("mult", 1.0))
	return sum * base / 40.0
