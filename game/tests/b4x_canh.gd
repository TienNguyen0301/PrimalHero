extends "res://tests/b4x_level.gd"
## Chụp các cảnh diễn của ngày 2, 3 theo từng nhịp: -- <thư mục> <mo | bong | sang2 | sang3> [nhịp giây]
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var w := a[1]; bat_dau("b4x_canh_" + w); var d := 3 if w in ["bong", "sang3"] else 2
	await ngay(d, {"bench": 1}); p.health.immune = true
	for e: Enemy in tw.enemies.duplicate(): e.health.hit(99999, 1.0, 1.0, false)
	var dai := 5.0
	match w:
		"mo": Story.mark("manh_sung"); tw.story.idx = 4; p.global_position = Vector3(-6, 0, -23)
		"bong": tw.story.idx = 3; p.global_position = Vector3(-17, 0, -23.5)
		_:
			if d == 2: Story.mark("mo_duong")
			else: Story.mark("cau")
			tw.board(); await sec(1.0); await shut(); tw.ring_bell(); await sec(3.0); await shut(); tw.waves.clear()
			for e: Enemy in tw.enemies.duplicate(): e.health.hit(99999, 1.0, 1.0, false)
			for i in 200:
				if tw.get_node_or_null("dawn"): break
				await sec(0.1)
			await sec(6.4); dai = 8.0  # năm giây đầu (dân reo, mở mắt) giống ngày 1
	var n_ := 15; printerr("    cảnh %s bắt đầu, có dawn: %s" % [w, tw.get_node_or_null("dawn") != null])
	for i in n_:
		await sec(dai / n_); get_viewport().get_texture().get_image().save_jpg("%s/c_%02d.jpg" % [a[0], i], 0.9)
	print("    xong, cờ: %s" % [Progress.s.rua.get("story", {}).get("flags", {}).keys()]); get_tree().quit()
