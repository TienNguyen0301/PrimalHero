extends Node
## Test tích hợp trong thế giới thật: tầm bắn, vật cản, chết, hồi sinh, pet, boss đặt lại, thưởng boss, di chuyển + bắn.
var fails: int = 0
var n: int = 0
var g: GameMain
var w: World
var p: Player

func ok(c: bool, t: String) -> void:
	n += 1; fails += 0 if c else 1
	print(("  DAT  " if c else "  HONG ") + t)

func sec(s: float) -> void:
	for i in int(s * 60): await get_tree().physics_frame

func clear() -> void:
	for e in w.enemies.duplicate():
		w.enemies.erase(e); e.queue_free()
	w._clusters.clear()
	for q in w._pick: q.active = false; q.visible = false
	for q in w._proj: q.stop()

func touch(i: int, at: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = i; e.position = at; e.pressed = down; get_viewport().push_input(e, true)

func click(at: Vector2) -> void:
	for d: bool in [true, false]:
		var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = at; e.global_position = at; e.pressed = d; get_viewport().push_input(e, true); await get_tree().process_frame

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3)
	Progress.store = SaveStore.new("user://test_world.json"); Progress.s = SaveStore.fresh(); Progress.load_source = "main"; Progress.s.settings.sfx = 0.0; Progress.s.settings.music = 0.0
	Data.weapons.crit_chance = 0.0
	g = GameMain.new(); add_child(g); w = g.world; p = w.player; await sec(0.3)
	ok(w.enemies.size() == 16 and w._clusters.size() == 5, "3 cum quai + 1 elite + 3 than lan con canh cho bat dau"); clear(); p.skill_left = 99.0; p.global_position = Vector3(0, 0, 8); await sec(0.2)
	# tam ban
	var e := w.spawn("stone_rhino", Vector3(0, 0, 0.5)); e.set_physics_process(false); await sec(1.5); ok(p.combat.shots == 0, "khong ban khi muc tieu cach 7,5 m")
	e.global_position = Vector3(0, 0, 3.5); await sec(1.0); ok(p.combat.shots >= 1 and e.health.hp < 280, "ban khi muc tieu trong 6 m")
	# vat can
	var b := ZoneBuilder.new(w, w.root); b.wall(Vector3(0, 0, 5.8), Vector3(4, 3, 0.5), 0); await sec(0.8); var s0 := p.combat.shots; var h0 := e.health.hp; await sec(1.5); ok(p.combat.shots == s0 and e.health.hp == h0, "khong ban xuyen vat can"); w.root.get_child(w.root.get_child_count() - 1).queue_free(); await sec(0.2)
	# vua chay vua ban
	s0 = p.combat.shots; g.hud.set_process(false); p.move_input = Vector2(0.4, 0); var x0 := p.global_position.x; await sec(1.7); ok(p.combat.shots > s0 and absf(p.global_position.x - x0 - 0.4 * 4.0 * 1.7) < 0.15, "vua di chuyen vua ban, dung 4 m/s"); p.move_input = Vector2.ZERO; await sec(0.1); ok(p.velocity.length() < 0.01, "tha tay la dung")
	# mot ngon: dat o dau tren man cung chay, ky nang tu tung, vu khi tu danh
	var starts: Array[Vector2] = [Vector2(250, g.hud.size.y - 400), g.hud._skill.global_position + Vector2(125, 125), Vector2(g.hud.size.x * 0.5, g.hud.size.y * 0.3)]; var good := 0
	for o: Vector2 in starts:
		clear(); g.hud.set_process(true); p.global_position = Vector3(0, 0, 8); await sec(0.1); touch(0, o, true); var dr := InputEventScreenDrag.new(); dr.index = 0; dr.position = o + Vector2(0, -130); get_viewport().push_input(dr, true); await sec(0.5); good += 1 if p.global_position.z < 6.5 else 0; touch(0, dr.position, false); await sec(0.2); good += 1 if p.velocity.length() < 0.01 else 0
	ok(good == 6, "mot ngon dat cho nao cung chay, nhac len la dung (%d/6)" % good)
	clear(); g.hud.set_process(false); p.move_input = Vector2.ZERO; p.global_position = Vector3(0, 0, 8); p.skill_left = 0.0; var a1 := w.spawn("wild_boar", Vector3(2, 0, 8)); a1.set_physics_process(false); await sec(0.3); ok(p.skill_left <= 0.0, "mot quai thuong, mau day: khong phi ky nang"); var a2 := w.spawn("wild_boar", Vector3(-2, 0, 8)); a2.set_physics_process(false); await sec(0.8); ok(p.skill_left > 10.0 and a1.health.hp < a1.health.max_hp and a2.health.hp < a2.health.max_hp, "hai quai ap sat: tu tung Dam dat"); p.skill_left = 99.0
	clear(); Progress.s.weapons = {"pebble": 1}; Progress.grant_weapon("fire_bomb"); Progress.grant_weapon("oil_flask"); var dm := w.spawn("stone_rhino", Vector3(0, 0, 4)); dm.set_physics_process(false); dm.health.max_hp = 9999; dm.health.hp = 9999; var seen := {}
	for i in 720:
		await get_tree().physics_frame
		for k: String in p.combat.cd:
			if float(p.combat.cd[k]) > 0.5: seen[k] = true
	ok(seen.size() == 3, "ba vu khi vua nhan la tu danh het: %s" % [seen.keys()]); Progress.s.weapons = {"pebble": 1}; Progress._auto_equip(); clear()
	await sec(0.6); var pb: Button = null
	for q in g.hud.find_children("*", "Button", true, false):
		if q == g.hud._pause: pb = q
	await click(pb.get_global_rect().get_center()); await get_tree().process_frame; ok(g.open is SettingsScreen and get_tree().paused, "nut tam dung mo man va dung tran"); g.open.go.emit("hero"); await get_tree().process_frame; ok(g.open is HeroScreen and get_tree().paused, "doi tab giu tran dang dung"); g.open.close(); await sec(0.1); ok(not get_tree().paused, "dong man thi chay tiep"); g.hud.set_process(false); p.move_input = Vector2.ZERO
	# che tao: xem o dau cung duoc, chi ren duoc canh leu
	var gw: Dictionary = Progress.s.wallet.duplicate(); Progress.s.wallet = {"gold": 500, "stone": 50, "wood": 50, "bone": 0, "gem": 0}; var can: Array[int] = []
	for sp: String in ["", "checkpoint"]:
		w.near_spot = sp; g.show_screen("craft"); can.append(0 if (g.open.body.find_child("Forge", true, false) as Button).disabled else 1); g.open.close(); await get_tree().process_frame
	ok(can == [0, 1], "nut che tao chi bam duoc canh leu %s" % [can]); Progress.s.wallet = gw; w.near_spot = ""
	# dan duong: tim duoc loi toi moi dich, mui ten doi theo nhiem vu
	var fr: Dictionary = Data.areas.forest; var bad_p: Array[String] = []; var from := ZoneBuilder.v3(fr.checkpoint) + Vector3(0.6, 0, 1.0)
	for q: Array in [["ruong", fr.chest], ["mo da", fr.collection], ["cong boss", fr.boss_gate], ["cong lang", [0, 28.8]]] + fr.clusters.map(func(c: Dictionary) -> Array: return ["cum", c.center]) + fr.wood_piles.map(func(c: Array) -> Array: return ["go", c]):
		var pa := w.guide.path(from, ZoneBuilder.v3(q[1])); var en := pa[-1] if pa.size() > 0 else from
		if Vector2(en.x - float(q[1][0]), en.z - float(q[1][1])).length() > 1.8: bad_p.append("%s %s" % q)
	ok(bad_p.is_empty(), "mui ten tim duoc duong toi moi diem %s" % [bad_p])
	var sq: Dictionary = Progress.s.quests.duplicate(); var cl: Dictionary = Progress.s.claimed.duplicate(); Progress.s.quests = {"index": 1, "count": 0}; ok(w.guide.pick().p.distance_to(ZoneBuilder.v3(fr.collection)) < 0.1, "nhiem vu nhat da: chi toi mo da"); Progress.s.quests.index = 2; Progress.s.wallet = {"gold": 30, "stone": 5, "wood": 0, "bone": 0, "gem": 0}; ok(w.guide.pick().p.distance_to(ZoneBuilder.v3(fr.checkpoint)) < 0.1, "du do nang cap: chi ve leu")
	# canh leu: tu nang, khong phai bam gi
	p.global_position = ZoneBuilder.v3(fr.checkpoint); await sec(0.6); ok(int(Progress.s.weapons.pebble) == 2 and Progress.have("gold") == 20 and g.open == null, "dung canh leu tu nang vu khi (thuong nhiem vu 20 vang)"); await sec(1.5); ok(Progress.s.weapons.has("oil_flask"), "du go va vang thi tu che tao binh dau")
	# giap, bua: co la tu mac mon tot nhat, chi cap mot lan
	Progress.s.gear = {}; var hp0 := Progress.max_hp(); ok(Progress.grant_gear("fur_skirt") and not Progress.grant_gear("fur_skirt") and Progress.max_hp() == hp0 + 20 and is_equal_approx(p.health.armor, 10.0), "nhat giap la mac ngay"); Progress.grant_gear("stone_mail"); ok(Progress.worn("armor") == "stone_mail" and int(Progress.gear_sum("armor")) == 25, "co giap tot hon thi tu doi, khong cong don"); Progress.grant_gear("tooth_charm"); ok(is_equal_approx(Progress.crit(), 0.10), "bua rang thu +10% chi mang"); Progress.s.gear = {}; Progress.s.weapons = {"pebble": 1}; Progress._auto_equip(); Progress.stats_changed.emit(); Progress.s.quests = sq; Progress.s.claimed = cl; Progress.s.wallet = gw; p.skill_left = 99.0
	# da cuoi 3 hit
	clear(); p.global_position = Vector3(0, 0, 8); e = w.spawn("rock_lizard", Vector3(0, 0, 4)); e.set_physics_process(false); s0 = p.combat.shots; var t := 0.0
	while not e.health.dead and t < 6.0: await get_tree().physics_frame; t += 1.0 / 60
	ok(e.health.dead and p.combat.shots - s0 == 3, "than lan 60 HP: dung 3 vien da (%.1f giay)" % t)
	# quai chet khong gay sat thuong
	clear(); var boar := w.spawn("wild_boar", Vector3(0, 0, 4)); boar.alert(); t = 0.0
	while boar.state != Enemy.St.WINDUP and t < 4.0: await get_tree().physics_frame; t += 1.0 / 60
	h0 = p.health.hp; boar.health.hit(9999, 1, 1, false); await sec(1.5); ok(boar.state == Enemy.St.DEAD and p.health.hp == h0, "quai chet giua luc bao don khong gay sat thuong")
	# phan ung qua the gioi that
	clear(); Progress.s.quests.index = 3; e = w.spawn("stone_rhino", Vector3(0, 0, 4.5)); e.set_physics_process(false); e.health.armor = 0; var e2 := w.spawn("wild_boar", Vector3(1.8, 0, 4.5)); e2.set_physics_process(false); p.combat.set_physics_process(false); await sec(0.1); e.health.hit(8, 1, 1, false, "oil"); e.health.hit(30, 1, 1, false, "fire"); ok(e.health.hp == 280 - 78 and e2.health.hp == 60 and int(Progress.s.quests.index) == 3, "phan ung no 40 trong 2,5 m"); p.combat.set_physics_process(true); ok(w.gate_lock("arena") != "ok", "chua ha te giac: cong boss con khoa"); e.health.hit(9999, 1, 1, false); await sec(0.2); ok(int(Progress.s.quests.index) == 4, "ha te giac xong nhiem vu 4")
	# chet: giu tai nguyen, ve checkpoint
	clear(); Progress.s.wallet.gold = 55; Progress.s.wallet.stone = 0; Progress.s.wallet.wood = 0; var died := [0]; p.died.connect(func() -> void: died[0] += 1); p.health.hit(9999, 1, 1, false); p.health.hit(9999, 1, 1, false); ok(not p.use_skill(), "khong dung ky nang khi chet"); await sec(2.0); ok(died[0] == 1 and g.open is ResultScreen, "hero chet mot lan, hien man ket qua"); g.open.close(); w.respawn(); await sec(0.8); ok(not p.health.dead and p.health.hp == p.health.max_hp and Progress.have("gold") == 55 and p.global_position.distance_to(Vector3(0, 0, 20)) < 2.5, "ve checkpoint, giu tai nguyen, day mau")
	# cong khoa
	ok(w.gate_lock("village") != "ok" and w.gate_lock("arena") == "ok", "cong lang khoa toi khi ha boss, cong boss mo sau khi ha te giac")
	# pet
	clear(); Progress.s.unlocks.pet = true; w._spawn_pet(); p.global_position = Vector3(0, 0, 8); await sec(0.5); w.drop("stone", 1, Vector3(3.2, 0, 8)); w.drop("stone", 1, Vector3(7.5, 0, 8)); var st := Progress.have("stone"); await sec(3.0); ok(Progress.have("stone") == st + 1 and w.pet.picked == 1, "pet nhat vat lieu trong 4 m, bo qua mon o xa"); w.pet.global_position = p.global_position + Vector3(14, 0, 0); await sec(0.3); ok(w.pet.global_position.distance_to(p.global_position) < 12.0, "pet cach hon 12 m thi ve gan")
	# boss
	Progress.s.hp = 100; w.enter("arena", "forest"); await sec(2.0); var bs := w.boss; ok(bs.active and w.enemies.size() == 1, "boss vao tran, san khong co quai khac"); p.combat.set_physics_process(false); bs.health.hit(4200, 1, 1, false); await sec(0.2); ok(bs.phase == 2 and bs.health.hp < 450, "duoi 50% sang phase 2")
	p.health.dead = false; p.health.hit(9999, 1, 1, false); await sec(2.0); ok(g.open is ResultScreen, "thua boss hien man thu lai"); g.open.close(); w.respawn(); await sec(0.8); w.enter("arena", "forest"); await sec(1.6); ok(w.boss.health.hp == 900 and w.boss.phase == 1, "boss dat lai day mau")
	Progress.s.unlocks = {"village": false, "pet": false}; var gd := Progress.have("gold"); w.boss.health.hit(99999, 1, 1, false); await sec(0.2); ok(Progress.s.unlocks.village and Progress.s.unlocks.pet, "ha boss mo lang va pet trong mot giao dich"); await sec(2.8); ok(g.open is ResultScreen and g.open.first, "man ket qua co thuong lan dau"); g.open.close(); await sec(0.2); w.travel("village"); await sec(1.0); ok(w.zone == "village" and Progress.have("gold") == gd + 100 + 60 + 50, "vang: 100 lan dau + 60 roi + 50 nhiem vu, khong nhan doi (%d)" % (Progress.have("gold") - gd))
	w.enter("arena", "forest"); await sec(1.6); gd = Progress.have("gold"); w.boss.health.hit(99999, 1, 1, false); await sec(3.0); if g.open: g.open.close()
	w.enter("village", "arena"); ok(Progress.have("gold") == gd + 60, "ha boss lan hai chi co thuong lap")
	# tai lai tu file
	var sv := SaveStore.new("user://test_world.json").load_save(); ok(sv.source == "main" and sv.data.unlocks.village and sv.data.checkpoint == "village", "mo lai game: vao lang, giu mo khoa")
	# do roi sat tuong san boss phai nam trong san
	w.enter("arena", "forest"); await sec(0.2)
	for i in 30: w.drop("gold", 1, Vector3(cos(i), 0, sin(i)) * 12.8)
	await sec(1.0); ok(w._pick.all(func(q: Pickup) -> bool: return not q.active or Vector2(q.global_position.x, q.global_position.z).length() <= 12.1), "do roi luon nam trong san")
	# quai khong dung de len hero
	w.enter("forest", ""); clear(); p.global_position = Vector3(0, 0, 8); p.health.immune = true; p.combat.set_physics_process(false); g.hud.set_process(false); p.move_input = Vector2.ZERO
	for i in 6: w.spawn("rock_lizard" if i % 2 else "wild_boar", Vector3(cos(i) * 4, 0, 8 + sin(i) * 4)).alert()
	await sec(2.0); var bad := 0; var all := 0; var near := 99.0
	for i in 240:
		await get_tree().physics_frame
		for q in w.enemies:
			if q.state == Enemy.St.ATTACK: continue
			var dd := Vector2(q.global_position.x - p.global_position.x, q.global_position.z - p.global_position.z).length(); all += 1; near = minf(near, dd); bad += 1 if dd < float(q.def.radius) + 0.6 else 0
	ok(near < 2.5 and bad < all * 0.03, "quai ap sat nhung khong de len hero (gan nhat %.2f m, de %d/%d khung)" % [near, bad, all]); p.combat.set_physics_process(true)
	# suc chua
	w.enter("forest", ""); clear(); p.global_position = Vector3(0, 0, 8)
	for i in 25: w.spawn(["rock_lizard", "wild_boar", "wild_monkey"][i % 3], Vector3(cos(i) * 5, 0, 8 + sin(i) * 5))
	p.health.immune = true; await sec(4.0); ok(w._proj.size() == 40, "25 quai cung luc khong loi, pool 40 dan")
	for f: String in ["user://test_world.json", "user://test_world.json.bak"]:
		if FileAccess.file_exists(f): DirAccess.remove_absolute(f)
	print("KET QUA %d/%d dat" % [n - fails, n]); get_tree().quit(1 if fails else 0)
