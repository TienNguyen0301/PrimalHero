class_name VfxShow
extends Node
## Phòng bày hiệu ứng: sân trung tính, danh sách lấy từ VfxBang. Mỗi lần đổi mục thì dựng sân mới nên không sót gì của mục trước.
class San extends World:
	var story: Node  # TurtleWorld thật có biến này
const SPEED := [1.0, 0.5, 0.25]
const GOCMAY := [["Game 57°", 57.0, 13.0], ["Gần", 57.0, 7.0], ["Ngang", 10.0, 9.0]]
const NEN := [["Đất", Color("#9c6b48")], ["Cỏ", Color("#6f8f4a")], ["Tuyết", Color("#dfe6ea")]]
const XEM := ["Thường", "Bóng đen", "Xám"]
const FILTER := """shader_type canvas_item; uniform sampler2D scr : hint_screen_texture, filter_nearest; uniform int mode = 0; uniform vec3 bg : source_color;
void fragment() { vec3 c = texture(scr, SCREEN_UV).rgb; if (mode == 2) { COLOR = vec4(vec3(dot(c, vec3(0.299, 0.587, 0.114))), 1.0); } else { COLOR = vec4(vec3(distance(c, bg) > 0.2 ? 0.04 : 0.8), 1.0); } }"""
var list: Array = VfxBang.all()
var w: San
var i: int = 0
var v: int = 0
var lap: bool = true
var speed: int = 0
var dem: bool = false
var cam_i: int = 0
var nen: int = 0
var xem: int = 0
var ruler: bool = true
var _t: float = 0.0
var _step: int = 0
var _bia: Enemy
var _name: Label
var _stat: Label
var _btn: Dictionary = {}
var _menu: Control
var _flt: ColorRect
var _tick: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if Progress.store == null or Progress.store.path != SanVfx.SAVE: SanVfx.own_save()
	Juice.khong_man = true; FxTier.force(2)
	_ui(); show_item(0, 0)
	if SanVfx.arg("kich") != "": _kich.call_deferred()
	for i_ in 3: await get_tree().process_frame
	WaitScreen.close()  # bản web: không ai khác gỡ màn chờ

func _exit_tree() -> void: Engine.time_scale = 1.0; get_tree().paused = false

# ---------------- sân ----------------
func _build() -> void:
	if w: remove_child(w); w.queue_free()
	FxStrike.mode = 2; _bia = null; w = San.new(); w.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(w); move_child(w, 0)
	w.zone = "forest"; w.guide.process_mode = Node.PROCESS_MODE_DISABLED; w.guide.visible = false; w.root = Node3D.new(); w.add_child(w.root)
	var bg := Color(0.5, 0.5, 0.5) if xem == 1 else (Color("#1b1a3c") if dem else Color("#7fa6b8"))
	w._env.background_color = bg; w._env.fog_enabled = false
	w._env.ambient_light_color = Color("#6d7bb8") if dem else Color("#b9c9d8"); w._env.ambient_light_energy = 0.55 if dem else 0.5
	w._light.light_color = Color("#8ea4e8") if dem else Color("#fff0d6"); w._light.light_energy = 0.45 if dem else 1.12
	(_flt.material as ShaderMaterial).set_shader_parameter("bg", bg)
	if xem != 1:
		var gr := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(40, 40); gr.mesh = pm; var gm := StandardMaterial3D.new(); gm.albedo_color = (NEN[nen][1] as Color).darkened(0.18); gm.roughness = 1.0; gr.material_override = gm; gr.position.y = -0.01; w.add_child(gr)
	if ruler: _thuoc()
	_cam()

func _thuoc() -> void:  # lưới 1 m và hình người cao bằng hero
	if xem != 1:
		var im := ImmediateMesh.new(); var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(0, 0, 0, 0.28)
		im.surface_begin(Mesh.PRIMITIVE_LINES, m)
		for k in range(-6, 7):
			for p: Vector3 in [Vector3(k, 0.01, -6), Vector3(k, 0.01, 6), Vector3(-6, 0.01, k), Vector3(6, 0.01, k)]: im.surface_add_vertex(p)
		im.surface_end()
		var o := MeshInstance3D.new(); o.mesh = im; w.add_child(o)
	var h: Node3D = Data.model("heroes", "hero_roc").instantiate(); w.add_child(h); h.name = "thuoc_nguoi"; h.position = Vector3(-2.4, 0, -0.6); Toon.apply(h, false)
	var ap := Toon.anim(h)
	if ap and ap.has_animation("Idle"): Toon.loops(ap, ["Idle"]); ap.play("Idle")

func _cam() -> void:
	var g := deg_to_rad(float(GOCMAY[cam_i][1])); var at := Vector3(0, 0.8, 0)
	w.cam.position = at + Vector3(0, sin(g), cos(g)) * float(GOCMAY[cam_i][2]); w.cam.look_at(at); w.cam.make_current()

## Quái bia đứng yên tại gốc, dùng cho hiệu ứng cần một con vật. moi: dựng con mới.
func bia(kind: String, moi: bool = false, da: int = 0) -> Enemy:
	if is_instance_valid(_bia) and (moi or da > 0 or _bia.kind != kind): w.enemies.erase(_bia); _bia.queue_free(); _bia = null
	if not is_instance_valid(_bia):
		_bia = w.spawn(kind, Vector3.ZERO); _bia.set_physics_process(false); _bia.health.max_hp = 999999; _bia.health.hp = 999999; _bia._model.rotation.y = PI * 0.5; _bia.reset_physics_interpolation()
		if da > 0: _bia.give_rock(da)
	return _bia

func ban(fam: String, lv: int, hit: bool) -> void:  # đạn thật bay ngang sân
	Progress.s.weapons = {fam: lv}; Progress._fit()
	var p := w._free_proj()
	if p == null: return
	var a := Vector3(-3.5, 1.2, 0.8); var b := Vector3(2.5, 0.15, -0.4); var d := Data.weapon(fam)
	p.fire(fam, Progress.weapon_shot(fam), a, b, float(d.speed) * 0.6, float(d.arc))
	Juice.shot(w, fam, a, b, hit)

## Kỹ năng thật (giờ bay, trừ máu, rung như trong trận) nện vào bầy bia. kieu: FxStrike.mode
func da_roi(kieu: int) -> void:
	FxStrike.mode = kieu; Progress.s.weapons = {"sling": 31}; Progress._fit()
	if w.has_node("thuoc_nguoi"): w.get_node("thuoc_nguoi").hide()
	if w.player == null:
		var pl := Player.new(); pl.setup(w, "roc"); w.player = pl; pl.position = Vector3(-2.4, 0, 2.4); w.add_child(pl); pl.health.immune = true; pl.set_physics_process(false); pl.combat.set_physics_process(false); w.set_process(false); w.set_physics_process(false)
	for e: Enemy in w.enemies.duplicate(): w.enemies.erase(e); e.queue_free()
	for k in 5:
		var e: Enemy = w.spawn("rock_lizard", Vector3(cos(TAU * k / 5.0) * 1.7, 0, sin(TAU * k / 5.0) * 1.3)); e.set_physics_process(false); e.health.max_hp = 999999; e.health.hp = 999999; e.reset_physics_interpolation()
	SkillFx.cast(w, "boulder")

func show_item(n: int, variant: int) -> void:
	i = posmod(n, list.size()); v = variant % (list[i][2] as Array).size(); _build(); replay(); _label()

func replay() -> void:
	if bool(list[i][4]) and _t >= 0.0 and w.has_meta("shown"): _build()
	_t = 0.0; w.set_meta("shown", true); (list[i][5] as Callable).call(self, v)

# ---------------- giao diện ----------------
func _ui() -> void:
	var under := CanvasLayer.new(); under.layer = 1; add_child(under)
	_flt = ColorRect.new(); _flt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _flt.mouse_filter = Control.MOUSE_FILTER_IGNORE; var sh := Shader.new(); sh.code = FILTER; var m := ShaderMaterial.new(); m.shader = sh; _flt.material = m; _flt.visible = false; under.add_child(_flt)
	var cl := CanvasLayer.new(); cl.layer = 20; add_child(cl)
	var root := Control.new(); root.theme = UiKit.theme(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(root)
	var top := UiKit.col(4); top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); top.offset_left = 20; top.offset_right = -20; top.offset_top = 16; root.add_child(top)
	_name = UiKit.label("", 40, UiKit.CREAM, null, true); _stat = UiKit.label("", 26, UiKit.SOFT, null, true)
	for l: Label in [_name, _stat]: l.add_theme_color_override("font_outline_color", Color.BLACK); l.add_theme_constant_override("outline_size", 8); top.add_child(l)
	var bot := UiKit.col(8); bot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); bot.offset_left = 12; bot.offset_right = -12; bot.offset_bottom = -12; bot.grow_vertical = Control.GROW_DIRECTION_BEGIN; root.add_child(bot)
	var rows: Array = [
		[["prev", "< Trước", func() -> void: show_item(i - 1, 0)], ["list", "Danh sách", func() -> void: _menu.visible = not _menu.visible], ["next", "Sau >", func() -> void: show_item(i + 1, 0)]],
		[["replay", "Chạy lại", replay], ["lap", "", func() -> void: lap = not lap; _label()], ["var", "", func() -> void: show_item(i, v + 1)]],
		[["speed", "", func() -> void: speed = (speed + 1) % SPEED.size(); _pause(false); _label()], ["step", "Từng khung", step], ["dem", "", func() -> void: dem = not dem; show_item(i, v)]],
		[["cam", "", func() -> void: cam_i = (cam_i + 1) % GOCMAY.size(); _cam(); _label()], ["q", "", func() -> void: FxTier.force((FxTier.level + 1) % 3); show_item(i, v)], ["nen", "", func() -> void: nen = (nen + 1) % NEN.size(); show_item(i, v)]],
		[["ruler", "", func() -> void: ruler = not ruler; show_item(i, v)], ["xem", "", func() -> void: xem = (xem + 1) % XEM.size(); _flt.visible = xem != 0; (_flt.material as ShaderMaterial).set_shader_parameter("mode", xem); show_item(i, v)]],
	]
	for row: Array in rows:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); bot.add_child(h)
		for q: Array in row:
			var b := SanVfx.btn(q[1], q[2], UiKit.AMBER if q[0] in ["prev", "next", "replay"] else UiKit.MOSS); h.add_child(b); _btn[q[0]] = b
	var sc := ScrollContainer.new(); sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); sc.offset_left = 140; sc.offset_right = -140; sc.offset_top = 190; sc.offset_bottom = -620; sc.visible = false; root.add_child(sc); _menu = sc
	var back := ColorRect.new(); back.color = Color(0.08, 0.12, 0.1, 0.9); back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); back.offset_left = 120; back.offset_right = -120; back.offset_top = 180; back.offset_bottom = -610; back.visible = false; root.add_child(back); root.move_child(back, sc.get_index()); sc.visibility_changed.connect(func() -> void: back.visible = sc.visible)
	var col := UiKit.col(6); col.size_flags_horizontal = Control.SIZE_EXPAND_FILL; sc.add_child(col)
	var nhom := ""
	for k in list.size():
		if list[k][1] != nhom: nhom = list[k][1]; col.add_child(UiKit.label(nhom, 32, UiKit.AMBER, null, true))
		col.add_child(SanVfx.btn(list[k][0], func() -> void: _menu.visible = false; show_item(k, 0), UiKit.MOSS, 30, 84))

func _label() -> void:
	var e: Array = list[i]
	_name.text = "%d/%d  %s: %s" % [i + 1, list.size(), e[0], e[2][v]]
	var t := {"lap": "Tự lặp: " + ("bật" if lap else "tắt"), "var": "Biến thể %d" % (v + 1), "speed": "Dừng khung" if get_tree() and get_tree().paused else "Tốc độ %s" % str(SPEED[speed]).replace(".", ","),
		"dem": "Đêm" if dem else "Ngày", "cam": GOCMAY[cam_i][0], "q": "Mức %d" % FxTier.level, "nen": "Nền: " + String(NEN[nen][0]), "ruler": "Thước: " + ("bật" if ruler else "tắt"), "xem": "Xem: " + String(XEM[xem])}
	for k: String in t: (_btn[k] as Button).text = t[k]

func _pause(on_: bool) -> void:
	get_tree().paused = on_; Engine.time_scale = 1.0 if on_ else SPEED[speed]

func step() -> void:  # đứng lại rồi nhích đúng một khung (shader dùng TIME vẫn chạy)
	if not get_tree().paused: _pause(true)
	else: _step = 2; get_tree().paused = false
	_label()

func stats() -> Dictionary:
	return {"draw": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), "tri": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)), "mb": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0, "hat": SanVfx.particles(w)}

func _process(dt: float) -> void:
	if _step > 0:
		_step -= 1
		if _step == 0: get_tree().paused = true
	if not get_tree().paused:
		_t += dt
		if lap and not bool(list[i][4]) and _t >= float(list[i][3]): replay()
	_tick += 1
	if _tick % 10 == 0:
		var s := stats(); _stat.text = "lượt vẽ %d · tam giác %d · ảnh %.0f MB · hạt %d · fps %d" % [s.draw, s.tri, s.mb, s.hat, Engine.get_frames_per_second()]

# ---------------- không người: kich=<số thứ tự 1.. hoặc tên>  quay=<giây>  ra=<thư mục> ----------------
func _kich() -> void:
	var k := SanVfx.arg("kich"); var n := int(k) - 1 if k.is_valid_int() else 0
	for x in list.size():
		if String(list[x][0]) == k: n = x
	if SanVfx.arg("dem") == "1": dem = true
	if SanVfx.arg("xem") != "": xem = int(SanVfx.arg("xem")); _flt.visible = xem != 0; (_flt.material as ShaderMaterial).set_shader_parameter("mode", xem)
	if SanVfx.arg("cam") != "": cam_i = int(SanVfx.arg("cam"))
	show_item(n, int(SanVfx.arg("bt")))
	var secs := maxf(1.0, float(SanVfx.arg("quay"))); var ra := SanVfx.arg("ra"); var t := 0.0; var shot := 0.3 if SanVfx.arg("buoc") == "" else 0.0; var c := 0
	while t < secs:
		await get_tree().process_frame; t += get_process_delta_time()
		if ra != "" and t >= shot:
			shot += float(SanVfx.arg("buoc")) if SanVfx.arg("buoc") != "" else 1.0; await RenderingServer.frame_post_draw; DirAccess.make_dir_recursive_absolute(ra); get_viewport().get_texture().get_image().save_jpg("%s/show_%02d_%02d.jpg" % [ra, n + 1, c], 0.9); c += 1
	var s := stats(); print("SAN show_%s | %s | lượt vẽ %d | tam giác %d | ảnh %.1f MB | hạt %d" % [list[n][0], list[n][2][v], s.draw, s.tri, s.mb, s.hat]); get_tree().quit()
