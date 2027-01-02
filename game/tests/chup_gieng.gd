extends "res://tests/chup_ngay.gd"
## Chụp chuyến Giếng Đá: cổng trên lưng, màn chọn, từng phòng, trao kiểu đánh, kết quả. Chỉ để NHÌN. Tham số: tu=<ngày> out=<thư mục>
func _lam() -> void:
	set_process(false); await _cho(3.4); await _dong(); g.hud.set_process(true); await _cho(1.0); await _shot("00lang"); var sg := tw.get_node_or_null("side_gate"); print("CHUP cong ", sg, " ", sg.visible if sg else null, " ", sg.global_position - TurtleWorld.BACK if sg else null, " up ", sg._up if sg else 0, " ", Side.shown(), " ", tw.cyc.phase, " ", tw._bid, " awake ", tw.awake)
	if a.has("cong"):
		await _cho(2.6); await _shot("01cong_a"); _tele(TurtleWorld.BACK + SideGate.out(tw) + Vector3(0.9, 0, 2.2)); await _cho(1.4); await _shot("01cong_b")
		if a.has("thoi"): get_tree().quit(); return
	g._side({}); await _cho(0.8); await _shot("02man"); await _dong()
	if g.open: g.open.close()
	await _cho(0.3); tw.side_enter("gieng"); await _cho(1.2)
	if tw.trip == null: print("KHONG VAO DUOC ", Side.wait("gieng")); get_tree().quit(1); return
	tw.player.health.immune = true; await _shot("03vao"); var st := tw.story; var k := 4
	var tt: Dictionary = tw.trip.q.secret; print("NODE ", get_tree().get_node_count(), " hunt ", tw.hunt.find_children("*", "", true, false).size())
	while st and is_instance_valid(st) and tw.trip and k < 30:
		var s := st.now()
		if s.is_empty(): break
		var i0 := st.idx; var aim := st.aim(); var q: Vector3 = aim.get("p", tw.player.global_position); var m := "%02d%s" % [k, s.id]
		print("== ", s.id, " toi ", q)
		if s.id == "chay":
			_tele(Vector3(7, 0, -25.2)); await _cho(0.6); await _shot(m + "_0"); _tele(Vector3(13.3, 0, -22.0)); await _cho(1.1); await _shot(m + "_1")
			for i in 240:
				if tw.trip == null or not is_instance_valid(st) or st.idx != i0: break
				tw.player.global_position += Vector3(0, 0, 0.085 if i % 4 else 0.16); await get_tree().physics_frame
				if i in [50, 110, 170]: await _shot(m + "_x%d" % i)
				if i in [6, 16, 26, 36, 46]: g.hud.visible = false; await _shot("sach_%d" % i); g.hud.visible = true
			await _shot(m + "_xong"); k += 1; continue
		_tele(q + Vector3(0.3, 0, 2.2 if s.id != "ra" else -0.6)); await _cho(1.0)
		if tw.trip and st.idx == i0: await _shot(m)
		if s.id == "loi": await _dung(Vector3(0, 0, 10.2), 1.6); await _shot(m + "_lan"); await _dung(Vector3(-2, 0, 5.8), 1.1); await _shot(m + "_lan2")
		for i in 90:
			if tw.trip == null or not is_instance_valid(st) or st.done() or st.idx != i0: break
			for e in tw.enemies.duplicate():
				if is_instance_valid(e) and not e.health.dead and i > 3: e.health.hold = false; e.health.plate = 1.0; e.health.hit(99999, 1.0, 1.0, false)
			if s.id == "mo" and i > 3: tw.terrain.find("da_tron")
			var b := st.aim(); await _toi_(b.get("p", tw.player.global_position))
			if i == 1 and s.id in ["loi", "o_thu", "cuu"]: await _shot(m + "_b")
			if s.id == "mo" and i == 8: st._finish()
		if tw.trip and is_instance_valid(st) and st.idx == i0: print("KET o buoc ", s.id); break
		if s.id == "o_thu":
			_tele(Vector3(12.5, 0, 20.5)); await _cho(0.6); await _shot(m + "_tuong"); tw.terrain.break_wall(String(tt.wall)); await _cho(0.5); _tele(Vector3(12.5, 0, 14.6)); await _cho(0.5); await _shot(m + "_ruong"); _tele(Vector3(12.5, 0, 13.4)); await _cho(0.7); await _shot(m + "_moi")
		if s.id == "kieu": await _cho(0.4); await _shot(m + "_nhan"); await _cho(1.2); await _shot(m + "_nhan2")
		k += 1
	await _cho(1.5); await _shot("90ve"); print("got ", Tribe.d().get("side"), Tribe.d().get("variant")); print("CHUP XONG"); get_tree().quit(0)
