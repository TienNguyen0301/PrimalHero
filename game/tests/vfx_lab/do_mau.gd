extends Node3D
## Đo đường đi của màu trong shader không nhận sáng. Mọi ô đều muốn hiện xám 0,6 (153/255). env=0 không môi trường | 1 nền màu | 2 thêm glow | 3 thêm tonemap
const O := {"ALBEDO=0.6 thẳng": "ALBEDO = vec3(0.6);", "pow 2.4": "ALBEDO = pow((vec3(0.6) + 0.055) / 1.055, vec3(2.4));", "uniform source_color": "ALBEDO = c;", "ảnh source_color": "ALBEDO = texture(t, UV).rgb;", "ảnh không gợi ý": "ALBEDO = texture(t2, UV).rgb;", "COLOR đỉnh": "ALBEDO = COLOR.rgb;", "EMISSION 0.6": "ALBEDO = vec3(0.0); EMISSION = vec3(0.6);", "nhân trước a=0.5": "ALBEDO = vec3(0.3); ALPHA = 0.5;"}
func _ready() -> void:
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.size = O.size(); cam.position.z = 5; add_child(cam); var env := 0
	for q in OS.get_cmdline_user_args(): if q.begins_with("env="): env = int(q.right(1))
	if env > 0: var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.2, 0.2, 0.2); e.glow_enabled = env == 2; e.tonemap_mode = Environment.TONE_MAPPER_FILMIC if env == 3 else Environment.TONE_MAPPER_LINEAR; we.environment = e; add_child(we)
	var img := Image.create(8, 8, false, Image.FORMAT_RGBA8); img.fill(Color(0.6, 0.6, 0.6)); var tx := ImageTexture.create_from_image(img); var i := 0
	for k: String in O:
		var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded, fog_disabled%s; uniform vec3 c : source_color = vec3(0.6); uniform sampler2D t : source_color; uniform sampler2D t2; void fragment() { %s }" % [", blend_premul_alpha" if "nhân" in k else "", O[k]]
		var m := ShaderMaterial.new(); m.shader = sh; m.set_shader_parameter("c", Color(0.6, 0.6, 0.6)); m.set_shader_parameter("t", tx); m.set_shader_parameter("t2", tx)
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var q := QuadMesh.new(); q.size = Vector2(0.8, 0.8); mm.mesh = q; mm.instance_count = 1; mm.set_instance_transform(0, Transform3D.IDENTITY); mm.set_instance_color(0, Color(0.6, 0.6, 0.6))
		var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = m; o.position.x = i - O.size() * 0.5 + 0.5; add_child(o); i += 1
	for j in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); i = 0
	for k: String in O: print("DO_MAU env=%d %-22s %d" % [env, k, roundi(im.get_pixel(int(im.get_width() * (i + 0.5) / O.size()), im.get_height() / 2).r * 255)]); i += 1
	get_tree().quit()
