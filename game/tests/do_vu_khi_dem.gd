extends "res://tests/do_dem.gd"
## Đêm đo vũ khí (B3.1): đúng một đêm của do_dem, hero chỉ mang một loại vũ khí ở ô chính.
## Thêm vào tham số của do_dem: vk=<loại> [tong=<tổng cấp của món đó>] [lang=0 để tắt chòi, đài, tháp, đồ cự thú tự đánh]
## Loại chưa tới mốc mở ở ngày đó thì in {"khoa": true} rồi thoát.
var _lv := 1
var khoa := false
var ha := 0
var them := 0

func _build(day: int, kind: String) -> Dictionary:
	var o := super(day, kind); Progress.s = o
	var w: String = a.vk
	if not Progress.weapon_open(w) and w != "sling": khoa = true
	var q: Dictionary = Data.weapons.fam_rule.unlock.get(w, {})
	if not khoa and q.has("sure") and Tribe.lv("bench") == 0 and day < int(q.sure): khoa = true
	_lv = clampi(int(a.get("tong", str(o.weapons.get(w, 1)))), 1, Progress.tier_open() * 10)
	o.weapons = {w: _lv}; o.load = {"stone": w, "b1": "", "b2": ""}; o.equipped = [w]; o.pick = {}
	if a.get("lang", "1") == "0":
		for b: String in ["tower", "spire", "bronze"]:
			if o.rua.build.has(b): o.rua.build[b].lv = 0
		for s: String in o.tworn: o.tworn[s] = ""
	return o

func _ready() -> void:
	super()
	if khoa:
		over = true; print("DEM " + JSON.stringify({"khoa": true, "ngay": int(a.ngay), "vk": a.vk})); get_tree().quit()
	elif tw: tw.enemy_died.connect(func(_k: String) -> void: ha += 1)

func _static() -> Dictionary:  # sáng ra game tự trao các loại đã tới mốc: bỏ lại đúng một loại trước khi đánh
	var w: String = a.vk
	_chi_mot()
	var out := super()
	out.merge({"vk": w, "tong_cap": _lv, "bac": Progress.tier(w), "moi_phat_hero": roundi(float(Data.weapon(w).base_damage) * Progress.weapon_mult(w)),
		"ct_hero_dps": roundi(Progress.hero_dps()), "ct_skill_dps": roundi(Progress.skill_dps()), "luc_chien": Progress.power(), "lang": int(a.get("lang", "1")), "hero": Tribe.hunter()}, true)
	return out

func _physics_process(dt: float) -> void:  # đang đêm mà nhặt thêm loại khác (rơi đồ) thì bỏ ra ngay, ghi lại số lần
	if not over and night0 > 0.0 and tw and tw.cyc.phase == DayCycle.P.NIGHT and Progress.s.weapons.size() > 1: _chi_mot(); them += 1
	super(dt)

func _chi_mot() -> void:
	var w: String = a.vk
	Progress.s.weapons = {w: _lv}; Progress.s.load = {"stone": w, "b1": "", "b2": ""}; Progress.s.equipped = [w] if a.get("cach", "choi") != "vang" else []; Progress.s.pick = {}

func _finish(win: bool) -> void:
	stat["ha"] = ha; stat["bi_them"] = them
	super(win)
