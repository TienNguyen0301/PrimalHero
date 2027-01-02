class_name TurtleMain
extends GameMain
## Màn chính của chế độ Lưng Rùa: nối TurtleWorld với HUD và các màn phủ. Màn nào tới lúc đang mở màn khác thì xếp hàng.
var tw: TurtleWorld
var _wait: Array[Callable] = []

func _new_world() -> World:
	tw = TurtleWorld.new(); return tw
func _new_hud() -> Hud: return TurtleHud.new()

func _begin() -> void:
	tw.say.connect(_say); tw.night_done.connect(_dawn); tw.chapter_done.connect(_chapter); tw.ask_route.connect(func() -> void: _later(_route)); tw.ask_hunter.connect(func() -> void: _later(_hunter)); tw.meet_beast.connect(func(_b: String) -> void: _meet(false)); tw.ask_lay.connect(func() -> void: _later(_lay)); tw.nest_found.connect(func() -> void: _later(_nest)); tw.trader_found.connect(func() -> void: _later(func() -> void: _show(Late.make("turtle/trader_screen")))); tw.zone_changed.connect(func(_z: String) -> void: _try_level.call_deferred())
	var cl := CanvasLayer.new(); cl.layer = 0; add_child(cl); sky = SkyShift.new(); cl.add_child(sky); tw.sky_shift.connect(func(a: String, b: String, t: float) -> void: sky.blood = 1.0 if Tribe.event() == "moon" and "night" in [a, b] else 0.0; sky.play(a, b, t, 0.74 if b == "dusk" else 1.0))
	_begin_b4x(); tw.begin()
	if B4x.on("journey") and Tribe.day() == 1 and Story.rule("map_intro", true): _later(_map.bind("first"))  # ngày chuyện mới không mở bản đồ: chưa nói gì về nơi sau

# ---------------- B4X: chuyện, bản đồ, thẻ nét, cảnh nhận món, hết bản thử ----------------
var bub: Bubble
var teach: Teach
var beast: BeastMood
var _due: String = ""     # khoảnh khắc đang chờ người chơi nhấc tay
var _due_t: float = 0.0
func _begin_b4x() -> void:
	if not B4x.on("story"): return
	bub = Bubble.new(); bub.tw = tw; hud.add_child(bub); tw.bubble.connect(bub.put); tw.moment.connect(func(k: String) -> void: _due = k; _due_t = 0.0)
	teach = Teach.new(); tw.add_child(teach); teach.setup(tw); beast = BeastMood.new(); tw.add_child(beast); beast.setup(tw)
	if NoRead.mute(): AudioServer.set_bus_mute(0, true)
	if B4x.on("side"): var g := SideGate.new(); tw.add_child(g); g.setup(tw); tw.ask_side.connect(func() -> void: _side({})); tw.zone_changed.connect(func(_z: String) -> void: if tw.trip: bub.clear()); tw.side_over.connect(func(r: Dictionary) -> void: _later(_side.bind(r)))
func _side(r: Dictionary) -> void:
	if open != null: return
	var s: Variant = Late.make("side/side_screen"); s.tw = tw; s.r = r; _show(s)
const WAIT := 6.0
func _moment(dt: float) -> void:  # chỉ mở lúc không đánh và không giữ cần; chờ lâu quá thì nói bằng hình, không cướp tay người chơi
	if _due == "" or open != null or tw._busy: return
	_due_t += dt
	var free := not tw.in_fight() and tw.player.move_input.length() < 0.1; var p := Story.pic(_due)
	if NoRead.on() or _due_t > WAIT and not free:
		_due = ""
		if not p.is_empty(): bub.put(p)
		return
	if not free or _due_t < 0.35: return
	var l := Story.moment(_due); _due = ""
	if not l.is_empty(): _say(l, Callable())  # đã sang ngày khác thì lời này hết chỗ, bỏ luôn

var _hold := false   # giữ hàng đợi một lúc để màn của mình chen lên trước thoại sáng
var _poll: float = 0.0

func _has_map() -> bool: return B4x.on("journey") and Tribe.stage() == 1 and not Journey.stops().is_empty()
func _map(mode: String) -> void:  # "view" mở từ tab; "first", "move" tự mở, có cự thú đi
	if not _has_map(): return
	if mode != "view": HudGate.see("map")
	var s: Variant = Late.make("b4x/journey_map_screen"); s.mode = mode; _show(s)

func _new_day() -> void:  # sau tổng kết đêm: cự thú nhích sang nơi mới rồi mới tới thoại sáng
	if not _has_map() or Tribe.d().flags.has("xem_tiep"): tw.morning(); return
	_hold = true; tw.morning(); _hold = false
	_wait.push_front(_map.bind("move")); _try_level()

func _after_night() -> void:
	if B4x.stop() > 0 and Tribe.day() >= B4x.stop() and not Tribe.d().flags.has("xem_tiep"): _end()
	else: _quiet_fade(_new_day)
func _end() -> void:  # hết bản thử: không sang ngày, không còn lối đi tự do
	if Story.rule("dawn") != null:  # ngày 1 bản mới: màn riêng, không bản đồ có trùm
		var e := StoryEnd.new(); e.on_more = func() -> void: Tribe.d().flags["xem_tiep"] = true; _quiet_fade(tw.morning)
		_show(e); return
	var s: Variant = Late.make("b4x/journey_map_screen"); s.mode = "end"; _show(s)

func _end7() -> void:  # hết chương 1
	var e := StoryEnd.new(); e.on_more = func() -> void: Tribe.d().flags["xem_tiep"] = true; _meet(true)
	_show(e)

## Ngày chuyện: thẻ lên cấp đầu tiên đợi tới lúc yên sau khi dựng chòi, mỗi ngày ấy chỉ một thẻ.
var _card_t: float = 0.0
var _back_t: float = 0.0  # đã ở trong làng bao lâu
func _hold_card() -> bool:
	var k := String(Story.rule("card_after", ""))
	if k == "": return false
	if Tribe.day() > 1: return tw.at != "back" or k != "ve" and Tribe.lv(k) == 0 and tw.cyc.phase == DayCycle.P.DAY and tw.story != null and tw.story.done() and Tribe.affordable(k) or _back_t < 2.2  # ngày 2, 3: thẻ chỉ mở lúc yên trong làng, sau khi đồ đã bay vào chỗ của nó
	return Tribe.lv(k) == 0 or tw.at != "back" or Tribe.d().flags.has("card1") or _card_t < 1.8  # cho nhìn chòi vừa dựng đã, rồi mới mở thẻ

var _night_t: float = 0.0
const PREP := 6.0  # thua trùm rồi chuẩn bị thêm: chừng này giây không xuống đất thì đêm tới
func _auto_night(dt: float) -> void:  # dựng chòi (và chọn thẻ) xong: vài giây sau trời tự tối, khỏi bắt rung chuông
	var q: Dictionary = Story.rule("night_auto", {})
	if tw.night_warn > 0.0 and tw.at != "back" and tw.cyc.phase == DayCycle.P.DAY: tw.warn_off(); tw.mood("day")
	if not q.is_empty() and Tribe.prepping() and tw.cyc.phase == DayCycle.P.MORNING and tw.at == "back" and open == null and not tw._busy and _back_t > PREP:  # trùm còn đó: sáng nay hết việc, trời lại tối
		tw.warn_night(dt, float(q.wait))
		if tw.night_warn >= float(q.wait): tw.ring_bell()
		return
	if q.is_empty() or tw.at != "back" or tw.cyc.phase != DayCycle.P.DAY or String(q.after) != "ve" and Tribe.lv(String(q.after)) == 0 or StoryHome.want_rig() or tw.home and tw.home._busy or open != null or not _wait.is_empty() or tw._busy or Progress.pending_levels > 0 and (Tribe.day() > 1 or not (Tribe.d().flags as Dictionary).has("card1")) or Tribe.day() > 1 and (tw.story == null or not tw.story.done() or _back_t < 3.0): _night_t = 0.0; return
	_night_t += dt
	if _night_t < 1.5: return  # cho nhìn chòi vừa dựng đã
	tw.warn_night(dt, float(q.wait))
	if tw.night_warn >= float(q.wait): _night_t = 0.0; tw.ring_bell()

func _process(dt: float) -> void:
	var nha := String(Story.rule("card_after", "")) if Story.has() else ""
	_card_t = _card_t + dt if nha != "" and tw and is_instance_valid(tw) and tw.at == "back" and not tw._busy and nha != "ve" and Tribe.lv(nha) > 0 else 0.0
	_back_t = _back_t + dt if tw and is_instance_valid(tw) and tw.at == "back" and not tw._busy else 0.0
	if tw and tw.player: _moment(dt); _auto_night(dt)
	_poll -= dt
	if _poll > 0.0 or open != null or tw == null or tw.player == null or tw._busy or not B4x.cal(): return
	_poll = 0.3
	if B4x.on("story") and Tribe.stage() == 1 and Tribe.day() >= 2 and Tribe.day() <= Tribe.last() and Tribe.lv("bench") > 0 and not HudGate.spear(): Progress.unlock_weapons()  # dựng bàn xong là có lao ngay, không đợi sáng mai
	if tw.in_fight(): return
	if _wait.is_empty() and _unlock(): return
	if Progress.pending_levels > 0: _try_level()

func _unlock() -> bool:  # món mới hoặc công trình mới của ba ngày đầu: mỗi thứ một cảnh, đúng một lần
	if not HudGate.young() or tw.at != "back" or not tw.cyc.phase in [DayCycle.P.MORNING, DayCycle.P.DAY]: return false  # không đợi đứng yên: dựng bàn xong chạy thẳng xuống đất thì lao vẫn phải ở trên tay
	var id := ""
	if HudGate.spear() and not HudGate.seen("lao"): id = "spear"; HudGate.see("lao"); HudGate.see("b:bench")
	else:
		for b: String in Data.buildings.items:
			if Tribe.lv(b) > 0 and not HudGate.seen("b:" + b) and not (b == "bench" and Tribe.day() <= 2): id = b; HudGate.see("b:" + b); break
	if id == "": return false
	if id == "spear" and Story.has() and Story.day().get("steps", []).any(func(q: Dictionary) -> bool: return q.type == "break"): Progress.carry_at("stone", "spear")  # hôm nay có tường phải phá bằng lao: cầm sẵn, đổi lại được
	if teach: teach.made(id)
	return false

var sky: SkyShift
const DAWN := 1.9  # giây ngắm trăng lặn, nắng lên trước khi bảng kết quả đêm hiện
func _dawn(win: bool, bn: bool) -> void:
	tw._busy = true; var d := create_tween(); d.tween_interval(DAWN); d.tween_callback(func() -> void:
		if win and not bn and Story.rule("dawn") != null:  # ngày chuyện: dân reo, Cụ đứng dậy đi tiếp rồi mới tới bảng kết quả
			bub.clear()  # lời đêm qua không được lọt sang sáng nay
			var s := StoryDawn.new(); tw.add_child(s); s.play(tw, func() -> void: tw._busy = false; _later(_night.bind(win, bn)))
		else: tw._busy = false; _later(_night.bind(win, bn)))

func _later(cb: Callable) -> void:
	if open == null and not _hold: cb.call()
	else: _wait.append(cb)

func _try_level() -> void:
	if _hold: return
	if open == null and not _wait.is_empty():
		(_wait.pop_front() as Callable).call()
		return
	if B4x.on("quiet") and tw.in_fight(): return  # đang đánh thì thẻ đợi
	if _hold_card(): return
	var lv := int(Progress.s.level) - Progress.pending_levels + 1
	if Progress.pending_levels > 0 and open == null and not world.player.health.dead and TraitScreen.turn(lv):
		if Story.rule("card_after", "") != "" and Tribe.day() == 1: Tribe.d().flags["card1"] = true
		var s: Variant = Late.make("b4x/trait_screen"); s.level = lv; _show(s); return
	super()

func _say(lines: Array, then: Callable) -> void:
	_later(func() -> void: var s := TurtleTalk.new(); s.lines = lines; s.then = then; _show(s))

func _route() -> void:
	var s: Variant = Late.make("turtle/route_screen"); s.on_pick = (func(id: String) -> void: Tribe.d().route = id; tw.leave()); _show(s)

func _hunter() -> void:
	var s: Variant = Late.make("turtle/hunter_screen"); s.on_pick = (func(id: String) -> void: tw.pick_hunter(id); tw.leave.call_deferred()); _show(s)  # hỏi lúc đang xuống đất nên chọn xong là đi luôn
func _nest() -> void:
	var s: Variant = Late.make("turtle/nest_screen"); s.on_pick = tw.keep_nest; _show(s)

func ad(place: String, cb: Callable) -> void:  # xem quảng cáo nhận thưởng: mỗi chỗ một lần một ngày, bỏ qua cũng không thiệt
	if not Tribe.ad_ok(place): return
	if Tribe.no_ads(): Tribe.ad_used(place); cb.call(); return
	Services.show_rewarded(place); var got: bool = await Services.reward_ready
	if got: Tribe.ad_used(place); cb.call(); Services.track("ad", {"place": place})

func _night(win: bool, bn: bool) -> void:
	if win and not bn and Story.rule("dawn") != null and B4x.stop() > 0 and Tribe.day() >= B4x.stop() and not Tribe.d().flags.has("xem_tiep"): _end(); return  # chỉ một lớp sau cảnh sáng: màn hết bản thử, không thêm bảng tổng kết
	if win and not bn and Story.rule("dawn") != null: _quiet_fade(tw.morning); return  # cảnh sáng đã kể việc làm được và nơi kế: vào thẳng ngày mới, không bảng, không bản đồ
	var s: Variant = Late.make("turtle/night_screen"); s.win = win; s.boss = bn; s.day = Tribe.day(); s.tw = tw; s.watch = ad
	s.on_next = (func() -> void: _quiet_fade(tw.retry_boss) if bn and not win else (_after_night() if NightScreen.story_night(bn) else _quiet_fade(_new_day))); s.on_prep = (func() -> void: _quiet_fade(tw.prepare)); _show(s)

func _chapter() -> void:  # cự thú ăn Đá Tim, trùm nói lời cuối, rồi gặp con mới. Hạ Gùm thì chọn cho ở lại hay không
	if Tribe.last_won() == 1 and B4x.cal() and B4x.on("story"):  # lượt mới: Cụ ủ đá rồi trao đi, trùm về với lũ nhỏ; kể bằng cảnh, không thoại
		tw._busy = true; bub.clear(); var s := StoryHeart.new(); tw.add_child(s)
		s.play(tw, func() -> void: tw._busy = false; _later(_end7 if B4x.stop() > 0 and Tribe.day() >= B4x.stop() and not Tribe.d().flags.has("xem_tiep") else _meet.bind(true))); return
	var n := Tribe.last_won(); var K: Dictionary = Data.turtle.talk; tw.mood("morning"); tw.ride.act("eat"); tw.shake(0.4); tw.vfx.ring(TurtleWorld.BACK, 9.0, Color("#37d0c2"))
	_say(K["win" if n == 1 else "win%d" % n], func() -> void:
		if n == 3 and Tribe.want_gum(): _later(_gum)
		elif n == 5: _say(K["end_all" if Tribe.kin() else "end_ours"], _meet.bind(true))
		else: _meet(true))
func _gum() -> void:
	var s: Variant = Late.make("turtle/nest_screen"); s.gum = true; s.on_pick = (func(keep: bool) -> void: Tribe.d().flags["gum"] = "keep" if keep else "chase"; _say(Data.turtle.talk["gum_keep" if keep else "gum_chase"], _meet.bind(true))); _show(s)
func _meet(night: bool) -> void:  # night: vừa qua đêm trùm, gặp xong mới sang ngày. Bản lưu cũ còn vài con chưa gặp thì gặp lần lượt
	var b := Beast.pending()
	if b == "":
		if night: _next_day()
		return
	if not Late.full: WaitScreen.hold(get_tree(), _meet.bind(night)); return
	_later(func() -> void: var s: Variant = Late.make("turtle/chapter_screen"); s.beast = b; s.last = night and Tribe.last_won() == 5; s.on_next = _met.bind(night); _show(s))
func _next_day() -> void: _quiet_fade(tw.morning)
func _quiet_fade(then: Callable) -> void: tw._busy = true; _fade(func() -> void: tw._busy = false; then.call())  # giữ yên tới lúc màn tối hẳn, kẻo làng dọn hai lần, hoặc đang đứng ở lối xuống thì bị đưa xuống đất, mất cả buổi sáng
func _met(night: bool) -> void:
	if Beast.pending() != "": _meet(night)
	elif night: _next_day()
	elif tw.cyc.phase == DayCycle.P.MORNING: Progress.commit()  # đang buổi sáng: TurtleWorld thấy đổi con thì tự dọn làng
func _lay() -> void:
	if not tw.can_rearrange(): tw.hint.emit(TurtleWorld.REARRANGE); return
	var s: Variant = Late.make("turtle/lay_screen"); s.on_done = tw.relay; s.can = tw.can_rearrange; _show(s)

var _first: String = ""  # mở màn thẳng vào tab này; trống là tab đầu tiên, không nhớ tab lần trước
func show_screen(n: String) -> void:
	if open != null or world.player.health.dead or tw._busy:
		return
	if not Late.full and n not in ["settings", "bell"]: WaitScreen.hold(get_tree(), show_screen.bind(n)); return  # gói thứ hai chưa về
	match n:
		"journey", "quests", "map":
			if _has_map(): _map("view")
			else: _show(Late.make("turtle/journey_screen"))
		"hero":
			KitScreen.sub = _first if _first != "" else "wp"; _first = ""; var k: Variant = Late.make("ui/kit_screen"); k.can_trait = tw.at == "back" and tw.cyc.phase in [DayCycle.P.MORNING, DayCycle.P.DAY]; _show(k)
		"skill", "weapon": _first = "wp"; show_screen("hero")
		"tasks": _show(Late.make("turtle/tasks_screen"))
		"event": var ev: Variant = Late.make("turtle/tasks_screen"); ev.view = "event"; _show(ev)
		"offer": _show(Late.make("turtle/offer_screen"))
		"gift", "topup":
			if n == "topup" and bool(Data.shop.sell) and not Tribe.done(): return  # quầy Nạp mở sau trùm đầu; tắt mua gói thì đó là quầy Đổi, mở từ đầu
			_first = "day" if n == "gift" else "pack"; show_screen("shop")
		"profile": _show(Late.make("ui/profile_screen"))
		"turtle":
			var t: Variant = Late.make("turtle/turtle_screen"); t.on_change = tw.dress_turtle; t.on_beast = tw.swap_beast; t.on_lay = (func() -> void: _switch("lay")); t.can_move = tw.can_rearrange(); _show(t)
		"lay": _lay()
		"shop":
			ShopScreen.sub = _first if _first != "" else "day"; _first = ""; var sh: Variant = Late.make("turtle/shop_screen"); sh.watch = ad; sh.on_look = tw.dress_turtle; _show(sh)
		"village", "inventory", "craft":
			var v: Variant = Late.make("turtle/village_screen"); v.on_jobs = (func() -> void: _switch("villager")); v.can_jobs = _can_jobs(); _show(v)
		"villager":
			var s: Variant = Late.make("turtle/villager_screen"); s.on_change = tw._place_bup; s.on_hunt = tw.pick_hunter; s.who = tw.near_who if tw.near_spot == "villager" and tw.near_who != "" else (Tribe.people()[-1] if not Tribe.people().is_empty() else "roc"); _show(s)
		"evolve": _show(Late.make("turtle/evolve_screen"))
		"bell": tw.ring_bell()
		"wait": ad("wait", tw.wait_more)
		_: super(n)
func _can_jobs() -> bool: return Tribe.on("villager") and not Tribe.people().is_empty() and tw.at == "back" and tw.cyc.phase in [DayCycle.P.MORNING, DayCycle.P.DAY]
