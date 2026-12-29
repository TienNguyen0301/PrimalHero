extends "res://tests/test_b43_map.gd"
## So trước/sau phương án A, từng khung hình. Tham số: nhat (nhật ký vật lý: người chơi và dân chặt thật) hinh <thư mục> (ảnh từng khung), ro (chặt hết bản đồ rồi dựng lại 40 lần) hoặc gio (mili giây mỗi khung lúc gỡ).
var ds: Array = []; var _nghe: Dictionary = {}
func _ready() -> void:
	RenderingServer.render_loop_enabled = false; process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var a := OS.get_cmdline_user_args(); SV = "user://do_manh.json"; Progress.store = SaveStore.new(SV); _xoa()
	await land(5, 1); get_tree().paused = false; tw.set_physics_process(false); _ngay_(5, 5); Tribe.d()["route"] = ""; seed(5); tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw._clear_enemies(); tw._clusters.clear(); tw.at = "hunt"; tw.zone = "hunt"; tw.root = tw.hunt; tw.solids = tw._hsol; tw._fades = tw._hfade
	Progress.s.settings.sfx = 0.0  # tiếng chặn trùng theo mili giây thật, có tiếng thì số ngẫu nhiên trôi khác nhau mỗi lần chạy
	while Engine.get_process_frames() < 1500: await get_tree().process_frame  # cùng số khung từ lúc mở; tắt vẽ tới đây nên TIME của shader cũng bằng nhau
	RenderingServer.render_loop_enabled = true
	if a[0] == "nhat": await _nhat()
	elif a[0] == "ro": await _ro()
	elif a[0] == "gio": await _gio()
	else: await _hinh(a[1])
	get_tree().quit()

func _manh(h: Harvest) -> String:  # chỉ những lưới đang hiện: tên, vị trí, hướng, cỡ
	var o: Array = []
	for q: MeshInstance3D in Toon.meshes(h): if q.is_visible_in_tree() and not q.is_queued_for_deletion(): o.append("%s%s" % [q.name, q.global_transform])
	o.sort(); return "|".join(o)
func _dong(f: int) -> void:
	var v: Array = []; for q: Array in tw.vfx._gs: v.append(str(q))
	var am: Array = Audio._last.keys(); am.sort(); Audio._last.clear(); Audio._step.clear(); Pickup._pop_at = -9999; var roi: Array = tw._pick.filter(func(q: Pickup) -> bool: return q.active).map(func(q: Pickup) -> String: return "%s%s" % [q.id, q.global_position])
	print("K %d túi%s mỏ%s hình%d vfx%d/%d rơi%d/%d rung%.4f chắn%d dân%s tiếng%s" % [f, tw.bag, ds.map(func(q: Dictionary) -> int: return int(q.left)), hash("#".join(tw.hunt.find_children("*", "", true, false).filter(func(q: Node) -> bool: return q is Harvest).map(_manh))), v.size(), hash(str(v)), roi.size(), hash(str(roi)), tw._shake, tw._hsol.size(), tw.crew_got, am])
func _nhat() -> void:
	m.hud.set_process(false); tw.cyc.start(DayCycle.P.DAY, 999.0); p.health.immune = true; tw._pack_t = 999.0; tw._alpha = true; var f := 0; Audio._last.clear(); Audio._step.clear(); seed(11)
	for kind: String in ["wood", "stone"]: ds.append_array(tw._nodes.filter(func(q: Dictionary) -> bool: return q.kind == kind).slice(0, 4))
	tw.set_physics_process(true)
	for q: Dictionary in ds:
		tw.bag = {"wood": 0, "stone": 0}; p.global_position = tw.inside(q.p + Vector3(1.4, 0, 0.3)); var them := 0
		while f < 6000 and them < 110:
			f += 1; await get_tree().physics_frame; _dong(f); them += int(int(q.left) <= 0)
	var w0: Worker = tw.crew[0]
	for i in 1500:  # đứng gần dân cho họ đập thật
		f += 1; if i % 60 == 0: p.global_position = w0.global_position + Vector3(4, 0, 0)
		await get_tree().physics_frame; _dong(f)
	print("XONG %d khung" % f)

func _hinh(d: String) -> void:  # ba loại, ba kiểu nhịp, ảnh từng khung suốt từ nhát đầu tới khi yên hẳn; giữ VFX, ẩn chữ, giao diện và thời tiết
	for x in get_tree().root.find_children("*", "CanvasLayer", true, false): x.visible = false
	var o := Vector3(4, 0, 4); p.global_position = tw.inside(o + Vector3(0, 0, 4)); p.visible = false; p.set_physics_process(false); tw._snap_cam(); tw.set_process(false); tw.guide.process_mode = Node.PROCESS_MODE_DISABLED  # mũi tên nhấp nhô theo đồng hồ thật
	for x in tw.guide.find_children("*", "", true, false): if x is Node3D: x.visible = false
	if tw.guide is Node3D: tw.guide.visible = false
	var l: Array = []; var i := 0
	for x in tw.hunt.find_children("*", "Node3D", true, false):
		if x is Harvest: x.visible = false
	for x in get_tree().root.find_children("*", "Node3D", true, false):
		if x is GPUParticles3D or x is CPUParticles3D: x.visible = false
	for k: Array in [["wood", false], ["stone", false], ["stone", true]]:
		var z := ZoneBuilder.new(tw, tw.hunt); var h := Harvest.make(z, k[0], o + Vector3(-3.2 + 3.2 * i, 0, 0), 0.6 * i, 1.0, 0.0, k[1]); h.mark(); l.append(h); i += 1
	var s := 0
	for f in 34 * 3 + 100:
		if f % 34 == 0 and f / 34 < 4: seed(f + 1); for h: Harvest in l: h.hit(h.global_position + Vector3(0, 0, 2), 3 - f / 34, 4)
		await get_tree().process_frame
		if f % 34 < 4 or f > 100 and f % 2 == 0 or f > 136 and f < 146:
			await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().get_region(Rect2i(0, 200, 540, 520)).save_png("%s/k%03d.png" % [d, f]); s += 1
	print("XONG %d ảnh" % s)

func _dung() -> void:
	tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw._clear_enemies(); tw._clusters.clear(); tw.at = "hunt"; tw.zone = "hunt"; tw.root = tw.hunt; tw.solids = tw._hsol; tw._fades = tw._hfade
func _ro() -> void:
	var a: Array = []
	for i in 46:
		await _dung()
		for q: Dictionary in tw._nodes: (q.n as Harvest).hit(q.p + Vector3(1, 0, 0), 1, 3)
		for j in 34: await get_tree().process_frame
		for q: Dictionary in tw._nodes: (q.n as Harvest).hit(q.p + Vector3(1, 0, 0), 0, 3)
		for j in 80: await get_tree().process_frame
		tw._drop_hunt(); for j in 3: await get_tree().process_frame
		if i in [5, 25, 45]: a.append([Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT), Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), int(Performance.get_monitor(Performance.MEMORY_STATIC) / 1024)])
	print("RO chặt hết rồi dựng lại, sau lượt 6, 26, 46: [node, mồ côi, vật thể, tài nguyên, KB] %s" % [a]); print("XONG")
func _gio() -> void:  # khung chứa lúc gỡ: đá ở khoảng khung 37 sau nhát cuối, cây khoảng khung 60; đo cả cửa sổ rồi lấy khung lâu nhất
	for lan in 3:
		await _dung(); for j in 30: await get_tree().process_frame
		for kind: String in ["wood", "stone"]:
			var lau: Array = []; var tong := 0.0
			for q: Dictionary in tw._nodes:
				if q.kind != kind: continue
				(q.n as Harvest).hit(q.p + Vector3(1, 0, 0), 1, 3); for j in 34: await get_tree().process_frame
				(q.n as Harvest).hit(q.p + Vector3(1, 0, 0), 0, 3); for j in 30: await get_tree().process_frame
				var mx := 0.0; var t := Time.get_ticks_usec()
				for j in 40: await get_tree().process_frame; var u := Time.get_ticks_usec(); mx = maxf(mx, (u - t) / 1000.0); tong += (u - t) / 1000.0; t = u
				lau.append(mx)
			lau.sort(); print("GIO lượt %d %s: %d mỏ, khung lâu nhất quanh lúc gỡ: giữa %.2f ms, cao nhất %.2f ms; trung bình mỗi khung %.2f ms" % [lan + 1, kind, lau.size(), lau[lau.size() / 2], lau[-1], tong / (40.0 * lau.size())])
		print("  node vùng săn sau khi chặt hết: %d" % tw.hunt.find_children("*", "", true, false).size())
	print("XONG")
