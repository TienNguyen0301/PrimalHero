extends Node3D
## Chụp mặt từng con thú cưỡi ở ba góc (chéo, ngang, trước) thành một tờ, để soi mắt. Chạy: xem_mat.tscn -- out=<file png> ids=goat,...
func _ready() -> void:
	var a := {"out": "/tmp/mat.png", "ids": "", "lid": "-1", "clip": "idle", "t": "0.2"}
	for q: String in OS.get_cmdline_user_args(): var k := q.split("="); a[k[0]] = k[1]
	Progress.mode = "rua"; var ids: Array = Array(String(a.ids).split(",")) if a.ids != "" else Data.mounts.items.keys(); var n := 7; var rows := ceili(ids.size() / float(n))
	var vp := SubViewport.new(); vp.size = Vector2i(540 * n, 340 * 3 * rows); vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("#46605a"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#fff3dc"); e.ambient_light_energy = 0.6; env.environment = e; vp.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-45, 20, 0); sun.light_energy = 0.7; vp.add_child(sun)
	var cam := Camera3D.new(); vp.add_child(cam); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; var ch := 2.6; cam.size = ch * 3 * rows; var cw := ch * 270.0 / 170.0; cam.position = Vector3(cw * n * 0.5, -ch * 3 * rows * 0.5, 50); cam.far = 120.0
	for i in ids.size():
		for k in 3:
			var h := Node3D.new(); vp.add_child(h); h.position = Vector3((i % n + 0.5) * cw, -((i / n) * 3 + k + 0.86) * ch, 0); h.rotation.y = [0.75, PI / 2, 0.0][k]; h.rotation.x = 0.0; var m := Mounts.make(ids[i]); h.add_child(m); var ap := Toon.anim(m); ap.play(a.clip); ap.seek(float(a.t), true); ap.speed_scale = 0.0
	for i in 4: await get_tree().process_frame
	if float(a.lid) >= 0.0:  # giữ mí ở một mức để soi
		for b: Node in vp.find_children("*", "", true, false):
			if not b is Blink: continue
			b.set_process(false)
			for h: Node3D in b.lids: h.visible = true; h.transform = (h.get_meta("rest") as Transform3D).scaled_local(Vector3(1, maxf(float(a.lid), 0.05), 1))
		await get_tree().process_frame
	await RenderingServer.frame_post_draw; vp.get_texture().get_image().save_png(a.out); print("XONG"); get_tree().quit()
