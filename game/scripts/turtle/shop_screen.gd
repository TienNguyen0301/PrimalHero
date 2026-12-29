class_name ShopScreen
extends Board
## Cửa hàng bốn quầy: Hôm nay, Rương, Trang trí, Nạp. Mọi thứ tăng sức mạnh đều kiếm được khi chơi; Nạp đang là bản mua thử, không trừ tiền.
const SUB := [["day", "Hôm nay"], ["chest", "Rương"], ["decor", "Trang trí"], ["pack", "Nạp"]]
static var sub: String = "day"
var watch: Callable    # xem quảng cáo nhận thưởng: (chỗ, việc làm sau đó)
var on_look: Callable
var _back := {}        # ô hàng đổi vừa mua ở màn này: số Vỏ Sò đã hoàn

func build() -> void:
	top_h = 104.0; frame("Cửa hàng", "shop", true, "shop"); var w := top.size.x
	for i in SUB.size():
		var q: Array = SUB[i]; var bw := (w - 30.0) / 4.0; var b := UiKit.tab_button(q[0] == sub, func() -> void: sub = q[0]; rebuild()); b.position = Vector2(i * (bw + 10.0), 0); b.size = Vector2(bw, 104); b.text = q[1] if q[0] != "pack" or bool(Data.shop.sell) else "Đổi"; b.add_theme_font_size_override("font_size", 38); b.name = "sub_" + q[0]; top.add_child(b)
		if q[0] == "day" and Progress.gift_ready(): badge(b, "!")
	match sub:
		"day": _day()
		"chest": _chests()
		"decor": _decor()
		"pack": _packs()

func _good(g: Container, ic: Texture2D, tier: int, nm: String, info: String, act: Control) -> void:  # thẻ hàng: hình lớn, tên, nút giá
	var c := hue(tier); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.card_skin(false, 24)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; g.add_child(p); var v := UiKit.col(6); p.add_child(v)
	var i := UiKit.icon("lock", 170); i.texture = ic; i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(i); v.add_child(UiKit.one(nm, 34, 256, c.lightened(0.25) if tier > 1 and tier != UiKit.WP + 1 else UiKit.CREAM, UiKit.bold)); var l := UiKit.one(info, 27, 256, UiKit.SOFT); l.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(l); act.custom_minimum_size = Vector2(0, 124); v.add_child(act)

func _price(cost: Dictionary, cb: Callable) -> Button:  # nút chỉ có hình tiền và số
	var b := UiKit.button("", cb, UiKit.AMBER); short(b, cost); var r := UiKit.row(8); r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); r.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(r)
	for k: String in cost: r.add_child(UiKit.icon(Data.RES_ICON[k], 60)); r.add_child(UiKit.outlined(UiKit.label(str(int(cost[k])), 42, UiKit.CREAM if Progress.have(k) >= int(cost[k]) else Color("#ffb0a2"), UiKit.bold)))
	UiKit.snug(b, r); return b
func _buy_btn(i: int, q: Dictionary) -> Button:
	var b := _price(q.cost, func() -> void: var ok := Progress.buy_deal(i); _back[i] = Progress.last_back; _ding(ok)); b.name = "doi_%d" % i; return b
func _off(t: String) -> Button: var b := UiKit.button(t, func() -> void: pass); b.disabled = true; b.add_theme_font_size_override("font_size", 34); return b
func _ding(ok: bool) -> void:
	Audio.sfx("ui_mua" if ok else "ui_khong_duoc", 0.8)
	if ok: Audio.buzz(20)
	rebuild()
static func bag_text(q: Dictionary) -> String: return ", ".join(q.keys().map(func(k: String) -> String: return "%d %s" % [int(q[k]), Data.RES_NAME[k]]))

func _day() -> void:
	var c := card(true, 24); body.add_child(c); var r := UiKit.row(22); c.add_child(r); r.add_child(UiKit.icon("ch_wood", 150)); var v := UiKit.col(0); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(v); v.add_child(UiKit.label("Quà mỗi ngày", 46, UiKit.CREAM, UiKit.title)); v.add_child(TasksScreen.gives(Progress.gift_now(), 60.0) if Progress.gift_ready() else UiKit.label("Mai có quà mới", 34, UiKit.AMBER, UiKit.bold))
	if Progress.gift_ready(): var b := UiKit.button("Nhận", func() -> void: Progress.take_gift(); _ding(true), UiKit.AMBER); b.custom_minimum_size = Vector2(250, 132); r.add_child(b)
	else: r.add_child(UiKit.icon("check", 100))
	head("Hàng đổi mỗi ngày"); var g := grid(3, 14); var l := Progress.deals(); var D: Dictionary = Data.shop.deal
	for i in l.size():
		var q: Dictionary = l[i]; var ic := Data.icon("wood"); var t := 1; var nm := ""; var info := ""
		match String(q.k):
			"wood", "stone": ic = Data.icon(q.k); nm = "%d %s" % [int(D[q.k].n), Data.RES_NAME[q.k]]; info = "Để xây nhà"
			"pack": ic = Data.icon("shell"); nm = "%d Vỏ Sò" % int(D.pack.n); info = "Để nâng cấp"; t = 2
			"sp": ic = Data.icon("levelup"); nm = "1 điểm kỹ năng"; info = "Nâng kỹ năng"; t = 2
			"weapon": var w := Progress.ready_weapon(); ic = Data.icon(Data.weapon(w).icon if w != "" else "core"); nm = Data.weapon(w).name if w != "" else "1 Lõi Thú"; info = "Vũ khí mới" if w != "" else "Chưa tới mốc mở"; t = 2
			_: var d := Data.gear_item(q.id); var up_n := int(D[q.k].n); var has_: bool = Progress.s.gear.has(q.id); ic = Data.icon(d.icon); nm = d.name; t = UiKit.WP + Progress.tier(q.id); var back := Progress.deal_back(q); info = "Cấp 10, hoàn %d Vỏ Sò" % back if back > 0 else "Lên cấp %d" % mini(10, Progress.sub_lv(q.id) + up_n) if has_ else "Món mới, cấp %d" % up_n
		if q.has("id") and (Progress.deal_sold(i) or Progress.deal_full(q)): info = "Hoàn %d Vỏ Sò" % _back[i] if _back.get(i, 0) > 0 else "Cấp %d" % Progress.sub_lv(q.id)  # mua rồi thì ghi kết quả, không đoán lại
		_good(g, ic, t, nm, info, _off("Đã mua") if Progress.deal_sold(i) else (_off("Đủ cấp 10") if Progress.deal_full(q) else _buy_btn(i, q)))

func _chests() -> void:
	for id: String in Data.shop.chests:
		var c: Dictionary = Data.shop.chests[id]; var k := card(id == "crystal", 26); body.add_child(k); var v := UiKit.col(14); k.add_child(v); var r := UiKit.row(24); v.add_child(r); r.add_child(UiKit.icon(c.icon, 250)); var t := UiKit.col(4); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; t.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(t); t.add_child(UiKit.label(c.name, 52, UiKit.CREAM, UiKit.title)); t.add_child(UiKit.label("%d trang bị" % int(c.n), 36, UiKit.AMBER, UiKit.bold))
		for i in 3:  # tỉ lệ in ngay trên thẻ
			if float(c.rates[i]) <= 0.0: continue
			var h := UiKit.row(10); t.add_child(h); h.add_child(UiKit.label("+%d cấp" % int(c.lv[i]), 34, hue(i + 1), UiKit.bold)); h.add_child(UiKit.gap()); h.add_child(UiKit.label("%d%%" % roundi(float(c.rates[i]) * 100), 36, hue(i + 1), UiKit.bold))
		var b := UiKit.row(16); v.add_child(b); var p := _price({"gold": int(c.gold)} if c.has("gold") else {"gem": int(c.gem)}, func() -> void: _open(id, false)) if Progress.chest_left(id) else _off("Mai mở tiếp"); p.custom_minimum_size = Vector2(0, 136); p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_child(p)
		if c.has("ad") and Tribe.ad_on("chest"):
			var ok := Tribe.ad_ok("chest"); var a := ad_button("Miễn phí", func() -> void: watch.call("chest", func() -> void: _open(id, true))) if ok else UiKit.button("Mai mở tiếp", func() -> void: pass); a.disabled = not ok; a.custom_minimum_size = Vector2(0, 136); a.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_child(a)
	note("Cấp dư đổi ra Vỏ Sò, không quá giá đã trả.")

func _open(id: String, free: bool) -> void:
	var l := Progress.open_chest(id, free)
	if l.is_empty(): _ding(false); return
	rebuild(); Audio.sfx("jingle_mo_khoa", 0.9); Audio.buzz(40); var best := 1
	for q: Dictionary in l: best = maxi(best, int(q.tier))
	var h := UiKit.row(16); h.alignment = BoxContainer.ALIGNMENT_CENTER
	for q: Dictionary in l:
		var c := hue(int(q.tier)); var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.k4(["slot_common", "slot_rare", "slot_epic"][int(q.tier) - 1], Vector2(40, 40), Vector2(26, 26))); p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.custom_minimum_size = Vector2(260, 0); h.add_child(p); var v := UiKit.col(4); p.add_child(v); var i := UiKit.icon(q.icon, 170); i.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(i); v.add_child(UiKit.one(q.name, 34, 206, c, UiKit.bold)); v.add_child(UiKit.label(q.sub, 28, UiKit.CREAM, null, true)); p.modulate.a = 0.0; p.create_tween().tween_property(p, "modulate:a", 1.0, 0.25).set_delay(0.2 * h.get_child_count())
	popup(Data.icon(Data.shop.chests[id].icon), best, "Mở %s" % String(Data.shop.chests[id].name).to_lower(), "Ra %d món" % l.size(), "Cấp vào thẳng món đang thấp nhất.", [], [h]); (h.get_parent().get_parent() as VBoxContainer).add_child(big_button("Nhận", shut_pop, UiKit.AMBER))

func _decor() -> void:
	for kind: String in Data.shop.decor:
		head(Data.shop.decor_name[kind]); var g := grid(3, 14)
		for id: String in Data.shop.decor[kind]:
			var own: bool = Progress.s.own.has(id); var on: bool = Progress.s.skin == id if kind == "skin" else Progress.s.look[kind] == id; var d: Dictionary = Data.skins.items[id] if kind == "skin" else Data.shop.looks[id]; var a: Control
			if own: a = UiKit.button("Bỏ ra" if on else "Dùng", func() -> void: _wear(kind, "" if on else id), UiKit.MOSS if on else UiKit.AMBER)
			else: a = _price({"gem": int(d.gem)}, func() -> void: _buy(kind, id)); a.name = "mua_" + id
			_good(g, Data.tex("art/skin_" + id) if kind == "skin" else Data.icon(d.icon), 3 if int(d.gem) >= 80 else 2, d.name, "Đang dùng" if on else ("Đã có" if own else "Chỉ đổi vẻ ngoài"), a)
func _buy(kind: String, id: String) -> void:
	if Progress.buy_look(id): _wear(kind, id)
	else: warn(Progress.NOT_SAVED, find_child("mua_" + id, true, false))  # thiếu Ngọc thì nút đã khoá sẵn
func _wear(kind: String, id: String) -> void:
	Progress.set_look(kind, id)
	if on_look.is_valid(): on_look.call()
	_ding(true)

static func vnd(n: int) -> String: return "%d.%03dđ" % [n / 1000, n % 1000]
func _packs() -> void:
	for q: Dictionary in (Data.shop.packs if bool(Data.shop.sell) else []):
		var had: bool = q.get("once", false) and Progress.pack_done(q.id); var c := card(false, 22); body.add_child(c); var r := UiKit.row(22); c.add_child(r); r.add_child(UiKit.icon(q.icon, 160)); var v := UiKit.col(0); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(v); v.add_child(UiKit.label(q.name, 44, UiKit.CREAM, UiKit.title)); v.add_child(UiKit.wrap(UiKit.label(q.text, 31, UiKit.SOFT)))
		var b := UiKit.button("Đã mua" if had else vnd(int(q.vnd)), func() -> void: _pay(q), UiKit.AMBER); b.disabled = had; b.custom_minimum_size = Vector2(290, 132); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(b)
	var c := card(false, 22); body.add_child(c); var r := UiKit.row(22); c.add_child(r); r.add_child(UiKit.icon("shell", 160)); var v := UiKit.col(0); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(v); v.add_child(UiKit.label("Đổi Vỏ Sò", 44, UiKit.CREAM, UiKit.title)); v.add_child(UiKit.label("%d Vỏ Sò" % int(Data.shop.swap.gold), 31, UiKit.SOFT))
	var x := _price({"gem": int(Data.shop.swap.gem)}, func() -> void: _ding(Progress.swap_gem())); x.custom_minimum_size = Vector2(290, 132); x.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(x)
func _pay(q: Dictionary) -> void:
	if not await Services.purchase(q.id): _ding(false); return
	_ding(Progress.buy_pack(q)); popup(Data.icon(q.icon), 3, q.name, "Đã nhận, không trừ tiền", q.text, [], [big_button("Xong", shut_pop, UiKit.AMBER)])
