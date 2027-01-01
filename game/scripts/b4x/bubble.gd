class_name Bubble
extends Control
## Bong bóng nói bằng hình trên đầu nhân vật: một hàng biểu tượng, kèm nhiều nhất vài chữ. Tự tắt, không dừng game, không chặn chạm (chủ: UI).
## q = {who, pics: [tên icon], text}. Người nói tìm qua TurtleWorld.speaker(who).
## Bong bóng nảy ra từ đầu người nói, né hero và các mảnh HUD; người nói ở ngoài khung thì nép mép màn, đuôi chỉ về phía họ.
const SEC := 2.8
const PAPER := Color(0.97, 0.94, 0.85, 0.97)
const IC := 84.0
var tw: TurtleWorld
var q: Dictionary = {}
var age: float = 0.0
var box := Rect2()          # chỗ đang vẽ, cho test
var tip := Vector2.ZERO     # đầu đuôi: trỏ vào người nói
var off := false            # người nói đang ở ngoài khung
var _side := -1             # chỗ đã chọn, giữ nguyên để khỏi nhảy qua lại
var _line: Array = []

func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); add_to_group("nhan_nha")
func put(d: Dictionary) -> void:
	if d.is_empty() or _line.has(d) or q == d: return
	if _line.size() < 2: _line.append(d)
func clear() -> void: q = {}; box = Rect2(); _line.clear(); queue_redraw()
func _process(dt: float) -> void:
	if not is_visible_in_tree() or get_tree().paused: return
	if _hold(): queue_redraw(); return  # giữ lời lại, không mất: hết chen thì mới hiện
	age += dt
	if q.is_empty() or age > SEC:
		var had := not q.is_empty(); q = _line.pop_front() if not _line.is_empty() else {}; age = 0.0; _side = -1; box = Rect2()
		if not q.is_empty(): Audio.sfx("ui_bam", 0.35)
		elif not had: return
	queue_redraw()

## Giữa màn đang có thứ to hơn (bàn tay dạy kéo, việc mới ra mắt, nhịp chuyển buổi) thì bong bóng đợi.
func _hold() -> bool:
	var hud := get_parent() as TurtleHud
	if hud == null or not HudGate.young(): return false
	return (hud._coach as TurtleCoach).teach or (hud.goal != null and hud.goal.visible and hud.goal.intro > 0.0) or (hud.dusk != null and hud.dusk.on())

## Vùng bong bóng không được che: hero và các mảnh HUD đang hiện. Toạ độ của chính bong bóng.
func avoid() -> Array[Rect2]:
	var out: Array[Rect2] = []; var k := size / get_viewport_rect().size
	if tw.player and tw.player.is_inside_tree():
		var h := tw.cam.unproject_position(tw.player.global_position + Vector3.UP * 1.1) * k; out.append(Rect2(h - Vector2(120, 130), Vector2(240, 270)))  # cả thanh máu trên đầu và mũi tên sát chân
	var g := tw.guide as TurtleGuide
	if g and HudGate.young() and g.beacon != Vector3.INF:  # đích đang được chỉ: lời nói không đè lên
		var q := tw.cam.unproject_position(g.beacon + Vector3.UP * 0.8) * k; out.append(Rect2(q - Vector2(90, 150), Vector2(180, 220)))
	var hud := get_parent() as TurtleHud
	if hud:
		out.append(Rect2(hud._hp.global_position, Vector2(600, 230)))
		for c: Control in [hud._purse, hud._clock, hud._tent, hud.strip, hud._bag]:
			if c and c.is_visible_in_tree(): out.append(c.get_global_rect())
		out.append(hud.why_box)  # hình treo trên ô xây
		if hud._act.is_visible_in_tree(): out.append(hud._act.get_global_rect())  # nút ở chuông
		if Notice.view and Notice.view.is_visible_in_tree(): out.append(Notice.view.rect())
		if hud.goal and hud.goal.is_visible_in_tree():
			var p := hud.goal.plate(); if p.size.x > 0.0: out.append(Rect2(hud.goal.global_position + p.position, p.size))
	return out

## Chọn chỗ cho khung rộng w cao h của người nói tại p (đỉnh đầu): trên, chéo, bên, dưới; chỗ đầu tiên không đè gì, không thì đè ít nhất.
func _place(p: Vector2, w: float, h: float, no: Array[Rect2]) -> Rect2:
	var tries := [Vector2(-w * 0.5, -h - 34.0), Vector2(-w * 0.5, -h - 100.0), Vector2(-w - 50.0, -h - 60.0), Vector2(50.0, -h - 60.0), Vector2(-w - 140.0, -h * 0.5), Vector2(140.0, -h * 0.5), Vector2(-w * 0.5, 230.0)]
	var best := Rect2(); var bad := INF; var pick := -1
	var order := range(tries.size())
	if _side >= 0: order.push_front(_side)
	for i: int in order:
		var r := Rect2(p + tries[i], Vector2(w, h)); var m := 46.0 if off else 16.0  # ngoài khung: chừa mép cho mũi chỉ
		r.position = r.position.clamp(Vector2(m, m), size - Vector2(w + m, h + 210))  # chừa dải tab dưới đáy
		var a := 0.0
		for o: Rect2 in no: a += r.intersection(o).get_area()
		if a < bad - 1.0: bad = a; best = r; pick = i
		if a <= 0.0: break
	_side = pick; return best

func _draw() -> void:
	if q.is_empty() or tw == null or tw.cam == null or _hold(): return
	var n := tw.speaker(String(q.who)); if n == null: return
	if not get_tree().get_nodes_in_group("thoai").is_empty(): return  # đang kể chuyện thì không chen thêm hình
	var k := size / get_viewport_rect().size; var head := n.global_position + Vector3.UP * 2.6; var p := tw.cam.unproject_position(head) * k
	var view := Rect2(Vector2(12, 12), size - Vector2(24, 220)); var behind := tw.cam.is_position_behind(head)
	off = behind or not view.has_point(p)
	if behind: p = size - p
	var at_ := p.clamp(view.position, view.end)  # ngoài khung thì neo ở mép, phía người nói đứng
	var pics: Array = q.get("pics", []); var t := NoRead.t(String(q.get("text", "")))
	var w := pics.size() * (IC + 8.0) + 34.0; var tw_ := UiKit.bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x if t != "" else 0.0; w = maxf(w, tw_ + 48.0)
	var h := IC + 28.0 + (40.0 if t != "" else 0.0)
	box = _place(at_, w, h, avoid())
	var a := clampf((SEC - age) / 0.3, 0.0, 1.0); modulate.a = a
	var near := at_.clamp(box.position + Vector2(36, 36), box.end - Vector2(36, 36))  # gốc đuôi nằm trong khung, phía người nói
	var dir := (at_ - near); if dir.length() < 1.0: dir = Vector2.DOWN
	dir = dir.normalized()
	var edge := near; while box.has_point(edge + dir * 8.0): edge += dir * 8.0
	tip = edge + dir * minf(46.0, maxf(20.0, edge.distance_to(at_) - 6.0))
	var z := minf(age / 0.22, 1.0); var s := 1.0 + 2.2 * pow(z - 1.0, 3.0) + 1.2 * pow(z - 1.0, 2.0)  # nảy quá một chút rồi về
	s = lerpf(0.35, 1.0, s)
	draw_set_transform(tip * (1.0 - s), 0.0, Vector2(s, s))
	var side := dir.orthogonal() * 22.0
	draw_colored_polygon(PackedVector2Array([edge - dir * 10.0 + side, tip, edge - dir * 10.0 - side]), PAPER)
	draw_style_box(UiKit.box(PAPER, 36, 0), box)
	if off:  # mũi hướng: người nói đang ở ngoài khung
		var o := (p - at_).normalized() if p.distance_to(at_) > 1.0 else dir; var c := tip + o * 2.0; var e := o.orthogonal() * 24.0
		draw_colored_polygon(PackedVector2Array([c + o * 16.0, c - o * 22.0 + e, c - o * 22.0 - e]), UiKit.AMBER)
	var x := box.position.x + (box.size.x - pics.size() * (IC + 8.0) + 8.0) * 0.5
	for i in pics.size(): draw_texture_rect(Data.icon(String(pics[i])), Rect2(x + i * (IC + 8.0), box.position.y + 14.0, IC, IC), false)
	if t != "": draw_string(UiKit.bold, Vector2(box.position.x + (box.size.x - tw_) * 0.5, box.position.y + IC + 46.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("#3a3226"))
	draw_set_transform(Vector2.ZERO)
