class_name FxImpact
extends Node3D
## Va chạm dùng chung cho mọi vũ khí, kỹ năng: mảnh vật thật (đá, cục đất, dăm gỗ, mảnh xương) rơi, nảy một lần, nằm lại rồi lún;
## vết toé và vệt khí có hướng. Ba lượt vẽ cố định, ô dùng lại, không đẻ node. Giờ là giờ trong game.
const CAP := 90        # mảnh cùng lúc cho mỗi khối; đầy thì bỏ mảnh già nhất
const CAP_VA := 40
## Chất: [khối, màu tối, màu sáng, nảy, cỡ dẹt ngang, cỡ dẹt dọc]
const MAT := {
	"da": ["da", Color("#5d564f"), Color("#a3968a"), 0.36, 0.85, 0.9], "dat": ["da", Color("#5e4128"), Color("#9a7248"), 0.10, 0.8, 1.0],
	"tang": ["da", Color("#4a3a30"), Color("#84694f"), 0.24, 0.85, 0.9],  # khối vỡ của tảng đá ném: cùng màu đá, ít nảy
	"go": ["dam", Color("#8a5c2e"), Color("#e0b878"), 0.25, 0.20, 0.13], "xuong": ["dam", Color("#c9b88f"), Color("#f4ead0"), 0.30, 0.30, 0.20], "giap": ["dam", Color("#55606a"), Color("#aab4b8"), 0.45, 0.60, 0.16],
}
var _mm: Dictionary = {}
var _mm_o: Dictionary = {}
var _q: Dictionary = {"da": [], "dam": []}
var _va: Array = []
var _vm: MultiMesh
static var _vmat: ShaderMaterial

static func of(w: Node3D) -> FxImpact:
	if w.has_meta("fx_impact") and is_instance_valid(w.get_meta("fx_impact")): return w.get_meta("fx_impact")
	var o := FxImpact.new(); w.add_child(o); w.set_meta("fx_impact", o); return o

static func va_mat() -> ShaderMaterial:
	if _vmat == null: _vmat = ShaderMaterial.new(); _vmat.shader = FxFire.sh("va"); _vmat.render_priority = 4; _vmat.set_shader_parameter("nhieu", FxFire.noise())
	return _vmat

func _ready() -> void:
	top_level = true; global_transform = Transform3D.IDENTITY; process_priority = 11
	for k: String in _q: _mm[k] = _layer(FxRock.mesh(3, 0.34, 0) if k == "da" else FxRock.mesh(5, 0.22, 0), FxRock.mat(Color.WHITE), CAP, false); _mm_o[k] = get_child(-1)
	(_mm_o.da as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON  # khối đá có bóng mới nặng
	_vm = _layer(QuadMesh.new(), va_mat(), CAP_VA, true)

func _layer(m: Mesh, mt: Material, n: int, cu: bool) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = cu; mm.mesh = m; mm.instance_count = n; mm.visible_instance_count = 0
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.material_override = mt; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800)); add_child(o); return mm

## Mảnh văng theo nón quanh dir (ZERO là toả tròn). spread 0..1 độ xoè; up độ hất lên. Cỡ mảnh lệch nhau nhiều: vài miếng to, còn lại vụn.
func debris(kind: String, p: Vector3, dir: Vector3, n: int, speed: float, size: float, life: float = 0.9, spread: float = 0.5, up: float = 0.6, deu: bool = false, mau: Color = Color.TRANSPARENT) -> void:  # deu: mọi mảnh đều là khối vừa, không có vụn. mau: màu riêng thay màu của chất
	var m: Array = MAT.get(kind, MAT.da); var l: Array = _q[m[0]]; var d := Vector3(dir.x, 0, dir.z); var flat := d.length() < 0.01; d = d.normalized(); n = FxTier.count(n)
	for i in n:
		var g := TAU * (i + randf() * 0.8) / maxi(1, n); var go := Vector3(cos(g), 0, sin(g)) if flat else d.rotated(Vector3.UP, randf_range(-1.0, 1.0) * spread * 1.4)
		var z := size * (randf_range(0.8, 1.25) if deu else randf_range(0.9, 1.35) if i % 4 == 0 else randf_range(0.35, 0.7)); var v := speed * randf_range(0.45, 1.0) * (0.8 if i % 4 == 0 else 1.1)
		if l.size() >= CAP: l.pop_front()
		l.append({"p": p, "v": go * v + Vector3.UP * speed * up * randf_range(0.5, 1.1), "s": Vector3(z, z * float(m[4]), z * float(m[5])), "t": 0.0, "d": life * randf_range(0.8, 1.2), "ax": Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized(),
			"r": randf() * TAU, "w": randf_range(9.0, 20.0), "c": (m[1] as Color).lerp(m[2], randf()) if mau.a == 0.0 else mau.darkened(randf() * 0.30), "b": float(m[3]), "n": 0})

## Vết toé ở chỗ trúng: xoè về phía dir. len_ là tầm với (m).
func splat(p: Vector3, dir: Vector3, len_: float, c: Color, hot: float = 1.0, life: float = 0.11) -> void: _add(p + dir.normalized() * len_ * 0.30, dir.normalized() * len_, len_ * 0.9, life, c, hot, 0.0)
## Vệt khí: từ a (đuôi) tới b (đầu). Gọi mỗi khung với cùng key thì chỉ cập nhật một vệt, không phụ thuộc số khung hình mỗi giây.
func streak(key: int, a: Vector3, b: Vector3, wide: float, c: Color, hot: float = 0.6, fade: float = 0.10) -> void:
	if a.distance_to(b) < 0.05: return
	for q: Dictionary in _va:
		if q.key == key and q.t < q.hold: q.p = (a + b) * 0.5; q.x = b - a; q.t = 0.0; return
	_add((a + b) * 0.5, b - a, wide, fade + 0.05, c, hot, 1.0); _va[-1].key = key; _va[-1].hold = 0.05

func _add(p: Vector3, x: Vector3, w: float, life: float, c: Color, hot: float, kind: float) -> void:
	if _va.size() >= CAP_VA: _va.pop_front()
	_va.append({"p": p, "x": x, "w": w, "t": 0.0, "d": life, "c": c, "a": c.a, "h": hot, "k": kind, "s": randf(), "key": 0, "hold": 0.0})

func _process(dt: float) -> void:
	for k: String in _q:
		var l: Array = _q[k]; var mm: MultiMesh = _mm[k]
		if l.is_empty():
			if mm.visible_instance_count != 0: mm.visible_instance_count = 0
			continue
		var keep: Array = []; var n := 0
		for o: Dictionary in l:
			o.t += dt
			if o.t >= o.d: continue
			keep.append(o); var s: Vector3 = o.s; var p: Vector3 = o.p; var v: Vector3 = o.v; var san := s.y * 0.35
			if int(o.n) < 2:
				v.y -= 24.0 * dt; p += v * dt; o.r += float(o.w) * dt
				if p.y <= san and v.y < 0.0:  # chạm đất: nảy một lần theo độ cứng của chất, lần sau nằm yên
					p.y = san; o.n = int(o.n) + 1; v = Vector3(v.x * 0.45, -v.y * float(o.b), v.z * 0.45); o.w = float(o.w) * 0.5
					if v.y < 0.8: o.n = 2
				o.v = v; o.p = p
			var u := clampf((float(o.d) - float(o.t)) / 0.22, 0.0, 1.0); var at := p; at.y -= (1.0 - u) * s.y * 0.6
			mm.set_instance_transform(n, Transform3D(Basis(o.ax, o.r) * Basis.from_scale(s * maxf(0.02, u)), at)); mm.set_instance_color(n, o.c); n += 1
		_q[k] = keep; mm.visible_instance_count = n
	if _va.is_empty():
		if _vm.visible_instance_count != 0: _vm.visible_instance_count = 0
		return
	var kv: Array = []; var m := 0
	for o: Dictionary in _va:
		if o.t >= o.d: continue
		var x: Vector3 = o.x; var lx := x.length(); var ux := x / maxf(lx, 0.001); var s2 := ux.cross(Vector3.UP if absf(ux.y) < 0.95 else Vector3.RIGHT).normalized(); var c: Color = o.c; c.a = o.a
		_vm.set_instance_transform(m, Transform3D(Basis(x, s2 * float(o.w), ux.cross(s2)), o.p)); _vm.set_instance_color(m, c)
		_vm.set_instance_custom_data(m, Color(clampf((float(o.t) - float(o.hold)) / (float(o.d) - float(o.hold)), 0.0, 1.0), o.s, o.h, o.k)); m += 1; kv.append(o); o.t += dt  # khung đầu luôn hiện trọn
	_va = kv; _vm.visible_instance_count = m
