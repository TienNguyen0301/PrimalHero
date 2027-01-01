extends Node3D
## Chụp bảng mẫu model: xem_mau.tscn -- loai:ten loai:ten ... ra=<file.png>
func _ready() -> void:
	var l: Array = []; var ra := "user://mau.png"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("ra="): ra = a.substr(3)
		else: l.append(a.split(":"))
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("#6f7a52"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color.WHITE; e.ambient_light_energy = 0.5; env.environment = e; add_child(env)
	var s := DirectionalLight3D.new(); s.rotation_degrees = Vector3(-50, -35, 0); add_child(s)
	var c := Camera3D.new(); add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.keep_aspect = Camera3D.KEEP_WIDTH; c.size = 15.0; c.rotation_degrees.x = -40; c.current = true
	var rows := ceilf(l.size() / 4.0)
	for i in l.size():
		var m: Node3D
		if l[i][0] == "story": m = StoryActs.king(self, 1.0)
		else: m = Data.model(l[i][0], l[i][1]).instantiate(); add_child(m); Toon.apply(m, true, 0.9)
		var box := AABB(); var one := true
		for q: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
			var b := q.global_transform * q.get_aabb(); box = b if one else box.merge(b); one = false
		var ap := Toon.anim(m); var sk := m.find_children("*", "Skeleton3D", true, false); var bones: Array = []
		if not sk.is_empty(): for k in (sk[0] as Skeleton3D).get_bone_count(): bones.append((sk[0] as Skeleton3D).get_bone_name(k))
		print("MAU ", l[i][1], " cỡ ", box.size.snapped(Vector3.ONE * 0.01), " gốc ", box.position.snapped(Vector3.ONE * 0.01), " clip ", ap.get_animation_list() if ap else [], " xương ", bones)
		var k := 3.0 / maxf(box.size.x, maxf(box.size.y, box.size.z)); m.scale *= k; m.position = Vector3(((i % 4) - 1.5) * 3.6, 0, (i / 4 - (rows - 1) * 0.5) * 5.6); m.rotation.y = 0.5
		if ap and ap.has_animation("idle"): ap.play("idle")
	c.position = c.basis.z * 30.0
	await get_tree().create_timer(0.6).timeout; await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ra); get_tree().quit()
