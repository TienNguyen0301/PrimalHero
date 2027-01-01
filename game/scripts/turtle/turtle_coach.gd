class_name TurtleCoach
extends Coach
## Theo dõi người chơi đã làm được việc gì ở chế độ Lưng Rùa. Không hiện chữ hướng dẫn: chỉ có bàn tay kéo mẫu lúc mới vào và mũi tên chỉ đường, còn lại để người chơi tự khám phá.
var _bell_t: float = 0.0
const LIFT_MAX := 3     # hiện nhiều nhất chừng này đợt rồi thôi hẳn
var lift_on: bool = false   # đang hiện bàn tay nhấc khỏi cần
var _lift_linger: float = 0.0
var _lift_gap: float = 9.0
var _k_was: float = 0.0
var _shots_was: int = 0   # số phát đã rời tay: vạch thế tụt mà không có phát nào (dịch chỗ, lên rùa) thì không tính là đã ném
## B4X ngày 1: dạy kéo để chạy. Ở yên tới khi hero thật sự chạy đủ RUN_SEC; đứng không quá IDLE_SEC (ngoài lúc đánh) thì nhắc lại.
const RUN_SEC := 1.5
const IDLE_SEC := 12.0   # đã biết kéo rồi: chỉ nhắc khi đứng thật lâu mà không đánh, không chặt, không nhặt
const AGAIN_SEC := 0.35  # lần nhắc lại: nhúc nhích là cất ngay
var _bag_was: int = 0
var teach: bool = false
var run_t: float = 0.0
var idle_t: float = 0.0
static var touch_: int = -1  # -1 chưa hỏi; 1 máy có cảm ứng; 0 máy bàn (test ghi đè được)
## Không hỏi DisplayServer.is_touchscreen_available(): dự án bật emulate_touch_from_mouse nên nó luôn trả "có", kể cả máy bàn.
static func touch() -> bool:
	if touch_ < 0:
		touch_ = int(JavaScriptBridge.eval("('ontouchstart' in window || navigator.maxTouchPoints > 0) ? 1 : 0")) if OS.has_feature("web") else int(OS.has_feature("mobile"))
	return touch_ == 1
func _day1() -> bool: return B4x.on("story") and HudGate.first()

func _teach_run(dt: float, moved: float) -> void:
	if not _day1(): teach = false; return
	var tw := world as TurtleWorld; var input := tw.player.move_input.length()
	var dark := tw.cyc.phase == DayCycle.P.NIGHT or tw.night_warn > 0.0   # đang báo đêm hay đánh đêm: không bày bàn tay ra giữa
	if _step == 0 and run_t < RUN_SEC: teach = true
	elif dark: teach = false; idle_t = 0.0; return
	if input > 0.3 and (moved > dt * 1.0 or _step != 0): run_t += dt
	if teach:
		idle_t = 0.0
		if run_t >= (RUN_SEC if _step == 0 else AGAIN_SEC):
			teach = false; _ok("keo")
			if _step == 0: _done("move", 1)
		return
	var n := tw.bag_n()
	if n != _bag_was: _bag_was = n; idle_t = 0.0  # đang chặt, đang nhặt: đứng yên là đúng
	idle_t = idle_t + dt if input < 0.1 and not tw.in_fight() and not tw._busy and tw.pad_id == "" else 0.0
	if idle_t > IDLE_SEC: teach = true; run_t = 0.0; idle_t = 0.0

func say(t: String, hold: float = 0.0) -> void:  # giữ nhịp các bước, không hiện chữ
	if t != "": _hold = hold

func _lift() -> float: return 70.0  # đáy màn có thanh điều hướng
func _tip(k: String) -> bool: return Tribe.d().flags.has("tip:" + k)
func _ok(k: String) -> void:
	if not _tip(k): Tribe.d().flags["tip:" + k] = true; Services.track("tutorial_step", {"step_id": k, "result": "done"})

func _process(dt: float) -> void:
	visible = not get_tree().paused
	if not visible or world.player == null:
		return
	var p := world.player.global_position; var d := p.distance_to(_last) if _last != Vector3.ZERO else 0.0; _last = p; _run += d if d < 1.0 else 0.0; _hold = maxf(0.0, _hold - dt)
	_teach_still(dt); _teach_run(dt, d if d < 1.0 else 0.0)
	if _dodge(p): queue_redraw(); return
	if _hold <= 0.0: say(_line())
	queue_redraw()

func _line() -> String:
	var tw := world as TurtleWorld; var ph := tw.cyc.phase
	if _step == 0:
		if _run > 2.0 and not _day1(): _done("move", 1)
		return "Giữ và kéo ngón tay để chạy"
	if ph == DayCycle.P.DUSK:
		return "" if _tip("dusk") else "Chuông reo! Chạy theo mũi tên về đuôi " + Beast.word()
	if ph == DayCycle.P.NIGHT:
		if Tribe.day() == 1: _ok("dusk")
		if tw.night_t > 14.0: _ok("night")
		return "" if _tip("night") else "Lại gần quái, Róc tự đánh. Giữ lều!"
	if tw.at == "back":
		if ph == DayCycle.P.MORNING and tw._in_t > 0.3: _ok("give")
		if not _tip("give") and Tribe.shown("bench") and Tribe.lv("bench") == 0 and Tribe.have_wood(): return "Đứng yên trong ô vàng, gỗ tự bay vào"
		if tw.bag_n() == 0 and not _tip("down"): return "Đi theo mũi tên xuống đuôi " + Beast.word()
		if ph == DayCycle.P.DAY and not HudGate.first() and not _tip("bell") and _tip("night") and not tw.guide.goal.has("plot"):
			_bell_t += get_process_delta_time()
			if _bell_t > 8.0: _ok("bell")
			return "Hết việc thì tới chuông để vào đêm"
		return ""
	_ok("down")
	if int(Progress.s.stats.kills) == 0: return "Lại gần quái là Róc tự đánh"
	if int(tw.bag.wood) > 3: _ok("chop")
	if not _tip("chop"): return "Đứng cạnh cây, Róc tự chặt"
	if Tribe.day() == 1 and not _tip("teal") and tw.cyc.rest() < 32.0:
		_ok("teal"); say("Mũi tên xanh luôn chỉ về rùa", 4.0)
		return "Mũi tên xanh luôn chỉ về rùa"
	if (tw.guide as TurtleGuide).red and not _tip("red"): _ok("red"); say("Mũi tên đỏ: về ngay kẻo trễ!", 3.0); return "Mũi tên đỏ: về ngay kẻo trễ!"
	return ""

## Dạy đứng yên để ném nặng: cầm lao tới gần tường nứt mà vẫn chạy quanh thì hiện bàn tay nhấc khỏi cần. Ném nặng được một lần là thôi.
func _near_wall(tw: TurtleWorld) -> bool:
	if tw.at != "hunt" or tw.story == null or tw.story.terrain == null or tw.story.done(): return false
	var s := tw.story.now()
	if String(s.type) != "break": return false
	var o := tw.story.terrain.find(String(s.into))
	return not o.is_empty() and tw.story.terrain.dist(o, tw.player.global_position) < 8.0

func _teach_still(dt: float) -> void:
	var tw := world as TurtleWorld; var was := lift_on
	var k := Stance.k() if Stance.kind() == "still" else 0.0
	var moving := tw.player.move_input.length() > 0.3
	var shot := tw.player.combat.shots != _shots_was; _shots_was = tw.player.combat.shots
	if not (B4x.on("story") and HudGate.young() and HudGate.spear()) or HudGate.first() or _tip("lift"): lift_on = false; _k_was = k; return
	if shot and _k_was >= 1.0 and k < 0.5 and not moving and tw.at == "hunt" or Story.flag("pha_tuong"): _ok("lift"); lift_on = false; _k_was = k; return  # đã ném nặng được
	_k_was = k
	var want := Stance.kind() == "still" and _near_wall(tw) and moving
	_lift_linger = 1.6 if want else maxf(0.0, _lift_linger - dt)
	lift_on = _lift_linger > 0.0
	_lift_gap = 0.0 if lift_on else _lift_gap + dt
	if lift_on and not was and _gap_long:
		var n := int(Tribe.d().flags.get("tip:lift_n", 0)) + 1
		if n > LIFT_MAX: _ok("lift"); lift_on = false; return
		Tribe.d().flags["tip:lift_n"] = n
	_gap_long = _lift_gap > 4.0
var _gap_long: bool = true

## Bàn tay kéo mẫu của ngày 1: kéo đúng về hướng phải đi, chữ ngắn; máy bàn thêm bốn phím. Đặt ở đáy màn, vướng vòng đích thì dời lên trên.
func _drag_demo() -> void:
	var tw := world as TurtleWorld; var k := size / get_viewport_rect().size
	var me := tw.cam.unproject_position(tw.player.global_position) * k; var dir := Vector2.UP; var aim := Vector2.INF
	var w: Vector3 = (tw.guide as TurtleGuide).way()
	if w != Vector3.INF:
		var d := tw.cam.unproject_position(w) * k - me
		if d.length() > 20.0: dir = d.normalized()
		if tw.guide.goal.has("p"): aim = tw.cam.unproject_position(tw.guide.goal.p) * k
	var pc := not touch(); var c := Vector2(size.x * 0.5 - (230.0 if pc else 0.0), size.y - 440.0 - UiKit.safe(self).w)
	var area := Rect2(70, c.y - 260, size.x - 140, 520)
	if aim != Vector2.INF and area.grow(160.0).has_point(aim): c.y = 720.0 + UiKit.safe(self).y  # đích nằm dưới chân: dời cả cụm lên phía trên
	var t := fmod(Time.get_ticks_msec() / 1500.0, 1.0); var go := smoothstep(0.18, 0.62, t); var a := smoothstep(0.0, 0.1, t) * (1.0 - smoothstep(0.88, 1.0, t)); var o := dir * 125.0 * go
	draw_circle(c, 172.0, Color(0.05, 0.08, 0.07, 0.42))
	draw_texture_rect(Data.tex("kit/joy_base"), Rect2(c - Vector2(150, 150), Vector2(300, 300)), false, Color(1, 1, 1, 0.95))
	for i in 3:  # ba mũi nhọn chạy theo chiều kéo, ngoài vòng cần
		var q := c + dir * (188.0 + i * 42.0); var n := dir.orthogonal() * 30.0; var lit := 0.35 + 0.65 * clampf(1.0 - absf(fmod(t * 2.4, 1.0) * 3.0 - i), 0.0, 1.0)
		draw_polyline(PackedVector2Array([q - dir * 22.0 + n, q, q - dir * 22.0 - n]), Color(0.1, 0.07, 0.02, 0.7 * lit), 22.0, true)
		draw_polyline(PackedVector2Array([q - dir * 22.0 + n, q, q - dir * 22.0 - n]), Color(1.0, 0.84, 0.35, lit), 12.0, true)
	draw_line(c, c + o, Color(1.0, 0.84, 0.35, 0.7 * a), 26.0, true)
	draw_texture_rect(Data.tex("kit/joy_knob"), Rect2(c + o - Vector2(72, 72), Vector2(144, 144)), false)
	draw_texture_rect(Data.tex("kit/hand"), Rect2(c + o + Vector2(-70, -6), Vector2(170, 198)), false, Color(1, 1, 1, maxf(0.25, a)))
	var say_ := NoRead.t("Kéo chuột hoặc W A S D" if pc else "Kéo để chạy")
	if say_ != "":
		var fs := 62; var tw_ := UiKit.bold.get_string_size(say_, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		var y := c.y - 262.0 if dir.y > -0.5 else c.y + 268.0  # kéo lên trên thì chữ xuống dưới, khỏi đè mũi nhọn
		var at_ := Vector2((size.x - tw_) * 0.5, y)
		draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.90), 44, 0), Rect2(at_.x - 34, y - 66, tw_ + 68, 92))
		draw_string(UiKit.bold, at_, say_, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiKit.CREAM)  # chu-thiet-yeu
	if pc:
		var base := Vector2(c.x + 430.0, c.y - 30.0)
		for q: Array in [["W", Vector2(0, -58), dir.y < -0.38], ["A", Vector2(-112, 54), dir.x < -0.38], ["S", Vector2(0, 54), dir.y > 0.38], ["D", Vector2(112, 54), dir.x > 0.38]]:
			var on: bool = q[2]; var p := base + (q[1] as Vector2) + Vector2(0, 6.0 if on and go > 0.05 else 0.0); var r := Rect2(p - Vector2(50, 50), Vector2(100, 100))
			draw_style_box(UiKit.box(Color(0.05, 0.06, 0.05, 0.85), 22, 0), Rect2(r.position + Vector2(0, 10), r.size))
			draw_style_box(UiKit.box(Color("#ffd15a") if on else Color("#e9e2cc"), 22, 0), r)
			draw_string(UiKit.bold, p + Vector2(-50, 20), String(q[0]), HORIZONTAL_ALIGNMENT_CENTER, 100, 56, Color("#2a1d0c"))  # chu-thiet-yeu

func _hand() -> void:
	if _day1():
		if teach: _drag_demo()
	else: super()
	if not lift_on: return
	var joy: Joystick = get_parent().get("joy") if get_parent() else null
	var c := Vector2(196, size.y - 231 - _lift())
	if joy: c = joy._o if joy.finger >= 0 else Vector2(196, joy.size.y - 231 - joy.lift - UiKit.safe(joy).w)
	c = Vector2(clampf(c.x + 330.0, 180.0, size.x - 420.0), clampf(c.y - 190.0, 400.0, size.y - 420.0))
	var t := fmod(Time.get_ticks_msec() / 1700.0, 1.0); var up := smoothstep(0.3, 0.55, t); var o := Vector2(70, -55) * (1.0 - smoothstep(0.3, 0.4, t))
	draw_circle(c, 185.0, Color(0.05, 0.08, 0.07, 0.55))
	draw_texture_rect(Data.tex("kit/joy_base"), Rect2(c - Vector2(150, 150), Vector2(300, 300)), false, Color(1, 1, 1, 0.95)); draw_texture_rect(Data.tex("kit/joy_knob"), Rect2(c + o - Vector2(66, 66), Vector2(132, 132)), false)
	if t > 0.45: draw_arc(c, 118.0, -PI * 0.5, -PI * 0.5 + TAU * clampf((t - 0.45) / 0.45, 0.0, 1.0), 40, UiKit.AMBER, 22.0, true)  # đứng yên thì vạch đầy dần
	var h := c + o + Vector2(-80, -10) + Vector2(40, -210) * up; var s := 1.0 + 0.2 * up
	draw_texture_rect(Data.tex("kit/hand"), Rect2(h, Vector2(180, 210) * s), false)
	if up > 0.05 and t < 0.85:
		for i in 2:  # hai mũi nhọn chỉ lên: nhấc tay ra
			var q := c + Vector2(150, -70 - i * 55 - 30 * up)
			draw_polyline(PackedVector2Array([q + Vector2(-34, 26), q, q + Vector2(34, 26)]), Color(1, 0.95, 0.8, up), 16.0, true)
