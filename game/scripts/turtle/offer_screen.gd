class_name OfferScreen
extends Screen
## Thẻ Ưu đãi, mở từ cột nút bên phải: gói mua một lần còn chưa mua. Mua qua Services.purchase như quầy Nạp (đang là mua thử, không trừ tiền).
static func left() -> Array: return [] if not bool(Data.shop.sell) else Data.shop.packs.filter(func(q: Dictionary) -> bool: return q.get("once", false) and not Progress.pack_done(q.id))

func build() -> void:
	frame("Ưu đãi", "pk_starter", false, "none"); pop_x(close); var l := left()
	if l.is_empty(): body.add_child(UiKit.label("Đã nhận hết ưu đãi", 38, UiKit.SOFT, UiKit.bold, true)); return
	for q: Dictionary in l:
		var c := card(q.id == "starter", 26); body.add_child(c); var v := UiKit.col(18); c.add_child(v)
		if q.id == "starter":
			v.add_child(UiKit.label(q.name, 52, UiKit.CREAM, UiKit.title, true)); var r := UiKit.row(14); v.add_child(r)
			for k: Array in [["tgem", "%d Ngọc" % int(q.give.gem)], ["shell", "%d Vỏ Sò" % int(q.give.gold)], ["g_armor", "1 đồ Hiếm"]]:
				var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(UiKit.INK, 26, 0, UiKit.CREAM, 18)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(p); var t := UiKit.col(4); p.add_child(t); var i := UiKit.icon(k[0], 150); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; t.add_child(i); t.add_child(UiKit.one(k[1], 36, 230, UiKit.CREAM, UiKit.bold))
			v.add_child(_buy(q))
		else:
			var r := UiKit.row(20); v.add_child(r); r.add_child(UiKit.icon(q.icon, 140)); var t := UiKit.col(0); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; t.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(t); t.add_child(UiKit.label(q.name, 42, UiKit.CREAM, UiKit.title)); t.add_child(UiKit.label(String(q.text).get_slice("\n", 0), 30, UiKit.SOFT)); var b := _buy(q); b.custom_minimum_size.x = 290; b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(b)
	body.add_child(UiKit.label("Mỗi gói mua 1 lần", 30, UiKit.SOFT, null, true))

func _buy(q: Dictionary) -> Button: return UiKit.button(ShopScreen.vnd(int(q.vnd)), func() -> void: _pay(q), UiKit.AMBER)
func _pay(q: Dictionary) -> void:
	if not await Services.purchase(q.id): Audio.sfx("ui_khong_duoc", 0.7); return
	if Progress.buy_pack(q): Audio.sfx("jingle_mo_khoa", 0.8); Audio.buzz(30); Progress.toast.emit("Đã nhận %s, không trừ tiền" % q.name, "check")
	rebuild()
