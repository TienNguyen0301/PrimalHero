class_name UnlockScreen
extends Screen
## Cảnh nhận món: món quay chậm trên nền tối, tên, một câu công dụng, và vì sao làng cần nó hôm nay.
## id = "spear" thì thêm hai hình so Ná với Lao và cho chọn món cầm chính.
const USE := {"bench": "Chế tạo và nâng cấp vũ khí.", "fence": "Chặn quái lao thẳng vào lều.", "store": "Mang được nhiều đồ hơn mỗi chuyến."}  # một câu công dụng; công trình khác dùng mô tả trong dữ liệu
var id: String = ""
var _spin: Node3D
var main_pick: String = ""
var _asked := false

func build() -> void:
	can_close = false; wallet = false; solid = false
	var wp: bool = Data.weapons.fam.has(id); var sa := UiKit.safe(self); var vs := get_viewport_rect().size; var w := minf(MAX_W, vs.x)
	var bg := ColorRect.new(); bg.color = Color(0.03, 0.05, 0.045, 0.96); bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); bg.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(bg)
	var v := UiKit.col(18); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.position = Vector2((vs.x - w) * 0.5 + 44, sa.y); v.size = Vector2(w - 88, vs.y - sa.y - sa.w); add_child(v); body = v
	var tight := v.size.y < 1700.0
	v.add_child(UiKit.label("Vũ khí mới" if wp else "Công trình mới", 36, UiKit.SOFT, UiKit.bold, true))
	var nm := String(Data.weapon(id).name) if wp else String(Tribe.bld(id).name)
	var h := UiKit.one(nm, 84, w - 100, UiKit.AMBER, UiKit.title); h.name = "name"; v.add_child(UiKit.outlined(h, 14))
	v.add_child(_stage3d(Vector2(w - 88, 300.0 if wp and tight else (420.0 if wp else 520.0))))
	var use := String(Data.weapon(id).desc) if wp else String(USE.get(id, (Tribe.bld(id).desc as Array)[0]))
	var u := UiKit.wrap(UiKit.label(use, 40, UiKit.CREAM, UiKit.bold, true)); u.name = "use"; v.add_child(u)
	var why := Story.why("bench" if id == "spear" else id)
	if why != "":
		var p := PanelContainer.new(); p.name = "why"; p.add_theme_stylebox_override("panel", UiKit.box(Color("#22332c"), 30, 0, UiKit.CREAM, 24)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(p); var r := UiKit.row(20); p.add_child(r); r.add_child(UiKit.icon("warn", 76)); var l := UiKit.wrap(UiKit.label(why, 36, UiKit.CREAM, UiKit.bold)); l.custom_minimum_size.x = w - 260; l.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(l)
	if id == "spear": _compare(v, w)
	var b := UiKit.button("Cầm lấy" if wp else "Hay quá!", close, UiKit.AMBER); b.name = "ok"; b.custom_minimum_size = Vector2(0, 150); v.add_child(b)
	if Audio: Audio.sfx("jingle_mo_khoa", 0.8)

func _compare(v: VBoxContainer, w: float) -> void:
	if not _asked:  # hôm nay có tường phải phá bằng lao: cầm sẵn, người chơi vẫn đổi lại được
		_asked = true
		if Story.has() and Story.day().get("steps", []).any(func(q: Dictionary) -> bool: return q.type == "break"): Progress.carry_at("stone", "spear")
	main_pick = Progress.main_weapon()
	v.add_child(UiKit.label("Chọn món cầm chính", 32, UiKit.SOFT, UiKit.bold, true))
	var r := UiKit.row(20); v.add_child(r)
	for q: Array in [["sling", "sling_run", "Ná: vừa chạy vừa bắn"], ["spear", "spear_still", "Lao: đứng lại ném mạnh"]]:
		var on: bool = main_pick == q[0]; var b := UiKit.card_button(on, choose.bind(String(q[0])), 320); b.name = "main_" + q[0]; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(b)
		var c := UiKit.col(6); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.offset_left = 10; c.offset_right = -10; c.offset_top = 10; c.offset_bottom = -10; c.alignment = BoxContainer.ALIGNMENT_CENTER; b.add_child(c)
		var art := StickArt.new(String(q[1]), 180.0); art.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; c.add_child(art)
		var l := UiKit.wrap(UiKit.label(String(q[2]), 32, UiKit.CREAM, UiKit.bold, true)); l.custom_minimum_size.x = (w - 150.0) * 0.5 - 20.0; c.add_child(l)
		if on: var i := UiKit.image("kit4/badge_check", Vector2(60, 60)); i.position = Vector2(6, 6); i.size = Vector2(60, 60); b.add_child(i)

func choose(q: String) -> void:
	if not Progress.s.weapons.has(q) or Progress.main_weapon() == q: return
	Progress.carry_at("stone", q); Audio.sfx("len_do", 0.9, 0.0); rebuild()

func _stage3d(s: Vector2) -> Control:
	var c := Control.new(); c.custom_minimum_size = s; c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func() -> void:  # quầng sáng tròn sau món
		for i in 6: c.draw_circle(c.size * 0.5, c.size.y * (0.50 - i * 0.055), Color(1.0, 0.84, 0.45, 0.030)))
	var sc := SubViewportContainer.new(); sc.stretch = true; sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); sc.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.add_child(sc)
	var vp := SubViewport.new(); vp.own_world_3d = true; vp.transparent_bg = true; vp.msaa_3d = Viewport.MSAA_2X; sc.add_child(vp); _spin = Node3D.new(); vp.add_child(_spin)
	var env := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#cfe0dc"); e.ambient_light_energy = 0.55; env.environment = e; vp.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-42, 32, 0); vp.add_child(sun)
	var wp: bool = Data.weapons.fam.has(id); var m: Node3D = Data.model("weapons", Progress.weapon_model(id)).instantiate() if wp else Data.model("env", String((Tribe.bld(id).models as Array)[0])).instantiate()
	Toon.calm(Toon.apply(m, false)); _spin.add_child(m)
	var box := _bounds(m); var big := maxf(box.size.x, maxf(box.size.y, box.size.z)); if big <= 0.0: big = 1.0
	m.position -= box.get_center()
	if wp: var tilt := Node3D.new(); _spin.add_child(tilt); m.reparent(tilt, false); tilt.rotation.z = -0.55
	var cam := Camera3D.new(); cam.fov = 30.0; var dist := big * (2.15 if wp else 2.2); cam.position = Vector3(0, dist * (0.0 if wp else 0.45), dist); cam.rotation.x = 0.0 if wp else -atan(0.45); vp.add_child(cam)
	return c
static func _bounds(n: Node3D) -> AABB:
	var out := AABB(); var first := true
	for q: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		var x := Transform3D.IDENTITY; var p: Node3D = q
		while p != n: x = p.transform * x; p = p.get_parent() as Node3D
		var b := (n.transform * x) * q.get_aabb()
		out = b if first else out.merge(b); first = false
	return out

func _process(dt: float) -> void:
	if _spin and is_instance_valid(_spin): _spin.rotation.y += dt * 0.7
