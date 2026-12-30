extends Node
## Chạy được trên code cũ (.1, .3): mở từng bản lưu do test_b43_qa5 "lui_ghi" tạo, ghi lại thành .cu. Chỉ dùng hàm có từ .1.
## Tham số: <thư mục>. Ba cờ kinh tế không bật: code cũ chạy đúng như người chơi quay lui.
func _ready() -> void:
	var ar := OS.get_cmdline_user_args()
	if ar.is_empty() or ar[0] == "": print("B43_QA5_CU: 0 test, 0 hỏng (không có thư mục: bỏ qua, chỉ chạy tay trong phép quay lui)"); get_tree().quit(); return  # regq.sh gom mọi test_b43_* nên phải tự bỏ qua
	Progress.mode = "rua"; var d: String = ar[0]; var sv := "user://qa5cu/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://qa5cu"); var n := 0; var hong := 0
	for f: String in ["R.json", "A.json"]:
		for g: String in DirAccess.get_files_at("user://qa5cu"): DirAccess.remove_absolute("user://qa5cu/" + g)
		n += 1; DirAccess.copy_absolute(d + "/" + f, sv); Progress.store = SaveStore.new(sv); Progress.load_game()
		if Progress.load_source != "main" or not Progress.commit(): hong += 1; print("  HONG code cũ không mở/ghi được " + f)
		else: DirAccess.copy_absolute(sv, d + "/" + f + ".cu"); print("  DAT  code cũ ghi lại %s, today = %s" % [f, Progress.s.rua.get("today")])
	print("B43_QA5_CU: %d test, %d hỏng" % [n, hong]); get_tree().quit(1 if hong else 0)
