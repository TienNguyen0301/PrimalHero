class_name BeastMood
extends Node3D
## Cự thú lạnh hay ấm: kể mục đích hành trình bằng hình (chủ: Journey). Chỉ là hình, không cộng chỉ số.
## Lạnh: sương trên mai, rìa đầu và nền làng, khói thở, gục đầu, mí mắt nặng, rùng mình. Mảnh đá ấm (cờ manh_am) làm ấm hẳn rồi nguội dần qua mỗi đêm.
## Dân làng ở FolkVillage (con của tw.back), đọc cold từ đây.
const EMBER := "manh_am"
const SPOT := Vector3(-1.7, 0.0, 1.7)   # chỗ đặt mảnh đá trên lưng: giữa sân, chỗ vừa lên mai là thấy
const WARM_R := 3.3
const FLY := 0.7       # giây mảnh đá bay
const MELT := 1.3      # giây sương loang tan
const PUFFS := 5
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
	var bare := minf(1.0, 0.85 + 0.07 * (day - 1))
	return bare if got <= 0 or day < got else minf(bare - 0.22, 0.2 + 0.2 * (day - got))
static func ember_power(day: int, got: int) -> float: return clampf(1.0 - 0.3 * (day - got), 0.25, 1.0)  # mảnh đá sáng yếu dần
func goal() -> float: return cold_of(Tribe.day(), got_day() if placed else 0)

# ---------------- dựng ----------------
func _mat(sh: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://assets/shaders/%s.gdshader" % sh); return m
func _quad(parent: Node3D, size: float) -> MeshInstance3D:
	var q := QuadMesh.new(); q.size = Vector2(1, 1); var o := MeshInstance3D.new(); o.mesh = q; o.material_override = _mat("frost_puff"); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.scale = Vector3.ONE * size; o.visible = false; o.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; parent.add_child(o); return o

func _build() -> void:  # lưng vừa dựng lại (vào game, rùa rộng ra): dựng lại mọi hình trên đó
	_back = tw.back; _ride = null; _puffs.clear(); _mist.clear(); ember = null; _light = null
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
	_ride = tw.ride; _ride.set_frost(_mat("frost"))
	var mouth := Node3D.new(); mouth.name = "breath"; _back.add_child(mouth)
	for i in PUFFS: _puffs.append(_quad(mouth, 1.0)); _puffs[i].set_meta("age", 9.0)
	for i in MIST: _mist.append(_quad(mouth, 3.0))
	folk = FolkVillage.new(); _back.add_child(folk); folk.setup(tw, self)
	if placed: _make_ember(); ember.position = SPOT

func _make_ember() -> void:
	ember = Node3D.new(); ember.name = "ember"; _back.add_child(ember)
	var m: Node3D = Data.model("env", "env_heart_stone").instantiate(); ember.add_child(m); m.name = "stone"; m.scale = Vector3.ONE * 0.55
	for q in Toon.apply(m, false, 1.0, true, Color(1.3, 0.62, 0.32)): q.set_shader_parameter("glow_k", 0.0); q.set_shader_parameter("rim", 1.0)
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
		_ride.act("call")
		if tw.cyc.phase != DayCycle.P.NIGHT: tw._over = 1.5  # liếc trọn con rùa; chạm cần là máy quay về ngay
	if scene_t >= FLY + MELT: scene_t = -1.0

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
	var want := goal(); cold = want if absf(cold - want) > 0.5 and _t < 0.5 else move_toward(cold, want, dt * (0.6 if want < cold else 2.0))
	var pulse := 0.5 + 0.5 * sin(_t * TAU / 3.2)
	_deck.set_shader_parameter("k", cold); _deck.set_shader_parameter("breath", pulse); _prop.set_shader_parameter("k", cold * 0.85)
	var warm := WARM_R * clampf((scene_t - FLY) / MELT, 0.0, 1.0) if scene_t >= 0.0 else (WARM_R * (0.5 + 0.5 * ember_power(Tribe.day(), got)) if placed else 0.0)
	for m: ShaderMaterial in [_deck, _prop]: m.set_shader_parameter("warm_c", TurtleWorld.BACK + SPOT); m.set_shader_parameter("warm_r", warm)
	if ember:
		var pw := ember_power(Tribe.day(), got) * (1.0 + 0.12 * sin(_t * 3.1))
		_light.light_energy = 1.5 * pw; _glow.set_shader_parameter("c", Color("#ff8a30") * Color(pw, pw, pw))
	_turtles(dt)
	_breath(dt)
	folk.tick(dt, cold)

func _turtles(dt: float) -> void:  # hai con Cụ Rùa (trên lưng và dưới đất) cùng một vẻ
	if tw.shell != _shell and tw.shell and is_instance_valid(tw.shell): _shell = tw.shell; _shell.set_frost(_mat("frost"))
	_shiver_t -= dt
	if _shiver_t <= 0.0: _shiver_t = lerpf(12.0, 5.0, cold); _shiver = 0.8 if cold > 0.45 else 0.0
	_shiver = maxf(0.0, _shiver - dt)
	var blink := fmod(_t, 4.6); var shut := clampf(1.0 - absf(blink - 0.45) / 0.45, 0.0, 1.0)  # chớp chậm, nặng
	var want_lid := clampf((cold - 0.25) * 0.75, 0.0, 0.55) + shut * 0.5 * clampf(cold * 1.6, 0.0, 1.0)
	_lid = 0.0 if scene_t >= FLY else lerpf(_lid, want_lid, 1.0 - exp(-14.0 * dt))
	var jit := sin(_t * 48.0) * 0.11 * sin(PI * clampf(_shiver / 0.8, 0.0, 1.0))
	for q: Variant in [_ride, _shell]:
		if q == null or not is_instance_valid(q): continue
		var t: Turtle = q
		if t.frost: t.frost.set_shader_parameter("k", cold); t.frost.set_shader_parameter("lid", _lid)
		t.model.position.x = jit
		var h := t.head_pose(); var cheer := scene_t >= FLY
		h.pitch = lerpf(h.pitch, -0.12 if cheer else 0.42 * clampf((cold - 0.3) * 1.5, 0.0, 1.0), 1.0 - exp(-3.0 * dt))
		h.yaw = lerpf(h.yaw, 1.15 if cheer and t == _ride else 0.0, 1.0 - exp(-4.0 * dt))  # ngoái về phía mảnh đá

func _breath(dt: float) -> void:
	var src: Turtle = _ride if tw.at == "back" else _shell
	var holder := _puffs[0].get_parent() as Node3D
	if holder.get_parent() != (tw.back if tw.at == "back" else tw.hunt) and (tw.at == "back" or tw.hunt):  # khói đi theo chỗ đang đứng
		holder.reparent(tw.back if tw.at == "back" else tw.hunt, false)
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
