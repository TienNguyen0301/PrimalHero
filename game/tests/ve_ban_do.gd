extends Node
## Công cụ: dựng cảnh 3D của từng chặng bằng model trong game rồi chụp thành ảnh nền cho màn Bản đồ. Chạy: tools/ve_ban_do.sh [số chặng]
const PX := 25.0  # số điểm ảnh của một mét trên bản đồ
const TILT := 52.0
const LOOK := [
	{"th": "forest", "trees": 46, "rocks": 12, "bush": 40, "grass": 620, "walls": 2, "logs": 4, "sun": "#fff0d6", "e": 0.82, "amb": "#b9c9d8", "ae": 0.36},
	{"th": "cave", "trees": 24, "rocks": 26, "bush": 26, "grass": 0, "walls": 9, "logs": 0, "sun": "#c9c0ff", "e": 0.80, "amb": "#8a7cd0", "ae": 0.55, "glow": "#a765ff"},
	{"th": "ash", "trees": 26, "rocks": 26, "bush": 8, "grass": 160, "walls": 9, "logs": 11, "sun": "#ffd9bd", "e": 0.85, "amb": "#a89c9c", "ae": 0.42, "glow": "#ff7a35"},
	{"th": "redrock", "trees": 8, "rocks": 34, "bush": 4, "grass": 40, "walls": 26, "logs": 4, "sun": "#ffd0b0", "e": 0.85, "amb": "#8a6a66", "ae": 0.42, "glow": "#ff5a1e", "tone": {"g1": "#2b2324", "g2": "#352a2a", "d1": "#604437", "d2": "#6f4f40"}},
	{"th": "stream", "trees": 26, "rocks": 5, "bush": 60, "grass": 900, "walls": 0, "logs": 1, "sun": "#fff4d2", "e": 0.85, "amb": "#b9d4c8", "ae": 0.38, "tone": {"g1": "#3f7a3c", "g2": "#4c8a47", "d1": "#7c6848", "d2": "#8a7654"}}]

class Land extends TurtleZones:
	var h: float
	func wall(_p: Vector3, _s: Vector3, _y: float) -> void: pass
	func at(x: float, y: float) -> Vector3: return Vector3((x - 500.0) / PX, 0, (y - h * 0.5) / (PX * sin(deg_to_rad(TILT))))
	func paint(k: int) -> void:
		var L: Dictionary = LOOK[k]; h = float(RouteMap.region(k).h); rng.seed = 40 + k; th = Data.turtle.themes.get(L.th, {}).duplicate(); th["glow"] = L.get("glow", "#ffffff")
		var more := h / 640.0; L = L.duplicate()
		for q: String in ["trees", "rocks", "bush", "grass", "walls", "logs"]: L[q] = int(L[q] * more)
		for q: String in ["g1", "g2", "d1", "d2"]:
			if th.has(q): tone[q] = Color(th[q])
		for q: String in L.get("tone", {}): tone[q] = Color(L.tone[q])
		for q: String in ["leaf", "rock"]:
			if th.has(q): tone[q] = Color(th[q][0], th[q][1], th[q][2])
		if k == 4: tone["leaf"] = Color(0.9, 1.02, 0.85)
		var c := RouteMap.curve(k); var l := c.get_baked_length(); var line: Array = []; var n := int(l / 40.0)
		for i in n + 1: var p := at(c.sample_baked(l * i / n).x, c.sample_baked(l * i / n).y); line.append([p.x, p.z])
		paths = [line]; var blobs: Array = []; var ds := RouteMap.days(k) if k < 4 else PackedVector2Array()
		var bp := at(ds[-1].x, ds[-1].y) if k < 4 else at(500, 305); blobs.append(Vector3(bp.x, bp.z, 3.6)); keep(bp, 3.4)
		if k < 4: var mid := int(Data.turtle.stages[k].mid) - int(Data.turtle.stages[k].from); var mp := at(ds[mid].x, ds[mid].y); blobs.append(Vector3(mp.x, mp.z, 1.9)); keep(mp, 2.4)
		keep(at(250, 40), 1.0); ground(46.0, blobs, 1.15); cave = k == 1; var H := h / PX * 0.62 + 1.0; var half := 21.0; var ph := maxf(H, half)
		if k == 1:
			_two(["env_crystal_tree"], int(L.trees), H, 1.5, 2.3, 0.8, 1.15); _two(["env_quartz", "env_quartz", "env_ley_pillar"], 16, H, 1.4, 2.2, 0.7, 1.1, true); _two(["env_monolith", "env_rock_wall"], int(L.walls), H, 1.7, 2.8, 0.9, 1.2)
			_two(["env_boulder_moss", "env_crystal_rock"], int(L.rocks), H, 1.2, 2.3, 0.8, 1.2); _two(["env_quartz"], int(L.bush), H, 0.7, 1.9, 0.3, 0.55, true); _glow()
		else:
			_two(["env_rock_wall"], int(L.walls), H, 1.6, 2.6, 0.9, 1.35 if k < 3 else 1.7); _two(TREES, int(L.trees), H, 1.5, 2.4, 0.85, 1.15); _two(["env_boulder_moss"], int(L.rocks), H, 1.2, 2.3, 0.8, 1.2); _two(["env_hollow_log"], int(L.logs), H, 1.4, 2.4, 0.9, 1.0)
			if k in [2, 3]:
				for i in (9 if k == 2 else 20): var p := Vector3(rng.randf_range(-20, 20), 0, rng.randf_range(-H, H)); _lit.append(Vector3(p.x, p.z, rng.randf_range(1.6, 3.6) if k == 3 else rng.randf_range(1.0, 2.0)))
				_glow()
			_two(["env_bush_berries", "env_fern_cluster", "env_fern_cluster"], int(L.bush), H, 0.8, 1.9, 0.75, 1.15); _two(["env_rock_small"], 16, H, 0.6, 1.8, 0.6, 1.0); grass(ph, int(L.grass))
	func _two(ids: Array, count: int, H: float, gap: float, pg: float, a: float, b: float, lit: bool = false) -> void:  # rải trong khung chữ nhật của chặng
		var t := 0; var d := 0
		while d < count and t < count * 40:
			t += 1; var x := rng.randf_range(-21, 21); var z := rng.randf_range(-H, H)
			if path_dist(x, z) < pg or not is_free(x, z, gap): continue
			put(ids[rng.randi() % ids.size()], Vector3(x, 0, z), rng.randf() * TAU, rng.randf_range(a, b)); d += 1
			if lit: _lit.append(Vector3(x, z, 2.6))

func _who(o: Node3D, kind: String, id: String, p: Vector3, sc: float, yaw: float, anim: Array) -> void:
	var n: Node3D = Data.model(kind, id).instantiate(); o.add_child(n); n.position = p; n.scale = Vector3.ONE * sc; n.rotation.y = yaw; Toon.apply(n, kind == "heroes"); var ap := Toon.anim(n)
	for q: String in anim:
		if ap and ap.has_animation(q): ap.play(q); ap.seek(0.3, true); break

func _ready() -> void:
	Progress.mode = "rua"; Progress.s = SaveStore.fresh(); var only := -1; var out := "res://assets/ui/art"
	for q in OS.get_cmdline_user_args():
		if q.begins_with("k="): only = int(q.substr(2))
		if q.begins_with("out="): out = q.substr(4)
	for k in 5:
		if only >= 0 and k != only: continue
		var L: Dictionary = LOOK[k]; var h := float(RouteMap.region(k).h); var vp := SubViewport.new(); vp.size = Vector2i(2000, int(h) * 2); vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(vp)
		var w := World.new(); w.process_mode = Node.PROCESS_MODE_DISABLED; vp.add_child(w); await get_tree().process_frame; w.guide.queue_free(); var e: Environment = w._env; e.fog_enabled = false; e.ambient_light_color = Color(L.amb); e.ambient_light_energy = float(L.ae); w._light.light_color = Color(L.sun); w._light.light_energy = float(L.e); w._light.directional_shadow_max_distance = 90.0; w._light.shadow_enabled = true
		var root := Node3D.new(); vp.add_child(root); var b := Land.new(w, root); b.paint(k)
		if k < 4:
			var ds := RouteMap.days(k); var mid := int(Data.turtle.stages[k].mid) - int(Data.turtle.stages[k].from); var mp := b.at(ds[mid].x, ds[mid].y); var side := -1.0 if ds[mid].x > 500 else 1.0
			if k < 2: _who(root, "creatures", ["boss_stonehorn_king", "boss_thach_vuong"][k], b.at(ds[-1].x, ds[-1].y) + Vector3(-4.6, 0, 0.4), 1.25, 0.5, ["idle", "Idle"]); b.put("env_cage", mp + Vector3(2.6 * side, 0, -1.6), 0.0, 1.25); _who(root, "heroes", "hero_" + ["bup", "meo"][k], mp + Vector3(2.6 * side, 0, -1.6), 1.1, 0.0, ["Idle"])
		else: b.put("env_chief_tent", b.at(300, 270), 0.4, 1.0); b.put("env_brazier", b.at(410, 330), 0.0, 0.9)
		var cam := Camera3D.new(); vp.add_child(cam); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.size = 40.0; cam.far = 120.0; cam.rotation_degrees.x = -TILT; cam.position = Vector3(0, sin(deg_to_rad(TILT)), cos(deg_to_rad(TILT))) * 60.0; cam.current = true
		for i in 6: await get_tree().process_frame
		await RenderingServer.frame_post_draw; var im := vp.get_texture().get_image(); im.resize(1000, int(h), Image.INTERPOLATE_LANCZOS); im.convert(Image.FORMAT_RGB8); im.save_png("%s/%s.png" % [out, RouteMap.region(k).art]); print("VE ", RouteMap.region(k).art); vp.queue_free(); await get_tree().process_frame
	get_tree().quit()
