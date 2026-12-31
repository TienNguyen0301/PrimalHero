extends "res://tests/b4x_level.gd"
## Đo đêm chương 1: lều còn bao nhiêu theo việc đã làm ban ngày. Người chơi giả: chạy tới quái gần nhất trên lưng, vũ khí tự đánh, không mua gì.
## ph_test.sh không có lối riêng: godot --headless --fixed-fps 60 --path game res://tests/do_dem_b4x.tscn -- [số seed] [ca,ca…]
const CA := {"d1": [1, {}, false], "d2": [2, {}, false], "d2_da": [2, {"chan_cong": true}, false], "d3": [3, {}, false], "d3_cau_rao": [3, {"cau": true}, true], "d3_cau": [3, {"cau": true}, false], "d3_rao": [3, {}, true]}
func _ready() -> void:
	bat_dau("do_dem_b4x")
	var a := OS.get_cmdline_user_args(); var ns := int(a[0]) if a.size() > 0 else 5
	var ds: Array = a[1].split(",") if a.size() > 1 else CA.keys()
	if a.size() > 2:  # thử đợt quái khác mà không sửa data: {"2": [đợt...], "3": [...], "slow": 0.5}
		var o: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[2]))
		for q: String in o:
			if q == "slow": Data.story.days["2"].boons[0].slow = o[q]
			else: Data.story.days[q].night = o[q]
	for k: String in ds:
		var l: Array = []; var thua := 0; var guc := 0; var dai := 0.0
		for sd in ns:
			var r := await dem(CA[k][0], CA[k][1], CA[k][2], 11 + sd * 7)
			l.append(r[0]); thua += 0 if r[1] else 1; guc += r[2]; dai += r[3]
		var tb := 0.0
		for x: int in l: tb += x
		print("DEM %-11s lều %3.0f%% %s thua %d gục %d dài %.0fs" % [k, tb / ns / 5.0, l, thua, guc, dai / ns])
	get_tree().quit()

func dem(d: int, fl: Dictionary, rao: bool, sd: int) -> Array:  # [máu lều, thắng, số lần gục, giây]
	var b := {}
	if d >= 2: b["bench"] = 2
	if rao: b["fence"] = 1
	pre = {"cal": 2, "story": {"flags": fl.duplicate()}, "traits": {"own": [], "on": []}}; await fresh(d, b); seed(sd)
	Progress.s.level = d + 1; Progress.pending_levels = 0
	if d >= 2: Progress.unlock_weapons()
	for t: String in ["da_chay", "dung_vung", ""].slice(0, d): Traits.take(t if t != "" else Traits.choices()[0])
	Progress.stats_changed.emit(); p.health.max_hp = Progress.max_hp(); p.health.hp = p.health.max_hp
	var kq: Array = [null]; var g0 := Progress.s.stats.deaths as int
	tw.night_done.connect(func(win: bool, _bn: bool) -> void: kq[0] = [tw.tent.health.hp, win], CONNECT_ONE_SHOT)
	tw._show_built(); tw.begin_night(); var t := 0.0; print("DOT ngày %d đợt %d con, có chuyện %s" % [d, tw.waves.size(), Story.has()])
	var gd := tw.guide as TurtleGuide
	while kq[0] == null and t < 90.0:
		if m.open:
			if m.open is NightScreen: break
			Progress.pending_levels = 0; m.open.close(); await get_tree().process_frame; continue
		get_tree().paused = false
		var pos := p.global_position; var best := TurtleWorld.BACK + Vector3(0, 0, -1.8); var bd := 99.0
		for e in tw.enemies:
			if not e.health.dead and not e.hidden_now and e.flat_dist(pos) < bd: bd = e.flat_dist(pos); best = e.global_position
		var to := best
		var r := gd.path(pos, best)
		if r.size() > 4: to = gd.ahead(pos, r)
		var di := Vector2(to.x - pos.x, to.z - pos.z)
		p.move_input = di.normalized() if bd > 3.2 and di.length() > 0.5 else Vector2.ZERO  # tới tầm thì đứng lại cho vũ khí làm việc
		await get_tree().physics_frame; t += 1.0 / 60.0
		if OS.has_environment("DBG") and int(t * 60) % 60 == 0: print("DEMDBG t=%.0f lều %d tại %s hero %s hp %d %s" % [t, tw.tent.health.hp, tw.tent.global_position.snappedf(0.1), p.global_position.snappedf(0.1), p.health.hp, tw.enemies.map(func(e: Enemy) -> String: return "%s(%.0f,%.0f)%d/%d%s" % [e.kind.left(4), e.global_position.x, e.global_position.z - 200.0, e.health.hp, e.state, "h" if e.hidden_now else ""])])
	p.move_input = Vector2.ZERO
	var res: Array = kq[0] if kq[0] != null else [tw.tent.health.hp, false]
	if not res[1]: res[0] = 0
	return [res[0], res[1], int(Progress.s.stats.deaths) - g0, t]
