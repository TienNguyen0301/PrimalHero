class_name Harvest
extends Node3D
## Cây và tảng đá để chặt (25/12/2026), thay bó củi và đống đá có sẵn. Mỗi nhát: cây rung và vết chém sâu dần, đá rung và văng mảnh;
## nhát cuối: cây nghiêng rồi đổ rầm, đá vỡ tung từng tảng. Phần còn lại (gốc cây, đá vụn) nằm lại cho đẹp, không chắn đường.
const CUT := 0.60       # chỗ gãy của cây, khớp với tools/v3/props_ph_chop.py
const FALL := 0.42      # giây từ nhát cuối tới lúc cây chạm đất, khớp tiếng do_go
const LEAF := [Color("#9fa83a"), Color("#6f8a2e")]
const WOOD := Color("#d8b27c")
const BARK := Color("#8a5a36")
var kind: String = "wood"
var cave: bool = false
var world: World
var gone: bool = false
var _hinge: Node3D       # phần đổ của cây, xoay quanh chỗ gãy
var _cut: Node3D
var _bits: Array[Node3D] = []
var _home: Array[Vector3] = []
var _mid: Array[Vector3] = []
var _body: Node3D
var _id: String
var _dull: Color        # màu thường, trả lại khi đã lấy hết
var _look: Color        # màu đang dùng
var _sway: Vector2 = Vector2.ZERO  # góc lắc của cây (trục x, z), như lò xo
var _sv: Vector2 = Vector2.ZERO
var _tw: Tween

static func make(z: ZoneBuilder, k: String, p: Vector3, yaw: float, sc: float, col: float, is_cave: bool) -> Harvest:
	var id := "env_chop_tree" if k == "wood" else ("env_chop_quartz" if is_cave else "env_chop_rock"); var h := Harvest.new(); h.kind = k; h.cave = is_cave; h.world = z.w; z.root.add_child(h); h.position = p; h.rotation.y = yaw; h.scale = Vector3.ONE * sc
	h._id = id; var m := MeshInstance3D.new(); m.mesh = _whole(id); h.add_child(m); h._body = m; h._dull = z._tone(id) * (Color(0.80, 0.74, 0.78) if k == "wood" else Color(0.92, 0.90, 0.90)); h._paint(h._dull)
	if k == "wood": h.set_meta("fz", 2.9); h.set_meta("fx", 1.3); z.fades.append(h)  # đứng sau cây thì tán mờ đi cho thấy người
	if col > 0.0: z.wall(p, Vector3(col * 2.0, 2.5, 0), 0.0)
	z.taken.append(Vector3(p.x, p.z, maxf(col, 0.6) + 0.4)); z.w.last_put = h; h.set_process(false); return h

const LIT := {"wood": Color(1.10, 1.00, 0.86), "stone": Color(0.98, 1.0, 1.08)}  # sáng hơn nền một chút
var tint: Color = Color.WHITE  # màu cây đá của vùng: mọi cây đá trong rừng săn đều khai thác được nên không cần khác màu nữa
var tip: Sprite3D        # icon gỗ hoặc đá, vào khung hình là hiện
var _tt: Tween
func mark() -> Array[ShaderMaterial]:  # người chơi khai thác được: sáng màu, viền nắng; cây đá của dân làng thì để thường
	var ms := _paint(LIT[kind] * tint)
	_marked = true
	if not Story.late(): _mk_tip()  # chương 2 tới 5: cây nào vào khung hình mới dựng icon, đỡ hàng chục node nằm chờ
	return ms
var _marked: bool = false
func _mk_tip() -> void:
	tip = Sprite3D.new(); tip.texture = Data.icon(kind); tip.billboard = BaseMaterial3D.BILLBOARD_ENABLED; tip.no_depth_test = true; tip.render_priority = 2; tip.top_level = true; tip.visible = false; add_child(tip); tip.pixel_size = 0.90 / maxf(1.0, tip.texture.get_width()); tip.global_position = global_position + Vector3(0, (3.9 if kind == "wood" else 2.0) * scale.x + (0.65 if kind == "wood" else 0.95), 0)
func hint(on: bool) -> void:
	if tip == null and on and _marked: _mk_tip()
	if tip == null or on == bool(tip.get_meta("on", false)): return
	tip.set_meta("on", on)
	if _tt and _tt.is_valid(): _tt.kill()
	_tt = tip.create_tween()
	if on: tip.visible = true; tip.scale = Vector3.ONE * 0.2; _tt.tween_property(tip, "scale", Vector3.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else: _tt.tween_property(tip, "scale", Vector3.ONE * 0.2, 0.12); _tt.tween_callback(func() -> void: tip.visible = false)
func _dim() -> void:  # lấy hết rồi: gốc cây, đá vụn về màu thường
	hint(false); _paint(_dull)

# Chưa ai đụng tới thì cả cây hay tảng đá là một lưới liền: đúng từng đỉnh, đúng vật liệu của các mảnh, chỉ bớt node và lượt vẽ. Nhát đầu tiên mới thay bằng model có mảnh rời.
static var _wholes: Dictionary = {}
static func _whole(id: String) -> Mesh:
	if _wholes.has(id): return _wholes[id]
	var m: Node3D = Data.model("env", id).instantiate(); var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var src: Material
	for q in Toon.meshes(m):
		if q.name == "cut": continue  # vết chém chỉ hiện khi đã chặt
		var x := q.transform; var up := q.get_parent()
		while up is Node3D: x = (up as Node3D).transform * x; up = up.get_parent()
		st.append_from(q.mesh, 0, x); src = q.mesh.surface_get_material(0)
	m.free(); var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, st.commit_to_arrays(), [], {}, src); im.generate_lods(60.0, 25.0, []); _wholes[id] = im.get_mesh(); return _wholes[id]
func _open() -> void:
	if not _body is MeshInstance3D: return
	var one := _body; var m: Node3D = Data.model("env", _id).instantiate(); add_child(m); _body = m; _split(m); remove_child(one); one.free(); _paint(_look)
func _paint(k: Color) -> Array[ShaderMaterial]:
	_look = k; var ms := Toon.apply(_body, false, 0.8, true, k)
	if bool(get_meta("f", false)): set_meta("f", false); world._fade_blockers()  # đang mờ vì che người thì mờ lại ngay với vật liệu mới
	return ms

func _split(m: Node3D) -> void:
	if kind == "wood":
		var top: Node3D = m.find_child("top", true, false); _cut = m.find_child("cut", true, false); _hinge = Node3D.new(); m.add_child(_hinge); _hinge.position.y = CUT
		for n: Node3D in [top, _cut]: n.reparent(_hinge, false); n.position = Vector3(0, -CUT, 0)
		_cut.visible = false; return
	for i in 6:
		var c: MeshInstance3D = m.find_child("c%d" % (i + 1), true, false); _bits.append(c); _home.append(c.position); _mid.append(c.get_aabb().get_center())

func _local(d: Vector3) -> Vector3:  # hướng trong thế giới đổi sang hướng của cây
	return d.rotated(Vector3.UP, -global_rotation.y)

func hit(from: Vector3, left: int, total: int) -> void:  # một nhát rìu hoặc cuốc từ phía from; left: số nhát còn lại
	if gone: return
	_open(); var d := global_position - from; d.y = 0.0; d = d.normalized() if d.length() > 0.05 else Vector3.FORWARD; var sc := scale.x; var v := world.vfx
	if kind == "wood":
		var at := global_position - d * 0.34 * sc + Vector3.UP * 0.80 * sc; var l := _local(d); _cut.visible = true; _cut.rotation.y = atan2(-l.x, -l.z); var k := 0.55 + 0.45 * float(total - left) / maxf(1.0, total); _cut.scale = Vector3(k, k, 0.9 + 0.1 * k); _cut.position = Vector3(0, -CUT + 0.82 * (1.0 - k), 0)
		_chips(at, -d, WOOD, 11, 4.8); _chips(at, -d, BARK, 4, 3.8); v.flash(at, 0.55 * sc, Color("#fff0c8"), 0.10); _leaves(4 if left > 0 else 10)
		_sv += Vector2(l.z, -l.x) * (3.0 + 0.7 * float(total - left)); set_process(true)
		if left <= 0: _fell(d)
		return
	var hp := global_position - d * 0.72 * sc + Vector3.UP * 0.75 * sc; var c := Color("#8f8892") if not cave else Color("#8b80b4")
	v.flash(hp, 0.62 * sc, Color("#fff4d8"), 0.10); v.sparks(hp, Color("#ffe2a0") if not cave else Color("#d9ccff"), 7, 6.5); _chips(hp, -d, c, 7, 4.8); v.rocks(hp, c, 2, 3.6, 0.5)
	if left <= 0: _shatter(d); return
	var l2 := _local(d); _stop(); _tw = create_tween()  # cả tảng giật lùi rồi về chỗ
	_tw.tween_property(_body, "position", l2 * 0.07, 0.04); _tw.tween_property(_body, "position", -l2 * 0.035, 0.06); _tw.tween_property(_body, "position", Vector3.ZERO, 0.08)
	var show := int(round(3.0 * float(total - left) / maxf(1.0, total - 1)))  # các mảnh trên hở dần ra, tới gần cuối thì mảnh đỉnh rơi
	for i in _bits.size():
		if is_instance_valid(_bits[i]) and _bits[i].visible: _bits[i].position = _home[i] + (_mid[i] - Vector3(0, 0.6, 0)) * Vector3(1, 0.5, 1) * 0.045 * show
	if left == 1: _throw(0, d, 2.6)

func _stop() -> void:
	if _tw and _tw.is_valid(): _tw.kill()
	_body.position = Vector3.ZERO

func _chips(p: Vector3, d: Vector3, c: Color, n: int, v: float) -> void:  # dăm văng về phía người chặt, xoè hình quạt
	var cl := c.srgb_to_linear()
	for i in n:
		var a := randf_range(-0.95, 0.95); var o := d.rotated(Vector3.UP, a) * randf_range(0.45, 1.0) + Vector3.UP * randf_range(0.35, 1.05); var life := randf_range(0.45, 0.8); var k := randf_range(0.12, 0.23)
		world.vfx._gem([p, o * v, Vector3(k * 0.7, k * randf_range(1.0, 2.1), k * 0.45), life, life, cl * randf_range(0.8, 1.12), Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized(), 0.0])

func _leaves(n: int) -> void:  # lá rụng từ tán
	for i in n:
		var a := randf() * TAU; var r := randf_range(0.2, 1.0) * scale.x; var life := randf_range(0.7, 1.1); var k := randf_range(0.12, 0.2); var c: Color = LEAF[i % 2]
		world.vfx._gem([_hinge.to_global(Vector3(cos(a) * r, 2.2, sin(a) * r)), Vector3(cos(a), randf_range(0.2, 0.9), sin(a)) * 1.6, Vector3(k, 0.03, k * 1.5), life, life, c.srgb_to_linear(), Vector3(randf_range(-1, 1), 0.3, randf_range(-1, 1)).normalized(), 0.0])

func _process(dt: float) -> void:  # cây rung: lò xo tắt dần
	if _hinge == null or gone: set_process(false); return
	_sv += (-_sway * 420.0 - _sv * 9.0) * dt; _sway += _sv * dt; _hinge.rotation = Vector3(_sway.x, 0, _sway.y)
	if _sway.length() < 0.001 and _sv.length() < 0.02: _hinge.rotation = Vector3.ZERO; _sway = Vector2.ZERO; _sv = Vector2.ZERO; set_process(false)

func _fell(d: Vector3) -> void:  # đổ ra xa người chặt, chạm đất nảy nhẹ, rồi thân và tán tan thành gỗ
	gone = true; _dim(); set_process(false); var l := _local(d); var ax := Vector3(l.z, 0, -l.x).normalized(); var b0 := _hinge.basis; _cut.visible = false; _tw = create_tween()
	var lay := func(a: float) -> void: _hinge.basis = Basis(ax, a) * b0
	_tw.tween_method(lay, 0.0, 1.52, FALL).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN); _tw.tween_callback(_land.bind(d))
	_tw.tween_method(lay, 1.52, 1.40, 0.09).set_ease(Tween.EASE_OUT); _tw.tween_method(lay, 1.40, 1.54, 0.09).set_ease(Tween.EASE_IN); _tw.tween_interval(0.16)
	_tw.tween_property(_hinge, "scale", Vector3(0.05, 0.05, 0.05), 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN); _tw.tween_callback(func() -> void: _hinge.visible = false; _hinge.queue_free())  # diễn xong thì gỡ hẳn cả tán lẫn vết chém, chỉ gốc cây ở lại

func _land(d: Vector3) -> void:
	var p := global_position + d * 2.3 * scale.x; world.vfx.dust(p, 1.15 * scale.x, 2); world.vfx.burst(p + Vector3.UP * 0.4, LEAF[0], 12, 4.2); world.vfx.burst(p + Vector3.UP * 0.4, LEAF[1], 8, 3.6); _chips(global_position + Vector3.UP * CUT * scale.x, d, WOOD, 8, 3.8)
	if near(): world.shake(0.16); Audio.buzz(30)
func near() -> bool: return world.player != null and global_position.distance_to(world.player.global_position) < 12.0

func _throw(i: int, d: Vector3, v: float) -> void:  # một mảnh lăn văng ra, xoay rồi thu nhỏ mất
	if not is_instance_valid(_bits[i]) or not _bits[i].visible: return  # đã tan và gỡ rồi
	var b := _bits[i]
	var l := _local(d); var o := _mid[i] * Vector3(1, 0, 1); o = (o.normalized() + l * 0.7).normalized() if o.length() > 0.05 else l; var from := b.position; var ax := Vector3(o.z, 0, -o.x); var far := v * randf_range(0.42, 0.62); var life := 0.62; var low := _mid[i].y - 0.24; var c := _mid[i]
	var t := b.create_tween()
	t.tween_method(func(k: float) -> void:
		var h := sin(minf(k / 0.62, 1.0) * PI) * 0.55 * v * 0.35 - low * smoothstep(0.0, 0.62, k) + (sin((k - 0.62) / 0.38 * PI) * 0.12 if k > 0.62 else 0.0); var s := 1.0 - smoothstep(0.72, 1.0, k); var r := Basis(ax, k * 3.4 * far * 0.6).scaled(Vector3.ONE * maxf(s, 0.01))
		b.transform = Transform3D(r, from + c + o * far * k + Vector3.UP * h - r * c), 0.0, 1.0, life)
	t.tween_callback(func() -> void: b.visible = false; b.queue_free())  # nhát cuối có thể ném lại mảnh đỉnh đang bay: lượt nào xong trước thì gỡ, lượt kia gắn với mảnh nên tự dừng

func _shatter(d: Vector3) -> void:  # vỡ tung
	gone = true; _dim(); _stop(); var c := Color("#8f8892") if not cave else Color("#8b80b4")
	for i in _bits.size(): _throw(i, d, randf_range(2.6, 3.8))
	var p := global_position + Vector3.UP * 0.5 * scale.x; world.vfx.rocks(p, c, 8, 6.0, 0.8); world.vfx.burst(p, c.lightened(0.15), 12, 5.0); world.vfx.dust(global_position, 1.0 * scale.x, 2); world.vfx.ring(global_position, 1.6 * scale.x, Color("#e8dcc4"), false, 0.28)
	if near(): world.shake(0.15); Audio.buzz(28)
