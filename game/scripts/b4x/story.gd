class_name Story
extends RefCounted
## Luật của chuyện từng ngày: đọc data/story.json và cờ trong rua.story.flags. Không đụng cảnh; phần diễn ở StoryDay.
## Cờ đặt trong ngày chỉ xuống đĩa cùng mốc sáng hôm sau, nên tắt game giữa ngày là chơi lại đúng ngày đó, không kẹt.
static var side: Dictionary = {}  # đang ở một chuyến phụ (SideRun): mọi câu hỏi "hôm nay có chuyện gì" trả lời bằng chuyến đó. Cờ ghi tạm, hết chuyến là bỏ
static var _tam: Dictionary = {"flags": {}}
static func on() -> bool: return side.is_empty() and B4x.on("story") and Tribe.stage() == 1 and not Tribe.done()
## Chương 2 tới 5 (ngày 8 tới 45): data/story_2..5.json. Ở đây chuyện chỉ thay HÌNH đường và chỗ đặt, rồi thêm việc; quái, gỗ đá, hai lối, sự kiện, thưởng vẫn do Tribe tính như cũ.
## has() vẫn chỉ nói về chương 1 (mọi luật dẫn người mới); chỗ nào chương sau cũng cần thì hỏi late().
static func late() -> bool: return not side.is_empty() or B4x.on("story") and Tribe.stage() in [2, 3, 4, 5] and _raw(Tribe.script_day()).has("steps")
static func _raw(n: int) -> Dictionary: return (Data.story.get("days", {}) as Dictionary).get(str(n), {})
static func day(n: int = 0) -> Dictionary: return _raw(n) if n > 0 else side if not side.is_empty() else (_raw(Tribe.day()) if Tribe.stage() == 1 else (_raw(Tribe.script_day()) if late() else {}))
static func has() -> bool: return on() and not day().is_empty()
static func rule(k: String, d: Variant = null) -> Variant: return day().get(k, d) if has() else d  # luật riêng của ngày chuyện (banner, ô bày sẵn, đêm tự tới...), ngày khác trả d
static func st() -> Dictionary:
	if not side.is_empty(): return _tam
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
## Khung đường của chương sau, đúng dạng HuntMap.base: cụm cuối là chỗ canh mục tiêu.
static func frame() -> Dictionary:
	if not late(): return {}
	var m: Dictionary = day().get("map", {})
	if not m.has("spots"): return {}
	var o := {"map": "S%d" % Tribe.script_day(), "lat": false, "ridges": []}
	for k: String in ["paths", "clusters", "nodes", "spots"]: o[k] = (m[k] as Variant).duplicate(true)
	return o
static func lay(o: Dictionary) -> Dictionary:  # phủ chuyện lên bản đồ đã tính xong của Tribe
	if not late(): return o
	var d := day(); var m: Dictionary = d.get("map", {}); o["story"] = true; o["name"] = String(d.place)
	for k: String in ["blocks", "halt_z", "end_z", "start_z"]:
		if m.has(k): o[k] = m[k]
	if o.has("blocks"): o["blocks"] = pick(o.blocks)  # khối đường chỉ có khi hôm trước lỡ một việc
	if d.has("sec"): o["sec"] = int(d.sec)
	if d.has("theme"): o["theme"] = d.theme
	if d.has("hazard"): o["hazard"] = d.hazard
	var cost := 0.0  # quái của chuyện thay cho quái có sẵn, không cộng thêm: tổng máu trong ngày giữ nguyên
	for k: String in foes(): cost += float(Data.enemy(k).hp)
	for i in 60:
		var big: Dictionary = o.clusters[0]
		for c: Dictionary in o.clusters: if c.enemies.size() > big.enemies.size(): big = c
		if big.enemies.size() <= 1 or cost < float(Data.enemy(big.enemies[-1]).hp) * 0.5: break
		cost -= float(Data.enemy(big.enemies.pop_back()).hp)
	return o
static func foes() -> Array:  # mọi con quái mà các bước hôm nay sẽ thả ra
	var l: Array = []
	for s: Dictionary in day().get("steps", []):
		for k: String in s.get("foes", {}): l.append_array(s.foes[k])
		for w: Array in s.get("waves", []): l.append_array(w[1])
		if s.type == "lure": for i in int(s.n): l.append(String(s.kind))
		if s.type == "nests": for a: Array in s.o: l.append_array(s.kinds)
		elif s.has("kinds"): l.append_array(s.kinds)
	return l
## Việc ban ngày đổi trận đêm, không đổi tổng sức: "turn" đổi cửa một phần đợt, "late" cho đợt tới trễ, "cut" bớt một đợt (chỉ khi việc ấy là phá nguồn quái).
static func dusk(src: Array) -> Array:
	if not late(): return src
	var o: Array = src.map(func(g: Dictionary) -> Dictionary: return g.duplicate())
	for q: Dictionary in pick(day().get("dem", [])):
		match String(q["do"]):
			"turn": for g: Dictionary in o: if g.dir == q.from: g["dir"] = q.to
			"late": for g: Dictionary in o: if not q.has("dir") or g.dir == q.dir: g["t"] = float(g.t) + float(q.sec)
			"cut": if o.size() > 2: o.remove_at(clampi(int(q.i), 0, o.size() - 1))
	return o
static func friends() -> Array:  # ai hôm nay được mình giúp thì đêm nay đứng canh cùng
	var l: Array = []
	if late(): for q: Dictionary in pick(day().get("friends", [])): for i in int(q.get("n", 1)): l.append(String(q.kind))
	return l
static func night() -> Array:  # đợt quái đêm nay: đợt có "if" chỉ tới khi cờ đúng, nên việc ban ngày đổi trận đêm thật
	return pick(day().get("night", [])).map(func(q: Dictionary) -> Dictionary: var g := q.duplicate(); g.erase("if"); return g)
static func boons() -> Array: return pick(day().get("boons", []))  # đồ mang về giúp giữ làng đêm nay: [{"id", "dir", ...}]
static func moment(k: String) -> Array: return ((day().get("moment", {}) as Dictionary).get(k, []) as Array).duplicate()  # khoảnh khắc kể chuyện, mỗi ngày nhiều nhất một
static func pic(k: String) -> Dictionary: return ((day().get("pics", {}) as Dictionary).get(k, {}) as Dictionary).duplicate()  # lời bằng hình: {who, pics, text}
static func diary(n: int) -> Array: return (day(n).get("diary", []) as Array).duplicate()  # lời đầy đủ, chỉ xem lại trong bản đồ hành trình
static func open(id: String) -> bool:  # công trình nào đã tới lúc cần; ngày không ghi gì thì giữ luật cũ
	if Tribe.stage() > 1: return true
	for n in range(Tribe.day(), 0, -1):
		if day(n).has("build"): return id in day(n).build
	return true
static func why(id: String) -> String: return String((day().get("why", {}) as Dictionary).get(id, ""))  # vì sao cần công trình này hôm nay
static func tomorrow() -> Dictionary: return Journey.next()
