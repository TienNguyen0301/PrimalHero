extends Node3D
## Soi riêng lửa trên nền đất, góc máy như trong game. Không nạp thế giới nên chạy nhanh.
func _ready() -> void:
	var cam := Camera3D.new(); cam.fov = 30.0 if OS.get_cmdline_user_args().has("gan") else 46.0; add_child(cam); var a := deg_to_rad(57.0); cam.position = Vector3(0, sin(a), cos(a)) * 11.0 + Vector3(0, 0.8, 0); cam.look_at(Vector3(0, 0.8, 0))
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color("#3b4a38"); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color("#a8b8cc"); env.environment.ambient_light_energy = 0.5; add_child(env)
	var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(20, 20); g.mesh = pm; var gm := StandardMaterial3D.new(); gm.albedo_color = Color("#9c6b48"); g.material_override = gm; add_child(g)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-52, -38, 0); sun.light_energy = 0.5 if OS.get_cmdline_user_args().has("dem") else 0.9; add_child(sun)
	for i in 8:
		var s := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = Vector3(0.42, 0.3, 0.34); s.mesh = b; var sm := StandardMaterial3D.new(); sm.albedo_color = Color("#8d857d"); s.material_override = sm; var an := TAU * i / 8.0; s.position = Vector3(-1.2 + cos(an) * 0.72, 0.13, sin(an) * 0.72); s.rotation.y = -an; add_child(s)
	var f := FxFire.make(self, Vector3(-1.2, 0.1, 0), 2.1)
	var st := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.07; cy.bottom_radius = 0.09; cy.height = 1.2; st.mesh = cy; var wm := StandardMaterial3D.new(); wm.albedo_color = Color("#6b4426"); st.material_override = wm; st.position = Vector3(1.9, 0.6, 0.3); add_child(st)
	FxFire.make(self, Vector3(1.9, 1.15, 0.3), 1.0, false)
	for i in 4:  # đá sỏi, đá tảng
		var k := MeshInstance3D.new(); k.mesh = FxRock.mesh(i + 1); k.material_override = FxRock.mat(Color("#a39a8e")); k.position = Vector3(-1.5 + i * 1.0, 0.4, 2.3); k.scale = Vector3.ONE * (0.5 + 0.25 * i); k.rotation = Vector3(i, i * 2.0, i * 0.7); add_child(k)
	await get_tree().create_timer(5.0).timeout
	var im := FxImpact.of(self); FxTier.force(2)
	var ks := ["da", "go", "dat", "xuong", "giap"]
	for i in 5: var p := Vector3(-3.0 + i * 1.5, 0.8, 1.4); im.splat(p, Vector3(1, 0, -0.5), 1.5, FxImpact.MAT[ks[i]][2], 1.0 if i != 2 else 0.2, 0.16); im.debris(ks[i], p, Vector3(1, 0, -0.5), 8, 5.0, 0.30, 1.1); FxSheet.of(self).burst("bui", p - Vector3.UP * 0.5, Vector3(1, 0, -0.5), 3, 2.0, 0.9, 0.5, Color("#d8b98c", 0.7))
	FxSheet.of(self).puff("no", Vector3(1.0, 0.9, -2.6), Vector3.ZERO, 3.0, 1.0, Color.WHITE, {"hot": 1.0, "f0": 0.0, "f1": 24.0}); FxSheet.of(self).puff("bui", Vector3(-2.8, 0.7, 3.4), Vector3.ZERO, 3.0, 1.0, Color("#d8b98c"), {"f0": 0.0, "f1": 24.0, "grow": 0.9})
	for i in 12:
		var x := -2.0 + i * 0.35; im.streak(7, Vector3(x - 0.8, 0.9, 3.2), Vector3(x, 0.9, 3.2), 0.16, Color("#efe4cc", 0.85)); im.streak(8, Vector3(x - 2.0, 0.9, 4.0), Vector3(x, 0.9, 4.0), 0.14, Color("#efe4cc", 0.8))
		await get_tree().create_timer(0.05).timeout; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("/tmp/claude-1000/s/522718998840/scratchpad/lua_%02d.jpg" % i, 0.95)
	get_tree().quit()
