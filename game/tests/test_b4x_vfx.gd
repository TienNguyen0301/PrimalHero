extends Node3D
## Lớp cảm giác đòn: gọi dồn mọi hàm không lỗi, không rò node; tắt công tắc hay không màn hình thì im; vòng choáng theo đúng con và đúng giờ; rung có trần; đòn mạnh báo cho chuyện trong ngày.
class Chuyen extends Node:
	var goi: Array = []
	func on_strong_hit(p: Vector3, r: float) -> void: goi.append([p, r])
class Dem extends Nums:  # không màn hình thì MultiMesh không giữ dữ liệu: ghi lại lời gọi để soi cỡ và màu số
	var cuoi: Array = []
	func add(_t: String, _p: Vector3, c: Color, font: int, _pop: float, _life: float) -> void: cuoi = [font, c]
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
	await _im(); Juice.khong_man = true; await _tat(); await _ro(); await _choang(); await _tran(); await _the_dung(); await _bao_don(); await _chuyen(); await _khong_chu(); await _lay_da()
	DirAccess.remove_absolute("user://b4x_vfx.json"); print("B4X_VFX: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

## Chủ dự án chê "cầm lao cứ đứng lại là gồng": không có gì để ném thì người đứng bình thường.
func _lay_da() -> void:
	for q: Enemy in w.enemies.duplicate(): w.enemies.erase(q); q.queue_free()
	var p := w.player; var h: Held = p._held; var c := p.combat
	Progress.s.weapons = {"spear": 1}; Progress.s.load = {"stone": "spear", "b1": "", "b2": ""}; Progress.s.equipped = ["spear"]; Progress._fit(); Progress.weapons_changed.emit()
	c.cancel(); c.cd = {}; p.velocity = Vector3.ZERO; p.move_input = Vector2.ZERO; p.skill_left = 999.0; c.set_physics_process(true); await wait(0.5)
	var f: FxLayer = FxLayer.of(w); var cao := 0.0; var hien := false
	for i in 180:
		await get_tree().physics_frame
		cao = maxf(cao, absf(h.charge) + absf(p.lean) + absf(p.coil)); hien = hien or (f.ready_fx().visible)
	ok(cao == 0.0 and not hien and not h.active, "cầm Lao đứng yên 3 giây không có quái: không lấy đà, tay buông (%.2f)" % cao)
	_quai(p.global_position + Vector3(0, 0, -4)); var nga := false; var som := 0; var nang := 0.0; var t0 := Time.get_ticks_msec(); var ban := c.shots
	while Time.get_ticks_msec() - t0 < 5000:
		await get_tree().process_frame
		nang = maxf(nang, h.charge); hien = hien or f.ready_fx().visible
		if p.coil > 0.15:
			nga = true
			if c._wind < 0.0 and h._after <= 0.0 and float(c.cd.get("spear", 0.0)) > 0.6: som += 1
	ok(nga and som == 0 and c.shots >= ban + 2 and not hien, "có quái: chỉ ngả người trong quãng ngắn trước mỗi cú ném (%d khung ngả sớm, %d cú)" % [som, c.shots - ban])
	ok(nang > 0.5, "đứng ném: cú nặng đưa lao ra sau sâu hơn (%.2f)" % nang)
	c.set_physics_process(false); c.cancel()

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
	var kho: Dictionary = FxImpact.of(w)._q; ok(w.vfx._gs.size() <= Vfx.GEMS and kho.da.size() <= FxImpact.CAP and kho.dam.size() <= FxImpact.CAP and w.vfx._ln.size() <= Vfx.LINES, "mảnh đá và vệt trong trần")
	await wait(4.0)
	ok(_dem() == moc, "gọi 200 lượt: không rò node (%d rồi %d)" % [moc, _dem()])
	ok(f._scars.all(func(q: Dictionary) -> bool: return not q.o.visible) and f._spears.all(func(q: Dictionary) -> bool: return not q.live) and f._fly.is_empty() and _da() == 0, "sau vài giây sân sạch: vết, lao, mảnh đá, đạn theo dõi đều hết")
	w.player.move_input = Vector2(1, 0)
	for i in 30: Juice.ready(w.player, "run", 0.7); await get_tree().process_frame
	var r: FxReady = f._ready_node; var vat := Performance.get_monitor(Performance.OBJECT_COUNT)
	for i in 60: Juice.ready(w.player, "run", 0.7); await get_tree().process_frame
	ok(r.visible and Performance.get_monitor(Performance.OBJECT_COUNT) == vat and _dem() == moc, "thế đang tích gọi mỗi khung hình: không đẻ vật hay node (%d rồi %d)" % [vat, Performance.get_monitor(Performance.OBJECT_COUNT)])
	await wait(0.3); ok(not r.visible, "thôi gọi là thế tự tắt"); w.player.move_input = Vector2.ZERO
	Juice.ready(w.player, "run", 0.0); Juice.ready(w.player, "", 1.0); ok(not r.visible, "k = 0 hay không có thế: không hiện")
	ok(e.has_meta("fx_calm") and is_equal_approx(float(e._mats[0].get_shader_parameter("flash_k")), 0.45), "con bị đánh chớp nhẹ, không thành mảng trắng")
	var q := _quai(Vector3(5, 0, -3)); await get_tree().process_frame; await get_tree().process_frame; ok(q.has_meta("fx_calm"), "con bị văng lây (không qua Juice.hit) cũng chớp nhẹ")
	q.health.hit(9999999, 1.0, 1.0, false); await wait(3.2)

func _da() -> int: var im := FxImpact.of(w); return w.vfx._gs.size() + im._q.da.size() + im._q.dam.size()  # mọi mảnh vật đang bay, kể cả mảnh đá thật của bản ba tầng
func _bui() -> int: return int(FxFine.of(w)._i.khoi)  # chỗ ghi tiếp theo trong vòng chứa cụm bụi có vân
func _quet() -> void: var im := FxImpact.of(w); w.vfx._gs.clear(); im._q.da.clear(); im._q.dam.clear()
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
	await wait(3.0); _quet(); f._bud = FxLayer.CHIP_CAP
	for i in 40: Juice.hit(e, "sling", e.global_position, Vector3.FORWARD, true, false)
	ok(_da() <= FxImpact.CAP * 2, "cả bầy cùng trúng: mảnh đá có trần (%d)" % _da())
	await wait(3.0)
	w._shake = 0.0; _quet(); Juice.hit(e, "sling", e.global_position, Vector3.FORWARD, false, false)
	var nhe: int = _da(); ok(w._shake == 0.0, "đòn thường không rung màn hình")
	Juice.hit(e, "sling", e.global_position, Vector3.FORWARD, true, false); ok(w._shake > 0.0 and _da() - nhe > nhe * 2, "phát mạnh rung và tung đá hơn hẳn (%d so với %d)" % [_da() - nhe, nhe])
	await wait(3.0)
	Juice.shot(w, "spear", w.player.global_position + Vector3.UP, e.global_position, true); w.throw_weapon("spear", w.player.global_position + Vector3.UP, e)
	for z in 90:  # đợi tới lúc lao tới nơi, xa gần gì cũng đúng
		await get_tree().process_frame
		if f._fly.is_empty(): break
	ok(f._spears.any(func(q: Dictionary) -> bool: return q.live), "lao mạnh tới nơi thì cắm lại (Juice.shot gọi trước lúc phóng vẫn bắt được đạn)")
	await wait(1.4); ok(not f._spears.any(func(q: Dictionary) -> bool: return q.live), "lao cắm rồi tan")

func _the_dung() -> void:  # mỗi thẻ một dấu riêng: khác nhau ở bộ (mảnh đá, vệt, vết đất, hình)
	var f: FxLayer = w.get_meta("fx_layer"); var thay: Dictionary = {}
	for id: String in Traits.order():
		await wait(1.6); _quet(); w.vfx._ln.clear()
		for m in f._marks: m.visible = false
		Juice.trait_fx(w, id, Vector3.ZERO)
		var hinh := ""
		for m in f._marks: if m.visible: hinh = m.texture.resource_path
		var k := "%d|%d|%d|%s" % [_da(), w.vfx._ln.size(), f._scars.filter(func(q: Dictionary) -> bool: return q.o.visible).size(), hinh]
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

func _nghieng() -> float: return w.player._model.rotation.x
func _khong_chu() -> void:  # không đọc chữ vẫn hiểu: sỏi nảy, vòng tích, vỡ vòng, ba trạng thái giáp, lấy đà, bụi tròn, lao cắm
	await wait(2.0); Progress.s.weapons = {"spear": 1}; Progress.s.load = {"stone": "spear", "b1": "", "b2": ""}; Progress._fit()
	var f: FxLayer = FxLayer.of(w); await wait(0.1); _quet()
	Juice.ping(Vector3(0, 1, -2)); var vien: Array = FxImpact.of(w)._q.da; ok(vien.size() == 5 and vien[0].s.x > vien[1].s.x * 1.2, "sỏi nảy vào vật cứng: một viên to văng ngược, vài mảnh nhỏ (%d)" % vien.size())
	ok((vien[0].v as Vector3).dot(w.player.global_position - Vector3(0, 0, -2)) > 0.0, "viên sỏi nảy về phía người ném")
	for i in 12: Juice.ready(w.player, "still", 1.0); await get_tree().physics_frame
	var r: FxReady = f.ready_fx()
	ok(not r.visible and w.player.lean == 0.0 and w.player._held.charge == 0.0, "Lao không có dấu đứng chờ: không vòng, không hạt, không ngả người")
	await wait(0.5); ok(_nghieng() == 0.0, "thân đứng thẳng (%.3f)" % _nghieng())
	w.player.velocity = Vector3(4, 0, 0); w.player.move_input = Vector2(1, 0); Juice.ready(w.player, "run", 0.8); var b0 := _bui()
	for i in 12: Juice.ready(w.player, "run", 0.8); await wait(0.03)
	ok(r.visible and r._mm.visible_instance_count == 0 and _bui() != b0 and f._ds.is_empty() and w.player.lean == 0.0, "Ná đang chạy: bụi dưới gót, không vệt, không mũi mác, không vòng, không ngả người")
	w.player.velocity = Vector3.ZERO; w.player.move_input = Vector2.ZERO; await wait(0.07); r._process(0.016); ok(not r.visible, "đứng lại là vệt gió tắt ngay")

	var a := _quai(Vector3(6, 0, 4)); var b: Enemy = w.spawn("wild_boar", Vector3(10, 0, 4)); b.set_physics_process(false); b.health.max_hp = 999999; b.health.hp = 999999; await get_tree().process_frame
	var chung: ShaderMaterial = null
	var da: Node3D = Data.model("env", "env_rock_small").instantiate(); add_child(da); var dm: Array[ShaderMaterial] = Toon.apply(da); chung = dm[0]
	b.give_rock(1)
	var so := Dem.new(); w.vfx.add_child(so); var that: Nums = w.vfx.nums; w.vfx.nums = so
	var sam := func(o: Node) -> bool: return (o.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).get_active_material(0).get_shader_parameter("tint") == Enemy.PLATE_TINT
	ok(not b.has_meta("fx_armor") and b._plates.size() == 3 and b._plates.all(sam), "giáp đá: ba phiến đá sẫm trên mình nói đủ, không vòng kẻ dưới chân")
	ok(chung.get_shader_parameter("tint") != Enemy.PLATE_TINT, "không nhuộm lây đá ngoài bản đồ"); da.queue_free()
	await wait(1.0); b.health.hit(100, 1.0, 1.0, false); await wait(0.12); b._physics_process(0.1)
	ok(so.cuoi.size() == 2 and so.cuoi[0] == 40 and absf(so.cuoi[1].r - so.cuoi[1].b) < 0.1, "đánh vào giáp: số nhỏ và xám %s" % [so.cuoi])
	var cac: Array = b._plates.duplicate(); b._crash(null, b.global_position + Vector3(1, 0, 0)); await get_tree().process_frame
	ok(b.rock == 0 and b._plates.is_empty() and cac.all(func(o: Node) -> bool: return is_instance_valid(o) and o.get_parent() == f), "vỡ giáp: chính các phiến đá bay ra khỏi lưng")
	ok(_vong(b).size() == 1, "vỡ giáp xong choáng có sao")
	b._sum = 0; b.health.hit(100, 1.0, 1.0, false); b._sum_t = 0.0; b._physics_process(0.01)
	ok(so.cuoi[0] == 76, "đòn lúc choáng: số to (%d)" % so.cuoi[0]); w.vfx.nums = that; so.queue_free()
	await wait(3.6); ok(cac.all(func(o: Variant) -> bool: return not is_instance_valid(o)), "phiến đá nằm một lúc rồi tan, không rò node")

	var goc: float = a._model.scale.y; a._go(Enemy.St.WINDUP, a._windup() * 0.2); a._crouch()
	ok(a._model.scale.y < goc * 0.85 and a._model.scale.x > goc and a._model.rotation.x < -0.1, "sắp ra đòn: thân ép xuống, ngửa ra sau")
	a._go(Enemy.St.RECOVER, 1.0); a._crouch(); ok(is_equal_approx(a._model.scale.y, goc) and a._model.rotation.x == 0.0, "đòn xong thân trở lại")

	var nb := _bui(); var nl: int = w.vfx._ln.size(); Juice.stomp(a)
	ok(posmod(_bui() - nb, FxFine.CAP.khoi) >= 5 and w.vfx._ln.size() == nl, "con to đặt chân: cụm bụi có vân, không dùng vệt đầu cụt")
	for i in 100: f.dust(Vector3.ZERO, Vector3.ZERO, 0.3, 0.5, Color.WHITE)
	ok((FxFine.of(w)._mm.khoi as MultiMesh).instance_count == FxFine.CAP.khoi and f._ds.is_empty(), "bụi có vân dùng lại đúng %d chỗ" % FxFine.CAP.khoi)
	var kieu := FxStrike.mode; FxStrike.mode = 0
	for i in 100: f.dust(Vector3.ZERO, Vector3.ZERO, 0.3, 0.5, Color.WHITE)
	FxStrike.mode = kieu
	ok(f._ds.size() == FxLayer.DUSTS, "tắt kiểu mới: bụi tròn cũ vẫn chạy và có trần (%d)" % f._ds.size())

	var vach := StaticBody3D.new(); vach.collision_layer = 1; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(4, 2, 1); cs.shape = bx; vach.add_child(cs); w.root.add_child(vach); vach.global_position = Vector3(0, 1, -12)
	await get_tree().physics_frame; await get_tree().physics_frame
	var i0 := f._spi; f.stick(Vector3(0, 0, -12), Vector3(0, 0, -1), Progress.weapon_shot("spear"), 0.1, 2.0, false); var s: Dictionary = f._spears[i0]
	ok((s.p as Vector3).z > -11.1, "lao trúng vách: cắm ngoài mặt vách, không chìm vào trong (z %.2f)" % (s.p as Vector3).z)
	s.t = 1.0; f._place_spear(s); var o3: Node3D = s.o; var mui := o3.global_transform * Vector3(0, 0.66, 0)
	ok(mui.y < 0.0 and mui.y > -0.3 and o3.global_position.y > 0.4, "chỉ mũi lao ngập đất, cán còn trên mặt (mũi %.2f, gốc %.2f)" % [mui.y, o3.global_position.y])
	vach.queue_free()
