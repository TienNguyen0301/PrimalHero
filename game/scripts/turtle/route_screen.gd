class_name RouteScreen
extends Screen
## Chọn đường mỗi sáng: hai thẻ cạnh nhau, chạm thẻ nào là đi lối đó. Số quái và số đồ tính từ chính bản đồ sắp vào.
var on_pick: Callable
func build() -> void:
	var a := Tribe.route_def("safe"); var b := Tribe.route_def("danger"); var same := String(b.name).begins_with(String(a.name))  # trong hang hai lối cùng một nơi: tên nơi chỉ viết một lần
	frame("Chọn đường", "map", false, "none"); pop_x(close)
	if same: body.add_child(UiKit.one(a.name, 42, panel.size.x - 160.0, UiKit.AMBER, UiKit.bold))
	if Tribe.event() != "":  # sự kiện hôm nay luôn báo ngay lúc chọn đường
		var e := Tribe.ev(); var c := card(true, 20); c.name = "event"; body.add_child(c); var q := UiKit.row(20); c.add_child(q); q.add_child(UiKit.icon(e.icon, 150)); var v := UiKit.col(0); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; q.add_child(v); v.add_child(UiKit.label(e.name, 46, UiKit.AMBER, UiKit.title)); v.add_child(UiKit.wrap(UiKit.label(e.text, 34, UiKit.CREAM)))
	var h := UiKit.row(20); body.add_child(h); var w := (panel.size.x - 104.0 - 20.0) * 0.5
	_way(h, w, "safe", a, "An toàn", "boot", Color("#8fd36a"), Color("#5b7a35"), "" if same else String(a.name)); _way(h, w, "danger", b, "Nguy hiểm", "boss", Color("#ff8a6c"), Color("#c9822b"), "" if same else String(b.name))

func _way(h: Control, w: float, id: String, d: Dictionary, nm: String, ic: String, c: Color, go_c: Color, place: String) -> void:
	var b := UiKit.card_button(false, func() -> void: close(); on_pick.call(id), 0); b.name = "way_" + id; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(b)
	var v := UiKit.col(10); v.position = Vector2(24, 26); v.size.x = w - 48.0; b.add_child(v); var i := UiKit.icon(ic, 150); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(i); v.add_child(UiKit.one(nm, 50, w - 48.0, c, UiKit.title))
	if place != "": v.add_child(UiKit.one(place, 34, w - 48.0, UiKit.CREAM, UiKit.bold))
	var g := UiKit.col(6); v.add_child(g); var foe := 0
	for q: Dictionary in d.clusters: foe += (q.enemies as Array).size()
	_line(g, "paw", "Quái", "%d+" % foe); _line(g, "bag", "Gỗ, đá", str(Tribe.loot_n(d))); _line(g, "chest", "Rương", "Có" if d.has("chest") else "Không", d.has("chest"))
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(go_c, 26, 0, UiKit.CREAM, 0)); p.custom_minimum_size.y = 100; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(p); p.add_child(UiKit.outlined(UiKit.label("Đi", 42, UiKit.CREAM, UiKit.bold, true), 10))
	v.minimum_size_changed.connect(func() -> void: b.custom_minimum_size.y = v.get_combined_minimum_size().y + 50.0); b.custom_minimum_size.y = v.get_combined_minimum_size().y + 50.0

func _line(g: Control, ic: String, t: String, n: String, on: bool = true) -> void:
	var r := UiKit.row(12); g.add_child(r); r.add_child(UiKit.icon(ic, 52)); r.add_child(UiKit.label(t, 34, UiKit.SOFT)); r.add_child(UiKit.gap()); r.add_child(UiKit.label(n, 38, UiKit.CREAM if on else UiKit.SOFT, UiKit.bold))
	if not on: r.modulate.a = 0.55
