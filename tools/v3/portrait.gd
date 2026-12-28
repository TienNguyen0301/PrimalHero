extends SceneTree
## Chụp chân dung một model ra PNG nền trong. godot --path game -s ../tools/v3/portrait.gd -- <glb res://> <clip> <file png> <cỡ khung> <cao nhìn> <góc>
func _init() -> void: _go.call_deferred()
func _go() -> void:
	var a := OS.get_cmdline_user_args(); var vp := SubViewport.new(); vp.size = Vector2i(512, 512); vp.transparent_bg = true; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.own_world_3d = true; root.add_child(vp)
	var m: Node3D = load(a[0]).instantiate(); vp.add_child(m); m.rotation_degrees.y = float(a[5]); var ap: AnimationPlayer = m.find_children("*", "AnimationPlayer", true, false)[0]; ap.play(a[1]); ap.seek(0.4, true)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#cfc4ff"); e.ambient_light_energy = 0.8; we.environment = e; vp.add_child(we)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-42, 32, 0); l.light_energy = 1.5; vp.add_child(l); var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = float(a[3]); vp.add_child(c); c.position = Vector3(0, float(a[4]) + 2.4, 12); c.look_at(Vector3(0, float(a[4]), 0)); c.current = true
	for i in 6: await process_frame
	vp.get_texture().get_image().save_png(a[2]); quit()
