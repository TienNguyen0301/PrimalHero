class_name TalkScreen
extends Screen
## Lời hướng dẫn của trưởng làng, đổi theo tiến trình.
func build() -> void:
	Progress.s.claimed["talk:chief"] = true
	frame("Trưởng làng", "chat", false); var t := "Cháu đã hạ Vua Sừng Đá! Cả làng biết ơn cháu. Khỉ Nhặt Đá sẽ theo cháu, tự nhặt vật liệu quanh đây."
	if int(Progress.s.bench) == 0:
		t += "\n\nBàn chế tạo bên trái ta còn thô lắm. Mang 100 vàng, 10 gỗ, 5 đá để nâng, rồi cháu rèn được vũ khí cấp 5."
	else:
		t += "\n\nBàn chế tạo đã xịn. Rèn vũ khí lên cấp 5, nó sẽ đổi hình dạng đấy."
	var c := card(); var r := UiKit.row(20); c.add_child(r); var im := UiKit.image("art/chief", Vector2(280, 280)); im.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(im); r.add_child(UiKit.wrap(UiKit.label(t, 38))); body.add_child(c); body.add_child(UiKit.button("Cháu hiểu rồi", close, UiKit.AMBER))
