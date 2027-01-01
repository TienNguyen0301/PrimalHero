extends "res://tests/bot_rua.gd"
## Bot chơi trọn mốc A của B4X (ngày 1 tới 3) theo đúng chuỗi việc của chuyện, để đo thời gian từng bước và quay video.
## mode=play [seed] [kieu=lam|vong|luoi] [quay=1]. lam: làm đủ việc; vong: né tường nứt và lợn húc, đi đường phụ; luoi: xuống đất đứng yên rồi về.
## quay=1: giữ HUD sống, mỗi màn dừng lại một lúc cho người xem đọc kịp.
## kieu=mo: "người không đọc" (chạy với khongchu=1). Không dùng story.aim() hay biết trước lời giải: chỉ đi theo thứ hiện trên màn (mũi tên, đồ sáng, ô xây, quái), thỉnh thoảng đi lạc và đứng ngắm.
## Bot này chỉ chứng minh người chơi không bị KẸT; nó KHÔNG chứng minh game vui hay dễ hiểu (việc đó ở docs/b4x/THU_KHONG_CHU.md).
var kieu: String = "lam"
var _n0: float = 0.0
var _b0: float = 0.0
var _d0: float = 0.0
var _id: String = ""
var _hien: float = 0.0
var _man: Node = null
var tong: Dictionary = {}  # ngày -> số liệu
const KET := 12.0          # đứng quanh một chỗ chừng này giây mà không được gì: loay hoay
var buoc: Array = []       # [ngày, bước, giây, xong/bỏ]
var _ngay: int = 1         # ngày lúc bước bắt đầu
var ket: Array = []
var _mo_next: float = 12.0
var _mo_end: float = 0.0
var _mo_dir: Vector3 = Vector3.ZERO
var _vet: Array = []       # [t, vị trí] của KET giây gần nhất
var _duoc: Array = []
var _thay: String = ""     # đang đi theo cái gì
var mu: Dictionary = {}    # chỗ -> số giây trên màn không có gì để theo
var _mu_t: float = 0.0
const DAU := ["cuu_dan", "manh_am", "dung_tower", "nghe_rung", "pha_tuong", "du_da", "manh_sung", "chan_cong", "cau", "qua_suoi", "thay_bong", "nghe_keu", "giap_vo", "cuu_bup", "thoat_hem", "da_tang", "may_ban", "mo_cua", "con_non", "tru_da", "lay_da"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); a[k[0]] = k[1]
	kieu = a.get("kieu", "lam"); a["who"] = "tham" if a.get("mua", "1") == "0" else "thuong"; a["max"] = a.get("max", "2400" if kieu == "mo" else "1500"); seed(int(a.get("seed", "7")))
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://botb4x_%s_%s.json" % [kieu, a.get("seed", "7")]); Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); Progress.s.hero = "roc"
	if kieu == "mo": NoRead.force("khongchu", true); print("NGUOI KHONG DOC seed %s: chỉ kiểm không bị kẹt, KHÔNG chứng minh vui hay hiểu" % a.get("seed", "7"))
	if not a.has("quay"): Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0
	if int(a.get("tu", "1")) > 1:  # vào thẳng một ngày sau, đồ như người vừa qua các ngày trước
		var n := int(a.tu); Tribe.d().day = n; Progress.s.stats.kills = 9; Progress.s.level = n; Progress.s.wallet.wood = 12; Traits.take("da_chay")
		if n > 2: Tribe.st("bench")["lv"] = 1; Progress.unlock_weapons(); HudGate.see("lao"); HudGate.see("b:bench"); Story.mark("manh_sung"); Progress.s.wallet.wood = 15
		if n > 3:  # sau ba ngày đầu: đủ chòi, rào, đồ như người làm hết việc
			for id: String in ["tower", "fence"]: Tribe.st(id)["lv"] = 1; HudGate.see("b:" + id)
			for k: String in ["cuu_dan", "manh_am", "dung_tower", "pha_tuong", "cau", "qua_suoi", "thay_tui", "thay_bong", "dung_fence", "nghe_keu"]: Story.mark(k)
			if Traits.choices().size() > 0: Traits.take(String(Traits.choices()[0]))
		if n > 4: Tribe.d().flags["bup"] = true; Tribe.d().jobs["bup"] = "tower"; Story.mark("cuu_bup")
		if n > 5: Progress.s.tgear["back_catapult"] = 1; Progress.s.tworn["back"] = "back_catapult"; Story.mark("da_tang"); Story.mark("thoat_hem"); Story.mark("may_ban")
		if n > 6: Story.mark("mo_cua"); Story.mark(a.get("chon", "tru") + ("_non" if a.get("chon", "tru") == "con" else "_da"))
	Progress.load_source = "main"; _start()
	tw.story_step.connect(func(s: Dictionary, _i: int, _n: int) -> void:
		if _id != "" and buoc.filter(func(q: Array) -> bool: return q[0] == _ngay and q[1] == _id).is_empty(): buoc.append([_ngay, _id, t - _b0, "không xong"])
		_ngay = Tribe.day()
		_id = String(s.get("id", "")); _b0 = t; print("   [%5.1f] bước %s: %s" % [t - _d0, _id if _id != "" else "HẾT VIỆC", s.get("text", "")]))
	tw.story_done.connect(func(id: String) -> void: buoc.append([Tribe.day(), id, t - _b0, "xong"]); print("   [%5.1f] xong %s sau %.1f giây" % [t - _d0, id, t - _b0]))
	tw.cyc.changed.connect(func(p: int) -> void:
		var d := Tribe.day()
		if p == DayCycle.P.DAY: _d0 = t; tong[d] = {"hp": 999, "trong": 0.0, "danh": 0.0}
		elif p == DayCycle.P.NIGHT and tong.has(d): tong[d]["san"] = t - _d0; tong[d]["co"] = DAU.filter(func(k: String) -> bool: return Story.flag(k)); _n0 = t; print("   [%5.1f] vào đêm %d" % [t - _d0, d])
		elif p == DayCycle.P.MORNING and tong.has(d) and _n0 > 0.0: print("   [%5.1f] hết đêm: %.1f giây, lều còn %d/%d, gục %d" % [t - _d0, t - _n0, tw.tent.health.hp, tw.tent.health.max_hp, Progress.s.stats.deaths]); tong[d]["het"] = t - _d0; _n0 = 0.0)

func _o_xay() -> String: return "" if a.has("khongxay") else super()
func _process(d: float) -> void:
	super(d)
	if tw and is_instance_valid(tw) and tw.player and tw.at == "hunt" and tong.has(Tribe.day()):
		var o: Dictionary = tong[Tribe.day()]; o.hp = mini(o.hp, tw.player.health.hp)
		if tw.cyc.phase == DayCycle.P.DAY: o["danh" if tw.in_fight() else "trong"] += d

func _goal(w: World, p: Player) -> Vector3:
	if a.has("dungyen") and tw.cyc.phase == DayCycle.P.NIGHT:  # đo đêm đứng yên cạnh chòi: lều mất bao nhiêu
		var side := TurtleWorld.BACK + Vector3(-4.6, 0, 3.0); rush = true; p.skill_left = 999.0  # không né, không giữ khoảng cách, không bấm kỹ năng
		return side if p.global_position.distance_to(side) > 1.0 else p.global_position
	if tw.at == "back" and tw.home and is_instance_valid(tw.home) and not a.has("dungyen") and kieu != "mo":  # ngày 5 tới 7: việc riêng trên lưng (lắp máy, nhử vào cọc, tới con non)
		var h := tw.home.goal()
		if h.has("p") and String(h.get("word", "")) != "Đánh!": rush = true; return h.p if p.global_position.distance_to(h.p) > 0.5 else p.global_position
	if a.has("chan") and tw.cyc.phase == DayCycle.P.NIGHT:  # đo đêm làm theo mũi tên: chạy ra chặn đúng con được chỉ
		var h := tw.home_goal()
		if h.has("p"):
			var r := (tw.guide as TurtleGuide).path(p.global_position, h.p); var to: Vector3 = (tw.guide as TurtleGuide).ahead(p.global_position, r) if r.size() > 2 else h.p
			return to if p.global_position.distance_to(h.p) > 3.0 else p.global_position
	if kieu == "mo": return _mo(w, p)
	if tw.at == "hunt" and tw.story != null and tw.story.done() and (tw.guide as TurtleGuide)._home.visible: rush = true; return p.global_position + _phang((tw.guide as TurtleGuide)._home.global_position - p.global_position) * 3.0  # hết việc: theo mũi tên xanh như người chơi
	if tw.at != "hunt" or tw.story == null or tw.story.done() or tw.cyc.phase == DayCycle.P.DUSK: return super(w, p)
	var pos := p.global_position; var gd := tw.guide as TurtleGuide
	if kieu == "luoi": return pos if tw.cyc.left > 20.0 else super(w, p)
	if gd.red: return super(w, p)
	var s := tw.story.now(); rush = String(s.type) in ["lure", "break", "chase", "cage", "choice", "heart"]
	if String(s.type) == "kill" and tw.story._st.get("foes", []).any(func(e: Variant) -> bool: return is_instance_valid(e) and (e as Enemy).rock > 0): rush = true  # còn giáp: đứng sau đá như mũi tên chỉ
	if String(s.type) == "choice" and tw.story.acts: var c: Dictionary = tw.story.acts._pick; var q: Vector3 = c.a if a.get("chon", "tru") == "con" else c.b; return q if pos.distance_to(q) > 1.2 else pos
	if String(s.type) == "chase" and not a.has("khongda") and tw.story.acts and tw.story.acts.load_ == null:  # ôm tảng đá trong hốc
		for q: Dictionary in tw.story.acts._halls: if q.p.z < pos.z + 1.0: return q.p if pos.distance_to(q.p) > 1.2 else pos
	var to: Vector3 = Vector3.INF
	if kieu == "vong" and rush:  # đi thẳng tới chỗ của bước có điểm đứng kế tiếp
		for i in range(tw.story.idx + 1, tw.story.steps.size()):
			var q: Dictionary = tw.story.steps[i]
			if q.has("at") and String(q.type) in StoryDay.POINT + ["kill"]: to = StoryDay._spots(q)[0]; break
	if to == Vector3.INF:
		var g0 := tw.story.aim()
		if not g0.has("p"): return pos
		to = g0.p
	if pos.distance_to(to) <= (0.35 if rush else 1.0): return pos
	var r := gd.path(pos, to); return gd.ahead(pos, r) if r.size() > 2 else to

# ---------------- người không đọc ----------------
func _thay_duoc(q: Vector3) -> bool:  # điểm trên đất có đang nằm trong màn hình không
	return tw.cam != null and not tw.cam.is_position_behind(q) and get_viewport().get_visible_rect().has_point(tw.cam.unproject_position(q))
func _gan(l: Array, p: Vector3) -> Vector3:  # điểm gần nhất đang thấy trên màn, Vector3.INF nếu không có
	var best := Vector3.INF
	for q: Vector3 in l:
		if _thay_duoc(q) and (best == Vector3.INF or p.distance_to(q) < p.distance_to(best)): best = q
	return best
func _toi(q: Vector3, pos: Vector3) -> Vector3: return pos if pos.distance_to(q) <= 0.45 else q
func _mo(w: World, p: Player) -> Vector3:
	var pos := p.global_position; var gd := tw.guide as TurtleGuide; var ph := tw.cyc.phase
	var quai: Array = w.enemies.filter(func(e: Enemy) -> bool: return is_instance_valid(e) and not e.health.dead and not e.hidden_now)
	var gap := gd.red or ph == DayCycle.P.DUSK
	rush = quai.any(func(e: Enemy) -> bool: return e.rock > 0 and e.flat_dist(pos) < 7.0)  # đánh không xi nhê (thấy lớp đá): thôi vờn, đi theo mũi tên
	if tw.at == "hunt" and gap and gd._home.visible: _thay = "mũi tên xanh về rùa"; rush = true; return pos + _phang(gd._home.global_position - pos) * 3.0
	if ph == DayCycle.P.NIGHT:  # quái ngoài màn có mũi nhọn chỉ ở mép
		var best: Enemy = null
		for e: Enemy in quai: if best == null or e.flat_dist(pos) < best.flat_dist(pos): best = e
		if best:
			_thay = "quái"; var r := gd.path(pos, best.global_position); return gd.ahead(pos, r) if r.size() > 4 else best.global_position
	if not gap and ph != DayCycle.P.NIGHT:  # thỉnh thoảng đứng ngắm hay đi lạc
		if t >= _mo_next: _mo_next = t + randf_range(9.0, 22.0); _mo_end = t + randf_range(1.0, 3.0); _mo_dir = Vector3.ZERO if randf() < 0.5 else Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
		if t < _mo_end: _thay = "ngắm" if _mo_dir == Vector3.ZERO else "đi lạc"; return pos + _mo_dir * 3.0
	if tw.at != _o_dau:  # đếm lần ra vào làng trong một ngày: nhiều hơn ba là mũi tên đang kéo người chơi chạy qua chạy lại
		_o_dau = tw.at; _ra_vao[Tribe.day()] = int(_ra_vao.get(Tribe.day(), 0)) + 1
		if int(_ra_vao[Tribe.day()]) == 7: print("  LOAY HOAY ngày %d: ra vào làng quá nhiều lần" % Tribe.day())
	if tw.near_spot == "bell" and not gd.goal.has("plot") and gd.goal.get("p", Vector3.INF).distance_to(tw.BACK + tw.bell_l) < 0.6: _thay = "nút mặt trăng"; tw.ring_bell(); return pos
	if tw.at == "back" and gd.goal.has("plot") and pos.distance_to(gd.goal.p) < 3.4 and _thay_duoc(gd.goal.p): _thay = "ô xây đang sáng"; return _toi(gd.goal.p, pos)  # gần ô thì mũi tên tắt, còn ô và hình đồ cần góp vẫn sáng
	if gd._arrow.visible: _thay = "mũi tên vàng"; return pos + Vector3(sin(gd._yaw), 0, cos(gd._yaw)) * 3.0
	if gd._mark.visible and _thay_duoc(_dat_(gd._mark.global_position)): _thay = "dấu chỉ đích"; return _toi(_dat_(gd._mark.global_position), pos)
	var c := _gan(tw._nodes.filter(func(n: Dictionary) -> bool: return (n.n as Harvest).tip.visible).map(func(n: Dictionary) -> Vector3: return n.p), pos) if tw.at == "hunt" else Vector3.INF
	var pick := w.nearest_material(pos, 6.0)
	if pick and w.clear_line(pos, pick.global_position) and tw.can_gain(pick.id): _thay = "đồ rơi"; return pick.global_position
	if tw.story and tw.at == "hunt":  # đồ sáng của chuyện (mảnh sừng, túi): chỉ khi đang hiện
		var d := _gan(tw.story._marks.values().filter(func(m: Variant) -> bool: return is_instance_valid(m) and (m as Node3D).is_visible_in_tree()).map(func(m: Node3D) -> Vector3: return _dat_(m.global_position)), pos)
		if d != Vector3.INF and pos.distance_to(d) > 1.0: _thay = "đồ sáng"; return d
	if tw.at == "hunt" and tw.story and not tw.story.done() and String(tw.story.now().get("type", "")) == "choice" and not gap:  # ngày 6: con non và trụ đá cùng sáng, không mũi tên; thấy cái nào gần thì tới cái đó
		var hai: Dictionary = tw.story.now(); _thay = "một trong hai vật sáng"; return _toi(_gan([Vector3(hai.a[0], 0, hai.a[1]), Vector3(hai.b[0], 0, hai.b[1])], pos), pos)
	if c != Vector3.INF: _thay = "cây/đá có hình"; return _toi(c, pos)
	var q := _gan(quai.map(func(e: Enemy) -> Vector3: return e.global_position), pos)
	if q != Vector3.INF: _thay = "quái"; return q
	if tw.story and tw.at == "hunt":
		var bui: Array = []
		for l: Array in tw.story._bush.values(): for b: Node3D in l: if b.rotation.z != 0.0: bui.append(b.global_position)
		var b := _gan(bui, pos)
		if b != Vector3.INF: _thay = "bụi rung"; return b
	if tw.at == "hunt" and gd._home.visible: _thay = "không có gì: theo mũi tên xanh"; return pos + _phang(gd._home.global_position - pos) * 3.0
	if ph == DayCycle.P.NIGHT: return pos  # giữa hai đợt quái đứng chờ là bình thường
	var k := "ngày %d %s%s" % [Tribe.day(), "dưới đất" if tw.at == "hunt" else "trên lưng", ", đang đứng trong ô %s nên mũi tên tắt" % tw.pad_id if tw.at == "back" and tw.pad_id != "" else ""]
	var d_ := get_physics_process_delta_time(); mu[k] = float(mu.get(k, 0.0)) + d_; _mu_t += d_; _thay = "không có gì để theo"
	if _mu_t < 5.0: return pos
	if _mu_t > 7.0: _mu_t = 0.0; _mo_dir = Vector3.RIGHT.rotated(Vector3.UP, randf() * TAU)
	elif _mo_dir == Vector3.ZERO: _mo_dir = Vector3.BACK.rotated(Vector3.UP, randf() * TAU)
	return pos + _mo_dir * 3.0  # người chơi bí thì đi thử một hướng
static func _phang(v: Vector3) -> Vector3: return Vector3(v.x, 0, v.z).normalized()
static func _dat_(v: Vector3) -> Vector3: return Vector3(v.x, 0, v.z)

func _dich() -> String:
	var q: Dictionary = tw.guide.goal
	return "không có (chỉ có chữ: %s)" % q.get("text", "") if not q.has("p") else "%s cách %.1f m" % [q.get("plot", q.get("text", "chỗ việc")), tw.player.global_position.distance_to(q.p)]
func _soi_ket() -> void:  # KET giây quanh quẩn một chỗ, không đánh, không nhặt được gì, không xong bước nào
	var p := tw.player.global_position; var now: Array = [Tribe.day(), tw.at, tw.story.idx if tw.story else -1, tw.bag.duplicate(), Tribe.d().build.duplicate(true)]
	if now != _duoc or g.open != null or tw._busy or tw.in_fight() or not tw.cyc.phase in [DayCycle.P.MORNING, DayCycle.P.DAY]: _duoc = now; _vet.clear(); return
	if _vet.is_empty() or t - float(_vet[-1][0]) >= 0.5: _vet.append([t, p])
	if t - float(_vet[0][0]) < KET: return
	if _vet.all(func(q: Array) -> bool: return (q[1] as Vector3).distance_to(p) < 3.0):
		var s := "ngày %d bước %s %s tại (%.0f, %.0f), đang theo: %s, đích %s, mũi tên %s" % [Tribe.day(), _id if _id != "" and tw.at == "hunt" else "-", "dưới đất" if tw.at == "hunt" else "trên lưng", p.x, p.z, _thay, _dich(), "có" if (tw.guide as TurtleGuide)._arrow.visible or (tw.guide as TurtleGuide)._mark.visible else "KHÔNG"]
		ket.append(s); print("   LOAY HOAY quá %d giây: %s" % [KET, s]); print("      món %s thế %s %.2f chờ %.2f đà %.2f cần %.2f quái %s" % [Progress.main_weapon(), Stance.kind(), Stance.k(), float(tw.player.combat.cd.get(Progress.main_weapon(), 9.0)), tw.player.combat._wind, tw.player.move_input.length(), tw.enemies.map(func(e: Enemy) -> String: return "%s:%d:%.0f" % [e.kind, e.state, e.flat_dist(tw.player.global_position)])]); _vet.clear()
	else: _vet.pop_front()

func _physics_process(dt: float) -> void:
	super(dt)
	if a.has("soi") and tw and is_instance_valid(tw) and tw.player and int(t / 3.0) != _soi:  # in trạng thái mỗi 3 giây game
		_soi = int(t / 3.0); var l: Array = tw.enemies.filter(func(e: Enemy) -> bool: return is_instance_valid(e) and e.flat_dist(tw.player.global_position) < 14.0).map(func(e: Enemy) -> String: return "%s(%.0f,%.0f)s%d r%d hp%d" % [e.kind, e.global_position.x, e.global_position.z - (TurtleWorld.BACK.z if tw.at == "back" else 0.0), e.state, e.rock, e.health.hp])
		var q := tw.player.global_position - (TurtleWorld.BACK if tw.at == "back" else Vector3.ZERO); print("   soi %.0f %s (%.1f, %.1f) máu %d đích %s hụt %d %s màn %s" % [t, tw.at, q.x, q.z, tw.player.health.hp, tw.guide.goal.get("text", tw.guide.goal.get("p")), tw.story.misses if tw.story and is_instance_valid(tw.story) else -1, l, g.open])
	_vuong = _vuong + dt if stuck > 0.25 else 0.0
	if _vuong > 2.0: _vuong = 0.0; strafe = -strafe  # vướng lâu thì lách sang bên kia, không ép mãi vào một vật
	if kieu == "mo" and tw and is_instance_valid(tw) and tw.player and not finished: _soi_ket()
	if a.has("quay") and g and g.hud:  # đi qua cần điều khiển như người thật, không thì HUD tưởng chưa ai chạy và treo mãi bàn tay kéo
		g.hud.joy.value = tw.player.move_input.limit_length(1.0) if tw and is_instance_valid(tw) and tw.player else Vector2.ZERO; g.hud.set_process(true)

func _screen() -> void:
	var s := g.open
	if s != _man: _man = s; _hien = t
	if a.has("quay") and t - _hien < (4.5 if s is JourneyMapScreen else (2.6 if s is TurtleTalk or s is NightScreen else 2.2)): return
	if kieu == "mo" and not a.has("quay") and t - _hien < 1.5: return
	_hien = t
	if s is TraitScreen:
		if s.fresh_id != "": s.replace("")
		else: s.pick(Traits.choices()[0])
	elif s is JourneyMapScreen:
		if s.mode == "end": _het(); return
		s.close()
	elif s is NightScreen: s.close(); s.on_next.call()
	elif s is StoryEnd: _het(); return
	else: super()

func _het() -> void:
	finished = true; print("B4X kiểu %s seed %s: hết bản thử ở t=%.0f, cấp %d, thẻ %s, gục %d, thua đêm %d, trễ %d" % [kieu, a.get("seed", "7"), t, Progress.s.level, Traits.st().on, Progress.s.stats.deaths, lose_n, late_n])
	for d: int in tong: var o: Dictionary = tong[d]; print("  ngày %d: tới hết đêm %.0f giây" % [d, o.get("het", 0.0)]); print("  ngày %d: săn %.0f giây, có quái %.0f, yên %.0f, máu thấp nhất %d, cờ %s" % [d, o.get("san", 0.0), o.danh, o.trong, o.hp, o.get("co", [])])
	if kieu == "mo":
		print("  thời gian từng bước (người không đọc):"); for q: Array in buoc: print("    ngày %d %-8s %5.1f giây %s" % q)
		print("  loay hoay quá %d giây: %d lần" % [KET, ket.size()]); for q: String in ket: print("    " + q)
		print("  giây trên màn KHÔNG có gì để theo:"); for k: String in mu: if float(mu[k]) >= 1.0: print("    %s: %.0f giây" % [k, mu[k]])
		print("  Nhắc lại: chỉ chứng minh không bị kẹt, KHÔNG chứng minh vui hay hiểu.")
	print("  xong"); print("KET THUC DAT"); get_tree().quit(0)
var _o_dau: String = ""
var _ra_vao: Dictionary = {}
var _vuong: float = 0.0
var _soi: int = -1
