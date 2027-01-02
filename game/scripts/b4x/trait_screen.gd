class_name TraitScreen
extends Screen
## Lên cấp kiểu thẻ nét: ba thẻ to, mỗi thẻ một hình đang cử động, tên, một câu. Chạm là chọn.
## Lượt thẻ nét: ba ngày đầu cấp nào cũng có; sau đó cấp chẵn, cấp lẻ là thẻ số cũ; học hết thẻ nét thì chỉ còn thẻ số.
var level: int = 2
var fresh_id: String = ""  # thẻ vừa học khi đã đủ ba: đang hỏi bỏ thẻ nào
var _done: bool = false

static func turn(lv: int) -> bool: return B4x.on("traits") and (HudGate.young() and Tribe.day() <= HudGate.DAYS or lv % 2 == 0) and not Traits.choices().is_empty()  # ba ngày đầu lần nào cũng là thẻ nét: đang học cách đánh, chưa phải lúc cộng số

func build() -> void:
	can_close = false
	if fresh_id != "": _swap(); return
	frame(NoRead.t("Lên cấp ") + str(level), "levelup", false, "none")
	var ids := Traits.choices()
	for id: String in ids:
		var d := Traits.def(id); var b := UiKit.card_button(false, pick.bind(id), 300); b.name = "trait_" + id; body.add_child(b)
		var h := UiKit.row(24); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 18; h.offset_right = -26; b.add_child(h)
		var stage := TraitStage.new(id); stage.name = "stage"; stage.custom_minimum_size = Vector2(450, 280); stage.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(stage)
		var v := UiKit.col(10); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v)
		if NoRead.on():  # không chữ: cảnh chiếm phần lớn, bên cạnh chỉ còn hình của thẻ
			var ic := UiKit.icon(String(d.icon), 150); ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; v.add_child(ic); stage.custom_minimum_size.x = 560; continue
		v.add_child(UiKit.wrap(UiKit.label(NoRead.t(String(d.name)), 48, UiKit.AMBER, UiKit.title))); var l := UiKit.wrap(UiKit.label(String(SHORT.get(id, d.desc)), 34, UiKit.CREAM, UiKit.bold)); l.name = "desc"; v.add_child(l)
const SHORT := {"da_chay": "Đang chạy: đá to hơn", "dung_vung": "Đứng yên: đỡ đau", "no_xac": "Quái chết thì nổ", "choang_lan": "Choáng lây", "ne_sat": "Né sát: hồi nhanh", "vet_do": "Nhặt đồ: hồi nhanh", "pha_don": "Lao chặn đòn", "giu_leu": "Gần lều: mạnh hơn"}

func pick(id: String) -> void:
	if _done or Progress.pending_levels <= 0: return
	Progress.pending_levels -= 1; Traits.take(id); Progress.save(); Audio.sfx("ui_mua")
	if id in Traits.st().on: _done = true; close(); return
	fresh_id = id; rebuild()

func _swap() -> void:
	frame(NoRead.t("Mang thẻ mới?"), "levelup", false, "none", "plaque_green")
	body.add_child(_row(fresh_id, NoRead.t("Mới học"), Callable(), true))
	var ask := NoRead.t("Chỉ mang được %d thẻ. Bỏ thẻ nào?" % Traits.MAX)
	if ask != "": body.add_child(UiKit.wrap(UiKit.label(ask, 36, UiKit.SOFT, UiKit.bold, true)))
	for id: String in Traits.st().on: body.add_child(_row(id, "Bỏ", replace.bind(id), false))
	var keep := UiKit.button("Giữ ba thẻ cũ", replace.bind("")); keep.name = "keep"; body.add_child(keep)
func _row(id: String, tag: String, cb: Callable, on: bool) -> Button:
	var d := Traits.def(id); var b := UiKit.card_button(on, cb if cb.is_valid() else func() -> void: pass, 168); b.name = "swap_" + id
	var h := UiKit.row(22); h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); h.offset_left = 26; h.offset_right = -30; b.add_child(h); h.add_child(UiKit.icon(String(d.icon), 108))
	var v := UiKit.col(0); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_child(v); 
	if not NoRead.on(): v.add_child(UiKit.label(String(d.name), 42, UiKit.CREAM, UiKit.title)); v.add_child(UiKit.wrap(UiKit.label(String(SHORT.get(id, d.desc)), 28, UiKit.SOFT)))
	var l := UiKit.label(NoRead.t(tag), 32, UiKit.AMBER, UiKit.bold); l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; h.add_child(l)
	if NoRead.on() and not on: h.add_child(UiKit.icon("close", 80))  # không chữ: hàng bỏ được mang dấu X
	return b
func replace(old: String) -> void:  # "" là giữ nguyên ba thẻ cũ; thẻ mới vẫn nằm trong số đã học
	if _done: return
	_done = true
	if old != "": Traits.wear(Traits.st().on.map(func(q: String) -> String: return fresh_id if q == old else q)); Progress.save()
	close()

## Cảnh nhỏ diễn đúng hiệu quả của thẻ bằng model thật, lặp lại. Vẽ thưa (20 hình/giây) trong khung riêng, đóng màn là hết.
class TraitStage extends SubViewportContainer:
	const LOOP := 2.6
	const STEP := 0.05
	const FACE := PI * 0.5 - 0.35  # hero nhìn sang phải, hơi quay về máy quay
	var id := ""
	var t := 0.0
	var renders := 0  # số lần đã vẽ, cho test
	var _wait := 0.0
	var vp: SubViewport
	var cam: Camera3D
	var hero: Node3D
	var foes: Array[Node3D] = []
	var fx := {}
	var over: Control  # hình 2D nổi trên cảnh: sao choáng, vòng hồi chiêu

	func _init(k: String = "") -> void:
		id = k; stretch = true; mouse_filter = Control.MOUSE_FILTER_IGNORE; process_mode = Node.PROCESS_MODE_ALWAYS
	func _ready() -> void:
		vp = SubViewport.new(); vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_2X; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(vp)
		var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color("#1b2a23"); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#cfe0dc"); e.ambient_light_energy = 0.8; env.environment = e; vp.add_child(env)
		var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-48, 28, 0); sun.light_energy = 1.25; vp.add_child(sun)
		cam = Camera3D.new(); cam.fov = 20.0; vp.add_child(cam); cam.position = Vector3(0, 4.0, 8.2); cam.rotation.x = -atan(3.3 / 8.2)
		var floor_ := _mesh(CylinderMesh.new(), Color("#8a7a58"), false); (floor_.mesh as CylinderMesh).top_radius = 3.4; (floor_.mesh as CylinderMesh).bottom_radius = 3.4; (floor_.mesh as CylinderMesh).height = 0.1; floor_.position = Vector3(0, -0.06, 0); floor_.scale.z = 0.6
		over = Control.new(); over.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(over); over.draw.connect(_over)
		hero = _actor("heroes", "hero_roc", 1.0, true); _build(); _beat(0.0)

	func _process(dt: float) -> void:
		if not is_visible_in_tree(): return
		_wait -= dt; t += dt
		if _wait > 0.0: return
		_wait = STEP; renders += 1; _beat(fmod(t, LOOP)); over.size = size; over.queue_redraw(); vp.render_target_update_mode = SubViewport.UPDATE_ONCE

	# ---- dựng ----
	func _actor(kind: String, model: String, sc: float, calm: bool = false) -> Node3D:
		var m: Node3D = Data.model(kind, model).instantiate(); var mats := Toon.apply(m, true, 0.9, false)
		if calm: Toon.calm(mats)
		m.scale = Vector3.ONE * sc; m.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF; vp.add_child(m)
		var ap := Toon.anim(m)
		for n: String in ["Idle", "Run", "idle", "run", "walk"]:
			if ap and ap.has_animation(n): ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
		return m
	func _hold(weapon: String, kind: String) -> Node3D:
		var sk: Skeleton3D = hero.find_children("*", "Skeleton3D", true, false)[0]; var a := BoneAttachment3D.new(); sk.add_child(a); a.bone_name = "hand_l" if kind == "sling" else "hand_r"
		var o: Node3D = Data.model("weapons", weapon).instantiate(); a.add_child(o); o.transform = Held._rest(kind); Toon.calm(Toon.apply(o, false, 0.7, false)); return o
	func _foe(model: String, sc: float) -> Node3D: var f := _actor("creatures", model, sc); foes.append(f); return f
	func _thing(model: String, sc: float) -> Node3D:
		var box := Node3D.new(); vp.add_child(box); var m: Node3D = Data.model("weapons" if model.begins_with("wp_") else "env", model).instantiate(); box.add_child(m); Toon.apply(m, false, 0.7, false)
		var b := UnlockScreen._bounds(m); var big := maxf(b.size.x, maxf(b.size.y, b.size.z)); if big > 0.0: m.position -= b.get_center()
		box.scale = Vector3.ONE * (sc / maxf(0.001, big)); box.set_meta("big", maxf(0.001, big)); return box
	func _spear() -> Node3D:  # cây lao bay ngang, mũi về phía phải
		var s := _thing("wp_spear_1", 1.5); (s.get_child(0) as Node3D).position = Vector3.ZERO; s.rotation.z = -PI * 0.5; return s
	func _mesh(mesh: Mesh, c: Color, flat: bool = true) -> MeshInstance3D:
		var n := MeshInstance3D.new(); n.mesh = mesh; var m := StandardMaterial3D.new(); m.albedo_color = c
		if flat: m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.cull_mode = BaseMaterial3D.CULL_DISABLED
		n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; vp.add_child(n); return n
	func _ball(c: Color) -> MeshInstance3D: var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 16; s.rings = 8; return _mesh(s, c)
	func _mark3(kieu: int, c: Color) -> MeshInstance3D: var m := FxMark.make(kieu, c, 1.0, 0); vp.add_child(m); return m
	func _ring(c: Color, thick: float = 0.09) -> MeshInstance3D:
		if FxMark.on(): return _mark3(FxMark.TAM if thick < 0.1 else FxMark.TOI, c)
		var s := TorusMesh.new(); s.inner_radius = 1.0 - thick; s.outer_radius = 1.0; s.rings = 32; s.ring_segments = 6; return _mesh(s, c)
	func _disk(c: Color) -> MeshInstance3D:
		if FxMark.on(): return _mark3(FxMark.TOI, c)
		var s := CylinderMesh.new(); s.top_radius = 1.0; s.bottom_radius = 1.0; s.height = 0.02; s.radial_segments = 32; return _mesh(s, c)
	func _fade(n: MeshInstance3D, a: float) -> void:
		n.visible = a > 0.01
		if n is FxMark: (n as FxMark).fade(clampf(a * 1.6, 0.0, 1.0)); return
		(n.material_override as StandardMaterial3D).albedo_color.a = clampf(a, 0.0, 1.0)

	func _build() -> void:
		match id:
			"da_chay": _hold("wp_sling_1", "sling"); fx.stone = _thing("wp_pebble", 0.3); _foe("enemy_wild_boar", 0.72); fx.hit = _ball(Color("#ffd35a"))
			"dung_vung": _hold("wp_sling_1", "sling"); _foe("enemy_wild_boar", 0.62); fx.shield = _ball(Color("#7ee0d2")); fx.hit = _ball(Color("#e8fffb"))
			"no_xac": fx.stone = _thing("wp_pebble", 0.3); for i in 3: _foe("enemy_wild_boar", 0.5)
			"choang_lan": fx.stone = _thing("wp_pebble", 0.3); for i in 3: _foe("enemy_wild_boar", 0.5)
			"ne_sat": fx.zone = _disk(Color("#e0473a")); fx.edge = _ring(Color("#ff8a70")); fx.hit = _ball(Color("#ff7a50")); _foe("enemy_wild_boar", 0.72)
			"vet_do": fx.items = [_thing("env_wood_pile", 0.55), _thing("env_rock_small", 0.55), _thing("env_wood_pile", 0.55)]
			"pha_don": _hold("wp_spear_1", "spear"); fx.spear = _spear(); fx.zone = _disk(Color("#e0473a")); fx.hit = _ball(Color("#ffd35a")); _foe("enemy_wild_boar", 0.78)
			"giu_leu": fx.tent = _thing("env_chief_tent", 2.0); fx.ring = _ring(Color("#ffd35a"), 0.07); fx.glow = _disk(Color("#ffc94d")); fx.stone = _thing("wp_pebble", 0.5); fx.hit = _ball(Color("#ffd35a")); _foe("enemy_wild_boar", 0.66)
		for k: String in ["shield", "hit"]:
			if fx.has(k): _fade(fx[k], 0.0)

	# ---- diễn ----
	func _play(n: Node3D, a: String, speed: float = 1.0) -> void:
		var ap := Toon.anim(n)
		if ap and ap.has_animation(a) and n.get_meta("a", "") != a: n.set_meta("a", a); ap.speed_scale = speed; ap.play(a, 0.08)
	func _put(n: Node3D, x: float, yaw: float, z: float = 0.0, y: float = 0.0) -> void: n.position = Vector3(x, y, z); n.rotation.y = yaw
	func _fly(n: Node3D, a: Vector3, b: Vector3, k: float, arc: float = 0.35) -> void:
		n.visible = k > 0.0 and k < 1.0; n.position = a.lerp(b, clampf(k, 0.0, 1.0)) + Vector3(0, sin(clampf(k, 0.0, 1.0) * PI) * arc, 0)
	func _burst(n: MeshInstance3D, p: Vector3, k: float, r: float) -> void:  # loé rồi tan: k 0..1
		n.position = p; n.scale = Vector3.ONE * maxf(0.01, r * sqrt(clampf(k, 0.0, 1.0))); _fade(n, 0.0 if k <= 0.0 or k >= 1.0 else (1.0 - k) * 0.9)
	func _beat(u: float) -> void:
		var left := -FACE; var f0: Node3D = foes[0] if not foes.is_empty() else null
		match id:
			"da_chay":  # chạy một đoạn dài, viên đá trên tay to dần, ném: con lợn bật ngửa
				var run := u < 1.4; _put(hero, lerpf(-2.3, -0.7, minf(u / 1.4, 1.0)), FACE); _play(hero, "Run" if run else ("Attack" if u < 2.0 else "Idle"))
				var from := hero.position + Vector3(0.3, 1.85, 0)
				if run: fx.stone.visible = true; fx.stone.position = from; fx.stone.scale = Vector3.ONE * lerpf(0.3, 0.85, u / 1.4) / float(fx.stone.get_meta("big"))
				else: fx.stone.scale = Vector3.ONE * 0.85 / float(fx.stone.get_meta("big")); _fly(fx.stone, from, Vector3(1.6, 0.8, 0), (u - 1.4) / 0.35)
				_put(f0, 1.7 + clampf((u - 1.75) / 0.2, 0.0, 1.0) * 0.5, left); _play(f0, "idle" if u < 1.75 else "hit"); _burst(fx.hit, Vector3(1.5, 0.9, 0.2), (u - 1.75) / 0.45, 1.2)
			"dung_vung":  # đứng yên, khiên hiện dần; con thằn lằn đớp vào khiên thì văng ra
				_put(hero, -0.8, FACE); _play(hero, "Idle")
				var x := 2.4 if u < 1.0 else (lerpf(2.4, 0.55, (u - 1.0) / 0.45) if u < 1.45 else lerpf(0.55, 1.9, minf((u - 1.45) / 0.3, 1.0)))
				_put(f0, x, left); _play(f0, "run" if u >= 1.0 and u < 1.3 else ("attack" if u < 1.45 and u >= 1.3 else ("hit" if u >= 1.45 else "idle")))
				var on := clampf(u / 0.9, 0.0, 1.0); fx.shield.position = Vector3(-0.8, 0.9, 0); fx.shield.scale = Vector3.ONE * (1.15 if on >= 1.0 else 0.6 + 0.4 * on); _fade(fx.shield, 0.0 if u > 1.75 else (0.24 if on >= 1.0 else on * 0.14))
				_burst(fx.hit, Vector3(0.3, 1.0, 0.4), (u - 1.45) / 0.4, 0.8)
			"no_xac":  # trúng một con, xác nổ lan sang hai con bên
				_put(hero, -2.1, FACE); _play(hero, "Attack" if u < 0.5 else "Idle"); _fly(fx.stone, Vector3(-1.8, 1.3, 0), Vector3(0.5, 0.5, 0), (u - 0.3) / 0.35)
				var spots := [Vector3(0.6, 0, 0), Vector3(1.9, 0, -0.7), Vector3(1.8, 0, 0.8)]
				for i in 3:
					var die := 0.65 if i == 0 else 1.15; var o: Vector3 = spots[i]; var push := clampf((u - die) / 0.3, 0.0, 1.0) * (0.0 if i == 0 else 0.35)
					_put(foes[i], o.x + push, left, o.z); _play(foes[i], "death" if u >= die else "idle")
				if not fx.has("boom"): fx.boom = _ball(Color("#ff8a30")); fx.wave = _ring(Color("#ffd35a"), 0.12)
				_burst(fx.boom, Vector3(0.6, 0.4, 0), (u - 0.85) / 0.6, 1.7)
				fx.wave.position = Vector3(0.6, 0.1, 0); fx.wave.scale = Vector3.ONE * maxf(0.01, clampf((u - 0.85) / 0.5, 0.0, 1.0) * 1.9); _fade(fx.wave, 1.0 - (u - 0.85) / 0.7 if u > 0.85 else 0.0)
			"choang_lan":  # con đang choáng gục, hai con bên cạnh choáng theo
				_put(hero, -2.1, FACE); _play(hero, "Attack" if u < 0.6 else "Idle"); _fly(fx.stone, Vector3(-1.8, 1.3, 0), Vector3(0.3, 0.5, 0), (u - 0.45) / 0.35)
				var spots := [Vector3(0.4, 0, 0), Vector3(1.9, 0, -0.7), Vector3(1.8, 0, 0.8)]
				for i in 3:
					_put(foes[i], (spots[i] as Vector3).x, left, (spots[i] as Vector3).z); _play(foes[i], ("death" if u >= 0.8 else "idle") if i == 0 else ("hit" if u >= 1.25 else "idle"))
				if not fx.has("wave"): fx.wave = _ring(Color("#ffe27a"), 0.1)
				fx.wave.position = Vector3(0.4, 0.3, 0); fx.wave.scale = Vector3.ONE * maxf(0.01, clampf((u - 0.95) / 0.45, 0.0, 1.0) * 2.0); _fade(fx.wave, 1.0 - (u - 0.95) / 0.6 if u > 0.95 else 0.0)
			"ne_sat":  # vùng đỏ đầy, lăn ra ngay trước khi nổ; vòng hồi chiêu chạy nhanh
				var go := clampf((u - 1.0) / 0.3, 0.0, 1.0); _put(hero, -0.2 - go * 1.7, FACE if go == 0.0 else -FACE); _play(hero, "Roll" if go > 0.0 and u < 1.5 else "Idle")
				_put(f0, 1.9, left); _play(f0, "attack" if u > 0.9 and u < 1.6 else "idle")
				for n: MeshInstance3D in [fx.zone, fx.edge]: n.position = Vector3(-0.2, 0.03, 0)
				fx.zone.scale = Vector3.ONE * maxf(0.01, clampf(u / 1.2, 0.0, 1.0)); fx.edge.scale = Vector3.ONE; _fade(fx.zone, 0.6 if u < 1.25 else 0.0); _fade(fx.edge, 1.0 if u < 1.25 else 0.0); _burst(fx.hit, Vector3(-0.2, 0.5, 0), (u - 1.25) / 0.45, 1.3)
			"vet_do":  # chạy qua nhặt ba món, mỗi món đẩy vòng hồi chiêu lên một nấc
				_put(hero, lerpf(-2.2, 1.8, minf(u / 1.9, 1.0)), FACE); _play(hero, "Run" if u < 1.9 else "Idle")
				for i in 3:
					var o: Node3D = fx.items[i]; var x := -1.0 + i * 1.1; var k := clampf((hero.position.x - x + 0.5) / 0.5, 0.0, 1.0)
					o.visible = k < 1.0; o.position = Vector3(x, 0.25, 0.1).lerp(hero.position + Vector3(0, 1.2, 0), k)
			"pha_don":  # con lợn đang gồng (đỏ), ném lao trúng thì đòn bị huỷ
				_put(hero, -1.9, FACE); _play(hero, "Idle" if u < 0.8 else ("Throw" if u < 1.6 else "Idle"))
				_fly(fx.spear, Vector3(-1.4, 1.3, 0), Vector3(0.9, 0.9, 0), (u - 1.0) / 0.3, 0.2); _put(f0, 1.5 + clampf((u - 1.3) / 0.15, 0.0, 1.0) * 0.4, left); _play(f0, "attack" if u < 1.3 else "hit", 0.4 if u < 1.3 else 1.0)
				fx.zone.position = Vector3(0.0, 0.03, 0); fx.zone.scale = Vector3(1.5 * clampf(u / 1.2, 0.05, 1.0), 1, 0.45); _fade(fx.zone, 0.55 if u < 1.3 else 0.0); _burst(fx.hit, Vector3(1.0, 1.0, 0.3), (u - 1.3) / 0.45, 1.3)
			"giu_leu":  # đứng trong vòng quanh lều: đòn to hơn, con lợn văng ra
				_put(fx.tent, -1.9, 0.5, -0.5, 0.8); _put(hero, -0.5, FACE, 0.3); _play(hero, "Attack" if u > 0.6 and u < 1.3 else "Idle")
				for n: MeshInstance3D in [fx.ring, fx.glow]: n.position = Vector3(-1.2, 0.04, 0)
				fx.ring.scale = Vector3.ONE * (1.6 + 0.05 * sin(t * 4.0)); fx.glow.scale = Vector3.ONE * 1.6; _fade(fx.ring, 0.95); _fade(fx.glow, 0.22)
				_fly(fx.stone, Vector3(-0.2, 1.3, 0.3), Vector3(1.6, 0.8, 0), (u - 0.9) / 0.35)
				_put(f0, 1.9 if u < 1.25 else 1.9 + clampf((u - 1.25) / 0.2, 0.0, 1.0) * 0.6, left); _play(f0, "idle" if u < 1.25 else "hit"); _burst(fx.hit, Vector3(1.6, 0.9, 0.3), (u - 1.25) / 0.45, 1.3)

	# ---- hình 2D trên cảnh ----
	func _at(p: Vector3) -> Vector2:  # tự chiếu: khung vừa mở chưa kịp có cỡ thì unproject_position báo lỗi
		var q := cam.transform.affine_inverse() * p; var f := over.size.y * 0.5 / tan(deg_to_rad(cam.fov * 0.5)) / maxf(0.1, -q.z)
		return over.size * 0.5 + Vector2(q.x, -q.y) * f
	func _star(p: Vector2, r: float, c: Color) -> void:
		var l := PackedVector2Array()
		for i in 10: l.append(p + Vector2.from_angle(i * TAU / 10.0 - PI / 2) * (r if i % 2 == 0 else r * 0.45))
		over.draw_colored_polygon(l, c)
	func _stars(p: Vector3) -> void:
		for i in 3: _star(_at(p) + Vector2(cos(t * 6.0 + i * 2.1) * 30.0, sin(t * 6.0 + i * 2.1) * 9.0), 13.0, Color("#ffe27a"))
	func _cd(k: float) -> void:  # vòng hồi chiêu ở góc: đầy nhanh
		var c := Vector2(over.size.x - 52.0, 52.0); over.draw_circle(c, 40.0, Color("#111b17")); over.draw_texture_rect(Data.icon("cooldown"), Rect2(c - Vector2(28, 28), Vector2(56, 56)), false)
		if k > 0.0: over.draw_arc(c, 42.0, -PI / 2, -PI / 2 + TAU * k, 32, Color("#8ef06a"), 10.0, true)
	func _over() -> void:
		var u := fmod(t, LOOP)
		match id:
			"choang_lan":
				if u < 0.8: _stars(foes[0].position + Vector3(0, 1.0, 0))
				if u > 1.25: for i in [1, 2]: _stars(foes[i].position + Vector3(0, 1.0, 0))
			"ne_sat": _cd(clampf(0.25 + u * 0.1, 0.0, 1.0) if u < 1.3 else clampf(0.38 + (u - 1.3) / 0.35, 0.0, 1.0))
			"vet_do": _cd(clampf((hero.position.x + 1.5) / 3.3, 0.0, 1.0) if u < 1.9 else 1.0)
			"pha_don":
				var p := _at(foes[0].position + Vector3(0, 1.7, 0))
				if u < 1.3: over.draw_texture_rect(Data.icon("warn"), Rect2(p - Vector2(32, 32), Vector2(64, 64)), false)
				elif u < 2.0: over.draw_texture_rect(Data.icon("close"), Rect2(p - Vector2(32, 32), Vector2(64, 64)), false)
