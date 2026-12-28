class_name ConfirmScreen
extends Screen
var text: String = ""
var on_yes: Callable
func build() -> void:
	frame("Chơi mới?", "warn", false, "", "plaque_red"); body.add_child(UiKit.wrap(UiKit.label(text, 40, UiKit.CREAM, null, true))); var r := UiKit.row(24); body.add_child(r)
	var y := UiKit.button("Xóa, chơi mới", func() -> void: close(); on_yes.call(), UiKit.RED); y.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(y); var n := UiKit.button("Giữ lại", close); n.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(n)
