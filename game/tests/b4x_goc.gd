extends "res://tests/b4x_level.gd"
## Chụp đất săn bằng đúng máy quay lúc chơi, ở nhiều chỗ: -- <thư mục> <ngày> x,z x,z ... ; in số lượt vẽ từng chỗ
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); bat_dau("b4x_goc_" + a[1]); await ngay(int(a[1]), {"bench": 1} if int(a[1]) == 3 else {})
	p.health.immune = true; tw.cyc.left = 999.0
	for i in range(2, a.size()):
		var q := a[i].split_floats(","); p.global_position = Vector3(q[0], 0, q[1]); await sec(0.7)
		if m.open: m.open.close()
		get_tree().paused = false; await sec(0.25)
		print("    chỗ %s: %d lượt vẽ" % [a[i], int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))])
		get_viewport().get_texture().get_image().save_jpg("%s/g%s_%02d.jpg" % [a[0], a[1], i], 0.9)
	get_tree().quit()
