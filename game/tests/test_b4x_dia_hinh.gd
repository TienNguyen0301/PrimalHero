extends "res://tests/b4x_level.gd"
## Địa hình ba ngày đầu: đích nào cũng tới được ở mọi trạng thái cầu/tường, không gì sinh trong khối, giới hạn node và khối.
const HARD := ["cliff", "wall", "water", "boulder", "log", "gate", "rocks"]

func _ready() -> void:
	var p_ := (OS.get_cmdline_user_args() + PackedStringArray([""]))[0]; bat_dau("b4x_dia_hinh" + p_)
	for d in ([4, 5, 6, 7] if p_ in ["", "47"] else []): await _ngay_sau(d)
	if p_ == "47": het("B4X_DIA_HINH 47"); return
	for d in [1, 2, 3]: await _ngay(d)
	await _va_cham()
	await _ngay_mot()
	het("B4X_DIA_HINH")

func _ngay(d: int) -> void:
	await ngay(d)
	ok(tw.story != null and tw.terrain != null, "ngày %d: có chuyện và địa hình" % d)
	var so := tw.terrain.blocks.filter(func(o: Dictionary) -> bool: return o.type in HARD).size()
	ok(so >= 1 and so <= 20, "ngày %d: %d khối chắn (tối đa 20)" % [d, so])
	if d == 1: for q: Vector2 in [Vector2(22, 27), Vector2(12, 18), Vector2(5, 13), Vector2(-1, 4)]: ok(not tw.terrain.inside(Vector3(q.x, 0, q.y), 0.6), "chỗ trong hợp đồng %s không nằm trong khối" % q)
	var nn := dem_node(tw.hunt)
	ok(nn < 700, "ngày %d: %d node dưới đất (< 700)" % [d, nn])
	var nha := tw.player.global_position
	var dich: Array = []
	for s: Dictionary in tw.story.steps:
		if String(s.type) in ["lure", "break"]:
			if not tw.terrain.find(s.into).is_empty(): dich.append(["đứng dụ " + s.id, tw.story._stand(s, tw.terrain.find(s.into))])
			for q: Vector3 in StoryDay._spots(s, "from"): dich.append(["chỗ lợn " + s.id, q])
		elif s.has("at") and String(s.get("scene", "")) == "" and String(s.get("look", "")) != "ember":  # mảnh ấm nằm trong đá, kiểm sau khi nứt
			for q: Vector3 in StoryDay._spots(s): dich.append([s.id, q])
	var trong := dich.filter(func(q: Array) -> bool: return tw.terrain.inside(q[1], 0.45))
	ok(trong.is_empty(), "ngày %d: không điểm việc hay chỗ sinh quái nào nằm trong khối %s" % [d, trong])
	for q: Dictionary in tw._nodes:
		if not _trong_hoc(q.p): dich.append(["mỏ %s" % [q.p], q.p])
	for c: Dictionary in tw._clusters: dich.append(["cụm %s" % [c.c], c.c])
	var sinh := tw.enemies.filter(func(e: Enemy) -> bool: return tw.terrain.inside(e.global_position, float(e.def.radius) * 0.6))
	ok(sinh.is_empty(), "ngày %d: không quái nào đang đứng trong khối (%d con)" % [d, tw.enemies.size()])
	if d == 2: ok(tw.guide.path(nha, Vector3(-23, 0, -14.3))[-1].distance_to(Vector3(-23, 0, -14.3)) > 2.0 if not tw.guide.path(nha, Vector3(-23, 0, -14.3)).is_empty() else true, "hốc bí mật: chưa phá vách thì mỏ đá nằm kín")
	for q: Vector3 in [Vector3(-23, 0, -14.3)] if d == 2 else []: ok(tw._nodes.any(func(n_: Dictionary) -> bool: return n_.p.distance_to(q) < 0.5), "mỏ trong hốc có thật")
	_toi(d, "nguyên", nha, dich)
	_rong(d, "nguyên", nha)
	for o: Dictionary in tw.terrain.blocks.duplicate():
		if o.type == "wall": tw.terrain.break_wall(o.id)
		elif o.type == "log": tw.terrain.drop_log(o.id)
		elif o.id == "boulder": ok(tw.terrain.hit_boulder(o.id) == 1 and not tw.terrain.find(o.id).is_empty(), "cú húc đầu: đá nứt, còn đứng"); await sec(0.5); ok(tw.terrain.hit_boulder(o.id) == 2, "cú thứ hai: đá vỡ")
	await sec(1.2)
	if d == 1: dich.append(["cục lửa", Vector3(-6, 0, 0)]); ok(tw.terrain.find("boulder").is_empty() and tw.terrain.find("chan_tat").is_empty() and not tw.terrain.inside(Vector3(-6, 0, 0), 0.6) and tw.terrain.hit_boulder("boulder") == 0, "đá vỡ tung: giữa sân đứng được, đống đá chặn đường tắt cũng mở")
	if d == 2: dich.append(["mỏ trong hốc", Vector3(-23, 0, -14.3)])
	_toi(d, "sau khi vỡ/đổ", nha, dich)
	_rong(d, "sau khi vỡ/đổ", nha)

func _ngay_sau(d: int) -> void:  # ngày 4 tới 7: cây đá nào thấy thì tới được, không gì mọc trong khối đá, không vượt trần khối và node
	await ngay(d, {"bench": 1, "tower": 1, "fence": 1}); await sec(0.3); var nha := tw.player.global_position
	var so := tw.terrain.blocks.filter(func(o: Dictionary) -> bool: return o.type in HARD).size(); var nn := dem_node(tw.hunt)
	ok(so >= 1 and so <= 20 and nn < 700, "ngày %d: %d khối chắn (tối đa 20), %d node (< 700)" % [d, so, nn])
	var sinh := tw.enemies.filter(func(e: Enemy) -> bool: return tw.terrain.inside(e.global_position, float(e.def.radius) * 0.6))
	ok(sinh.is_empty(), "ngày %d: không quái nào đang đứng trong khối (%d con)" % [d, tw.enemies.size()])
	var trong := tw._nodes.filter(func(n: Dictionary) -> bool: return tw.terrain.inside(n.p, 0.3)).map(func(n: Dictionary) -> Vector3: return n.p)
	ok(trong.is_empty(), "ngày %d: không cây đá nào mọc trong khối %s" % [d, trong])
	var dich: Array = []
	for q: Dictionary in tw._nodes: dich.append(["mỏ %s" % [q.p], q.p])
	for c: Dictionary in tw._clusters: dich.append(["cụm %s" % [c.c], c.c])
	_toi(d, "nguyên", nha, dich)

func _trong_hoc(q: Vector3) -> bool: return q.x > -26.0 and q.x < -20.0 and q.z > -17.0 and q.z < -11.8  # sau vách nứt nhỏ

func _toi(d: int, tt: String, tu: Vector3, dich: Array) -> void:
	var hong: Array = []
	for q: Array in dich:
		var r := tw.guide.path(tu, q[1])
		if r.is_empty() or Vector2(r[-1].x - q[1].x, r[-1].z - q[1].z).length() > 2.6: hong.append(q[0])
	ok(hong.is_empty(), "ngày %d (%s): mũi tên tìm được đường tới đủ %d đích %s" % [d, tt, dich.size(), hong])

func _rong(d: int, tt: String, tu: Vector3) -> void:  # lối ≥ 3,5 m: phình mọi khối thêm 1,75 m mà vẫn còn đường tới chỗ chính
	var g := AStarGrid2D.new(); var c := 0.5; g.region = Rect2i(-62, -62, 160, 160); g.cell_size = Vector2.ONE; g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; g.update()
	for o: Dictionary in tw.terrain.blocks:
		if o.type not in HARD or o.body == null and o.solid == null: continue
		if o.solid == null or o.body.collision_layer == 0: continue
		for i in range(-62, 98):
			for j in range(-62, 98):
				if tw.terrain.dist(o, Vector3(i * c, 0, j * c)) < 1.7: g.set_point_solid(Vector2i(i, j))
	var chinh: Dictionary = {1: [Vector3(22, 0, 27), Vector3(13, 0, 19), Vector3(4, 0, 11), Vector3(-1, 0, 4)], 2: [Vector3(17, 0, 15), Vector3(-6, 0, 2), Vector3(-13.7, 0, -12), Vector3(-6, 0, -24)], 3: [Vector3(2, 0, 9), Vector3(25.5, 0, 6), Vector3(25.5, 0, -6), Vector3(6, 0, -14), Vector3(-7, 0, -20), Vector3(-13.5, 0, -23.6)]}
	var hong: Array = []
	for q: Vector3 in chinh[d]:
		var a := Vector2i(roundi(tu.x / c), roundi(tu.z / c)); var b := Vector2i(roundi(q.x / c), roundi(q.z / c))
		if g.is_point_solid(b) or g.get_id_path(a, b).is_empty(): hong.append(q)
	ok(hong.is_empty(), "ngày %d (%s): lối đi chính rộng từ 3,5 m %s" % [d, tt, hong])

func _di(tu: Vector3, huong: Vector2, s: float) -> Vector3:
	await dat(tu); tw.story.idx = tw.story.steps.size(); tw._clear_enemies()
	for i in int(s * 60): p.move_input = huong; await get_tree().physics_frame
	p.move_input = Vector2.ZERO; return p.global_position

func _va_cham() -> void:
	await ngay(2)
	var q := await _di(Vector3(8, 0, -1.5), Vector2(0, -1), 1.5)
	ok(q.z > -3.5, "vách chắn hero (z=%.1f)" % q.z)
	q = await _di(Vector3(11, 0, 9), Vector2(-1, -1).normalized(), 1.5)
	ok(q.x + q.z > 13.0, "tường nứt còn nguyên thì chắn (%.1f, %.1f)" % [q.x, q.z])
	tw.terrain.break_wall("nut"); await sec(0.2)
	q = await _di(Vector3(11, 0, 9), Vector2(-1, -1).normalized(), 1.5)
	ok(q.x + q.z < 11.0, "tường vỡ thì đi qua được (%.1f, %.1f)" % [q.x, q.z])
	await ngay(3)
	ok(p.collision_mask & Terrain.WATER != 0, "hero vướng nước sâu")
	var e := tw.spawn("rock_lizard", Vector3(12, 0, 8))
	ok(e.collision_mask & Terrain.WATER != 0, "quái thường vướng nước sâu")
	var nuoc: Array = tw.terrain.blocks.filter(func(o: Dictionary) -> bool: return o.type == "water")
	ok(nuoc.all(func(o: Dictionary) -> bool: return o.body.collision_layer == Terrain.WATER), "nước sâu nằm riêng lớp %d: đạn (lớp 1) bay qua" % Terrain.WATER)
	tw._clear_enemies()
	q = await _di(Vector3(-8, 0, 5), Vector2(0, -1), 1.5)
	ok(q.z > 1.8, "nước sâu chắn hero (z=%.1f)" % q.z)
	q = await _di(Vector3(2, 0, 5), Vector2(0, -1), 1.5)
	ok(q.z > 1.8, "gỗ còn dựng thì chưa qua được (z=%.1f)" % q.z)
	q = await _di(Vector3(25.5, 0, 5), Vector2(0, -1), 2.0)
	ok(q.z < -2.5, "bãi cạn lội qua được (z=%.1f)" % q.z)
	tw.terrain.drop_log("log"); await sec(1.2)
	q = await _di(Vector3(2, 0, 5), Vector2(0, -1), 2.0)
	ok(q.z < -2.5, "cầu hạ thì đi qua được (z=%.1f)" % q.z)

func _dai(a: Vector3, b: Vector3) -> float:  # độ dài đường tìm được, vô cực nếu không tới
	var r := tw.guide.path(a, b)
	if r.is_empty() or r[-1].distance_to(b) > 2.6: return INF
	var s := 0.0
	for i in r.size() - 1: s += r[i].distance_to(r[i + 1])
	return s
func _ho(l: Array, r: float) -> Array:  # các điểm dọc đường có vật chặn gần hơn r mét
	var o: Array = []; var pts := PackedVector2Array()
	for a: Array in l: pts.append(Vector2(a[0], a[1]))
	for q: Array in CanhNgay1.along(pts, 0.6, 1.0):
		var p := Vector3(q[0].x, 0, q[0].y)
		if p.x > 31.0 or p.distance_to(Vector3(-6, 0, 0)) < 4.5 or p.distance_to(Vector3(23, 0, 17.5)) < 2.0: continue  # cuối đường là mốc: Đá Lửa, gò đá
		for s: Array in tw.solids:
			var d: Vector3 = p - (s[0] as Vector3); d.y = 0.0; var k := 0.0
			if s[1].z == 0.0: k = d.length() - s[1].x * 0.5
			else: d = d.rotated(Vector3.UP, -float(s[2])); k = Vector2(maxf(0.0, absf(d.x) - s[1].x * 0.5), maxf(0.0, absf(d.z) - s[1].z * 0.5)).length()
			if k < r: o.append([snappedf(p.x, 0.1), snappedf(p.z, 0.1), s[0]]); break
	return o

func _ngay_mot() -> void:  # đất săn ngày 1 dựng cảnh riêng
	await ngay(1)
	var c: Dictionary = tw.def.canh
	ok(float(tw.def.halt_z) == 6.0, "rùa dừng ở z = 6")
	ok(_ho(c.main, 1.7).is_empty(), "đường chính thông rộng từ 3,4 m, không vật chặn lấn vào %s" % [_ho(c.main, 1.7).slice(0, 4)])
	for l: Array in c.side: ok(_ho(l.slice(0, l.size()), 0.7).filter(func(q: Array) -> bool: return Vector2(q[0] - l[-1][0], q[1] - l[-1][1]).length() > 3.5).is_empty(), "đường phụ đi được %s" % [_ho(l, 0.7).slice(0, 4)])
	var dong := _dai(Vector3(-2, 0, 3.5), Vector3(12, 0, 5))
	ok(dong > 22.0, "chưa vỡ đá: đường tắt bị chặn, phải đi vòng (%.0f m)" % dong)
	tw.terrain.shatter("boulder"); tw.terrain.shatter("boulder"); await sec(1.2)
	var mo := _dai(Vector3(-2, 0, 3.5), Vector3(12, 0, 5))
	ok(mo < 17.0, "vỡ đá: đường tắt mở (%.0f m)" % mo)
	ok(_ho(c.tat, 1.2).is_empty(), "đường tắt thông %s" % [_ho(c.tat, 1.2).slice(0, 4)])
	tw.shell.position.z = 6.0; tw.shell.reset_physics_interpolation(); await sec(0.2)
	ok(_dai(Vector3(34, 0, 16), tw.shell.tail()) < 30.0, "từ cuối đường tắt tới đuôi rùa được %s" % tw.shell.tail())
	await ngay(1)
	var go: CanhGo = tw.story.terrain.root.find_children("*", "", true, false).filter(func(q: Node) -> bool: return q is CanhGo)[0]
	ok(not go.awake and not tw._special.has("chest"), "gò đá đang ngủ, chưa thấy rương")
	await dat(Vector3(21.5, 0, 21.5)); await sec(7.0)
	ok(go.awake and tw._special.has("chest") and go.position.distance_to(go.at) > 3.0, "tới gần thì gò đứng dậy bỏ đi, lộ rương")
	var truoc := tw.bag_n()
	await dat(go.at + Vector3(-1.2, 0, 0.6)); await sec(2.5)
	ok(not tw._special.has("chest"), "tới nơi thì mở được rương (túi %d → %d)" % [truoc, tw.bag_n()])
