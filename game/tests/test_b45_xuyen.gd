extends "res://tests/test_b43_map.gd"
## Test ALPHA: hero không đi lọt qua vật nhìn thấy được. Mọi vật cao từ CAO trở lên trong vùng đi được (vùng săn và trên lưng cự thú) phải có khối chặn ở tâm.
## Chỗ cho đi xuyên có chủ đích phải nằm trong danh sách CHO, kèm lý do.
const CAO := 0.9
const CHO := {"bld_fence": "rào phía đuôi là lối hero xuống đất, chỉ chặn quái", "hero_": "dân làng đi lại, chặn thì kẹt hero trong làng hẹp"}
var t0 := Time.get_ticks_msec()
var thieu := {}  # loại -> [số vật, số lọt, cao nhất, ví dụ]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b45_xuyen.json"
	var bad: Array = []
	var ar := OS.get_cmdline_user_args(); var v1 := int(ar[0]) if ar.size() > 0 and ar[0] != "" else 0
	var lung := ar.size() == 0 or ar[0] in ["", "lung"]
	if not (ar.size() > 0 and ar[0] == "lung"):
		for v: int in ([v1] if v1 > 0 else range(1, 6)): await _vung_(v, "turtle", false, bad)
	if lung: await _lung()
	var ks := thieu.keys(); ks.sort()
	for k: String in ks: print("  VAT  ", k, " ", thieu[k])
	for k: String in ks: if CHO.keys().any(func(q: String) -> bool: return k.begins_with("lưng") and q in k): print("  CHO PHÉP ", k)
	for k: String in ks: if not CHO.keys().any(func(q: String) -> bool: return k.begins_with("lưng") and q in k): ok(int(thieu[k][1]) == 0, "%s: %d/%d vật đi xuyên được, ví dụ %s" % [k, thieu[k][1], thieu[k][0], thieu[k][3]])
	ok(so >= (5 if v1 > 0 else 0 if ar.size() > 0 and ar[0] == "lung" else 45) and bad.is_empty(), "%d bản đồ, mọi chỗ vẫn tới và về được %s" % [so, bad.slice(0, 5)])
	print("B45_XUYEN: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)

func _mot(v: int, c: int, r: String, e: String, vet: bool, bad: Array) -> void:
	await super(v, c, r, e, vet, bad)
	await get_tree().physics_frame; await get_tree().physics_frame
	var ten := "ngày %d %s %s" % [Tribe.day(), r, e]
	for p: Vector3 in tw.hunt.get_meta("bui", []): _soi("bụi rải", AABB(p + Vector3(-0.8, 0, -0.8), Vector3(1.6, 1.4, 1.6)), ten)  # vật vẽ gộp: headless không giữ vị trí từng bản nên lấy từ chỗ rải
	for q in tw._nodes + tw.work: _soi("mỏ:" + String(q.get("kind", q.get("job", ""))) + (" của dân" if q.has("job") else ""), _hop(q.n), ten)
	for k: String in tw._special: _soi("đặc biệt:" + k, _hop(_con(tw._special[k])), ten)
	if tw._cage: _soi("lồng", _hop(tw._cage), ten)
func _con(o: Node3D) -> Node3D:  # quầy lái buôn là một nút rỗng: soi chính ông lái buôn
	return o.get_child(0) if o.get_child_count() == 1 and o.get_script() == null and o.get_child(0) is Node3D and o.get_child(0).position.length() > 0.5 else o
func _hop(o: Node3D) -> AABB:
	var b := AABB(o.global_position, Vector3.ZERO)
	for q: MeshInstance3D in o.find_children("*", "MeshInstance3D", true, false): b = b.merge(q.global_transform * q.get_aabb())
	return b
func _soi(loai: String, b: AABB, ten: String) -> void:
	var c := b.get_center(); var p := Vector3(c.x, 0.7, c.z)
	if b.end.y < CAO or absf(p.x - 8.0) > 38.0 or absf(p.z) > 46.0 or p.x < -29.5 or p.z < -29.5 or p.z > 29.5 and p.x < 27.5: return
	var q := PhysicsPointQueryParameters3D.new(); q.position = p; q.collision_mask = 1
	var lot := tw.get_world_3d().direct_space_state.intersect_point(q).is_empty()
	if not thieu.has(loai): thieu[loai] = [0, 0, 0.0, ""]
	thieu[loai][0] += 1; thieu[loai][2] = maxf(thieu[loai][2], snappedf(b.end.y, 0.01))
	if lot: thieu[loai][1] += 1; thieu[loai][3] = "%s ở %s rộng %.1f×%.1f cao %.1f" % [ten, p.snappedf(0.1), b.size.x, b.size.z, b.end.y]

func _lung() -> void:  # trên lưng sáu cự thú, làng đủ nhà cấp 4: mọi vật đứng trên sàn
	for b: String in Data.beasts.items:
		await land(5, 1); for id: String in Data.buildings.items: Tribe.st(id).lv = 4
		if not b in Tribe.d().get("beasts", []) and Tribe.d().has("beasts"): Tribe.d().beasts.append(b)
		Tribe.d()["beast"] = b; tw._move_in(); await get_tree().physics_frame; await get_tree().physics_frame
		for o: Node in tw.back.get_children():
			if not o is Node3D or o is StaticBody3D or o is MultiMeshInstance3D or o == tw.player or o is Enemy: continue
			var h := _hop(o); var ce := h.get_center()
			if h.size.x > 7.0 or h.size.z > 7.0 or tw.inside(ce).distance_to(Vector3(ce.x, ce.y, ce.z)) > 0.05 or h.position.y > 1.5: continue  # cả sàn, thứ ngoài mép, thứ treo trên cao
			_soi_lung("lưng %s: %s" % [b, _ten(o)], h)
func _ten(o: Node) -> String:
	for q: Node in [o] + o.find_children("*", "", true, false):
		if q.scene_file_path != "": return q.scene_file_path.get_file()
	return o.name + " " + str(o.get_script().resource_path.get_file() if o.get_script() else o.get_class())
func _soi_lung(loai: String, b: AABB) -> void:
	var p := b.get_center(); p.y = 0.7
	if b.size.y < CAO: return
	var q := PhysicsPointQueryParameters3D.new(); q.position = p; q.collision_mask = 1
	if not thieu.has(loai): thieu[loai] = [0, 0, 0.0, ""]
	thieu[loai][0] += 1; thieu[loai][2] = maxf(thieu[loai][2], snappedf(b.size.y, 0.01))
	if tw.get_world_3d().direct_space_state.intersect_point(q).is_empty(): thieu[loai][1] += 1; thieu[loai][3] = "ở %s rộng %.1f×%.1f" % [(p - TurtleWorld.BACK).snappedf(0.1), b.size.x, b.size.z]
