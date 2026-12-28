class_name Site
extends Node3D
## Công trường của một ô: góp tới đâu, cấp mới mọc lên từ chân tới đó, phần trên vẫn là cấp cũ. Có giàn gỗ quanh nhà; đủ đồ thì giàn bật tung, nhà mới hiện ra.
var world: TurtleWorld
var id: String = ""
var live: bool = false
var goal: float = 0.0
var cur: float = 0.0
var then: Callable = Callable()   # gọi một lần khi nhà vừa xong
var _new: Array[ShaderMaterial] = []
var _old: Array[ShaderMaterial] = []
var _box: Node3D
var _spots: Array = []
var _top: float = 1.0
var _mm: MultiMesh
var _beam: Array = []   # [gốc, hướng, dài, vận tốc văng]
var _in: float = 0.0
var _hit: float = 0.0
static var _cut: Shader

static func cut_shader() -> Shader:  # shader toon + lát cắt theo độ cao, chỉ dùng cho công trường để cảnh thường khỏi tốn discard
	if _cut == null:
		_cut = Shader.new(); _cut.code = Toon._shader.code.replace("void fragment() {", "uniform float cut_y = 1000.0;\nuniform float cut_up = 1.0;\nvarying float wy;\nvoid vertex() { wy = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }\nvoid fragment() {\n    if ((wy - cut_y) * cut_up > 0.0) discard;").replace("flash_col * flash * 0.35;", "flash_col * flash * 0.35 + vec3(1.0, 0.72, 0.25) * smoothstep(0.16, 0.0, abs(wy - cut_y)) * 0.9;")
	return _cut

func start(q: Dictionary) -> void:
	if live: return
	Audio.sfx("dung_gian", 0.9); live = true; cur = 0.0; _in = 0.0; _new.clear(); _old.clear(); _spots.clear(); _box = Node3D.new(); add_child(_box)
	var lv := Tribe.lv(id); var up := lv if Tribe.broken(id) else lv + 1
	if id == "fence":
		for g: String in world.gates():
			for f: Array in world.gates()[g].fence: _spots.append([Vector3(f[0], 0, f[1]), deg_to_rad(float(f[2]))])
	else: _spots.append([q.lp, float(q.yaw)])
	for s: Array in _spots:
		_copy(up, s, _new, 1.0)
		if lv > 0 and not Tribe.broken(id): _copy(lv, s, _old, -1.0)
	_top = 0.6
	for m in Toon.meshes(_box): _top = maxf(_top, (m.global_transform * m.get_aabb()).end.y - global_position.y)
	if id != "fence": _scaffold(q.lp, float(q.yaw), float(Tribe.bld(id).col) + 0.28)

func _copy(lv: int, s: Array, to: Array[ShaderMaterial], side: float) -> void:
	var n := TurtleZones.house(_box, id, lv, s[0], s[1])
	for m in Toon.apply(n, true, 0.8):
		m.shader = cut_shader(); m.set_shader_parameter("out_k", Vector3(TurtleZones.BLD.r, TurtleZones.BLD.g, TurtleZones.BLD.b)); m.set_shader_parameter("cut_up", side); to.append(m)

func _scaffold(p: Vector3, yaw: float, r: float) -> void:
	_beam.clear(); var h := _top + 0.25; var c: Array = []
	for i in 4: c.append(p + Vector3(r if i in [0, 1] else -r, 0, r if i in [1, 2] else -r).rotated(Vector3.UP, yaw))
	for i in 4:
		_beam.append([c[i], Vector3.UP, h, Vector3.ZERO]); var d: Vector3 = c[(i + 1) % 4] - c[i]
		for k: float in [0.5, 0.94]: _beam.append([c[i] + Vector3.UP * h * k - d * 0.06, d.normalized(), d.length() * 1.12, Vector3.ZERO])
	_mm = MultiMesh.new(); _mm.transform_format = MultiMesh.TRANSFORM_3D; _mm.use_colors = true; _mm.mesh = Carry.mesh("wood"); _mm.instance_count = _beam.size()
	var o := MultiMeshInstance3D.new(); o.multimesh = _mm; o.material_override = Carry.mat(); o.custom_aabb = AABB(Vector3(-12, -1, -12), Vector3(24, 9, 24)); _box.add_child(o); _lay(0.0)

func _lay(k: float) -> void:  # k: giàn dựng lên dần từng thanh
	for i in _beam.size():
		var b: Array = _beam[i]; var s := clampf(k * 3.0 - i * 0.16, 0.001, 1.0); var x: Vector3 = b[1]; var y := Vector3.UP if absf(x.y) < 0.9 else Vector3.RIGHT; var z := x.cross(y).normalized(); y = z.cross(x).normalized()
		_mm.set_instance_transform(i, Transform3D(Basis(x * float(b[2]) * s / 0.38, y * 0.85, z * 0.85), b[0] + x * float(b[2]) * s * 0.5)); _mm.set_instance_color(i, Color.WHITE if i % 2 == 0 else Color(0.82, 0.82, 0.82))

func at_line() -> Vector3:  # chỗ đang xây tới, để tóe bụi và tiếng búa
	var s: Array = _spots[randi() % _spots.size()]; var r := 0.9 if id == "fence" else float(Tribe.bld(id).col) * 0.8; var a := randf() * TAU
	return to_global(s[0] + Vector3(cos(a) * r, _top * cur, sin(a) * r * (0.2 if id == "fence" else 1.0)))

func finish(cb: Callable) -> void: goal = 1.0; then = cb
func clear() -> void:
	if not live: return
	live = false; goal = 0.0; then = Callable(); _mm = null; _box.queue_free(); world.show_main(id, true)

func _process(dt: float) -> void:
	if not live: return
	world.show_main(id, false); _in += dt; cur = move_toward(cur, goal, dt * (1.7 if then.is_valid() else 0.8)); _hit -= dt
	if _mm: _lay(_in * 1.6)
	var y := global_position.y + _top * cur + (0.02 if cur > 0.0 else -0.1)
	for m in _new: m.set_shader_parameter("cut_y", y)
	for m in _old: m.set_shader_parameter("cut_y", y)
	if cur < goal and _hit <= 0.0:
		_hit = 0.11; var p := at_line(); world.vfx.burst(p, Color("#d9b98a"), 5, 2.6); world.vfx.sparks(p, Color("#ffe08a"), 4, 4.5, 0.07); 
		if world.ham.get("id", "") != id: Audio.sfx("bua", 0.75, 0.05)  # hero đang gõ búa ở đây thì tiếng búa theo tay hero
	if cur >= 1.0 and then.is_valid():
		var cb := then; _fling(); clear(); cb.call()

func _fling() -> void:  # giàn gỗ bật tung ra
	if _mm == null: return
	var c: Vector3 = _spots[0][0]
	for i in _beam.size():
		if i % 2 == 1: continue
		var b: Array = _beam[i]; var o := MeshInstance3D.new(); o.mesh = Carry.mesh("wood"); o.material_override = Carry.mat(); world.add_child(o); var a := to_global(b[0] + b[1] * float(b[2]) * 0.5); o.global_position = a
		var d: Vector3 = b[0] - c; d.y = 0; d = d.normalized().rotated(Vector3.UP, randf_range(-0.6, 0.6)) * randf_range(1.4, 2.6); var r := Vector3(randf(), randf(), randf()) * 9.0; var tw := world.create_tween()
		tw.tween_method(func(t: float) -> void: o.global_position = a + d * t + Vector3.UP * (sin(t * PI) * 1.3 - a.y * 0.0 - (a.y - global_position.y) * t); o.rotation = r * t; o.scale = Vector3(2.4, 1, 1) * (1.0 - t * t * 0.8), 0.0, 1.0, 0.6)
		tw.tween_callback(o.queue_free)
