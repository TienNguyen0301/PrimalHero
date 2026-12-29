class_name GameMain
extends Node
## Ghép World + HUD + màn hình phủ. UI hiển thị trạng thái, không tự sửa kinh tế.
var world: World
var hud: Hud
var ui: CanvasLayer
var fade: ColorRect
var open: Screen
var _q: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	world = _new_world(); world.process_mode = Node.PROCESS_MODE_PAUSABLE; add_child(world)
	ui = CanvasLayer.new(); add_child(ui); hud = _new_hud(); hud.world = world; ui.add_child(hud)
	fade = ColorRect.new(); fade.color = UiKit.BG; fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; var top := CanvasLayer.new(); top.layer = 10; add_child(top); top.add_child(fade)
	world.fade_request.connect(_fade); hud.open_screen.connect(show_screen)
	Progress.level_up.connect(func(_l: int) -> void: Audio.sfx("jingle_len_cap", 0.8); _try_level.call_deferred())
	_begin(); _open_up()
	if Progress.load_source == "backup":
		hud.toast("File lưu bị lỗi, đã dùng bản sao lưu.", "shield")
	elif Progress.load_source == "partial":
		hud.toast("Đã cất riêng bản gốc, chơi tiếp bằng phần còn đọc được.", "shield")
	elif Progress.load_source == "reset":
		hud.toast("File lưu hỏng, đã cất riêng. Bắt đầu tiến trình mới." if Progress.store.kept() else "File lưu hỏng và chưa cất riêng được, nên game chưa ghi gì.", "shield")
	_try_level.call_deferred()

func _open_up() -> void:  # làm nóng xong mới mở màn
	if WaitScreen.now:  # đang có màn chờ che: trận đứng yên, hiện cảnh từng nhóm cho trình duyệt dịch shader dần, thanh tải vẫn chạy
		fade.color.a = 0.0; WaitScreen.at(0.80, "Đốt lửa trại…"); get_tree().paused = true; hud.process_mode = Node.PROCESS_MODE_DISABLED; await Warm.reveal(world)
	await _warm()
	if WaitScreen.now:
		hud.process_mode = Node.PROCESS_MODE_INHERIT; get_tree().paused = open != null
		WaitScreen.close(); Late.watch(world, SkillFx.sheets(Progress.skill_id()))
		return
	create_tween().tween_property(fade, "color:a", 0.0, 0.35)
func _warm() -> void: await Warm.effects(world)
func _back(on: bool) -> void: get_viewport().disable_3d = not on; hud.visible = on  # màn phủ kín thì thôi vẽ cảnh 3D và HUD phía sau
func _exit_tree() -> void: get_viewport().disable_3d = false

func _new_world() -> World: return World.new()
func _new_hud() -> Hud: return Hud.new()
func _begin() -> void:
	world.boss_ended.connect(_on_boss); world.player_died.connect(func() -> void: _result(false, false, false))
	world.enter(Progress.s.checkpoint, "load")

func _fade(cb: Callable) -> void:
	var tw := create_tween(); tw.tween_property(fade, "color:a", 1.0, 0.2); tw.tween_callback(cb); tw.tween_interval(0.08); tw.tween_property(fade, "color:a", 0.0, 0.3)

func _show(s: Screen) -> void:
	open = s; get_tree().paused = true; hud.joy.release()
	s.closed.connect(func() -> void: open = null; get_tree().paused = false; _back(true); _try_level.call_deferred()); s.go.connect(_switch); ui.add_child(s); _back(not s.solid)

func _switch(n: String) -> void:  # đổi tab, trận vẫn đang dừng
	if open:
		Progress.save(); open.queue_free(); open = null
	Screen.swap = true; show_screen(n); Screen.swap = false
	if open == null: _back(true)

func _try_level() -> void:
	if Progress.pending_levels > 0 and open == null and not world.player.health.dead:
		var s: Variant = Late.make("ui/level_up_screen"); s.level = int(Progress.s.level) - Progress.pending_levels + 1
		if Progress.upgrade_choices(RandomNumberGenerator.new()).is_empty():
			Progress.spare_levels(); s.free()
			return
		_show(s)

func show_screen(n: String) -> void:
	if open != null or world.player.health.dead:
		return
	match n:
		"settings":
			var s: Variant = Late.make("ui/settings_screen"); s.quality_changed.connect(world.apply_quality); s.quit_to_title.connect(func() -> void: get_tree().paused = false; get_tree().change_scene_to_file("res://scenes/boot/%s.tscn" % ("rua" if Progress.mode == "rua" else "boot"))); _show(s)
		"inventory": _show(Late.make("ui/inventory_screen"))
		"hero": _show(Late.make("ui/kit_screen") if Progress.mode == "rua" else Late.make("ui/hero_screen"))
		"quests": _show(QuestScreen.new())
		"craft":
			var c: Variant = Late.make("ui/craft_screen"); c.near = world.near_spot in ["checkpoint", "bench"]; _show(c)
		"map":
			var m: Variant = Late.make("ui/map_screen"); m.world = world; _show(m)
		"talk": _show(Late.make("ui/talk_screen"))

func _on_boss(win: bool, first: bool) -> void: _result(true, win, first)

func _result(boss: bool, win: bool, first: bool) -> void:
	if open != null:
		open.close()
	var s: Variant = Late.make("ui/result_screen"); s.boss = boss; s.win = win; s.first = first
	if win:
		s.on_main = func() -> void: world.travel("village")
		s.on_alt = func() -> void: hud.toast("Đi về phía cổng trên để vào làng.", "gate")
	elif boss:
		s.on_main = func() -> void: _fade(func() -> void: world.player.health.dead = false; world.enter("arena", "forest"); world.player.revive(world.player.global_position))
		s.on_alt = world.respawn
	else:
		s.on_main = world.respawn; s.on_alt = world.respawn
	_show(s)

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_PAUSED and world and world.player and not world.player.health.dead:
		Progress.s.hp = world.player.health.hp; Progress.save()
		if open == null:
			show_screen("settings")
	elif w == NOTIFICATION_WM_CLOSE_REQUEST and world and world.player:
		Progress.s.hp = maxi(1, world.player.health.hp); Progress.save()
	elif w == NOTIFICATION_WM_GO_BACK_REQUEST and world and world.player:
		if open and open.can_close:
			open.close()
		else:
			show_screen("settings")
