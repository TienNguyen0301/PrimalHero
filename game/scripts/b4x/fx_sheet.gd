class_name FxSheet
extends Node3D
## Hạt ảnh chuỗi dùng chung cho mọi hiệu ứng B4X: bụi và khói ("bui"), cháy nổ ("no"). Mỗi loại đúng một lượt vẽ dù có bao nhiêu hạt.
## puff() cho một hạt; burst() cho cả chùm toả ra. Giờ là giờ trong game: khựng hình hay chạy chậm thì hạt chậm theo.
const DIR := "res://assets/vfx/b4x/"   # ảnh chuỗi bake bằng Blender, xem tools/vfx/
const CAP := 72   # hạt cùng lúc mỗi loại; đầy thì bỏ hạt già nhất
## tên: [số khung, cột, hàng, đẩy về phía máy quay (phần của cỡ), thứ tự vẽ: bụi dưới, khói giữa, lửa trên]
const KINDS := {"bui": [24, 8, 3, 0.16, 1], "no": [24, 8, 3, 0.34, 3], "khoi": [32, 8, 4, 0.2, 2]}  # ảnh <tên>_tay.webp, vẽ bằng tools/vfx/ve_khoi_cau.py
var _q: Dictionary = {}   # loại -> danh sách hạt
var _mm: Dictionary = {}
static var _mat: Dictionary = {}

static func of(w: Node3D) -> FxSheet:
	if w.has_meta("fx_sheet") and is_instance_valid(w.get_meta("fx_sheet")): return w.get_meta("fx_sheet")
	var o := FxSheet.new(); w.add_child(o); w.set_meta("fx_sheet", o); return o

static func mat(kind: String) -> ShaderMaterial:
	if not _mat.has(kind):
		var m := ShaderMaterial.new(); m.shader = FxFire.sh("hat_chuoi"); m.render_priority = KINDS[kind][4]; m.set_shader_parameter("tex", load(DIR + kind + "_tay.webp")); m.set_shader_parameter("nhieu", FxFire.noise())
		m.set_shader_parameter("khung", float(KINDS[kind][0])); m.set_shader_parameter("luoi", Vector2(KINDS[kind][1], KINDS[kind][2])); m.set_shader_parameter("day", KINDS[kind][3]); _mat[kind] = m
	return _mat[kind]

func _ready() -> void:
	top_level = true; global_transform = Transform3D.IDENTITY; process_priority = 11

func _open(k: String) -> void:  # lần đầu dùng loại nào mới dựng loại đó
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; var q := QuadMesh.new(); mm.mesh = q; mm.instance_count = CAP; mm.visible_instance_count = 0
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = mat(k); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800)); add_child(o)
	_mm[k] = mm; _q[k] = []

## Một cụm. size: bề ngang lúc nở hết (m). opt: f0, f1 khung đầu và cuối (0..24), grow cỡ lúc mới sinh (phần của size), drag cản gió, grav kéo xuống (m/s²),
## rise bốc lên, hot giữ màu cháy 0..1, spin xoay (rad/giây), wait trễ (giây), ero xói mòn lúc cuối 0..1.
func puff(kind: String, p: Vector3, v: Vector3, size: float, life: float, c: Color = Color.WHITE, opt: Dictionary = {}) -> void:
	if not _mm.has(kind): _open(kind)
	var l: Array = _q[kind]
	if l.size() >= CAP: l.pop_front()
	l.append({"p": p, "v": v, "s": size, "t": -float(opt.get("wait", 0.0)), "d": maxf(0.03, life), "c": c, "a": c.a, "r": float(opt.get("rot", randf() * 0.9 - 0.45)), "w": float(opt.get("spin", randf_range(-0.6, 0.6))),
		"f0": float(opt.get("f0", 0.0)), "f1": float(opt.get("f1", float(KINDS[kind][0]) - 1.0)), "g": float(opt.get("grow", 1.0)), "k": float(opt.get("drag", 4.0)), "gr": float(opt.get("grav", 0.0)), "up": float(opt.get("rise", 0.25)), "h": float(opt.get("hot", 1.0)), "ease": float(opt.get("ease", 1.0)), "e": float(opt.get("ero", 0.0))})

## Cả chùm toả ra từ một điểm. dir ZERO là toả tròn sát đất; có hướng thì phụt theo hướng, spread là độ xoè.
func burst(kind: String, p: Vector3, dir: Vector3, n: int, speed: float, size: float, life: float, c: Color, spread: float = 0.6, opt: Dictionary = {}) -> void:
	var d := Vector3(dir.x, 0, dir.z); var flat := d.length() < 0.01; d = d.normalized()
	for i in n:
		var a := TAU * (i + randf() * 0.7) / maxi(1, n); var side := Vector3(cos(a), 0, sin(a)); var go := side if flat else (d + side * spread * randf()).normalized()
		puff(kind, p + go * size * 0.18, go * speed * randf_range(0.45, 1.0) + Vector3.UP * speed * randf_range(0.02, 0.16), size * randf_range(0.7, 1.25), life * randf_range(0.8, 1.2), c, opt)

func _process(dt: float) -> void:
	for k: String in _q:
		var l: Array = _q[k]; var mm: MultiMesh = _mm[k]
		if l.is_empty():
			if mm.visible_instance_count != 0: mm.visible_instance_count = 0
			continue
		var n := 0; var keep: Array = []
		for o: Dictionary in l:
			o.t += dt
			if o.t >= o.d: continue
			keep.append(o)
			if o.t < 0.0: continue
			var v: Vector3 = o.v; v *= exp(-float(o.k) * dt); v.y += (float(o.up) - float(o.gr)) * dt; o.v = v; var p: Vector3 = o.p + v * dt; p.y = maxf(p.y, 0.05); o.p = p; o.r += float(o.w) * dt
			var u: float = o.t / o.d; var g := 1.0 - (1.0 - u) * (1.0 - u); var s: float = o.s * lerpf(o.g, 1.0, g)
			mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(s, s, s)), p)); var c: Color = o.c; c.a = o.a; mm.set_instance_color(n, c)
			mm.set_instance_custom_data(n, Color(lerpf(o.f0, o.f1, u ** float(o.ease)), o.r, maxf(0.0, (u - 0.35) / 0.65) * float(o.e), o.h)); n += 1
		_q[k] = keep; mm.visible_instance_count = n
