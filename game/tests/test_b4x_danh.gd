extends "res://tests/test_world.gd"
## Chiến đấu B4X: thế đánh, giáp đá, choáng, tám thẻ nét, kỹ năng biết chờ, và bản lưu cũ y hệt.
## phần: (trống) = tất cả · do = chỉ đo sát thương mỗi giây · anh = chụp con giáp đá (cần màn hình, thêm thư mục)
class ChuyenGia extends StoryDay:
	var step: Dictionary = {}
	var hits: Array = []
	func now() -> Dictionary: return step
	func on_strong_hit(p: Vector3, r: float) -> void: hits.append([p, r])
	func tick(_dt: float, _p: Vector3) -> void: pass  # lớp giả không gắn vào đất săn thật
	func done() -> bool: return true
	func goal() -> Dictionary: return {}
	func aim() -> Dictionary: return {}

var tw: TurtleWorld
var m: TurtleMain
var story: ChuyenGia
const O := Vector3(0, 0, 4)  # bãi trống để đo

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; Progress.store = SaveStore.new("user://b4x_danh%d.json" % OS.get_process_id()); DirAccess.remove_absolute("user://b4x_danh%d.json" % OS.get_process_id())
	Data.weapons.crit_chance = 0.0; Data.b4x.on.story = false  # đất săn của chuyện do phần Level dựng, ở đây dùng lớp giả
	var args := OS.get_cmdline_user_args(); var part := args[0] if args.size() else ""
	if part == "anh": await _anh(args[1])
	elif part == "do": await _moi(); await _xuong(); await _do()
	else:
		# "a", "b", "c": ba phần độc lập để chạy song song; không ghi gì thì chạy đủ một lượt
		if part in ["", "a"]: await _cu(); await _moi(); await _dem()
		else: await _moi()
		await _xuong()
		var l := {"a": ["_na", "_lao", "_tuong", "_giap", "_hut", "_choang", "_khung", "_vach_dan"], "b": ["_the_danh", "_the_dung", "_the_chet", "_the_ne", "_the_nhat", "_ky_nang", "_hinh"], "c": ["_50", "_do"]}
		for k: String in l:
			if part in ["", k]:
				for f: String in l[k]: await call(f)
	DirAccess.remove_absolute("user://b4x_danh%d.json" % OS.get_process_id()); print("B4X_DANH: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

# --- dựng cảnh ---
func _moi(cal: bool = true) -> void:
	if m: m.queue_free(); get_tree().paused = false; await get_tree().process_frame; await get_tree().process_frame
	Progress.s = SaveStore.fresh(); Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0; Progress.s.tutorial = 2; Progress.s.claimed["tip:dodge"] = true; Progress.pending_levels = 0
	if cal: B4x.begin(Progress.s)
	m = TurtleMain.new(); add_child(m); tw = m.tw; w = tw; p = tw.player; await sec(0.1); await _dong(); m.hud.set_process(false)  # cần điều khiển của màn không ghi đè hướng chạy

func _dong() -> void:
	var k := 0
	while m.open and k < 30: k += 1; m.open.close(); await get_tree().process_frame; await get_tree().process_frame

func _xuong() -> void:
	tw.leave(); await sec(0.8); await _dong(); tw._clear_enemies(); tw._clusters.clear(); tw._nodes.clear(); tw.poi = null; tw.cyc.start(DayCycle.P.DAY, 9999.0)
	for b: StaticBody3D in tw.root.find_children("*", "StaticBody3D", true, false): b.collision_layer = 0  # bãi trống, vật cản do từng ca tự dựng
	story = ChuyenGia.new(); tw.add_child(story); tw.story = story

func _cam(id: String) -> void:  # cầm đúng một món ở ô chính
	Progress.s.weapons = {id: 1}; Progress.s.load = {"stone": id, "b1": "", "b2": ""}; Progress.s.equipped = [id]; p.combat.cd = {}

func _the(ids: Array) -> void: Traits.st()["own"] = ids.duplicate(); Traits.st()["on"] = ids.duplicate()

func _don(at: Vector3 = O) -> void:  # dọn sân, hero về chỗ, hết mọi thứ đang tích
	Progress.pending_levels = 0; await _dong(); get_tree().paused = false  # nhặt đủ kinh nghiệm thì màn chọn thẻ mở ra và dừng trận
	for e in w.enemies.duplicate(): w.enemies.erase(e); e.queue_free()
	for q in w._proj: q.stop()
	for q in w._pick: q.active = false; q.visible = false
	for t in w._tele: t.stop()
	for c in w.root.get_children():
		if c.is_in_group("skill_fx") or c is Cloud: c.queue_free()
	p.move_input = Vector2.ZERO; p.global_position = at; p.health.hp = p.health.max_hp; p.health.ward = false; p.combat.cancel(); p.skill_left = 999.0; story.hits.clear(); story.step = {}
	await sec(0.2); p.combat.cd = {}; Stance.reset()

func _bia(kind: String, at: Vector3, hp: int = 100000) -> Enemy:  # con đứng yên để đo đòn
	var e := w.spawn(kind, at); e.global_position = at; e.set_physics_process(false); e.health.max_hp = hp; e.health.hp = hp; e.health.armor = 0.0; return e

func _con(kind: String, at: Vector3, rock: int = 0) -> Enemy:
	var e := w.spawn(kind, at)
	if rock: e.give_rock(rock)
	return e

func _vach(at: Vector3, size: Vector3) -> StaticBody3D:
	var s := StaticBody3D.new(); s.collision_layer = 1; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = size; cs.shape = bx; s.add_child(cs); w.root.add_child(s); s.global_position = at + Vector3.UP; return s

func _mat_mau(e: Enemy, s: float) -> Array:  # các lần mất máu trong s giây
	var o: Array = []; var f := func(k: int, _c: bool, _t: String) -> void: o.append(k)
	e.health.damaged.connect(f); await sec(s); e.health.damaged.disconnect(f); return o

func _cho(cond: Callable, s: float) -> bool:
	for i in int(s * 60):
		if cond.call(): return true
		await get_tree().physics_frame
	return false

# --- bản lưu cũ ---
func _cu() -> void:
	await _moi(false); await _xuong(); _cam("spear"); _the(["no_xac", "pha_don", "vet_do"])
	ok(not B4x.cal() and Stance.kind() == "" and Stance.k() == 0.0 and not Traits.on("no_xac"), "bản lưu cũ: không thế đánh, không thẻ")
	await _don(); var e := _bia("stone_rhino", O + Vector3(0, 0, -4)); e.give_rock(1); e.stagger(2.0); e.pin(1.0)
	ok(e.rock == 0 and e.health.plate == 1.0 and not e.staggered() and e.health.stun_k == 1.0, "bản lưu cũ: không giáp đá, không choáng")
	var l := await _mat_mau(e, 2.5); ok(l.size() >= 2 and l.all(func(x: int) -> bool: return x == l[0]) and l[0] < 45 and story.hits.is_empty(), "bản lưu cũ: lao đứng yên vẫn đau như thường, không báo chuyện: %s" % [l])
	await _don(); _bia("wild_boar", O + Vector3(6, 0, 0)); _bia("wild_boar", O + Vector3(-6, 0, 0)); p.skill_left = 0.0; await sec(0.1); ok(p.skill_left > 5.0, "bản lưu cũ: hai con trong tầm là tung kỹ năng ngay, không chờ")
	await _don(); var a := _bia("baby_lizard", O + Vector3(0, 0, -5), 1); var b := _bia("baby_lizard", O + Vector3(1.0, 0, -5), 40); a.health.hit(10, 1, 1, false); ok(b.health.hp == 40, "bản lưu cũ: hạ con nào không nổ xác")
	var boar := _con("wild_boar", O + Vector3(0, 0, -4)); await get_tree().physics_frame; boar.health.hit(1, 1, 1, false); await sec(0.02); ok(boar._mats[0].get_shader_parameter("flash") > 0.4, "bản lưu cũ: chớp trắng như cũ")

# --- ban đêm: giữ lều, quái tới lều, đống đá ---
func _dem() -> void:
	_cam("sling"); _the(["giu_leu"]); var tent := tw.tent.global_position
	p.global_position = tent + Vector3(0, 0, 3.0); ok(Traits.damage_mult(w) == 1.0, "giữ lều: ban ngày không thưởng")
	tw.cyc.phase = DayCycle.P.NIGHT
	ok(Traits.damage_mult(w) == 1.4, "giữ lều: ban đêm đứng gần lều mạnh hơn 40%"); p.global_position = tent + Vector3(0, 0, 9.0); ok(Traits.damage_mult(w) == 1.0, "giữ lều: đứng xa thì thôi"); _the([]); p.global_position = tent + Vector3(0, 0, 3.0); ok(Traits.damage_mult(w) == 1.0, "không mang thẻ thì không thưởng")
	p.combat.set_physics_process(false); var a := _bia("baby_lizard", tent + Vector3(2.5, 0, 0)); var b := _bia("baby_lizard", tent + Vector3(-2.5, 0, 0)); p.global_position = tent + Vector3(0, 0, 2.0)
	var cap: Array[Enemy] = [a, b]
	ok(p.combat._worth(cap), "đêm: quái tới lều thì hai con cách xa cũng đáng tung"); tw.cyc.phase = DayCycle.P.MORNING; ok(not p.combat._worth(cap), "ngày: hai con cách xa thì chưa")
	w.enemies.erase(a); w.enemies.erase(b); a.queue_free(); b.queue_free(); p.combat.set_physics_process(true)
	var q := NightEnemy.new(); q.setup("rock_lizard", tw, Vector3.ZERO); q.setup_gate("W", Vector3(-6, 0, 0), Vector3(-1, 0, 0)); tw.back.add_child(q); q.state = Enemy.St.CHASE
	q._move(Vector3.RIGHT, 2.0, 0.016); var v0 := q.velocity.length(); q.drag = 0.5; q._move(Vector3.RIGHT, 2.0, 0.016); ok(is_equal_approx(q.velocity.length(), v0 * 0.5) and v0 > 1.0, "đêm: drag 0,5 thì quái đi chậm nửa (%.2f -> %.2f)" % [v0, q.velocity.length()]); q.queue_free()
	var to := NightEnemy.new(); to.setup("rock_lizard", tw, Vector3.ZERO); to.setup_gate("W", Vector3(-6, 0, 0), Vector3(-1, 0, 0)); tw.back.add_child(to)
	var thuong := to._model.scale.x; to._model.scale *= 1.3; to._climb = 0.0; to.collision_layer = 4; to.state = Enemy.St.CHASE; await sec(0.1); to.knock(p.global_position, 1.0); await sec(0.4)
	ok(to.big and is_equal_approx(to._model.scale.x, thuong * 1.3), "đêm: con to ăn đòn xong vẫn to (%.2f, thường %.2f)" % [to._model.scale.x, thuong]); to.queue_free()

# --- thế đánh ---
func _chay_vong(e: Enemy, s: float, pat: Array = []) -> Array:  # chạy vòng quanh con quái ở 4 m; pat = [đứng, chạy] giây, rỗng = chạy suốt
	var o: Array = []; var f := func(k: int, _c: bool, _t: String) -> void: o.append(k)
	e.health.damaged.connect(f)
	for i in int(s * 60):
		var r := p.global_position - e.global_position; r.y = 0
		var go := pat.is_empty() or fmod(i / 60.0, float(pat[0]) + float(pat[1])) >= float(pat[0])
		var d := Vector3(-r.z, 0, r.x).normalized() + r.normalized() * (4.0 - r.length())
		p.move_input = Vector2(d.x, d.z).limit_length(1.0) if go else Vector2.ZERO
		await get_tree().physics_frame
	p.move_input = Vector2.ZERO; e.health.damaged.disconnect(f); return o

var _ghim: Array = []  # bia đo bị giữ nguyên chỗ
func _giu() -> void:
	if get_tree().paused:  # màn chọn thẻ mở giữa lúc đo thì đóng, không thì đồng hồ đo đứng
		if m.open: m.open.close()
		Progress.pending_levels = 0; get_tree().paused = false
	for q: Array in _ghim: q[0].global_position = q[1]
	for e in w.enemies.duplicate():  # đất săn tự thả thêm quái (ổ, bẫy, việc ngày): gạt đi để không lẫn vào số đo
		if not _ghim.any(func(q: Array) -> bool: return q[0] == e):
			w.enemies.erase(e); e.queue_free()

func _dps(id: String, pat: Variant, cum: int = 1) -> float:  # pat: "dung", "chay" hay [đứng, chạy]
	await _don(); _cam(id); _the([]); var es: Array[Enemy] = []; var c := O + Vector3(0, 0, -4)
	for i in cum:
		var at := c + Vector3((i % 3) * 1.1 - (1.1 if cum > 1 else 0.0), 0, -(i / 3) * 1.1); var e := _bia("wild_boar", at)
		e.def = e.def.duplicate(); e.def.speed = 0.0; e.def.range = 0.0; e.def.aggro = 0.0; e.set_physics_process(true); es.append(e)
		_ghim.append([e, at])
	var t0 := 0
	for e in es: t0 += e.health.hp
	var s0 := p.combat.shots; get_tree().physics_frame.connect(_giu)
	if pat is String and pat == "dung": await sec(30.0)
	else: await _chay_vong(es[0], 30.0, pat if pat is Array else [])
	var t1 := 0
	for e in es: t1 += e.health.hp
	get_tree().physics_frame.disconnect(_giu); _ghim.clear()
	return (t0 - t1) / 30.0

func _na() -> void:
	_cam("sling"); _the([]); await _don(); ok(Stance.kind() == "run" and Stance.k() == 0.0, "cầm Ná: thế chạy, vạch trống")
	var e := _bia("stone_rhino", O + Vector3(0, 0, -4)); var s0 := p.combat.shots; await sec(10.0); var dung := p.combat.shots - s0
	await _don(); e = _bia("stone_rhino", O + Vector3(0, 0, -4)); s0 = p.combat.shots; await _chay_vong(e, 10.0); var chay := p.combat.shots - s0
	ok(chay >= roundi(dung * 1.18) and chay <= roundi(dung * 1.32), "Ná đang chạy bắn nhanh hơn chừng 25%%: đứng %d phát, chạy %d phát" % [dung, chay])
	await _don(); p.move_input = Vector2(1, 0); await sec(0.5); var giua := Stance.k(); await sec(0.8); var day := Stance.k(); p.move_input = Vector2.ZERO; await sec(0.6)
	ok(giua > 0.3 and giua < 0.8 and day == 1.0 and Stance.k() == 0.0, "vạch Ná tích khi chạy (%.2f, %.2f), đứng lại thì tụt" % [giua, day])

func _lao() -> void:
	_cam("spear"); _the([]); await _don(); ok(Stance.kind() == "still", "cầm Lao: thế đứng")
	p.combat.set_physics_process(false); Stance.step(false, 0.55); ok(Stance.k() < 1.0 and Stance.take("spear", false).is_empty(), "đứng chưa đủ 0,6 giây: ném thường")
	Stance.step(false, 0.1); ok(Stance.k() == 1.0 and Stance.take("spear", true).is_empty(), "đang chạy thì không ném nặng"); var o := Stance.take("spear", false); ok(o.mult == 2.0 and o.pin == 1.0 and o.heavy and Stance.k() == 0.0, "đứng đủ: ném nặng, ném xong tích lại từ đầu"); p.combat.set_physics_process(true)
	await _don(); var e := _bia("stone_rhino", O + Vector3(0, 0, -4)); e.def = e.def.duplicate(); e.def.elite = false
	p.combat.cd = {"spear": 0.7}; var l := await _mat_mau(e, 1.3)
	ok(l.size() == 1 and story.hits.size() == 1 and e.health.stun_k == 1.5, "phát nặng: trúng, ghim chân, báo chuyện chỗ chạm: %s" % [l])
	var nang: int = l[0] if l.size() else 0
	await _don(); e = _bia("stone_rhino", O + Vector3(0, 0, -4)); e.def = e.def.duplicate(); e.def.elite = false; l = await _chay_vong(e, 1.3); var thuong: int = l[0] if l.size() else 0
	ok(thuong > 0 and absi(nang - thuong * 2) <= 1 and story.hits.is_empty() and not e.staggered(), "vừa chạy vừa ném thì thường (%d), ném nặng gấp đôi (%d)" % [thuong, nang])
	await _don(); var boss := _bia("stonehorn_night", O + Vector3(0, 0, -4)); var giap := _bia("wild_boar", O + Vector3(1, 0, -4)); giap.give_rock(1); await sec(1.4)
	ok(boss.health.hp < boss.health.max_hp and not boss.staggered() and not giap.staggered(), "không ghim được trùm, không ghim được con giáp đá")
	await _don(); e = _bia("stone_rhino", O + Vector3(0, 0, -4)); e.pin(1.0); e._stagger = 0.0; e.pin(1.0); ok(not e.staggered(), "vừa ghim xong chưa ghim lại được: không khoá chết một con")
	e._pin_cd = 0.0; e.pin(1.0); ok(e.staggered(), "hết nghỉ thì ghim lại được")

func _tuong() -> void:
	_cam("spear"); _the([]); await _don(); var tg := O + Vector3(0, 0, -4); var s := p.combat.shots
	await sec(1.5); ok(p.combat.shots == s, "không quái, không tường: không ném vu vơ")
	story.step = {"type": "break", "at": [tg.x, tg.z]}; await sec(1.2)
	ok(not story.hits.is_empty() and Vector2(story.hits[0][0].x - tg.x, story.hits[0][0].z - tg.z).length() < 0.3, "đứng yên gần tường nứt: ném nặng vào đúng tường")
	await _don(); story.step = {"type": "break", "at": [tg.x, tg.z - 3.0]}; await sec(1.5); ok(story.hits.is_empty(), "tường xa hơn 6 m thì thôi")
	await _don(); story.step = {"type": "break", "at": [tg.x, tg.z]}
	for i in 90: p.move_input = Vector2(1 if (i / 20) % 2 == 0 else -1, 0); await get_tree().physics_frame
	ok(story.hits.is_empty(), "đang chạy thì không ném vào tường")
	await _don(); story.step = {"type": "gather", "at": [tg.x, tg.z]}; await sec(1.5); ok(story.hits.is_empty(), "bước khác 'break' thì không nhắm")
	await _don(); _cam("sling"); story.step = {"type": "break", "at": [tg.x, tg.z]}; await sec(1.5); ok(story.hits.is_empty(), "cầm Ná không ném vào tường")
	await _don(); _cam("sling"); _bia("stone_rhino", tg); p.skill_left = 0.0; ok(p.use_skill(), "tung Sỏi khổng lồ"); await sec(1.3)
	ok(story.hits.size() == 1 and story.hits[0][0].distance_to(tg) < 1.0 and story.hits[0][1] > 2.0, "Sỏi khổng lồ chạm đất cũng báo chuyện, đúng chỗ đàn quái")

# --- giáp đá ---
func _giap() -> void:
	_cam("sling"); _the([]); await _don(); var e := _bia("wild_boar", O + Vector3(0, 0, -4), 100); e.give_rock(1)
	ok(e.rock == 1 and e._plates.size() == 3, "giáp đá gắn ba phiến nhìn thấy được")
	e.health.hit(20, 1, 1, false); ok(e.health.hp == 97, "đòn thường còn 15%% (20 -> %d)" % (100 - e.health.hp))
	e.health.hit(2000, 1, 1, false); e.health.reaction_hit(2000); e.health._lose(500, false, "burn"); ok(not e.health.dead and e.health.hp == 1, "chưa kịp húc thì đòn thường, xác nổ, cháy đều không hạ được")
	e.health.hit(1, 1, 1, false, "", "skill"); ok(e.health.dead, "kỹ năng người chơi chạm tay vẫn hạ được")
	await _don(); e = _con("wild_boar", O + Vector3(0, 0, -4.5), 1); var wall := _vach(O + Vector3(0, 0, 1.5), Vector3(4, 2, 0.6)); var got := []; e.crashed.connect(func(c: Object, _q: Vector3) -> void: got.append(c))
	p.combat.set_physics_process(false); ok(await _cho(func() -> bool: return e.state == Enemy.St.WINDUP, 4.0), "lợn giáp đá gồng")
	var t0 := 0; var yaw := e._yaw; var at := e.global_position; e.knock(p.global_position, 1.0); p.global_position += Vector3(1.6, 0, 0)  # né ngang
	while e.state == Enemy.St.WINDUP and t0 < 200: t0 += 1; await get_tree().physics_frame
	ok(t0 >= 52 and t0 <= 58 and is_equal_approx(e._yaw, yaw) and e.global_position.distance_to(at) < 0.05, "gồng đủ 0,9 giây (%d nhịp), không xoay theo, không bị đòn thường đẩy lệch" % t0)
	ok(await _cho(func() -> bool: return e.staggered(), 2.0), "né xong nó đâm vào đá thì choáng")
	ok(got == [wall] and e.rock == 0 and e._plates.is_empty() and e.health.plate == 1.0 and not e.health.hold, "mẻ lớp giáp cuối, báo crashed đúng vật")
	var h := e.health.hp; e.health.hit(20, 1, 1, false); ok(h - e.health.hp == 30, "đang choáng ăn đòn gấp rưỡi (%d)" % (h - e.health.hp))
	var z := e.global_position; await sec(1.7); ok(e.staggered() and e.global_position.distance_to(z) < 0.3 and e.state != Enemy.St.WINDUP, "choáng gần 2 giây thì đứng yên"); await sec(0.5); ok(not e.staggered() and e.health.stun_k == 1.0, "hết 2 giây thì tỉnh")
	wall.queue_free(); await _don(); e = _con("wild_boar", O + Vector3(0, 0, -4.5), 2); wall = _vach(O + Vector3(0, 0, 1.5), Vector3(4, 2, 0.6)); p.combat.set_physics_process(false); await _cho(func() -> bool: return e.state == Enemy.St.WINDUP, 4.0); p.global_position += Vector3(1.6, 0, 0); await _cho(func() -> bool: return e.staggered(), 3.0)
	ok(e.rock == 1 and e.health.plate < 1.0, "hai lớp: đâm một lần còn một lớp")
	wall.queue_free(); await _don(); e = _con("wild_boar", O + Vector3(0, 0, -4.5)); wall = _vach(O + Vector3(0, 0, 1.5), Vector3(4, 2, 0.6)); p.combat.set_physics_process(false); await _cho(func() -> bool: return e.state == Enemy.St.WINDUP, 4.0); ok(e._t <= 0.5, "con không giáp vẫn gồng như cũ"); p.global_position += Vector3(1.6, 0, 0)
	ok(await _cho(func() -> bool: return e.staggered(), 3.0), "con húc thường đâm đá cũng choáng"); wall.queue_free(); p.combat.set_physics_process(true)

func _hut() -> void:  # húc hụt giữa bãi, đâm đồng loại
	await _don(); p.combat.set_physics_process(false); var e := _con("wild_boar", O + Vector3(0, 0, -4.5), 1); var other := _bia("stone_rhino", O + Vector3(0, 0, 1.5))
	await _cho(func() -> bool: return e.state == Enemy.St.ATTACK, 5.0); p.global_position += Vector3(3, 0, 0); await _cho(func() -> bool: return e.state == Enemy.St.RECOVER, 3.0)
	ok(e.rock == 1 and not e.staggered() and not e.health.hold and other.rock == 0, "húc hụt, đâm đồng loại: không mẻ giáp, không choáng"); e.health.hit(5000, 1, 1, false); ok(e.health.dead, "đã húc một lần rồi thì đòn thường hạ được"); p.combat.set_physics_process(true)

func _choang() -> void:
	await _don(); p.combat.set_physics_process(false); var e := _con("rock_lizard", O + Vector3(0, 0, -1.3))
	ok(await _cho(func() -> bool: return e.state == Enemy.St.WINDUP, 3.0), "thằn lằn gồng"); var tg := e._tg; var hp := p.health.hp
	e.stagger(1.0); ok(e.staggered() and e.state == Enemy.St.CHASE and not tg.active, "choáng huỷ đòn đang gồng, tắt vùng đỏ"); await sec(0.9); ok(p.health.hp == hp and e.state == Enemy.St.CHASE, "đang choáng không ra đòn")
	e._stagger = 0.0; e.health.stun_k = 1.0; e.health.status.apply("freeze"); e.stagger(2.0); ok(not e.staggered() and e.health.status.has("freeze"), "đang đóng băng thì không chồng choáng")
	await _don(); e = _bia("stone_rhino", O + Vector3(0, 0, -3)); e.stagger(2.0); e.set_physics_process(true); e.health.status.apply("freeze"); await sec(0.05); ok(not e.staggered(), "đóng băng đè lên thì choáng thôi")
	p.combat.set_physics_process(true)

# --- thẻ nét ---
func _the_danh() -> void:  # da_chay, pha_don
	await _don(); _cam("sling"); _the(["da_chay"]); var e := _bia("stone_rhino", O + Vector3(0, 0, -4)); p.combat.set_physics_process(false); p.move_input = Vector2.ZERO
	Stance.step(true, 1.0); ok(is_equal_approx(Stance.k(), 0.5) and not Stance.take("sling", true).has("mult"), "Đà chạy chung vạch với Ná: chạy 1 giây mới nửa vạch")
	Stance.step(true, 1.05); ok(Stance.k() == 1.0 and Stance.rate("sling", true) == 1.25, "chạy 2 giây: vạch đầy, vẫn bắn nhanh"); Stance.step(false, 0.3); var o := Stance.take("sling", false)
	ok(o.mult == 2.0 and o.has("dash") and Stance.k() == 0.0 and Stance.take("sling", false).is_empty(), "phát kế to gấp đôi, đúng một phát, rồi tích lại")
	p.combat.set_physics_process(true); var l := await _chay_vong(e, 6.0); var thuong: int = l.min() if l.size() else 0; var to := l.filter(func(x: int) -> bool: return x >= thuong * 2 - 1).size()
	ok(thuong > 0 and to >= 2 and to <= 3, "trong trận: 6 giây chạy ra %d phát to" % to)
	await _don(); _cam("spear"); Stance.step(true, 2.1); Stance.step(false, 0.7); o = Stance.take("spear", false); ok(o.mult == 2.0 and o.heavy and o.has("dash"), "Lao đủ cả hai thưởng cũng chỉ gấp đôi, không gấp bốn")
	await _don(); _cam("sling"); _the([]); Stance.step(true, 3.0); ok(Stance.take("sling", true).is_empty(), "không mang thẻ thì không có phát to")
	await _don(); _cam("spear"); _the(["pha_don"]); p.combat.set_physics_process(false); e = _con("rock_lizard", O + Vector3(0, 0, -1.3)); await _cho(func() -> bool: return e.state == Enemy.St.WINDUP, 3.0); e.health.max_hp = 999; e.health.hp = 999
	var q: Projectile = w._proj[0]; q.weapon = "spear"; q.boost = 1.0; q._pin = 0.0; q._hit.clear(); q._strike(e, Data.weapon("spear"), 1.0, false); ok(e.staggered() and not e._tg.active, "Phá đòn: đòn nổ trúng lúc gồng thì huỷ đòn")
	_the([]); e._stagger = 0.0; e._go(Enemy.St.WINDUP, 0.5); q._hit.clear(); q._strike(e, Data.weapon("spear"), 1.0, false); ok(not e.staggered(), "không mang thẻ thì không huỷ")
	_the(["pha_don"]); _cam("sling"); e._go(Enemy.St.WINDUP, 0.5); q.weapon = "sling"; q._hit.clear(); q._strike(e, Data.weapon("sling"), 1.0, false); ok(not e.staggered(), "đòn không nổ thì không huỷ"); p.combat.set_physics_process(true)

func _the_dung() -> void:  # dung_vung
	await _don(); _cam("sling"); _the(["dung_vung"]); await sec(0.6); ok(not p.health.ward, "đứng chưa đủ 1 giây: chưa đỡ"); await sec(0.5)
	ok(p.health.ward, "đứng yên 1 giây: có lớp đỡ"); var hp := p.health.hp; p.health.hit(10, 1, 1, false); ok(p.health.hp == hp and not p.health.ward, "đỡ đúng một đòn")
	await sec(2.0); ok(not p.health.ward, "hồi 8 giây, chưa có lại ngay"); await sec(6.5); ok(p.health.ward, "hết hồi thì có lại")
	p.move_input = Vector2(1, 0); await sec(0.2); ok(not p.health.ward, "chạy là mất lớp đỡ"); p.move_input = Vector2.ZERO
	await sec(1.2); p.combat.cancel(); ok(not p.health.ward, "dừng trận thì không mang lớp đỡ theo")

func _the_chet() -> void:  # no_xac, choang_lan
	await _don(); p.combat.set_physics_process(false); _the(["no_xac"]); var es: Array[Enemy] = []
	for i in 4: es.append(_bia("baby_lizard", O + Vector3(i * 2.0 - 3.0, 0, -5), 1))
	es[3].health.max_hp = 40; es[3].health.hp = 1; es[0].health.max_hp = 40; es[1].health.max_hp = 40; es[2].health.max_hp = 40; es[0].health.hit(10, 1, 1, false)
	ok(es[0].health.dead and es[1].health.dead and es[2].health.dead and not es[3].health.dead, "Nổ xác: nổ lan thêm đúng một tầng rồi dừng")
	await _don(); p.combat.set_physics_process(false); var a := _bia("baby_lizard", O + Vector3(0, 0, -5), 40); var b := _bia("baby_lizard", O + Vector3(1.5, 0, -5), 100); var c := _bia("baby_lizard", O + Vector3(5.0, 0, -5), 100); a.health.hit(100, 1, 1, false)
	ok(b.health.hp == 86 and c.health.hp == 100 and int(b.get_meta("blast", 0)) == 0, "xác nổ đau 35%% máu con chết, chỉ quanh nó (%d, %d)" % [b.health.hp, c.health.hp])
	await _don(); p.combat.set_physics_process(false); _the(["choang_lan"]); a = _bia("baby_lizard", O + Vector3(0, 0, -5), 40); b = _bia("baby_lizard", O + Vector3(2.0, 0, -5)); c = _bia("baby_lizard", O + Vector3(7.0, 0, -5))
	a.stagger(1.0); a.health.hit(100, 1, 1, false); ok(b.staggered() and not c.staggered(), "Choáng lan: con choáng gục thì con bên choáng")
	await _don(); p.combat.set_physics_process(false); a = _bia("baby_lizard", O + Vector3(0, 0, -5), 40); b = _bia("baby_lizard", O + Vector3(2.0, 0, -5)); a.knock(O, 0.5); a.health.hit(100, 1, 1, false); ok(not b.staggered(), "gục lúc chỉ giật lùi thường thì không lan")
	await _don(); p.combat.set_physics_process(false); a = _bia("baby_lizard", O + Vector3(0, 0, -5), 40); b = _bia("baby_lizard", O + Vector3(2.0, 0, -5)); a._stun = 0.7; a.health.hit(100, 1, 1, false); ok(b.staggered(), "con bị Ná làm choáng gục cũng lan")
	p.combat.set_physics_process(true)

func _the_ne() -> void:  # ne_sat
	_cam("sling"); _the(["ne_sat"]); var dummy := Node.new(); add_child(dummy)
	for ca: Array in [[0.75, true, "thoát ra trong 0,35 giây cuối thì hồi nhanh 3 giây"], [0.2, false, "rời sớm thì không tính"], [-1.0, false, "đứng trong tới lúc nổ thì không tính"]]:
		await _don(); p.skill_left = 10.0; var t := w.telegraph(dummy); t.circle(O, 1.0, 1.0); var t0 := 0.0; var moved := false
		while t.active:
			if not moved and ca[0] >= 0.0 and t._t >= ca[0]: moved = true; p.global_position = O + Vector3(3, 0, 0)
			await get_tree().physics_frame; t0 += 1.0 / 60.0
		await sec(0.1); var lost := 10.0 - p.skill_left - t0 - 0.1
		ok(absf(lost - (3.0 if ca[1] else 0.0)) < 0.2, "Né sát: %s (bớt %.2f)" % [ca[2], lost])
	dummy.queue_free()

func _the_nhat() -> void:  # vet_do
	_cam("sling")
	for on: bool in [true, false]:
		await _don(); _the(["vet_do"] if on else []); p.skill_left = 10.0
		for i in 3: w.drop("wood", 1, p.global_position + Vector3(0.6, 0, 0)); await sec(0.3)
		await sec(2.0); var lost := 10.0 - p.skill_left - 2.9
		ok(absf(lost - (1.05 if on else 0.0)) < 0.15, "Vét đồ %s: ba món bớt %.2f giây" % ["bật" if on else "tắt", lost])

# --- kỹ năng biết chờ ---
func _tung(es: Array, hp_low: bool = false) -> float:  # đặt bia rồi xem sau bao lâu thì tự tung; -1 = không
	await _don()
	for q: Array in es: var e := _bia(q[0], O + q[1]); if q.size() > 2: e.give_rock(q[2])
	if hp_low: p.health.hp = roundi(p.health.max_hp * 0.3)
	p.combat.set_physics_process(false); p.skill_left = 0.0; p.combat._sk_t = 0.0; var t := -1.0
	for i in 90:
		p.combat._auto_skill(1.0 / 60.0)
		if p.skill_left > 0.0: t = i / 60.0; break
	p.combat.set_physics_process(true); return t

func _ky_nang() -> void:
	_cam("sling"); _the([])
	var t := await _tung([["wild_boar", Vector3(1, 0, -4)], ["wild_boar", Vector3(2.5, 0, -4)]]); ok(t > 0.55 and t < 0.75, "hai con sát nhau: chờ 0,6 giây rồi tung (%.2f)" % t)
	ok(await _tung([["wild_boar", Vector3(-3, 0, -4)], ["wild_boar", Vector3(3, 0, -4)]]) < 0.0, "hai con xa nhau: để dành")
	ok(await _tung([["wild_boar", Vector3(-4, 0, -3)], ["wild_boar", Vector3(0, 0, -5)], ["wild_boar", Vector3(4, 0, -3)]]) > 0.0, "ba con trong tầm: tung")
	ok(await _tung([["wild_boar", Vector3(1, 0, -4)]]) < 0.0, "một con thường: không tung")
	ok(await _tung([["wild_boar", Vector3(1, 0, -4)]], true) > 0.0, "máu dưới 40%: tung")
	ok(await _tung([["wild_boar", Vector3(1, 0, -4), 1]], true) < 0.0, "con giáp đá đứng một mình: không bao giờ tự tung")
	ok(await _tung([["boar_alpha", Vector3(1, 0, -4)]]) > 0.0, "đầu đàn hết giáp: tung")
	ok(await _tung([["boar_alpha", Vector3(1, 0, -4), 1]]) < 0.0, "đầu đàn còn giáp đá: chưa tung")

func _hinh() -> void:
	await _don(); p.combat.set_physics_process(false); var e := _con("rock_lizard", O + Vector3(0, 0, -5)); e.health.hit(1, 1, 1, false); await get_tree().physics_frame; await get_tree().physics_frame
	var f: float = e._mats[0].get_shader_parameter("flash"); for k in 5: await get_tree().physics_frame
	ok(f > 0.0 and float(e._mats[0].get_shader_parameter("flash")) == 0.0, "chớp trúng đòn tắt trong 7 nhịp, bản cũ mất 9 (%.2f)" % f); p.combat.set_physics_process(true)

# --- cân bằng ---
func _50() -> void:
	_cam("sling"); _the([]); var dat := 0; var chet := 0
	for s in 50:
		await _don(); seed(100 + s); p.skill_left = 0.0; var a := randf_range(-0.6, 0.6); var e := _con("wild_boar", O + Vector3(sin(a), 0, -cos(a)) * 8.0, 1); var got := [false, false]; e._t = randf()
		for i in 900:
			await get_tree().physics_frame
			if e.health.dead: chet += 0 if got[1] else 1; break
			if e.state == Enemy.St.WINDUP: got[0] = true
			if e.state == Enemy.St.ATTACK: got[1] = true
			if e.state == Enemy.St.RECOVER: break
		dat += 1 if got[0] and got[1] else 0
	ok(dat == 50 and chet == 0, "hero đứng yên bắn Ná, lợn giáp đá từ 8 m: %d/50 kịp gồng và húc, %d con gục trước" % [dat, chet])

func _do() -> void:
	await _moi(); await _xuong()  # sân sạch, hero cấp 1, người đi săn Rốc như ngày 1 (hợp Ná +15%)
	var pats := [["đứng yên", "dung"], ["chạy suốt", "chay"], ["đứng 2 né 1", [2.0, 1.0]], ["đứng 0,5 né 0,5", [0.5, 0.5]]]; var tbl := {}
	for cum: int in [1, 4]:
		print("  ĐO sát thương/giây, %d con | Ná | Lao | tỉ lệ lớn/nhỏ" % cum)
		for q: Array in pats:
			var a := await _dps("sling", q[1], cum); var b := await _dps("spear", q[1], cum); tbl["%d %s" % [cum, q[0]]] = [a, b]
			print("  ĐO %-18s | %5.1f | %5.1f | %.2f %s" % [q[0], a, b, maxf(a, b) / maxf(1.0, minf(a, b)), "Ná" if a > b else "Lao"])
	var na: float = maxf(tbl["1 đứng yên"][0], tbl["1 chạy suốt"][0]); var lao: float = maxf(tbl["1 đứng yên"][1], tbl["1 chạy suốt"][1])
	ok(maxf(na, lao) / minf(na, lao) <= 1.6, "một mục tiêu, mỗi món chơi đúng thế: chênh không quá 1,6 lần (Ná %.1f, Lao %.1f)" % [na, lao])
	var k := "1 đứng 2 né 1"
	ok(maxf(tbl[k][0], tbl[k][1]) / minf(tbl[k][0], tbl[k][1]) <= 1.6, "vừa đánh vừa né (đứng 2, chạy 1): chênh không quá 1,6 lần")
	# đứng 0,5 né 0,5: Lao không bao giờ tích đủ nên Ná hơn chừng 1,66 lần (một con). Chỉ in ra, không chốt là đạt.
	ok(tbl["1 đứng yên"][1] > tbl["1 đứng yên"][0] and tbl["1 chạy suốt"][0] > tbl["1 chạy suốt"][1], "không món nào luôn hơn: đứng thì Lao, chạy thì Ná")

# --- ảnh ---
func _anh(dir: String) -> void:
	await _moi(); await _xuong(); DirAccess.make_dir_recursive_absolute(dir); _cam("sling"); await _don(); p.combat.set_physics_process(false)
	var a := _bia("wild_boar", O + Vector3(-2.0, 0, -2.5)); a.give_rock(1); a._yaw = 0.3; a._model.rotation.y = 0.3
	var b := _bia("wild_boar", O + Vector3(1.8, 0, -2.5)); b._model.rotation.y = 0.3
	var c := _bia("wild_boar", O + Vector3(0.0, 0, -5.5)); c.give_rock(1); c._model.rotation.y = 1.6
	var d := _bia("boar_alpha", O + Vector3(0.3, 0, 2.2)); d.give_rock(1); d._model.rotation.y = -0.9
	await sec(1.5); await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dir + "/giap_da.png")

## Quái khựng giữa lúc gồng: vùng báo phải còn sáng tới đúng lúc đòn ra.
func _khung() -> void:
	for kind: String in ["rock_lizard", "wild_boar", "wild_monkey"]:
		for muc: float in [0.15, 0.95]:  # khựng đầu lúc gồng, và khựng sát lúc ra đòn
			await _don(); var e := _con(kind, O + Vector3(0, 0, -1.2 if kind == "rock_lizard" else -4.0)); p.combat.set_physics_process(false)
			if not await _cho(func() -> bool: return e.state == Enemy.St.WINDUP, 8.0): ok(false, "%s không gồng" % kind); continue
			var w := e._t; await _cho(func() -> bool: return e._t <= w * (1.0 - muc), 3.0); e._stun = 1.2; var tat := 0.0; var lau := 0.0
			while e.state == Enemy.St.WINDUP and lau < 4.0:
				await get_tree().physics_frame; lau += 1.0 / 60.0
				var sang: bool = tw._tele.any(func(t: Telegraph) -> bool: return t.active and t.owner_id == e.get_instance_id()); tat = 0.0 if sang else tat + 1.0 / 60.0
			ok(lau > 1.0 and tat <= 0.1, "%s khựng ở %d%% lúc gồng: vùng báo còn tới khi ra đòn (tắt trước %.2f s)" % [kind, muc * 100, tat])
	await _don(); var l := _con("wild_boar", O + Vector3(0, 0, -6.0)); p.combat.set_physics_process(false)
	ok(await _cho(func() -> bool: return l.state == Enemy.St.ATTACK, 8.0), "lợn lao tới"); await sec(0.06); l._stun = 0.8; await sec(0.3)
	ok(l.state != Enemy.St.ATTACK or tw._tele.any(func(t: Telegraph) -> bool: return t.active and t.owner_id == l.get_instance_id()), "khựng giữa lúc húc: dải báo hiện lại cho quãng còn lại")
	await sec(1.5); ok(not tw._tele.any(func(t: Telegraph) -> bool: return t.active and t.owner_id == l.get_instance_id() and l.state not in [Enemy.St.WINDUP, Enemy.St.ATTACK]), "hết đòn thì vùng báo tắt")

## Vật ném gặp vách thì dừng ở mặt vách, kể cả lúc ném vu vơ không có quái.
func _vach_dan() -> void:
	await _don(); var wall := _vach(O + Vector3(0, 0, -2.5), Vector3(6, 2, 0.6)); await sec(0.1)
	for id: String in ["spear", "rang", "blow"]:
		tw.throw_ahead(id, O + Vector3.UP, O + Vector3(0, 0, -5)); var q: Projectile = tw._proj.filter(func(x: Projectile) -> bool: return x.active and not x.from_enemy and not x.ally)[0]
		var xa := 0.0; var id0 := q.id
		while q.active and q.id == id0: xa = minf(xa, q.global_position.z - O.z); await get_tree().physics_frame
		ok(xa > -2.5 and xa < -1.5, "%s ném vào vách: dừng ở mặt vách (%.2f m, vách ở -2,2)" % [id, xa]); await sec(1.2)
	wall.queue_free(); await sec(0.1)
	tw.throw_ahead("spear", O + Vector3.UP, O + Vector3(0, 0, -5)); var q2: Projectile = tw._proj.filter(func(x: Projectile) -> bool: return x.active and not x.from_enemy and not x.ally)[0]; ok(absf(q2._b.z - O.z + 5.0) < 0.1, "hết vách thì bay đủ tầm")
