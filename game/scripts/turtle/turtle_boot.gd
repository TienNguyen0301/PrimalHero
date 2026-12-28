extends Node
## Mở game là vào thẳng làng: nạp file lưu rồi hiện màn chờ, có làng cũ thì chơi tiếp, chưa có thì bắt đầu ngày 1. Chơi lại từ đầu nằm trong Cài đặt.
func _ready() -> void:
	if FileAccess.file_exists("user://save_rua_that.json"):  # bản lưu thật từng được cất lúc còn mục chơi thử: trả lại
		DirAccess.copy_absolute("user://save_rua_that.json", "user://save_rua.json"); DirAccess.remove_absolute("user://save_rua_that.json")
	Progress.set_mode("rua"); Progress.load_game(); Audio.music("bgm_trai")
	if Data.error != "":
		var l := UiKit.label(Data.error, 42); add_child(l)
		return
	Progress.s.hero = "roc"; Progress.save(); Late.start(get_tree()); WaitScreen.open.call_deferred(get_tree(), "res://scenes/world/rua.tscn")
