class_name Held
extends SkeletonModifier3D
## Cầm vũ khí và ra đòn. Chạy sau hoạt ảnh thường: bẻ thân, đặt hai tay (IK) và xoay vũ khí theo từng loại:
## cung kéo dây, nỏ tì vai rồi lên dây, ná kéo về má, ống thổi đưa lên miệng, lao / rìu / boomerang / bi dầu mỗi món ném một kiểu.
## Hướng trong model: +Z trước mặt, +Y lên, +X là bên tay TRÁI của hero.
const KIND := {"wp_sling": "sling", "wp_bow_ice": "bow", "wp_bow_thunder": "bow", "wp_crossbow": "xbow", "wp_crossbow_fire": "xbow", "wp_blowgun": "blow", "wp_spear_fire": "spear", "wp_axe_ice": "axe", "wp_boomerang": "rang", "wp_bolas": "bolas", "wp_mix_steam": "spear", "wp_mix_bolas": "bolas", "wp_mix_rang": "rang", "wp_mix_bow": "bow", "wp_mix_xbow": "xbow", "wp_mix_axe": "axe"}
const LEFT := ["sling", "bow"]  # cầm tay trái, tay phải kéo dây
const ENDS := {"wp_sling": [Vector3(-0.108, 0.513, 0), Vector3(0.206, 0.578, 0)], "wp_bow_ice": [Vector3(-0.387, 0.524, 0), Vector3(-0.323, -0.33, 0)], "wp_bow_thunder": [Vector3(-0.258, 0.273, 0), Vector3(-0.352, -0.517, 0)], "wp_mix_bow": [Vector3(-0.209, 0.503, 0), Vector3(-0.214, -0.519, 0)],
	"wp_bow_1": [Vector3(-0.309, 0.617, 0), Vector3(-0.309, -0.539, 0)], "wp_bow_2": [Vector3(-0.329, 0.645, 0), Vector3(-0.329, -0.532, 0)], "wp_bow_3": [Vector3(-0.356, 0.654, 0), Vector3(-0.356, -0.546, 0)], "wp_bow_4": [Vector3(-0.393, 0.694, 0), Vector3(-0.393, -0.547, 0)], "wp_bow_5": [Vector3(-0.38, 0.661, 0), Vector3(-0.38, -0.556, 0)], "wp_bow_6": [Vector3(-0.432, 0.704, 0), Vector3(-0.432, -0.554, 0)], "wp_bow_7": [Vector3(-0.45, 0.688, 0), Vector3(-0.45, -0.576, 0)], "wp_bow_8": [Vector3(-0.406, 0.641, 0), Vector3(-0.406, -0.562, 0)], "wp_sling_1": [Vector3(-0.134, 0.534, 0), Vector3(0.126, 0.532, 0)], "wp_sling_2": [Vector3(-0.146, 0.448, 0), Vector3(0.212, 0.474, 0)], "wp_sling_3": [Vector3(-0.148, 0.424, 0), Vector3(0.176, 0.435, 0)], "wp_sling_4": [Vector3(-0.13, 0.558, 0), Vector3(0.198, 0.577, 0)], "wp_sling_5": [Vector3(-0.153, 0.63, 0), Vector3(0.161, 0.632, 0)], "wp_sling_6": [Vector3(-0.158, 0.607, 0), Vector3(0.181, 0.614, 0)], "wp_sling_7": [Vector3(-0.201, 0.629, 0), Vector3(0.234, 0.64, 0)], "wp_sling_8": [Vector3(-0.162, 0.648, 0), Vector3(0.222, 0.665, 0)]}
const SIZE := {"bow": 0.88, "xbow": 0.92, "blow": 0.95, "spear": 0.86, "rang": 0.85, "axe": 0.85, "bolas": 0.9, "sling": 0.95}
const TOOL := {"wood": "wp_tool_axe", "stone": "wp_tool_pick", "build": "wp_tool_hammer"}  # đồ nghề khai thác và búa dựng nhà, cất đi khi không dùng
const FOLLOW := 0.24  # giây theo đà sau khi buông
const READY := 0.28   # bắt đầu giương trước khi hồi xong chừng này giây
const FWD := Vector3.BACK
const UP := Vector3.UP
const SIDE := Vector3.LEFT  # bên tay phải của hero
var player: Player
var mats: Array[ShaderMaterial] = []
var demo: float = -1.0       # màn Nhân vật: tự diễn động tác
var charge: float = 0.0      # B4x juice: đà của cú ném nặng sắp tới, 0..1: đưa lao ra sau cao hơn
var _at := {}                # "L"/"R" -> BoneAttachment3D
var _own := {}               # mã vũ khí -> {o, key, kind, str}
var _main: String = ""
var _id: String = ""
var _w: float = 0.0
var _draw: float = 0.0       # 0 chuẩn bị, 1 giương hết
var _after: float = 0.0      # giây theo đà còn lại
var _load: float = 0.0       # nỏ: nhịp lên dây 0..1
var _b := {}
var _tip: Vector3
static var _band: Mesh

var _job: String = ""         # đang chặt cây "wood", đập đá "stone" hay gõ búa xây "build"
var _jt: float = 9.0         # giây từ lúc bắt đầu vung
func tools() -> void:
	for k: String in TOOL:
		if _own.has("job:" + k): continue
		var o: Node3D = Data.model("weapons", TOOL[k]).instantiate(); (_at["R"] as Node3D).add_child(o); o.transform = _rest("chop"); Toon.calm(Toon.apply(o, false)); o.visible = false; _own["job:" + k] = {"o": o, "key": k, "kind": "chop", "m": [], "str": {}}
func work(k: String) -> void:
	if _own.has("job:" + k): _job = k; _jt = 0.0
func _busy() -> bool: return _job != "" and _jt < 0.46
static func _swing(t: float) -> float:  # 0 giơ lên, 1 trúng: khựng ở trên, bổ nhanh, dính một chút, rồi rút về
	if t < 0.07: return 0.0
	if t < 0.16: var a := (t - 0.07) / 0.09; return a * a
	return 1.0 if t < 0.23 else 1.0 - smoothstep(0.23, 0.40, t)

static func rig(model: Node3D) -> Held:
	var sk: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]; var h := Held.new(); sk.add_child(h); h.active = false
	for q: Array in [["L", "hand_l"], ["R", "hand_r"]]:
		var a := BoneAttachment3D.new(); sk.add_child(a); a.bone_name = q[1]; h._at[q[0]] = a
	for n: String in ["Spine1", "Neck", "LeftArm", "LeftForeArm", "LeftHand", "hand_l", "RightArm", "RightForeArm", "RightHand", "hand_r"]: h._b[n] = sk.find_bone(n)
	return h

func carry(ids: Array) -> void:  # món đầu là vũ khí chính, luôn hiện; món phụ chỉ hiện lúc dùng
	for id: String in _own.keys():
		if id.begins_with("job:"): continue
		if not ids.has(id) or _own[id].key != Progress.weapon_model(id): _own[id].o.queue_free(); _own.erase(id)
	mats.clear()
	for id: String in ids:
		if id == "": continue
		if not _own.has(id):
			var key := Progress.weapon_model(id); var kind: String = id if Data.is_fam(id) else KIND.get(key, "axe"); var o: Node3D = Data.model("weapons", key).instantiate(); (_at["L" if LEFT.has(kind) else "R"] as Node3D).add_child(o)
			o.transform = _rest(kind); _own[id] = {"o": o, "key": key, "kind": kind, "m": Toon.calm(Toon.apply(o, true)), "str": _string(o, id, key, kind == "sling")}
		if Data.is_fam(id):  # từ cấp 5 hoa văn sáng lên
			for m: ShaderMaterial in _own[id].m: m.set_shader_parameter("glow_k", 1.9 if Progress.sub_lv(id) >= int(Progress.rule().glow) else 0.7)
		mats.append_array(_own[id].m)
	_main = ids[0] if ids.size() > 0 else ""; _id = _main; _show()

func _show() -> void:
	for id: String in _own: (_own[id].o as Node3D).visible = id == _id and not (_after > 0.0 and _thrown(_own[id].kind)) and not (_own[id].kind == "rang" and _out(id))
func _out(id: String) -> bool: return player != null and is_instance_valid(player) and player.world != null and player.world._proj.any(func(o: Projectile) -> bool: return o.active and o.weapon == id)  # boomerang còn đang bay thì tay để trống
static func _thrown(k: String) -> bool: return k in ["spear", "axe", "rang", "bolas"]

## Dáng cầm lúc đứng, chạy: tính theo xương bàn tay (đo ở hoạt ảnh Idle, năm nhân vật giống nhau).
static func _rest(kind: String) -> Transform3D:
	var l := LEFT.has(kind); var up := Vector3(0.21 if l else -0.22, 0.57, 0.80); var fw := Vector3(0.0, 0.82, -0.57); var out := Vector3(-0.98, 0.12, 0.17) if l else Vector3(0.98, 0.10, 0.20); var y := up; var z := out
	match kind:
		"sling": y = up * 0.9 + fw * 0.35 + out * 0.25; z = fw * 0.9 - up * 0.35
		"bow": y = up * 0.95 + out * 0.32; z = fw
		"xbow": y = fw * 0.80 + out * 0.22 + up * 0.35; z = up + out * 0.5
	return Transform3D(_frame(y, z).scaled(Vector3.ONE * float(SIZE.get(kind, 0.8))), Vector3(0, 0.02, 0))
static func _frame(y: Vector3, z: Vector3) -> Basis:
	y = y.normalized(); var x := y.cross(z).normalized(); return Basis(x, y, x.cross(y))

func _string(o: Node3D, id: String, key: String, na: bool) -> Dictionary:  # hai đoạn dây và mũi tên (hoặc viên sỏi) gài sẵn
	if not ENDS.has(key): return {}
	if _band == null: _band = Carry._prism(5, 0.5, 0.5, 1.0, Color("#d9b071"), Color("#d9b071"), false)
	var d := {"a": ENDS[key][0], "b": ENDS[key][1], "w": 0.050 if na else 0.030, "l": []}
	for i in 2: var m := MeshInstance3D.new(); m.mesh = _band; m.material_override = Carry.mat(); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.add_child(m); d.l.append(m)
	var s: Node3D = Data.model("weapons", Progress.weapon_shot(id)).instantiate(); o.add_child(s); Toon.calm(Toon.apply(s, false)); s.scale = Vector3.ONE * (0.42 if na else 0.90); d.s = s; _pull(d, _nock(d), not na, na); return d
static func _nock(d: Dictionary) -> Vector3: return (d.a + d.b) * 0.5 + (Vector3(0, -0.10, 0) if d.w > 0.04 else Vector3.ZERO)

func _pull(d: Dictionary, n: Vector3, arrow: bool, shown: bool) -> void:
	for i in 2:
		var e: Vector3 = d.a if i == 0 else d.b; var v := n - e; var l := maxf(v.length(), 0.01); var y := v / l; var x := y.cross(Vector3.BACK if absf(y.z) < 0.9 else Vector3.RIGHT).normalized()
		(d.l[i] as Node3D).transform = Transform3D(Basis(x * d.w, y * l, x.cross(y) * d.w), (e + n) * 0.5)
	var s: Node3D = d.s; s.visible = shown
	if shown: s.transform = Transform3D(Basis(Vector3.BACK, -PI * 0.5).scaled(Vector3.ONE * 0.90), n + Vector3(0.47, 0, 0)) if arrow else Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.42), n + Vector3(0, -0.07, 0))

func _ready_for(id: String) -> float: return 0.55 if Juice.on() and _own[id].kind == "spear" else READY  # Lao đứng ném: lấy đà 0,55 giây, thấy rõ cú sắp tới

func muzzle() -> Vector3:  # chỗ đạn rời tay
	return _tip if _w > 0.5 else (_at["L" if _own.has(_id) and LEFT.has(_own[_id].kind) else "R"] as Node3D).global_position

func _process(dt: float) -> void:
	if _main == "" or not _own.has(_main): return
	var want := 0.0; var fast := 9.0
	if demo >= 0.0: demo = fmod(demo + dt, 3.4); want = 1.0 if demo > 1.0 and demo < 2.7 else 0.0; _id = _main; _demo(dt)
	elif player and is_instance_valid(player.combat):
		var c := player.combat
		if _after > 0.0: _after -= dt; want = 1.0; _draw = 0.0 if _after <= 0.0 else _draw
		elif c._wind >= 0.0: _job = ""; _id = c._wind_id; want = 1.0; fast = 16.0; _draw = lerpf(_draw, 1.0, 1.0 - exp(-24.0 * dt))
		elif _busy(): _jt += dt; _id = "job:" + _job; want = 1.0; fast = 20.0
		elif c.target != null or Juice.on() and c.aiming():
			var nx := _main; var left := float(c.cd.get(_main, 9.0))
			for id: String in _own:
				if id.begins_with("job:"): continue
				var q := float(c.cd.get(id, 9.0))
				if q < _ready_for(id) and float(Data.weapon(id).cooldown) > float(Data.weapon(nx).cooldown): nx = id; left = q
			if nx != _id: _draw = 0.0
			var rd := _ready_for(nx); _id = nx; want = 1.0
			if Juice.on() and _own[nx].kind == "spear":  # Lao: chỉ giơ trong quãng ngắn trước khi ném; giữa hai phát tay buông xuôi
				if c.moving(): rd = READY  # đang chạy: tay hạ êm trong 0,15 giây, sắp ném mới nhấc
				if left < rd: _draw = maxf(_draw, smoothstep(0.0, 1.0, 1.0 - left / rd))
				else: _draw = move_toward(_draw, 0.0, dt / 0.15); want = 1.0 if _draw > 0.01 else 0.0; fast = 6.7
			else: _draw = maxf(_draw, smoothstep(0.0, 1.0, 1.0 - left / rd) * 0.8) if left < rd else move_toward(_draw, 0.0, dt * 5.0)
			_load = clampf(1.0 - left / maxf(0.3, Progress.weapon_cd(_id)), 0.0, 1.0)
		elif _id.begins_with("job:"): _jt += dt  # xong việc: hạ rìu xuống rồi mới cầm lại vũ khí
		else:
			_id = _main; _draw = move_toward(_draw, 0.0, dt * 5.0)
			if Juice.on() and _own[_main].kind == "spear": fast = 6.7
		if player._cast > 0.0 or player.health.dead: want = 0.0; fast = 14.0
		var lao: bool = Juice.on() and _own.has(_id) and _own[_id].kind == "spear" and want > 0.0  # Lao: cả người ngả ra sau rồi chồm theo
		player.coil = (-_after / FOLLOW if _after > 0.0 else _draw * _w) if lao else 0.0
		var nang: bool = lao and Stance.kind() == "still" and Stance.k() >= 1.0  # cú sắp ném là cú nặng: đưa lao ra sau sâu hơn
		charge = move_toward(charge, _draw if nang else 0.0, dt / 0.15)
	var was := active; _w = move_toward(_w, want, dt * fast)
	if _w <= 0.001:
		if was: active = false; _slack(); _id = _main if _id.begins_with("job:") else _id; _show()  # vừa hạ tay: trả dây về chỗ cũ, từ đây không tính gì nữa
		return
	active = true; influence = _w * _w * (3.0 - 2.0 * _w); _show()

func _slack() -> void:
	var s: Dictionary = _own[_id].str
	if not s.is_empty(): _pull(s, _nock(s), s.w < 0.04, s.w > 0.04)

func _demo(dt: float) -> void:
	if demo < 1.1: _draw = 0.0; _after = 0.0
	elif demo < 2.0: _draw = smoothstep(1.1, 1.8, demo)
	elif _draw > 0.0 and _after <= 0.0: _after = FOLLOW
	if _after > 0.0:
		_after -= dt
		if _after <= 0.0: _draw = 0.0

func fire() -> void: _draw = 1.0; _after = FOLLOW  # vừa buông

func _twist(sk: Skeleton3D, b: int, r: Basis) -> void:
	var g := sk.get_bone_global_pose(b); g.basis = r * g.basis; sk.set_bone_global_pose(b, g)
func _aim(sk: Skeleton3D, b: int, from: Vector3, to: Vector3) -> void:  # quay xương b để hướng from thành to
	var ax := from.cross(to); var n := ax.length()
	if n > 0.00001: _twist(sk, b, Basis(ax / n, from.angle_to(to)))
func _reach(sk: Skeleton3D, s: String, t: Vector3, pole: Vector3) -> void:  # IK hai khúc: bắp tay, cẳng tay; cổ tay thẳng theo cẳng tay
	var u: int = _b[s + "Arm"]; var f: int = _b[s + "ForeArm"]; var h: int = _b[s + "Hand"]; var e: int = _b["hand_l" if s == "Left" else "hand_r"]
	var a := sk.get_bone_global_pose(u).origin; var b := sk.get_bone_global_pose(f).origin; var c := sk.get_bone_global_pose(h).origin; var g := sk.get_bone_global_pose(e).origin
	var l1 := a.distance_to(b); var l2 := b.distance_to(c) + c.distance_to(g) * 0.92; var v := t - a; var d := clampf(v.length(), absf(l1 - l2) + 0.02, (l1 + l2) * 0.998); var n := v.normalized()
	var k := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0); var p := (pole - n * pole.dot(n)).normalized(); var el := a + n * k * l1 + p * sqrt(1.0 - k * k) * l1
	_aim(sk, u, b - a, el - a); b = sk.get_bone_global_pose(f).origin; _aim(sk, f, sk.get_bone_global_pose(h).origin - b, a + n * d - b)
	c = sk.get_bone_global_pose(h).origin; _aim(sk, h, sk.get_bone_global_pose(e).origin - c, a + n * d - c)
var _put: Transform3D
func _place(w: Transform3D) -> void: _put = w  # ghi lại, xong hai tay mới đặt vũ khí để tay không kéo nó lệch đi

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or not _own.has(_id): return
	var q: Dictionary = _own[_id]; var kind: String = q.kind; var la := sk.get_bone_global_pose(_b.LeftArm).origin; var ra := sk.get_bone_global_pose(_b.RightArm).origin; var sh := (la + ra) * 0.5
	var k := (ra.distance_to(sk.get_bone_global_pose(_b.RightForeArm).origin) + sk.get_bone_global_pose(_b.RightForeArm).origin.distance_to(sk.get_bone_global_pose(_b.RightHand).origin)) / 0.49
	var d := _draw; var f := 1.0 - clampf(_after / FOLLOW, 0.0, 1.0) if _after > 0.0 else 0.0; var shot := _after > 0.0; var fo := 1.0 - (1.0 - f) * (1.0 - f); var kick := (1.0 - f) if shot else 0.0
	var yaw := 0.0; var pitch := 0.0  # vặn thân (dương: vai phải ra trước), gập thân (dương: chúi tới)
	match kind:
		"bow": yaw = -0.95; pitch = -0.04
		"sling": yaw = -0.62; pitch = -0.05 * d
		"xbow": yaw = -0.30; pitch = 0.06 - 0.16 * kick
		"blow": pitch = 0.22 * (1.0 - fo) if shot else -0.16 * d
		"spear": yaw = lerpf(0.95, 0.2, fo) if shot else -1.05 * d - 0.25 * charge; pitch = 0.42 * (1.0 - fo * 0.7) if shot else -0.26 * d - 0.16 * charge
		"axe": yaw = lerpf(0.4, 0.1, fo) if shot else -0.35 * d; pitch = 0.36 * (1.0 - fo * 0.7) if shot else -0.22 * d
		"rang": yaw = lerpf(1.0, 0.4, fo) if shot else -1.1 * d; pitch = 0.10
		"chop":
			var u := _swing(_jt); yaw = lerpf(-0.80, 0.50, u) if _id == "job:wood" else (lerpf(-0.45, 0.30, u) if _id == "job:build" else 0.08); pitch = lerpf(-0.08, 0.30, u) if _id == "job:wood" else lerpf(-0.24, 0.34 if _id == "job:build" else 0.50, u)
		"bolas": yaw = 0.5 * (1.0 - fo) if shot else -0.25 * d; pitch = 0.18 * (1.0 - fo) if shot else 0.0
	_twist(sk, _b.Spine1, Basis(UP, yaw) * Basis(Vector3.RIGHT, pitch)); _twist(sk, _b.Neck, Basis(UP, -yaw * 0.85) * Basis(Vector3.RIGHT, -pitch * 0.6))
	la = sk.get_bone_global_pose(_b.LeftArm).origin; ra = sk.get_bone_global_pose(_b.RightArm).origin; var s := float(SIZE.get(kind, 0.8)); var o := Vector3.ZERO; var bs := Basis.IDENTITY
	match kind:
		"bow":  # cung nghiêng ra ngoài cho nhìn từ trên thấy rõ, dây kéo về cằm
			var y := UP * 0.88 + SIDE * 0.47; bs = _frame(y, FWD.cross(y)); o = sh + FWD * (0.66 + 0.03 * kick) * k - SIDE * 0.10 * k + UP * 0.02; var w := Transform3D(bs.scaled(Vector3.ONE * s), o)
			var rest := _nock(q.str); var full := Vector3(rest.x - 0.36 * k / s, 0.0, 0.0); var n := rest.lerp(Vector3(full.x, rest.y * (1.0 - d), 0), d) if not shot else rest
			_place(w); _reach(sk, "Left", o, Vector3(0.5, -0.8, 0)); var hand := w * n if not shot else (w * full).lerp(w * rest, smoothstep(0.35, 1.0, f)) + (SIDE * 0.10 - FWD * 0.08) * sin(f * PI) * k
			_reach(sk, "Right", hand, Vector3(-0.8, 0.25, -0.6)); _pull(q.str, n, true, not shot and d > 0.03); _mark(sk, w * Vector3(0.1, 0, 0))
		"sling":
			bs = _frame(UP * 0.92 + SIDE * 0.10 - FWD * 0.10, -FWD); o = sh + FWD * 0.60 * k - SIDE * 0.05 * k - UP * 0.24; var w := Transform3D(bs.scaled(Vector3.ONE * s), o); var rest := _nock(q.str); var cheek := w.affine_inverse() * (sh + UP * 0.15 * k + FWD * 0.10 * k + SIDE * 0.12 * k)
			var n := rest.lerp(cheek, d) if not shot else rest + Vector3(0, 0, -0.10) * sin(f * 9.0) * (1.0 - f)
			_place(w); _reach(sk, "Left", o, Vector3(0.5, -0.8, 0)); _reach(sk, "Right", w * n if not shot else (w * cheek).lerp(w * rest, smoothstep(0.35, 1.0, f)), Vector3(-0.9, 0.1, -0.4)); _pull(q.str, n, false, not shot); _mark(sk, w * rest)
		"xbow":  # tì vai, ngắm; bắn xong giật lùi, tay trái kéo dây về rồi đẩy lại
			var y := FWD * 1.0 + UP * (0.02 + 0.42 * kick * kick); bs = _frame(y, UP); o = sh + FWD * (0.34 - 0.13 * kick) * k + SIDE * 0.10 * k + UP * (0.03 + 0.03 * kick); _place(Transform3D(bs.scaled(Vector3.ONE * s), o))
			var pump := sin(clampf((_load - 0.25) / 0.45, 0.0, 1.0) * PI) if not shot else 0.0; _reach(sk, "Right", o - bs.y * 0.10 * k, Vector3(-0.6, -0.8, 0)); _reach(sk, "Left", o + bs.y * lerpf(0.26, -0.02, pump) * k + UP * 0.10 * pump * k, Vector3(0.7, -0.7, 0)); _mark(sk, o + bs.y * 0.6 * s)
		"blow":
			var y := FWD + UP * (0.10 * d - 0.05); bs = _frame(y, SIDE); var mouth := sk.get_bone_global_pose(_b.Neck).origin + UP * 0.12 * k + FWD * (0.20 + 0.05 * kick) * k; o = mouth + y.normalized() * 0.44 * s
			_place(Transform3D(bs.scaled(Vector3.ONE * s), o)); _reach(sk, "Right", mouth + y * 0.13 * k - UP * 0.03, Vector3(-0.8, -0.6, 0)); _reach(sk, "Left", mouth + y * 0.38 * k - UP * 0.03, Vector3(0.8, -0.6, 0)); _mark(sk, mouth + y.normalized() * 1.1 * s)
		"spear":
			var h := ra + UP * 0.30 * k + SIDE * 0.16 * k - FWD * 0.46 * k * d if not shot else ra + (UP * lerpf(0.22, -0.30, fo) + FWD * lerpf(0.52, 0.30, fo) - SIDE * 0.10 * fo) * k; var y := FWD + UP * (0.16 * d + (0.30 * charge if not shot else 0.0))
			if not shot: h += (UP * 0.18 - FWD * 0.16) * k * charge
			o = h; bs = _frame(y, SIDE)
			_place(Transform3D(bs.scaled(Vector3.ONE * s), o)); _reach(sk, "Right", h, Vector3(-0.7, -0.2, -0.7)); _reach(sk, "Left", la + (FWD * lerpf(0.35, 0.60, d) + UP * 0.10) * k if not shot else la + (Vector3(0.18, -0.35, -0.15) * k), Vector3(0.6, -0.7, 0)); _mark(sk, ra + FWD * 0.5 * k + UP * 0.2 * k)
		"axe":
			var h := ra + (SIDE * 0.14 + UP * lerpf(0.12, 0.40, d) - FWD * 0.20 * d + FWD * 0.15 * (1.0 - d)) * k if not shot else ra + (FWD * lerpf(0.55, 0.32, fo) + UP * lerpf(0.10, -0.42, fo) - SIDE * 0.14 * fo) * k; var y := UP * lerpf(1.0, 0.55, d) - FWD * 0.85 * d; o = h; bs = _frame(y, FWD.cross(y))
			_place(Transform3D(bs.scaled(Vector3.ONE * s), o)); _reach(sk, "Right", h, Vector3(-0.8, 0.1, -0.3)); _reach(sk, "Left", la + (FWD * 0.42 + UP * 0.05 * d) * k if not shot else la + Vector3(0.22, -0.32, -0.12) * k, Vector3(0.6, -0.7, 0)); _mark(sk, ra + FWD * 0.5 * k + UP * 0.2 * k)
		"chop":  # hai tay nắm cán: rìu bổ chéo từ vai phải vào thân cây, cuốc giơ quá đầu rồi giáng xuống
			var u := _swing(_jt); var ax := _id == "job:wood"; var h := (ra + (UP * 0.34 - FWD * 0.10 + SIDE * 0.16) * k).lerp(sh + (FWD * 0.46 - UP * 0.24) * k, u) + UP * 0.10 * sin(u * PI) * k if ax else (sh + (UP * 0.52 + FWD * 0.02) * k).lerp(sh + (FWD * 0.48 - UP * 0.32) * k, u) + FWD * 0.14 * sin(u * PI) * k
			var y := (SIDE * 0.50 - FWD * 0.45 + UP * 0.75).normalized().slerp((FWD * 0.72 + SIDE * 0.42 + UP * 0.06).normalized(), u) if ax else (UP * 0.72 - FWD * 0.70).normalized().slerp((FWD * 0.96 + UP * 0.10).normalized(), u); var x := (FWD * 0.70 + SIDE * 0.35 + UP * 0.45).lerp(FWD * 0.62 - SIDE * 0.72 - UP * 0.25, u) if ax else (FWD * 0.70 + UP * 0.72).lerp(-UP + FWD * 0.15, u)
			var bua := _id == "job:build"
			if bua:  # búa: một tay phải giơ quá vai rồi nện vào tường, tay trái chìa ra giữ thanh gỗ
				h = (ra + (UP * 0.40 + SIDE * 0.14 - FWD * 0.06) * k).lerp(ra + (FWD * 0.50 - UP * 0.12 - SIDE * 0.10) * k, u) + (FWD * 0.10 + UP * 0.08) * sin(u * PI) * k
				y = (UP * 0.80 - FWD * 0.55 + SIDE * 0.20).normalized().slerp((FWD * 0.86 + UP * 0.36 + SIDE * 0.10).normalized(), u); x = (FWD * 0.70 + UP * 0.70).lerp(FWD * 0.50 - UP * 0.86, u)
			o = h; bs = _frame(y, x.cross(y)); _place(Transform3D(bs.scaled(Vector3.ONE * s), o)); _reach(sk, "Right", h, Vector3(-0.8, -0.1, -0.4)); _reach(sk, "Left", h - bs.y * 0.17 * k if not bua else la + (FWD * 0.40 - UP * 0.16 - SIDE * 0.06) * k, Vector3(0.7, -0.6, 0)); _mark(sk, h + bs.y * (0.5 if bua else 0.6) * s)
		"rang":
			var h := ra + (SIDE * lerpf(0.20, 0.42, d) - FWD * 0.34 * d + FWD * 0.20 * (1.0 - d) - UP * 0.04) * k if not shot else ra + (FWD * lerpf(0.50, 0.30, fo) - SIDE * lerpf(0.10, 0.46, fo) + UP * 0.05) * k; o = h + SIDE * 0.12; bs = _frame(-FWD * 0.6 + SIDE * 0.4, UP)
			_place(Transform3D(bs.scaled(Vector3.ONE * s), o)); _reach(sk, "Right", h, Vector3(-0.3, -0.9, -0.3)); _reach(sk, "Left", la + (FWD * 0.30 - SIDE * 0.20) * k if not shot else la + Vector3(0.30, -0.25, -0.20) * k, Vector3(0.6, -0.7, 0)); _mark(sk, ra + FWD * 0.5 * k)
		"bolas":  # quay tít trên đầu rồi quăng
			var t := Time.get_ticks_msec() * 0.024; var h := ra + (UP * lerpf(0.20, 0.50, d) - SIDE * 0.06 + Vector3(cos(t), 0, sin(t)) * 0.06) * k if not shot else ra + (FWD * lerpf(0.52, 0.34, fo) + UP * lerpf(0.30, -0.30, fo)) * k; var r := Vector3(cos(t), -0.15, sin(t)); o = h; bs = _frame(-r, UP)
			_place(Transform3D(bs.scaled(Vector3.ONE * s), o)); _reach(sk, "Right", h, Vector3(-0.9, 0.0, -0.2)); _reach(sk, "Left", la + Vector3(0.24, -0.20, 0.26) * k, Vector3(0.6, -0.7, 0)); _mark(sk, ra + FWD * 0.5 * k + UP * 0.3 * k)
	sk.set_bone_global_pose(_b["hand_l" if LEFT.has(kind) else "hand_r"], _put * _rest(kind).affine_inverse())

func _mark(sk: Skeleton3D, p: Vector3) -> void: _tip = sk.global_transform * p
