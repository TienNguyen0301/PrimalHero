extends Node
## Quay phim so sánh VFX: đánh THẬT (combat tự ném), từng đoạn dài cố định để hai cây quay ra khớp nhau từng khung.
## xvfb-run ... --write-movie a.avi --fixed-fps 30 res://tests/phong_vfx_quay.tscn [-- don=na,lao]
const AT := Vector3(12, 0, 24)
const DOAN := [["na", "Ná", 3.4], ["na_manh", "Ná: đòn đà chạy", 3.6], ["lao", "Lao", 3.6], ["lao_nang", "Lao nặng", 3.6], ["soi", "Sỏi khổng lồ", 2.8], ["rung", "Rừng lao", 3.2], ["guc", "Quái gục", 4.0], ["lon", "Lợn rừng: lao, húc đá, gục", 5.6], ["cho", "Cầm lao đứng chờ", 9.0], ["soi_chay", "Sỏi khổng lồ khi đang chạy", 4.2], ["bow", "Cung", 3.4], ["xbow", "Nỏ", 3.4], ["rang", "Boomerang", 3.6], ["blow", "Ống thổi", 3.8]]
var g: TurtleMain
var tw: TurtleWorld
var foes: Array[Enemy] = []
var _tick: Callable
var _chu: Label
var _t := 0.0
var _tu_do: Enemy
var a_log := true
var _bay := false
var _song := false   # quái tự do đuổi hero

func _ready() -> void:
	for q in OS.get_cmdline_user_args(): if q.begins_with("kieu="): FxStrike.mode = int(q.right(1))
	for q in OS.get_cmdline_user_args(): if q.begins_with("chup="): _chup = q.substr(5); RenderingServer.render_loop_enabled = false
	process_priority = 100; seed(5)
	var a := {}
	for q in OS.get_cmdline_user_args(): var k := q.split("="); a[k[0]] = k[1] if k.size() > 1 else "1"
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://phong_quay.json")
	var on: Dictionary = (Data.b4x.on as Dictionary).duplicate(); for k: String in ["story", "terrain", "journey", "hud", "quiet"]: on[k] = false
	on.juice = true; Data.b4x["on"] = on; Data.weapons.crit_chance = 0.0
	Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); var s: Dictionary = Progress.s
	s.settings.music = 0.0; s.settings.sfx = 1.0; s.tutorial = 2; s.stats.kills = 9; s.claimed["tip:dodge"] = true; s.rua.day = 3; s.level = 4; s.rua.build["bench"] = {"lv": 1, "paid": {}, "broken": false}; s.weapons["spear"] = 1; Progress._fit()
	for f: String in ["tip:dusk", "tip:night", "tip:give", "tip:down", "tip:chop", "tip:teal", "tip:red", "tip:bell"]: s.rua.flags[f] = true
	g = TurtleMain.new(); add_child(g); tw = g.tw
	var cl := CanvasLayer.new(); cl.layer = 100; add_child(cl); _chu = Label.new(); _chu.position = Vector2(16, 120); _chu.add_theme_font_size_override("font_size", 30); _chu.add_theme_color_override("font_outline_color", Color.BLACK); _chu.add_theme_constant_override("outline_size", 10); cl.add_child(_chu)
	await wait(1.0); await _dong(); tw.leave(); await wait(2.0); await _dong()
	tw.player.health.immune = true; tw.cyc.left = 9999.0; tw.player.skill_left = 9999.0; tw.player.combat.set_physics_process(false)
	if a.get("buoi", "") == "dem": tw.mood("night"); await wait(4.0); await _dong()
	print("BATDAU ", Engine.get_process_frames())
	for d: Array in DOAN:
		if not a.has("don") or String(a.don).split(",").has(d[0]): await _run(d)
	get_tree().quit()

var _chup := ""   # chup=<tiền tố>: chụp nhanh, chỉ vẽ đoạn tung chiêu rồi thoát (không dùng --write-movie)
func _dai(n: int) -> void:
	RenderingServer.render_loop_enabled = true; var dc := 0
	for i in n: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%03d.jpg" % [_chup, i], 0.95); dc = maxi(dc, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	print("DAI lượt vẽ nhiều nhất %d" % dc)

func wait(s: float) -> void: await get_tree().create_timer(s, true).timeout
func _dong() -> void:
	while g.open: g.open.close(); await wait(0.1)

func _process(dt: float) -> void:
	if tw == null or not is_instance_valid(tw): return
	_t += dt
	for e in foes:
		if is_instance_valid(e) and e != _tu_do and not e.health.dead and not _song: e._stun = maxf(e._stun, 5.0)
	for e: Enemy in tw.enemies.duplicate():
		if not foes.has(e): tw.enemies.erase(e); e.queue_free()
	g.hud._loot.clear()
	if a_log:  # mốc khung hình để cắt dải ảnh: trúng, gục, lao rời tay
		for e in foes:
			if not is_instance_valid(e): continue
			var hp := float(e.health.hp)
			if e.has_meta("hp") and hp < float(e.get_meta("hp")): print(("GUC " if e.health.dead else "TRUNG "), Engine.get_process_frames())
			e.set_meta("hp", hp)
		var bay := tw._proj.any(func(p: Projectile) -> bool: return p.active and not p.from_enemy and p.weapon == "spear")
		if bay and not _bay: print("PHONG ", Engine.get_process_frames())
		_bay = bay
	if _tu_do != null and not is_instance_valid(_tu_do): _tick = Callable(); _tu_do = null; tw.player.move_input = Vector2.ZERO
	if _tick.is_valid(): _tick.call(dt)

func _clear() -> void:
	_tick = Callable(); tw.player.combat.set_physics_process(false); tw.player.combat.cancel(); foes.clear(); tw._clear_enemies(); tw._clusters.clear(); tw.guide.visible = false; g.hud.visible = false
	for p in tw._proj: p.stop()
	for p in tw._pick: p.active = false; p.visible = false
	for t in tw._tele: t.stop()
	for n in get_tree().get_nodes_in_group("skill_fx"): n.queue_free()
	tw.player.move_input = Vector2.ZERO

func _foe(off: Vector3, kind: String = "rock_lizard", hp: int = 999999) -> Enemy:
	var e := tw.spawn(kind, AT + off); e.health.max_hp = hp; e.health.hp = hp; e._stun = 9.0; e._yaw = atan2(-off.x, -off.z); foes.append(e); return e

func _arm(id: String) -> void:
	Progress.s.weapons = {id: 1}; Progress.s.load = {"stone": id, "b1": "", "b2": ""}; Progress.s.equipped = [id]; Progress._fit(); Progress.weapons_changed.emit(); tw.player.combat.cd = {}

func _the(ids: Array) -> void: Traits.st()["own"] = ids.duplicate(); Traits.st()["on"] = ids.duplicate()

func _run(d: Array) -> void:
	seed(hash(d[0])); _clear(); tw.player.global_position = AT; tw.player.reset_physics_interpolation(); tw.player._yaw_to = PI; tw._snap_cam(); _chu.text = ""; _the([])
	await wait(0.6); _chu.text = d[1]
	var c := tw.player.combat
	match String(d[0]):
		"bow", "xbow", "rang", "blow": _arm(d[0]); _foe(Vector3(0.6, 0, -4.2)); _foe(Vector3(-1.6, 0, -5.0), "wild_boar"); _foe(Vector3(2.4, 0, -5.4)); c.set_physics_process(true)
		"na": _arm("sling"); _foe(Vector3(0.6, 0, -4.2)); _foe(Vector3(-1.6, 0, -5.0), "wild_boar"); _foe(Vector3(2.4, 0, -5.4)); c.set_physics_process(true)
		"na_manh":  # chạy qua chạy lại cho đầy đà
			_arm("sling"); _the(["da_chay"]); _foe(Vector3(0.0, 0, -4.0), "wild_boar"); _foe(Vector3(-2.0, 0, -4.6)); _foe(Vector3(2.0, 0, -4.6))
			var t := [0.0]; c.set_physics_process(true)
			_tick = func(dt: float) -> void: t[0] += dt; tw.player.move_input = Vector2(1, 0) if fmod(t[0], 2.4) < 1.2 else Vector2(-1, 0)
		"lao":
			_arm("spear"); _foe(Vector3(0.0, 0, -4.2), "wild_boar"); _foe(Vector3(-1.8, 0, -5.2)); _foe(Vector3(1.8, 0, -5.2))
			var t := [0.0]; c.set_physics_process(true)
			_tick = func(dt: float) -> void: t[0] += dt; tw.player.move_input = Vector2(0.45, 0) if fmod(t[0], 2.0) < 1.0 else Vector2(-0.45, 0)
		"lao_nang": _arm("spear"); _foe(Vector3(0.6, 0, -4.4), "wild_boar"); _foe(Vector3(-1.8, 0, -5.4)); c.set_physics_process(true)
		"soi", "rung":
			var id := "sling" if d[0] == "soi" else "spear"; _arm(id)
			for i in 7: _foe(Vector3(-1.8 + (i % 3) * 1.8, 0, -3.4 - (i / 3) * 1.5))
			await wait(0.4); SkillFx.cast(tw, Progress.skill_id()); tw.player._held.fire()
		"soi_chay":  # tốc độ thật: hero chạy vòng, bầy quái đuổi theo, tung hai lần
			_arm("sling"); _song = true; var t := [0.0]
			for i in 7: var e := _foe(Vector3(-2.4 + (i % 4) * 1.6, 0, -4.6 - (i / 4) * 1.5)); e._stun = 0.0; e.alert()
			_tick = func(dt: float) -> void: t[0] += dt; tw.player.move_input = Vector2(1, 0.25).rotated(t[0] * 1.3)
			for i in 2:
				await wait(0.5); print("TUNG ", Engine.get_process_frames()); SkillFx.cast(tw, Progress.skill_id()); tw.player._held.fire()
				if _chup != "": await _dai(56); get_tree().quit(); return
				await wait(1.5)
			await wait(0.2); _song = false; return
		"guc":
			_arm("sling"); for i in 3: _foe(Vector3(-1.8 + i * 1.8, 0, -3.6 - (i % 2)), "rock_lizard", 12)
			c.set_physics_process(true); await wait(1.8); _arm("spear"); _foe(Vector3(0.3, 0, -3.8), "wild_boar", 20); _foe(Vector3(-2.0, 0, -4.6), "rock_lizard", 12); await wait(float(d[2]) - 1.8); return
		"cho":  # đứng yên 3 giây không quái, quái tới, ném, rồi đứng tiếp
			_arm("spear"); c.set_physics_process(true); await wait(3.0); _foe(Vector3(0.6, 0, -4.4), "wild_boar", 70); await wait(float(d[2]) - 3.0); return
		"lon":  # lợn gồng, hero né, nó húc đá choáng, rồi bị hạ
			_arm("sling")
			var rock := Data.model("env", "env_rock_small").instantiate() as Node3D; tw.add_child(rock); Toon.apply(rock); rock.global_position = AT + Vector3(0, 0, 2.0); rock.scale = Vector3.ONE * 2.2
			var sb := StaticBody3D.new(); sb.collision_layer = 1; var cs := CollisionShape3D.new(); var bx := CylinderShape3D.new(); bx.radius = 0.9; bx.height = 2.0; cs.shape = bx; sb.add_child(cs); tw.add_child(sb); sb.global_position = AT + Vector3(0, 1, 2.0)
			var e := tw.spawn("wild_boar", AT + Vector3(0, 0, -4.2)); e.give_rock(1); e.health.max_hp = 400; e.health.hp = 400; e._yaw = 0.0; foes.append(e); _tu_do = e; e.alert()
			var st := {"ne": 0.0, "xong": false}
			_tick = func(dt: float) -> void:
				if not is_instance_valid(e): return
				if e.state == Enemy.St.WINDUP and st.ne <= 0.0 and not st.xong: st.ne = 0.55
				st.ne = float(st.ne) - dt
				tw.player.move_input = Vector2(1, 0) if st.ne > 0.22 else Vector2.ZERO
				if e.staggered() and not st.xong: st.xong = true; e.health.hp = 30; c.set_physics_process(true)
			await wait(float(d[2])); _tu_do = null; rock.queue_free(); sb.queue_free(); return
	await wait(float(d[2]) - (0.4 if String(d[0]) in ["soi", "rung"] else 0.0))
