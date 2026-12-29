extends "res://tests/bot_rua.gd"
## Bot Gate B "ưu tiên Chuồng 3": bot_rua + theo dấu và dắt thú về, lối an toàn, dồn gỗ đá cho Chuồng tới cấp 3 rồi mới chia cho nhà khác. Không quảng cáo, không cửa hàng (kể cả quà ngày). Không chỉnh kinh tế.
## mode=play seed=7 [uu=1|0 dồn chuồng] [dau=1|0 bật dấu chân trong bộ nhớ] [toi_ngay=30]. Chạy từ ngày 1 tới khi hạ Thạch Vương (vùng 2). uu=0 dau=0 là bot thường để so cùng seed.
const THUA_LIEN := 5  # tiêu chí đã duyệt: không thua quá 5 lần liền ở một đêm
var uu := true
var thua_lien := 0
var mat := {"wood": 0, "stone": 0}  # số có trong kho lần nhìn trước
var nhan := {"wood": 0, "stone": 0}
var tieu := {"wood": 0, "stone": 0}
var chuong := {}  # cấp chuồng -> ngày đạt
var thu: Array = []  # [ngày, con]
var ngay_thang := 0
var thua_ds: Array = []
var bo_dau := 0.0  # giây đã đuổi theo một đích dấu chân; quá lâu thì bỏ hôm đó
var dich_cu := Vector3.INF
var bo_ngay := 0
var khoa := ""
var khoa_t := 0.0
var moc_ngay := 0
var cho_sang := -1  # ngày của đêm vừa xong, chưa sang sáng: đứng yên, kẻo dính lỗi bước xuống lúc đang chuyển ngày (test_b43_gateb_loidem)

func _ready() -> void:
	var k := {}
	for q in OS.get_cmdline_user_args(): var x := q.split("="); k[x[0]] = x[1]
	uu = k.get("uu", "1") == "1"; Data.poi.on.trail = k.get("dau", "1") == "1"
	super()
	a["max"] = k.get("max", "20000"); var ms := Time.get_ticks_msec(); set_meta("ms", ms)
	print("BOT bắt đầu seed=%s uu=%s dau=%s" % [a.get("seed", "7"), uu, Data.poi.on.trail])

func _process(d: float) -> void:
	super(d)
	if finished or tw == null or not is_instance_valid(tw): return
	if tw.cyc.phase == DayCycle.P.NIGHT: tw.ham = {}; cho_sang = Tribe.day()  # né lỗi có sẵn (báo cáo 13.7): đang gõ búa mà thắng trùm thì TurtleWorld._hammer cầm nhà đã xoá
	if cho_sang >= 0 and Tribe.day() != cho_sang: cho_sang = -1
	if cho_sang >= 0 and tw.cyc.phase != DayCycle.P.NIGHT: tw._leave_ok = false
	for m: String in mat:
		var h := Progress.have(m); var dl: int = h - int(mat[m]); mat[m] = h
		if dl > 0: nhan[m] += dl
		else: tieu[m] -= dl
	var lv := Tribe.lv("pen")
	if lv > 0 and not chuong.has(lv): chuong[lv] = Tribe.day(); print("BOT ngày %d: Chuồng %d" % [Tribe.day(), lv])
	for id: String in Progress.s.rua.tamed:
		if not thu.any(func(q: Array) -> bool: return q[1] == id): thu.append([Tribe.day(), id]); print("BOT ngày %d: bắt được %s (con thứ %d), Lõi %d" % [Tribe.day(), id, thu.size(), Progress.have("core")])
	if Tribe.day() != moc_ngay:
		moc_ngay = Tribe.day(); print("BOT sáng ngày %d t=%.0f vùng %d chuồng %d làng %s kho %s nhận %s tiêu %s dấu '%s' lực %d" % [moc_ngay, t, Tribe.stage(), lv, _lang(), _vi(), nhan, tieu, Progress.trail_today(), Progress.power()])
	if Tribe.beaten(2) and ngay_thang == 0: ngay_thang = Tribe.day(); xong(true, "hạ Thạch Vương"); return
	if Tribe.day() > int(a.get("toi_ngay", "30")): xong(false, "quá ngày %s mà chưa hạ Thạch Vương" % a.get("toi_ngay", "30")); return
	var kk := "%d %d %s %s" % [Tribe.day(), tw.cyc.phase, tw.at, g.open.get_class() if g.open else ""]  # đứng nguyên một trạng thái quá lâu là treo
	if kk != khoa: khoa = kk; khoa_t = t
	elif t - khoa_t > 900.0: xong(false, "TREO: ngày %d pha %d ở %s, màn %s, vị trí %s, chỉ dẫn %s" % [Tribe.day(), tw.cyc.phase, tw.at, g.open.get_script().resource_path if g.open else "-", tw.player.global_position.snappedf(0.1), tw.guide.goal.get("text", "")])

func xong(win: bool, why: String) -> void:
	if finished: return
	print("BOT KẾT QUẢ " + JSON.stringify({"seed": a.get("seed", "7"), "uu": uu, "dau": Data.poi.on.trail, "dat": win, "vi_sao": why, "chuong_ngay": chuong, "ngay_thang_thach_vuong": ngay_thang, "ngay_cuoi": Tribe.day(), "thua_dem": lose_n, "thua": thua_ds, "tre": late_n, "guc": Progress.s.stats.deaths, "thu": thu, "nhan": nhan, "tieu": tieu, "kho": _vi(), "lang": _lang(), "luc": Progress.power(), "giay_game": int(t), "giay_that": (Time.get_ticks_msec() - int(get_meta("ms", 0))) / 1000}))
	Data.poi.on.trail = false; _end(win, why)

func _spend() -> void:  # như bot_rua nhưng không lấy quà cửa hàng
	var g0 := Progress.have("gold"); var o: Array = []
	for id: String in Data.tgear.items:
		if Progress.tg_open(id) and Progress.tg_make(id): o.append(id)
	tw.dress_turtle(); var go := true
	while go:  # luôn nâng món rẻ nhất đang dùng
		go = false; var best: Array = []
		for q: Array in Progress.s.equipped.map(func(i: String) -> Array: return ["weapon", i]) + Data.gear.slots.keys().map(func(i: String) -> Array: return ["gear", Progress.worn(i)]) + Progress.s.tworn.values().map(func(i: String) -> Array: return ["tgear", i]) + [["mount", Progress.mount_id()]]:
			if q[1] == "" or not Progress.can_up(q[0], q[1]): continue
			if best.is_empty() or _gia(q) < _gia(best): best = q
		if not best.is_empty(): var g1 := Progress.have("gold"); (Progress.evolve(best[1]) if best[0] in ["weapon", "gear"] and Progress.at_edge(best[1]) else Progress.level_item(best[0], best[1])); spent[best[0]] += g1 - Progress.have("gold"); o.append(best[1]); go = true
	paid += g0 - Progress.have("gold"); _so()

func _duong_toi(pos: Vector3, q: Vector3) -> Vector3:
	var r := tw.guide.path(pos, q); return tw.guide.ahead(pos, r) if r.size() > 2 else q

func _goal(w: World, p: Player) -> Vector3:
	var goc := super(w, p); var pos := p.global_position
	if tw.at == "back":
		var ph := tw.cyc.phase
		if cho_sang >= 0 and ph != DayCycle.P.NIGHT: return pos
		if not uu or ph == DayCycle.P.NIGHT or Tribe.lv("bench") == 0 or not Tribe.opened("pen") or Tribe.lv("pen") >= mini(3, Tribe.max_lv()) and not Tribe.broken("pen"): return goc
		for id: String in Data.buildings.order.filter(func(q: String) -> bool: return Tribe.broken(q)) + ["pen"]:  # sửa nhà hỏng là việc bắt buộc, còn lại dồn cho Chuồng
			if tw.has_plot(id) and Tribe.shown(id) and Tribe.can_give(id) != "": return _duong_toi(pos, tw.plot_pos(id)) if pos.distance_to(tw.plot_pos(id)) > 0.6 else pos
		if ph == DayCycle.P.DAY and tw.cyc.left < 45.0: return TurtleWorld.BACK + Vector3(1.4, 0, -3.0)  # như bot_rua: sắp tối thì ở lại
		return _duong_toi(pos, tw.exit_pos())
	if tw.poi == null or tw.cyc.phase != DayCycle.P.DAY or rush or bo_ngay == Tribe.day() or (tw.guide as TurtleGuide).red: return goc
	var l: Array = tw.poi.targets().filter(func(q: Dictionary) -> bool: return not bool(q.get("done", false)))
	if l.is_empty(): return goc
	var d: Vector3 = l[0].p
	if d.distance_to(dich_cu) > 0.5: dich_cu = d; bo_dau = 0.0
	bo_dau += get_physics_process_delta_time()
	if bo_dau > 60.0: bo_ngay = Tribe.day(); print("BOT ngày %d: bỏ dấu chân, 60 giây không xong đích %s (đứng cách %.1f m)" % [bo_ngay, d.snappedf(0.1), pos.distance_to(d)]); return goc
	return _duong_toi(pos, d)

func _screen() -> void:
	var s := g.open
	if s is RouteScreen: s.close(); s.on_pick.call("safe" if Progress.trail_today() != "" else String(a.get("route", "safe")))
	elif s is ChapterScreen: s._go()
	elif s is NightScreen:
		s.close(); var boss_thua: bool = s.boss and not s.win
		if not s.win: thua_ds.append([Tribe.day(), s.boss]); thua_lien += 1
		else: thua_lien = 0
		if boss_thua and thua_lien > THUA_LIEN: xong(false, "thua trùm ngày %d hơn %d lần liền" % [Tribe.day(), THUA_LIEN])
		elif boss_thua and thua_lien >= 2: s.on_prep.call()  # thua hai lần thì về sáng gom thêm rồi đánh
		else: s.on_next.call()
	else: super()
