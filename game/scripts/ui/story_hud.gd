class_name StoryHud
extends RefCounted
## Hai mảnh nhỏ dưới ô ngày: dải chương (một chấm một ngày) và ô việc đang làm của chuyện hôm nay.

class Strip extends Control:
	const H := 76.0
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func _draw() -> void:
		var n := int(Journey.chapter().get("days", 7)); var at_ := Journey.at(); var st := (size.x - 76.0) / maxi(1, n - 1); var y := 40.0
		draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.74), 24, 0), Rect2(0, 0, size.x, H))
		for i in n - 1: draw_line(Vector2(38 + st * i, y), Vector2(38 + st * (i + 1), y), Color("#d9c08c") if i + 1 < at_ else Color(1, 1, 1, 0.16), 6.0)
		for i in n:
			var p := Vector2(38 + st * i, y); var d := i + 1
			if d == n:  # chấm cuối là sừng trùm
				draw_circle(p, 25, Color("#7a2f27")); draw_texture_rect(Data.icon("tg_horn"), Rect2(p - Vector2(24, 24), Vector2(48, 48)), false)
				if d != at_: continue
			elif d < at_: draw_circle(p, 13, Color("#86b45c"))
			elif d > at_: draw_circle(p, 11, Color("#4a5a52"))
			if d == at_:
				draw_circle(p, 27, Color(UiKit.AMBER, 0.35)); draw_texture_rect(Data.icon(StoryHud.beast_icon()), Rect2(p - Vector2(34, 36), Vector2(68, 68)), false)

static func beast_icon() -> String:
	var id := Beast.id(); return "turtle" if id == "turtle" else "beast_" + id

class Goal extends Control:
	## Ô việc không chữ: hình của bước (mũi tên nhỏ giữa hai hình), số nếu đang gom. Xong thì tích, nảy rồi trượt đi.
	const ALT_AT := 12.0  # bước kéo dài quá chừng này giây thì mách đường thứ hai
	const IC := 92.0
	const H := 116.0
	const TICK := 0.9
	var tw: TurtleWorld
	var step: Dictionary = {}
	var age: float = 0.0
	var slide: float = 1.0  # 0..1 trượt vào
	var tick: float = 0.0   # giây còn hiện dấu tích của bước vừa xong
	var old: Dictionary = {}
	var num: String = ""    # "6/10" khi đang gom
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func put(s: Dictionary) -> void:
		if String(s.get("type", "")) == "scene": s = {}  # đang diễn cảnh thì không có việc gì để ghi
		if not step.is_empty() and s.get("id", "") != step.get("id", ""): old = step; tick = TICK; Audio.sfx("ui_bam", 0.5)
		step = s; age = 0.0; slide = 0.0; num = _count(); queue_redraw()
	func idle() -> bool: return step.is_empty() and tick <= 0.0
	func _count() -> String:
		if step.get("type", "") != "gather": return ""
		var g: Dictionary = tw.goal_now() if tw else {}
		return "%d/%d" % [int(g.get("have", 0)) if g.get("type", "") == "gather" else 0, int(step.get("n", g.get("n", 0)))]
	func _process(dt: float) -> void:
		if not is_visible_in_tree() or idle(): return
		var was := age; age += dt
		if tick > 0.0: tick -= dt; queue_redraw(); return
		if slide < 1.0: slide = minf(1.0, slide + dt * 4.0); queue_redraw()
		elif was < ALT_AT and age >= ALT_AT: queue_redraw()
		var n := _count()
		if n != num: num = n; queue_redraw()
	static func icons_of(s: Dictionary) -> Array:
		var l: Array = s.get("pic_tay", []) if s.has("pic_tay") and not HudGate.armed() else s.get("pic", [])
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
	func width_of(s: Dictionary, n: String) -> float:
		var c := icons_of(s).size()
		return 28.0 + c * IC + (c - 1) * 36.0 + (UiKit.bold.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x + 16.0 if n != "" else 0.0)
	func plate() -> Rect2:  # khối đang hiện (toạ độ của ô), nép mép phải
		if idle(): return Rect2()
		var s: Dictionary = old if tick > 0.0 else step
		if s.is_empty(): return Rect2()
		var w := width_of(s, "" if tick > 0.0 else num)
		return Rect2(size.x - w, 0, w, H)
	func _draw() -> void:
		var r := plate()
		if r.size.x <= 0.0: return
		var done := tick > 0.0; var s: Dictionary = old if done else step
		var k := 1.0 if done else 1.0 - pow(1.0 - slide, 3.0); var a := clampf(tick / 0.25, 0.0, 1.0) if done else k
		var x := r.position.x + ((1.0 - clampf(tick / 0.25, 0.0, 1.0)) * 120.0 if done else (1.0 - k) * 90.0)  # xong thì trượt ra mép, mới thì trượt vào
		var z := 1.0 + (0.16 * sin(clampf((TICK - tick) / 0.3, 0.0, 1.0) * PI) if done else 0.0)
		var mid := Vector2(x + r.size.x * 0.5, H * 0.5); draw_set_transform(mid * (1.0 - z), 0.0, Vector2(z, z))
		draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.76 * a), 30, 0), Rect2(x, 0, r.size.x, H))
		var cx := x + 14.0; var L := icons_of(s)
		for i in L.size():
			if i > 0:
				var c := Vector2(cx + 18.0, H * 0.5); draw_polyline(PackedVector2Array([c + Vector2(-7, -15), c + Vector2(8, 0), c + Vector2(-7, 15)]), Color(UiKit.AMBER, a), 8.0, true); cx += 36.0
			draw_texture_rect(Data.icon(String(L[i])), Rect2(cx, (H - IC) * 0.5, IC, IC), false, Color(1, 1, 1, a * (0.45 if done else 1.0))); cx += IC
		if done: draw_texture_rect(Data.icon("check"), Rect2(mid - Vector2(52, 52), Vector2(104, 104)), false, Color(1, 1, 1, a))
		elif num != "":
			draw_string_outline(UiKit.bold, Vector2(cx + 12, H * 0.5 + 16), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, 10, Color(0.07, 0.1, 0.09, a)); draw_string(UiKit.bold, Vector2(cx + 12, H * 0.5 + 16), num, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color(UiKit.CREAM, a))  # chu-thiet-yeu
		draw_set_transform(Vector2.ZERO)
		if alt_on():  # làm mãi chưa xong: còn lối đi vòng
			var b := Rect2(size.x - 148.0, H + 8.0, 148.0, 76.0); draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.66 * a), 24, 0), b)
			draw_texture_rect(Data.icon("retry"), Rect2(b.position + Vector2(10, 10), Vector2(56, 56)), false, Color(1, 1, 1, a)); draw_texture_rect(Data.icon("boot"), Rect2(b.position + Vector2(80, 10), Vector2(56, 56)), false, Color(1, 1, 1, a))
	func alt_on() -> bool: return tick <= 0.0 and age >= ALT_AT and String(step.get("alt", "")) != ""
