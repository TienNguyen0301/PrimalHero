extends "res://tests/test_b41.gd"
## TÁI HIỆN, không phải test trong regression: mất thú khi bật dấu chân trên bản lưu dừng ngay sau khi hạ trùm (ca 1 và ca 7 của .3). Đi đúng luồng game: Đá Tim → đêm trùm → hạ trùm → tắt app, rồi mở file đó với công tắc dấu chân bật.
## Đỏ trên code .1/.2 là đúng dự kiến; .3 phải làm nó xanh. Tham số: <trùm 1..4>
func _co() -> Array: return Tribe.mounts()
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var v := int((OS.get_cmdline_user_args() + PackedStringArray(["1"]))[0]); SV = "user://do_mat_thu.json"; Progress.store = SaveStore.new(SV)
	for kieu: String in ["chuồng có từ sáng", "chuồng nâng trong ngày trùm"]:
		for ch in range(0, 6):
			Data.poi.on.trail = false; await ngay_trum(v); var that_: bool = ch == 0 or Tribe.opened("pen") and ch <= Tribe.max_lv()
			if kieu == "chuồng có từ sáng": Tribe.st("pen").lv = ch; Progress.s.mounts = {}; Progress.new_mounts(); Progress.commit()  # sáng hôm đó game đã ghi đàn ứng với chuồng này
			else: Tribe.st("pen").lv = 0; Progress.s.mounts = {}; Progress.new_mounts(); Progress.commit(); Tribe.st("pen").lv = ch
			await lay_tim(); await vao_dem(); await _ha(); var d := dia(); var thang: bool = d.rua.flags.has(["won", "won2", "won3", "won4"][v - 1])
			await _mo(false); var truoc := _co(); await _mo(true); var sau := _co(); Progress.new_mounts(); var sang := _co()
			var mat: Array = truoc.filter(func(q: String) -> bool: return not q in sang); ok(thang and mat.is_empty(), "%strùm %d, chuồng %d (%s): trước %d con, mở với dấu chân bật còn %d, mất %s" % ["" if that_ else "[chưa xây được tới cấp này lúc đó] ", v, ch, kieu, truoc.size(), sang.size(), mat])
			if sau != sang: print("  GHI  new_mounts thêm ", sang.filter(func(q: String) -> bool: return not q in sau))
	Data.poi.on.trail = false; print("MAT_THU trùm %d: %d ca, %d ca mất thú" % [v, n, fails]); get_tree().quit()
func _mo(on: bool) -> void:  # nạp đúng file trên đĩa
	if m: m.queue_free(); m = null
	get_tree().paused = false; await get_tree().process_frame; await get_tree().process_frame; get_tree().paused = false; Data.poi.on.trail = on; Progress.load_game()
func _ha() -> void:
	var b: Enemy = null
	for i in 40:
		if tw.boss and is_instance_valid(tw.boss): break
		await sec(0.25)
	tw._clear_enemies() if tw.boss == null else tw.boss.health.hit(9999999, 1.0, 1.0, false)
	for i in 60:
		if dia_prep() == "won": return
		for e in tw.enemies: if is_instance_valid(e) and not e.health.dead: e.health.hit(9999999, 1.0, 1.0, false)
		await sec(0.25)
	print("SAI chưa hạ được trùm ", dia_prep())
