class_name StoryDawn
extends Node3D
## Sáng sau đêm thắng của ngày chuyện (nhịp 8), đúng thứ tự: việc đã làm được (hình hiện từng món), Cụ Rùa mở mắt, đứng dậy,
## bước đi, rồi mới hé tường đá chắn đường và tên nơi kế 3-4 giây. Khoá tay vài giây, chạm sau 3 giây là bỏ qua.
const LONG := 12.4
const OPEN := Vector3(0, 0, 2.2)   # khung của nhịp đầu ngày: đứng lại 2 giây để so trước và sau
var tw: TurtleWorld
var then: Callable
var t: float = 0.0
var wall: Node3D
var _beat: int = 0
var _look := Vector3.ZERO

func play(w: TurtleWorld, cb: Callable) -> void:
	tw = w; then = cb; name = "dawn"; process_priority = -5; _look = TurtleWorld.BACK
	tw.player.combat.cancel(); tw.player.set_physics_process(false); tw.player.velocity = Vector3.ZERO

func _at(s: float, n: int) -> bool:
	if _beat > n or t < s: return false
	_beat = n + 1; return true

func _process(dt: float) -> void:
	if tw == null: return
	t += dt; tw.player.move_input = Vector2.ZERO
	var bm: Node = tw.get_node_or_null("beast_mood")
	_deeds(dt)
	if _at(0.0, 0):  # dân reo quanh bếp
		if bm and bm.folk: bm.folk.cheer_t = 5.0
		Audio.sfx("jingle_thang", 0.6); tw.vfx.ring(TurtleWorld.BACK + BeastMood.SPOT, 5.0, Color("#ffd35a"), false, 0.8)
	if _at(2.2, 1): _look = TurtleWorld.BACK + OPEN  # đúng khung sáng hôm trước: sương tan, lửa cháy, có chòi
	if _at(4.4, 2):  # Cụ mở mắt, ngẩng đầu
		tw.awake = true; tw._over = 20.0; _look = TurtleWorld.BACK + Vector3(0, 0, -7.0); tw.ride.gaze(TurtleWorld.BACK + Vector3(0, 0, -30), 6.0); tw.ride.act("call"); Audio.sfx("rua_buoc", 1.0, 0.0)
	if _at(5.4, 3):  # đứng dậy: đất tụt xuống (TurtleWorld._rest), bụi bốc quanh chân
		tw.shake(0.4); tw._feet_dust(); Audio.sfx("da_roi", 0.6); Audio.buzz(60)
	if _at(6.8, 4): tw.shake(0.3); tw._feet_dust(); Audio.sfx("rua_buoc", 1.0, 0.0)
	if _at(8.0, 5): _wall(); _look = TurtleWorld.BACK + Vector3(0, 0, -29.0); tw.cine = {"pitch": 68.0, "dist": 25.0}
	if _at(8.5, 6):  # chỉ bây giờ mới có tên nơi kế
		var n := String((Story.rule("dawn", {}) as Dictionary).get("next", ""))
		var s := NoRead.t(n)
		if s != "" and wall:  # tên nơi kế đề ngay trên tường đá: không phụ thuộc dải chữ của HUD
			var l := Label3D.new(); l.text = s; l.font = UiKit.title; l.font_size = 96; l.outline_size = 28; l.modulate = UiKit.AMBER; l.outline_modulate = Color("#1c140c"); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.render_priority = 10; l.outline_render_priority = 9; l.pixel_size = 0.014
			wall.add_child(l); l.position = TurtleWorld.BACK + Vector3(0, -tw._high() + 6.5, -31.0)
		Audio.sfx("jingle_mo_khoa", 0.8); tw._feet_dust(); tw.shake(0.2)
	if wall: wall.position.z += dt * 0.9  # Cụ đang đi tới chỗ tường
	tw.night_look = _look
	if t >= LONG: _done()

var _done_pics: Array[Sprite3D] = []
func _deeds(_dt: float) -> void:  # việc mình làm được hiện thành hình trên làng, từng cái một, kèm dấu tick
	var l := NightScreen.deeds()
	if _done_pics.size() < l.size() and t > 0.35 + _done_pics.size() * 0.55:
		var i := _done_pics.size(); var tex := Data.icon(NightScreen.DEEDS[l[i]][0])
		var s := Sprite3D.new(); s.texture = tex; s.billboard = BaseMaterial3D.BILLBOARD_ENABLED; s.no_depth_test = true; s.render_priority = 8; s.pixel_size = 1.7 / maxf(1.0, tex.get_width()); add_child(s)
		s.position = TurtleWorld.BACK + Vector3((i - (l.size() - 1) * 0.5) * 2.4, 4.2, -1.3); _done_pics.append(s)
		s.scale = Vector3.ONE * 0.2; s.create_tween().tween_property(s, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.vfx.ring(s.position, 1.4, Color("#ffd35a")); Audio.note("gop_go", i, 0.9, 60)
	if t > 2.8:
		for s in _done_pics: s.modulate.a = clampf(1.0 - (t - 2.8) / 0.4, 0.0, 1.0)

func _wall() -> void:
	var p := TurtleWorld.BACK + Vector3(0.6, -tw._high(), -31.0); var high := tw._high()
	wall = Node3D.new(); add_child(wall)
	for q: Array in [[-3.6, 0.0, 0.8, 3.6], [0.0, 0.0, 0.3, 4.2], [3.6, 0.0, 0.6, 3.7], [-1.9, 0.45, -0.3, 3.4], [2.0, 0.5, 0.0, 3.2], [0.1, 0.9, 0.1, 3.0], [-6.5, 0.0, 0.5, 3.4], [6.5, 0.0, 0.2, 3.3]]:
		var n: Node3D = Data.model("env", "env_boulder_moss").instantiate(); wall.add_child(n); n.position = p + Vector3(q[0], q[1] * high, q[2]); n.scale = Vector3.ONE * float(q[3]) * 0.72; n.rotation.y = float(q[0]) * 1.7; Toon.apply(n, false, 0.8, false, Color(1.1, 1.0, 0.9))
	tw.vfx.burst(p + Vector3.UP * 2.0, Color("#d8c8a0"), 20, 5.0)
	for i in 7:  # ánh lạ hắt ra từ khe đá: sau tường còn gì đó
		var k := absf(i - 3.0) / 3.0
		StoryDay._halo(wall, Color(0.25, 0.95, 0.85, 0.5 - k * 0.25), 7.0 - k * 2.5, p + Vector3((i - 3) * 2.1, high * 0.35 + 2.5, -3.0), false)
	for i in 3: StoryDay._halo(wall, Color(0.75, 1.0, 0.9, 0.9), 1.1, p + Vector3((i - 1) * 1.8, high * 0.35 + 0.9 + (i % 2) * 0.8, 1.2), false)

func _unhandled_input(e: InputEvent) -> void:
	if t > 3.0 and (e is InputEventScreenTouch or e is InputEventMouseButton) and e.is_pressed(): get_viewport().set_input_as_handled(); _done()

func _done() -> void:
	var cb := then; then = Callable()
	if not cb.is_valid(): return
	tw.awake = true; tw.cine = {}; tw.night_look = Vector3.INF; tw._over = 0.0; tw.player.set_physics_process(true); queue_free(); cb.call()
