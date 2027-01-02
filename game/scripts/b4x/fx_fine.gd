class_name FxFine
extends Node3D
## Bộ hạt mịn cho chiến đấu: tia kim, tàn, hạt năng lượng, dải, bụi mềm, sóng trong mờ, loé, nứt có nhiệt. Mỗi loại đúng một lượt vẽ.
## CPU chỉ ghi một lần lúc sinh; shader tự tính mọi khung từ giờ trong game (gio), nên khựng hình hay chạy chậm thì hạt chậm theo.
## wait (giây) có ở mọi hàm: cả một cú đánh dàn xong bằng một lượt gọi, các lớp cùng một mốc giờ, không cần hẹn giờ ngoài.
const DIR := "res://assets/vfx/b4x/"
const CAP := {"hat": 420, "khoi": 56, "dai": 28, "bang": 96}
const NHIEU := {"loe": 14, "vanh": 5, "song": 4, "nut": 5}   # tấm đất, loé cùng lúc: đòn thường dồn dập hơn kỹ năng
const GOLD := Color(1.0, 0.72, 0.30)    # năng lượng đất: hổ phách. Trắng ngà và đỏ nâu do shader suy ra theo nhiệt
const DUST := Color("#cdb48c")
var gio: float = 0.0
var no_cuoi: float = -9.0  # lúc vụ nổ gần nhất, FxElem dùng để không chồng hai vụ sát nhau
var _mm: Dictionary = {}
var _i: Dictionary = {"hat": 0, "khoi": 0, "dai": 0, "bang": 0}
var _het: Dictionary = {"hat": 0.0, "khoi": 0.0, "dai": 0.0, "bang": 0.0}
var _nd: Dictionary = {}
var _tam: Array = []   # tấm đất và loé: {o, m, a mốc sinh, d đời, k loại}
var _lamp: OmniLight3D
var _la: Array = [0.0, 0.0, 0.0]   # đèn: mốc, đời, sức
static var _mat: Dictionary = {}

static func of(w: Node3D) -> FxFine:
	if w.has_meta("fx_fine") and is_instance_valid(w.get_meta("fx_fine")): return w.get_meta("fx_fine")
	var o := FxFine.new(); w.add_child(o); w.set_meta("fx_fine", o); return o

static func _noise() -> Texture2D: return load(DIR + "min_nhieu.png")
static func _strip(n: int = 22) -> ArrayMesh:  # lưới dải chung: chỉ có UV, chỗ đứng do shader tính
	var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array()
	for i in n + 1:
		for s in 2: v.append(Vector3(float(i) / n, s, 0)); u.append(Vector2(float(i) / n, s))
		if i < n: var b := i * 2; ix.append_array([b, b + 1, b + 2, b + 1, b + 3, b + 2])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

static func _gai() -> ArrayMesh:  # gai lục giác: thân phình ở lưng chừng, mũi nhọn; mỗi mặt phẳng một pháp tuyến
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(-1); var vong: Array = []
	for h: Array in [[0.0, 0.34], [0.62, 0.50]]:
		var l: Array[Vector3] = []
		for i in 6: l.append(Vector3(cos(TAU * i / 6.0) * h[1] * (1.0 if i % 2 else 0.84), h[0], sin(TAU * i / 6.0) * h[1]))
		vong.append(l)
	for i in 6:
		var j := (i + 1) % 6; var a: Vector3 = vong[0][i]; var b: Vector3 = vong[0][j]; var c: Vector3 = vong[1][i]; var e: Vector3 = vong[1][j]
		for v: Vector3 in [a, b, c, b, e, c, c, e, Vector3(0.04, 1.0, 0.02)]: st.add_vertex(v)
	st.generate_normals(); return st.commit()

static func _crown(n: int = 48, m: int = 9) -> ArrayMesh:  # lưới vương miện: chỉ UV, dáng do shader
	var v := PackedVector3Array(); var u := PackedVector2Array(); var ix := PackedInt32Array()
	for i in n + 1:
		for j in m + 1:
			v.append(Vector3(cos(TAU * i / n), float(j) / m, sin(TAU * i / n))); u.append(Vector2(float(i) / n, float(j) / m))
			if i < n and j < m: var b := i * (m + 1) + j; ix.append_array([b, b + 1, b + m + 1, b + 1, b + m + 2, b + m + 1])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ix; var ms := ArrayMesh.new(); ms.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return ms
## Ba bậc cỡ trong MỘT lớp: một phần tám to hẳn (mắt bắt), ba phần tám vừa, còn lại nhỏ. Không rải đều quanh một cỡ.
static func tier(i: int, n: int) -> float: var k := fposmod(i * 0.618034 + 0.07, 1.0); return randf_range(2.1, 2.9) if k < 0.125 else (randf_range(1.05, 1.5) if k < 0.5 else randf_range(0.45, 0.75))

func _ready() -> void:
	top_level = true; global_transform = Transform3D.IDENTITY; process_priority = 13
	for k: String in CAP:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; var q := QuadMesh.new(); q.size = Vector2(2, 2); mm.mesh = _strip() if k == "dai" else (_gai() if k == "bang" else q); mm.instance_count = CAP[k]
		var m := ShaderMaterial.new(); m.shader = FxFire.sh("min_" + k); m.render_priority = {"khoi": 1, "dai": 3, "hat": 4, "bang": 0}[k]
		if k != "hat": m.set_shader_parameter("nhieu", _noise())
		if k == "khoi": m.set_shader_parameter("tex", load(DIR + "min_khoi.png"))
		for i in mm.instance_count: mm.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO), Vector3.ZERO))  # đời = 0: shader bỏ
		var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800)); o.visible = false; add_child(o); _mm[k] = mm; _nd[k] = o; _mat[k] = m
	_lamp = OmniLight3D.new(); _lamp.light_color = Color("#ffb45e"); _lamp.visible = false; add_child(_lamp)

func _put(k: String, g: Vector3, a: Vector3, y: Vector3, z: Vector3, c: Color, cu: Color) -> void:
	var i: int = _i[k]; _i[k] = (i + 1) % CAP[k]; var mm: MultiMesh = _mm[k]; y.x += gio; mm.set_instance_transform(i, Transform3D(Basis(a, y, z), g)); mm.set_instance_color(i, c); mm.set_instance_custom_data(i, cu)
	_het[k] = maxf(_het[k], y.x + y.y); (_nd[k] as Node3D).visible = true
func _process(dt: float) -> void:
	gio += dt
	for k: String in _nd:
		if not (_nd[k] as Node3D).visible: continue
		if gio > _het[k]: (_nd[k] as Node3D).visible = false
		else: (_mat[k] as ShaderMaterial).set_shader_parameter("gio", gio)
	for q: Dictionary in _tam:
		var t: float = (gio - q.a) / q.d; var on := t >= 0.0 and t < 1.0; (q.o as Node3D).visible = on
		if on:
			(q.m as ShaderMaterial).set_shader_parameter("t", t)
			if q.k == "nut": (q.m as ShaderMaterial).set_shader_parameter("lan", minf(1.3, 0.15 + (gio - q.a) * 12.0))
	_run_duoi()
	var u: float = (gio - _la[0]) / maxf(0.01, _la[1]); _lamp.visible = u >= 0.0 and u < 1.0 and FxTier.level > 0
	if _lamp.visible: _lamp.light_energy = _la[2] * pow(1.0 - u, 2.0) * minf(1.0, u * 12.0 + 0.4)

func _plate(k: String, x: Transform3D, d: float, wait: float, pr: int, par: Dictionary) -> void:  # tấm đất/loé: dùng lại, mỗi loại tối đa 4
	var c: Dictionary = {}; var n := 0
	for q: Dictionary in _tam:
		if q.k != k: continue
		n += 1
		if c.is_empty() or q.a + q.d < c.a + c.d: c = q
	if c.is_empty() or (c.a + c.d > gio and n < int(NHIEU.get(k, 3))):
		var m := ShaderMaterial.new(); m.shader = FxFire.sh("min_" + k); m.render_priority = pr; var ms: Mesh
		if k == "loe": var qm := QuadMesh.new(); qm.size = Vector2(2, 2); ms = qm
		elif k == "vanh": ms = _crown()
		else: var pm := PlaneMesh.new(); pm.size = Vector2(2, 2); ms = pm
		if k == "nut": m.set_shader_parameter("tex", load(DIR + "min_nut.png"))
		else: m.set_shader_parameter("nhieu", _noise())
		if k == "vung": m.set_shader_parameter("ke", FxMark.ke())
		var o := MeshInstance3D.new(); o.mesh = ms; o.material_override = m; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.visible = false; add_child(o); c = {"o": o, "m": m, "k": k}; _tam.append(c)
	c.a = gio + wait; c.d = d; (c.o as Node3D).global_transform = x; (c.o as Node3D).visible = false; (c.m as ShaderMaterial).set_shader_parameter("seed", randf())
	for p: String in par: (c.m as ShaderMaterial).set_shader_parameter(p, par[p])

## Gai băng 3D: mọc từ p theo hướng d, cao (m), ngang (m). Vọt lên trong 85 ms, đứng, rồi vỡ ở cuối đời.
func ice(p: Vector3, d: Vector3, cao: float, ngang: float, life: float = 0.55, c: Color = Color("#8fdcff"), wait: float = 0.0) -> void:
	_put("bang", p, d.normalized() * cao, Vector3(wait, life, ngang), Vector3(randf(), randf() * TAU, 0.0), Color(c, randf()), Color.BLACK)
# ---------- TÁM HIỆU ỨNG NỀN ----------
## 1. Tia kim vàng: phóng nhanh, hãm gấp, rơi cong. lift: góc ngẩng nhỏ nhất..lớn nhất (rad). Cỡ rải lệch: nhiều tia nhỏ, vài tia to.
func sparks(p: Vector3, n: int, speed: float, size: float = 0.065, life: float = 0.5, c: Color = GOLD, lift: Vector2 = Vector2(0.1, 1.2), dir: Vector3 = Vector3.ZERO, spread: float = 0.5, wait: float = 0.0) -> void:
	var d := Vector3(dir.x, 0, dir.z).normalized()
	for i in n:
		var a := TAU * (i + randf()) / n; var e := randf_range(lift.x, lift.y); var h := Vector3(cos(a), 0, sin(a)); if d != Vector3.ZERO: h = d.rotated(Vector3.UP, randfn(0.0, spread))
		var s := tier(i, n); var v := (h * cos(e) + Vector3.UP * sin(e)) * speed * (0.55 if s > 2.0 else 1.0) * randf_range(0.45, 1.15)
		_put("hat", p + v.normalized() * 0.10, v, Vector3(wait + randf() * 0.025, life * randf_range(0.5, 1.15), size * s), Vector3(randf_range(3.2, 5.0), 11.0, 0.085), c, Color(0, randf(), 0.05, 0))
## 2. Tàn nhỏ lơ lửng: bốc chậm, cuộn theo xoáy, sống lâu hơn mọi lớp khác.
func embers(p: Vector3, r: float, n: int, life: float = 1.5, c: Color = GOLD, rise: float = 0.55, size: float = 0.055, wait: float = 0.0) -> void:
	for i in n:
		var a := randf() * TAU; var q := sqrt(randf()) * r; var h := Vector3(cos(a), 0, sin(a))
		_put("hat", p + h * q + Vector3.UP * randf() * 0.25, h * randf_range(0.2, 1.3) + Vector3.UP * randf_range(0.5, 1.6) * rise * 2.0, Vector3(wait + randf() * 0.30, life * randf_range(0.5, 1.2), size * tier(i, n)), Vector3(1.6, -rise * 0.5, 0.0), c, Color(1, randf(), 0.16, 0))
## 3. Hạt năng lượng mềm: quầng to, mờ, xoáy nhẹ quanh tâm.
func motes(p: Vector3, r: float, n: int, life: float = 0.7, c: Color = GOLD, size: float = 0.20, swirl: float = 1.5, wait: float = 0.0) -> void:
	for i in n:
		var a := TAU * (i + randf()) / n; var h := Vector3(cos(a), 0, sin(a))
		_put("hat", p + h * r * randf_range(0.1, 0.5) + Vector3.UP * randf_range(-0.1, 0.3) * r, h * r * randf_range(0.8, 2.4) + Vector3.UP * randf_range(0.2, 1.4), Vector3(wait + randf() * 0.08, life * randf_range(0.6, 1.15), size * tier(i, n)), Vector3(3.0, -0.3, 0.0), Color(c, 0.88), Color(1, randf(), 0.10, swirl * randf_range(0.6, 1.3)))
## 4. Vệt lực: vài tia dài, to, cùng hướng lực. dir ZERO thì toả nan hoa sát đất.
func streaks(p: Vector3, dir: Vector3, n: int, speed: float, size: float = 0.15, life: float = 0.24, c: Color = GOLD, spread: float = 0.35, wait: float = 0.0) -> void:
	for i in n:
		var h := dir.normalized().rotated(Vector3.UP, randfn(0.0, spread)) if dir.length() > 0.01 else Vector3.RIGHT.rotated(Vector3.UP, TAU * (i + randf_range(-0.3, 0.3)) / n); h.y += randf_range(0.02, 0.30); var k := randf_range(0.5, 1.0)
		_put("hat", p + h * 0.15, h * speed * k, Vector3(wait + randf() * 0.012, life * randf_range(0.7, 1.15), size * tier(i, n)), Vector3(6.5, 0.0, 0.110), c, Color(0, randf(), 0, 0))
## 5. Dải năng lượng. tu, den: bán kính đầu và cuối (tu > den là cuốn vào). cao: độ cao đầu, cuối. quet: góc quét (rad).
func ribbons(p: Vector3, n: int, tu: float, den: float, cao: Vector2, life: float = 0.55, width: float = 0.17, c: Color = GOLD, quet: float = 2.2, dai: float = 0.55, wait: float = 0.0) -> void:
	var a0 := randf() * TAU
	for i in n:
		_put("dai", p, Vector3(tu * randf_range(0.75, 1.15), den * randf_range(0.8, 1.2), quet * randf_range(0.7, 1.25)), Vector3(wait + randf() * life * 0.30, life * randf_range(0.75, 1.1), width * tier(i, n)), Vector3(cao.x * randf_range(0.5, 1.3), cao.y * randf_range(0.7, 1.2), dai * randf_range(0.7, 1.2)), c, Color(a0 + TAU * (i + randf() * 0.5) / n, randf(), randf_range(0.0, 0.5), randf_range(0.8, 1.6)))
## 6. Sóng xung kích trong mờ, nằm trên đất; mép dừng đúng bán kính r.
func shock(p: Vector3, r: float, life: float = 0.45, k: float = 1.0, c1: Color = Color(1.0, 0.82, 0.48), c2: Color = Color(0.80, 0.42, 0.18), wait: float = 0.0, mem: float = 0.0) -> void:  # mem 1: luồng bụi lăn không có đường mép, cho đòn thường
	_plate("song", Transform3D(Basis.from_scale(Vector3(r, 1, r) * 1.14), Vector3(p.x, p.y + 0.06, p.z)), life, wait, -1, {"manh": k, "c1": c1, "c2": c2, "mem": maxf(mem, 0.7)})  # chủ dự án chê mọi vòng kẻ: sóng nào cũng là luồng bụi, không còn đường mép
func haze(p: Vector3, r: float, life: float = 0.45, k: float = 1.0, c1: Color = Color(1.0, 0.82, 0.48), c2: Color = Color(0.80, 0.42, 0.18), wait: float = 0.0) -> void: shock(p, r, life * 0.85, k * 0.42, c1, c2, wait, 1.0)  # chỉ là hơi bụi loang: đậm hơn nữa thì thành cái đĩa màu trên cỏ
## 7. Nạp năng lượng: hạt và dải bị hút về p, lõi sáng dần. sec: đúng bằng lúc tung đòn.
func charge(p: Vector3, r: float, sec: float, c: Color = GOLD, n: int = 34) -> void:
	for i in FxTier.count(n):
		var h := Vector3(randfn(0, 1), absf(randfn(0, 0.7)), randfn(0, 1)).normalized() * r * randf_range(0.6, 1.1); var w := sec * 0.62 * randf()
		_put("hat", p, h, Vector3(w, maxf(0.12, (sec - w) * randf_range(0.8, 1.0)), randf_range(0.045, 0.085)), Vector3(0, 0, 0.11), c, Color(2, randf(), 0.35, randf_range(1.2, 2.6)))
	ribbons(p, FxTier.count(7), r, 0.08, Vector2(0.15, 0.0), sec * 0.75, 0.20, c, 2.6, 0.55); flare(p, r * 1.15, sec, 1.1, c, 0.0, true, 0.3); shade(Vector3(p.x, 0, p.z), r * 0.9, sec * 0.75, 0.20, Color("#2e1d14"), sec * 0.35)
func flare(p: Vector3, r: float, life: float = 0.16, k: float = 1.0, c: Color = GOLD, wait: float = 0.0, nguoc: bool = false, day: float = 0.15) -> void:  # loé quay mặt về máy. day: kéo về phía máy quay (phần của r), để bầy quái không che lõi
	_plate("loe", Transform3D(Basis.from_scale(Vector3.ONE * r), p), life, wait, 5, {"manh": k, "mau": c, "dat": 0.0, "nguoc": 1.0 if nguoc else 0.0, "day": day, "toi": 0.0})
func ground_light(p: Vector3, r: float, life: float = 0.35, k: float = 0.8, c: Color = GOLD, wait: float = 0.0) -> void:  # hắt sáng lên đất
	_plate("loe", Transform3D(Basis.from_scale(Vector3(r, 1, r)), Vector3(p.x, p.y + 0.05, p.z)), life, wait, 0, {"manh": k, "mau": c, "dat": 1.0, "nguoc": 0.0, "toi": 0.0})
func shade(p: Vector3, r: float, life: float = 1.2, k: float = 0.55, c: Color = Color("#2e1d14"), wait: float = 0.0) -> void:  # nền tối mềm trên đất: đỡ cho lõi sáng bật lên giữa ban ngày
	_plate("loe", Transform3D(Basis.from_scale(Vector3(r, 1, r)), Vector3(p.x, p.y + 0.035, p.z)), life, wait, -3, {"manh": k, "mau": c, "dat": 1.0, "nguoc": 0.0, "toi": 1.0})
## HÌNH CHÍNH của cú nện: vương miện năng lượng loe ra từ chân vật. r: bán kính ngọn, cao: chiều cao so với r.
func crown(p: Vector3, r: float, life: float = 0.42, cao: float = 0.8, k: float = 1.0, c: Color = Color(1.0, 0.58, 0.18), wait: float = 0.0, truc: Vector3 = Vector3.UP, nong: float = 1.0) -> void:  # truc: hướng miệng vành. nong 0: bụi đá sáng, 1: lửa
	var b := Basis(Vector3.UP, randf() * TAU)
	if truc != Vector3.UP: b = Basis(Quaternion(Vector3.UP, truc.normalized())) * b
	_plate("vanh", Transform3D(b.scaled(Vector3.ONE * r), p), life, wait, 2, {"manh": k, "mau": c, "cao": cao, "nong": nong})
## HÌNH CHÍNH lúc bay: gọi mỗi khung. duoi: vectơ từ đầu về đuôi (m).
## khoa: mã của vật đang bay; mỗi vật một đuôi, tối đa DUOI đuôi cùng lúc, hết chỗ thì lấy đuôi cũ nhất.
const DUOI := 18
var cuoi: Dictionary = {}   # đuôi vừa gọi
var _duoi: Array = []   # {o, m, khoa, t giờ gọi cuối, a mốc sinh, d đời (0: đuôi gọi mỗi khung), v hướng, l dài, k sức}
func _cho_duoi(khoa: int) -> Dictionary:
	var c: Dictionary = {}
	for q: Dictionary in _duoi:
		if khoa != 0 and q.khoa == khoa and (q.o as Node3D).visible: return q
		if c.is_empty() or q.t < c.t: c = q
	if c.is_empty() or ((c.o as Node3D).visible and _duoi.size() < DUOI):
		var q := QuadMesh.new(); q.size = Vector2(2, 2); var m := ShaderMaterial.new(); m.shader = FxFire.sh("min_duoi"); m.render_priority = 2; m.set_shader_parameter("nhieu", _noise())
		var o := MeshInstance3D.new(); o.mesh = q; o.material_override = m; o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-9, -9, -9), Vector3(18, 18, 18)); add_child(o); c = {"o": o, "m": m, "t": -1.0}; _duoi.append(c)
	c.khoa = khoa; c.d = 0.0; (c.m as ShaderMaterial).set_shader_parameter("lech", randf()); return c
func tail(p: Vector3, duoi: Vector3, rong: float, k: float = 1.0, c: Color = Color(1.0, 0.58, 0.18), khoa: int = 1, nong: float = 1.0) -> void:
	var q := _cho_duoi(khoa); cuoi = q; var o: Node3D = q.o; var mt: ShaderMaterial = q.m; o.global_position = p; q.t = gio; o.visible = true
	mt.set_shader_parameter("duoi", duoi); mt.set_shader_parameter("rong", rong); mt.set_shader_parameter("manh", k); mt.set_shader_parameter("mau", c); mt.set_shader_parameter("nong", nong)
## HÌNH CHÍNH của đòn xuyên: một ngọn lực có mũi ở p, thân kéo dài ngược hướng d; mũi trườn tới, đuôi rút theo rồi tắt trong life giây.
func lance(p: Vector3, d: Vector3, dai: float, rong: float, life: float = 0.18, c: Color = Color(1.0, 0.58, 0.18), k: float = 1.15, nong: float = 1.0) -> void:
	tail(p, -d * dai, rong, k, c, 0, nong); var q: Dictionary = _duoi[0]
	for z: Dictionary in _duoi: if z.t == gio and z.khoa == 0 and float(z.d) == 0.0: q = z
	q.a = gio; q.d = life; q.v = d; q.l = dai; q.k = k; q.p = p; q.t = gio + life
func _run_duoi() -> void:
	for q: Dictionary in _duoi:
		var o: Node3D = q.o
		if not o.visible: continue
		var m: ShaderMaterial = q.m; m.set_shader_parameter("gio", gio)
		if q.d <= 0.0: o.visible = gio - q.t < 0.05; continue
		var u: float = (gio - q.a) / q.d; o.visible = u < 1.0
		if u < 1.0: o.global_position = q.p + q.v * (1.0 - (1.0 - u) ** 3.0) * 0.5; m.set_shader_parameter("duoi", -q.v * q.l * (1.0 - 0.72 * u * u)); m.set_shader_parameter("manh", q.k * (1.0 - u * u))
## Vùng sắp nện (thay vòng kẻ đặc fall_mark). r đúng bằng bán kính trúng, sec đúng bằng giờ báo; hạt từ mép bị hút vào tâm.
func zone(p: Vector3, r: float, sec: float, c: Color = Color(1.0, 0.62, 0.22)) -> void:
	_plate("vung", Transform3D(Basis.from_scale(Vector3(r, 1, r) * 1.12), Vector3(p.x, p.y + 0.055, p.z)), sec, 0.0, -1, {"manh": 1.0, "mau": c}); var n := FxTier.count(22)
	for i in n:
		var a := TAU * (i + randf()) / n; var w := sec * 0.70 * randf(); _put("hat", Vector3(p.x, p.y + 0.15, p.z), Vector3(cos(a), randf_range(0.0, 0.25), sin(a)) * r * randf_range(0.80, 1.0), Vector3(w, maxf(0.15, sec - w), 0.060 * tier(i, n)), Vector3(0, 0, 0.09), c, Color(2, randf(), 0.25, randf_range(0.3, 0.9)))
## Nhịp báo trên đất, thay vòng lan: một đợt sáng thấm đất rồi tắt, đốm bật thấp ra ngoài, vài đốm bay lên. Màu đất thì chỉ là bụi.
func pulse(p: Vector3, r: float, c: Color, sec: float = 0.45) -> void:
	var g := Vector3(p.x, p.y, p.z); var s := clampf(r, 0.6, 9.0)
	if c.s < 0.48: dust(g, s * 0.30, FxTier.count(clampi(roundi(5.0 + s), 5, 12)), s * 1.5, clampf(s * 0.26, 0.28, 1.1), 0.55 + s * 0.04, 0.34, 0.0, c.lerp(DUST, 0.5)); return
	if s < 1.0: motes(g + Vector3.UP * 0.4, s * 0.5, FxTier.count(4), 0.45, c, 0.10, 0.8); return
	ground_light(g, s * 1.15, sec * 1.5, 0.62 if s < 3.5 else 0.40, c); sparks(g + Vector3.UP * 0.12, FxTier.count(clampi(roundi(7.0 + s * 2.0), 8, 22)), s * 2.6, 0.062, 0.55, c, Vector2(0.05, 0.55)); embers(g + Vector3.UP * 0.2, s * 0.6, FxTier.count(clampi(roundi(5.0 + s), 6, 14)), 1.1, c, 0.8, 0.055)
func lamp(p: Vector3, r: float, life: float, k: float, wait: float = 0.0) -> void: _lamp.global_position = p; _lamp.omni_range = r; _la = [gio + wait, life, k]
func crack(p: Vector3, r: float, life: float = 1.6, hot: float = 1.0, c: Color = Color(1.0, 0.56, 0.18), wait: float = 0.0) -> void:  # nứt đất có nhiệt
	_plate("nut", Transform3D(Basis(Vector3.UP, randf() * TAU).scaled(Vector3(r, 1, r)), Vector3(p.x, p.y + 0.04, p.z)), life, wait, -2, {"nong": hot, "mau": c})
## Bụi mềm: nhiều lớp mỏng. dir ZERO: toả vành từ r0; hot: ám màu lửa lúc mới bung.
func dust(p: Vector3, r0: float, n: int, speed: float, size: float, life: float = 0.7, op: float = 0.42, hot: float = 0.0, c: Color = DUST, rise: float = 0.25, wait: float = 0.0, bo: Vector3 = Vector3.INF, day: Vector3 = Vector3.ZERO) -> void:  # day: luồng gió đẩy cả cụm (m/s)
	for i in n:
		var a := TAU * (i + randf() * 0.8) / n; var h := Vector3(cos(a), 0, sin(a)); var g := p + h * r0 + Vector3.UP * size * 0.25
		if bo != Vector3.INF and Vector2(g.x - bo.x, g.z - bo.z).length() < 1.4: continue  # chừa chỗ hero đứng
		_put("khoi", g, h * speed * randf_range(0.6, 1.2) + day * randf_range(0.5, 1.15) + Vector3.UP * 0.2, Vector3(wait + randf() * 0.03, life * randf_range(0.75, 1.2), size * (1.35 if i % 4 == 0 else randf_range(0.55, 0.95))), Vector3(4.2, rise, size * 0.35), Color(c, op * randf_range(0.8, 1.15)), Color(randi() % 4, randf(), randf_range(-0.9, 0.9), hot))
## 8. Nổ năng lượng khi trúng: loé → tia lực → tia kim → hạt mềm → tàn. dir: hướng lực (ZERO toả tròn).
func burst(p: Vector3, r: float, dir: Vector3 = Vector3.ZERO, c: Color = GOLD, k: float = 1.0, wait: float = 0.0) -> void:
	# một: lõi loé và vương miện thấp; hai: vệt lớn, dải; ba: tia, hạt, tàn
	var g := Vector3(p.x, 0, p.z); shade(g, r * 1.3, 0.40, 0.38, Color("#2e1d14"), wait); flare(p, r * 1.25, 0.24, 1.35 * k, c, wait, false, 0.5); crown(Vector3(p.x, p.y - 0.25, p.z), r * 1.05, 0.34, 0.45, k, Color(c.r, c.g * 0.80, c.b * 0.62), wait); ground_light(g, r * 1.5, 0.32, 0.55 * k, c, wait)
	streaks(p, dir, FxTier.count(14), r * 15.0, 0.17 * sqrt(r), 0.19, c, 0.40, wait); ribbons(Vector3(p.x, p.y - 0.2, p.z), FxTier.count(5), 0.2, r, Vector2(0.1, 0.35), 0.34, 0.17 * sqrt(r), c, 1.1, 0.5, wait + 0.01)
	sparks(p, FxTier.count(24), r * 8.0, 0.075 * sqrt(r), 0.48, c, Vector2(0.05, 1.15), dir, 0.7, wait + 0.01); motes(p, r * 0.6, FxTier.count(8), 0.50, c, 0.16 * r, 1.0, wait + 0.02); embers(p, r * 0.6, FxTier.count(16), 1.1, c, 0.7, 0.07, wait + 0.05)
