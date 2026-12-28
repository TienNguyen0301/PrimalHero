extends "res://tests/bot_rua.gd"
## Bộ đo cân bằng (B6): mỗi lượt đo đúng một đêm, in một dòng "DEM {json}". Chạy cả bảng: tools/do_can_bang.sh
## ngay=<1..45> do=<chuan|max|yeu|file> file=<bản lưu .json> cach=<choi|dung|vang> seed=<n> xuat=<ghi bản lưu rồi thoát>
## nha=bronze:3,heart:0 đặt riêng cấp vài công trình (0 = chưa xây), để so một công trình có và không
## choi: bot né và đánh. dung: AFK, đứng yên, vũ khí và kỹ năng vẫn tự chạy. vang: hero không đánh, đo riêng sức làng.
var tent_low := 1.0
var hp_low := 1.0
var taken := 0
var boss_max := 0
var t_boss := -1.0
var t_dead := -1.0
var idle := 0.0
var over := false
var stat := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); a[k[0]] = k[1]
	a["mode"] = "play"; Progress.mode = "rua"; Progress.store = SaveStore.new("user://dodem_%d.json" % OS.get_process_id()); seed(int(a.get("seed", "7")))
	var day := int(a.ngay); var o: Dictionary
	if a.get("do", "chuan") == "file": o = SaveStore.validate(JSON.parse_string(FileAccess.get_file_as_string(a.file)))
	else: o = _build(day, a.get("do", "chuan"))
	for q: String in String(a.get("nha", "")).split(",", false):
		var k := q.split(":"); o.rua.build[k[0]] = {"lv": int(k[1]), "paid": {}, "broken": false}
	o.settings.music = 0.0; o.settings.sfx = 0.0; Progress.s = o; Progress.load_source = "new"
	Progress._auto_equip(); Progress.pending_levels = 0
	if a.has("xuat"):
		var f := FileAccess.open(a.xuat, FileAccess.WRITE); f.store_string(JSON.stringify(o)); f.close(); over = true; get_tree().quit(); return
	g = TurtleMain.new(); add_child(g); tw = (g as TurtleMain).tw
	tw.night_done.connect(func(w: bool, _b: bool) -> void: _finish(w)); tw.chapter_done.connect(func() -> void: _finish(true))

func _build(day: int, kind: String) -> Dictionary:  # bản lưu mẫu ở sáng ngày đó, dựng từ BeastTry
	var n := 1
	for i in 5:
		if day >= BeastTry.START[i]: n = i + 1
	var c := day - int(BeastTry.START[n - 1]) + 1; var o := BeastTry.make(n); var r: Dictionary = o.rua; r.day = day; r.nights = day - 1
	var last: bool = c == int(Tribe.LENS[n - 1]); var k: float = float(c) / float(Tribe.LENS[n - 1])
	if not last and n < 5: r.flags.erase("heart" if n == 1 else "heart%d" % n)
	if Tribe.SAVED.has(n) and c < int(Tribe.SAVED[n][1]): r.flags.erase(Tribe.SAVED[n][0])
	if day < 4: r.flags.erase("bup")
	Progress.s = o; var mo := Progress.tier_open(); var A: Array = [1, 10, 26, 46, 66, 76]; var total := roundi(lerpf(A[n - 1], A[n], k)); var L: Array = [1, 7, 13, 20, 28, 31]; o.level = roundi(lerpf(L[n - 1], L[n], k))
	var house := clampi(1 + c / 2, 1, 3) if n == 1 else (clampi(3 + c / 3, 3, 5) if n == 2 else 5)
	if kind == "yeu": total = maxi(1, total - 10); o.level = maxi(1, o.level - 3); house = maxi(1, house - 1)
	if kind == "max": total = mo * 10; o.level += 3; house = 3 if n == 1 else 5
	for w: String in o.weapons: o.weapons[w] = total
	house = mini(house, Tribe.max_lv())  # trần theo vùng
	for b: String in r.build: r.build[b].lv = house
	if kind != "max":  # công trình vừa mở ở vùng này thì mới xây được ít cấp
		for b: String in r.build:
			if String(Data.buildings.items[b].get("open", "")) in ["ch%d" % n, "won" if n == 2 else "won%d" % (n - 1)]: r.build[b].lv = clampi(c, 1, house)
	o.gear = {}
	if kind != "yeu" or n > 1:
		for q: String in ["hat", "body", "boots", "neck"]: o.gear[q] = maxi(1, total - (0 if kind == "max" else 4))
	var order: Array = ["dmg", "rate", "crit", "hp", "armor", "speed", "skill", "magnet"]; var best: Array = ["dmg", "rate", "crit", "skill", "hp", "armor", "speed", "magnet"]
	var left := int(o.level) - 1; var i := 0
	while left > 0 and i < 80:
		var u: String = "" if kind == "max" else order[i % order.size()]
		if u == "":
			for z: String in best:
				if int(o.upgrades.get(z, 0)) < int(Data.prog.upgrades[z].max): u = z; break
		i += 1
		if u != "" and int(o.upgrades.get(u, 0)) < int(Data.prog.upgrades[u].max): o.upgrades[u] = int(o.upgrades.get(u, 0)) + 1; left -= 1
	o.skills = {}
	for w: String in o.weapons: o.skills[Data.weapons.fam[w].skill] = {"yeu": 1, "chuan": clampi(1 + day / 10, 1, 5), "max": 5}[kind]
	if kind != "yeu":
		for id: String in Data.tgear.items:
			if Progress.tg_open(id): o.tgear[id] = mini(5 if kind == "max" else clampi(1 + c / 3, 1, 5), Progress.tg_max()); o.tworn[Data.tgear.items[id].slot] = id
	return o

func _static() -> Dictionary:  # số tính thẳng từ công thức của game, lúc đêm bắt đầu
	var crit := 1.0 + minf(1.0, Progress.crit()) * (float(Data.weapons.crit_mult) - 1.0); var dps := 0.0; var per := {}
	for slot: String in ["stone", "b1", "b2"]:
		var w := String(Progress.s.load.get(slot, ""))
		if w == "": continue
		var d := Data.weapon(w); var hit_dmg := float(d.base_damage) * Progress.weapon_mult(w)
		per[w] = roundi(hit_dmg); dps += hit_dmg * crit / Progress.weapon_cd(w)
	var bolt: Array = Tribe.bolt()
	return {"he_so": snappedf(Progress.weapon_mult(Progress.main_weapon()), 0.01), "moi_phat": per, "dps": roundi(dps), "mau": Progress.max_hp(), "giap": roundi(Progress.armor()), "chi_mang": snappedf(Progress.crit(), 0.01), "vk": int(Progress.s.weapons.values()[0]), "cap": int(Progress.s.level),
		"lang_choi": roundi(Tribe.tower_dps()), "lang_dai_don": roundi(float(bolt[0])), "leu": Progress.tent_hp(), "tuong_tim": snappedf(Tribe.heart_k(), 0.01)}

func _finish(win: bool) -> void:
	if over: return
	over = true
	var out := {"ngay": int(a.ngay), "do": a.get("do", "chuan"), "cach": a.get("cach", "choi"), "seed": int(a.get("seed", "7")), "giu": win, "dem_s": snappedf(t - night0, 0.1),
		"trum_mau": boss_max, "ha_trum_s": snappedf(t_dead - t_boss, 0.1) if t_dead > 0.0 else -1.0, "leu_min": roundi(tent_low * 100), "mau_min": roundi(hp_low * 100), "mat_mau": taken, "guc": int(Progress.s.stats.deaths)}
	out.merge(stat)
	print("DEM " + JSON.stringify(out)); get_tree().quit()

func _screen() -> void: g.open.close()
func _process(_d: float) -> void: pass

func _physics_process(dt: float) -> void:
	if over or g == null or tw == null or tw.player == null: return
	if tw.cyc.phase != DayCycle.P.NIGHT:
		idle += dt
		if g.open: g.open.close(); return
		if idle > 1.0 and night0 == 0.0:
			Progress.s.stats.deaths = 0; tw.player.health.damaged.connect(func(v: int, _c: bool, _k: String) -> void: taken += v); tw.begin_night(); night0 = t; stat = _static()
		t += dt
		return
	if tw.boss and is_instance_valid(tw.boss) and t_boss < 0.0 and not tw.boss.hidden_now:
		t_boss = t; boss_max = tw.boss.health.max_hp; tw.boss.health.died.connect(func() -> void: t_dead = t)
	tent_low = minf(tent_low, float(tw.tent.health.hp) / tw.tent.health.max_hp); hp_low = minf(hp_low, float(tw.player.health.hp) / tw.player.health.max_hp)
	if t - night0 > 400.0: _finish(false); return
	match a.get("cach", "choi"):
		"choi": super(dt)
		"dung":
			t += dt; tw.player.move_input = Vector2.ZERO
			if g.open: g.open.close()
		"vang":
			t += dt; tw.player.move_input = Vector2.ZERO; Progress.s.equipped = []; tw.player.skill_left = 99.0
			if g.open: g.open.close()
