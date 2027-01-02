extends "res://tests/chup_ngay.gd"
## Chụp một chuyến phụ bất kỳ theo từng việc. Chỉ để NHÌN. chuyen=heo|ham tu=<ngày> out=<thư mục> [toi=<mã bước>: nhảy thẳng tới bước ấy]
func _lam() -> void:
	set_process(false); await _cho(1.2); await _dong()
	if g.open: g.open.close()
	await _cho(0.2); var id := String(a.get("chuyen", "heo")); tw.side_enter(id); await _cho(1.2)
	if tw.trip == null: print("KHONG VAO DUOC ", Side.wait(id)); get_tree().quit(1); return
	tw.player.health.immune = true; await _shot("00vao"); var st := tw.story; print("NODE ", tw.hunt.find_children("*", "", true, false).size()); var k := 1; var toi := String(a.get("toi", ""))
	while tw.trip and is_instance_valid(st) and not st.done() and k < 30:
		var s := st.now(); var i0 := st.idx; var m := "%02d%s" % [k, s.id]; k += 1
		if toi != "" and s.id != toi: _tele(StoryDay._v(s.at if s.has("at") else (s.pts[-1] if s.has("pts") else [0, 2])) + Vector3(0, 0, 2.5)); st._jump(i0 + 1); continue
		toi = ""; print("== ", s.id); var n := 0
		if a.has("nhin"): _tele(StoryDay._v(s.at) + Vector3(0.4, 0, 3.6)); await _cho(0.8); await _shot("nhin"); get_tree().quit(0); return
		if a.has("cui"):  # chỉ xem cảnh heo chịu thua
			for i in 24: await get_tree().physics_frame
			var h: Enemy = tw.trip.act.e; h.health.hp = 1; _tele(h.global_position + Vector3(1.5, 0, 3.4))
			for i in 6: await _cho(0.55); await _shot("cui_%d" % i)
			print("CHUP XONG"); get_tree().quit(0); return
		for i in int(a.get("dai", "60")):
			if tw.trip == null or not is_instance_valid(st) or st.done() or st.idx != i0: break
			if i % 8 == 0: print("  ", i, " ", tw.player.global_position.snappedf(0.1), " mount=", tw.player.mount != null, " ", tw.trip.act.dbg() if tw.trip.act and tw.trip.act.has_method("dbg") else "")
			if i in [2, 6, 11, 17, 24, 32, 42, 54]: await _shot("%s_%d" % [m, n]); n += 1
			var b := st.aim(); var q: Vector3 = b.get("p", tw.player.global_position); var e: Enemy = b.get("e")
			if e and tw.player.mount and s.get("do", "") == "chase": q = e.global_position
			elif e: q += (tw.player.global_position - q).normalized() * 3.2
			tw.player.move_input = Vector2.ZERO
			for j in 9:
				var d := q - tw.player.global_position; d.y = 0.0; var r := tw.guide.path(tw.player.global_position, q)
				if r.size() > 2: d = (tw.guide as TurtleGuide).ahead(tw.player.global_position, r) - tw.player.global_position
				tw.player.move_input = Vector2(d.x, d.z).normalized() if d.length() > 0.5 else Vector2.ZERO; await get_tree().physics_frame
			if s.type == "kill" or i > 20 and s.get("do", "") == "last":
				for o in tw.enemies.duplicate(): if is_instance_valid(o) and not o.health.dead and i > 6: o.health.hit(300, 1.0, 1.0, false)
		if tw.trip and is_instance_valid(st) and st.idx == i0: print("KET o buoc ", s.id); break
	tw.player.move_input = Vector2.ZERO; await _cho(1.5); await _shot("90ve"); print("CHUP XONG"); get_tree().quit(0)
