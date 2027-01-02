extends Node3D
## Chụp các dấu đất trên bốn nền, ngày và đêm: -- out=<thư mục> [dem=1]
func _a(k: String, d: String = "") -> String:
	for s in OS.get_cmdline_user_args():
		if s.begins_with(k + "="): return s.substr(k.length() + 1)
	return d
func _ready() -> void:
	Progress.mode = "rua"; Progress.s["rua"] = {"cal": 2}; var dem := _a("dem") == "1"
	print("KET on=", FxMark.on())
	var w := Node3D.new(); add_child(w)
	var cols := [Color("#7f9a4a"), Color("#9c6b48"), Color("#8d8a80"), Color("#d8b98c")]
	for i in 4:
		var m := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(3.0, 30); m.mesh = pm; var sm := StandardMaterial3D.new(); sm.albedo_color = cols[i]; sm.roughness = 1.0
		var nt := NoiseTexture2D.new(); var fn := FastNoiseLite.new(); fn.frequency = 0.02; nt.noise = fn; var gr := Gradient.new(); gr.set_color(0, Color(0.80, 0.80, 0.80)); gr.set_color(1, Color(1, 1, 1)); nt.color_ramp = gr; sm.albedo_texture = nt; sm.uv1_scale = Vector3(1, 8, 1); m.material_override = sm; w.add_child(m); m.position.x = -4.5 + i * 3.0
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, 30, 0); sun.light_energy = 0.25 if dem else 1.0; sun.light_color = Color("#8fa6e0") if dem else Color.WHITE; w.add_child(sun)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color.BLACK; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#5a6ea8") if dem else Color("#cfe0dc"); e.ambient_light_energy = 0.55; we.environment = e; w.add_child(we)
	var c := Camera3D.new(); w.add_child(c); c.fov = 45; c.rotation_degrees.x = -57; c.position = Vector3(0, 15.0, 10.5); c.current = true
	var l: Array[FxMark] = []
	for i in 4:
		var x := -4.5 + i * 3.0
		var t := FxMark.make(FxMark.TOI, [Color("#ffc94d"), Color("#37d0c2").lightened(0.25), Color("#ff5a3a"), Color("#ffc94d")][i], 1.1); w.add_child(t); t.position = Vector3(x, 0.06, -5.2)
		var h := FxMark.make(FxMark.GIU, Color(1.0, 0.72, 0.28), 1.3); w.add_child(h); h.position = Vector3(x, 0.06, -1.4); l.append(h); h.fill([0.1, 0.4, 0.75, 1.0][i])
	var z := FxMark.make(FxMark.TAM, Color(1.0, 0.80, 0.34), 5.0, 0); w.add_child(z); z.position = Vector3(0, 0.05, 6.0)
	var te: Array = []
	for i in 4: var t := Telegraph.new(); w.add_child(t); te.append(t)
	te[0].circle(Vector3(-4.5, 0, 2.6), 1.3, 2.0); te[1].fan(Vector3(-1.5, 0, 1.4), Vector3.BACK, 2.6, 70, 2.0); te[2].line(Vector3(1.5, 0, 1.2), Vector3.BACK, 3.2, 1.1, 2.0); te[3].ring(Vector3(4.5, 0, 2.6), 0.6, 1.4, 2.0)
	FxFine.of(w).zone(Vector3(-3.0, 0, 6.6), 2.0, 1.3); var n := 0
	for k in 40:
		await get_tree().process_frame
		if k == 20: FxFine.of(w).pulse(Vector3(0.0, 0, 6.4), 2.0, Color("#ffd35a")); FxFine.of(w).pulse(Vector3(3.0, 0, 6.4), 2.0, Color("#c2a476"))
		if k in [14, 24, 30, 36]: n += 1; get_viewport().get_texture().get_image().save_jpg(_a("out") + "/d%d.jpg" % n, 0.92)
	get_tree().quit()
