extends "res://tests/test_b41.gd"
## Công cụ, không thuộc regression: cho CODE BASELINE 775b8bc tự ghi ra bản lưu mẫu của ca 1 và ca 7, đi đúng luồng game (Đá Tim → đêm trùm → hạ trùm → tắt app). Tham số: <trùm 1..4> <thư mục ra>
## Tên file: ca1_trum2_chuong4.json, ca7_trum2_chuong1_2.json. du_kien_<trùm>.json: đàn mà người chơi đang thấy lúc tắt app.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var a := OS.get_cmdline_user_args(); var v := int(a[0]); SV = "user://tao_thu.json"; Progress.store = SaveStore.new(SV); var dk := {}
	for ch in range(0, 6):
		await ngay_trum(v); if ch > 0 and (not Tribe.opened("pen") or ch > Tribe.max_lv()): print("BO  trùm %d chuồng %d: lúc đó chưa xây được" % [v, ch]); continue
		_dan_san(ch); Progress.commit(); await lay_tim(); await vao_dem(); await _ha(); _cat("ca1_trum%d_chuong%d" % [v, ch], dk, a[1])
	for ch in range(1, 5):  # sáng còn chuồng cấp ch, góp đủ đồ lên cấp ch + 1 rồi vào đêm trùm ngay, trước khi cảnh dựng nhà diễn xong
		await ngay_trum(v); if not Tribe.opened("pen") or ch + 1 > Tribe.max_lv(): continue
		_dan_san(ch); Progress.commit(); await lay_tim(); await gop_chuong(); print("  GHI  ca 7 trùm %d: chuồng %d, đàn trong bản lưu %s" % [v, Tribe.lv("pen"), Progress.s.mounts.keys()])
		tw.begin_night(); _cat("ca7_trum%d_chuong%d_%d" % [v, ch, ch + 1], dk, a[1]); await ve(0.4)
	var f := FileAccess.open("%s/du_kien_%d.json" % [a[1], v], FileAccess.WRITE); f.store_string(JSON.stringify(dk, "\t")); f.close(); get_tree().quit()
func _dan_san(ch: int) -> void: Tribe.st("pen").lv = ch; Progress.s.mounts = {}; Progress.new_mounts(); Progress.s.mount = ""  # sáng hôm đó game đã ghi đàn ứng với chuồng này
func gop_chuong() -> void:  # đứng trong ô, để TurtleWorld._give tự góp; kho đủ đồ
	Progress.s.wallet.wood = 5000; Progress.s.wallet.stone = 5000; var c0 := Tribe.lv("pen"); tw.player.global_position = tw.plot_pos("pen"); var i := 0
	while Tribe.lv("pen") == c0 and i < 6000: i += 1; tw.player.global_position = tw.plot_pos("pen"); await get_tree().physics_frame
	ok(Tribe.lv("pen") == c0 + 1, "góp đủ thì chuồng lên cấp %d sau %d nhịp" % [c0 + 1, i])
func _cat(ten: String, dk: Dictionary, out: String) -> void:  # đúng từng chữ file trên đĩa
	var t := FileAccess.get_file_as_string(SV); var f := FileAccess.open("%s/%s.json" % [out, ten], FileAccess.WRITE); f.store_string(t); f.close(); dk[ten] = Tribe.mounts(); print("  LUU  %s: thấy %d con, trong đàn %d" % [ten, Tribe.mounts().size(), JSON.parse_string(t).mounts.size()])
func _ha() -> void:
	for i in 40:
		if tw.boss and is_instance_valid(tw.boss): break
		await sec(0.25)
	if tw.boss: tw.boss.health.hit(9999999, 1.0, 1.0, false)
	for i in 60:
		if dia_prep() == "won": return
		for e in tw.enemies: if is_instance_valid(e) and not e.health.dead: e.health.hit(9999999, 1.0, 1.0, false)
		await sec(0.25)
	ok(false, "chưa hạ được trùm %s" % dia_prep())
