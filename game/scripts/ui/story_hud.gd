class_name StoryHud
extends RefCounted
## Hai mảnh nhỏ dưới ô ngày: dải chương (một chấm một ngày) và ô việc đang làm của chuyện hôm nay.

class Strip extends Control:
	const H := 76.0
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var n := int(Journey.chapter().get("days", 7)); var at_ := Journey.at(); var st := (size.x - 76.0) / maxi(1, n - 1); var y := 40.0
		if HudGate.young(): n = at_  # ba ngày đầu chỉ vẽ nơi đã qua và nơi hôm nay: không chấm ngày sau, không sừng trùm
		draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.74), 24, 0), Rect2(0, 0, size.x, H))
		for i in n - 1: draw_line(Vector2(38 + st * i, y), Vector2(38 + st * (i + 1), y), Color("#d9c08c") if i + 1 < at_ else Color(1, 1, 1, 0.16), 6.0)
		for i in n:
			var p := Vector2(38 + st * i, y); var d := i + 1
			if d == n and not HudGate.young():  # chấm cuối là sừng trùm
				draw_circle(p, 25, Color("#7a2f27")); draw_texture_rect(Data.icon("tg_horn"), Rect2(p - Vector2(24, 24), Vector2(48, 48)), false)
				if d != at_: continue
			elif d < at_: draw_circle(p, 13, Color("#86b45c"))
			elif d > at_: draw_circle(p, 11, Color("#4a5a52"))
			if d == at_:
				draw_circle(p, 27, Color(UiKit.AMBER, 0.35)); draw_texture_rect(Data.icon(StoryHud.beast_icon()), Rect2(p - Vector2(34, 36), Vector2(68, 68)), false)

static func beast_icon() -> String:
	var id := Beast.id(); return "turtle" if id == "turtle" else "beast_" + id

class Goal extends Control:
	## Ô việc hôm nay: MỘT hình to, chữ ngắn (khoá `word` của việc) và số n/cần. Xong thì nền sáng, dấu tích nảy, giữ một nhịp rồi việc mới trượt vào.
	const ALT_AT := 12.0  # bước kéo dài quá chừng này giây thì mách đường thứ hai
	const IC := 108.0
	const H := 132.0
	const TICK := 0.9
	const INTRO := 1.15   # việc mới: hiện to giữa màn chừng 0,85 giây rồi bay về chỗ cố định
	const FLY := 0.3
	var tw: TurtleWorld
	var step: Dictionary = {}
	var age: float = 0.0
	var slide: float = 1.0  # 0..1 trượt vào
	var tick: float = 0.0   # giây còn hiện dấu tích của bước vừa xong
	var old: Dictionary = {}
	var num: String = ""    # "6/10" khi đang gom
	var intro: float = 0.0  # giây còn lại của màn ra mắt
	var wait: bool = false   # đang có nhịp chuyển buổi giữa màn: việc mới đợi
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func put(s: Dictionary, done: bool = true) -> void:
		if String(s.get("type", "")) == "scene": s = {}  # đang diễn cảnh thì không có việc gì để ghi
		if done and not step.is_empty() and s.get("id", "") != step.get("id", ""): old = step; tick = TICK; Audio.sfx("jingle_mo_khoa", 0.6)
		elif not done: tick = 0.0
		step = s; age = 0.0; slide = 0.0; num = _count(); intro = INTRO if not s.is_empty() else 0.0; queue_redraw()
	func idle() -> bool: return step.is_empty() and tick <= 0.0
	func _count() -> String:
		if step.has("have") and step.has("n"): return "%d/%d" % [int(step.have), int(step.n)] if int(step.n) > 1 else ""  # việc trên lưng tự mang số
		var t := String(step.get("type", ""))
		if not t in ["gather", "rescue", "smash"]: return ""
		var g: Dictionary = tw.goal_now() if tw else {}
		if t == "smash": return "%d/%d" % [int(g.get("have", 0)), int(g.n)] if int(g.get("n", 1)) > 1 else ""
		var have := int(g.get("have", 0)) if g.get("type", "") == ("gather" if t == "gather" else "kill") else 0
		var n := int(step.get("n", g.get("n", 0))) if t == "gather" else (step.get("kinds", []) as Array).size()
		return "%d/%d" % [have, n] if n > 1 else ""
	func _process(dt: float) -> void:
		if not is_visible_in_tree() or idle(): return
		if wait and tick <= 0.0: queue_redraw(); return
		var was := age; age += dt
		if tick > 0.0: tick -= dt; queue_redraw(); return
		if intro > 0.0:
			if tw and tw.player and tw.in_fight(): intro = 0.0  # đang đánh thì không che giữa màn
			intro = maxf(0.0, intro - dt); slide = minf(1.0, slide + dt * 4.0); queue_redraw(); return
		if slide < 1.0: slide = minf(1.0, slide + dt * 4.0); queue_redraw()
		elif age < 2.4 or was < ALT_AT and age >= ALT_AT: queue_redraw()  # việc mới: viền còn thở cho mắt tìm tới
		var n := _count()
		if n != num: num = n; queue_redraw()
	static func icons_of(s: Dictionary) -> Array:
		var l: Array = s.get("pic_tay", []) if s.has("pic_tay") and not HudGate.armed() else s.get("pic", [])
		if l.is_empty() and s.get("pic") is String: l = [s.pic]
		if not l.is_empty(): return l
		match String(s.get("type", "")):
			"gather": return ["stone" if s.get("target", "") == "stone" else "wood"]
			"home": return ["go_village"]
			"reach": return ["boot"]
			"pick": return ["target"]
		return ["quest"]
	static func wrapped(s: String, fs: int, w: float) -> Array:
		var out: Array = []; var line := ""
		for q in s.split(" "):
			var n := q if line == "" else line + " " + q
			if line != "" and UiKit.bold.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w: out.append(line); line = q
			else: line = n
		if line != "": out.append(line)
		return out
	static func word_of(s: Dictionary) -> String: return NoRead.t(String(s.get("word", "")))
	func width_of(s: Dictionary, n: String) -> float:
		var w := 36.0 + IC; var t := word_of(s)
		if t != "": w += 22.0 + UiKit.bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 60).x
		if n != "": w += 26.0 + UiKit.bold.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 52).x
		return maxf(w + 12.0, 200.0)
	func plate() -> Rect2:  # khối đang hiện (toạ độ của ô), nằm giữa
		if idle(): return Rect2()
		var s: Dictionary = old if tick > 0.0 else step
		if s.is_empty(): return Rect2()
		var w := width_of(s, "" if tick > 0.0 else num)
		return Rect2((size.x - w) * 0.5, 0, w, H)
	func _draw() -> void:
		var r := plate()
		if r.size.x <= 0.0 or wait and tick <= 0.0: return
		var done := tick > 0.0; var s: Dictionary = old if done else step
		var out := clampf(tick / 0.22, 0.0, 1.0)  # 1 lúc đang khoe, về 0 là trượt đi
		var k := 1.0 if done else 1.0 - pow(1.0 - slide, 3.0); var a := out if done else k
		var big_ := 0.0 if done else clampf(intro / FLY, 0.0, 1.0)  # 1: đang to giữa màn; về 0: đã ở chỗ cố định
		var x := r.position.x - (1.0 - out) * 260.0 if done else r.position.x
		var z := 1.0 + (0.20 * sin(clampf((TICK - tick) / 0.32, 0.0, 1.0) * PI) if done else 0.0)
		var mid := Vector2(x + r.size.x * 0.5, H * 0.5)
		var shift := Vector2.ZERO
		if big_ > 0.0:
			var e := big_ * big_ * (3.0 - 2.0 * big_); var pop := clampf((INTRO - intro) / 0.22, 0.0, 1.0)
			z = lerpf(1.0, minf(1.6, (size.x - 60.0) / r.size.x), e) * (1.0 + 0.12 * sin(pop * PI)); shift.y = maxf(0.0, get_viewport_rect().size.y * 0.30 - global_position.y) * e; a = pop
		draw_set_transform(mid * (1.0 - z) + shift, 0.0, Vector2(z, z))
		var pulse := 0.5 + 0.5 * sin(age * 7.0); var fresh_ := not done and age < 2.4
		if fresh_: draw_style_box(UiKit.box(Color(1.0, 0.84, 0.4, 0.34 * pulse * a), 52, 0), Rect2(x, 0, r.size.x, H).grow(8.0 + 6.0 * pulse))
		var box := UiKit.box(Color(0.90, 0.98, 0.70, 0.97 * a) if done else Color(0.05, 0.09, 0.07, 0.90 * a), 44, 0); box.set_border_width_all(5); box.border_color = Color(0.36, 0.66, 0.22, a) if done else Color(1.0, 0.84, 0.46, a)
		draw_style_box(box, Rect2(x, 0, r.size.x, H))
		var cx := x + 18.0
		draw_texture_rect(Data.icon(String(icons_of(s)[0])), Rect2(cx, (H - IC) * 0.5, IC, IC), false, Color(1, 1, 1, a)); cx += IC
		var t := word_of(s); var ink := Color(0.10, 0.24, 0.07, a) if done else Color(UiKit.CREAM, a)
		if t != "":
			cx += 22.0
			if not done: draw_string_outline(UiKit.bold, Vector2(cx, H * 0.5 + 21), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 60, 10, Color(0.07, 0.1, 0.09, a))  # chu-thiet-yeu
			draw_string(UiKit.bold, Vector2(cx, H * 0.5 + 21), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 60, ink)  # chu-thiet-yeu
			cx += UiKit.bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 60).x
		if done:  # dấu tích to đè lên hình, bật nảy kèm tia sáng
			var e := clampf((TICK - tick) / 0.28, 0.0, 1.0); var big := 1.0 + 2.2 * pow(e - 1.0, 3.0) + 1.2 * pow(e - 1.0, 2.0); var c := Vector2(x + 18.0 + IC * 0.5, H * 0.5)
			for i in 10:
				var d := Vector2.from_angle(TAU * i / 10.0 + 0.3); draw_line(c + d * (60.0 + 46.0 * e), c + d * (78.0 + 70.0 * e), Color(1.0, 0.88, 0.35, a * (1.0 - clampf((TICK - tick - 0.25) / 0.4, 0.0, 1.0))), 8.0, true)
			draw_circle(c, 56.0 * big, Color(0.25, 0.62, 0.18, a)); draw_texture_rect(Data.icon("check"), Rect2(c - Vector2(52, 52) * big, Vector2(104, 104) * big), false, Color(1, 1, 1, a))
		elif num != "":
			draw_string_outline(UiKit.bold, Vector2(cx + 26, H * 0.5 + 19), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, 10, Color(0.07, 0.1, 0.09, a)); draw_string(UiKit.bold, Vector2(cx + 26, H * 0.5 + 19), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 52, Color("#ffd35a", a))  # chu-thiet-yeu
		draw_set_transform(Vector2.ZERO)
		if alt_on():  # làm mãi chưa xong: còn lối đi vòng
			var b := Rect2((size.x - 148.0) * 0.5, H + 10.0, 148.0, 76.0); draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.66 * a), 24, 0), b)
			draw_texture_rect(Data.icon("retry"), Rect2(b.position + Vector2(10, 10), Vector2(56, 56)), false, Color(1, 1, 1, a)); draw_texture_rect(Data.icon("boot"), Rect2(b.position + Vector2(80, 10), Vector2(56, 56)), false, Color(1, 1, 1, a))
	func alt_on() -> bool: return tick <= 0.0 and age >= ALT_AT and String(step.get("alt", "")) != ""

## Một nhịp chuyển buổi: mặt trời mọc lên hay trăng trượt vào giữa tấm bảng, kèm hai chữ. Không dừng game, không chặn chạm, tự tắt.
class Beat extends Control:
	const SEC := 1.5
	var t: float = SEC
	var night: bool = false
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; visible = false
	func play(n: bool) -> void: night = n; t = 0.0; visible = true; queue_redraw()
	func on() -> bool: return t < SEC
	func _process(dt: float) -> void:
		if not visible: return
		t += dt
		if t >= SEC: visible = false
		queue_redraw()
	func _draw() -> void:
		var s := NoRead.t("Đêm tới!" if night else "Trời sáng!"); var a := clampf(t / 0.16, 0.0, 1.0) * clampf((SEC - t) / 0.28, 0.0, 1.0)
		var tw_ := UiKit.title.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, 92).x if s != "" else 0.0; var w := 250.0 + (tw_ + 40.0 if s != "" else 0.0)
		var k := clampf(t / 0.3, 0.0, 1.0); var z := 1.0 + 2.2 * pow(k - 1.0, 3.0) + 1.2 * pow(k - 1.0, 2.0); var mid := Vector2(size.x * 0.5, 100.0)
		var zk := 0.66 * lerpf(0.6, 1.0, z)  # nhỏ gọn, nằm trên đầu hero
		draw_set_transform(mid * (1.0 - zk), 0.0, Vector2.ONE * zk)
		var x := mid.x - w * 0.5; var bg := Color(0.07, 0.09, 0.22) if night else Color(1.0, 0.86, 0.50); var box := UiKit.box(Color(bg, 0.96 * a), 60, 0); box.set_border_width_all(6); box.border_color = Color(0.66, 0.75, 1.0, a) if night else Color(0.85, 0.48, 0.12, a)
		draw_style_box(box, Rect2(x, 10, w, 180))
		var e := ease(clampf((t - 0.1) / 0.7, 0.0, 1.0), 0.4); var c := Vector2(x + 128.0, 100.0) + (Vector2(-70.0 * (1.0 - e), -14.0 * sin(e * PI)) if night else Vector2(0, 66.0 * (1.0 - e)))
		if night:
			draw_circle(c, 62.0, Color(1.0, 0.95, 0.74, a)); draw_circle(c + Vector2(28, -18), 50.0, Color(bg, a))
			for q: Array in [[Vector2(74, -46), 7.0], [Vector2(62, 44), 5.0], [Vector2(-80, -38), 5.0]]: draw_circle(c + q[0], q[1] * (0.7 + 0.3 * sin(t * 12.0 + q[1])), Color(1, 1, 1, a * e))
		else:
			for i in 10:
				var d := Vector2.from_angle(TAU * i / 10.0 + t * 0.8); draw_line(c + d * 58.0, c + d * (58.0 + 26.0 * e), Color(0.93, 0.48, 0.08, a), 11.0, true)
			draw_circle(c, 48.0, Color(0.96, 0.56, 0.10, a)); draw_circle(c, 38.0, Color(1.0, 0.80, 0.22, a))
		if s != "":
			var at_ := Vector2(x + 240.0, 132.0)
			draw_string_outline(UiKit.title, at_, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 92, 14, Color(0.05, 0.06, 0.12, a) if night else Color(1.0, 0.97, 0.85, a)); draw_string(UiKit.title, at_, s, HORIZONTAL_ALIGNMENT_LEFT, -1, 92, Color(0.86, 0.90, 1.0, a) if night else Color(0.40, 0.18, 0.04, a))  # chu-thiet-yeu
		draw_set_transform(Vector2.ZERO)
