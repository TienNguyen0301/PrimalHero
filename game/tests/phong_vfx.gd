extends Node
## Phòng thử VFX: đúng nền, ánh sáng và máy quay trên đất săn, một người đi săn và vài con bia. Mỗi đòn chụp một dải 16 khung rồi ghép thành một ảnh.
## xvfb-run -a -s "-screen 0 1280x1400x24" godot --path game --resolution 540x960 --fixed-fps 30 --audio-driver Dummy res://tests/phong_vfx.tscn -- don=na,lao out=/thu/muc [cu=1] [do=1] [khung=1]
## don: gong na na_manh lao lao_nang choang me_giap vo_giap dam_da soi_khong_lo rung_lao chet san_sang_chay san_sang_dung the the_<mã> vung (hoặc all). cu=1: tắt juice để chụp bản "trước". do=1: in số lượt vẽ và số hạt lớn nhất. khung=1: lưu cả từng khung.
const AT := Vector3(12, 0, 24)
const NHANH := [1, 3, 5, 7, 8, 9, 10, 11, 12, 14, 17, 21, 27, 36, 48, 62]
const CHAM := [1, 4, 8, 11, 13, 14, 15, 16, 18, 21, 25, 30, 38, 48, 60, 76]
const DEU := [2, 6, 10, 14, 18, 22, 26, 30, 34, 38, 42, 46, 50, 56, 64, 76]
const ALL := ["san_sang_chay", "san_sang_dung", "na", "na_manh", "lao", "lao_nang", "choang", "me_giap", "vo_giap", "dam_da", "chet", "soi_khong_lo", "rung_lao", "the", "vung"]
var a := {}
var g: TurtleMain
var tw: TurtleWorld
var foes: Array[Enemy] = []
var _tick: Callable
var _f: int = 0
var _max := {"calls": 0, "lines": 0, "gems": 0, "fx": 0, "obj": 0}

func _ready() -> void:
	process_priority = 100
	for q in OS.get_cmdline_user_args(): var k := q.split("="); a[k[0]] = k[1] if k.size() > 1 else "1"
	a.out = a.get("out", "user://vfx"); FxStrike.mode = int(a.get("kieu", "2")); DirAccess.make_dir_recursive_absolute(a.out); seed(3)
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://phong_vfx.json")
	var on: Dictionary = (Data.b4x.on as Dictionary).duplicate(); for k: String in ["story", "terrain", "journey", "hud", "quiet"]: on[k] = false
	on.juice = not a.has("cu"); Data.b4x["on"] = on
	Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); var s: Dictionary = Progress.s
	s.settings.music = 0.0; s.settings.sfx = 0.0; s.tutorial = 2; s.stats.kills = 9; s.claimed["tip:dodge"] = true; s.rua.day = 3; s.level = 4; s.rua.build["bench"] = {"lv": 1, "paid": {}, "broken": false}; s.weapons["spear"] = 1; Progress._fit()
	for f: String in ["tip:dusk", "tip:night", "tip:give", "tip:down", "tip:chop", "tip:teal", "tip:red", "tip:bell"]: s.rua.flags[f] = true
	g = TurtleMain.new(); add_child(g); tw = g.tw
	await wait(1.0); await _dong(); tw.leave(); await wait(2.0); await _dong()
	tw.player.health.immune = true; tw.cyc.left = 9999.0; tw.player.skill_left = 9999.0; tw.player.combat.set_physics_process(false)
	var list: Array = ALL if a.get("don", "all") == "all" else Array(String(a.don).split(","))
	for d: String in list: await _run(d)
	get_tree().quit()

func wait(s: float) -> void:  # lúc chờ thì không vẽ: máy vẽ bằng phần mềm nhanh hơn hẳn
	RenderingServer.render_loop_enabled = false; await get_tree().create_timer(s, true).timeout
func _dong() -> void:
	while g.open: g.open.close(); await wait(0.1)

func _process(dt: float) -> void:
	if tw == null or not is_instance_valid(tw): return
	for e in foes:
		if is_instance_valid(e) and not e.health.dead: e._stun = 9.0
	for e: Enemy in tw.enemies.duplicate():  # đất săn tự sinh thêm quái thì dọn, sân chỉ có bia
		if not foes.has(e): tw.enemies.erase(e); e.queue_free()
	if _tick.is_valid(): _tick.call(dt)

func _cam(z: String) -> void: tw.player.global_position = AT; tw.player.reset_physics_interpolation(); tw._snap_cam(); g.hud._loot.clear()

func _clear() -> void:
	_tick = Callable(); foes.clear(); tw._clear_enemies(); tw._clusters.clear(); tw.guide.visible = false; g.hud.visible = false
	for p in tw._proj: p.stop()
	for p in tw._pick: p.active = false; p.visible = false
	for t in tw._tele: t.stop()
	for n in get_tree().get_nodes_in_group("skill_fx"): n.queue_free()
	tw.player.move_input = Vector2.ZERO; tw.player.combat.target = null; tw.player._yaw_to = PI

func _foe(off: Vector3, kind: String = "rock_lizard") -> Enemy:
	if kind == "rock_lizard": kind = a.get("con", kind)
	var e := tw.spawn(kind, AT + off); e.health.max_hp = 999999; e.health.hp = 999999; e._stun = 9.0; e._yaw = atan2(-off.x, -off.z); foes.append(e); return e

func _arm(id: String) -> void:
	Progress.s.weapons = {id: int(a.get("cap", "1"))}; Progress.s.load = {"stone": id, "b1": "", "b2": ""}; Progress._fit(); Progress.weapons_changed.emit()

func _run(d: String) -> void:
	seed(hash(d)); _clear(); await wait(2.6); _cam(d)
	var idx: Array = NHANH; var mid := AT + Vector3(0, 0, -1.6); var go: Callable
	match d:
		"na", "na_manh", "lao", "lao_nang":
			var sp := d.begins_with("lao"); var id := "spear" if sp else "sling"; var strong := d in ["na_manh", "lao_nang"]; _arm(id)
			var e := _foe(Vector3(0.4, 0, -3.6)); _foe(Vector3(-1.5, 0, -4.4)); _foe(Vector3(2.4, 0, -4.6)); mid = AT + Vector3(0, 0, -2.0); idx = CHAM if sp else NHANH
			await wait(0.6); go = func() -> void: _nem(id, e, strong)
		"cung", "cung_manh", "no", "no_manh", "rang", "rang_manh", "thoi", "thoi_manh":  # bốn vũ khí còn lại, ném thật: tự bay, tự trúng, tự về tay
			var id: String = {"cung": "bow", "no": "xbow", "rang": "rang", "thoi": "blow"}[d.trim_suffix("_manh")]; _arm(id)
			var e := _foe(Vector3(0.4, 0, -3.8)); _foe(Vector3(-1.5, 0, -4.4)); _foe(Vector3(1.7, 0, -5.4)); mid = AT + Vector3(0, 0, -2.3); await wait(0.6)
			idx = [1, 3, 5, 7, 9, 10, 11, 12, 13, 15, 17, 20, 24, 30, 38, 50]
			go = func() -> void:
				var from := tw.player.hand_pos(); Projectile.next = {"mult": 1.5} if d.ends_with("_manh") else {}; tw.throw_weapon(id, from, e); tw.player._held.fire(); Juice.shot(tw, id, from, e.global_position + Vector3.UP * e.mid, d.ends_with("_manh"))
		"no_lua", "no_to", "bang", "doc", "set", "may_doc", "dat_nong", "hoi":  # nổ, băng, độc, sét giữa bầy quái
			_arm("sling"); for i in 4: _foe(Vector3(-1.5 + (i % 2) * 2.6, 0, -2.6 - (i / 2) * 2.0))
			var o := AT + Vector3(0, 0, -3.4); mid = AT + Vector3(0, 0, -2.6); idx = [1, 2, 3, 4, 6, 8, 10, 13, 16, 20, 25, 31, 38, 46, 56, 70]; await wait(0.6)
			go = func() -> void:
				match d:
					"no_lua": tw.vfx.explosion(o, 2.0)
					"no_to": tw.vfx.reaction(o, 2.4)
					"bang": tw.vfx.frost(o, 2.0)
					"doc": tw.vfx.toxic(o, 2.0)
					"set": tw.vfx.impact(foes[0].global_position + Vector3.UP * 0.8, true, Color("#fff27a"), "thunder"); for i in 3: tw.vfx.lightning(foes[i].global_position + Vector3.UP * 0.8, foes[i + 1].global_position + Vector3.UP * 0.8, Color("#ffd93a"))
					_: Cloud.drop(tw, o, 2.0, 1.9, {"may_doc": "poison", "dat_nong": "burn", "hoi": "steam"}[d])
		"bang_cham", "lua_cham", "set_cham":  # chạm nguyên tố của vũ khí bậc 3, 4, 5
			_arm("sling"); var e := _foe(Vector3(0.2, 0, -2.6)); idx = [1, 2, 3, 4, 5, 6, 8, 10, 12, 14, 17, 20, 24, 28, 34, 40]; await wait(0.6)
			go = func() -> void: tw.vfx.impact(e.global_position + Vector3(0, e.mid, 0.5), true, Color({"bang_cham": "#a8ecff", "lua_cham": "#ff9a3a", "set_cham": "#fff27a"}[d]), {"bang_cham": "icehit", "lua_cham": "lava", "set_cham": "thunder"}[d])
		"dong", "chay", "ngam":  # trạng thái trên thân quái
			_arm("sling"); for i in 2: _foe(Vector3(-1.5 + i * 2.6, 0, -2.8))
			mid = AT + Vector3(0, 0, -2.0); idx = [1, 2, 4, 6, 9, 13, 18, 24, 30, 36, 42, 48, 54, 60, 66, 72]; await wait(0.6)
			go = func() -> void: for e: Enemy in foes: e.health.status.apply({"dong": "freeze", "chay": "burn", "ngam": "poison"}[d], 1.0)
		"mua_ten", "loat_ten", "vong_xoay", "ba_hoi":  # kỹ năng của bốn vũ khí
			_arm({"mua_ten": "bow", "loat_ten": "xbow", "vong_xoay": "rang", "ba_hoi": "blow"}[d]); for i in 7: _foe(Vector3(-1.8 + (i % 3) * 1.8, 0, -2.0 - (i / 3) * 1.5))
			mid = AT + Vector3(0, 0, -2.0); idx = [2, 5, 8, 11, 14, 17, 20, 23, 26, 30, 34, 38, 42, 46, 52, 60]; await wait(0.6); go = func() -> void: SkillFx.cast(tw, Progress.skill_id()); tw.player._held.fire()
		"choang":
			var e := _foe(Vector3(-1.2, 0, -2.6)); var e2 := _foe(Vector3(1.8, 0, -3.2), "wild_boar"); idx = DEU; await wait(0.6)
			go = func() -> void: Juice.stun(e, 2.0); Juice.stun(e2, 1.2); _sau(1.0, func() -> void: e.health.hit(9999999, 1.0, 1.0, false))
		"me_giap", "vo_giap":
			var e := _foe(Vector3(0, 0, -2.6), "wild_boar"); e.give_rock(1); await wait(0.6)
			if d == "me_giap": go = func() -> void: for i in 3: _sau(0.3 * i, func() -> void: e._flash = 0.3; Juice.chip(e, e.global_position + Vector3(0, 0.8, 0.6)))
			else: go = func() -> void: e._flash = 1.0; Juice.rock_break(e)
		"dam_da":
			var e := _foe(Vector3(0.3, 0, -2.6), "wild_boar"); e._dir = Vector3.RIGHT; e._yaw = PI * 0.5; await wait(0.6)
			go = func() -> void: Juice.crash(e, e.global_position + Vector3(0.9, 0, 0)); Juice.stun(e, 2.0)
		"gong":  # hai con gồng trước khi ra đòn, con bên phải là "con to" của đêm
			var e := _foe(Vector3(-1.7, 0, -2.8)); var e2 := _foe(Vector3(0.2, 0, -4.6), "wild_boar"); var to := _foe(Vector3(2.3, 0, -2.4)); to._model.scale *= 1.3; idx = DEU; await wait(0.6)
			go = func() -> void:
				for q: Enemy in [e, e2]: var huong: Vector3 = tw.player.global_position - q.global_position; q._begin(tw.player, huong, huong.length())
				var t := [0.0]
				_tick = func(dt: float) -> void:
					for q: Enemy in [e, e2]:
						if q.state == Enemy.St.WINDUP: q._t -= dt; if q._t <= 0.0: q._go(Enemy.St.RECOVER, 9.0)
					t[0] -= dt
					if t[0] <= 0.0: t[0] = 0.34; Juice.stomp(to)
		"chet":
			var e := _foe(Vector3(0, 0, -2.6)); _foe(Vector3(-1.8, 0, -3.4)); idx = CHAM; await wait(0.6)
			go = func() -> void: e.knock(AT, 0.5); e.health.hit(9999999, 1.0, 1.0, false); e.knock(AT, 0.5); Juice.death(e)
		"soi_khong_lo", "rung_lao":
			var id := "spear" if d == "rung_lao" else "sling"; _arm(id); idx = CHAM if d == "soi_khong_lo" else DEU
			for i in 7: _foe(Vector3(-1.8 + (i % 3) * 1.8, 0, -3.0 - (i / 3) * 1.5))
			mid = AT + Vector3(0, 0, -2.7); await wait(0.6); go = func() -> void: SkillFx.cast(tw, Progress.skill_id()); tw.player._held.fire()
		"san_sang_chay", "san_sang_dung":
			var run := d == "san_sang_chay"; _arm("sling" if run else "spear"); idx = DEU; _foe(Vector3(1.0, 0, -5.0)); await wait(0.6)
			go = func() -> void:
				var t := [0.0]; tw.player.global_position = AT + (Vector3(-3.2, 0, 0) if run else Vector3.ZERO); tw.player.reset_physics_interpolation()
				_tick = func(dt: float) -> void:
					t[0] += dt; tw.player.move_input = Vector2(1, 0) if run and t[0] < 2.3 else Vector2.ZERO; Juice.ready(tw.player, "run" if run else "still", clampf((t[0] - 0.15) / 1.5, 0.0, 1.0))
			mid = AT + Vector3(0, 0, -0.6)
		"vung":  # vùng báo đòn địch đè giữa lúc hiệu ứng của hero nổ: đỏ phải còn đọc được
			_arm("sling"); for i in 5: _foe(Vector3(-1.6 + (i % 3) * 1.6, 0, -3.0 - (i / 3) * 1.5))
			await wait(0.6); idx = CHAM
			go = func() -> void:
				var t := tw.telegraph(tw.player); t.circle(AT + Vector3(0, 0, -3.4), 2.4, 1.3); var t2 := tw.telegraph(tw.player); t2.fan(AT + Vector3(-2.2, 0, -0.6), Vector3(1, 0, -0.6).normalized(), 3.2, 90.0, 1.0); SkillFx.cast(tw, Progress.skill_id())
		_:
			if not d.begins_with("the"): push_error("không có đòn " + d); return
			var one := d.trim_prefix("the_") if d != "the" else ""
			if one == "":
				for id: String in Traits.order(): await _run("the_" + id)
				return
			_arm("sling"); var e := _foe(Vector3(1.4, 0, -2.4)); _foe(Vector3(-1.4, 0, -3.0)); await wait(0.6); idx = [1, 3, 5, 7, 9, 12, 16, 22]
			var self_ := one in ["da_chay", "dung_vung", "ne_sat", "vet_do", "giu_leu"]
			go = func() -> void: Juice.trait_fx(tw, one, AT if self_ else e.global_position)
	await _chup(d, go, idx, mid)

func _sau(s: float, f: Callable) -> void: get_tree().create_timer(s, false).timeout.connect(f)

func _nem(id: String, e: Enemy, strong: bool) -> void:  # y như Combat sẽ làm: ném, báo shot, đạn tới nơi thì báo hit
	var from := tw.player.hand_pos(); var to := e.global_position + Vector3.UP * e.mid
	tw.throw_weapon(id, from, e); tw.player._held.fire(); Juice.shot(tw, id, from, to, strong)
	var q: Projectile = null
	for p in tw._proj: if p.active and p.weapon == id: q = p
	if q == null: return
	_tick = func(_dt: float) -> void:
		if q.active: return
		_tick = Callable(); Juice.hit(e, id, q._b, (q._b - from) * Vector3(1, 0, 1), strong, false)

func _chup(d: String, go: Callable, idx: Array, mid: Vector3) -> void:
	var tiles: Array[Image] = []; var c := tw.cam.unproject_position(mid + Vector3.UP * 0.8); var size := get_viewport().get_visible_rect().size
	RenderingServer.render_loop_enabled = true
	for i in 3: await RenderingServer.frame_post_draw
	go.call()
	var last: int = idx[-1]
	for f in range(1, last + 1):
		await RenderingServer.frame_post_draw
		if a.has("do"): _do()
		if not idx.has(f): continue
		var img := get_viewport().get_texture().get_image(); var k := img.get_width() / size.x
		var r := Rect2i(int(clampf(c.x * k - 200 * k, 0, img.get_width() - 400 * k)), int(clampf(c.y * k - 215 * k, 0, img.get_height() - 430 * k)), int(400 * k), int(430 * k))
		var o := img.get_region(r); o.resize(360, 387, Image.INTERPOLATE_LANCZOS); tiles.append(o)
		if a.has("khung"): o.save_png("%s/%s_%02d.png" % [a.out, d, f])
	_tick = Callable()
	var cols := 4; var rows := ceili(tiles.size() / float(cols))
	var out := Image.create(cols * 360 + (cols - 1) * 4, rows * 387 + (rows - 1) * 4, false, tiles[0].get_format()); out.fill(Color.BLACK)
	for i in tiles.size(): out.blit_rect(tiles[i], Rect2i(0, 0, 360, 387), Vector2i((i % cols) * 364, (i / cols) * 391))
	out.save_jpg("%s/%s.jpg" % [a.out, d], 0.9); print("ANH ", d)
	if a.has("do"): print("DO %s lượt vẽ %d, vệt %d, mảnh đá %d, node %d" % [d, _max.calls, _max.lines, _max.gems, _max.fx]); _max = {"calls": 0, "lines": 0, "gems": 0, "fx": 0, "obj": 0}

func _do() -> void:
	_max.calls = maxi(_max.calls, int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)))
	_max.lines = maxi(_max.lines, tw.vfx._ln.size()); _max.gems = maxi(_max.gems, tw.vfx._gs.size()); _max.fx = maxi(_max.fx, int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)))
