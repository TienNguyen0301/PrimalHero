extends "res://tests/b4x_level.gd"
## Ngày 4 tới 7: chuỗi việc, đường không kẹt, hai nhánh ngang nhau, cọc, con non, máy bắn đá, trùm bỏ đi, và tải lại giữa chừng.
## Test chỉ giữ đúng luật; không nói gì về việc có vui hay không.
const NHOM := {"4": ["_lich", "_ngay4", "_hut4"], "5": ["_ngay5", "_kip5", "_rong5"], "6": ["_ngay6", "_nhanh6"], "7": ["_ngay7", "_trum", "_moi", "_non", "_thua", "_het7"]}
const DU := {"bench": 1, "tower": 1, "fence": 1}

func _ready() -> void:  # tham số 4 | 5 | 6 | 7, mỗi phần chạy độc lập
	var p_ := (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]; bat_dau("b4x_bay" + p_)
	for k: String in ([p_] if p_ != "" else NHOM.keys()):
		for f: String in NHOM[k]: await call(f)
	het("B4X_BAY " + p_)
func _ve() -> void: tw.board(); await sec(1.0); await canh(2.5)  # về làng có thể bật bảng chọn thẻ: chọn xong mới làm tiếp
func _dem() -> void:
	tw.begin_night(); await sec(0.3); tw.night_t = 0.0
func _dung(q: Vector3, s: float) -> void:  # đứng yên một chỗ
	for i in int(s / 0.1): p.global_position = q * Vector3(1, 0, 1); await sec(0.1)

func _lich() -> void:
	pre = {"cal": 2}; await fresh(6, DU); ok(B4x.stop() == 7, "bản thử dừng sau ngày 7")
	ok(Tribe.on("villager") and Tribe.on("mount"), "ngày 6: tính năng mở từ ngày 4 không đóng lại")
	for d in [4, 5, 6, 7]:
		var q := Story.day(d); ok(not q.is_empty() and q.has("dawn") and not (q.deeds as Array).is_empty(), "ngày %d có chuyện riêng" % d)
		for s: Dictionary in q.steps:
			ok(String(s.get("word", "x")).split(" ").size() <= 3, "ngày %d ô việc %s không quá ba từ" % [d, s.id])
		for s: String in q.deeds: ok(NightScreen.DEEDS.has(s), "việc %s có hình" % s)

func _ngay4() -> void:
	await ngay(4, DU); ok(buoc() == "keu" and is_instance_valid(tw._cage) and is_instance_valid(tw.bup), "ngày 4: có lồng, có Bụp")
	await dat(v(tw.story.now().at)); await sec(0.2); ok(buoc() == "te_giac" and tw.goal_now().word == "Nhử tê giác", "nghe xong thì tới tê giác")
	var e: Enemy = foes()[0]; ok(e.rock == 2, "nó có hai lớp giáp"); var hp := e.health.hp; e.set_physics_process(false)
	var a := tw.story.aim(); ok(a.has("p") and not a.has("e"), "còn giáp: mũi tên chỉ chỗ nấp sau đá, không chỉ con thú")
	for i in 2:
		var o: Dictionary = tw.terrain.blocks.filter(func(q: Dictionary) -> bool: return String(q.id).begins_with("moc"))[0]; e._crash(o.body, o.solid[0]); await sec(0.25)
	ok(e.rock == 0 and tw.goal_now().word == "Hạ nó!", "hai cú trúng đá: hết giáp, ô việc đổi"); ok(tw.story.aim().has("e") and e.health.hp <= hp, "hết giáp: mũi tên chỉ con thú")
	e.health.hit(99999, 1.0, 1.0, false); await sec(0.4); ok(buoc() == "long" and Story.flag("giap_vo"), "hạ xong thì mở lồng")
	await _dung(v(tw.story.now().at) + Vector3(0, 0, 1.8), 1.3); ok(Story.flag("cuu_bup") and not is_instance_valid(tw._cage) and is_instance_valid(tw.bup) and tw.story.done(), "đứng cạnh một nhịp là mở, không bấm gì"); ok(not m.open, "không mở hộp thoại")
	await _ve(); ok(Tribe.d().flags.get("bup", false) and Tribe.worker("tower") == "bup", "về làng: Bụp lên chòi luôn")

func _hut4() -> void:
	await ngay(4, DU); await dat(v(tw.story.now().at)); await sec(0.2); var e: Enemy = foes()[0]; tw.story.misses = 3; e.state = Enemy.St.RECOVER; await sec(3.2)
	ok(e.rock == 0 and not is_instance_valid(tw._cage) and Story.flag("cuu_bup"), "hụt ba lần: nó tự đâm đổ lồng, giáp rơi sạch")
	e.health.hold = false; e.health.hit(99999, 1.0, 1.0, false); await sec(0.5); ok(tw.story.done(), "lồng đã mở thì không bắt mở lại")

func _ngay5() -> void:
	await ngay(5, DU); await dat(v(tw.story.now().at)); await sec(0.3); ok(buoc() == "ruot", "vào hẻm là bị rượt"); await sec(2.2)
	var k: Node3D = tw.story.acts.run.k; ok(k.visible and k.position.z > p.global_position.z, "nó ở phía sau")
	var h: Dictionary = tw.story.acts._halls[0]; tw.story.acts.run.stun = 9.0; await _dung(h.p, 2.8); ok(Story.flag("da_tang") and tw.story.acts.load_ != null, "đứng cạnh đá tảng là ôm được")
	await dat(Vector3(0, 0, -20)); await sec(4.4); ok(Story.flag("thoat_hem") and tw.story.done(), "qua cửa hẻm là thoát"); ok(tw.story.look == Vector3.INF, "máy quay trả về hero")
	await _ve(); ok(tw.home != null and tw.home.rig != null and tw.home_goal().word == "Lắp máy", "về làng: việc là lắp máy"); ok(StoryHome.want_rig(), "chưa lắp thì trời chưa tự tối")
	await _dung(tw.home.rig.global_position + Vector3(-1.5, 0, 0.8), 1.2); await sec(1.6); ok(Progress.s.tworn.back == "back_catapult" and tw.arms.weapon != null and Story.flag("may_ban"), "đứng cạnh là lắp xong, không tốn Vỏ Sò")
	var gm: Dictionary = tw.home_goal(); ok(gm.get("word", "") == "Đêm tới!", "lắp xong: mũi tên chỉ chỗ đứng đợi đêm (%s)" % gm.get("word", ""))
	await dat(tw.BACK); await sec(0.3); await dat(tw.gate_mark("S")); await sec(1.0); ok(tw.at == "back" and tw.gate_mark("S").distance_to(tw.exit_pos()) > 2.6, "đứng đúng chỗ mũi tên chỉ thì vẫn ở trong làng, không lỡ chân xuống đất")
	await _dem(); ok(float(tw.arms._t.back) < 5.0, "có đá: đêm nay máy bắn")

func _kip5() -> void:
	await ngay(5, DU); p.health.immune = false; await dat(v(tw.story.now().at)); await sec(2.3); var z := p.global_position.z; var hp := p.health.hp; tw.story.acts.run.z = z + 2.5; await sec(0.8)
	ok(p.health.hp < hp and p.health.hp > 0 and p.global_position.z < z - 2.0, "bị đuổi kịp: hất lên trước, mất ít máu"); p.health.hp = 1; tw.story.acts.run.stun = 0.0; tw.story.acts.run.z = p.global_position.z + 2.2; await sec(0.6); ok(not p.health.dead, "còn 1 máu vẫn không chết ở đây")

func _rong5() -> void:
	await ngay(5, DU); await dat(v(tw.story.now().at)); await sec(2.3); await dat(Vector3(0, 0, -20)); await sec(4.4); await _ve(); ok(tw.home_goal().word == "Lắp máy", "không ôm đá vẫn lắp được máy")
	await _dung(tw.home.rig.global_position + Vector3(-1.5, 0, 0.8), 1.2); await sec(1.6); await _dem(); ok(Progress.s.tworn.back == "back_catapult" and is_inf(float(tw.arms._t.back)), "không đá: đêm ấy máy im")

func _cua(chon: String) -> void:
	await ngay(6, DU); await dat(v(tw.story.now().at)); await sec(0.3); var at := tw.story.acts._gems; ok(buoc() == "dap" and at.size() == 3, "tới cửa: ba cụm đá")
	ok(m.hud.goal._count() == "0/3", "ô việc đếm 0/3")
	for i: int in [2, 0, 1]: at[i].n["left"] = 0  # tuỳ thứ tự
	await sec(4.0); ok(Story.flag("mo_cua") and tw.terrain.find("cua").is_empty(), "đập đủ ba thì cửa mở"); await dat(v(tw.story.now().at)); await sec(0.3); ok(buoc() == "chon" and tw.story.aim().is_empty(), "lúc chọn không mũi tên nào đẩy về một phía")
	var s: Dictionary = tw.story.now(); await _dung(v(s.a if chon == "con" else s.b) + Vector3(0, 0, 1.3), 1.2); await sec(1.8); ok(tw.story.done() and Story.flag("con_non" if chon == "con" else "tru_da") and not Story.flag("tru_da" if chon == "con" else "con_non"), "chọn %s: đúng một thứ" % chon)

func _ngay6() -> void:
	await _cua("tru"); await _ve(); ok(tw.home.posts.size() == 2 and tw.home.cub == null, "vác trụ: hai cọc"); await _dem()
	var e := NightEnemy.new(); e.setup("wild_boar", tw, Vector3.ZERO); e.setup_gate("S", Vector3(0, 0, 8.5), Vector3.BACK); tw.back.add_child(e); tw.enemies.append(e); e.crashed.connect(tw._on_post.bind(e)); await sec(0.1); e._climb = 0.0; e.collision_layer = 4; e.hidden_now = false
	ok(tw.home_goal().word == "Nhử vào cọc", "có lợn: việc là nhử vào cọc"); var q: Dictionary = tw.home.posts[0]; e._crash(q.body, q.p); await sec(0.1); ok(e.staggered() and int(q.hp) == 2, "lợn đâm cọc: choáng, cọc không mòn")

func _nhanh6() -> void:
	await _cua("con"); ok(is_instance_valid(tw.story.acts.cub), "con non chạy theo"); await _ve(); ok(tw.home.posts.size() == 1 and tw.home.cub != null, "đón con non: một cọc và con non trên lưng")
	ok(StoryHome.POST_HP == StoryHome.CALLS, "hai nhánh cho số lần khựng bằng nhau")

func _ngay7() -> void:
	await ngay(7, DU, {"tru_da": true})
	for i in 2: await dat(v(tw.story.now().at)); await sec(0.3); ok(foes().size() >= 4, "vòng %d có tốp canh" % (i + 1)); await diet(); await sec(0.3)
	ok(buoc() == "da" and tw.story.acts.nest.l.size() == 3, "trong ổ: ba con non quanh viên đá"); await _dung(v(tw.story.now().at) + Vector3(0, 0, 2.2), 1.7); ok(tw.carry_heart and Story.flag("lay_da"), "đứng cạnh là nhấc đá"); await sec(5.0); ok(tw.story.done(), "cảnh ổ tối đi xong thì về")
	await _ve(); ok(Tribe.boss_due(), "về làng: đêm trùm")

func _len_trum(fl: Dictionary) -> NightBoss:
	pre = {"cal": 2, "story": {"flags": fl}, "traits": {"own": [], "on": []}, "flags": {"heart": true, "bup": true}}; await fresh(7, DU); p.health.immune = true; await _dem(); await sec(5.2); return tw.boss as NightBoss

func _trum() -> void:
	var b := await _len_trum({"tru_da": true}); ok(b != null and not b.hidden_now and tw.home.posts.size() == 2, "trùm lên lưng, hai cọc đứng sẵn"); var hit := 0
	for i in 4:
		if tw.home.posts.is_empty(): break
		var q: Dictionary = tw.home.posts[0]; b._stagger = 0.0; b.chain.clear(); b.chain.append("charge"); b.global_position = q.p + Vector3(0, 0, -4.0) if q.p.z > TurtleWorld.BACK.z else q.p + Vector3(0, 0, 4.0); b._start("charge", p, q.p - b.global_position); await sec(2.3)
		if b.staggered(): hit += 1
	ok(hit == 4 and tw.home.posts.is_empty(), "hai cọc: đúng bốn lần choáng rồi đổ (%d)" % hit)

func _moi() -> void:  # nhử thật: chỉ đứng sau cọc như mũi tên chỉ, không đụng vào trùm
	var b := await _len_trum({"tru_da": true}); var g := tw.home_goal(); var k := 0; var was := false
	ok(g.word == "Nhử vào cọc", "đêm trùm: việc là nhử vào cọc")
	for i in 240:
		g = tw.home_goal()
		if g.has("p") and g.word == "Nhử vào cọc": p.global_position = p.global_position.move_toward(g.p, 0.55)
		await sec(0.1)
		if b.staggered() and not was: k += 1
		was = b.staggered()
	ok(k >= 2, "đứng sau cọc là nó húc vào: %d lần trong 24 giây" % k)
func _non() -> void:
	var b := await _len_trum({"con_non": true}); ok(tw.home.posts.size() == 1 and tw.home.cub_ready(), "con non sẵn sàng gọi"); var k := 0
	for i in 3:
		tw.home._cd = 0.0; b._stagger = 0.0; await _dung(tw.home.cub.global_position + Vector3(0, 0, 1.0), 1.1)
		if b.staggered(): k += 1
	ok(k == 2, "con non gọi đúng hai lần một đêm (%d)" % k)

func _thua() -> void:
	var b := await _len_trum({"tru_da": true}); ok(b != null, "trùm có mặt"); tw.home.hit_post(tw.home.posts[0], true); tw.home.hit_post(tw.home.posts[0], true); ok(tw.home.posts.size() == 1, "mất một cọc"); tw.end_night(false); await sec(0.3); tw.retry_boss(); await sec(0.3); ok(tw.home.posts.size() == 2 and Story.flag("tru_da"), "thua rồi đánh lại: cọc và lựa chọn còn nguyên")

func _het7() -> void:
	var b := await _len_trum({"con_non": true}); b.health.hold = false; b.health.hit(999999, 1.0, 1.0, false); await sec(4.5); ok(Tribe.beaten(1) and tw.get_node_or_null("dawn") is StoryHeart, "thắng: vào cảnh ủ đá, không thoại"); ok(not m.open is TurtleTalk, "không hộp thoại")
	await sec(StoryHeart.FULL + 1.0); ok(m.open is StoryEnd, "xem xong là hết chương 1"); var e: StoryEnd = m.open
	if e: e.close(); e.on_more.call(); await sec(1.5); ok(Beast.pending() != "" or m.open != null, "xem tiếp: gặp cự thú mới")
