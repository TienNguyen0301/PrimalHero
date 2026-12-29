extends Node
## Màn mở đầu: nạp dữ liệu, chọn hero, chơi tiếp hoặc chơi mới. Lỗi dữ liệu có nút thử lại.
var ui: Control
var stage: Node3D
var model: Node3D
var hero_name: Label
var faces: HBoxContainer
var ids: Array = Data.HEROES.keys()
var i: int = 0

func _ready() -> void:
	Progress.set_mode("classic")
	if Data.error == "": Progress.load_game()
	Audio.music("bgm_trai"); i = maxi(0, ids.find(Progress.s.hero))
	var layer := CanvasLayer.new(); add_child(layer); ui = Control.new(); ui.theme = UiKit.theme(); ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); layer.add_child(ui); _build()

func _build() -> void:
	for c in ui.get_children():
		c.queue_free()
	if Data.error != "":
		var e := CenterContainer.new(); e.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); ui.add_child(e); var v := UiKit.col(30); e.add_child(v); v.add_child(UiKit.label(Data.error, 42, UiKit.CREAM, null, true)); v.add_child(UiKit.button("Thử lại", func() -> void:
			if Data.load_all(): Progress.load_game()
			_build(), UiKit.AMBER))
		return
	if Progress.store.locked: (load("res://scripts/turtle/turtle_boot.gd") as GDScript).call("stop", self); return
	_stage()
	var v := UiKit.col(0); v.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); v.offset_top = 150; ui.add_child(v)
	var t := UiKit.label("PRIMAL HERO", 132, UiKit.AMBER, UiKit.title, true); t.add_theme_constant_override("outline_size", 34); t.add_theme_color_override("font_outline_color", UiKit.BG); v.add_child(t)
	var s := UiKit.label("Rừng Sỏi", 50, UiKit.CREAM, UiKit.bold, true); s.add_theme_constant_override("outline_size", 16); s.add_theme_color_override("font_outline_color", UiKit.BG); v.add_child(s)
	var b := UiKit.col(18); b.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); b.grow_vertical = Control.GROW_DIRECTION_BEGIN; b.offset_bottom = -70 - UiKit.safe(ui).w; ui.add_child(b); var bw := minf(1000, ui.get_viewport_rect().size.x - 40)
	hero_name = UiKit.outlined(UiKit.label("", 84, UiKit.CREAM, UiKit.title, true), 20); b.add_child(hero_name)
	faces = UiKit.row(6); faces.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(faces)
	for k in ids.size():
		var f := Button.new(); f.custom_minimum_size = Vector2(196, 196); f.focus_mode = Control.FOCUS_NONE; f.flat = true; f.pressed.connect(func() -> void: Audio.sfx("ui_bam", 0.7); i = k; _show())
		for sn: String in ["normal", "hover", "pressed"]:
			f.add_theme_stylebox_override(sn, StyleBoxEmpty.new())
		f.draw.connect(func() -> void:
			var on := i == k; UiKit.draw_portrait(f, ids[k], Rect2(Vector2.ZERO, f.size).grow(0 if on else -16), not on)
			if on:
				f.draw_arc(f.size * 0.5, 70, 0, TAU, 48, UiKit.AMBER, 7, true)); faces.add_child(f)
	var saved := Progress.load_source != "new" and Progress.load_source != "reset"
	var st := UiKit.button("Chơi tiếp · cấp %d" % int(Progress.s.level) if saved else "Bắt đầu", _play, UiKit.AMBER); st.custom_minimum_size = Vector2(bw, 160); st.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; st.add_theme_font_size_override("font_size", 56); b.add_child(st)
	var q := UiKit.row(20); q.custom_minimum_size.x = bw; q.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; b.add_child(q)
	if saved:
		var n := UiKit.button("Chơi mới", _ask_new); n.size_flags_horizontal = Control.SIZE_EXPAND_FILL; q.add_child(n)
	var c := UiKit.button("Cài đặt", func() -> void:
		var x := SettingsScreen.new(); x.in_game = false; ui.add_child(x)); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; q.add_child(c)
	var r := UiKit.button("Sang Beastback", func() -> void: get_tree().change_scene_to_file("res://scenes/boot/rua.tscn")); r.custom_minimum_size.x = bw; r.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; b.add_child(r); _show()

func _ask_new() -> void:
	var s := ConfirmScreen.new(); s.text = "Chơi mới sẽ xóa tiến trình hiện tại trên máy này (cấp %d)." % int(Progress.s.level); s.on_yes = (func() -> void: Progress.s.hero = ids[i]; Progress.new_game(); get_tree().change_scene_to_file("res://scenes/world/main.tscn")); ui.add_child(s)

func _stage() -> void:
	if stage:
		return
	stage = Node3D.new(); add_child(stage); var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("#5c7f55"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#c4d2dc"); e.ambient_light_energy = 0.45; e.fog_enabled = true; e.fog_mode = Environment.FOG_MODE_DEPTH; e.fog_light_color = Color("#8fb37c"); e.fog_depth_begin = 9; e.fog_depth_end = 22; e.fog_density = 0.8; env.environment = e; stage.add_child(env)
	var li := DirectionalLight3D.new(); li.rotation_degrees = Vector3(-42, -35, 0); li.light_color = Color("#fff0d6"); li.light_energy = 1.15; li.shadow_enabled = true; stage.add_child(li)
	var w := World.new(); var b := ZoneBuilder.new(w, stage); b.rng.seed = 5; b.paths = [[[0, 4], [0, -1]]]; b.ground(18, [Vector3(0, 0, 2.0)])
	for q: Array in [["env_tree_canopy_a", -3.4, -3.6, 0.4, 1.1], ["env_tree_fern", 3.4, -3.0, 0.0, 1.05], ["env_tree_canopy_b", 0.8, -7.0, 0.8, 1.2], ["env_checkpoint", 2.3, -0.9, -0.4, 0.9], ["env_boulder_moss", -2.5, -1.2, 0.5, 0.75], ["env_fern_cluster", -1.9, 0.9, 0, 0.7], ["env_bush_berries", 2.4, 0.9, 0, 0.6], ["env_tree_canopy_b", -6.5, -7.5, 0, 1.2], ["env_tree_canopy_a", 6.5, -8, 0, 1.2]]:
		b.put(q[0], Vector3(q[1], 0, q[2]), q[3], q[4])
	w.free(); var cam := Camera3D.new(); cam.fov = 32; cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.position = Vector3(0, 1.75, 7.6); cam.rotation_degrees.x = -7; stage.add_child(cam); cam.current = true

func _show() -> void:
	if model:
		model.queue_free()
	model = Data.model("heroes", "hero_" + String(ids[i])).instantiate(); stage.add_child(model); Toon.apply(model); var ap := Toon.anim(model); Toon.loops(ap, ["Idle"]); ap.play("Celebrate"); ap.queue("Idle"); hero_name.text = Data.HEROES[ids[i]]
	for f: Control in faces.get_children():
		f.queue_redraw()

func _play() -> void: Progress.s.hero = ids[i]; Progress.save(); get_tree().change_scene_to_file("res://scenes/world/main.tscn")
func _go() -> void: _build()  # phục hồi bản lưu hỏng một phần xong, xem turtle_boot.stop
