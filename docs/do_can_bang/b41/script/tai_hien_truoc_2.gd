extends "res://tests/test_rua.gd"
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://repro2_b41.json"; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	print("== 4. Đổi chỗ nhà giữa ngày rồi thoát game")
	await fresh(8, {"bench": 1}, ["won", "heart", "bup", "ch2", "met:mammoth"], 0, 0)
	Tribe.d()["ch2"] = 7; Tribe.d()["hunter"] = "roc"; Progress.commit()
	for i in 3:
		if Tribe.needs_route(): Tribe.d().route = "safe"
		await down(); var nodes := tw._nodes.filter(func(q: Dictionary) -> bool: return int(q.left) > 0).size()
		tw.bag = {"wood": 25, "stone": 25}; tw.board(); await sec(0.8); await shut()
		tw.relay(); await sec(0.3)
		m.queue_free(); get_tree().paused = false; await get_tree().process_frame; await get_tree().process_frame
		Progress.load_game(); m = TurtleMain.new(); add_child(m); tw = m.tw; w = tw; g = m; p = tw.player; await shut()
		print("  vòng %d: mỏ %d · sau đổi chỗ + mở lại: ngày %d, buổi %s, gỗ %d" % [i + 1, nodes, Tribe.day(), "sáng" if tw.cyc.phase == DayCycle.P.MORNING else str(tw.cyc.phase), Progress.have("wood")])
	get_tree().quit(0)
