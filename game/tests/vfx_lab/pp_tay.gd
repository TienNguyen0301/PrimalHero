## Phương pháp 2: flipbook VẼ TAY (tools/vfx/ve_tay_lua.py), 24 khung lặp kín, lưới 6x4 ô 256. Hai lớp lệch pha lệch tốc để khó nhận ra điểm lặp, thêm tàn bay.
static func make(parent: Node3D, p: Vector3) -> Node3D:
	var f := Node3D.new(); parent.add_child(f); f.position = p
	var tex: Texture2D = load("res://tests/vfx_lab/lua_tay.webp")
	var q := QuadMesh.new()
	# pha (khung), cỡ, lật, đậm, khung/giây, đẩy tới trước, thứ tự, lệch ngang
	for a: Array in [[11.0, 1.8, -1.0, 1.0, 13.0, 0.62, 2, 0.19], [0.0, 2.45, 1.0, 1.0, 16.0, 0.85, 3, -0.02]]:
		var m := ShaderMaterial.new(); m.shader = FxFire.sh("lua_chuoi"); m.render_priority = a[6]
		for kv: Array in [["tex", tex], ["luoi", Vector2(6, 4)], ["khung", 24.0], ["goc", 0.39], ["pha", a[0]], ["co", a[1]], ["lat", a[2]], ["manh", a[3]], ["fps", a[4]], ["day", a[5]], ["gio", 0.06]]: m.set_shader_parameter(kv[0], kv[1])
		var o := MeshInstance3D.new(); o.mesh = q; o.material_override = m; o.position.x = a[7]; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 9, 8)); f.add_child(o)
	var em := ShaderMaterial.new(); em.shader = FxFire.sh("tan_lua"); em.render_priority = 4
	for kv: Array in [["cao", 2.6], ["rong", 0.32], ["co", 0.06], ["k", 1.0], ["gio", 0.4]]: em.set_shader_parameter(kv[0], kv[1])
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q; mm.instance_count = FxTier.count(14)
	for i in mm.instance_count: mm.set_instance_transform(i, Transform3D.IDENTITY)
	var e := MultiMeshInstance3D.new(); e.multimesh = mm; e.material_override = em; e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; e.custom_aabb = AABB(Vector3(-4, -1, -4), Vector3(8, 9, 8)); f.add_child(e)
	return f
