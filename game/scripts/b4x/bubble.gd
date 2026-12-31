class_name Bubble
extends Control
## Bong bóng nói bằng hình trên đầu nhân vật: một hàng biểu tượng, kèm nhiều nhất vài chữ. Tự tắt, không dừng game, không chặn chạm (chủ: UI).
## q = {who, pics: [tên icon], text}. Người nói tìm qua TurtleWorld.speaker(who).
const SEC := 2.8
var tw: TurtleWorld
var q: Dictionary = {}
var age: float = 0.0
var _line: Array = []
func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func put(d: Dictionary) -> void:
	if d.is_empty() or _line.has(d) or q == d: return
	if _line.size() < 2: _line.append(d)
func clear() -> void: q = {}; _line.clear(); queue_redraw()
func _process(dt: float) -> void:
	if not is_visible_in_tree() or get_tree().paused: return
	age += dt
	if q.is_empty() or age > SEC:
		var had := not q.is_empty(); q = _line.pop_front() if not _line.is_empty() else {}; age = 0.0
		if not q.is_empty(): Audio.sfx("ui_bam", 0.35)
		elif not had: return
	queue_redraw()
func _draw() -> void:
	if q.is_empty() or tw == null or tw.cam == null: return
	var n := tw.speaker(String(q.who)); if n == null: return
	var k := size / get_viewport_rect().size; var p := tw.cam.unproject_position(n.global_position + Vector3.UP * 2.6) * k; var pics: Array = q.get("pics", []); var t := NoRead.t(String(q.get("text", "")))
	var s := 92.0; var w := pics.size() * (s + 10.0) + 38.0; var tw_ := UiKit.bold.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x if t != "" else 0.0; w = maxf(w, tw_ + 48.0)
	var h := s + 32.0 + (40.0 if t != "" else 0.0); var a := clampf(minf(age / 0.15, (SEC - age) / 0.3), 0.0, 1.0); modulate.a = a
	var x := clampf(p.x - w * 0.5, 16.0, size.x - w - 16.0); var y := clampf(p.y - h - 26.0, 330.0, size.y - h - 420.0)
	draw_style_box(UiKit.box(Color(0.97, 0.94, 0.85, 0.97), 34, 0), Rect2(x, y, w, h)); var c := clampf(p.x, x + 40.0, x + w - 40.0)
	draw_colored_polygon(PackedVector2Array([Vector2(c - 20, y + h - 2), Vector2(c + 20, y + h - 2), Vector2(c, y + h + 24)]), Color(0.97, 0.94, 0.85, 0.97))
	for i in pics.size(): draw_texture_rect(Data.icon(String(pics[i])), Rect2(x + (w - pics.size() * (s + 10.0) + 10.0) * 0.5 + i * (s + 10.0), y + 16, s, s), false)
	if t != "": draw_string(UiKit.bold, Vector2(x + (w - tw_) * 0.5, y + s + 50.0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color("#3a3226"))
