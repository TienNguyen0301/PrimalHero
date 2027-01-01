extends RefCounted
## Vào thẳng một ngày của chương 1 để xem lại cho nhanh: thêm ?ngay=4 (2 tới 7) vào địa chỉ; ngày 7 thêm &chon=con hoặc &chon=tru cho hai nhánh.
## Chỉ chạy ở gói chơi thử (thư mục lưu primal-hero-alpha...), ghi file lưu riêng. Bản thường thấy tham số này cũng bỏ qua.
static func _q(k: String) -> String: return String(JavaScriptBridge.eval("new URLSearchParams(location.search).get('%s')||''" % k)) if OS.has_feature("web") else ""
static func ngay() -> int:
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir_name", "")).begins_with("primal-hero-alpha"): return 0
	var n := int(_q("ngay")); return n if n >= 2 and n <= 7 else 0
static func mo(n: int) -> void:  # mở lại địa chỉ thì chơi tiếp đúng file đó, chưa có mới dựng
	Progress.store = SaveStore.new("user://thu_ngay_%d%s.json" % [n, _q("chon")]); Progress.load_game()
	if Progress.load_source != "new": return
	Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); Progress.s.tutorial = 2; dung(n, _q("chon")); Progress.load_source = "main"

## Đồ và việc đã làm như một người vừa qua các ngày trước, không dư thứ gì.
static func dung(n: int, chon: String = "tru") -> void:
	Tribe.d().day = n; Progress.s.stats.kills = 9; Progress.s.level = n; Progress.s.wallet.wood = 12; Traits.take("da_chay")
	if n > 2: Tribe.st("bench")["lv"] = 1; Progress.unlock_weapons(); HudGate.see("lao"); HudGate.see("b:bench"); Story.mark("manh_sung"); Progress.s.wallet.wood = 15
	if n > 3:  # sau ba ngày đầu: đủ chòi, rào, đồ như người làm hết việc
		for id: String in ["tower", "fence"]: Tribe.st(id)["lv"] = 1; HudGate.see("b:" + id)
		for k: String in ["cuu_dan", "manh_am", "dung_tower", "pha_tuong", "cau", "qua_suoi", "thay_tui", "thay_bong", "dung_fence", "nghe_keu"]: Story.mark(k)
		if Traits.choices().size() > 0: Traits.take(String(Traits.choices()[0]))
	if n > 4: Tribe.d().flags["bup"] = true; Tribe.d().jobs["bup"] = "tower"; Story.mark("cuu_bup")
	if n > 5: Progress.s.tgear["back_catapult"] = 1; Progress.s.tworn["back"] = "back_catapult"; Story.mark("da_tang"); Story.mark("thoat_hem"); Story.mark("may_ban")
	if n > 6: Story.mark("mo_cua"); Story.mark("con_non" if chon == "con" else "tru_da")
