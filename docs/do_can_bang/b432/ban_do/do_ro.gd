extends "res://tests/test_b43_map.gd"
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://do_ro.json"; Progress.store = SaveStore.new(SV); _xoa(); var ar := OS.get_cmdline_user_args(); var v := int(ar[0])
	await land(v, 1); get_tree().paused = false; tw.set_physics_process(false); Tribe.d().day = int(ar[1]); Tribe.d()["route"] = "safe" if Tribe.needs_route() else ""
	tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw._clear_enemies(); await get_tree().process_frame; var g := {}; var ms := {}
	for q in tw.hunt.find_children("*", "", true, false):
		var t: Node = q
		while t.get_parent() != tw.hunt: t = t.get_parent()
		var k := "%s|%s" % [t.get_class(), String(t.name).rstrip("0123456789").trim_prefix("@")]; if t.scene_file_path != "": k = t.scene_file_path.get_file()
		g[k] = int(g.get(k, 0)) + 1
		if q is MeshInstance3D and q.mesh: var mk: String = q.mesh.resource_path.get_file() if q.mesh.resource_path != "" else q.mesh.get_class(); ms[mk] = int(ms.get(mk, 0)) + 1
	var gl := g.keys(); gl.sort_custom(func(a: String, b: String) -> bool: return g[a] > g[b]); var ml := ms.keys(); ml.sort_custom(func(a: String, b: String) -> bool: return ms[a] > ms[b])
	print("NHOM ", gl.slice(0, 14).map(func(k: String) -> String: return "%s=%d" % [k, g[k]])); print("LUOI ", ml.slice(0, 14).map(func(k: String) -> String: return "%s=%d" % [k, ms[k]]))
	for i in 121:
		tw._drop_hunt(); await get_tree().process_frame; await get_tree().process_frame
		if i % 20 == 0: print("LAN %d vat_the %d node %d tai_nguyen %d bo_nho_KB %d" % [i, Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), Performance.get_monitor(Performance.MEMORY_STATIC) / 1024])
		tw._build_hunt(); tw._clear_enemies(); await get_tree().process_frame
	get_tree().quit()
