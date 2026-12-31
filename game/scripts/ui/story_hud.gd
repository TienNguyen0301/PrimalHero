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
	const ALT_AT := 12.0  # bước kéo dài quá chừng này giây thì mách đường thứ hai
	var step: Dictionary = {}
	var age: float = 0.0
	var slide: float = 1.0  # 0..1 trượt vào
	var tick: float = 0.0   # giây còn hiện dấu tích của bước vừa xong
	var old: Dictionary = {}
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func put(s: Dictionary) -> void:
		if String(s.get("type", "")) == "scene": s = {}  # đang diễn cảnh thì không có việc gì để ghi
		if not step.is_empty() and s.get("id", "") != step.get("id", ""): old = step; tick = 0.9; Audio.sfx("ui_bam", 0.5)
		step = s; age = 0.0; slide = 0.0; queue_redraw()
	func idle() -> bool: return step.is_empty() and tick <= 0.0
	func _process(dt: float) -> void:
		if not is_visible_in_tree() or idle(): return
		var was := age; age += dt
		if tick > 0.0: tick -= dt; queue_redraw()
		elif slide < 1.0: slide = minf(1.0, slide + dt * 4.0); queue_redraw()
		elif was < ALT_AT and age >= ALT_AT: queue_redraw()
	static func icon_of(s: Dictionary) -> String:
		match String(s.get("type", "")):
			"ambush": return "warn"
			"lure": return "hit"
			"gather": return "stone" if s.get("target", "") == "stone" else "wood"
			"home": return "camp"
			"reach": return "boot"
			"break": return "hit"
			"kill": return "target"
			"pick": return "tg_horn"
		return "quest"
	static func wrapped(s: String, fs: int, w: float) -> Array:
		var out: Array = []; var line := ""
		for q in s.split(" "):
			var n := q if line == "" else line + " " + q
			if line != "" and UiKit.bold.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w: out.append(line); line = q
			else: line = n
		if line != "": out.append(line)
		return out
	func _draw() -> void:
		var done := tick > 0.0; var s: Dictionary = old if done else step
		if s.is_empty(): return
		var w := size.x; var room := w - 112.0; var L := wrapped(String(s.get("text", "")), 32, room); var alt: Array = []
		if not done and age >= ALT_AT and String(s.get("alt", "")) != "": alt = wrapped(String(s.alt), 27, room)
		var h := maxf(96.0, 30.0 + L.size() * 40.0 + alt.size() * 34.0); var k := 1.0 if done else 1.0 - pow(1.0 - slide, 3.0); var a := clampf(tick / 0.25, 0.0, 1.0) if done else k; var x := (1.0 - k) * 90.0
		draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.80 * a), 26, 0), Rect2(x, 0, w, h))
		draw_texture_rect(Data.icon("check" if done else icon_of(s)), Rect2(x + 14, h * 0.5 - 38, 76, 76), false, Color(1, 1, 1, a))
		var y := (h - L.size() * 40.0 - alt.size() * 34.0) * 0.5 + 31.0
		for t: String in L: draw_string(UiKit.bold, Vector2(x + 102, y), t, HORIZONTAL_ALIGNMENT_LEFT, room, 32, Color("#a8ec74", a) if done else Color(UiKit.CREAM, a)); y += 40.0
		for t: String in alt: draw_string(UiKit.semi, Vector2(x + 102, y - 4), t, HORIZONTAL_ALIGNMENT_LEFT, room, 27, Color(UiKit.SOFT, a)); y += 34.0
