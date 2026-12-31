extends Node3D
## Lớp cảm giác đòn: gọi dồn mọi hàm không lỗi, không rò node; tắt công tắc hay không màn hình thì im; vòng choáng theo đúng con và đúng giờ; rung có trần; đòn mạnh báo cho chuyện trong ngày.
class Chuyen extends Node:
	var goi: Array = []
	func on_strong_hit(p: Vector3, r: float) -> void: goi.append([p, r])
class San extends World:
	var story: Node  # TurtleWorld thật cũng có biến này

var n: int = 0
var fails: int = 0
var w: San
var e: Enemy
func ok(c: bool, t: String) -> void:
	n += 1; fails += 0 if c else 1; print(("  DAT  " if c else "  HONG  ") + t)

func _ready() -> void:
	seed(7); Progress.mode = "rua"; Progress.store = SaveStore.new("user://b4x_vfx.json"); Progress.s = SaveStore.fresh(); B4x.begin(Progress.s); Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0
	w = San.new(); add_child(w); w.zone = "forest"; w.guide.process_mode = Node.PROCESS_MODE_DISABLED  # mũi tên dẫn đường của chế độ cũ, sân thử không cần
	w.root = Node3D.new(); w.add_child(w.root)
	w.player = Player.new(); w.player.setup(w, "roc"); w.add_child(w.player); w.player.health.immune = true; w.player.combat.set_physics_process(false)
	e = _quai(Vector3(0, 0, -3))
	await wait(0.3)
	await _im(); Juice.khong_man = true; await _tat(); await _ro(); await _choang(); await _tran(); await _the_dung(); await _bao_don(); await _chuyen()
	DirAccess.remove_absolute("user://b4x_vfx.json"); print("B4X_VFX: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func wait(s: float) -> void: await get_tree().create_timer(s).timeout
func _quai(p: Vector3) -> Enemy:
	var q := w.spawn("rock_lizard", p); q.health.max_hp = 999999; q.health.hp = 999999; q.set_physics_process(false); return q
func _dem() -> int: return w.find_children("*", "", true, false).size()
func _goi() -> void:  # một lượt đủ mọi hàm
	var p := e.global_position; var a := w.player.global_position
	Juice.ready(w.player, "run", 0.5); Juice.ready(w.player, "still", 1.0)
	Juice.shot(w, "sling", a + Vector3.UP, p, false); Juice.shot(w, "spear", a + Vector3.UP, p, true)
	Juice.hit(e, "sling", p + Vector3.UP, Vector3.FORWARD, false, false); Juice.hit(e, "spear", p + Vector3.UP, Vector3.FORWARD, true, true)
	Juice.stun(e, 0.5); Juice.chip(e, p + Vector3.UP); Juice.rock_break(e); Juice.crash(e, p); Juice.death(e)
	for s: String in ["boulder", "javelins", "rain"]: Juice.skill(w, s, p, 2.0)
	for id: String in Traits.order(): Juice.trait_fx(w, id, p)
func _sach(t: String) -> void:
	var truoc := _dem(); var nho: int = w.vfx._gs.size() + w.vfx._ln.size()
	for i in 20: _goi()
	await get_tree().process_frame
	ok(_dem() == truoc and w.vfx._gs.size() + w.vfx._ln.size() == nho and not w.has_meta("fx_layer") and not e.has_meta("fx_calm") and not e.has_meta("fx_stun") and w._shake == 0.0, t)

func _im() -> void:
	ok(B4x.on("juice") and not Juice.on(), "không màn hình: Juice coi như tắt")
	await _sach("không màn hình: không thêm node, không vệt, không rung")
func _tat() -> void:
	var g: Dictionary = Data.b4x.on; Data.b4x["on"] = g.duplicate(); Data.b4x.on.juice = false
	await _sach("tắt công tắc juice: không thêm gì hết")
	var t := w.telegraph(self); t.circle(Vector3.ZERO, 2.0, 0.1); ok(float(t._m.get_shader_parameter("run")) == 0.0, "tắt juice: vùng báo không có mép chạy")
	await wait(0.13); ok(not t.visible, "tắt juice: hết giờ là tắt ngay, không chớp")
	Data.b4x["on"] = g

func _ro() -> void:
	for i in 12: _goi()  # đầy các chỗ dùng lại (lao cắm, dấu thẻ) rồi mới lấy mốc
	for q: String in ["sling", "spear"]: w.throw_weapon(q, w.player.global_position + Vector3.UP, e); Juice.shot(w, q, w.player.global_position + Vector3.UP, e.global_position, true)
	await wait(4.0)
	var f: FxLayer = w.get_meta("fx_layer"); var moc := _dem()
	for i in 200:
		_goi()
		if i % 4 == 0: await get_tree().process_frame
	ok(f._scars.size() == FxLayer.SCARS and f._spears.size() <= FxLayer.SPEARS and f._marks.size() <= FxLayer.MARKS, "chỗ dùng lại không phình: %d vết, %d lao, %d dấu" % [f._scars.size(), f._spears.size(), f._marks.size()])
	ok(w.vfx._gs.size() <= Vfx.GEMS and w.vfx._ln.size() <= Vfx.LINES, "mảnh đá và vệt trong trần")
	await wait(4.0)
	ok(_dem() == moc, "gọi 200 lượt: không rò node (%d rồi %d)" % [moc, _dem()])
	ok(f._scars.all(func(q: Dictionary) -> bool: return not q.o.visible) and f._spears.all(func(q: Dictionary) -> bool: return not q.live) and f._fly.is_empty() and w.vfx._gs.is_empty(), "sau vài giây sân sạch: vết, lao, mảnh đá, đạn theo dõi đều hết")
	for i in 30: Juice.ready(w.player, "still", 0.7); await get_tree().process_frame
	var r: FxReady = f._ready_node; var vat := Performance.get_monitor(Performance.OBJECT_COUNT)
	for i in 60: Juice.ready(w.player, "still", 0.7); await get_tree().process_frame
	ok(r.visible and Performance.get_monitor(Performance.OBJECT_COUNT) == vat and _dem() == moc, "thế đang tích gọi mỗi khung hình: không đẻ vật hay node (%d rồi %d)" % [vat, Performance.get_monitor(Performance.OBJECT_COUNT)])
	await wait(0.3); ok(not r.visible, "thôi gọi là thế tự tắt")
	Juice.ready(w.player, "run", 0.0); Juice.ready(w.player, "", 1.0); ok(not r.visible, "k = 0 hay không có thế: không hiện")
	ok(e.has_meta("fx_calm") and is_equal_approx(float(e._mats[0].get_shader_parameter("flash_k")), 0.45), "con bị đánh chớp nhẹ, không thành mảng trắng")
	var q := _quai(Vector3(5, 0, -3)); await get_tree().process_frame; await get_tree().process_frame; ok(q.has_meta("fx_calm"), "con bị văng lây (không qua Juice.hit) cũng chớp nhẹ")
	q.health.hit(9999999, 1.0, 1.0, false); await wait(3.2)

func _vong(q: Enemy) -> Array: return q.get_children().filter(func(o: Node) -> bool: return o is FxStun and not o.is_queued_for_deletion())
func _choang() -> void:
	var q := _quai(Vector3(3, 0, -3))
	for i in 50: Juice.stun(q, 0.4)
	Juice.stun(q, 1.0); Juice.stun(q, 0.2)
	ok(_vong(q).size() == 1, "gọi choáng nhiều lần: mỗi con một vòng")
	await wait(0.8); ok(_vong(q).size() == 1, "vòng choáng còn đúng thời lượng dài nhất")
	await wait(0.4); ok(_vong(q).is_empty(), "hết giờ thì vòng tự mất")
	Juice.stun(q, 5.0); await get_tree().process_frame; ok(_vong(q).size() == 1 and _vong(q)[0].global_position.y > q.mid, "choáng lại: có vòng mới, nằm trên đầu")
	q.health.hit(9999999, 1.0, 1.0, false); await get_tree().process_frame; await get_tree().process_frame
	ok(is_instance_valid(q) and _vong(q).is_empty(), "con vật chết thì vòng choáng mất ngay, xác còn đó")
	Juice.stun(q, 2.0); ok(_vong(q).is_empty(), "con đã chết không nhận vòng choáng")
	await wait(3.0)

func _tran() -> void:
	await wait(1.0); w._shake = 0.0
	var f: FxLayer = w.get_meta("fx_layer")
	for i in 20: Juice.crash(e, e.global_position); Juice.rock_break(e); Juice.hit(e, "sling", e.global_position, Vector3.FORWARD, true, false)
	ok(w._shake > 0.0 and w._shake <= FxLayer.SHAKE_MAX, "sáu chục cú cùng lúc: rung không cộng dồn (%.2f)" % w._shake)
	await wait(3.0); w.vfx._gs.clear(); f._bud = FxLayer.CHIP_CAP
	for i in 40: Juice.hit(e, "sling", e.global_position, Vector3.FORWARD, true, false)
	ok(w.vfx._gs.size() <= int(FxLayer.CHIP_CAP), "cả bầy cùng trúng: mảnh đá có trần (%d)" % w.vfx._gs.size())
	await wait(3.0)
	w._shake = 0.0; w.vfx._gs.clear(); Juice.hit(e, "sling", e.global_position, Vector3.FORWARD, false, false)
	var nhe: int = w.vfx._gs.size(); ok(w._shake == 0.0, "đòn thường không rung màn hình")
	Juice.hit(e, "sling", e.global_position, Vector3.FORWARD, true, false); ok(w._shake > 0.0 and w.vfx._gs.size() - nhe > nhe * 2, "phát mạnh rung và tung đá hơn hẳn (%d so với %d)" % [w.vfx._gs.size() - nhe, nhe])
	await wait(3.0)
	Juice.shot(w, "spear", w.player.global_position + Vector3.UP, e.global_position, true); w.throw_weapon("spear", w.player.global_position + Vector3.UP, e)
	await wait(0.5); ok(f._spears.any(func(q: Dictionary) -> bool: return q.live), "lao mạnh tới nơi thì cắm lại (Juice.shot gọi trước lúc phóng vẫn bắt được đạn)")
	await wait(1.2); ok(not f._spears.any(func(q: Dictionary) -> bool: return q.live), "lao cắm rồi tan")

func _the_dung() -> void:  # mỗi thẻ một dấu riêng: khác nhau ở bộ (mảnh đá, vệt, vết đất, hình)
	var f: FxLayer = w.get_meta("fx_layer"); var thay: Dictionary = {}
	for id: String in Traits.order():
		await wait(1.6); w.vfx._gs.clear(); w.vfx._ln.clear()
		for m in f._marks: m.visible = false
		Juice.trait_fx(w, id, Vector3.ZERO)
		var hinh := ""
		for m in f._marks: if m.visible: hinh = m.texture.resource_path
		var k := "%d|%d|%d|%s" % [w.vfx._gs.size(), w.vfx._ln.size(), f._scars.filter(func(q: Dictionary) -> bool: return q.o.visible).size(), hinh]
		thay[k] = id
	ok(thay.size() == Traits.order().size(), "tám thẻ tám dấu khác nhau (%d)" % thay.size())

func _bao_don() -> void:
	var t := w.telegraph(self); t.circle(Vector3.ZERO, 2.0, 0.2)
	ok(float(t._m.get_shader_parameter("run")) == 1.0 and t._m.render_priority > 0, "vùng báo có mép chạy và vẽ sau mọi hiệu ứng của hero")
	await wait(0.23); ok(not t.active and t.visible and float(t._m.get_shader_parameter("chop")) == 1.0, "đúng lúc đánh: chớp ngà, chỗ trong pool đã trả lại")
	await wait(0.2); ok(not t.visible, "chớp xong thì tắt")
	t.circle(Vector3.ZERO, 2.0, 1.0); ok(float(t._m.get_shader_parameter("chop")) == 0.0, "dùng lại không còn dính chớp"); t.stop(); ok(not t.visible, "huỷ đòn thì tắt ngay, không chớp")

func _chuyen() -> void:
	var c := Chuyen.new(); add_child(c); w.story = c; Progress.s.weapons = {"sling": 1}; Progress.s.load = {"stone": "sling", "b1": "", "b2": ""}; Progress._fit()
	SkillFx.cast(w, "boulder"); await wait(1.5)
	ok(c.goi.size() == 1 and is_equal_approx(c.goi[0][1], float(Data.skills.items.boulder.radius)) and absf(c.goi[0][0].y) < 0.01, "Sỏi khổng lồ chạm đất: báo chuyện một lần, đúng điểm và bán kính")
	c.goi.clear(); Progress.s.weapons = {"spear": 1}; Progress.s.load = {"stone": "spear", "b1": "", "b2": ""}; Progress._fit()
	SkillFx.cast(w, "javelins"); await wait(3.0); ok(c.goi.size() >= 1, "Rừng lao chạm đất: báo chuyện (%d cây)" % c.goi.size())
	w.story = null; SkillFx.cast(w, "javelins"); await wait(3.0); ok(true, "không có chuyện thì không lỗi")
