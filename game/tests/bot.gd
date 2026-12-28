extends Node
## Bot kiểm thử tích hợp. mode=shots: chụp từng cảnh/màn; mode=play: tự chơi hết chuỗi nhiệm vụ, hạ boss, vào làng.
## godot [--headless --fixed-fps 60] --path game res://tests/bot.tscn -- mode=play|shots out=<thư mục> [hero=roc]
var a: Dictionary = {"mode": "play", "out": "user://", "hero": "roc"}
var g: GameMain
var t: float = 0.0
var log_t: float = 0.0
var deaths: int = 0
var boss_t: float = -1.0
var boss_tries: int = 0
var finished: bool = false
var strafe: float = 1.0
var stuck: float = 0.0
var last: Vector3
var dodge: Vector3
var side_t: float = 0.0
var said: String = ""
var rush: bool = false  # đang chạy về rùa: không dừng lại đánh

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); a[k[0]] = k[1]
	Progress.store = SaveStore.new("user://bot_%s.json" % a.mode); Progress.s = SaveStore.fresh(); Progress.s.hero = a.hero; Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0; Progress.load_source = "main"
	seed(int(a.get("seed", "7")))
	if a.mode == "shots":
		_shots()
	else:
		_start(); set_physics_process(true)

func _start() -> void:
	g = GameMain.new(); add_child(g)

func snap(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a.out, n]); print("ANH ", n)

func wait(s: float) -> void: await get_tree().create_timer(s, true).timeout

func _shots() -> void:
	set_physics_process(false)
	var part: String = a.get("part", "all")
	if part in ["all", "ui"]:
		Progress.load_source = "new"; var b: Node = load("res://scenes/boot/boot.tscn").instantiate(); Progress.store = SaveStore.new("user://bot_none.json"); add_child(b); Audio.music("bgm_trai"); await wait(1.2); await snap("01_boot"); b.queue_free(); await wait(0.2)
	Progress.s = SaveStore.fresh(); Progress.s.hero = a.hero; Progress.s.level = 4; Progress.s.weapons = {"pebble": 2, "fire_bomb": 1, "oil_flask": 1}; Progress.s.equipped = ["pebble", "fire_bomb", "oil_flask"]; Progress.s.upgrades = {"dmg": 2, "hp": 1}; Progress.s.wallet = {"gold": 126, "stone": 14, "wood": 8, "bone": 4, "gem": 0}; Progress.s.settings.sfx = 0.0; Progress.s.settings.music = 0.0; Progress.s.quests.index = 3
	_start(); var w := g.world; w.player.health.hp = 104; Progress.s.tutorial = 2; Progress.s.claimed["tip:dodge"] = true; g.hud._coach._step = 2; Progress.s.gear = {"fur_skirt": 1}; await wait(1.0)
	if part in ["all", "forest"]:
		await snap("02_checkpoint")
		w.player.global_position = Vector3(-11, 0, 12.5); await wait(1.5); await snap("03_cum1"); await wait(0.7); await snap("04_cum1b"); await wait(1.0); await snap("05_cum1c")
		w.player.health.hp = 124; w.player.global_position = Vector3(12, 0, 2.5); await wait(1.6); await snap("06_lon"); await wait(0.6); await snap("07_lon2")
		w.player.health.hp = 124; w.player.global_position = Vector3(-9, 0, -11.0); await wait(1.9); await snap("08_khi")
		w.player.health.hp = 124; w.player.global_position = Vector3(8, 0, -13.5); await wait(1.3); await snap("09_te_giac"); await wait(0.5); await snap("10_te_giac2")
		w.player.health.hp = 124; w.player.global_position = Vector3(1, 0, -21.5); await wait(0.9); await snap("11_cong_boss"); w.player.global_position = Vector3(11.5, 0, 18); await wait(1.0); await snap("12_ruong")
	if part in ["all", "ui"]:
		for n: String in ["hero", "inventory", "craft", "quests", "map", "settings", "talk"]:
			w.player.health.dead = false; g.show_screen(n); await wait(0.4); await snap("2_" + n); print("RONG %s %d/%d" % [n, g.open.panel.size.x, minf(1080, g.open.size.x)]); g.open.close(); await wait(0.1)
		Progress.add_xp(400); await wait(0.6); await snap("2_level_up")
		if g.open: g.open.close()
		Progress.pending_levels = 0; await wait(0.3)
		if g.open: g.open.close()
		g._result(true, true, true); await wait(0.4); await snap("2_ket_qua"); g.open.close(); g._result(true, false, false); await wait(0.4); await snap("2_thua"); g.open.close()
	if part == "newbie":
		Progress.s = SaveStore.fresh(); Progress.s.hero = a.hero; Progress.s.settings.sfx = 0.0; Progress.s.settings.music = 0.0; g.queue_free(); await wait(0.3); _start(); w = g.world; await wait(1.0); await snap("n0"); await wait(0.6); await snap("n1"); g.hud.set_process(false)
		for i in 26:
			var pp := w.player; var gd := w.guide; pp.move_input = Vector2.ZERO if gd.dist < 3.0 and gd.goal.has("e") else Vector2(gd.next.x - pp.global_position.x, gd.next.z - pp.global_position.z).normalized(); await wait(0.5); g.hud._q(); g.hud._hp.queue_redraw(); g.hud._slots.queue_redraw(); g.hud._skill.queue_redraw()
			if g.open: g.open.close()
			if i % 2 == 0: await snap("n%02d" % (i + 2))
	if part in ["all", "arena"]:
		w.enter("arena", "forest"); await wait(2.6); await snap("30_boss")
		for i in 7:
			w.player.health.hp = w.player.health.max_hp; await wait(0.7); await snap("31_boss_%d" % i)
		w.boss.health.hp = 400; await wait(0.3)
		for i in 9:
			w.player.health.hp = w.player.health.max_hp; await wait(0.6); await snap("32_boss2_%d" % i)
	if part in ["all", "village"]:
		Progress.s.unlocks.village = true; Progress.s.unlocks.pet = true; w.enter("village", "arena"); await wait(1.4); await snap("40_lang"); w.player.global_position = Vector3(1.0, 0, -1.6); await wait(1.0); await snap("41_npc"); w.player.global_position = Vector3(-5, 0, -1.5); await wait(1.0); await snap("42_ban"); w.player.global_position = Vector3(5, 0, 1.2); await wait(1.0); await snap("43_chuong")
	get_tree().quit()

# ---------------- tự chơi ----------------
func _physics_process(dt: float) -> void:
	if finished or g == null or g.world == null or g.world.player == null:
		return
	t += dt; log_t += dt
	var w := g.world; var p := w.player
	if g.open != null:
		_screen(); return
	if log_t > float(a.get("log", "20")):
		log_t = 0.0; print("t=%d vung=%s cap=%d hp=%d nv=%d/%d vi=%s vt=%s" % [t, w.zone, Progress.s.level, p.health.hp, Progress.s.quests.index, Progress.s.quests.count, Progress.s.wallet, p.global_position.snappedf(0.1)])
	if p.health.dead:
		p.move_input = Vector2.ZERO
		return
	if t > float(a.get("max", "1500")):
		_end(false, "het gio")
		return
	var goal := _goal(w, p)
	if int(Progress.s.bench) == 1:
		_end(true, "xong")
		return
	var mv := goal - p.global_position; mv.y = 0
	var v := mv.normalized() if mv.length() > 0.4 else Vector3.ZERO
	# né vùng báo đòn, giữ khoảng cách
	var near: Enemy = null; var nd := 99.0
	for e in w.enemies:
		var d := e.flat_dist(p.global_position)
		if d < nd: nd = d; near = e
	if near != null and nd < 5.6 and w.zone != "village" and not rush:
		var away := p.global_position - near.global_position; away.y = 0; away = away.normalized()
		side_t -= dt
		if side_t <= 0.0:
			side_t = 1.6; strafe = 1.0 if randf() < 0.5 else -1.0
		var side := Vector3(-away.z, 0, away.x) * strafe
		v = (side * 0.8 + away * (0.9 if nd < 3.8 else (-0.3 if nd > 5.0 else 0.0))).normalized()
	for tg in w._tele:
		if tg.active:
			var o := tg.global_position; var f := Vector3(sin(tg.rotation.y), 0, cos(tg.rotation.y)); var q := p.global_position - o; q.y = 0; var sh: int = tg._m.get_shader_parameter("shape"); var sz: Vector2 = tg._m.get_shader_parameter("size")
			if sh == 2:
				var along := q.dot(f); var lat := q - f * along
				if along > -1.0 and along < sz.y + 1.0 and lat.length() < sz.x * 0.5 + 0.9:
					v = (lat if lat.length() > 0.05 else Vector3(-f.z, 0, f.x)).normalized()
			elif sh == 3:
				if q.length() > sz.x * 0.62: v = q.normalized() if q.length() < sz.x + 0.8 else v
				elif q.length() > float(tg._m.get_shader_parameter("inner")) - 0.6: v = -q.normalized()
			elif sh == 1:
				if q.length() < sz.x + 0.8 and q.normalized().angle_to(f) < float(tg._m.get_shader_parameter("half_ang")) + 0.35:
					var sd := 1.0 if f.cross(q).y > 0 else -1.0; var tan := Vector3(q.z, 0, -q.x).normalized() * sd; v = (tan + q.normalized() * (1.4 if q.length() > sz.x * 0.55 else 0.2)).normalized()
			elif q.length() < sz.x + 0.6: v = q.normalized() if q.length() > 0.05 else Vector3.RIGHT
	# kẹt vật cản thì lách
	if v != Vector3.ZERO and p.global_position.distance_to(last) < 0.6 * dt:
		stuck += dt
	else:
		stuck = maxf(0.0, stuck - dt * 2.0)
	last = p.global_position
	if stuck > 0.25: v = v.rotated(Vector3.UP, 1.3 * strafe)
	g.hud.set_process(false); p.move_input = Vector2(v.x, v.z)

## Bot chơi như người mới: chỉ biết đi theo mũi tên dẫn đường, không biết trước bản đồ hay mở màn chế tạo.
func _goal(w: World, p: Player) -> Vector3:
	if w.zone == "arena" and w.boss != null and is_instance_valid(w.boss) and not w.boss.health.dead:
		if w.boss.active: boss_t += dt_()
		return w.boss.global_position
	if w.near_spot == "npc" and not Progress.s.claimed.has("talk:chief"):
		g.show_screen("talk")
	var pick := w.nearest_material(p.global_position, 3.5)
	if pick and w.clear_line(p.global_position, pick.global_position): return pick.global_position
	if not w.guide.goal.has("p"): return p.global_position
	var tx: String = w.guide.goal.get("text", Progress.quest().get("text", "")); if tx != said: said = tx; print("  t=%d chi dan: %s (%d m)" % [t, tx, roundi(w.guide.dist)])
	return w.guide.next if w.guide.dist > 1.2 else w.guide.goal.p

func dt_() -> float: return get_physics_process_delta_time()

func _screen() -> void:
	var s := g.open
	if s is LevelUpScreen:
		s._pick(s.ids[0])
	elif s is ResultScreen:
		if s.win:
			print("HA BOSS sau %.0f giay giao chien, lan thu %d, t=%.0f" % [boss_t + 1.0, boss_tries + 1, t]); s.close(); s.on_main.call()
		else:
			deaths += 1
			if s.boss:
				boss_tries += 1; print("thua boss, mau boss con %d" % g.world.boss.health.hp); boss_t = -1.0
			s.close(); s.on_main.call()
	else:
		s.close()

func _end(win: bool, why: String) -> void:
	finished = true
	print("KET THUC %s (%s) t=%.0f cap=%d chet=%d nv=%d mo=%s vi=%s vu khi=%s ha=%d pet nhat=%d" % ["DAT" if win else "HONG", why, t, Progress.s.level, deaths, Progress.s.quests.index, Progress.s.unlocks, Progress.s.wallet, Progress.s.weapons, Progress.s.stats.kills, g.world.pet.picked if g.world.pet else 0]); get_tree().quit(0 if win else 1)
