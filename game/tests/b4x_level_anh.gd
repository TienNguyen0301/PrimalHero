extends "res://tests/b4x_level.gd"
## Chụp đất săn ngày 1 dọc đường và từ trên xuống, in số lệnh vẽ. Chạy có màn hình: -- <thư mục> <tiền tố> [vo] [điểm...]
const DIEM := {"01_xuong": [33, 32], "02_duong": [28.5, 28], "03_cuu": [23, 28], "04_re1": [20, 26], "05_trang_go": [12.5, 18.5], "06_re2": [4.5, 11.5], "07_san": [0, 6.5], "08_da_lua": [-3, 4.5], "09_tat": [8, 5], "10_cuoi_re1": [23.5, 18], "12_tat_dau": [27, 13]}
var ra := ""
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); ra = a[0].path_join(a[1]); bat_dau("b4x_level_anh"); await ngay(1)
	for e in tw.enemies.duplicate(): e.queue_free()
	tw.enemies.clear(); tw.cyc.left = 999.0
	var vo := a.size() > 2 and a[2] == "vo"
	if a.size() > 2 and a[2] == "canh": await _canh(); return
	if vo: tw.terrain.hit_boulder("boulder"); await sec(0.6); tw.terrain.shatter("boulder"); await sec(2.0)
	if a.size() > 2 and a[2] == "di": await _di(); return
	var chi: Array = Array(a).slice(3); var lon := 0; var tong: Array = []
	for k: String in DIEM:
		if not chi.is_empty() and not chi.any(func(c: String) -> bool: return k.begins_with(c)): continue
		await dat(Vector3(DIEM[k][0], 0, DIEM[k][1])); tw.story.idx = tw.story.steps.size(); tw._snap_cam(); await sec(0.7); await shut()
		for i in 4: await get_tree().process_frame
		var d := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); tong.append("%s=%d" % [k.substr(0, 2), d]); lon = maxi(lon, d)
		print("HERO %s tai %s, tren man %s, may quay lech %s, dan may %s, hien %s" % [k, p.global_position, tw.cam.unproject_position(p.global_position + Vector3.UP), tw.cam.position - tw._cam_goal(), tw.story.look, p.visible])
		get_viewport().get_texture().get_image().save_png("%s_%s.png" % [ra, k])
	print("LENH_VE nhiều nhất %d | %s | node %d" % [lon, " ".join(tong), dem_node(tw.hunt)])
	var cam := Camera3D.new(); add_child(cam); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.size = 58.0; cam.position = Vector3(12, 80, 13); cam.rotation_degrees = Vector3(-90, 0, 0); cam.make_current(); cam.far = 300.0
	m.hide_ui() if m.has_method("hide_ui") else null
	for c: Node in m.find_children("*", "CanvasLayer", true, false): (c as CanvasLayer).visible = false
	tw._env.fog_enabled = false; tw.player.visible = true
	get_window().size = Vector2i(900, 780); get_window().content_scale_size = Vector2i(900, 780)
	await sec(0.8)
	get_viewport().get_texture().get_image().save_png("%s_00_tren.png" % ra)
	get_tree().quit()

func _chup(t: String) -> void:
	Progress.pending_levels = 0
	while m.open: await shut()
	for i in 2: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("%s_%s.png" % [ra, t])
func _canh() -> void:  # gò đá thức dậy, đá nứt, đá vỡ
	Progress.s.level = 20
	await dat(Vector3(20.8, 0, 23.2)); tw.story.idx = tw.story.steps.size(); tw._snap_cam(); await sec(0.6); await shut(); await _chup("20_go_ngu")
	await dat(Vector3(21.5, 0, 21.3)); tw._snap_cam(); var i := 0
	for t: float in [0.45, 0.6, 0.6, 1.1, 1.2, 2.5]:
		await sec(t); i += 1; await _chup("2%d_go" % i)
	await dat(Vector3(-2.5, 0, 5)); tw._snap_cam(); await sec(0.8); await shut(); await _chup("30_nguyen")
	tw.terrain.hit_boulder("boulder"); await sec(0.5); await _chup("31_nut")
	tw.terrain.hit_boulder("boulder"); await sec(0.22); await _chup("32_vo"); await sec(1.8); await _chup("33_vo_xong")
	await dat(Vector3(3, 0, 4)); tw._snap_cam(); await sec(0.5); await _chup("34_tat_mo")
	get_tree().quit()

func _di() -> void:  # đi dọc đường chính và đường phụ, cắt khung quanh hero: chỗ nào người bị che là thấy ngay
	Progress.s.level = 20
	var canh: Node = tw.hunt.find_child("canh*", true, false)
	var i := 0
	for l: PackedVector2Array in [canh.main] + canh.sides + [canh.tat]:
		for q: Array in CanhNgay1.along(l, 2.5, 1.0):
			if q[0].x > 31.0 or (q[0] as Vector2).distance_to(Vector2(-6, 0)) < 4.0: continue
			await dat(Vector3(q[0].x, 0, q[0].y)); tw.story.idx = tw.story.steps.size(); tw._snap_cam(); await sec(0.25); await shut()
			Progress.pending_levels = 0
			for k in 2: await get_tree().process_frame
			var img := get_viewport().get_texture().get_image()
			img.get_region(Rect2i(img.get_width() / 2 - 100, img.get_height() / 2 - 110, 200, 200)).save_png("%s_di%02d.png" % [ra, i]); i += 1
	print("LENH_VE di %d diem" % i); get_tree().quit()
