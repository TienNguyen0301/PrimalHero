extends "res://tests/test_rua.gd"
## Test B1: công thức sát thương vũ khí gộp một nhóm cộng, Tượng Tim không nhân vào vũ khí, trần sát thương theo % máu, bản lưu cũ.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b1.json"; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	_cong_thuc(); await _phan_tram(); _luu_cu()
	print("B1: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func _lv(b: Dictionary) -> void:
	for id: String in b: Progress.s.rua.build[id] = {"lv": b[id], "paid": {}, "broken": false}

func _cong_thuc() -> void:
	Progress.s = SaveStore.fresh(); Progress.s.weapons = {"sling": 26}; Progress._fit(); Tribe.d()["hunter"] = ""
	var k := Progress.fam_k(26); var love := float(Progress.rule().love) if Progress.loved("sling") else 1.0
	ok(is_equal_approx(Progress.weapon_mult("sling"), k * love), "chưa có gì cộng thêm: hệ số = cấp")
	_lv({"bench": 5}); var bench := float(Data.buildings.items.bench.weapon[4])
	ok(is_equal_approx(Progress.weapon_mult("sling"), k * (1.0 + bench) * love), "chỉ bàn chế tạo: cấp × (1 + bàn)")
	Progress.s.upgrades = {"dmg": 3}; Progress.s.gear = {"hat": 26, "neck": 26}; var up := Progress.up("dmg"); var gear := Progress.gear_sum("dmg")
	ok(up > 0.0 and gear > 0.0 and is_equal_approx(Progress.weapon_mult("sling"), k * (1.0 + up + gear + bench) * love), "nâng cấp, đồ, bàn cùng một nhóm cộng")
	ok(Progress.weapon_mult("sling") < k * (1.0 + up + gear) * (1.0 + bench) * love - 0.01, "không còn nhân hai nhóm với nhau")
	_lv({"forge": 5}); var forge := float(Data.buildings.items.forge.weapon[4])
	ok(is_equal_approx(Tribe.weapon_bonus(), 1.0 + bench + forge + Tribe.help("bench")) and is_equal_approx(Progress.weapon_mult("sling"), k * (1.0 + up + gear + bench + forge + Tribe.help("bench")) * love), "lò rèn cộng vào đúng một lần")
	var wb := Tribe.weapon_bonus(); var wm := Progress.weapon_mult("sling")
	_lv({"tower": 5, "home": 5, "fence": 5}); var t0 := Tribe.tower_dps(); var h0 := Tribe.home_hp(); var f0 := Tribe.fence_hp(); var tent0 := Progress.tent_hp()
	_lv({"heart": 5}); var hk := Tribe.heart_k()
	ok(hk > 1.3 and is_equal_approx(Tribe.weapon_bonus(), wb) and is_equal_approx(Progress.weapon_mult("sling"), wm), "Tượng Tim không nhân vào bàn chế tạo, lò rèn")
	ok(is_equal_approx(Tribe.tower_dps(), t0 * hk) and Tribe.home_hp() == roundi(h0 * hk) and absi(Tribe.fence_hp() - roundi(f0 * hk)) <= 1 and absi(Progress.tent_hp() - roundi(tent0 * hk)) <= 1, "Tượng Tim vẫn nhân chòi, lều dân, rào, lều trưởng")
	Progress.s.weapons = {"sling": 80}; Progress.s.gear = {"hat": 80, "neck": 80, "body": 80, "boots": 80}; Progress.s.upgrades = {"dmg": int(Data.prog.upgrades.dmg.max)}
	Progress.s.rua.flags["bup"] = true; Tribe.assign("bup", "bench")
	var nhom := Progress.weapon_mult("sling") / Progress.fam_k(80) / (float(Progress.rule().love) if Progress.loved("sling") else 1.0)
	ok(nhom <= 5.1, "hết trần mọi thứ, nhóm cộng ×%.2f (không quá 5,1)" % nhom)
	Progress.s.weapons = {"sling": 1}; Progress.s.upgrades = {}; Progress.s.gear = {}; Progress.s.rua.build = {}
	ok(is_equal_approx(Progress.weapon_mult("sling"), 1.0 * (float(Progress.rule().love) if Progress.loved("sling") else 1.0)), "gỡ hết thì về 1: hệ số không tích lại qua lần gọi")

func _lost(e: Enemy, before: int) -> int: return before - e.health.hp

func _leo(hp: int = 4000) -> NightEnemy:  # quái đêm đứng yên, chỉ để gọi thẳng vòng chân gai
	tw._spawn_wave({"kind": "rock_lizard", "dir": "W", "i": 0}); var e := tw.enemies[-1] as NightEnemy; e.process_mode = Node.PROCESS_MODE_DISABLED; e.health.max_hp = hp; e.health.hp = hp; e.health.armor = 0.0; return e

func _phan_tram() -> void:
	await _calm([]); var cap := int(4000 * BeastPower.PCT_CAP)
	var e := _dummy(Vector3(3, 0, 2)); e.health.armor = 0.0; tw.power._part(e, 0.10); ok(_lost(e, 4000) == 400, "dưới trần thì giữ nguyên: 10%% = %d" % _lost(e, 4000))
	tw.power._part(e, 0.45); ok(absi(_lost(e, 4000) - cap) <= 1, "10%% rồi 45%% chỉ mất %d (trần %d)" % [_lost(e, 4000), cap])
	var h := e.health.hp; tw.power._part(e, 0.22, "freeze"); ok(e.health.hp == h and e.health.status.has("freeze"), "hết phần thì không mất thêm máu, hiệu ứng vẫn dính")
	tw.night_t += BeastPower.PCT_WIN - 0.1; tw.power._part(e, 0.10); ok(e.health.hp == h, "trong khung 10 giây vẫn chặn")
	tw.night_t += 0.2; e.health.status.clear(); tw.power._part(e, 0.10); ok(h - e.health.hp == 400, "qua 10 giây thì tính lại")
	e = _dummy(Vector3(3, 0, 2)); e.health.armor = 70.0; tw.power._part(e, 0.45); ok(absi(_lost(e, 4000) - cap) <= 1, "quái có giáp cũng đúng 35%% (%d)" % _lost(e, 4000))
	await _calm(["feet_spike"]); var part := float(Data.tgear.items.feet_spike.part) * Progress.tg_k("feet_spike")
	e = _leo(); tw.arms.climbed(e as NightEnemy); ok(absi(_lost(e, 4000) - mini(cap, roundi(4000 * part))) <= 1, "vòng chân gai một mình: mất %d" % _lost(e, 4000))
	tw.power._part(e, 0.45); ok(_lost(e, 4000) <= cap + 1, "chân gai cộng nét cự thú không quá 35%% (%d)" % _lost(e, 4000))
	e = _leo(); tw.power._part(e, 0.45); h = e.health.hp; tw.arms.climbed(e as NightEnemy); ok(e.health.hp == h, "nét cự thú trước, chân gai sau cũng không quá trần")
	e = _dummy(Vector3(3, 0, 2)); e.health.hit(500.0, 1.0, 1.0, false); h = e.health.hp; tw.power._part(e, 0.45); ok(absi(h - e.health.hp - cap) <= 1, "sát thương thường không ăn vào phần trần %")

func _luu_cu() -> void:  # bản lưu dựng bằng công thức cũ phải nạp nguyên vẹn
	var dir := "res://tests/luu_mau"; var files := Array(DirAccess.get_files_at(dir)).filter(func(f: String) -> bool: return f.ends_with(".json"))
	ok(files.size() >= 10, "đủ bản lưu mẫu (%d)" % files.size())
	for f: String in files:
		var raw: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + f)); var v := SaveStore.validate(raw.duplicate(true)); var same := not v.is_empty()
		if same:
			for k: String in ["weapons", "gear", "tgear", "upgrades", "skills"]:
				for q: String in raw[k]: same = same and int(v[k].get(q, -1)) == int(raw[k][q])
			for b: String in raw.rua.build: same = same and int(v.rua.build[b].lv) == int(raw.rua.build[b].lv)
			same = same and int(v.level) == int(raw.level)
		if same: Progress.s = v; Progress._auto_equip(); var m1 := Progress.weapon_mult(Progress.main_weapon()); same = is_finite(m1) and m1 >= 1.0 and Progress.max_hp() > 0
		ok(same, "bản lưu cũ %s: giữ đủ món, cấp, công trình" % f)
