extends "res://tests/test_b43_map.gd"
## Mốc cấu trúc bản đồ săn (B4.3.2.0/.1), chỉ đo, không sửa gì. Tham số: mã cự thú. Mỗi vùng lấy bản đồ nhiều node nhất, rồi 30 lần dựng và gỡ để tìm rò rỉ.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var con: String = OS.get_cmdline_user_args()[0]; SV = "user://do_ban_do_%s.json" % con; Progress.store = SaveStore.new(SV); _xoa()
	for v in range(1, 6):
		if v == 1: await fresh(1, {"bench": 1}, [], 100, 100)
		else: await land(v, 1)
		get_tree().paused = false; tw._bid = con; tw._bd = Beast.of(con); tw.set_physics_process(false); var d := Tribe.d(); var hon := {}
		for c in range(1, int(Tribe.LENS[v - 1]) + 1):
			d.day = int(NGAY[v]) + c - 1; d.erase("event")
			for r: String in ["safe", "danger"] if Tribe.needs_route() else [""]:
				d["route"] = r; var o := await _dem(); o["ngay"] = Tribe.day(); o["loi"] = r
				if hon.is_empty() or o.tong > hon.tong: hon = o
		d.day = int(hon.ngay); d["route"] = hon.loi; var l: Array = []; var tb: Array = []; var tg: Array = []
		for i in 30:
			var a := Time.get_ticks_usec(); tw._build_hunt(); tb.append((Time.get_ticks_usec() - a) / 1000.0); tw.at = "hunt"; await get_tree().process_frame
			a = Time.get_ticks_usec(); tw._clear_enemies(); tw._drop_hunt(); await get_tree().process_frame; tg.append((Time.get_ticks_usec() - a) / 1000.0); await get_tree().process_frame; tw.at = "back"
			l.append([Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)])
		var dau: float = tb[0]; tb.sort(); tg.sort(); hon["dung_lan_dau_ms"] = snappedf(dau, 0.1); hon["dung_giua_ms"] = snappedf(tb[15], 0.1); hon["dung_cao_ms"] = snappedf(tb[28], 0.1); hon["go_giua_ms"] = snappedf(tg[15], 0.1)
		hon["ro_node_10_30"] = l[29][0] - l[9][0]; hon["ro_mo_coi"] = l[29][1] - l[9][1]; hon["ro_vat_the"] = l[29][2] - l[9][2]; hon["ro_tai_nguyen"] = l[29][3] - l[9][3]; print("MAP " + JSON.stringify(hon.merged({"con": con, "vung": v})))
	get_tree().quit()
func _dem() -> Dictionary:
	tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw.at = "hunt"; await get_tree().process_frame; var ca := tw.hunt.find_children("*", "", true, false).size(); tw._clear_enemies(); await get_tree().process_frame
	var l := tw.hunt.find_children("*", "", true, false); var o := {"ca_quai": ca, "tong": l.size(), "xu_ly": 0, "vat_ly": 0, "va_cham": 0, "luoi": 0, "luoi_khac_nhau": 0, "chuyen_dong": 0, "hoat_hinh": 0, "hat": 0, "den": 0, "khoi_chan": tw._hsol.size(), "mo": tw._nodes.size(), "theo_lop": {}}; var ms := {}; var vt := {}
	for q in l:
		if q.is_processing(): o.xu_ly += 1
		if q.is_physics_processing(): o.vat_ly += 1
		if q is CollisionObject3D or q is CollisionShape3D: o.va_cham += 1
		if q is MeshInstance3D: o.luoi += 1; ms[q.mesh] = true
		if q is AnimationPlayer: o.hoat_hinh += 1
		if q is GPUParticles3D or q is CPUParticles3D: o.hat += 1
		if q is Light3D: o.den += 1
		if q is Node3D: vt[q] = q.global_transform
		o.theo_lop[q.get_class()] = int(o.theo_lop.get(q.get_class(), 0)) + 1
	for i in 30: await get_tree().process_frame
	for q: Variant in vt:
		if is_instance_valid(q) and (q as Node3D).is_inside_tree() and (q as Node3D).global_transform != vt[q]: o.chuyen_dong += 1
	o.luoi_khac_nhau = ms.size(); return o
