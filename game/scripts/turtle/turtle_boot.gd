extends Node
## Mở game là vào thẳng làng: nạp file lưu rồi hiện màn chờ, có làng cũ thì chơi tiếp, chưa có thì bắt đầu ngày 1. Chơi lại từ đầu nằm trong Cài đặt.
func _ready() -> void:
	Progress.set_mode("rua"); Audio.music("bgm_trai")
	if Data.error != "":  # chưa có dữ liệu thì chưa đọc bản lưu
		var l := UiKit.label(Data.error, 42); add_child(l)
		return
	if PhongThu.on(): PhongThu.open(get_tree()); return  # phòng thử hiệu ứng: mở trước khi đụng bản lưu
	if SanVfx.on(): SanVfx.open(get_tree()); return  # phòng bày và sân giao tranh VFX (?vfxshow=1, ?vfxsan=1)
	var vao := preload("res://scripts/b4x/vao_ngay.gd"); var n: int = vao.ngay()
	if n > 0: vao.mo(n); _go(); return  # gói chơi thử: ?ngay=4 vào thẳng ngày 4, file lưu riêng
	Progress.store.put_back("user://save_rua_that.json"); Progress.load_game()  # bản lưu thật từng được cất lúc còn mục chơi thử: trả lại
	if Progress.store.locked: stop(self); return
	_go()
func _go() -> void: Progress.s.hero = "roc"; Progress.save(); Late.start(get_tree()); WaitScreen.open.call_deferred(get_tree(), "res://scenes/world/rua.tscn")

static func stop(on: Node) -> void:  # bản lưu mới hơn bản game, hoặc hỏng một phần mà không còn bản lành: chỉ báo, không cho vào chơi, không ghi gì
	var cl := CanvasLayer.new(); on.add_child(cl); var bg := ColorRect.new(); bg.color = UiKit.BG; bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); cl.add_child(bg)
	var c := CenterContainer.new(); c.theme = UiKit.theme(); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); cl.add_child(c); var v := UiKit.col(30); c.add_child(v); var torn := Progress.load_source == "partial"
	var l := UiKit.label(SaveStore.TORN if torn else SaveStore.NEWER, 42, UiKit.CREAM, null, true); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = 860; v.add_child(l); var lai := on.scene_file_path
	v.add_child(UiKit.button("Thử lại", func() -> void: on.get_tree().change_scene_to_file(lai), UiKit.AMBER))
	if torn: v.add_child(UiKit.button("Phục hồi phần còn đọc được", _ask.bind(on, l, v)))
static func _ask(on: Node, l: Label, v: Control) -> void:  # bấm lần hai mới làm: cất xong mọi bản gốc rồi mới mở khoá, cất không được thì vẫn khoá
	for b in v.get_children(): if b != l: b.queue_free()
	l.text = "Những phần đã hỏng sẽ mất, có thể gồm cả cự thú đã hạ và thú đã bắt. Cả bản gốc sẽ được chép riêng trước khi chơi tiếp."
	v.add_child(UiKit.button("Cất bản gốc rồi chơi tiếp", func() -> void:
		if not Progress.store.salvage(): l.text = "Chưa cất được bản gốc nên chưa đổi gì. Hãy kiểm tra dung lượng máy rồi thử lại."; return
		Progress.load_game(); v.get_parent().get_parent().queue_free(); on.call("_go")))
	# nút xác nhận đứng trên: nút an toàn rơi đúng chỗ "Phục hồi" vừa bấm, bấm đúp không thành đồng ý
	v.add_child(UiKit.button("Không, giữ nguyên", func() -> void: v.get_parent().get_parent().queue_free(); stop(on), UiKit.AMBER))
