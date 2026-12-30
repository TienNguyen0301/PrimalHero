extends "res://tests/test_b43_vi.gd"
## F-4323A-06, phần cảnh làng: phục hồi từ bản có công trình hỏng rồi vào làng thật, chạy buổi sáng, vào đêm, sang sáng hôm sau.
## Vào làng là game đổi cảnh, cảnh hiện hành bị giải phóng: nên đứng ra ngoài trước, kẻo test mất theo mà làng thì chạy mãi.

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; bat(false)
	await get_tree().process_frame; var thay := Node.new(); get_tree().root.add_child(thay); get_tree().current_scene = thay
	await _lang_that(); await _o_lang()
	for f: String in DirAccess.get_files_at("user://"): if f.begins_with("save_rua"): DirAccess.remove_absolute("user://" + f)
	print("B43_VI_LANG: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func _khung(k: int) -> void:
	for i in k: await get_tree().process_frame
func _o_lang() -> void:
	var tw: TurtleWorld = null
	for i in 3000:
		await get_tree().process_frame
		if WaitScreen.now == null: var l := get_tree().root.find_children("*", "Node3D", true, false).filter(func(q: Node) -> bool: return q is TurtleWorld); if not l.is_empty(): tw = l[0]; break
	ok(tw != null and tw.at == "back" and tw.cyc.phase == DayCycle.P.MORNING, "vào được làng, đang buổi sáng")
	if tw == null: return
	await _khung(300); _goi_tribe(); await _khung(60); var ngay := Tribe.day()
	get_tree().paused = false; tw.begin_night(); await _khung(600); ok(tw.cyc.phase == DayCycle.P.NIGHT, "đêm chạy được 10 giây với làng vừa phục hồi")
	tw.end_night(false); await _khung(60); tw.morning(); await _khung(120)
	ok(Tribe.day() == ngay + 1 and SaveStore.new("user://save_rua.json").load_save().source == "main" and int(Progress.store.load_save().data.rua.day) == ngay + 1, "thua đêm, sang sáng: bản lưu mới ghi được và lành")
