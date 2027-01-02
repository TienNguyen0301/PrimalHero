extends "res://tests/chup_ngay.gd"
## Chụp các màn quanh Cổng Đá: chọn chuyến, kết quả hai chuyến mới, bản đồ 45 ngày. tu=<ngày> out=<thư mục>
func _lam() -> void:
	set_process(false); await _cho(1.0); await _dong()
	if g.open: g.open.close()
	await _cho(0.2); if int(a.tu) > 9: Side.record("gieng", {"win": true, "stars": 5, "time": 104.0, "got": ["nap"]})
	g._side({}); await _cho(0.9); await _shot("cong"); g.open.close(); await _cho(0.2)
	if int(a.tu) >= 13:
		for id: String in ["heo", "ham"]:
			if Side.wait(id) != "": continue
			tw.side_enter(id); await _cho(2.0); tw.trip.time = 131.0; tw.trip.act.clean = true
			if id == "ham": tw.trip._learn("chong", tw.player.global_position)
			tw.trip.finish(); await _cho(3.0); await _shot("kq_" + id); if g.open: g.open.close()
			await _cho(0.3)
	g._show(Late.make("turtle/journey_screen")); await _cho(1.0); await _shot("map"); print("CHUP XONG"); get_tree().quit(0)
