extends Node
## Quay lui cho F-4324-01: chạy TRÊN CÂY CODE CŨ (.1, .3). Với mỗi <thư mục>/*.json (cây mới ghi sau khi đã nhận thưởng): code cũ mở game thật, tự ghi mốc sáng, rồi chép ra <tên>.cu.
## Công tắc: chạy hai lượt, "tat" để nguyên, "bat" bật hết những gì code cũ có. Chỉ dùng hàm mà code cũ cũng có.
## Cả ba bước: test_b43_thuong lui_ghi <thư mục> (cây mới) → b43_lui_thuong <thư mục> tat|bat (cây cũ) → test_b43_thuong lui_lai <thư mục> (cây mới).
const SV := "user://b43_lui_thuong.json"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; Progress.mode = "rua"; var a := OS.get_cmdline_user_args(); var thu_muc: String = a[0]; var n := 0; var hong := 0
	var poi: Variant = Data.get("poi")
	if a.size() > 1 and a[1] == "bat" and poi is Dictionary:
		for k: String in poi.on: poi.on[k] = true
	for f: String in Array(DirAccess.get_files_at(thu_muc)).filter(func(q: String) -> bool: return q.ends_with(".json")):
		for e: String in ["", ".bak", ".tmp"]: DirAccess.remove_absolute(ProjectSettings.globalize_path(SV + e))
		DirAccess.copy_absolute(thu_muc + "/" + f, SV); Progress.store = SaveStore.new(SV); Progress.load_game(); var ngay := int(Progress.s.rua.day)
		var m := TurtleMain.new(); add_child(m); for i in 30: await get_tree().process_frame
		get_tree().paused = false; var ok: bool = Progress.load_source == "main" and int(Progress.s.rua.day) == ngay and Progress.commit(); n += 1
		if not ok: hong += 1
		var r: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SV)).rua
		print("%s  %s: code cũ mở và ghi lại; today=%s goal_paid=%s goal_got=%s" % ["DAT " if ok else "HONG", f, str(r.get("today")), str(r.get("goal_paid")), str(r.get("goal_got"))])
		DirAccess.copy_absolute(SV, thu_muc + "/" + f + ".cu"); m.queue_free(); await get_tree().process_frame; get_tree().paused = false
	print("LUI_THUONG: %d test, %d hỏng" % [n, hong]); get_tree().quit(1 if hong or n == 0 else 0)
