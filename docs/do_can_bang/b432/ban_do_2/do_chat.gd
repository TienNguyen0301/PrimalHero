extends "res://tests/test_b43_map.gd"
## So hình cây đá trước, trong và sau khi chặt. Tham số: thư mục ảnh. Mưa, chữ và giao diện ẩn để hai lần chụp chỉ khác nhau ở cây đá.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://do_chat.json"; Progress.store = SaveStore.new(SV); _xoa(); var d: String = OS.get_cmdline_user_args()[0]
	if Data.layouts.has("days"): for k: String in ["A", "B", "C", "F"]: Data.layouts.on[k] = false
	await land(5, 1); get_tree().paused = false; tw.set_physics_process(false); _ngay_(5, 5); Tribe.d()["route"] = ""; seed(5); tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw._clear_enemies(); tw.at = "hunt"; tw.zone = "hunt"; tw.root = tw.hunt; tw._doze(true); tw.solids = tw._hsol; tw._fades = []
	for x in get_tree().root.find_children("*", "CanvasLayer", true, false): x.visible = false
	var o := Vector3(4, 0, 4); p.global_position = tw.inside(o + Vector3(0, 0, 4)); p.visible = false; tw._snap_cam(); var l: Array = []; var i := 0
	for x in tw.hunt.find_children("*", "Node3D", true, false):
		if x is Harvest: x.visible = false
		if x is GPUParticles3D or x is CPUParticles3D: x.visible = false
	for k: Array in [["wood", false], ["stone", false], ["stone", true]]:
		var z := ZoneBuilder.new(tw, tw.hunt); var h := Harvest.make(z, k[0], o + Vector3(-3.2 + 3.2 * i, 0, 0), 0.6 * i, 1.0, 0.0, k[1]); h.mark(); l.append(h); i += 1
	for b in 6:
		if b > 0: for h: Harvest in l: seed(b); h.hit(h.global_position + Vector3(0, 0, 2), 5 - b, 5)
		for j in 3 if b < 5 else 60: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().get_region(Rect2i(0, 250, 540, 420)).save_png("%s/c%d.png" % [d, b])
	get_tree().quit()
