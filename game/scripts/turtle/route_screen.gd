class_name RouteScreen
extends Screen
## Chọn đường mỗi sáng: hai thẻ cạnh nhau, chạm thẻ nào là đi lối đó. Số quái và số đồ tính từ chính bản đồ sắp vào.
var on_pick: Callable
var plan_of: Callable = HuntPoi.plan
func build() -> void:
	var a := Tribe.route_def("safe"); var b := Tribe.route_def("danger"); var same := String(b.name).begins_with(String(a.name))  # trong hang hai lối cùng một nơi: tên nơi chỉ viết một lần
	frame("Chọn đường", "map", false, "none"); pop_x(close)
	if same: body.add_child(UiKit.one(a.name, 42, panel.size.x - 160.0, UiKit.AMBER, UiKit.bold))
	if Tribe.event() != "":  # sự kiện hôm nay luôn báo ngay lúc chọn đường
		var e := Tribe.ev(); var c := card(true, 20); c.name = "event"; body.add_child(c); var q := UiKit.row(20); c.add_child(q); q.add_child(UiKit.icon(e.icon, 150)); var v := UiKit.col(0); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; q.add_child(v); v.add_child(UiKit.label(e.name, 46, UiKit.AMBER, UiKit.title)); v.add_child(UiKit.wrap(UiKit.label(e.text, 34, UiKit.CREAM)))
	var kinds: Dictionary = Tribe.today().get("kinds", {})  # rỗng (econ tắt) thì thẻ y như cũ
	var h := UiKit.row(20); body.add_child(h); var w := (panel.size.x - 104.0 - 20.0) * 0.5
	var pa: Dictionary = plan_of.call(a, Tribe.day(), "safe"); var pb: Dictionary = plan_of.call(b, Tribe.day(), "danger"); var tr := _trail(pa) != "" or _trail(pb) != ""  # hỏi đúng hàm mà lúc xuống đất dùng
	if not kinds.is_empty():
		_goal_way(h, w, "safe", a, Color("#5b7a35"), "" if same else String(a.name), pa); _goal_way(h, w, "danger", b, Color("#c9822b"), "" if same else String(b.name), pb)
		return
	_way(h, w, "safe", a, "An toàn", "boot", Color("#8fd36a"), Color("#5b7a35"), "" if same else String(a.name), pa, tr); _way(h, w, "danger", b, "Nguy hiểm", "boss", Color("#ff8a6c"), Color("#c9822b"), "" if same else String(b.name), pb, tr)

static func _trail(p: Dictionary) -> String: return String(p.id) if p.get("kind", "") == "trail" and Data.mounts.items.has(p.get("id", "")) else ""

func _way(h: Control, w: float, id: String, d: Dictionary, nm: String, ic: String, c: Color, go_c: Color, place: String, plan: Dictionary, tr: bool) -> void:
	var b := UiKit.card_button(false, func() -> void: close(); on_pick.call(id), 0); b.name = "way_" + id; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(b)
	var v := UiKit.col(10); v.position = Vector2(24, 26); v.size.x = w - 48.0; b.add_child(v); var i := UiKit.icon(ic, 150); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(i); v.add_child(UiKit.one(nm, 50, w - 48.0, c, UiKit.title))
	if place != "": v.add_child(UiKit.one(place, 34, w - 48.0, UiKit.CREAM, UiKit.bold))
	var g := UiKit.col(6); v.add_child(g); var foe := 0
	for q: Dictionary in d.clusters: foe += (q.enemies as Array).size()
	_line(g, "paw", "Quái", "%d+" % foe); _line(g, "bag", "Gỗ, đá", str(Tribe.loot_n(d))); _line(g, "chest", "Rương", "Có" if d.has("chest") else "Không", d.has("chest"))
	if tr: _prey(v, w - 48.0, id, plan)
	_go(b, v, go_c)
	if _trail(plan) != "": _moi(b, "D")  # luật cũ: chỉ thẻ có dấu chân mới có bài học

func _moi(b: Button, kind: String) -> void:  # loại lối vừa được dạy sáng nay thì thẻ mang "!", nằm gọn trong góc thẻ
	if int(Tribe.d().flags.get("tip:loi_" + kind, 0)) != Tribe.day(): return
	badge(b, "!", Vector2(-64, 8)); b.get_child(-1).name = "moi"

func _go(b: Button, v: Control, go_c: Color) -> void:  # nút "Đi" và chiều cao thẻ theo nội dung
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(go_c, 26, 0, UiKit.CREAM, 0)); p.custom_minimum_size.y = 100; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(p); p.add_child(UiKit.outlined(UiKit.label("Đi", 42, UiKit.CREAM, UiKit.bold, true), 10))
	v.minimum_size_changed.connect(func() -> void: b.custom_minimum_size.y = v.get_combined_minimum_size().y + 50.0); b.custom_minimum_size.y = v.get_combined_minimum_size().y + 50.0

# B4.3.2.4: thẻ theo loại mục tiêu. Độ khó là số đầu lâu (chuẩn 1, thêm quái 2), phần thưởng riêng từng loại, gỗ và đá hai số.
func _goal_way(h: Control, w: float, way: String, d: Dictionary, go_c: Color, place: String, plan: Dictionary) -> void:
	var t := Tribe.today(); var k: String = Tribe.kind_of(way); var mat: String = t.mat; var G: Dictionary = Data.poi.goal[k]; var iw := w - 48.0
	var b := UiKit.card_button(false, func() -> void: close(); on_pick.call(way), 0); b.name = "way_" + way; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(b)
	var v := UiKit.col(10); v.position = Vector2(24, 26); v.size.x = iw; b.add_child(v)
	var ic: String = {"D": "paw", "M": Data.RES_ICON[mat], "R": "chest", "A": "target"}[k]
	var i := UiKit.icon(ic, 150); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(i)
	var nm: String = {"D": "Dấu chân", "M": "Mạch gỗ" if mat == "wood" else "Mạch đá", "R": "Rương đồ", "A": "Đầu đàn lớn"}[k]
	var title := UiKit.one(nm, 50, iw, UiKit.AMBER, UiKit.title); title.name = "kind"; v.add_child(title)
	var sk := UiKit.row(6); sk.name = "risk"; sk.alignment = BoxContainer.ALIGNMENT_CENTER; v.add_child(sk)
	for n in (2 if float(G.foe) > 1.0 else 1): sk.add_child(UiKit.icon("boss", 56))
	if place != "": v.add_child(UiKit.one(place, 34, iw, UiKit.CREAM, UiKit.bold))
	var r := UiKit.row(12); r.name = "reward"; r.alignment = BoxContainer.ALIGNMENT_CENTER; r.custom_minimum_size.y = 112; v.add_child(r)
	match k:
		"D":
			var id := _trail(plan)
			if id != "":
				var m: Dictionary = Data.mounts.items[id]; var pic := UiKit.icon("lock", 104); pic.texture = Data.icon(plan.get("icon", m.icon)); pic.modulate = Color(0.16, 0.2, 0.22, 0.9); r.add_child(pic)  # bóng thú
				r.add_child(UiKit.one(m.name, 34, iw - 120.0, UiKit.CREAM, UiKit.bold, false))
		"M": _prize(r, Data.RES_ICON[mat], "Nhiều %s" % ("gỗ" if mat == "wood" else "đá"))
		"R":
			var slot: String = t.slot
			if slot != "": _prize(r, String(Data.gear_item(slot).icon), "×%d" % int(G.gear))
			_prize(r, Data.RES_ICON["gold"], "%d" % int(G.gold))
		"A": _prize(r, "core", "×%d" % int(G.core))
	var g := UiKit.col(6); v.add_child(g)
	_line(g, "wood", "Gỗ", str(int(Tribe._sum(d, "wood")))); _line(g, "stone", "Đá", str(int(Tribe._sum(d, "stone"))))
	_go(b, v, go_c); _moi(b, k)

func _prize(r: Control, ic: String, n: String) -> void:
	r.add_child(UiKit.icon(ic, 96)); r.add_child(UiKit.label(n, 38, UiKit.CREAM, UiKit.bold))

func _prey(v: Control, w: float, way: String, plan: Dictionary) -> void:  # lối có dấu chân hiện con thú hôm nay; lối kia chừa chỗ cho hai nút "Đi" ngang hàng
	var r := UiKit.row(12); r.custom_minimum_size.y = 104; v.add_child(r); var id := _trail(plan)
	if id == "": return
	r.name = "trail_" + way; var d: Dictionary = Data.mounts.items[id]; var i := UiKit.icon("lock", 104); i.texture = Data.icon(plan.get("icon", d.icon)); r.add_child(i)
	var t := UiKit.col(0); t.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(t); t.add_child(UiKit.label("Dấu chân", 28, UiKit.SOFT)); t.add_child(UiKit.one(d.name, 36, w - 120.0, UiKit.AMBER, UiKit.bold, false))

func _line(g: Control, ic: String, t: String, n: String, on: bool = true) -> void:
	var r := UiKit.row(12); g.add_child(r); r.add_child(UiKit.icon(ic, 52)); r.add_child(UiKit.label(t, 34, UiKit.SOFT)); r.add_child(UiKit.gap()); r.add_child(UiKit.label(n, 38, UiKit.CREAM if on else UiKit.SOFT, UiKit.bold))
	if not on: r.modulate.a = 0.55
