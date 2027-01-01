class_name BeastMood
extends Node3D
## Cự thú lạnh hay ấm: kể mục đích hành trình bằng hình (chủ: Journey). Chỉ là hình, không cộng chỉ số.
## Lạnh: sương trên mai, rìa đầu và nền làng, khói thở, gục đầu, mí mắt nặng, rùng mình. Có lửa (cờ manh_am) thì Cụ ấm hẳn và GIỮ ấm: sương tan, hoa văn mai sáng dần từ bếp ra, đó là thay đổi do chính người chơi làm được.
## Dân làng ở FolkVillage (con của tw.back), đọc cold từ đây.
const EMBER := "manh_am"
const SPOT := Vector3(0.0, 0.62, -1.3)  # cục lửa nằm trong bếp giữa làng (env_brazier của Cụ Rùa)
const WARM_R := 3.3
const FLY := 0.7       # giây mảnh đá bay
const EYE := 1.6       # giây máy áp vào đầu Cụ; mí mở ngay sau đó
const MELT := 1.3      # giây sương loang tan
const PUFFS := 5
const LOW := 0.9       # Cụ nằm rạp: hạ hình xuống ngần này
const MIST := 5
var tw: TurtleWorld
var folk: FolkVillage
var cold: float = 0.0        # mức đang hiện 0..1
var placed: bool = false     # mảnh đá đã nằm trên mai
var scene_t: float = -1.0    # đang diễn cảnh đặt đá, -1 là không
var scenes: int = 0          # số lần đã diễn, cho test
var ember: Node3D
var _from := Vector3.ZERO
var _back: Node3D
var _shell: Turtle
var _ride: Turtle
var _deck: ShaderMaterial    # nền làng
var _prop: ShaderMaterial    # đá quanh làng
var _puffs: Array[MeshInstance3D] = []
var _mist: Array[MeshInstance3D] = []
var _light: OmniLight3D
var _glow: ShaderMaterial
var _t: float = 0.0
var _breath_t: float = 0.4
var _shiver_t: float = 3.0
var _shiver: float = 0.0
var _lid: float = 0.0
var lid_hold: float = -1.0   # >= 0: cảnh sáng tự cầm mí mắt (1 nhắm, 0 mở)
var _first := true

func setup(t: TurtleWorld) -> void:
	tw = t; name = "beast_mood"
	if tw.has_signal("back_home"): tw.connect("back_home", on_back)

# ---------------- luật (test gọi được, không cần cảnh) ----------------
static func got_day() -> int:  # ngày nhặt được mảnh ấm, 0 là chưa có; đọc từ dữ liệu nên không đóng cứng số ngày
	if not Story.flag(EMBER): return 0
	for k: String in (Data.story.get("days", {}) as Dictionary):
		if (Data.story.days[k].get("steps", []) as Array).any(func(q: Dictionary) -> bool: return String(q.get("mark", "")) == EMBER): return int(k)
	return 1
static func cold_of(day: int, got: int) -> float:  # got 0: chưa có mảnh. Không mảnh thì mỗi ngày lạnh thêm; có mảnh thì ấm hẳn rồi nguội dần, vẫn đỡ hơn không có
	var bare := minf(1.0, 0.93 + 0.07 * (day - 1))
	return bare if got <= 0 or day < got else 0.0
static func ember_power(_day: int, _got: int) -> float: return 1.0  # lửa trong bếp không tàn
func goal() -> float: return cold_of(Tribe.day(), got_day() if placed else 0)

# ---------------- dựng ----------------
## Hoa văn mai: gân sáng màu lửa lan từ bếp ra. Phủ làm lượt vẽ thêm sau lớp sương (cả mai rùa lẫn nền làng), không đụng shader chung.
const GLOW_R := 16.0
static var _vein: Shader
var _veins: ShaderMaterial
var _warm: float = -1.0      # bán kính đã sáng tới, -1 là chưa tính
var _looked: bool = false
static func vein_mat() -> ShaderMaterial:
	if _vein == null:
		_vein = Shader.new(); _vein.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
uniform vec3 c = vec3(0.0);
uniform float r = 0.0;
uniform float k = 1.0;
uniform float zmin = -9.0;   // không phủ lên đầu Cụ: đầu sáng chói thì mất nét mắt
varying vec3 wp; varying float up;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y; }
float wave(vec2 p) { return sin(p.x * 1.15 + sin(p.y * 0.9) * 1.6) + sin(p.y * 1.25 + sin(p.x * 0.8) * 1.7); }
void fragment() {
	vec2 d = wp.xz - c.xz; float l = length(d);
	float line = 1.0 - smoothstep(0.0, 0.12, abs(wave(wp.xz * 0.85)));
	float ring = 1.0 - smoothstep(0.0, 0.12, abs(fract(l * 0.34) - 0.5));
	float a = max(line, ring * 0.45) * (1.0 - smoothstep(r - 1.2, r, l)) * smoothstep(0.15, 0.6, up);
	float front = (1.0 - smoothstep(0.0, 1.1, abs(l - r + 0.6))) * step(r, 15.5);
	float body = smoothstep(zmin - 1.0, zmin + 1.0, wp.z - c.z);
	a *= body; front *= body;
	ALBEDO = vec3(1.0, 0.46, 0.08) * (a * (0.11 + 0.05 * sin(TIME * 2.0 - l * 0.8)) + front * 0.6 * smoothstep(0.15, 0.6, up)) * k;
}"""
	var m := ShaderMaterial.new(); m.shader = _vein; return m

func _mat(sh: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://assets/shaders/%s.gdshader" % sh); return m
func _quad(parent: Node3D, size: float) -> MeshInstance3D:
	var q := QuadMesh.new(); q.size = Vector2(1, 1); var o := MeshInstance3D.new(); o.mesh = q; o.material_override = _mat("frost_puff"); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.scale = Vector3.ONE * size; o.visible = false; o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; parent.add_child(o); return o

func _build() -> void:  # lưng vừa dựng lại (vào game, rùa rộng ra): dựng lại mọi hình trên đó
	_back = tw.back; _ride = null
	if not _puffs.is_empty() and is_instance_valid(_puffs[0]): _puffs[0].get_parent().queue_free()
	_puffs.clear(); _mist.clear(); ember = null; _light = null; _pit = null
	if folk and is_instance_valid(folk): folk.queue_free()
	folk = null
	if not Story.on(): return
	var w := Tribe.wide()
	_deck = _mat("frost_ground"); _deck.set_shader_parameter("half_size", Vector2(6.7, 9.5) * w)
	var mi := MeshInstance3D.new(); mi.name = "frost_deck"; var pm := PlaneMesh.new(); pm.size = Vector2(13.4, 19.0) * w; mi.mesh = pm; mi.material_override = _deck; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _back.add_child(mi); mi.position.y = 0.035
	_prop = _mat("frost"); _prop.set_shader_parameter("world_noise", 1.0); _prop.set_shader_parameter("freq", 1.6)
	for c in _back.get_children():  # đá quanh làng và lều đóng sương theo
		var path := String(c.scene_file_path)
		if "env_boulder" in path or "env_chief_tent" in path:
			for q: MeshInstance3D in c.find_children("*", "MeshInstance3D", true, false): q.material_overlay = _prop
	_veins = vein_mat(); _deck.next_pass = _veins
	_ride = tw.ride; _ride.set_frost(_frost()); _dim_head(_ride)
	var mouth := Node3D.new(); mouth.name = "breath"; tw.add_child(mouth)  # nằm ngoài lưng và đất săn: đất săn bị dỡ mỗi tối, khói mà nằm trong đó thì mất theo
	for i in PUFFS: _puffs.append(_quad(mouth, 1.0)); _puffs[i].set_meta("age", 9.0)
	for i in MIST: _mist.append(_quad(mouth, 3.0))
	folk = FolkVillage.new(); _back.add_child(folk); folk.setup(tw, self)
	if placed: _make_ember(); ember.position = SPOT

## Lửa bếp của ngày chuyện: chưa có cục lửa thì leo lét, chập chờn; lửa về thì bùng lớn. Chỉ là ba đốm sáng chồng nhau, không thêm đèn hay shader.
var _fl: Array[Sprite3D] = []
var _fk: float = 0.0
func _flame(dt: float, got: int) -> void:
	var weak := bool(Story.day().get("weak_fire", false))
	if B4x.on("vfx2"): _bonfire(dt, not weak or placed or scene_t >= FLY); return
	_hearth_cold(weak and not (placed or scene_t >= FLY))
	if not weak and got <= 0:
		for f in _fl: f.visible = false
		return
	if _fl.is_empty() or not is_instance_valid(_fl[0]):
		_fl.clear()
		for q: Array in [[Color(1.0, 0.35, 0.08, 0.75), 2.2, 0.95], [Color(1.0, 0.62, 0.12, 0.9), 1.25, 1.15], [Color(1.0, 0.9, 0.55, 0.95), 0.6, 1.05]]:
			var s := StoryDay._halo(_back, q[0], q[1], Vector3(SPOT.x, q[2], SPOT.z), false); s.set_meta("y", q[2]); s.set_meta("sc", s.pixel_size); _fl.append(s)
	var lit := placed or scene_t >= FLY
	for f in _fl: f.visible = lit
	_fk = move_toward(_fk, 1.75 if lit else 0.3, dt * (3.0 if lit else 1.0))
	if not lit:
		if not tw._fires.is_empty(): tw._fires[0].light_color = Color("#ff4a20"); tw._fires[0].light_energy = 0.16 + 0.05 * sin(_t * 2.3)
		return
	if not tw._fires.is_empty(): tw._fires[0].light_color = Color("#ffcf96")
	if lit and scene_t >= FLY and scene_t < FLY + 0.12: _fk = 2.8; tw.vfx.burst(TurtleWorld.BACK + SPOT, Color("#ffb048"), 26, 6.0); tw.vfx.ring(TurtleWorld.BACK + SPOT, 8.0, Color("#ffd9a0"), false, 1.0)
	var night := tw.cyc.phase == DayCycle.P.NIGHT
	for i in _fl.size():
		var s := _fl[i]; var jit := sin(_t * (9.0 + i * 4.0) + i) * 0.10 + sin(_t * 23.0 + i * 2.0) * 0.06
		s.visible = true; s.pixel_size = float(s.get_meta("sc")) * _fk * (1.0 + jit) * (0.8 if night and i == 0 else 1.0); s.position.y = float(s.get_meta("y")) + (_fk - 0.55) * 0.35 + jit * 0.2
	if lit and Engine.get_process_frames() % 20 == 0 and tw.at == "back": tw.vfx.burst(TurtleWorld.BACK + SPOT + Vector3.UP * 0.9, Color("#ffb048"), 2, 1.6)
	if not tw._fires.is_empty(): tw._fires[0].light_energy = maxf(0.0, _fk * 0.75 * (1.0 + 0.12 * sin(_t * 11.0)))

## Bếp làng mới: một đống củi thật thay cho cái bếp đá và mấy đốm sáng. Tắt khoá vfx2 thì về cách cũ.
var _bon: FxBonfire
func _bonfire(dt: float, lit: bool) -> void:
	if tw.hearth == null or not is_instance_valid(tw.hearth): return
	if _bon == null or not is_instance_valid(_bon) or _bon.get_parent() != _back: FxTier.start(); _bon = FxBonfire.make(_back, tw.hearth.position, FxBonfire.pick); _fk = 1.0 if lit else 0.0
	_bon.visible = tw.hearth.visible or _bon.get_meta("an", false); tw.hearth.visible = false; _bon.set_meta("an", true)
	if lit and scene_t >= FLY and scene_t < FLY + 0.12: _fk = 1.55; FxBlast._kho(tw).sparks(TurtleWorld.BACK + SPOT + Vector3.UP * 0.5, 1.0, 26)
	_fk = move_toward(_fk, 1.0 if lit else 0.0, dt * (0.5 if _fk > 1.0 else 1.6)); _bon.k = _fk
	if not tw._fires.is_empty(): _bon.light = tw._fires[0]; _bon.light.light_color = Color("#ffb877") if lit else Color("#ff4a20"); _bon.light_k = maxf(0.30, tw._fire_k * 1.05) if lit else 0.0

var _pit: Node3D
var _smoke: Array[Sprite3D] = []
var _coal: Array[Sprite3D] = []
func _hearth_cold(cold_: bool) -> void:
	var braziers: Array = _back.get_children().filter(func(c: Node) -> bool: return "env_brazier" in String(c.scene_file_path))
	for c: Node3D in braziers:
		if c.visible == cold_ and (cold_ or _pit != null): c.visible = not cold_
	if not cold_:
		if _pit and is_instance_valid(_pit): _pit.queue_free()
		_pit = null; return
	if _pit == null or not is_instance_valid(_pit) or _pit.get_parent() != _back:
		_pit = Node3D.new(); _pit.name = "bep_tat"; _back.add_child(_pit); _pit.position = Vector3(SPOT.x, 0, SPOT.z); _smoke.clear(); _coal.clear()
		for i in 8:  # vòng đá và mấy khúc than
			var a := TAU * i / 8.0; Terrain._box(_pit, Terrain._mat("cliff"), Vector3(0.38, 0.26, 0.32), Vector3(cos(a) * 0.72, 0.12, sin(a) * 0.72), -a, 0.0, true)
		for i in 4: Terrain._box(_pit, Terrain._mat("crack"), Vector3(0.16, 0.14, 0.75), Vector3(0, 0.1 + i * 0.015, 0), i * 0.8, 0.0)
		for q: Array in [[Vector3(0.12, 0.3, 0.1), 0.62], [Vector3(-0.2, 0.28, -0.08), 0.42], [Vector3(0.05, 0.26, -0.22), 0.3]]:
			var s := StoryDay._halo(_pit, Color(1.0, 0.16, 0.03, 0.95), float(q[1]), q[0], false); s.set_meta("sc", s.pixel_size); _coal.append(s)
		for i in 5:
			var s := StoryDay._halo(_pit, Color(0.90, 0.89, 0.92, 0.95), 0.8, Vector3.ZERO, false); s.render_priority = 1; _smoke.append(s)
	for i in _coal.size(): _coal[i].pixel_size = float(_coal[i].get_meta("sc")) * (0.8 + 0.3 * absf(sin(_t * 1.7 + i * 2.1)))
	for i in _smoke.size():  # khói mảnh bốc lên, loãng dần
		var u := fmod(_t * 0.22 + i * 0.2, 1.0); var s := _smoke[i]
		s.position = Vector3(sin(u * 5.0 + i) * 0.35 * u + u * 0.5, 0.7 + u * 3.6, 0); s.pixel_size = (0.5 + u * 0.9) * 0.8 / 64.0; s.modulate.a = sin(PI * u) * 0.9

func _dim_head(t: Turtle) -> void:  # đầu Cụ hứng nắng và lửa: hạ sáng để thấy mắt
	if not Story.has(): return
	for mi: MeshInstance3D in t.model.find_children("Neck_part", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m := mi.get_surface_override_material(i) as ShaderMaterial
			if m == null: m = mi.material_override as ShaderMaterial
			if m: m.set_shader_parameter("out_k", Vector3(0.66, 0.64, 0.66))

func _face() -> Vector3: return _ride.mouth() + Vector3(-4.0, 0.8, 1.8)  # giữa mặt (đầu đang ngoái về bếp nên lệch khỏi mõm), nhìn chéo từ phía trước

func _frost() -> ShaderMaterial:  # sương trên rùa, kèm lượt hoa văn ấm
	var m := _mat("frost"); m.next_pass = _veins; return m

func _make_ember() -> void:
	ember = Node3D.new(); ember.name = "ember"; _back.add_child(ember)
	var m: Node3D = Data.model("env", "env_heart_stone").instantiate(); ember.add_child(m); m.name = "stone"; m.scale = Vector3.ONE * 0.55; Toon.apply(m, false, 0.9, true, Color(1.9, 0.95, 0.45))  # cùng vẻ với mảnh nhặt dưới đất
	var g := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(3.8, 3.8); g.mesh = pm; _glow = ShaderMaterial.new(); _glow.shader = TurtleZones._glow_sh(); _glow.set_shader_parameter("c", Color("#ff8a30")); g.material_override = _glow; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ember.add_child(g); g.position.y = 0.06
	_light = OmniLight3D.new(); _light.omni_range = 4.0; _light.light_color = Color("#ff9a48"); _light.light_energy = 0.0; _light.position.y = 1.1; ember.add_child(_light)

# ---------------- cảnh mang đồ về ----------------
func on_back(carried: Dictionary) -> void:  # tín hiệu của Level; không khoá cần, máy quay chỉ liếc khi hero đứng yên
	_sync()
	if folk and (bool(carried.get("npc", false)) or int(carried.get("stone", 0)) > 0 or int(carried.get("wood", 0)) > 0 or bool(carried.get("horn", false)) or bool(carried.get("ember", false))): folk.cheer()
	if bool(carried.get("ember", false)): give_ember()

func give_ember() -> void:
	if placed or scene_t >= 0.0 or not Story.on() or _back == null: return
	scene_t = 0.0; scenes += 1; _make_ember(); _from = tw.player.global_position - TurtleWorld.BACK + Vector3.UP * 1.3; ember.position = _from
	if folk: folk.cheer()
	Audio.sfx("nem_vut", 0.6)

func _scene(dt: float) -> void:
	var was := scene_t; scene_t += dt
	var k := clampf(scene_t / FLY, 0.0, 1.0)
	ember.position = _from.lerp(SPOT, k) + Vector3.UP * sin(k * PI) * 2.6; ember.rotation.y += dt * 9.0 * (1.0 - k)
	if was < FLY and scene_t >= FLY:  # chạm mai: ấm lên
		placed = true; var p := TurtleWorld.BACK + SPOT; tw.vfx.ring(p, 3.6, Color("#ffb050"), false, 0.7); tw.vfx.flash(p + Vector3.UP * 0.8, 1.8, Color("#ffc070"), 0.3, Color("#fff0d0")); tw.shake(0.15); Audio.sfx("jingle_mo_khoa", 0.7)
	if was < FLY + 0.15 and scene_t >= FLY + 0.15:  # Cụ mở mắt, ngẩng đầu, ngoái lại
		_ride.act("call"); Audio.sfx("rua_buoc", 1.0, 0.0); Audio.sfx("boss_xuat_hien", 0.3, 0.0); tw.shake(0.3); Audio.buzz(80)  # gầm khẽ
		if tw.cyc.phase != DayCycle.P.NIGHT and not Story.rule("weak_fire", false): tw._over = 1.5  # liếc trọn con rùa; chạm cần là máy quay về ngay
	var close := bool(Story.rule("weak_fire", false)) and tw.cyc.phase != DayCycle.P.NIGHT
	if close and was < EYE and scene_t >= EYE and tw.at == "back":  # khoảnh khắc chính: áp vào mắt Cụ; giữ máy, đang giữ cần cũng không huỷ được
		tw.cine = {"look": _face(), "pitch": 27.0, "dist": 22.0, "yaw": -142.0}; _looked = true; tw.hold(2.4); tw.snap_cine()  # cắt thẳng vào mặt: lướt thì hết nửa cảnh mới tới
	if _looked and tw.at != "back": tw.cine = {}; _looked = false; tw.hold_t = 0.0  # lỡ rời lưng giữa cảnh
	if _looked and not tw.cine.is_empty(): tw.cine.look = _face()  # đầu Cụ còn đang ngẩng: máy bám theo
	if close and was < EYE + 1.0 and scene_t >= EYE + 1.0: Audio.sfx("rua_buoc", 0.9, 0.0); tw.shake(0.2); tw.vfx.ring(_ride.mouth(), 2.6, Color("#ffd9a0"), false, 0.8)
	if scene_t >= (EYE + 2.4 if close else FLY + MELT):
		scene_t = -1.0
		if _looked: tw.cine = {}; _looked = false

# ---------------- mỗi khung hình ----------------
func _sync() -> void:
	if tw.back == null or tw.player == null: return
	if _first: _first = false; placed = got_day() > 0  # mở lại game: mảnh đá đã nằm sẵn
	if _back != tw.back or (Story.on() and folk == null): _build()

func _process(dt: float) -> void:
	_sync()
	if _back == null or folk == null: return
	if not Story.on(): folk.visible = false; return
	_t += dt
	var got := got_day()
	if got <= 0 and placed: placed = false; if ember: ember.queue_free(); ember = null
	if got > 0 and not placed and scene_t < 0.0 and tw.at == "back": give_ember()  # chưa có tín hiệu back_home thì vẫn diễn khi vừa lên lưng
	if scene_t >= 0.0: _scene(dt)
	if placed and Story.has() and not Story.flag("lua_bep"): Story.mark("lua_bep"); tw._show_built()  # lửa đã nằm trong bếp: giờ mới bày ô dựng chòi
	_flame(dt, got)
	if _warm < 0.0 or got <= 0: _warm = GLOW_R if placed else 0.0
	elif scene_t >= FLY or placed: _warm = move_toward(_warm, GLOW_R, dt * 6.0)
	if _veins: _veins.set_shader_parameter("c", TurtleWorld.BACK + SPOT); _veins.set_shader_parameter("r", _warm); _veins.set_shader_parameter("k", 1.0 if tw.cyc.phase != DayCycle.P.NIGHT else 0.6)
	var want := 0.0 if tw.awake else goal(); cold = want if absf(cold - want) > 0.5 and _t < 0.5 else move_toward(cold, want, dt * (0.6 if want < cold else 2.0))
	var pulse := 0.5 + 0.5 * sin(_t * TAU / 3.2)
	_deck.set_shader_parameter("k", cold); _deck.set_shader_parameter("breath", pulse); _prop.set_shader_parameter("k", cold * 0.85)
	var warm := WARM_R * clampf((scene_t - FLY) / MELT, 0.0, 1.0) if scene_t >= 0.0 else (WARM_R * (0.5 + 0.5 * ember_power(Tribe.day(), got)) if placed else 0.0)
	for m: ShaderMaterial in [_deck, _prop]: m.set_shader_parameter("warm_c", TurtleWorld.BACK + SPOT); m.set_shader_parameter("warm_r", warm)
	if ember:
		var pw := ember_power(Tribe.day(), got) * (1.0 + 0.12 * sin(_t * 3.1))
		_light.light_energy = (0.45 if B4x.on("vfx2") and scene_t < 0.0 else 1.5) * pw;  # bếp mới tự có đèn và quầng: đá lửa chỉ góp thêm một chút
		if B4x.on("vfx2"): (ember.get_node("stone") as Node3D).visible = scene_t >= 0.0 and scene_t < FLY + 0.3; _glow.set_shader_parameter("c", Color("#ff8a30") * (0.45 * pw))
		else: _glow.set_shader_parameter("c", Color("#ff8a30") * Color(pw, pw, pw))
	_turtles(dt)
	_breath(dt)
	folk.tick(dt, cold)

func _turtles(dt: float) -> void:  # hai con Cụ Rùa (trên lưng và dưới đất) cùng một vẻ
	if tw.shell != _shell and tw.shell and is_instance_valid(tw.shell): _shell = tw.shell; _shell.set_frost(_frost())
	if _shell and is_instance_valid(_shell): _shell.model.position.y = -LOW if String(Story.rule("travel", "")) == "rest" else 0.0  # dưới đất: ngày chuyện Cụ nằm rạp
	_shiver_t -= dt
	if _shiver_t <= 0.0: _shiver_t = lerpf(12.0, 5.0, cold); _shiver = 0.8 if cold > 0.45 else 0.0
	_shiver = maxf(0.0, _shiver - dt)
	var blink := fmod(_t, 4.6); var shut := clampf(1.0 - absf(blink - 0.45) / 0.45, 0.0, 1.0)  # chớp chậm, nặng
	var asleep := bool(Story.rule("weak_fire", false)) and not placed  # chưa có lửa: nhắm nghiền
	var want_lid := 1.0 if asleep else clampf((cold - 0.25) * 0.75, 0.0, 0.55) + shut * 0.5 * clampf(cold * 1.6, 0.0, 1.0)
	var opening := scene_t >= 0.0 and bool(Story.rule("weak_fire", false)) and tw.cyc.phase != DayCycle.P.NIGHT
	if opening: _lid = clampf(1.0 - (scene_t - EYE - 0.6) / 0.7, 0.0, 1.0)  # nhắm cho tới khi máy đã áp vào, rồi mở từ từ
	else: _lid = 0.0 if scene_t >= FLY or tw.awake or placed else lerpf(_lid, want_lid, 1.0 - exp(-14.0 * dt))
	if lid_hold >= 0.0: _lid = lid_hold
	var jit := sin(_t * 48.0) * 0.11 * sin(PI * clampf(_shiver / 0.8, 0.0, 1.0))
	for q: Variant in [_ride, _shell]:
		if q == null or not is_instance_valid(q): continue
		var t: Turtle = q
		if t.frost: t.frost.set_shader_parameter("k", cold); t.frost.set_shader_parameter("lid", _lid)
		t.model.position.x = jit
		var h := t.head_pose(); var cheer := scene_t >= FLY or tw.awake
		h.pitch = lerpf(h.pitch, -0.12 if cheer else (0.62 if asleep else 0.42) * clampf((cold - 0.3) * 1.5, 0.0, 1.0), 1.0 - exp(-3.0 * dt))
		h.yaw = lerpf(h.yaw, 1.15 if scene_t >= FLY and t == _ride else 0.0, 1.0 - exp(-4.0 * dt))  # ngoái về phía mảnh đá

func _breath(dt: float) -> void:
	var src: Turtle = _ride if tw.at == "back" else _shell
	_breath_t -= dt
	if _breath_t <= 0.0 and cold > 0.3 and src and is_instance_valid(src):
		_breath_t = 3.2; var m := src.mouth()
		for i in PUFFS:
			var p := _puffs[i]; p.set_meta("age", -0.13 * i); p.set_meta("at", m); p.set_meta("s", src.scale.x)
	for i in PUFFS:
		var p := _puffs[i]; var age := float(p.get_meta("age")) + dt; p.set_meta("age", age)
		p.visible = age >= 0.0 and age < 2.0
		if not p.visible: continue
		var u := age / 2.0; var s := float(p.get_meta("s"))
		var out := 1.0 - (1.0 - u) * (1.0 - u); var side := -1.0 if i % 2 == 0 else 1.0  # phụt ra hai bên mũi rồi bốc lên, máy quay đứng sau vẫn thấy
		p.global_position = (p.get_meta("at") as Vector3) + Vector3(side * (1.2 + 3.4 * out), 0.6 + 2.8 * u, -2.2 * out + i * 0.2) * s
		p.scale = Vector3.ONE * (1.8 + 4.0 * u) * s
		var pm := p.material_override as ShaderMaterial; pm.set_shader_parameter("a", 0.95 * cold * minf(1.0, u * 8.0) * (1.0 - u * u)); pm.set_shader_parameter("seed", i * 3.1)
	var w := Tribe.wide()
	for i in MIST:  # hơi lạnh bò sát mép làng
		var p := _mist[i]; p.visible = tw.at == "back" and cold > 0.5
		if not p.visible: continue
		var u := fmod(_t * 0.07 + i * 0.2, 1.0); var side := -1.0 if i % 2 == 0 else 1.0
		p.global_position = TurtleWorld.BACK + Vector3(side * (5.6 - 2.2 * u) * w, 0.7, (-6.0 + 3.0 * i) * w)
		var pm := p.material_override as ShaderMaterial; pm.set_shader_parameter("a", 0.34 * (cold - 0.4) * sin(PI * u)); pm.set_shader_parameter("seed", i * 5.7 + _t * 0.2)
