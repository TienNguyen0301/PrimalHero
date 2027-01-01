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
	_teach_still(dt)
	if _dodge(p): queue_redraw(); return
	if _hold <= 0.0: say(_line())
	queue_redraw()

func _line() -> String:
	var tw := world as TurtleWorld; var ph := tw.cyc.phase
	if _step == 0:
		if _run > 2.0: _done("move", 1)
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
		if ph == DayCycle.P.DAY and not _tip("bell") and _tip("night") and not tw.guide.goal.has("plot"):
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
	if not (B4x.on("story") and HudGate.young() and HudGate.spear()) or _tip("lift"): lift_on = false; _k_was = k; return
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

func _hand() -> void:
	super()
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
