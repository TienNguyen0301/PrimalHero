class_name KitScreen
extends Board
## Màn Nhân vật của chế độ Lưng Rùa. Trên bục: hero 3D đứng giữa; bên trái là vũ khí chính cỡ lớn, kỹ năng của nó (ô tròn) nối ngay dưới, rồi hai vũ khí phụ nhỏ hơn; bên phải bốn ô trang bị.
## Nửa dưới: mỗi loại vũ khí, mỗi món trang bị là một thẻ ngang có bậc, mười nấc cấp, và kỹ năng hoặc chỉ số của chính nó. Chạm thẻ thì mở thẻ lớn có thang tám bậc.
const SUB := [["wp", "Vũ khí"], ["gear", "Trang bị"], ["mount", "Thú"], ["skin", "Skin"]]
const LEFT := [["stone", "Chính", "wp_sling_1"], ["b1", "Phụ 1", "wp_spear_1"], ["b2", "Phụ 2", "wp_rang_1"], ["skill", "Kỹ năng", "skill"]]
const RIGHT := [["hat", "Mũ", "gr_hat_1"], ["body", "Áo", "gr_armor_1"], ["boots", "Giày", "gr_boots_1"], ["neck", "Vòng cổ", "gr_charm_1"]]
const S := 152.0
const BIG := 176.0
const SUBS := 140.0
const PLACE := {"stone": [Vector2(14, 14), BIG], "skill": [Vector2(42, 218), 120.0], "b1": [Vector2(32, 354), SUBS], "b2": [Vector2(32, 506), SUBS]}
const NAMES := ["Máu", "Giáp", "Chí mạng", "Sát thương", "Tốc đánh", "Chạy"]
static var sub: String = "wp"
var pick: String = ""  # ô đang chọn thì túi chỉ hiện loại đó
var _pw: int = -1

static func moi_thu() -> bool: return int(Tribe.d().flags.get("tip:loi_D", 0)) == Tribe.day() and not Tribe.d().flags.has("tip:theo_xem")  # sáng vừa được dạy dấu chân, chưa mở tab Thú
func build() -> void:
	Progress.s.news = 0; wallet = false; tiers = true; top_h = 956.0; frame("Nhân vật", "hero", true, "hero"); var w := top.size.x; panel_at(Rect2(0, 0, w, 662), UiKit.k4("stage_hero")); var rm := Rect2(S + 26, 0, w - S * 2 - 52, 500)
	_hero(rm)
	panel_at(Rect2(14 + BIG * 0.5 - 5, 14 + BIG, 10, 30), UiKit.box(UiKit.AMBER, 4, 0, UiKit.CREAM, 0))  # dây nối vũ khí chính với kỹ năng của nó
	for i in 4: var q: Array = PLACE[LEFT[i][0]]; _slot(LEFT[i], q[0], false, q[1]); _slot(RIGHT[i], Vector2(w - S - 14, 14 + i * (S + 9)), true, S)
	panel_at(Rect2(14 + BIG * 0.5 - 52, 14 + BIG - 12, 104, 36), UiKit.box(UiKit.AMBER.darkened(0.35), 18, 0, UiKit.CREAM, 0)); text_at(Rect2(14 + BIG * 0.5 - 52, 14 + BIG - 12, 104, 36), "Chính", 26)
	var hd: Dictionary = Tribe.hero_def(); text_at(Rect2(S + 24, 12, w - S * 2 - 48, 58), "%s · Cấp %d" % [hd.name, int(Progress.s.level)], 40, UiKit.CREAM, UiKit.title); var pw := Progress.power()
	var px := (w - 208.0) * 0.5; panel_at(Rect2(px, 532, 208, 80), UiKit.box(Color(UiKit.INK, 0.86), 26, 0, UiKit.CREAM, 0)); var pi := UiKit.icon("hero", 66); pi.position = Vector2(px + 10, 539); pi.size = Vector2(66, 66); top.add_child(pi); var pl := text_at(Rect2(px + 80, 532, 122, 80), TurtleHud._short(pw), 42, UiKit.AMBER, UiKit.title); pl.name = "power"  # lực chiến: hình hai vũ khí và số
	if _pw >= 0 and pw != _pw: _float(pw - _pw)
	_pw = pw
	var mi := Progress.mount_id(); var mt: Dictionary = Data.mounts.items.get(mi, {}); var m := tile(Data.icon(mt.get("icon", "mt_boar")), (UiKit.WP + int(mt.tier) if mi != "" else 0), Progress.mount_lv() if mi != "" else 0, pick == "mount", mi != "", mi != "" and Progress.can_up("mount", mi), func() -> void: _tap("mount", mi), SUBS, "" if mi != "" else "Thú cưỡi"); m.position = Vector2(194, 506); m.size = Vector2(SUBS, SUBS); top.add_child(m)
	var best := UiKit.button("Mặc tốt nhất", func() -> void: Progress.best_all(); Audio.sfx("len_do", 0.9, 0.0); rebuild(), UiKit.AMBER); best.name = "best"; best.custom_minimum_size = Vector2.ZERO
	for k: Array in [["normal", 0.0], ["hover", 0.06], ["pressed", -0.12]]: best.add_theme_stylebox_override(k[0], UiKit.box(Color("#c9822b").lightened(maxf(0.0, k[1])).darkened(maxf(0.0, -k[1])), 26, 0, UiKit.CREAM, 0))  # nút phẳng, gọn, nằm dưới hàng tab
	best.add_theme_font_size_override("font_size", 34); best.position = Vector2(w - 270.0, 872); best.size = Vector2(270, 76); top.add_child(best)
	var st := [["heart", str(Progress.max_hp())], ["shield", str(int(Progress.armor()))], ["target", "%d%%" % roundi(Progress.crit() * 100)], ["hit", "+%d%%" % roundi((Progress.up("dmg") + Progress.gear_sum("dmg")) * 100)], ["cooldown", "+%d%%" % roundi((Progress.up("rate") + Progress.gear_sum("rate")) * 100)], ["boot", UiKit.dec(Progress.move_speed())]]
	panel_at(Rect2(0, 672, w, 92), UiKit.box(UiKit.INK, 24, 0, UiKit.CREAM, 0))  # một dải chung cho sáu chỉ số, số nào cũng có tên
	for i in st.size():
		var bw := (w - 20.0) / 6.0; var x := 10.0 + i * bw; var ic := UiKit.icon(st[i][0], 52); ic.position = Vector2(x + 4, 692); ic.size = Vector2(52, 52); top.add_child(ic); var vl := text_at(Rect2(x + 60, 678, bw - 62, 46), st[i][1], 32); vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		var n := UiKit.one(NAMES[i], 23, bw - 62.0, UiKit.SOFT, UiKit.semi, false); n.position = Vector2(x + 60, 722); n.size = Vector2(bw - 62, 32); top.add_child(n)
	if sub == "wp" and int(Progress.s.sp) > 0: var si := UiKit.icon("skill", 64); si.position = Vector2(8, 878); si.size = Vector2(64, 64); top.add_child(si); text_at(Rect2(82, 872, 420, 76), "Điểm kỹ năng: %d" % int(Progress.s.sp), 32).horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var moi := moi_thu()
	if moi and sub == "mount": Tribe.d().flags["tip:theo_xem"] = true; moi = false  # xuống đĩa cùng mốc sáng kế, không thêm điểm ghi giữa ngày
	for i in SUB.size():
		var q: Array = SUB[i]; var bw := (w - 30.0) / 4.0; var b := UiKit.tab_button(q[0] == sub, func() -> void: _to(q[0])); b.position = Vector2(i * (bw + 10.0), 774); b.size = Vector2(bw, 90); b.text = q[1]; b.add_theme_font_size_override("font_size", 34); b.name = "sub_" + q[0]; top.add_child(b)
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

func _slot(q: Array, at_: Vector2, gear: bool, z: float) -> void:
	var sk: bool = q[0] == "skill"; var id: String = Progress.worn(q[0]) if gear else (Progress.main_weapon() if sk else String(Progress.s.load[q[0]])); var kind := "gear" if gear else "weapon"; var tier := 0; var lv := 0; var ic: String = q[2]
	if id != "":
		var d: Dictionary = Data.gear_item(id) if gear else Data.weapon(id); ic = Data.skills.items[d.skill].icon if sk else d.icon; tier = UiKit.WP + int(d.get("tier", 1)); lv = Progress.skill_lv(d.skill) if sk else int(Progress.up_of(kind, id)[0])  # ô kỹ năng mang màu bậc của vũ khí chính
	var b: Button
	if sk:  # kỹ năng: ô tròn, treo dưới vũ khí chính
		b = Button.new(); b.focus_mode = Control.FOCUS_NONE
		for k: String in ["normal", "hover", "pressed"]: b.add_theme_stylebox_override(k, StyleBoxEmpty.new())
		b.pressed.connect(func() -> void: Audio.sfx("ui_bam", 0.7); _tap(q[0], id)); b.add_child(KitParts.Orb.new(Data.icon(ic), z, hue(tier) if id != "" else UiKit.SOFT, id != ""))
		if lv > 0: var l := UiKit.outlined(UiKit.label("Cấp %d" % lv, 27, UiKit.CREAM, UiKit.bold, true), 9); l.position = Vector2(0, z - 36); l.size = Vector2(z, 34); b.add_child(l)
		if _sk_up(id): _mark(b, "badge_up", Rect2(z - 40, -6, 48, 48))
	else: b = tile(Data.icon(ic), tier, lv, pick == q[0], id != "", Progress.can_up(kind, id), func() -> void: _tap(q[0], id), z, "" if id != "" else q[1])
	b.position = at_; b.size = Vector2(z, z); b.name = "slot_" + q[0]; top.add_child(b)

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

const CH := 182.0
## Thẻ ngang của một loại: hình và bậc bên trái; tên, mười nấc cấp bên phải; hàng dưới là kỹ năng (vũ khí) hoặc chỉ số (trang bị).
func _card(g: GridContainer, id: String, own: bool, role: String, up: bool, cb: Callable) -> Array:
	var d := KitParts.at(id, Progress.tier(id)); var w := (top.size.x - 14.0) * 0.5; var t := int(d.tier); var c := KitParts.hue(t); var b := Button.new(); b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = Vector2(w, CH); var bc := UiKit.INK.lerp(c, 0.13) if own else UiKit.INK
	for k: Array in [["normal", 0.0], ["hover", 0.0], ["pressed", 0.10]]: b.add_theme_stylebox_override(k[0], UiKit.box(bc.lightened(k[1]), 26, 3 if role == "Chính" else 0, UiKit.AMBER, 0))
	b.pressed.connect(func() -> void: Audio.sfx("ui_bam", 0.7); cb.call()); g.add_child(b)
	var i := tile(Data.icon(d.icon), UiKit.WP + t, 0, false, own, up, Callable(), 154.0); i.mouse_filter = Control.MOUSE_FILTER_IGNORE; i.position = Vector2(14, 14); i.size = Vector2(154, 154); b.add_child(i)
	var x := 186.0; var iw := w - x - 18.0; var n := UiKit.one(d.name, 33, iw, c.lightened(0.25) if own else UiKit.SOFT, UiKit.bold, false); n.position = Vector2(x, 6); n.size = Vector2(iw, 46); b.add_child(n)
	if own:
		var k := KitParts.Notch.new(KitParts.STEP, Progress.sub_lv(id), c, 14.0); k.position = Vector2(x, 54); k.size = Vector2(iw, 14); b.add_child(k)
		var l := UiKit.label("Cấp %d/%d" % [Progress.sub_lv(id), KitParts.STEP], 27, UiKit.CREAM, UiKit.semi); l.position = Vector2(x, 70); l.size = Vector2(iw, 34); b.add_child(l)
		if role != "": var r := UiKit.label(role, 27, UiKit.AMBER, UiKit.bold); r.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; r.position = Vector2(x, 70); r.size = Vector2(iw, 34); b.add_child(r)
	return [b, x, iw]

func _role(id: String) -> String: return {"stone": "Chính", "b1": "Phụ 1", "b2": "Phụ 2"}.get(Progress.s.load.find_key(id), "")
func _weapons() -> void:
	var g := grid(2, 14); var nx := Progress.next_weapon()  # sáu loại, món nào cũng lắp được ô chính lẫn ô phụ
	for id: String in Data.weapons.fam_order:
		var own: bool = Progress.s.weapons.has(id); var q := _card(g, id, own, _role(id) if own else "", Progress.can_up("weapon", id), func() -> void: _info("wp", id)); var b: Button = q[0]; b.name = "wp_" + id
		if not own:  # chưa có: loại kế tiếp ghi cách có, các loại sau chỉ hiện bóng
			var l := UiKit.wrap(UiKit.label(Progress.weapon_need(id) if id == nx else "Chưa mở", 28, UiKit.SOFT)); l.position = Vector2(q[1], 54); l.size = Vector2(q[2], 120); b.add_child(l); continue
		var sid: String = Data.weapons.fam[id].skill; var c := KitParts.hue(Progress.tier(id)); var o := KitParts.Orb.new(Data.icon(Data.skills.items[sid].icon), 70.0, c); o.position = Vector2(q[1], 106); b.add_child(o)
		var n := UiKit.one(Data.skills.items[sid].name, 27, q[2] - 84.0, UiKit.CREAM, UiKit.semi, false); n.position = Vector2(float(q[1]) + 82, 108); n.size = Vector2(q[2] - 84.0, 34); b.add_child(n); var k := KitParts.Notch.new(int(Data.skills.max), Progress.skill_lv(sid), UiKit.AMBER, 12.0); k.position = Vector2(float(q[1]) + 82, 150); k.size = Vector2(q[2] - 84.0, 12); b.add_child(k)

func _gears() -> void:
	var g := grid(2, 14)  # bốn ô, mỗi ô một món lớn dần như vũ khí
	for id: String in Data.gear.slots:
		var own: bool = Progress.s.gear.has(id); var q := _card(g, id, own, "Đang mặc" if Progress.worn(id) == id else "", Progress.can_up("gear", id), func() -> void: _info("gear", id)); var b: Button = q[0]; b.name = "gr_" + id; var y := 104.0
		if not own: var l := UiKit.label("Chưa có", 28, UiKit.SOFT); l.position = Vector2(q[1], 54); l.size = Vector2(q[2], 40); b.add_child(l); continue
		for z: Array in STAT:
			if not Data.gear.rua[id].stats.has(z[0]) or Progress.gear_val(id, z[0], int(Progress.s.gear[id])) <= 0.0: continue
			var a := UiKit.label(z[1], 27, UiKit.SOFT); var v := UiKit.label("+" + _num(z, Progress.gear_val(id, z[0], int(Progress.s.gear[id]))), 28, UiKit.CREAM, UiKit.bold); v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			for l: Label in [a, v]: l.position = Vector2(q[1], y); l.size = Vector2(q[2], 36); b.add_child(l)
			y += 36.0
static func _num(z: Array, x: float) -> String: return (str(roundi(x)) if z[0] == "hp" else UiKit.dec(x * int(z[2]))) + String(z[3])  # máu tính tròn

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
	var i := UiKit.icon("paw", 58); i.name = "dau_" + id; i.position = Vector2(4, 60); i.size = Vector2(58, 58); i.modulate.a = 1.0 if next else 0.5; b.add_child(i)

func _skins() -> void:
	var g := grid(4)
	for id: String in Data.skins.items:
		var d: Dictionary = Data.skins.items[id]; var own := Progress.skin_open(id); _put(g, tile(Data.tex("art/skin_" + id), 2 if not d.has("gem") else 3, 0, Progress.s.skin == id, own, false, func() -> void: _info("skin", id), (top.size.x - 36.0) / 4.0, d.name))

const ICON := {"armor": "shield", "hp": "heart", "crit": "target", "dmg": "hit", "rate": "cooldown", "speed": "boot", "magnet": "bag"}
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
		var d := Data.weapon(id); var own: bool = Progress.s.weapons.has(id); var to: String = pick if pick in ["stone", "b1", "b2"] else ""; var cur: String = Progress.s.load.get(to, ""); var dm := float(d.base_damage) * Progress.weapon_mult(id); var ds := str(roundi(dm)); var dc := UiKit.CREAM; var n0 := int(Progress.s.weapons.get(id, 1))
		if cur != "" and cur != id: var diff := roundi(dm - float(Data.weapon(cur).base_damage) * Progress.weapon_mult(cur)); ds += "  (%s%d)" % ["+" if diff >= 0 else "", diff]; dc = good if diff >= 0 else bad  # hơn kém món đang ở ô đó
		elif own and not Progress.at_edge(id) and n0 < 8 * KitParts.STEP: ds += " › %d" % roundi(dm * Progress.fam_k(n0 + 1) / Progress.fam_k(n0))
		var on: bool = Progress.s.equipped.has(id) if to == "" else cur == id
		if own: A.append(big_button("Tháo ra" if on else "Mang", func() -> void: (Progress.uncarry(id) if on else (Progress.carry(id) if to == "" else Progress.carry_at(to, id))); Audio.sfx("ui_mua" if on else "len_do", 0.9, 0.0); rebuild(), UiKit.RED if on else UiKit.MOSS))
		if own:
			if to == "" and Progress.main_weapon() != id: A.append(big_button("Cầm chính", func() -> void: Progress.carry_at("stone", id); Audio.sfx("len_do", 0.9, 0.0); rebuild(); _quiet = true; _info("wp", id), UiKit.MOSS))
			_up(A, "weapon", id)
			if A.size() > 2:
				for i in 3: var b: Button = A[i]; b.custom_minimum_size.x = [212, 264, 276][i]; b.size_flags_stretch_ratio = 0.01; b.add_theme_font_size_override("font_size", 32)  # ba nút một hàng: chia theo độ dài chữ, nút có giá rộng nhất
		popup(Data.icon(d.icon), UiKit.WP + int(d.tier), d.name, "Bậc %d · Cấp %d/%d" % [int(d.tier), Progress.sub_lv(id), int(Progress.rule().step)] if own else "Chưa có", "%s. %s" % [KitParts.base_text(d), d.ptext] + ("" if own else "\nCách có: " + _weapon_how(id)), L, A, _sheet(id, own, [["hit", ds, "Sát thương", dc], ["cooldown", UiKit.dec(Progress.weapon_cd(id)) + " giây", "Mỗi phát", UiKit.CREAM]], _skill_box(id, own))); return
	var d := Data.gear_item(id); var own: bool = Progress.s.gear.has(id); var on := Progress.worn(id) == id; var lv := int(Progress.s.gear.get(id, 1)); var full_ := lv >= 8 * int(Progress.rule().step)
	var C: Array = []
	for q: Array in STAT:
		if d.stats.has(q[0]): C.append([ICON[q[0]], "+" + _num(q, Progress.gear_val(id, q[0], lv)) + (" › " + _num(q, Progress.gear_val(id, q[0], mini(lv + 1, 80))) if own and not full_ else ""), q[1], UiKit.CREAM])
	if own: A.append(big_button("Tháo ra" if on else "Mặc", func() -> void: (Progress.unwear(id) if on else Progress.wear(id)); Audio.sfx("ui_mua" if on else "len_do", 0.9, 0.0); rebuild(), UiKit.RED if on else UiKit.MOSS)); _up(A, "gear", id)
	popup(Data.icon(d.icon), UiKit.WP + int(d.tier), d.name, "Bậc %d · Cấp %d/%d" % [int(d.tier), Progress.sub_lv(id), int(Progress.rule().step)] if own else "Chưa có", "%s. %s" % [Data.gear.slots[id], ("Đã tối đa" if full_ else ("Đủ cấp 10, tiến hoá để lên bậc %d" % (int(d.tier) + 1) if Progress.at_edge(id) else "Nhặt trùng thì lên cấp miễn phí"))] if own else "Cách có: quái, rương, đầu đàn rơi ra, hoặc mua ở cửa hàng", L, A, _sheet(id, own, C))

func _sk_up(w: String) -> bool: return w != "" and int(Progress.s.sp) > 0 and Progress.s.weapons.has(w) and Progress.skill_lv(Data.weapons.fam[w].skill) < int(Data.skills.max)
const MW := 784.0  # bề rộng trong của thẻ món
func _sheet(id: String, own: bool, stats: Array, more: Control = null) -> Control:  # thân chung của thẻ vũ khí và trang bị: nấc cấp, chỉ số, thang bậc
	var v := UiKit.col(16); var c := KitParts.hue(Progress.tier(id))
	if own: v.add_child(KitParts.Notch.new(KitParts.STEP, Progress.sub_lv(id), c, 20.0))
	var r := UiKit.row(14); v.add_child(r)
	for q: Array in stats: r.add_child(KitParts.stat(q[0], q[1], q[2], q[3], (MW - 14.0) * 0.5 - 104.0))
	v.add_child(KitParts.Ladder.new(id, Progress.tier(id), own, MW))
	if more: v.add_child(more)
	return v
func _skill_box(w: String, own: bool) -> Control:  # khối kỹ năng nằm trong thẻ vũ khí, nâng ngay tại chỗ
	var id: String = Data.weapons.fam[w].skill; var d: Dictionary = Data.skills.items[id]; var lv := Progress.skill_lv(id); var top_lv := int(Data.skills.max); var n := maxi(0, lv - 1); var sp := int(Progress.s.sp); var c := KitParts.hue(Progress.tier(w))
	var p := PanelContainer.new(); p.name = "ky_nang"; p.add_theme_stylebox_override("panel", UiKit.box(UiKit.INK.lerp(c, 0.16), 28, 0, UiKit.CREAM, 18)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; var v := UiKit.col(8); p.add_child(v); var r := UiKit.row(20); v.add_child(r)
	r.add_child(KitParts.Orb.new(Data.icon(d.icon), 128.0, c, own)); var t := UiKit.col(4); t.size_flags_horizontal = Control.SIZE_EXPAND_FILL; t.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(t)
	t.add_child(UiKit.one(d.name, 38, 350.0 if own else 570.0, UiKit.CREAM, UiKit.bold, false)); t.add_child(UiKit.label("Kỹ năng" if not own else "Kỹ năng · Cấp %d/%d" % [lv, top_lv], 29, UiKit.SOFT, UiKit.bold))
	if own:
		t.add_child(KitParts.Notch.new(top_lv, lv, UiKit.AMBER, 14.0)); var b := big_button("Tối đa" if lv >= top_lv else "Nâng", func() -> void: _done(Progress.skill_buy(id)); _quiet = true; _info("wp", w), UiKit.AMBER, lv >= top_lv); b.name = "nang_kn"; b.custom_minimum_size = Vector2(212, 112); b.add_theme_font_size_override("font_size", 38); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		if lv < top_lv: b = block(b, "Hết điểm kỹ năng. Giữ làng qua một đêm được 1 điểm") if sp <= 0 else b
		r.add_child(b)
		if sp > 0 and lv < top_lv: badge(b, str(sp))
	v.add_child(UiKit.wrap(UiKit.label(String(d.desc) + (". Đang dùng" if Progress.main_weapon() == w else ". Cầm chính thì tự tung"), 28, UiKit.SOFT)))
	var h := UiKit.row(10); v.add_child(h)
	for q: Array in [["hit", str(roundi(float(d.damage) * _skill_k(id) * (1.0 + float(Data.skills.per) * n)))], ["cooldown", UiKit.dec(float(d.cooldown) * (1.0 - float(Data.skills.cd_per) * n)) + " giây"]]: h.add_child(UiKit.icon(q[0], 46)); var l := UiKit.label(q[1], 32, UiKit.CREAM, UiKit.bold); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(l); var sg := Control.new(); sg.custom_minimum_size.x = 26; h.add_child(sg)
	return p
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
