class_name Player
extends CharacterBody3D
## Di chuyển + hoạt ảnh + kỹ năng. Chiến đấu tự động nằm ở CombatController.
signal died

var move_input: Vector2 = Vector2.ZERO
var health: Health
var combat: CombatController
var world: World
var skill_left: float = 0.0
var hero: String = "roc"
var _tree: AnimationTree
var _ap: AnimationPlayer
var _mats: Array[ShaderMaterial] = []
var _flash: float = 0.0
var _run: float = 0.0
var _held: Held
var _model: Node3D
var _step: float = 0.0
var _cast: float = 0.0
var _body: Array[ShaderMaterial] = []  # vật liệu của riêng thân hero, để đổi skin
var _base: Array = []
var _worn: Array[Node] = []
var _look: String = ""
var _aura: float = 0.0
var lean: float = 0.0  # B4x juice: 0..1 ngả người lấy đà ném lao (FxReady đặt)
var coil: float = 0.0  # B4x juice: dương là ngả ra sau giương lao, âm là chồm theo cú ném (Held đặt)

const UPPER := ["Spine", "Spine1", "Spine2", "Neck", "Head", "head", "RightShoulder", "RightArm", "RightForeArm", "RightHand", "hand_r", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "hand_l"]

func setup(w: World, h: String) -> void:
	world = w; hero = h

func _ready() -> void:
	collision_layer = 2; collision_mask = 1; physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_ON; _was = global_position
	var cs := CollisionShape3D.new(); var cap := CapsuleShape3D.new(); cap.radius = 0.38; cap.height = 1.7; cs.shape = cap; cs.position.y = 0.85; add_child(cs)
	_make_body()
	health = Health.new(); add_child(health); health.setup(Progress.max_hp(), Progress.armor())
	if int(Progress.s.hp) > 0:
		health.hp = mini(int(Progress.s.hp), health.max_hp)
	health.damaged.connect(_on_damaged); health.died.connect(_on_died)
	combat = CombatController.new(); combat.player = self; combat.world = world; add_child(combat)
	Progress.stats_changed.connect(_refresh); Progress.weapons_changed.connect(_refresh); Progress.level_up.connect(func(_l: int) -> void: _refresh())
	_hold(); _dress()

func _make_body() -> void:
	_model = Data.model("heroes", "hero_" + hero).instantiate(); _model.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; add_child(_model)
	_mats = Toon.calm(Toon.apply(_model, true)); _body = _mats.duplicate(); _base = [_mats[0].get_shader_parameter("tex"), _mats[0].get_shader_parameter("glow")]
	_sit = SitPose.put(_model); _ap = Toon.anim(_model); Toon.loops(_ap, ["Idle", "Run", "Walk"])
	_build_tree()

func set_hero(h: String) -> void:  # đổi người đi săn: thay thân, giữ nguyên máu và vũ khí
	if h == hero: return
	hero = h; var yaw := _model.rotation.y; _model.queue_free(); _held = null; _worn.clear(); _look = ""; mount = null; _mount_ap = null; _model.position.y = 0.0; _make_body(); _model.rotation.y = yaw; _hold(); _dress()

var mount: Node3D
var _mount_ap: AnimationPlayer
var _sit: SitPose
var _rim: float = 0.0
func set_rim(k: float) -> void:  # viền sáng quanh người để dễ thấy khi máy quay đứng xa
	if is_equal_approx(k, _rim): return
	_rim = k
	for m in _mats: m.set_shader_parameter("rim", k)
var _seat: float = 0.0
func set_mount(on: bool) -> void:  # cưỡi lợn rừng: thú là con của thân hero nên quay cùng nhau
	Progress.riding = on; health.armor = Progress.armor()
	if on == (mount != null): return
	if not on: mount.queue_free(); mount = null; _mount_ap = null; _model.position.y = 0.0; _sit.active = false; return
	var id := Progress.mount_id(); var d: Dictionary = Data.mounts.items[id]; mount = Mounts.make(id); _model.add_child(mount); _sit.active = true; _seat = float(d.seat) - _sit.drop; mount.position = Vector3(0, -_seat, float(d.back)); _model.position.y = _seat; _mount_ap = Toon.anim(mount); _mount_ap.play("idle")

func _dress() -> void:  # chế độ Lưng Rùa: đồ đang mặc và skin hiện lên người
	if Progress.mode != "rua" or _look == Dress.key(): return
	_look = Dress.key()
	for n in _worn: n.queue_free()
	_mats = _body.duplicate(); _worn = Dress.gear(_model, Dress.ids(), _mats, hero)
	if hero == "roc": Dress.skin(_body, Progress.s.skin, _base)
	var k := _rim; _rim = -1.0; set_rim(k)

func _build_tree() -> void:
	var skel: Skeleton3D = _model.find_children("*", "Skeleton3D", true, false)[0]
	var sp := String(_ap.get_node(_ap.root_node).get_path_to(skel))
	var bt := AnimationNodeBlendTree.new()
	for q: Array in [["idle", "Idle"], ["run", "Run"], ["throw", "Throw"], ["full", "Ultimate"], ["hit", "Hit"], ["death", "Death"]]:
		var a := AnimationNodeAnimation.new(); a.animation = q[1]; bt.add_node(q[0], a)
	var ts := AnimationNodeTimeScale.new(); bt.add_node("rs", ts); bt.connect_node("rs", 0, "run")
	var tt := AnimationNodeTimeScale.new(); bt.add_node("tt", tt); bt.connect_node("tt", 0, "throw")
	var tf := AnimationNodeTimeScale.new(); bt.add_node("tf", tf); bt.connect_node("tf", 0, "full")
	bt.add_node("move", AnimationNodeBlend2.new()); bt.connect_node("move", 0, "idle"); bt.connect_node("move", 1, "rs")
	var o1 := AnimationNodeOneShot.new(); o1.filter_enabled = true; o1.fadein_time = 0.06; o1.fadeout_time = 0.15
	var o2 := AnimationNodeOneShot.new(); o2.fadein_time = 0.08; o2.fadeout_time = 0.2
	var o3 := AnimationNodeOneShot.new(); o3.filter_enabled = true; o3.fadein_time = 0.04; o3.fadeout_time = 0.15
	for b: String in UPPER:
		if skel.find_bone(b) >= 0:
			o1.set_filter_path(NodePath(sp + ":" + b), true); o3.set_filter_path(NodePath(sp + ":" + b), true)
	bt.add_node("os_hit", o3); bt.connect_node("os_hit", 0, "move"); bt.connect_node("os_hit", 1, "hit")
	bt.add_node("os_throw", o1); bt.connect_node("os_throw", 0, "os_hit"); bt.connect_node("os_throw", 1, "tt")
	bt.add_node("os_full", o2); bt.connect_node("os_full", 0, "os_throw"); bt.connect_node("os_full", 1, "tf")
	var tr := AnimationNodeTransition.new(); tr.xfade_time = 0.12; tr.add_input("live"); tr.add_input("dead")
	bt.add_node("life", tr); bt.connect_node("life", 0, "os_full"); bt.connect_node("life", 1, "death")
	bt.connect_node("output", 0, "life")
	_tree = AnimationTree.new(); _tree.tree_root = bt; _model.add_child(_tree); _tree.anim_player = _tree.get_path_to(_ap); _tree.active = true
	_tree["parameters/tt/scale"] = 1.5; _tree["parameters/life/transition_request"] = "live"
	_held = Held.rig(_model); _held.player = self

func _hold() -> void:
	_held.carry(Progress.s.equipped)
	if Progress.mode == "rua": _held.tools()

func hand_pos() -> Vector3: return _held.muzzle() if _held else global_position + Vector3.UP * 1.3

func _refresh() -> void:
	var m := Progress.max_hp()
	if m > health.max_hp:
		health.hp += m - health.max_hp
	health.max_hp = m; health.armor = Progress.armor(); health.changed.emit(); _hold(); _dress()


func face(p: Vector3) -> void:
	var d := p - global_position
	if Vector2(d.x, d.z).length() > 0.05:
		_yaw_to = atan2(d.x, d.z)
var _yaw_to: float = PI

var _work_p: Vector3
var _work_t: float = 0.0
func work(kind: String, p: Vector3) -> void: _work_p = p; _work_t = 0.45; _held.work(kind)  # vung rìu chặt cây, vung cuốc đập đá, gõ búa xây nhà; quay mặt về chỗ đang làm
func play_throw() -> void: _tree["parameters/os_throw/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE  # vung tay chặt cây, đập đá

func use_skill() -> bool:
	if health.dead or skill_left > 0.0:
		return false
	skill_left = Progress.skill_cd(); _cast = 0.55
	_tree["parameters/tf/scale"] = 1.4; _tree["parameters/os_full/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
	var sk: Dictionary = Data.prog.skill
	get_tree().create_timer(0.38, false).timeout.connect(func() -> void:
		if health.dead or not is_inside_tree():
			return
		if Progress.mode == "rua":
			SkillFx.cast(world, Progress.skill_id())
			return
		world.vfx.ring(global_position, float(sk.radius), Color("#E4B15B")); world.vfx.burst(global_position, Color("#9a7b52"), 18, 5.0)
		Audio.sfx("bom_no_to"); Audio.buzz(40); world.shake(0.25)
		for e in world.enemies_in(global_position, float(sk.radius)):
			e.health.hit(float(sk.damage), 1.0 + Progress.up("dmg"), 1.0, false, "", "skill")
			e.push(global_position, float(sk.knock)))
	return true

var _was: Vector3
func seen() -> Vector3: return get_global_transform_interpolated().origin if is_inside_tree() and _was.distance_squared_to(global_position) < 2.0 else global_position  # chỗ hero đang được vẽ, nằm giữa hai nhịp vật lý
func _physics_process(dt: float) -> void:
	if _was.distance_squared_to(global_position) > 2.0: reset_physics_interpolation()  # vừa bị dời chỗ thì không trượt qua
	_was = global_position
	skill_left = maxf(0.0, skill_left - dt)
	_cast = maxf(0.0, _cast - dt); _work_t = maxf(0.0, _work_t - dt)
	if _flash > 0.0:
		_flash = maxf(0.0, _flash - dt * 6.0)
		for m in _mats:
			m.set_shader_parameter("flash", _flash * 0.4)
	if health.dead:
		velocity = Vector3.ZERO
		return
	var v := move_input.limit_length(1.0)
	var spd := Progress.move_speed() * health.status.slow() * (0.7 if _cast > 0.0 else 1.0)  # kỹ năng tự tung nên không được khóa chân người chơi
	velocity = Vector3(v.x, 0, v.y) * spd
	move_and_slide(); global_position.y = 0.0
	var moving := velocity.length() > 0.2
	_run = move_toward(_run, clampf(velocity.length() / 3.0, 0.0, 1.0), dt * 7.0)
	_tree["parameters/move/blend_amount"] = _run if mount == null else 0.0
	if mount:
		var mc := "run" if moving else "idle"
		if _mount_ap.current_animation != mc: _mount_ap.play(mc, 0.15)
		var bob := absf(sin(Time.get_ticks_msec() * 0.0135)) if moving else 0.0; _mount_ap.speed_scale = clampf(velocity.length() / 5.2, 0.9, 1.7) if moving else 1.0; _model.position.y = _seat + bob * 0.09; _sit.lean = lerpf(_sit.lean, 0.16 + bob * 0.10 if moving else 0.0, 1.0 - exp(-9.0 * dt)); mount.position.y = -_model.position.y
	_tree["parameters/rs/scale"] = maxf(0.6, velocity.length() / 4.2)
	if combat.aim_time > 0.0 and combat.target != null:
		face(combat.target.global_position)
	elif _work_t > 0.0: face(_work_p)
	elif moving:
		_yaw_to = atan2(velocity.x, velocity.z)
	_model.rotation.y = lerp_angle(_model.rotation.y, _yaw_to, 1.0 - exp(-14.0 * dt))
	if lean > 0.0 or coil != 0.0 or _model.rotation.x != 0.0:  # cưỡi thú thì thân đã ngồi, không nghiêng
		var want := -(0.24 * lean if coil == 0.0 else 0.36 * coil) if mount == null else 0.0
		_model.rotation.x = want if absf(_model.rotation.x - want) < 0.005 else lerpf(_model.rotation.x, want, 1.0 - exp(-18.0 * dt))
	if moving and Progress.mode == "rua" and Progress.s.skin != "base":  # skin có vệt sáng theo chân
		_aura -= dt
		if _aura <= 0.0: _aura = 0.07; world.vfx.line(global_position + Vector3(randf_range(-0.3, 0.3), randf_range(0.1, 0.7), randf_range(-0.3, 0.3)), Vector3.UP * randf_range(0.8, 1.8), 0.20, 0.10, 0.5, Color(Data.skins.items[Progress.s.skin].color))
	if moving:
		_step += velocity.length() * dt
		if _step > 1.7:
			_step = 0.0; Audio.sfx("buoc_co", 0.6)

func _on_damaged(n: int, _c: bool, kind: String) -> void:
	_flash = 1.0; world.vfx.number(global_position + Vector3.UP * 2.0, n, Color("#ff7a66"), kind == "burn"); Audio.sfx("bi_trung", 0.8); Audio.buzz(25)
	if not health.dead and _cast <= 0.0:
		_tree["parameters/os_hit/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE

func _on_died() -> void:
	combat.cancel(); _tree["parameters/life/transition_request"] = "dead"; Audio.sfx("ha_guc"); died.emit()

func revive(p: Vector3) -> void:
	global_position = p; velocity = Vector3.ZERO; health.dead = false; health.hp = health.max_hp; health.changed.emit(); skill_left = 0.0; health.status.clear()
	_tree["parameters/life/transition_request"] = "live"
