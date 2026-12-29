extends "res://tests/test_b43_map.gd"
## Phương án A: mảnh cây, đá, thạch anh diễn xong thì gỡ hẳn thay vì để ẩn suốt ngày. Gốc cây, đá vụn ở lại; đang diễn thì không được gỡ sớm; chặt nhanh, chặt chậm, dân chặt, bỏ dở hay dọn bản đồ giữa chừng đều không lỗi.
## Nhịp chặt thật 0,56 giây ngắn hơn lúc mảnh đỉnh bay (0,62 giây) nên nhát cuối ném lại đúng mảnh đang bay đó.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b43_manh.json"; Progress.store = SaveStore.new(SV); _xoa(); var t0 := Time.get_ticks_msec()
	await land(5, 1); get_tree().paused = false; tw.set_physics_process(false); _ngay_(5, 5); Tribe.d()["route"] = ""; await _dung()
	await _nhip(); await _nguoi(); await _dan(); await _mo_giua(); await _don()
	print("B43_MANH: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)

func _dung() -> void:
	tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw._clear_enemies(); tw._clusters.clear(); tw.at = "hunt"; tw.zone = "hunt"; tw.root = tw.hunt; tw.solids = tw._hsol; tw._fades = tw._hfade; tw.guide.org = Vector3(8, 0, 5); tw.guide.build(); await get_tree().process_frame
func _kh(k: int) -> void: for i in k: await get_tree().process_frame
func _dem(h: Node) -> int:
	var k := 0
	for c in h.get_children(true): if not c.is_queued_for_deletion(): k += 1 + _dem(c)
	return k
func _con(h: Harvest) -> int:  # mảnh rời còn nằm trong cây node: 6 mảnh đá, hoặc bản lề kèm tán và vết chém
	var k := 0
	for c in h.find_children("*", "Node3D", true, false):
		if not c.is_queued_for_deletion() and (String(c.name) in ["c1", "c2", "c3", "c4", "c5", "c6", "top", "cut"]): k += 1
	return k
func _day() -> Array: return tw.hunt.find_children("*", "", true, false).filter(func(q: Node) -> bool: return q is Harvest)
func _hien(h: Harvest) -> Array: return Toon.meshes(h).filter(func(q: MeshInstance3D) -> bool: return q.is_visible_in_tree()).map(func(q: MeshInstance3D) -> String: return String(q.name))

func _nhip() -> void:  # ba loại × bốn nhịp: đập dồn trong một khung, nhanh, đúng nhịp game, thong thả
	var z := ZoneBuilder.new(tw, tw.hunt); var x := 0
	for k: Array in [["cây", "wood", false], ["đá", "stone", false], ["thạch anh", "stone", true]]:
		for cho: int in [0, 6, 34, 90]:
			x += 1; var h := Harvest.make(z, k[1], Vector3(-20 + 3 * x, 0, 24), 0.4 * x, 1.0, 0.0, k[2]); var n0 := _dem(h); var ten := "%s, cách %d khung" % [k[0], cho]; var som: Array = []
			for i in 4:
				h.hit(h.global_position + Vector3(0, 0, 2), 3 - i, 4)
				if i < 3: await _kh(cho)
				if k[1] == "wood" and (_con(h) != 2 or not is_instance_valid(h._hinge)): som.append("nhát %d" % (i + 1))
				if k[1] == "stone" and i < 3 and _con(h) < (5 if cho > 37 else 6) + int(i < 2 and cho > 37): som.append("nhát %d còn %d" % [i + 1, _con(h)])
			var dien := 57 if k[1] == "wood" else 34  # khung cuối cùng còn đang diễn: cây 0,42+0,18+0,16+0,24 giây, đá 0,62 giây
			await _kh(dien); if _con(h) < (2 if k[1] == "wood" else 5): som.append("lúc đang diễn còn %d" % _con(h))
			await _kh(20); var hien := _hien(h)
			ok(som.is_empty(), "%s: đang diễn thì chưa mảnh nào bị gỡ %s" % [ten, som]); ok(_con(h) == 0 and h.gone and _dem(h) == n0 + 1, "%s: diễn xong thì gỡ hết mảnh (còn %d), %d node gồm gốc model và lưới gốc, lúc chưa chặt %d" % [ten, _con(h), _dem(h), n0])
			ok(hien.size() == 1 and is_instance_valid(h._body), "%s: gốc hoặc đá vụn vẫn hiện %s" % [ten, hien])
			var c := _dem(h); h.hit(h.global_position + Vector3(0, 0, 2), 0, 4); h.hint(false); h._dim(); await _kh(3); ok(_dem(h) == c, "%s: đập thêm vào chỗ đã hết thì không có gì xảy ra" % ten); h.queue_free()

func _nguoi() -> void:  # người chơi đứng cạnh, để game tự chặt đúng nhịp, chặt hết ba mỏ mỗi loại
	await _dung(); tw.set_physics_process(true); tw.cyc.start(DayCycle.P.DAY, 999.0); p.health.immune = true; tw._pack_t = 999.0; tw._alpha = true; m.hud.set_process(false); var xong := 0; var xau: Array = []
	for kind: String in ["wood", "stone"]:
		var l: Array = tw._nodes.filter(func(q: Dictionary) -> bool: return q.kind == kind)
		for q: Dictionary in l.slice(0, 3):
			var h: Harvest = q.n; tw.bag = {"wood": 0, "stone": 0}; p.global_position = tw.inside(q.p + Vector3(1.4, 0, 0.3)); p.move_input = Vector2.ZERO; var i := 0
			while int(q.left) > 0 and i < 400: i += 1; await get_tree().physics_frame
			tw._fades = tw._hfade; p.global_position = tw.inside(q.p + Vector3(0, 0, -1.5)); await _kh(12); p.global_position = tw.inside(q.p + Vector3(0, 0, 9)); await _kh(90)  # đứng khuất sau cây cho mờ, bước ra cho rõ lại
			xong += int(h.gone); if _con(h) != 0 or _hien(h).size() != 1 or tw._hsol.any(func(s: Array) -> bool: return s[1].z == 0.0 and _xa(s[0], q.p) < 0.05): xau.append([kind, _con(h), _hien(h)])
	tw.set_physics_process(false); ok(xong == 6 and xau.is_empty(), "người chơi chặt %d mỏ đúng nhịp game: mảnh gỡ hết, gốc còn, không chắn đường %s" % [xong, xau])

func _dan() -> void:  # dân chặt lặp đi lặp lại cùng một cây: không bao giờ hết nên không được gỡ mảnh nào
	await _dung(); tw.cyc.start(DayCycle.P.DAY, 999.0); var ds: Array = tw.work.map(func(q: Dictionary) -> Harvest: return q.n); var i := 0
	while i < 5400:
		i += 1; var w0: Worker = tw.crew[(i / 300) % tw.crew.size()]; if is_instance_valid(w0) and w0.visible: p.global_position = w0.global_position + Vector3(4, 0, 0)
		tw._crew(1.0 / 60.0)
		if i % 4 == 0: await get_tree().process_frame
	await _kh(60); var mo_ := ds.filter(func(h: Harvest) -> bool: return h._hinge != null or not h._bits.is_empty()); var thieu: Array = mo_.filter(func(h: Harvest) -> bool: return h.gone or _con(h) != (2 if h.kind == "wood" else 6))
	ok(mo_.size() >= 4 and thieu.is_empty() and int(tw.crew_got.wood) + int(tw.crew_got.stone) > 0, "dân chặt 90 giây: %d cây đá đã tách mảnh, không mảnh nào bị gỡ, mang về %s" % [mo_.size(), tw.crew_got])
	var h: Harvest = mo_[0]; h.hit(h.global_position + Vector3(1, 0, 0), 1, 9); h.hit(h.global_position + Vector3(1, 0, 0), 0, 9); await _kh(80); ok(_con(h) == 0 and h.gone, "cây dân đang chặt mà bị chặt hẳn thì cũng gỡ sạch")

func _mo_giua() -> void:  # dọn bản đồ lúc cây đang đổ, đá đang văng: không để node mồ côi
	for cho in [1, 20, 36, 58]:
		await _dung(); await _kh(5); var o0 := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
		for q: Dictionary in tw._nodes: (q.n as Harvest).hit(q.p + Vector3(1, 0, 0), 1, 3); (q.n as Harvest).hit(q.p + Vector3(1, 0, 0), 0, 3)
		await _kh(cho); tw._drop_hunt(); await _kh(80); var o1 := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT); ok(o1 == o0, "dọn bản đồ sau %d khung, giữa lúc diễn: node mồ côi %d → %d" % [cho, o0, o1])

func _don() -> void:  # chặt hết cả bản đồ rồi dựng lại 12 lần: node và vật thể không tăng dần
	var moc: Array = []
	for i in 13:
		await _dung()
		for q: Dictionary in tw._nodes: (q.n as Harvest).hit(q.p + Vector3(1, 0, 0), 1, 3); (q.n as Harvest).hit(q.p + Vector3(1, 0, 0), 0, 3)
		await _kh(80); var con := 0
		for h: Harvest in _day(): con += _con(h) if h.gone else 0
		tw._drop_hunt(); await _kh(3)
		moc.append([Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), con])
	ok(moc[-1][0] == moc[2][0] and moc[-1][1] == moc[2][1] and moc[-1][2] == 0, "chặt hết rồi dựng lại 10 lần nữa: node %d → %d, mồ côi %d → %d, mảnh sót %d" % [moc[2][0], moc[-1][0], moc[2][1], moc[-1][1], moc[-1][2]])
