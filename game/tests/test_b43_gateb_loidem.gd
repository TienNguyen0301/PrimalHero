extends "res://tests/test_b43_gateb.gd"
## Tái hiện lỗi: đứng ở lối xuống lúc đêm xong rồi bấm "Sang ngày mới" phải ở lại làng sáng hôm sau. Đỏ cho tới khi turtle_world/turtle_main được sửa.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"
	SV = "user://gateb/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://gateb"); Progress.store = SaveStore.new(SV); _don()
	for bat: bool in [false, true]:
		for o_loi: bool in [false, true]:
			Data.poi.on.trail = bat; await mo_ngay(2, 2, 2); Tribe.d().route = "safe"
			var d0 := Tribe.day(); tw.cyc.start(DayCycle.P.DAY, 60.0); tw.ring_bell()
			for i in 100:
				if tw.cyc.phase == DayCycle.P.NIGHT: break
				if m.open: man()
				await sec(0.2)
			for i in 300:
				if m.open is NightScreen: break
				if m.open: man()
				tw.waves.clear(); tw.tent.health.hp = tw.tent.health.max_hp
				for e: Enemy in tw.enemies.duplicate():
					if is_instance_valid(e) and not e.health.dead: e.health.hit(1e7, 1.0, 1.0, false)
				if o_loi and not (m.open is NightScreen): p.global_position = tw.exit_pos() if i > 3 else tw.exit_pos() + Vector3(0, 0, -4)
				await sec(0.2)
			var co := bam("Sang ngày mới"); print("  nút=%s" % co)
			for i in 40:
				await sec(0.3)
				if m.open: man()
			ok(tw.at == "back" and Tribe.day() == d0 + 1, "dấu chân %s, đứng ở lối=%s: sáng hôm sau còn ở trên lưng" % [bat, o_loi])
			print("LOI_DEM dau=%s dung_o_loi=%s: ngày %d→%d at=%s pha=%d route='%s' poi=%s mo=%s" % [bat, o_loi, d0, Tribe.day(), tw.at, tw.cyc.phase, Tribe.d().route, tw.poi != null, m.open.get_script().resource_path.get_file() if m.open else "-"])
	Data.poi.on.trail = false; print("GATEB loidem: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)
