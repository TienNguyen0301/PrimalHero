extends "res://tests/test_b43_save.gd"
## Quay lui: bước 1 (code mới, "ghi <thư mục>") nạp 16 bản mẫu, chơi thành bản B4.3 rồi ghi ra; bước 2 (chép file này sang code cũ, "doc <thư mục>") code cũ mở các bản đó.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; Progress.mode = "rua"; SV = "user://b43/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://b43"); var ar := OS.get_cmdline_user_args(); var out: String = ar[1]
	for f: String in mau():
		_xoa(); var goc := FileAccess.get_file_as_string(DIR + f)
		if ar[0] == "ghi":
			ghi(SV, goc); mo(); Progress.s.rua["trail"] = "goat"; Progress.s.rua["mount_pick"] = true; Progress.s.rua["today"] = {"day": 5, "kinds": ["trail", "vein"], "mat": "wood", "slot": "hat"}; Progress.commit(); ghi(out + "/" + f, doc(SV)); ghi(out + "/" + f + ".pre", doc("user://b43/save_rua.pre_b43.json")); continue
		ghi(SV, doc(out + "/" + f)); mo(); var bad: Array = []; _hut(JSON.parse_string(goc), Progress.s, "/", bad); ok(Progress.load_source == "main" and bad.is_empty(), "%s: code cũ mở bản B4.3, không mất gì %s" % [f, bad.slice(0, 5)])
		Progress.commit(); mo(); ok(Progress.s.rua.get("mount_pick") == true and Progress.s.rua.get("trail") == "goat" and int(Progress.s.rua.get("tame_v", 0)) == 1, "%s: code cũ ghi lại, khoá mới vẫn còn" % f)
		ok(doc(out + "/" + f + ".pre") == goc, "%s: bản chép pre_b43 đúng bản gốc" % f)
	print("QUAY_LUI: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)
