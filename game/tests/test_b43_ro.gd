extends "res://tests/test_b43_map.gd"
## Test B4.3.2.2: rò rỉ. 120 lần xuống đất và hai lượt đi qua cả năm vùng, đếm sau khi giao diện đã yên.
## Mới vào vùng thì thanh báo món mới lần lượt nạp icon trong khoảng 20 giây: vật thể tăng tới một mức cố định dù không dựng bản đồ nào. Đo ngay lúc đó sẽ tưởng là rò rỉ (+76 vật thể ghi ở .1).
const YEN := 1800
func _dem_() -> Dictionary: return {"node": Performance.get_monitor(Performance.OBJECT_NODE_COUNT), "mo_coi": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), "vat_the": Performance.get_monitor(Performance.OBJECT_COUNT), "tai_nguyen": Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), "KB": int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1024)}
func _hieu(a: Dictionary, b: Dictionary) -> Dictionary:
	var o := {}
	for k: String in a: o[k] = int(b[k]) - int(a[k])
	return o
func _khung_hinh(k: int) -> void:
	for i in k: await get_tree().process_frame
func _sach(o: Dictionary) -> bool: return o.node == 0 and o.mo_coi == 0 and o.vat_the == 0 and o.tai_nguyen == 0
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b43_ro.json"; Progress.store = SaveStore.new(SV); _xoa()
	await land(5, 1); get_tree().paused = false; tw.set_physics_process(false); tw._drop_hunt(); await _khung_hinh(3); var a := _dem_(); await _khung_hinh(YEN); var b := _dem_(); print("  DO   vừa vào vùng, để yên %d khung, không dựng gì: %s" % [YEN, _hieu(a, b)]); a = _dem_(); await _khung_hinh(YEN); b = _dem_(); print("  DO   để yên thêm %d khung: %s" % [YEN, _hieu(a, b)])
	for q: Array in [[5, 5, ""], [4, 10, "danger"], [2, 2, "safe"]]:
		await land(q[0], 1); get_tree().paused = false; tw.set_physics_process(false); await _khung_hinh(YEN); _ngay_(q[0], q[1]); Tribe.d()["route"] = q[2]
		for i in 125:
			tw._drop_hunt(); await _khung_hinh(2)
			if i == 4: a = _dem_()
			if i == 124: b = _dem_()
			else: tw._build_hunt(); tw._clear_enemies(); await _khung_hinh(1)
		var h := _hieu(a, b); ok(_sach(h) and h.KB < 256, "vùng %d ngày %d %s: 120 lần xuống đất không để lại gì %s" % [q[0], Tribe.day(), q[2], h])
	var moc: Array = []
	for vong in 3:
		for v in range(1, 6):
			if v == 1: await fresh(1, {"bench": 1}, [], 100, 100)
			else: await land(v, 1)
			get_tree().paused = false; tw.set_physics_process(false)
			for c in range(1, int(Tribe.LENS[v - 1]) + 1):
				_ngay_(v, c)
				for r: String in ["safe", "danger"] if Tribe.needs_route() else [""]: Tribe.d()["route"] = r; tw._drop_hunt(); await _khung_hinh(1); tw._build_hunt(); await _khung_hinh(1)
			tw._drop_hunt(); await _khung_hinh(2)
		await fresh(1, {"bench": 1}, [], 100, 100); get_tree().paused = false; tw.set_physics_process(false); tw._drop_hunt(); await _khung_hinh(YEN); moc.append(_dem_())
	var h2 := _hieu(moc[0], moc[2]); ok(_sach(h2) and h2.KB < 512, "hai lượt qua cả năm vùng, dựng mọi bản đồ: không để lại gì %s (lượt hai %s)" % [h2, _hieu(moc[0], moc[1])])
	print("B43_RO: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)
