class_name MapScreen
extends Screen
## Bản đồ vùng hiện tại: vị trí hero, checkpoint, cổng và trạng thái mở/khóa.
const MAP := 700.0
var world: World

func build() -> void:
	frame({"forest": "Rừng Sỏi", "arena": "Sân Vua Sừng Đá", "village": "Làng"}[world.zone], "map", true, "map")
	body.add_theme_constant_override("separation", 12)
	var m := Control.new(); m.custom_minimum_size = Vector2(MAP, MAP); m.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; m.mouse_filter = Control.MOUSE_FILTER_IGNORE; body.add_child(m)
	m.draw.connect(func() -> void: _draw_map(m))
	if world.zone == "forest":
		var a: Dictionary = Data.areas.forest
		for w: Array in a.wood_piles:
			_pin(m, "wood", ZoneBuilder.v3(w), "", 56)
		for q: Array in [["camp", a.checkpoint, "Checkpoint"], ["chest", a.chest, "Rương"], ["stone", a.collection, "Mỏ đá"], ["boss", a.boss_gate, "Cổng boss: " + ("mở" if world.gate_lock("arena") == "ok" else "khóa")], ["village", [0, 28], "Cổng làng: " + ("mở" if Progress.s.unlocks.village else "khóa")]]:
			_pin(m, q[0], ZoneBuilder.v3(q[1]), q[2])
	head("Các vùng"); var r := UiKit.row(12); body.add_child(r)
	for q: Array in [["camp", "Rừng Sỏi", "Đang chơi"], ["poison", "Đầm Xương", ""], ["fire", "Núi Lửa", ""], ["ice", "Băng Nguyên", ""], ["gate", "Thung Lũng Cổ", ""]]:
		var open: bool = q[2] != ""; var p := UiKit.tile(q[0] if open else "lock", q[1], "", 150); r.add_child(p); p.add_theme_stylebox_override("panel", UiKit.tile_skin(open)); (p.get_child(0) as VBoxContainer).add_child(UiKit.label(q[2] if open else "Bản sau", 26, UiKit.AMBER if open else UiKit.SOFT, UiKit.bold, true))
		(p.get_child(0).get_child(1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _half() -> float: return {"forest": 32.0, "arena": 16.0, "village": 16.0}[world.zone]
func _at(m: Control, p: Vector3) -> Vector2: return Vector2(p.x, p.z) / (_half() * 2.0) * m.size.x + m.size * 0.5

func _pin(m: Control, ic: String, p: Vector3, t: String, s: float = 84) -> void:
	var i := UiKit.icon(ic, s); m.add_child(i); i.position = Vector2(p.x, p.z) / (_half() * 2.0) * MAP + Vector2(MAP, MAP) * 0.5 - Vector2(s, s) * 0.5; i.size = Vector2(s, s)
	if t != "":
		var l := UiKit.label(t, 28, UiKit.CREAM, UiKit.bold, true); l.add_theme_constant_override("outline_size", 10); l.add_theme_color_override("font_outline_color", UiKit.BG); m.add_child(l); l.size = Vector2(360, 40); l.position = Vector2(clampf(i.position.x + s * 0.5 - 180, 0, MAP - 360), i.position.y + s - 8)
		if ic == "camp":  # lều, cổng làng và rương sát nhau: tách nhãn ra
			l.position.y = i.position.y - 36
		elif ic == "village":
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT; l.position = i.position + Vector2(s + 4, s * 0.25)

func _draw_map(m: Control) -> void:
	m.draw_style_box(UiKit.box(Color("#46663c"), 30, 6, Color("#8a7650")), Rect2(Vector2.ZERO, m.size))
	var ps: Array = Data.areas.forest.paths if world.zone == "forest" else []
	for l: Array in ps:
		var pts := PackedVector2Array()
		for q: Array in l:
			pts.append(_at(m, ZoneBuilder.v3(q)).clamp(Vector2(10, 10), m.size - Vector2(10, 10)))
		m.draw_polyline(pts, Color("#b98a52"), 34.0, true)
	if world.zone != "forest":
		m.draw_circle(m.size * 0.5, m.size.x * 0.42, Color("#b98a52"))
	for e in world.enemies:
		var c := _at(m, e.global_position); m.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -13), c + Vector2(12, 10), c + Vector2(-12, 10)]), UiKit.RED)
	var h := _at(m, world.player.global_position); m.draw_circle(h, 20, UiKit.BG); m.draw_circle(h, 15, UiKit.AMBER)
