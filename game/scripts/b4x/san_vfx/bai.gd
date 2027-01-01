class_name VfxBai
extends RefCounted
## Bài thử T1..T9 (docs/b4x/vfx/nghien_cuu/08_GIAO_TRANH_THOI_GIAN_THUC.md mục 9). Mỗi bài trả {ok: true/false/null, text}. null: chỉ đo, người xem tự chấm.
const TEN := {"T1": "Bám", "T2": "360°", "T3": "Đồng bộ", "T4": "Chết dở", "T5": "Ngắt gồng", "T6": "Đổi vùng", "T7": "Che", "T8": "Dồn 30", "T9": "Vách"}

static func chay(r: VfxSan, id: String) -> Dictionary:
	r.auto_hit(false); r.clear(); r.home(); r.still = true; Engine.time_scale = 1.0
	await r.wait(0.3)
	var o: Dictionary
	match id:
		"T1": o = await _t1(r)
		"T2": o = await _t2(r)
		"T3": o = await _t3(r)
		"T4": o = await _t4(r)
		"T5": o = await _t5(r)
		"T6": o = await _t6(r)
		"T7": o = await _t7(r)
		"T8": o = await _t8(r)
		"T9": o = await _t9(r)
	r.driving = false; r.auto_hit(false); r.clear(); r.home(); r.still = true; r.auto_hit(true)
	return o

static func _live_spears(r: VfxSan) -> Array: return FxLayer.of(r.tw)._spears.filter(func(s: Dictionary) -> bool: return s.live)
static func _stuns(r: VfxSan) -> int: return r.tw.find_children("*", "", true, false).filter(func(n: Node) -> bool: return n is FxStun and n.visible and not n.is_queued_for_deletion()).size()

static func _t1(r: VfxSan) -> Dictionary:  # lao găm và sao choáng theo thân con vật đang chạy, quay, giật lùi
	var e := r.put("giap", r.AT + Vector3(0, 0, -3.5), true, 9999)
	await r.wait(0.4)
	Juice.stun(e, 20.0); FxLayer.of(r.tw)._pin_spear(e, Vector3.FORWARD, 20.0)
	var s: Dictionary = _live_spears(r)[-1]; var off: Vector3 = s.off; var worst := 0.0; var jerk := 0.0; var t := 0.0; var c := r.AT + Vector3(0, 0, -3.5)
	while t < 4.0:
		await r.get_tree().process_frame; t += r.get_process_delta_time()
		if t > 2.0 and t < 2.1: e.freeze(0.1, Vector3.FORWARD, 0.8)
		var body: Vector3 = e.get_global_transform_interpolated().origin + e._model.position * Vector3(1, 0, 1)
		worst = maxf(worst, (s.p as Vector3).distance_to(body + off))
		e.global_position = c + Vector3(cos(t * 3.0) - 1.0, 0, sin(t * 3.0)) * 2.2; e._model.rotation.y = t * 3.0; jerk = t * 3.0
	return {"ok": worst < 0.1, "text": "lao găm lệch thân tối đa %.2f m (ngưỡng 0,10); lao không xoay theo thân (quái quay %.0f°, hướng lệch giữ nguyên); sao choáng là con của quái: %d đang hiện" % [worst, rad_to_deg(jerk), _stuns(r)]}

static func _t2(r: VfxSan) -> Dictionary:  # chạy vòng 360 độ, ném liên tục
	var hits := [0]
	for i in 8:
		var a := TAU * i / 8.0; var e := r.put("rock_lizard", r.AT + Vector3(cos(a), 0, sin(a)) * 4.6, true, 999999); e.health.damaged.connect(func(_n: int, _c: bool, _k: String) -> void: hits[0] += 1)
	var text := ""; var all_ok := true
	for fam: String in ["sling", "spear"]:
		r.weapon(fam, 1); r.home(); r.auto_hit(true); r.driving = true; var s0: int = r.tw.player.combat.shots; var h0: int = hits[0]; var t := 0.0
		while t < 8.0:
			await r.get_tree().process_frame; t += r.get_process_delta_time(); r.drive = Vector2(cos(t * 1.9), sin(t * 1.9))
		r.driving = false; r.tw.player.move_input = Vector2.ZERO; r.auto_hit(false); await r.wait(1.2)
		var shots: int = r.tw.player.combat.shots - s0; all_ok = all_ok and shots > 2 and hits[0] - h0 > 0
		text += "%s: %d phát, %d lần trúng; " % [fam, shots, hits[0] - h0]
	return {"ok": null if all_ok else false, "text": text + "hình vệt/tay cần người xem (quay video)"}

static func _t3(r: VfxSan) -> Dictionary:  # 100 phát: khung trừ máu so với khung chớp
	r.weapon("sling", 1)
	var e := r.put("rock_lizard", r.AT + Vector3(0, 0, -4.0), true, 9999999); var hit_f: Array[int] = []
	e.health.damaged.connect(func(_n: int, _c: bool, _k: String) -> void: hit_f.append(Engine.get_process_frames()))
	await r.wait(0.4); r.auto_hit(true)
	var seen := 0; var worst := 0; var miss := 0; var t := 0.0
	while seen < 100 and t < 150.0:
		await r.get_tree().process_frame
		t += r.get_process_delta_time()
		e.global_position = r.AT + Vector3(0, 0, -4.0)  # đòn đẩy lùi dần sẽ đưa bia ra ngoài tầm ném
		while hit_f.size() > seen:
			var flash := 0.0
			for m in e._mats: var q: Variant = m.get_shader_parameter("flash"); flash = maxf(flash, float(q) if q != null else 0.0)
			var late := Engine.get_process_frames() - hit_f[seen]
			if flash > 0.01: worst = maxi(worst, late); seen += 1
			elif late > 5: miss += 1; seen += 1
			else: break
	return {"ok": worst <= 1 and miss == 0 and seen >= 100, "text": "%d phát trúng, chớp trễ tối đa %d khung vẽ, %d phát không chớp (đo tham số shader 'flash', không đo điểm ảnh)" % [seen, worst, miss]}

static func _t4(r: VfxSan) -> Dictionary:  # giết mục tiêu khi đạn đang bay và khi đang bị găm
	for i in 16:
		var fam := "spear" if i % 2 == 0 else "sling"; r.weapon(fam, 1)
		var e := r.put("wild_boar", r.AT + Vector3(-2.0 + (i % 5), 0, -5.0), true, 9999)
		await r.wait(0.15)
		if i % 4 < 2:  # giết khi đạn đang bay
			r.tw.throw_weapon(fam, r.AT + Vector3.UP, e); await r.wait(0.08)
		else:  # giết khi đang bị găm và choáng
			Juice.stun(e, 5.0); FxLayer.of(r.tw)._pin_spear(e, Vector3.FORWARD, 5.0); await r.wait(0.2)
		if is_instance_valid(e): e.health.hit(999999.0, 1.0, 1.0, false)
		await r.wait(0.2)
	await r.wait(3.5)
	var sp := _live_spears(r).size(); var pr: int = r.tw._proj.filter(func(p: Projectile) -> bool: return p.active).size(); var st := _stuns(r); var left: int = r.tw.enemies.size()
	return {"ok": sp == 0 and pr == 0 and st == 0 and left == 0, "text": "16 lượt; còn treo: lao %d, đạn %d, sao choáng %d, quái %d (xem log có SCRIPT ERROR không)" % [sp, pr, st, left]}

static func _t5(r: VfxSan) -> Dictionary:  # ngắt gồng rồi xem đòn sau có được báo không
	var bad: Array[String] = []; var tried := 0; var none: Array[String] = []
	for kind: String in ["rock_lizard", "wild_boar", "wild_monkey"]:
		for how: String in ["choáng nội tại (_stun)", "khựng (stagger)", "đóng băng"]:
			r.clear(); r.home()
			var dist := 1.2 if kind == "rock_lizard" else 4.0
			var e := r.put(kind, r.AT + Vector3(0, 0, -dist), false, 99999); var t := 0.0
			while t < 8.0 and e.state != Enemy.St.WINDUP: await r.get_tree().physics_frame; t += 1.0 / 60.0
			if e.state != Enemy.St.WINDUP: none.append(kind + "/" + how); continue
			tried += 1
			await r.wait(0.15)
			if how.begins_with("choáng"): e._stun = maxf(e._stun, 1.2)
			elif how.begins_with("khựng"): e.stagger(1.2)
			else: e.health.status.apply("freeze", 1.0)
			var quiet := 0.0; t = 0.0
			while t < 5.0:
				await r.get_tree().physics_frame; t += 1.0 / 60.0
				var on_: bool = e._tg != null and e._tg.active and e._tg.owner_id == e.get_instance_id()
				quiet = 0.0 if on_ else quiet + 1.0 / 60.0
				if e.state == Enemy.St.ATTACK:
					if quiet > 0.3: bad.append("%s %s: đòn tới sau khi vùng báo tắt %.1f s" % [kind, how, quiet])
					break
	var txt := "%d lượt ngắt; %d lượt đòn không có báo" % [tried, bad.size()]
	if not bad.is_empty(): txt += ": " + "; ".join(bad)
	if not none.is_empty(): txt += "; không vào được gồng: " + ", ".join(none)
	return {"ok": bad.is_empty() and tried > 0, "text": txt}

static func _t6(r: VfxSan) -> Dictionary:  # đổi vùng giữa lúc kỹ năng, khói, đạn đang bay
	r.weapon("spear", 1); var e := r.put("rock_lizard", r.AT + Vector3(0, 0, -5.0), true, 99999)
	await r.wait(0.4)
	for sid: String in ["javelins", "whirl", "darts"]: r.cast(sid)
	await r.wait(0.5); r.tw.throw_weapon("spear", r.AT + Vector3.UP, e); FxLayer.of(r.tw).stick(r.AT + Vector3(1.5, 0, -2), Vector3.FORWARD, Progress.weapon_shot("spear"), 0.5, 6.0, true)
	r.tw.board()
	var t := 0.0
	while t < 3.0 and r.tw.zone != "back": await r.get_tree().process_frame; t += r.get_process_delta_time()
	var changed := r.tw.zone == "back"
	await r.wait(0.25)
	var fx: int = r.get_tree().get_nodes_in_group("skill_fx").size(); var cl: int = r.tw.get_children().filter(func(n: Node) -> bool: return n is Cloud).size()
	var pr: int = r.tw._proj.filter(func(p: Projectile) -> bool: return p.active).size(); var sp := _live_spears(r).size(); var hat := SanVfx.particles(FxSheet.of(r.tw)) + SanVfx.particles(FxImpact.of(r.tw))
	r.close(); r.tw.leave(); t = 0.0
	while t < 5.0 and r.tw.zone != "hunt": await r.get_tree().process_frame; t += r.get_process_delta_time(); r.close()
	await r.wait(0.6)
	if not changed: return {"ok": false, "text": "không đổi được vùng, bài không chạy"}
	return {"ok": fx == 0 and cl == 0 and pr == 0 and sp == 0, "text": "0,25 s sau khi sang vùng mới còn: kỹ năng %d, đám khói %d, đạn %d, lao cắm %d, hạt %d" % [fx, cl, pr, sp, hat]}

static func _t7(r: VfxSan) -> Dictionary:  # 12 quái, nổ, vùng đỏ dưới chân: viền đỏ còn thấy không
	var rad := 2.6; var head := DisplayServer.get_name() == "headless"; var ground: Array[float] = []
	await r.wait(0.5)
	if not head: ground = await _do_vien(r, rad)  # đất trống, chưa có vùng báo
	r.tw.telegraph(r).circle(r.AT, rad, 30.0); await r.wait(0.4)
	var alone := 0.0
	if not head: alone = _do(await _do_vien(r, rad), ground)
	for i in 12:
		var a := TAU * i / 12.0; r.put("rock_lizard", r.AT + Vector3(cos(a), 0, sin(a)) * (1.8 + 0.6 * (i % 2)), true, 999999)
	await r.wait(0.5)
	var crowd := 0.0; var worst := 1.0; var t := 0.0; var next := 0.0
	if not head: crowd = _do(await _do_vien(r, rad), ground)
	while t < 2.5:
		await r.get_tree().process_frame; t += r.get_process_delta_time()
		if t >= next:
			next += 0.6; FxBlast.explode(r.tw, r.AT + Vector3(randf_range(-1.5, 1.5), 0, randf_range(0.3, 1.8)), 1.8)
		if not head: worst = minf(worst, _do(await _do_vien(r, rad), ground))
	for x: Telegraph in r.tw._tele: x.stop()
	if head: return {"ok": null, "text": "không màn hình: không đo được điểm ảnh, chạy lại có màn hình"}
	return {"ok": alone > 0.5 and worst >= alone * 0.5, "text": "phần viền vùng báo còn đọc được: chỉ vùng %d%%, thêm 12 quái %d%%, thấp nhất khi nổ %d%% (ngưỡng đạt: nửa mức chỉ vùng); nổ đang thiếu ảnh bui_/no_ trên nhánh này; hero cần người xem" % [alone * 100, crowd * 100, worst * 100]}

static func _do_vien(r: VfxSan, rad: float) -> Array[float]:  # độ ngả đỏ tại 48 điểm trên viền
	await RenderingServer.frame_post_draw
	var img := r.get_viewport().get_texture().get_image(); var k := Vector2(img.get_size()) / r.get_viewport().get_visible_rect().size; var o: Array[float] = []
	for i in 48:
		var a := TAU * i / 48.0; var p := Vector2i(r.tw.cam.unproject_position(r.AT + Vector3(cos(a), 0, sin(a)) * rad * 0.96 + Vector3.UP * 0.06) * k)
		var c := img.get_pixelv(p.clamp(Vector2i.ZERO, img.get_size() - Vector2i.ONE)); o.append(c.r - c.g)
	return o
static func _do(now: Array[float], ground: Array[float]) -> float:
	var n := 0
	for i in now.size():
		if now[i] - ground[i] > 0.07: n += 1
	return n / float(now.size())

static func _t8(r: VfxSan) -> Dictionary:  # 30 quái, mọi vũ khí bậc 8, mọi kỹ năng, 20 giây
	r.still = false
	var kinds: Array[String] = ["rock_lizard", "rock_lizard", "wild_boar", "wild_monkey", "baby_lizard"]
	for i in 30:
		var a := TAU * i / 30.0; r.put(kinds[i % kinds.size()], r.tw.inside(r.AT + Vector3(cos(a), 0, sin(a)) * (4.0 + 1.5 * (i % 3))), false, 99999)
	r.frames.clear(); r.auto_hit(true)
	var t := 0.0; var wk := 0; var sk := 0; var nw := 0.0; var ns := 0.5; var shake := 0.0; var tele := 0; var full := 0; var draw := 0.0; var hat := 0
	while t < 20.0:
		await r.get_tree().process_frame; t += r.get_process_delta_time()
		if t >= nw: r.weapon(Data.weapons.fam_order[wk % 6], 71); wk += 1; nw += 3.0
		if t >= ns: r.cast(r.skill_ids()[sk % r.skill_ids().size()]); sk += 1; ns += 1.4
		shake = maxf(shake, r.tw._shake)
		var on_: int = r.tw._tele.filter(func(x: Telegraph) -> bool: return x.active).size(); tele = maxi(tele, on_)
		if on_ >= r.tw._tele.size(): full += 1
		draw = maxf(draw, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		if Engine.get_process_frames() % 30 == 0: hat = maxi(hat, SanVfx.particles(r.tw))
	var f := r.fps()
	return {"ok": shake <= 0.401 and full == 0, "text": "rung cao nhất %.2f (trần 0,40); vùng báo cùng lúc tối đa %d/%d, %d khung hết chỗ; fps %.0f, 1%% thấp %.0f (giờ máy, máy đang bận); lượt vẽ tối đa %d; hạt tối đa %d" % [shake, tele, r.tw._tele.size(), full, f.x, f.y, draw, hat]}

static func _t9(r: VfxSan) -> Dictionary:  # ném lao vào vách
	var wall := StaticBody3D.new(); wall.collision_layer = 1; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(5, 2.2, 0.5); cs.shape = bx; wall.add_child(cs)
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = bx.size; mi.mesh = bm; mi.material_override = FxRock.mat(Color("#8f877d")); wall.add_child(mi); r.tw.root.add_child(wall); var wz := r.AT.z - 2.8; wall.global_position = Vector3(r.AT.x, 1.1, wz)
	r.weapon("spear", 1); var e := r.put("wild_boar", r.AT + Vector3(0, 0, -5.0), true, 9999); var hp := e.health.hp
	await r.wait(0.4)
	r.tw.throw_weapon("spear", r.AT + Vector3.UP, e); await r.wait(0.75)
	var through := e.health.hp < hp; var behind := 0; var pos := ""
	for s: Dictionary in _live_spears(r):
		var z: float = (s.p as Vector3).z; pos += "%.1f " % (z - wz)
		if z < wz - 0.3: behind += 1
	await r.wait(2.0)
	r.tw.throw_ahead("spear", r.AT + Vector3.UP, r.AT + Vector3(0.5, 0, -4.6)); await r.wait(0.8)
	var behind2 := 0
	for s: Dictionary in _live_spears(r):
		var z: float = (s.p as Vector3).z; pos += "%.1f " % (z - wz)
		if z < wz - 0.3: behind2 += 1
	wall.queue_free()
	return {"ok": not through and behind + behind2 == 0, "text": "ném quái sau vách: %s, %d lao hiện sau vách; ném trượt qua vách: %d lao sau vách (z lao trừ z vách: %s; âm là sau vách)" % ["đạn XUYÊN vách và trừ máu" if through else "không trừ máu", behind, behind2, pos]}
