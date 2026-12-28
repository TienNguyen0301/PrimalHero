class_name SaveStore
extends RefCounted
## Lưu JSON vào user://: ghi file tạm → đổi tên, giữ một bản backup, kiểm tra và nâng version khi đọc.
const AVATARS := ["roc", "turtle", "chief", "pet", "gam", "veo", "bup", "meo", "skin_forest", "skin_fire", "skin_ice", "skin_gold", "skin_night", "skin_sakura", "skin_jade", "boss", "thach", "gum", "hoagam"]  # so theo tên, không hỏi file: lúc đọc bản lưu trên web, gói chứa ảnh chưa về
const VERSION := 3  # 3: thêm phần làng trên lưng rùa
var path: String

func _init(p: String = "user://save.json") -> void:
	path = p

static func fresh() -> Dictionary:
	var w := "sling" if Data.rua else "pebble"
	return {"schema_version": VERSION, "hero": "roc", "level": 1, "xp": 0, "hp": -1, "wallet": {"gold": 0, "stone": 0, "wood": 0, "bone": 0, "gem": 0, "core": 0},
		"weapons": {w: 1}, "equipped": [w], "upgrades": {}, "gear": {}, "bench": 0, "quests": {"index": 0, "count": 0}, "claimed": {},
		"unlocks": {"village": false, "pet": false}, "checkpoint": "forest", "tutorial": 0,
		"rua": {"day": 1, "build": {}, "jobs": {}, "flags": {}, "route": "", "lost": 0, "late": 0, "nights": 0},
		"load": {"stone": w, "b1": "", "b2": ""}, "skills": {} if Data.rua else {"slam": 1}, "skill": "slam", "sp": 0, "skin": "base", "seen": {}, "news": 0,
		"pick": {}, "own": {}, "look": {"shell": "", "saddle": "", "tent": ""}, "mount": "", "mounts": {}, "tgear": {}, "tworn": {"shell": "", "head": "", "feet": "", "back": ""}, "shop": {"day": 0, "got": [], "gift": 0, "gifts": 0}, "buys": [],
		"settings": {"music": 0.7, "sfx": 0.9, "vibrate": true, "quality": 1, "lang": "vi"}, "stats": {"kills": 0, "deaths": 0, "time": 0.0}, "profile": {"name": "Tù trưởng", "avatar": ""}}

static func auto_equipped(owned: Dictionary) -> Array:  # mọi vũ khí đang có, theo thứ tự trong dữ liệu
	return Data.weapons.items.keys().filter(func(id: String) -> bool: return owned.has(id))

func save(d: Dictionary) -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(d, "\t")); f.flush()
	var ok := f.get_error() == OK
	f.close()
	if not ok:
		return false
	if FileAccess.file_exists(path) and not _parse(path).is_empty():
		DirAccess.copy_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(tmp, path) == OK

## {data, source: new|main|backup|reset}
func load_save() -> Dictionary:
	if not FileAccess.file_exists(path) and not FileAccess.file_exists(path + ".bak"):
		return {"data": fresh(), "source": "new"}
	var d := _parse(path)
	if not d.is_empty():
		return {"data": d, "source": "main"}
	d = _parse(path + ".bak")
	if not d.is_empty():
		return {"data": d, "source": "backup"}
	return {"data": fresh(), "source": "reset"}

func _parse(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var js := JSON.new()
	if js.parse(FileAccess.get_file_as_string(p)) != OK or not js.data is Dictionary:
		return {}
	return validate(js.data)

## Bản lưu trước 28/12/2026 còn 16 món rời: gộp về 6 loại, lấy món mạnh nhất của mỗi loại, chọn cấp thấp nhất mà không yếu đi; điểm kỹ năng đã tiêu thì trả lại.
const OLD := {"pebble": "sling", "oil_flask": "sling", "mix_bolas": "sling", "stone_ice": "bow", "stone_thunder": "bow", "mix_bow": "bow", "stone_boulder": "xbow", "stone_lava": "xbow", "mix_xbow": "xbow",
	"fire_bomb": "spear", "mix_steam": "spear", "bomb_poison": "blow", "bomb_cluster": "rang", "mix_rang": "rang", "bomb_ice": "rang", "mix_axe": "rang"}
static func _to_fam(o: Dictionary) -> void:
	if not o.weapons.keys().any(func(k: String) -> bool: return OLD.has(k)): return
	var n := {}
	for k: String in o.weapons:
		if not OLD.has(k): n[k] = maxi(int(o.weapons[k]), int(n.get(k, 1))); continue
		var f: String = OLD[k]; var w: Dictionary = Data.weapons.items.get(k, Data.weapons.rua.get(k, {})); var b: Dictionary = Data.weapons.fam[f]; var lv := 1
		var want := float(w.base_damage) / float(w.cooldown) * (1.0 + 0.35 * float(w.radius)) * (1.0 + float(Data.weapons.per_level) * (int(o.weapons[k]) - 1)); var base := float(b.base_damage) / float(b.cooldown) * (1.0 + 0.35 * float(b.radius))
		while lv < 80 and base * Progress.fam_k(lv) < want: lv += 1
		n[f] = maxi(lv, int(n.get(f, 1)))
	o.weapons = n; var back := -1
	for k: String in o.skills: back += int(o.skills[k])
	o.sp = int(o.sp) + maxi(0, back); o.skills = {}
	for k: String in o.load: o.load[k] = OLD.get(o.load[k], o.load[k])
	for k: String in o.pick.keys():
		if k.begins_with("no:"): o.pick.erase(k)
		elif k in ["stone", "b1", "b2"] and o.pick[k] != "": o.pick[k] = OLD.get(o.pick[k], o.pick[k])

## Bản lưu trước khi có 8 bậc trang bị còn 12 món rời: gộp về 4 ô, chọn cấp thấp nhất mà không chỉ số nào yếu đi.
static func _to_slot(o: Dictionary) -> void:
	var need := {}
	for k: String in o.gear.keys():
		if not Data.gear.old.has(k): continue
		var w: Dictionary = Data.gear.old[k]; var m := 1.0 + float(Data.gear.old_per) * (clampi(int(o.gear[k]), 1, int(Data.gear.max)) - 1); o.gear.erase(k); var n: Dictionary = need.get_or_add(w.slot, {})
		for q: String in Data.gear.rua[w.slot].stats: n[q] = maxf(float(n.get(q, 0.0)), float(w.get(q, 0.0)) * m)
	for id: String in need:
		var lv := 1
		while lv < 80 and need[id].keys().any(func(q: String) -> bool: return Progress.gear_val(id, q, lv) < need[id][q] - 0.0001): lv += 1
		o.gear[id] = maxi(lv, int(o.gear.get(id, 1)))
	for id: String in Data.gear.slots:
		if o.pick.get(id, "") != "": o.pick.erase(id)  # chọn tay một món cũ thì coi như đang mặc

static func validate(d: Dictionary) -> Dictionary:
	var v := int(d.get("schema_version", 0))
	if v < 1 or v > VERSION:
		return {}
	if v == 1:  # bản 1 chưa có bench và thống kê
		d["bench"] = 0; d["stats"] = fresh().stats; d["schema_version"] = 2
	d["schema_version"] = VERSION  # bản 2 chưa có phần "rua": lấy mặc định
	var o := fresh()
	for k: String in o:
		if d.has(k) and typeof(d[k]) == typeof(o[k]) or (d.has(k) and o[k] is int and d[k] is float):
			if k in ["weapons", "skills"]: o[k] = (d[k] as Dictionary).duplicate()  # chỉ lấy đúng những gì đang có
			elif o[k] is Dictionary:
				for q: String in d[k]:
					o[k][q] = d[k][q]
			else:
				o[k] = d[k]
	o.schema_version = VERSION
	for k: String in ["level", "xp", "hp", "bench", "tutorial", "sp", "news"]:
		o[k] = int(o[k])
	o.settings.quality = clampi(int(o.settings.quality), 1, 2)  # chỉ còn Vừa và Cao
	o.profile.name = str(o.profile.name).strip_edges().left(14); o.profile.avatar = str(o.profile.avatar)
	if o.profile.name == "": o.profile.name = "Tù trưởng"
	if not o.profile.avatar in AVATARS: o.profile.avatar = ""
	o.level = maxi(1, o.level); o.xp = maxi(0, o.xp)
	for k: String in o.wallet.keys():
		if not k in ["gold", "stone", "wood", "bone", "gem", "core"]:
			o.wallet.erase(k)
		else:
			o.wallet[k] = maxi(0, int(o.wallet[k]))
	if Data.rua: _to_fam(o); _to_slot(o)
	for k: String in o.weapons.keys():
		if not Data.has_weapon(k) or Data.is_fam(k) != Data.rua:
			o.weapons.erase(k)
		else:
			o.weapons[k] = clampi(int(o.weapons[k]), 1, 8 * int(Data.weapons.fam_rule.step) if Data.rua else int(Data.weapons.max_level))
	if not o.weapons.has("sling" if Data.rua else "pebble"):
		o.weapons["sling" if Data.rua else "pebble"] = 1
	for k: String in o.upgrades.keys():
		if not Data.prog.upgrades.has(k):
			o.upgrades.erase(k)
		else:
			o.upgrades[k] = clampi(int(o.upgrades[k]), 0, int(Data.prog.upgrades[k].max))
	for k: String in o.gear.keys():
		if not (Data.gear.rua if Data.rua else Data.gear.items).has(k):
			o.gear.erase(k)
		else:
			o.gear[k] = clampi(int(o.gear[k]), 1, 8 * int(Data.weapons.fam_rule.step) if Data.rua else int(Data.gear.max))
	if o.skills.has("tornado"):  # Lốc xoáy đổi thành Đá lăn, giữ nguyên cấp đã nâng
		o.skills["roll"] = maxi(int(o.skills.get("roll", 0)), int(o.skills["tornado"])); o.skills.erase("tornado")
	if o.skill == "tornado": o.skill = "roll"
	for k: String in o.skills.keys():
		if not Data.skills.items.has(k):
			o.skills.erase(k)
		else:
			o.skills[k] = clampi(int(o.skills[k]), 1, int(Data.skills.max))
	if not Data.rua and not o.skills.has(o.skill):
		o.skill = "slam"; o.skills["slam"] = int(o.skills.get("slam", 1))
	if not Data.skins.items.has(o.skin):
		o.skin = "base"
	o.sp = maxi(0, o.sp)
	for k: String in o.mounts.keys():
		if not Data.mounts.items.has(k): o.mounts.erase(k)
		else: o.mounts[k] = clampi(int(o.mounts[k]), 1, int(Data.mounts.max))
	for k: String in o.tgear.keys():
		if not Data.tgear.items.has(k): o.tgear.erase(k)
		else: o.tgear[k] = clampi(int(o.tgear[k]), 1, int(Data.tgear.max))
	for k: String in o.tworn.keys():
		if not o.tgear.has(o.tworn[k]): o.tworn[k] = ""
	for k: String in o.look.keys():
		if not o.own.has(o.look[k]): o.look[k] = ""
	if o.shop.day is float: o.shop.day = int(o.shop.day)
	o.shop.got = o.shop.got.map(func(q: Variant) -> int: return int(q))
	o.equipped = auto_equipped(o.weapons)
	if not Data.HEROES.has(o.hero):
		o.hero = "roc"
	o.quests.index = clampi(int(o.quests.get("index", 0)), 0, Data.quests.chain.size()); o.quests.count = maxi(0, int(o.quests.get("count", 0)))
	if o.checkpoint != "village" or not o.unlocks.village:
		o.checkpoint = "forest"
	return o
