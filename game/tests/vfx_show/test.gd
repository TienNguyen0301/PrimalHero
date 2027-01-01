extends Node
## Hai phòng thử hiệu ứng: mở không lỗi, mỗi mục trong bảng (mọi biến thể) chạy được, 200 lượt không rò node, bản lưu thật không bị đụng.
## Lỗi script không làm GDScript dừng: người chạy phải xem log không có "SCRIPT ERROR".
const REAL := "user://save_rua.json"
var n: int = 0
var fails: int = 0

func ok(c: bool, t: String) -> void:
	n += 1; fails += 0 if c else 1; print(("  DAT  " if c else "  HONG  ") + t)
func wait(s: float) -> void: await get_tree().create_timer(s).timeout
func _nodes() -> int: return int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))

func _ready() -> void:
	var moc := '{"moc":"ban luu that, phong thu khong duoc dung"}'
	var old := FileAccess.get_file_as_string(REAL) if FileAccess.file_exists(REAL) else ""
	var f := FileAccess.open(REAL, FileAccess.WRITE); f.store_string(moc); f.close(); var at := FileAccess.get_modified_time(REAL)
	var show: VfxShow = load("res://scripts/b4x/san_vfx/show.tscn").instantiate(); add_child(show); await wait(0.5)
	ok(Progress.store.path == SanVfx.SAVE, "phòng bày dùng bản lưu riêng")
	var runs := 0
	for i in show.list.size():
		for v in (show.list[i][2] as Array).size():
			show.show_item(i, v); await wait(0.25); runs += 1
	ok(runs >= show.list.size(), "mọi mục và biến thể đã gọi (%d mục, %d lượt)" % [show.list.size(), runs])
	show.show_item(0, 0); await wait(1.0); var base := _nodes()
	for k in 200:
		show.show_item(k % show.list.size(), k % 3); await get_tree().process_frame; await get_tree().process_frame
	show.show_item(0, 0); await wait(1.0)
	ok(absi(_nodes() - base) <= 2, "200 lượt đổi mục không rò node (%d -> %d)" % [base, _nodes()])
	show.show_item(3, 0); await wait(0.5); base = _nodes()
	for k in 200: show.replay(); await get_tree().process_frame
	await wait(3.0); var sau := _nodes()
	for k in 200: show.replay(); await get_tree().process_frame
	await wait(3.0); ok(_nodes() <= sau + 2, "400 lượt chạy lại không phình node (%d, %d, %d)" % [base, sau, _nodes()])
	show.queue_free(); await wait(0.5)
	var san: VfxSan = load("res://scripts/b4x/san_vfx/san.tscn").instantiate(); add_child(san)
	var t := 0.0
	while not san.san and t < 20.0: await wait(0.25); t += 0.25
	ok(san.san and san.tw.zone == "hunt", "sân giao tranh mở được")
	for q: Array in VfxSan.QUAI:
		san.clear(); san.drop(q[0], 1); await wait(0.3); ok(san.foes.size() == 1, "thả được " + String(q[1]))
	san.clear(); san.drop("rock_lizard", 12)
	for sid: String in san.skill_ids(): san.cast(sid)
	await wait(3.0); san.clear(); await wait(3.0); base = _nodes()
	for k in 20:
		san.drop("rock_lizard", 5)
		for sid: String in san.skill_ids(): san.cast(sid)
		await wait(0.4); san.clear(); await wait(0.1)
	await wait(5.0)
	ok(_nodes() <= base + 20, "20 đợt thả quái, tung 6 kỹ năng rồi dọn không phình node (%d -> %d)" % [base, _nodes()])
	ok(FileAccess.get_file_as_string(REAL) == moc and FileAccess.get_modified_time(REAL) == at and not FileAccess.file_exists(REAL + ".bak") and not FileAccess.file_exists(REAL + ".tmp"), "bản lưu thật nguyên vẹn")
	ok(not Progress.s.has("moc") and Progress.store.path == SanVfx.SAVE, "bản lưu thật không bị nạp")
	if old == "": DirAccess.remove_absolute(REAL)
	else: var w := FileAccess.open(REAL, FileAccess.WRITE); w.store_string(old); w.close()
	DirAccess.remove_absolute(SanVfx.SAVE)
	print("VFX_SHOW: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)
