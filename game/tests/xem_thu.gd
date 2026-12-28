extends Node3D
## Chụp từng con thú cưỡi có hero ngồi trên, đúng góc máy trong game và góc ngang để soi chân, yên. Chạy: xem_thu.tscn -- out=<thư mục> ids=goat,... clip=idle|run t=0.2 view=game|side|front|back saddle=sad_red
func _ready() -> void:
	var a := {"out": "/tmp", "ids": "", "clip": "idle", "t": "0.2", "view": "game", "saddle": "", "zoom": "1"}
	for q: String in OS.get_cmdline_user_args(): var k := q.split("="); a[k[0]] = k[1]
	Progress.mode = "rua"; Progress.s = SaveStore.fresh()
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("#5d7f4a"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#fff3dc"); e.ambient_light_energy = 0.45; env.environment = e; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-55, -35, 0); sun.light_energy = 0.7; sun.shadow_enabled = true; add_child(sun)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(60, 60); fl.mesh = pm; var fm := StandardMaterial3D.new(); fm.albedo_color = Color("#7fa35c"); fl.material_override = fm; add_child(fl)
	var cam := Camera3D.new(); add_child(cam); cam.fov = 30.0; cam.make_current(); get_window().size = Vector2i(420, 420)
	var ids: Array = Array(String(a.ids).split(",")) if a.ids != "" else Data.mounts.items.keys()
	for id: String in ids:
		var d: Dictionary = Data.mounts.items[id]
		if not ResourceLoader.exists("res://assets/models/creatures/%s.glb" % d.model): continue
		var h: Node3D = Data.model("heroes", "hero_roc").instantiate(); add_child(h); Toon.calm(Toon.apply(h, true)); var hp := Toon.anim(h); hp.play("Idle"); hp.seek(0.2, true)
		var sit := SitPose.put(h); sit.active = true; var y := float(d.seat) - sit.drop; h.position.y = y; var m := Mounts.make(id, a.saddle); h.add_child(m); m.position = Vector3(0, -y, float(d.back)); var ap := Toon.anim(m)
		for v: String in String(a.view).split("+"):
			h.rotation.y = {"game": 0.6, "side": PI / 2, "front": 0.0, "back": PI + 0.5}[v]; var p := {"game": Vector3(0, 7.6, 6.4), "side": Vector3(0, 1.5, 9.4), "front": Vector3(0, 1.5, 9.4), "back": Vector3(0, 7.6, 6.4)}[v] as Vector3; cam.position = p / float(a.zoom); cam.look_at(Vector3(0, 1.05, 0))
			for tt: String in String(a.t).split("+"):
				ap.play(a.clip); ap.seek(float(tt), true); ap.speed_scale = 0.0; sit.lean = 0.2 if a.clip == "run" else 0.0
				for i in 4: await get_tree().process_frame
				await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s_%s_%s_%s.png" % [a.out, id, v, a.clip, tt])
		h.queue_free(); await get_tree().process_frame
	print("XONG"); get_tree().quit()
