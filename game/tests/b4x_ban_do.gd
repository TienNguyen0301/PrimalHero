extends "res://tests/b4x_level.gd"
## Chụp đất săn ngày N từ trên xuống, có lưới toạ độ 10 m. Chạy có màn hình: -- <file png> <ngày>
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); bat_dau("b4x_ban_do"); await ngay(int(a[1]), {"bench": 1} if int(a[1]) == 3 else {})
	tw.enemies.clear(); tw.cyc.left = 999.0
	var cam := Camera3D.new(); add_child(cam); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.size = 84.0; cam.position = Vector3(3, 80, 3); cam.rotation_degrees.x = -90; cam.current = true; cam.far = 200.0
	for c: Node in m.find_children("*", "CanvasLayer", true, false): (c as CanvasLayer).visible = false
	tw._env.fog_enabled = false
	for x in range(-30, 40, 10):
		for z in range(-30, 40, 10):
			var l := Label3D.new(); l.text = "%d,%d" % [x, z]; l.font_size = 48; l.outline_size = 14; l.pixel_size = 0.03; l.no_depth_test = true; l.rotation_degrees.x = -90; l.position = Vector3(x, 12, z); add_child(l)
	get_window().size = Vector2i(1000, 1000); get_window().content_scale_size = Vector2i(1000, 1000)
	await sec(0.8); cam.current = true; await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(a[0]); get_tree().quit()
