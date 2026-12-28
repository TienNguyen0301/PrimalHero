class_name ProfileScreen
extends Screen
## Hồ sơ người chơi, mở từ chân dung góc trái: tên, ảnh đại diện, cấp, kinh nghiệm, lực chiến, chỉ số và thành tích. Đổi tên, đổi ảnh ngay trong thẻ.
const MAX := 14
## Ảnh đại diện: mã, tên, điều kiện mở. skin = mở cùng skin, flag = cờ trong bản lưu, trống = có sẵn.
const AVA := [["roc", "Róc"], ["turtle", "Cụ Rùa"], ["chief", "Trưởng làng"], ["pet", "Khỉ con"], ["gam", "Gầm"], ["veo", "Vèo"],
	["bup", "Bụp", "flag", "bup", "Cứu được Bụp"], ["meo", "Mèo", "flag", "meo", "Cứu được Mèo"],
	["skin_forest", "", "skin", "forest"], ["skin_fire", "", "skin", "fire"], ["skin_ice", "", "skin", "ice"], ["skin_gold", "", "skin", "gold"], ["skin_night", "", "skin", "night"], ["skin_sakura", "", "skin", "sakura"], ["skin_jade", "", "skin", "jade"],
	["boss", "Vua Sừng Đá", "flag", "won", "Hạ Vua Sừng Đá"], ["thach", "Thạch Vương", "flag", "won2", "Hạ Thạch Vương"], ["gum", "Gùm", "flag", "won3", "Hạ Gùm"], ["hoagam", "Hoả Gầm", "flag", "won4", "Hạ Hoả Gầm"]]
var view: String = "main"  # main, ava, name
var _edit: LineEdit
var _dom: bool = false  # trên web gõ vào ô của trình duyệt: bàn phím điện thoại và bộ gõ tiếng Việt mới chạy đúng
var _say: Label
var _t: float = 0.0

static func opened(a: Array) -> bool:
	if a.size() < 4 or a[0] == Progress.s.profile.avatar: return true
	return Progress.skin_open(a[3]) if a[2] == "skin" else bool(Progress.s.rua.flags.get(a[3], false))
static func need(a: Array) -> String: return a[4] if a.size() > 4 else String(Data.skins.items[a[3]].need)
static func clean(t: String) -> String:  # bỏ ký tự lạ và khoảng trắng thừa, cắt còn MAX chữ
	var o := ""
	for c in t: o += c if c.unicode_at(0) >= 32 and c.unicode_at(0) != 127 else " "
	while o.contains("  "): o = o.replace("  ", " ")
	return o.strip_edges().left(MAX).strip_edges()

func build() -> void:
	_drop(); _edit = null; _say = null
	match view:
		"ava": _ava()
		"name": _name()
		_: _main()

func _head(t: String) -> void:  # khung thẻ với ảnh đại diện nhô lên mép trên và nút đóng
	frame(t, "", false, "none"); var w := panel.size.x
	var c := Control.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.position = Vector2(w * 0.5 - 118, -40); c.size = Vector2(236, 236); panel.add_child(c)
	c.draw.connect(func() -> void: c.draw_texture_rect(Data.tex("kit/hud_ring"), Rect2(-31, -31, 298, 298), false); c.draw_texture_rect(Data.tex(Progress.avatar_tex()), Rect2(22, 22, 192, 192), false))
	pop_x(_back_or_close)

func _back_or_close() -> void:
	if view == "main": close()
	else: _go("main")
func _go(v: String) -> void: view = v; rebuild()

func _main() -> void:
	frame_duo("profile"); var lv := int(Progress.s.level); var need_xp := Progress.xp_need()
	var p := card(false, 24); body.add_child(p); var pr := UiKit.row(26); p.add_child(pr); var c0 := Control.new(); c0.custom_minimum_size = Vector2(216, 216); c0.mouse_filter = Control.MOUSE_FILTER_IGNORE; pr.add_child(c0)
	c0.draw.connect(func() -> void: c0.draw_texture_rect(Data.tex("kit/hud_ring"), Rect2(-22, -22, 260, 260), false); c0.draw_texture_rect(Data.tex(Progress.avatar_tex()), Rect2(25, 25, 166, 166), false))
	var v := UiKit.col(12); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; pr.add_child(v); v.add_child(UiKit.one(Progress.s.profile.name, 60, 600, UiKit.CREAM, UiKit.title, false)); var r := UiKit.row(16); v.add_child(r)
	r.add_child(UiKit.label("Cấp %d" % lv, 42, UiKit.CREAM, UiKit.title)); r.add_child(UiKit.gap()); r.add_child(UiKit.icon("xp", 48)); r.add_child(UiKit.label("%d / %d" % [int(Progress.s.xp), need_xp], 32, UiKit.SOFT, UiKit.bold))
	var b := Control.new(); b.custom_minimum_size.y = 34; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; v.add_child(b)
	b.draw.connect(func() -> void:
		b.draw_style_box(UiKit.box(UiKit.INK, 17), Rect2(Vector2.ZERO, b.size)); var k := clampf(float(Progress.s.xp) / need_xp, 0.0, 1.0)
		if k > 0.0: b.draw_style_box(UiKit.box(Color("#e3a02c"), 13), Rect2(4, 4, maxf(26.0, (b.size.x - 8) * k), 26)))
	var q := card(false, 24); body.add_child(q); var qr := UiKit.row(20); q.add_child(qr); qr.add_child(UiKit.icon("hero", 92)); qr.add_child(UiKit.label("Lực chiến", 42, UiKit.CREAM, UiKit.bold)); qr.add_child(UiKit.gap()); qr.add_child(UiKit.outlined(UiKit.label(str(Progress.power()), 72, UiKit.AMBER, UiKit.title), 12))
	var f: Dictionary = Progress.s.rua.flags; var g := GridContainer.new(); g.columns = 3; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 14); body.add_child(g)
	for k: Array in [["heart", str(Progress.max_hp()), "Máu"], ["shield", str(int(Progress.armor())), "Giáp"], ["target", "%d%%" % roundi(Progress.crit() * 100), "Chí mạng"],
			["flag", str(Tribe.day()), "Ngày"], ["camp", str(int(Progress.s.rua.nights)), "Đêm giữ được"], ["paw", TurtleHud._short(int(Progress.s.stats.kills)), "Quái đã hạ"],
			["trophy", "%d / 5" % range(1, 6).filter(func(n: int) -> bool: return f.has(Tribe.won_flag(n))).size(), "Trùm đã hạ"], ["village", str(Tribe.people().size()), "Dân đã cứu"], ["bag", "%d / %d" % [Progress.s.weapons.size(), Data.weapons.fam_order.size()], "Vũ khí"]]:
		var c := card(false, 16); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; g.add_child(c); var cr := UiKit.row(12); c.add_child(cr); cr.add_child(UiKit.icon(k[0], 70)); var cv := UiKit.col(-4); cv.alignment = BoxContainer.ALIGNMENT_CENTER; cr.add_child(cv); cv.add_child(UiKit.label(k[1], 40, UiKit.CREAM, UiKit.bold)); cv.add_child(UiKit.label(k[2], 27, UiKit.SOFT))
	var br := UiKit.row(20); body.add_child(br)
	for k: Array in [["Đổi tên", "name"], ["Đổi ảnh", "ava"]]: var n := UiKit.button(k[0], _go.bind(k[1])); n.size_flags_horizontal = Control.SIZE_EXPAND_FILL; br.add_child(n)

func _ava() -> void:
	_head("Chọn ảnh"); var g := GridContainer.new(); g.columns = 5; g.add_theme_constant_override("h_separation", 14); g.add_theme_constant_override("v_separation", 14); body.add_child(g); var cur := Progress.avatar_id()
	for a: Array in AVA:
		var ok := opened(a); var on: bool = a[0] == cur; var nm: String = a[1] if a[1] != "" else String(Data.skins.items[a[3]].name)
		var b := UiKit.card_button(on, _pick.bind(a, nm), 176); b.name = "ava_" + a[0]; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; g.add_child(b)
		var i := UiKit.image("art/ava_" + a[0], Vector2(148, 148)); i.set_anchors_and_offsets_preset(Control.PRESET_CENTER); i.offset_left = -74; i.offset_right = 74; i.offset_top = -74; i.offset_bottom = 74; b.add_child(i)
		if not ok: i.modulate = Color(0.34, 0.38, 0.37)
		if on or not ok: var m := UiKit.icon("check" if on else "lock", 52); m.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT); m.offset_left = -58; m.offset_top = -58; m.offset_right = -6; m.offset_bottom = -6; b.add_child(m)
	_say = UiKit.wrap(UiKit.label("Chạm để đổi ảnh. Ảnh có khóa thì chạm để xem cách mở.", 32, UiKit.SOFT, null, true)); body.add_child(_say); body.add_child(UiKit.button("Xong", _go.bind("main")))

func _pick(a: Array, nm: String) -> void:
	if not opened(a): _say.text = "%s: %s" % [nm, need(a)]; _say.add_theme_color_override("font_color", UiKit.AMBER); Audio.sfx("ui_khong_duoc", 0.7); return
	Progress.s.profile.avatar = a[0]; Progress.save(); Audio.sfx("len_do", 0.8, 0.0); rebuild()

func _name() -> void:
	_head("Đổi tên"); _edit = LineEdit.new(); _edit.max_length = MAX; _edit.text = Progress.s.profile.name; _edit.custom_minimum_size.y = 132; _edit.alignment = HORIZONTAL_ALIGNMENT_CENTER; _edit.select_all_on_focus = true
	_edit.add_theme_font_override("font", UiKit.bold); _edit.add_theme_font_size_override("font_size", 50); _edit.add_theme_color_override("font_color", UiKit.CREAM)
	for k: String in ["normal", "focus", "read_only"]: _edit.add_theme_stylebox_override(k, UiKit.box(UiKit.INK, 26, 4, UiKit.AMBER.darkened(0.25), 20))
	body.add_child(_edit); _say = UiKit.wrap(UiKit.label("Từ 2 đến %d chữ, gõ có dấu được." % MAX, 32, UiKit.SOFT, null, true)); body.add_child(_say)
	var r := UiKit.row(20); body.add_child(r); var n := UiKit.button("Hủy", _go.bind("main")); var y := UiKit.button("Lưu", _save_name, UiKit.AMBER)
	for b: Button in [n, y]: b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; r.add_child(b)
	_edit.text_submitted.connect(func(_x: String) -> void: _save_name())
	if OS.has_feature("web"): _dom = true; _edit.editable = false; _edit.text = ""; _edit.focus_mode = Control.FOCUS_NONE
	else: _edit.grab_focus.call_deferred()

func _save_name() -> void:
	if _dom: _edit.text = str(JavaScriptBridge.eval("window.oTen?oTen.value:''"))
	var t := clean(_edit.text)
	if t.length() < 2:
		if _dom: _edit.text = ""
		_say.text = "Tên cần ít nhất 2 chữ."; _say.add_theme_color_override("font_color", Color("#ff9a8c")); Audio.sfx("ui_khong_duoc", 0.7); return
	Progress.s.profile.name = t; Progress.save(); Audio.sfx("len_do", 0.8, 0.0); _go("main")

## Đặt ô nhập của trình duyệt đè đúng lên ô trong game; bám theo khi khung thẻ xê dịch hay xoay máy.
func _process(dt: float) -> void:
	if not _dom or _edit == null: return
	_t -= dt
	if _t > 0.0: return
	_t = 0.1
	var tr := get_viewport().get_final_transform() * _edit.get_global_transform_with_canvas(); var a := tr * Vector2.ZERO; var b := tr * _edit.size; var win := Vector2(DisplayServer.window_get_size()); var k: float = tr.get_scale().y
	var js := "(function(){var n=window.oTen;if(!n){n=window.oTen=document.createElement('input');n.type='text';n.id='o-ten';n.maxLength=%d;n.autocomplete='off';n.spellcheck=false;n.enterKeyHint='done';n.setAttribute('aria-label','Tên người chơi');n.value=%s;n.style.cssText='position:fixed;z-index:50;box-sizing:border-box;margin:0;padding:0 8px;border:0;outline:0;background:transparent;color:#F6EBD6;text-align:center;font-weight:700;font-family:system-ui,sans-serif;touch-action:auto;user-select:text;-webkit-user-select:text';n.onkeydown=function(e){e.stopPropagation();if(e.key==='Enter'&&!e.isComposing)window.tenXong=1};window.tenXong=0;document.body.appendChild(n);n.focus();n.select()}var r=document.getElementById('canvas').getBoundingClientRect();n.style.left=(r.left+r.width*%f)+'px';n.style.top=(r.top+r.height*%f)+'px';n.style.width=(r.width*%f)+'px';n.style.height=(r.height*%f)+'px';n.style.fontSize=Math.max(16,r.height*%f)+'px';var x=window.tenXong|0;window.tenXong=0;return x})()" % [MAX, JSON.stringify(String(Progress.s.profile.name)), a.x / win.x, a.y / win.y, (b.x - a.x) / win.x, (b.y - a.y) / win.y, 50.0 * k / win.y]
	if int(JavaScriptBridge.eval(js)) == 1: _save_name()

func _drop() -> void:  # gỡ ô nhập của trình duyệt, trả bàn phím về cho game
	if not _dom: return
	_dom = false; JavaScriptBridge.eval("if(window.oTen){oTen.remove();window.oTen=null;document.getElementById('canvas').focus()}")
func _exit_tree() -> void: _drop()
func close() -> void: _drop(); super()
