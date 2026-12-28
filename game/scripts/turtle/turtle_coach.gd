class_name TurtleCoach
extends Coach
## Theo dõi người chơi đã làm được việc gì ở chế độ Lưng Rùa. Không hiện chữ hướng dẫn: chỉ có bàn tay kéo mẫu lúc mới vào và mũi tên chỉ đường, còn lại để người chơi tự khám phá.
var _bell_t: float = 0.0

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
	if _dodge(p): return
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
	if Tribe.day() == 1 and not _tip("teal") and tw.cyc.left < 32.0:
		_ok("teal"); say("Mũi tên xanh luôn chỉ về rùa", 4.0)
		return "Mũi tên xanh luôn chỉ về rùa"
	if (tw.guide as TurtleGuide).red and not _tip("red"): _ok("red"); say("Mũi tên đỏ: về ngay kẻo trễ!", 3.0); return "Mũi tên đỏ: về ngay kẻo trễ!"
	return ""
