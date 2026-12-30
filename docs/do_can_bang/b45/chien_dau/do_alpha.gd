extends Node
## Đo đầu đàn lớn (Agent E): hero chuẩn từ bản lưu, một đầu đàn (đúng cách _spawn_alpha), sân trống trên lưng.
## file=<bản lưu> con=<loại> [hs=1,1.5,2,3] [cach=dung,ne] [seed=1,2,3,4]. Mỗi ô in một dòng "DEM {json}".
var a := {}
var g: TurtleMain
var tw: TurtleWorld

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); a[k[0]] = k[1]
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://doalpha_%d.json" % OS.get_process_id())
	var o: Dictionary = SaveStore.validate(JSON.parse_string(FileAccess.get_file_as_string(a.file)))
	o.settings.music = 0.0; o.settings.sfx = 0.0; Progress.s = o; Progress.load_source = "new"; Progress._auto_equip(); Progress.pending_levels = 0
	g = TurtleMain.new(); add_child(g); tw = g.tw
	await _cho(90)
	for x: Node in tw.find_children("*", "CollisionObject3D", true, false):
		if x != tw.player: (x as CollisionObject3D).collision_layer = 0
	var goc := tw.player.global_position
	for hs: String in String(a.get("hs", "1,1.5,2,3")).split(","):
		for cach: String in String(a.get("cach", "dung,ne")).split(","):
			for s: String in String(a.get("seed", "1,2,3,4")).split(","):
				print("DEM " + JSON.stringify(await _luot(goc, float(hs), cach, int(s))))
	get_tree().quit()

func _cho(n: int) -> void:
	for i in n:
		if g and g.open: g.open.close()
		get_tree().paused = false
		await get_tree().physics_frame

func _luot(goc: Vector3, hs: float, cach: String, s: int) -> Dictionary:
	seed(s * 101 + roundi(hs * 10))
	var pl := tw.player
	for e: Variant in tw.enemies.duplicate():
		if is_instance_valid(e): tw.enemies.erase(e); e.queue_free()
	await _cho(90)
	pl.global_position = goc; pl.health.max_hp = Progress.max_hp(); pl.health.hp = pl.health.max_hp; pl.health.dead = false; pl.health.immune = false; pl.skill_left = 0.0; pl.combat.cd = {}; pl.move_input = Vector2.ZERO
	var foe := tw.spawn(String(a.con), goc + Vector3(0, 0, 5.0)); foe.solid = 0; foe.global_position = goc + Vector3(0, 0, 5.0); foe.home = foe.global_position; foe._roam = foe.global_position
	foe._base *= float(Data.poi.goal.A.get("scale", 1.2)); foe._model.scale = Vector3.ONE * foe._base
	foe.health.setup(roundi(float(foe.def.hp) * hs), float(foe.def.armor))
	var mat := [0]; var cb := func(v: int, _c: bool, _k: String) -> void: mat[0] += v
	pl.health.damaged.connect(cb)
	var n := 0; var ben := 1.0; var thap := 1.0
	while n < 120 * 60 and is_instance_valid(foe) and not foe.health.dead and not pl.health.dead:
		if pl.skill_left <= 0.0 and foe.flat_dist(pl.global_position) < 6.0: pl.use_skill()
		if cach == "ne":
			if n % 96 == 0: ben = 1.0 if randf() < 0.5 else -1.0
			var d := foe.flat_dist(pl.global_position); var away := pl.global_position - foe.global_position; away.y = 0; away = away.normalized()
			var v := (Vector3(-away.z, 0, away.x) * ben * 0.8 + away * (0.9 if d < 3.8 else (-0.3 if d > 5.0 else 0.0))).normalized()
			if (pl.global_position - goc).length() > 8.0: v = (v + (goc - pl.global_position).normalized()).normalized()  # không chạy vô tận khỏi chỗ đầu đàn
			for tg: Variant in tw._tele:
				if tg.active:
					var o3: Vector3 = tg.global_position; var f := Vector3(sin(tg.rotation.y), 0, cos(tg.rotation.y)); var q := pl.global_position - o3; q.y = 0; var sh: int = tg._m.get_shader_parameter("shape"); var sz: Vector2 = tg._m.get_shader_parameter("size")
					if sh == 2:
						var along := q.dot(f); var lat := q - f * along
						if along > -1.0 and along < sz.y + 1.0 and lat.length() < sz.x * 0.5 + 0.9: v = (lat if lat.length() > 0.05 else Vector3(-f.z, 0, f.x)).normalized()
					elif q.length() < sz.x + 0.6: v = q.normalized() if q.length() > 0.05 else Vector3.RIGHT
			pl.move_input = Vector2(v.x, v.z)
		else: pl.move_input = Vector2.ZERO
		thap = minf(thap, float(pl.health.hp) / pl.health.max_hp)
		await _cho(1); n += 1
		if a.has("dbg") and n % 300 == 0: print("dbg d=%.1f hp=%d shots=%d st=%d foe=%s hero=%s en=%d paused=%s" % [foe.flat_dist(pl.global_position), foe.health.hp, pl.combat.shots, foe.state, foe.global_position, pl.global_position, tw.enemies.size(), get_tree().paused])
	var chet := is_instance_valid(foe) and foe.health.dead or not is_instance_valid(foe)
	var out := {"con": a.con, "hs": hs, "cach": cach, "seed": s, "ha": chet, "ttk": snappedf(n / 60.0, 0.1), "guc": pl.health.dead, "mat_pct": roundi(100.0 * mat[0] / pl.health.max_hp), "mau_thap": roundi(thap * 100), "mau": pl.health.max_hp, "mau_quai": roundi(float(Data.enemy(a.con).hp) * hs), "dps": roundi(Progress.hero_dps())}
	pl.health.damaged.disconnect(cb); pl.health.immune = true
	return out
