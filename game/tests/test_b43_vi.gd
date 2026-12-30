extends "res://tests/test_b43_khoa.gd"
## Test F-4323A-05 (ví thiếu một loại) và F-4323A-06 (công trình hỏng mà vẫn coi là lành). Đọc lại file thật trên đĩa, so MD5.
## Vào cảnh làng thật sau phục hồi: test_b43_vi_lang.
## Tham số: vi | nha | khac | quet để chia ra chạy song song; để trống là chạy hết. quet = quét mọi khoá với giá trị hỏng rồi gọi các hàm chính (SCRIPT ERROR là rớt).
const VI := ["gold", "stone", "wood", "bone", "gem", "core"]
const MAT := "@thieu"  # đánh dấu: xoá hẳn khoá

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://b43/save_rua.json"; DirAccess.make_dir_recursive_absolute("user://b43"); bat(false)
	var p := (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]
	if p in ["", "vi"]: _vi(); _tien_trinh()
	if p in ["", "nha"]: _nha()
	if p in ["", "khac"]: _so_xau(); _vung(); _am_tinh(); _sach()
	if p in ["", "quet"]: _quet()
	_xoa(); print("B43_VI: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func _day_du() -> Dictionary:
	var g := _goc(); g.wallet = {"gold": 640, "stone": 31, "wood": 42, "bone": 13, "gem": 7, "core": 3}
	g.rua.build = {"bench": {"lv": 3, "paid": {"wood": 4}, "broken": false}, "pen": {"lv": 2, "paid": {"stone": 2}, "broken": true}, "tower": {"lv": 1, "paid": {}, "broken": false}}
	return g
func _sua(g: Dictionary, path: String, v: Variant) -> Dictionary:  # path kiểu "rua/build/pen/lv"
	var h: Dictionary = JSON.parse_string(JSON.stringify(g)); var k := path.split("/"); var c: Dictionary = h
	for i in k.size() - 1: c = c[k[i]]
	if v is String and v == MAT: c.erase(k[-1])
	else: c[k[-1]] = v
	return h

func _ca(ten: String, path: String, v: Variant) -> void:
	var tot := JSON.stringify(_day_du(), "\t"); var hong := JSON.stringify(_sua(_day_du(), path, v), "\t")
	# còn .bak lành
	_xoa(); ghi(SV, hong); ghi(SV + ".bak", tot); var md := FileAccess.get_md5(SV + ".bak"); mo()
	var w: Dictionary = Progress.s.wallet; var goc: Dictionary = _day_du()
	ok(Progress.load_source == "backup" and VI.all(func(q: String) -> bool: return int(w[q]) == int(goc.wallet[q])) and int(Progress.s.rua.build.pen.lv) == 2, "%s: đọc bản sao lưu, số đúng (nguồn %s)" % [ten, Progress.load_source])
	ok(doc(SV) == hong and FileAccess.get_md5(SV + ".bak") == md, "%s: mới mở thì hai file còn nguyên" % ten)
	Progress.commit(); ok(FileAccess.get_md5(SV + ".bak") == md and co(hong), "%s: lần ghi đầu không đè .bak tốt, bản hỏng cất riêng y nguyên" % ten)
	var dung := func(p: String) -> bool:
		var d: Variant = JSON.parse_string(doc(p)); return d is Dictionary and VI.all(func(q: String) -> bool: return int(d.wallet.get(q, -1)) == int(goc.wallet[q])) and int(d.rua.build.pen.lv) == 2 and bool(d.rua.build.pen.broken) and int(d.rua.build.pen.paid.get("stone", 0)) == 2
	ok(dung.call(SV) and dung.call(SV + ".bak"), "%s: trên đĩa file chính và .bak đều còn số đúng" % ten)
	Progress.commit(); ok(dung.call(SV) and dung.call(SV + ".bak"), "%s: ghi lần hai vẫn đúng" % ten)
	# không có .bak
	_xoa(); ghi(SV, hong); var m2 := FileAccess.get_md5(SV); mo()
	ok(Progress.load_source == "partial" and Progress.store.locked, "%s, không .bak: khoá ghi (nguồn %s)" % [ten, Progress.load_source])
	Progress.save(); Progress.commit(); ok(FileAccess.get_md5(SV) == m2 and not FileAccess.file_exists(SV + ".bak"), "%s: save() không đổi một byte" % ten)
	if not Progress.store.locked: return
	ok(Progress.store.call("salvage") and co(hong) and FileAccess.get_md5(SV) == m2, "%s: phục hồi cất đủ bản gốc trước, chưa ghi gì" % ten)
	Progress.load_game(); _goi_tribe(); ok(Progress.commit() and co(hong), "%s: phục hồi xong ghi được, bản gốc còn" % ten)
	mo(); ok(Progress.load_source == "main", "%s: mở lại bình thường (%s)" % [ten, Progress.load_source])

func _vi() -> void:
	for q: String in VI:
		_ca("ví thiếu " + q, "wallet/" + q, MAT)
	for v: Variant in [null, "12", -5, [], {}]:
		_ca("ví core là " + JSON.stringify(v), "wallet/core", v)
	_ca("ví stone âm", "wallet/stone", -1)

func _nha() -> void:
	for v: Variant in [null, {}, [], 2, "x"]:
		_ca("pen là " + JSON.stringify(v), "rua/build/pen", v)
	for f: Array in [["lv", MAT], ["lv", "2"], ["lv", null], ["lv", -1], ["paid", MAT], ["paid", null], ["paid", []], ["paid", {"stone": "x"}], ["paid", {"stone": null}], ["paid", {"stone": -2}], ["broken", MAT], ["broken", null], ["broken", 1], ["broken", "true"]]:
		_ca("pen.%s %s" % [f[0], "thiếu" if f[1] is String and f[1] == MAT else "là " + JSON.stringify(f[1])], "rua/build/pen/" + f[0], f[1])

func _so_xau() -> void:  # cấp không nguyên hay vượt trần, số vô lý trong ví và phần đã góp
	for v: Variant in [2.5, 6, 99, 1e30]:
		_ca("pen.lv là " + JSON.stringify(v), "rua/build/pen/lv", v)
	_ca("pen.paid 1e30", "rua/build/pen/paid", {"stone": 1e30})
	for q: String in VI:
		for v: Variant in [1e30, 1e13, -5]:
			_ca("ví %s là %s" % [q, v], "wallet/" + q, v)
func _vung() -> void:  # ngày vào vùng và cờ vùng luôn ghi cùng lúc (Tribe.enter_land): còn cờ mà mất ngày là hỏng, kẻo sáng sau vào lại vùng từ đầu và nhận lại quà
	for v: Variant in [MAT, null, "x", -1, 0]: _ca("ngày vào vùng 2 là %s" % [v], "rua/ch2", v)
	_ca("mất đàn thú mà danh sách đã bắt còn", "mounts", MAT)
	var o := SaveStore.validate(_sua(_day_du(), "mounts", MAT)); ok(o.mounts.has("goat") and o.mounts.has("lizard") and o.rua.tamed == ["goat", "lizard"], "mất đàn: con đã bắt được trả lại %s" % [o.mounts])
func _tien_trinh() -> void:  # bản từ B4.3 mất khoá tiến trình là hỏng
	var khoa: Array = ["level", "xp", "sp", "claimed", "own", "upgrades", "skills", "shop", "unlocks", "quests", "buys", "pick", "load", "look", "tworn", "mount", "weapons", "rua/jobs", "rua/nights"]
	var lot: Array = []; var tot := JSON.stringify(_day_du())
	for k: String in khoa:
		for v: Variant in [MAT, null, true]:
			var hong := JSON.stringify(_sua(_day_du(), k, v), "\t"); _xoa(); ghi(SV, hong); ghi(SV + ".bak", tot); mo(); var nguon: String = Progress.load_source; Progress.commit()
			if not (nguon == "backup" and doc(SV + ".bak") == tot and co(hong)): lot.append("%s=%s:%s" % [k, v, nguon])
	ok(lot.is_empty(), "%d khoá tiến trình, thiếu hoặc sai kiểu: đọc .bak, không đè %s" % [khoa.size(), lot])
	for f: Array in [["level", 0], ["xp", -1], ["weapons", {}]]:
		_xoa(); ghi(SV, JSON.stringify(_sua(_day_du(), f[0], f[1]))); ok(SaveStore.new(SV)._state(SV) == "hurt", "%s là %s: hỏng" % f)

func _kieu_cu(ver: int, wallet: Dictionary) -> Dictionary:  # bản trước B4.3: không có khoá nào của B4.3
	var d := _day_du(); d.schema_version = ver; d.wallet = wallet
	for k: String in ["tame_v", "trail", "tamed", "today", "mount_pick"]: d.rua.erase(k)
	if ver < 3: d.erase("rua"); d.erase("mounts"); d.erase("tgear")
	return d
func _lanh(ten: String, d: Dictionary) -> void:
	var t := JSON.stringify(d, "\t"); _xoa(); ghi(SV, t); ghi(SV + ".bak", JSON.stringify(_goc())); mo()
	ok(Progress.load_source == "main" and int(Progress.s.wallet.gold) == int(d.wallet.get("gold", 0)), "%s: vẫn lành (%s)" % [ten, Progress.load_source])
	Progress.commit(); ok(co(t), "%s: ghi được, bản gốc còn nguyên" % ten)

func _am_tinh() -> void:
	for ver in [1, 2, 3]:
		_lanh("v%d ví đủ sáu" % ver, _kieu_cu(ver, _day_du().wallet))
		_lanh("v%d bản public 26/12: chưa có Lõi" % ver, _kieu_cu(ver, {"gold": 5, "stone": 6, "wood": 7, "bone": 8, "gem": 9}))
		_lanh("v%d trước khi có Ngọc" % ver, _kieu_cu(ver, {"gold": 5, "stone": 6, "wood": 7, "bone": 8}))
	for q: String in ["stone", "wood", "bone"]:
		var w: Dictionary = {"gold": 5, "stone": 6, "wood": 7, "bone": 8}; w.erase(q); var d := _kieu_cu(3, w); _xoa(); ghi(SV, JSON.stringify(d)); ok(SaveStore.new(SV)._state(SV) == "hurt", "v3 trước B4.3 thiếu %s: là hỏng" % q)
	var g := _day_du(); g.rua.build = {}; _lanh("chưa xây công trình nào", g)
	g = _day_du(); g.rua.build = {"bench": {"lv": 0, "paid": {}, "broken": false}}; _lanh("chỉ có một khoá công trình", g)
	var goc_ := ProjectSettings.globalize_path("res://") + "../../"; var xau: Array = []; var so := 0; var st := SaveStore.new("")
	for thu: String in DirAccess.get_directories_at(goc_):
		if not thu.begins_with("ql"): continue
		for f: String in DirAccess.get_files_at(goc_ + thu):
			if not ".json" in f or f.begins_with("du_kien"): continue
			var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(goc_ + thu + "/" + f))
			if not j is Dictionary or not j.has("schema_version"): continue
			so += 1; if st._state(goc_ + thu + "/" + f) != "ok": xau.append(thu + "/" + f)
	for p: String in [DIR, LUU]:
		for f: String in DirAccess.get_files_at(p):
			if f.ends_with(".json") and not f.begins_with("du_kien"): so += 1; if st._state(p + f) != "ok": xau.append(p + f)
	ok(xau.is_empty() and so >= 45, "%d bản lưu thật và mẫu đều lành %s" % [so, xau])

func _sach() -> void:  # validate giữ phần còn đọc được, phần hỏng về mặc định; bản lành không đổi gì
	var d := _day_du(); d.rua.build = {"pen": {"lv": 2, "paid": {"stone": 2, "wood": "x", "bone": -1}, "broken": 1}, "tower": null, "bench": {"lv": "x", "paid": null, "broken": true}, "store": {}, "fence": {"lv": 99, "paid": {}, "broken": false}}
	var b: Dictionary = SaveStore.validate(JSON.parse_string(JSON.stringify(d))).rua.build
	ok(JSON.stringify(b.get("pen")) == JSON.stringify({"broken": false, "lv": 2.0, "paid": {"stone": 2.0}}), "pen giữ cấp và phần góp đọc được %s" % [b.get("pen")])
	ok(not b.has("tower"), "công trình không đọc được gì thì coi như chưa xây %s" % [b.get("tower")])
	ok(b.bench.lv == 0 and b.bench.paid == {} and b.bench.broken == true and b.store.lv == 0, "phần hỏng về mặc định %s %s" % [b.bench, b.store])
	ok(int(b.fence.lv) == 5, "cấp quá trần dữ liệu thì kéo về trần (%s)" % b.fence.lv)
	var t: Dictionary = JSON.parse_string(JSON.stringify(_day_du())); ok(JSON.stringify(SaveStore.validate(t.duplicate(true)).rua.build) == JSON.stringify(t.rua.build), "bản lành: công trình không đổi một chữ")

func _goi_tribe() -> void:
	Tribe.day(); Tribe.stage(); Tribe.c(); Tribe.span(); Tribe.needs_route(); Tribe.today(); Tribe.econ(); Tribe.roll_event(); Tribe.event()
	for r: String in ["safe", "danger"]: Tribe.kind_of(r); Tribe.route_def(r)
	Tribe.day_def(); Tribe.plan_day(Tribe.day() + 1)
	for id: String in Data.buildings.items:
		Tribe.lv(id); Tribe.broken(id); Tribe.works(id); Tribe.full(id); Tribe.shown(id); Tribe.need(id); Tribe.left(id); Tribe.affordable(id); Tribe.can_give(id); Tribe.help(id); Tribe.worker(id)
	Progress.s.wallet.wood += 1; Progress.s.wallet.stone += 1
	for id: String in Data.buildings.items: Tribe.give(id)
	Tribe.wreck(); Tribe.mend()
	for w: String in Tribe.people(): Tribe.job_of(w); Tribe.assign(w, "tower")
	Tribe.cap(); Tribe.weapon_bonus(); Tribe.tower_dps(); Tribe.home_hp(); Tribe.gifts(); Tribe.fence_hp(); Tribe.fire(); Tribe.bolt(); Tribe.regen(); Tribe.crew(); Tribe.haul("lumber"); Tribe.haul("quarry"); Tribe.mine_more(); Tribe.hunter(); Tribe.mounts(); Tribe.forge_price()
	for p: String in Data.shop.ads: Tribe.ad_ok(p)
	Progress.max_hp(); Progress.power(); Progress.village_dps(); Progress.move_speed(); Progress.new_mounts(); Progress.trail_dawn(); Progress.trail_today(); Progress.new_skins(); Progress.open_gate(); Progress.unlock_weapons(); Progress.best_all(); Progress.gear_pick(); Progress.quest(); Progress.avatar_tex()

func _lang_that() -> void:  # phục hồi rồi vào cảnh làng thật, để vài khung hình chạy
	var that := "user://save_rua.json"
	if FileAccess.file_exists(that): ok(false, "đang có bản lưu thật: đặt XDG_DATA_HOME riêng"); return
	var d := _day_du(); d.rua.build = {"pen": null, "tower": {}, "bench": {"lv": "x"}, "store": {"lv": 2, "paid": null}}  # bốn kiểu hỏng trong một bản: mỗi lượt chạy chỉ vào làng một lần
	ghi(that, JSON.stringify(d)); Progress.store = SaveStore.new(that); Progress.load_game()
	if Progress.store.locked and Progress.store.call("salvage"): Progress.load_game(); Progress.commit()
	var b := await _boot()
	ok(WaitScreen.now != null and not Progress.store.locked and Progress.load_source == "main", "công trình hỏng: phục hồi rồi vào làng (%s)" % Progress.load_source)
	_goi_tribe()

func _quet() -> void:  # mọi khoá cấp một và khoá trong rua: null, sai kiểu, thiếu. Không còn .bak, phục hồi rồi gọi các hàm chính
	var goc := _day_du()
	goc.rua.flags["ch3"] = true; goc.rua.merge({"route": "safe", "jobs": {"meo": "tower"}, "lost": 2, "late": 1, "nights": 3, "lv_wait": 0, "event": {"day": 30, "kind": "trader", "got": []}, "ev_bag": ["ash"], "ev_next": 33, "ch3": 20, "forged": 1, "haul": {"day": 30, "n": 1}, "ads": {"chest": 1}, "herd_new": ["boar"], "hunter": "roc", "lay": {}, "lay_day": 3, "lay_free": {}, "prep": {}, "came": ["meo"], "won_gift": 1}, true)
	var khoa: Array = goc.keys().filter(func(k: String) -> bool: return k != "schema_version"); for k: String in goc.rua: khoa.append("rua/" + k)
	var log_: Array = []; var lai: Array = []
	for k: String in khoa:
		for v: Variant in [MAT, null, "x", 5, -1, 1.5, true, [], ["x"], [null], {}, {"x": null}, {"day": "x"}]:
			var t := JSON.stringify(_sua(goc, k, v)); print("QUET ", k, " = ", JSON.stringify(v)); _xoa(); ghi(SV, t); mo()
			if Progress.store.locked:
				if not Progress.store.call("salvage"): log_.append(k); continue
				Progress.load_game()
			_goi_tribe(); Progress.commit(); mo()
			if Progress.load_source != "main" or Progress.store.locked: lai.append("%s=%s" % [k, JSON.stringify(v)])
	ok(log_.is_empty(), "quét %d khoá: phục hồi được hết %s" % [khoa.size(), log_]); ok(lai.is_empty(), "phục hồi, ghi rồi mở lại: bản mới lành, không khoá lần nữa %s" % [lai])
