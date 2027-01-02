class_name Side
extends RefCounted
## Chuyến phụ buổi sáng và kiểu đánh: luật mở khoá, sao, kỷ lục. Dữ liệu ở data/side.json; phần diễn ở SideRun, màn chọn ở SideScreen.
## Lưu thêm hai khoá trong rua, chỉ có khi đã dùng: side {mã: {stars, best, n}}, variant {own: [kiểu], on: {vũ khí: kiểu}, deed: {kiểu: đã làm}}.
const STARS := 3  # bit 0 qua giếng, bit 1 rương kín, bit 2 không trúng đá
static func def(id: String) -> Dictionary: return (Data.side.get("runs", {}) as Dictionary).get(id, {})
static func on() -> bool: return B4x.on("side") and B4x.on("story") and B4x.on("terrain") and Tribe.stage() in [2, 3, 4, 5]
static func shown() -> bool: return on() and Tribe.day() >= int(Data.side.seal)  # cổng đứng sẵn từ trước một ngày, còn niêm: thấy trước thứ sắp mở
static func wait(id: String) -> String:  # còn thiếu gì mới vào được, "" là vào được
	if Tribe.day() < int(def(id).get("from", 1)): return "Ngày %d" % int(def(id).from)
	if Tribe.prepping() or Tribe.script_day() in (Data.side.shut as Array).map(func(x: float) -> int: return int(x)): return "Sau trùm"
	match String(def(id).get("need", "")):
		"boar": if Tribe.works("pen") == 0 or not "boar" in Tribe.mounts(): return "Cần Lợn Gai"
	return ""
static func ids() -> Array: return (Data.side.get("runs", {}) as Dictionary).keys()
static func bond(k: String) -> bool: return k in (Tribe.d().get("bond", []) as Array)  # thú cưỡi đã được liên kết
static func rec(id: String) -> Dictionary: return (Tribe.d().get("side", {}) as Dictionary).get(id, {})
static func stars(id: String) -> int: return int(rec(id).get("stars", 0))
static func won(id: String) -> bool: return stars(id) & 1 == 1
static func record(id: String, r: Dictionary) -> void:  # chỉ gọi khi đã qua: sao cộng dồn qua các lần, giờ giữ lần nhanh nhất
	if not Tribe.d().has("side"): Tribe.d()["side"] = {}
	var old := rec(id); var best := float(old.get("best", 0.0))
	Tribe.d().side[id] = {"stars": stars(id) | int(r.stars), "best": float(r.time) if best <= 0.0 else minf(best, float(r.time)), "n": int(old.get("n", 0)) + 1}
	for v: String in r.got: own(v)
	var b := String(def(id).get("bond", ""))
	if b != "" and not bond(b): Tribe.d()["bond"] = (Tribe.d().get("bond", []) as Array) + [b]

# ---------------- kiểu đánh ----------------
static func kinds(w: String) -> Array: return ((Data.side.get("variants", {}) as Dictionary).get(w, {}) as Dictionary).get("order", [])
static func kind(w: String, v: String) -> Dictionary: return ((Data.side.get("variants", {}) as Dictionary).get(w, {}) as Dictionary).get(v, {})
static func _v() -> Dictionary:
	if not Tribe.d().has("variant"): Tribe.d()["variant"] = {"own": [], "on": {}}
	return Tribe.d().variant
static func has(v: String) -> bool: return v == "goc" or v in ((Tribe.d().get("variant", {}) as Dictionary).get("own", []) as Array)
static func own(v: String) -> void: if not has(v): (_v().own as Array).append(v)
static func worn(w: String) -> String:  # kiểu đang dùng của món này, "" là gốc
	var v := String(((Tribe.d().get("variant", {}) as Dictionary).get("on", {}) as Dictionary).get(w, "")); return v if v != "goc" and has(v) and v in kinds(w) else ""
static func wear(w: String, v: String) -> void: if has(v): _v().on[w] = v
static func weapon_of(v: String) -> String:  # kiểu này của loại vũ khí nào; "goc" thì loại nào cũng có nên trả ""
	for w: String in (Data.side.get("variants", {}) as Dictionary):
		if v != "goc" and v in kinds(w): return w
	return ""

# ---------------- kiểu mở bằng việc ----------------
static func need(v: String) -> int: return int(kind(weapon_of(v), v).get("deed", 0))
static func done(v: String) -> int: return int(((Tribe.d().get("variant", {}) as Dictionary).get("deed", {}) as Dictionary).get(v, 0))
static func deed(v: String, world: World) -> void:  # làm được một lần; chỉ đếm khi món đó đang ở ô chính, đủ số thì có kiểu
	if not B4x.on("variant") or Progress.mode != "rua" or not Progress.s.has("rua") or Progress.main_weapon() != weapon_of(v) or has(v) or need(v) <= 0: return
	var d: Dictionary = _v().get("deed", {}); d[v] = done(v) + 1; _v()["deed"] = d
	if done(v) < need(v): return
	own(v); var q := kind(weapon_of(v), v); var tw := world as TurtleWorld
	if tw: tw.banner.emit(String(q.name) + "!", String(q.say))
	Audio.sfx("jingle_mo_khoa", 1.0); Audio.buzz(50)  # không chốt bản lưu giữa ngày: tối về làng mới ghi, như mọi thứ nhặt được trong ngày
static func on_death(e: Enemy) -> void:  # Vệt độc: quái chết trong khói hay đang ngấm độc khi hero đang chạy
	var w := e.world
	if w.player != null and e.health.venom and w.player.combat.moving(): deed("vet", w)

static func clean(r: Dictionary) -> void:  # bản lưu đọc lên: sai kiểu thì bỏ, không kéo hỏng phần khác
	if r.has("side"):
		for k: String in (r.side as Dictionary).keys():
			var q: Variant = r.side[k]
			if not q is Dictionary or not ["stars", "best", "n"].all(func(x: String) -> bool: return q.get(x) is float or q.get(x) is int): r.side.erase(k)
	if r.has("bond"): r["bond"] = (r.bond as Array).filter(func(x: Variant) -> bool: return x is String and Data.mounts.items.has(x))
	if r.has("variant"):
		r.variant["own"] = (r.variant.get("own", []) as Array).filter(func(x: Variant) -> bool: return x is String) if r.variant.get("own") is Array else []
		if not r.variant.get("on") is Dictionary: r.variant["on"] = {}
		for k: String in r.variant.on.keys(): if not r.variant.on[k] is String: r.variant.on.erase(k)
		if r.variant.has("deed"):
			if not r.variant.deed is Dictionary: r.variant.erase("deed"); return
			for k: Variant in r.variant.deed.keys():
				var n: Variant = r.variant.deed[k]
				if not (k is String and (n is int or n is float) and n >= 0): r.variant.deed.erase(k)
