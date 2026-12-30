extends Node
## Màn khởi đầu CHỈ của bản thử: đọc tham số rồi vào game. Web: ?nap=c34 | ?fps=30,37&giay=30 ; máy bàn: -- nap=c34 | fps=all
## nap=<tên trong res://thu/luu> | moi (xoá để chơi từ ngày 1) | hong (bản lưu hỏng một phần) | tmp (chỉ còn file .tmp). Bản đang có luôn được cất sang *.truoc-nap trước.
const SAVE := "user://save_rua.json"

func _ready() -> void:
	var a := {}
	var parts: Array = OS.get_cmdline_user_args()
	if OS.has_feature("web"):
		parts = String(JavaScriptBridge.eval("location.search.slice(1)", true)).split("&", false)
		JavaScriptBridge.eval("history.replaceState(null, '', location.pathname)", true)  # tải lại trang không nạp đè lần nữa
	for q: String in parts:
		var k := q.split("=")
		if k.size() == 2: a[k[0]] = k[1].uri_decode()
	if a.has("fps"):
		if a.fps != "all" and a.fps != "1": a["ngay"] = a.fps
		var f: Node = load("res://thu/do_fps.gd").new(); f.a = a; add_child(f); return
	if a.has("nap"): _nap(a.nap)
	get_tree().change_scene_to_file.call_deferred("res://scenes/boot/rua.tscn")

func _nap(ten: String) -> void:
	var src := "res://thu/luu/%s.json" % ("c34" if ten in ["hong", "tmp"] else ten)
	if ten != "moi" and not (ten.is_valid_identifier() and FileAccess.file_exists(src)):
		push_error("bản thử: không có bản lưu " + ten); return
	for p: String in [SAVE, SAVE + ".bak", SAVE + ".tmp"]:
		if FileAccess.file_exists(p): DirAccess.copy_absolute(p, p + ".truoc-nap"); DirAccess.remove_absolute(p)
	if ten == "moi": return
	var t := FileAccess.get_file_as_string(src)
	if ten == "hong":  # mất một loại trong ví ở cả hai file: game phải hiện màn khoá, không tự ghi
		var d: Dictionary = JSON.parse_string(t); d.wallet.erase("gold"); t = JSON.stringify(d, "\t")
	for p: String in {"hong": [SAVE, SAVE + ".bak"], "tmp": [SAVE + ".tmp"]}.get(ten, [SAVE]):
		var f := FileAccess.open(p, FileAccess.WRITE); f.store_string(t); f.close()
	print("BẢN THỬ: đã nạp ", ten)
