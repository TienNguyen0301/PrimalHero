class_name Hud
extends Control
## HUD theo ui_hud_high_fidelity: chân dung + máu/XP trên trái, vàng + pause trên phải, bảng nhiệm vụ nhỏ, joystick, 3 ô vũ khí tự đánh, vòng kỹ năng tự tung.
signal open_screen(n: String)
var world: World
var joy: Joystick
var _hp: Control
var _lv: Label
var _gold: Label
var _quest: Label
var _qbox: PanelContainer
var _qzone: Button  # vùng chạm của ô nhiệm vụ: ô nào ẩn thì ẩn cả nó
var _qicon: TextureRect
var _pause: Button
var _skill: Control
var _toasts: VBoxContainer
var _toast_w: float = 720.0  # chữ dài hơn mức này thì xuống dòng
var _act: Button
var _boss: Control
var _bossref: Boss
var _slots: Control
var _low: ColorRect
var _coach: Coach

func _ready() -> void:
	theme = UiKit.theme(); set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sa := UiKit.safe(self)
	_low = ColorRect.new(); _low.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _low.mouse_filter = Control.MOUSE_FILTER_IGNORE; var sm := ShaderMaterial.new(); var sh := Shader.new(); sh.code = "shader_type canvas_item; uniform float k = 0.0; void fragment() { vec2 q = abs(UV - 0.5) * 2.0; float e = max(pow(q.x, 6.0), pow(q.y, 9.0)); COLOR = vec4(0.79, 0.20, 0.16, e * k); }"; sm.shader = sh; _low.material = sm; add_child(_low)
	joy = Joystick.new(); add_child(joy)
	_hp = Control.new(); _hp.position = Vector2(sa.x, sa.y); _hp.size = Vector2(640, 240); _hp.mouse_filter = Control.MOUSE_FILTER_IGNORE; _hp.draw.connect(_draw_hp); add_child(_hp)
	_zone(_hp, Rect2(0, 16, 600, 210) if Progress.mode == "rua" else Rect2(0, 16, 210, 210), "profile" if Progress.mode == "rua" else "hero")  # chạm chân dung, thanh máu hay XP là mở Hồ sơ, không thành cần di chuyển
	_pause = UiKit.icon_button("", func() -> void: open_screen.emit("settings"), 140); _pause.icon = Data.tex("kit/setting"); _pause.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); _at(_pause, -152 - sa.z, 28 + sa.y, 140, 140); add_child(_pause)
	var gb := PanelContainer.new(); var gs := UiKit.skin("hud_gold", Vector2(80, 0), Vector2(88, 0)); gs.texture_margin_right = 34; gs.content_margin_right = 36; gb.add_theme_stylebox_override("panel", gs); gb.custom_minimum_size = Vector2(204, 78); gb.mouse_filter = Control.MOUSE_FILTER_IGNORE; gb.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT); gb.grow_horizontal = Control.GROW_DIRECTION_BEGIN; _at(gb, -156 - sa.z, 59 + sa.y, 0, 78); add_child(gb)
	_gold = UiKit.label("0", 40, UiKit.CREAM, UiKit.bold, true); gb.add_child(_gold)
	_qbox = PanelContainer.new(); _qbox.add_theme_stylebox_override("panel", UiKit.skin("hud_quest", Vector2(72, 0), Vector2(44, 0))); _qbox.position = Vector2(20 + sa.x, 238 + sa.y); _qbox.size = Vector2(560, 117); _qbox.custom_minimum_size = _qbox.size; _qbox.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_qbox); var qr := UiKit.row(14); _qbox.add_child(qr); _qicon = UiKit.icon("quest", 70); qr.add_child(_qicon); _quest = UiKit.wrap(UiKit.label("", 34, UiKit.CREAM, UiKit.bold)); _quest.size_flags_vertical = Control.SIZE_SHRINK_CENTER; _quest.add_theme_constant_override("line_spacing", -8); qr.add_child(_quest); _qzone = _zone(self, Rect2(_qbox.position, _qbox.size), "quests")
	_skill = Control.new(); _skill.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); _at(_skill, -316 - sa.z, -372 - sa.w, 285, 289); _skill.mouse_filter = Control.MOUSE_FILTER_IGNORE; _skill.draw.connect(_draw_skill); add_child(_skill)
	_slots = Control.new(); _slots.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT); _at(_slots, 362 + sa.x, -214 - sa.w, 400, 124); _slots.mouse_filter = Control.MOUSE_FILTER_IGNORE; _slots.draw.connect(_draw_slots); add_child(_slots)
	_act = UiKit.button("", _on_act, UiKit.AMBER); _act.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM); _act.custom_minimum_size = Vector2(420, 144); _at(_act, -210, -560 - sa.w, 420, 144); _act.visible = false; add_child(_act)
	_toasts = UiKit.col(10); _toasts.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); _at(_toasts, -430, 400 + sa.y, 860, 0); _toasts.custom_minimum_size.x = 860; _toasts.alignment = BoxContainer.ALIGNMENT_BEGIN; add_child(_toasts)
	_boss = Control.new(); _boss.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); _at(_boss, -430, 250 + sa.y, 860, 130); _boss.visible = false; _boss.mouse_filter = Control.MOUSE_FILTER_IGNORE; _boss.draw.connect(_draw_boss); add_child(_boss)
	Progress.wallet_changed.connect(_wallet); Progress.quest_changed.connect(_q); Progress.toast.connect(toast)
	Progress.quest_done.connect(func(q: Dictionary) -> void: toast("Xong nhiệm vụ: %s" % q.text, "check"); Audio.sfx("jingle_mo_khoa", 0.7))
	world.hint.connect(func(t: String) -> void: toast(t, "info")); world.spot_changed.connect(_spot); world.boss_started.connect(func(b: Boss) -> void: _bossref = b; _boss.visible = true; b.health.died.connect(func() -> void: _bossref = null; _boss.visible = false); b.phase_changed.connect(func(_p: int) -> void: toast("Vua Sừng Đá nổi giận: thêm đòn đập đất!", "bolt")))
	world.zone_changed.connect(func(_z: String) -> void: _boss.visible = false; _bossref = null; _spot(""))
	_coach = _new_coach(); _coach.world = world; add_child(_coach); _wallet(); _q()

func _new_coach() -> Coach: return Coach.new()
func _slot_ids() -> Array: return Data.weapons.items.keys()

func _zone(p: Control, r: Rect2, n: String) -> Button:  # vùng chạm trong suốt mở màn hình
	var b := UiKit.icon_button("", func() -> void: open_screen.emit(n), r.size.y); b.position = r.position; b.size = r.size; p.add_child(b)
	return b

func _at(c: Control, x: float, y: float, w: float = 0.0, h: float = 0.0) -> void:
	c.offset_left = x; c.offset_top = y; c.offset_right = x + w; c.offset_bottom = y + h

func _wallet() -> void: _gold.text = str(Progress.have("gold"))

## Bảng chỉ có một việc: việc mà mũi tên đang chỉ. Chưa có chỉ dẫn riêng thì ghi nhiệm vụ và số đếm.
func _q() -> void:
	var q := Progress.quest(); var g: String = world.guide.goal.get("text", ""); var c := int(q.get("count", 1)); var t := "Rừng Sỏi đã yên. Đi săn tiếp nhé!"
	if g != "":
		t = g
	elif not q.is_empty():
		t = String(q.text) + ("  %d/%d" % [int(Progress.s.quests.count), c] if c > 1 else "")
	if t != _quest.text:
		_quest.text = NoRead.t(t); _quest.add_theme_font_size_override("font_size", 38 if t.length() < 20 else 31)
	_qicon.texture = Data.icon("trophy" if q.is_empty() else QuestScreen.icon_of(q))
	_qbox.visible = _bossref == null; _qzone.visible = _qbox.visible

func _spot(k: String) -> void:  # cạnh lều và bàn chế tạo thì tự rèn, chỉ còn trưởng làng là cần bấm
	_act.visible = k == "npc"; _act.text = "Nói chuyện"; _act.icon = Data.icon("chat")  # chu-thiet-yeu

func _on_act() -> void: open_screen.emit("talk")

func toast(t: String, ic: String) -> void:
	while _toasts.get_child_count() >= 3:
		var o := _toasts.get_child(0); _toasts.remove_child(o); o.queue_free()
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.skin("card", Vector2(38, 38), Vector2(26, 14))); p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER; p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r := UiKit.row(16); p.add_child(r); r.add_child(UiKit.icon(ic, 64)); var l := UiKit.label(NoRead.t(t), 36, UiKit.CREAM, UiKit.bold); r.add_child(l)
	if l.get_theme_font("font").get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 36).x > _toast_w:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size.x = _toast_w
	if ic == "warn": p.process_mode = Node.PROCESS_MODE_PAUSABLE  # lỗi ghi bản lưu: màn khác đang che thì đợi đóng màn mới bắt đầu tắt dần
	_toasts.add_child(p); var tw := p.create_tween(); tw.tween_interval(2.4); tw.tween_property(p, "modulate:a", 0.0, 0.3); tw.tween_callback(p.queue_free)

func _text(c: Control, p: Vector2, s: String, w: float, size_: int, col: Color = UiKit.CREAM, f: Font = UiKit.bold) -> void:  # chữ giữa, viền tối để đọc trên mọi nền
	c.draw_string_outline(f, p, s, HORIZONTAL_ALIGNMENT_CENTER, w, size_, 11, Color("#18211e")); c.draw_string(f, p, s, HORIZONTAL_ALIGNMENT_CENTER, w, size_, col)

const N := 1.148  # ảnh concept rộng 941, canvas 1080
func _nr(x0: float, y0: float, x1: float, y1: float) -> Rect2: return Rect2(x0 * N, y0 * N, (x1 - x0) * N, (y1 - y0) * N)

func _fill(r: Rect2, k: float, c: Color, rad: int) -> void:  # ruột thanh: khối màu + dải sáng nửa trên
	if k <= 0.0:
		return
	r.size.x = maxf(rad * 2.0, r.size.x * clampf(k, 0, 1)); _hp.draw_style_box(UiKit.box(c, rad, 0, c, 0), r); _hp.draw_style_box(UiKit.box(c.lightened(0.18), rad, 0, c, 0), Rect2(r.position + Vector2(3, 3), Vector2(r.size.x - 6, r.size.y * 0.42)))

var _xp_show: float = -1.0  # phần thanh đang hiện, chạy dần tới số thật
var _xp_pop: float = 0.0
var _xp_was: Array = []
func _run_xp(dt: float) -> void:  # nhặt kinh nghiệm: thanh nảy cao lên, sáng rồi dịu lại
	var k := clampf(float(Progress.s.xp) / Progress.xp_need(), 0.0, 1.0); var now: Array = [Progress.s.xp, Progress.s.level]
	if _xp_was.is_empty(): _xp_show = k; _xp_was = now
	if now != _xp_was:
		if now[1] != _xp_was[1]: _xp_show = 0.0  # lên cấp: thanh chạy lại từ đầu
		_xp_was = now; _xp_pop = 1.0
	_xp_pop = 0.0 if _xp_pop < 0.01 else _xp_pop * exp(-9.0 * dt); _xp_show = k if absf(k - _xp_show) < 0.002 else lerpf(_xp_show, k, 1.0 - exp(-14.0 * dt))

func _draw_hp() -> void:
	if world.player == null:
		return
	var h := world.player.health; var k := float(h.hp) / h.max_hp; var out := Color("#1c2a22")
	_hp.draw_texture_rect(Data.tex("kit/hud_bars"), _nr(150, 48, 540, 168), false)
	_fill(_nr(192, 68, 518, 99), k, Color("#62b22f") if k > 0.3 else Color("#d8432f"), 16); var xr := _nr(181, 122.5, 513, 149.5); var big := xr.size.y * 0.42 * _xp_pop
	_fill(xr.grow_individual(0, big * 0.5, 0, big * 0.5), _xp_show, Color("#e3a02c").lerp(Color("#fff0b8"), 0.75 * _xp_pop), 6)
	if _xp_pop > 0.02: _hp.draw_circle(Vector2(xr.position.x + xr.size.x * clampf(_xp_show, 0.03, 0.98), xr.get_center().y), xr.size.y * (0.35 + 0.35 * _xp_pop), Color(1, 0.96, 0.78, 0.7 * _xp_pop))  # đốm sáng ở đầu thanh
	_hp.draw_texture_rect(Data.tex("kit/hud_heart"), _nr(176, 60, 228, 106), false); _hp.draw_texture_rect(Data.icon("xp"), _nr(187, 114, 231, 158), false)
	for q: Array in [["%d / %d" % [h.hp, h.max_hp], 246, 96, 36], ["%d / %d" % [int(Progress.s.xp), Progress.xp_need()], 246, 146, 27]]:
		var p := Vector2(q[1], q[2]) * N; _hp.draw_string_outline(UiKit.bold, p, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, q[3], 8, out); _hp.draw_string(UiKit.bold, p, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, q[3], UiKit.CREAM)  # chu-thiet-yeu
	_hp.draw_texture_rect(Data.tex("kit/hud_ring"), _nr(92 - 95, 104.5 - 95, 92 + 95, 104.5 + 95), false); _hp.draw_texture_rect(Data.tex(Progress.avatar_tex() if Progress.mode == "rua" and Progress.s.profile.avatar != "" and Late.full else "art/head_" + (world.player.hero if world and world.player else String(Progress.s.hero))), _nr(92 - 61, 104.5 - 61, 92 + 61, 104.5 + 61), false); _hp.draw_texture_rect(Data.tex("kit/hud_tag"), _nr(78, 158, 120, 207), false)
	_draw_level()

## Số cấp nằm trên viền chân dung, góc phải dưới; số dài thì chữ nhỏ lại để không tràn khỏi huy hiệu.
const LV_AT := Vector2(153, 151)
const LV_R := 34.0
static func level_font(s: String) -> int:
	var fs := 36
	while fs > 16 and UiKit.bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > LV_R * 1.45: fs -= 1
	return fs
func _draw_level() -> void:
	var c := LV_AT * N; var s := str(int(Progress.s.level)); var fs := level_font(s); var w := UiKit.bold.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_hp.draw_circle(c, LV_R + 3.0, Color("#1c1712"), true, -1.0, true); _hp.draw_circle(c, LV_R, Color("#d9a441"), true, -1.0, true); _hp.draw_circle(c, LV_R - 5.0, Color("#16302b"), true, -1.0, true)
	_hp.draw_string(UiKit.bold, c + Vector2(-w * 0.5, fs * 0.36), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UiKit.CREAM)  # chu-thiet-yeu

func _draw_skill() -> void:  # chỉ báo hồi chiêu, kỹ năng tự tung
	if world.player == null:
		return
	var l := world.player.skill_left; var ready := l <= 0.0; var c := Vector2(124.5, 124.5) * N; var k := 1.0 if ready else 1.0 - l / Progress.skill_cd()
	_skill.draw_texture_rect(Data.tex("kit/skill"), Rect2(0, 0, 285, 289), false)
	if Progress.mode == "rua": _skill.draw_circle(c, 80 * N, Color("#24352e")); _skill.draw_texture_rect(Data.icon(Progress.skill_def().icon), Rect2(c - Vector2(72, 72), Vector2(144, 144)), false)
	if k > 0.01:
		_skill.draw_arc(c, 96.5 * N, -PI / 2, -PI / 2 + PI * k, 40, Color("#f5b52e"), 15 * N, true)
	if not ready:
		_skill.draw_circle(c, 82 * N, Color(0.05, 0.08, 0.07, 0.55)); _text(_skill, Vector2(0, c.y + 32), str(ceili(l)), 285, 92, UiKit.CREAM, UiKit.title)

func _draw_slots() -> void:
	if world.player == null:
		return
	var i := 0
	for id: String in _slot_ids():
		var r := Rect2(i * 132, 0, 132, 123); var own: bool = Progress.s.weapons.has(id); i += 1; _slots.draw_texture_rect(Data.tex("kit/slot"), r, false)
		if not own:
			if id != "": _slots.draw_texture_rect(Data.icon("lock"), Rect2(r.position + Vector2(38, 32), Vector2(56, 56)), false, Color(0.75, 0.78, 0.75))
			continue
		_slots.draw_texture_rect(Data.icon(Data.weapon(id).icon), Rect2(r.position + Vector2(33, 13), Vector2(66, 66)), false, Color(1.7, 1.68, 1.62) if id == "pebble" else Color.WHITE)  # đá xám trên nền tối: vẽ sáng lên cho dễ thấy
		var k := clampf(float(world.player.combat.cd.get(id, 0.0)) / Progress.weapon_cd(id), 0, 1)
		if k > 0.02:
			_slots.draw_rect(Rect2(r.position + Vector2(24, 13), Vector2(84, 72 * k)), Color(0.04, 0.07, 0.06, 0.5))
		_text(_slots, r.position + Vector2(0, 108), NoRead.t("Cấp ") + str(int(Progress.s.weapons[id])), 132, 24, UiKit.AMBER)

func _draw_boss() -> void:
	if _bossref == null or not is_instance_valid(_bossref):
		return
	var h := _bossref.health; UiKit.bar(_boss, Rect2(70, 58, 790, 64), float(h.hp) / h.max_hp, "fill_boss"); _boss.draw_line(Vector2(458, 72), Vector2(458, 108), UiKit.CREAM, 5); _boss.draw_texture_rect(Data.icon("boss"), Rect2(0, 10, 124, 124), false); _text(_boss, Vector2(110, 48), NoRead.t(_bossref.def.name), 700, 46, UiKit.AMBER, UiKit.title)

func _process(_dt: float) -> void:
	if world.player == null:
		return
	var v := joy.value
	if v == Vector2.ZERO:  # bàn phím để thử trên máy tính
		v = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
		if v == Vector2.ZERO:
			v = Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))).limit_length()
	world.player.move_input = v
	var h := world.player.health; var k := float(h.hp) / h.max_hp
	(_low.material as ShaderMaterial).set_shader_parameter("k", 0.0 if k > 0.3 else 0.55 + 0.2 * sin(Time.get_ticks_msec() * 0.006))
	_run_xp(get_process_delta_time()); _paint(_hp, [h.hp, h.max_hp, Progress.s.xp, Progress.s.level, world.player.hero, Progress.s.profile.avatar, Late.full, _xp_show, _xp_pop]); var sl := world.player.skill_left; _paint(_skill, [ceili(sl), roundi(sl / Progress.skill_cd() * 140.0), Progress.skill_id(), world.player.hero])
	var cd: Array = [Progress.s.weapons.size()]
	for id: String in _slot_ids():
		if Progress.s.weapons.has(id): cd.append([id, Progress.s.weapons[id], roundi(float(world.player.combat.cd.get(id, 0.0)) / Progress.weapon_cd(id) * 48.0)])
	_paint(_slots, cd)
	if _boss.visible and _bossref and is_instance_valid(_bossref): _paint(_boss, [_bossref.health.hp, _bossref.get_instance_id()])
	_qt -= _dt
	if _qt <= 0.0: _qt = 0.12; _q()
	joy.hint = _coach._step != 0

var _qt: float = 0.0
var _was: Dictionary = {}
func _paint(c: Control, now: Array) -> void:  # chỉ vẽ lại khi thứ đang hiện thật sự đổi
	if _was.get(c) != now: _was[c] = now; c.queue_redraw()

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_SPACE:
		world.player.use_skill()

func _input(e: InputEvent) -> void:  # một ngón đặt đâu cũng chạy được, trừ khi chạm đúng nút
	if get_tree().paused:
		joy.release()
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			if joy.finger < 0 and not _on_button(e.position):
				joy.press(e.index, e.position)
		elif e.index == joy.finger:
			joy.release()
	elif e is InputEventScreenDrag and e.index == joy.finger:
		joy.drag(e.position)

func _on_button(p: Vector2) -> bool:
	return find_children("*", "Button", true, false).any(func(b: Button) -> bool: return b.is_visible_in_tree() and b.get_global_rect().has_point(p))
