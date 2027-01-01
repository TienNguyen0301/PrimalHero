class_name StoryEnd
extends Screen
## Hết bản thử (data/b4x.json "stop"): kể bằng hình việc đã làm, chơi lại từ đầu, hoặc ngó tiếp ngày sau (chưa làm lại). Không bản đồ, không trùm.
var on_more: Callable

func build() -> void:
	can_close = false; wallet = false; frame(NoRead.t("Hết bản thử"), "trophy", false, "none", "plaque_green")
	var done := NightScreen.deeds()
	if not done.is_empty():
		var g := UiKit.row(24); g.alignment = BoxContainer.ALIGNMENT_CENTER; g.name = "deeds"; body.add_child(g)
		for m: String in done: g.add_child(UiKit.icon(NightScreen.DEEDS[m][0], 140))
	var say := NoRead.t("Cảm ơn bạn!")
	if say != "": body.add_child(UiKit.label(say, 52, UiKit.CREAM, UiKit.title, true))
	var b := UiKit.button("Chơi lại từ đầu", again, UiKit.AMBER); b.name = "go"; b.custom_minimum_size.y = 160; body.add_child(b)
	if on_more.is_valid():
		var c := UiKit.button("Xem tiếp ngày %d (chưa làm lại)" % (Tribe.day() + 1), func() -> void: close(); on_more.call()); c.name = "more"; c.custom_minimum_size.y = 110; body.add_child(c)

func again() -> void:
	Progress.new_game(); get_tree().paused = false; get_tree().change_scene_to_file("res://scenes/boot/rua.tscn")
