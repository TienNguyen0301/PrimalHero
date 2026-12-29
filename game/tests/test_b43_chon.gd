extends "res://tests/test_b43_thu.gd"
## Test B4.3.2.3-B, phần chọn thú theo dấu và thưởng MD-25: thưởng mỗi con bắt được, mốc 4/8/12, chữ "Cách có", tab Thú, thẻ chọn đường.
## Công tắc dấu chân chỉ bật trong bộ nhớ của test.
const R := {"wood": 12, "stone": 12, "core": 1, "core_at": [4.0, 8.0, 12.0]}
var card_: Array = []  # thẻ loot "Thuần được …"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b43/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://b43")
	Progress.loot.connect(func(_i: String, t: String, x: String, _c: Color) -> void: if t.begins_with("Thuần được"): card_.append([t, x]))
	_du_lieu(); _chan(); _moc(); _lap_lai(); _dia(); _cuoi(); _cach_co(); _theo(); _chot_ngay(); await _man_thu(); await _the_duong()
	bat(false); _xoa(); print("B43_CHON: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func trail14() -> Array: return Data.mounts.items.keys().filter(func(q: String) -> bool: return Tribe.by_trail(q))
func du(mounts: Dictionary = {}) -> Dictionary: var d := lang(3, ["meo", "veo", "gam", "won2", "won3", "won4"], mounts); d.wallet.wood = 100; d.wallet.stone = 200; d.wallet.core = 5; return d  # đủ điều kiện mọi con
func kho() -> Array: return [Progress.have("wood"), Progress.have("stone"), Progress.have("core")]
func cong(a: Array, b: Array) -> Array: return [b[0] - a[0], b[1] - a[1], b[2] - a[2]]

func _du_lieu() -> void:
	ok(Data.mounts.get("tame", {}) == {"wood": 12.0, "stone": 12.0, "core": 1.0, "core_at": [4.0, 8.0, 12.0]}, "số thưởng nằm trong mounts.json: %s" % [Data.mounts.get("tame")])

func _chan() -> void:  # không phải thú dấu chân bắt thật thì không nhận, không thưởng
	bat(false); dat(du()); var v := vi_(); var co_ := dan(); ok(not Progress.tame("goat") and vi_() == v and dan() == co_, "công tắc tắt: tame không nhận gì")
	bat(true); dat(du()); v = vi_()
	for id: String in ["boar", "rhino", "mammoth", "khong_co"]:
		ok(not Progress.tame(id) and vi_() == v and dan() == [], "%s: không phải thú dấu chân, không nhận, không thưởng" % id)
	dat(lang(1)); v = vi_(); ok(not Progress.tame("lizard") and not Progress.tame("tricera") and vi_() == v and dan() == [], "chưa đủ điều kiện thì không nhận")

func _moc() -> void:  # 14 con theo nhiều thứ tự: mỗi con 12 gỗ 12 đá, Lõi đúng ở con thứ 4, 8, 12
	for s_: int in [1, 2, 3]:
		bat(true); dat(du({"boar": 1})); var l := trail14(); seed(s_); l.shuffle(); var sai: Array = []; var tong := kho()
		for i in l.size():
			var a := kho(); card_.clear(); var nw := int(Progress.s.news); var ok_ := Progress.tame(l[i]); var want := [12, 12, 1 if i + 1 in [4, 8, 12] else 0]
			if not ok_ or cong(a, kho()) != want: sai.append([i + 1, l[i], ok_, cong(a, kho())])
			var d: Dictionary = Data.mounts.items[l[i]]
			if card_.size() != 1 or not String(d.name) in card_[0][0] or not "12" in card_[0][1] or ("Lõi" in card_[0][1]) != (want[2] == 1): sai.append(["thẻ", i + 1, card_.duplicate()])
			if int(Progress.s.news) != nw + 1 or not Progress.s.seen.has("new:" + l[i]) or Progress.s.rua.tamed.size() != i + 1 or int(Progress.s.mounts.get(l[i], 0)) != 1: sai.append(["đàn", i + 1])
		ok(sai.is_empty() and cong(tong, kho()) == [168, 168, 3], "thứ tự %d: 14 con, +168 gỗ, +168 đá, +3 Lõi ở con 4, 8, 12 %s" % [s_, sai])
	ok(Progress.trail_next() == "", "hết con thì không còn gì để theo")

func _lap_lai() -> void:  # gọi lại, nạp lại, đổi công tắc, tự mở khi tắt: không thưởng lần hai
	bat(true); var dd := du({"boar": 1}); dd.rua.build.pen.lv = 5; dat(dd); for id: String in trail14().slice(0, 4): Progress.tame(id)  # chuồng 5: tắt công tắc là bảng cũ mở đủ đàn
	Progress.commit(); var v := vi_(); card_.clear()
	for id: String in trail14().slice(0, 4): Progress.tame(id)
	ok(vi_() == v and card_.is_empty(), "gọi lại: không thưởng")
	mo(); Progress.tame("goat"); Progress.new_mounts(); ok(vi_() == v and card_.is_empty(), "nạp lại rồi gọi: không thưởng")
	bat(false); Progress.commit(); Progress.new_mounts(); Progress.commit(); bat(true); mo()
	for id: String in trail14(): Progress.tame(id)
	ok(vi_() == v and card_.is_empty() and dan().size() == 21 and Progress.s.rua.tamed.size() == 4, "tắt công tắc (tự mở đủ đàn) rồi bật lại: không thưởng, con tự mở không vào tamed, mốc không nhảy")

func _dia() -> void:  # đàn, dấu đã bắt, ví, Lõi cùng xuống đĩa ở mốc sáng; trước mốc đĩa không đổi một chữ
	bat(true); dat(du({"boar": 1})); for id: String in trail14().slice(0, 3): Progress.tame(id)
	Progress.commit(); var truoc := doc(SV); var v := kho(); var con: String = trail14()[3]; Progress.tame(con)
	ok(doc(SV) == truoc, "vừa bắt: đĩa chưa đổi"); Progress._notification(NOTIFICATION_APPLICATION_PAUSED); Progress.save(); ok(doc(SV) == truoc, "app xuống nền, ghi giữa ngày: đĩa vẫn chưa có gì")
	mo(); ok(kho() == v and not Progress.s.mounts.has(con) and Progress.s.rua.tamed.size() == 3, "tắt app trước mốc sáng: chưa có thú, chưa có thưởng")
	card_.clear(); Progress.tame(con); Progress.commit(); var d: Dictionary = JSON.parse_string(doc(SV))
	ok(d.mounts.has(con) and d.rua.tamed.size() == 4 and cong(v, [int(d.wallet.wood), int(d.wallet.stone), int(d.wallet.core)]) == [12, 12, 1] and d.seen.has("new:" + con) and card_.size() == 1, "mốc sáng: đĩa có cả thú, dấu đã bắt, 12 gỗ, 12 đá, 1 Lõi, huy hiệu")
	mo(); ok(not Progress.tame(con) and cong(v, kho()) == [12, 12, 1], "mở lại: giữ nguyên, không bắt lại được")

func _cuoi() -> void:  # quyền chọn tay và cấp chung
	bat(true); var d := du({"boar": 4}); d.mount = "boar"; dat(d); Progress.tame("leafbird"); ok(Progress.mount_id() == "leafbird", "chưa từng chọn tay: con nhanh hơn được cưỡi luôn")
	ok(int(Progress.s.mounts.leafbird) == 1 and int(Progress.s.mounts.boar) == 4 and Progress.mount_lv() == 4, "con mới cấp 1, cấp chung cả đàn giữ 4")
	Progress.tame("goat"); ok(Progress.mount_id() == "leafbird", "con chậm hơn: giữ con đang cưỡi")
	dat(du({"boar": 1})); Progress.ride("boar"); Progress.tame("leafbird"); ok(Progress.mount_id() == "boar", "đã chọn tay: con mới không tự được cưỡi")
	dat(du({"boar": 1})); Progress.ride("off"); Progress.tame("leafbird"); ok(Progress.s.mount == "off" and Progress.mount_id() == "", "đã cho nghỉ: vẫn đi bộ")

func _cach_co() -> void:  # chữ "Cách có" theo công tắc
	bat(false); var sai: Array = []
	for id: String in Data.mounts.items:
		if Tribe.mount_how(id) != String(Data.mounts.items[id].need): sai.append(id)
	ok(sai.is_empty(), "tắt: 21 con ghi y như need %s" % [sai])
	bat(true)
	for id: String in Data.mounts.items:
		var m: Dictionary = Data.mounts.items[id]; var t := Tribe.mount_how(id)
		if not Tribe.by_trail(id):
			if t != String(m.need): sai.append([id, t])
			continue
		var lv := int(m.trail); var cap := "Xây Chuồng thú" if lv == 1 else "Chuồng thú cấp %d" % lv
		if not cap in t or not "dấu chân" in t or "cấp 4" in t or "cấp 5" in t or (m.has("flag") and not t.begins_with(String(m.need).get_slice(", Chuồng", 0))): sai.append([id, t])
	ok(sai.is_empty(), "bật: thú dấu chân ghi Chuồng 1/2/3, trùm phải hạ và theo dấu chân; thú cốt truyện không đổi %s" % [sai])
	ok(Tribe.mount_how("hyena").begins_with("Hạ Vua Sừng Đá, Chuồng thú cấp 2") and Tribe.mount_how("goat").begins_with("Xây Chuồng thú"), "ví dụ: %s / %s" % [Tribe.mount_how("hyena"), Tribe.mount_how("goat")])
	dat(lang(1)); ok(Tribe.mount_lack("tricera") == "Còn thiếu: Chuồng thú cấp 3, hạ Hoả Gầm" and Tribe.mount_lack("goat") == "", "báo đúng thứ còn thiếu: %s" % Tribe.mount_lack("tricera"))

func _theo() -> void:  # chọn con để theo
	bat(true); dat(lang(1)); ok(Progress.trail_next() == "goat", "không chọn: con bậc thấp nhất đủ điều kiện mà chưa có")
	ok(not Progress.trail_set("lizard") and Progress.s.rua.trail == "", "chưa đủ điều kiện thì không theo được")
	ok(not Progress.trail_set("boar") and Progress.s.rua.trail == "", "thú cốt truyện không theo được")
	ok(Progress.trail_set("leafbird") and Progress.trail_next() == "leafbird", "chọn con đủ điều kiện")
	Progress.s.rua.trail = "tricera"; ok(Progress.trail_next() == "goat", "con đang ghi trong bản lưu mà chưa đủ điều kiện: theo con mặc định")
	Progress.s.rua.trail = "goat"; Progress.s.mounts["goat"] = 1; ok(Progress.trail_next() == "leafbird", "con đang chọn đã có: sang con kế")
	bat(false); ok(Progress.trail_next() == "" and Progress.trail_today() == "", "tắt: không theo gì")

func _chot_ngay() -> void:  # đổi con có hiệu lực từ sáng hôm sau
	bat(true); dat(lang(1)); Progress.trail_dawn(); Progress.commit(); Progress.trail_set("leafbird"); ok(Progress.trail_today() == "goat" and Progress.trail_next() == "leafbird", "đổi giữa ngày: hôm nay vẫn goat, mai leafbird")
	Tribe.d().beast = "mammoth"; Progress.commit(); mo(); Progress.trail_dawn(); ok(Progress.trail_today() == "goat" and Progress.s.rua.trail == "leafbird", "đổi con rồi đổi cự thú (ghi giữa sáng) rồi mở lại: vẫn là con đã chốt")
	Tribe.d().day = Tribe.day() + 1; Progress.trail_dawn(); ok(Progress.trail_today() == "leafbird", "sáng hôm sau mới đổi")
	Progress.tame("leafbird"); ok(Progress.trail_today() == "" and Progress.trail_next() == "goat", "bắt được con hôm nay: hôm nay hết dấu, không nhảy sang con khác")
	bat(false); dat(lang(1)); Progress.trail_dawn(); Progress.commit(); bat(true); Progress.trail_set("leafbird"); ok(Progress.trail_today() == "goat", "bật công tắc giữa ngày rồi đổi con: hôm nay không đổi theo")
	bat(false); ok(Progress.trail_today() == "", "tắt giữa ngày: hết dấu"); bat(true); ok(Progress.trail_today() == "goat", "bật lại trong ngày: vẫn con đã chốt")
	dat(lang(1, ["meo"], {"goat": 1, "leafbird": 1})); Progress.trail_dawn(); Tribe.st("pen").lv = 3; Progress.commit(); ok(Progress.trail_today() == "" and Progress.trail_next() == "lizard", "nâng chuồng giữa sáng: hôm nay chưa có, mai mới có")

# --- màn hình ---
func _mo(sub: String = "mount") -> KitScreen:
	await shut(); KitScreen.sub = sub; m.show_screen("hero"); KitScreen.sub = sub; (m.open as KitScreen).rebuild(); await sec(0.3); return m.open as KitScreen
func _co(n_: Node, name_: String) -> Node: return n_.find_child(name_, true, false)
func _chu(n_: Node) -> String: return " / ".join(n_.find_children("*", "Label", true, false).filter(func(l: Label) -> bool: return l.is_visible_in_tree()).map(func(l: Label) -> String: return l.text))

func _man_thu() -> void:
	bat(false); await cave(1, L3.merged({"pen": 1})); var k := await _mo()
	ok(_co(k, "theo_dau") == null and _co(k, "dau_goat") == null, "tắt: tab Thú không có dải theo dấu, không dấu trên ô")
	k._info("mount", "goat"); await sec(0.3); ok(_nut(k._pop, "Theo dấu") == null and _text(k._pop, "Cách có: Chuồng thú cấp 2"), "tắt: thẻ thú y như cũ")
	bat(true); Progress.trail_dawn(); k = await _mo()
	ok(_co(k, "theo_dau") != null and _co(k, "dau_goat") != null and _text(_co(k, "theo_dau"), "Đang theo dấu") and _text(_co(k, "theo_dau"), "Dê Núi"), "bật: dải ghi con đang theo, ô Dê Núi có dấu")
	k._info("mount", "goat"); await sec(0.3); var b := _nut(k._pop, "Đang theo dấu"); ok(b != null and b.disabled and _nut(k._pop, "Theo dấu") == null and _text(k._pop, "Theo dấu chân"), "thẻ con đang theo ghi trạng thái, cách có ghi theo dấu chân")
	k._info("mount", "tricera"); await sec(0.3); b = _nut(k._pop, "Theo dấu"); ok(b != null and not b.disabled and b.has_meta("why"), "con chưa đủ điều kiện: nút vẫn bấm được")
	b.pressed.emit(); await sec(0.2); ok(k.has_node("warn") and _text(k.get_node("warn"), "Còn thiếu: Chuồng thú cấp 3") and Progress.s.rua.trail == "", "bấm thì báo còn thiếu gì, không đổi con")
	k._info("mount", "boar"); await sec(0.3); ok(_nut(k._pop, "Theo dấu") == null, "thú đã có: không có nút theo dấu")
	k._info("mount", "rhino"); await sec(0.3); ok(_nut(k._pop, "Theo dấu") == null, "thú cốt truyện: không có nút theo dấu")
	k._info("mount", "leafbird"); await sec(0.3); _nut(k._pop, "Theo dấu").pressed.emit(); await sec(0.4)
	var t: Node = _co(k, "theo_dau"); ok(Progress.s.rua.trail == "leafbird" and Progress.trail_today() == "goat" and _text(t, "Hôm nay") and _text(t, "Dê Núi") and _text(t, "Ngày mai") and _text(t, "Đà Điểu Lá"), "đổi con: dải tách hôm nay và ngày mai: %s" % _chu(t))
	ok(_co(k, "dau_leafbird") != null and _co(k, "dau_goat") != null and (_co(k, "dau_goat") as CanvasItem).modulate.a < 1.0, "ô con của mai có dấu rõ, con hôm nay dấu mờ")
	var bad := {}; _over(k, "tab Thú", bad)
	# tên và điều kiện dài nhất, đủ mọi trạng thái nút
	Progress.s.rua.trail_on = {"day": Tribe.day(), "id": "axolotl"}; Progress.s.rua.build.pen.lv = 3
	for f: String in ["meo", "veo", "gam", "won2", "won3", "won4"]: Tribe.d().flags[f] = true
	ok(Progress.trail_set("ankylo"), "chọn Giáp Long Lửa"); k.rebuild(); await sec(0.3); _over(k, "dải tên dài", bad)
	for id: String in Data.mounts.items: k._quiet = true; k._info("mount", id); await sec(0.1); _over(k._pop, "thẻ " + id, bad)
	Progress.s.rua.build.pen.lv = 0; Tribe.d().flags.erase("won4"); Progress.s.mounts = {"boar": 1}
	for id: String in ["tricera", "peacock"]: k._quiet = true; k._info("mount", id); await sec(0.1); _nut(k._pop, "Theo dấu").pressed.emit(); await sec(0.3); _over(k, "báo thiếu " + id, bad)
	ok(bad.is_empty(), "không tràn chữ %s" % [bad])
	await shut(); KitScreen.sub = "wp"

func _bo(_i: String) -> void: pass
func _the(plan_of: Callable) -> RouteScreen:
	await shut(); var r := RouteScreen.new(); r.plan_of = plan_of; r.on_pick = _bo; m._show(r); await sec(0.3); return r

func _the_duong() -> void:
	bat(true); await cave(3, L3.merged({"pen": 1})); Progress.trail_dawn()
	var rong := await _the(func(_d: Dictionary, _day: int, _r: String) -> Dictionary: return {}); var goc := _chu(rong); var cao := (_co(rong, "way_safe") as Control).size.y
	ok(_co(rong, "trail_safe") == null and _co(rong, "trail_danger") == null, "không có plan: thẻ y như cũ")
	var hoi: Array = []; var gia := func(d: Dictionary, day: int, r: String) -> Dictionary: hoi.append([day, r, d.hash() == Tribe.route_def(r).hash()]); return {"kind": "trail", "id": Progress.trail_today()} if r == "safe" else {}
	var s := await _the(gia); var v: Node = _co(s, "trail_safe")
	ok(v != null and _co(s, "trail_danger") == null and _text(v, Data.mounts.items[Progress.trail_today()].name) and v.find_children("*", "TextureRect", true, false).any(func(q: TextureRect) -> bool: return q.texture == Data.icon(Data.mounts.items[Progress.trail_today()].icon)), "thẻ lối an toàn hiện icon và tên con của hôm nay")
	ok(hoi == [[Tribe.day(), "safe", true], [Tribe.day(), "danger", true]], "gọi plan(route_def, ngày, lối) mỗi lối một lần: %s" % [hoi])
	var g: Array = ["safe", "danger"].map(func(q: String) -> float: return ((_co(s, "way_" + q) as Control).find_children("*", "PanelContainer", true, false)[-1] as Control).global_position.y)
	ok(absf(g[0] - g[1]) < 1.0, "hai nút Đi vẫn ngang hàng: %s" % [g])
	var bad := {}; _over(s, "thẻ đường", bad)
	s = await _the(func(_d: Dictionary, _day: int, r: String) -> Dictionary: return {"kind": "trail", "id": "axolotl"} if r == "safe" else {}); _over(s, "thẻ đường, tên dài", bad); ok(bad.is_empty(), "thẻ không tràn chữ %s" % [bad])
	s = await _the(func(_d: Dictionary, _day: int, _r: String) -> Dictionary: return {"kind": "chest", "id": "x"}); ok(_co(s, "trail_safe") == null, "mục tiêu loại khác: chưa vẽ gì")
	await shut(); var that := RouteScreen.new(); that.on_pick = _bo; m._show(that); await sec(0.3)
	var p_: Dictionary = HuntPoi.plan(Tribe.route_def("safe"), Tribe.day(), "safe")  # bản thật của Gameplay: có nội dung thì phải khớp con của hôm nay
	ok((p_.is_empty() and _co(that, "trail_safe") == null) or (p_.get("id") == Progress.trail_today() and _co(that, "trail_safe") != null), "plan thật khớp thẻ và trail_today: %s" % [p_.get("id", "")])
	bat(false); s = await _the(HuntPoi.plan); ok(_co(s, "trail_safe") == null and _chu(s) == goc and absf((_co(s, "way_safe") as Control).size.y - cao) < 1.0, "tắt: thẻ y như cũ, cùng chiều cao")
	await shut()
