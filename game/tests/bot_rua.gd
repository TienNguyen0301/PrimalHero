extends "res://tests/bot.gd"
## Bot chơi chế độ Lưng Rùa như người mới: chỉ đi theo hai mũi tên và câu chỉ dẫn.
## mode=play [seed] [who=thuong|tham|nhat] [route=safe|danger] [days=5]; mode=shots part=... out=...
## who: thuong = thấy mũi tên đỏ là về; tham = đợi chuông mới về; nhat = về sớm khi còn 40 giây; lo = ngày nào cũng trễ.
var tw: TurtleWorld
var day_log: Dictionary = {}
var ended: bool = false
var night0: float = 0.0
var late_n: int = 0
var lose_n: int = 0
var red_seen: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); a[k[0]] = k[1]
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://botrua_%s_%s_%s.json" % [a.mode, a.get("seed", "7"), a.get("who", "thuong")]); Progress.s = SaveStore.fresh(); Progress.s.hero = "roc"; Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0; Progress.load_source = "new"; seed(int(a.get("seed", "7")))
	if a.mode == "shots": _shots()
	else:
		if a.get("from", "") in ["cave", "free"]: _after_one()
		if a.has("c2"): Tribe.d()["ch2"] = int(Tribe.d().day); Tribe.d().flags["ch2"] = true; Tribe.d().flags["meo"] = true; Tribe.d().day = int(Tribe.d().day) + int(a.c2) - 1; Progress.s.level += int(a.c2) - 1  # nhảy tới ngày c2 trong hang
		if a.get("from", "") == "free":  # sau chặng 2, đi tự do 4 ngày: so lối an toàn với lối nguy hiểm
			var D := Tribe.d(); D.flags["won2"] = true; D.flags["meo"] = true; D["ch2"] = int(D.day); D.day = int(D.day) + int(a.get("at", "9")); free_to = int(D.day) + 4; Progress.s.level += 3
			for id: String in ["bench", "tower", "fence"]: D.build[id] = {"lv": 3, "paid": {}, "broken": false}
		if a.get("from", "") == "land":  # vùng 3 tới 5: đồ và làng như người vừa hạ trùm vùng trước; có bản lưu nối tiếp thì dùng
			var n := int(a.n); var o := BeastTry.make(n - 1); o.rua.flags[Tribe.won_flag(n - 1)] = true; o.settings.music = 0.0; o.settings.sfx = 0.0; var f := FileAccess.get_file_as_string(LAND % [n - 1, a.get("who", "thuong")]); var d: Variant = JSON.parse_string(f) if f != "" else null
			Progress.s = SaveStore.validate(d if d is Dictionary else o); Progress._auto_equip()
			if not d is Dictionary: for q: String in Data.gear.slots: Progress.s.gear[q] = BeastTry.LV[n - 2] - 4  # trang bị theo sau vũ khí vài cấp
			if a.has("nhay"): var D := Tribe.d(); Tribe.enter_land(); Tribe.enter_land(); D["ch%d" % n] = int(D.day) + 1; D.flags["ch%d" % n] = true; D.day = int(D.day) + int(a.nhay) - 1; for q: String in ["veo", "gam"]: if int(Tribe.SAVED.get(n, ["", 99])[1]) < int(a.nhay): D.flags[Tribe.SAVED[n][0]] = true
			if a.has("thu"): for q: String in Beast.OPEN: if Tribe.d().flags.has(Beast.OPEN[q]): Tribe.d().flags["met:" + q] = true; Tribe.d()["beast"] = q  # thu=1: cưỡi con mới nhất, mới xây được Lò rèn, Tháp đồng
			Tribe.d().day = int(Tribe.d().day) + 1; Progress.s.stats.deaths = 0; print("RUA vùng %d từ ngày %d, cấp %d, nối tiếp %s, làng %s" % [n, Tribe.day(), Progress.s.level, d is Dictionary, _lang()])
		_start()

const LAND := "user://botrua_vung%d_%s.json"
const KEEP := "user://botrua_sau_chang1_%s.json"
func _after_one() -> void:  # chặng 2: nối tiếp đúng đồ và cấp mà bot cùng loại có khi hết chặng 1
	var f := FileAccess.get_file_as_string(KEEP % a.get("who", "thuong")); var d: Variant = JSON.parse_string(f) if f != "" else null
	if d is Dictionary: Progress.s = SaveStore.validate(d); Progress._auto_equip(); Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0
	else: print("RUA: chưa có bản lưu sau chặng 1")
	Tribe.d().flags["won"] = true; Tribe.d().flags["heart"] = true; Tribe.d().flags["bup"] = true; Tribe.d().day = int(Tribe.d().day) + 1; print("RUA vào hang từ ngày %d, cấp %d, làng %s" % [Tribe.day(), Progress.s.level, _lang()])

func _start() -> void:
	if a.get("thu", "") == "cu": for id: String in Data.mounts.items.keys(): if id not in ["boar", "lizard", "rhino"]: Data.mounts.items.erase(id)  # thu=cu: như trước khi có bộ 8 bậc; thu=off: đi bộ; thu=<id>: ép cưỡi con đó
	if a.has("thu"):
		for id: String in Data.mounts.items: if Tribe.mount_open(id) or id == a.thu: Progress.s.mounts[id] = maxi(1, int(Progress.s.mounts.get(id, 1)))  # từ B4.3 có tên trong mounts là đang sở hữu, nên chỉ cấp con đã đủ điều kiện
		Progress.s.mount = "rhino" if a.thu == "cu" else String(a.thu)
	g = TurtleMain.new(); add_child(g); tw = (g as TurtleMain).tw
	tw.cyc.changed.connect(func(p: int) -> void:
		var d := Tribe.day()
		if p == DayCycle.P.DAY: _spend(); print("-- Ngày %d xuống đất, kho %s, làng %s" % [d, _vi(), _lang()])
		elif p == DayCycle.P.NIGHT and a.has("hunt") and not ended: ended = true; print("SAN %s ngay hang %d: muon %d, guc %d lan, cap %d | thu %s hạ %d, húc %d ST, máu còn %d/%d, kho %s, %d giây" % [a.get("route", "safe"), Tribe.c2(), late_n, Progress.s.stats.deaths, Progress.s.level, Progress.mount_id(), Progress.s.stats.kills, tw.perk.dealt if tw.perk else 0, _hp, Progress.max_hp(), _vi(), t]); _end(true, "xong buổi săn")
		elif p == DayCycle.P.NIGHT: night0 = t; print("   đêm %d bắt đầu t=%.0f kho %s làng %s cấp %d" % [d, t, _vi(), _lang(), Progress.s.level]))
	tw.night_done.connect(func(win: bool, bn: bool) -> void:
		if not win: lose_n += 1
		print("   đêm %d %s sau %.0fs, lều %d/500, gục %d lần" % [Tribe.day(), "GIỮ ĐƯỢC" if win else "THUA", t - night0, tw.tent.health.hp, Progress.s.stats.deaths]))
	tw.chapter_done.connect(func() -> void: print("   HẠ BOSS sau %.0fs, lều %d/500, gục %d lần" % [t - night0, tw.tent.health.hp, Progress.s.stats.deaths]))
	tw.lost_items.connect(func(n: int, why: String) -> void: late_n += 1; print("   %s mất %d món t=%.0f" % [why, n, t]))

var _hp: int = 999999  # máu thấp nhất trong buổi săn
var _skip: int = 0
func _just_night() -> void:  # dem=1: bỏ buổi săn, đêm nối đêm, cấp và làng lớn dần như chơi thật; để cân độ khó cho nhanh
	if tw.at != "back" or tw._busy or g.open or tw.cyc.phase != DayCycle.P.MORNING or _skip == Tribe.day() or Beast.pending() != "": return
	_skip = Tribe.day(); var n := Tribe.here(); var c := Tribe.c(); var k := clampf(float(c) / Tribe.span(), 0.0, 1.0); var L := [6, 13, 20, 28, 31]; Progress.s.level = roundi(lerpf(L[n - 2], L[n - 1], k)); if a.has("yeu"): Progress.s.level -= 3
	if Tribe.captive() != "": Tribe.d().flags[Tribe.captive()] = true
	if Tribe.want_heart(): Tribe.d().flags[Tribe.heart_flag()] = true
	for id: String in Data.buildings.order:
		if Tribe.opened(id): Tribe.d().build[id] = {"lv": maxi(Tribe.lv(id), clampi(1 + c / 2 - int(a.has("yeu")), 1, 5)), "paid": {}, "broken": false}
	for w: String in Progress.s.weapons: Progress.s.weapons[w] = mini(roundi(lerpf(BeastTry.LV[n - 2], BeastTry.LV[n - 1], k)), Progress.tier_open() * 10)
	tw._show_built(); tw.begin_night()
func _process(_d: float) -> void:
	if tw and is_instance_valid(tw) and tw.at == "hunt": _hp = mini(_hp, tw.player.health.hp)
	if a.has("dem") and tw and is_instance_valid(tw): _just_night()
	if a.has("dbg") and tw and tw.cyc.phase == DayCycle.P.NIGHT and Engine.get_process_frames() % 180 == 0: print("   dbg nt=%.1f waves=%d hero=%s %s" % [tw.night_t, tw.waves.size(), tw.player.global_position.snappedf(0.1), tw.enemies.map(func(e: Enemy) -> String: return "%s %s st=%d hp=%d hid=%s" % [e.kind, e.global_position.snappedf(0.1), e.state, e.health.hp, e.hidden_now])])

var paid: int = 0
var spent := {"weapon": 0, "gear": 0, "tgear": 0, "mount": 0}  # Vỏ Sò đã tiêu theo nhóm, trong lượt chạy này
var free_to: int = 0
func _spend() -> void:  # tham: không bao giờ mở túi, đo mức thấp nhất; hai bot kia tiêu hết Vỏ Sò mỗi sáng
	var g0 := Progress.have("gold"); var o: Array = []
	if a.get("who", "thuong") != "tham":
		Progress.take_gift()
		for id: String in Data.tgear.items:
			if Progress.tg_open(id) and Progress.tg_make(id): o.append(id)
		tw.dress_turtle(); var go := true
		while go:  # luôn nâng món rẻ nhất đang dùng
			go = false; var best: Array = []
			for q: Array in Progress.s.equipped.map(func(i: String) -> Array: return ["weapon", i]) + Data.gear.slots.keys().map(func(i: String) -> Array: return ["gear", Progress.worn(i)]) + Progress.s.tworn.values().map(func(i: String) -> Array: return ["tgear", i]) + [["mount", Progress.mount_id()]]:
				if q[1] == "" or not Progress.can_up(q[0], q[1]): continue
				if best.is_empty() or _gia(q) < _gia(best): best = q
			if not best.is_empty(): var g1 := Progress.have("gold"); (Progress.evolve(best[1]) if best[0] in ["weapon", "gear"] and Progress.at_edge(best[1]) else Progress.level_item(best[0], best[1])); spent[best[0]] += g1 - Progress.have("gold"); o.append(best[1]); go = true
	paid += g0 - Progress.have("gold"); _so(); print("   ví %d Vỏ Sò %d Ngọc, tiêu %d: %s | lực chiến %d" % [g0, Progress.have("gem"), g0 - Progress.have("gold"), o, Progress.power()])

func _so() -> void:  # một dòng sổ kinh tế mỗi ngày, để bộ đo đọc lại
	var lv := {}
	for id: String in Data.buildings.order: if Tribe.lv(id) > 0: lv[id] = Tribe.lv(id)
	print("KT " + JSON.stringify({"ngay": Tribe.day(), "vung": Tribe.here(), "gold": Progress.have("gold"), "tieu": spent, "gem": Progress.have("gem"), "core": Progress.have("core"), "go": Progress.have("wood"), "da": Progress.have("stone"), "vk": Progress.s.weapons, "do": Progress.s.gear, "rua": Progress.s.tgear, "lang": lv, "ren": int(Tribe.d().get("forged", 0)), "luc": Progress.power(), "cap": int(Progress.s.level)}))

func _gia(q: Array) -> int: return int((Progress.evolve_cost(q[1]) if q[0] in ["weapon", "gear"] and Progress.at_edge(q[1]) else Progress.up_cost(q[0], q[1])).gold) / (3 if q[0] == "weapon" and q[1] == Progress.main_weapon() else 1)  # ưu tiên món ở ô chính
func _vi() -> String: return "%dg %dđ" % [Progress.have("wood"), Progress.have("stone")]
func _lang() -> String:
	var o := ""
	for id: String in Data.buildings.items: o += "%s%d%s " % [id.left(2), Tribe.lv(id), "!" if Tribe.broken(id) else ""]
	return o

func _goal(w: World, p: Player) -> Vector3:
	if int(Progress.s.sp) > 0 and a.get("who", "thuong") == "nhat": Progress.skill_buy(Progress.skill_id())  # một bot biết dùng điểm, hai bot không đụng tới
	var pos := p.global_position; var gd := tw.guide as TurtleGuide; rush = false; var ph := tw.cyc.phase
	if tw.at == "back":
		if ph == DayCycle.P.NIGHT:
			var best := TurtleWorld.BACK + Vector3(0, 0, -1.8); var bd := 99.0
			for e in tw.enemies:
				if not e.health.dead and not e.hidden_now and e.flat_dist(pos) < bd: bd = e.flat_dist(pos); best = e.global_position
			var r := gd.path(pos, best); return gd.ahead(pos, r) if r.size() > 4 else best
		if tw.near_spot == "villager" and not Tribe.d().flags.has("seen_job") and Tribe.lv("tower") > 0: g.show_screen("villager")
		if Tribe.d().flags.has("meo") and Tribe.job_of("meo") == "" and Tribe.lv("pen") > 0: Tribe.assign("meo", "pen")
		var o := _o_xay()  # tự chọn ô, không đọc mũi tên vàng (MD-34 sẽ bỏ gợi ý nâng cấp)
		if ph == DayCycle.P.DAY and o == "" and tw.cyc.left < 45.0:
			if tw.near_spot == "bell": g.show_screen("bell")
			return TurtleWorld.BACK + Vector3(1.4, 0, -3.0)
		if o != "":
			var q := tw.plot_pos(o)
			if pos.distance_to(q) <= 1.2: return q
			var r := gd.path(pos, q); return gd.ahead(pos, r) if r.size() > 2 else q
		if not gd.goal.has("p"): return pos
		var tx: String = gd.goal.get("text", "")
		if tx != said: said = tx; print("  t=%d chỉ dẫn: %s" % [t, tx])
		return gd.next if gd.dist > 1.2 else gd.goal.p
	if gd.red: red_seen += 1
	if a.has("huc") and not gd.red and ph != DayCycle.P.DUSK:  # huc=1: gặp quái là lao vào húc, để đo cú húc và lợi thế của thú
		var best: Enemy = null; var bd := 9.0
		for e in tw.enemies:
			if not e.health.dead and not e.hidden_now and e.flat_dist(pos) < bd: bd = e.flat_dist(pos); best = e
		if best: return best.global_position + (best.global_position - pos).normalized() * 1.5
	var who: String = a.get("who", "thuong"); var home := tw.bag_n() >= Tribe.cap() or (not gd.goal.has("p") and (who == "nhat" or tw.nearest_node("any", pos).is_empty()))
	if who == "thuong": home = home or gd.red
	elif who == "nhat": home = home or tw.cyc.left < 40.0 or gd.red
	if ph == DayCycle.P.DUSK: home = true
	if who == "lo": home = false
	if home: rush = true; return gd._hnext if gd.home_m > 3.0 else tw.shell.tail()
	var pick := w.nearest_material(pos, 3.5)
	if pick and w.clear_line(pos, pick.global_position) and tw.can_gain(pick.id): return pick.global_position
	if not gd.goal.has("p"):
		var n := tw.nearest_node("any", pos); if not n.has("p"): return pos
		var r := gd.path(pos, n.p); return gd.ahead(pos, r) if r.size() > 2 else n.p
	var tx: String = tw.goal_now().get("text", ""); if tx != said: said = tx; print("  t=%d việc: %s (%d m)" % [t, tx, roundi(gd.dist)])
	return gd.next if gd.dist > 1.2 else gd.goal.p

func _o_xay() -> String:  # ô nên bỏ đồ vào theo thứ tự ưu tiên cũ của turtle_guide.gd, "" nếu chưa đủ đồ cho ô nào
	if Tribe.stage() >= 2:  # có dân đi làm rồi hẵng tính việc khác
		for id: String in ["home", "lumber", "quarry"]:
			if Tribe.lv(id) == 0 and Tribe.affordable(id) and tw.has_plot(id): return id
	for id: String in ["home", "lumber", "quarry", "tower", "fence", "store", "pen", "kitchen", "spire", "bench"] if Tribe.lv("bench") >= 3 else ["bench", "tower", "fence", "store", "home", "pen", "lumber", "quarry", "kitchen", "spire"]:
		if tw.has_plot(id) and Tribe.shown(id) and not Tribe.full(id) and Tribe.affordable(id): return id
	return ""

func _screen() -> void:
	var s := g.open
	if s is LevelUpScreen: s._pick(s.ids[0])
	elif s is TurtleTalk: s.next()
	elif s is RouteScreen: s.close(); s.on_pick.call(a.get("route", "safe"))
	elif s is VillagerScreen: s._put("bup", "tower"); s._put("meo", "pen"); s._put("veo", "store"); s._put("gam", "fence"); s.close()
	elif s is NightScreen:
		s.close()
		if ended: return
		if free_to > 0 and Tribe.day() + 1 >= free_to: ended = true; _end(true, "đi tự do 4 ngày"); return
		if a.get("from", "") == "land":
			if Tribe.c() >= Tribe.span() + 5: ended = true; _end(false, "quá số ngày")
			else: s.on_next.call()
			return
		if Tribe.day() >= (int(a.get("days", "5")) if Tribe.stage() == 1 else int(Tribe.d().ch2) + 7) + 4: ended = true; _end(false, "quá số ngày"); return
		s.on_next.call()
	elif s is HunterScreen: s.close(); s.on_pick.call({"nhat": "meo", "tham": "bup"}.get(a.get("who", "thuong"), "roc"))
	elif s is NestScreen: s.close(); s.on_pick.call(a.get("who", "thuong") != "nhat")
	elif s is ChapterScreen and a.get("from", "") == "land":
		if tw.cyc.phase == DayCycle.P.MORNING and Tribe.last_won() < int(a.n): s._go(); return
		s.close(); ended = true; var f := FileAccess.open(LAND % [int(a.n), a.get("who", "thuong")], FileAccess.WRITE); f.store_string(JSON.stringify(Progress.s)); f.close(); _end(true, "hết vùng %s" % a.n)
	elif s is ChapterScreen and a.get("from", "") == "cave" and not Tribe.done2(): s._go()  # màn kết chương 1 lúc chơi tiếp từ hang: đi tiếp, không phải đã xong
	elif s is ChapterScreen:
		s.close(); ended = true
		var f := FileAccess.open(LAND % [2, a.get("who", "thuong")] if Tribe.done2() else KEEP % a.get("who", "thuong"), FileAccess.WRITE); f.store_string(JSON.stringify(Progress.s)); f.close()
		_end(true, "hết chặng %d" % (2 if Tribe.done2() else 1))
	else: s.close()

func _end(win: bool, why: String) -> void:
	print("RUA đồ: %s | mặc %s | kỹ năng %s" % [Progress.s.weapons, Progress.s.gear, Progress.s.skills])
	print("RUA rùa %s | thú %s | ví %d Vỏ Sò %d Ngọc, đã tiêu %d | lực chiến %d" % [Progress.s.tgear, Progress.s.mounts, Progress.have("gold"), Progress.have("gem"), paid, Progress.power()])
	print("RUA làng %s kho %s" % [_lang(), _vi()])
	print("RUA who=%s ngày=%d trễ=%d thua đêm=%d gục=%d đỏ=%d" % [a.get("who", "thuong"), Tribe.day(), late_n, lose_n, Progress.s.stats.deaths, red_seen]); super(win, why)

# ---------------- chụp hình ----------------
func _go_day(d: int, b: Dictionary = {}, fl: Array = []) -> void:  # mở thẳng một buổi sáng với làng cho trước
	if g: g.queue_free(); await wait(0.2)
	Progress.s = SaveStore.fresh(); Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0; Progress.s.tutorial = 2; Progress.s.stats.kills = 9; Progress.s.claimed["tip:dodge"] = true; Progress.s.rua.day = d; Progress.s.wallet.wood = 48; Progress.s.wallet.stone = 40; Progress.s.level = 1 + d
	for id: String in b: Progress.s.rua.build[id] = {"lv": b[id], "paid": {}, "broken": false}
	for f: String in fl + ["tip:dusk", "tip:night", "tip:give", "tip:down", "tip:chop", "tip:teal", "tip:red", "tip:bell"]: Progress.s.rua.flags[f] = true
	if b.has("bench"): Progress.s.weapons["spear"] = 1; Progress._fit()
	_start(); await wait(0.5)
	while g.open: g.open.close(); await wait(0.1)
	await wait(1.0)

func _cave(c: int, b: Dictionary = {}, fl: Array = []) -> void:
	await _go_day(5 + c, b, ["bup", "won", "heart"] + (["meo"] if c > 4 else []) + fl)
	if int(Tribe.d().get("ch2", 0)) != 6: Tribe.d()["ch2"] = 6; Tribe.d().flags["ch2"] = true; g.queue_free(); await wait(0.2); _start(); await wait(0.5); while g.open: g.open.close(); await wait(0.1)
	await wait(0.6)

func _rich() -> void:  # đủ đồ để xem các màn
	await _cave(6, {"bench": 3, "tower": 2, "store": 2, "fence": 2, "pen": 3}, ["won2"]); Progress.s.rua.nights = 6; Progress.s.wallet.gold = 640; Progress.s.wallet.gem = 45; Progress.s.wallet.wood = 200; Progress.s.wallet.stone = 200
	for id: String in Data.weapons.fam_order: Progress.grant_weapon(id); Progress.s.weapons[id] = 24
	Progress.s.gear = {"hat": 20, "body": 18, "boots": 11, "neck": 24}; Progress.stats_changed.emit()
	Progress.new_mounts(); Progress.s.sp = 3; Progress.s.skills["rain"] = 3; Progress.s.tgear = {"back_catapult": 2, "feet_spike": 1, "shell_spike": 1, "head_horn": 1}; Progress.s.tworn = {"shell": "shell_spike", "head": "head_horn", "feet": "feet_spike", "back": "back_catapult"}; g.hud._loot.clear(); await wait(0.3)
func _shop_end(q: String) -> void:
	(g.open.body.get_parent() as ScrollContainer).scroll_vertical = 9999; await wait(0.2); await snap("c_%s_b" % q); g.open.close(); await wait(0.1)

func _shots() -> void:
	set_physics_process(false); var part: String = a.get("part", "all")
	match part:
		"thu":  # cự thú: con=<mã>; làng đủ nhà, sáng, sát từng chỗ, xuống đất, hoàng hôn, đêm
			await _rich(); var con: String = a.get("con", "mammoth"); for id: String in Data.buildings.items: Tribe.d().build[id] = {"lv": 2, "paid": {}, "broken": false}
			await wait(0.6); while g.open: g.open.close(); await wait(0.1)
			g.show_screen("turtle"); await wait(0.5); await snap("%s_0_man" % con); g.open._move(con); await wait(0.35); g.hud._loot.clear(); await wait(0.75); await snap("%s_1_toan" % con); await wait(2.6); print("CON ", tw._bid, " o ", tw._plots.size(), " qua ", tw._gb.keys())
			var bu: String = a.get("buoi", "sang")
			if bu == "sang":
				var spots := {"giua": tw.spot("mid", Vector3(0, 0, 2.2)), "leu": tw.spot("guard", Vector3(0, 0, -2.6)), "loi": tw.spot("inn", Vector3(0, 0, 5))}
				for k: String in spots: tw.player.global_position = tw.BACK + spots[k]; tw._snap_cam(); await wait(0.5); await snap("%s_2_%s" % [con, k])
				for q: Dictionary in tw._plots:  # từ lối xuống phải đi tới được từng ô
					var r: PackedVector3Array = PackedVector3Array(tw.guide.path(tw.BACK + tw.spot("inn", Vector3.ZERO), tw.plot_pos(q.id))); var e := r[-1].distance_to(tw.plot_pos(q.id)) if r.size() else 99.0; print("DUONG ", q.id, " ", r.size(), " cach ", snappedf(e, 0.01))
			elif bu == "ngay":
				Tribe.d().hunter = "roc"; Tribe.d().route = "safe"; tw.leave(); await wait(2.4); while g.open: g.open.close(); await wait(0.1)
				tw.player.health.immune = true; tw._clear_enemies(); tw._pack_t = 99.0; await wait(0.6); await snap("%s_3_dat" % con)
				for q: Array in [["hong", Vector3(-9.5, 0, 2.0)], ["dau", Vector3(-7.0, 0, -9.0)]]: tw.player.global_position = tw.shell.global_position + q[1]; tw._snap_cam(); await wait(0.6); await snap("%s_3_%s" % [con, q[0]])
				tw.player.global_position = tw.shell.tail() + Vector3(0, 0, 6.0); tw._off = true; await wait(0.3); var lim := 200
				while tw.at == "hunt" and lim > 0: lim -= 1; tw.player.global_position += (tw.shell.tail() - tw.player.global_position).limit_length(0.12); await get_tree().physics_frame
				await wait(1.2); print("LEN ", tw.at, " con ", lim); if tw.at == "hunt": tw.board(); await wait(1.0)
			else:
				tw.begin_night(); await wait(0.2); tw.waves.clear(); while g.open: g.open.close(); await wait(0.1)
				for d: String in ["W", "E", "S"]: tw._spawn_wave({"kind": "rock_lizard", "dir": d, "i": 0})
				tw.player.global_position = tw.BACK + tw.spot("mid", Vector3(0, 0, 2)); await wait(1.0); await snap("%s_4_leo" % con); await wait(5.0); await snap("%s_4_dem" % con)
				for e: Enemy in tw.enemies: print("QUAI ", (e as NightEnemy).gate, " ", (e.global_position - tw.BACK).snappedf(0.1), " an ", e.hidden_now, " cach leu ", snappedf(e.flat_dist(tw.tent.global_position), 0.1))
			return get_tree().quit()
		"skien":  # ghép vũ khí và bốn sự kiện: buoi=ghep|trader|ruin|ash|moon|don
			Progress.s = SaveStore.validate(BeastTry.make(3)); Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0; Progress.s.rua.hunter = "roc"; Progress.s.rua.day = int(BeastTry.START[2]) + 2; Progress.s.rua.flags.erase("heart3"); Progress.s.rua.event = {"day": Progress.s.rua.day, "kind": a.buoi if a.buoi not in ["ghep", "don"] else "ash", "got": []}
			for id: String in Data.weapons.fam_order: Progress.s.weapons[id] = 23
			Progress.s.wallet.gold = 300; Progress.s.wallet.wood = 200; Progress.s.wallet.stone = 200; _start(); await wait(1.0); while g.open: g.open.close(); await wait(0.1)
			if a.buoi == "ghep":  # màn Tiến hoá: trước, chưa hạ trùm, sau khi lên bậc, loại chưa có
				Tribe.d().flags["veo"] = true; Progress.s.weapons = {"sling": 40, "spear": 30, "bow": 50, "xbow": 21, "rang": 7}; Progress._fit(); Progress.s.wallet.core = 20; await wait(3.0); tw.player.global_position = tw.plot_pos("bench"); await wait(1.2); await snap("e_ban"); g.show_screen("evolve"); await wait(0.5); await snap("e_th0"); var s: EvolveScreen = g.open; s._evolve(); await wait(0.8); await snap("e_th1")
				s._choose("bow"); await wait(0.2); (s.find_child("tien_hoa", true, false) as Button).pressed.emit(); await wait(0.3); await snap("e_th2"); s._choose("blow"); await wait(0.3); await snap("e_th3"); s._choose("rang"); await wait(0.3); await snap("e_th4"); s.close(); await wait(0.2); KitScreen.sub = "wp"; g.show_screen("hero"); await wait(0.5); await snap("e_nv0"); (g.open as KitScreen)._info("wp", "spear"); await wait(0.4); await snap("e_nv1"); KitScreen.sub = "skill"; (g.open as KitScreen).shut_pop(); g.open.rebuild(); await wait(0.4); await snap("e_nv2")
			elif a.buoi == "moon":
				Tribe.d().route = ""; tw.leave(); await wait(0.8); await snap("e_moon0"); g.open.close(); await wait(0.2); tw.player.health.immune = true; tw.begin_night(); await wait(1.4); await snap("e_moon1"); await wait(1.0); await snap("e_moon2"); await wait(6.0); await snap("e_moon3")
			else:
				Tribe.d().route = ""; tw.leave(); await wait(0.8); await snap("e_%s0" % a.buoi); g.open.close(); await wait(0.2); Tribe.d().route = "safe"; tw.leave(); await wait(3.0); while g.open: g.open.close(); await wait(0.1)
				tw.player.health.immune = true
				if a.buoi == "don":
					tw._clear_enemies(); tw._clusters.clear(); tw.hazard.t = 999.0; tw.player.skill_left = 999.0; var c := Vector3(10, 0, 0)
					for id: String in ["rang", "bow"]:
						tw._clear_enemies(); tw.player.global_position = c + Vector3(0, 0, 4.5); tw._snap_cam(); Progress.s.equipped = [id]; tw.player._held.carry([id])
						for i in 5: var e: Enemy = tw.spawn("basalt_beetle", c + Vector3(i * 1.4 - 2.8, 0, -1.0 if i % 2 else 0.0)); e.set_physics_process(false); e.health.max_hp = 9000; e.health.hp = 9000
						await wait(0.5); await snap("e_%s_a" % id); await wait(0.7); await snap("e_%s_b" % id); await wait(0.4); await snap("e_%s_c" % id)
				elif a.buoi == "ash": tw.hazard.t = 0.01; await wait(1.0); await snap("e_ash1"); await wait(0.8); await snap("e_ash2")
				else:
					tw.player.global_position = tw.special_pos(a.buoi) + Vector3(0, 0, 5.0); tw._snap_cam(); await wait(1.0); await snap("e_%s1" % a.buoi); tw._clear_enemies(); tw.player.global_position = tw.special_pos(a.buoi) + Vector3(0, 0, 1.2); await wait(0.9); await snap("e_%s2" % a.buoi)
		"vung":  # vùng mới: n=3|4|5; buoi=san (đất săn, than rơi), dem (trùm), man (gặp cự thú, tab, bản đồ, sắp nhà)
			var n := int(a.n); Progress.s = SaveStore.validate(BeastTry.make(n)); Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0; Progress.s.rua.hunter = "roc"; Progress.s.rua.route = "safe"
			if a.buoi == "san": Progress.s.rua.day = int(BeastTry.START[n - 1]) + int(a.get("c", "2")) - 1; Progress.s.rua.flags.erase("heart%d" % n)
			_start(); await wait(1.0); while g.open: g.open.close(); await wait(0.1)
			match a.buoi:
				"san":
					await wait(2.6); await snap("v%d_lang" % n); Tribe.d().route = "safe"; tw.leave(); await wait(2.4); while g.open: g.open.close(); await wait(0.1)
					tw.player.health.immune = true; await wait(1.2); await snap("v%d_dat" % n); if tw._clusters.size() > 0: var ce: Array = tw.def.clusters[0].center; tw.player.global_position = Vector3(ce[0], 0, ce[1] + 4.0); tw._snap_cam(); await wait(0.6)
					if tw.hazard: tw.hazard.t = 0.01
					await wait(1.0); await snap("v%d_bao" % n); await wait(1.0); await snap("v%d_no" % n); tw.player.global_position = Vector3(-14, 0, -14); tw._snap_cam(); await wait(1.0); await snap("v%d_goc" % n)
				"thu":
					g.show_screen("turtle"); await wait(0.8); await snap("t%d_dan" % n)
					for q: String in Data.beasts.order: g.open._who(q); await wait(0.6); await snap("t%d_%s" % [n, q])
					g.open.gear = true; g.open.rebuild(); await wait(0.6); await snap("t%d_do" % n)
				"dem":
					tw.begin_night(); await wait(0.4); while g.open: g.open.close(); await wait(0.1)
					tw.player.health.immune = true; await wait(4.5); await snap("v%d_trum" % n); for i in 5: await wait(1.6); await snap("v%d_trum%d" % [n, i])
				_:
					Tribe.won(); Tribe.d().flags["gum"] = "keep"; g._chapter(); for i in 6:
						await wait(0.7); await snap("v%d_noi%d" % [n, i]); if g.open is ChapterScreen: break
						if g.open is NestScreen: g.open.close(); g.open.on_pick.call(true)
						elif g.open: g.open.close()
					if g.open is ChapterScreen: await wait(0.8); await snap("v%d_gap" % n); g.open._go()
					await wait(2.6); await snap("v%d_sang" % n); for i in 6:
						if g.open is LayScreen: break
						if g.open: g.open.close()
						await wait(0.4)
					await snap("v%d_sap" % n); while g.open: g.open.close(); await wait(0.1)
					g.show_screen("turtle"); await wait(0.5); await snap("v%d_dan" % n); g.open._who("pangolin"); await wait(0.4); await snap("v%d_the" % n); g.open._who("deer"); await wait(0.4); await snap("v%d_the2" % n); await _shop_end("dan"); g.show_screen("map"); await wait(0.6); await snap("v%d_map" % n)
			return get_tree().quit()
		"bay":  # đồ nhặt được bay lên góc phải trên
			await _rich(); Tribe.d().hunter = "roc"; Tribe.d().route = "safe"; await wait(3.4); g.hud._loot.clear(); await snap("y_lang"); tw.leave(); await wait(2.2)
			while g.open: g.open.close(); await wait(0.1)
			if tw.at != "hunt": tw.leave(); await wait(2.4)
			print("Y ", tw.at, " ", g.open); tw.player.health.immune = true; tw._clear_enemies(); g.hud._loot.clear(); await wait(0.8); tw.gain("wood", 5); Progress.add_item("gold", 3)
			for i in 5: await wait(0.12); await snap("y_bay%d" % i)
			tw.gain("stone", 4); await wait(0.3); await snap("y_da"); await wait(0.9); await snap("y_xong"); g._first = "mount"; Progress.s.sp = 3; g.show_screen("hero"); await wait(0.6); await snap("y_so"); g.open.close()
		"toi":  # hoàng hôn rồi ban đêm
			await _rich(); Tribe.d().hunter = "roc"; Tribe.d().route = "safe"; await wait(1.0); tw.leave(); await wait(2.2); tw.player.health.immune = true; tw.cyc.left = 0.02; await wait(1.5); await snap("y_hoang"); tw.player.global_position = tw.shell.tail() + Vector3(0, 0, 1.0); await wait(1.5); while g.open: g.open.close(); await wait(0.1)
			if tw.cyc.phase != DayCycle.P.NIGHT: tw.begin_night()
			await wait(6.0); await snap("y_dem")
		"dan":  # thẻ dân làng: một người ngày đầu, rồi đông người ở chặng 2
			await _go_day(4, {"bench": 1, "store": 1, "tower": 1}); Tribe.d().flags["bup"] = true; while g.open: g.open.close(); await wait(0.1)
			g.show_screen("villager"); await wait(0.6); await snap("d_1"); g.open.close(); await wait(0.1)
			await _cave(5, {"bench": 3, "store": 2, "tower": 2, "fence": 1, "pen": 2, "lumber": 1, "quarry": 1}, ["bup", "meo"]); while g.open: g.open.close(); await wait(0.1)
			g.show_screen("villager"); await wait(0.6); await snap("d_2"); g.open.who = "roc"; g.open.rebuild(); await wait(0.5); await snap("d_3"); g.open.close()
		"qc":  # các nút có quảng cáo
			await _rich(); await wait(1.0); while g.open: g.open.close(); await wait(0.1)
			tw.dropped = 8; tw.crew_got = {"wood": 12, "stone": 9}; tw.pay = {"gold": 33}; g._night(true, false); await wait(0.6); await snap("a_thang"); g.open.close(); g._night(false, false); await wait(0.6); await snap("a_thua"); g.open.close(); g._first = "chest"; g.show_screen("shop"); await wait(0.6); await snap("a_ruong")
		"qua":  # nhận quà trong thẻ nhiệm vụ và thẻ bảy đêm: hình bay phải nằm trên thẻ
			await _rich(); await wait(1.0); while g.open: g.open.close(); await wait(0.1)
			Tribe.d().erase("mis"); for q: Dictionary in Tasks.list(): Tasks.add(q.id, Tasks.goal(q))
			Tribe.d().nights = 6
			for n: String in ["tasks", "event"]:
				g.show_screen(n); await wait(0.6); var b: Button = g.open.find_child("take_all" if n == "tasks" else "night_4", true, false)
				if b == null: print("KHONG CO NUT ", n); continue
				var mp := b.get_global_rect().get_center(); var hh: TurtleHud = g.hud; hh._air.clear(); Screen.tap = mp; b.pressed.emit(); var lim := 60
				while hh._air.is_empty() and lim > 0: lim -= 1; await get_tree().process_frame
				await get_tree().process_frame; hh.set_process(false)
				for i in 2:
					for q: Array in hh._air: q[2] = [0.24, 0.44][i] + 0.03 * (hh._air.find(q) % 5)
					hh._fly.queue_redraw(); await get_tree().process_frame; await snap("g_%s_%d" % [n, i])
				hh.set_process(true); g.open.close(); await wait(0.3)
		"chu":  # ngày đầu không có dải chữ hướng dẫn; dòng báo, tiêu đề lớn nằm giữa hai cột nút
			await _rich(); await wait(1.0); while g.open: g.open.close(); await wait(0.1)
			g.hud._coach._step = 1; Progress.s.tutorial = 1; await wait(1.5); await snap("c_0"); tw.hint.emit("Còn thiếu 24 gỗ và 18 đá để nâng Lều trưởng"); await wait(0.4); await snap("c_1"); tw.banner.emit("Đã sửa bàn chế tạo · Cấp 3", "Mở thêm đồ mới, chế nhanh hơn và rẻ hơn một phần tư"); await wait(0.5); await snap("c_2")
			await wait(3.5)
			for i in 2:  # nhân vật đứng dưới cột nút: cột mờ đi, tên công trình nằm ngoài cột
				var ra: SideRail = g.hud._rails[i]; var sp := ra.box().get_center() / (g.hud.size / get_viewport().get_visible_rect().size); var o := tw.cam.project_ray_origin(sp); var d := tw.cam.project_ray_normal(sp); var h := o + d * ((tw.BACK.y - o.y) / d.y)
				var best: Dictionary = {}
				for q: Dictionary in tw._plots:
					if q.ring.visible and not Tribe.locked(q.id) and (best.is_empty() or tw.plot_pos(q.id).distance_to(h) < tw.plot_pos(best.id).distance_to(h)): best = q
				tw.player.global_position = tw.plot_pos(best.id); await wait(0.9); print("O ", best.id); await snap("c_%d" % (3 + i))
		"chat_go", "chat_da", "chat_hang", "chat_dan":  # chặt cây, đập đá, đá trong hang, dân làng làm việc: chuỗi khung hình liền nhau
			var hang := part == "chat_hang"; await _go_day(6 if hang else 3, {"bench": 2, "lumber": 1, "quarry": 1, "home": 2}, ["bup", "won", "heart"] if hang else ["bup"]); Progress.s.rua.route = "safe"; tw.leave(); await wait(1.2); tw.player.health.immune = true; tw.player.skill_left = 99.0
			if part == "chat_dan":
				await wait(1.5); print("DAN LANG ", tw.crew.size(), " cho lam ", tw.work.size())
				var c: Worker = tw.crew[int(OS.get_environment("DAN"))]; c.position = c.spot.p + Vector3(0.95, 0, 0.35); c.reset_physics_interpolation(); g.hud._toasts.visible = false; tw.guide.visible = false; tw._pack_t = 99.0
				tw.player.global_position = c.position + Vector3(-2.6, 0, 1.6); tw._snap_cam(); tw._clear_enemies(); await wait(0.6)
				Engine.time_scale = 0.25
				for i in 8: await wait(0.12); await snap("h_%02d" % i)
				Engine.time_scale = 1.0; return get_tree().quit()
			var kind := "wood" if part == "chat_go" else "stone"; var l := tw._nodes.filter(func(q: Dictionary) -> bool: return q.kind == kind); var n: Dictionary = l[0]; tw.player.global_position = n.p + Vector3(-4.0, 0, 2.6); await wait(3.0); tw._clear_enemies(); tw._pack_t = 99.0; g.hud._toasts.visible = false; tw.guide.visible = false
			tw.player.global_position = n.p + Vector3(-1.2, 0, 0.9); tw._snap_cam(); Engine.time_scale = 0.25
			for i in 24: await wait(0.085); await snap("h_%02d" % i)
			Engine.time_scale = 1.0; await wait(0.8); await snap("h_99"); return get_tree().quit()
		"doi":  # đổi tab: chụp liền các khung ngay sau khi bấm để tìm chỗ chớp; rồi chạm vũ khí, kỹ năng
			await _rich(); await wait(1.0)
			while g.open: g.open.close(); await wait(0.1)
			g.show_screen("profile"); await wait(0.5); await snap("p_0"); g._switch("settings")
			for i in 4: await snap("p_%d" % (i + 1))
			g._switch("profile"); for i in 3: await snap("q_%d" % i)
			g.open.close(); await wait(0.3); g.hud._use(1); await wait(0.12); g.hud._use(0); await wait(0.1); await snap("u_0"); await wait(0.4); await snap("u_1")
		"troi":  # bốn lần chuyển buổi, mỗi lần dừng hình ở vài mốc để xem
			await _rich(); Tribe.d().hunter = "roc"; Tribe.d().route = "safe"; await wait(1.0)
			while g.open: g.open.close(); await wait(0.1)
			await _sky("sang_ngay", func() -> void: tw.leave(), [0.3, 0.6]); tw.player.health.immune = true; await wait(0.6)
			await _sky("ngay_hoang", func() -> void: tw.cyc.left = 0.02, [0.25, 0.5, 0.75]); tw.player.global_position = tw.shell.tail() + Vector3(0, 0, 1.0); await _sky("hoang_dem", func() -> void: tw.board(), [0.22, 0.42, 0.6, 0.78])
			await wait(1.0); while g.open: g.open.close(); await wait(0.1)
			await _sky("dem_sang", func() -> void: tw.end_night(true), [0.2, 0.4, 0.55, 0.72]); await wait(2.5); await snap("k_ket_qua")
		"map":  # màn Bản đồ ở ba thời điểm, màn Cự thú và Nhân vật không có ô tiền
			for q: Array in [[4, 0], [0, 3], [0, 9]]:
				if q[0] > 0: await _go_day(q[0], {"bench": 1})
				else: await _cave(q[1] if q[1] < 9 else 8, {"bench": 3, "store": 2}, ["won2", "heart2"] if q[1] == 9 else [])
				while g.open: g.open.close(); await wait(0.1)
				g.show_screen("journey"); await wait(0.8); await snap("m_%d_%d" % [q[0], q[1]])
				if q[1] == 3: g.open._scroll(0.0); await wait(0.2); await snap("m_tren"); g.open._scroll(1200.0); await wait(0.2); await snap("m_giua"); g.open._scroll(9999.0); await wait(0.2); await snap("m_duoi"); g.open.close(); await wait(0.1); g.show_screen("turtle"); await wait(0.6); await snap("m_linhvat"); g.open.close(); await wait(0.1); ShopScreen.sub = "day"; g.show_screen("shop"); await wait(0.6); await snap("m_shop")
				g.open.close(); await wait(0.1)
		"cot":  # hai cột nút, nhiệm vụ, sự kiện, ưu đãi
			await _rich(); Tribe.d().hunter = "roc"; Tribe.d().route = "safe"; Tribe.d().nights = 10; Tribe.d().erase("mis"); Tribe.d().erase("eve"); var tl := Tasks.list(); Tasks.add(tl[0].id, 99); Tasks.add(tl[1].id, 12); await wait(3.4); g.hud._loot.clear(); await wait(0.6); await snap("t_lang")
			Progress.s.xp = 700; Progress.s.level = 4; await wait(0.6); await snap("t_cap4"); Progress.s.level = 128; await wait(0.6); await snap("t_cap128")
			for ra: SideRail in g.hud._rails: ra._roll(0.5)
			await snap("t_nua")
			for ra: SideRail in g.hud._rails: ra._flip()
			await wait(0.6); await snap("t_thu")
			for ra: SideRail in g.hud._rails: ra._flip()
			Tasks.night_take(0)
			for q: String in ["tasks", "event", "offer", "profile", "settings", "shop"]: g.show_screen(q); await wait(0.6); await snap("t_" + q); g.open.close(); await wait(0.1)
		"thoai":  # khung thoại Cụ Rùa, thanh kinh nghiệm trên HUD và trong Hồ sơ
			await _rich(); Progress.s.xp = 466; Progress.s.level = 9; await wait(3.4); g.hud._loot.clear(); await wait(0.6); await snap("th_hud")
			g.show_screen("profile"); await wait(0.6); await snap("th_ho_so"); g.open.close(); await wait(0.1)
			var tk := TurtleTalk.new(); tk.lines = [["turtle", "Hang Pha Lê đây rồi. Tối lắm, cháu nhớ bám theo ánh pha lê mà đi."], ["chief", "Đi cẩn thận nhé."]]; g._show(tk); await wait(0.6); await snap("th_rua"); tk.next(); await wait(0.4); await snap("th_truong")
		"bao":  # bao đồ ở mép phải: nửa bao, đầy bao, ban đêm
			await _rich(); Tribe.d().hunter = "roc"; Tribe.d().route = "safe"; tw.leave(); await wait(2.2); tw.player.health.immune = true; tw.bag = {"wood": Tribe.cap() / 3, "stone": Tribe.cap() / 3}; await wait(1.2); await snap("b_nua"); tw.bag = {"wood": Tribe.cap(), "stone": 0}; await wait(1.6); await snap("b_day")
		"new":
			_start(); await wait(0.8); await snap("02_thoai"); while g.open: g.open.close(); await wait(0.1)
			await wait(0.6); await snap("03_lung_rua"); await wait(1.5); await snap("04_lung_rua2"); Progress.s.tutorial = 2; g.hud._coach._step = 2; tw.leave(); await wait(1.6); await snap("05_xuong_dat"); tw.player.global_position = Vector3(30.5, 0, 26); await wait(1.0); await snap("06_san"); tw.player.global_position = Vector3(31.6, 0, 19); await wait(1.0); await snap("07_go")
		"day":
			await _go_day(2, {"bench": 1}); await snap("10_sang2"); tw.leave(); await wait(1.5); tw.player.global_position = Vector3(3, 0, 5.2); await wait(1.2); await snap("11_mo_da"); tw.player.global_position = Vector3(31, 0, 40 - 18 * 0.7); await wait(0.6); await snap("12_canh_rua"); tw.cyc.left = 0.02; await wait(1.6); await snap("13_hoang_hon"); tw.player.global_position = tw.shell.tail() + Vector3(-3, 0, 5.0); await wait(1.0); await snap("14_duoi_theo"); tw.player.global_position = Vector3(10, 0, 10); await wait(0.8); await snap("15_mui_ten_do"); tw.cyc.left = 0.02; await wait(0.9); await snap("16_chim")
		"night":
			await _go_day(3, {"bench": 1, "store": 1, "tower": 1, "fence": 1}); await snap("20_lang1"); tw.begin_night(); tw.night_t = 0.0; await wait(1.6); await snap("21_dem"); await wait(1.2); await snap("22_leo"); await wait(2.5); await snap("23_danh"); tw.night_t = 19.5; await wait(3.0); await snap("24_dong"); await wait(3.0); await snap("25_dong2")
		"night4":
			await _go_day(4, {"bench": 2, "store": 2, "tower": 2, "fence": 2}, ["bup"]); await snap("30_lang2"); Tribe.assign("bup", "tower"); tw._place_bup(); await wait(0.4); await snap("31_bup_choi"); tw.begin_night(); tw.night_t = 8.5; await wait(5.0); await snap("32_khi"); tw.night_t = 24.0; await wait(3.5); await snap("33_duoi")
		"boss":
			await _go_day(5, {"bench": 3, "store": 3, "tower": 3, "fence": 3}, ["bup", "heart"]); await snap("40_lang3"); Tribe.assign("bup", "tower"); tw._place_bup(); tw.begin_night(); await wait(0.2); await snap("41_thoai_trum"); while g.open: g.open.close(); await wait(0.1)
			tw.night_t = 1.0; await wait(2.0); await snap("42_trum_leo")
			for i in 5: await wait(1.7); tw.player.health.hp = tw.player.health.max_hp; await snap("43_trum_%d" % i)
			tw.boss.health.hit(9999, 1.0, 1.0, false); await wait(3.4); await snap("44_an_da_tim"); while g.open is TurtleTalk: g.open.close(); await wait(0.2)
			await wait(0.3); await snap("45_het_chang")
		"ui":
			await _go_day(4, {"bench": 2, "store": 1, "tower": 1}, ["bup"])
			for n: String in ["journey", "village", "villager", "hero", "settings"]: g.show_screen(n); await wait(0.4); await snap("5_" + n); g.open.close(); await wait(0.1)
			(g as TurtleMain)._route(); await wait(0.4); await snap("5_route"); g.open.close(); await wait(0.1); (g as TurtleMain)._night(false, false); await wait(0.4); await snap("5_thua"); g.open.close(); await wait(0.1); (g as TurtleMain)._night(true, false); await wait(0.4); await snap("5_thang")
		"hang", "hang2", "hang3":  # Hang Pha Lê: từng kiểu màu, quái, dân làm việc
			for c: int in ({"hang": [1, 2, 3], "hang2": [4, 5], "hang3": [8]}[part]):
				await _cave(c, {"bench": 4, "store": 3, "tower": 4, "fence": 3, "home": 3, "lumber": 2, "quarry": 2, "pen": 2}); tw.leave(); await wait(1.3); while g.open: g.open.close(); await wait(0.1)
				Tribe.d()["hunter"] = "roc"; Tribe.d().route = "safe" if Tribe.needs_route() else ""
				if tw.at != "hunt": tw.leave(); await wait(1.5); while g.open: g.open.close(); await wait(0.1)
				await snap("h%d_a" % c); tw.player.global_position = ZoneBuilder.v3(tw.def.paths[0][2]); await wait(0.9); await snap("h%d_b" % c); tw.player.global_position = ZoneBuilder.v3(tw.def.clusters[0].center) + Vector3(2.5, 0, 2.5); await wait(0.7); await snap("h%d_c" % c)
				for k: String in ["nest", "heart"]: if tw._special.has(k): tw.player.global_position = tw.special_pos(k) + Vector3(3.4, 0, 2.6); await wait(0.6); await snap("h%d_%s" % [c, k])
				if is_instance_valid(tw._cage): tw.player.global_position = tw.cage_pos() + Vector3(4, 0, 4); await wait(0.7); await snap("h%d_long" % c)
				tw.player.health.immune = true; tw.player.global_position = Vector3(31.5, 0, tw.shell.tail().z + 3.0); await wait(4.0); await snap("h%d_dan" % c); await wait(2.5); await snap("h%d_dan2" % c)
		"lung2":  # lưng rùa rộng, mỗi công trình cấp 4 và 5
			for l: int in [1, 4, 5]:
				var b := {}; for id: String in Data.buildings.order: b[id] = l if l > 1 or not id in ["bench", "store", "tower", "fence"] else 3
				await _cave(3 if l < 5 else 9, b, ["won2", "heart2"] if l == 5 else []); if l == 5: Tribe.d().flags["nest"] = "keep"; tw._place_bup()
				g.hud._loot.clear(); await wait(0.6); await snap("l%d_giua" % l)
				for q: Array in [["bac", Vector3(0, 0, -5.5)], ["nam", Vector3(0, 0, 7.0)]]: tw.player.global_position = TurtleWorld.BACK + q[1]; await wait(1.0); await snap("l%d_%s" % [l, q[0]])
		"trum2":
			await _cave(8, {"bench": 5, "store": 5, "tower": 5, "fence": 5, "home": 4, "pen": 3}, ["heart2"]); tw.begin_night(); await wait(0.3); await snap("t0_thoai"); while g.open: g.open.close(); await wait(0.1)
			tw.night_t = 1.0; tw.player.health.immune = true; await wait(1.6)
			for i in 9: await wait(1.0); await snap("t%d" % (i + 1))
			tw.boss.health.hit(99999, 1.0, 1.0, false); await wait(3.6); while g.open is TurtleTalk: g.open.close(); await wait(0.2)
			await wait(0.3); await snap("t_het_chang")
		"cuoi":  # cưỡi thú, Bụp và Mèo đi săn
			for q: Array in [[3, "roc"], [6, "bup"], [6, "meo"]]:
				await _cave(q[0], {"bench": 4, "store": 3, "tower": 4, "fence": 3, "pen": 2}); if q[1] != "roc": tw.pick_hunter(q[1])
				Tribe.d().hunter = q[1]; Tribe.d().route = "safe"; tw.leave(); await wait(1.3); tw.player.health.immune = true; tw.player.global_position = ZoneBuilder.v3(tw.def.clusters[0].center) + Vector3(1.5, 0, 2.0); await wait(0.5); tw.player.use_skill()
				for i in 4: await wait(0.25); await snap("c_%s_%d" % [q[1], i])
		"ui2":
			await _cave(6, {"bench": 4, "store": 4, "tower": 3, "fence": 3, "home": 3, "lumber": 2, "quarry": 2, "pen": 1}); Tribe.assign("bup", "tower"); Tribe.assign("meo", "pen")
			for n: String in ["journey", "village", "villager"]: g.show_screen(n); await wait(0.4); await snap("u_" + n); g.open.close(); await wait(0.1)
			tw.crew_got = {"wood": 24, "stone": 18}; tw.dropped = 7
			for q: Array in [["doi", (g as TurtleMain)._hunter], ["o", (g as TurtleMain)._nest], ["loi", (g as TurtleMain)._route], ["thang", (g as TurtleMain)._night.bind(true, false)], ["thua", (g as TurtleMain)._night.bind(false, false)]]: q[1].call(); await wait(0.4); await snap("u_" + q[0]); g.open.close(); await wait(0.1)
			Services.show_rewarded("double"); await wait(0.5); await snap("u_qc"); await wait(3.0)
			await _cave(2, {"bench": 3}); tw.leave(); await wait(0.5); while g.open: g.open.close(); await wait(0.1)
			Tribe.d().route = "safe"; tw.leave(); await wait(1.2); tw.cyc.left = 0.01; await wait(0.8); await snap("u_cho")
		"vung", "vung2":  # từng vùng đất và cảnh đánh
			for q: Array in ([[2, ""], [3, "safe"], [3, "danger"], [4, ""]] if part == "vung" else [[5, ""], [6, "safe"], [7, "safe"], [7, "danger"]]):
				await _go_day(q[0], {"bench": 2}, ["bup", "won", "heart"] if q[0] > 5 else (["bup"] if q[0] > 3 else [])); Progress.s.rua.route = q[1]; tw.leave(); await wait(1.2)
				var c: Array = tw.def.clusters[1].center; tw.player.health.immune = true; tw.player.global_position = Vector3(c[0], 0, c[1] + 3.0); tw.player.skill_left = 99.0; tw._snap_cam(); await wait(1.3); await snap("90_%d%s_a" % [q[0], q[1]])
		"danh":  # chuỗi khung hình liên tiếp lúc đánh
			await _go_day(3, {"bench": 3}); Progress.s.rua.route = "danger"; tw.leave(); await wait(1.4); tw.player.health.immune = true; tw._clear_enemies(); tw.player.skill_left = 99.0; await wait(1.6); tw.player.global_position = Vector3(12, 0, 24); tw._snap_cam()
			for i in 5: tw.spawn("rock_lizard", Vector3(10.0 + i * 1.1, 0, 20.5 - (i % 2)))
			for i in 16: await wait(0.07); await snap("95_%02d" % i)
		"o":  # ô đất trong làng: xa, gần, đang góp, thiếu đồ, hỏng, dòng nhắc dài
			await _go_day(5, {"bench": 2, "tower": 2, "fence": 2}, ["bup"]); Progress.s.wallet.wood = 5; Progress.s.wallet.stone = 11; Progress.s.rua.build["store"] = {"lv": 0, "paid": {"wood": 10, "stone": 10}, "broken": false}; Progress.s.rua.build.tower.paid = {"wood": 2}
			Progress.s.rua.flags.erase("tip:bell"); tw.cyc.start(DayCycle.P.DAY); tw.cyc.left = 52.0; tw._show_built(); tw.player.global_position = TurtleWorld.BACK + Vector3(-0.9, 0, 2.0); await wait(1.4); await snap("70_giua")
			tw.player.global_position = tw.plot_pos("tower") + Vector3(1.6, 0, 0.3); await wait(0.9); await snap("71_canh_choi"); tw.player.global_position = tw.plot_pos("bench") + Vector3(1.5, 0, 0.2); await wait(0.9); await snap("72_canh_ban"); tw.player.global_position = tw.plot_pos("fence") + Vector3(-1.6, 0, 0.4); await wait(0.9); await snap("73_canh_rao")
			tw.player.global_position = tw.plot_pos("store"); await wait(0.75); await snap("74_dang_gop"); await wait(1.2); await snap("75_xong"); tw.player.global_position = TurtleWorld.BACK + Vector3(0.6, 0, 4.6); await wait(2.6); await snap("76_duoi")
		"cap":  # ba cấp cạnh nhau
			for i in [1, 2, 3]: await _go_day(4, {"bench": i, "tower": i, "store": i, "fence": i}); tw.player.global_position = TurtleWorld.BACK + Vector3(0, 0, 3.6); await wait(1.6); await snap("50_cap%d" % i)
		"tab":  # số gọn, dấu cộng, màn Nhân vật; bấm tab liên tục rồi so từng khung xem có chớp
			await _rich(); await wait(1.0)
			while g.open: g.open.close(); await wait(0.1)
			Progress.s.wallet.gold = 1134; Progress.s.wallet.gem = 15300; Progress.s.wallet.wood = 240000; Progress.s.wallet.stone = 15000000; await wait(0.4); await snap("a_hud"); g.show_screen("hero"); await wait(0.6); await snap("b_mo")
			for i in (4 if OS.get_environment("O") == "" else 24): g.open._to(["gear", "mount", "skin", "wp"][i % 4]); await snap("c_%02d" % i)
			g._switch("shop"); await wait(0.4); await snap("d_shop"); g._switch("topup"); await wait(0.4); await snap("e_nap"); g._switch("village"); await wait(0.4); await snap("f_lang"); g._switch("turtle"); await wait(0.6); await snap("g_rua")
			g.open._tap("head", ""); await snap("g_rua2"); g._switch("profile"); await wait(0.5); await snap("h_hoso"); return get_tree().quit()
		"khai":  # cây đá khai thác được so với cây đá trang trí: D=ngày, đứng gần một mỏ gỗ rồi một mỏ đá
			var dd := int(OS.get_environment("D")); await _go_day(dd, {"bench": 2}, ["bup", "won", "heart"] + (["meo", "won2"] if dd > 12 else []) if dd > 5 else (["bup"] if dd > 3 else [])); Progress.s.rua.route = "safe"; tw.leave(); await wait(1.0); tw._clear_enemies(); tw.player.health.immune = true; tw.player.skill_left = 99.0
			for k: String in ["wood", "stone"]:
				var bn: Dictionary = {}; var bs := 1e9
				for n: Dictionary in tw._nodes:
					if n.kind == k and absf(n.p.z) < bs: bs = absf(n.p.z); bn = n
				if bn.is_empty(): continue
				tw.player.global_position = tw.inside(bn.p + Vector3(-3.4, 0, 1.2)); tw._snap_cam(); tw._clear_enemies(); g.hud._big_t = 0.0; await wait(0.6); tw._clear_enemies(); await snap("k%02d_%s" % [dd, k])
		"duong":  # thẻ Chọn đường: rừng ngày 3, hang tên dài, đi tự do
			if OS.get_environment("O") == "": await _go_day(3, {"bench": 1}); g._route(); await wait(0.5); await snap("r_ngay3"); g.open.close(); await wait(0.1)
			await _go_day(8, {"bench": 2}, ["bup", "won", "heart", "meo"]); g._route(); await wait(0.5); await snap("r_hang"); await _go_day(15, {"bench": 2}, ["bup", "won", "heart", "meo", "won2"]); g._route(); await wait(0.5); await snap("r_tudo"); Services.show_rewarded("x"); await wait(0.4); await snap("r_ads"); print("DUONG ", Tribe.stage(), " ", Tribe.c2(), " ", Tribe.route_def("danger").name); return get_tree().quit()
		"the":  # mở thẻ chi tiết quay chậm: thẻ và dấu X phải hiện cùng nhau
			await _rich(); await wait(1.0)
			while g.open: g.open.close(); await wait(0.1)
			g.show_screen("hero"); await wait(0.6); Engine.time_scale = 0.08; g.open._info("wp", "sling")
			for i in 8: await snap("t_%02d" % i)
			Engine.time_scale = 1.0; await wait(0.4); await snap("t_99"); g.open.shut_pop(); Progress.s.wallet.gold = 1170; Progress.s.wallet.gem = 36; g._switch("shop"); await wait(0.3); await snap("u_00"); Engine.time_scale = 0.15; Progress.pay({"gold": 75, "gem": 25}); g.open.rebuild()
			for i in 8: await snap("u_%02d" % (i + 1))
			Engine.time_scale = 1.0; await wait(1.0); await snap("u_99"); return get_tree().quit()
		"bua":  # cầm búa xây mới, nâng cấp, sửa rào: chuỗi khung hình liền nhau
			for q: Array in [["store", {"bench": 1}, false], ["bench", {"bench": 1}, false], ["fence", {"bench": 2, "fence": 2}, true]]:
				if OS.get_environment("O") not in ["", q[0]]: continue
				await _go_day(4, q[1]); Progress.s.wallet.wood = 90; Progress.s.wallet.stone = 90
				if q[2]: Progress.s.rua.build.fence.broken = true
				tw._show_built(); tw._repad(); g.hud._toasts.visible = false; tw.guide.visible = false; await wait(1.0); tw.player.global_position = tw.plot_pos(q[0]) + Vector3(0.2, 0, 0.3); tw._snap_cam(); await wait(0.55)
				Engine.time_scale = 0.3
				for i in 12: await wait(0.085); await snap("b_%s_%02d" % [q[0], i])
				Engine.time_scale = 1.0; await wait(1.2); await snap("b_%s_99" % q[0])
			return get_tree().quit()
		"xay":  # chuỗi dựng nhà: xây mới rồi nâng cấp
			for id: String in ["tower", "bench"]:
				await _go_day(3, {"bench": 1}); Progress.s.wallet.wood = 60; Progress.s.wallet.stone = 60; tw._repad(); await wait(1.2); tw.player.global_position = tw.plot_pos(id); tw._snap_cam(); await wait(0.6)
				for i in 8: await wait(0.22); await snap("55_%s_%02d" % [id, i])
		"do":  # màn Đồ và thẻ nhặt đồ
			await _go_day(9, {"bench": 2, "tower": 2, "store": 2, "fence": 2}, ["bup", "won", "heart"]); Progress.s.rua.nights = 6
			for id: String in Data.weapons.fam_order: Progress.grant_weapon(id); Progress.s.weapons[id] = 24
			for id: String in Data.gear.slots: Progress.give_gear(id, 2)
			g.hud._loot.clear(); Progress.s.sp = 3; Progress.s.skills["rain"] = 3; await wait(0.5); Progress.give_gear("body"); await wait(0.6); await snap("80_the"); g.hud._loot.clear(); Progress.loot_weapon(); await wait(0.6); await snap("80_the2")
			for q: String in ["wp", "gear", "mount", "skin"]:
				g._first = q; g.show_screen("hero"); await wait(0.6); await snap("81_" + q)
				if q in ["wp", "gear"]: (g.open.body.get_parent() as ScrollContainer).scroll_vertical = 9999; await wait(0.2); await snap("81_%s_b" % q)
				g.open.close(); await wait(0.1)
			Progress.skin_pick("fire"); await wait(0.5); await snap("82_skin")
		"kit", "kit2":  # màn Nhân vật: năm túi, thẻ chi tiết
			await _rich(); Progress.s.mount = "rhino" if part == "kit2" else "boar"
			for q: String in (["wp", "gear"] if part == "kit" else ["mount", "skin"]):
				g._first = q; g.show_screen("hero"); await wait(0.7); await snap("k_" + q);
				if OS.get_environment("O") != "": g.open.close(); await wait(0.1); continue
				var k: KitScreen = g.open; k._info(q, {"wp": "bow", "gear": "body", "mount": "lizard", "skin": "sakura"}[q]); await wait(0.4); await snap("k_%s_the" % q)
				if q == "gear": k.shut_pop(); k._tap("hat", "hat"); await wait(0.5); await snap("k_o_mu")
				g.open.close(); await wait(0.1)
		"kit3":  # người mới: một, hai món; món chưa có; đủ cấp 10 chờ tiến hoá; bậc cao nhất
			await _go_day(3, {}, []); Progress.s.weapons = {"sling": 3, "spear": 1}; Progress.s.gear = {"hat": 1}; Progress._fit(); g.hud._loot.clear(); g.show_screen("hero"); await wait(0.6); await snap("m_wp"); var k3: KitScreen = g.open; k3._info("wp", "bow"); await wait(0.3); await snap("m_chua"); k3.shut_pop(); k3._to("gear"); await wait(0.3); await snap("m_gear"); g.open.close(); await wait(0.1)
			for id: String in Data.weapons.fam_order: Progress.s.weapons[id] = 80
			Progress.s.weapons["rang"] = 50; Progress.s.weapons["blow"] = 65; Progress.s.gear = {"hat": 79, "body": 75, "boots": 74, "neck": 73}; Progress._fit(); g.show_screen("hero"); await wait(0.6); await snap("m_cao"); k3 = g.open; k3._info("wp", "sling"); await wait(0.3); await snap("m_cao_the"); k3._info("wp", "rang"); await wait(0.3); await snap("m_len_bac"); ((k3._pop.find_child("bac_8", true, false)) as Button).pressed.emit(); await wait(0.2); await snap("m_cham_bac"); g.open.close()
		"thucuoi":  # 21 thú cưỡi: màn chọn thú (đủ, chưa đủ), rồi cưỡi từng con ngoài đất săn
			await _go_day(16, {"bench": 3, "pen": 5}, ["bup", "won", "heart", "meo", "won2"]); Progress.new_mounts(); g.hud._loot.clear(); await wait(0.3); g._first = "mount"; g.show_screen("hero"); await wait(0.7); await snap("man_thieu"); (g.open.body.get_parent() as ScrollContainer).scroll_vertical = 9999; await wait(0.2); await snap("man_thieu_b"); (g.open as KitScreen)._info("mount", "tricera"); await wait(0.4); await snap("the_chua_co"); g.open.close(); await wait(0.1)
			for id: String in Data.mounts.items: Progress.s.mounts[id] = 3
			Progress.s.mount = "tricera"; g._first = "mount"; g.show_screen("hero"); await wait(0.7); await snap("man_du"); (g.open.body.get_parent() as ScrollContainer).scroll_vertical = 9999; await wait(0.2); await snap("man_du_b"); (g.open as KitScreen)._info("mount", "tricera"); await wait(0.4); await snap("the_co"); g.open.close(); await wait(0.1)
			await _go_day(4, {"bench": 2, "pen": 5}, ["bup"]); Progress.s.rua.route = "safe"; tw.leave(); await wait(1.2); tw._clear_enemies(); tw.player.health.immune = true; tw.player.global_position += Vector3(-1.5, 0, 4.0); await wait(0.8)
			for q: String in ["won", "meo", "won2", "veo", "won3", "gam", "won4"]: Progress.s.rua.flags[q] = true
			for id: String in Data.mounts.items: Progress.s.mounts[id] = 3
			for id: String in Data.mounts.items: Progress.s.mount = id; tw.player.set_mount(false); tw.player.set_mount(true); tw._clear_enemies(); tw.player._yaw_to = 0.7; await wait(0.3); tw.player._yaw_to = 0.7; await wait(0.15); await snap("cuoi_" + id)
		"cua":  # cửa hàng bốn quầy, màn Cụ Rùa
			await _rich(); Progress.s.wallet.gem = 200
			for q: String in ["day", "chest", "decor", "pack"]: g._first = q; g.show_screen("shop"); await wait(0.6); await snap("c_" + q); await _shop_end(q)
			g._first = "chest"; g.show_screen("shop"); await wait(0.3); (g.open as ShopScreen)._open("crystal", false); await wait(1.2); await snap("c_mo"); g.open.close(); g.show_screen("turtle"); await wait(0.8); await snap("t_man"); (g.open as TurtleScreen)._info("back_catapult"); await wait(0.4); await snap("t_the"); g.open.close()
		"trang":  # rùa mang trang bị: ngày nhìn trọn con rùa
			await _rich(); tw.dress_turtle(); tw.player.global_position = TurtleWorld.BACK + Vector3(0, 0, 3.0); tw._snap_cam(); await wait(0.6); await snap("r_sang"); await wait(3.4); await snap("r_ngay")
			Progress.s.tworn = {"shell": "shell_plate", "head": "head_crown", "feet": "feet_stone", "back": "back_ballista"}; Progress.s.own["shell_lava"] = true; Progress.set_look("shell", "shell_lava"); tw.dress_turtle(); await wait(0.6); await snap("r_ngay2")
		"dovathu":  # tab Trang bị và tab Thú của màn Nhân vật với đồ bậc cao, thẻ một món, một con thú
			await _go_day(33, {"bench": 3, "tower": 3, "store": 3, "pen": 4}, ["won", "won2", "won3", "won4", "won5", "bup", "meo", "plots2"]); Progress.s.gear = {"hat": 71, "body": 61, "boots": 51, "neck": 41}; Progress.new_mounts(); Progress.s.mount = Progress.best_mount()
			while g.open: g.open.close(); await wait(0.1)
			g.show_screen("hero"); await wait(0.3); var kk: KitScreen = g.open; kk._to("gear"); await wait(0.6); await snap("dv_0"); kk._info("gear", "hat"); await wait(0.4); await snap("dv_1"); kk.shut_pop(); kk._to("mount"); await wait(0.6); await snap("dv_2")
		"gando":  # con=…: cự thú đó mang đồ, xem màn Trang bị, trên lưng ban ngày, ban đêm
			var k: String = a.con; await _go_day(33, {"bench": 3, "tower": 3, "store": 3, "fence": 2, "home": 2, "pen": 2, "lumber": 2, "quarry": 2}, ["won", "won2", "won3", "won4", "won5", "bup", "meo", "met:" + k, "plots2"]); Tribe.d()["beast"] = k
			Progress.s.tgear = {"shell_spike": 1, "head_horn": 3, "feet_spike": 1, "back_catapult": 1}; Progress.s.tworn = {"shell": "shell_spike", "head": "head_horn", "feet": "feet_spike", "back": "back_catapult"}; tw.swap_beast(k); await wait(1.0)
			while g.open: g.open.close(); await wait(0.1)
			tw.dress_turtle(); await wait(2.0); await snap("gd_%s_0" % k); g.show_screen("turtle"); await wait(0.3); (g.open as TurtleScreen).gear = true; g.open.rebuild(); await wait(0.6); await snap("gd_%s_1" % k); g.open.close(); tw.begin_night(); tw.player.health.immune = true; await wait(3.5); await snap("gd_%s_2" % k)
		"goc":  # góc máy ban ngày: đi từng chỗ xây, so với ban đêm
			await _go_day(4, {"bench": 2, "tower": 1, "store": 1}, []); Progress.s.wallet.wood = 60; Progress.s.wallet.stone = 40; tw._repad()
			tw._snap_cam(true); await wait(0.5); await snap("g_a0"); await wait(3.0); await snap("g_a1")
			for id: String in ["bench", "tower", "fence"]: tw.player.global_position = tw.plot_pos(id) + Vector3(0, 0, 0.9); await wait(1.6); await snap("g_a_" + id)
			tw.player.global_position = tw.exit_pos() + Vector3(0, 0, -1.5); await wait(1.4); await snap("g_a_cua")
		"goc3":  # chữ hướng dẫn đêm đầu, thẻ đồ mới lúc sang ngày
			await _go_day(2, {"bench": 1}, []); Tribe.d().flags.erase("tip:night"); Progress.give_gear("hat"); await wait(1.0); await snap("h_a"); await wait(2.6); await snap("h_b"); tw.begin_night(); tw.player.health.immune = true; await wait(1.2); await snap("h_c"); await wait(2.6); await snap("h_d")
		"dan":  # màn đặt dân làng khi có nhiều công trình; các bảng nhỏ khác
			await _go_day(4, {"bench": 1, "tower": 1}, ["bup"]); g.show_screen("villager"); await wait(0.5); await snap("n_it"); g.open.close(); await wait(0.1)
			await _cave(8, {"bench": 3, "tower": 2, "store": 2, "fence": 2, "pen": 3, "lumber": 2, "quarry": 2, "home": 1}, ["won2", "bup", "meo"]); Tribe.assign("bup", "tower"); Tribe.assign("meo", "pen")
			for k: String in ["meo", "bup", "roc"]: tw.near_spot = "villager"; tw.near_who = k; g.show_screen("villager"); await wait(0.4); await snap("n_" + k); g.open.close(); await wait(0.1)
			for q: Screen in [RouteScreen.new(), HunterScreen.new(), NestScreen.new()]: g._show(q); await wait(0.4); await snap("n_" + String(q.get_script().resource_path.get_file().get_basename())); g.open.queue_free(); g.open = null; get_tree().paused = false; await wait(0.1)
		"goc2":
			await _rich(); tw._repad(); await wait(3.4); await snap("g_b1")
			for q: Dictionary in tw._plots:
				if q.id in ["pen", "store", "spire", "house"]: tw.player.global_position = tw.plot_pos(q.id) + Vector3(0, 0, 0.9); await wait(1.5); await snap("g_b_" + str(q.id))
			tw.player.global_position = TurtleWorld.BACK; tw.begin_night(); tw.player.health.immune = true; await wait(4.0); await snap("g_b_dem")
		"trang2":
			await _rich(); tw.dress_turtle(); tw.begin_night(); tw.player.health.immune = true; await wait(6.0)
			for i in 10: await wait(0.7); await snap("d_%02d" % i)
		"vk":  # loai=sling|bow|… : cầm và bắn đủ tám bậc
			var id: String = a.loai; await _go_day(3, {"bench": 1}); Progress.s.rua.route = "danger"; Progress.s.weapons[id] = 1; Progress.carry(id); g.hud._loot.clear(); tw.leave(); await wait(1.4); tw.player.health.immune = true; tw.player.skill_left = 999.0; tw.cyc.left = 999.0; await wait(1.0)
			for t in range(1, 9):
				tw._clear_enemies(); tw._clusters.clear(); Progress.s.weapons = {id: t * 10 - 4}; Progress.s.load = {"stone": id, "b1": "", "b2": ""}; Progress._fit(); Projectile._shots[id] = 5; Progress.weapons_changed.emit(); tw.player.global_position = Vector3(12, 0, 24); tw._snap_cam(); g.hud._loot.clear()
				for i in 6: var e: Enemy = tw.spawn("rock_lizard", Vector3(10.4 + (i % 3) * 1.5, 0, 20.4 - (i / 3) * 1.5)); e._stun = 99.0; e.health.max_hp = 99999; e.health.hp = 99999
				var c0 := tw.player.combat.shots; for i in 120: if tw.player.combat.shots == c0: await get_tree().process_frame
				await snap("96_%s_%d_a" % [id, t]); await wait(0.22); await snap("96_%s_%d_b" % [id, t]); await wait(0.22); await snap("96_%s_%d_c" % [id, t])
		"vkc":  # loai=…: quay chậm một phát đánh thường ở bậc t
			var id: String = a.loai; var t := int(a.get("t", "1")); await _go_day(3, {"bench": 3}); Progress.s.rua.route = "danger"; Progress.s.weapons[id] = 1; Progress.carry(id); g.hud._loot.clear(); tw.leave(); await wait(1.4); tw.player.health.immune = true; tw.player.skill_left = 999.0; tw.cyc.left = 999.0; await wait(1.0)
			tw._clear_enemies(); tw._clusters.clear(); Progress.s.weapons = {id: t * 10 - 4}; Progress.s.load = {"stone": id, "b1": "", "b2": ""}; Progress._fit(); Progress.weapons_changed.emit(); tw.player.global_position = Vector3(12, 0, 24); tw._snap_cam(); g.hud._loot.clear()
			for i in 6: var e: Enemy = tw.spawn("rock_lizard", Vector3(10.4 + (i % 3) * 1.5, 0, 20.4 - (i / 3) * 1.5)); e._stun = 99.0; e.health.max_hp = 99999; e.health.hp = 99999
			var c0 := tw.player.combat.shots; for i in 120: if tw.player.combat.shots == c0: await get_tree().process_frame
			Engine.time_scale = 0.3
			for i in 16: await snap("97_%s_%d_%d" % [id, t, i]); await wait(0.05)
			Engine.time_scale = 1.0
		"kn":  # loai=sling|… t=bậc: kỹ năng của loại đó
			var id: String = a.loai; var t := int(a.get("t", "1")); await _go_day(3, {"bench": 1}); Progress.s.rua.route = "danger"; g.hud._loot.clear(); tw.leave(); await wait(1.4); tw.player.health.immune = true; tw.cyc.left = 999.0; tw.player.skill_left = 999.0; await wait(1.6)
			tw._clear_enemies(); tw._clusters.clear(); Progress.s.weapons = {id: t * 10 - 4}; Progress.s.load = {"stone": id, "b1": "", "b2": ""}; Progress._fit(); Progress.weapons_changed.emit(); g.hud._loot.clear(); tw.player.global_position = Vector3(12, 0, 24); tw._snap_cam(); tw.player.combat.set_physics_process(false)
			for i in 7: var e: Enemy = tw.spawn("rock_lizard", Vector3(12, 0, 24) + (Vector3(cos(TAU * i / 7.0), 0, sin(TAU * i / 7.0)) * 2.1 if id == "rang" else Vector3(-1.8 + (i % 3) * 1.8, 0, -3.0 - (i / 3) * 1.5))); e._stun = 99.0; e.health.max_hp = 99999; e.health.hp = 99999
			await wait(0.3); SkillFx.cast(tw, Progress.skill_id())
			Engine.time_scale = 0.3  # quay chậm để thấy từng nhịp
			for i in 24: await wait(0.07 if id != "rang" else 0.2); await snap("97_%s_%d_%d" % [id, t, i])
			Engine.time_scale = 1.0
		"o2":
			await _go_day(2, {"bench": 1}); await wait(1.8); await snap("77_ngay2"); await _go_day(4, {"bench": 1, "tower": 1, "store": 1, "fence": 1}); Progress.s.rua.build.tower.broken = true; Progress.s.rua.build.fence.broken = true; tw._show_built(); await wait(1.8); await snap("78_hong"); await _go_day(2); Progress.s.wallet.wood = 12; tw._show_built(); await wait(1.8); await snap("79_ban_dau"); await _go_day(3, {"bench": 1, "tower": 1}); tw.player.global_position = tw.plot_pos("tower"); await wait(1.3); await snap("80_bay"); await wait(0.4); await snap("81_bay2"); await _go_day(2, {"bench": 1}); tw.leave(); await wait(1.4); tw.bag = {"wood": 14, "stone": 8}; tw.player.global_position = Vector3(12, 0, 14); await wait(0.8); await snap("82_bao_do"); tw.player.move_input = Vector2(1, 0.3); await wait(0.5); await snap("83_chay")
		"mo":  # ô khoá, lò rèn ở bàn cấp 3, hai công trình mở sau trùm
			await _go_day(10, {"bench": 3, "tower": 3, "store": 3, "fence": 3}, ["bup"]); Progress.s.wallet.wood = 108; Progress.s.wallet.stone = 60; tw._show_built(); tw.player.global_position = TurtleWorld.BACK + Vector3(0, 0, 3.4); await wait(1.8); await snap("65_khoa")
			tw.player.global_position = TurtleWorld.BACK + Vector3(2.4, 0, 4.9); await wait(0.6); await snap("65_khoa_gan"); tw.player.global_position = tw.plot_pos("bench"); await wait(1.0); await snap("66_ren_a"); g.show_screen("village"); await wait(0.5); await snap("66_lang"); (g.open.body.get_parent() as ScrollContainer).scroll_vertical = 9999; await wait(0.2); await snap("66_lang_b"); g.open.close()
			for i in 30:
				await wait(0.1)
				if int(Tribe.d().get("forged", 0)) > 0: break
			await wait(0.05); await snap("66_ren_b"); await wait(0.3); await snap("66_ren_c")
		"mo2":
			for i in [0, 1, 2, 3]:
				await _go_day(9, {"bench": 3, "tower": 3, "store": 3, "fence": 3, "home": i, "pen": i} if i else {"bench": 3, "tower": 2, "store": 3, "fence": 3, "home": 1, "pen": 1}, ["bup", "won", "heart"]); g.hud._loot.clear(); tw.player.global_position = TurtleWorld.BACK + Vector3(0, 0, 4.4); await wait(1.6); await snap("67_cap%d" % i)
		"hu", "hu2":  # từng hiệu ứng, quay chậm
			await _go_day(3, {"bench": 1}); Progress.s.rua.route = "danger"; tw.leave(); await wait(1.4); tw.player.health.immune = true; tw._clear_enemies(); tw.player.skill_left = 99.0; await wait(1.0); tw.player.global_position = Vector3(12, 0, 24); tw._snap_cam(); Engine.time_scale = 0.25; var p := Vector3(12, 0, 21.0)
			for k: String in (["no", "bang", "dam"] if part == "hu" else ["set", "doc", "phan"]):
				match k:
					"no": tw.vfx.explosion(p, 2.0)
					"bang": tw.vfx.frost(p, 2.3)
					"dam": tw.vfx.quake(p, 3.2)
					"set": tw.vfx.lightning(p + Vector3(-1.5, 0.8, 0), p + Vector3(2.0, 0.6, -0.6), Color("#ffd93a"))
					"doc": tw.vfx.toxic(p, 2.3)
					"phan": tw.vfx.reaction(p, 2.4)
				for i in 5: await wait([0.05, 0.08, 0.12, 0.2, 0.25][i]); await snap("98_%s_%d" % [k, i])
				await wait(0.8)
			Engine.time_scale = 1.0
		"day4":
			await _go_day(4, {"bench": 1, "tower": 1}); tw.leave(); await wait(1.3); tw.player.global_position = Vector3(-17, 0, -7); await wait(0.8); await snap("60_long"); for e in tw.enemies.duplicate(): e.health.hit(9999, 1.0, 1.0, false)
			tw.player.global_position = Vector3(-19.5, 0, -8); await wait(0.8); await snap("61_cuu_bup"); while g.open: g.open.close(); await wait(0.1)
			tw.player.global_position = Vector3(-14, 0, 0); await wait(0.9); await snap("62_bup_theo"); await _go_day(5, {"bench": 1, "tower": 1}, ["bup"]); tw.leave(); await wait(1.3); tw._clear_enemies(); tw.player.global_position = Vector3(-20, 0, -5.5); await wait(0.6); await snap("63_da_tim")
	get_tree().quit()

func _sky(n: String, go: Callable, marks: Array) -> void:  # gây chuyển buổi rồi đứng hình trời và ánh sáng ở từng mốc
	var sk: SkyShift = (g as TurtleMain).sky; go.call(); var lim := 200
	while sk._t < 0.0 and lim > 0: lim -= 1; await get_tree().process_frame
	await wait(0.35); sk.process_mode = Node.PROCESS_MODE_DISABLED; tw._light_tw.pause(); sk._t = 0.0; var at_ := tw._light_tw.get_total_elapsed_time()
	for q: float in marks:
		sk._t = q * sk._len; sk._step(); var to: float = q * sk._len; if to > at_: tw._light_tw.custom_step(to - at_); at_ = to
		await get_tree().process_frame; await get_tree().process_frame; await snap("k_%s_%d" % [n, roundi(q * 100)])
	sk.process_mode = Node.PROCESS_MODE_ALWAYS; sk._t = sk._len; tw._light_tw.custom_step(9.0)
