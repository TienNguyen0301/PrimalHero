class_name Turtle
extends Node3D
## Cụ Rùa: model lớn, chân bước theo tốc độ thật, rung đất mỗi bước. Mặt lưng ở TOP, đuôi là cầu thang lên.
const TOP := 6.78  # mặt lưng model ở 6,6; chừa 18 cm vì mai lắc nhẹ theo bước chân
const TAIL := 17.6  # tâm rùa tới chóp đuôi, đo ở cỡ 1
const LAP := 6.8    # một vòng bước chân đi được bấy nhiêu mét ở cỡ 1
var bd: Dictionary = {}           # cự thú khác Cụ Rùa: bố trí trong beasts.json, gán trước khi thêm vào cảnh
var speed: float = 0.0
var model: Node3D
var worn: Array[Node] = []       # trang bị đang gắn
var neck: NeckLook
const GAP := 0.10  # chừa cho lưng nhún theo bước chân
var _lap: float = LAP
var _walk: float = 2.4
var _pulse: float = 0.0
var _skin: String = "?"
var _tex: Array = []
var deck: Node3D
var world: World
var _ap: AnimationPlayer
var _foot: float = 0.0
var _side: float = 1.0
var _foot2: bool = false
var _busy: float = 0.0
var _mats: Array[ShaderMaterial] = []
var _faded: bool = false

func _ready() -> void:
	var m: Node3D = Data.model("creatures", bd.get("model", "turtle_elder")).instantiate(); add_child(m); model = m; m.rotation.y = PI  # model quay mặt +Z, rùa đi về phía -Z
	_mats = Toon.apply(m, true, 0.6)
	for q in _mats: q.set_shader_parameter("out_k", Vector3(0.78, 0.76, 0.80) if bd.is_empty() else Vector3(0.62, 0.72, 0.84))  # đầu và mai lớn, hứng nắng nhiều nên hạ bớt cho khỏi cháy
	_tex = [_mats[0].get_shader_parameter("tex"), _mats[0].get_shader_parameter("glow")]; neck = NeckLook.new(); (m.find_children("*", "Skeleton3D", true, false)[0] as Node).add_child(neck); _ap = Toon.anim(m); Toon.loops(_ap, ["idle", "walk"]); _ap.play("idle")
	if bd.is_empty(): _limbs(m.find_children("*", "Skeleton3D", true, false)[0])
	deck = Node3D.new(); deck.position = Vector3(0, TOP, 0) if bd.is_empty() else Vector3(-float(bd.c[0]), float(bd.top) + GAP, -float(bd.c[1])); add_child(deck); _lap = float(bd.get("lap", LAP)); _walk = _ap.get_animation("walk").length

## Đầu và 4 chân dựng từ bản vẽ V0.4, bọc theo xương sẵn có: mỗi đỉnh chia trọng số giữa hai khớp gần nhất theo độ cao (chân) hoặc theo chiều dài (cổ, đầu).
static var _cut: Dictionary = {}
func _limbs(sk: Skeleton3D) -> void:
	_limb(sk, "part_turtle_head", Transform3D(Basis.from_scale(Vector3.ONE * 7.3), Vector3(0, 1.35, 15.0)), [["Neck", 10.8], ["Head", 12.4]], Vector3.BACK)
	for k: String in ["FL", "FR", "BL", "BR"]:
		var l := k[1] == "L"; var f := k[0] == "F"
		_limb(sk, "part_turtle_leg", Transform3D(Basis.from_scale(Vector3(5.4 if l else -5.4, 5.2, 5.4)), Vector3(7.9 if l else -7.9, 0.0, 7.5 if f else -7.2)), [[k + "_Foot", 0.7], [k + "_Low", 2.0], [k + "_Up", 4.4]], Vector3.UP)

func _limb(sk: Skeleton3D, id: String, xf: Transform3D, ramp: Array, ax: Vector3) -> void:
	var key: String = ramp[0][0]; var src: MeshInstance3D = null
	if not _cut.has(key):
		var g := Data.model("creatures", id).instantiate(); src = g.find_children("*", "MeshInstance3D", true, false)[0]; var a := src.mesh.surface_get_arrays(0); var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var B := PackedInt32Array(); var W := PackedFloat32Array(); B.resize(V.size() * 4); W.resize(V.size() * 4); var nb := xf.basis.inverse().transposed()
		for i in V.size():
			V[i] = xf * V[i]
			if ax == Vector3.UP: V[i].x -= signf(xf.origin.x) * 2.2 * smoothstep(1.6, 5.2, V[i].y); V[i].y -= 0.55 * smoothstep(3.6, 5.2, V[i].y) * clampf(absf(V[i].x) - 5.0, 0.0, 2.6)  # đùi ngả vào dưới mai
			N[i] = (nb * N[i]).normalized(); var h := V[i].dot(ax); var j := 0
			while j < ramp.size() - 2 and h > float(ramp[j + 1][1]): j += 1
			var t := smoothstep(float(ramp[j][1]), float(ramp[j + 1][1]), h); B[i * 4] = sk.find_bone(ramp[j][0]); B[i * 4 + 1] = sk.find_bone(ramp[j + 1][0]); W[i * 4] = 1.0 - t; W[i * 4 + 1] = t
		if xf.basis.determinant() < 0.0:  # chân bên phải là ảnh gương, phải đảo chiều tam giác
			var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			for i in range(0, I.size(), 3): var q := I[i]; I[i] = I[i + 1]; I[i + 1] = q
			a[Mesh.ARRAY_INDEX] = I
		var U2 := PackedVector2Array(); U2.resize(V.size())
		for i in V.size(): U2[i] = Vector2(V[i].x, V[i].y)  # chỗ lúc đứng yên: lớp sương vẽ mí mắt theo đây
		a[Mesh.ARRAY_TEX_UV2] = U2; a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_NORMAL] = N; a[Mesh.ARRAY_TANGENT] = null; a[Mesh.ARRAY_BONES] = B; a[Mesh.ARRAY_WEIGHTS] = W; var am := ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); am.surface_set_material(0, src.mesh.surface_get_material(0)); _cut[key] = am; g.free()
	var mi := MeshInstance3D.new(); mi.mesh = _cut[key]; mi.name = key + "_part"; sk.add_child(mi); mi.skin = sk.create_skin_from_rest_transforms(); mi.skeleton = NodePath("..")
	for q in Toon.apply(mi, true, 0.0): q.set_shader_parameter("out_k", Vector3(0.98, 0.96, 0.94)); _parts.append(q)
var _parts: Array[ShaderMaterial] = []

func tail() -> Vector3: return global_position + Vector3(0, 0, float(bd.get("tail", TAIL)) * scale.x)
func mid() -> Vector3: return global_position if bd.is_empty() else global_position + Vector3(0, 0, (float(bd.tail) - 1.5 - float(bd.front) * 0.92) * 0.5 * scale.x)  # tâm phần thân chắn đường
func half() -> Vector2: return (Vector2(8.6, 11.8) if bd.is_empty() else Vector2(float(bd.half[0]) * 0.96, (float(bd.tail) - 1.5 + float(bd.front) * 0.92) * 0.5)) * scale.x  # nửa thân, để không ai chui qua người rùa

func look(id: String) -> void:  # kiểu mai mua ở cửa hàng: "" là mai gốc
	if id == _skin or not bd.is_empty(): return
	_skin = id
	for m in _mats:
		m.set_shader_parameter("tex", _tex[0] if id == "" else load("res://assets/models/creatures/skins/turtle_%s.jpg" % id)); m.set_shader_parameter("glow", _tex[1] if id == "" else load("res://assets/models/creatures/skins/turtle_%s_glow.jpg" % id))

# ---- B4X: Cụ lạnh (BeastMood điều khiển; không ai gọi thì y như cũ) ----
var frost: ShaderMaterial        # lớp sương phủ thêm trên model
var pose: HeadPose               # gục đầu, ngoái lại
func set_frost(m: ShaderMaterial) -> void:
	frost = m; m.set_shader_parameter("hide", 1.0 if _faded else 0.0)
	for q: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false): q.material_overlay = m
func head_pose() -> HeadPose:
	if pose == null: pose = HeadPose.new(); (model.find_children("*", "Skeleton3D", true, false)[0] as Node).add_child(pose)
	return pose
func mouth() -> Vector3:  # chỗ thở khói, theo đúng đầu đang gục hay ngoái
	var sk: Skeleton3D = neck.get_skeleton(); var h := sk.get_bone_global_pose(sk.find_bone("Head"))
	return sk.global_transform * (h.origin + (h.basis * sk.get_bone_global_rest(sk.find_bone("Head")).basis.inverse()) * Vector3(0, -0.5, 2.7))
class HeadPose extends SkeletonModifier3D:
	var pitch: float = 0.0   # dương là gục xuống
	var yaw: float = 0.0
	func _process_modification() -> void:
		var sk := get_skeleton()
		if sk == null: return
		for b: String in ["Neck", "Head"]:
			var i := sk.find_bone(b)
			if i >= 0:
				var g := sk.get_bone_global_pose(i); g.basis = Basis(Vector3.UP, yaw * 0.5) * Basis(Vector3.RIGHT, pitch * 0.5) * g.basis; sk.set_bone_global_pose(i, g)

func gaze(p: Vector3, t: float = 0.0) -> void:  # quay đầu nhìn về một chỗ; t giây thì giữ nguyên không đổi mục tiêu
	if _gz > 0.0 and t <= 0.0: return
	_gz = t; var d := p - global_position; neck.want = clampf(-atan2(d.x, -d.z), -0.75, 0.75) * float(bd.get("gaze", 1.0))  # gạc Hươu Thần rộng, quay nhiều thì lá che máy quay
var _gz: float = 0.0

func act(n: String) -> void:  # "call" gọi lúc chuông, "eat" ăn Đá Tim
	_ap.play(n, 0.4); _busy = _ap.get_animation(n).length

func _process(dt: float) -> void:
	_gz = maxf(0.0, _gz - dt); _pulse += dt
	for m in _mats: m.set_shader_parameter("glow_k", 0.85 + 0.45 * sin(_pulse * 1.7))  # hoa văn trên mai thở sáng
	if _busy > 0.0:
		_busy -= dt
	elif speed > 0.02:
		if _ap.current_animation != "walk":
			_ap.play("walk", 0.6)
		_ap.speed_scale = clampf(speed / scale.x / _lap * _walk, 0.22, 2.4)
	elif _ap.current_animation != "idle":
		_ap.speed_scale = 1.0; _ap.play("idle", 0.6)
	if _busy > 0.0:
		_ap.speed_scale = 1.0
	_foot += speed * dt / (_lap * scale.x) * 4.0
	if _foot > 1.0:
		_foot = 0.0
		if world and world.player:
			var d := world.player.global_position.distance_to(global_position)
			_side = -_side
			if world.vfx and visible and d < 26.0: world.vfx.burst(global_position + (Vector3(8.1 * _side, 0.2, -7.4 if _foot2 else 7.4) if bd.is_empty() else Vector3(absf(float(bd.feet[0][0])) * _side, 0.2, -float(bd.feet[0 if _foot2 else 2][1]))) * scale.x, Color("#d8c8a0"), 9, 3.2)  # bụi dưới bàn chân
			_foot2 = not _foot2
			if d < 22.0 and speed > 1.0:
				world.shake(0.16 * (1.0 - d / 30.0)); Audio.sfx("rua_buoc", 0.7)

func fade(on: bool) -> void:  # đang che hero thì vẽ lấm chấm
	if on == _faded:
		return
	_faded = on; deck.visible = not on
	if frost: frost.set_shader_parameter("hide", 1.0 if on else 0.0)
	for m: ShaderMaterial in _mats + _parts:
		m.shader = preload("res://assets/shaders/toon_fade.gdshader") if on else preload("res://assets/shaders/toon.gdshader")
