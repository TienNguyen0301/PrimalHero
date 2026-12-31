class_name Tasks
extends RefCounted
## Nhiệm vụ ngày và sự kiện Bảy đêm giữ làng (tự thêm ngoài kịch bản, 25/12/2026). Tiến độ nằm trong phần "rua" nên lưu theo buổi sáng như mọi thứ khác.
## Nhiệm vụ: mỗi ngày trong game ba việc, xong cả ba thêm thưởng. Quên nhận thì sang ngày tự cộng. Sự kiện: mỗi đêm giữ được mở một ô, đủ bảy ô thì sang vòng mới.
static func _m() -> Dictionary:
	var d := Tribe.d()
	if not d.has("mis") or int(d.mis.get("day", 0)) != Tribe.day(): d["mis"] = {"day": Tribe.day(), "n": {}, "got": [], "extra": _extra()}
	return d.mis
static func _extra() -> String:  # việc thứ ba đổi theo ngày; nhà đã xây hết cấp thì khỏi giao việc xây
	var l: Array = ["build", "up", "combo"]
	if not Data.buildings.items.keys().any(func(b: String) -> bool: return Tribe.shown(b) and Tribe.opened(b) and Tribe.lv(b) < Tribe.max_lv()): l.erase("build")
	return l[(Tribe.day() - 1) % l.size()]
static func list() -> Array:
	var x: String = _m().extra; return Data.shop.tasks.filter(func(q: Dictionary) -> bool: return q.id in ["kill", "gather", x])
static func goal(q: Dictionary) -> int: return int(q.n) + int(q.get("grow", 0)) * mini(Tribe.day() - 1, 10)
static func have(q: Dictionary) -> int: return mini(goal(q), int(_m().n.get(q.id, 0)))
static func done(q: Dictionary) -> bool: return have(q) >= goal(q)
static func got(id: String) -> bool: return id in _m().got
static func all_done() -> bool: return list().all(func(q: Dictionary) -> bool: return done(q))
static func add(id: String, n: int, top: bool = false) -> void:  # top: chỉ giữ số cao nhất (chuỗi hạ quái)
	if Progress.mode != "rua": return
	var m := _m(); var was := int(m.n.get(id, 0)); m.n[id] = maxi(was, n) if top else was + n
	for q: Dictionary in list():
		if q.id == id and was < goal(q) and int(m.n[id]) >= goal(q) and not HudGate.young(): Progress.toast.emit("Xong: " + text(q), "quest")
static func text(q: Dictionary) -> String: return String(q.text).replace("#", str(goal(q)))
static func take(id: String) -> Dictionary:  # nhận một việc, hoặc "all" = thưởng xong cả ba
	if got(id): return {}
	var give: Dictionary = {}
	if id == "all":
		if all_done(): give = Data.shop.tasks_all
	else:
		for q: Dictionary in list():
			if q.id == id and done(q): give = q.give
	if give.is_empty(): return {}
	_m().got.append(id); Progress.reward(give); return give
static func close_day() -> void:  # gọi ngay trước khi sang ngày mới
	for q: Dictionary in list(): take(q.id)
	take("all")
static func ready() -> int:
	return list().filter(func(q: Dictionary) -> bool: return done(q) and not got(q.id)).size() + (1 if all_done() and not got("all") else 0)

# --- Bảy đêm giữ làng ---
static func _e() -> Dictionary:
	var d := Tribe.d()
	if not d.has("eve"): d["eve"] = {"base": int(d.nights) / 7 * 7, "got": []}
	return d.eve
static func nights() -> int: return clampi(int(Tribe.d().nights) - int(_e().base), 0, 7)
static func night_got(i: int) -> bool: return _e().got.any(func(k: Variant) -> bool: return int(k) == i)
static func night_ready(i: int) -> bool: return i < nights() and not night_got(i)
static func nights_ready() -> int: return range(7).filter(night_ready).size()
static func night_take(i: int) -> Dictionary:
	if not night_ready(i): return {}
	var g: Dictionary = Data.shop.seven[i]; var e := _e(); e.got.append(i)
	if g.has("chest"): Progress.open_chest(g.chest, true)
	else: Progress.reward(g)
	if e.got.size() >= 7: e.base = int(e.base) + 7; e.got = []
	return g
