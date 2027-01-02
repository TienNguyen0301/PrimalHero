class_name SaveStore
extends RefCounted
## Lưu JSON vào user://: ghi file tạm → đổi tên, giữ một bản backup, kiểm tra và nâng version khi đọc.
## File có mà không đọc được, hay do bản game mới hơn ghi, thì không bao giờ bị đè: chép riêng trước lần ghi đầu, hoặc khoá ghi hẳn.
## <path>.tmp còn lại (tắt máy giữa lúc ghi): main hay .bak còn lành thì bỏ qua nó; cả hai không còn lành thì nó là bản mới nhất, cất bản gốc rồi đưa sang main mới được ghi tiếp.
const AVATARS := ["roc", "turtle", "chief", "pet", "gam", "veo", "bup", "meo", "skin_forest", "skin_fire", "skin_ice", "skin_gold", "skin_night", "skin_sakura", "skin_jade", "boss", "thach", "gum", "hoagam"]  # so theo tên, không hỏi file: lúc đọc bản lưu trên web, gói chứa ảnh chưa về
const VERSION := 3  # 3: thêm phần làng trên lưng rùa
const TAME := 2  # rua.tame_v: 1 = đàn chỉ ghi buổi sáng, 2 = mọi mốc ghi đều có đủ đàn (B4.3.2.3)
const NEWER := "Bản lưu này do phiên bản game mới hơn ghi. Hãy cập nhật game rồi mở lại. Tiến trình của bạn vẫn còn nguyên."
const TORN := "Bản lưu trên máy này hỏng một phần và không còn bản sao lưu tốt. Game chưa ghi gì, các file vẫn còn nguyên."
var path: String
var locked: bool = false  # bản lưu trên đĩa mới hơn bản game, hoặc hỏng một phần mà không còn bản nào lành: không ghi gì nữa
var _torn: bool = false   # khoá vì hỏng một phần; chỉ salvage() mở được
var _free: bool = false   # người chơi đã chọn phục hồi và mọi bản gốc đã cất xong
var _seen: bool = false   # đã xem file trên đĩa chưa
var _hold: Array = []     # [từ, sang]: những bản phải chép xong rồi mới được ghi lần đầu

func _init(p: String = "user://save.json") -> void:
	path = p

static func fresh() -> Dictionary:
	var w := "sling" if Data.rua else "pebble"
	return {"schema_version": VERSION, "hero": "roc", "level": 1, "xp": 0, "hp": -1, "wallet": {"gold": 0, "stone": 0, "wood": 0, "bone": 0, "gem": 0, "core": 0},
		"weapons": {w: 1}, "equipped": [w], "upgrades": {}, "gear": {}, "bench": 0, "quests": {"index": 0, "count": 0}, "claimed": {},
		"unlocks": {"village": false, "pet": false}, "checkpoint": "forest", "tutorial": 0,
		"rua": {"day": 1, "build": {}, "jobs": {}, "flags": {}, "route": "", "lost": 0, "late": 0, "nights": 0,
			"tame_v": TAME, "trail": "", "tamed": [], "today": {}, "mount_pick": false},
		"load": {"stone": w, "b1": "", "b2": ""}, "skills": {} if Data.rua else {"slam": 1}, "skill": "slam", "sp": 0, "skin": "base", "seen": {}, "news": 0,
		"pick": {}, "own": {}, "look": {"shell": "", "saddle": "", "tent": ""}, "mount": "", "mounts": {}, "tgear": {}, "tworn": {"shell": "", "head": "", "feet": "", "back": ""}, "shop": {"day": 0, "got": [], "gift": 0, "gifts": 0}, "buys": [],
		"settings": {"music": 0.7, "sfx": 0.9, "vibrate": true, "quality": 1, "lang": "vi"}, "stats": {"kills": 0, "deaths": 0, "time": 0.0}, "profile": {"name": "Tù trưởng", "avatar": ""}}

static func auto_equipped(owned: Dictionary) -> Array:  # mọi vũ khí đang có, theo thứ tự trong dữ liệu
	return Data.weapons.items.keys().filter(func(id: String) -> bool: return owned.has(id))

func save(d: Dictionary) -> bool:
	if not _seen: _look()
	if locked or not _keep(): return false
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	var t := JSON.stringify(d, "\t"); f.store_string(t); f.flush()
	var ok := f.get_error() == OK
	f.close()
	if not ok or FileAccess.get_file_as_string(tmp) != t:  # đọc lại đủ từng chữ rồi mới đụng tới bản đang có
		DirAccess.remove_absolute(tmp); return false
	if _state(path) == "ok": _copy(path, path + ".bak")  # bản hỏng một phần không bao giờ thay bản sao lưu
	return DirAccess.rename_absolute(tmp, path) == OK

static func _copy(from: String, to: String) -> bool:  # chép qua file tạm: tắt máy giữa chừng thì không để lại bản cụt mang tên thật
	var part := to + ".part"
	if DirAccess.copy_absolute(from, part) == OK and FileAccess.get_md5(part) == FileAccess.get_md5(from) and DirAccess.rename_absolute(part, to) == OK: return true
	DirAccess.remove_absolute(part); return false
func _aside(p: String) -> bool:  # cất riêng sang <tên>.bad-<giờ>; đã có bản y hệt thì thôi
	var dir := p.get_base_dir() + ("" if p.get_base_dir().ends_with("/") else "/"); var md := FileAccess.get_md5(p)
	for f in DirAccess.get_files_at(dir):
		if f.begins_with(p.get_file() + ".bad-") and FileAccess.get_md5(dir + f) == md: return true
	var at := "%s.bad-%s" % [p, Time.get_datetime_string_from_system().replace(":", "").replace("T", "-")]; var to := at; var i := 1
	while FileAccess.file_exists(to): i += 1; to = "%s-%d" % [at, i]
	return _copy(p, to)
func put_back(from: String) -> void:  # trả bản lưu thật về chỗ cũ; bản đang có thì cất riêng, bản mới hơn thì không đụng tới
	if not FileAccess.file_exists(from): return
	_look()
	if locked and not _torn or _state(from) != "ok" or not _keep() or FileAccess.file_exists(path) and not _aside(path): return
	if _copy(from, path): DirAccess.remove_absolute(from)
	_seen = false

## {data, source: new|main|backup|partial|reset|newer}. newer: không được vào chơi, xem locked. partial: không còn bản nào lành, data là phần đọc được của bản hỏng một phần; còn locked thì cũng không được vào chơi
func load_save() -> Dictionary:
	_look()
	if locked and not _torn: return {"data": fresh(), "source": "newer"}
	var q := _best(_state(path), _state(path + ".bak"), _state(path + ".tmp"))
	if not q.is_empty(): return {"data": _parse(q[0]), "source": q[1]}
	return {"data": fresh(), "source": "reset" if FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak") else "new"}  # chỉ có .tmp cụt: chưa mốc nào được chốt, coi như máy mới (bản cụt vẫn được cất riêng)

func _best(m: String, b: String, t: String) -> Array:  # [file sẽ đọc, nguồn], trống là không file nào đọc được. .tmp đứng sau bản đã chốt cùng loại
	for q: Array in [[path, m, "ok", "main"], [path + ".bak", b, "ok", "backup"], [path + ".tmp", t, "ok", "backup"], [path, m, "hurt", "partial"], [path + ".bak", b, "hurt", "partial"], [path + ".tmp", t, "hurt", "partial"]]:
		if q[1] == q[2]: return [q[0], q[3]]
	return []

func _state(p: String) -> String:  # none | ok | bad | newer | hurt: đọc được nhưng một phần tiến trình đã mất, xem _whole
	if not FileAccess.file_exists(p): return "none"
	var js := JSON.new()
	if js.parse(FileAccess.get_file_as_string(p)) == OK and js.data is Dictionary:
		var v: Variant = js.data.get("schema_version")
		if (v is float or v is int) and int(v) > VERSION: return "newer"
	if _parse(p).is_empty(): return "bad"
	return "ok" if _whole(js.data) else "hurt"
func kept() -> bool: return _hold.is_empty()  # mọi bản phải cất riêng đã cất xong
func salvage() -> bool:  # người chơi chọn phục hồi từ phần còn đọc được: cất đủ mọi bản gốc rồi mới mở khoá. Chưa ghi gì, gọi load_save lại sau đó
	if not _torn or not _keep(): return false
	_free = true; locked = false; _torn = false; return true
const VI := ["gold", "stone", "wood", "bone", "gem", "core"]  # sáu loại trong ví; Ngọc và Lõi thêm sau bốn loại đầu
const MOST := 1e12  # trần số trong ví và phần đã góp: cả game kiếm không tới chục triệu, còn từ cỡ 1e19 thì int() tràn và đọc ra 0
const MUST := ["level", "xp", "sp", "claimed", "own", "upgrades", "skills", "shop", "unlocks", "quests", "buys", "pick", "load", "look", "tworn", "mount"]  # tiến trình không suy lại được, B4.3 trở đi bản nào cũng ghi
const LATE := {"ch2": 1.0, "ch3": 1.0, "ch4": 1.0, "ch5": 1.0, "forged": 0.0}  # ngày vào vùng 2-5, số lần đã rèn -> số nhỏ nhất
const NUMS := ["wallet", "weapons", "gear", "mounts", "tgear", "upgrades", "skills"]  # mã món -> số
static func _whole(d: Dictionary) -> bool:  # đủ và đúng kiểu những phần mất rồi là không suy lại được: ví, vũ khí, đồ, đàn thú, làng, cờ trùm, nhà
	var v3 := int(d.get("schema_version", 0)) >= 3  # bản 3 nào cũng ghi đủ các khoá này. Bản 1, 2 chưa có phần làng thì vẫn lành
	for k: String in ["wallet", "weapons", "gear", "rua"]: if not d.get(k, null if v3 else {}) is Dictionary: return false
	for k: String in ["flags", "build"]: if not d.get("rua", {}).get(k, null if v3 else {}) is Dictionary: return false
	for k: String in NUMS: if d.get(k) is Dictionary and not (d[k] as Dictionary).values().all(func(q: Variant) -> bool: return q is float or q is int): return false
	var x: Variant = null if ["tame_v", "trail", "tamed", "today", "mount_pick"].any(func(k: String) -> bool: return d.get("rua", {}).has(k)) else {}  # có khoá nào của B4.3 là do bản B4.3 trở đi ghi, mà bản nào cũng ghi đủ ba khoá dưới. Không có khoá nào: bản cũ hơn, thiếu là thường
	if v3 and not _so(d.rua.get("day"), 1.0): return false  # mất số ngày là cả làng về ngày 1
	for i: int in VI.size():  # mất loại nào trong ví là loại đó về 0. Bản trước B4.3 ghi ít nhất bốn loại đầu (bản public 26/12 chưa có Lõi, trước nữa chưa có Ngọc), từ B4.3 ghi đủ sáu; loại nào đã ghi thì phải đúng số
		if (v3 and (i < 4 or x == null) or d.get("wallet", {}).has(VI[i])) and not _num(d.get("wallet", {}).get(VI[i])): return false
	if x == null:
		var f := fresh()
		for k: String in MUST:
			if not (_so(d.get(k), 1.0 if k == "level" else 0.0) if f[k] is int else typeof(d.get(k)) == typeof(f[k])): return false
		if d.weapons.is_empty() or not (d.rua.get("jobs") is Dictionary and _so(d.rua.get("nights"), 0.0)): return false  # lúc nào cũng có ít nhất một món
	for k: String in LATE:  # chỉ có khi đã tới, có mà sai là mất. Ngày vào vùng luôn ghi cùng lúc với cờ vùng (Tribe.enter_land): còn cờ mà mất ngày thì sáng sau vào lại vùng từ đầu, nhận lại quà
		if d.get("rua", {}).has(k) and not _so(d.rua[k], LATE[k]) or x == null and d.rua.flags.has(k) and not d.rua.has(k): return false
	if not (d.get("rua", {}).get("build", {}) as Dictionary).values().all(_built): return false  # công trình chưa xây thì không có khoá; đã có khoá thì phải đủ ba phần
	return d.get("mounts", x) is Dictionary and d.get("tgear", x) is Dictionary and (x is Dictionary or _tamed_ok(d.rua.get("tamed"), d.mounts))
static func _so(x: Variant, least: float) -> bool: return (x is float or x is int) and float(x) >= least
static func _num(x: Variant) -> bool: return _so(x, 0.0) and float(x) <= MOST
static func _lv_ok(x: Variant) -> bool: return _so(x, 0.0) and float(x) <= (Data.buildings.mult as Array).size() and float(x) == floorf(float(x))  # quá trần là tra bảng cấp bị tràn
static func _built(b: Variant) -> bool: return b is Dictionary and _lv_ok(b.get("lv")) and b.get("broken") is bool and b.get("paid") is Dictionary and (b.paid as Dictionary).values().all(_num)
static func _fix_build(build: Dictionary) -> void:  # sau khi phục hồi từ bản hỏng một phần: giữ phần còn đọc được, phần hỏng về mặc định; không đọc được gì thì coi như chưa xây. Bản lành đi qua đây không đổi gì
	for id: String in build.keys():
		var b: Variant = build[id]
		if not b is Dictionary: build.erase(id); continue
		if not _lv_ok(b.get("lv")): b["lv"] = clampi(int(b.lv), 0, (Data.buildings.mult as Array).size()) if _num(b.get("lv")) or _so(b.get("lv"), -MOST) else 0
		if not b.get("broken") is bool: b["broken"] = false
		if not b.get("paid") is Dictionary: b["paid"] = {}
		for k: String in b.paid.keys():
			if not _num(b.paid[k]): b.paid.erase(k)
static func _tamed_ok(l: Variant, herd: Dictionary) -> bool:  # chỉ thú dấu chân đang có trong đàn, không trùng: thưởng mốc 4, 8, 12 con đếm theo danh sách này
	if not l is Array: return false
	for i: int in l.size():
		if not l[i] is String or not herd.has(l[i]) or not Data.mounts.items.get(l[i], {}).has("trail") or l.find(l[i]) != i: return false
	return true
func _look() -> void:  # xem ba file trên đĩa một lần, ghi sẵn những bản phải cất; tới lúc ghi mới chép
	_seen = true; _hold = []; var bak := path + ".bak"; var tmp := path + ".tmp"; var m := _state(path); var b := _state(bak); var t := _state(tmp)
	locked = m == "newer" or m != "ok" and (b == "newer" or b != "ok" and t == "newer"); _torn = false  # .tmp của bản game mới hơn chỉ khoá khi không còn bản đã chốt nào lành
	if locked: return
	_torn = not _free and m != "ok" and b != "ok" and t != "ok" and "hurt" in [m, b, t]; locked = _torn  # vẫn kê những bản phải cất: salvage dùng
	for q: Array in [[path, m], [bak, b]]:
		if q[1] in ["bad", "newer", "hurt"]: _hold.append([q[0], ""])
	if t == "newer" or m != "ok" and t != "none": _hold.append([tmp, ""])  # lần ghi sau sẽ đè .tmp: main chưa lành thì nó có thể là bản mới nhất, cất trước
	var best := _best(m, b, t); if best.is_empty(): return
	var src: String = best[0]; var pre := path.get_basename() + ".pre_b43.json"
	var tv := _tame_at(src)
	if tv < 0 and not FileAccess.file_exists(pre): _hold.append([src, pre])
	elif tv < TAME: _hold_tame(src, pre)
	if src == tmp: _hold.append([tmp, path])  # sau khi đã cất đủ: đưa sang main trước khi mở .tmp để ghi, kẻo lần ghi hỏng xoá mất bản lành duy nhất
func _hold_tame(src: String, pre: String) -> void:  # sắp chuyển đàn thú: cất bản gốc sang <tên>.pre_tame2.json, không đè bản đã cất; đã có bản y hệt thì thôi
	var md := FileAccess.get_md5(src); var base := path.get_basename() + ".pre_tame2"; var to := base + ".json"; var i := 1
	if FileAccess.file_exists(pre) and FileAccess.get_md5(pre) == md: return
	while FileAccess.file_exists(to):
		if FileAccess.get_md5(to) == md: return
		i += 1; to = "%s-%d.json" % [base, i]
	_hold.append([src, to])
func _tame_at(p: String) -> int:  # -1: bản trước B4.3, chưa có khoá này
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p)); return _tame(d.rua) if d is Dictionary and d.get("rua") is Dictionary and d.rua.has("tame_v") else -1
static func _tame(r: Dictionary) -> int:  # thiếu hoặc sai kiểu thì coi như chưa chuyển
	var x: Variant = r.get("tame_v"); return maxi(0, int(x)) if x is float or x is int else 0
func _keep() -> bool:  # chưa chép xong thì chưa cho ghi: thà không lưu còn hơn mất bản gốc
	while not _hold.is_empty():
		var q: Array = _hold[0]; var to: String = q[1]
		if not (_aside(q[0]) if to == "" else _copy(q[0], to)): return false
		_hold.pop_front()
	return true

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

## Bản lưu có rua.tame_v dưới TAME: thú mở theo cấp chuồng và trùm đã hạ, mà mốc ghi giữa ngày chưa chép vào đàn, nên ghi hẳn các con đó. Con vào theo đường này không tính là bắt bằng dấu chân, không có thưởng. Bảng cấp chuồng lúc ấy đóng băng ở đây, không đọc mounts.json.
const OLD_PEN := {"boar": [1, ""], "goat": [2, ""], "leafbird": [2, ""], "lizard": [3, ""], "hyena": [3, "won"], "skullbird": [4, "won"], "icebear": [0, "meo"], "axolotl": [3, "meo"], "rhino": [0, "won2"], "antelope": [3, "won2"], "zebra": [4, "won2"],
	"emberfox": [0, "veo"], "phoenix": [4, "veo"], "lavabuffalo": [0, "won3"], "ankylo": [4, "won3"], "nghe": [0, "gam"], "jaguar": [4, "gam"], "peacock": [5, "gam"], "mammoth": [0, "won4"], "deer": [4, "won4"], "tricera": [5, "won4"]}
static func _to_herd(o: Dictionary) -> bool:  # true: đã chuyển trọn. Tính xong hết mới ghi vào đàn, nên dừng giữa chừng thì đàn chưa đổi gì
	var pen: Variant = o.rua.build.get("pen", {}); var lv := int(pen.lv) if pen is Dictionary and (pen.get("lv") is float or pen.get("lv") is int) else 0
	var had: Array = o.rua.herd_new.filter(func(x: Variant) -> bool: return x is String) if o.rua.get("herd_new") is Array else []; var them: Array = []
	for id: String in OLD_PEN:
		if lv >= int(OLD_PEN[id][0]) and (OLD_PEN[id][1] == "" or o.rua.flags.has(OLD_PEN[id][1])) and not o.mounts.has(id): them.append(id)
	for id: String in them: o.mounts[id] = 1
	o.rua.erase("herd_new")
	if not (had + them).is_empty(): o.rua["herd_new"] = had + them  # sáng đó Progress.new_mounts báo rồi xoá
	return true
static func _rua_keys(r: Dictionary, herd: bool = true) -> void:  # khoá thêm từ B4.3: JSON đọc về là số thực, sai kiểu thì lấy mặc định
	r.tame_v = maxi(TAME, _tame(r)) if herd else _tame(r)  # đàn chưa chuyển xong thì giữ số cũ, lần mở sau chuyển lại
	if not r.trail is String or not Data.mounts.items.has(r.trail): r.trail = ""
	var l: Array = []
	for id: Variant in (r.tamed if r.tamed is Array else []):
		if id is String and Data.mounts.items.get(id, {}).has("trail") and not id in l: l.append(id)  # cùng luật với _tamed_ok
	if r.has("herd_new") and not (r.herd_new is Array and r.herd_new.all(func(x: Variant) -> bool: return x is String)): r.erase("herd_new")
	r.tamed = l; r.mount_pick = r.mount_pick is bool and r.mount_pick
	var q: Variant = r.get("trail_on"); r.erase("trail_on")  # con của ngày, xem Progress.trail_dawn; hỏng thì sáng đó chốt lại
	if q is Dictionary and (q.get("day") is float or q.get("day") is int) and q.get("id") is String and (q.id == "" or Data.mounts.items.has(q.id)): r["trail_on"] = {"day": int(q.day), "id": q.id}
	var t: Variant = r.today; r.today = {}
	if t is Dictionary and (t.get("day") is float or t.get("day") is int) and _kinds_ok(t.get("kinds")) and t.get("mat") in ["wood", "stone"] and t.get("slot") is String and (t.slot == "" or Data.gear.slots.has(t.slot)):  # sai chỗ nào là coi như chưa chốt, sáng đó tính lại
		r.today = {"day": int(t.day), "kinds": t.kinds.duplicate(), "mat": t.mat, "slot": t.slot}
		if t.get("paid") is bool and t.paid: r.today["paid"] = true
const OPT := {"ads": {}, "event": {}, "haul": {}, "lay": {}, "prep": {}, "ev_bag": [], "ev_next": 0.0, "forged": 0.0, "lv_wait": 0.0, "lay_day": 0.0, "ch2": 0.0, "ch3": 0.0, "ch4": 0.0, "ch5": 0.0,
	"hunter": "", "lay_free": "", "beast": "", "came": "", "won_gift": "", "cal": 0.0, "story": {}, "traits": {}, "journey": "", "side": {}, "variant": {}, "bond": []}  # khoá rua chỉ có khi đã dùng tới, giá trị mẫu cho biết kiểu
static func _opt_keys(r: Dictionary) -> void:  # sai kiểu thì bỏ khoá, game coi như chưa dùng tới. Số nào _whole không nhận thì ở đây cũng phải sửa, kẻo phục hồi xong mở lại vẫn bị coi là hỏng
	if not _so(r.day, 1.0): r.day = 1
	if not _so(r.nights, 0.0): r.nights = 0
	for k: String in LATE:
		if r.has(k) and not _so(r[k], LATE[k]): r.erase(k)
		if r.flags.has(k) and not r.has(k): r[k] = int(r.day)  # mất ngày vào vùng: coi như vào hôm nay, không tặng lại quà vùng
	for k: String in OPT:
		if r.has(k) and typeof(r[k]) != typeof(OPT[k]) and not (OPT[k] is float and r[k] is int): r.erase(k)
	Side.clean(r)
	if r.has("cal") and int(r.cal) != B4x.CAL: r.erase("cal")
	if r.has("story") and not r.story.get("flags") is Dictionary: r.story["flags"] = {}
	for k: String in ["own", "on"]:
		if r.has("traits"): var l: Array = r.traits.get(k) if r.traits.get(k) is Array else []; r.traits[k] = l.filter(func(x: Variant) -> bool: return x is String and Data.traits.items.has(x))
	for q: Array in [["event", ["day"], "kind"], ["haul", ["day", "n"], ""], ["prep", ["day", "n", "lost"], "s"]]:
		var v: Dictionary = r.get(q[0], {})
		if r.has(q[0]) and not (q[1].all(func(k: String) -> bool: return _so(v.get(k), 0.0)) and (q[2] == "" or v.get(q[2]) is String) and (q[0] != "event" or v.get("got") is Array)): r.erase(q[0])
	for q: Array in [["ads", TYPE_FLOAT], ["lay", TYPE_DICTIONARY], ["jobs", TYPE_STRING]]:
		var v: Dictionary = r.get(q[0], {})
		for k: String in v.keys():
			if typeof(v[k]) != q[1] and not (q[1] == TYPE_FLOAT and v[k] is int): v.erase(k)
	if r.has("came") and not Data.buildings.villagers.has(r.came): r.erase("came")
static func _kinds_ok(k: Variant) -> bool:  # {} là ngày không có mục tiêu; có thì đủ hai lối, hai loại khác nhau (bản trước .4 ghi mảng: bỏ)
	return k is Dictionary and (k.is_empty() or k.size() == 2 and k.get("safe") is String and k.get("danger") is String and k.safe in ["D", "M", "R", "A"] and k.danger in ["D", "M", "R", "A"] and k.safe != k.danger)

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
					if not o[k].has(q) or typeof(d[k][q]) == typeof(o[k][q]) or (o[k][q] is int or o[k][q] is float) and (d[k][q] is float or d[k][q] is int): o[k][q] = d[k][q]  # chỗ có mặc định mà sai kiểu (số, jobs null...) thì giữ mặc định, kẻo cả bản lưu không đọc được
			else:
				o[k] = d[k]
	for k: String in NUMS:
		for q: String in o[k].keys(): if not (o[k][q] is float or o[k][q] is int): o[k].erase(q)
	o.schema_version = VERSION
	for k: String in ["flags", "build"]:
		if not o.rua[k] is Dictionary: o.rua[k] = {}  # chỉ tới đây khi không còn bản nào lành (xem load_save): không đoán đã hạ trùm nào. Lúc đó đang khoá, xem _torn
	_fix_build(o.rua.build)
	_opt_keys(o.rua)
	var no_pick: bool = not (d.get("rua") is Dictionary and d.rua.has("mount_pick")); var had: Array = d.mounts.keys() if d.get("mounts") is Dictionary else []
	var tv: int = _tame(d.rua) if d.get("rua") is Dictionary else 0; o.rua.tame_v = tv; var old_herd := tv < TAME  # chuyển đúng một lần. Lấy số của chính bản lưu, không lấy số điền sẵn của fresh(): chuyển hỏng thì vẫn là chưa chuyển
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
			o.wallet[k] = int(o.wallet[k]) if _num(o.wallet[k]) else 0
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
	_rua_keys(o.rua, not old_herd or _to_herd(o))
	for id: String in o.rua.tamed: if not o.mounts.has(id): o.mounts[id] = 1  # mất đàn mà danh sách đã bắt còn: trả lại con đó, cấp về 1. Bản lành thì con nào trong danh sách cũng có sẵn trong đàn
	if no_pick: o.rua.mount_pick = o.mount == "off" or o.mounts.has(o.mount) and had.any(func(k: String) -> bool: return Progress.mount_tier(k) > Progress.mount_tier(o.mount))  # bản cũ tự cưỡi con bậc cao nhất: đang cưỡi con khác tức là đã chọn tay
	for k: String in o.tgear.keys():
		if not Data.tgear.items.has(k): o.tgear.erase(k)
		else: o.tgear[k] = clampi(int(o.tgear[k]), 1, int(Data.tgear.max))
	for k: String in o.tworn.keys():
		if not o.tgear.has(o.tworn[k]): o.tworn[k] = ""
	for k: String in o.look.keys():
		if not o.own.has(o.look[k]): o.look[k] = ""
	if o.shop.day is float: o.shop.day = int(o.shop.day)
	if not o.shop.get("box", {}) is Dictionary: o.shop.erase("box")
	o.shop.got = o.shop.got.filter(func(q: Variant) -> bool: return q is float or q is int).map(func(q: Variant) -> int: return int(q)) if o.shop.get("got") is Array else []
	o.equipped = auto_equipped(o.weapons)
	if not Data.HEROES.has(o.hero):
		o.hero = "roc"
	o.quests.index = clampi(int(o.quests.get("index", 0)), 0, Data.quests.chain.size()); o.quests.count = maxi(0, int(o.quests.get("count", 0)))
	if o.checkpoint != "village" or not o.unlocks.village:
		o.checkpoint = "forest"
	return o
