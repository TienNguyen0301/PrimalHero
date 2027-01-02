extends "res://tests/chup_ngay.gd"
## Ảnh thẻ của chuyến phụ, chụp không có giao diện: chuyen=heo|ham out=<thư mục>
func _lam() -> void:
	set_process(false); await _cho(1.0); await _dong()
	if g.open: g.open.close()
	await _cho(0.2); tw.side_enter(a.chuyen); await _cho(2.4); g.hud.visible = false; tw.guide.visible = false; tw.player.health.immune = true
	_tele(Vector3(2.6, 0, 5.4) if a.chuyen == "heo" else Vector3(2.4, 0, 30.4)); tw.player.combat.set_physics_process(false); await _cho(0.9); await _shot("a"); await _cho(0.5); await _shot("b"); print("CHUP XONG"); get_tree().quit(0)
