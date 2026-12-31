class_name KitScreen
extends Board
## Màn Nhân vật của chế độ Lưng Rùa: hero 3D đứng giữa, ô vũ khí và kỹ năng của vũ khí chính bên trái, ô trang bị bên phải, thú cưỡi bên dưới, túi đồ chia ô ở nửa dưới.
const SUB := [["wp", "Vũ khí"], ["gear", "Trang bị"], ["mount", "Thú"], ["skin", "Skin"]]
const LEFT := [["stone", "Chính", "wp_sling_1"], ["b1", "Phụ 1", "wp_spear_1"], ["b2", "Phụ 2", "wp_rang_1"], ["skill", "Kỹ năng", "skill"]]
const RIGHT := [["hat", "Mũ", "gr_hat_1"], ["body", "Áo", "gr_armor_1"], ["boots", "Giày", "gr_boots_1"], ["neck", "Vòng cổ", "gr_charm_1"]]
const S := 152.0
static var sub: String = "wp"
var pick: String = ""  # ô đang chọn thì túi chỉ hiện loại đó
var _pw: int = -1

static func moi_thu() -> bool: return int(Tribe.d().flags.get("tip:loi_D", 0)) == Tribe.day() and not Tribe.d().flags.has("tip:theo_xem")  # sáng vừa được dạy dấu chân, chưa mở tab Thú
func build() -> void:
	Progress.s.news = 0; wallet = false; top_h = 948.0; frame("Nhân vật", "hero", true, "hero"); var w := top.size.x; panel_at(Rect2(0, 0, w, 662), UiKit.k4("stage_hero")); var rm := Rect2(S + 26, 0, w - S * 2 - 52, 500)
	_hero(rm)
	for i in 4: _slot(LEFT[i], Vector2(14, 14 + i * (S + 9)), false); _slot(RIGHT[i], Vector2(w - S - 14, 14 + i * (S + 9)), true)
	var hd: Dictionary = Tribe.hero_def(); text_at(Rect2(S + 24, 12, w - S * 2 - 48, 58), "%s · Cấp %d" % [hd.name, int(Progress.s.level)], 40, UiKit.CREAM, UiKit.title); var pw := Progress.power()
	var px := (w - 208.0) * 0.5; panel_at(Rect2(px, 532, 208, 80), UiKit.box(Color(UiKit.INK, 0.86), 26, 0, UiKit.CREAM, 0)); var pi := UiKit.icon("hero", 66); pi.position = Vector2(px + 10, 539); pi.size = Vector2(66, 66); top.add_child(pi); var pl := text_at(Rect2(px + 80, 532, 122, 80), TurtleHud._short(pw), 42, UiKit.AMBER, UiKit.title); pl.name = "power"  # lực chiến: hình hai vũ khí và số
	if _pw >= 0 and pw != _pw: _float(pw - _pw)
	_pw = pw
	var mi := Progress.mount_id(); var mt: Dictionary = Data.mounts.items.get(mi, {}); var m := tile(Data.icon(mt.get("icon", "mt_boar")), (UiKit.WP + int(mt.tier) if mi != "" else 0), Progress.mount_lv() if mi != "" else 0, pick == "mount", mi != "", mi != "" and Progress.can_up("mount", mi), func() -> void: _tap("mount", mi), S, "" if mi != "" else "Thú cưỡi"); m.position = Vector2(S + 32, 496); m.size = Vector2(S, S); top.add_child(m)
	var best := UiKit.button("Mặc tốt nhất", func() -> void: Progress.best_all(); Audio.sfx("len_do", 0.9, 0.0); rebuild(), UiKit.AMBER); best.name = "best"; best.custom_minimum_size = Vector2.ZERO
	for k: Array in [["normal", 0.0], ["hover", 0.06], ["pressed", -0.12]]: best.add_theme_stylebox_override(k[0], UiKit.box(Color("#c9822b").lightened(maxf(0.0, k[1])).darkened(maxf(0.0, -k[1])), 26, 0, UiKit.CREAM, 0))  # nút phẳng, gọn, nằm dưới hàng tab
	best.add_theme_font_size_override("font_size", 34); best.position = Vector2(w - 270.0, 862); best.size = Vector2(270, 80); top.add_child(best)
	var st := [["heart", str(Progress.max_hp())], ["shield", str(int(Progress.armor()))], ["target", "%d%%" % roundi(Progress.crit() * 100)], ["hit", "+%d%%" % roundi((Progress.up("dmg") + Progress.gear_sum("dmg")) * 100)], ["cooldown", "+%d%%" % roundi((Progress.up("rate") + Progress.gear_sum("rate")) * 100)], ["boot", UiKit.dec(Progress.move_speed())]]
	panel_at(Rect2(0, 672, w, 66), UiKit.box(UiKit.INK, 24, 0, UiKit.CREAM, 0))  # một dải chung cho sáu chỉ số
	for i in st.size():
		var bw := (w - 50.0) / 6.0; var x := i * (bw + 10.0); var ic := UiKit.icon(st[i][0], 48); ic.position = Vector2(x + 8, 681); ic.size = Vector2(48, 48); top.add_child(ic); text_at(Rect2(x + 52, 672, bw - 70, 66), st[i][1], 29)
	var moi := moi_thu()
	if moi and sub == "mount": Tribe.d().flags["tip:theo_xem"] = true; moi = false  # xuống đĩa cùng mốc sáng kế, không thêm điểm ghi giữa ngày
	for i in SUB.size():
		var q: Array = SUB[i]; var bw := (w - 30.0) / 4.0; var b := UiKit.tab_button(q[0] == sub, func() -> void: _to(q[0])); b.position = Vector2(i * (bw + 10.0), 748); b.size = Vector2(bw, 100); b.text = q[1]; b.add_theme_font_size_override("font_size", 34); b.name = "sub_" + q[0]; top.add_child(b)
		if q[0] == "wp" and int(Progress.s.sp) > 0: badge(b, str(int(Progress.s.sp)))
		if q[0] == "mount" and moi: badge(b, "!"); b.get_child(-1).name = "theo_moi"
	if B4x.on("traits") and sub == "wp": _trait_row()
	match sub:
		"wp": _weapons()
		"gear": _gears()
		"mount": _mounts()
		"skin": _skins()

## Ba ô thẻ nét đang mang: chạm để đổi, chỉ đổi được khi đang ở làng ban ngày.
var can_trait: bool = false
func _trait_row() -> void:
	if (Traits.st().own as Array).is_empty(): return
	var r := UiKit.row(12); r.name = "traits"; body.add_child(r); var on: Array = Traits.st().on
	for i in Traits.MAX:
		var id: String = on[i] if i < on.size() else ""; var d := Traits.def(id)
		var b := UiKit.card_button(false, _trait_tap.bind(i), 170); b.name = "trait_slot_%d" % i; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(b)
		var v := UiKit.col(0); v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); v.offset_top = 8; v.offset_bottom = -8; v.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(v)
		var ic := UiKit.icon(String(d.get("icon", "lock")), 92); ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; if id == "": ic.modulate = Color(1, 1, 1, 0.35)
		v.add_child(ic); v.add_child(UiKit.one(String(d.get("name", "Trống")), 30, (top.size.x - 40.0) / 3.0 - 30.0, UiKit.CREAM if id != "" else UiKit.SOFT, UiKit.bold))
func _trait_tap(i: int) -> void:
	var on: Array = Traits.st().on; var cur: String = on[i] if i < on.size() else ""; var A: Array = []; var L: Array = []
	if not can_trait: popup(Data.icon("lock"), 0, "Thẻ nét", "", "Về làng ban ngày rồi đổi.", L, A); return
	for id: String in Traits.st().own:
		if id in on: continue
		var b := big_button(String(Traits.def(id).name), _trait_put.bind(i, id), UiKit.MOSS); b.name = "put_" + id; A.append(b)
	if cur != "": var off := big_button("Cất", _trait_put.bind(i, ""), UiKit.RED); off.name = "put_off"; A.append(off)
	var mid: Control = null
	if A.size() > 2:  # quá hai nút thì xếp dọc trong thân thẻ
		mid = UiKit.col(12)
		for b: Button in A: mid.add_child(b)
		A = []
	popup(Data.icon(String(Traits.def(cur).get("icon", "lock"))), 0, String(Traits.def(cur).get("name", "Ô trống")), "Thẻ nét", String(Traits.def(cur).get("desc", "Chọn một thẻ đã học.")), L, A, mid)
func _trait_put(i: int, id: String) -> void:
	var on: Array = Traits.st().on.duplicate()
	if i < on.size(): on[i] = id
	else: on.append(id)
	Traits.wear(on); Audio.sfx("len_do", 0.9, 0.0); rebuild()

func _to(q: String) -> void:  # bấm lại tab đang mở thì không làm gì
	if sub == q and pick == "": return
	sub = q; pick = ""; (body.get_parent() as ScrollContainer).scroll_vertical = 0; rebuild()

func _float(d: int) -> void:
	var l := text_at(Rect2((top.size.x - 220.0) * 0.5, 452, 220, 56), "%s%d" % ["+" if d > 0 else "", d], 44, Color("#8ef06a") if d > 0 else Color("#ff9a8c"), UiKit.title); var t := l.create_tween().set_parallel(); t.tween_property(l, "position:y", 404.0, 1.1); t.tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.8)

func _slot(q: Array, at_: Vector2, gear: bool) -> void:
	var sk: bool = q[0] == "skill"; var id: String = Progress.worn(q[0]) if gear else (Progress.main_weapon() if sk else String(Progress.s.load[q[0]])); var kind := "gear" if gear else "weapon"; var tier := 0; var lv := 0; var ic: String = q[2]
	if id != "":
		var d: Dictionary = Data.gear_item(id) if gear else Data.weapon(id); ic = Data.skills.items[d.skill].icon if sk else d.icon; tier = UiKit.WP + int(d.get("tier", 1)); lv = Progress.skill_lv(d.skill) if sk else int(Progress.up_of(kind, id)[0])  # ô kỹ năng mang màu bậc của vũ khí chính
	var b := tile(Data.icon(ic), tier, lv, pick == q[0], id != "", _sk_up(id) if sk else Progress.can_up(kind, id), func() -> void: _tap(q[0], id), S, "" if id != "" else q[1]); b.position = at_; b.size = Vector2(S, S); b.name = "slot_" + q[0]; top.add_child(b)

func _tap(slot: String, id: String) -> void:  # ô vũ khí, kỹ năng, trang bị: hiện thẻ ngay; ô thú: chạm lần hai mới xem
	var wp := slot in ["stone", "b1", "b2", "skill"]; var gr: bool = Data.is_gear(slot)
	if slot == "mount" and pick == slot and id != "": _info(slot, id); return
	pick = "stone" if slot == "skill" else slot; sub = "mount" if slot == "mount" else ("wp" if wp else "gear"); rebuild()
	if wp and id != "": _info("wp", id)
	if gr: _info("gear", slot)  # ô đang trống cũng mở thẻ: mặc lại, hoặc xem cách có

func _hero(r: Rect2) -> void:
	if keep_stage(str([Tribe.hunter() if Tribe.on("swap") else "roc", Dress.key(), Progress.s.skin, Progress.s.equipped.slice(0, 1).map(func(q: String) -> String: return Progress.weapon_model(q) if q != "" else ""), Progress.mount_id() if sub == "mount" else ""])): return
	var vp := stage3d(r, Vector3(0, 1.42, 5.25), -3.0, 31.0); vp.name = "hero"; _pivot.rotation.y = 0.3; var h := Tribe.hunter() if Tribe.on("swap") else "roc"
	var m: Node3D = Data.model("heroes", "hero_" + h).instantiate(); _pivot.add_child(m); var mats := Toon.calm(Toon.apply(m, true)); var base := [mats[0].get_shader_parameter("tex"), mats[0].get_shader_parameter("glow")]; var own: Array[ShaderMaterial] = mats.duplicate()
	Dress.gear(m, Dress.ids(), mats, h)
	if h == "roc": Dress.skin(own, Progress.s.skin, base)
	var ap := Toon.anim(m); Toon.loops(ap, ["Idle"]); ap.play("Idle")
	var held := Held.rig(m); held.carry(Progress.s.equipped.slice(0, 1)); held.demo = 0.0
	if sub == "mount" and Progress.mount_id() != "":  # xem dáng ngồi trên thú
		var id := Progress.mount_id(); var sit := SitPose.put(m); sit.active = true; var y := float(Data.mounts.items[id].seat) - sit.drop; m.position.y = y; var mt := Mounts.make(id); m.add_child(mt); mt.position = Vector3(0, -y, float(Data.mounts.items[id].back)); _pivot.scale = Vector3.ONE * 0.72; _pivot.rotation.y = 0.75
func _process(_dt: float) -> void:
	if _pivot and is_instance_valid(_pivot) and not _drag: _pivot.rotation.y = (0.75 if sub == "mount" else 0.3) + sin(Time.get_ticks_msec() * 0.0006) * 0.45

func _put(g: GridContainer, b: Button) -> void: g.add_child(b)
func _cs() -> float: return (top.size.x - 48.0) / 5.0

func _weapons() -> void:
	var g := grid(5)  # sáu loại, món nào cũng lắp được ô chính lẫn ô phụ
	for id: String in Data.weapons.fam_order:
		var d := Data.weapon(id); var own: bool = Progress.s.weapons.has(id); var b := tile(Data.icon(d.icon), UiKit.WP + int(d.tier), Progress.sub_lv(id) if own else 0, Progress.s.equipped.has(id), own, Progress.can_up("weapon", id) or _sk_up(id), func() -> void: _info("wp", id), _cs()); b.name = "wp_" + id; _put(g, b)
	var nx := Progress.next_weapon()
	if nx != "":  # mục tiêu kế tiếp, lúc nào cũng thấy
		var l := UiKit.wrap(UiKit.label("Vũ khí kế tiếp: %s. %s" % [Progress.kind_name(nx), Progress.weapon_need(nx)], 30, UiKit.SOFT, null, true)); l.name = "vk_ke"; body.add_child(l)

func _gears() -> void:
	var g := grid(5)  # bốn ô, mỗi ô một món lớn dần như vũ khí
	for id: String in Data.gear.slots:
		var d := Data.gear_item(id); var own: bool = Progress.s.gear.has(id); var b := tile(Data.icon(d.icon), UiKit.WP + int(d.tier), Progress.sub_lv(id) if own else 0, Progress.worn(id) == id, own, Progress.can_up("gear", id), func() -> void: _info("gear", id), _cs()); b.name = "gr_" + id; _put(g, b)

func _mounts() -> void:
	var hn := Progress.trail_today(); var mai := Progress.trail_next()  # công tắc dấu chân tắt thì cả hai đều rỗng
	if hn != "" or mai != "": _trail_strip(hn, mai)
	var g := grid(5)
	for id: String in Data.mounts.items:
		var d: Dictionary = Data.mounts.items[id]; var own: bool = id in Tribe.mounts(); var b := tile(Data.icon(d.icon), UiKit.WP + int(d.tier), Progress.mount_lv() if own else 0, Progress.mount_id() == id, own, own and Progress.can_up("mount", id), func() -> void: _info("mount", id), _cs()); _put(g, b)
		if own and Progress.s.seen.has("new:" + id): badge(b, "!")  # thú mới về, chưa xem thẻ
		if id == mai or id == hn: _paw(b, id, id == mai)

func _trail_strip(hn: String, mai: String) -> void:  # con đang theo dấu; đổi con thì tách rõ hôm nay và ngày mai
	var p := PanelContainer.new(); p.name = "theo_dau"; p.add_theme_stylebox_override("panel", UiKit.box(UiKit.INK, 26, 0, UiKit.CREAM, 14)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; body.add_child(p); var r := UiKit.row(20); p.add_child(r)
	var l: Array = [["Đang theo dấu", mai]] if hn == mai else [["Hôm nay", hn], ["Ngày mai", mai]].filter(func(q: Array) -> bool: return q[1] != "")
	for q: Array in l:
		var h := UiKit.row(12); h.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(h); var d: Dictionary = Data.mounts.items[q[1]]; var i := UiKit.icon("lock", 100); i.texture = Data.icon(d.icon); h.add_child(i)
		var v := UiKit.col(0); v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v); v.add_child(UiKit.label(q[0], 30, UiKit.SOFT, UiKit.bold)); v.add_child(UiKit.one(d.name, 40, 340.0, UiKit.CREAM, UiKit.bold, false))

func _paw(b: Control, id: String, next: bool) -> void:  # dấu chân trên ô: con theo từ mai rõ, con chỉ còn hôm nay thì mờ
	var i := UiKit.icon("paw", 58); i.name = "dau_" + id; i.position = Vector2(6, 6); i.size = Vector2(58, 58); i.modulate.a = 1.0 if next else 0.5; b.add_child(i)

func _skins() -> void:
	var g := grid(4)
	for id: String in Data.skins.items:
		var d: Dictionary = Data.skins.items[id]; var own := Progress.skin_open(id); _put(g, tile(Data.tex("art/skin_" + id), 2 if not d.has("gem") else 3, 0, Progress.s.skin == id, own, false, func() -> void: _info("skin", id), (top.size.x - 36.0) / 4.0, d.name))

const STAT := [["armor", "Giáp", 1, ""], ["hp", "Máu", 1, ""], ["crit", "Chí mạng", 100, "%"], ["dmg", "Sát thương", 100, "%"], ["rate", "Tốc độ đánh", 100, "%"], ["speed", "Chạy nhanh", 100, "%"], ["magnet", "Tầm hút đồ", 1, " m"]]
func _info(slot: String, id: String) -> void:
	var L: Array = []; var A: Array = []; var good := Color("#8ef06a"); var bad := Color("#ff9a8c")
	if slot == "skin":
		var d: Dictionary = Data.skins.items[id]; var own := Progress.skin_open(id)
		var on: bool = Progress.s.skin == id; var bare := on and id == "base"
		if own: A.append(big_button("Đang mặc" if bare else ("Tháo ra" if on else "Mặc"), func() -> void: Progress.skin_pick("base" if on else id); Audio.sfx("ui_mua"); rebuild(), UiKit.RED if on and not bare else UiKit.MOSS, bare))
		elif d.has("gem"): A.append(pay_button("Mua", {"gem": int(d.gem)}, _buy_skin.bind(id))); A[-1].name = "mua_" + id
		popup(Data.tex("art/skin_" + id), 3 if d.has("gem") else 2, d.name, "Đã có" if own else "Chưa có", "Chỉ đổi vẻ ngoài." if own or d.has("gem") else _skin_how(d), L, A); return
	if slot == "mount":
		var d: Dictionary = Data.mounts.items[id]; var own: bool = id in Tribe.mounts(); var lv := Progress.mount_lv(); Progress.s.seen.erase("new:" + id); var k := 1.0 + float(Data.mounts.dmg_per) * (lv - 1); L = [["Chạy nhanh hơn", "%d%%" % roundi((float(d.speed) + float(Data.mounts.speed_per) * (lv - 1) - 1.0) * 100), UiKit.CREAM], ["Mỗi cú húc", str(roundi((float(d.dmg) + float(d.per) * int(Progress.s.level)) * k)), UiKit.CREAM]]
		if float(d.armor) > 0.0: L.append(["Giáp lúc cưỡi", "+%d" % roundi(float(d.armor) * k), UiKit.CREAM])
		if own: L.append(["Cấp thú", "Dùng chung cả đàn", UiKit.CREAM])
		if not own and Tribe.by_trail(id) and bool(Data.poi.on.trail): _follow(A, id)
		if own: A.append(big_button("Cho nghỉ" if Progress.mount_id() == id else "Cưỡi", func() -> void: Progress.ride("off" if Progress.mount_id() == id else id); Audio.sfx("ui_mua"); rebuild(), UiKit.RED if Progress.mount_id() == id else UiKit.MOSS)); _up(A, "mount", id)
		popup(Data.icon(d.icon), UiKit.WP + int(d.tier), d.name, "Bậc %d · Cấp %d/%d" % [int(d.tier), lv, int(Data.mounts.max)] if own else "Bậc %d · Chưa có" % int(d.tier), String(d.desc) + ("" if own else "\nCách có: " + Tribe.mount_how(id)), L, A); return
	if slot == "wp" or slot in ["stone", "b1", "b2"]:
		var d := Data.weapon(id); var own: bool = Progress.s.weapons.has(id); var to: String = pick if pick in ["stone", "b1", "b2"] else ""; var cur: String = Progress.s.load.get(to, ""); var dm := float(d.base_damage) * Progress.weapon_mult(id); L.append(["Sát thương mỗi phát", str(roundi(dm)), UiKit.CREAM])
		if cur != "" and cur != id: var diff := roundi(dm - float(Data.weapon(cur).base_damage) * Progress.weapon_mult(cur)); L[0][1] += "  (%s%d so với %s)" % ["+" if diff >= 0 else "", diff, String(Data.weapon(cur).name).to_lower()]; L[0][2] = good if diff >= 0 else bad
		L.append(["Mỗi phát cách nhau", "%s giây" % UiKit.dec(Progress.weapon_cd(id)), UiKit.CREAM]); var on: bool = Progress.s.equipped.has(id) if to == "" else cur == id
		if own: A.append(big_button("Tháo ra" if on else "Mang", func() -> void: (Progress.uncarry(id) if on else (Progress.carry(id) if to == "" else Progress.carry_at(to, id))); Audio.sfx("ui_mua" if on else "len_do", 0.9, 0.0); rebuild(), UiKit.RED if on else UiKit.MOSS))
		if own:
			if to == "" and Progress.main_weapon() != id: A.append(big_button("Cầm chính", func() -> void: Progress.carry_at("stone", id); Audio.sfx("len_do", 0.9, 0.0); rebuild(); _quiet = true; _info("wp", id), UiKit.MOSS))
			_up(A, "weapon", id)
			if A.size() > 2:
				for i in 3: var b: Button = A[i]; b.custom_minimum_size.x = [212, 264, 276][i]; b.size_flags_stretch_ratio = 0.01; b.add_theme_font_size_override("font_size", 32)  # ba nút một hàng: chia theo độ dài chữ, nút có giá rộng nhất
		L.append(["Nội tại", d.ptext, UiKit.CREAM])
		popup(Data.icon(d.icon), UiKit.WP + int(d.tier), d.name, "Bậc %d · Cấp %d/%d" % [int(d.tier), Progress.sub_lv(id), int(Progress.rule().step)] if own else "Chưa có", String(d.desc) + ("" if own else "\nCách có: " + _weapon_how(id)), L, A, _skill_box(id, own)); return
	var d := Data.gear_item(id); var own: bool = Progress.s.gear.has(id); var on := Progress.worn(id) == id; var lv := int(Progress.s.gear.get(id, 1)); var full_ := lv >= 8 * int(Progress.rule().step)
	for q: Array in STAT:
		if not d.stats.has(q[0]): continue
		var a := Progress.gear_val(id, q[0], lv) * int(q[2]); var b := Progress.gear_val(id, q[0], mini(lv + 1, 80)) * int(q[2]); var f := func(x: float) -> String: return (str(roundi(x)) if q[0] == "hp" else UiKit.dec(x)) + String(q[3])  # máu tính tròn
		L.append([q[1], "+" + f.call(a) + ("  › " + f.call(b) if own and not full_ else ""), UiKit.CREAM])
	if own: A.append(big_button("Tháo ra" if on else "Mặc", func() -> void: (Progress.unwear(id) if on else Progress.wear(id)); Audio.sfx("ui_mua" if on else "len_do", 0.9, 0.0); rebuild(), UiKit.RED if on else UiKit.MOSS)); _up(A, "gear", id)
	popup(Data.icon(d.icon), UiKit.WP + int(d.tier), d.name, "Bậc %d · Cấp %d/%d" % [int(d.tier), Progress.sub_lv(id), int(Progress.rule().step)] if own else "Chưa có", "%s. %s" % [Data.gear.slots[id], ("Đã tối đa" if full_ else ("Đủ cấp 10, tiến hoá để lên bậc %d" % (int(d.tier) + 1) if Progress.at_edge(id) else "Nhặt trùng thì lên cấp miễn phí"))] if own else "Cách có: quái, rương, đầu đàn rơi ra, hoặc mua ở cửa hàng", L, A)

func _sk_up(w: String) -> bool: return w != "" and int(Progress.s.sp) > 0 and Progress.s.weapons.has(w) and Progress.skill_lv(Data.weapons.fam[w].skill) < int(Data.skills.max)
func _skill_box(w: String, own: bool) -> Control:  # khối kỹ năng nằm trong thẻ vũ khí, nâng ngay tại chỗ
	var id: String = Data.weapons.fam[w].skill; var d: Dictionary = Data.skills.items[id]; var lv := Progress.skill_lv(id); var top_lv := int(Data.skills.max); var n := maxi(0, lv - 1); var sp := int(Progress.s.sp)
	var p := PanelContainer.new(); p.name = "ky_nang"; p.add_theme_stylebox_override("panel", UiKit.box(UiKit.INK.lerp(hue(UiKit.WP + Progress.tier(w)), 0.16), 28, 0, UiKit.CREAM, 20)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; var v := UiKit.col(10); p.add_child(v); var r := UiKit.row(20); v.add_child(r)
	var ic := UiKit.icon("lock", 132); ic.texture = Data.icon(d.icon); ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(ic); var t := UiKit.col(0); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; t.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(t)
	t.add_child(UiKit.wrap(UiKit.label(d.name, 40, UiKit.CREAM, UiKit.title))); t.add_child(UiKit.label("Kỹ năng" if not own else "Kỹ năng · Cấp %d/%d" % [lv, top_lv], 30, UiKit.SOFT, UiKit.bold)); v.add_child(UiKit.label("Sát thương %d · Hồi lại %s giây" % [roundi(float(d.damage) * _skill_k(id) * (1.0 + float(Data.skills.per) * n)), UiKit.dec(float(d.cooldown) * (1.0 - float(Data.skills.cd_per) * n))], 30, UiKit.CREAM, UiKit.bold))
	if own:
		var b := big_button("Tối đa" if lv >= top_lv else "Nâng", func() -> void: _done(Progress.skill_buy(id)); _quiet = true; _info("wp", w), UiKit.AMBER, lv >= top_lv); b.name = "nang_kn"; b.custom_minimum_size = Vector2(212, 112); b.add_theme_font_size_override("font_size", 38); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if lv < top_lv: b = block(b, "Hết điểm kỹ năng. Giữ làng qua một đêm được 1 điểm") if sp <= 0 else b
		r.add_child(b)
		if sp > 0 and lv < top_lv: badge(b, str(sp))
	v.add_child(UiKit.wrap(UiKit.label(String(d.desc) + (". Đang dùng" if Progress.main_weapon() == w else ". Cầm chính thì tự tung"), 29, UiKit.SOFT))); return p
func _follow(A: Array, id: String) -> void:  # chưa đủ điều kiện thì nút vẫn bấm được, báo còn thiếu gì
	if Progress.trail_next() == id: A.append(big_button("Đang theo dấu", func() -> void: pass, UiKit.MOSS, true)); return
	var b := big_button("Theo dấu", func() -> void: _done(Progress.trail_set(id))); var why := Tribe.mount_lack(id); A.append(b if why == "" else block(b, why))
func _up(A: Array, kind: String, id: String) -> void:
	if kind in ["weapon", "gear"] and Progress.at_edge(id): A.append(evolve_button(id, func() -> void: _done(Progress.evolve(id)); _info("wp" if kind == "weapon" else kind, id))); return
	var c := Progress.up_cost(kind, id); A.append(big_button("Cấp tối đa", func() -> void: pass, UiKit.AMBER, true) if c.is_empty() else pay_button("Nâng cấp", c, func() -> void: _done(Progress.level_item(kind, id)); _quiet = true; _info("wp" if kind == "weapon" else kind, id)))
func _buy_skin(id: String) -> void:
	if not Progress.buy_look(id): warn(Progress.NOT_SAVED, find_child("mua_" + id, true, false)); return
	_done(true); Progress.skin_pick(id); rebuild()
func _done(ok: bool) -> void:
	Audio.sfx("jingle_mo_khoa" if ok else "ui_khong_duoc", 0.7)
	if ok: Audio.buzz(20)
	rebuild()

func _weapon_how(id: String) -> String:  # điều kiện còn thiếu, lấy từ mốc mở (fam_rule.unlock)
	if not Progress.weapon_open(id): return Progress.weapon_need(id)
	return "Xây bàn chế tạo, hoặc hạ đầu đàn, mở rương" if id == "spear" else "Sáng mai dân làng trao, hoặc hạ đầu đàn, mở rương"
func _skin_how(d: Dictionary) -> String:
	if d.has("nights"): return "%s (%d/%d)" % [d.need, int(Progress.s.rua.nights), int(d.nights)]
	if d.has("day"): return "%s (đang ngày %d)" % [d.need, Tribe.day()]
	return d.need
func _skill_k(id: String) -> float:  # kỹ năng mạnh theo cấp của vũ khí mang nó
	var o := Progress.skill_owner(id); return Progress.fam_k(int(Progress.s.weapons[o])) if o != "" else 1.0
