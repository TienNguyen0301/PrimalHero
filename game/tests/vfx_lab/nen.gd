extends Node3D
## Phòng thử bộ hạt mịn: mau=<tia,tan,hat,vet,dai,song,nap,no> nen=<ngay|dem> ra=<tiền tố> khung= buoc= . Chụp 8 thời điểm của một hiệu ứng nền.
var a: Dictionary = {"mau": "no", "nen": "ngay", "ra": "user://nen", "khung": "8", "buoc": "0.0667"}
func _ready() -> void:
	for q in OS.get_cmdline_user_args(): var z := q.split("="); if z.size() == 2: a[z[0]] = z[1]
	FxTier.force(2); var dem: bool = a.nen == "dem"; var cam := Camera3D.new(); cam.fov = 40.0; cam.keep_aspect = Camera3D.KEEP_WIDTH; add_child(cam); var g := deg_to_rad(57.0); cam.position = Vector3(0, sin(g), cos(g)) * 19.2; cam.look_at(Vector3.ZERO)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("#1b1a3c") if dem else Color("#7fa6b8"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#3a4478") if dem else Color("#cfe0e8"); e.ambient_light_energy = 0.7; if a.get("glow", "0") == "1": e.glow_enabled = true; e.glow_hdr_threshold = 0.9; e.glow_intensity = 0.8
	we.environment = e; add_child(we)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-52, -38, 0); sun.light_color = Color("#8ea4e8") if dem else Color("#fff0d6"); sun.light_energy = 0.45 if dem else 1.0; add_child(sun)
	var gr := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(24, 24); gr.mesh = pm; var gm := StandardMaterial3D.new(); gm.albedo_color = Color("#3f7a52"); gm.roughness = 1.0; gr.material_override = gm; add_child(gr)
	var r := MeshInstance3D.new(); r.mesh = FxRock.mesh(2, 0.3, 1); r.material_override = FxRock.mat(Color("#8f877d")); r.position = Vector3(-1.6, 0.35, -1.1); r.scale = Vector3.ONE * 0.8; add_child(r)
	var f := FxFine.of(self); await get_tree().create_timer(0.5).timeout
	for m: String in str(a.mau).split(","):
		await _mot(f, m); await get_tree().create_timer(1.3).timeout
	get_tree().quit()

func _mot(f: FxFine, m: String) -> void:
	var p := Vector3(0, 0.7, 0); var o := Vector3.ZERO
	match m:
		"tia": f.sparks(p, 46, 9.0)
		"tan": f.embers(o, 1.2, 34, 1.8)
		"hat": f.motes(p, 1.1, 20, 0.8)
		"vet": f.streaks(p, Vector3.RIGHT, 12, 22.0)
		"dai": f.ribbons(o, 8, 0.3, 1.7, Vector2(0.1, 1.3), 0.75, 0.13)
		"song": f.shock(o, 2.2, 0.53)
		"nap": f.charge(p, 1.5, 0.55)
		"no": f.burst(p, 1.2)
		"bui": f.dust(o, 1.0, 9, 2.6, 0.95, 0.8, 0.42, 0.8)
		"nut": f.crack(o, 1.8, 0.9)
		"vung": f.zone(o, 3.2, 0.72)
		"vanh": f.shade(o, 2.4, 1.0); f.crown(o, 2.4, 0.5, 0.62)
		"nen": f.tail(Vector3(0, 0.8, 0), Vector3.UP * 4.0, 1.1); FxStrike.heavy_hit(self, o, 3.2)
	var dc := 0
	for i in int(a.khung): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%s_%02d.jpg" % [a.ra, m, i], 0.95); dc = maxi(dc, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))); await get_tree().create_timer(float(a.buoc)).timeout
	print("NEN %s | lượt vẽ %d" % [m, dc])
