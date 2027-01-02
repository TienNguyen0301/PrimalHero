class_name TurtleHud
extends Hud
## HUD chế độ Lưng Rùa: bao đồ hoặc kho, đồng hồ ngày/đêm, máu Lều trưởng, cảnh báo quái ngoài mép màn hình, chữ lớn khi đổi pha.
var tw: TurtleWorld
var _bag: Control
var _tags: Control
var _names: Control
var _pa: float = 0.0  # độ hiện của thanh góp đồ
var _pk: float = 0.0
var _pn: String = ""
var _clock: Control
var _tent: Control
var _edge: Control
var _big: Control
var _big_t: float = 0.0
var _big_a: String = ""
var _big_b: String = ""
var _lost: String = ""

func _new_coach() -> Coach: return TurtleCoach.new()
func _slot_ids() -> Array:
	return [Progress.s.load.stone, Progress.s.load.b1, Progress.s.load.b2]
func _spare(_i: int) -> bool: return Progress.s.weapons.keys().any(func(q: String) -> bool: return not Progress.s.load.values().has(q))  # ô trống vì đã tháo, không phải chưa có đồ

func _ready() -> void:
	tw = world as TurtleWorld; super(); (_gold.get_parent() as Control).visible = false; var sa := UiKit.safe(self)
	_bag = _pane(Control.PRESET_CENTER_RIGHT, -176 - sa.z, -170, 168, 300, _draw_bag); _qbox.visible = false; _qzone.visible = false; _pause.visible = false; _clock = _pane(Control.PRESET_TOP_RIGHT, -440 - sa.z, 192 + sa.y, 424, 64, _draw_clock); _tent = _pane(Control.PRESET_CENTER_TOP, -430, 280 + sa.y, 860, 96, _draw_tent)
	_tags = _pane(Control.PRESET_FULL_RECT, 0, 0, 0, 0, _draw_tags); move_child(_tags, 0); _names = _pane(Control.PRESET_FULL_RECT, 0, 0, 0, 0, _draw_names); move_child(_names, 0); _edge = _pane(Control.PRESET_FULL_RECT, 0, 0, 0, 0, _draw_edge); _big = _pane(Control.PRESET_CENTER_TOP, -520, 480 + sa.y, 1040, 300, _draw_big)
	_boss.offset_top = 388 + sa.y; _boss.offset_bottom = 518 + sa.y; _toasts.offset_top = 640 + sa.y
	_zone(_clock, Rect2(0, 0, 424, 64), "journey"); _act.custom_minimum_size = Vector2(330, 104); _act.grow_horizontal = Control.GROW_DIRECTION_BOTH; _at(_act, -165, -652 - sa.w, 330, 104); _act.add_theme_font_size_override("font_size", 32); _act.add_theme_constant_override("icon_max_width", 60); _card = _pane(Control.PRESET_CENTER_TOP, -400, 640 + sa.y, 800, 176, _draw_card); Progress.loot.connect(_on_loot)
	_slots.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); _at(_slots, -480 - sa.z, -540 - sa.w, 480, 540); _purse = _pane(Control.PRESET_TOP_RIGHT, -440 - sa.z, 40 + sa.y, 424, 144, _draw_purse); _zone(_purse, Rect2(0, 0, 424, 68), "topup"); _zone(_purse, Rect2(0, 76, 424, 68), "village")
	_bottom(sa)
	for i in 2: var ra := SideRail.new(); ra.right = i == 1; ra.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT if i else Control.PRESET_TOP_LEFT); add_child(ra); _at(ra, -136 - sa.z if i else 12 + sa.x, 276 + sa.y, SideRail.W, 0); ra.pick.connect(func(n: String) -> void: open_screen.emit(n)); _rails.append(ra)
	_fly = _pane(Control.PRESET_FULL_RECT, 0, 0, 0, 0, _draw_fly)
	tw.banner.connect(_banner); tw.lost_items.connect(_lost_items)
	if B4x.on("quiet"): note = Notice.View.new(); note.tw = tw; add_child(note)
	if B4x.on("hud"): _grow_ready(sa)

# ---------------- B4X: hàng đợi thông báo ----------------
var note: Notice.View
func toast(t: String, ic: String) -> void:
	if note == null: super(t, ic); return
	if HudGate.young(): _pic_say(t, ic, 2 if ic == "warn" else 1); return
	Notice.say("toast", t, "", ic, 2 if ic == "warn" or t.begins_with("Sắp hoàng hôn") or t.begins_with("Rào vỡ") else 1)
func _banner(a: String, b: String) -> void:
	if note == null: _big_a = a; _big_b = b; _big_t = 2.6; return
	if a.begins_with("Ngày "):  # sáng nào cũng nói đang ở đâu, không nói phải làm gì
		var p := place_name(); var old := tw.told; tw.told = false
		if old: return
		if HudGate.young() and NoRead.on(): Notice.say("pic", "map %d" % Tribe.day(), "", "map", 1); return  # không chữ: cuộn bản đồ và số ngày
		Notice.say("banner", p if p != "" else a, a if p != "" else "", "map", 1); return
	if HudGate.young():  # ba ngày đầu không báo bằng câu: mỗi tin một hình
		if a.begins_with("Hoàng hôn"): Notice.say("pic", "cooldown|go_village", "", "warn", 2)
		elif a.begins_with("Đêm "): return  # đã có nhịp chuyển buổi (trăng trượt + "Đêm tới!")
		elif a.begins_with("Lợn đầu đàn"): Notice.say("pic", "warn|mt_boar", "", "warn", 2)
		elif a.contains(" · Cấp ") or a.begins_with("Đã sửa"): Notice.say("pic", "hammer|check", "", "hammer", 1)
		elif Story.has() and a == String(Story.day().get("place", "")): return  # tên nơi đã báo lúc sáng
		else: _pic_say(a + " " + b, "warn" if a.ends_with("!") else "info", 1)
		return
	if b.begins_with("Gom đồ"): b = ""
	Notice.say("banner", a, b, "info", 2 if a.begins_with("Hoàng hôn") or a.begins_with("Đêm ") or tw.trip != null else 1)
## Một câu thành hàng hình: icon của tin, rồi từng món kèm số đọc từ câu. Không có gì để vẽ thì bỏ luôn tin.
const _THINGS := {"gỗ": "wood", "đá": "stone", "Vỏ Sò": "coin", "Ngọc": "gem", "món": ""}
static var _num_re: RegEx
static func pictures(t: String, ic: String) -> String:
	if _num_re == null: _num_re = RegEx.create_from_string("([+\\-]?\\d+) ?(gỗ|đá|Vỏ Sò|Ngọc|món)")
	var out: Array = []
	for m in _num_re.search_all(t):
		var k: String = _THINGS[m.get_string(2)]
		if k == "": k = ic if not ic in ["info", "quest"] else "bag"
		out.append(k + " " + m.get_string(1))
	if ic in ["info", "quest"]: return "|".join(out)
	if not out.any(func(q: String) -> bool: return q.get_slice(" ", 0) == ic): out.push_front(ic)
	return "|".join(out)
func _pic_say(t: String, ic: String, prio: int) -> void:
	var p := pictures(t, ic)
	if p != "": Notice.say("pic", p, "", ic, prio)
static func place_name() -> String:
	if Story.has(): return String(Story.day().get("place", ""))
	return String(Journey.stop().get("name", "")) if B4x.on("journey") else ""
func _lost_items(n: int, why: String) -> void:
	var b := "Chim cõng về, rơi mất %d món" % n if n > 0 else "Chim cõng về làng"
	if note == null: _big_a = why; _big_b = b; _big_t = 3.4; return
	if HudGate.young(): Notice.say("pic", "go_village|bag -%d" % n if n > 0 else "go_village", "", "go_village", 2); return
	Notice.say("banner", why, b, "warn", 2)

# ---------------- B4X: HUD mọc dần ----------------
var strip: StoryHud.Strip
var goal: StoryHud.Goal
var dusk: StoryHud.Beat
var pop: Control           # "7/10" nảy trên đầu hero khi nhặt đúng thứ đang gom
var pop_text: String = ""  # chữ đang hiện ("" là không), "ok" là đủ rồi
var _gk: String = ""       # thứ đang gom
var _gn: int = 0
var _gv: int = 0
var _gt: float = 0.0
const POP := 1.1
func _count_pop(dt: float) -> void:
	_gt = maxf(0.0, _gt - dt)
	if _gt <= 0.0: pop_text = ""
	if tw.at == "hunt" and tw.story and HudGate.young():
		var s := tw.story.now()
		if String(s.get("type", "")) == "gather" and (String(s.target) != _gk or int(s.n) != _gn): _gk = String(s.target); _gn = int(s.n); _gv = int(tw.story.gathered.get(_gk, 0))
		if _gk != "":
			var v := int(tw.story.gathered.get(_gk, 0))
			if v > _gv:
				_gv = v; _gt = POP; pop_text = "ok" if v >= _gn else "%d/%d" % [v, _gn]
				if v >= _gn: _gt = POP + 0.3; _gk = ""
	_live(pop, pop_text != "")
func _draw_pop() -> void:
	if pop_text == "" or tw.player == null: return
	var age := POP - minf(_gt, POP); var a := clampf(_gt / 0.25, 0.0, 1.0); var z := 1.0 + 0.35 * sin(clampf(age / 0.22, 0.0, 1.0) * PI)
	var at_ := tw.cam.unproject_position(tw.player.global_position + Vector3.UP * 3.0) * (pop.size / get_viewport_rect().size) + Vector2(0, -30.0 * minf(age, 0.6))
	var ic: String = "stone" if _gk == "stone" else "wood"; var done := pop_text == "ok"
	var w := 130.0 if done else 110.0 + UiKit.bold.get_string_size(pop_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 62).x
	pop.draw_set_transform(at_ * (1.0 - z), 0.0, Vector2(z, z))
	pop.draw_style_box(UiKit.box(Color(0.36, 0.70, 0.22, 0.96 * a) if done else Color(0.045, 0.08, 0.065, 0.86 * a), 50, 0), Rect2(at_ - Vector2(w * 0.5, 52), Vector2(w, 100)))
	if done: pop.draw_texture_rect(Data.icon("check"), Rect2(at_ - Vector2(46, 48), Vector2(92, 92)), false, Color(1, 1, 1, a))
	else:
		pop.draw_texture_rect(Data.icon(ic), Rect2(at_ + Vector2(-w * 0.5 + 12, -44), Vector2(84, 84)), false, Color(1, 1, 1, a))
		pop.draw_string(UiKit.bold, at_ + Vector2(-w * 0.5 + 100, 20), pop_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 62, Color("#ffd35a", a))  # chu-thiet-yeu
	pop.draw_set_transform(Vector2.ZERO)
var gear: Button
var _sa := Vector4.ZERO
var _had := {}  # thứ đã hiện ở khung trước: từ ẩn sang hiện thì nảy ra
func _grow_ready(sa: Vector4) -> void:
	_sa = sa
	gear = UiKit.icon_button("gear", func() -> void: open_screen.emit("settings"), 132); gear.name = "gear"; gear.add_theme_constant_override("icon_max_width", 96); add_child(gear); gear.position = Vector2(12 + sa.x, 244 + sa.y); gear.size = Vector2(132, 132); gear.visible = false
	strip = StoryHud.Strip.new(); add_child(strip); strip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); _at(strip, -440 - sa.z, 268 + sa.y, 424, StoryHud.Strip.H); strip.visible = false
	var b := _zone(strip, Rect2(0, -12, 424, 132), "journey"); b.name = "strip_tap"
	goal = StoryHud.Goal.new(); goal.tw = tw; add_child(goal); goal.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); goal.offset_top = 250 + sa.y; goal.offset_bottom = goal.offset_top + 240.0; goal.visible = false
	pop = _pane(Control.PRESET_FULL_RECT, 0, 0, 0, 0, _draw_pop)
	dusk = StoryHud.Beat.new(); add_child(dusk); dusk.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); dusk.offset_top = 470 + sa.y; dusk.offset_bottom = dusk.offset_top + 200.0
	tw.sky_shift.connect(_on_sky)
	if tw.has_signal("night_soon"): tw.connect("night_soon", func(_sec: float) -> void: if HudGate.young(): _soon = true; dusk.play(true))  # "Đêm tới!" báo trước khi trời tối
	move_child(_fly, -1)
	if note: move_child(note, -1)
	tw.story_step.connect(func(s: Dictionary, _i: int, _n: int) -> void: goal.put(s if not s.is_empty() or tw.story == null else _ve(), not String(goal.step.get("id", "")).begins_with("h:")))  # xuống đất từ việc trên lưng: chưa làm gì thì không tích
var _soon: bool = false   # đã báo "Đêm tới!" rồi thì lúc vào đêm không báo lần nữa
func _on_sky(_a: String, b: String, _s: float) -> void:
	if not HudGate.young(): return
	if b == "night" and not _soon: dusk.play(true)
	elif b == "morning": _soon = false; dusk.play(false)
func _naming() -> bool:  # ba ngày đầu: băng tên nơi và ô việc hiện lần lượt, không đè nhau
	if not (HudGate.young() or Story.late()) or note == null: return false
	var ten := func(q: Dictionary) -> bool: return q.get("icon", "") == "map"
	return ten.call(note.now) or not tw.in_fight() and Notice.q.any(ten)
func _ve() -> Dictionary: return {"id": "ve", "type": "home", "word": "Về rùa", "text": String(tw.def.get("after", ""))}
## Trên lưng, ô việc đọc tw.home_goal() (mang lửa vào bếp, dựng chòi, ra cổng). Đổi chỗ đứng giữa lưng và đất thì không tính là "xong việc".
func _home_task() -> void:
	var mine := String(goal.step.get("id", "")).begins_with("h:")
	if tw.at != "back":
		if mine: goal.put({} if tw.story == null else (_ve() if tw.story.done() else tw.story.now()), false)
		return
	var h: Dictionary = tw.call("home_goal") if tw.has_method("home_goal") and tw.cyc.phase in [DayCycle.P.MORNING, DayCycle.P.DAY, DayCycle.P.NIGHT] else {}
	var night := tw.cyc.phase == DayCycle.P.NIGHT
	if h.is_empty():
		if mine: goal.put({}, not night and goal.step.get("pic") != ["go_village"])  # ô "xuống đất" mất đi (đang chuyển cảnh) thì chưa làm gì: không tích; việc trên lưng vừa xong; đêm thì cất lặng lẽ
		return
	var s := h.duplicate(); s.erase("p"); s["id"] = "h:" + String(h.get("word", h.get("pic", ""))); s["pic"] = h.pic if h.get("pic") is Array else [h.get("pic", "quest")]
	if String(goal.step.get("id", "")) != s.id:
		goal.put(s, not night and (mine or goal.step.get("id", "") == "ve"))
		if night: goal.intro = 0.0  # đang đánh đêm: không bày chữ to giữa màn
	elif goal.step != s: goal.step = s; goal.queue_redraw()
func _appear(k: String, c: Control, on: bool) -> void:  # hiện lần đầu thì nảy một cái cho người chơi thấy có thứ mới
	var was: bool = _had.get(k, on); _had[k] = on
	if not on or was: return
	c.pivot_offset = c.size * 0.5; c.scale = Vector2.ONE * 0.3; var t := c.create_tween(); t.tween_property(c, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); Audio.sfx("jingle_mo_khoa", 0.5)
func _grow(dt: float) -> void:
	var young := HudGate.young()
	for i in [2, 3]:
		if young and _sum(i) > 0 and not HudGate.seen("res%d" % i): HudGate.see("res%d" % i); _pp[i] = 1.0
	var fight := tw.in_fight(); var night := tw._night_view(); var any := false
	for q: Array in Screen.TABS_RUA:
		var b := _nav.get_node("tab_" + q[0]) as Button; var on := HudGate.tab(q[0]); any = any or on
		b.visible = on; b.disabled = not on; _appear("tab_" + q[0], b, on)
	_tools.visible = any; _tools.modulate.a = move_toward(_tools.modulate.a, 0.3 if fight else 1.0, dt * 4.0)
	gear.visible = young
	for b: Node in _hp.get_children():
		if b is Button: b.visible = not young  # hồ sơ mở sau ba ngày đầu
	for b: Node in _purse.get_children():
		if b is Button: b.visible = not young
	_purse.offset_bottom = _purse.offset_top + (68.0 if young else 144.0)
	_clock.offset_top = (116.0 if young else 192.0) + _sa.y; _clock.offset_bottom = _clock.offset_top + 64.0
	var ph := tw.cyc.phase
	_clock.visible = not HudGate.lite() or ph == DayCycle.P.DUSK or ph == DayCycle.P.NIGHT or ph == DayCycle.P.DAY and tw.cyc.total > 0.0 and tw.cyc.left <= 30.0  # ngày 1: không đồng hồ đếm ngược cho tới lúc gấp; không giới hạn giờ thì ẩn hẳn
	_tent.offset_top = ((296.0 if _boss.visible else 400.0) if young else 280.0) + _sa.y; _tent.offset_bottom = _tent.offset_top + 96.0
	var y := _clock.offset_bottom + 12.0
	var s := B4x.on("journey") and Tribe.stage() == 1 and not Journey.stops().is_empty() and tw.at == "back" and tw.cyc.phase in [DayCycle.P.MORNING, DayCycle.P.DAY] and not fight and HudGate.tab("journey")
	strip.visible = s; _appear("strip", strip, s)
	for b: Node in _clock.get_children():
		if b is Button: b.visible = not young and not s  # có dải chương thì dải là lối vào bản đồ, khỏi hai nút chồng nhau
	if s: strip.offset_top = y; strip.offset_bottom = y + StoryHud.Strip.H; y += StoryHud.Strip.H + 12.0; strip.queue_redraw()
	_home_task(); _count_pop(get_process_delta_time())
	goal.wait = dusk.on() or _naming()
	if note: note.nhuong = Story.late() and goal.visible and goal.intro > 0.0 and not goal.wait
	goal.visible = (tw.at == "hunt" or String(goal.step.get("id", "")).begins_with("h:") or goal.tick > 0.0) and not goal.idle() and (not night or String(goal.step.get("id", "")).begins_with("h:")) and (young or not _boss.visible)
	if goal.visible:
		var gy := 530.0 + _sa.y if _boss.visible else 250.0 + _sa.y if HudGate.lite() else maxf(y, 250.0 + _sa.y)  # giữa phía trên, ngay dưới thanh máu
		goal.offset_top = gy; goal.offset_bottom = gy + 240.0; goal.modulate.a = 0.85 if fight else 1.0
	for ra in _rails: ra.offset_top = maxf(276.0 + _sa.y, y if s and ra.right else 0.0)
	_bag.modulate.a = 1.0; _side_hud()

## Trong chuyến phụ không có ví, đồng hồ, bao đồ, tab: chỉ máu, ô việc và một nút ra.
var _quit: Button
var _quit_t: float = 0.0
func _side_hud() -> void:
	var on := tw.trip != null
	for c: Control in [_purse, _clock, _bag, _tools]:
		if on: c.visible = false
		elif c == _purse: c.visible = true
	if _quit == null:
		if not on: return
		_quit = UiKit.icon_button("exit", func() -> void:
			if _quit_t > 0.0: _quit_t = 0.0; tw.side_quit()
			else: _quit_t = 2.5, 132); _quit.name = "ra_gieng"; add_child(_quit); _quit.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); _at(_quit, -164 - _sa.z, 44 + _sa.y, 132, 132)
		var l := UiKit.outlined(UiKit.label("Bỏ?", 44, UiKit.AMBER, UiKit.title, true), 12); l.name = "hoi"; l.position = Vector2(-10, 130); l.size = Vector2(152, 60); _quit.add_child(l)  # chu-thiet-yeu: hỏi lại trước khi bỏ chuyến
	_quit.visible = on; _quit_t = maxf(0.0, _quit_t - get_process_delta_time()); (_quit.get_node("hoi") as Label).visible = _quit_t > 0.0; _quit.modulate.a = 1.0 if _quit_t > 0.0 else 0.75; _quit.pivot_offset = Vector2(66, 66); _quit.scale = Vector2.ONE * (1.08 + 0.06 * sin(_quit_t * 12.0) if _quit_t > 0.0 else 1.0)  # đang chờ bấm lần hai thì nút đập

var _purse: Control
var _rails: Array[SideRail] = []
var _rail_t: float = 0.0
func _run_rails(dt: float) -> void:  # chỉ hiện lúc ở làng ban ngày; đi săn và ban đêm thì cất để khỏi vướng
	var on := tw.at == "back" and tw.cyc.phase in [DayCycle.P.MORNING, DayCycle.P.DAY] and Late.full and _coach._step > 0 and not HudGate.young()
	for ra in _rails: ra.visible = on
	_toast_w = 590.0 if on else 720.0  # có hai cột nút thì dòng báo nằm gọn ở giữa
	if on and tw.player and tw.player.is_inside_tree():
		for ra in _rails: ra.modulate.a = move_toward(ra.modulate.a, 0.22 if _under(ra) else 1.0, dt * 5.0)  # có thứ cần nhìn ở dưới thì cột mờ đi, vẫn bấm được
	_rail_t -= dt
	if not on or _rail_t > 0.0: return
	_rail_t = 0.4; _rails[0].show_items([["tasks", "quest", "Nhiệm vụ", Tasks.ready()], ["event", "camp", "Sự kiện", Tasks.nights_ready()]]); var l: Array = []
	var nap := bool(Data.shop.sell) and _mo_nap()
	if nap and Data.shop.packs.any(func(q: Dictionary) -> bool: return q.get("once", false) and not Progress.pack_done(q.id)): l.append(["offer", "pk_starter", "Ưu đãi", 0])
	if nap: l.append(["topup", "pk_gem2", "Nạp ngọc", 0])
	if Progress.gift_ready(): l.append(["gift", "ch_wood", "Quà ngày", 1])
	_rails[1].show_items(l)
func _mo_nap() -> bool: return Tribe.done() or not bool(Data.shop.sell)  # đang bán gói thì hạ trùm đầu rồi mới mời nạp; tắt mua gói thì dấu cộng chỉ sang Đổi
const SMALL := 0.74  # cụm kỹ năng thu nhỏ, nép trên góc phải thanh điều hướng
func _bottom(sa: Vector4) -> void:  # thanh điều hướng như trong các màn, cụm kỹ năng ngồi ngay trên nó
	_tools = Control.new(); _tools.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); var vs := get_viewport_rect().size; var w := minf(Screen.MAX_W, vs.x); _at(_tools, (vs.x - w) * 0.5, -Screen.NAV_H - sa.w, w, Screen.NAV_H); _tools.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_tools)
	_tools.draw.connect(func() -> void: _tools.draw_texture_rect(Data.tex("kit4/nav_slim"), Rect2(0, 0, w, Screen.NAV_H), false)); _nav = Screen.nav(_tools, w, Screen.NAV_H, "", func(n: String) -> void: open_screen.emit(n))
	_new = Control.new(); _new.mouse_filter = Control.MOUSE_FILTER_IGNORE; _new.size = _tools.size; _tools.add_child(_new); _new.draw.connect(_draw_new)
	var c := Vector2(-126 - sa.z, -Screen.NAV_H - 112 - sa.w); var o := Vector2(124.5, 124.5) * N
	_at(_skill, c.x - o.x, c.y - o.y, 285, 289); _skill.pivot_offset = o; _skill.scale = Vector2.ONE * SMALL; _at(_slots, c.x - ARC.x, c.y - ARC.y, 480, 540); _slots.pivot_offset = ARC; _slots.scale = Vector2.ONE * SMALL; joy.lift = 186.0; _taps(c)
func _on_button(p: Vector2) -> bool:  # chạm khung đá, túi đồ hay kẽ giữa các ô kỹ năng cũng không thành cần di chuyển
	return _tools.get_global_rect().has_point(p) or _skills_r().has_point(p) or (_bag.visible and _bag.get_global_rect().has_point(p)) or super(p)
func _skills_r() -> Rect2:  # cả cụm vòng kỹ năng và ba ô vũ khí
	var z := _slots.get_global_transform().get_scale().x; var c := _slots.get_global_transform() * ARC; return Rect2(c - Vector2(282, 282) * z, Vector2(282 + 146, 282 + 146) * z)
func _taps(c: Vector2) -> void:  # vùng chạm của vòng kỹ năng và ba ô vũ khí: chạm là dùng ngay; nút quảng cáo lúc hoàng hôn nằm ngay trên cụm này
	for i in 4:
		var q := ARC if i == 0 else ARC + Vector2.from_angle(deg_to_rad([191.0, 235.0, 279.0][i - 1])) * 216.0; var s := 270.0 if i == 0 else 128.0
		var b := Control.new(); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.name = "tap_%d" % i; b.position = q - Vector2(s, s) * 0.5; b.size = Vector2(s, s); b.set_meta("k", 1.0); b.set_meta("ok", true); _slots.add_child(b); _tap.append(b)
		b.draw.connect(func() -> void:  # quầng nháy báo đã chạm: vàng là tung được, xám là đang hồi
			var k: float = b.get_meta("k"); var ok: bool = b.get_meta("ok")
			if k < 1.0: b.draw_arc(b.size * 0.5, s * (0.44 + 0.16 * k), 0, TAU, 48, Color(UiKit.AMBER if ok else Color("#9aa69e"), 1.0 - k), 12.0 * (1.0 - k) + 2.0, true))
	_ad = UiKit.icon_button("", _on_act, 150); _ad.name = "ad"; _ad.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); add_child(_ad); _at(_ad, -174 - UiKit.safe(self).z, c.y - 400, 158, 178); _ad.visible = false; _ad.draw.connect(_draw_ad)
var _tap: Array[Control] = []
func _input(e: InputEvent) -> void:  # bắt chạm trực tiếp để ngón thứ hai bấm được trong lúc ngón kia đang giữ cần di chuyển
	if e is InputEventScreenTouch and e.pressed and not get_tree().paused and not (_ad.visible and _ad.get_global_rect().has_point(e.position)):
		for i in _tap.size():
			if _tap[i].is_visible_in_tree() and _tap[i].get_global_rect().get_center().distance_to(e.position) < _tap[i].get_global_rect().size.x * 0.5: _use(i); break
	super(e)
func _use(i: int) -> void:
	if world.player == null: return
	var id: String = "" if i == 0 else _slot_ids()[i - 1]
	if i > 0 and not HudGate.slots(): return
	if i > 0 and id == "": open_screen.emit("weapon"); return  # ô trống thì chưa có gì để dùng: mở chỗ gắn vũ khí
	var ok := world.player.use_skill() if i == 0 else world.player.combat.use(id); var b := _tap[i]; b.set_meta("ok", ok); Audio.sfx("ui_bam", 0.7 if ok else 0.35)
	create_tween().tween_method(func(k: float) -> void: b.set_meta("k", k); b.queue_redraw(), 0.0, 1.0, 0.28)
var _ad: Button
func _draw_ad() -> void:  # xem quảng cáo thì rùa chờ thêm: icon nhún nhẹ, dưới là số giây được thêm
	var z := 1.0 + 0.06 * sin(Time.get_ticks_msec() * 0.007); var o := Vector2(79, 70); _ad.draw_circle(o, 78, Color(1.0, 0.80, 0.36, 0.20 + 0.10 * sin(Time.get_ticks_msec() * 0.007)))
	_ad.draw_texture_rect(Data.icon("cooldown" if Tribe.no_ads() else "ad"), Rect2(o - Vector2(66, 66) * z, Vector2(132, 132) * z), false); _ad.draw_style_box(UiKit.box(Color("#b8322a"), 22, 3, UiKit.CREAM, 0), Rect2(24, 128, 110, 46))
	_ad.draw_string(UiKit.bold, Vector2(24, 162), "+20s", HORIZONTAL_ALIGNMENT_CENTER, 110, 32, Color.WHITE)  # chu-thiet-yeu
var _tools: Control
var _nav: HBoxContainer

const ARC := Vector2(307, 311)  # tâm vòng kỹ năng trong khung các ô
func _draw_slots() -> void:  # ba ô đá, bom uốn quanh vòng kỹ năng ở góc phải
	if world.player == null or not HudGate.slots(): return
	var i := 0
	for id: String in _slot_ids():
		var c := ARC + Vector2.from_angle(deg_to_rad([191.0, 235.0, 279.0][i])) * 216.0; i += 1; var own := id != ""; var lv := Progress.sub_lv(id) if own else 0; var col := UiKit.tier_hue(UiKit.WP + Progress.tier(id)) if own else Color("#5c6660")
		_slots.draw_circle(c, 62, Color("#0b1310")); _slots.draw_circle(c, 56, Color("#26352e")); _slots.draw_arc(c, 57, 0, TAU, 40, col, 6, true)
		if not own and _spare(i - 1): _text(_slots, c + Vector2(-60, 16), NoRead.t("Trống"), 120, 28, Color("#8d9a90")); continue
		if not own: _slots.draw_texture_rect(Data.icon("lock"), Rect2(c - Vector2(25, 25), Vector2(50, 50)), false, Color(0.75, 0.78, 0.75)); continue
		_slots.draw_texture_rect(Data.icon(Data.weapon(id).icon), Rect2(c - Vector2(37, 42), Vector2(74, 74)), false)
		var k := clampf(float(world.player.combat.cd.get(id, 0.0)) / Progress.weapon_cd(id), 0, 1)
		if k > 0.02: _slots.draw_arc(c, 57, -PI / 2, -PI / 2 + TAU * k, 32, Color(0.04, 0.07, 0.06, 0.85), 7, true)
		_text(_slots, c + Vector2(-60, 56), str(lv), 120, 38, UiKit.AMBER)

## Bốn món ở góc phải trên, hai hàng: Vỏ Sò, Ngọc, gỗ, đá (trong kho cộng với đang vác). Nhặt được gì thì món đó bay từ hero lên đúng ô, tới nơi số mới tăng và nảy một nhịp.
const RES := ["gold", "gem", "wood", "stone"]
const FLY := 0.62
var _pn2: Array = []
var _pp: Array = [0.0, 0.0, 0.0, 0.0]
var _fly: Control
var _air: Array = []  # [món, số lượng, tuổi, điểm xuất phát, điểm uốn]
func _sum(i: int) -> int: return Progress.have(RES[i]) + (int(tw.bag[RES[i]]) if i > 1 else 0)
func _shown(i: int) -> int: return maxi(0, _sum(i) - _air.reduce(func(a: int, q: Array) -> int: return a + (int(q[1]) if q[0] == i else 0), 0))
var _vw: Array = [-1.0, -1.0, -1.0, -1.0]  # số đang hiện: tiêu tiền thì tụt dần, nhặt thêm thì đã có hình bay lên lo
func _drain(dt: float) -> void:
	for i in 4: var to := float(_shown(i)); _vw[i] = to if _vw[i] < 0.0 or to >= _vw[i] else move_toward(_vw[i], to, dt * maxf(12.0, (_vw[i] - to) * 5.0))
func _spot_of(i: int) -> Vector2: return Vector2(12.0 + 216.0 * (i % 2), 5.0 + 76.0 * (0.0 if HudGate.young() else floorf(i / 2.0)))  # ba ngày đầu không có Vỏ Sò, Ngọc: gỗ đá lên hàng trên
func _draw_purse() -> void:
	for i in 4:
		if not HudGate.res(i) or HudGate.first() and _sum(i) == 0: continue
		var o := _spot_of(i); _chip(_purse, Rect2(o - Vector2(12, 5), Vector2(208, 68)))
		if float(_pp[i]) > 0.05: _purse.draw_circle(o + Vector2(30, 30), 44, Color(1.0, 0.86, 0.45, 0.45 * float(_pp[i])))
		_purse.draw_texture_rect(Data.icon(Data.RES_ICON[RES[i]]), Rect2(o, Vector2(58, 58)).grow(10.0 * float(_pp[i])), false); var t := _short(ceili(_vw[i])); var fs := 38
		while UiKit.bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > (84.0 if i < 2 else 126.0): fs -= 1
		_num(_purse, o.x + 66, o.y + 42, t, fs, UiKit.CREAM.lerp(Color("#ffe27a"), float(_pp[i])))
		if i < 2 and _mo_nap(): UiKit.plus(_purse, Vector2(216.0 * (i % 2) + 183.0, o.y + 29), 18.0)  # chỉ Vỏ Sò và Ngọc nạp được

func _toss(i: int, n: int) -> void:  # n món vừa có: tối đa 5 hình, dồn dập quá thì gộp vào hình đang bay
	if tw.player == null or not tw.player.is_inside_tree() or not HudGate.res(i): _pp[i] = 1.0; return
	var z := _fly.size / get_viewport_rect().size; var from := tw.cam.unproject_position(tw.player.global_position + Vector3.UP * 1.3) * z
	if _over(): from = Screen.tap * z  # nhận quà trong thẻ nổi: bay ra từ chỗ vừa bấm
	var k := mini(n, 5)
	if _air.size() + k > 18:
		for q: Array in _air:
			if q[0] == i: q[1] += n; return
		k = 1
	for j in k:
		var a := from + Vector2(randf_range(-46, 46), randf_range(-34, 20)); var b := _purse.position + _spot_of(i) + Vector2(30, 30)
		_air.append([i, n / k + (1 if j < n % k else 0), -0.055 * j, a, a.lerp(b, 0.35) + Vector2(randf_range(-190, 60), randf_range(-60, 90))])
func _over() -> bool: return get_parent().get_children().any(func(c: Node) -> bool: return c is Screen and not c.is_queued_for_deletion())  # đang có thẻ nổi hay màn khác mở
func _run_air(dt: float) -> void:
	var up := (not _air.is_empty() or _pp.any(func(k: float) -> bool: return k > 0.05)) and _over(); _purse.z_index = 40 if up else 0; _fly.z_index = 50 if up else 0  # có thẻ đang che thì ô tiền và hình bay nổi lên trên, không bị khuất
	for q: Array in _air.duplicate():
		q[2] += dt
		if q[2] >= FLY: _air.erase(q); _pp[q[0]] = 1.0
func _draw_fly() -> void:
	for q: Array in _air:
		if q[2] < 0.0: continue
		var b := _purse.position + _spot_of(q[0]) + Vector2(30, 30); var tex := Data.icon(Data.RES_ICON[RES[q[0]]])
		for g in 4:  # hình chính và ba bóng mờ kéo sau
			var t := clampf((float(q[2]) - 0.028 * (3 - g)) / FLY, 0.0, 1.0); var e := t * t * (1.6 - 0.6 * t); var p := (q[3] as Vector2).lerp(q[4], e).lerp((q[4] as Vector2).lerp(b, e), e)
			var s := lerpf(92.0, 60.0, e) * (0.55 + 0.15 * g) * minf(1.0, 0.5 + t * 4.0); _fly.draw_texture_rect(tex, Rect2(p - Vector2(s, s) * 0.5, Vector2(s, s)), false, Color(1, 1, 1, [0.14, 0.24, 0.38, 1.0][g]))
static func _short(n: int) -> String:  # 9999, 15k, 15,3k, 240k, 15m; luôn làm tròn xuống để không báo nhiều hơn số thật có
	if n < 10000: return str(n)
	var u := 1000 if n < 1000000 else 1000000; var t := n / (u / 10); return (str(t / 10) if t >= 1000 or t % 10 == 0 else "%d,%d" % [t / 10, t % 10]) + ("k" if u == 1000 else "m")

func _pane(pre: int, x: float, y: float, w: float, h: float, cb: Callable) -> Control:
	var c := Control.new(); c.set_anchors_and_offsets_preset(pre); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(c); c.draw.connect(cb)
	if pre != Control.PRESET_FULL_RECT: _at(c, x, y, w, h)
	return c

func _q() -> void:
	if tw == null or tw.cyc == null: return
	var t := ""; var ic := "quest"; var g := tw.goal_now()
	if tw.at == "back":
		if tw.cyc.phase == DayCycle.P.NIGHT:
			var n := tw.waves.size() + tw.enemies.size(); t = "Hạ %s!" % Tribe.boss_name() if Tribe.boss_night() else "Giữ Lều trưởng, còn %d quái" % n; ic = "camp"
		else: t = tw.guide.goal.get("text", "Xuống đất săn đồ"); ic = "hammer" if tw.guide.goal.has("plot") else "boot"
	elif tw.cyc.phase == DayCycle.P.DUSK: t = "Chạy tới đuôi %s!" % Beast.word(); ic = "warn"
	elif tw.bag_n() >= Tribe.cap(): t = "Bao đầy! Về %s cất đồ" % Beast.word(); ic = "bag"
	elif g.is_empty(): t = tw.def.get("after", ""); ic = "check"
	else:
		t = String(g.text) + ("  %d/%d" % [int(g.have), int(g.n)] if int(g.n) > 1 else ""); ic = {"kill": "target", "gather": "stone" if g.target == "stone" else "wood", "rescue": "paw", "chest": "chest", "heart": "gem", "trader": "ev_trader", "ruin": "ev_ruin", "poi": "target" if g.target == "alpha" else "paw"}.get(g.type, "map")
	if t != _quest.text: _quest.text = NoRead.t(t); _quest.add_theme_font_size_override("font_size", 36 if t.length() < 22 else 30)
	_qicon.texture = Data.icon(ic)

func _spot(k: String) -> void:
	_ad.visible = k == "wait" and not HudGate.young(); _act.visible = k != "" and k != "wait"; _act.text = {"bell": "Vào đêm luôn", "villager": "Nói với " + (Data.turtle.heroes[tw.near_who].name if Data.turtle.heroes.has(tw.near_who) else "dân làng"), "wait": "", "evolve": "Tiến hoá", "": ""}[k]; _act.icon = _moon() if k == "bell" and HudGate.young() else Data.icon({"bell": "bolt", "villager": "hammer", "wait": "cooldown", "evolve": "evolve", "": "info"}[k])  # chu-thiet-yeu
func _on_act() -> void: open_screen.emit(tw.near_spot)
static var _moon_t: Texture2D
static func _moon() -> Texture2D:  # trăng khuyết cùng dáng với đồng hồ ban đêm: nhìn nút là biết bấm vào thì trời tối
	if _moon_t: return _moon_t
	var im := Image.create(96, 96, false, Image.FORMAT_RGBA8)
	for y in 96: for x in 96:
		var q := Vector2(x + 0.5, y + 0.5); var a := clampf(42.5 - q.distance_to(Vector2(46, 50)), 0.0, 1.0) * clampf(q.distance_to(Vector2(67, 35)) - 33.0, 0.0, 1.0)
		im.set_pixel(x, y, Color(0.16, 0.17, 0.36, a))
	_moon_t = ImageTexture.create_from_image(im); return _moon_t

func _plate() -> StyleBoxFlat:
	var s := UiKit.box(Color(0.045, 0.08, 0.065, 0.74), 24, 0, UiKit.CREAM, 0); s.content_margin_left = 24; s.content_margin_right = 24; return s
func _chip(c: Control, r: Rect2, bc: Color = Color("#6f6d70")) -> void:  # nền tối mờ không viền; bc khác mặc định là đang báo gấp
	c.draw_style_box(_plate(), r)
	if bc != Color("#6f6d70"): c.draw_style_box(UiKit.box(Color(0, 0, 0, 0), 24, 5, bc), r)
func _num(c: Control, x: float, y: float, s: String, size_: int, col: Color = UiKit.CREAM) -> void:
	c.draw_string_outline(UiKit.bold, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, 9, Color("#18211e")); c.draw_string(UiKit.bold, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size_, col)  # chu-thiet-yeu

## Bao đồ nằm giữa mép phải: vòng tròn đầy dần theo số món đang vác, đầy thì vệt sáng xoay quanh và nhịp nảy. Trên làng không vác gì nên ẩn.
var _bk: float = 0.0
var _bn: int = 0
var _bp: float = 0.0
func _draw_bag() -> void:
	var dt := get_process_delta_time(); var tm := Time.get_ticks_msec() * 0.001; var hunt := tw.at == "hunt"; var n := tw.bag_n(); var cap := Tribe.cap(); var full := hunt and n >= cap and not HudGate.first()  # ngày 1: đầy thì cứ hiện 30/30, không báo đỏ
	if n > _bn: _bp = 1.0
	_bn = n; _bp = move_toward(_bp, 0.0, dt * 4.0); _bk = lerpf(_bk, clampf(float(n) / maxi(1, cap), 0, 1) if hunt else 0.0, 1.0 - exp(-12.0 * dt)); var o := Vector2(88, 84); var z := 1.0 + 0.14 * _bp + (0.05 * sin(tm * 9.0) if full else 0.0); var col := Color("#ff8a3c") if full else Color("#ffd35a").lerp(Color("#ff8a3c"), 0.0 if HudGate.first() else smoothstep(0.6, 1.0, _bk))
	_bag.draw_circle(o, 78, Color(0.045, 0.08, 0.065, 0.80)); _bag.draw_arc(o, 69, 0, TAU, 56, Color(1, 1, 1, 0.13), 11, true)
	if _bk > 0.01: _bag.draw_arc(o, 69, -PI / 2, -PI / 2 + TAU * _bk, 56, col, 11, true)
	if full:
		for i in 3: var a := tm * 4.2 + i * TAU / 3.0; _bag.draw_arc(o, 69, a, a + 0.62, 12, Color("#fff3c4"), 11, true)
	_bag.draw_texture_rect(Data.icon("bag"), Rect2(o - Vector2(52, 54) * z, Vector2(104, 104) * z), false)
	_mid(o + Vector2(0, 116), "Đầy!" if full and NoRead.t("Đầy!") != "" else "%d/%d" % [n, cap], 42 if full else 38, col if full else UiKit.CREAM)
func _mid(p: Vector2, s: String, fs: int, c: Color) -> void:
	_bag.draw_string_outline(UiKit.bold, p - Vector2(88, 0), s, HORIZONTAL_ALIGNMENT_CENTER, 176, fs, 12, Color("#18211e")); _bag.draw_string(UiKit.bold, p - Vector2(88, 0), s, HORIZONTAL_ALIGNMENT_CENTER, 176, fs, c)  # chu-thiet-yeu

## Ô thời gian một dòng ngay dưới bốn món. Mặt trời hay trăng nằm trong vòng thời gian vơi dần; bên phải là giờ còn lại, ban đêm là số quái còn lại.
func _foes() -> int: return tw.waves.size() + tw.enemies.size()
func _draw_clock() -> void:
	var cy := tw.cyc; var ph := cy.phase; var hot := ph == DayCycle.P.DUSK; var c: Color = [Color("#ffd97a"), Color("#ffc94d"), Color("#ff6a3c"), Color("#9db8ff")][ph]; _chip(_clock, Rect2(0, 0, 424, 64), c if hot else Color("#6f6d70"))
	var o := Vector2(40, 32); var k := 1.0 if cy.total <= 0.0 else clampf(cy.left / cy.total, 0.0, 1.0)
	_clock.draw_arc(o, 24, 0, TAU, 40, Color(1, 1, 1, 0.14), 6, true)
	if k > 0.01: _clock.draw_arc(o, 24, -PI / 2, -PI / 2 + TAU * k, 40, c if k > 0.2 or ph == DayCycle.P.NIGHT else Color("#ff6a3c"), 6, true)
	if ph == DayCycle.P.NIGHT: _clock.draw_circle(o, 14, c); _clock.draw_circle(o + Vector2(7, -5), 11, Color("#111b17"))
	else:
		_clock.draw_circle(o, 8, c)
		for i in 8: var d := Vector2.from_angle(i * TAU / 8); _clock.draw_line(o + d * 11, o + d * 16, c, 3.5)
	var left := ceili(cy.left); var a := "Ngày %d" % Tribe.day(); var b := "Sáng"
	if ph == DayCycle.P.DAY: b = "%d:%02d" % [left / 60, left % 60] if cy.total > 0.0 else ""  # ngày không giới hạn giờ thì không đếm
	elif hot: a = "Hoàng hôn"; b = str(left)
	elif ph == DayCycle.P.NIGHT: a = "Đêm %d" % Tribe.day(); b = "Trùm" if Tribe.boss_night() else "%d quái" % _foes()
	if NoRead.on() and HudGate.young():  # chỉ còn số: ngày, giờ, số quái
		a = str(Tribe.day()) if not hot else ""; b = "" if ph == DayCycle.P.MORNING else (str(_foes()) if ph == DayCycle.P.NIGHT else b)
		if ph == DayCycle.P.NIGHT: _clock.draw_texture_rect(Data.icon("mt_lizard"), Rect2(300, 6, 52, 52), false)
	_num(_clock, 82, 44, a, 34); _num(_clock, 404 - UiKit.bold.get_string_size(b, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x, 44, b, 34, c)

func _draw_tent() -> void:
	if tw.tent == null: return
	var h := tw.tent.health; var k := float(h.hp) / h.max_hp; var w := 430.0 if not tw.fences.is_empty() else 860.0
	_chip(_tent, Rect2(0, 0, w - 8, 84), UiKit.RED if k < 0.35 else Color("#6f6d70")); _tent.draw_texture_rect(Data.icon("camp"), Rect2(8, 4, 76, 76), false); _hbar(Rect2(92, 26, w - 124, 34), k, Color("#62b22f") if k > 0.35 else Color("#d8432f")); _num(_tent, 104, 54, NoRead.t("Lều ") + str(h.hp), 30)
	if tw.fences.is_empty(): return
	var f := tw.fences[0].health; _chip(_tent, Rect2(438, 0, 422, 84)); _tent.draw_texture_rect(Data.icon("shield"), Rect2(446, 4, 76, 76), false); _hbar(Rect2(530, 26, 306, 34), float(f.hp) / f.max_hp, Color("#c8923c")); _num(_tent, 542, 54, NoRead.t("Rào ") + str(f.hp), 30)
func _hbar(r: Rect2, k: float, c: Color) -> void:
	_tent.draw_style_box(UiKit.box(Color("#0b1310"), 14, 0), r)
	if k > 0.0: _tent.draw_style_box(UiKit.box(c, 14, 0), Rect2(r.position, Vector2(maxf(28, r.size.x * k), r.size.y)))

func _clear_x(v: Vector2, w: float) -> float:  # tâm chữ rộng w: ngang tầm cột nút thì đẩy vào cho khỏi chui xuống dưới, chỗ khác chỉ giữ trong màn
	var lo := 8.0; var hi := size.x - 8.0
	for ra in _rails:
		var b := ra.box()
		if ra.visible and v.y + 24.0 > b.position.y and v.y - 70.0 < b.end.y:
			if ra.right: hi = minf(hi, b.position.x - 10.0)
			else: lo = maxf(lo, b.end.x + 10.0)
	return clampf(v.x, lo + w * 0.5, hi - w * 0.5) if hi - lo > w else (lo + hi) * 0.5
func _under(ra: SideRail) -> bool:  # nhân vật hoặc ô đang mở giá nằm dưới cột nút này
	var k := size / get_viewport_rect().size; var b := ra.box().grow(30.0); var l: Array = tw.open_pads(); l.append(tw.player.global_position + Vector3.UP)
	return l.any(func(p: Vector3) -> bool: return b.has_point(tw.cam.unproject_position(p) * k))
func _draw_names() -> void:  # tên và cấp trên đầu từng công trình; sát mép hay dưới cột nút thì nép vào trong
	var k := _names.size / get_viewport_rect().size; var top := 250.0 + UiKit.safe(self).y; var f := UiKit.bold
	var l := tw.names(); l.sort_custom(func(a: Array, b: Array) -> bool: return a[0].z > b[0].z); var had: Array[Rect2] = []
	for q: Array in l:
		var p: Vector3 = q[0]; var v := tw.cam.unproject_position(p) * k; var g := tw.cam.unproject_position(Vector3(p.x, 0.0, p.z)) * k; var m := absf((tw.cam.unproject_position(p + Vector3.RIGHT) * k).x - v.x)
		if tw.cam.is_position_behind(p) or m < 44.0 or g.x < -20.0 or g.x > _names.size.x + 20.0 or g.y < top + 30.0 or v.y > _names.size.y - 250.0: continue  # nhà ra ngoài khung hoặc máy quay đang lùi xa
		var t := NoRead.t(String(q[1])); var u := NoRead.t("Hỏng" if q[3] else ("Cấp %d" % q[2] if q[2] > 0 else "")); var mute := NoRead.on()
		if mute:  # không chữ: nhà hỏng vẫn thấy cái búa
			if q[3]: _names.draw_texture_rect(Data.icon("hammer"), Rect2(v - Vector2(32, 64), Vector2(64, 64)), false)
			continue
		var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x + 12.0
		v.y = maxf(v.y - 6.0, top + (68.0 if u != "" else 34.0)); v.x = _clear_x(v, w)
		var box := Rect2(v.x - w * 0.5, v.y - (66.0 if u != "" else 32.0), w, 66.0 if u != "" else 32.0)
		if had.any(func(r: Rect2) -> bool: return r.intersects(box)): continue  # nhà phía sau bị che tên thì thôi, nhường nhà gần hơn
		had.append(box); var y := v.y - (34.0 if u != "" else 0.0); var o := Vector2(v.x - 300, y)
		_names.draw_string_outline(f, o, t, HORIZONTAL_ALIGNMENT_CENTER, 600, 34, 12, Color(0.07, 0.1, 0.09, 0.9)); _names.draw_string(f, o, t, HORIZONTAL_ALIGNMENT_CENTER, 600, 34, UiKit.CREAM)
		if u != "": o.y += 33.0; _names.draw_string_outline(f, o, u, HORIZONTAL_ALIGNMENT_CENTER, 600, 30, 11, Color(0.07, 0.1, 0.09, 0.9)); _names.draw_string(f, o, u, HORIZONTAL_ALIGNMENT_CENTER, 600, 30, Color("#ff9a7a") if q[3] else Color("#ffd35a"))
	_draw_why()
func _draw_why() -> void:  # ô đất chưa dựng mà hôm nay làng cần: một dòng vì sao ngay trên ô, không chặn gì
	why_box = Rect2()
	if not Story.has() or not B4x.on("hud") or get_tree().get_first_node_in_group("thoai") != null: return  # đang nghe thoại thì không chen thêm chữ
	if not _names.is_in_group("nhan_nha"): _names.add_to_group("nhan_nha")
	var k := _names.size / get_viewport_rect().size
	for id: String in Data.buildings.items:
		var why := Story.why(id)
		if why == "" or Tribe.lv(id) > 0 or not Tribe.shown(id) or not tw.has_plot(id) or tw.pad_id == id: continue  # đang đứng góp đồ thì thanh trên đầu hero nói rồi
		var v := tw.cam.unproject_position(tw.plot_pos(id) + Vector3.UP * WHY_UP) * k  # treo cao hơn bóng công trình, không che ô xây
		if v.y < 420.0 or v.y > _names.size.y - 320.0 or v.x < -80.0 or v.x > _names.size.x + 80.0: continue
		var L := why_icons(id); var w := 24.0
		for q: Array in L: w += 76.0 + (UiKit.bold.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x + 8.0 if q[1] != "" else 0.0)
		var box := Rect2(clampf(v.x - w * 0.5, 10.0, _names.size.x - w - 10.0), v.y - 128.0, w, 92.0); why_box = box
		_names.draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.84), 30, 0), box); _names.draw_colored_polygon(PackedVector2Array([box.position + Vector2(w * 0.5 - 16, 91), box.position + Vector2(w * 0.5 + 16, 91), box.position + Vector2(w * 0.5, 112)]), Color(0.045, 0.08, 0.065, 0.84))
		var x := box.position.x + 14.0
		for q: Array in L:
			_names.draw_texture_rect(Data.icon(q[0]), Rect2(x, box.position.y + 10.0, 72, 72), false); x += 76.0
			if q[1] != "": _names.draw_string(UiKit.bold, Vector2(x, box.position.y + 62.0), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 44, Color("#ffab8c")); x += UiKit.bold.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 44).x + 8.0  # chu-thiet-yeu
## Hình nói thay dòng "vì sao": thiếu đồ thì từng món còn thiếu kèm số, đủ rồi thì búa và thứ công trình này cho.
static func why_icons(id: String) -> Array:
	if not Tribe.affordable(id):
		var l := Tribe.left(id); return l.keys().map(func(r: String) -> Array: return [Data.RES_ICON.get(r, "wood"), str(int(l[r]))])
	return [["hammer", ""], [{"bench": "wp_spear_1", "fence": "shield"}.get(id, "check"), ""]]
const WHY_UP := 2.8
var why_box := Rect2()  # để test biết dòng này đã vẽ
func _draw_tags() -> void:  # đứng trong ô: tên việc và thanh góp đồ trên đầu hero
	if tw.player == null: return
	var id := tw.pad_id if tw.at == "back" else ""; var lk := tw.lock_id if tw.at == "back" and id == "" else ""; var dt := get_process_delta_time(); _pa = move_toward(_pa, 1.0 if id != "" or lk != "" else 0.0, dt * 7.0); _pl = lk != "" or id == "" and _pl
	if lk != "": _pn = "%s · %s" % [Tribe.bld(lk).name, String(Tribe.bld(lk).open_short).replace("\n", " ")]
	if id != "":
		var all := 0; var left := 0; var n := Tribe.need(id); var l := Tribe.left(id)
		for r: String in n: all += int(n[r]); left += int(l.get(r, 0))
		var nm: String = Tribe.bld(id).name; var t := "Sửa " + nm.to_lower() if Tribe.broken(id) else ("Rèn đồ mới" if Tribe.forging(id) else ("Xây " + nm.to_lower() if Tribe.lv(id) == 0 else "%s cấp %d" % [nm, Tribe.lv(id) + 1])); var k := float(all - left) / maxi(1, all)
		_pk = k if t != _pn else lerpf(_pk, k, 1.0 - exp(-14.0 * dt)); _pn = t
	if _pa <= 0.0: return
	var v := tw.cam.unproject_position(tw.player.global_position + Vector3.UP * (2.25 if tw.ham.is_empty() else 3.3)) * (_tags.size / get_viewport_rect().size); var w := 210.0; v.x = _clear_x(v, maxf(w, UiKit.bold.get_string_size(_pn, HORIZONTAL_ALIGNMENT_LEFT, -1, 38).x + 16.0)); var o := v - Vector2(w * 0.5, 17)
	if not _pl: _tags.draw_style_box(UiKit.box(Color(0.05, 0.08, 0.07, 0.92 * _pa), 17, 4, Color(0.05, 0.08, 0.07, _pa)), Rect2(o, Vector2(w, 34)))
	if _pk > 0.01 and not _pl: _tags.draw_style_box(UiKit.box(Color(Color("#7ed957"), _pa), 12, 0), Rect2(o + Vector2(5, 5), Vector2(maxf(24, (w - 10) * _pk), 24)))
	_tags.draw_string_outline(UiKit.bold, Vector2(v.x - 420, o.y - 12), NoRead.t(_pn), HORIZONTAL_ALIGNMENT_CENTER, 840, 38, 12, Color(0.09, 0.13, 0.12, _pa)); _tags.draw_string(UiKit.bold, Vector2(v.x - 420, o.y - 12), NoRead.t(_pn), HORIZONTAL_ALIGNMENT_CENTER, 840, 38, Color(UiKit.CREAM, _pa))

var _pl: bool = false
func _draw_combo() -> void:  # chuỗi hạ quái: số to dần, rung theo từng con
	if tw.combo != _cn: _cn = tw.combo; _cp = 1.0 if _cn > 1 else 0.0
	_cp = maxf(0.0, _cp - get_process_delta_time() * 5.0)
	if tw.combo < 2 or tw.combo_t <= 0.0: return
	var a := clampf(tw.combo_t / 0.5, 0, 1); var fs := int((76 + mini(tw.combo, 12) * 5) * (1.0 + _cp * 0.35)); var c := Color("#ffd35a").lerp(Color("#ff5a3c"), clampf((tw.combo - 2) / 10.0, 0, 1)); var o := Vector2(_edge.size.x - 330, 560)
	_edge.draw_string_outline(UiKit.title, o, "x%d" % tw.combo, HORIZONTAL_ALIGNMENT_CENTER, 300, fs, 26, Color(0.09, 0.13, 0.12, a)); _edge.draw_string(UiKit.title, o, "x%d" % tw.combo, HORIZONTAL_ALIGNMENT_CENTER, 300, fs, Color(c, a))
	_edge.draw_style_box(UiKit.box(Color(0.05, 0.08, 0.07, 0.8 * a), 8, 0), Rect2(o + Vector2(80, 22), Vector2(140, 14))); _edge.draw_style_box(UiKit.box(Color(c, a), 6, 0), Rect2(o + Vector2(82, 24), Vector2(136 * clampf(tw.combo_t / 2.6, 0.08, 1), 10)))
var _cn: int = 0
var _cp: float = 0.0

func _draw_edge() -> void:  # quái đang leo hoặc ở ngoài khung: tam giác đỏ ở mép, phía nó tới
	_draw_combo()
	if not tw._night_view(): return
	var s := _edge.size; var beat := 0.7 + 0.3 * sin(Time.get_ticks_msec() * 0.012); var k := s / get_viewport_rect().size
	for e in tw.enemies:
		if not is_instance_valid(e) or e.health.dead: continue
		var q := e.global_position + Vector3.UP; var up: bool = e.get("_climb") != null and float(e.get("_climb")) > 0.0; var v := tw.cam.unproject_position(Vector3(q.x, maxf(q.y, 0.6), q.z)) * k; var inn := Rect2(Vector2(50, 480), s - Vector2(100, 800)).has_point(v)
		if inn and not up: continue
		var p := v.clamp(Vector2(64, 520), s - Vector2(64, 350)); var o := (v - s * 0.5).normalized() if not inn else Vector2(signf(v.x - s.x * 0.5), 0); var n := Vector2(-o.y, o.x); var c := Color(1.0, 0.29, 0.21, beat)
		if inn: p = v + Vector2(0, -70)
		if inn: o = Vector2(0, 1); n = Vector2(1, 0)
		_edge.draw_colored_polygon(PackedVector2Array([p + o * 44, p - o * 20 + n * 36, p - o * 20 - n * 36]), Color(0.08, 0.05, 0.04, beat)); _edge.draw_colored_polygon(PackedVector2Array([p + o * 32, p - o * 13 + n * 25, p - o * 13 - n * 25]), c)

var _card: Control
var _new: Control
var _loot: Array = []
var _card_t: float = 0.0
const CAM := ["hú cưỡi mới", "Đồ cho cự thú", "Skin mới", "đã về làng", "ô đất"]
func _on_loot(ic: String, a: String, b: String, c: Color) -> void:
	if note:
		if HudGate.young() and a.begins_with("Vũ khí mới"): return  # ba ngày đầu có cảnh nhận món riêng
		if HudGate.young(): _pic_say(a + " " + b, ic, 1); Audio.buzz(25); return
		if Story.late():  # chương 2 tới 5: tin nhận đồ chỉ còn hình và số; thú, đồ cự thú, trang phục mới thì có dấu trên tab
			for q: String in CAM: if a.contains(q): return
			_pic_say(a + " " + b if not b.contains("cấp 10") else a, ic, 1); Audio.buzz(25); return
		Notice.say("loot", a, b, ic, 1, c); Audio.buzz(25); return
	_loot.append([ic, a, b, c])
	if _loot.size() == 1: _card_t = 0.0; Audio.sfx("jingle_mo_khoa", 0.7); Audio.buzz(25)

func _draw_card() -> void:  # thẻ nhặt được đồ: trượt vào, đứng 2 giây, nhường chỗ thẻ sau
	if _loot.is_empty(): return
	if _big_t > 0.0: _card_t = 0.0; return  # chờ chữ lớn giữa màn tắt rồi mới hiện thẻ, khỏi đè nhau
	_card_t += get_process_delta_time(); var q: Array = _loot[0]; var life := 2.4 if _loot.size() < 3 else 1.5; var k := clampf(_card_t / 0.22, 0, 1); var a := clampf((life - _card_t) / 0.25, 0, 1); var s := 1.0 + (0.0 if _rails[0].visible else 0.18) * (1.0 - k)
	if _card_t >= life:
		_loot.pop_front(); _card_t = 0.0
		if not _loot.is_empty(): Audio.sfx("jingle_mo_khoa", 0.7)
		return
	var c: Color = q[3]; a *= k; _card.draw_set_transform(Vector2(400, 88) * (1.0 - s), 0.0, Vector2(s, s)); _card.draw_style_box(UiKit.box(Color(0.06, 0.095, 0.08, 0.94 * a), 34, 6, Color(c, a)), Rect2(0, 0, 800, 176))
	_card.draw_circle(Vector2(98, 88), 74, Color(c, 0.22 * a)); _card.draw_texture_rect(Data.icon(q[0]), Rect2(24, 14, 148, 148), false, Color(1, 1, 1, a)); var fs := 46
	while fs > 30 and UiKit.title.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 590: fs -= 2
	_card.draw_string(UiKit.title, Vector2(192, 78), NoRead.t(q[1]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(c, a)); fs = 32
	while fs > 22 and UiKit.semi.get_string_size(q[2], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > 590: fs -= 1
	_card.draw_string(UiKit.semi, Vector2(192, 130), NoRead.t(q[2]), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(UiKit.CREAM, a))

func _cham() -> Array:  # chấm đỏ trên thanh điều hướng: [tab, chữ], chữ rỗng là không có. Nhân vật đang đếm đồ mới thì giữ số, không chồng thêm "!"
	var n := int(Progress.s.news) + int(Progress.s.sp)
	var l := [["hero", str(mini(n, 9)) if n > 0 else ("!" if KitScreen.moi_thu() else "")], ["turtle", "!" if Progress.tg_ready() > 0 else ""], ["shop", "!" if Progress.gift_ready() else ""]]
	return l.filter(func(q: Array) -> bool: return HudGate.tab(q[0]))
func _draw_new() -> void:  # chấm đỏ: có đồ mới, còn điểm kỹ năng hay vừa được dạy dấu chân; Cụ Rùa có đồ gắn được; cửa hàng còn quà miễn phí
	for k: Array in _cham():
		if k[1] != "": var b: Control = _nav.get_node("tab_" + k[0]); _dot(_nav.position + b.position + Vector2(b.size.x - 22, 14), k[1])
func _dot(p: Vector2, t: String) -> void:
	var s := 25.0 + 2.0 * sin(Time.get_ticks_msec() * 0.006); _new.draw_circle(p, s + 4, UiKit.CREAM); _new.draw_circle(p, s, UiKit.RED); _new.draw_string(UiKit.bold, p + Vector2(-32, 13), t, HORIZONTAL_ALIGNMENT_CENTER, 64, 36, Color.WHITE)  # chu-thiet-yeu

func _draw_big() -> void:
	if _big_t <= 0.0: return
	var a := clampf(_big_t / 0.4, 0, 1); var y := 130.0; var fs := 118
	var mw := 740.0 if not _rails.is_empty() and _rails[0].visible else 1000.0; var fb := 44  # có hai cột nút thì chữ thu nhỏ cho lọt vào giữa
	while fs > 48 and UiKit.title.get_string_size(_big_a, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > mw: fs -= 4
	while fb > 28 and UiKit.bold.get_string_size(_big_b, HORIZONTAL_ALIGNMENT_LEFT, -1, fb).x > mw: fb -= 2
	_big.draw_string_outline(UiKit.title, Vector2(0, y), NoRead.t(_big_a), HORIZONTAL_ALIGNMENT_CENTER, 1040, fs, 30, Color(0.09, 0.13, 0.12, a)); _big.draw_string(UiKit.title, Vector2(0, y), NoRead.t(_big_a), HORIZONTAL_ALIGNMENT_CENTER, 1040, fs, Color(UiKit.AMBER, a))
	_big.draw_string_outline(UiKit.bold, Vector2(0, y + 66), NoRead.t(_big_b), HORIZONTAL_ALIGNMENT_CENTER, 1040, fb, 16, Color(0.09, 0.13, 0.12, a)); _big.draw_string(UiKit.bold, Vector2(0, y + 66), NoRead.t(_big_b), HORIZONTAL_ALIGNMENT_CENTER, 1040, fb, Color(UiKit.CREAM, a))

func _process(dt: float) -> void:
	super(dt); _big_t -= dt; _coach.modulate.a = 0.0 if _big_t > 0.0 and _coach._step > 0 and tw.at == "back" else 1.0; _tent.visible = tw._night_view(); var sy := UiKit.safe(self).y; var cy := (620.0 if _boss.visible else (480.0 if _tent.visible else 380.0)) + sy; _card.offset_top = cy; _card.offset_bottom = cy + 176; _toasts.offset_top = maxf((640.0 if _big_t <= 0.0 or _boss.visible else 760.0) + sy, 0.0 if _loot.is_empty() else cy + 196.0)
	var hunt := tw.at == "hunt"; var n := tw.bag_n(); var cap := Tribe.cap(); var c := tw.cyc; var move := hunt and n >= cap or _bp > 0.0 or n > _bn or absf(_bk - (clampf(float(n) / maxi(1, cap), 0, 1) if hunt else 0.0)) > 0.002
	var have: Array = [_sum(0), _sum(1), _sum(2), _sum(3)]; _run_air(dt); _run_rails(dt); _ad.queue_redraw(); _bag.visible = hunt and not (HudGate.lite() and tw.bag_n() == 0)  # ngày 1: chưa có gì trong bao thì chưa bày ba lô
	for i in 4:
		_pp[i] = 0.0 if _pp[i] < 0.01 else _pp[i] * exp(-9.0 * dt)
		if not _pn2.is_empty() and have[i] > _pn2[i]: _toss(i, have[i] - _pn2[i])
	_pn2 = have; _drain(dt); if strip: _grow(dt)
	if note: note.top = (500.0 if _boss.visible or _tent.visible else 440.0) + sy + (100.0 if goal and goal.visible else 0.0) + (230.0 if dusk and dusk.on() else 0.0)
	if (_coach as TurtleCoach).teach: joy.hint = false  # đang diễn bàn tay kéo thì thôi vòng cần mờ, khỏi hai cái cần
	_paint(_purse, _vw.map(func(v: float) -> int: return ceili(v)) + _pp + [_mo_nap(), HudGate.young(), HudGate.res(2), HudGate.res(3)]); _paint(_bag, [Engine.get_process_frames()] if move else [hunt, n, cap]); _live(_fly, not _air.is_empty())
	_paint(_clock, [c.phase, ceili(c.left), Tribe.day(), roundi(c.left / c.total * 90.0) if c.total > 0.0 else 0, _foes() if c.phase == DayCycle.P.NIGHT else 0])
	if _tent.visible and tw.tent: _paint(_tent, [tw.tent.health.hp, tw.tent.health.max_hp, tw.fences[0].health.hp if not tw.fences.is_empty() else -1])
	_live(_names, tw.at == "back" and tw.cyc.phase != DayCycle.P.NIGHT); _live(_tags, _pa > 0.0 or tw.at == "back" and (tw.pad_id != "" or tw.lock_id != "")); _live(_edge, tw._night_view() or tw.combo > 1 and tw.combo_t > 0.0 or tw.combo != _cn); _live(_big, _big_t > 0.0); _live(_card, not _loot.is_empty())
	_live(_new, _cham().any(func(k: Array) -> bool: return k[1] != ""))
func _live(c: Control, on: bool) -> void:  # thứ đang chuyển động thì vẽ mỗi khung, tắt rồi thì xoá một lần là thôi
	if on or _was.get(c, true): c.queue_redraw()
	_was[c] = on
