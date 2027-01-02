extends RefCounted
## Vào thẳng một ngày bất kỳ để xem lại cho nhanh: thêm ?ngay=4 (2 tới 45) vào địa chỉ; ngày 7 thêm &chon=con hoặc &chon=tru cho hai nhánh.
## Chỉ chạy ở gói chơi thử (thư mục lưu primal-hero-alpha...), ghi file lưu riêng. Bản thường thấy tham số này cũng bỏ qua.
static func _q(k: String) -> String: return String(JavaScriptBridge.eval("new URLSearchParams(location.search).get('%s')||''" % k)) if OS.has_feature("web") else ""
static func ngay() -> int:
	if not String(ProjectSettings.get_setting("application/config/custom_user_dir_name", "")).begins_with("primal-hero-alpha"): return 0
	var n := int(_q("ngay")); return n if n >= 2 and n <= 45 else 0
static func mo(n: int) -> void:  # mở lại địa chỉ thì chơi tiếp đúng file đó, chưa có mới dựng
	Progress.store = SaveStore.new("user://thu_ngay_%d%s.json" % [n, _q("chon")]); Progress.load_game()
	if Progress.load_source != "new": return
	Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); Progress.s.tutorial = 2; dung(n, _q("chon")); Progress.load_source = "main"

## Đồ và việc đã làm như một người vừa qua các ngày trước, không dư thứ gì.
static func dung(n: int, chon: String = "tru") -> void:
	if n > 7: _dung_sau(n); return
	Tribe.d().day = n; Progress.s.stats.kills = 9; Progress.s.level = n; Progress.s.wallet.wood = 12; Traits.take("da_chay")
	if n > 2: Tribe.st("bench")["lv"] = 1; Progress.unlock_weapons(); HudGate.see("lao"); HudGate.see("b:bench"); Story.mark("manh_sung"); Progress.s.wallet.wood = 15
	if n > 3:  # sau ba ngày đầu: đủ chòi, rào, đồ như người làm hết việc
		for id: String in ["tower", "fence"]: Tribe.st(id)["lv"] = 1; HudGate.see("b:" + id)
		for k: String in ["cuu_dan", "manh_am", "dung_tower", "pha_tuong", "cau", "qua_suoi", "thay_tui", "thay_bong", "dung_fence", "nghe_keu"]: Story.mark(k)
		if Traits.choices().size() > 0: Traits.take(String(Traits.choices()[0]))
	if n > 4: Tribe.d().flags["bup"] = true; Tribe.d().jobs["bup"] = "tower"; Story.mark("cuu_bup")
	if n > 5: Progress.s.tgear["back_catapult"] = 1; Progress.s.tworn["back"] = "back_catapult"; Story.mark("da_tang"); Story.mark("thoat_hem"); Story.mark("may_ban")
	if n > 6: Story.mark("mo_cua"); Story.mark("con_non" if chon == "con" else "tru_da")

## Ngày 8 trở đi: làng, vũ khí, cự thú hợp với lúc đó (cùng thang với làng mẫu của bài đo cân bằng, nội suy theo ngày).
const TRUM := [7, 15, 27, 40, 45]
const CAP := [10, 26, 46, 66, 76]  # tổng cấp vũ khí ở sáng ngày trùm
static func _dung_sau(n: int) -> void:
	var r: Dictionary = Tribe.d(); var f: Dictionary = r.flags; var s: Dictionary = Progress.s; var w := 1
	for i in 4: if n > int(TRUM[i]): w = i + 2
	r.day = n; r.nights = n - 1; s.stats.kills = 9; f["bup"] = true; r.jobs["bup"] = "tower"
	var a := int(TRUM[w - 2]); var b := int(TRUM[w - 1]); var k := float(n - a) / float(b - a)
	s.level = roundi(lerpf([7.0, 13.0, 20.0, 28.0][w - 2], [13.0, 20.0, 28.0, 31.0][w - 2], k)); s.sp = 0
	for t: String in ["give", "down", "bell", "night", "dusk", "chop", "teal", "red"]: f["tip:" + t] = true
	for i in range(1, w):
		f[Tribe.won_flag(i)] = true; f["heart" if i == 1 else "heart%d" % i] = true; r["ch%d" % (i + 1)] = int(TRUM[i - 1]) + 1; f["ch%d" % (i + 1)] = true
		if i > 1: f[Tribe.SAVED[i][0]] = true
	if Tribe.SAVED.has(w) and Tribe.cn(w) > int(Tribe.SAVED[w][1]): f[Tribe.SAVED[w][0]] = true
	if w > 2: f["nest"] = "keep"
	if w > 3: f["gum"] = "keep"
	for id: String in Beast.OPEN: if int(Beast.BOSS[id]) < w: f["met:" + id] = true; r["beast"] = id
	var up := clampi(roundi(lerpf([2.0, 4.0, 5.0, 5.0][w - 2], [4.0, 5.0, 5.0, 5.0][w - 2], k)) - (1 if k < 0.5 else 0), 1, 5)
	for id: String in Data.buildings.order:
		var q: Dictionary = Data.buildings.items[id]
		if not q.has("open") or f.has(q.open): r.build[id] = {"lv": up if w < 4 or id not in ["forge", "brick", "bronze", "heart"] else 2, "paid": {}, "broken": false}
	var lv := roundi(lerpf(CAP[w - 2], CAP[w - 1], k))
	for id: String in Data.weapons.fam_order.slice(0, [4, 6, 6, 6][w - 2]): s.weapons[id] = lv
	s.load = {"stone": "sling", "b1": "spear", "b2": "bow"}; f["gate"] = [3, 5, 7, 8][w - 2]; Progress.unlock_weapons()
	Traits.take("da_chay")
	for i in 3: if Traits.choices().size() > 0: Traits.take(String(Traits.choices()[0]))
	for q: String in Data.skins.items: s.seen["skin:" + q] = true
	for q: String in Data.tgear.items: s.seen["tg:" + q] = true
	s.wallet.merge({"wood": 60, "stone": 60, "gold": 100, "gem": 5}, true)
