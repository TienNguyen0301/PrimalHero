extends Node
## Mở game là vào thẳng làng: nạp file lưu rồi hiện màn chờ, có làng cũ thì chơi tiếp, chưa có thì bắt đầu ngày 1. Chơi lại từ đầu nằm trong Cài đặt.
func _ready() -> void:
	Progress.set_mode("rua"); Audio.music("bgm_trai")
	if Data.error != "":  # chưa có dữ liệu thì chưa đọc bản lưu
		var l := UiKit.label(Data.error, 42); add_child(l)
		return
	Progress.store.put_back("user://save_rua_that.json"); Progress.load_game()  # bản lưu thật từng được cất lúc còn mục chơi thử: trả lại
	if Progress.load_source == "newer": stop(self); return
	Progress.s.hero = "roc"; Progress.save(); Late.start(get_tree()); WaitScreen.open.call_deferred(get_tree(), "res://scenes/world/rua.tscn")

static func stop(on: Node) -> void:  # bản lưu mới hơn bản game: chỉ báo, không cho vào làng, không ghi gì
	var cl := CanvasLayer.new(); on.add_child(cl); var bg := ColorRect.new(); bg.color = UiKit.BG; bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); cl.add_child(bg)
	var c := CenterContainer.new(); c.theme = UiKit.theme(); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); cl.add_child(c); var v := UiKit.col(30); c.add_child(v)
	var l := UiKit.label(SaveStore.NEWER, 42, UiKit.CREAM, null, true); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 860; v.add_child(l)
	v.add_child(UiKit.button("Thử lại", func() -> void: on.get_tree().change_scene_to_file("res://scenes/boot/rua.tscn"), UiKit.AMBER))
