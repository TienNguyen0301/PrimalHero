extends "res://tests/b4x_level.gd"
## Đo mũi tên dẫn đường: cho hero chạy theo đường ngắn nhất thật rồi so từng khung hình hướng mũi tên đang chỉ với hướng nên đi.
## Hướng nên đi = điểm xa nhất trên đường còn chạy thẳng tới được. In độ lệch trung bình, tỉ lệ lệch quá 25 và 60 độ, số lần quay ngoắt.
var gu: TurtleGuide

func _ready() -> void:
	bat_dau("do_mui_ten"); var d := 1
	for a in OS.get_cmdline_user_args(): if a.begins_with("ngay="): d = int(a.substr(5))
	await ngay(d); gu = tw.guide
	for e in tw.enemies.duplicate(): if is_instance_valid(e): e.queue_free()
	tw.enemies.clear(); tw._clusters.clear()
	var di: Array = []
	for s: Dictionary in tw.story.steps: if s.has("at"): di.append(v(s.at))
	if d == 1 and di.size() > 1: di.insert(1, Vector3(12, 0, 18))
	for i in di.size(): await _chay("toi dich %d %s" % [i, di[i]], di[i], false)
	if tw.terrain.has_method("hit_boulder"):  # ngày 1 mới: đá vỡ thì mở lối tắt
		await _chay("ve rua, loi tat con dong", Vector3.ZERO, true)
		for i in 2: tw.terrain.call("hit_boulder", "boulder"); await sec(0.8)
		await sec(1.0); await shut()
		if not di.is_empty(): p.global_position = di[-1] + Vector3(2, 0, 4); p.reset_physics_interpolation(); await sec(0.4)
	await _chay("ve rua", Vector3.ZERO, true)
	p.global_position = tw.shell.mid() + Vector3(-tw.shell.half().x - 6.0, 0, -8); p.reset_physics_interpolation(); await sec(0.5)
	await _chay("ve rua tu ben hong", Vector3.ZERO, true)
	het("DO_MUI_TEN")

func _dich(ve: bool, q: Vector3) -> Vector3:
	return tw.shell.tail() * Vector3(1, 0, 1) if ve else q

func _nen(a: Vector3, b: Vector3) -> Vector3:  # điểm xa nhất còn chạy thẳng tới được
	var r := gu.path(a, b)
	if r.size() < 2: return b
	r.append(b); var o := r[1]
	for k in range(r.size() - 1, 0, -1):
		var q := r[k]; var ok_ := true; var m_ := ceili(a.distance_to(q) / 0.2)
		for i in range(2, m_):
			if gu._grid.is_point_solid(gu._cell(a.lerp(q, float(i) / m_))): ok_ = false; break
		if ok_: o = q; break
	return o

func _chay(ten: String, q: Vector3, ve: bool) -> void:
	var lech: Array[float] = []; var ngoat := 0; var cu := INF; var t := 0.0; var cham := 0
	gu._t = 0.0; gu._ht = 0.0; await get_tree().process_frame
	while t < 30.0:
		var a := p.global_position * Vector3(1, 0, 1); var b := _dich(ve, q)
		if ve: b = _quanh_rua(a, b)
		if a.distance_to(_dich(ve, q)) < 5.0: break
		if not ve: gu.goal = {"p": q}; gu._t = maxf(gu._t, 0.02) if fmod(t, 0.3) > 0.02 else 0.0; _ep(q, t)
		var d := (_nen(a, b) - a) * Vector3(1, 0, 1); m.hud.joy.value = Vector2(d.x, d.z).normalized(); tw.cyc.left = 99.0
		if m.open: await shut()
		get_tree().paused = false; p.combat.target = null
		await get_tree().physics_frame; await get_tree().process_frame; t += 1.0 / 60.0
		var y: float = gu._hyaw if ve else gu._yaw
		if t > 0.6:
			lech.append(rad_to_deg(absf(angle_difference(y, atan2(d.x, d.z)))))
			if cu != INF and absf(angle_difference(y, cu)) > 0.9: ngoat += 1
			if int(t * 60) % 30 == 0: cu = y
	m.hud.joy.value = Vector2.ZERO
	var tb := 0.0; var h25 := 0; var h60 := 0; var mx := 0.0
	for x in lech: tb += x; h25 += int(x > 25.0); h60 += int(x > 60.0); mx = maxf(mx, x)
	var z := maxf(1.0, lech.size())
	print("DO %s | %.1f s | lệch tb %.0f độ | >25: %.0f%% | >60: %.0f%% | lớn nhất %.0f | quay ngoắt %d" % [ten, t, tb / z, 100.0 * h25 / z, 100.0 * h60 / z, mx, ngoat])

func _quanh_rua(a: Vector3, b: Vector3) -> Vector3:  # thân rùa chắn đường thẳng thì góc thân phải vòng qua
	var c := tw.shell.mid(); var h := tw.shell.half(); var r := Rect2(c.x - h.x, c.z - h.y, h.x * 2, h.y * 2); var s := 1.0 if a.x > c.x else -1.0
	var sau := Vector3(c.x + s * (h.x + 1.2), 0, c.z + h.y + 1.0); var truoc := Vector3(sau.x, 0, c.z - h.y - 1.2)
	for q: Vector3 in [b, sau, truoc]:
		var cat := false
		for i in range(1, 60):
			var w := a.lerp(q, i / 60.0); cat = cat or r.has_point(Vector2(w.x, w.z))
		if not cat: return q
	return sau

func _ep(q: Vector3, t: float) -> void:  # bỏ pick() của chuyện, tính lại đúng nhịp 0,3 giây như Guide._process
	if gu.has_method("plan"):
		if fmod(t, 0.3) < 1.0 / 60.0: gu.set("lane", gu.call("plan", p.seen(), q, gu.get("lane")))
	elif fmod(t, 0.3) < 1.0 / 60.0:
		var a := p.seen(); var r := gu.path(a, q); gu.next = gu.ahead(a, r) if r.size() > 2 else q
		if Vector2(gu.next.x - a.x, gu.next.z - a.z).length() < 2.2:
			for w in r:
				if Vector2(w.x - a.x, w.z - a.z).length() >= 2.2: gu.next = w; break
	gu._t = 9.0
