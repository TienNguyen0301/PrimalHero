extends "res://tests/test_b43_save.gd"
## Gate B (B4.3.2.3-B), QA viết theo hợp đồng và Master Design P4, không theo cách cài đặt. Chơi THẬT: xuống đất, lái hero bằng move_input theo guide.path, hạ quái qua đường chết bình thường, tự đi về đuôi, sang đêm, sang sáng.
## Tham số: khung (tự thử đồ nghề, không cần gameplay dấu chân) | ca6 [thư mục ghi bản lưu cho ca 9] | moc | cong | hong | duong <cự thú> | thu <cự thú>. Công tắc dấu chân chỉ bật trong bộ nhớ.
const TRAIL := ["goat", "leafbird", "lizard", "hyena", "skullbird", "axolotl", "antelope", "zebra", "phoenix", "ankylo", "jaguar", "peacock", "deer", "tricera"]  # thứ tự bậc trong mounts.json
const NGAY_DAU := [0, 1, 6, 14, 26, 41]
var xong_n: int = 0  # số lần tín hiệu done phát
var ganh: Dictionary = {}  # quan sát cuối cùng lúc còn dưới đất: gỗ, đá, Lõi, bao
var bat_tu: bool = true
var that: bool = false  # chơi thật hoàn toàn: không miễn sát thương, không bớt máu quái, không tắt bầy kéo tới
var do_: Dictionary = {}  # số giây (đồng hồ game) của lượt cứu vừa rồi
var mau_thap: int = 999999

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var ar := OS.get_cmdline_user_args(); if ar.is_empty(): ar = PackedStringArray(["ca6"])
	if ar.size() < 2: ar.append("")
	SV = "user://gateb/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://gateb"); Progress.store = SaveStore.new(SV); _don()
	Data.poi.on.trail = true; var t0 := Time.get_ticks_msec()
	match ar[0]:
		"ca6": await _ca6_that(ar[1])
		"khung": await _khung_thu()
		"moc": await _moc()
		"cong": await _cong_tac()
		"hong": await _hong()
		"duong": await _duong(ar[1])
		"thu": await _thu_that(ar[1])
		_: ok(false, "không có phần %s" % ar[0])
	Data.poi.on.trail = false; print("GATEB %s %s: %d test, %d hỏng (%d giây)" % [ar[0], ar[1], n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)
func _don() -> void:
	for f in DirAccess.get_files_at("user://gateb"): DirAccess.remove_absolute("user://gateb/" + f)

# ---------------- đồ nghề ----------------
func _lang_(v: int, pen: int) -> Dictionary:
	var o := BeastTry.make(v); var bl := {}
	for k: String in o.rua.build: bl[k] = o.rua.build[k].lv
	bl["pen"] = pen; return bl
func _nguoi(v: int) -> Array:  # người của vùng đã cứu rồi: ngày không còn lồng nên có hai lối
	return [Tribe.SAVED[v][0]] if Tribe.SAVED.has(v) else []
func mo_ngay(v: int, c: int, pen: int = 1) -> void:  # sáng ngày thứ c của vùng v (từ 2), đi đúng begin() → morning() của game
	_don(); await land(v, c, _lang_(v, pen), _nguoi(v)); _nguoi_choi()
func _nguoi_choi() -> void:
	p = tw.player; m.hud.set_process(false); m.hud.set_physics_process(false); Tribe.d().route = "safe"
func trang_bi(v: int) -> void:  # đồ như người vừa hạ trùm vùng trước (BeastTry), để đánh thật; ghi mốc rồi mở lại như tắt game
	var n_ := clampi(v - 1, 1, 5); var o := BeastTry.make(n_)
	for id: String in o.weapons: Progress.s.weapons[id] = o.weapons[id]
	Progress.s.load = o.load.duplicate(); Progress.s.level = o.level
	for q: String in Data.gear.slots: Progress.s.gear[q] = maxi(1, int(BeastTry.LV[n_ - 1]) - 4)
	Progress._auto_equip(); Progress.s.wallet.gem = 100; Progress.commit(); await tat_mo()
func man() -> void:  # màn phủ bật giữa lúc đang đi: chọn nâng cấp, còn lại đóng
	if m.open is LevelUpScreen: (m.open as LevelUpScreen)._pick((m.open as LevelUpScreen).ids[0])
	elif m.open: m.open.close()
	get_tree().paused = false
func ghi_nhan() -> void:
	_nhin_tui()
	if not tw.bag_changed.is_connected(_nhin_tui): tw.bag_changed.connect(_nhin_tui)  # nhặt thêm đúng khung lên lưng thì nhìn mỗi khung một lần là sót

func di(dich: Callable, gan_: float = 1.0, toi_da: float = 45.0) -> bool:  # lái bằng cần: theo đường guide tìm được; false là hết giờ mà chưa tới
	var cu := p.global_position; var lach := 0; var v := Vector2.ZERO
	for i in int(toi_da * 60):
		if m.open: man()
		if tw.at != "hunt" or tw.cyc.phase == DayCycle.P.NIGHT: p.move_input = Vector2.ZERO; return true
		if bat_tu and not that: p.health.immune = true
		ghi_nhan(); if not that: tw._pack_t = 99.0
		mau_thap = mini(mau_thap, p.health.hp)
		if tw._busy or p.health.dead: p.move_input = Vector2.ZERO; await get_tree().physics_frame; continue
		var g: Vector3 = dich.call(); var pos := p.global_position
		if Vector2(g.x - pos.x, g.z - pos.z).length() < gan_: p.move_input = Vector2.ZERO; return true
		if i % 6 == 0:
			var r := tw.guide.path(pos, g); var to := (tw.guide.ahead(pos, r) if r.size() > 2 else g) - pos; v = Vector2(to.x, to.z).normalized()
		if i % 60 == 59:
			if pos.distance_to(cu) < 0.6: lach = 30
			cu = pos
		if lach > 0: lach -= 1; p.move_input = v.rotated(1.4)
		else: p.move_input = v
		await get_tree().physics_frame
	p.move_input = Vector2.ZERO; return false
func toi(q: Vector3, gan_: float = 1.0, s: float = 45.0) -> bool: return await di(func() -> Vector3: return q, gan_, s)
func v3(a: Variant) -> Vector3: return a if a is Vector3 else Vector3(float(a[0]), 0, float(a[1]))

func don(c: Vector3, r: float = 10.0) -> void:  # hạ quái quanh c: để 1 máu cho hero tự đánh thật, còn sót thì đánh nốt qua Health.hit
	var l := func() -> Array: return tw.enemies.filter(func(e: Enemy) -> bool: return is_instance_valid(e) and not e.health.dead and e.flat_dist(c) < r)
	for e: Enemy in l.call(): e.health.hp = 1
	for i in 8:
		if (l.call() as Array).is_empty(): return
		if bat_tu: p.health.immune = true
		if m.open: man()
		await sec(0.2)
	for i in 10:
		for e: Enemy in l.call(): e.health.hit(1e7, 1.0, 1.0, false)
		await sec(0.2)
		if (l.call() as Array).is_empty(): return
func danh_that(toi_da: float = 90.0) -> bool:  # đánh bầy canh bằng đòn thật của hero: lại gần cho trong tầm, sát quá thì lùi vòng; không đụng vào máu quái
	for i in int(toi_da * 60):
		if tw.at != "hunt" or p.health.dead or tw.cyc.phase == DayCycle.P.NIGHT: break
		if m.open: man()
		mau_thap = mini(mau_thap, p.health.hp); ghi_nhan()
		var e: Enemy = tw.poi.guard_alive() if tw.poi else null
		if e == null: p.move_input = Vector2.ZERO; return true
		if i % 6 == 0:
			var pos := p.global_position; var d := e.flat_dist(pos); var to := Vector3.ZERO
			if d > 4.5: var rr := tw.guide.path(pos, e.global_position); to = (tw.guide.ahead(pos, rr) if rr.size() > 2 else e.global_position) - pos
			elif d < 2.6: var away := (pos - e.global_position); away.y = 0; to = away.normalized().rotated(Vector3.UP, 1.1)
			p.move_input = Vector2(to.x, to.z).normalized() if to.length() > 0.1 else Vector2.ZERO
		await get_tree().physics_frame
	p.move_input = Vector2.ZERO; return tw.poi != null and tw.poi.guard_alive() == null
func con_lai() -> Array: return tw.poi.targets().filter(func(t: Dictionary) -> bool: return not bool(t.get("done", false)))

func _gio() -> float: return Engine.get_physics_frames() / 60.0
func cuu(giet: bool = true) -> void:  # đi theo targets(): ba vết theo thứ tự, rồi lồng, hạ bầy canh; giet=false: chỉ tới nơi
	var t0 := _gio(); var st: Array = tw.poi.q.get("steps", []); mau_thap = p.health.hp
	for a: Variant in st: if tw.at == "hunt": await toi(v3(a), 1.0, 60.0)
	do_["vet"] = _gio() - t0; var lp := v3(tw.poi.q.pos)
	if tw.at == "hunt": await toi(lp, 2.3 if giet else 6.0, 45.0)
	do_["toi_long"] = _gio() - t0
	if not giet or tw.at != "hunt": return
	if that:
		ok(await danh_that(), "đánh bầy canh bằng đòn thật: hạ hết (máu thấp nhất %d/%d)" % [mau_thap, p.health.max_hp])
	else:
		for g: Variant in tw.poi.q.get("guards", []): await don(v3(g))
		for i in 6: if tw.poi.guard_alive(): await don(tw.poi.guard_alive().global_position)
	do_["danh"] = _gio() - t0
	if tw.at == "hunt": await toi(lp, 2.0, 30.0); await sec(0.3)
	do_["long"] = _gio() - t0
	if tw.at == "hunt" and tw.poi: ok(tw.poi.freed(), "lồng vỡ, thú theo")

func xuong_dat() -> bool:  # từ lưng xuống đất qua leave() của game
	Tribe.d().route = "safe"; tw.leave()
	for i in 80:
		await sec(0.2)
		if m.open: man()
		if tw.at == "hunt" and not tw._busy: break
	if tw.at != "hunt": ok(false, "không xuống được đất (%s, pha %d)" % [tw.at, tw.cyc.phase]); return false
	for c in tw.crew.duplicate():
		if is_instance_valid(c): c.queue_free()
	tw.crew.clear(); if not that: tw._pack_t = 99.0; tw._alpha = true
	do_ = {"xuong": _gio()}
	if tw.poi and not tw.poi.done.is_connected(_xong): tw.poi.done.connect(_xong)
	ghi_nhan(); return true
func _xong(_k: String, _id: String) -> void: xong_n += 1

func ve_nha() -> bool:  # tự đi bộ về đuôi
	var toi_noi := false
	for lan in 3:
		await di(func() -> Vector3: return tw.shell.tail() if tw.shell else p.global_position, 0.3, 60.0)
		for i in 30:
			if tw.at == "back" and not tw._busy: break
			await sec(0.2)
		if tw.at == "back": toi_noi = true; break
	await sec(0.6); await shut(); ok(toi_noi, "tự đi về tới lưng"); return toi_noi
func sang_sang() -> void:  # chuông → đêm → dọn quái đêm → bảng kết quả → Sang ngày mới
	var d0 := Tribe.day(); tw.ring_bell()
	for i in 100:
		if tw.cyc.phase == DayCycle.P.NIGHT: break
		if m.open: man()
		await sec(0.2)
	for i in 300:
		if m.open is NightScreen: break
		if m.open: man()
		tw.waves.clear(); tw.tent.health.hp = tw.tent.health.max_hp
		for e: Enemy in tw.enemies.duplicate():
			if is_instance_valid(e) and not e.health.dead: e.health.hit(1e7, 1.0, 1.0, false)
		await sec(0.2)
	ok(bam("Sang ngày mới"), "đêm %d xong, có nút sang ngày" % d0)
	for i in 100:
		await sec(0.3)
		if tw.cyc.phase == DayCycle.P.MORNING and Tribe.day() == d0 + 1 and not tw._busy: break
		if m.open: man()
	await ve(0.8); ok(Tribe.day() == d0 + 1 and tw.cyc.phase == DayCycle.P.MORNING, "đã sang sáng ngày %d" % Tribe.day()); _nguoi_choi()
func tat_mo() -> void:  # tắt app đột ngột rồi mở lại: chỉ còn đĩa
	await mo_lai(); await shut(); _nguoi_choi()

func dia_thu(id: String) -> Dictionary:
	var d := dia(); return {"co": d.mounts.has(id), "bat": id in d.rua.tamed, "wood": int(d.wallet.wood), "stone": int(d.wallet.stone), "core": int(d.wallet.core), "tamed": (d.rua.tamed as Array).duplicate()}
func kiem_poi(id: String) -> bool:  # xuống đất rồi: mục tiêu hôm nay đúng con, khớp bản xem trước
	if tw.poi == null: ok(false, "THIẾU gameplay: tw.poi null (ngày %d, lối %s, trail_today '%s')" % [Tribe.day(), Tribe.d().route, Progress.trail_today()]); return false
	ok(String(tw.poi.q.get("id", "")) == id and String(tw.poi.q.get("kind", "")) == "trail", "mục tiêu trên bản đồ là %s (%s)" % [id, tw.poi.q.get("id")]); return true
func xem_truoc() -> Dictionary: return HuntPoi.plan(Tribe.route_def("safe"), Tribe.day(), "safe")
func _nhin_tui() -> void:
	if tw.at == "hunt": ganh = {"wood": Progress.have("wood"), "stone": Progress.have("stone"), "core": Progress.have("core"), "bg": int(tw.bag.wood), "bd": int(tw.bag.stone)}
func bat_duoc(id: String, nhan: String) -> bool:  # một lượt trọn: theo dấu, cứu, dắt về. Kiểm bộ nhớ lúc vừa lên lưng
	xong_n = 0
	if not await xuong_dat(): return false
	if not kiem_poi(id): return false
	var ngay_s: float = float(tw.def.sec) + Beast.day_more(); var thu_ := String(Progress.mount_id())
	await cuu(); await ve_nha(); if tw.at != "back": return false
	var tong := _gio() - float(do_.xuong) - 0.6 - 0.1
	if that:
		print("  GIO %s cưỡi=%s: ba vết %.0f, tới lồng %.0f, hạ canh %.0f, lồng vỡ %.0f, về tới lưng %.0f giây; ban ngày %.0f giây, dư %.0f (hoàng hôn thêm %.0f)" % [nhan, thu_ if thu_ != "" else "đi bộ", do_.get("vet", 0.0), do_.get("toi_long", 0.0), do_.get("danh", 0.0), do_.get("long", 0.0), tong, ngay_s, ngay_s - tong, Beast.dusk()])
		ok(tong < ngay_s + Beast.dusk(), "%s: cả vòng %.0f giây kịp trước khi trễ (%.0f + %.0f)" % [nhan, tong, ngay_s, Beast.dusk()])
	var dg := Progress.have("wood") - int(ganh.wood); var dd := Progress.have("stone") - int(ganh.stone); var dl := Progress.have("core") - int(ganh.core)
	ok(Progress.mount_owned(id) and id in Progress.s.rua.tamed, "%s: cứu, dắt về: có %s" % [nhan, id])
	ok(dg == int(ganh.bg) + 12 and dd == int(ganh.bd) + 12, "%s: lên lưng kho tăng đúng bao + 12 gỗ 12 đá (gỗ +%d, bao %d; đá +%d, bao %d)" % [nhan, dg, ganh.bg, dd, ganh.bd])
	var moc: int = 1 if Progress.s.rua.tamed.size() in [4, 8, 12] else 0; ok(dl == moc, "%s: con thứ %d: Lõi +%d, phải +%d" % [nhan, Progress.s.rua.tamed.size(), dl, moc])
	ok(xong_n <= 1, "%s: tín hiệu done phát %d lần" % [nhan, xong_n])
	return Progress.mount_owned(id)

# ---------------- tự thử đồ nghề ----------------
func _khung_thu() -> void:  # lái đi, đánh thật, về trễ, gục, đi về, đêm, sáng, tắt app: phải xanh cả khi chưa có gameplay
	await mo_ngay(2, 2, 1)
	if not await xuong_dat(): return
	var cl: Array = tw.def.clusters; var c := ZoneBuilder.v3(cl[cl.size() - 1].center); var k0 := int(Progress.s.stats.kills); ok(await toi(c, 2.0), "lái tới cụm quái xa nhất"); await don(c); ok(int(Progress.s.stats.kills) > k0, "hạ %d con qua đường chết bình thường" % (int(Progress.s.stats.kills) - k0))
	await ve_nha(); await sang_sang(); var w0 := Progress.have("wood"); await tat_mo(); ok(Progress.have("wood") == w0 and Tribe.day() == int(NGAY_DAU[2]) + 2, "tắt app, mở lại đúng sáng")
	if await xuong_dat(): await _tre(); ok(tw.at == "back" and int(Tribe.d().late) >= 1 and tw.cyc.phase == DayCycle.P.NIGHT, "về trễ: chim cõng về, vào đêm luôn")
	await sang_sang()
	if await xuong_dat(): await _guc(); ok(tw.at == "back" and not p.health.dead, "gục: chim cõng về, đứng dậy")

# ---------------- ca 6 và ca 9 ----------------
func _ca6_that(ra: String) -> void:
	that = true; await mo_ngay(2, 2); await trang_bi(2); var id := "goat"
	ok(Progress.trail_today() == id, "sáng: hôm nay có dấu goat (%s)" % Progress.trail_today())
	seed(77); var a := randi(); seed(77); var pl := xem_truoc(); var b := randi(); var pl2 := xem_truoc()
	ok(a == b and JSON.stringify(pl) == JSON.stringify(pl2), "plan là hàm thuần: không gọi số ngẫu nhiên chung, gọi hai lần giống nhau")
	ok(String(pl.get("id", "")) == id and (pl.get("steps", []) as Array).size() == 3 and not (pl.get("guards", []) as Array).is_empty(), "xem trước: %s, 3 vết, có bầy canh" % [pl.get("id")])
	ok(HuntPoi.plan(Tribe.route_def("danger"), Tribe.day(), "danger").is_empty(), "lối nguy hiểm không có dấu")
	var sang0 := dia_thu(id)
	# lượt 1: bắt được rồi tắt app NGAY sau khi lên lưng
	if not await bat_duoc(id, "lượt 1"): return
	if JSON.stringify(xem_truoc()) != JSON.stringify(pl): print("  (ghi chú) sau khi bắt, plan đổi thành %s" % [xem_truoc().get("id")])
	var x := dia_thu(id); ok(not x.co and not x.bat and x.wood == sang0.wood and x.stone == sang0.stone and x.core == sang0.core, "ngay sau khi lên lưng, đĩa chưa có thú, chưa có thưởng %s" % [x])
	await tat_mo(); ok(not Progress.mount_owned(id) and Progress.s.rua.tamed == [] and Progress.have("wood") == sang0.wood and Progress.have("stone") == sang0.stone, "ca 6 trước mốc: mở lại chưa có thú, chưa có thưởng")
	ok(Progress.trail_today() == id and JSON.stringify(xem_truoc()) == JSON.stringify(pl), "ca 6 trước mốc: dấu còn, cùng một con, cùng chỗ (%s)" % Progress.trail_today())
	# lượt 2: mua bằng Ngọc giữa ngày và app xuống nền đều không kéo thú xuống đĩa một mình
	xong_n = 0
	if not await bat_duoc(id, "lượt 2"): return
	var go := Progress.have("wood"); var da := Progress.have("stone"); var tm: Array = Progress.s.rua.tamed.duplicate()
	for i in 3: tw.poi.on_board(false) if tw.poi else null
	ok(Progress.have("wood") == go and Progress.have("stone") == da and Progress.s.rua.tamed == tm, "gọi on_board thêm 3 lần: không thưởng lại")
	ok(Progress.buy_look("sad_red"), "mua yên bằng 40 Ngọc giữa ngày"); x = dia_thu(id)
	ok(dia().own.has("sad_red") and not x.co and not x.bat and x.wood == sang0.wood and x.stone == sang0.stone and x.core == sang0.core, "mốc ghi giữa ngày do mua Ngọc không kéo thú hay thưởng xuống đĩa %s" % [x])
	for w_: int in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_CLOSE_REQUEST]: Progress._notification(w_)
	x = dia_thu(id); ok(not x.co and not x.bat and x.wood == sang0.wood, "app xuống nền, đóng: đĩa vẫn là mốc sáng %s" % [x])
	# xuống lại đi lên trong ngày: không thưởng lại
	if await xuong_dat():
		await toi(tw.shell.tail() + Vector3(-4, 0, 4), 1.0, 15.0); await ve_nha(); ok(Progress.have("wood") == go and Progress.s.rua.tamed == tm, "xuống rồi lên lại trong ngày: không thưởng lại")
	if ra != "": Progress.ride("boar"); Progress.trail_set("leafbird")
	var mem_g := Progress.have("wood"); await sang_sang(); x = dia_thu(id)
	ok(x.co and x.bat and x.tamed == [id], "ca 6 sau mốc: đĩa có %s và tamed %s" % [id, x.tamed]); ok(x.wood >= mem_g and x.stone >= sang0.stone - 40 + 12 and x.core >= sang0.core, "ca 6 sau mốc: thưởng cùng nằm trên đĩa (gỗ %d, trước đêm %d)" % [x.wood, mem_g])
	var g1: int = x.wood; var d1: int = x.stone; var l1: int = x.core
	for i in 3: await tat_mo()
	ok(Progress.mount_owned(id) and Progress.s.rua.tamed == [id] and Progress.have("wood") == g1 and Progress.have("stone") == d1 and Progress.have("core") == l1, "nạp lại 3 lần: còn đủ, không thưởng lại, không thêm Lõi")
	ok(Progress.trail_today() != id and not Progress.tame(id), "đã có thì không còn dấu và không nhận lần hai")
	if ra != "":
		DirAccess.make_dir_recursive_absolute(ra); var f := "gateb_ca6.json"; ghi(ra + "/" + f, doc(SV)); ghi(ra + "/" + f + ".dan", JSON.stringify(Tribe.mounts())); ok(doc(ra + "/" + f) != "", "đã ghi bản lưu lượt chơi thật cho ca 9 vào %s (đàn %d con)" % [ra, Tribe.mounts().size()])

# ---------------- mốc Lõi ----------------
func _san(n_: int) -> void:  # đã bắt n_ con đầu (dựng sẵn), ghi mốc sáng, chốt lại con của hôm nay
	for i in n_: Progress.s.mounts[TRAIL[i]] = 1; Progress.s.rua.tamed.append(TRAIL[i])
	Progress.s.rua.erase("trail_on"); Progress.trail_dawn(); Progress.commit()
func _moc() -> void:
	for moc: int in [4, 5, 8, 12]:
		await mo_ngay(5, 1, 3); _san(moc - 1); var id: String = TRAIL[moc - 1]; var l0 := Progress.have("core"); xong_n = 0
		ok(Progress.trail_today() == id, "mốc %d: hôm nay dấu %s (%s)" % [moc, id, Progress.trail_today()])
		if not await bat_duoc(id, "mốc %d" % moc): continue
		var them: int = 1 if moc in [4, 8, 12] else 0; ok(dia_thu(id).core == l0, "mốc %d: chưa sang sáng thì đĩa chưa thêm Lõi" % moc)
		await sang_sang(); var sau := Progress.have("core"); ok(dia_thu(id).core == sau and sau >= l0 + them and dia_thu(id).tamed.size() == moc, "mốc %d: sang sáng đĩa có %d con, Lõi %d → %d" % [moc, dia_thu(id).tamed.size(), l0, sau])
		for i in 2: await tat_mo()
		Data.poi.on.trail = false; await tat_mo(); Data.poi.on.trail = true; await tat_mo()
		ok(Progress.have("core") == sau and Progress.s.rua.tamed.size() == moc, "mốc %d: nạp lại, tắt rồi bật công tắc: Lõi vẫn %d, tamed %d" % [moc, Progress.have("core"), Progress.s.rua.tamed.size()])
	# quét đủ 14 con bằng Progress.tame (fixture): chỉ mốc 4, 8, 12
	Data.poi.on.trail = true; await mo_ngay(5, 1, 3); var lech: Array = []; var loi_sang := Progress.have("core")  # Lõi của một làng sáng đó khi chưa bắt con nào
	for i in TRAIL.size():
		var a := [Progress.have("wood"), Progress.have("stone"), Progress.have("core")]; var r := Progress.tame(TRAIL[i]); var b := [Progress.have("wood"), Progress.have("stone"), Progress.have("core")]; var r2 := Progress.tame(TRAIL[i])
		if not r or r2 or b[0] - a[0] != 12 or b[1] - a[1] != 12 or b[2] - a[2] != int(i + 1 in [4, 8, 12]) or Progress.have("core") != b[2] or Progress.have("wood") != b[0]: lech.append([i + 1, TRAIL[i], r, r2, a, b])
	ok(lech.is_empty(), "fixture 14 con: mỗi con 12/12, Lõi đúng mốc 4, 8, 12, gọi lần hai không thêm %s" % [lech.slice(0, 3)])
	Data.poi.on.trail = false; await mo_ngay(5, 1, 3); Data.poi.on.trail = false; Progress.s.mounts.erase("tricera"); var w_ := Progress.have("wood"); ok(not Progress.tame("tricera") and Progress.have("wood") == w_, "công tắc tắt: tame trả false, không thưởng")
	Data.poi.on.trail = true; await mo_ngay(5, 1, 0); w_ = Progress.have("wood"); ok(not Progress.tame("goat") and not Progress.trail_set("goat") and Progress.have("wood") == w_, "chưa có Chuồng: tame và trail_set đều từ chối")
	await mo_ngay(5, 1, 3)
	var v0 := [Progress.have("wood"), Progress.have("core")]; ok(not Progress.tame("boar") or (Progress.have("wood") == v0[0] and Progress.have("core") == v0[1]), "thú cốt truyện gọi tame không được thưởng")
	# con chuyển bản lưu, con tự mở khi tắt công tắc: không thưởng, không tính mốc
	Data.poi.on.trail = false; await mo_ngay(5, 1, 3); var tu := Tribe.mounts().filter(Tribe.by_trail); var w0 := Progress.have("wood"); var c0 := Progress.have("core")
	ok(tu.size() >= 4 and Progress.s.rua.tamed == [] and w0 == 100 and c0 == loi_sang, "tắt công tắc: tự mở %d con dấu chân, không vào tamed, không thưởng (gỗ %d, Lõi %d)" % [tu.size(), w0, c0])
	Data.poi.on.trail = true; await tat_mo(); ok(Progress.s.rua.tamed == [] and Progress.have("wood") == w0 and Progress.have("core") == c0, "bật lại: con tự mở không được thưởng bù")
	var tiep := Progress.trail_today(); ok(tiep != "" and not tiep in tu, "dấu là con chưa có (%s)" % tiep)
	if tiep != "":
		if await bat_duoc(tiep, "sau %d con tự mở" % tu.size()): ok(Progress.s.rua.tamed.size() == 1 and Progress.have("core") == c0, "con tự mở không tính mốc: tamed 1, không Lõi")

# ---------------- công tắc và đổi con theo dấu ----------------
func _the(pl: Dictionary) -> void:  # thẻ chọn đường: lối an toàn có hình con thú, lối nguy hiểm không
	m._route(); await sec(0.2); if m.open == null: ok(false, "không mở được thẻ chọn đường"); return
	var ic := Data.icon(String(pl.get("icon", ""))) if not pl.is_empty() else null
	var co := func(n_: String) -> bool:
		var b: Node = m.open.find_child(n_, true, false); return b != null and b.find_children("*", "TextureRect", true, false).any(func(t: TextureRect) -> bool: return ic != null and t.texture == ic)
	ok(ic != null and co.call("way_safe") and not co.call("way_danger"), "thẻ lối an toàn có hình %s, lối nguy hiểm không" % pl.get("icon")); m.open.close(); await shut()
func _cong_tac() -> void:
	await mo_ngay(4, 2, 3); var a := Progress.trail_today(); var pa := xem_truoc(); ok(a == "goat" and String(pa.get("id", "")) == a, "ngày A: dấu %s, xem trước %s" % [a, pa.get("id")]); await _the(pa)
	ok(Progress.trail_set("lizard") and Progress.trail_today() == a and JSON.stringify(xem_truoc()) == JSON.stringify(pa), "đổi sang lizard giữa ngày: hôm nay vẫn %s, thẻ xem trước không đổi" % Progress.trail_today())
	if not await xuong_dat() or not kiem_poi(a): return
	ok(JSON.stringify(tw.poi.q) == JSON.stringify(pa), "bản đồ đúng y bản xem trước"); await ve_nha(); await sang_sang()
	var pb := xem_truoc(); ok(Progress.trail_today() == "lizard" and String(pb.get("id", "")) == "lizard", "sáng sau: dấu lizard (%s, xem trước %s)" % [Progress.trail_today(), pb.get("id")]); await _the(pb)
	await tat_mo(); ok(Progress.trail_today() == "lizard" and JSON.stringify(xem_truoc()) == JSON.stringify(pb), "tắt app buổi sáng rồi mở lại: vẫn đúng dấu đó, cùng chỗ")
	if await xuong_dat() and kiem_poi("lizard"): await ve_nha()
	var go := Progress.have("wood"); var core := Progress.have("core"); Data.poi.on.trail = false; await sang_sang()
	ok(Progress.trail_today() == "" and xem_truoc().is_empty(), "sáng tắt công tắc: không có dấu, xem trước rỗng")
	var tu := Tribe.mounts(); ok("goat" in tu and "lizard" in tu and Progress.s.rua.tamed == [], "tắt: thú đủ điều kiện tự về, không vào tamed (%d con)" % tu.size()); ok(Progress.have("core") <= core + int(tw.pay.get("core", 0)), "tắt: tự mở không thêm Lõi")
	if await xuong_dat(): ok(tw.poi == null, "tắt: dưới đất không có mục tiêu"); await ve_nha()
	Data.poi.on.trail = true; await sang_sang(); var c_ := Progress.trail_today()
	ok(not c_ in tu and Progress.s.rua.tamed == [], "sáng bật lại: dấu là con chưa có ('%s'), tamed trống" % c_)
	ok(tu.all(func(q: String) -> bool: return Progress.mount_owned(q)), "bật lại không mất con đã tự về")
	if c_ != "" and not xem_truoc().is_empty(): await bat_duoc(c_, "sau khi bật lại")
	else: print("  (ghi chú) ngày %d không có lối có dấu, stage %d c %d needs_route %s" % [Tribe.day(), Tribe.stage(), Tribe.c(), Tribe.needs_route()])

# ---------------- về trễ, gục, cứu dở ----------------
func _chua(id: String, nhan: String, go0: int, core0: int) -> void:
	ok(not Progress.mount_owned(id) and not id in Progress.s.rua.tamed and Progress.have("core") == core0 and Progress.have("wood") <= go0, "%s: không nhận %s, không thưởng (gỗ %d, trước %d)" % [nhan, id, Progress.have("wood"), go0])
func _tre() -> void:  # hai lần chuông: hết ngày, hết hoàng hôn
	tw.cyc.left = 0.01; await sec(0.3); tw.cyc.left = 0.01
	for i in 60:
		await sec(0.3)
		if tw.at == "back" and not tw._busy: break
	await sec(0.3)
func _tt() -> String: return "ở %s, bận %s, dừng %s, gục %s, buổi %d còn %.1f, miễn thương %s" % [tw.at, tw._busy, get_tree().paused, p.health.dead, tw.cyc.phase, tw.cyc.left, p.health.immune]
func _guc() -> void:
	bat_tu = false; p.health.immune = false; p.health.hit(1e7, 1.0, 1.0, false)
	if not p.health.dead: ok(false, "không hạ gục được hero để thử")
	for i in 60:
		await sec(0.3); man()  # lên cấp đúng lúc này thì màn chọn nâng cấp dừng game, đồng hồ chờ chim cũng dừng
		if tw.at == "back" and not tw._busy: break
	await sec(0.3); bat_tu = true
func _hong() -> void:
	for ca: String in ["tre", "guc", "guc_xuong_lai", "do", "bo"]:
		await mo_ngay(4, 2, 1); var id := "goat"; var core0 := Progress.have("core"); xong_n = 0
		if not await xuong_dat() or not kiem_poi(id): return
		var go0 := int(ganh.wood)
		match ca:
			"tre": await cuu(); await _tre(); go0 = Progress.have("wood"); ok(tw.at == "back" and int(Tribe.d().late) >= 1 and tw.cyc.phase == DayCycle.P.NIGHT, "về trễ: chim cõng về, vào đêm")
			"guc": await cuu(); await _guc(); go0 = Progress.have("wood"); ok(tw.at == "back", "gục: chim cõng về (%s)" % _tt())
			"guc_xuong_lai":
				await cuu(); await _guc(); ok(tw.at == "back", "gục: chim cõng về (%s)" % _tt()); _chua(id, "gục", 99999, core0)
				if await xuong_dat():
					await toi(tw.shell.tail() + Vector3(-5, 0, 5), 1.0, 15.0); await ve_nha(); go0 = Progress.have("wood")
					ok(not Progress.mount_owned(id), "gục rồi xuống lại, không cứu lại, đi về thường: không được con thú bỏ lại")
			"do":  # tới vết và lồng nhưng không hạ bầy canh
				var st: Array = tw.poi.q.get("steps", []); await toi(v3(st[0]), 1.0); await toi(v3(st[1]), 1.0); await ve_nha(); go0 = 99999
			"bo":  # phá lồng dở: đi đủ ba vết, tới gần lồng, không giết bầy canh
				await cuu(false); await ve_nha(); go0 = 99999
		_chua(id, ca, go0, core0)
		if ca == "bo" and await xuong_dat():
			await cuu(); await ve_nha(); print("  (ghi chú) cứu dở, lên lưng rồi xuống lại cùng ngày làm nốt: %s" % ("nhận được %s" % id if Progress.mount_owned(id) else "không nhận"))
			continue
		for i in 2: tw.poi.on_board(false) if tw.poi else null
		_chua(id, ca + ", gọi on_board lại sau đó", 99999, core0)
		await sang_sang(); ok(not dia_thu(id).co and dia_thu(id).tamed == [], "%s: sang ngày, đĩa vẫn chưa có thú" % ca)
		ok(Progress.trail_today() == id and String(xem_truoc().get("id", "")) == id, "%s: hôm sau còn dấu cùng con (%s, xem trước %s)" % [ca, Progress.trail_today(), xem_truoc().get("id")])
		if ca in ["tre", "guc"]:
			xong_n = 0; await bat_duoc(id, ca + " rồi hôm sau bắt lại")

# ---------------- đường đi, đường về, sáu cự thú ----------------
func _doi_thu(b: String) -> void:  # cưỡi cự thú b: cờ đã mở, đã gặp, dựng lại lưng
	if b == "turtle": Tribe.d()["beast"] = "turtle"
	else:
		ok(Tribe.d().flags.has(Beast.OPEN[b]), "%s đã mở ở ngày này" % b); Tribe.d().flags["met:" + b] = true; Tribe.d()["beast"] = b
	if tw._bid != Beast.id(): tw._move_in(); tw._allies()
	ok(tw._bid == b, "đang cưỡi %s (%s)" % [b, tw._bid])
func _dat_ngay(v: int, c: int) -> void:  # đổi ngày trong cùng vùng, không dựng lại màn
	var d := Tribe.d(); d.day = int(NGAY_DAU[v]) + c - 1; d.erase("prep"); d.erase("event"); d.erase("trail_on"); Progress.trail_dawn()
func _dai(a: Vector3, b: Vector3) -> Array:  # [tới được, độ dài]
	var r := tw.guide.path(a, b)
	if r.is_empty(): return [false, 0.0]
	var t := 0.0
	for i in range(1, r.size()): t += r[i - 1].distance_to(r[i])
	return [Vector2(r[-1].x - b.x, r[-1].z - b.z).length() < 2.2, t]
func _node() -> int:
	return tw.hunt.find_children("*", "", true, false).filter(func(x: Node) -> bool: return not x.is_queued_for_deletion() and not x is Enemy).size()
func _do_mo() -> Array:
	var o := {"wood": 0, "stone": 0}
	for q: Dictionary in tw._nodes: o[q.kind] = int(o.get(q.kind, 0)) + int(q.amount)
	return [o.wood, o.stone]
func _duong(b: String) -> void:
	var bad: Array = []; var so := 0; var lat := 0; var max_ti := 0.0; var khong: Array = []; var max_don := 0
	var node_them := -999; var lech_do: Array = []
	for v: int in [2, 3, 4, 5, 6].filter(func(q: int) -> bool: return b == "turtle" or q > int(Beast.BOSS[b])):  # chỉ vùng mà người chơi thật đã mở được con đó
		await mo_ngay(mini(v, 5), 2 if v < 5 else 1, 3); if v == 6: Tribe.d().flags["won5"] = true
		_doi_thu(b)
		for c in (range(1, int(Tribe.LENS[v - 1]) + 1) if v < 6 else range(1, 17)):
			if v < 6: _dat_ngay(v, c)
			else:
				Tribe.d().flags["won5"] = true; var d_ := Tribe.d(); d_.day = 45 + int(c); d_.erase("prep"); d_.erase("event"); d_.erase("trail_on"); Progress.trail_dawn()
			if not Tribe.needs_route(): continue
			var ten := "v%d.%d" % [v, c]; var flip := false if v == 6 else bool(Tribe.land(v).days[clampi(c, 1, Tribe.land(v).days.size()) - 1].get("flip", false))
			Tribe.d().route = "safe"; var pl := xem_truoc()
			if pl.is_empty(): khong.append(ten); continue
			if not HuntPoi.plan(Tribe.route_def("danger"), Tribe.day(), "danger").is_empty(): bad.append(ten + " lối dữ cũng có dấu")
			tw._drop_hunt(); tw.at = "back"; tw.cyc.phase = DayCycle.P.MORNING; Data.poi.on.trail = false
			if not await xuong_dat(): return
			var n0 := _node(); var m0 := _do_mo()
			Data.poi.on.trail = true; await get_tree().process_frame; tw._drop_hunt(); tw.at = "back"; tw.cyc.phase = DayCycle.P.MORNING
			if not await xuong_dat(): return
			node_them = maxi(node_them, _node() - n0)
			if _do_mo() != m0: lech_do.append("%s gỗ đá %s → %s" % [ten, m0, _do_mo()])
			if tw.poi == null or JSON.stringify(tw.poi.q) != JSON.stringify(pl): bad.append(ten + " bản đồ khác xem trước")
			so += 1; lat += int(flip)
			var cl: Array = tw.def.clusters.map(func(q: Dictionary) -> Vector3: return ZoneBuilder.v3(q.center))
			for g: Variant in pl.get("guards", []):
				if not cl.any(func(q: Vector3) -> bool: return q.distance_to(v3(g)) < 0.1): bad.append(ten + " bầy canh không phải cụm có sẵn")
			max_don = maxi(max_don, tw.enemies.size())
			var diem: Array = [tw.shell.tail() + Vector3(-1.0, 0, 2.9)]
			for s_: Variant in pl.steps: diem.append(v3(s_))
			diem.append(v3(pl.pos)); diem.append(tw.shell.tail() + Vector3(0, 0, 1.0))
			var tong := 0.0
			for i in range(1, diem.size()):
				var r := _dai(diem[i - 1], diem[i]); tong += float(r[1])
				if not r[0]: bad.append("%s chặng %d không tới được %s" % [ten, i, (diem[i] as Vector3).snappedf(0.1)])
			var mid := tw.shell.mid(); var h := tw.shell.half()
			for i in range(1, diem.size() - 1):
				var q: Vector3 = diem[i]
				if Vector2((q.x - mid.x) / h.x, (q.z - mid.z) / h.y).length() < 1.0: bad.append("%s điểm %d nằm trong thân cự thú" % [ten, i])
				if q.x < -29 or q.x > 45 or q.z < -29 or q.z > 45: bad.append("%s điểm %d ngoài bản đồ" % [ten, i])
			max_ti = maxf(max_ti, tong / Progress.move_speed() / float(tw.def.sec))
	ok(so >= 2 and khong.is_empty(), "%s: %d ngày hai lối có dấu (%d ngày lật), ngày không có dấu %s" % [b, so, lat, khong])
	ok(bad.is_empty(), "%s: ba vết, lồng, đường về đều tới được; không điểm nào trong thân thú; bầy canh là cụm có sẵn %s" % [b, bad.slice(0, 8)])
	ok(node_them <= 40, "%s: bật dấu chân thêm nhiều nhất %d node so với cùng ngày lúc tắt (trần 40)" % [b, node_them]); ok(lech_do.is_empty(), "%s: gỗ đá mọc trên bản đồ y như lúc tắt %s" % [b, lech_do.slice(0, 6)])
	ok(max_ti < 0.8, "%s: cả vòng đi bộ dài nhất bằng %.0f%% thời gian ngày" % [b, max_ti * 100.0])
func _thu_that(b: String) -> void:  # đi thật cả vòng trên một cự thú: đánh thật, đo giây; mỗi ngày hai lượt, cưỡi thú và đi bộ
	that = true
	var l: Array = [[2, 2], [3, 4], [4, 3], [5, 1], [6, 4]].filter(func(q: Array) -> bool: return b == "turtle" or q[0] > int(Beast.BOSS[b]))
	for q: Array in l:
		for bo: bool in [false, true]:
			if q[0] < 6: await mo_ngay(q[0], q[1], 3); await trang_bi(q[0]); _doi_thu(b)
			else:
				await mo_ngay(5, 1, 3); await trang_bi(6); Tribe.d().flags["won5"] = true; var d_ := Tribe.d(); d_.day = 45 + int(q[1]); d_.erase("trail_on"); Progress.trail_dawn(); _doi_thu(b)
			tw._drop_hunt()
			if bo: Progress.s.mount = "off"; Progress.s.rua.mount_pick = true
			Progress.commit(); var id := Progress.trail_today()
			if not Tribe.needs_route() or id == "": ok(false, "%s v%d.%d: không phải ngày có dấu" % [b, q[0], q[1]]); continue
			xong_n = 0; await bat_duoc(id, "%s v%d.%d" % [b, q[0], q[1]])
