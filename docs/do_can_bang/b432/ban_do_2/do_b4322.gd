extends "res://tests/test_b43_map.gd"
## Đo B4.3.2.2, chỉ đo không sửa. Tham số: may | ve <thư mục ảnh> ; tham số cuối "cu" = tắt khung mới (để so gộp lưới trên đúng một bản đồ).
const CANH := [[1, 4, ""], [2, 7, "danger"], [3, 11, "danger"], [4, 14, "danger"], [5, 5, ""]]
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var ar := OS.get_cmdline_user_args(); SV = "user://do_b4322.json"; Progress.store = SaveStore.new(SV); _xoa(); DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0
	if "cu" in ar and Data.layouts.has("days"): for k: String in ["A", "B", "C", "F"]: Data.layouts.on[k] = false
	for q: Array in CANH:
		if q[0] == 1: await fresh(1, {"bench": 1}, [], 100, 100)
		else: await land(q[0], 1)
		get_tree().paused = false; tw.set_physics_process(false); _ngay_(q[0], q[1]); Tribe.d()["route"] = q[2]
		if ar[0] == "may": await _may(q)
		else: await _ve(q, ar[1])
	get_tree().quit()
func _giua(l: Array) -> Array: l.sort(); return [snappedf(l[l.size() / 10], 0.01), snappedf(l[l.size() / 2], 0.01)]  # phân vị 10% (ít dính việc khác của máy) và trung vị
func _may(q: Array) -> void:
	var tb: Array = []; var tg: Array = []; var tl: Array = []; tw._drop_hunt(); await get_tree().process_frame
	for i in 24:
		var a := Time.get_ticks_usec(); tw._build_hunt(); tb.append((Time.get_ticks_usec() - a) / 1000.0); await get_tree().process_frame; tw._clear_enemies(); await get_tree().process_frame
		a = Time.get_ticks_usec(); tw._drop_hunt(); await get_tree().process_frame; tg.append((Time.get_ticks_usec() - a) / 1000.0); await get_tree().process_frame
	seed(5); tw._build_hunt(); tw.at = "hunt"; tw.zone = "hunt"; tw.root = tw.hunt; tw.solids = tw._hsol; tw._fades = tw._hfade; tw.guide.org = Vector3(8, 0, 5); tw.guide.build(); p.health.immune = true; tw.cyc.left = 999.0; tw.cyc.phase = DayCycle.P.DAY; var l := tw.hunt.find_children("*", "", true, false); var dong := 0; var va := 0; var vt := {}
	for x in l:
		if x is CollisionObject3D and not x is CharacterBody3D or x is CollisionShape3D and not x.get_parent() is CharacterBody3D: va += 1
		if x is Node3D: vt[x] = x.global_transform
	for i in 240:  # đi quanh cùng một vòng, đo riêng một nhịp luật của thế giới
		var g := TAU * i / 240.0; p.global_position = tw.inside(Vector3(2.0 + cos(g) * 17.0, 0, sin(g) * 17.0)); var a := Time.get_ticks_usec(); tw._physics_process(1.0 / 60.0); tl.append((Time.get_ticks_usec() - a) / 1000.0); await get_tree().physics_frame
	for x: Variant in vt: if is_instance_valid(x) and (x as Node3D).is_inside_tree() and (x as Node3D).global_transform != vt[x]: dong += 1
	print("MAY " + JSON.stringify({"vung": q[0], "ngay": Tribe.day(), "khung": tw.def.get("map", "cũ"), "node_ca_quai": l.size(), "node_dong": dong, "va_cham": va, "dung_ms": _giua(tb), "go_ms": _giua(tg), "luat_ms": _giua(tl), "luat_p95": snappedf(tl[int(tl.size() * 0.95)], 0.01)}))
func _ve(q: Array, d: String) -> void:
	seed(5); tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw._clear_enemies(); tw.at = "hunt"; tw.zone = "hunt"; tw.root = tw.hunt; tw._doze(true); tw.solids = tw._hsol; tw._fades = tw._hfade; tw._look() if tw.has_method("_look") else null; var ve: Array = []; var tg: Array = []; var i := 0
	for c: Vector3 in [Vector3(26, 0, 19), Vector3(12, 0, 5), Vector3(0, 0, -10), Vector3(-16, 0, 8), Vector3(-18, 0, -14)]:
		p.global_position = tw.inside(c); p.velocity = Vector3.ZERO; tw._snap_cam(); tw._fade_blockers()
		for j in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw; ve.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))); tg.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		if d != "-": get_viewport().get_texture().get_image().save_png("%s/v%d_%d.png" % [d, q[0], i])
		i += 1
	print("VE " + JSON.stringify({"vung": q[0], "ngay": Tribe.day(), "khung": tw.def.get("map", "cũ"), "luot_ve": ve, "tam_giac": tg}))
