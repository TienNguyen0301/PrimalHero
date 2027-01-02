extends Node
## Chụp kiểu đánh mới đang đánh thật giữa trận (có hai món phụ cùng bắn) và màn chọn. Chỉ để NHÌN.
## Tham số: out=<thư mục> kieu=<chong|xau|quy|vet|ep|man> [dem=1] [khung=90] [buoc=3]
const W := {"goc": "sling", "chong": "spear", "xau": "bow", "quy": "rang", "vet": "blow", "ep": "xbow"}
var a := {}
var g: TurtleMain
var tw: TurtleWorld
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); a[k[0]] = k[1]
	_lam.call_deferred()
func _cho(s: float) -> void:
	for i in maxi(1, int(s * 30.0)): await get_tree().physics_frame
func _shot(ten: String) -> void:
	RenderingServer.render_loop_enabled = true; await get_tree().process_frame; await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [a.out, ten], 0.9)
func _dong() -> void:
	for i in 12:
		if g.open == null: return
		var s: Variant = g.open; s.close()
		if s is TurtleTalk and (s.then as Callable).is_valid(): s.then.call()
		await _cho(0.1)
func _lam() -> void:
	seed(7); Progress.mode = "rua"; Progress.store = SaveStore.new("user://chup_kieu.json"); Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); Progress.s.tutorial = 2; Progress.s.settings.music = 0.0
	preload("res://scripts/b4x/vao_ngay.gd").dung(12); Progress.load_source = "main"; g = TurtleMain.new(); add_child(g); tw = g.tw; await _cho(2.0); await _dong()
	for id: String in Data.weapons.fam_order: Progress.s.weapons[id] = maxi(1, int(Progress.s.weapons.get(id, 1)))
	var v: String = a.get("kieu", "man")
	if v == "man":
		Progress.carry_at("stone", "sling"); Side.own("doi"); g._side({}); await _cho(1.2); await _shot("man_sling")
		var s := g.open as SideScreen
		Side.own("xau"); Side.own("chong")
		for id: String in ["spear", "bow", "rang", "blow", "xbow"]:
			(s.find_child("w_" + id, true, false) as Button).pressed.emit(); await _cho(1.6); await _shot("man_" + id)
		get_tree().quit(); return
	var id: String = W[v]; Progress.carry_at("stone", id); Progress.s.equipped = [id]
	var phu: Array = ["sling", "spear", "bow"].filter(func(x: String) -> bool: return x != id).slice(0, 2)
	Progress.carry_at("b1", phu[0]); Progress.carry_at("b2", phu[1])
	if v != "goc": Side.own(v); Side.wear(id, v)
	tw.side_enter("gieng"); await _cho(1.2); await _dong()
	if tw.trip == null: print("CHUP KHONG VAO DUOC"); get_tree().quit(1); return
	RenderingServer.render_loop_enabled = false; Progress.s.equipped = [id] + phu; Progress.s.load = {"stone": id, "b1": phu[0], "b2": phu[1]}
	if a.has("dem"): tw.cyc.phase = DayCycle.P.NIGHT
	for e: Enemy in tw.enemies.duplicate(): tw.enemies.erase(e); e.queue_free()
	var p := tw.player; p.health.immune = true; p.skill_left = 999.0
	var o := Vector3(0, 0, 23.0); p.global_position = o; p.reset_physics_interpolation(); tw._snap_cam(); await _cho(3.5); g.hud.visible = a.has("hud")
	var da: Node3D = null
	if v == "ep":  # một tảng đá thật phía trước để hất vào
		da = Node3D.new(); tw.root.add_child(da); da.global_position = o + Vector3(0, 0, -5.2)
		var body := StaticBody3D.new(); body.collision_layer = 1; body.collision_mask = 0; var c := CollisionShape3D.new(); var box := BoxShape3D.new(); box.size = Vector3(6.6, 3, 1.4); c.shape = box; c.position.y = 1.5; body.add_child(c); da.add_child(body)
		for i in 4: var m: Node3D = Data.model("env", "env_boulder_moss").instantiate(); da.add_child(m); m.position = Vector3(-2.4 + i * 1.6, 0, 0); m.scale = Vector3.ONE * 0.8; m.rotation.y = i; Toon.apply(m, false, 0.8)
	var l: Array[Enemy] = []
	var spots := [Vector3(0, 0, -3.4), Vector3(0.9, 0, -4.0), Vector3(-1.0, 0, -4.1), Vector3(1.9, 0, -2.6), Vector3(-2.0, 0, -2.4), Vector3(0.2, 0, -4.8)]
	if v == "xau": spots = [Vector3(1.4, 0, -1.4), Vector3(2.35, 0, -2.35), Vector3(3.3, 0, -3.3), Vector3(4.2, 0, -4.2), Vector3(-1.6, 0, -3.4), Vector3(-2.6, 0, -2.2)]
	if v == "ep": spots = [Vector3(0, 0, -3.7), Vector3(1.1, 0, -3.8), Vector3(-1.1, 0, -3.8), Vector3(2.2, 0, -3.8), Vector3(-2.2, 0, -3.8), Vector3(0.4, 0, -4.1)]
	if v == "quy": spots = [Vector3(1.9, 0, -0.6), Vector3(-1.9, 0, -0.4), Vector3(0.3, 0, -2.1), Vector3(0.6, 0, 2.0), Vector3(-1.5, 0, 1.6), Vector3(2.0, 0, 1.4)]
	for i in spots.size():
		var e := tw.spawn("rock_lizard" if i % 2 or v == "xau" and i < 4 else "wild_boar", o + spots[i]); e.health.max_hp = 99999; e.health.hp = 99999; l.append(e)
		if v in ["ep", "xau", "quy"]: e.set_physics_process(false); e.rotation.y = 0.0
	await _cho(0.2); tw._snap_cam(); p.combat.cancel()
	var n := int(a.get("khung", "90")); var b := int(a.get("buoc", "3"))
	for i in n:
		for e: Enemy in tw.enemies.duplicate():
			if not e in l: tw.enemies.erase(e); e.queue_free()
		match v:
			"chong": if i == 45 or i == 100: _day(l, o)
			"vet": p.move_input = Vector2(cos(i * 0.055), sin(i * 0.055))
		if v == "ep" and i % 45 == 44:
			for k in l.size():
				if is_instance_valid(l[k]): l[k].global_position = o + spots[k]; l[k].reset_physics_interpolation()
		if i % b == 0: await _shot("%s_%03d" % [v, i])
		else: await get_tree().process_frame
	print("CHUP XONG ", v, " shots ", p.combat.shots); get_tree().quit()
func _day(l: Array[Enemy], o: Vector3) -> void:  # kéo đàn ra sau lao cắm để chúng tự chạy qua bẫy
	for k in l.size():
		if is_instance_valid(l[k]): l[k].global_position = o + Vector3(-2.0 + k * 0.8, 0, -6.5); l[k].reset_physics_interpolation()
