class_name Pickup
extends Node3D
## Vật phẩm rơi: nằm trên đất, tự hút về hero trong tầm; cộng vào ví đúng một lần khi nhận.
var active: bool = false
var id: String = ""
var n: int = 0
var world: World
var _spr: Sprite3D
var _v: Vector3
var _age: float = 0.0
var _pull: bool = false
var _rest: bool = false
var _phase: float = 0.0
var _glint: float = 0.0
var _u: float = 0.0
var _dur: float = 0.4
var _from: Vector3
var _mid: Vector3
var _was: Vector3
var _tail: float = 0.0
const FLOOR := 0.42
const SOUND := {"wood": "nhat_go", "stone": "nhat_soi", "gold": "nhat_vo_so", "gem": "nhat_ngoc", "heart_stone": "nhat_ngoc", "core": "nhat_ngoc"}
const TINT := {"xp": Color("#7fd8ff"), "gold": Color("#ffd35a"), "wood": Color("#f0a860"), "stone": Color("#cfd2e6"), "gem": Color("#d79bff"), "heart": Color("#ff8a80"), "heart_stone": Color("#d79bff"), "core": Color("#ff9ad0")}
static var _pop_at: int = 0
const LIFE := 10.0   # giây nằm trên đất không ai nhặt thì tan mất, 3 giây cuối nhấp nháy báo trước
const KEEP := ["heart_stone", "core"]  # đồ cần để đi tiếp thì nằm chờ, không mất
var _reach: float = 0.0  # đồ trong rương: tầm hút riêng, rộng hơn

func _ready() -> void:
	_spr = Sprite3D.new(); _spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED; _spr.shaded = false; _spr.pixel_size = 0.0030; _spr.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD; add_child(_spr)

func drop(i: String, count: int, p: Vector3, reach: float = 0.0) -> void:
	id = i; _reach = reach; n = count; active = true; visible = true; _age = 0.0; _pull = false; _rest = false; _phase = randf() * TAU; _glint = randf_range(0.5, 1.8); _spr.visible = true; _spr.position = Vector3.ZERO; _spr.scale = Vector3.ONE * 0.35; global_position = p + Vector3.UP * 0.6
	var a := randf() * TAU; _v = Vector3(cos(a) * randf_range(1.0, 2.6), randf_range(4.6, 6.0), sin(a) * randf_range(1.0, 2.6))
	_spr.texture = Data.icon(Data.RES_ICON.get(i, Data.gear_item(i).get("icon", "") if not Data.has_weapon(i) else Data.weapon(i).icon))

func is_material() -> bool: return id in ["gold", "stone", "wood", "bone", "gem"]

func _process(dt: float) -> void:
	if not active:
		return
	_age += dt; var pl := world.player; var hero := pl != null and not pl.health.dead
	if _pull:
		if hero and world.can_gain(id): _fly(dt, pl)
		else: _pull = false; _v = Vector3.ZERO; _rest = false; _spr.scale = Vector3.ONE  # bao vừa đầy hoặc hero gục: rơi xuống nằm lại
		return
	if not _rest: _hop(dt)
	else:  # nằm trên đất: nhấp nhô lệch nhịp nhau, thỉnh thoảng loé sáng để dễ thấy giữa đám cỏ
		var w := sin(_age * 4.2 + _phase); _spr.position.y = 0.09 + w * 0.09; _spr.scale = Vector3.ONE * (1.0 + 0.05 * w); _glint -= dt
		if _glint <= 0.0: _glint = randf_range(1.5, 2.3); _shine(pl)
	if Progress.mode == "rua" and _age > LIFE - 3.0 and not id in KEEP:
		_spr.visible = fmod(_age, 0.36 if _age < LIFE - 1.2 else 0.18) < (0.24 if _age < LIFE - 1.2 else 0.11)
		if _age >= LIFE: active = false; visible = false; world.vfx.flash(global_position, 0.30, TINT.get(id, TINT.xp), 0.12); return
	if _age < 0.6 or not hero: return
	var d := pl.global_position - global_position
	if Vector2(d.x, d.z).length() < maxf(_reach, Progress.pickup_radius()) and world.can_gain(id): _launch(pl)

func _hop(dt: float) -> void:  # bật ra khỏi chỗ rơi, nảy một nhịp rồi nằm yên
	_v.y -= 19.0 * dt; global_position = world.inside(global_position + _v * dt); _spr.scale = Vector3.ONE * minf(1.0, 0.35 + _age * 3.6)
	if global_position.y > FLOOR or _v.y > 0.0: return
	global_position.y = FLOOR
	if _v.y < -3.0: _v = Vector3(_v.x * 0.45, _v.y * -0.42, _v.z * 0.45)
	else: _rest = true

func _launch(pl: Node3D) -> void:  # bay về theo đường cong: lượn ra ngoài một chút rồi lao vào
	_spr.visible = true; _pull = true; _u = 0.0; _from = global_position + _spr.position; _spr.position = Vector3.ZERO; global_position = _from; _was = _from; _tail = 0.0
	var d := pl.global_position - _from; d.y = 0.0; var l := d.length(); var f := d / maxf(l, 0.01)
	_dur = clampf(0.30 + l * 0.03, 0.34, 0.95); _mid = _from - f * 0.7 + Vector3(-f.z, 0, f.x) * (1.0 if randf() < 0.5 else -1.0) * clampf(l * 0.45, 0.8, 3.2) + Vector3.UP * 0.9

func _fly(dt: float, pl: Player) -> void:
	_u += dt / _dur; var u := minf(_u, 1.0); var e := u * u * (0.35 + 0.65 * u); var to := pl.seen() + Vector3.UP * 0.9
	global_position = _from.lerp(_mid, e).lerp(_mid.lerp(to, e), e); _spr.scale = Vector3.ONE * (1.0 - 0.35 * e); _tail += dt
	if _tail >= 0.028 or u >= 1.0:  # vệt sáng mảnh hai lớp; trận đông thì thôi để dành chỗ cho vệt đòn đánh
		if world.vfx.lines_free() > 140: var c: Color = TINT.get(id, TINT.xp); world.vfx.trail(_was, global_position, Color(c, 0.62), 0.11); world.vfx.trail(_was, global_position, Color(1, 1, 1, 0.55), 0.04)
		_was = global_position; _tail = 0.0
	if u >= 1.0: take()

func _shine(pl: Node3D) -> void:  # dấu chéo sáng nhỏ ở góc món đồ
	if pl == null or global_position.distance_squared_to(pl.global_position) > 200.0 or world.vfx.lines_free() < 200: return
	var p := global_position + Vector3(0.13, 0.27, 0.10); var c := Color(1.0, 0.98, 0.86, 0.9)
	world.vfx.line(p, Vector3.RIGHT * 0.001, 0.42, 0.065, 0.30, c); world.vfx.line(p, Vector3(0, 0.76, -0.65) * 0.001, 0.42, 0.065, 0.30, c)

func take() -> void:
	if not active:
		return
	active = false; visible = false; var now := Time.get_ticks_msec()
	if now - _pop_at > 90:  # chớp nhỏ và vòng sáng lúc chạm; nhặt cả đống thì gộp lại cho khỏi rối
		_pop_at = now; var c: Color = TINT.get(id, TINT.xp); world.vfx.flash(global_position, 0.42, c, 0.14); world.vfx.ring(global_position, 0.85, c, false, 0.28)
	match id:
		"xp": Progress.add_xp(n); Audio.pick("nhat_xp", 0.55)
		"heart": world.player.health.heal(int(Data.loot.heart_heal)); Audio.sfx("hoi_mau", 0.8, 0.0)
		_ when Data.has_weapon(id) or not Data.gear_item(id).is_empty(): Audio.sfx("nhat_do", 0.9, 0.0)  # chỉ là hình bay về hero, món đồ đã được cấp ngay lúc rơi
		_: world.gain(id, n); Audio.pick(String(SOUND.get(id, "nhat_vo_so")), 0.8)
