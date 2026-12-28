class_name HeroScreen
extends Screen
## Hero: toàn thân, chỉ số, nâng cấp đã chọn, thú cưng.
func build() -> void:
	frame(Data.HEROES[Progress.s.hero], "hero", true, "hero"); var r := UiKit.row(18); body.add_child(r)
	var c := card(true, 16); c.custom_minimum_size = Vector2(430, 620); r.add_child(c); c.add_child(UiKit.image("art/full_" + Progress.s.hero, Vector2(400, 590)))
	var v := UiKit.col(12); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(v)
	for q: Array in [["star", "Cấp", str(int(Progress.s.level))], ["xp", "XP", "%d/%d" % [int(Progress.s.xp), Progress.xp_need()]], ["heart", "Máu", str(Progress.max_hp())], ["shield", "Giáp", str(int(Progress.armor()))], ["target", "Chí mạng", "%d%%" % roundi(Progress.crit() * 100)], ["boot", "Tốc độ", UiKit.dec(Progress.move_speed()) + " m/s"]]:
		var p := card(false, 10); p.size_flags_vertical = Control.SIZE_EXPAND_FILL; var h := UiKit.row(16); p.add_child(h); h.add_child(UiKit.icon(q[0], 74)); h.add_child(UiKit.label(q[1], 34, UiKit.SOFT)); h.add_child(UiKit.gap()); h.add_child(UiKit.label(q[2] + " ", 40, UiKit.CREAM, UiKit.bold)); v.add_child(p)
	head("Kỹ năng tự tung"); var k := card(); var kr := UiKit.row(22); k.add_child(kr); kr.add_child(UiKit.icon("skill", 116)); var kv := UiKit.col(0); kv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; kr.add_child(kv); kv.add_child(UiKit.label(Data.prog.skill.name, 42, UiKit.CREAM, UiKit.title)); kv.add_child(UiKit.wrap(UiKit.label("%d sát thương quanh hero trong %d m, hồi %d giây." % [int(Data.prog.skill.damage), int(Data.prog.skill.radius), roundi(Progress.skill_cd())], 32, UiKit.SOFT))); body.add_child(k)
	head("Nâng cấp đã chọn"); var g := GridContainer.new(); g.columns = 5; g.add_theme_constant_override("h_separation", 12); g.add_theme_constant_override("v_separation", 12); g.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for id: String in Progress.s.upgrades:
		g.add_child(UiKit.tile(Data.prog.upgrades[id].icon, Data.prog.upgrades[id].name, "%d/%d" % [int(Progress.s.upgrades[id]), int(Data.prog.upgrades[id].max)], 150))
	if g.get_child_count() == 0:
		g.free(); body.add_child(UiKit.label("Chưa có. Lên cấp để chọn.", 34, UiKit.SOFT))
	else:
		body.add_child(g)
	if Progress.mode == "rua":  # bản Lưng Rùa chưa dùng giáp, bùa, thú cưng
		return
	head("Đang mặc"); var gr := UiKit.row(14); body.add_child(gr)
	for slot: String in ["armor", "charm"]:
		var id := Progress.worn(slot); var gt := card(id != "", 14); var gh := UiKit.row(14); gt.add_child(gh); gh.add_child(UiKit.icon(Data.gear.items[id].icon if id != "" else "lock", 100)); var gv := UiKit.col(-4); gv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; gv.alignment = BoxContainer.ALIGNMENT_CENTER; gh.add_child(gv); gv.add_child(UiKit.label(Data.gear.items[id].name if id != "" else ("Chưa có giáp" if slot == "armor" else "Chưa có bùa"), 36, UiKit.CREAM, UiKit.title)); gv.add_child(UiKit.wrap(UiKit.label(Progress.gear_desc(id) if id != "" else "Mở rương hoặc hạ tê giác", 28, UiKit.SOFT))); gr.add_child(gt)
	head("Thú cưng"); var on: bool = Progress.s.unlocks.pet; var t := card(on); var tr := UiKit.row(22); t.add_child(tr); var im := UiKit.image("art/pet", Vector2(150, 150)); tr.add_child(im)
	if not on:
		im.modulate = Color(0.06, 0.09, 0.08)
	var tv := UiKit.col(0); tv.alignment = BoxContainer.ALIGNMENT_CENTER; tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL; tr.add_child(tv); tv.add_child(UiKit.label("Khỉ Nhặt Đá" if on else "Chưa mở", 42, UiKit.CREAM, UiKit.title)); tv.add_child(UiKit.wrap(UiKit.label("Đang theo bạn, tự nhặt vật liệu trong 4 m." if on else "Hạ Vua Sừng Đá để có thú cưng đầu tiên.", 32, UiKit.SOFT)))
	if not on:
		var l := UiKit.icon("lock", 96); tr.add_child(l)
	body.add_child(t)
