extends "res://tests/test_b43_reward.gd"
## QA độc lập cho đợt ổn định cuối B4.3.2 (F-4323A-05, F-4323A-06, F-4324-01, 16 tổ hợp công tắc). Viết từ yêu cầu, không đọc mã sửa.
## Tham số: luu | thuong | cong (trống = cả ba) | them (dò thêm, không thuộc cổng) | lui_ghi <thư mục> | lui_lai <thư mục> (kẹp giữa hai bước này là test_b43_qa5_cu trên code cũ).
## Chỉ dùng SaveStore, Progress, Tribe, TurtleWorld và file thật trên đĩa.
const Q := "user://qa5/"
const MA := ["gold", "stone", "wood", "bone", "gem", "core"]
const KT := ["vein", "alpha", "chest"]
var q_toast: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var ar := OS.get_cmdline_user_args(); var ph: String = ar[0] if ar.size() > 0 else ""; var t0 := Time.get_ticks_msec()
	DirAccess.make_dir_recursive_absolute(Q); SV = Q + "save_rua.json"; Progress.store = SaveStore.new(SV); tat(); q_don()
	Progress.toast.connect(func(t: String, _i: String = "") -> void: q_toast.append(t))
	ok(Data.poi.on.values().all(func(x: Variant) -> bool: return x == false), "poi.json: bốn công tắc đang tắt")
	if ph in ["", "luu"]: await q_luu()
	if ph in ["", "thuong"]: await q_thuong()
	if ph in ["", "cong"]: await q_cong()
	if ph == "them": await q_them()
	if ph == "lui_ghi": await q_lui_ghi(ar[1])
	if ph == "lui_lai": await q_lui_lai(ar[1])
	tat(); q_don(); print("B43_QA5: %d test, %d hỏng (phần '%s', %d giây)" % [n, fails, ph, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)

# ---------------- file trên đĩa ----------------
func q_don() -> void:
	for f: String in DirAccess.get_files_at(Q): DirAccess.remove_absolute(Q + f)
func q_ghi(p_: String, t: String) -> void: var f := FileAccess.open(p_, FileAccess.WRITE); f.store_string(t); f.close()
func q_md5(p_: String) -> String: return FileAccess.get_md5(p_) if FileAccess.file_exists(p_) else ""
func q_cat(md: String) -> bool:  # nội dung này còn nguyên trong một file cất riêng (không tính file chính và .bak)
	return Array(DirAccess.get_files_at(Q)).any(func(f: String) -> bool: return not f in ["save_rua.json", "save_rua.json.bak", "save_rua.json.tmp"] and q_md5(Q + f) == md)
func q_mo() -> void: Progress.store = SaveStore.new(SV); Progress.load_game()
func q_js(d: Variant) -> String: return JSON.stringify(d, "\t")
func q_chep(d: Dictionary) -> Dictionary: return JSON.parse_string(JSON.stringify(d))

# ================ F-4323A-05, F-4323A-06 ================
func q_goc() -> Dictionary:  # bản v3 đời B4.3 lành, mọi loại trong ví đều khác 0
	var g := BeastTry.make(3); g.wallet = {"gold": 640, "stone": 111, "wood": 222, "bone": 33, "gem": 44, "core": 5}
	g.rua.build["pen"] = {"lv": 3, "paid": {"wood": 4}, "broken": false}; g.rua.build["bench"] = {"lv": 3, "paid": {}, "broken": false}
	g.mounts = {"boar": 2, "goat": 1}; g.rua.tamed = ["goat"]; g.tgear = {}; return q_chep(g)
func q_xau() -> Dictionary: var h := q_chep(q_goc()); h.wallet.gold = 777; h.rua.day = int(h.rua.day) + 1; return h
func q_ca_vi() -> Array:  # [tên, bản hỏng]
	var o: Array = []
	for k: String in MA:
		for v: Array in [["thiếu"], ["null", null], ["chuỗi", "9"], ["mảng", []]]:
			var h := q_xau()
			if v.size() == 1: h.wallet.erase(k)
			else: h.wallet[k] = v[1]
			o.append(["ví %s %s" % [k, v[0]], h])
	return o
func q_ca_nha() -> Array:
	var o: Array = []
	for id: String in q_goc().rua.build:
		var h := q_xau(); h.rua.build[id] = null; o.append(["%s = null" % id, h])
	for id: String in ["pen", "bench"]:
		for v: Variant in ["abc", 5, [], {}]:
			var h := q_xau(); h.rua.build[id] = v; o.append(["%s = %s" % [id, JSON.stringify(v)], h])
	for f: Array in [["lv"], ["lv", null], ["lv", "2"], ["lv", []], ["paid"], ["paid", null], ["paid", []], ["paid", "x"], ["paid", {"wood": null}], ["broken"], ["broken", null], ["broken", "no"], ["broken", []]]:
		for id: String in ["pen", "tower"]:
			if not q_goc().rua.build.has(id): continue
			var h := q_xau()
			if f.size() == 1: h.rua.build[id].erase(f[0])
			else: h.rua.build[id][f[0]] = f[1]
			o.append(["%s.%s %s" % [id, f[0], "thiếu" if f.size() == 1 else "= " + JSON.stringify(f[1])], h])
	return o

func q_luu() -> void:
	print("-- luu: bản cũ hợp lệ"); await q_ban_cu()
	var ca := q_ca_vi() + q_ca_nha(); var tot := q_js(q_goc())
	print("-- luu: còn .bak lành (%d ca)" % ca.size())
	for c: Array in ca:
		var hong := q_js(c[1]); var ten: String = c[0]
		q_don(); q_ghi(SV, hong); q_ghi(SV + ".bak", tot); var mh := q_md5(SV); var mt := q_md5(SV + ".bak"); q_mo()
		var dung := Progress.load_source == "backup"
		ok(dung and int(Progress.s.wallet.gold) == 640 and MA.all(func(k: String) -> bool: return int(Progress.s.wallet[k]) == int(q_goc().wallet[k])), "%s, .bak lành: đọc .bak, ví đủ (nguồn %s)" % [ten, Progress.load_source])
		ok(q_md5(SV) == mh and q_md5(SV + ".bak") == mt, "%s: mới mở thì hai file còn nguyên MD5" % ten)
		for i in 2:  # chưa nhận ra bản hỏng thì ghi thẳng qua SaveStore: commit đọc công trình hỏng sẽ SCRIPT ERROR và dừng cả bộ
			if dung: Progress.commit()
			else: Progress.store.save(Progress.s)
		ok(q_md5(SV + ".bak") == mt or q_md5(SV + ".bak") == q_md5(SV) and SaveStore.new(SV).load_save().source == "main" and dung, "%s: hai lần ghi, .bak không bao giờ thành bản hỏng" % ten)
		ok(q_cat(mh), "%s: bản hỏng được cất nguyên MD5" % ten)
	print("-- luu: không còn .bak lành")
	var viec := {"commit": func() -> void: Progress.commit(), "save": func() -> void: Progress.save(), "xuống nền": func() -> void: Progress._notification(NOTIFICATION_APPLICATION_PAUSED), "đóng app": func() -> void: Progress._notification(NOTIFICATION_WM_CLOSE_REQUEST), "chơi mới": func() -> void: Progress.new_game(), "mua bằng Ngọc": func() -> void: Progress.settle({"gem": 1}, ["skin_x"]), "ghi thẳng": func() -> void: SaveStore.new(SV).save(SaveStore.fresh())}
	for c: Array in ca:
		var hong := q_js(c[1]); var ten: String = c[0]; var khoa := true
		for b: Array in [["không .bak", ""], [".bak ghi dở", "{\"schema_version\": 3, \"wa"], [".bak hỏng y vậy", hong.replace("777", "640")]]:
			q_don(); q_ghi(SV, hong); if b[1] != "": q_ghi(SV + ".bak", b[1])
			var mh := q_md5(SV); var mb := q_md5(SV + ".bak"); q_mo()
			if Progress.load_source != "partial" or not Progress.store.locked: khoa = false; ok(false, "%s, %s: khoá ghi (nguồn %s, locked %s)" % [ten, b[0], Progress.load_source, Progress.store.locked]); continue
			var so := DirAccess.get_files_at(Q).size(); var lot: Array = []
			for k: String in viec:
				(viec[k] as Callable).call()
				if q_md5(SV) != mh or q_md5(SV + ".bak") != mb: lot.append(k); break
			ok(lot.is_empty() and DirAccess.get_files_at(Q).size() == so, "%s, %s: khoá, không đường nào đổi một byte, không sinh file %s" % [ten, b[0], lot])
		if not khoa: continue
		q_don(); q_ghi(SV, hong); var mh2 := q_md5(SV); Progress.store = SaveStore.new(SV); Progress.load_game()
		ok(Progress.store.salvage() and q_cat(mh2) and q_md5(SV) == mh2, "%s: salvage cất đủ rồi mới mở khoá, chưa ghi đè" % ten)
		print("     > sau phục hồi: %s" % ten)
		Progress.load_game(); ok(not Progress.store.locked and Progress.load_source == "partial" and MA.all(func(k: String) -> bool: return Progress.have(k) >= 0), "%s: nạp được phần còn đọc" % ten)
		ok(q_ham_nha(), "%s: gọi mọi hàm công trình không lỗi" % ten)
		ok(Progress.commit() and q_cat(mh2), "%s: ghi được, bản gốc vẫn còn" % ten)
		await mo_lai(); await shut(); tw.names(); tw.morning(false); await shut()
		ok(tw.at == "back" and Progress.load_source == "main" and q_cat(mh2), "%s: vào làng, qua một ngày, nguồn main" % ten)
		if m: m.queue_free(); m = null
		await get_tree().process_frame; get_tree().paused = false

func q_ham_nha() -> bool:  # lỗi script giữa chừng thì hàm trả false mặc định (và chay.sh báo x/3)
	for id: String in Data.buildings.items:
		Tribe.shown(id); Tribe.locked(id); Tribe.opened(id); Tribe.lv(id); Tribe.broken(id); Tribe.works(id); Tribe.full(id); Tribe.forging(id); Tribe.need(id); Tribe.left(id); Tribe.can_give(id); Tribe.affordable(id); Tribe.price(id, 1); Tribe.help(id); Tribe.help_text(id); Tribe.worker(id); Tribe.give(id)
	Tribe.cap(); Tribe.weapon_bonus(); Tribe.tower_dps(); Tribe.home_hp(); Tribe.gifts(); Tribe.fence_hp(); Tribe.heart_k(); Tribe.tough(); Tribe.mounts(); Progress.max_hp(); Tribe.wreck(); Tribe.mend()
	return true

func q_lanh(t: String, ten: String) -> void:
	q_don(); q_ghi(SV, t); var md := q_md5(SV); q_mo()
	ok(Progress.load_source == "main" and not Progress.store.locked and q_md5(SV) == md, "%s: lành (nguồn %s)" % [ten, Progress.load_source])

func q_ban_cu() -> void:
	q_lanh(q_js(q_goc()), "bản B4.3 đủ")
	var g := q_goc(); g.rua.build = {}; q_lanh(q_js(g), "chưa xây công trình nào"); g = q_goc(); g.rua.build = {"bench": g.rua.build.bench}; q_lanh(q_js(g), "chỉ có bàn chế tạo, công trình khác chưa có khoá")
	for bo: Array in [[], ["mounts"], ["tgear"], ["mounts", "tgear"]]:
		g = q_goc(); for k: String in ["tame_v", "trail", "tamed", "today", "mount_pick"]: g.rua.erase(k)
		for k: String in bo: g.erase(k)
		q_lanh(q_js(g), "v3 trước B4.3, thiếu %s" % [bo])
	var v2 := {"schema_version": 2, "hero": "roc", "level": 7, "xp": 3, "wallet": {"gold": 40, "stone": 2, "wood": 6, "bone": 1, "gem": 0}, "weapons": {"pebble": 2}, "equipped": ["pebble"], "upgrades": {}, "gear": {}}
	q_lanh(q_js(v2), "v2 không có rua, ví chưa có core"); v2.wallet["core"] = 0; q_lanh(q_js(v2), "v2 ví đủ")
	q_lanh(q_js({"schema_version": 1, "level": 2, "wallet": {"gold": 5, "stone": 1, "wood": 0, "bone": 0, "gem": 0}, "weapons": {"pebble": 3}}), "v1")
	var goc := ProjectSettings.globalize_path("res://").path_join("../..").simplify_path(); var ds: Array = []
	for d: String in ["res://tests/luu_mau", "res://tests/luu_thu"]:
		for f: String in DirAccess.get_files_at(d): if f.ends_with(".json") and not f.begins_with("du_kien"): ds.append(d + "/" + f)
	var mau := ds.size()
	for d: String in DirAccess.get_directories_at(goc):
		if d.begins_with("ql"):
			for f: String in DirAccess.get_files_at(goc + "/" + d):
				if f.ends_with(".json") or f.ends_with(".cu") or f.ends_with(".goc") or f.ends_with(".pre"): ds.append(goc + "/" + d + "/" + f)
	var xau: Array = []; var so := 0; var xong := {}
	for p_: String in ds:
		var t := FileAccess.get_file_as_string(p_); var md := t.md5_text()
		if xong.has(md) or not "schema_version" in t: continue
		xong[md] = true; q_don(); q_ghi(SV, t); q_mo(); so += 1
		if Progress.load_source != "main" or Progress.store.locked: xau.append("%s (%s)" % [p_.trim_prefix(goc), Progress.load_source])
	ok(mau == 45 and so >= 45 and xau.is_empty(), "%d bản mẫu + bản trong ql*/ (%d nội dung khác nhau) đều lành %s" % [mau, so, xau.slice(0, 8)])

# ================ F-4324-01 ================
func q_bat_dau(sd: int) -> void:
	bat(); _v = 0; q_don(); Progress.store = SaveStore.new(SV); await sang_co_do(sd)
func q_nhan(kind: String, r: String) -> Dictionary:  # xuống đất đúng lối, làm mục tiêu; trả phần được thêm
	await xuong_(r); var muc := ""
	if not tw.def.goals.is_empty(): muc = String(tw.def.goals[-1].text)
	var loai := Tribe.kind_of(r); q_toast.clear(); var a := vi_(); var lo := 0; var mo := false
	if kind == "R":
		mo = await mo_ruong()
	else:
		await toi_alpha(); var l := giet_het_dem(); lo = thuong_a(l).size(); mo = not l.is_empty(); await sec(1.0); await shut()
	var b := vi_()
	return {"loai": loai, "lam": mo, "do": cap_do(b.gear) - cap_do(a.gear), "luot": int(b.news) - int(a.news), "lo": lo, "so": int(b.gold) - int(a.gold), "vk": b.weapons != a.weapons, "go": tw.bag_n(), "core": int(b.core) - int(a.core),
		"muc": q_toast.filter(func(t: String) -> bool: return muc != "" and t.begins_with("Xong: %s," % muc)).size()}
func q_duoc(kind: String, x: Dictionary) -> bool:  # đúng một phần thưởng trọn: mục tiêu + 8 Vỏ Sò
	return x.loai == kind and x.muc == 1 and (x.luot == 2 and x.so == 28 if kind == "R" else x.lo == 1)
func q_khong(kind: String, x: Dictionary) -> bool:  # không được thêm gì của phần thưởng lối R/A
	if x.muc != 0: return false
	return x.do == 0 and x.luot == 0 and x.so == 0 and not x.vk and x.go == 0 and x.core == 0 if kind == "R" else x.lo == 0
func q_vi_dia() -> String:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SV)); return JSON.stringify([int(d.wallet.gold), int(d.wallet.core), d.gear])
func q_sua_dia(cach: String) -> void:  # như code .1/.3 mở rồi ghi lại
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SV))
	if cach == "today": d.rua.erase("today")
	elif d.rua.get("today") is Dictionary: d.rua.today.erase("paid")
	q_ghi(SV, q_js(d))
func q_tat_bat(ds: Array, lan: int = 1) -> void:  # tắt, mở lại (qua sáng, có ghi), mở lại lần nữa, bật, mở lại
	for i in lan:
		for k: String in ds: Data.poi.on[k] = false
		await mo_lai(); await shut(); Progress.commit(); await mo_lai(); await shut()
		bat(); await mo_lai(); await shut(); Progress.commit()

const BIEN := [["mở lại", []], ["code cũ bỏ rua.today", ["today"]], ["code .1/.3 chỉ bỏ cờ paid", ["paid"]], ["tắt cả ba rồi bật", ["ba"]], ["tắt vein rồi bật", ["vein"]], ["tắt alpha rồi bật", ["alpha"]], ["tắt chest rồi bật", ["chest"]], ["tắt trail rồi bật", ["trail"]],
	["tắt cả ba rồi bật, hai vòng, rồi code cũ", ["ba", "ba", "today"]], ["code cũ rồi tắt cả ba", ["today", "ba"]]]
func q_bien(l: Array) -> void:
	for c: String in l:
		match c:
			"today", "paid": q_sua_dia(c); await mo_lai(); await shut(); Progress.commit()
			"ba": await q_tat_bat(KT)
			_: await q_tat_bat([c])
	await mo_lai(); await shut()

func q_thuong() -> void:
	for q: Array in [["R", "safe"], ["A", "danger"]]:
		var k: String = q[0]; var r: String = q[1]
		for b: Array in BIEN:
			print("-- thuong %s: %s" % [k, b[0]]); await q_bat_dau(10); var x := await q_nhan(k, r)
			ok(q_duoc(k, x), "%s, %s: lần đầu nhận đủ %s" % [k, b[0], x])
			Progress.commit(); var dia0 := q_vi_dia(); await q_bien(b[1])
			ok(q_vi_dia() == dia0, "%s, %s: phần đã xuống đĩa còn nguyên, không tự thêm (%s -> %s)" % [k, b[0], dia0, q_vi_dia()])
			var z := await q_nhan(k, r)
			ok(q_khong(k, z), "%s, %s: làm lại mục tiêu trong ngày không nhận thêm %s" % [k, b[0], z])
			await mo_lai(); await shut(); Tribe.d().route = r; var vi0 := vi_(); var w_ := Progress.route_pay(k)  # đĩa chưa ghi gì từ lúc làm lại nên đây vẫn là bản sau biến đổi
			ok(w_.is_empty() and vi_() == vi0, "%s, %s: route_pay gọi thẳng cũng không trả gì %s" % [k, b[0], w_])
		# chưa xuống đĩa mà tắt game: mất cả thưởng lẫn dấu, nhận lại đúng một lần
		for b: Array in [["tắt ngay", []], ["tắt rồi code cũ", ["today"]], ["tắt rồi tắt/bật công tắc", ["ba"]]]:
			print("-- thuong %s chưa ghi: %s" % [k, b[0]]); await q_bat_dau(10); var dia0 := q_vi_dia(); var x := await q_nhan(k, r)
			ok(q_duoc(k, x) and q_vi_dia() == dia0, "%s chưa ghi, %s: nhận giữa ngày, đĩa chưa đổi" % [k, b[0]])
			await q_bien(b[1]); ok(q_vi_dia() == dia0, "%s chưa ghi, %s: mở lại về đúng mốc sáng" % [k, b[0]])
			var z := await q_nhan(k, r); ok(q_duoc(k, z), "%s chưa ghi, %s: nhận lại đủ một lần %s" % [k, b[0], z])
		# sang ngày mới nhận bình thường (ngày 10 -> 11: A ở danger; ngày 15 -> 16: R ở danger)
		for b: Array in [["thường", []], ["sau code cũ", ["today"]], ["sau tắt/bật", ["ba"]]]:
			print("-- thuong %s ngày mới: %s" % [k, b[0]]); await q_bat_dau(10 if k == "A" else 15); var r0 := "danger" if k == "A" else "safe"
			var x := await q_nhan(k, r0); Progress.commit(); await q_bien(b[1]); var d0 := Tribe.day(); tw.morning(false); await shut()
			var z := await q_nhan(k, "danger"); ok(q_duoc(k, x) and Tribe.day() == d0 + 1 and q_duoc(k, z), "%s ngày mới, %s: ngày %d nhận bình thường %s" % [k, b[0], Tribe.day(), z])

# ---------------- quay lui thật bằng code cũ ----------------
func q_lui_ghi(out: String) -> void:
	DirAccess.make_dir_recursive_absolute(out)
	for q: Array in [["R", "safe"], ["A", "danger"]]:
		await q_bat_dau(10); var x := await q_nhan(q[0], q[1]); ok(q_duoc(q[0], x) and Progress.commit(), "lui %s: nhận thưởng và ghi" % q[0]); DirAccess.copy_absolute(SV, out + "/%s.json" % q[0])
func q_lui_lai(out: String) -> void:
	for q: Array in [["R", "safe"], ["A", "danger"]]:
		ok(FileAccess.file_exists(out + "/%s.json.cu" % q[0]), "lui %s: có bản do code cũ ghi" % q[0])
		bat(); _v = 0; q_don(); await sang_co_do(10); DirAccess.remove_absolute(SV + ".bak"); DirAccess.copy_absolute(out + "/%s.json.cu" % q[0], SV); await mo_lai(); await shut()
		ok(Progress.load_source == "main", "lui %s: code mới mở bản code cũ ghi" % q[0]); var z := await q_nhan(q[0], q[1]); ok(q_khong(q[0], z), "lui %s: không nhận lại %s" % [q[0], z])

# ================ 16 tổ hợp ================
func q_cong() -> void:
	for sd: int in [7, 10]:  # ngày 7: DR, ngày 10: RA
		tat(); _v = 0; q_don(); Progress.store = SaveStore.new(SV); await sang_co_do(sd); Tribe.d()["route"] = ""; Progress.commit(); var goc := FileAccess.get_file_as_string(SV)
		for i in 16:
			var c := [i & 1 > 0, i & 2 > 0, i & 4 > 0, i & 8 > 0]; var ten := "ngày %d trail/vein/alpha/chest %s" % [sd, c.map(func(x: bool) -> int: return int(x))]
			var econ: bool = c[1] and c[2] and c[3]; q_don(); q_ghi(SV, goc); cong_tac.callv(c); await mo_lai(); await shut()
			ok(Progress.load_source == "main" and Tribe.day() == sd and Tribe.econ() == econ, "%s: nạp, qua sáng, econ %s" % [ten, econ])
			var k := Tribe.today(); ok((not k.is_empty()) == econ and (not econ or Tribe.kind_of("safe") != Tribe.kind_of("danger") and Tribe.kind_of("danger") != ""), "%s: kế hoạch đúng luật %s" % [ten, k.get("kinds", {})])
			ok((Progress.trail_today() != "") == c[0], "%s: dấu chân chỉ theo công tắc trail (%s)" % [ten, Progress.trail_today()])
			Tribe.d()["hunter"] = "roc"; tw.leave(); await sec(0.4); ok(m.open != null and tw.at == "back", "%s: mở được thẻ chọn đường" % ten); await shut()
			for r: String in ["safe", "danger"]:
				await mo_lai(); await shut(); Tribe.d()["hunter"] = "roc"; var K := Tribe.kind_of(r); var pl := HuntPoi.plan(Tribe.route_def(r), Tribe.day(), r); await xuong_(r)
				var pk := poi_kind(); var dung: bool = pk == String(pl.get("kind", "")) and tw.at == "hunt" and tw._nodes.size() >= 6
				if econ: dung = dung and pk == {"D": "trail", "M": "vein", "A": "alpha", "R": "chest"}.get(K, "?") and tw._special.has("chest") == (K == "R")
				else: dung = dung and K == "" and pk in ["", "trail"]
				if not c[0]: dung = dung and pk != "trail"
				ok(dung, "%s lối %s: dựng bản đồ đúng (loại '%s', mục tiêu '%s', %d mỏ)" % [ten, r, K, pk, tw._nodes.size()])
				don_sach(); tw.board(); await ve(1.2)
			tw.morning(false); await shut(); var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SV))
			ok(Tribe.day() == sd + 1 and int(d.rua.day) == sd + 1, "%s: chốt ngày, đĩa sang ngày %d" % [ten, sd + 1])
			var truoc := JSON.stringify([Tribe.today().get("kinds"), Tribe.kind_of("safe"), Tribe.kind_of("danger"), Progress.trail_today()]); Progress.commit(); await mo_lai(); await shut()
			ok(Progress.load_source == "main" and Tribe.day() == sd + 1 and JSON.stringify([Tribe.today().get("kinds"), Tribe.kind_of("safe"), Tribe.kind_of("danger"), Progress.trail_today()]) == truoc, "%s: ghi, nạp lại giữ nguyên" % ten)
		tat()

# ================ dò thêm (ngoài yêu cầu) ================
func q_dot(h: Dictionary, ten: String) -> void:  # mong đợi: bản đáng ngờ không được đè .bak lành
	var tot := q_js(q_goc()); q_don(); q_ghi(SV, q_js(h)); q_ghi(SV + ".bak", tot); var mt := q_md5(SV + ".bak"); q_mo(); var src := Progress.load_source; Progress.store.save(Progress.s)
	ok(src == "backup" and q_md5(SV + ".bak") == mt, "PHATHIEN %s: nguồn %s, .bak %s" % [ten, src, "còn" if q_md5(SV + ".bak") == mt else "BỊ ĐÈ"])
func q_them() -> void:
	var h: Dictionary
	for k: String in MA: h = q_xau(); h.wallet[k] = -5; q_dot(h, "ví %s âm" % k)
	h = q_xau(); h.wallet.gold = 1e30; q_dot(h, "ví gold = 1e30 (đọc ra %d)" % int(SaveStore.validate(q_chep(h)).wallet.gold))
	for v: Variant in [-1, 2.5, 99]: h = q_xau(); h.rua.build.pen.lv = v; q_dot(h, "pen.lv = %s" % v)
	for v: Variant in ["x", -3]: h = q_xau(); h.rua.build.pen.paid = {"wood": v}; q_dot(h, "pen.paid.wood = %s" % v)
	for k: String in ["level", "claimed", "own", "weapons", "upgrades", "hero", "shop", "mount", "look", "tworn", "seen", "stats", "unlocks"]:
		h = q_xau(); h.erase(k); q_dot(h, "thiếu hẳn '%s'" % k)
	h = q_xau(); h.weapons = {}; q_dot(h, "weapons rỗng")
	h = q_xau(); h.claimed = null; q_dot(h, "claimed = null")
	for k: String in ["jobs", "flags"]: h = q_xau(); h.rua.erase(k); q_dot(h, "thiếu rua.%s" % k)
	h = q_xau(); for k: String in ["tame_v", "trail", "tamed", "today", "mount_pick"]: h.rua.erase(k)
	h.wallet.erase("wood"); q_dot(h, "v3 trước B4.3 mà ví thiếu wood")
	# hai bản hỏng kiểu khác nhau: không được đổi file nào; phục hồi thì cả hai phải còn
	var a := q_xau(); a.wallet.erase("gold"); var b := q_goc(); b.rua.erase("day"); q_don(); q_ghi(SV, q_js(a)); q_ghi(SV + ".bak", q_js(b)); var ma_ := q_md5(SV); var mb := q_md5(SV + ".bak"); q_mo()
	ok(Progress.store.locked and Progress.store.salvage() and q_cat(ma_) and q_cat(mb), "PHATHIEN hai bản hỏng khác kiểu: khoá, salvage cất đủ cả hai (locked %s, nguồn %s)" % [Progress.store.locked, Progress.load_source])
	# .tmp sót lại là bản duy nhất còn lành
	q_don(); q_ghi(SV + ".tmp", q_js(q_goc())); var mt := q_md5(SV + ".tmp"); q_mo(); var src := Progress.load_source; Progress.commit()
	ok(src != "new" or q_cat(mt), "PHATHIEN chỉ còn .tmp lành: coi là '%s', ghi lần đầu %s" % [src, "giữ .tmp" if q_cat(mt) else "đè mất .tmp"])
	q_don(); q_ghi(SV, q_js(q_xau())); q_ghi(SV + ".tmp", "rác"); q_ghi(SV + ".bak", q_js(q_goc())); q_mo(); ok(Progress.commit(), "PHATHIEN .tmp rác sót lại không chặn ghi")
	# thưởng 8 Vỏ Sò của việc ngày thường sau khi đã ghi rồi mở lại
	await q_bat_dau(10); await xuong_("safe"); var g: Dictionary = tw.def.goals[0]; q_toast.clear(); tw.count(g.type, g.target, int(g.n)); var l1 := q_toast.filter(func(t: String) -> bool: return t.begins_with("Xong: ")).size(); Progress.commit(); await mo_lai(); await shut()
	await xuong_("safe"); q_toast.clear(); tw.count(g.type, g.target, int(g.n)); var l2 := q_toast.filter(func(t: String) -> bool: return t.begins_with("Xong: ")).size()
	ok(l1 == 1 and l2 == 0, "PHATHIEN việc ngày phụ '%s' đã ghi rồi mở lại: nhận lại %d lần 8 Vỏ Sò" % [g.text, l2])
