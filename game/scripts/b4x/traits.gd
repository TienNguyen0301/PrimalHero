class_name Traits
extends RefCounted
## Thẻ nét: đổi cách đánh thay vì cộng số. Lưu ở rua.traits = {"own": [...đã học], "on": [...đang mang, tối đa MAX]}, không trộn vào s.upgrades.
const MAX := 3
static func st() -> Dictionary:
	if not Tribe.d().get("traits") is Dictionary: Tribe.d()["traits"] = {"own": [], "on": []}
	return Tribe.d().traits
static func on(id: String) -> bool: return B4x.on("traits") and id in (st().on as Array)
static func own(id: String) -> bool: return id in (st().own as Array)
static func def(id: String) -> Dictionary: return (Data.traits.items as Dictionary).get(id, {})
static func order() -> Array: return Data.traits.order
static func choices(n: int = 3) -> Array:  # ba thẻ chưa học, theo thứ tự khai trong dữ liệu; hết thẻ thì rỗng
	return order().filter(func(id: String) -> bool: return not own(id) and _fits(id)).slice(0, n)
static func _fits(id: String) -> bool: var w := String(def(id).get("weapon", "")); return w == "" or Progress.s.weapons.has(w)
static func take(id: String) -> bool:  # học một thẻ; còn chỗ thì mang luôn
	if def(id).is_empty() or own(id): return false
	st().own.append(id)
	if st().on.size() < MAX: st().on.append(id)
	Progress.stats_changed.emit(); return true
static func wear(ids: Array) -> void:  # đổi thẻ ở làng, miễn phí
	st()["on"] = ids.filter(func(id: String) -> bool: return own(id)).slice(0, MAX); Progress.stats_changed.emit()
