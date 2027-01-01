class_name StoryHeart
extends StoryDawn
## Sáng ngày 8, ngay sau đêm trùm: Vua Sừng Đá không chết. Nó nhìn viên đá lần cuối rồi lùi về phía mấy con nhỏ đang đợi;
## Cụ ủ Đá Tim cho ấm lại rồi trao cho con thú đang nằm lạnh trước cửa hang. Không một câu thoại nào.
const FULL := 18.5
const BACK_CAM := [Vector3(0.0, 1.2, 9.0), 17.0, 17.0, 20.0]   # nhìn về phía đuôi: nó đi xuống, mấy con nhỏ chờ dưới đất
const GIVE := [Vector3(0.5, -1.6, -20.5), 9.0, 33.0, -84.0]   # nhìn ngang: hai cái đầu đối nhau, không đầu nào che đầu nào
var king: Node3D
var stone: Node3D
var halo: Sprite3D
var mam: Turtle
var cubs: Array = []
var cub: Node3D
var _hi: float = 0.0

func play(w: TurtleWorld, cb: Callable) -> void:
	tw = w; then = cb; name = "dawn"; process_priority = -5; _look = TurtleWorld.BACK + Vector3(0, 0, 2.0); kind = "heart"; _hi = tw._high()
	tw.player.combat.cancel(); tw.player.set_physics_process(false); tw.player.velocity = Vector3.ZERO; tw.player.global_position = TurtleWorld.BACK + Vector3(-2.6, 0, 1.4); tw.player.face(TurtleWorld.BACK + Vector3(0, 0, 4))
	if tw._wake and is_instance_valid(tw._wake): tw._wake.visible = false
	for e: Node in tw.find_children("*", "", true, false): if e is Enemy: (e as Enemy).visible = false  # con vừa gục đang diễn nốt: cất đi, nếu không thấy hai Vua cùng lúc
	stone = Data.model("env", "env_heart_stone").instantiate(); add_child(stone); Toon.apply(stone, true, 1.3); stone.scale = Vector3.ONE * 0.75; stone.position = TurtleWorld.BACK + Vector3(0, 0.15, 1.4); halo = StoryDay._halo(stone, Color(1.0, 0.74, 0.36, 0.75), 4.6, Vector3.UP * 0.8, false)
	king = StoryActs.king(self, 0.85); king.position = TurtleWorld.BACK + Vector3(0, 0, 5.4); king.rotation.y = PI; StoryActs._wake_play(king.get_meta("ap"), "recover", 0.6)
	for i in 2 if Story.flag("con_non") else 3:
		var c := StoryActs_cub(Vector3(-2.4 + i * 2.4, -_hi, 21.6 + (i % 2) * 0.9), 0.95, PI, Color(0.66, 0.70, 0.86)); cubs.append(c)
	if tw.home and is_instance_valid(tw.home.cub): tw.home.cub.visible = false  # con non trên lưng vào vai trong cảnh này
	if Story.flag("con_non"): cub = StoryActs_cub(Vector3(2.7, 0, 2.2), 0.95, 0.2, Color.WHITE)
	_backdrop(); _neck(); _hud(false); tw.mood("night")
func StoryActs_cub(p: Vector3, sc: float, yaw: float, tint: Color) -> Node3D:
	var n := Node3D.new(); add_child(n); n.position = TurtleWorld.BACK + p; n.rotation.y = yaw; var m: Node3D = Data.model("creatures", "con_non").instantiate(); n.add_child(m); m.scale = Vector3.ONE * sc; Toon.apply(m, true, 0.8, true, tint); n.set_meta("ap", StoryActs._play(m, "idle", 0.9)); return n

func _process(dt: float) -> void:
	if tw == null or king == null: return
	t += dt; tw.player.move_input = Vector2.ZERO; var B := TurtleWorld.BACK; var ap: AnimationPlayer = king.get_meta("ap"); var f := FxFine.of(tw); var fire := 0.85 + 0.15 * sin(t * 3.0); halo.modulate.a = fire
	if _at(0.0, 0): _look = B + Vector3(0, 0, 3.0); tw.shake(0.2)
	if _at(1.4, 1): StoryActs._wake_play(ap, "idle", 0.6); Audio.sfx("rua_buoc", 0.7, 0.0)  # đứng dậy, chỉ nhìn
	if t > 1.4 and t < 3.4: king.position = B + Vector3(0, 0, lerpf(5.4, 4.4, smoothstep(1.4, 2.6, t)))
	if _at(3.4, 2): StoryActs._wake_play(ap, "walk", 0.9); Audio.sfx("boss_xuat_hien", 0.35, 0.0)
	if t > 3.4 and t < 9.0:  # quay đi, bước qua mép xuống đất
		var k := clampf((t - 3.4) / 4.6, 0.0, 1.0); var z := lerpf(4.4, 18.6, k); king.rotation.y = lerp_angle(PI, 0.0, smoothstep(0.0, 0.16, k)); king.position = B + Vector3(0, -_hi * clampf((z - 9.0) / 8.6, 0.0, 1.0), z)
		if is_instance_valid(cub) and t > 4.0:  # con đã theo mình chạy về với nó
			var q := clampf((t - 4.0) / 4.0, 0.0, 1.0); var cz := lerpf(2.2, 15.8, q); cub.position = B + Vector3(lerpf(2.7, 0.3, smoothstep(0.1, 0.5, q)), -_hi * clampf((cz - 9.0) / 8.6, 0.0, 1.0), cz); StoryActs._wake_play(cub.get_meta("ap"), "run", 1.1)
	if _at(5.2, 3): _shot(BACK_CAM); tw.snap_cine()
	if t > 5.2 and t < 9.0: tw.cine.look = king.position + Vector3(0, 1.0, 0.8)  # máy lùi theo nó, thấy rõ mặt
	if _at(8.0, 4):
		StoryActs._wake_play(ap, "idle", 0.5); Audio.sfx("pet_khi_keu", 0.6, 0.5)
		for c: Node3D in cubs: StoryActs._wake_play(c.get_meta("ap"), "run", 1.2)
	if t > 8.0 and t < 9.0:
		for i in cubs.size(): var c: Node3D = cubs[i]; c.position = c.position.lerp(king.position + Vector3((i - 0.5) * 1.5, 0, 1.5), 1.0 - exp(-4.0 * dt))
	if _at(9.0, 5):  # sáng lên: cắt sang mặt Cụ, đá nằm ngay dưới cằm
		tw.mood("morning"); stone.position = _chin(); stone.scale = Vector3.ONE * 1.1; _shot(FACE); tw.snap_cine(); king.visible = false; tw.ride.act("call")
	if t > 9.0 and t < 12.0:
		stone.position = _chin(); tw.cine.dist = FACE[2] - (t - 9.0) * 1.2; halo.scale = Vector3.ONE * lerpf(0.7, 1.9, smoothstep(9.3, 11.6, t))
		if Engine.get_process_frames() % 8 == 0: f.motes(tw.ride.mouth() + Vector3(0, 0, -0.5), 1.0, 3, 1.1, Color(1.0, 0.80, 0.44), 0.26)
	if _at(9.8, 6): Audio.sfx("jingle_mo_khoa", 0.8); Audio.sfx("rua_buoc", 0.6, 0.0)
	if _at(12.0, 7): _mammoth(); _shot(GIVE); tw.snap_cine()
	if t > 12.6 and t < 14.4:  # trao đá
		var k := smoothstep(12.6, 14.2, t); var a := _chin(); var b := mam.mouth() + Vector3(0, 0.6, 1.6); stone.position = a.lerp(b, k) + Vector3.UP * sin(k * PI) * 2.2; f.tail(stone.position, (a - b) * 0.25, 0.8, 0.9, Color(1.0, 0.70, 0.34), 977, 0.0)
	if _at(14.3, 8):  # con thú nhận hơi ấm, mở mắt, rống
		var at := mam.mouth(); stone.visible = false; f.flare(at, 4.5, 0.5, 1.1, Color(1.0, 0.76, 0.40)); f.motes(at, 2.4, 16, 1.2, Color(1.0, 0.80, 0.44), 0.3); mam.act("call"); tw.ride.act("call"); tw.shake(0.4); Audio.sfx("jingle_thang", 0.9); Audio.sfx("boss_xuat_hien", 0.4, 0.0); Audio.buzz(60)
		var bm: Node = tw.get_node_or_null("beast_mood")
		if bm and bm.folk: bm.folk.cheer_t = 5.0
	if t > 14.3 and wall: (wall.get_node("sang") as Node3D).scale = Vector3.ONE * smoothstep(14.3, 16.5, t)
	tw.night_look = _look; _neck_place()
	if t >= FULL: _done()

func _chin() -> Vector3: return tw.ride.mouth() + Vector3(0.0, -2.0, -2.6)
func _mammoth() -> void:  # con thú nằm lạnh trước cửa hang; cửa hang chỉ sáng lên khi nó đã ấm
	var B := TurtleWorld.BACK
	mam = Turtle.new(); mam.bd = Beast.of("mammoth"); mam.world = tw; mam.scale = Vector3.ONE * 0.62; add_child(mam); mam.position = B + Vector3(1.0, -_hi, -35.0); mam.rotation.y = PI
	wall = Node3D.new(); add_child(wall); wall.position = B + Vector3(19.0, -_hi, -31.0); wall.rotation.y = -PI * 0.5
	for q: Array in [[-7.0, 4.4, 0.2], [7.0, 4.4, 1.4], [-3.8, 5.0, 2.2], [3.9, 5.0, 3.1], [0.0, 5.6, 4.0], [-11.0, 3.8, 0.9], [11.0, 3.8, 2.7]]:
		var n: Node3D = Data.model("env", "env_boulder_moss").instantiate(); wall.add_child(n); n.position = Vector3(q[0], 0.0 if absf(q[0]) > 3.9 else 3.4, 0); n.scale = Vector3.ONE * float(q[1]); n.rotation.y = q[2]; Toon.apply(n, false, 0.8, false, Color(0.80, 0.82, 0.94))
	var s := Node3D.new(); s.name = "sang"; wall.add_child(s); s.position = Vector3(0, 2.4, 2.2); s.scale = Vector3.ONE * 0.01
	StoryDay._halo(s, Color(0.45, 0.85, 1.0, 0.75), 13.0, Vector3.ZERO, false); StoryDay._halo(s, Color(0.85, 0.70, 1.0, 0.8), 6.0, Vector3.ZERO, false)
	for i in 6: var c: Node3D = Data.model("env", "env_quartz").instantiate(); wall.add_child(c); Toon.apply(c, false, 1.2); c.position = Vector3(-4.8 + i * 1.9, 0, 3.0 + (i % 2)); c.scale = Vector3.ONE * (0.9 + 0.3 * (i % 3)); c.rotation.y = i * 1.3
func _unhandled_input(e: InputEvent) -> void:
	if t > 5.0 and (e is InputEventScreenTouch or e is InputEventMouseButton) and e.is_pressed(): get_viewport().set_input_as_handled(); _done()
