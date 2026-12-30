extends CanvasLayer
## Chỉ có ở bản thử (tools/ban_thu.sh chép vào): dấu nhỏ góc dưới để không lẫn với bản thật.
func _ready() -> void:
	layer = 127; process_mode = Node.PROCESS_MODE_ALWAYS
	var l := Label.new(); l.text = "BẢN THỬ NỘI BỘ"; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; l.modulate = Color(1, 1, 1, 0.55)
	l.add_theme_font_size_override("font_size", 22); l.add_theme_constant_override("outline_size", 5); l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 6); l.grow_vertical = Control.GROW_DIRECTION_BEGIN; add_child(l)
