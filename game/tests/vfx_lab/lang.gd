extends "res://tests/b4x_level.gd"
## Chụp bếp trong làng thật (lưng Cụ Rùa), ngày và đêm, hero đứng rồi chạy quanh. Tham số: lua=1|2|3 cu=1 (tắt vfx2 để so) ra=<tiền tố> phim=1 (để quay, không chụp)
var a: Dictionary = {"lua": "2", "cu": "0", "ra": "user://lang", "phim": "0", "weak": "0", "buoi": "ca"}
var k: int = 0
func chup() -> void:
	if a.phim == "1": return
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s_%02d.jpg" % [a.ra, k], 0.93); k += 1
func _ready() -> void:
	for q in OS.get_cmdline_user_args(): var z := q.split("="); if z.size() == 2: a[z[0]] = z[1]
	bat_dau("vfx_lang"); FxTier.force(2); FxBonfire.pick = int(a.lua)
	if a.cu == "1": var g: Dictionary = Data.b4x.on.duplicate(); g["vfx2"] = false; Data.b4x["on"] = g
	pre = {"cal": 2, "story": {"flags": {}}, "traits": {"own": [], "on": []}}
	await fresh(1, {}); await sec(0.3); await shut(); await ngay(1); Story.mark("cuu_dan"); Story.mark("manh_am"); tw.story.idx = tw.story.steps.size(); tw.bag = {"wood": 10, "stone": 15}; tw.board()
	for i in 8: await sec(0.3); await shut()
	p.global_position = TurtleWorld.BACK + Vector3(1.6, 0, 0.9); p.reset_physics_interpolation(); tw._snap_cam(); await sec(4.0); await shut()
	if a.buoi != "dem":
		for i in 3: await sec(0.45); await chup()
	if a.buoi == "ngay": _xong(); return
	tw.cyc.left = 9999.0; tw.mood("night"); await sec(4.0); await shut()
	for i in 2: await sec(0.35); await chup()
	m.hud.joy.value = Vector2(-0.8, -0.3); await sec(0.5); await chup(); m.hud.joy.value = Vector2(-0.1, -0.9); await sec(0.5); await chup(); m.hud.joy.value = Vector2.ZERO
	if a.phim == "1": await sec(3.0)
	_xong()

func _xong() -> void:
	print("LANG lượt vẽ %d | ảnh %.1f MB | bếp %s" % [Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, tw.hearth]); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV)); get_tree().quit()
