extends "res://tests/test_rua.gd"
## Tạm, chỉ chạy trên bản chép: tái hiện các nghi vấn B4.1.
func buttons(n: Node, o: Array) -> Array:
	if n is Button and n.is_visible_in_tree(): o.append((n as Button).text)
	for c in n.get_children(): buttons(c, o)
	return o
func disk() -> String:
	var d: Dictionary = Progress.store.load_save().data
	return "ngày %d · Đá Tim %s · gỗ %d · Vỏ Sò %d · cấp %d xp %d" % [int(d.rua.day), d.rua.flags.has("heart"), int(d.wallet.wood), int(d.wallet.gold), int(d.level), int(d.xp)]
func mem() -> String:
	return "ngày %d · Đá Tim %s · gỗ %d · Vỏ Sò %d · cấp %d xp %d" % [Tribe.day(), Tribe.d().flags.has("heart"), Progress.have("wood"), Progress.have("gold"), int(Progress.s.level), int(Progress.s.xp)]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://repro_b41.json"; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	print("== 1. Thua boss vùng 1, ngày 5")
	await fresh(5, {"bench": 1, "tower": 1, "fence": 1}, ["bup"], 40, 10)
	print("  đĩa sáng: ", disk())
	await down(); tw.carry_heart = true; tw.bag = {"wood": 20, "stone": 0}; tw.board(); await sec(0.8); await shut()
	print("  về lưng, trùm đêm nay: ", Tribe.boss_night(), " · ", mem())
	tw.begin_night(); await sec(0.3); await shut()
	Progress.add_xp(30); Progress.add_item("gold", 7)
	tw.tent.health.hit(999999, 1.0, 1.0, false); await sec(TurtleMain.DAWN + 0.6)
	while m.open and not m.open is NightScreen: m.open.close(); await sec(0.2)
	print("  màn: ", m.open.get_script().get_global_name() if m.open else "không", " · đóng được: ", m.open.can_close if m.open else "-", " · nút: ", buttons(m.open, []).filter(func(t: String) -> bool: return t != ""))
	print("  bộ nhớ: ", mem()); print("  đĩa:    ", disk())
	print("  -- đánh lại ngay, được thêm XP, thua tiếp")
	(m.open as NightScreen).close(); tw.retry_boss(); await sec(0.3); await shut(); Progress.add_xp(30); Progress.add_item("gold", 7); tw.tent.health.hit(999999, 1.0, 1.0, false); await sec(TurtleMain.DAWN + 0.6)
	print("  bộ nhớ: ", mem()); print("  đĩa:    ", disk())
	print("  -- thoát game rồi mở lại")
	m.queue_free(); get_tree().paused = false; await get_tree().process_frame; await get_tree().process_frame
	Progress.load_game(); m = TurtleMain.new(); add_child(m); tw = m.tw; w = tw; g = m; p = tw.player; await shut()
	print("  sau mở lại: ", mem(), " · tại ", tw.at, " · trùm đêm nay: ", Tribe.boss_night())

	print("== 2. Đổi cự thú giữa ban ngày (đã hạ trùm 1)")
	await fresh(8, {"bench": 1}, ["won", "heart", "bup", "ch2", "met:mammoth"], 0, 0)
	Tribe.d()["ch2"] = 7; Tribe.d()["hunter"] = "roc"; Progress.commit()
	for i in 3:
		if Tribe.needs_route(): Tribe.d().route = "safe"
		await down()
		var nodes := tw._nodes.filter(func(q: Dictionary) -> bool: return int(q.left) > 0).size(); var had_gold := Progress.have("gold")
		for k in tw.def.goals.size():
			var gl: Dictionary = tw.def.goals[k]
			if gl.type == "gather": tw.count("gather", gl.target, int(gl.n))
		var goal_pay := Progress.have("gold") - had_gold
		tw.bag = {"wood": 25, "stone": 25}; tw.board(); await sec(0.8); await shut()
		var other := "mammoth" if Beast.id() == "turtle" else "turtle"
		tw.swap_beast(other); await sec(1.0); await shut()
		print("  vòng %d: mỏ còn nguyên khi xuống %d · thưởng việc ngày +%d · sau đổi sang %s: buổi %s, %s | đĩa: %s" % [i + 1, nodes, goal_pay, other, "sáng" if tw.cyc.phase == DayCycle.P.MORNING else str(tw.cyc.phase), mem(), disk()])

	print("== 3. Mua đồ ở cửa hàng khi món gần đủ cấp 10")
	await fresh(10, {}, ["won"], 0, 0)
	var l := Progress.deals()
	for i in l.size():
		var q: Dictionary = l[i]
		if not q.has("id") or not q.cost.has("gold"): continue
		Progress.s.gear[q.id] = 9; Progress.s.wallet.gold = 999
		var price := int(Progress.deals()[i].cost.gold); var n := int(Data.shop.deal[q.k].n)
		var ok_ := Progress.buy_deal(i)
		print("  %s %s (+%d cấp) đang cấp 9: giá %d Vỏ Sò, mua %s, lên cấp %d, Vỏ Sò còn %d (không hoàn phần dư)" % [q.k, q.id, n, price, ok_, Progress.sub_lv(q.id), Progress.have("gold")])
		break
	get_tree().quit(0)
