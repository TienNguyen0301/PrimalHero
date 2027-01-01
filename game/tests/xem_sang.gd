extends "res://tests/b4x_level.gd"
## Chụp cảnh sáng sau đêm của một ngày: xem_sang.tscn -- <ngày> <thư mục ra> [con|tru]. Chỉ để xem bằng mắt.
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var d := int(a[0]); bat_dau("xem_sang%d" % d)
	var fl := {"manh_am": true, "cuu_dan": true, "dung_tower": true, "manh_sung": true, "chan_cong": true, "cau": true, "qua_suoi": true, "cuu_bup": true, "da_tang": true, "may_ban": true, ("con_non" if a.size() > 2 and a[2] == "con" else "tru_da"): true}
	pre = {"cal": 2, "story": {"flags": fl}, "traits": {"own": [], "on": []}, "flags": ({"bup": true, "heart": true} if d == 7 else {"bup": true})}; await fresh(d, {"bench": 1, "tower": 1, "fence": 1}); p.health.immune = true
	tw.begin_night(); await sec(0.5); tw.waves.clear(); await diet(); await sec(0.3)
	if tw.boss: tw.boss.health.hit(999999, 1.0, 1.0, false)
	if tw.cyc.phase == DayCycle.P.NIGHT and d < 7: tw.end_night(true)
	for i in (24 if d < 7 else 14):
		await sec(0.7); await RenderingServer.frame_post_draw
		if m.open is NightScreen: var s: NightScreen = m.open; s.close(); s.on_next.call()
		get_viewport().get_texture().get_image().save_jpg("%s/s%d_%02d.jpg" % [a[1], d, i], 0.85)
	get_tree().quit()
