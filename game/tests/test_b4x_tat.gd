extends "res://tests/b4x_level.gd"
## Ngày 1 chơi chậm (không giới hạn giờ) và Cụ Rùa đi đón ở cửa lối tắt sau khi lấy lửa.
const NGA := Vector3(-4, 0, 3)  # chỗ lối tắt rẽ khỏi đường cũ

func dai(a: Vector3) -> Array:  # [số mét tới đuôi Cụ theo mũi tên, có đi lối tắt không]
	var gu := tw.guide as TurtleGuide; var t := tw.shell.tail() * Vector3(1, 0, 1); var r := gu.path(a, t); var o := 0.0; var cu := a; var tat := false
	for q in r:
		o += Vector2(q.x - cu.x, q.z - cu.z).length(); cu = q; tat = tat or Vector2(q.x - 24.0, q.z - 11.0).length() < 3.5
	return [o + Vector2(t.x - cu.x, t.z - cu.z).length() if not r.is_empty() else -1.0, tat]

func _ready() -> void:
	bat_dau("test_b4x_tat"); await ngay(1)
	ok(tw.cyc.total <= 0.0 and tw.cyc.phase == DayCycle.P.DAY, "ngày 1 không giới hạn giờ")
	await sec(8.0); ok(tw.at == "hunt", "vừa xuống, đứng ngắm 8 giây ở chân cầu thang: không bị kéo ngược lên lưng Cụ")
	p.global_position = Vector3(20, 0, 26); p.reset_physics_interpolation()  # đứng giữa rừng, xa cầu thang
	Engine.time_scale = 10.0; await sec(300.0); Engine.time_scale = 1.0; await shut()
	ok(tw.at == "hunt" and tw.cyc.phase == DayCycle.P.DAY and tw.slack(80.0) > 100.0, "đứng yên 300 giây dưới đất: vẫn là ban ngày, không báo trễ")
	var z0 := tw.shell.position.z; var cu: Array = dai(NGA)
	for i in 2: tw.terrain.call("hit_boulder", "boulder"); await sec(0.8)
	await sec(1.5); await shut()
	var dong: Array = dai(NGA)
	ok(absf(tw.shell.position.z - z0) < 0.5, "chưa lấy lửa thì Cụ vẫn nằm yên (z %.1f)" % tw.shell.position.z)
	Story.mark("cuu_dan"); tw.story.idx = tw.story.steps.size(); p.global_position = Vector3(-6, 0, 2); p.reset_physics_interpolation(); Story.mark("manh_am")
	await sec(0.5); var gd := tw.guide as TurtleGuide; var ln: PackedVector3Array = gd.plan(NGA, gd._tail(), PackedVector3Array()); var qua := false
	for q in ln: qua = qua or Vector2(q.x - 24.0, q.z - 11.0).length() < 6.0
	ok(qua, "vừa lấy lửa: mũi tên chỉ ngay vào lối tắt, không đợi Cụ tới nơi")
	await sec(1.0); ok(tw.shell.speed > 2.0, "lấy lửa: Cụ đứng dậy đi tới (%.1f m/s)" % tw.shell.speed)
	await sec(9.0)
	var t := tw.shell.tail()
	ok(tw.shell.speed == 0.0 and absf(tw.shell.position.z - 4.0) < 0.3, "tới cửa lối tắt thì nằm lại (z %.1f, đuôi %.1f, %.1f)" % [tw.shell.position.z, t.x, t.z])
	var st := tw.hunt.get_node_or_null("cau_thang") as Node3D
	ok(st != null and st.position.distance_to(t * Vector3(1, 0, 1)) < 0.2, "cầu thang đi theo đuôi")
	var moi: Array = dai(NGA)
	print("MÉT từ chỗ rẽ: đường cũ (Cụ nằm cũ, đá chưa vỡ) %.0f | đá vỡ, Cụ chưa đi %.0f (lối tắt: %s) | Cụ đã đón %.0f (lối tắt: %s)" % [cu[0], dong[0], dong[1], moi[0], moi[1]])
	ok(moi[1] and moi[0] > 0.0 and moi[0] < cu[0] - 5.0, "mũi tên chọn lối tắt và ngắn hơn đường cũ")
	var c0 := tw.shell.mid(); var h0 := tw.shell.half(); var gu := tw.guide as TurtleGuide; var sai := 0; var do_ := 0  # đứng sát quanh nửa sau thân Cụ: mũi tên luôn đi về phía đuôi
	for g in range(10, 171, 10):
		var q := Vector3(c0.x + cos(deg_to_rad(g)) * h0.x * 1.03, 0, c0.z + sin(deg_to_rad(g)) * h0.y * 1.03); var l: PackedVector3Array = gu.plan(q, tw.shell.tail(), PackedVector3Array())
		var n := gu.along(q, l, TurtleGuide.LOOK) - q; do_ += 1
		var v := (tw.shell.tail() - q) * Vector3(1, 0, 1); if rad_to_deg(Vector2(n.x, n.z).angle_to(Vector2(v.x, v.z))) > 75.0 or rad_to_deg(Vector2(n.x, n.z).angle_to(Vector2(v.x, v.z))) < -75.0: sai += 1; print("   SAI ở góc ", g, " chỉ ", n, " đích ", v)
	ok(sai == 0, "sát thân Cụ ở %d chỗ: mũi tên không chỗ nào quay lưng lại cầu thang (%d sai)" % [do_, sai])
	for q: Vector3 in [Vector3(29.5, 0, 13.5), Vector3(24, 0, 11), Vector3(33, 0, 16)]:  # cửa lối tắt giữa hai hàng đá
		var c := tw.shell.mid(); var h := tw.shell.half()
		ok(Vector2((q.x - c.x) / h.x, (q.z - c.z) / h.y).length() > 1.0, "thân Cụ không bít cửa lối tắt tại %s" % q)
	tw.bag = {"wood": 10, "stone": 15}; p.global_position = Vector3(31, 0, 15.5); p.reset_physics_interpolation(); await sec(0.3)
	for i in 60:
		if tw.at == "back": break
		var d := tw.shell.tail() - p.global_position; m.hud.joy.value = Vector2(d.x, d.z).normalized(); await sec(0.1)
	m.hud.joy.value = Vector2.ZERO
	ok(tw.at == "back", "đi theo lối tắt là lên được lưng Cụ")
	await canh(8.0)
	ok(Story.flag("lua_bep") and tw.cyc.phase == DayCycle.P.DAY, "chơi chậm vẫn có cảnh lửa về bếp, chưa vào đêm")
	p.global_position = tw.plot_pos("tower"); p.reset_physics_interpolation(); await canh(6.0)
	ok(Tribe.lv("tower") == 1, "dựng được chòi")
	for i in 80:
		if tw.night_warn > 0.0: break
		await sec(0.25)
		if m.open: await shut()
	var h := tw.home_goal(); var cong := TurtleWorld.BACK + ZoneBuilder.v3(tw.gates()["W"].p)
	ok(h.get("word", "") == "Đêm tới!" and (h.p as Vector3).distance_to(cong) < 3.0, "đang báo đêm: đích là cổng tây cạnh chòi (%s)" % [h.get("word", "")])
	await canh(14.0)
	ok(tw.cyc.phase == DayCycle.P.NIGHT, "dựng chòi xong trời tự tối")
	# đang đi mà hero đã tới đuôi: vẫn lên được
	await ngay(1); Story.mark("cuu_dan"); Story.mark("manh_am"); await sec(2.0)
	ok(tw.shell.speed > 1.0, "Cụ đang đi")
	p.global_position = tw.shell.tail() * Vector3(1, 0, 1) + Vector3(0, 0, 6.0); p.reset_physics_interpolation(); await sec(0.3)
	for i in 60:
		if tw.at == "back": break
		var d := tw.shell.tail() - p.global_position; m.hud.joy.value = Vector2(d.x, d.z).normalized(); await sec(0.1)
	m.hud.joy.value = Vector2.ZERO
	ok(tw.at == "back", "Cụ đang đi vẫn lên được")
	await canh_ap_mat()
	await go_thuc()
	het("B4X_TAT")

## Lửa về, đang giữ cần: cảnh áp mặt không bị huỷ, hero đứng yên, và quyền điều khiển luôn trả lại.
func canh_ap_mat() -> void:
	await ngay(1); Story.mark("cuu_dan"); Story.mark("manh_am"); tw.story.idx = tw.story.steps.size(); tw.board()
	m.hud.joy.value = Vector2(0.3, 0)  # đi ngang: phía trước là bếp, đi thẳng thì đụng
	for i in 40:
		if tw.hold_t > 0.0: break
		await sec(0.1); await shut()
	ok(tw.hold_t > 0.0 and tw.hold_t <= TurtleWorld.HOLD_MAX and tw.cine.has("look"), "giữ cần lúc Cụ mở mắt: máy vẫn áp vào mặt")
	await sec(0.6); var cho := p.global_position; await sec(0.8)
	ok(tw.cine.has("look") and p.global_position.distance_to(cho) < 0.1 and not tw.guide._arrow.visible and not tw.guide._ring.visible and not tw.guide._mark.visible, "trong cảnh: hero đứng yên, không mũi tên, không vòng đích (%.2f)" % p.global_position.distance_to(cho))
	for i in 30:
		if tw.hold_t <= 0.0: break
		await sec(0.1)
	cho = p.global_position; await sec(0.5)
	ok(tw.hold_t == 0.0 and tw.cine.is_empty() and p.global_position.distance_to(cho) > 0.5, "hết cảnh: vẫn đang giữ cần thì hero đi ngay")
	m.hud.joy.value = Vector2.ZERO
	for cach: String in ["vao_dem", "roi_lung"]:
		p.global_position = TurtleWorld.BACK + Vector3(0, 0, 2); tw.hold(99.0); ok(tw.hold_t <= TurtleWorld.HOLD_MAX, "giữ tay không quá %.1f giây" % TurtleWorld.HOLD_MAX)
		if cach == "vao_dem": tw.ring_bell(); await sec(0.3); await shut()
		else: tw.leave(); await sec(0.8); await shut()
		ok(tw.hold_t == 0.0, "%s: trả quyền điều khiển ngay" % cach)

## Gò đá nằm đúng đường chặt gỗ: cây gần nhất sau khi cứu bạn là cây kề gò, đứng chặt cây ấy là gò thức; rương còn đó thì mũi tên rủ mở.
func go_thuc() -> void:
	await ngay(1); var go: CanhGo = tw.story.terrain.root.find_children("*", "", true, false).filter(func(q: Node) -> bool: return q is CanhGo)[0]
	var cuu := v(Story.day().steps[0].at); var cay: Vector3 = tw.nearest_node("wood", cuu).p
	ok(cay.distance_to(Vector3(19.8, 0, 20.6)) < 0.1 and not go.awake, "cứu bạn xong, cây gần nhất là cây kề gò (%s)" % cay)
	Story.mark("cuu_dan"); tw.story.idx = 1
	var xa := cay + (cay - go.at).normalized() * 1.6  # đứng chặt ở phía xa gò nhất
	ok(not tw.guide.path(cuu, cay).is_empty(), "đi từ chỗ cứu tới cây được")
	await dat(xa); await sec(8.0)
	ok(go.awake and tw._special.has("chest"), "chặt cây gần nhất là gò thức, lộ rương (cách gò %.1f)" % xa.distance_to(go.at))
	ok(int(tw.story.gathered.get("wood", 0)) in range(5, 10) and (tw.story.aim().get("p", Vector3.INF) as Vector3).distance_to(tw.special_pos("chest")) < 0.1, "một cây chưa đủ 10 gỗ (%d), mũi tên chỉ rương" % int(tw.story.gathered.get("wood", 0)))
	ok(not tw.guide.path(p.global_position, tw.special_pos("chest")).is_empty(), "từ cây tới rương không kẹt")
	await dat(tw.special_pos("chest") + Vector3(-1.2, 0, 0.6)); await sec(2.5)
	ok(not tw._special.has("chest") and int(tw.story.gathered.get("wood", 0)) >= 10, "mở rương là đủ 10 gỗ (%d)" % int(tw.story.gathered.get("wood", 0)))
