extends "res://tests/bot_rua.gd"
## Bot chơi trọn mốc A của B4X (ngày 1 tới 3) theo đúng chuỗi việc của chuyện, để đo thời gian từng bước và quay video.
## mode=play [seed] [kieu=lam|vong|luoi] [quay=1]. lam: làm đủ việc; vong: né tường nứt và lợn húc, đi đường phụ; luoi: xuống đất đứng yên rồi về.
## quay=1: giữ HUD sống, mỗi màn dừng lại một lúc cho người xem đọc kịp.
var kieu: String = "lam"
var _b0: float = 0.0
var _d0: float = 0.0
var _id: String = ""
var _hien: float = 0.0
var _man: Node = null
var tong: Dictionary = {}  # ngày -> số liệu
const DAU := ["nghe_rung", "pha_tuong", "du_da", "manh_sung", "chan_cong", "cau", "qua_suoi", "thay_bong", "nghe_keu"]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); a[k[0]] = k[1]
	kieu = a.get("kieu", "lam"); a["who"] = "tham" if a.get("mua", "1") == "0" else "thuong"; a["max"] = a.get("max", "1500"); seed(int(a.get("seed", "7")))
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://botb4x_%s_%s.json" % [kieu, a.get("seed", "7")]); Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); Progress.s.hero = "roc"
	if not a.has("quay"): Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0
	if int(a.get("tu", "1")) > 1:  # vào thẳng một ngày sau, đồ như người vừa qua các ngày trước
		var n := int(a.tu); Tribe.d().day = n; Progress.s.stats.kills = 9; Progress.s.level = n; Progress.s.wallet.wood = 12; Traits.take("da_chay")
		if n > 2: Tribe.st("bench")["lv"] = 1; Progress.unlock_weapons(); HudGate.see("lao"); HudGate.see("b:bench"); Story.mark("manh_sung"); Progress.s.wallet.wood = 15
	Progress.load_source = "main"; _start()
	tw.story_step.connect(func(s: Dictionary, _i: int, _n: int) -> void:
		_id = String(s.get("id", "")); _b0 = t; print("   [%5.1f] bước %s: %s" % [t - _d0, _id if _id != "" else "HẾT VIỆC", s.get("text", "")]))
	tw.story_done.connect(func(id: String) -> void: print("   [%5.1f] xong %s sau %.1f giây" % [t - _d0, id, t - _b0]))
	tw.cyc.changed.connect(func(p: int) -> void:
		var d := Tribe.day()
		if p == DayCycle.P.DAY: _d0 = t; tong[d] = {"hp": 999, "trong": 0.0, "danh": 0.0}
		elif p == DayCycle.P.NIGHT and tong.has(d): tong[d]["san"] = t - _d0; tong[d]["co"] = DAU.filter(func(k: String) -> bool: return Story.flag(k)))

func _o_xay() -> String: return "" if a.has("khongxay") else super()
func _process(d: float) -> void:
	super(d)
	if tw and is_instance_valid(tw) and tw.player and tw.at == "hunt" and tong.has(Tribe.day()):
		var o: Dictionary = tong[Tribe.day()]; o.hp = mini(o.hp, tw.player.health.hp)
		if tw.cyc.phase == DayCycle.P.DAY: o["danh" if tw.in_fight() else "trong"] += d

func _goal(w: World, p: Player) -> Vector3:
	if tw.at != "hunt" or tw.story == null or tw.story.done() or tw.cyc.phase == DayCycle.P.DUSK: return super(w, p)
	var pos := p.global_position; var gd := tw.guide as TurtleGuide
	if kieu == "luoi": return pos if tw.cyc.left > 20.0 else super(w, p)
	if gd.red: return super(w, p)
	var s := tw.story.now(); rush = String(s.type) in ["lure", "break"]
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

func _physics_process(dt: float) -> void:
	super(dt)
	if a.has("quay") and g and g.hud: g.hud.set_process(true)

func _screen() -> void:
	var s := g.open
	if s != _man: _man = s; _hien = t
	if a.has("quay") and t - _hien < (4.5 if s is JourneyMapScreen else (2.6 if s is TurtleTalk or s is NightScreen else 2.2)): return
	_hien = t
	if s is TraitScreen:
		if s.fresh_id != "": s.replace("")
		else: s.pick(Traits.choices()[0])
	elif s is JourneyMapScreen:
		if s.mode == "end": _het(); return
		s.close()
	elif s is NightScreen: s.close(); s.on_next.call()
	else: super()

func _het() -> void:
	finished = true; print("B4X kiểu %s seed %s: hết bản thử ở t=%.0f, cấp %d, thẻ %s, gục %d, thua đêm %d, trễ %d" % [kieu, a.get("seed", "7"), t, Progress.s.level, Traits.st().on, Progress.s.stats.deaths, lose_n, late_n])
	for d: int in tong: var o: Dictionary = tong[d]; print("  ngày %d: săn %.0f giây, có quái %.0f, yên %.0f, máu thấp nhất %d, cờ %s" % [d, o.get("san", 0.0), o.danh, o.trong, o.hp, o.get("co", [])])
	print("  xong"); print("KET THUC DAT"); get_tree().quit(0)
