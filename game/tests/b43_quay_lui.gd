extends "res://tests/test_b43_save.gd"
## Quay lui (ca 9). Bước 1, code mới, "ghi <thư mục>": nạp 16 bản mẫu và 29 bản luu_thu, chơi thành bản .3 rồi ghi ra (luu_thu: dấu chân bật trong bộ nhớ, bắt thêm một con bằng Progress.tame).
## Bước 2, chép riêng file này sang code cũ, "doc <thư mục>": code cũ mở, ghi lại thành .cu. Bước 3, code mới, "lai <thư mục>": mở các bản .cu lúc dấu chân bật.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; Progress.mode = "rua"; SV = "user://b43/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://b43"); var ar := OS.get_cmdline_user_args(); var out: String = ar[1]
	if ar[0] == "ghi": _ghi(out)
	else:
		for f: String in Array(DirAccess.get_files_at(out)).filter(func(q: String) -> bool: return q.ends_with(".json")): _doc(out + "/" + f, f, ar[0] == "lai")
	print("QUAY_LUI %s: %d test, %d hỏng" % [ar[0], n, fails]); get_tree().quit(1 if fails else 0)
func _ghi(out: String) -> void:
	for thu: bool in [false, true]:
		var d := "res://tests/luu_thu/" if thu else DIR
		for f: String in Array(DirAccess.get_files_at(d)).filter(func(q: String) -> bool: return q.ends_with(".json") and not q.begins_with("du_kien")):
			_xoa(); var goc := FileAccess.get_file_as_string(d + f); Data.poi.on.trail = thu; ghi(SV, goc); mo(); Progress.new_mounts()
			if thu and Progress.trail_next() != "": Progress.tame(Progress.trail_next()); ok(Progress.s.rua.tamed.size() == 1, f + ": bắt thêm một con")
			var con: Array = Data.mounts.items.keys().filter(func(q: String) -> bool: return Tribe.by_trail(q) and not Progress.mount_owned(q))
			Progress.s.rua["trail"] = con[0] if not con.is_empty() else ""; Progress.s.rua["mount_pick"] = true; Progress.s.rua["today"] = {"day": int(Progress.s.rua.day), "kinds": {"safe": "R", "danger": "M"}, "mat": "wood", "slot": "hat", "paid": true}; Progress.commit()
			ghi(out + "/" + f, doc(SV)); ghi(out + "/" + f + ".goc", goc); ghi(out + "/" + f + ".pre", doc("user://b43/save_rua.%s.json" % ("pre_tame2" if thu else "pre_b43"))); ghi(out + "/" + f + ".dan", JSON.stringify(Tribe.mounts()))
	Data.poi.on.trail = false
func _doc(p_: String, f: String, lai: bool) -> void:
	_xoa(); Data.poi.on.trail = lai; var moi: Dictionary = JSON.parse_string(doc(p_)); var dan: Array = JSON.parse_string(doc(p_ + ".dan")); ghi(SV, doc(p_ + (".cu" if lai else ""))); mo(); var bad: Array = []; var nay: Dictionary = moi.rua.today; moi.rua.erase("today"); _hut(moi, Progress.s, "/", bad)  # so với đúng bản .3 đã ghi; gốc → .3 đã kiểm ở test_b43_save
	var ten := "code mới mở lại bản code cũ đã ghi" if lai else "code cũ mở bản .3"; ok(Progress.load_source == "main" and bad.is_empty(), "%s: %s, không mất gì %s" % [f, ten, bad.slice(0, 5)])
	var giu: Variant = Progress.s.rua.get("today", {}); var tron: bool = giu is Dictionary and giu.get("kinds") == nay.kinds and giu.get("paid") == true and int(giu.get("day", 0)) == int(nay.day); ok(tron or giu == {}, "%s: %s, kế hoạch ngày còn nguyên hoặc coi như chưa chốt, không sai nửa chừng %s" % [f, ten, giu])
	if lai: Data.poi.on.merge({"vein": true, "alpha": true, "chest": true}, true); var T: GDScript = load("res://scripts/turtle/tribe.gd"); T.call("set_today"); var ke: Dictionary = T.call("today"); ok(ke.has("kinds") and int(ke.day) == Tribe.day(), "%s: mở lại bằng code mới vẫn có kế hoạch của ngày" % f); Data.poi.on.merge({"vein": false, "alpha": false, "chest": false}, true)
	var mat := dan.filter(func(q: String) -> bool: return not Progress.s.mounts.has(q) or not q in Tribe.mounts()); ok(mat.is_empty(), "%s: %s, đủ %d con, mất %s" % [f, ten, dan.size(), mat])
	Progress.commit(); mo(); ok(Progress.s.rua.get("mount_pick") == true and (lai or Progress.s.rua.get("trail") == moi.rua.trail) and int(Progress.s.rua.get("tame_v", 0)) == 2 and Progress.s.rua.get("tamed") == moi.rua.tamed, "%s: %s, ghi lại, khoá mới vẫn còn" % [f, ten])
	if not lai: ghi(p_ + ".cu", doc(SV)); ok(doc(p_ + ".pre") == doc(p_ + ".goc"), "%s: bản cất riêng đúng bản gốc" % f)
	Data.poi.on.trail = false
