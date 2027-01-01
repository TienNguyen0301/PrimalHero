extends Node3D
## Phòng thí nghiệm lửa trại: cùng bếp củi, ánh sáng, góc máy; mỗi lần một phương pháp. Tham số: pp=<shader|tay|sim1 (mô phỏng)|sim2 (vẽ tay, đủ lớp)|hat|mesh|hybrid> nen=<dem|ngay> ra=<tiền tố ảnh> khung=<số> buoc=<giây> gan=1
## Mỗi phương pháp là tests/vfx_lab/pp_<tên>.gd có: static func make(parent: Node3D, p: Vector3) -> Node3D (gốc lửa ở p, lửa cao khoảng 1,5 m).
var a: Dictionary = {"pp": "hybrid", "nen": "dem", "ra": "user://lab", "khung": "12", "buoc": "0.1", "gan": "0", "cho": "3.0"}
func _ready() -> void:
	for q in OS.get_cmdline_user_args(): var z := q.split("="); if z.size() == 2: a[z[0]] = z[1]
	FxTier.force(2); var dem: bool = a.nen == "dem"
	var cam := Camera3D.new(); cam.fov = 26.0 if a.gan == "1" else 40.0; add_child(cam); var g := deg_to_rad(57.0); cam.position = Vector3(0, sin(g), cos(g)) * 11.0 + Vector3(0, 0.9, 0); cam.look_at(Vector3(0, 0.9, 0))
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("#1b1a3c") if dem else Color("#7fa6b8"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#6d7bb8") if dem else Color("#b8c4d8"); e.ambient_light_energy = 0.55 if dem else 0.6; we.environment = e; add_child(we)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-52, -38, 0); sun.light_color = Color("#8ea4e8") if dem else Color("#fff0d6"); sun.light_energy = 0.45 if dem else 1.12; add_child(sun)
	var gr := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(24, 24); gr.mesh = pm; var gm := StandardMaterial3D.new(); gm.albedo_color = Color("#9c6b48"); gm.roughness = 1.0; gr.material_override = gm; add_child(gr)
	for q: Array in [[Vector3(-2.4, 0.45, -0.6), 1.0], [Vector3(2.3, 0.5, 0.9), 1.2]]:  # vật đứng gần để thấy lửa hắt sáng
		var r := MeshInstance3D.new(); r.mesh = FxRock.mesh(2, 0.3, 1); r.material_override = FxRock.mat(Color("#8f877d")); r.position = q[0]; r.scale = Vector3.ONE * q[1]; add_child(r)
	var l := OmniLight3D.new(); l.position = Vector3(0, 1.3, 0); l.omni_range = 7.5; l.light_color = Color("#ffb877"); add_child(l)
	var n: String = a.pp; var b: FxBonfire
	if n in ["no", "bui"]: await _mot_lan(n); return
	if n.begins_with("sim") or n == "hybrid": b = FxBonfire.make(self, Vector3.ZERO, int(n.right(1)) if n.begins_with("sim") else 3)
	else: b = FxBonfire.make(self, Vector3.ZERO, 1, 1.0, true); load("res://tests/vfx_lab/pp_%s.gd" % n).make(self, Vector3(0, 0.12, 0))
	b.light = l; b.light_k = 1.7 if dem else 0.55
	await get_tree().create_timer(float(a.cho)).timeout
	for i in int(a.khung): await get_tree().create_timer(float(a.buoc)).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d.jpg" % [a.ra, i], 0.95)
	print("LAB %s | lượt vẽ %d | tam giác %d | ảnh %.1f MB" % [n, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0]); get_tree().quit()

func _mot_lan(n: String) -> void:  # hiệu ứng nổ một lần: nổ rồi chụp đều tay
	await get_tree().create_timer(0.6).timeout; var r := 1.5
	if n == "no": FxBlast.explode(self, Vector3.ZERO, r)
	else: FxBlast.dust(self, Vector3.ZERO, r * 0.8)
	var dc := 0
	for i in int(a.khung): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d.jpg" % [a.ra, i], 0.95); dc = maxi(dc, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))); await get_tree().create_timer(float(a.buoc)).timeout
	print("LAB %s | lượt vẽ %d | ảnh %.1f MB" % [n, dc, Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0]); get_tree().quit()
