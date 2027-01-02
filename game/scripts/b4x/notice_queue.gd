class_name Notice
extends RefCounted
## Một hàng đợi cho mọi thông báo: im khi đang đánh, mỗi lúc một khối (chủ: UI).
## Loại: "toast" (một dòng), "banner" (chữ lớn tự mờ), "loot" (thẻ nhận đồ), "pic" (chỉ hình và số: title = "wood +5|stone"). prio 2 trở lên được hiện cả khi đang đánh.
static var q: Array = []
static var view: View  # chỉ có khi B4x.on("quiet"); không có thì rơi về dòng báo cũ

static func say(kind: String, title: String, text: String = "", icon: String = "info", prio: int = 1, color: Color = Color("#ffd35a")) -> void:
	if NoRead.on() and kind != "pic":  # thử không đọc: tin nào còn gọi bằng câu cũng chỉ còn hình và số
		title = TurtleHud.pictures(title + " " + text, icon); text = ""; kind = "pic"
		if title == "": return
	if view == null or not is_instance_valid(view):
		Progress.toast.emit(NoRead.t(title), icon); return
	var m := {"kind": kind, "title": title, "text": text, "icon": icon, "prio": prio, "color": color}
	if _same(view.now, m) or q.any(func(o: Dictionary) -> bool: return _same(o, m)): return
	var i := 0
	while i < q.size() and int(q[i].prio) >= prio: i += 1
	q.insert(i, m)
static func _same(a: Dictionary, b: Dictionary) -> bool: return not a.is_empty() and a.title == b.title and a.text == b.text and (a.kind != "pic" or a.icon == b.icon)

class View extends Control:
	const LIFE := {"banner": 1.2, "toast": 2.2, "loot": 2.4, "pic": 1.8}
	var tw: TurtleWorld
	var now: Dictionary = {}
	var t: float = 0.0
	var top: float = 440.0  # mép trên của khối, HUD đẩy xuống khi phía trên có thanh trùm hay lều
	var maxw: float = 940.0
	var nhuong: bool = false  # ô việc đang hiện to giữa màn: tin thường chờ, trừ băng tên nơi
	func _cho(m: Dictionary, fight: bool) -> bool: return int(m.prio) < 2 and (fight or nhuong and String(m.icon) != "map")

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE; set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	func _enter_tree() -> void: Notice.q = []; Notice.view = self
	func _exit_tree() -> void:
		if Notice.view == self: Notice.view = null; Notice.q = []

	func _process(dt: float) -> void:
		var hold := get_tree().paused; visible = not hold
		if hold: return  # màn khác đang che: đứng yên, không mất tin
		var fight := tw != null and tw.player != null and tw.in_fight()
		if not now.is_empty() and _cho(now, fight):  # trận nổ ra: cất lại đầu hàng, xong trận hiện tiếp
			Notice.q.push_front(now); now = {}; queue_redraw()
		if not now.is_empty():
			t += dt
			if t >= float(LIFE.get(now.kind, 2.2)): now = {}
			queue_redraw()
		if now.is_empty():
			for i in Notice.q.size():
				if _cho(Notice.q[i], fight): continue
				now = Notice.q.pop_at(i); t = 0.0; queue_redraw()
				if now.kind == "loot": Audio.sfx("jingle_mo_khoa", 0.7)
				break

	func rect() -> Rect2:  # khối đang hiện, rỗng là không có gì
		if now.is_empty(): return Rect2()
		var h: float = {"banner": 150.0, "loot": 168.0, "pic": 116.0}.get(now.kind, 96.0)
		var w := minf(maxw, size.x - 40.0) if now.kind != "pic" else _pics(now.title, Vector2.ZERO, 0.0)
		return Rect2((size.x - w) * 0.5, top, w, h)

	func _fit(f: Font, s: String, fs: int, w: float, low: int) -> int:
		while fs > low and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w: fs -= 2
		return fs
	func _line(f: Font, p: Vector2, s: String, w: float, fs: int, c: Color, al: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER, out: int = 0) -> void:
		if out > 0: draw_string_outline(f, p, s, al, w, fs, out, Color(0.07, 0.1, 0.09, c.a * 0.9))  # chu-thiet-yeu
		draw_string(f, p, s, al, w, fs, c)  # chu-thiet-yeu

	func _pics(s: String, p: Vector2, a: float) -> float:  # vẽ hàng hình từ p (a = 0: chỉ đo); trả bề rộng
		var x := 20.0
		for q in s.split("|", false):
			var ic := q.get_slice(" ", 0); var num := q.get_slice(" ", 1) if q.contains(" ") else ""
			if a > 0.0: draw_texture_rect(Data.icon(ic), Rect2(p + Vector2(x, 14), Vector2(88, 88)), false, Color(1, 1, 1, a))
			x += 92.0
			if num != "":
				if a > 0.0: _line(UiKit.bold, p + Vector2(x, 76), num, 300.0, 50, Color(UiKit.CREAM, a), HORIZONTAL_ALIGNMENT_LEFT, 10)
				x += UiKit.bold.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, 50).x + 14.0
			x += 10.0
		return x + 10.0

	func _draw() -> void:
		if now.is_empty(): return
		var life: float = LIFE.get(now.kind, 2.2); var k := clampf(t / 0.18, 0.0, 1.0); var a := k * clampf((life - t) / 0.35, 0.0, 1.0); var r := rect(); r.position.y += (1.0 - k) * -26.0
		var c: Color = now.color
		if now.kind == "pic":
			var z := 1.0 + 0.12 * sin(clampf(t / 0.3, 0.0, 1.0) * PI); var mid := r.get_center(); draw_set_transform(mid * (1.0 - z), 0.0, Vector2(z, z))
			draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.80 * a), 36, 0), r); _pics(now.title, r.position, a); draw_set_transform(Vector2.ZERO)
			return
		if now.kind == "banner":
			var fs := _fit(UiKit.title, now.title, 84, r.size.x, 46)
			_line(UiKit.title, r.position + Vector2(0, 80), now.title, r.size.x, fs, Color(UiKit.AMBER, a), HORIZONTAL_ALIGNMENT_CENTER, 22)
			if now.text != "": _line(UiKit.bold, r.position + Vector2(0, 132), now.text, r.size.x, _fit(UiKit.bold, now.text, 38, r.size.x, 26), Color(UiKit.CREAM, a), HORIZONTAL_ALIGNMENT_CENTER, 12)
			return
		var big: bool = now.kind == "loot"; var ic := 132.0 if big else 68.0; var fs1 := 44 if big else 38; var sub: String = now.text if big else ""
		var room := r.size.x - ic - 90.0
		var lines: Array = [now.title]
		if not big and UiKit.bold.get_string_size(now.title, HORIZONTAL_ALIGNMENT_LEFT, -1, fs1).x > room: lines = _two(now.title, fs1, room)
		var f: Font = UiKit.title if big else UiKit.bold; fs1 = _fit(f, lines[0], fs1, room, 26)
		var used := 0.0
		for s: String in lines: used = maxf(used, f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs1).x)
		if sub != "": used = maxf(used, minf(room, UiKit.semi.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x))
		var w := minf(r.size.x, used + ic + 90.0); var x := (size.x - w) * 0.5
		if lines.size() > 1: r.size.y = 128.0
		draw_style_box(UiKit.box(Color(0.045, 0.08, 0.065, 0.90 * a), 36, 0), Rect2(x, r.position.y, w, r.size.y))
		if big: draw_circle(Vector2(x + 24 + ic * 0.5, r.position.y + r.size.y * 0.5), ic * 0.52, Color(c, 0.22 * a))
		draw_texture_rect(Data.icon(now.icon), Rect2(x + 24, r.position.y + (r.size.y - ic) * 0.5, ic, ic), false, Color(1, 1, 1, a))
		var tx := x + ic + 48.0
		if big:
			_line(f, Vector2(tx, r.position.y + (76.0 if sub != "" else 100.0)), lines[0], room, fs1, Color(c, a), HORIZONTAL_ALIGNMENT_LEFT)
			if sub != "": _line(UiKit.semi, Vector2(tx, r.position.y + 128.0), sub, room, _fit(UiKit.semi, sub, 32, room, 22), Color(UiKit.CREAM, a), HORIZONTAL_ALIGNMENT_LEFT)
			return
		var y := r.position.y + r.size.y * 0.5 + fs1 * 0.36 - (lines.size() - 1) * 24.0
		for s: String in lines: _line(f, Vector2(tx, y), s, room, fs1, Color(UiKit.CREAM, a), HORIZONTAL_ALIGNMENT_LEFT); y += 48.0

	func _two(s: String, fs: int, w: float) -> Array:  # dòng báo dài thì gập đôi ở chỗ gần giữa
		var words := s.split(" "); var a := ""
		for i in words.size():
			var n := (a + " " + words[i]).strip_edges()
			if a != "" and (n.length() > s.length() * 0.55 or UiKit.bold.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w): return [a, " ".join(words.slice(i))]
			a = n
		return [s]
