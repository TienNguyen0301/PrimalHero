class_name CanhGo
extends Node3D
## Bất ngờ cuối đường phụ thứ nhất (chủ: Level): nhìn từ đường chính là một gò đá phủ rêu, dưới mép có thứ lấp lánh.
## Tới gần thì gò rung, thò đầu ra: một con rùa đá con đang ngủ. Nó đứng dậy, lạch bạch bỏ sang bên, để lộ cái rương nó nằm đè lên,
## rồi lại thu mình thành gò đá. Không thêm thưởng mới: rương là rương sẵn có của vùng săn.
signal woke(p: Vector3)  # gò vừa cựa mình
const NEAR := 6.2   # hero tới chừng này thì nó thức: còn đủ xa để nó kịp đứng dậy, và chặt cây gỗ kề bên là đánh thức
var tw: TurtleWorld
var z: TurtleZones
var at: Vector3
var awake: bool = false
var _body: Node3D
var _head: Node3D
var _legs: Array[Node3D] = []
var _glint: MultiMesh
var _gait: float = 0.0   # > 0: đang bước, vung chân
var _t: float = 0.0

func _model(parent: Node3D, kind: String, id: String, p: Vector3, sc: float, tint: Color = Color.WHITE) -> Node3D:
	var n: Node3D = Data.model(kind, id).instantiate(); parent.add_child(n); n.position = p; n.scale = Vector3.ONE * sc; Toon.apply(n, false, 0.8, true, tint); return n

func setup(world: TurtleWorld, zones: TurtleZones, p: Vector3) -> void:
	tw = world; z = zones; at = p; position = p
	_body = Node3D.new(); add_child(_body); _body.position.y = -0.18
	_model(_body, "env", "env_boulder_moss", Vector3(0, 0, -0.1), 0.95, Color(0.84, 0.90, 0.78))
	for q: Array in [[0.5, 0.95, -0.35, 0.42], [-0.65, 0.85, 0.15, 0.36]]: _model(_body, "env", "env_fern_cluster", Vector3(q[0], q[1], q[2]), q[3], Color(0.82, 0.95, 0.75))  # cỏ mọc trên mai: trông càng giống gò đất
	_head = _model(_body, "creatures", "part_turtle_head", Vector3(0, 0.15, 0.35), 0.5); _head.visible = false
	for q: Vector3 in [Vector3(-1.15, 0, 0.6), Vector3(1.15, 0, 0.6), Vector3(-1.15, 0, -0.65), Vector3(1.15, 0, -0.65)]:
		var l := Node3D.new(); add_child(l); l.position = q; _model(l, "creatures", "part_turtle_leg", Vector3.ZERO, 0.72); l.scale = Vector3.ONE * 0.01; l.visible = false; _legs.append(l)
	z.wall(p, Vector3(2.5, 2.5, 0), 0.0)
	_glint = CanhNgay1.billboards(self, 4, true)

func wake() -> void:
	if awake: return
	awake = true; woke.emit(at)
	var t := create_tween()
	for d: float in [0.10, -0.09, 0.08, -0.06, 0.0]: t.tween_property(_body, "position:x", d, 0.06)
	Audio.sfx("rua_buoc", 1.0, 0.0); tw.vfx.dust(at + Vector3(0, 0, 1.0), 1.4, 2); tw.vfx.burst(at + Vector3.UP * 1.4, Color("#8fbf4a"), 10, 3.0)
	t.tween_callback(func() -> void: _head.visible = true)
	t.tween_property(_head, "position", Vector3(0, 0.22, 1.38), 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.parallel().tween_property(_head, "scale", Vector3.ONE * 1.15, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for i in 2:  # ngái ngủ: nghiêng đầu nhìn
		t.tween_property(_head, "rotation:z", 0.32 if i == 0 else -0.26, 0.16); t.tween_property(_head, "rotation:z", 0.0, 0.12)
	t.tween_callback(_stand)

func _stand() -> void:
	var t := create_tween()
	for l in _legs:
		l.visible = true; l.create_tween().tween_property(l, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(_body, "position:y", 0.72, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.vfx.rocks(at + Vector3.UP * 0.8, Color("#7d8a6a"), 10, 4.5, 0.8); tw.vfx.dust(at, 1.8, 3); tw.shake(0.22); Audio.sfx("vo_da", 0.5); Audio.buzz(25)
	t.tween_callback(_leave)

func _leave() -> void:  # lộ rương, rồi lạch bạch đi sang bên
	var chest := z.put("env_chest", at, -0.35, 0.9, 0.0); tw._unblock(at)
	tw.vfx.ring(at, 2.2, Color("#ffd35a")); tw.vfx.burst(at + Vector3.UP * 0.8, Color("#fff0c8"), 18, 4.0); Audio.sfx("jingle_mo_khoa", 0.6)
	var to := at + Vector3(3.1, 0, 1.9); var dir := to - at; _gait = 1.0
	var t := create_tween(); t.tween_property(self, "rotation:y", atan2(dir.x, dir.z), 0.3)
	t.parallel().tween_property(self, "position", to, 2.4).set_delay(0.15)
	t.tween_callback(func() -> void: tw._special["chest"] = chest)  # đi khỏi rồi mới mở được, khỏi mở xuyên qua bụng nó
	t.tween_property(self, "rotation:y", atan2(-dir.x, 0.8), 0.35)  # quay đầu ngó lại
	t.tween_callback(func() -> void: _gait = 0.0; _body.rotation.z = 0.0); t.tween_interval(1.1)
	t.tween_callback(_sleep)

func _sleep() -> void:
	var t := create_tween()
	t.tween_property(_head, "position", Vector3(0, 0.15, 0.35), 0.3); t.parallel().tween_property(_head, "scale", Vector3.ONE * 0.5, 0.3)
	t.tween_property(_body, "position:y", -0.18, 0.4).set_trans(Tween.TRANS_SINE)
	for l in _legs: t.parallel().tween_property(l, "scale", Vector3.ONE * 0.01, 0.3)
	t.tween_callback(func() -> void:
		_head.visible = false
		for l in _legs: l.visible = false
		z.wall(position, Vector3(2.5, 2.5, 0), 0.0); tw.guide.open(position); tw.vfx.dust(position, 1.3, 2))

func _process(dt: float) -> void:
	if tw == null or tw.at != "hunt": return
	_t += dt
	var lit: bool = not awake or tw._special.has("chest")
	for i in 4:  # ánh lấp lánh: dưới mép gò lúc ngủ, trên rương khi đã lộ
		var k := fposmod(_t * 0.7 + i * 0.27, 1.0); var s := sin(k * PI) * 0.6 if lit else 0.0
		var o := Vector3(-0.9 + i * 0.6, 0.3 + (i % 2) * 0.25, 1.2) if not awake else (at + Vector3(-0.5 + i * 0.35, 1.0 + (i % 2) * 0.4, 0.2) - position).rotated(Vector3.UP, -rotation.y)
		_glint.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(s * 0.24, s, 1.0) if i % 2 else Vector3(s, s * 0.24, 1.0)), o))
		_glint.set_instance_color(i, Color(1.0, 0.90, 0.45, 1.0))
	if _gait > 0.0:
		for i in _legs.size(): var w := sin(_t * 9.0 + (PI if i in [1, 2] else 0.0)); _legs[i].position.y = maxf(0.0, w) * 0.22; _legs[i].rotation.x = w * 0.28
		_body.position.y = 0.72 + absf(sin(_t * 9.0)) * 0.08; _body.rotation.z = sin(_t * 4.5) * 0.06
	var p := tw.player.global_position
	if not awake and Vector2(p.x - at.x, p.z - at.z).length() < NEAR: wake()
