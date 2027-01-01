class_name StoryDawn
extends Node3D
## Sáng sau đêm thắng của ngày chuyện (nhịp 8), đúng thứ tự: việc đã làm được (hình hiện từng món), Cụ Rùa mở mắt, đứng dậy,
## bước đi, rồi mới hé thứ chắn đường kế và tên nơi kế 3-4 giây. Khoá tay vài giây, chạm sau 3 giây là bỏ qua.
## dawn.kind: "wall" tường đá (ngày 1), "stream" bước qua đá vỡ tới suối gãy cầu (ngày 2), "cry" lội suối rồi nghe tiếng kêu cứu (ngày 3).
const LONG := 12.4
const OPEN := Vector3(0, 0, 2.2)   # khung của nhịp đầu ngày: đứng lại 2 giây để so trước và sau
# Các khung máy trước mặt Cụ: [điểm nhìn so với giữa lưng, góc cúi, khoảng cách, góc xoay]
const FACE := [Vector3(-1.0, -1.8, -10.5), 17.0, 29.0, -148.0]   # áp mặt: thấy mắt mở
const WALK := [Vector3(0.0, -2.8, -8.0), 22.0, 39.0, -140.0]     # lùi ra: chân bước, làng có lửa và chòi trên lưng
const ROAD := [Vector3(0.0, -2.5, -18.5), 27.0, 43.0, -64.0]     # nhìn ngang: đầu Cụ bên này, tường đá bên kia
const STOP := -22.5                                              # tường tới đây (ngay trước mũi Cụ) thì Cụ phải đứng lại
var tw: TurtleWorld
var then: Callable
var t: float = 0.0
var wall: Node3D
var _beat: int = 0
var _look := Vector3.ZERO
var kind: String = "wall"
var _pass: Node3D          # thứ Cụ bước qua: đá vỡ hai bên đường, dòng suối
var _splash: float = 0.0

func play(w: TurtleWorld, cb: Callable) -> void:
	tw = w; then = cb; name = "dawn"; process_priority = -5; _look = TurtleWorld.BACK
	tw.player.combat.cancel(); tw.player.set_physics_process(false); tw.player.velocity = Vector3.ZERO
	kind = String((Story.rule("dawn", {}) as Dictionary).get("kind", "wall"))
	if tw._wake and is_instance_valid(tw._wake): tw._wake.visible = false
	match kind:
		"stream": _rubble()
		"cry": _pass = _river(-20.0, Story.flag("cau")); Story.mark("nghe_keu")
	_backdrop(); _neck(); _hud(false)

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
	if _at(4.4, 2):  # cắt sang trước mặt Cụ, mắt còn nhắm
		if bm: bm.lid_hold = 1.0
		_shot(FACE); tw.snap_cine()
	if t >= 4.4 and t < 6.6: tw.cine.dist = FACE[2] - (t - 4.4) * 1.6  # máy nhích vào mặt
	if bm and t >= 4.4 and t < 6.6: bm.lid_hold = clampf(1.0 - (t - 5.0) / 0.8, 0.0, 1.0)  # mí mở từ từ
	if _at(5.8, 3):  # mở mắt xong thì gầm khẽ
		tw.ride.act("call"); Audio.sfx("rua_buoc", 1.0, 0.0); Audio.sfx("boss_xuat_hien", 0.3, 0.0)
	if _at(6.6, 4):  # đứng dậy: đất tụt xuống (TurtleWorld._rest), bụi bốc quanh chân, rồi bước
		tw.awake = true; _shot(WALK); tw.shake(0.4); tw._feet_dust(); Audio.sfx("da_roi", 0.6); Audio.buzz(60)
	if _at(7.8, 5): tw.shake(0.3); tw._feet_dust(); Audio.sfx("rua_buoc", 1.0, 0.0)
	if _at(8.8, 6):
		match kind:
			"stream": wall = _river(-25.0, false); _wall_z = -25.0
			"wall": _wall()
			"gorge", "door", "nest": _gate_ahead()
		_shot(ROAD); tw.snap_cine()
	if _at(9.2, 7):  # chỉ bây giờ mới có tên nơi kế
		var n := String((Story.rule("dawn", {}) as Dictionary).get("next", ""))
		var s := NoRead.t(n)
		if s != "" and wall:
			tw.told = true  # tên nơi kế đề ngay trên tường đá: không phụ thuộc dải chữ của HUD
			var l := Label3D.new(); l.text = s; l.font = UiKit.title; l.font_size = 96; l.outline_size = 28; l.modulate = UiKit.AMBER; l.outline_modulate = Color("#1c140c"); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.render_priority = 10; l.outline_render_priority = 9; l.pixel_size = 0.013
			add_child(l); l.position = TurtleWorld.BACK + Vector3(0.0, 8.0, -19.0)  # giữa khung nhìn ngang, không trôi theo tường
		if kind == "cry": tw.halt = true; tw.ride.gaze(TurtleWorld.BACK + Vector3(-9, 0, -20), 4.0); _cry()
		else: Audio.sfx("jingle_mo_khoa", 0.8)
	if _pass and tw.awake and not tw.halt: _pass.position.z += dt * tw.ride.speed; _wade(dt)
	if wall and not tw.halt:  # Cụ đang đi tới: tường trôi lại cùng tốc độ mặt đất, tới mũi thì Cụ khựng
		var left := STOP - (_wall_z + wall.position.z)
		wall.position.z += minf(left, dt * tw.ride.speed)
		if left <= 0.02:
			tw.halt = true; tw.shake(0.45); tw._feet_dust(); tw.vfx.burst(TurtleWorld.BACK + Vector3(0, -tw._high() + 2.5, STOP + 2.0), Color("#d8c8a0"), 26, 6.0); tw.ride.gaze(TurtleWorld.BACK + Vector3(-9, 0, -20), 4.0); Audio.sfx("vo_da", 0.7); Audio.buzz(40)
	tw.night_look = _look; _neck_place()
	if t >= LONG: _done()

## Dòng suối ngang đường ở chỗ z so với giữa lưng, kèm cọc cầu gãy; có cầu gỗ thì bắc sẵn hai thân cây.
func _river(z: float, bridge: bool) -> Node3D:
	var o := Node3D.new(); add_child(o); var y := -tw._high() + 0.06; var c := TurtleWorld.BACK
	Terrain._mesh(o, Terrain._ribbon(c + Vector3(-60, 0, z), c + Vector3(60, 0, z), 6.0, y), Terrain.water_mat(true), false)
	for i in 12:  # đá hai bờ, so le
		var n: Node3D = Data.model("env", "env_rock_small" if i % 3 else "env_boulder_moss").instantiate(); o.add_child(n); Toon.apply(n, false, 0.8, false, Color(1.05, 1.0, 0.92))
		n.position = c + Vector3(-16.5 + i * 3.0, y, z + (3.5 if i % 2 else -3.5)); n.scale = Vector3.ONE * (0.55 + 0.25 * (i % 3)); n.rotation.y = i * 1.9
	if bridge:
		for s: float in [-1.0, 1.0]:
			var n: Node3D = Data.model("env", "env_hollow_log").instantiate(); o.add_child(n); Toon.apply(n, false, 0.8, false, Color(1.12, 1.0, 0.86)); n.position = c + Vector3(s * 1.2 - 8.0, y, z); n.rotation.y = PI * 0.5; n.scale = Vector3(2.6, 1.0, 1.0)
	else:
		for q: Array in [[-5.5, 2.3, 0.10], [-3.0, 2.5, -0.16], [-5.3, -2.4, -0.12], [-2.8, -2.2, 0.22]]: Terrain._box(o, Terrain._mat("wood"), Vector3(0.34, 3.2, 0.34), c + Vector3(q[0], y + 1.2, z + q[1]), 0.3, q[2], false)
		for q: Array in [[-4.2, 2.6, 0.5], [-4.0, -1.9, -0.7]]: Terrain._box(o, Terrain._mat("wood_end"), Vector3(2.4, 0.16, 0.6), c + Vector3(q[0], y + 1.5, z + q[1]), 0.1, q[2], false)
	return o

func _rubble() -> void:  # đống đá hôm qua đã tung sang hai bên, Cụ bước vào giữa
	_pass = Node3D.new(); add_child(_pass); var y := -tw._high()
	for i in 10:
		var side := 1.0 if i % 2 else -1.0; var n: Node3D = Data.model("env", "env_boulder_moss" if i % 3 else "env_rock_wall").instantiate(); _pass.add_child(n); Toon.apply(n, false, 0.8, false, Color(1.1, 1.0, 0.9))
		n.position = TurtleWorld.BACK + Vector3(side * (8.2 + (i % 3) * 1.5), y - 0.2, -19.0 + i * 1.1); n.scale = Vector3.ONE * (1.3 + 0.35 * (i % 4)); n.rotation = Vector3(0.3 * side, i * 1.3, 0.2)

func _wade(dt: float) -> void:  # chân Cụ khoả nước lúc dòng suối trôi ngang dưới đầu, dưới bụng
	if kind != "cry": return
	_splash -= dt
	if _splash > 0.0: return
	_splash = 0.28; var z := -20.0 + _pass.position.z
	for x: float in [-6.0, 6.0]: tw.vfx.burst(TurtleWorld.BACK + Vector3(x + randf_range(-0.8, 0.8), -tw._high() + 0.3, z + randf_range(-1.5, 1.5)), Color("#bfeee6"), 9, 4.5)
	if _beat <= 9: Audio.sfx("nuoc_ban", 0.35)

func _cry() -> void:  # tiếng kêu vọng ra từ phía trước: ba nhịp, không chữ nào hé nơi kế
	var at := TurtleWorld.BACK + Vector3(0.0, 7.5, -20.0); var tex := Data.icon("warn")
	var s := Sprite3D.new(); s.texture = tex; s.billboard = BaseMaterial3D.BILLBOARD_ENABLED; s.no_depth_test = true; s.render_priority = 10; s.pixel_size = 3.4 / maxf(1.0, tex.get_width()); add_child(s); s.position = at; s.scale = Vector3.ONE * 0.01
	var w := NoRead.t("Cứu với!")
	if w != "":
		var l := Label3D.new(); l.text = w; l.font = UiKit.title; l.font_size = 96; l.outline_size = 28; l.modulate = UiKit.CREAM; l.outline_modulate = Color("#1c140c"); l.billboard = BaseMaterial3D.BILLBOARD_ENABLED; l.no_depth_test = true; l.render_priority = 10; l.outline_render_priority = 9; l.pixel_size = 0.018; add_child(l); l.position = at + Vector3(0, -2.9, 0)
	var t := s.create_tween()
	for i in 3:
		t.tween_callback(func() -> void: Audio.sfx("pet_khi_keu", 1.0 - i * 0.1, 0.25))
		t.tween_property(s, "scale", Vector3.ONE * 1.15, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(s, "scale", Vector3.ONE * 0.9, 0.4); t.tween_interval(0.3)

func _shot(q: Array) -> void: tw.cine = {"look": TurtleWorld.BACK + (q[0] as Vector3), "pitch": q[1], "dist": q[2], "yaw": q[3], "hold": true}

## Đầu Cụ là một khối rời, nhìn từ trước thì như quả bóng lơ lửng: nối một đoạn cổ từ dưới mép mai ra sau đầu.
var _co: MeshInstance3D
func _neck() -> void:
	var m := CylinderMesh.new(); m.top_radius = 2.1; m.bottom_radius = 3.0; m.height = 1.0; m.radial_segments = 14; m.rings = 1
	var mat := StandardMaterial3D.new(); mat.albedo_color = Color("#8a7a38"); mat.roughness = 1.0; mat.metallic_specular = 0.0; mat.emission_enabled = true; mat.emission = Color("#3a3216")
	_co = MeshInstance3D.new(); _co.name = "co"; _co.mesh = m; _co.material_override = mat; add_child(_co); _neck_place()
func _neck_place() -> void:
	var w := Tribe.wide(); var a := TurtleWorld.BACK + Vector3(0, -5.6, -9.0) * w; var b := tw.ride.mouth() + Vector3(0, -0.9, 2.6) * w
	var v := b - a; var x := v.normalized().cross(Vector3.RIGHT).normalized(); var y := v.normalized()
	_co.global_transform = Transform3D(Basis(y.cross(x) * w, y * v.length(), x * w), (a + b) * 0.5)

func _hud(on: bool) -> void:  # cảnh kể chuyện: cất nút và thanh cho thoáng
	var h: Variant = tw.get_parent().get("hud")
	if h is CanvasItem or h is CanvasLayer: h.visible = on

## Nền trời và đồi xa: máy hạ thấp thì mép mặt đất lộ ra nền trống. Game không dùng Sky nên quây một vòng trời chuyển màu,
## thêm hai lớp đồi tròn; chỉ sống cùng cảnh này.
static var _sky_sh: Shader
func _backdrop() -> void:
	if _sky_sh == null:
		_sky_sh = Shader.new(); _sky_sh.code = """shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, shadows_disabled;
uniform vec3 low : source_color; uniform vec3 mid : source_color; uniform vec3 high : source_color;
uniform float base = 0.0; uniform float tall = 30.0;
varying float h;
void vertex() { h = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y; }
void fragment() { float k = clamp((h - base) / tall, 0.0, 1.0); ALBEDO = mix(mix(low, mid, smoothstep(0.0, 0.35, k)), high, smoothstep(0.35, 1.0, k)); }"""
	var y := -tw._high(); var root := Node3D.new(); root.name = "troi"; add_child(root); root.position = TurtleWorld.BACK + Vector3(0, y, 0)
	var part := func(mesh: Mesh, p: Vector3, sc: Vector3, cols: Array, base: float, tall: float) -> void:
		var o := MeshInstance3D.new(); o.mesh = mesh; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = _sky_sh
		for i in 3: m.set_shader_parameter(["low", "mid", "high"][i], Color(cols[i]))
		m.set_shader_parameter("base", y + base); m.set_shader_parameter("tall", tall); o.material_override = m; root.add_child(o); o.position = p; o.scale = sc
	var dome := CylinderMesh.new(); dome.top_radius = 70.0; dome.bottom_radius = 70.0; dome.height = 66.0; dome.radial_segments = 40; dome.rings = 1; dome.cap_top = false; dome.cap_bottom = false
	part.call(dome, Vector3(0, 30.0, 0), Vector3.ONE, ["#c8c79c", "#f2d9ae", "#8fb8c8"], 2.0, 30.0)
	var floor_ := PlaneMesh.new(); floor_.size = Vector2(150, 150)
	part.call(floor_, Vector3(0, -1.2, 0), Vector3.ONE, ["#7c9a62", "#7c9a62", "#7c9a62"], 0.0, 1.0)
	var ball := SphereMesh.new(); ball.radius = 1.0; ball.height = 2.0; ball.radial_segments = 24; ball.rings = 8
	var rng := RandomNumberGenerator.new(); rng.seed = 12
	for i in 34:  # lớp gần đậm, lớp xa nhạt hơn
		var far := i % 2 == 0; var a := TAU * i / 34.0 + rng.randf_range(-0.08, 0.08); var r := 65.0 if far else 58.0
		part.call(ball, Vector3(cos(a) * r, -1.0, sin(a) * r), Vector3(rng.randf_range(8.0, 13.0), rng.randf_range(9.0, 15.0) if far else rng.randf_range(4.0, 8.0), rng.randf_range(6.0, 9.0)),
			["#a9b98c", "#93b098", "#86a6a2"] if far else ["#8aa866", "#6f9460", "#5f8a66"], 0.0, 14.0)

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

var _wall_z := -28.0
func _wall() -> void:
	var p := TurtleWorld.BACK + Vector3(0.6, -tw._high(), _wall_z); var high := tw._high()
	wall = Node3D.new(); add_child(wall)
	for q: Array in [[-3.6, 0.0, 0.8, 3.6], [0.0, 0.0, 0.3, 4.2], [3.6, 0.0, 0.6, 3.7], [-1.9, 0.45, -0.3, 3.4], [2.0, 0.5, 0.0, 3.2], [0.1, 0.9, 0.1, 3.0], [-6.5, 0.0, 0.5, 3.4], [6.5, 0.0, 0.2, 3.3], [-9.4, 0.0, 0.9, 3.0], [9.4, 0.0, 0.7, 3.1], [-4.6, 0.7, 0.0, 2.8], [4.8, 0.7, 0.3, 2.7]]:
		var n: Node3D = Data.model("env", "env_boulder_moss").instantiate(); wall.add_child(n); n.position = p + Vector3(q[0], q[1] * high, q[2]); n.scale = Vector3.ONE * float(q[3]) * 0.9; n.rotation.y = float(q[0]) * 1.7; Toon.apply(n, false, 0.8, false, Color(1.1, 1.0, 0.9))
	tw.vfx.burst(p + Vector3.UP * 2.0, Color("#d8c8a0"), 20, 5.0)
	for i in 7:  # ánh lạ hắt ra từ khe đá: sau tường còn gì đó
		var k := absf(i - 3.0) / 3.0
		StoryDay._halo(wall, Color(0.25, 0.95, 0.85, 0.5 - k * 0.25), 7.0 - k * 2.5, p + Vector3((i - 3) * 2.1, high * 0.35 + 2.5, -3.0), false)
	for i in 3: StoryDay._halo(wall, Color(0.75, 1.0, 0.9, 0.9), 1.1, p + Vector3((i - 1) * 1.8, high * 0.35 + 0.9 + (i % 2) * 0.8, 1.2), false)

func _gate_ahead() -> void:  # nơi kế của ngày 4, 5, 6: hẻm đá đang lở, cửa đá ba ấn, miệng ổ hắt hơi ấm
	_wall_z = -27.0; var y := -tw._high(); var c := TurtleWorld.BACK + Vector3(0, y, _wall_z); wall = Node3D.new(); add_child(wall)
	var rock := func(p: Vector3, sc: Vector3, yaw: float, tint: Color) -> void:
		var n: Node3D = Data.model("env", "env_boulder_moss").instantiate(); wall.add_child(n); Toon.apply(n, false, 0.8, false, tint); n.position = c + p; n.scale = sc; n.rotation.y = yaw
	match kind:
		"gorge":
			for i in 5:
				for s: float in [-1.0, 1.0]: rock.call(Vector3(s * (4.6 + (i % 2) * 0.8), 0, -i * 3.4), Vector3(2.2, 5.6 + (i % 3) * 0.7, 2.0), i * 1.1 + s, Color(1.18, 0.86, 0.68))
			for i in 9:  # đá còn đang rơi trong khe
				var r := TeachFx.stone(wall, 0.9 + 0.3 * (i % 3), "wall2"); var x := -2.4 + (i % 4) * 1.6; var z := -1.0 - (i % 3) * 2.2; r.position = c + Vector3(x, 11.0, z); r.visible = false
				var tn := r.create_tween(); tn.tween_interval(0.35 + i * 0.28); tn.tween_callback(func() -> void: r.visible = true); tn.tween_property(r, "position:y", c.y + 0.4, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				tn.tween_callback(func() -> void: FxFine.of(tw).dust(r.global_position, 0.9, 5, 2.0, 1.6, 0.8, 0.45); tw.shake(0.12); Audio.sfx("da_roi", 0.5, 0.1))
		"door":
			var g: Node3D = Data.model("env", "env_boss_gate").instantiate(); wall.add_child(g); Toon.apply(g, false, 0.8, false, Color(1.05, 1.0, 0.92)); g.position = c; g.scale = Vector3.ONE * 1.7
			Terrain._box(wall, Terrain._mat("wall"), Vector3(7.4, 6.0, 1.0), c + Vector3(0, 2.8, 0.2))
			for i in 3: StoryDay._halo(wall, Color(0.36, 0.94, 0.88, 0.85), 1.7, c + Vector3((i - 1) * 2.1, 3.6, 1.4), false); StoryDay._halo(wall, Color(0.36, 0.94, 0.88, 0.30), 4.0, c + Vector3((i - 1) * 2.1, 3.6, 1.3), false)
			for s: float in [-1.0, 1.0]:
				for i in 3: rock.call(Vector3(s * (7.6 + i * 3.4), 0, -0.6 - i), Vector3.ONE * (3.4 - i * 0.4), i * 1.7 + s, Color(0.92, 1.04, 0.84))
		"nest":
			for q: Array in [[-5.2, 0.0, 3.6], [5.2, 0.0, 3.6], [-3.4, 3.2, 2.8], [3.5, 3.2, 2.8], [0.0, 4.6, 3.3], [-9.0, 0.0, 3.0], [9.0, 0.0, 3.0]]: rock.call(Vector3(q[0], q[1], 0), Vector3.ONE * float(q[2]), float(q[0]), Color(0.92, 0.80, 0.72))
			Terrain._box(wall, Terrain._mat("crack"), Vector3(7.0, 6.0, 0.4), c + Vector3(0, 2.6, -1.4))
			StoryDay._halo(wall, Color(1.0, 0.62, 0.26, 0.85), 9.0, c + Vector3(0, 2.2, 0.2), false); StoryDay._halo(wall, Color(1.0, 0.86, 0.56, 0.9), 3.2, c + Vector3(0, 1.6, 0.6), false)
	tw.vfx.burst(c + Vector3.UP * 2.0, Color("#d8c8a0"), 16, 5.0)

func _unhandled_input(e: InputEvent) -> void:
	if t > 3.0 and (e is InputEventScreenTouch or e is InputEventMouseButton) and e.is_pressed(): get_viewport().set_input_as_handled(); _done()

func _done() -> void:
	var cb := then; then = Callable()
	if not cb.is_valid(): return
	var bm: Node = tw.get_node_or_null("beast_mood")
	if bm: bm.lid_hold = -1.0
	if tw._wake and is_instance_valid(tw._wake): tw._wake.visible = true
	tw.awake = true; tw.halt = false; tw.cine = {}; tw.night_look = Vector3.INF; tw._over = 0.0; tw.snap_cine(); _hud(true); tw.player.set_physics_process(true); queue_free(); cb.call()
