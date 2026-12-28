class_name VillageScreen
extends Screen
## Làng: các công trình đang ở cấp mấy, cấp sau được gì, còn thiếu gì; và ai đang làm việc ở đâu.
var on_jobs: Callable
var can_jobs: bool = false
func build() -> void:
	frame("Làng", "village", true, "village")
	if Progress.village_dps() > 0 or Tribe.works("fence") > 0: body.add_child(UiKit.wrap(UiKit.label("Phòng thủ làng: %d sát thương/giây · %d máu" % [Progress.village_dps(), Progress.village_hp()], 34, UiKit.CREAM, UiKit.bold, true)))
	for id: String in Data.buildings.order:
		var b := Tribe.bld(id); var lv := Tribe.lv(id); var c := card(Tribe.affordable(id), 20); var h := UiKit.row(22); c.add_child(h); h.add_child(UiKit.icon(b.icon, 128)); var v := UiKit.col(0); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v); var r := UiKit.row(6); v.add_child(r); r.add_child(UiKit.label(b.name, 42, UiKit.CREAM, UiKit.title)); r.add_child(UiKit.gap())
		var top := maxi(Tribe.max_lv(), lv)
		for i in top: r.add_child(UiKit.icon("star" if i < lv else "star_off", 44 if top == 3 else 34))
		var now := "Chưa xây" if lv == 0 else ("Đang hỏng, cần sửa" if Tribe.broken(id) else String(b.desc[lv - 1])); var ht := Tribe.help_text(id); v.add_child(UiKit.wrap(UiKit.label(now + ("" if ht == "" else " · %s giúp: " % Data.buildings.villagers[Tribe.worker(id)].name + ht), 32, Color("#ff9a8c") if Tribe.broken(id) else UiKit.CREAM, UiKit.bold)))
		if not Tribe.opened(id):  # còn khoá: nói rõ cần làm gì, mở ra được gì
			var k := UiKit.row(10); v.add_child(k); k.add_child(UiKit.icon("lock", 52)); k.add_child(UiKit.label(b.open_text, 32, UiKit.AMBER, UiKit.bold)); v.add_child(UiKit.wrap(UiKit.label("Cấp 1: " + String(b.desc[0]), 30, UiKit.SOFT)))
		elif Tribe.forging(id): v.add_child(UiKit.wrap(UiKit.label("Rèn đồ: ra trang bị Hiếm trở lên, cứ 3 lần có 1 vũ khí", 30, UiKit.SOFT))); v.add_child(UiKit.cost_row(Tribe.left(id)))
		elif not Tribe.full(id): v.add_child(UiKit.wrap(UiKit.label("Sửa xong dùng lại được ngay" if Tribe.broken(id) else "Cấp %d: %s" % [lv + 1, b.desc[lv]], 30, UiKit.SOFT))); v.add_child(UiKit.cost_row(Tribe.left(id)))
		body.add_child(c)
	head("Dân làng"); var p := Tribe.people()
	if p.is_empty(): body.add_child(UiKit.wrap(UiKit.label("Chưa cứu được ai. Trưởng làng nghe đồn có người bị nhốt ở Trảng Tê Giác.", 34, UiKit.SOFT, null, true))); return
	for w: String in p:
		var c := card(false, 20); var h := UiKit.row(22); c.add_child(h); h.add_child(UiKit.portrait(w, 150)); var v := UiKit.col(0); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v); var j := Tribe.job_of(w); v.add_child(UiKit.label(Data.buildings.villagers[w].name, 44, UiKit.CREAM, UiKit.title)); v.add_child(UiKit.wrap(UiKit.label("Đang rảnh" if j == "" else "Đang ở " + String(Tribe.bld(j).name).to_lower(), 34, UiKit.SOFT)))
		if can_jobs: h.add_child(UiKit.button("Đổi việc", func() -> void: on_jobs.call(), UiKit.AMBER))
		body.add_child(c)
	if not can_jobs: body.add_child(UiKit.wrap(UiKit.label("Lên lưng cự thú ban ngày để đổi việc, miễn phí.", 30, UiKit.SOFT, null, true)))
