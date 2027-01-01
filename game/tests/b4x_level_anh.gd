extends "res://tests/b4x_level.gd"
## Chụp đất săn ngày 1 dọc đường và từ trên xuống, in số lệnh vẽ. Chạy có màn hình: -- <thư mục> <tiền tố> [vo] [điểm...]
const DIEM := {"01_xuong": [36, 34], "02_duong": [29, 30], "03_cuu": [23, 28], "04_re1": [20, 26], "05_trang_go": [12.5, 18.5], "06_re2": [4.5, 11.5], "07_san": [0, 6.5], "08_da_lua": [-3, 4.5], "09_tat": [8, 5], "10_cuoi_re1": [23.5, 18], "11_cuoi_re2": [-6, 19], "12_tat_dau": [27, 13]}
var ra := ""
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); ra = a[0].path_join(a[1]); bat_dau("b4x_level_anh"); await ngay(1)
	for e in tw.enemies.duplicate(): e.queue_free()
	tw.enemies.clear(); tw.cyc.left = 999.0
	var vo := a.size() > 2 and a[2] == "vo"
	if a.size() > 2 and a[2] == "canh": await _canh(); return
	if vo: tw.terrain.hit_boulder("boulder"); await sec(0.6); tw.terrain.shatter("boulder"); await sec(2.0)
	var chi: Array = Array(a).slice(3); var lon := 0; var tong: Array = []
	for k: String in DIEM:
		if not chi.is_empty() and not chi.any(func(c: String) -> bool: return k.begins_with(c)): continue
		await dat(Vector3(DIEM[k][0], 0, DIEM[k][1])); tw.story.idx = tw.story.steps.size(); tw._snap_cam(); await sec(0.7); await shut()
		for i in 4: await get_tree().process_frame
		var d := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); tong.append("%s=%d" % [k.substr(0, 2), d]); lon = maxi(lon, d)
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
