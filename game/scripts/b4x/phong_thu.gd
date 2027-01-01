class_name PhongThu
extends Node
## Phòng thử đòn đánh trên bản web: thêm ?phongthu=1 vào địa chỉ (máy bàn: -- phongthu=1). Sân nhỏ, vài con bia gục rồi hồi lại,
## ba nút to đổi Ná, Lao, tung kỹ năng. Đi lại bằng cần như thường; Ná chạy đà thì ra đòn mạnh, Lao đứng yên thì ném nặng.
## Chạy trên bản lưu riêng, dựng mới mỗi lần mở: không đọc, không ghi bản lưu thật.
const AT := Vector3(12, 0, 24)
const BIA := [["rock_lizard", Vector3(-2.2, 0, -4.4), 90], ["wild_boar", Vector3(0.4, 0, -5.2), 260], ["rock_lizard", Vector3(2.6, 0, -4.0), 90], ["rock_lizard", Vector3(-0.6, 0, -6.6), 60]]
const HOI := 1.8  # bia gục chừng này giây thì mọc lại
var g: TurtleMain
var tw: TurtleWorld
var _bia: Array = [null, null, null, null]
var _cho: Array = [0.0, 0.0, 0.0, 0.0]
var _san := false

static func on() -> bool:
	if OS.get_cmdline_user_args().has("phongthu=1"): return true
	return OS.has_feature("web") and int(JavaScriptBridge.eval("new URLSearchParams(location.search).get('phongthu')|0")) == 1

static func open(tree: SceneTree) -> void:  # gọi từ màn mở game trước khi nạp bản lưu
	_luu_rieng(); Late.start(tree); WaitScreen.open.call_deferred(tree, "res://scripts/b4x/phong_thu.tscn")

static func _luu_rieng() -> void:
	Progress.set_mode("rua"); Progress.store = SaveStore.new("user://phong_thu.json"); Progress.s = SaveStore.fresh(); B4x.begin(Progress.s)
	var s: Dictionary = Progress.s
	s.tutorial = 2; s.stats.kills = 9; s.claimed["tip:dodge"] = true; s.rua.day = 3; s.level = 4; s.rua.build["bench"] = {"lv": 1, "paid": {}, "broken": false}; s.weapons["spear"] = 1; Progress._fit()
	for f: String in ["tip:dusk", "tip:night", "tip:give", "tip:down", "tip:chop", "tip:teal", "tip:red", "tip:bell"]: s.rua.flags[f] = true

func _ready() -> void:
	process_priority = 100; _luu_rieng()
	var bat: Dictionary = (Data.b4x.on as Dictionary).duplicate()
	for k: String in ["story", "terrain", "journey", "hud", "quiet"]: bat[k] = false
	Data.b4x["on"] = bat
	g = TurtleMain.new(); add_child(g); tw = g.tw
	await _doi(0.6); _dong(); tw.leave(); await _doi(1.6); _dong()
	tw.player.health.immune = true; tw.player.global_position = AT; tw.player.reset_physics_interpolation(); tw._snap_cam(); tw.guide.visible = false
	Traits.st()["own"] = ["da_chay"]; Traits.st()["on"] = ["da_chay"]
	_cam("sling"); _nut(); _san = true

func _doi(s: float) -> void: await get_tree().create_timer(s, true).timeout
func _dong() -> void:
	var k := 0
	while g.open and k < 20: k += 1; g.open.close()

func _cam(id: String) -> void:  # cầm đúng một món
	Progress.s.weapons = {id: 1}; Progress.s.load = {"stone": id, "b1": "", "b2": ""}; Progress.s.equipped = [id]; Progress._fit(); Progress.weapons_changed.emit(); tw.player.combat.cd = {}; Stance.reset()

func _nut() -> void:
	var cl := CanvasLayer.new(); cl.layer = 50; add_child(cl)
	var h := HBoxContainer.new(); h.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); h.offset_left = 16; h.offset_right = -16; h.offset_top = 215; h.offset_bottom = 325; h.add_theme_constant_override("separation", 12); cl.add_child(h)
	for q: Array in [["Ná", _cam.bind("sling")], ["Lao", _cam.bind("spear")], ["Kỹ năng", _tung]]:
		var b := UiKit.button(q[0], q[1], UiKit.AMBER); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.custom_minimum_size = Vector2(0, 110); b.focus_mode = Control.FOCUS_NONE; b.add_theme_font_size_override("font_size", 34); h.add_child(b)

func _tung() -> void:
	tw.player.skill_left = 0.0
	if tw.player.use_skill(): tw.player.skill_left = 1.5

func _process(dt: float) -> void:
	if not _san: return
	tw.cyc.left = 9999.0; tw.player.skill_left = maxf(tw.player.skill_left, 1.0)  # kỹ năng chỉ tung khi bấm nút
	tw._clusters.clear()
	for e: Enemy in tw.enemies.duplicate():
		if not _bia.has(e): tw.enemies.erase(e); e.queue_free()
	for i in BIA.size():
		var e: Variant = _bia[i]
		if is_instance_valid(e) and not (e as Enemy).health.dead:
			(e as Enemy)._stun = maxf((e as Enemy)._stun, 5.0)  # bia đứng yên, vẫn giật lùi khi trúng
			if (e as Enemy).flat_dist(AT + BIA[i][1]) > 3.0: (e as Enemy).global_position = (e as Enemy).global_position.move_toward(AT + BIA[i][1], dt * 3.0)
			continue
		_cho[i] = float(_cho[i]) - dt
		if _cho[i] > 0.0: continue
		_cho[i] = HOI; var o: Vector3 = BIA[i][1]; var n := tw.spawn(BIA[i][0], AT + o); n.health.max_hp = BIA[i][2]; n.health.hp = BIA[i][2]; n._stun = 9.0; n._yaw = atan2(-o.x, -o.z); _bia[i] = n
