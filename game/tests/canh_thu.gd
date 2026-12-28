extends Node
## Đo chỗ đặt máy quay cho màn Cự thú: chân đứng trong nền đất, đỉnh đầu dưới dòng chữ, không chạm hai cột ô trang bị. In ra bảng VIEW.
func _ready() -> void:
	Progress.set_mode("rua"); Progress.s = SaveStore.fresh(); Late.full = true; var o := {}
	for b: String in Data.beasts.order:
		var t := TurtleScreen.new(); t.see = b; add_child(t); await get_tree().process_frame; if t.body == null: t.build()
		t.set_process(false); t._pivot.rotation.y = TurtleScreen.YAW; var vp: SubViewport = t._pivot.get_parent(); var cam := vp.get_camera_3d(); var bs := cam.global_basis; var q := Vector3(0, 0, 100); var W := float(t._stage.size.x); var H := TurtleScreen.H; var r := Rect2()
		for i in 7:
			cam.global_position = bs * q
			for k in 3: await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var im := vp.get_texture().get_image(); var u := im.get_used_rect(); var f := H / float(im.get_height()); r = Rect2(Vector2(u.position) * f, Vector2(u.size) * f)
			var z := minf(W * 0.56 / r.size.x, H * 0.455 / r.size.y); var px := 2.0 * tan(deg_to_rad(cam.fov * 0.5)) * q.z / H
			q.x += (r.get_center().x - W * 0.5) * px; q.y -= (r.end.y - (r.size.y * (1.0 - z)) * 0.5 - H * 0.655) * px; q.z /= z
		o[b] = [snappedf(q.x, 0.1), snappedf(q.y, 0.1), snappedf(q.z, 0.1)]; print("DO ", b, " ", r); t.queue_free(); await get_tree().process_frame
	print("VIEW ", JSON.stringify(o)); get_tree().quit()
