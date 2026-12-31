extends "res://tests/bot_b4x.gd"
## "Ảnh mù": bot chơi ba ngày với khongchu=1, chụp các lúc then chốt, mỗi ngày giữ nhiều nhất 8 tấm (chạy qua tools/anh_mu.sh).
## Đưa tấm liên hoàn cho người chưa biết game, không giải thích, bảo họ kể lại chuyện. Cần cửa sổ vẽ (xvfb), không chạy headless.
const MOI_NGAY := 8
var hen: Array = []      # [giây, ưu tiên, tên]; ưu tiên 0 là quan trọng nhất
var anh: Array = []      # {ngay, t, uu, file}
var _dang: bool = false
var _man_cu: Node = null
var _cuoi: float = -9.0

func _ready() -> void:
	a["quay"] = "1"; NoRead.force("khongchu", true)
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); if k.size() == 2: a[k[0]] = k[1]
	RenderingServer.render_loop_enabled = false  # chỉ vẽ lúc chụp cho nhanh
	super()
	tw.cyc.changed.connect(func(p: int) -> void:
		if p == DayCycle.P.MORNING: _hen(2.5, 0, "sang")
		elif p == DayCycle.P.DAY: _hen(2.5, 2, "xuong")
		elif p == DayCycle.P.NIGHT: _hen(4.0, 0, "dem"); _hen(15.0, 2, "dem2"))
	tw.story_step.connect(func(s: Dictionary, _i: int, _n: int) -> void: _hen(3.0, 2, "buoc_" + String(s.get("id", "het"))))
	tw.story_done.connect(func(id: String) -> void: _hen(0.6, 1, "xong_" + id))
	tw.bubble.connect(func(_q: Dictionary) -> void: _hen(0.8, 1, "bong"))
	_hen(2.0, 0, "sang")

func _hen(sau: float, uu: int, ten: String) -> void: hen.append([t + sau, uu, ten])

func _process(d: float) -> void:
	super(d)
	if g == null or tw == null: return
	if g.open != _man_cu:
		_man_cu = g.open
		if _man_cu: _hen(0.6, 1, "man")
	if _dang: return
	for q: Array in hen:
		if t >= q[0]:
			hen.erase(q)
			if t - _cuoi >= 1.2 or q[1] == 0: _chup(q[1], q[2])
			return

func _chup(uu: int, ten: String) -> void:
	_dang = true; _cuoi = t; var ngay := Tribe.day()
	RenderingServer.render_loop_enabled = true
	for i in 3: await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var f := "%s/n%d_%03d_%s.png" % [a.out, ngay, anh.size(), ten]
	get_viewport().get_texture().get_image().save_png(f); anh.append({"ngay": ngay, "uu": uu, "file": f})
	RenderingServer.render_loop_enabled = false; _dang = false

func _loc() -> void:  # quá 8 tấm một ngày thì bỏ tấm ít quan trọng nhất, chỗ đang dày nhất
	for d in [1, 2, 3]:
		var l := anh.filter(func(q: Dictionary) -> bool: return q.ngay == d)
		while l.size() > MOI_NGAY:
			var bo := 1; var diem := -1e9
			for i in range(1, l.size() - 1):
				var s: float = float(l[i].uu) * 100.0 - (int(String(l[i + 1].file).get_file().get_slice("_", 1)) - int(String(l[i - 1].file).get_file().get_slice("_", 1)))
				if s > diem: diem = s; bo = i
			DirAccess.remove_absolute(l[bo].file); l.remove_at(bo)
		print("ANH_MU ngày %d: %d tấm" % [d, l.size()])

func _het() -> void:
	_loc(); super()
func _end(win: bool, why: String) -> void:
	_loc(); super(win, why)
