extends "res://tests/test_b43_save.gd"
## Gate B, ca 9 bằng gameplay thật: bản lưu do test_b43_gateb ca6 <thư mục> chơi ra. "doc <thư mục>": chạy ở code .1 (cây a1), mở, ghi lại thành .cu. "lai <thư mục>": code mới mở lại bản .cu.
## Chỉ dùng hàm có từ .1 nên chép được sang cây cũ.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; Progress.mode = "rua"; SV = "user://b43/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://b43"); var ar := OS.get_cmdline_user_args(); var out: String = ar[1]; var lai := ar[0] == "lai"
	var l := Array(DirAccess.get_files_at(out)).filter(func(q: String) -> bool: return q.ends_with(".json")); ok(not l.is_empty(), "có bản lưu để mở")
	for f: String in l:
		var p_ := out + "/" + f
		for x: String in DirAccess.get_files_at("user://b43"): DirAccess.remove_absolute("user://b43/" + x)
		Data.poi.on.trail = lai; var moi: Dictionary = JSON.parse_string(doc(p_)); var dan: Array = JSON.parse_string(doc(p_ + ".dan")); ghi(SV, doc(p_ + (".cu" if lai else ""))); mo()
		var bad: Array = []; _hut(moi, Progress.s, "/", bad); var mat := dan.filter(func(q: String) -> bool: return not Progress.s.mounts.has(q))
		var ten := "code mới mở lại bản code cũ đã ghi" if lai else "code cũ mở bản .3"
		ok(Progress.load_source == "main" and bad.is_empty() and mat.is_empty(), "%s: %s, không mất gì %s, đủ %d con, mất %s" % [f, ten, bad.slice(0, 5), dan.size(), mat])
		var vi_ := JSON.stringify([Progress.s.wallet, Progress.s.mounts.keys()]); Progress.commit(); mo(); Progress.commit(); mo()
		ok(Progress.s.rua.get("tamed") == moi.rua.tamed and Progress.s.rua.get("mount_pick") == true and int(Progress.s.rua.get("tame_v", 0)) == 2 and JSON.stringify([Progress.s.wallet, Progress.s.mounts.keys()]) == vi_, "%s: %s, ghi lại hai lần, tamed %s còn, ví và đàn không đổi (không thưởng lại)" % [f, ten, Progress.s.rua.get("tamed")])
		if not lai: ghi(p_ + ".cu", doc(SV))
		Data.poi.on.trail = false
	print("GATEB_LUI %s: %d test, %d hỏng" % [ar[0], n, fails]); get_tree().quit(1 if fails else 0)
