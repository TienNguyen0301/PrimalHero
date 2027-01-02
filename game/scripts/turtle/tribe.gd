class_name Tribe
extends RefCounted
## Luật làng trên lưng rùa: ngày, công trình, kho, dân làng. Chỉ đọc/ghi Progress.s.rua và ví; không đụng cảnh.
const LAST := 5   # chặng 1 dài 5 ngày
const LAST2 := 8  # chặng 2 dài 8 ngày, đếm từ hôm vào hang (ngày 6–13 của kịch bản)

static func d() -> Dictionary: return Progress.s.rua
static func day() -> int: return int(d().day)
const LENS := [5, 8, 12, 15, 5]  # số ngày của năm vùng: Rừng Sỏi, Hang Pha Lê, Đồng Tro, Tim Núi Lửa, Đất Xanh
const NIGHTS3 := 3  # ba đêm liền cuối cùng ở Đất Xanh
const SAVED := {2: ["meo", 4], 3: ["veo", 6], 4: ["gam", 8]}  # vùng: ai bị nhốt, từ ngày thứ mấy của vùng

static func flag_bup() -> bool: return bool(d().flags.get("bup", false)) and lv("tower") > 0 and not broken("tower") and worker("tower") == "" and not d().jobs.has("bup")
static func won_flag(n: int) -> String: return "won" if n == 1 else "won%d" % n
static func beaten(n: int) -> bool: return bool(d().flags.get(won_flag(n), false))  # đã hạ trùm vùng n
static func last_won() -> int:  # trùm mới nhất đã hạ, 0 = chưa hạ ai
	for n in [5, 4, 3, 2, 1]:
		if beaten(n): return n
	return 0
static func done() -> bool: return beaten(1)
# --- lịch theo bản lưu: rua.cal = 2 là vùng 1 dài 7 ngày; bản cũ không có khoá này nên luôn theo LENS ---
static func lens() -> Array: return Journey.lens() if B4x.cal() else LENS
static func last() -> int: return int(lens()[0])  # ngày trùm của vùng 1
const OLD_DAY := [1, 2, 3, 4, 4, 2, 5]  # vùng 1 lịch mới, ngày nào chưa có chuyện riêng thì mượn bố cục, quái đêm của ngày cũ này
static func shift() -> int:  # lịch mới đi trước lịch cũ mấy ngày; mọi bảng số cân bằng theo ngày đều tra bằng ngày đã trừ
	if not B4x.cal(): return 0
	return last() - LAST if done() else day() - bal1()
static func bal1() -> int: return int(OLD_DAY[clampi(day(), 1, OLD_DAY.size()) - 1]) if B4x.cal() else day()
static func bal() -> int:  # bước tương ứng trên lịch cũ 45 bước, dùng để tra bảng số. Hiện cho người chơi thì dùng script_day()
	if not B4x.cal(): return script_day()
	if not done(): return bal1()
	return _walk(LENS)
static func done2() -> bool: return beaten(2)
static func cn(n: int) -> int: return 0 if not d().has("ch%d" % n) else day() - int(d()["ch%d" % n]) + 1  # ngày thứ mấy ở vùng n, 0 = chưa vào
static func c2() -> int: return cn(2)
static func stage() -> int:  # đang ở vùng mấy; 6 = đã đi hết
	for n in [5, 4, 3, 2]:
		if cn(n) > 0: return n + 1 if beaten(n) else n
	return 1
static func here() -> int: return mini(stage(), 5)
static func c() -> int: return cn(here()) if stage() > 1 else day()  # ngày thứ mấy của vùng đang ở
static func span() -> int: return int(lens()[here() - 1])
static func land(n: int) -> Dictionary: return Data.turtle.cave if n == 2 else Data.turtle.lands[str(n)]
static func script_day() -> int:  # đang ở bước nào trên bản đồ 45 bước
	return mini(day(), last()) if not done() else _walk(lens())
static func _walk(l: Array) -> int:
	var o := 0
	for n in range(1, 6):
		if n > 1 and cn(n) == 0: return o + 1
		if n > 1 and not beaten(n): return o + mini(cn(n), int(l[n - 1]))
		o += int(l[n - 1])
	return o
static func enter_land() -> int:  # sáng đầu tiên sau khi hạ trùm: vào vùng kế tiếp, trả số vùng vừa vào
	for n in range(2, 6):
		if d().has("ch%d" % n): continue
		if not beaten(n - 1) or captive() != "": return 0
		d()["ch%d" % n] = day(); d().flags["ch%d" % n] = true; return n
	return 0
static func siege() -> bool: return stage() == 5 and c() > span() - NIGHTS3  # ba đêm liền ở Đất Xanh
static func siege_n() -> int: return clampi(c() - (span() - NIGHTS3), 1, NIGHTS3)
static func siege_back() -> void: d()["ch5"] = day() - (span() - NIGHTS3) + 1  # sập lều: sáng mai lại là đêm thứ nhất trong ba đêm
static func max_lv() -> int: return [3, 4, 5][mini(stage(), 3) - 1]  # trần theo vùng: chỉ chặn nâng thêm, cấp đã có giữ nguyên
static func wide() -> float: return float(Data.buildings.wide.k) if stage() >= 2 else 1.0  # lưng rùa rộng ra từ chặng 2
static func boss_name() -> String: return Data.turtle.stages[here() - 1].boss
static func captive() -> String:  # ai còn đang bị nhốt chờ cứu
	if day() >= 4 and not d().flags.has("bup"): return "bup"
	var n := stage(); if not SAVED.has(n): return ""
	return SAVED[n][0] if cn(n) >= int(SAVED[n][1]) and not d().flags.has(SAVED[n][0]) else ""
static func guard() -> String: return {"bup": "stone_rhino", "veo": "raptor_chief", "gam": "basalt_king"}.get(captive(), "beetle_queen")
static func want_nest() -> bool: return stage() == 2 and c2() >= (LAST2 - 1 if Story.late() else LAST2) and not d().flags.has("nest")
static func bld(id: String) -> Dictionary: return Data.buildings.items[id]

static func _open_day() -> int:  # lịch mới mượn ngày cũ có lúc lùi (ngày 6 mượn ngày 2): tính năng đã mở thì không đóng lại
	return int(OLD_DAY.slice(0, clampi(day(), 1, OLD_DAY.size())).max()) if B4x.cal() and not done() else day() - shift()
static func on(feature: String) -> bool:  # tính năng mở theo ngày, tắt được từng cái trong unlocks.json
	for u: Dictionary in Data.unlocks.items:
		if u.id == feature:
			return bool(u.on) and (_open_day() >= int(u.day) if int(u.day) <= LAST else (c2() >= int(u.day) - LAST if int(u.day) <= LAST + LAST2 else d().has("ch2") and bal() >= int(u.day)))
	return false

# --- ngày ---
static func needs_route() -> bool:  # ngày có trùm hoặc có người cần cứu thì chỉ có một lối
	if stage() in [2, 3, 4]: return captive() == "" and c() > 1 and c() < span() and c() != int(SAVED[stage()][1])
	if stage() == 5: return bool(Data.layouts.on.get("open5", false)) and c() <= span() - NIGHTS3  # hai ngày đầu ở Đất Xanh có hai lối, ba ngày vây thì một lối
	if Story.on() or B4x.cal() and not done(): return false  # chương 1 lịch mới: ngã rẽ nằm ngay trên đất săn
	return on("route") and (day() == 3 or (day() > last() and done() and not want_rescue()))
static func cave_def(route: String) -> Dictionary: return _cave(route, kind_of(route))  # từ vùng 2: bố cục có sẵn, quái, màu và việc riêng từng ngày; lối dữ thêm quái, đồ và rương
static func _cave(route: String, kind: String) -> Dictionary:  # kind "" là luật safe/danger cũ; có loại thì id lối chỉ còn quyết bố cục, tên, seed
	var T: Dictionary = Data.turtle; var w := maxi(2, here()); var C: Dictionary = land(w); var q: Dictionary = C.days[-1 if B4x.cal() and at_end() else clampi(cn(w), 1, C.days.size()) - 1]; var more: Array = C.get("extra", [["crystal_beetle", "cave_bat"], ["cave_bat", "cave_bat"]]); var lane := route == "danger"; var hard := lane if kind == "" else kind in ["R", "A"]; var src: Array = [T.days[1], T.danger, T.days[2], T.days[3], T.days[4]]
	var o: Dictionary = _lay((src[(int(q.base) + 2) % 3 if lane else int(q.base)] as Dictionary).duplicate(true), route); var had: Variant = o.get("heart"); var cg: Variant = o.get("cage")
	for k: String in ["cage", "heart", "chest", "talk"]: o.erase(k)
	o["theme"] = q.theme; o["name"] = String(q.name) if not lane else (HuntMap.place(day(), route) if HuntMap.place(day(), route) != "" else String(q.name) + " · lối sâu"); o["seed"] = 300 + (w - 2) * 200 + cn(w) * 11 + (5 if lane else 0); o["hazard"] = C.get("hazard", {}); o["sec"] = int(C.sec); o["mult"] = float(C.hard if hard and kind == "" else C.mult); o["after"] = q.after; o["goals"] = q.goals.duplicate(true)
	for i in o.clusters.size():
		o.clusters[i].enemies = (q.kinds[i % q.kinds.size()] as Array).duplicate()
		if hard and kind == "": o.clusters[i].enemies.append_array(more[i % 2])
	if hard and kind == "" or kind == "R":
		var lead: Array = o.clusters[-1].center; o["chest"] = HuntMap.spot(o, "chest", [clampf(float(lead[0]) - 5.0, -26, 40), clampf(float(lead[1]) - 3.5, -26, 26)])
		if kind == "": o.goals[-1] = {"type": "chest", "target": "chest", "n": 1, "text": "Mở rương ở cuối lối sâu"}
	if captive() != "": o["cage"] = HuntMap.spot(o, "cage", cg if cg != null else [-21, -9])
	if want_heart(): o["heart"] = HuntMap.spot(o, "heart", had if had != null else [-23.5, -7])
	if want_nest(): o["nest"] = HuntMap.spot(o, "nest", C.nest.duplicate())
	if captive() != "" and o.goals[0].type != "rescue": o.goals.push_front({"type": "rescue", "target": captive(), "n": 1, "text": "Cứu người trong lồng"})
	HuntMap.flip(o, bool(q.flip))
	if kind != "": _by_kind(o, kind, _cave("safe", ""), C.get("fill", ["cave_bat", "crystal_beetle"]))
	elif hard: _harder(o, _cave("safe", ""), C.get("fill", ["cave_bat", "crystal_beetle"]))
	return o
static func foe_hp(o: Dictionary) -> float:  # tổng máu quái của một lối
	var t := 0.0
	for c: Dictionary in o.clusters:
		for k: String in c.enemies: t += float(Data.enemy(k).hp)
	return t
static func loot_n(o: Dictionary) -> int:  # tổng gỗ đá mọc sẵn, làm tròn từng mỏ đúng như lúc dựng bản đồ
	var t := 0
	for z: Array in o.nodes: t += node_n(o, z[0], float(z[3])) if z[0] in ["wood", "stone"] else 0
	return t
static func _harder(o: Dictionary, safe: Dictionary, kinds: Array) -> void:  # lối dữ ngày nào cũng hơn lối an toàn: quái khoẻ hơn ít nhất foe lần, gỗ đá gấp loot lần
	var R: Dictionary = Data.turtle.risk; _add_foes(o, foe_hp(safe) * float(R.foe), kinds)
	var want := loot_n(safe) * float(R.loot); var raw := 0.0
	for z: Array in o.nodes: raw += float(z[3]) if z[0] in ["wood", "stone"] else 0.0
	o["mult"] = want / maxf(1.0, raw)
static func _add_foes(o: Dictionary, need: float, kinds: Array) -> void:  # thêm vào cụm đang ít quái nhất cho tới khi đủ máu
	var i := 0
	while foe_hp(o) < need and i < 40:
		var c: Dictionary = o.clusters[0]
		for q: Dictionary in o.clusters: if q.enemies.size() < c.enemies.size(): c = q
		c.enemies.append(kinds[i % kinds.size()]); i += 1
static func _sum(o: Dictionary, kind: String, raw: bool = false) -> float:  # tổng một loại mỏ: số ghi trong bố cục (raw) hay số món thật
	var t := 0.0
	for z: Array in o.nodes: t += (float(z[3]) if raw else float(node_n(o, kind, float(z[3])))) if z[0] == kind else 0.0
	return t
static func _same_foes(o: Dictionary, base: Dictionary) -> void:  # đúng bầy quái của chuẩn, chia lại theo số cụm của lối này: không thêm, không bớt
	var l: Array = base.clusters.map(func(c: Dictionary) -> Array: return (c.enemies as Array).duplicate())
	while l.size() != o.clusters.size():
		l.sort_custom(func(a: Array, b: Array) -> bool: return a.size() > b.size())
		if l.size() < o.clusters.size():
			var a: Array = l[0]; var h := a.size() / 2; l[0] = a.slice(h); l.append(a.slice(0, h))
		else:
			var a: Array = l.pop_back(); (l[-1] as Array).append_array(a)
	for i in l.size(): o.clusters[i]["enemies"] = l[i]
# B4.3.2.4: độ khó, lượng mọc và việc ngày cuối theo loại lối; chuẩn so sánh là lối an toàn thường cùng ngày (base)
static func _by_kind(o: Dictionary, kind: String, base: Dictionary, fill: Array) -> void:
	var G: Dictionary = Data.poi.goal[kind]; var mat: String = today().mat
	_same_foes(o, base)
	if float(G.foe) > 1.0: _add_foes(o, foe_hp(base) * float(G.foe), fill)
	var want := loot_n(base); o["mult"] = float(want) / maxf(1.0, _sum(o, "wood", true) + _sum(o, "stone", true))
	var m0: float = o.mult; var best := m0
	for i in 41:  # làm tròn từng mỏ lệch vài phần trăm: thử quanh hệ số, giữ số sát chuẩn nhất
		var m := m0 * (0.95 + 0.0025 * i); o["mult"] = m; var err := absi(loot_n(o) - want); o["mult"] = best
		if err < absi(loot_n(o) - want): best = m
	o["mult"] = best; var few := float(base.get("mult", 1.0)) / best  # mỏ nhỏ rải thêm lấy hệ số của lối thường, không ăn theo hệ số bù của bố cục này
	o["few"] = {"wood": few, "stone": few}
	var last := {"type": "poi", "target": "alpha" if kind == "A" else "trail", "n": 1, "text": "Hạ đầu đàn lớn" if kind == "A" else "Lần dấu chân, đưa thú về"}
	if kind == "R": last = {"type": "chest", "target": "chest", "n": 1, "text": "Mở rương ở cuối đường"}
	var g: Array = (o.goals as Array).filter(func(q: Dictionary) -> bool: return q.type != "chest")
	if kind == "M":
		var mats := {}; var n := 40
		for k: String in ["wood", "stone"]:
			mats[k] = _sum(base, k) * float(G.more if k == mat else G.less) / maxf(1.0, _sum(o, k, true) * float(o.mult))
		o["mats"] = mats
		for k: String in mats: o.few[k] = few * float(G.more if k == mat else G.less) / float(mats[k])
		for q: Dictionary in base.goals: if q.type == "gather": n = int(q.n)
		last = {"type": "gather", "target": mat, "n": n, "text": "Gom %d %s ở mạch lớn" % [n, "gỗ" if mat == "wood" else "đá"]}
	var co := g.size()
	if kind == "M": g = g.filter(func(q: Dictionary) -> bool: return q.type != "gather")  # việc gom của mạch thay việc gom thường: không để hai việc gom trong một ngày
	if co > 1 and g.size() == co: g.pop_back()
	g.append(last); o["goals"] = g
# --- sự kiện bất ngờ: chỉ rơi vào ngày có chọn đường nên lúc nào cũng báo trước được ---
static func event() -> String: return String(d().event.kind) if d().get("event") is Dictionary and int(d().event.day) == day() else ""
static func ev() -> Dictionary: return Data.turtle.events.items.get(event(), {})
static func roll_event() -> void:  # gọi mỗi sáng: khoảng bốn ngày một lần, đủ bốn loại rồi mới lặp lại
	if event() != "" or not on("event") or not needs_route() or stage() == 5 or day() < int(d().get("ev_next", 0)): return
	var bag: Array = d().get("ev_bag", [])
	if bag.is_empty():
		bag = (Data.turtle.events.order as Array).duplicate()
		if d().has("ev_next"): bag.shuffle()  # vòng đầu đi theo thứ tự có sẵn: lái buôn trước
	d()["event"] = {"day": day(), "kind": bag.pop_front(), "got": []}; d()["ev_bag"] = bag; var g: Array = Data.turtle.events.gap; d()["ev_next"] = day() + randi_range(int(g[0]), int(g[1]))
static func _with_event(o: Dictionary) -> Dictionary:
	var k := event()
	if k == "": return o
	var e := ev(); o = o.duplicate(true)
	match k:
		"ash": o["mult"] = float(o.get("mult", 1.0)) * float(e.loot); o["hazard"] = e.hazard.duplicate(); o["fog"] = true
		"trader", "ruin":
			var p := _open_spot(o); o[k] = p; o.goals.push_front({"type": k, "target": k, "n": 1, "text": "Ghé quầy lái buôn" if k == "trader" else "Lục rương trong làng hoang"})
			if k == "ruin":
				var c: Dictionary = (o.clusters[0] as Dictionary).duplicate(true); c["center"] = [float(p[0]) + 3.0, float(p[1]) + (2.5 if float(p[1]) < 0.0 else -2.5)]; c["radius"] = 2.5; c["enemies"] = (o.clusters[-1].enemies as Array).slice(0, int(e.guards)); o.clusters.append(c)
	return o
static func _open_spot(o: Dictionary) -> Array:  # chỗ trống nhất bên lối đi, xa quái, mỏ và các chỗ đặc biệt
	var no: Array[Vector2] = []; var best := Vector2(12, 8); var bd := -1.0
	for c: Dictionary in o.clusters: no.append(Vector2(c.center[0], c.center[1]))
	for z: Array in o.nodes: no.append(Vector2(z[1], z[2]))
	for r: Array in o.get("ridges", []): for z: Array in r[1]: no.append(Vector2(z[0], z[1]))
	for k: String in ["cage", "heart", "chest", "nest"]:
		if o.has(k): no.append(Vector2(o[k][0], o[k][1]))
	for l: Array in o.paths:
		for i in range(1, l.size()):
			for s: float in [-3.2, 3.2]:
				var a := Vector2(l[i - 1][0], l[i - 1][1]); var b := Vector2(l[i][0], l[i][1]); var p := (a + b) * 0.5 + (b - a).orthogonal().normalized() * s
				if p.x > 26.0 or absf(p.y) > 25.0 or p.x < -25.0: continue  # chừa làn cự thú đi
				var m := 99.0
				for q in no: m = minf(m, p.distance_to(q))
				if m > bd: bd = m; best = p
	return [best.x, best.y]
static func day_def() -> Dictionary: return _with_event(_day_def())
static func route_def(route: String) -> Dictionary: return _with_event(_route_def(route))
static func _day_def() -> Dictionary:
	if stage() in [2, 3, 4, 5]: return Story.lay(cave_def(String(d().route)))
	if Story.has(): return Story.hunt()
	if day() > last() and done() and not want_rescue(): return free_def(String(d().route))
	if needs_route() and d().route == "danger": return _first(Data.turtle.danger, "danger")
	if day() <= last(): return _first(Data.turtle.days[maxi(1, bal1()) - 1], String(d().route))
	if not done(): return _first(Data.turtle.days[LAST - 1], "")  # chưa hạ trùm thì ngày nào cũng còn Đá Tim, không bao giờ kẹt
	return _first(Data.turtle.days[3 if want_rescue() else 2], "")  # lỡ chưa cứu Bụp thì còn gặp lại lồng gỗ
static func free_def(route: String) -> Dictionary: return _free(route, kind_of(route))
static func _free(route: String, kind: String) -> Dictionary:  # sau chặng 1: mỗi ngày một vùng khác, ghép từ bố cục có sẵn + màu vùng + lật bản đồ
	var lane := route == "danger"; var hard := lane if kind == "" else kind in ["R", "A"]; var n := day() * 2 + (1 if lane else 0); var T: Dictionary = Data.turtle; var last := stage() == 6; var th: Array = T.free.themes if not last else ["green", "green_river", "savanna", "stream"]; var key: String = th[n % th.size()]
	var src: Array = [T.days[1], T.danger, T.days[2], T.days[3], T.days[4]]; var o: Dictionary = _lay((src[(n + n / 5) % src.size()] as Dictionary).duplicate(true), route)
	for k: String in ["cage", "heart", "chest"]: o.erase(k)
	o["theme"] = key; o["name"] = T.free.names.get(key, "Đất Xanh"); o["seed"] = 100 + n * 7; o["sec"] = int(T.free.sec); o["mult"] = float(land(5).mult) if last and econ() else (1.5 if hard and kind == "" else 1.15)
	var lead: Array = o.clusters[-1].center
	if kind == "" or kind == "R": o["chest"] = HuntMap.spot(o, "chest", [clampf(float(lead[0]) - 5.0, -26, 40), clampf(float(lead[1]) - 3.5, -26, 26)])
	for c: Dictionary in o.clusters:
		if c.enemies.has("stone_rhino") and not hard: c.enemies = ["wild_boar", "wild_boar", "rock_lizard"]
		elif hard and kind == "": c.enemies.append("wild_boar" if n % 2 == 0 else "wild_monkey")
	if last:  # đã đi hết: quái ngang sức vùng cuối
		var ps: Array = land(5).packs
		for i in o.clusters.size(): o.clusters[i].enemies = ps[(i + n) % ps.size()].duplicate()
	HuntMap.flip(o, day() % 2 == 0)
	var g: Array = T.free.goals; o["goals"] = [g[n % g.size()].duplicate(), {"type": "chest", "target": "chest", "n": 1, "text": "Mở rương ở cuối đường"}]; o["after"] = "Tham thêm chút nữa, hay về?"
	if kind != "": _by_kind(o, kind, _free("safe", ""), ["wild_boar", "wild_monkey"])
	elif hard: _harder(o, _free("safe", ""), ["wild_boar", "wild_monkey"])
	return o
static func _route_def(route: String) -> Dictionary: return cave_def(route) if stage() in [2, 3, 4, 5] else _first(Data.turtle.danger if route == "danger" else Data.turtle.days[2], route) if day() <= last() or not done() else free_def(route)
static func want_rescue() -> bool: return captive() != ""
static func heart_flag() -> String: return "heart" if stage() == 1 else "heart%d" % here()
static func at_end() -> bool: return (c() >= span() or B4x.cal() and stage() < 5 and d().flags.has(heart_flag())) and stage() < 6 and not beaten(here())  # tới ngày trùm của vùng
static func want_heart() -> bool: return at_end() and stage() < 5 and not d().flags.has(heart_flag())
static func boss_night() -> bool: return at_end() and (stage() == 5 or d().flags.has(heart_flag()))
static func won() -> void:
	var n := here(); d().flags[won_flag(n)] = true
	if SAVED.has(n) and not d().flags.has(SAVED[n][0]): d().flags[SAVED[n][0]] = true; d()["came"] = SAVED[n][0]  # trùm thua thì người còn bị nhốt tự chạy về làng
# --- chuẩn bị đánh trùm: chỉ trong ngày trùm, rua.prep = {"day", "s": wait|fight|lost|prep|retry|won, "n": số lần chuẩn bị, "lost": số lần thua} ---
static func prep_state() -> String:  # "" = ngày bình thường
	var q: Variant = d().get("prep")
	return String(q.get("s", "")) if q is Dictionary and int(q.get("day", 0)) == day() else ""
static func prepping() -> bool: return prep_state() in ["wait", "fight", "lost", "prep", "retry"]  # trùm chưa hạ, lượt săn của ngày đã qua
static func boss_due() -> bool: return boss_night() and not siege()  # vùng 1–4; ba đêm liền ở Đất Xanh giữ luật riêng
static func set_prep(state: String) -> void:
	var q: Dictionary = d().prep if prep_state() != "" else {}
	d()["prep"] = {"day": day(), "s": state, "n": int(q.get("n", 0)), "lost": int(q.get("lost", 0))}
static func prep_def(o: Dictionary) -> Dictionary:  # bản đồ lượt chuẩn bị: còn mỏ và quái, bỏ việc ngày và rương
	o = o.duplicate(true); o.erase("chest"); o["prep"] = true
	o["goals"] = (o.get("goals", []) as Array).filter(func(g: Dictionary) -> bool: return g.type == "rescue")  # chỉ để chỉ đường, không thưởng
	o["after"] = "Gom thêm đồ rồi về đánh %s" % boss_name()
	return o
static func nest_grow() -> float:  # nuôi quái con, nhận Gùm thì đêm đông hơn; đuổi đi thì thưa hơn
	var k := 1.0
	for f: String in ["nest", "gum"]:
		if d().flags.get(f) is String: k *= float(Data.turtle[f][d().flags[f]].grow)
	return k
static func kin() -> bool: return d().flags.get("nest", "") is String and d().flags.get("nest", "") == "keep" and d().flags.get("gum", "") is String and d().flags.get("gum", "") == "keep"  # nhận quái ở cả hai ngã rẽ: kết muôn loài
static func want_gum() -> bool: return beaten(3) and not d().flags.has("gum")
static func allies() -> Array:  # ai canh đêm cùng hero, từ vùng 4
	if not on("ally"): return Story.friends()
	var o: Array = Story.friends()
	if d().flags.get("nest", "") is String and d().flags.get("nest", "") == "keep": o.append_array(["cub", "cub", "cub"])
	if d().flags.get("gum", "") is String and d().flags.get("gum", "") == "keep": o.append("gum")
	return o if not o.is_empty() else ["folk", "folk"]
static func foe_k() -> Array:  # quái đêm khoẻ thêm bao nhiêu lần: [máu, đòn]
	var h: Dictionary = Data.nights.hard; var n := day() - shift() if stage() <= 2 else mini(day() - shift(), int(h.cap)); var a := maxi(0, n - int(h.from)); var b := maxi(0, bal() - int(h.cap)) if stage() > 2 else 0
	var l: Array = h.land.get(str(stage()), [1.0, 1.0]); return [(1.0 + float(h.hp) * a + float(h.hp2) * b) * float(l[0]) * pow(float(h.tier), Progress.tier_open() - 1), (1.0 + float(h.hit) * a + float(h.hit2) * b) * float(l[1])]

static func night_def() -> Array: return _night_def() if boss_night() else Story.dusk(_grown(_night_def(), float(ev().foe)) if event() == "moon" else _night_def())
static func _night_def() -> Array:
	var n := stage()
	if n == 6: return _grown(Data.nights.after, (1.0 + float(Data.nights.free_grow) * 0.3 * mini(c() - span(), 10)) * nest_grow())
	if n >= 3:
		var L: Array = Data.nights.lands[str(n)]
		return L[-1] if boss_night() else _grown(L[mini(c(), L.size() - 1) - 1], nest_grow())
	if n == 2: return Data.nights.cave[LAST2 - 1] if boss_night() else _grown(Data.nights.cave[mini(c2(), LAST2 - 1) - 1], nest_grow())
	if boss_night():
		return Data.nights.nights[LAST - 1]
	if Story.has(): return Story.night()
	if day() < last():
		return Data.nights.nights[mini(bal1(), LAST - 1) - 1]
	return _grown(Data.nights.free, 1.0 + float(Data.nights.free_grow) * maxi(0, day() - last()))  # ngày 5 chưa có Đá Tim, hoặc chưa cứu được Bụp
static func _grown(src: Array, k: float) -> Array:
	var o: Array = []
	for g: Dictionary in src:
		var q := g.duplicate(); q.n = maxi(1, roundi(int(g.n) * minf(k, 2.5))); o.append(q)
	return o

# --- công trình ---
static func st(id: String) -> Dictionary:
	if not d().build.has(id):
		d().build[id] = {"lv": 0, "paid": {}, "broken": false}
	return d().build[id]
static func lv(id: String) -> int: return int(st(id).lv)
static func broken(id: String) -> bool: return bool(st(id).broken)
static func works(id: String) -> int: return 0 if broken(id) else lv(id)  # cấp đang có tác dụng
static func full(id: String) -> bool: return lv(id) >= max_lv() and not broken(id) and not forging(id)
static func forging(id: String) -> bool: return id == "bench" and lv(id) >= max_lv() and not broken(id) and Progress.can_forge()  # bàn hết cấp: ô xây thành lò rèn, đổi gỗ đá lấy đồ
static func opened(id: String) -> bool: return not bld(id).has("open") or d().flags.has(bld(id).open) or id == "bronze" and d().flags.has("won4")  # hai ô sau cần hạ trùm; Tháp đồng trước B4 mở bằng won4, giữ cho bản lưu cũ
static func locked(id: String) -> bool: return lv("bench") > 0 and not opened(id)  # đang khoá nhưng đã nhìn thấy ô

static func shown(id: String) -> bool:  # bàn chế tạo trước, có bàn rồi mới tới các ô khác
	if Story.on() and lv(id) == 0:
		var free: Dictionary = Story.day().get("free", {})  # ô bày thẳng theo chuyện, không cần bàn: {mã ô: cờ phải có}
		if free.has(id): return Story.ok(String(free[id])) and (id != "fence" or Progress.have("wood") > 0 or not (st(id).paid as Dictionary).is_empty())  # "" là bày từ sáng; rào chỉ bày khi đã có gỗ để góp
		if not Story.open(id): return false  # chưa tới lúc cần thì chưa bày ra
	return id == "bench" and (day() >= 2 or have_wood()) or lv("bench") > 0 and opened(id)
static func have_wood() -> bool: return Progress.have("wood") >= 10

static func price(id: String, level: int) -> Dictionary:
	var o := {}
	for k: String in bld(id).cost:
		o[k] = int(bld(id).cost[k]) * int(Data.buildings.mult[clampi(level, 1, 5) - 1])
	return o

static func forge_price(made: int = -1) -> Dictionary:  # mỗi lần rèn đắt thêm 10%, tối đa gấp ba; made: giá lúc đã rèn từng ấy món (bỏ trống: giá lượt kế)
	var f: Dictionary = Data.buildings.forge; var k := minf(float(f.max), 1.0 + float(f.grow) * (made if made >= 0 else int(d().get("forged", 0)))) * (1.0 - (0.0 if works("forge") == 0 else float(bld("forge").cheap[works("forge") - 1])))
	return {"wood": roundi(int(f.wood) * k), "stone": roundi(int(f.stone) * k)}

static func need(id: String) -> Dictionary:  # giá của việc kế tiếp ở ô này: sửa, xây hoặc nâng
	if broken(id):
		var o := price(id, lv(id))
		for k: String in o:
			o[k] = ceili(int(o[k]) * float(Data.buildings.repair))
		return o
	if forging(id): return forge_price()
	return {} if lv(id) >= max_lv() else price(id, lv(id) + 1)

static func left(id: String) -> Dictionary:  # còn thiếu bao nhiêu sau phần đã góp
	var o := {}; var n := need(id)
	for k: String in n:
		var r := int(n[k]) - int(st(id).paid.get(k, 0))
		if r > 0:
			o[k] = r
	return o

static func can_give(id: String) -> String:  # món kế tiếp có thể bay vào ô, "" nếu kho hết thứ đang cần
	var l := left(id)
	for k: String in l:
		if Progress.have(k) > 0:
			return k
	return ""

static func affordable(id: String) -> bool:
	return shown(id) and not full(id) and Progress.can_pay(left(id))

static func give(id: String) -> String:  # góp một món từ kho; trả "done" khi vừa đủ, "forged" khi rèn xong một món
	var k := can_give(id)
	if k == "":
		return ""
	Progress.s.wallet[k] -= 1; st(id).paid[k] = int(st(id).paid.get(k, 0)) + 1; Progress.wallet_changed.emit()
	if not left(id).is_empty():
		return k
	st(id).paid = {}
	if forging(id):
		d()["forged"] = int(d().get("forged", 0)) + 1; return "forged"
	if broken(id):
		st(id).broken = false
	else:
		st(id).lv = lv(id) + 1
		if id == "store": d().flags.erase("goi_bao")  # mang được nhiều hơn rồi, chuyện bao đầy lúc trước không tính nữa
	if id == "bench":
		Progress.grant_weapon("spear")
	Progress.weapons_changed.emit(); Progress.stats_changed.emit()
	return "done"

static func wreck() -> void:  # thua đêm: mọi công trình hỏng, không tụt cấp
	if lv("bench") > 0 and not broken("bench") and not _goi_q("goi_ban").is_empty(): d().flags.goi_ban["n"] = 0  # bàn hỏng đợt mới thì được nhắc lại
	for id: String in Data.buildings.items:
		if lv(id) > 0:
			st(id).broken = true; st(id).paid = {}
	Progress.weapons_changed.emit()

# --- gợi ý theo ngữ cảnh (B4.5): chỉ chọn câu thoại sáng và một mũi tên, không đổi luật nào ---
# rua.flags.goi_ban / goi_kho = {"d": ngày nhắc gần nhất, "p": lần chuẩn bị đánh trùm thứ mấy trong ngày đó, "n": số lần đã nhắc, "lv": cấp lúc nhắc}; flags.goi_bao = ngày gần nhất phải bỏ lại đồ
const GOI_NGHI := 3     # hai lần nhắc cùng loại cách nhau ít nhất từng này ngày
const GOI_CHUNG := 2    # hai lần nhắc bất kỳ, cách nhau ít nhất từng này ngày
const GOI_TRAN := 2     # nhắc từng này lần mà vẫn thế thì thôi
const GOI_LUC := 0.10   # bàn hỏng làm mất từ 10% lực chiến mới đáng nhắc
const GOI_ID := {"goi_ban": "bench", "goi_kho": "store"}
const THIET_YEU := ["fence", "tower", "spire", "bronze", "bench"]  # giữ làng qua đêm và giữ lực chiến: đang hỏng thì lo trước việc nâng cấp
static func thiet_yeu_hong() -> bool: return THIET_YEU.any(func(id: String) -> bool: return lv(id) > 0 and broken(id) and Beast.room(Beast.id(), id))  # nhà cất tạm vì cự thú không có ô thì không sửa được, không tính
static func _so(x: Variant) -> bool: return x is float or x is int
static func _goi_q(key: String) -> Dictionary:  # lần nhắc trước; cờ thiếu hay sai kiểu thì coi như chưa nhắc, lần nhắc sau ghi đè lại cho đúng
	var q: Variant = d().flags.get(key)
	return q if q is Dictionary and _so(q.get("d")) and _so(q.get("p")) and _so(q.get("n")) and _so(q.get("lv")) else {}
static func bench_loss() -> float:  # phần lực chiến đang mất vì bàn hỏng, theo đúng Progress.power()
	if lv("bench") == 0 or not broken("bench"): return 0.0
	var now := Progress.power(); st("bench").broken = false; var sound := Progress.power(); st("bench").broken = true
	return 1.0 - float(now) / maxf(1.0, sound)
static func short_of(cost: Dictionary) -> int:  # còn phải đi gom bao nhiêu món sau khi trừ đồ trong kho
	var n := 0
	for k: String in cost: n += maxi(0, int(cost[k]) - Progress.have(k))
	return n
static func cramped() -> bool:  # Kho nâng được mà sức mang một chuyến (cap) không đủ: vừa bỏ lại đồ, tiền sửa vượt, hoặc quá nửa việc xây nâng kế tiếp vượt
	if not shown("store") or broken("store") or lv("store") >= max_lv(): return false
	var full_day: Variant = d().flags.get("goi_bao")
	if _so(full_day) and day() - int(full_day) in [0, 1]: return true
	var fix := {}; var next: Array = []
	for id: String in Data.buildings.items:
		if not shown(id): continue
		if broken(id):
			var l := left(id)
			for k: String in l: fix[k] = int(fix.get(k, 0)) + int(l[k])
		elif id != "store" and lv(id) < max_lv(): next.append(short_of(left(id)))
	if short_of(fix) > cap(): return true
	next.sort(); return not next.is_empty() and int(next[(next.size() - 1) / 2]) > cap()
static func _goi_rest(key: String) -> bool:  # loại này đã tới lượt được nhắc lại chưa
	var q := _goi_q(key)
	return q.is_empty() or day() - int(q.get("d", 0)) >= GOI_NGHI and (int(q.get("n", 0)) < GOI_TRAN or int(q.get("lv", 0)) != lv(GOI_ID[key]))
static func goi_today(key: String) -> bool:
	var q := _goi_q(key); return not q.is_empty() and int(q.d) == day()
static func _goi_p() -> int: return int(d().prep.lost) if prepping() else 0
static func _goi_gan(key: String) -> bool:  # loại này vừa nhắc xong. Thua trùm rồi chuẩn bị lại là một sáng khác dù vẫn cùng ngày
	var q := _goi_q(key)
	return not q.is_empty() and (int(q.get("p", 0)) == _goi_p() if goi_today(key) else day() - int(q.get("d", 0)) < GOI_CHUNG and not prepping())
static func goi() -> String:  # gợi ý nên nói sáng nay, "" là không; bàn trước Kho, mỗi sáng nhiều nhất một
	if day() <= 3 or GOI_ID.keys().any(_goi_gan): return ""
	if _goi_rest("goi_ban") and bench_loss() >= GOI_LUC: return "goi_ban"
	return "goi_kho" if _goi_rest("goi_kho") and not thiet_yeu_hong() and cramped() else ""  # còn hỏng thì chỉ hoãn, không tính lượt
static func goi_note(key: String) -> void:  # ghi đã nhắc; đã nâng cấp kể từ lần trước thì đếm lại từ đầu
	var q := _goi_q(key); var at := lv(GOI_ID[key])
	d().flags[key] = {"d": day(), "p": _goi_p(), "n": (int(q.n) if not q.is_empty() and int(q.lv) == at else 0) + 1, "lv": at}

# --- dân làng: mỗi người một công trình, đúng nghề thì giúp nhiều hơn ---
static func people() -> Array: return Data.buildings.villagers.keys().filter(func(k: String) -> bool: return d().flags.has(k))
static func job_of(who: String) -> String: return d().jobs.get(who, "")
static func worker(id: String) -> String:
	for w: String in d().jobs:
		if d().jobs[w] == id:
			return w
	return ""
static func assign(who: String, id: String) -> bool:
	if not Data.buildings.help.has(id) or not on("villager") or not d().flags.has(who) or lv(id) == 0:
		return false
	var old := worker(id)
	if old != "":
		d().jobs.erase(old)
	d().jobs[who] = id
	Progress.stats_changed.emit()
	return true
static func help(id: String) -> float:
	var w := worker(id)
	if w == "" or works(id) == 0 or (w == hunter() and w != "roc"):  # đi săn thì hôm đó không làm ở công trình
		return 0.0
	var best: bool = Data.buildings.villagers[w].best == id; var h: Array = Data.buildings.help[id]
	return maxf(float(h[0]), float(h[1])) if best else minf(float(h[0]), float(h[1]))  # đúng nghề lấy mức cao
static func help_text(id: String) -> String:
	var h := help(id)
	return "" if h == 0.0 else help_word(id, h)
static func help_word(id: String, h: float) -> String:
	match id:
		"store": return "mang thêm %d món" % int(h)
		"pen": return "thêm %d trang bị mỗi sáng" % int(h) if h >= 1.0 else "không giúp được"
	return "%s +%d%%" % [{"bench": "vũ khí", "tower": "sức chòi", "fence": "máu rào", "lumber": "gỗ dân gom", "quarry": "đá dân gom"}[id], roundi(h * 100)]

# --- chỉ số lấy từ làng ---
static func cap() -> int: return int(Data.buildings.bag if works("store") == 0 else bld("store").cap[works("store") - 1]) + int(help("store") * heart_k())
static func weapon_bonus() -> float: return 1.0 + (0.0 if works("bench") == 0 else float(bld("bench").weapon[works("bench") - 1])) + (0.0 if works("forge") == 0 else float(bld("forge").weapon[works("forge") - 1])) + help("bench")  # Tượng Tim không nhân vào sát thương vũ khí
static func tower_dps() -> float: return 0.0 if works("tower") == 0 else float(bld("tower").dps[works("tower") - 1]) * (1.0 + help("tower")) * heart_k()
static func home_hp() -> int: return 0 if works("home") == 0 else roundi(int(bld("home").hp[works("home") - 1]) * heart_k())
static func gifts() -> Array: return [0, 1] if works("pen") == 0 else [int(bld("pen").gift[works("pen") - 1][0]) + int(help("pen")), bld("pen").gift[works("pen") - 1][1]]  # chuồng thú: [số món mỗi sáng, bậc thấp nhất]
static func fence_hp() -> int: return 0 if works("fence") == 0 else roundi(int(bld("fence").hp[works("fence") - 1]) * (1.0 + help("fence")) * tough() * heart_k())
static func heart_k() -> float: return 1.0 if works("heart") == 0 else 1.0 + float(bld("heart").all[works("heart") - 1])  # Tượng Tim: công trình phòng thủ, lều, rào và dân mạnh thêm; không tính bàn chế tạo, lò rèn
static func tough() -> float: return 1.0 if works("brick") == 0 else 1.0 + float(bld("brick").tough[works("brick") - 1])  # gạch nung: rào và lều dày thêm
static func fire() -> Array: return [0.0, 0] if works("bronze") == 0 else [float(bld("bronze").fire[works("bronze") - 1][0]) * heart_k(), int(bld("bronze").fire[works("bronze") - 1][1])]

# --- mất đồ ---
static func lose(bag: Dictionary) -> int:  # về trễ hoặc gục ban ngày: mất 30% đồ của chuyến đó, làm tròn lên
	var n := 0
	for k: String in bag:
		n += int(bag[k])
	var out := ceili(n * float(Data.turtle.late_loss)); var gone := out
	while gone > 0:
		var big := "wood" if int(bag.wood) >= int(bag.stone) else "stone"; bag[big] = int(bag[big]) - 1; gone -= 1
	d().lost = int(d().lost) + out
	return out

# --- chặng 2: dân đi khai thác, cưỡi thú, ai đi săn ---
static func regen() -> int: return 0 if works("kitchen") == 0 else ceili(int(bld("kitchen").regen[works("kitchen") - 1]) * (heart_k() if works("heart") > 0 else 1.0))
static func bolt() -> Array: return [0, 0] if works("spire") == 0 else [int(bld("spire").bolt[works("spire") - 1][0]) * heart_k(), int(bld("spire").bolt[works("spire") - 1][1])]
static func crew() -> Array:  # mỗi người dân làm nghề gì: chia đều hai chỗ đã dựng, gỗ trước
	var n := 0 if works("home") == 0 else int(bld("home").people[works("home") - 1]); var o: Array = []; var jobs: Array = ["lumber", "quarry"].filter(func(q: String) -> bool: return works(q) > 0)
	if jobs.is_empty(): return o
	for i in n: o.append(jobs[i % jobs.size()])
	return o
static func haul(id: String) -> int: return 0 if works(id) == 0 else roundi(float(bld(id).haul[works(id) - 1]) * (1.0 + help(id)) * heart_k())
static func no_ads() -> bool: return bool(Data.shop.sell) and Progress.pack_done("noads")  # đã mua gỡ quảng cáo: bấm là nhận luôn
static func ad_on(place: String) -> bool: return bool(Data.shop.ads.get(place, {}).get("on", false))  # Alpha tắt hai chỗ tạo ra tài nguyên (chest, double), giữ ba chỗ cứu nguy
static func _ad_day(place: String) -> int: return floori(Time.get_unix_time_from_system() / 86400.0) if Data.shop.ads[place].get("utc", false) else day()  # chỗ tạo tài nguyên tính theo ngày thật UTC, chỗ cứu nguy theo lượt chơi trong game
static func ad_ok(place: String) -> bool:
	if not ad_on(place): return false
	var last := int((d().get("ads", {}) as Dictionary).get(place, 0)); return last < _ad_day(place) if Data.shop.ads[place].get("utc", false) else last != day()
static func ad_used(place: String) -> void:
	if not d().has("ads"): d()["ads"] = {}
	d().ads[place] = _ad_day(place)
static func mine_more() -> int:  # Dê Núi: mỗi mỏ đập xong lúc đang cưỡi thêm vài món, có trần trong ngày
	if not Progress.riding or Progress.mount_perk() != "haul": return 0
	var q: Dictionary = Data.mounts.items[Progress.mount_id()].perk; var h: Variant = d().get("haul")
	if not h is Dictionary or int(h.get("day", 0)) != day(): h = {"day": day(), "n": 0}
	var k := clampi(int(q.cap) - int(h.n), 0, int(q.n)); h.n = int(h.n) + k; d()["haul"] = h; return k
static func mend() -> void:  # sửa sạch mọi công trình
	for id: String in Data.buildings.items:
		if lv(id) > 0: st(id).broken = false; st(id).paid = {}
	Progress.weapons_changed.emit()
static func mount_cond(id: String) -> bool:  # đủ điều kiện có con này: chỉ theo cấp chuồng hoặc trùm đã hạ, đúng như thẻ thú ghi; không kèm ngày
	var m: Dictionary = Data.mounts.items[id]; var pen := int(m.trail) if by_trail(id) and bool(Data.poi.on.trail) else int(m.get("pen", 0))  # trail: bảng chuồng của dấu chân; đang tắt thì theo bảng cũ
	return on("mount") and lv("pen") >= pen and (not m.has("flag") or d().flags.has(m.flag))
static func by_trail(id: String) -> bool: return Data.mounts.items[id].has("trail")  # ghi rõ trong mounts.json, không suy từ cấp chuồng. 14 con đi tìm bằng dấu chân; 7 con còn lại đến theo cốt truyện
static func mount_open(id: String) -> bool: return mount_cond(id) and not (by_trail(id) and bool(Data.poi.on.trail))  # đủ điều kiện là tự về; công tắc dấu chân tắt thì cả 21 con đều vậy
static func _pen_word(lv_: int) -> String: return "Xây Chuồng thú" if lv_ <= 1 else "Chuồng thú cấp %d" % lv_
static func _boss_word(id: String) -> String: return String(Data.mounts.items[id].need).get_slice(", Chuồng", 0)  # "Hạ <trùm>" đứng đầu câu need
static func mount_how(id: String) -> String:  # chữ "Cách có": công tắc tắt hay thú cốt truyện thì đúng câu need, thú dấu chân thì theo bảng chuồng mới
	var m: Dictionary = Data.mounts.items[id]
	if not by_trail(id) or not bool(Data.poi.on.trail): return String(m.need)
	return "%s. Theo dấu chân để bắt" % (_pen_word(int(m.trail)) if not m.has("flag") else "%s, %s" % [_boss_word(id), _pen_word(int(m.trail))])
static func mount_lack(id: String) -> String:  # thú dấu chân còn thiếu gì mới theo dấu được, "" là đủ
	var m: Dictionary = Data.mounts.items[id]; var o: Array[String] = []; var pen := int(m.get("trail", 0))
	if lv("pen") < pen: o.append("xây Chuồng thú" if pen == 1 else _pen_word(pen))
	if m.has("flag") and not d().flags.has(m.flag): var b := _boss_word(id); o.append(b.left(1).to_lower() + b.substr(1))
	if o.is_empty(): return "" if mount_cond(id) else "Chưa mở"
	return "Còn thiếu: " + ", ".join(o)
static func mounts() -> Array: return Data.mounts.items.keys().filter(Progress.mount_owned)  # thú đang sở hữu
# --- khung B4.3: ngày này có gì, đêm này kiểu gì. Chưa bật gì thì trả rỗng ---
# B4.3.2.4: kế hoạch ngày là nguồn duy nhất cho thẻ chọn đường, bản đồ và phần thưởng. Loại lối: D dấu chân, M mạch, R rương, A đầu đàn lớn.
static func econ() -> bool: return ["vein", "alpha", "chest"].all(func(k: String) -> bool: return bool(Data.poi.on.get(k, false)))  # thiếu một công tắc là cả ngày theo luật safe/danger cũ; trail độc lập
static func plan_day(day_: int) -> Dictionary:  # {day, kinds: {safe, danger}, mat: wood|stone, slot: ô rương, "" là không còn ô nào nhận}; ngày một lối thì kinds = {}. Hàm thuần theo ngày và bản lưu, không gọi số ngẫu nhiên chung. {} khi econ() tắt
	if not econ(): return {}
	var slot := Progress.gear_slot(day_)
	var o := {"day": day_, "kinds": {}, "mat": "wood" if Progress.have("wood") <= Progress.have("stone") else "stone", "slot": slot}
	if not needs_route() or prepping(): return o
	var code: String = String((Data.poi.free as Array)[posmod(day_ - 47, (Data.poi.free as Array).size())]) if stage() == 6 or stage() == 1 and done() and day() > last() else String((Data.poi.days as Dictionary).get(str(bal() + day_ - day()), ""))
	if code.length() != 2: return o
	var k := [code[0], code[1]]
	for i in 2:  # dự phòng D trước: hết thú thì thành mạch, lối kia đã là mạch thì thành rương. Không bao giờ thành A
		if k[i] == "D" and Progress.trail_today() == "": k[i] = "R" if k[1 - i] == "M" else "M"
	for i in 2:  # rồi R: cả bốn ô đang chờ tiến hoá thì thành mạch, lối kia đã là mạch thì giữ rương (hai lượt đổi Vỏ Sò)
		if k[i] == "R" and slot == "" and k[1 - i] != "M": k[i] = "M"
	o["kinds"] = {"safe": k[0], "danger": k[1]}
	return o
static func today() -> Dictionary:  # kế hoạch đã chốt sáng nay; chưa chốt (test, bản cũ) thì tính tại chỗ, không ghi
	if not econ(): return {}
	var t: Variant = d().get("today"); return t if t is Dictionary and t.has("kinds") and int(t.get("day", 0)) == day() else plan_day(day())
static func kind_of(route: String) -> String: return String((today().get("kinds", {}) as Dictionary).get(route, ""))  # "" = không có mục tiêu
static func set_today() -> void:  # gọi mỗi sáng sau mọi quà và sau trail_dawn. Mở lại cùng ngày giữ kế hoạch cũ, trừ khi công tắc dấu chân vừa tắt mà hôm đó có lối D
	var old: Variant = d().get("today")
	if old is Dictionary and old.get("paid") is bool and old.paid and _is_day(old.get("day")) and not _is_day(d().get("goal_paid")):  # bản lưu trước khi có dấu riêng: chuyển sang trước khi today bị thay, kèm luôn 8 Vỏ Sò của rương, đầu đàn
		d()["goal_paid"] = day(); got_goal("chest:chest"); got_goal("poi:alpha")
	var t := today(); var redo := not bool(Data.poi.on.trail) and (t.get("kinds", {}) as Dictionary).values().has("D")  # bắt được thú rồi ghi giữa ngày và mở lại thì vẫn giữ lối D
	if redo: t = plan_day(day())
	if not t.is_empty() and goal_claimed(t): t["paid"] = true  # lỡ quay về bản chỉ đọc today.paid thì vẫn không trao lại
	d()["today"] = t
# Dấu đã trao nằm thẳng trong rua, không nằm trong today: code .1, .3 và lúc tắt công tắc đều thay today nhưng giữ khoá lạ của rua. Đọc chịu sai kiểu.
static func _is_day(x: Variant) -> bool: return (x is float or x is int) and int(x) == day()
static func goal_claimed(t: Dictionary) -> bool: return bool(t.get("paid", false)) or _is_day(d().get("goal_paid"))  # thưởng lối R, A của hôm nay
static func goals_got() -> Array:  # các việc đã trả 8 Vỏ Sò hôm nay, khoá "loại:đích"
	var q: Variant = d().get("goal_got"); return q.got if q is Dictionary and _is_day(q.get("day")) and q.get("got") is Array else []
static func got_goal(key: String) -> void: d()["goal_got"] = {"day": day(), "got": goals_got() + [key]}
static func node_n(o: Dictionary, kind: String, n: float) -> int: return roundi(n * float(o.get("mult", 1.0)) * float((o.get("mats", {}) as Dictionary).get(kind, 1.0)))  # số món thật của một mỏ: mult chung, mats riêng gỗ và đá (lối mạch)
static func few_n(o: Dictionary, kind: String, n: float) -> int: return node_n(o, kind, n * float((o.get("few", {}) as Dictionary).get(kind, 1.0)))  # số món của một mỏ nhỏ rải thêm
static func night_kind(day_: int) -> String:  # "" | bat | fence | boss
	if day_ == day() and boss_night(): return "boss"
	return String((Data.nights.get("named", {}) as Dictionary).get(str(bal() + day_ - day()), ""))
static func _lay(o: Dictionary, route: String) -> Dictionary:  # bố cục gốc mới của ngày này, nếu có; rương, lồng, chia quái, lật và thưởng chạy sau trên đó
	return HuntMap.lay(o, HuntMap.base(day(), route))
static func _first(o: Dictionary, route: String) -> Dictionary:  # vùng đầu: bố cục viết tay từng ngày, khung mới (nếu có) rồi lật
	var kind := kind_of(route)
	if kind == "": o = _lay(o, route); HuntMap.flip(o, false); return o
	var base := _lay((Data.turtle.days[2] as Dictionary).duplicate(true), "safe"); HuntMap.flip(base, false)
	o = _lay(o.duplicate(true), route); var had: Variant = o.get("chest"); o.erase("chest")  # ngày có hai lối ở vùng đầu: quái lấy theo lối thường, rương chỉ cho lối R
	o["goals"] = base.goals.duplicate(true)
	if kind == "R":
		var lead: Array = o.clusters[-1].center; o["chest"] = HuntMap.spot(o, "chest", had if had != null else [clampf(float(lead[0]) - 5.0, -26, 40), clampf(float(lead[1]) - 3.5, -26, 26)])
	HuntMap.flip(o, false); _by_kind(o, kind, base, ["wild_boar", "rock_lizard"]); return o
static func mounted() -> bool: return works("pen") > 0 and Progress.mount_id() != "" and not d().flags.has("walk")  # đã bấm Cho nghỉ thì đi bộ
static func hunters() -> Array: return ["roc"] + people().filter(func(k: String) -> bool: return Data.turtle.heroes.has(k))
static func hunter() -> String:
	var h: String = d().get("hunter", "roc")
	return h if on("swap") and h in hunters() else "roc"
static func hero_def() -> Dictionary: return Data.turtle.heroes[hunter()]
