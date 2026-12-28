class_name TraderScreen
extends Board
## Quầy lái buôn, chỉ có trong ngày: mỗi món mua một lần, trả bằng Vỏ Sò.
const SHOW := {"gear": ["gr_armor_1", "Trang bị", "Món mới, hoặc +9 cấp cho món thấp nhất"], "weapon": ["wp_xbow_2", "Vũ khí", ""], "sp": ["skill", "Điểm kỹ năng", "Nâng một kỹ năng tuỳ ý"], "pack": ["crate", "Gói gỗ đá", "Giao thẳng về kho"]}

var _back := 0  # Vỏ Sò vừa hoàn khi mua trang bị ở lần mở này
static func offers() -> Array: return Data.turtle.events.items.trader.offers
static func got(k: String) -> bool: return Tribe.event() == "trader" and (Tribe.d().event.get("got", []) as Array).has(k)
static func buy(k: String) -> bool:
	if Tribe.event() != "trader" or got(k): return false
	for q: Dictionary in offers():
		if q.k != k or not Progress.pay({"gold": int(q.gold)}): continue
		(Tribe.d().event.got as Array).append(k)
		match k:
			"gear": Progress.loot_gear(int(q.least), true, int(q.gold))
			"weapon": Progress.loot_weapon()
			"sp": Progress.s.sp = int(Progress.s.sp) + 1; Progress.stats_changed.emit()
			"pack": Progress.reward({"wood": int(q.n), "stone": int(q.n)})
		Services.track("trader", {"k": k}); Progress.save(); return true
	return false

func build() -> void:
	frame("Lái buôn", "", false, "none"); pop_x(close); var w := panel.size.x
	var im := UiKit.image("art/trader", Vector2(230, 230)); im.position = Vector2(w * 0.5 - 115, -30); im.size = Vector2(230, 230); panel.add_child(im)
	var r := UiKit.row(12); r.alignment = BoxContainer.ALIGNMENT_CENTER; body.add_child(r); r.add_child(UiKit.label("Hàng tốt đây, mai là đi rồi! Cháu còn", 36, UiKit.SOFT)); r.add_child(UiKit.icon(Data.RES_ICON.gold, 58)); r.add_child(UiKit.label(str(Progress.have("gold")), 40, UiKit.CREAM, UiKit.bold))
	for q: Dictionary in offers():
		var k: String = q.k; var c := card(false, 16); body.add_child(c); var h := UiKit.row(18); c.add_child(h); h.add_child(UiKit.icon(_pic(k), 118)); var v := UiKit.col(0); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v)
		v.add_child(UiKit.label(SHOW[k][1], 40, UiKit.CREAM, UiKit.bold)); v.add_child(UiKit.wrap(UiKit.label("Đã nhận, hoàn %d Vỏ Sò" % _back if k == "gear" and _back > 0 else "%d gỗ và %d đá, giao thẳng về kho" % [int(q.n), int(q.n)] if k == "pack" else (Progress.weapon_gain_text() if k == "weapon" else String(SHOW[k][2])), 31, UiKit.SOFT)))
		var b: Button = big_button("Đã mua", Callable(), UiKit.MOSS, true) if got(k) else pay_button("Mua", {"gold": int(q.gold)}, _buy.bind(k)); b.name = "mua_" + k; b.custom_minimum_size = Vector2(230, 124); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(b)
static func _pic(k: String) -> String:  # món vũ khí: hình đúng thứ sẽ nhận, chưa tới mốc thì là Lõi Thú
	var w := Progress.ready_weapon()
	return String(SHOW[k][0]) if k != "weapon" else (Data.weapon(w).icon if w != "" else "core")
func _buy(k: String) -> void:
	Progress.last_back = 0
	if buy(k):
		if k == "gear": _back = Progress.last_back
		Audio.sfx("ui_mua"); rebuild()
