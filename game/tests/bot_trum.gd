extends "res://tests/bot_b4x.gd"
## Bot vào thẳng đêm trùm: tu=<15|27|40|45> [dia=0: cất địa hình để so] [out=<thư mục ảnh>] [lan=số đêm]. Đo giây hạ trùm, số lần nó ngã, lều còn. KHÔNG chứng minh vui.
var _s2 := 0; var _vao := false; var _nn := 0; var _sh := 0.0; var _k := 0; var _nga := 0; var _was := false; var _lan := 0; var _t0 := 0.0
func _process(d: float) -> void:
	super(d)
	if tw == null or not is_instance_valid(tw) or tw.player == null or finished: return
	if not _vao and g.open == null and tw.at == "back" and not tw._busy and t > 0.5:
		_vao = true; _nga = 0; _was = false; _t0 = t
		if Tribe.stage() < 5: Tribe.d().flags[Tribe.heart_flag()] = true
		tw.begin_night(); tw.night_t = 0.0
		if a.get("dia", "1") == "0" and tw.home: tw.home.queue_free(); tw.home = null
		if tw.home is BossHome: print("TRUM cho dat: ", BossHome.spots(tw))
	if not _vao: return
	if tw.boss and is_instance_valid(tw.boss):
		var b: NightBoss = tw.boss; var s := b.staggered()
		if s and not _was: _nga += 1; print("TRUM nga %d luc %.1f, mau %d%%, viec %s" % [_nga, t - _t0, 100.0 * b.health.hp / b.health.max_hp, tw.home.goal().get("word", "") if tw.home else "-"])
		_was = s
	if a.has("soi2") and int(t) != _s2 and tw.boss and is_instance_valid(tw.boss): _s2 = int(t); var b: NightBoss = tw.boss; print("SOI %d trum %s st%d chuoi %s mau %d hero %s dich %s" % [_s2, (b.global_position - tw.BACK).snappedf(0.1), b.state, b.chain, b.health.hp, (tw.player.global_position - tw.BACK).snappedf(0.1), tw.home.goal() if tw.home else {}])
	if a.has("out"):
		_sh -= d
		if _sh <= 0.0 and not OS.has_feature("headless") and DisplayServer.get_name() != "headless": _sh = float(a.get("nhip", "1.5")); _k += 1; get_viewport().get_texture().get_image().save_jpg("%s/%03d.jpg" % [a.out, _k], 0.85)
	if tw.cyc.phase == DayCycle.P.MORNING and t - _t0 > 8.0 or t - _t0 > float(a.get("hen", "260")):
		_lan += 1; var win := Tribe.beaten(Tribe.last_won()) and Tribe.last_won() >= _vung(); print("TRUM ngay %s: %s sau %.0f giay, nga %d lan, leu %d/%d, guc %d" % [a.tu, "HA" if win else "THUA", t - _t0, _nga, tw.tent.health.hp, tw.tent.health.max_hp, Progress.s.stats.deaths])
		if win or _lan >= int(a.get("lan", "1")): finished = true; print("KET THUC DAT"); get_tree().quit(0); return
		_vao = false
func _vung() -> int: return {"7": 1, "15": 2, "27": 3, "40": 4, "45": 5}[a.tu]
