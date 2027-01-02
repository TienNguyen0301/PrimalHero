class_name EvolveScreen
extends Board
## Tiến hoá vũ khí ở bàn chế tạo: món đang có, món sẽ thành, tám bậc của loại đó, và sáu loại để chọn. Chưa đủ cấp 10 thì nâng cấp luôn tại đây.
var pick: String = ""

func build() -> void:
	tiers = true; if pick == "": pick = _first()
	coins = ["gold", "core"]; frame("Tiến hoá vũ khí", "evolve", false); pop_x(close); var w := panel.size.x - 104.0; var s := 250.0; var own: bool = Progress.s.weapons.has(pick); var t := Progress.tier(pick); var lv := Progress.sub_lv(pick); var last := t == 8; var d := Data.fam_at(pick, t)
	var r := UiKit.row(26); r.name = "o"; r.alignment = BoxContainer.ALIGNMENT_CENTER; body.add_child(r); var a := tile(Data.icon(d.icon), UiKit.WP + t, lv if own else 0, false, own, false, Callable(), s); a.name = "nay"; a.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.add_child(a)
	if not last: var n := Data.fam_at(pick, t + 1); var ar := UiKit.label("›", 120, UiKit.AMBER, UiKit.title, true); ar.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(ar); var b := tile(Data.icon(n.icon), UiKit.WP + t + 1, 1, false, true, false, Callable(), s); b.name = "sau"; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.add_child(b)
	var see := Data.fam_at(pick, mini(8, t + 1)); var v := UiKit.col(0); body.add_child(v); v.add_child(UiKit.label("%s · Bậc %d" % [see.name, int(see.tier)], 46, hue(UiKit.WP + int(see.tier)), UiKit.title, true)); var tx := UiKit.wrap(UiKit.label(see.desc, 33, UiKit.CREAM, null, true)); tx.custom_minimum_size.y = 88; v.add_child(tx)
	body.add_child(_act(own, last, lv))
	var st := UiKit.row(8); st.name = "tam_bac"; st.alignment = BoxContainer.ALIGNMENT_CENTER; body.add_child(st); var cs := (w - 56.0) / 8.0
	for i in range(1, 9): var q := tile(Data.icon("wp_%s_%d" % [pick, i]), UiKit.WP + i, 0, own and i == t, own and i <= t, false, Callable(), cs); q.mouse_filter = Control.MOUSE_FILTER_IGNORE; st.add_child(q)
	head("Chọn loại vũ khí"); var g := grid(6, 12)
	for id: String in Data.weapons.fam_order:
		var has: bool = Progress.s.weapons.has(id); var q := tile(Data.icon(Data.weapon(id).icon), UiKit.WP + Progress.tier(id), Progress.sub_lv(id) if has else 0, id == pick, has, Progress.can_up("weapon", id), _choose.bind(id), (w - 60.0) / 6.0); q.name = "loai_" + id; g.add_child(q)

func _act(own: bool, last: bool, lv: int) -> Button:
	if not own: return block(big_button("Chưa có loại này", Callable()), Progress.weapon_need(pick) if not Progress.weapon_open(pick) else "Hạ đầu đàn hoặc mở rương ngoài rừng để tìm")
	if Progress.at_edge(pick): return evolve_button(pick, _evolve)
	var c := Progress.up_cost("weapon", pick)
	return big_button("Đã tới bậc cao nhất" if last else "Cấp tối đa", Callable(), UiKit.MOSS, true) if c.is_empty() else pay_button("Nâng lên cấp %d/%d" % [lv + 1, int(Progress.rule().step)], c, _level)
func _first() -> String:  # món tiến hoá được ngay, rồi tới món ở ô chính
	for id: String in Data.weapons.fam_order:
		if Progress.at_edge(id) and Progress.evolve_wait(id) == "": return id
	return Progress.main_weapon() if Progress.main_weapon() != "" else "sling"
func _choose(id: String) -> void: pick = id; rebuild()
func _level() -> void:
	if Progress.level_item("weapon", pick): Audio.sfx("jingle_mo_khoa", 0.6); Audio.buzz(20); rebuild()
func _evolve() -> void:
	if not Progress.evolve(pick): return
	Audio.sfx("ren_xong", 1.0, 0.0); Audio.sfx("jingle_mo_khoa", 0.8); Audio.buzz(40); rebuild()
	var c: Control = body.get_node("o/nay"); c.pivot_offset = Vector2(125, 125); c.scale = Vector2(0.4, 0.4); c.create_tween().tween_property(c, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
