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
# --- phần chạy của thẻ (chủ: Combat); phần đứng yên, né, nhặt đồ nằm ở CombatController ---
static func on_death(e: Enemy) -> void:
	var w := e.world
	if on("choang_lan") and (e.staggered() or e._stun > 0.1):  # _stun 0,07 là giật lùi thường, không tính là choáng
		var c := def("choang_lan"); var hit := false
		for o in w.enemies_in(e.global_position, float(c.radius)):
			if o != e and not o.def.get("boss", false) and o.rock == 0: o.stagger(float(c.sec)); hit = true
		if hit: Juice.trait_fx(w, "choang_lan", e.global_position)
	if on("no_xac") and not e.def.get("boss", false): _blast(e)

## Xác nổ đánh con bên cạnh. Con chết vì xác nổ còn nổ thêm đúng "depth" tầng rồi thôi, nên không dây chuyền vô hạn.
static func _blast(e: Enemy) -> void:
	var c := def("no_xac"); var lv := int(e.get_meta("blast", 0))
	if lv > int(c.depth): return
	var n := maxi(1, roundi(e.health.max_hp * float(c.k))); Juice.trait_fx(e.world, "no_xac", e.global_position)
	for o in e.world.enemies_in(e.global_position, float(c.radius)):
		if o == e or o.health.dead or o.hidden_now: continue
		var old := int(o.get_meta("blast", 0)); o.set_meta("blast", lv + 1); o.health.reaction_hit(n)
		if not o.health.dead: o.set_meta("blast", old)

static func damage_mult(w: World) -> float:  # Giữ lều: ban đêm, hero đứng gần Lều trưởng
	if not on("giu_leu") or not w is TurtleWorld: return 1.0
	var tw := w as TurtleWorld
	if tw.at != "back" or tw.cyc.phase != DayCycle.P.NIGHT or tw.tent == null: return 1.0
	var c := def("giu_leu")
	return float(c.mult) if tw.player.global_position.distance_to(tw.tent.global_position) < float(c.radius) else 1.0
