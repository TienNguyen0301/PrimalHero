class_name Story
extends RefCounted
## Luật của chuyện từng ngày: đọc data/story.json và cờ trong rua.story.flags. Không đụng cảnh; phần diễn ở StoryDay.
## Cờ đặt trong ngày chỉ xuống đĩa cùng mốc sáng hôm sau, nên tắt game giữa ngày là chơi lại đúng ngày đó, không kẹt.
static func on() -> bool: return B4x.on("story") and Tribe.stage() == 1 and not Tribe.done()
static func day(n: int = 0) -> Dictionary: return (Data.story.get("days", {}) as Dictionary).get(str(n if n > 0 else Tribe.day()), {})
static func has() -> bool: return on() and not day().is_empty()
static func rule(k: String, d: Variant = null) -> Variant: return day().get(k, d) if has() else d  # luật riêng của ngày chuyện (banner, ô bày sẵn, đêm tự tới...), ngày khác trả d
static func st() -> Dictionary:
	if not Tribe.d().get("story") is Dictionary: Tribe.d()["story"] = {"flags": {}}
	if not Tribe.d().story.get("flags") is Dictionary: Tribe.d().story["flags"] = {}
	return Tribe.d().story
static func flag(k: String) -> bool: return bool(st().flags.get(k, false))
static func mark(k: String, v: bool = true) -> void: st().flags[k] = v
static func ok(cond: String) -> bool:  # "" luôn đúng; "a", "!a", "a&!b"
	for q in cond.split("&", false):
		if q.begins_with("!") == flag(q.trim_prefix("!")): return false
	return true
static func pick(l: Array) -> Array: return l.filter(func(q: Dictionary) -> bool: return ok(String(q.get("if", ""))))
static func hunt() -> Dictionary:  # bố cục đất săn hôm nay, đã lọc theo cờ
	var o: Dictionary = (day().get("map", {}) as Dictionary).duplicate(true); o["name"] = String(day().get("place", "")); o["story"] = true; o["sec"] = float(day().get("sec", 110)); o["seed"] = int(o.get("seed", 40 + Tribe.day() * 7)); o["after"] = String(day().get("after", ""))
	for k: String in ["clusters", "nodes", "paths", "goals"]: o[k] = o.get(k, [])
	return o
static func night() -> Array:  # đợt quái đêm nay: đợt có "if" chỉ tới khi cờ đúng, nên việc ban ngày đổi trận đêm thật
	return pick(day().get("night", [])).map(func(q: Dictionary) -> Dictionary: var g := q.duplicate(); g.erase("if"); return g)
static func boons() -> Array: return pick(day().get("boons", []))  # đồ mang về giúp giữ làng đêm nay: [{"id", "dir", ...}]
static func moment(k: String) -> Array: return ((day().get("moment", {}) as Dictionary).get(k, []) as Array).duplicate()  # khoảnh khắc kể chuyện, mỗi ngày nhiều nhất một
static func pic(k: String) -> Dictionary: return ((day().get("pics", {}) as Dictionary).get(k, {}) as Dictionary).duplicate()  # lời bằng hình: {who, pics, text}
static func diary(n: int) -> Array: return (day(n).get("diary", []) as Array).duplicate()  # lời đầy đủ, chỉ xem lại trong bản đồ hành trình
static func open(id: String) -> bool:  # công trình nào đã tới lúc cần; ngày không ghi gì thì giữ luật cũ
	for n in range(Tribe.day(), 0, -1):
		if day(n).has("build"): return id in day(n).build
	return true
static func why(id: String) -> String: return String((day().get("why", {}) as Dictionary).get(id, ""))  # vì sao cần công trình này hôm nay
static func tomorrow() -> Dictionary: return Journey.next()
