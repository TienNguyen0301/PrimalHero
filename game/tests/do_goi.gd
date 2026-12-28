extends Node
## Đi một vòng lúc mở game với làng mới tinh, để tools/chia_goi.py --do biết gói đầu cần file nào. Chạy riêng gói đầu thì đây là bài thử thiếu file.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if get_tree().current_scene == self: var k := Node.new(); k.set_script(get_script()); get_tree().root.add_child.call_deferred(k)
	else: _go()
func _go() -> void:
	await get_tree().create_timer(0.1).timeout
	if OS.get_cmdline_user_args().has("thieu"): Late.full = false  # giả như gói thứ hai chưa về
	get_tree().change_scene_to_file("res://scenes/boot/rua.tscn"); await get_tree().create_timer(0.5).timeout
	while WaitScreen.now: await get_tree().process_frame
	var m: TurtleMain = get_tree().current_scene; print("GOI vào làng, mới tinh: ", Late.fresh()); var t := 0.0
	while t < 12.0:
		await get_tree().create_timer(0.25).timeout; t += 0.25
		if m.open is TurtleTalk:
			if t > 2.0: m.open.close()
		elif m.open == null: m.tw.player.move_input = Vector2(sin(t * 1.3), cos(t) * 0.5) * 0.9
	m.show_screen("settings"); await get_tree().create_timer(0.6).timeout; m.open._ask(); await get_tree().create_timer(0.6).timeout
	print("GOI xong"); get_tree().quit()
