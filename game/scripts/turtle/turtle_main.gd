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
	tw.begin()

var sky: SkyShift
const DAWN := 1.9  # giây ngắm trăng lặn, nắng lên trước khi bảng kết quả đêm hiện
func _dawn(win: bool, bn: bool) -> void:
	tw._busy = true; var d := create_tween(); d.tween_interval(DAWN); d.tween_callback(func() -> void: tw._busy = false; _later(_night.bind(win, bn)))

func _later(cb: Callable) -> void:
	if open == null: cb.call()
	else: _wait.append(cb)

func _try_level() -> void:
	if open == null and not _wait.is_empty():
		(_wait.pop_front() as Callable).call()
		return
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
	var s: Variant = Late.make("turtle/night_screen"); s.win = win; s.boss = bn; s.day = Tribe.day(); s.tw = tw; s.watch = ad
	s.on_next = (func() -> void: _quiet_fade(tw.retry_boss if bn and not win else tw.morning)); s.on_prep = (func() -> void: _quiet_fade(tw.prepare)); _show(s)

func _chapter() -> void:  # cự thú ăn Đá Tim, trùm nói lời cuối, rồi gặp con mới. Hạ Gùm thì chọn cho ở lại hay không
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
		"journey", "quests", "map": _show(Late.make("turtle/journey_screen"))
		"hero": KitScreen.sub = _first if _first != "" else "wp"; _first = ""; _show(Late.make("ui/kit_screen"))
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
