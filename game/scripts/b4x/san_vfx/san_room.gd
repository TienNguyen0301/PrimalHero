class_name VfxSan
extends Node
## Sân giao tranh VFX dựng trên TurtleMain thật (như PhongThu): hero đi tự do bằng cần, chọn vũ khí, thả quái, tung kỹ năng, chạy bài T1..T9.
const AT := Vector3(12, 0, 24)
const QUAI := [["rock_lizard", "Thằn lằn"], ["baby_lizard", "Thằn lằn con"], ["wild_boar", "Lợn rừng"], ["wild_monkey", "Khỉ ném đá"], ["giap", "Lợn giáp đá"], ["stone_rhino", "Tê giác (to)"], ["stonehorn_king", "TRÙM"]]
const SO := [1, 5, 12, 30]
const VK := {"sling": "Ná", "spear": "Lao", "bow": "Cung", "xbow": "Nỏ", "rang": "Boomerang", "blow": "Ống thổi"}
const LV := [1, 31, 71]
var g: TurtleMain
var tw: TurtleWorld
var foes: Array[Enemy] = []
var san: bool = false
var still: bool = true
var bat_tu: bool = true
var running: String = ""
var drive := Vector2.ZERO    # bài tự điều khiển hero
var driving: bool = false
var frames: Array[float] = []
var _last_us: int = 0
var _fam: int = 0
var _bac: int = 0
var _quai: int = 0
var _so: int = 1
var _kn: int = 0
var _dem: bool = false
var _btn: Dictionary = {}
var _stat: Label
var _out: Label
var _panel: Control
var _tick: int = 0

func _ready() -> void:
	process_priority = 100
	if Progress.store == null or Progress.store.path != SanVfx.SAVE: SanVfx.own_save()
	var bat: Dictionary = (Data.b4x.on as Dictionary).duplicate()
	for k: String in ["story", "terrain", "journey", "hud", "quiet"]: bat[k] = false
	bat.juice = true; Data.b4x["on"] = bat; Juice.khong_man = true
	g = TurtleMain.new(); add_child(g); tw = g.tw
	await wait(0.6); close(); tw.leave(); await wait(1.6); close()
	tw.player.health.immune = true; tw.guide.visible = false
	Traits.st()["own"] = ["da_chay"]; Traits.st()["on"] = ["da_chay"]
	home(); weapon("sling", 1); _ui(); san = true
	var k := SanVfx.arg("kich")
	if k != "": _kich(k)

func _exit_tree() -> void: Engine.time_scale = 1.0

# ---------------- đồ nghề dùng chung cho nút và bài thử ----------------
func wait(s: float) -> void: await get_tree().create_timer(s, true).timeout
func close() -> void:
	var k := 0
	while g.open and k < 20: k += 1; g.open.close()
func home() -> void:
	tw.player.global_position = AT; tw.player.velocity = Vector3.ZERO; tw.player.reset_physics_interpolation(); tw._snap_cam()
func weapon(fam: String, lv: int) -> void:
	Progress.s.weapons = {fam: lv}; Progress.s.load = {"stone": fam, "b1": "", "b2": ""}; Progress.s.equipped = [fam]; Progress._fit(); Progress.weapons_changed.emit(); tw.player.combat.cd = {}; Stance.reset()
func auto_hit(on_: bool) -> void:  # hero tự đánh
	tw.player.combat.set_physics_process(on_)
	if not on_: tw.player.combat.cancel()

## kind "giap" là lợn rừng mang hai lớp giáp đá. dung: đứng yên làm bia.
func put(kind: String, p: Vector3, dung: bool = true, hp: int = 0) -> Enemy:
	var e: Enemy
	if kind == "stonehorn_king":
		var b := Boss.new(); b.setup(kind, tw, p); tw.root.add_child(b); tw.enemies.append(b); e = b
		if not dung: b.start()
	else:
		e = tw.spawn("wild_boar" if kind == "giap" else kind, p)
		if kind == "giap": e.give_rock(2)
	if hp > 0: e.health.max_hp = hp; e.health.hp = hp
	e.set_meta("dung", dung); var d := tw.player.global_position - p; e._yaw = atan2(d.x, d.z); foes.append(e)
	if not dung: e.alert()
	return e
func drop(kind: String, n: int) -> void:  # thả n con thành vòng quanh hero
	for i in n:
		var a := TAU * i / n - PI * 0.5 + (0.0 if n > 1 else 0.001); var r := 4.2 + 1.3 * float(i / 10) + (1.5 if kind == "stonehorn_king" else 0.0)
		put(kind, tw.inside(tw.player.global_position + Vector3(cos(a), 0, sin(a)) * r), still, 0 if not still else 400)
func clear() -> void:  # dọn sạch quái, đạn, vùng báo, kỹ năng, khói, lớp hiệu ứng
	for e in foes:
		if is_instance_valid(e): tw.enemies.erase(e); e.queue_free()
	foes.clear(); tw._clear_enemies(); tw._clusters.clear()
	for n: Node in get_tree().get_nodes_in_group("skill_fx"): n.queue_free()
	for n: Node in tw.get_children():
		if n is Cloud or n is FxLayer or n is FxImpact or n is FxSheet or n is FxBlastPool: n.queue_free()
	for k: String in ["fx_layer", "fx_impact", "fx_sheet", "fx_blast"]:
		if tw.has_meta(k): tw.remove_meta(k)
func cast(sid: String) -> void: SkillFx.cast(tw, sid)
func skill_ids() -> Array: return Data.skills.items.keys()
func mood(night: bool) -> void: _dem = night; tw.mood("night" if night else "day")

func fps() -> Vector2:  # x: trung bình, y: 1% thấp (theo giờ máy)
	if frames.is_empty(): return Vector2.ZERO
	var s := frames.duplicate(); s.sort(); var sum := 0.0
	for x: float in s: sum += x
	var n := maxi(1, s.size() / 100); var low := 0.0
	for i in n: low += s[s.size() - 1 - i]
	return Vector2(s.size() / maxf(sum, 0.0001), n / maxf(low, 0.0001))

# ---------------- vòng lặp ----------------
func _process(dt: float) -> void:
	var now := Time.get_ticks_usec()
	if _last_us > 0:
		frames.append((now - _last_us) / 1000000.0)
		if frames.size() > 1200: frames.pop_front()
	_last_us = now
	if not san: return
	close()
	tw.cyc.left = 9999.0; tw.player.skill_left = maxf(tw.player.skill_left, 1.0)  # kỹ năng chỉ tung khi bấm
	tw.player.health.immune = bat_tu
	for c: Node in g.hud.get_children():  # chỉ giữ cần điều khiển: thanh máu, ví, hàng nút dưới che mất sân thử
		if c != g.hud.joy and c is CanvasItem: (c as CanvasItem).visible = false
	if not bat_tu and tw.player.health.dead: tw.player.health.dead = false; tw.player.health.hp = tw.player.health.max_hp; bat_tu = true; _label()
	if driving: tw.player.move_input = drive
	g.hud._loot.clear(); tw._clusters.clear()
	for e: Enemy in tw.enemies.duplicate():
		if not foes.has(e): tw.enemies.erase(e); e.queue_free()
	foes = foes.filter(func(x: Variant) -> bool: return is_instance_valid(x))  # không erase vật đã huỷ khỏi mảng có kiểu: Godot báo lỗi
	for e in foes:
		if bool(e.get_meta("dung", false)) and not e.health.dead: e._stun = maxf(e._stun, 5.0)
	_tick += 1
	if _tick % 15 == 0 and _stat:
		var f := fps()
		_stat.text = "fps %.0f · 1%% thấp %.0f · lượt vẽ %d · hạt %d · node %d · quái %d · mức %d" % [f.x, f.y, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), SanVfx.particles(tw), Performance.get_monitor(Performance.OBJECT_NODE_COUNT), foes.size(), FxTier.level]

# ---------------- giao diện ----------------
func _ui() -> void:
	var cl := CanvasLayer.new(); cl.layer = 50; add_child(cl)
	var root := Control.new(); root.theme = UiKit.theme(); root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(root)
	var col := UiKit.col(6); col.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); col.offset_left = 10; col.offset_right = -10; col.offset_top = 16; root.add_child(col)
	_stat = UiKit.label("", 24, UiKit.CREAM, null, true); _out = UiKit.label("", 26, UiKit.AMBER, null, true); _out.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; _out.custom_minimum_size.x = 1000
	for l: Label in [_stat, _out]: l.add_theme_color_override("font_outline_color", Color.BLACK); l.add_theme_constant_override("outline_size", 8); col.add_child(l)
	var h0 := HBoxContainer.new(); col.add_child(h0)
	var tg := SanVfx.btn("Ẩn/hiện bảng", func() -> void: _panel.visible = not _panel.visible, UiKit.AMBER, 28, 80); h0.add_child(tg)
	var ky := SanVfx.btn("Tung kỹ năng", func() -> void: cast(skill_ids()[_kn]), UiKit.AMBER, 28, 80); h0.add_child(ky)
	_panel = UiKit.col(6); col.add_child(_panel)
	var rows: Array = [
		[["vk", func() -> void: _fam = (_fam + 1) % Data.weapons.fam_order.size(); _equip()], ["bac", func() -> void: _bac = (_bac + 1) % LV.size(); _equip()], ["kn", func() -> void: _kn = (_kn + 1) % skill_ids().size()]],
		[["quai", func() -> void: _quai = (_quai + 1) % QUAI.size()], ["so", func() -> void: _so = (_so + 1) % SO.size()], ["tha", func() -> void: drop(QUAI[_quai][0], 1 if QUAI[_quai][0] == "stonehorn_king" else SO[_so])]],
		[["don", clear], ["ai", func() -> void: still = not still; _retarget()], ["bt", func() -> void: bat_tu = not bat_tu]],
		[["dan", burst_all], ["dem", func() -> void: mood(not _dem)], ["cham", func() -> void: Engine.time_scale = 0.25 if Engine.time_scale == 1.0 else 1.0]],
		[["q", func() -> void: FxTier.force((FxTier.level + 1) % 3)], ["tai", overload], ["do", func() -> void: frames.clear()]],
	]
	for row: Array in rows:
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 6); _panel.add_child(h)
		for q: Array in row:
			var cb: Callable = q[1]
			var b := SanVfx.btn("", func() -> void: cb.call(); _label(), UiKit.MOSS, 27, 82); h.add_child(b); _btn[q[0]] = b
	var grid := GridContainer.new(); grid.columns = 5; grid.add_theme_constant_override("h_separation", 6); grid.add_theme_constant_override("v_separation", 6); _panel.add_child(grid)
	for id: String in VfxBai.TEN:
		grid.add_child(SanVfx.btn(id + " " + String(VfxBai.TEN[id]), func() -> void: run(id), UiKit.MOSS, 24, 78))
	grid.add_child(SanVfx.btn("Về giữa", home, UiKit.MOSS, 24, 78))
	_label()

func _label() -> void:
	var t := {"vk": "Vũ khí: " + String(VK.get(Data.weapons.fam_order[_fam], Data.weapons.fam_order[_fam])), "bac": "Bậc %d" % [1, 4, 8][_bac], "kn": String(Data.skills.items[skill_ids()[_kn]].name),
		"quai": String(QUAI[_quai][1]), "so": "Số: %d" % SO[_so], "tha": "Thả quái", "don": "Dọn sân", "ai": "Quái: " + ("đứng yên" if still else "đánh thật"), "bt": "Bất tử: " + ("bật" if bat_tu else "tắt"),
		"dan": "Tung dồn", "dem": "Đêm" if _dem else "Ngày", "cham": "Chậm 0,25: " + ("bật" if Engine.time_scale < 1.0 else "tắt"), "q": "Mức %d" % FxTier.level, "tai": "Ép giảm tải", "do": "Đo lại fps"}
	for k: String in t: (_btn[k] as Button).text = t[k]

func _equip() -> void: weapon(Data.weapons.fam_order[_fam], LV[_bac])
func _retarget() -> void:
	for e in foes:
		if is_instance_valid(e):
			e.set_meta("dung", still)
			if not still:
				e._stun = 0.0; e.alert()
				if e is Boss and not (e as Boss).active: (e as Boss).start()
func overload() -> void:  # giả máy chậm 3,5 giây cho FxTier tự hạ một mức, đúng đường hạ thật
	FxTier.forced = false
	for i in 40: FxTier.watch(0.1)
func burst_all() -> void:
	for sid: String in skill_ids(): cast(sid); await wait(0.35)

# ---------------- bài thử ----------------
func run(id: String) -> Dictionary:
	if running != "": return {}
	running = id; _out_text("Đang chạy %s..." % id); var was := _panel != null and _panel.visible
	if was: _panel.visible = false
	var r: Dictionary = await VfxBai.chay(self, id)
	driving = false; tw.player.move_input = Vector2.ZERO; running = ""
	if was: _panel.visible = true
	var kq := "ĐẠT" if r.ok == true else ("HỎNG" if r.ok == false else "CHỈ ĐO")
	print("SAN %s | %s | %s" % [id, kq, r.text]); _out_text("%s %s: %s" % [id, kq, r.text]); _label()
	return r
func _out_text(s: String) -> void:
	if _out: _out.text = s

func _kich(k: String) -> void:  # không người: kich=T1..T9, all, hoặc "dao" (chỉ thả quái cho đánh)
	var secs := float(SanVfx.arg("quay")); var ra := SanVfx.arg("ra")
	var done := [false]; var go := func() -> void:
		for id: String in (VfxBai.TEN.keys() if k == "all" else [k]):
			if VfxBai.TEN.has(id): await run(id)
			else: still = false; drop("rock_lizard", 5); drop("wild_boar", 2); await wait(2.0); burst_all(); await wait(4.0); print("SAN %s | CHỈ ĐO | quái %d, hạt %d" % [id, foes.size(), SanVfx.particles(tw)])
		done[0] = true
	if SanVfx.arg("an") == "1": _panel.visible = false
	go.call()
	var t := 0.0; var shot := 0.5; var c := 0
	while not done[0] or t < secs:
		await get_tree().process_frame; t += get_process_delta_time()
		if ra != "" and t >= shot:
			shot += float(SanVfx.arg("buoc")) if SanVfx.arg("buoc") != "" else 1.0; await RenderingServer.frame_post_draw; DirAccess.make_dir_recursive_absolute(ra); get_viewport().get_texture().get_image().save_jpg("%s/san_%s_%02d.jpg" % [ra, k, c], 0.9); c += 1
	get_tree().quit()
