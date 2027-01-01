class_name CanhSan
extends CanhNgay1
## Dựng đất săn ngày 2 (mỏ đá cũ) và ngày 3 (bờ suối), dữ liệu ở data/story.json "map.san". Dùng chung đồ nghề của ngày 1:
## đường chính sáng có đuốc, đường phụ hẹp tối, nền xa trầm. Khác nhau ở màu đất, tỉ lệ cây/đá, mốc riêng (xe đá, giàn gỗ, bờ lau).
## Chỉ thêm hình và vật chặn ở chỗ trống: mỏ, quái, đường đi, khối của chuyện giữ nguyên.
var q_: Dictionary = {}
var _fly: MultiMesh

func prepare(world: TurtleWorld, zones: TurtleZones, day: Dictionary) -> void:
	q_ = day; var s: Dictionary = day.san
	c = {"da": [-999, -999], "da_r": 0.0, "patches": s.patches, "sun": []}
	tw = world; z = zones; z.dull = Color(0.76, 0.80, 0.84); dat = s.dat; _rng.seed = int(day.seed); name = "canh"
	main = _line(s.main); da = Vector3(-999, 0, -999)
	for l: Array in s.side: sides.append(_line(l))

func marks() -> Array: return []  # không có dấu Đá Lửa

func build() -> void:
	z.root.add_child(self); var s: Dictionary = q_.san
	for g: Array in s.giu: z.keep(Vector3(g[0], 0, g[1]), float(g[2]))  # sau khi mỏ đã rải: không đổi chỗ mỏ
	for x: Array in s.xe: _cart(ZoneBuilder.v3(x)); z.keep(ZoneBuilder.v3(x), 2.4)
	if not s.gian.is_empty(): _rigs(s.gian)
	_torches(); _verges(); _side_edges(); _crags()
	if s.get("lau", false): _reeds()
	_wild_far(int(s.xa), float(s.cay)); _low()
	for id: String in _by: z.mass(id, _by[id][1], _by[id][0])
	_by.clear(); _ember = billboards(self, _src.size(), true); _fly = billboards(self, 26, true); _process(0.0)
	z.grass(30.0, 160)

## Vách đá: thêm tảng nhấp nhô ôm lấy dải vách cho thành khối đá thật, chân vách có cỏ. Không cao hơn vách là mấy để khỏi che người.
func _crags() -> void:
	var rock: Array = []; var foot: Array = []; var tuft: Array = []
	for o: Dictionary in q_.blocks:
		if not String(o.type) in ["cliff", "perch"]: continue
		var a: Vector3; var b: Vector3
		if o.has("a"): a = ZoneBuilder.v3(o.a); b = ZoneBuilder.v3(o.b)
		else: a = ZoneBuilder.v3(o.p) - Vector3(float(o.w) * 0.5, 0, 0); b = ZoneBuilder.v3(o.p) + Vector3(float(o.w) * 0.5, 0, 0)
		var d := b - a; var n := maxi(1, int(d.length() / 1.7)); var ax := d.normalized(); var side := Vector3(-ax.z, 0, ax.x); var h := float(o.get("h", 1.5)); var t := float(o.get("t", 1.4))
		for i in n:
			var p := a.lerp(b, (i + 0.5) / n) + side * _rng.randf_range(-0.15, 0.15) * t
			rock.append(Transform3D(Basis(Vector3.UP, atan2(-ax.z, ax.x) + _rng.randf_range(-0.25, 0.25)).scaled(Vector3(_rng.randf_range(0.55, 0.85), h * _rng.randf_range(0.72, 1.02), 0.5)), p + side * t * 0.28 * (1.0 if side.z < 0.0 else -1.0) * (1.0 if i % 3 else 0.2)))
			for s: float in [-1.0, 1.0]:
				var f := p + side * s * (t * 0.5 + _rng.randf_range(0.35, 0.8)) + ax * _rng.randf_range(-0.6, 0.6)
				if _near(main, Vector2(f.x, f.z)) < 1.6 or not sides.all(func(l: PackedVector2Array) -> bool: return _near(l, Vector2(f.x, f.z)) > 1.2): continue
				_mix(tuft if (i + int(s > 0)) % 3 else foot, f, _rng.randf() * TAU, _rng.randf_range(1.2, 1.9) if (i + int(s > 0)) % 3 else _rng.randf_range(0.6, 0.95))
	_one("env_rock_wall", rock); _one("env_rock_small", foot); _one("env_grass_tuft", tuft)

## Bờ suối: lau cao, dương xỉ, đá ướt sát mép nước hai bên; chừa lối ra cầu và bãi cạn.
func _reeds() -> void:
	var tuft: Array = []; var fern: Array = []; var rock: Array = []
	for o: Dictionary in q_.blocks:
		if String(o.type) != "stream": continue
		var a := ZoneBuilder.v3(o.a); var b := ZoneBuilder.v3(o.b); var k := 0.3
		while k < a.distance_to(b):
			var p := a + (b - a).normalized() * k
			for s: float in [-1.0, 1.0]:
				var f := p + Vector3(_rng.randf_range(-0.3, 0.3), 0, s * (float(o.w) * 0.5 + _rng.randf_range(0.7, 1.9)))
				if absf(f.x - 2.0) < 4.2 or absf(f.x - 25.5) < 3.6 or f.x > 31.0: continue
				var r := _rng.randf()
				if r < 0.62: _mix(tuft, f, _rng.randf() * TAU, _rng.randf_range(1.9, 3.0))
				elif r < 0.84: _mix(fern, f, _rng.randf() * TAU, _rng.randf_range(0.7, 1.1))
				else: _mix(rock, f, _rng.randf() * TAU, _rng.randf_range(0.7, 1.2))
			k += 0.75
	_one("env_grass_tuft", tuft); _one("env_fern_cluster", fern); _one("env_rock_small", rock)

## Giàn gỗ của mỏ cũ: hai cột, xà ngang, thanh chống, đống đá đẽo dưới chân. Gộp một lưới.
func _rigs(l: Array) -> void:
	var st := _new_st(); var heap: Array = []
	for g: Array in l:
		var x := Transform3D(Basis(Vector3.UP, float(g[2])), Vector3(g[0], 0, g[1]))
		for s: float in [-1.0, 1.0]:
			_log(st, 0.15, 2.5, x * Transform3D(Basis(Vector3.BACK, s * 0.10), Vector3(s * 1.25, 1.2, 0)))
			_log(st, 0.09, 1.7, x * Transform3D(Basis(Vector3.BACK, -s * 0.75), Vector3(s * 0.75, 1.75, 0.05)))
		_log(st, 0.13, 3.3, x * Transform3D(Basis(Vector3.BACK, PI * 0.5 + 0.05), Vector3(0, 2.38, 0)))
		for i in 5: _mix(heap, x * Vector3(_rng.randf_range(-1.0, 1.0), 0, _rng.randf_range(-0.7, 0.7)), _rng.randf() * TAU, _rng.randf_range(0.7, 1.15))
		z.wall(x.origin, Vector3(2.4, 2.5, 0), 0.0); z.keep(x.origin, 2.2)
	st.generate_normals(); var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = Terrain._mat(LOG_MAT); z.root.add_child(mi)
	_one("env_rock_small", heap)

func _wild_far(total: int, cay: float) -> void:  # lấp khoảng trống ngoài lối và viền vùng săn; cay = phần cây, còn lại là đá
	var by: Array = [[], [], [], []]; var n := 0; var t := 0
	while n < total and t < 1800:
		t += 1; var p := Vector2(_rng.randf_range(-29, 29), _rng.randf_range(-29, 29))
		if not _clear(p, 5.0, 3.2): continue
		var k := _rng.randi_range(0, 1) if _rng.randf() < cay else 2
		if t % 4 == 0 or (k < 2 and _in_front(p)): k = 3
		_mix(by[k], _v3(p), _rng.randf() * TAU, _rng.randf_range(0.72, 1.0)); z.keep(_v3(p), 1.7); n += 1
	_one("env_tree_canopy_a", by[0], 0.5, true); _one("env_tree_canopy_b", by[1], 0.5, true); _one("env_rock_wall", by[2], 0.75); _one("env_fern_cluster", by[3])
	var edge: Array = [[], [], []]
	for l: Array in [[-32, -32, -32, 32], [-32, -32, 48, -32], [-32, 32, 26, 32], [26.5, 32, 26.5, 52], [48, -32, 48, 52]]:
		var a := Vector3(l[0], 0, l[1]); var b := Vector3(l[2], 0, l[3]); var k := int(a.distance_to(b) / 2.4)
		for i in k:
			var m := 2 if i % 3 == 2 else (0 if _rng.randf() < cay else 1)
			var at := a.lerp(b, (i + 0.5) / k) + Vector3(_rng.randf_range(-0.6, 0.6), 0, _rng.randf_range(-0.6, 0.6)); var front := _in_front(Vector2(at.x, at.z))
			if front and m == 0: m = 2
			_mix(edge[m], at, _rng.randf() * TAU, _rng.randf_range(0.6, 0.85) if front else _rng.randf_range(1.0, 1.35))
	_one("env_tree_canopy_a", edge[0]); _one("env_rock_wall", edge[1]); _one("env_fern_cluster", edge[2]); z._walls()

func _process(dt: float) -> void:  # lửa đuốc và đốm bay lững lờ quanh người chơi (bụi nắng ở mỏ, đom đóm ở suối)
	if _ember == null or tw == null or tw.at != "hunt": return
	_t += dt
	for i in _src.size():
		var s: Array = _src[i]; var k := fposmod(_t * 0.55 + float(s[3]), 1.0)
		_ember.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * float(s[2]) * (1.15 - k * 0.5)), (s[0] as Vector3) + (s[1] as Vector3) * k + Vector3(sin(_t * 2.3 + i) * 0.2, 0, 0)))
		_ember.set_instance_color(i, Color(1.0, 0.62 - k * 0.3, 0.16, sin(k * PI)))
	var me := tw.player.global_position; var col := Color(String(q_.san.bui_bay))
	for i in _fly.instance_count:  # ô 16×22 m lăn theo người chơi, mỗi đốm đứng yên trong thế giới
		var h := Vector2(fposmod(i * 7.37, 16.0), fposmod(i * 12.91, 22.0)) + Vector2(sin(_t * 0.5 + i), cos(_t * 0.4 + i * 1.7)) * 0.7
		var p := Vector3(me.x + fposmod(h.x - me.x, 16.0) - 8.0, 0.7 + 0.5 * sin(_t * 0.7 + i * 2.1) + fposmod(i * 0.37, 1.1), me.z + fposmod(h.y - me.z, 22.0) - 12.0)
		_fly.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * (0.07 + 0.05 * fposmod(i * 0.61, 1.0))), p))
		_fly.set_instance_color(i, Color(col, 0.55 * (0.5 + 0.5 * sin(_t * 1.3 + i * 2.7))))
