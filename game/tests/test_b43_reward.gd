extends "res://tests/test_b43_rot.gd"
## Test B4.3.2.4: thưởng theo loại (MD-28, MD-29), công tắc, mốc ghi.
## Tham số: cong_tac | so | r | a | d | m | cu | moc (trống = tất cả).
## Số kỳ vọng chép từ hợp đồng, KHÔNG đọc poi.json. Ảnh chuẩn luật cũ: b4324_anh_3.json xuất từ code .3 (a4db891).
const DAU_DAN := {1: "stone_rhino", 2: "beetle_queen", 3: "raptor_chief", 4: "basalt_king", 5: "raptor_chief", 6: "raptor_chief"}

func _ready() -> void:
	_mo("test_b43_reward_" + _phan()); var t0 := Time.get_ticks_msec(); bat()
	for q: String in ["cong_tac", "so", "nho", "r", "a", "d", "m", "cu", "moc"]:
		if _phan() in ["", q]: print("-- ", q); bat(); _v = 0; await call("_t_" + q)
	tat(); print("B43_REWARD: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)

# ---------------- đồ nghề ----------------
func vi_() -> Dictionary:
	var w_: Dictionary = Progress.s.wallet
	return {"wood": int(w_.wood), "stone": int(w_.stone), "gold": int(w_.gold), "core": int(w_.get("core", 0)), "gem": int(w_.gem), "gear": Progress.s.gear.duplicate(), "weapons": Progress.s.weapons.duplicate(), "news": int(Progress.s.news)}
func cap_do(g: Dictionary) -> int:
	var t := 0
	for k: String in g: t += int(g[k])
	return t
func o_doi(a: Dictionary, b: Dictionary) -> Array: return o_trang_bi().filter(func(id: String) -> bool: return int(a.get(id, 0)) != int(b.get(id, 0)))
func paid() -> bool:
	var v: Variant = (Tribe.d().get("today", {}) as Dictionary).get("paid", false)
	return v != null and v != false and str(v) not in ["0", "", "{}", "[]"]
func yen_quai() -> void: tw._pack_t = 9999.0; tw._alpha = true
func sang(sd: int, w_: int = 50, s_: int = 80) -> void: await dat(sd); Tribe.d()["hunter"] = "roc"; _kho(w_, s_); tw.morning(true); await shut()
func xuong_(r: String) -> void:
	tw.set_physics_process(true); Tribe.d().route = r; tw.leave(); await ve(0.9); p.health.immune = true; yen_quai()
func don_sach() -> void:  # không còn gì tự nhặt, tự chặt làm nhiễu phép đếm
	tw._nodes.clear(); tw.work.clear(); tw._clear_enemies(); tw._clusters.clear(); yen_quai()
	for q in tw._pick: q.active = false; q.visible = false
func dung_lai() -> void:  # dựng lại bản đồ săn; giữa chừng không để thế giới chạy nhịp dưới đất khi chưa có cự thú
	tw.at = "back"; tw._fades = tw._bfade; tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw.at = "hunt"; tw.root = tw.hunt; tw.solids = tw._hsol; tw._fades = tw._hfade
func du_do() -> void:  # có sẵn đủ bốn món cấp 1: mỗi lượt đồ là +1..+3 cấp đúng nghĩa (món mới thì vào thẳng bậc đang mở)
	for id: String in o_trang_bi(): Progress.s.gear[id] = 1
func sang_co_do(sd: int) -> void: await dat(sd); du_do(); Tribe.d()["hunter"] = "roc"; _kho(50, 80); tw.morning(true); await shut()
func mo_ruong() -> bool:
	if not tw._special.has("chest"): return false
	don_sach(); p.global_position = tw.special_pos("chest") + Vector3(1.0, 0, 1.2); await sec(2.5); await shut(); return not tw._special.has("chest")
func giet(e: Variant) -> void:
	if is_instance_valid(e) and not (e as Enemy).health.dead: e.health.immune = false; e.health.hit(999999, 1.0, 1.0, false)
func giet_het_dem() -> Array:  # hạ từng con, trả [[loại, lõi thêm, đồ có đổi, vũ khí có đổi]]
	var o: Array = []
	for e: Variant in tw.enemies.duplicate():
		if not is_instance_valid(e) or (e as Enemy).health.dead: continue
		var a := vi_(); var k: String = e.kind; giet(e); var b := vi_()
		o.append([k, int(b.core) - int(a.core), a.gear != b.gear, a.weapons != b.weapons])
	return o
func thuong_a(l: Array) -> Array: return l.filter(func(q: Array) -> bool: return q[1] == 2 and not q[2] and not q[3])  # đúng phần thưởng lối A: +2 Lõi, không đồ, không vũ khí
func poi_kind() -> String: return String(tw.poi.q.get("kind", "")) if tw.poi else ""
func toi_alpha() -> void:
	if poi_kind() == "alpha": p.global_position = ZoneBuilder.v3(tw.poi.q.pos) + Vector3(2.0, 0, 0); p.reset_physics_interpolation(); await sec(1.0); await shut()

# ---------------- công tắc: thiếu một trong ba thì y hệt .3 ----------------
func _t_cong_tac() -> void:
	var anh: Variant = JSON.parse_string(FileAccess.get_file_as_string(ANH)); ok(anh is Dictionary and (anh as Dictionary).size() >= 200, "đọc được ảnh chuẩn .3")
	if not anh is Dictionary: return
	var bo: Array = []
	for i in 16:
		var c := [i & 1 > 0, i & 2 > 0, i & 4 > 0, i & 8 > 0]
		if not (c[1] and c[2] and c[3]): bo.append(c)
	var sai_def: Array = []; var sai_plan: Array = []; var sai_kh: Array = []; var so_ := 0
	for sd: int in ds_buoc():
		tat(); await dat(sd); Data.poi.on.trail = true; lam_sach()
		for r: String in loi_cua_ngay():
			for e: String in sk_cua_ngay():
				su_kien(e); var key := "%d|%s|%s" % [sd, r, e]; var goc: Array = anh.get(key, ["", "", ""])
				for c: Array in bo:
					cong_tac.callv(c); var x := dinh_danh(r); so_ += 1
					if x[0] != goc[0] or x[1] != goc[1]: sai_def.append("%s %s" % [key, c])
					if x[2] != (goc[2] if c[0] else bam_md5({})): sai_plan.append("%s %s" % [key, c])
					if not ke_hoach().is_empty() or not Tribe.today().is_empty() or Tribe.kind_of(r) != "": sai_kh.append("%s %s" % [key, c])
		tat()
	ok(bo.size() == 14, "16 tổ hợp: 14 tổ hợp thiếu ít nhất một trong vein, alpha, chest")
	ok(sai_def.is_empty(), "day_def, route_def y hệt .3 trên %d lần dựng (%d lệch: %s)" % [so_, sai_def.size(), sai_def.slice(0, 5)])
	ok(sai_plan.is_empty(), "HuntPoi.plan: trail bật thì như .3, tắt thì rỗng (%d lệch: %s)" % [sai_plan.size(), sai_plan.slice(0, 5)])
	ok(sai_kh.is_empty(), "không có kế hoạch, không có loại khi thiếu công tắc (%d: %s)" % [sai_kh.size(), sai_kh.slice(0, 5)])

# ---------------- số đúng từng loại ----------------
func _hp(kinds: Array) -> float:
	var t := 0.0
	for k: String in kinds: t += float(Data.enemy(k).hp)
	return t
func _to_nhat(o: Dictionary) -> float:  # thêm quái thì dư tối đa đúng một con
	var t := 0.0
	for c: Dictionary in o.clusters:
		for k: String in c.enemies: t = maxf(t, float(Data.enemy(k).hp))
	return t
func chuan() -> Dictionary:  # lối an toàn luật cũ (.3) của đúng ngày, sự kiện đang đặt: mốc ×1,0, như _harder của .3 vẫn lấy để tính ×1,35
	var giu := [Data.poi.on.vein, Data.poi.on.alpha, Data.poi.on.chest]; Data.poi.on.vein = false; Data.poi.on.alpha = false; Data.poi.on.chest = false
	var r0: String = Tribe.d().route; Tribe.d().route = "safe"; var o := Tribe.route_def("safe"); Tribe.d().route = r0
	if Tribe.stage() == 6: o["mult"] = float(o.mult) * float(Tribe.land(5).mult) / 1.15  # sau ngày 45 đồ mọc ngang vùng 5 (.7): chuẩn so sánh nâng theo
	Data.poi.on.vein = giu[0]; Data.poi.on.alpha = giu[1]; Data.poi.on.chest = giu[2]; return o
func tong_mo(o: Dictionary) -> Dictionary:  # gỗ, đá mọc sẵn
	var t := {"wood": 0, "stone": 0}
	for z: Array in o.nodes:
		if z[0] in t: t[z[0]] += Tribe.node_n(o, z[0], float(z[3]))
	return t
func lech_mo(o: Dictionary, c: Dictionary, k: String, mat: String) -> String:  # "" = đúng; D, R, A so tổng (±5%), M so từng loại (±8%)
	var x := tong_mo(o); var g := tong_mo(c)
	if k != "M":
		var co := int(x.wood) + int(x.stone); var can := int(g.wood) + int(g.stone)
		return "" if absi(co - can) <= ceili(can * 0.05) else "tổng %d cần %d" % [co, can]
	var l := ""
	for loai: String in ["wood", "stone"]:
		var can2 := float(g[loai]) * (2.0 if loai == mat else 0.8)
		if absf(float(x[loai]) - can2) > maxf(2.0, can2 * 0.08): l += "%s %d cần %.0f " % [loai, x[loai], can2]
	return l
func vec(o: Dictionary, kind: String) -> Array:  # [gỗ mọc, đá mọc, lượt đồ, Lõi, Vỏ Sò, thú]
	var w_ := 0; var s_ := 0
	for z: Array in o.nodes:
		if z[0] == "wood": w_ += Tribe.node_n(o, "wood", float(z[3]))
		elif z[0] == "stone": s_ += Tribe.node_n(o, "stone", float(z[3]))
	return [w_ + (12 if kind == "D" else 0), s_ + (12 if kind == "D" else 0), 2 if kind == "R" else 0, 2 if kind == "A" else 0, 20 if kind == "R" else 0, 1 if kind == "D" else 0]
func ap_dao(a: Array, b: Array) -> bool:
	var hon := false
	for i in a.size():
		if a[i] < b[i]: return false
		hon = hon or a[i] > b[i]
	return hon
func _t_so() -> void:
	var anh: Variant = JSON.parse_string(FileAccess.get_file_as_string(ANH))
	var L := {"mult": [], "chest": [], "goal": [], "foe": [], "mot": [], "poi": [], "apdao": []}; var dem := {"D": 0, "M": 0, "R": 0, "A": 0}
	for sd: int in ds_buoc():
		bat(); await dat(sd)
		if not Tribe.needs_route():  # ngày một lối: như .3
			Tribe.d().route = ""; var o0 := Tribe.day_def().duplicate(true)
			if (o0.get("mats", {}) as Dictionary).values().all(func(x: Variant) -> bool: return float(x) == 1.0): o0.erase("mats")
			if bam_md5(o0) != String((anh as Dictionary).get("%d||" % sd, [""])[0]) or not ke_hoach().get("kinds", {"?": 1}).is_empty(): L.mot.append(sd)
			continue
		var mat := String(ke_hoach().get("mat", "")); var vecs: Array = []
		for r: String in ["safe", "danger"]:
			for e: String in sk_cua_ngay():
				su_kien(e); Tribe.d().route = r; var o := Tribe.route_def(r); var k := Tribe.kind_of(r); var ten := "%d %s %s %s" % [sd, r, k, e]
				if e == "": dem[k] = int(dem.get(k, 0)) + 1; vecs.append(vec(o, k))
				var cu := chuan(); var lm := lech_mo(o, cu, k, mat)
				if k == "" or lm != "": L.mult.append("%s: %s" % [ten, lm])
				if o.has("chest") != (k == "R"): L.chest.append(ten)
				var g: Dictionary = o.goals[-1]; var can_g: Array = {"R": ["chest", "chest"], "M": ["gather", mat], "A": ["poi", "alpha"], "D": ["poi", "trail"]}.get(k, ["?", "?"])
				if g.type != can_g[0] or g.target != can_g[1] or (int(g.n) != 1 if k != "M" else int(g.n) <= 0) or String(g.get("text", "")) == "": L.goal.append("%s %s" % [ten, g])
				if e in ["", "ash"]:
					var co_hp := Tribe.foe_hp(o); var an := Tribe.foe_hp(cu)
					if k in ["D", "M"]:
						if absf(co_hp - an) > an * 0.02: L.foe.append("%s máu %.0f cần %.0f (×1,0)" % [ten, co_hp, an])
					elif co_hp < an * 1.34 or co_hp > an * 1.35 + _to_nhat(o): L.foe.append("%s máu %.0f, mốc %.0f (×1,35)" % [ten, co_hp, an])
				if e in sk_cua_ngay():  # cả ngày có lái buôn, phế tích, bão tro cũng phải còn chỗ đặt mục tiêu
					var pl := HuntPoi.plan(o, Tribe.day(), r); var can_p: String = {"D": "trail", "M": "vein", "R": "chest", "A": "alpha"}.get(k, "?"); var can_id: String = {"D": Progress.trail_today(), "M": mat, "R": String(ke_hoach().get("slot", "?")), "A": DAU_DAN[6 if sd > 45 else _v]}.get(k, "?")
					if String(pl.get("kind", "")) != can_p or String(pl.get("id", "")) != can_id or (pl.get("pos", []) as Array).size() != 2 or String(pl.get("icon", "")) == "": L.poi.append("%s: %s/%s cần %s/%s" % [ten, pl.get("kind", ""), pl.get("id", ""), can_p, can_id])
		if vecs.size() == 2 and (ap_dao(vecs[0], vecs[1]) or ap_dao(vecs[1], vecs[0])): L.apdao.append("%d %s %s" % [sd, loai_hom_nay(), vecs])
	var ten_ := {"mult": "gỗ đá: D, R, A ×1,0; M loại thiếu ×2,0, loại kia ×0,8", "chest": "rương chỉ có ở lối R", "goal": "việc ngày cuối đúng loại", "foe": "máu quái: ×1,35 chỉ ở R, A; D, M ×1,0", "mot": "ngày một lối giữ nguyên như .3", "poi": "HuntPoi.plan đúng loại, id, chỗ", "apdao": "không lối nào hơn lối kia ở mọi mặt"}
	for k: String in L: ok(L[k].is_empty() and (k == "mot" or int(dem.D) + int(dem.M) + int(dem.R) + int(dem.A) == 82), "%s (%d lỗi: %s)" % [ten_[k], L[k].size(), L[k].slice(0, 4)])

# ---------------- R ----------------
func _t_r() -> void:
	for q: Array in [[3, "safe"], [7, "danger"], [10, "safe"], [16, "danger"], [22, "safe"], [34, "safe"], [41, "danger"]]:
		await sang_co_do(q[0]); var ten := "ngày %d lối %s" % [q[0], q[1]]; var o: String = String(Tribe.d().get("today", {}).get("slot", ""))
		await xuong_(q[1]); var a := vi_(); don_sach()
		var mo: bool = await mo_ruong(); var b := vi_()
		var them := int(b.gear.get(o, 0)) - int(a.gear.get(o, 0))
		ok(Tribe.kind_of(q[1]) == "R" and mo and o != "" and o_doi(a.gear, b.gear) == [o] and them >= 2 and them <= 6 and int(b.news) - int(a.news) == 2, "%s: hai lượt đồ vào ô ghi trước '%s' (+%d cấp, %d lượt, đổi %s)" % [ten, o, them, int(b.news) - int(a.news), o_doi(a.gear, b.gear)])
		ok(mo and int(b.gold) - int(a.gold) == 28, "%s: 20 Vỏ Sò của rương + 8 của việc ngày (+%d)" % [ten, int(b.gold) - int(a.gold)])
		ok(mo and b.weapons == a.weapons and b.core == a.core and b.wood == a.wood and b.stone == a.stone and b.gem == a.gem and tw.bag_n() == 0, "%s: không vũ khí, không Lõi, không gỗ đá từ rương (túi %d, Lõi %+d)" % [ten, tw.bag_n(), int(b.core) - int(a.core)])
		ok(paid(), "%s: cờ rua.today.paid bật" % ten)
		var x := Progress.route_pay("R"); var y := Progress.route_pay("A"); ok(mo and x.is_empty() and y.is_empty() and vi_() == b, "%s: gọi lại route_pay không trao thêm (%s %s)" % [ten, x, y])
	# ô ghi đầy giữa ngày: sang ô khác
	await sang_co_do(10); var o1: String = String(Tribe.d().get("today", {}).get("slot", "")); await xuong_("safe")
	if o1 == "": o1 = "hat"
	Progress.s.gear[o1] = int(Data.weapons.fam_rule.step); var a1 := vi_(); var mo1: bool = await mo_ruong(); var b1 := vi_(); var d1 := o_doi(a1.gear, b1.gear)
	ok(mo1 and not o1 in d1 and d1.size() >= 1 and cap_do(b1.gear) - cap_do(a1.gear) >= 2 and int(b1.news) - int(a1.news) == 2 and b1.weapons == a1.weapons and b1.core == a1.core, "ô '%s' đầy giữa ngày: đồ sang ô khác %s, vẫn hai lượt" % [o1, d1])
	# đầy cả bốn ô giữa ngày: Vỏ Sò
	await sang(10); await xuong_("safe"); day_o(); var a2 := vi_(); var mo2: bool = await mo_ruong(); var b2 := vi_()
	ok(mo2 and b2.gear == a2.gear and int(b2.gold) - int(a2.gold) > 28 and b2.weapons == a2.weapons and b2.core == a2.core, "bốn ô đầy giữa ngày: đổi ra Vỏ Sò (+%d), không vũ khí, không Lõi" % (int(b2.gold) - int(a2.gold)))
	# đầy từ sáng mà lối vẫn là R (lối kia là M): Vỏ Sò
	await dat(3); Tribe.d()["hunter"] = "roc"; day_o(); tw.morning(true); await shut(); await xuong_("safe"); var a3 := vi_(); var mo3: bool = await mo_ruong(); var b3 := vi_()
	ok(Tribe.kind_of("safe") == "R" and mo3 and b3.gear == a3.gear and int(b3.gold) - int(a3.gold) > 28 and b3.core == a3.core and b3.weapons == a3.weapons, "ngày 3 đầy đồ từ sáng: R giữ nguyên, trả Vỏ Sò (+%d)" % (int(b3.gold) - int(a3.gold)))

# ---------------- A ----------------
func _t_a() -> void:
	for sd: int in [10, 18, 27, 49]:
		await sang(sd); var ten := "ngày %d" % sd; await xuong_("danger"); var v_ := 6 if sd > 45 else vung_cua(sd)
		ok(Tribe.kind_of("danger") == "A" and poi_kind() == "alpha" and String(tw.poi.q.id if tw.poi else "") == DAU_DAN[v_] and not tw._special.has("chest"), "%s: lối A có đầu đàn %s, không rương (%s)" % [ten, DAU_DAN[v_], poi_kind()])
		await toi_alpha(); var a := vi_(); var l := giet_het_dem(); var th := thuong_a(l); await sec(1.0); await shut(); var b := vi_()
		ok(th.size() == 1 and th[0][0] == DAU_DAN[v_], "%s: hạ đầu đàn được đúng 2 Lõi, không đồ, không vũ khí (%s)" % [ten, l.filter(func(q: Array) -> bool: return q[1] != 0 or q[2])])
		ok(paid() and int(tw.goal_n.get(tw.def.goals.size() - 1, 0)) == 1, "%s: cờ paid bật, việc ngày hạ đầu đàn xong" % ten)
		var c0 := int(Progress.s.wallet.get("core", 0)); ok(th.size() == 1 and Progress.route_pay("A").is_empty() and Progress.route_pay("R").is_empty() and int(Progress.s.wallet.core) == c0, "%s: gọi lại route_pay không trao thêm" % ten)
		await dung_lai(); yen_quai(); await toi_alpha(); var l2 := giet_het_dem()
		ok(th.size() == 1 and thuong_a(l2).is_empty(), "%s: dựng lại bản đồ hạ lần nữa không thêm Lõi (%s)" % [ten, thuong_a(l2)])
	# lợn đầu đàn thường: thưởng như cũ, không cộng lẫn (đủ loại vũ khí nên nó cho đúng 1 Lõi và một món đồ)
	await sang(10); await xuong_("danger"); await toi_alpha()
	for id: String in Data.weapons.fam_order: if not Progress.s.weapons.has(id): Progress.s.weapons[id] = 1
	don_sach(); var c1 := vi_(); giet(tw.spawn("boar_alpha", p.global_position + Vector3(5, 0, 0))); var c2_ := vi_()
	ok(int(c2_.core) - int(c1.core) == 1 and c2_.gear != c1.gear and not paid(), "lợn đầu đàn ở lối A: 1 Lõi và đồ như cũ, không ăn cờ paid (Lõi %+d)" % (int(c2_.core) - int(c1.core)))
	await sang(10); await xuong_("danger"); await toi_alpha()
	for id: String in Data.weapons.fam_order: if not Progress.s.weapons.has(id): Progress.s.weapons[id] = 1
	var e1 := vi_(); giet_het_dem(); var e2 := vi_(); var truoc := int(e2.core)
	giet(tw.spawn("boar_alpha", p.global_position + Vector3(5, 0, 0)))
	ok(truoc - int(e1.core) >= 2 and int(Progress.s.wallet.core) - truoc == 1, "sau đầu đàn lớn, lợn đầu đàn vẫn cho đúng 1 Lõi riêng (+%d rồi +%d)" % [truoc - int(e1.core), int(Progress.s.wallet.core) - truoc])
	# hạ đầu đàn lớn trên lối không phải A thì không có thưởng A
	await sang(10); await xuong_("safe"); don_sach(); var f1 := vi_(); giet(tw.spawn("beetle_queen", p.global_position + Vector3(5, 0, 0))); var f2 := vi_()
	ok(not paid() and f2.gear != f1.gear and int(f2.core) - int(f1.core) != 2, "trùm con cùng loại ở lối R: thưởng như cũ, không phải thưởng A")

# ---------------- D: giữ MD-25 ----------------
func _t_d() -> void:
	for q: Array in [[8, 0, 0], [11, 3, 1], [20, 7, 1], [46 + 1, 0, 0]]:
		await dat(q[0]); Tribe.d()["hunter"] = "roc"; var cu: Array = Data.mounts.items.keys().filter(func(id: String) -> bool: return id != Progress.trail_today()).slice(0, q[1])
		for id: String in cu: Progress.s.mounts[id] = 1; Tribe.d().tamed.append(id)
		Progress.s.rua.erase("trail_on"); _kho(50, 80); tw.morning(true); await shut(); var id2 := Progress.trail_today(); var ten := "ngày %d, đã thuần %d con" % [q[0], q[1]]
		await xuong_("safe"); ok(Tribe.kind_of("safe") == "D" and poi_kind() == "trail" and tw.poi.q.id == id2 and not tw._special.has("chest"), "%s: lối D có dấu chân %s, không rương" % [ten, id2])
		if poi_kind() != "trail": continue
		for i in 3: p.global_position = tw.poi.targets()[i].p; p.reset_physics_interpolation(); await sec(0.2); await shut()
		var at_: Vector3 = tw.poi.targets()[3].p; giet_het_dem(); don_sach(); p.global_position = at_ + Vector3(1.8, 0, 0); p.reset_physics_interpolation(); await sec(0.3); await shut()
		tw.bag = {"wood": 0, "stone": 0}; var a := vi_(); tw.board(); await ve(1.2); var b := vi_()
		ok(Progress.mount_owned(id2) and int(b.wood) - int(a.wood) == 12 and int(b.stone) - int(a.stone) == 12 and int(b.core) - int(a.core) == q[2], "%s: 1 thú, 12 gỗ 12 đá, %d Lõi mốc (%+d, %+d, Lõi %+d)" % [ten, q[2], int(b.wood) - int(a.wood), int(b.stone) - int(a.stone), int(b.core) - int(a.core)])
		ok(b.gear == a.gear and int(b.gold) - int(a.gold) == 8 and not paid(), "%s: không đồ, chỉ 8 Vỏ Sò việc ngày (+%d), không ăn thưởng R, A" % [ten, int(b.gold) - int(a.gold)])

# ---------------- M ----------------
func _t_nho() -> void:  # tổng mọi mỏ trên bản đồ dựng thật, gồm cả 24 mỏ nhỏ rải thêm: thẻ nói ×1,0 thì xuống đất cũng phải ×1,0
	var xau: Array = []; var so_ := 0; var bien := {}
	for sd: int in [7, 10, 12, 16, 18, 21, 25, 28, 31, 35, 38, 41, 44]:
		tat(); await sang(sd, 50, 60); su_kien("")  # sự kiện bão tro nhân riêng, không tính ở đây
		if not Tribe.needs_route(): continue
		await xuong_("safe"); var goc := _tong_that()
		for r: String in ["safe", "danger"]:
			bat(); await sang(sd, 50, 60); su_kien(""); var k := Tribe.kind_of(r); var mat: String = Tribe.today().mat; await xuong_(r); var t := _tong_that(); so_ += 1
			var kia := "stone" if mat == "wood" else "wood"; var ti := [float(t[mat]) / goc[mat], float(t[kia]) / goc[kia]] if k == "M" else [float(t.wood + t.stone) / (goc.wood + goc.stone)]
			for x: float in ti: bien[k] = [minf(bien.get(k, [9.0, 0.0])[0], x), maxf(bien.get(k, [9.0, 0.0])[1], x)]
			if (absf(ti[0] - 2.0) > 0.2 or absf(ti[1] - 0.8) > 0.12) if k == "M" else absf(ti[0] - 1.0) > 0.05: xau.append("%d %s %s %s" % [sd, r, k, ti])
	print("  SO  tổng mỏ thật so lối thường: %s" % bien); ok(so_ >= 16 and xau.is_empty(), "%d bản đồ dựng thật: D, R, A ×1,0; M ×2,0 và ×0,8, kể cả mỏ nhỏ (%d lệch: %s)" % [so_, xau.size(), xau.slice(0, 8)])
func _tong_that() -> Dictionary:
	var t := {"wood": 0, "stone": 0}
	for m_: Dictionary in tw._nodes: t[m_.kind] += int(m_.amount)
	return t
func _t_m() -> void:
	for q: Array in [[3, 20, 80, "wood"], [8, 80, 20, "stone"], [15, 40, 40, "wood"], [30, 90, 10, "stone"], [46, 10, 90, "wood"]]:
		var r := "danger"; await sang(q[0], q[1], q[2]); var mat: String = q[3]; var ten := "ngày %d (thiếu %s)" % [q[0], mat]
		await xuong_(r); var cu := chuan()
		ok(Tribe.kind_of(r) == "M" and poi_kind() == "vein" and String(tw.poi.q.id if tw.poi else "") == mat and not tw._special.has("chest"), "%s: lối M có mạch %s, không rương (%s %s)" % [ten, mat, Tribe.kind_of(r), poi_kind()])
		var sai: Array = []; var tong := {"wood": 0, "stone": 0}
		for z: Array in tw.def.nodes:
			if not z[0] in ["wood", "stone"]: continue
			var can := Tribe.node_n(tw.def, z[0], float(z[3])); var co := -1
			for m_: Dictionary in tw._nodes:
				if _xa(m_.p, Vector3(z[1], 0, z[2])) < 0.05: co = int(m_.amount)
			if absi(co - can) > 0: sai.append("%s %s cần %d có %d" % [z[0], z[3], can, co])
		var lm := lech_mo(tw.def, cu, "M", mat)
		ok(sai.is_empty() and lm == "", "%s: mỏ trên bản đồ đúng node_n; %s ×2,0, loại kia ×0,8 so lối an toàn (%d mỏ sai: %s; %s)" % [ten, mat, sai.size(), sai.slice(0, 4), lm])
		for m_: Dictionary in tw._nodes: tong[m_.kind] = int(tong.get(m_.kind, 0)) + int(m_.amount)
		var g: Dictionary = tw.def.goals[-1]; var a := vi_(); tw._clear_enemies(); tw._clusters.clear(); tw.work.clear()
		ok(g.type == "gather" and g.target == mat and int(g.n) > 0 and int(g.n) <= int(tong[mat]), "%s: việc ngày gom %s %s làm được (bản đồ có %d)" % [ten, g.n, g.target, tong[mat]])
		for m_: Dictionary in tw._nodes.duplicate():
			if m_.kind != mat or int(m_.left) <= 0: continue
			p.global_position = m_.p + Vector3(1.2, 0, 0.4); p.reset_physics_interpolation()
			while int(m_.left) > 0: tw._chop(m_)
			await sec(1.2); await shut(); tw.bag = {"wood": 0, "stone": 0}  # túi đầy thì không tính thêm: ở đây chỉ kiểm việc đếm
			if int(tw.goal_n.get(tw.def.goals.size() - 1, 0)) >= int(g.n): break
		var b := vi_()
		ok(g.type == "gather" and int(tw.goal_n.get(tw.def.goals.size() - 1, 0)) >= int(g.n) and b.core == a.core and b.gear == a.gear, "%s: chặt đủ thì xong việc ngày, không Lõi, không đồ (%s/%s)" % [ten, tw.goal_n.get(tw.def.goals.size() - 1, 0), g.n])
		ok(not paid(), "%s: không ăn thưởng R, A" % ten)

# ---------------- công tắc tắt: chơi ngày thật vẫn như .3 ----------------
func _t_cu() -> void:
	for tat_: String in ["vein", "alpha", "chest"]:
		bat(); Data.poi.on[tat_] = false; _v = 0; await sang(10); await xuong_("danger"); var a := vi_(); don_sach()
		var mo: bool = await mo_ruong(); await sec(1.5); await shut(); var b := vi_()
		var vk: bool = b.weapons != a.weapons or int(b.core) == int(a.core) + 1
		ok(mo and tw.bag_n() == 24 and vk and b.gear != a.gear and int(b.gold) - int(a.gold) == 28, "tắt %s: rương lối dữ ngày 10 như .3: 12 gỗ 12 đá, đồ, vũ khí hoặc Lõi, 20+8 Vỏ Sò (túi %d, +%d)" % [tat_, tw.bag_n(), int(b.gold) - int(a.gold)])
		await sang(10); await xuong_("safe"); ok(poi_kind() == "trail" and not tw._special.has("chest") and Tribe.kind_of("safe") == "", "tắt %s: lối an toàn như .3: dấu chân, không rương" % tat_)

# ---------------- mốc ghi ----------------
func _dia() -> Dictionary: return dia()
func dia_do() -> String: var d := _dia(); return JSON.stringify([int(d.wallet.gold), int(d.wallet.get("core", 0)), d.gear.keys(), cap_do(d.gear)])
func dia_paid() -> bool:
	var v: Variant = (_dia().rua.get("today", {}) as Dictionary).get("paid", false); return v != null and v != false and str(v) not in ["0", "0.0", "", "{}", "[]"]
func sang_luu(sd: int) -> void:
	_v = 0; await sang(sd); Progress.s.wallet.gem = 500; Progress.commit()
func _t_moc() -> void:
	# R: tắt app giữa ngày
	await sang_luu(10); var s0 := dia_do(); var m0 := vi_(); await xuong_("safe"); await mo_ruong(); var m1 := vi_()
	ok(cap_do(m1.gear) > cap_do(m0.gear) and dia_do() == s0 and not dia_paid(), "R: nhận giữa ngày chưa ghi đĩa (đĩa %s)" % dia_do())
	await mo_lai(); await shut(); var m2 := vi_()
	ok(cap_do(m2.gear) == cap_do(m0.gear) and m2.gold == m0.gold and not paid(), "R: tắt app giữa ngày thì mất phần vừa nhận, cờ paid cũng lùi")
	await xuong_("safe"); await mo_ruong(); var m3 := vi_()
	ok(int(m3.news) - int(m2.news) == 2 and int(m3.gold) - int(m2.gold) == 28 and paid(), "R: chơi lại nhận đúng một lần (%d lượt, +%d Vỏ Sò)" % [int(m3.news) - int(m2.news), int(m3.gold) - int(m2.gold)])
	# R: có lần ghi giữa ngày rồi mở lại: không nhân đôi
	Progress.commit(); await mo_lai(); await shut(); var m4 := vi_(); await xuong_("safe"); await mo_ruong(); var m5 := vi_()
	ok(paid() and cap_do(m4.gear) == cap_do(m3.gear) and m5.gear == m4.gear and int(m5.gold) - int(m4.gold) in [0, 8], "R: đã ghi rồi thì mở lại, mở rương lần nữa không thêm (+%d cấp, +%d Vỏ Sò)" % [cap_do(m5.gear) - cap_do(m4.gear), int(m5.gold) - int(m4.gold)])
	# R: mua bằng Ngọc giữa ngày không kéo thưởng xuống đĩa
	await sang_luu(10); var d0 := _dia(); await xuong_("safe"); await mo_ruong()
	var ngoai := ""
	for id: String in Data.skins.items:
		if Data.skins.items[id].has("gem") and not Progress.s.own.has(id) and Progress.look_cost(id) > 0 and Progress.look_cost(id) <= 500: ngoai = id; break
	var mua := ngoai != "" and Progress.buy_look(ngoai); var d1 := _dia()
	ok(mua and int(d1.wallet.gem) < int(d0.wallet.gem) and d1.own.has(ngoai), "mua %s bằng Ngọc ghi ngay xuống đĩa" % ngoai)
	ok(mua and d1.gear == d0.gear and int(d1.wallet.gold) == int(d0.wallet.gold) and not dia_paid() and cap_do(Progress.s.gear) > cap_do(d0.gear), "lần ghi đó không mang theo thưởng lối R, cờ paid")
	await mo_lai(); await shut(); var n0 := vi_(); await xuong_("safe"); await mo_ruong()
	ok(Progress.s.own.has(ngoai) and int(vi_().news) - int(n0.news) == 2, "mở lại: món mua còn, rương nhận lại đúng một lần")
	# R: về trễ
	await sang_luu(10); var s1 := dia_do(); await xuong_("safe"); await mo_ruong(); var t1 := vi_(); tw.bag = {"wood": 10, "stone": 10}
	tw.cyc.start(DayCycle.P.DUSK, 0.3); await sec(5.0); await shut()
	ok(tw.at == "back" and Progress.s.gear == t1.gear and paid() and cap_do(t1.gear) > 0 and dia_do() == s1, "R rồi về trễ: đồ của rương không bị mất, đĩa chưa đổi")
	Tribe.d().build["pen"] = {"lv": 0, "paid": {}, "broken": false}; var t2 := vi_(); tw.morning(false); await shut()  # bỏ chuồng để quà sáng không lẫn đồ vào phép đếm
	ok(cap_do(_dia().gear) == cap_do(t2.gear) and cap_do(t2.gear) == cap_do(t1.gear) and not paid(), "sáng mai ghi đĩa đúng một phần thưởng, kế hoạch mới chưa paid")
	# R: gục
	await sang_luu(10); await xuong_("safe"); await mo_ruong(); var g1 := vi_(); p.health.immune = false; p.health.hit(999999, 1.0, 1.0, false); await sec(5.0); await shut()
	ok(tw.at == "back" and Progress.s.gear == g1.gear and paid() and cap_do(g1.gear) > 0, "R rồi gục: giữ đồ, cờ paid giữ")
	await xuong_("safe"); await dung_lai(); var g2 := vi_(); await mo_ruong()
	ok(vi_().gear == g2.gear and int(vi_().gold) - int(g2.gold) in [0, 8], "gục rồi dựng lại bản đồ: mở rương không nhận lần hai")
	# A: tắt app giữa ngày
	await sang_luu(10); var s2 := dia_do(); var c0 := int(Progress.s.wallet.get("core", 0)); await xuong_("danger"); await toi_alpha(); var l := thuong_a(giet_het_dem())
	ok(l.size() == 1 and dia_do() == s2 and not dia_paid(), "A: 2 Lõi nhận giữa ngày, chưa ghi đĩa")
	await mo_lai(); await shut(); ok(l.size() == 1 and int(Progress.s.wallet.get("core", 0)) == c0 and not paid(), "A: tắt app thì Lõi lùi về mốc sáng")
	await xuong_("danger"); await toi_alpha(); ok(thuong_a(giet_het_dem()).size() == 1, "A: chơi lại nhận đúng một lần")
	var c1 := int(Progress.s.wallet.get("core", 0)); Tribe.d().build["pen"] = {"lv": 0, "paid": {}, "broken": false}; tw.morning(false); await shut(); ok(int(_dia().wallet.get("core", 0)) == c1, "A: sáng mai Lõi xuống đĩa")
	_v = 0
