class_name ResultScreen
extends Screen
## Kết quả boss hoặc gục ngã: phần thưởng, tiếp tục / thử lại.
var win: bool = false
var first: bool = false
var boss: bool = true
var on_main: Callable
var on_alt: Callable

func build() -> void:
	can_close = false; frame("Chiến thắng" if win else "Thất bại", "trophy" if win else "defeat", false, "", "plaque_green" if win else "plaque_red")
	if boss:
		var im := UiKit.image("art/boss", Vector2(0, 340)); body.add_child(im)
		if not win:
			im.custom_minimum_size.y = 260
		body.add_child(UiKit.label("Đã hạ Vua Sừng Đá" if win else "Vua Sừng Đá vẫn còn đứng vững", 42, UiKit.CREAM, UiKit.title, true))
	if win:
		var r := {"gold": 60, "bone": 5}
		for d: Dictionary in Data.loot.tables.boss.drops:
			r[d.id] = int(d.n)
		head("Phần thưởng"); body.add_child(rewards(r))
		if first:
			head("Thưởng hạ lần đầu"); var g := rewards(Data.loot.boss_first_clear); body.add_child(g); g.add_child(UiKit.tile("paw", "Khỉ Nhặt Đá", "Mới", 150)); g.add_child(UiKit.tile("village", "Cổng làng", "Mở", 150))
	else:
		var c := card(true); var h := UiKit.row(20); c.add_child(h); h.add_child(UiKit.icon("info", 90)); h.add_child(UiKit.wrap(UiKit.label("Tài nguyên đã nhặt vẫn còn. " + ("Boss sẽ hồi đầy máu. Chạy ra khỏi vùng đỏ trước khi nó lấp đầy." if boss else "Bạn sẽ quay về checkpoint."), 38))); body.add_child(c)
	var b := UiKit.row(20); body.add_child(b)
	var m := UiKit.button(("Về làng" if win else "Thử lại") if boss else "Về checkpoint", func() -> void: close(); on_main.call(), UiKit.AMBER, "go_village" if win else "retry"); m.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_child(m)
	if boss:
		var n := UiKit.button("Ở lại nhặt đồ" if win else "Về checkpoint", func() -> void: close(); on_alt.call()); n.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_child(n)
