class_name Teach
extends Node3D
## Dạy cơ chế bằng cảnh trong thế giới: thấy vấn đề → thử → nhận công cụ → dùng → thấy kết quả. Không chữ (chủ: Visual Tutorial).
## Mỗi cảnh chỉ dựng lúc cần, xoá ngay khi người chơi đã làm được; cờ "tip:*" nhớ những bài đã học xong.
const GHOST := Color(0.8, 1.0, 0.98, 0.66)
const LOOP := 2.4        # một nhịp bài dụ húc
const LOOPS := 3
const LOOK := 0.95       # máy quay ngó mỗi cổng
var tw: TurtleWorld
var bench: Node3D        # bóng bàn + cây lao mờ
var block: Node3D        # đá chắn đường và người ném sỏi
var lure: Node3D
var fence: Node3D
var gift: Node3D         # cảnh vừa nhận món
var look: Vector3 = Vector3.INF   # chỗ đang nhờ máy quay ngó tới
var looks: Array = []    # [giây, chỗ] chờ ngó
var _look_t: float = 0.0
var _t: float = 0.0
var _throw_t: float = 0.0
var _peek_t: float = 0.0
var _lure_t: float = 0.0
var _lure_left: int = 0
var _misses: int = 0
var _hit_done: bool = false
var tower_ghost: Node3D   # bóng chòi và vòng tầm bắn trước khi dựng

func setup(t: TurtleWorld) -> void:
	tw = t; name = "teach"
	tw.cyc.changed.connect(_phase)
	if tw.has_signal("back_home"): tw.connect("back_home", _home)

func on() -> bool: return B4x.on("story") and HudGate.young()
func _tip(k: String) -> bool: return Tribe.d().flags.has("tip:" + k)
func _day_time() -> bool: return tw.cyc.phase in [DayCycle.P.MORNING, DayCycle.P.DAY]
func _plot(id: String) -> Dictionary:
	for q: Dictionary in tw._plots:
		if q.id == id: return q
	return {}

func _process(dt: float) -> void:
	if tw == null or tw.player == null: return
	_t += dt
	var live := on() and tw.back != null and not tw._busy
	_bench(dt, live); _fence(live); _lure(dt, live); _camera(dt); _tower(live)

# ---------------- ngày chuyện: thấy chòi dùng làm gì trước khi dựng ----------------
func _tower(live: bool) -> void:
	var want := live and tw.at == "back" and _day_time() and Tribe.lv("tower") == 0 and Tribe.shown("tower") and (Story.rule("free", {}) as Dictionary).has("tower") and not _plot("tower").is_empty()
	tower_ghost = _keep(tower_ghost, want, _make_tower)
	if tower_ghost:
		_slots()
		var ring: Node3D = tower_ghost.get_node("tam")
		if not ring.has_meta("yen"): ring.rotation.y += get_process_delta_time() * 0.25; ring.scale = Vector3.ONE * (1.0 + 0.02 * sin(_t * 4.0))

func _make_tower() -> Node3D:
	var q := _plot("tower"); var o := _node("bong_choi"); o.position = tw.BACK + q.lp
	var h := TurtleZones.house(o, "tower", 1, Vector3.ZERO, float(q.yaw)); h.name = "choi"; TeachFx.ghost(h, GHOST)
	var ring := Node3D.new(); ring.name = "tam"; o.add_child(ring); var R := float(Tribe.bld("tower").range)
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(1.0, 0.82, 0.3, 0.75)
	var dash := BoxMesh.new(); dash.size = Vector3(0.18, 0.04, TAU * R / 64.0)
	var blind := Story.night().any(func(g: Dictionary) -> bool: return bool(g.get("blind", false)))
	if FxMark.on():
		var z := FxMark.make(FxMark.TAM, Color(1.0, 0.80, 0.34), R, 0); ring.add_child(z); z.position.y = 0.10; ring.set_meta("yen", true)
		if blind: z.cut(0.8)
	for i in (0 if FxMark.on() else 40):  # vòng nét đứt: đúng tầm bắn thật của chòi cấp 1; đêm có lối chòi không với tới thì chỉ vẽ phía tây
		if blind and q.lp.x + cos(TAU * i / 40.0) * R > -0.8: continue
		var d := MeshInstance3D.new(); d.mesh = dash; d.material_override = m; d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; ring.add_child(d); var a := TAU * i / 40.0; d.position = Vector3(cos(a) * R, 0.12, sin(a) * R); d.rotation.y = -a
	# tối đa 5 khấc to trước ô, mỗi khấc một bó gỗ hay đống đá: góp đủ phần nào thì khấc đó sáng
	var dot := [_disc(Color(0.10, 0.06, 0.02, 0.72), Color(0.86, 0.76, 0.52, 0.9)), _disc(Color(1.0, 0.80, 0.30, 0.96), Color(1.0, 0.97, 0.78, 1.0))]
	var l := notches(Tribe.need("tower"))
	for i in l.size():
		var k: String = l[i][0]; var at_ := Vector3((i - (l.size() - 1) * 0.5) * 1.04, 0.16, 1.85)
		var base := Sprite3D.new(); base.name = "nen_%d" % i; base.texture = dot[0]; base.set_meta("tex", dot); base.axis = Vector3.AXIS_Y; base.pixel_size = 1.0 / 96.0; base.position = at_; base.render_priority = 2; o.add_child(base)
		var tex := Data.icon(k); var s := Sprite3D.new(); s.name = "%s_%d" % [k, int(l[i][1])]; s.texture = tex; s.axis = Vector3.AXIS_Y; s.pixel_size = 0.86 / maxf(1.0, tex.get_width()); s.position = at_ + Vector3.UP * 0.02; s.render_priority = 3; o.add_child(s)
	return o

const NOTCH := 5  # một khấc 5 món (cần nhiều hơn 25 món thì mỗi khấc to thêm, vẫn tối đa 5 khấc)
static func notches(need: Dictionary) -> Array:  # [loại, thứ tự trong loại, góp tới đâu thì đầy]
	var all := 0
	for k: String in need: all += int(need[k])
	var per := maxi(NOTCH, ceili(all / 5.0)); var out: Array = []
	for k: String in need:
		for i in ceili(float(need[k]) / per): out.append([k, i, mini(int(need[k]), (i + 1) * per), i * per])
	return out

static func _disc(fill: Color, rim: Color) -> GradientTexture2D:
	var t := GradientTexture2D.new(); t.width = 96; t.height = 96; t.fill = GradientTexture2D.FILL_RADIAL; t.fill_from = Vector2(0.5, 0.5); t.fill_to = Vector2(0.5, 0.0)
	var gr := Gradient.new(); gr.offsets = PackedFloat32Array([0.0, 0.78, 0.82, 0.94, 1.0]); gr.colors = PackedColorArray([fill, fill, rim, rim, Color(rim, 0.0)]); t.gradient = gr
	return t

func _slots() -> void:
	var need := Tribe.need("tower"); var left := Tribe.left("tower"); var l := notches(need)
	for i in l.size():
		var k: String = l[i][0]; var s: Sprite3D = tower_ghost.get_node_or_null("%s_%d" % [k, int(l[i][1])]); var base: Sprite3D = tower_ghost.get_node_or_null("nen_%d" % i)
		if s == null or base == null: continue
		var have := int(need[k]) - int(left.get(k, 0)); var full := have >= int(l[i][2])
		base.texture = (base.get_meta("tex") as Array)[1 if full else 0]
		s.modulate = Color.WHITE if full else Color(1, 1, 1, 0.45 + 0.4 * clampf(float(have - int(l[i][3])) / maxi(1, int(l[i][2]) - int(l[i][3])), 0.0, 1.0))

# ---------------- ngày 2: đá chắn đường, sỏi nảy, bóng bàn và lao ----------------
func _bench(dt: float, live: bool) -> void:
	var day := Tribe.day()
	var want := live and tw.at == "back" and _day_time() and day in [2, 3] and Tribe.lv("bench") == 0 and Tribe.shown("bench") and not _plot("bench").is_empty()
	bench = _keep(bench, want, _make_bench)
	block = _keep(block, live and tw.at == "back" and day == 2 and _day_time() and not Story.flag("mo_duong"), _make_block)
	if bench:
		var s: Node3D = bench.get_node("lao"); s.rotation.y += dt * 1.6; s.position.y = 3.0 + sin(_t * 2.4) * 0.18
	if block == null or not want: return
	_throw_t -= dt
	if _throw_t <= 0.0: _throw_t = 2.4; _throw()
	if not _tip("block") and _peek_t >= 0.0:  # một lần: liếc ra trước cho thấy đường bị chặn
		_peek_t += dt
		if _peek_t > 1.4 and tw.player.move_input.length() < 0.1:
			Tribe.d().flags["tip:block"] = true; _peek([[1.4, tw.BACK + Vector3(0, 0, -15.0)]])

func _keep(n: Variant, want: bool, make: Callable) -> Node3D:  # Variant: cảnh bị xoá từ nơi khác thì dựng lại, không lỗi
	if not is_instance_valid(n): n = null
	if want and n == null: return make.call()
	if not want and n != null: n.queue_free(); return null
	return n

func _node(nm: String) -> Node3D:
	var o := Node3D.new(); o.name = nm; add_child(o); return o

func _make_bench() -> Node3D:
	var q := _plot("bench"); var o := _node("bong_ban"); o.position = tw.BACK + q.lp
	var h := TurtleZones.house(o, "bench", 1, Vector3.ZERO, float(q.yaw)); h.name = "ban"; TeachFx.ghost(h, GHOST)
	var s := Node3D.new(); s.name = "lao"; o.add_child(s); s.position.y = 2.5
	var m := TeachFx.model(s, "weapons", "wp_spear_1", Vector3.ZERO, 2.6); m.rotation.z = 0.5; TeachFx.ghost(m, Color(1.0, 0.95, 0.7, 0.85))
	return o

func rock_pos() -> Vector3: return tw.BACK + Vector3(0.6, -tw._high(), -24.0)  # trên đường, ngay trước đầu Cụ Rùa

func _make_block() -> Node3D:
	_peek_t = 0.0; _throw_t = 0.6
	var o := _node("da_chan"); var p := rock_pos(); var high := tw._high()
	for q: Array in [[-3.6, 0.0, 0.8, 3.6], [0.0, 0.0, 0.3, 4.2], [3.6, 0.0, 0.6, 3.7], [-1.9, 0.45, -0.3, 3.4], [2.0, 0.5, 0.0, 3.2], [0.1, 0.9, 0.1, 3.0]]:
		var n: Node3D = Data.model("env", "env_boulder_moss").instantiate(); o.add_child(n); n.position = p + Vector3(q[0], q[1] * high, q[2]); n.scale = Vector3.ONE * float(q[3]) * 0.72; n.rotation.y = float(q[0]) * 1.7; Toon.apply(n, false, 0.8, false, Color(1.1, 1.0, 0.9))
	if get_tree().get_first_node_in_group("noi:chief") == null:  # chưa có trưởng làng đứng ngoài thì một người làng ném
		var v := Node3D.new(); v.name = "nguoi"; o.add_child(v); v.position = tw.BACK + Vector3(2.9, 0, -6.6); v.rotation.y = PI
		var m := TeachFx.model(v, "creatures", "npc_villager_b", Vector3.ZERO, 1.0); Toon.calm(Toon.apply(m, true)); TeachFx.play(m, ["idle", "Idle"])
	return o

func thrower() -> Node3D:
	var c := get_tree().get_first_node_in_group("noi:chief") as Node3D
	return c if c else block.get_node_or_null("nguoi")

func _throw() -> void:
	var who := thrower()
	if who == null: return
	var from := who.global_position + Vector3.UP * 1.7; var hit := rock_pos() + Vector3(0.9, tw._high() * 1.0, 1.9)
	var r := TeachFx.stone(block, 0.75, "wall2")
	var h := who.create_tween(); h.tween_property(who, "position:y", who.position.y + 0.45, 0.14); h.tween_property(who, "position:y", who.position.y, 0.16)
	var t := TeachFx.arc(r, from, hit, 2.6, 0.6)
	t.tween_callback(func() -> void:
		TeachFx.ping(tw, hit); Audio.sfx("chat_go", 0.35, 0.1))
	var back := hit + Vector3(2.4, -tw._high() * 0.6, 3.4)
	t.tween_method(func(k: float) -> void: r.position = hit.lerp(back, k) + Vector3.UP * sin(k * PI) * 2.0; r.rotation.z = -k * 7.0, 0.0, 1.0, 0.7)
	t.tween_callback(r.queue_free)

# ---------------- vừa dựng xong / vừa có lao ----------------
## Vừa dựng xong công trình hay vừa có lao ("bench", "fence", "store", "spear"): diễn ngay tại chỗ, không mở màn che game, không khoá cần. Dưới 2 giây.
func made(id: String) -> void:
	if not on() or tw.at != "back": return
	var b := "bench" if id == "spear" else id
	var q := _plot(b)
	if q.is_empty(): return
	if gift and is_instance_valid(gift): gift.queue_free()
	gift = _node("nhan_" + id)
	var at_: Vector3 = tw.BACK + (q.lp if b != "fence" else Vector3(0, 0, 1.0))
	tw.vfx.ring(at_, 2.4, Color("#ffd35a")); tw.vfx.burst(at_ + Vector3.UP, Color("#fff0c8"), 14, 4.5)
	var done := gift.create_tween(); done.tween_interval(1.95); done.tween_callback(gift.queue_free)
	if id != "spear":
		Audio.sfx("jingle_mo_khoa", 0.7); return
	var s := Node3D.new(); s.name = "lao"; gift.add_child(s); var top := at_ + Vector3.UP * 1.5; s.position = top
	var m := TeachFx.model(s, "weapons", "wp_spear_1", Vector3.ZERO, 1.9); Toon.apply(m, false, 1.0, false)
	s.rotation.z = PI * 0.5; s.scale = Vector3(1, 0.05, 1)
	var over := tw.player.global_position + Vector3.UP * 3.0
	var t := s.create_tween()
	for i in 3:  # vót ra: mạt gỗ bắn, cán dài dần
		t.tween_callback(func() -> void: tw.vfx.burst(top, Color("#d9a866"), 9, 3.5); Audio.sfx("bua", 0.6, 0.15))
		t.tween_property(s, "scale", Vector3(1, (i + 1) / 3.0, 1), 0.2).set_trans(Tween.TRANS_BACK)
	t.tween_method(func(k: float) -> void: s.position = top.lerp(tw.player.global_position + Vector3.UP * 3.0, k) + Vector3.UP * sin(k * PI) * 2.0; s.rotation.z = lerpf(PI * 0.5, TAU, k), 0.0, 1.0, 0.45)
	t.tween_callback(func() -> void:  # hero giơ lao lên
		s.position = tw.player.global_position + Vector3.UP * 3.2; s.rotation = Vector3.ZERO; s.scale = Vector3.ONE * 1.35
		tw.vfx.ring(tw.player.global_position, 2.6, Color("#ffd35a")); tw.vfx.ring(tw.player.global_position, 1.3, Color.WHITE, false, 0.35); tw.vfx.sparks(s.position, Color("#fff0b8"), 14, 7.0, 0.12); Audio.sfx("jingle_mo_khoa", 0.9); Audio.buzz(40))
	t.tween_property(s, "position", over + Vector3.UP * 0.5, 0.5).set_trans(Tween.TRANS_SINE)

# ---------------- dụ húc: bóng hero đứng trước khối rồi lách ----------------
func lure_step() -> Dictionary:  # {stand, block} khi đang tới lúc dạy
	if tw.at != "hunt" or tw.story == null or tw.story.terrain == null or _tip("lure") or tw.cyc.phase != DayCycle.P.DAY: return {}
	var s := tw.story.now()
	if s.is_empty() or String(s.type) != "lure" or not tw.story._st.has("foes"): return {}
	var o := tw.story.terrain.find(String(s.into))
	return {} if o.is_empty() else {"stand": tw.story._stand(s, o), "block": o.solid[0]}

func _lure(dt: float, live: bool) -> void:
	if tw.story and tw.story._st.has("hit") and lure_step().size() > 0: Tribe.d().flags["tip:lure"] = true  # cú húc trúng đầu tiên: đã hiểu
	var q: Dictionary = lure_step() if live else {}
	if q.is_empty():
		if lure and is_instance_valid(lure): lure.queue_free()
		lure = null; _lure_left = 0; _misses = 0; _lure_started = false; return
	if not _lure_started: _lure_started = true; _lure_left = LOOPS; _lure_t = 0.0; _misses = tw.story.misses
	if tw.story.misses > _misses: _misses = tw.story.misses; _lure_left = maxi(_lure_left, 1)  # hụt thì diễn lại một lần
	if _lure_left <= 0:
		if lure: lure.queue_free(); lure = null
		return
	if lure == null: lure = _make_lure(q); _lure_t = 0.0
	_play_lure(dt)
var _lure_started: bool = false

func _make_lure(q: Dictionary) -> Node3D:
	var o := _node("du_huc"); var st: Vector3 = q.stand; var c: Vector3 = q.block
	var d := st - c; d.y = 0.0; d = d.normalized(); var side := Vector3(-d.z, 0, d.x)
	if side.x < 0.0: side = -side
	var away := st + side * 2.6
	o.set_meta("st", st); o.set_meta("away", away); o.set_meta("from", st + d * 4.6); o.set_meta("hit", st - d * 0.9)
	var fm := TeachFx.mat(Color(1.0, 0.97, 0.85, 0.9))
	for i in 6: TeachFx.mark(o, "foot", st.lerp(away, (i + 0.5) / 6.0) + d * (0.2 if i % 2 else -0.2) + Vector3.UP * 0.05, atan2(side.x, side.z), 1.35, fm)
	for x: float in [-0.22, 0.22]: TeachFx.mark(o, "foot", st + side * x + Vector3.UP * 0.05, atan2(-d.x, -d.z) + PI, 1.6, fm)
	var cm := TeachFx.mat(Color("#ffb03a"))
	var ch: Array = []
	for i in 5: ch.append(TeachFx.mark(o, "chev", st.lerp(st + d * 4.6, i / 4.0) + Vector3.UP * 0.06, atan2(-d.x, -d.z), 1.0, cm))
	o.set_meta("chev", ch)
	var h := Node3D.new(); h.name = "bong"; o.add_child(h); h.position = st
	var m := TeachFx.model(h, "heroes", "hero_roc", Vector3.ZERO, 1.25); TeachFx.ghost(m, Color(1.5, 1.7, 1.7, 0.82)); h.set_meta("m", m); TeachFx.play(m, ["Idle"])
	return o

func _play_lure(dt: float) -> void:
	var was := fmod(_lure_t, LOOP); _lure_t += dt; var t := fmod(_lure_t, LOOP)
	if t < was:
		_lure_left -= 1
		if _lure_left <= 0: return
	var st: Vector3 = lure.get_meta("st"); var away: Vector3 = lure.get_meta("away")
	var h: Node3D = lure.get_node("bong"); var m: Node3D = h.get_meta("m")
	var k := clampf((t - 1.15) / 0.4, 0.0, 1.0); h.position = st.lerp(away, k) + Vector3.UP * sin(k * PI) * 0.5
	var face: Vector3 = (lure.get_meta("from") as Vector3) - st if k <= 0.0 or k >= 1.0 else away - st
	h.rotation.y = atan2(face.x, face.z)
	if was < 1.15 and t >= 1.15: TeachFx.play(m, ["Run", "Idle"])
	if was < 1.55 and t >= 1.55 or t < was: TeachFx.play(m, ["Idle"])
	var ch: Array = lure.get_meta("chev")
	var head := 1.0 - clampf((t - 0.35) / 1.25, 0.0, 1.0)  # 1 là xa khối nhất
	for i in ch.size(): (ch[i] as Node3D).visible = t > 0.3 and i / 4.0 >= head - 0.01
	if was < 1.6 and t >= 1.6:
		var hit: Vector3 = lure.get_meta("hit"); TeachFx.ping(tw, hit + Vector3.UP * 0.9); tw.vfx.ring(hit, 2.0, Color("#ffd35a"))

# ---------------- ngày 3: bóng rào và dấu chân quái đi vào ----------------
func fence_dirs() -> Array:  # cổng nào đêm nay có quái
	var o: Array = []
	for g: Dictionary in Tribe.night_def():
		if not o.has(g.dir): o.append(g.dir)
	return o

func _fence(live: bool) -> void:
	var want := live and tw.at == "back" and _day_time() and Tribe.shown("fence") and Tribe.lv("fence") == 0 and Tribe.day() >= 3 and not _plot("fence").is_empty()
	fence = _keep(fence, want, _make_fence)
	if fence == null: return
	for side: Node3D in fence.get_children():
		var t := fmod(_t + float(side.get_meta("lag")), 2.6)
		var from: Vector3 = side.get_meta("from"); var to: Vector3 = side.get_meta("to")
		var prints: Array = side.get_meta("prints")
		for i in prints.size(): (prints[i] as Node3D).visible = t > i * 0.22
		var foe: Node3D = side.get_meta("foe")
		var k := clampf(t / 1.3, 0.0, 1.0); var p := from.lerp(to, k)
		if t > 1.3: p = to + (from - to).normalized() * sin(clampf((t - 1.3) / 0.45, 0.0, 1.0) * PI) * 0.9  # đụng rào thì bật lại
		foe.position = p; foe.visible = t < 2.3
		if t > 1.3 and not side.has_meta("bum"): side.set_meta("bum", true); TeachFx.ping(tw, to + Vector3.UP * 0.7)
		if t < 1.0 and side.has_meta("bum"): side.remove_meta("bum")

func _make_fence() -> Node3D:
	var o := _node("bong_rao"); var gates: Dictionary = tw.gates(); var lag := 0.0
	var pm := TeachFx.mat(Color(0.14, 0.05, 0.04, 0.85))
	for d: String in fence_dirs():
		var g: Dictionary = gates.get(d, {})
		if g.is_empty(): continue
		var side := Node3D.new(); side.name = "cong_" + d; o.add_child(side)
		var gp := ZoneBuilder.v3(g.p) * tw._w; var out := Vector3(signf(gp.x), 0, 0) if absf(gp.x) > 1.0 else Vector3(0, 0, 1)
		var at_ := gp
		for f: Array in g.fence:
			var lp := Vector3(f[0], 0, f[1]); var h := TurtleZones.house(side, "fence", 1, tw.BACK + lp, deg_to_rad(float(f[2]))); TeachFx.ghost(h, Color(1.6, 1.45, 0.8, 0.85)); at_ = lp
		var along := (at_ - gp).dot(out)
		var to := tw.BACK + gp + out * (along + 0.75); var from := tw.BACK + gp + out * 1.6; var deep := tw.BACK + gp + out * (along - 2.0)  # dấu chân đi quá rào vào trong: không chặn thì chúng tới tận lều
		var prints: Array = []
		var n := maxi(4, int(from.distance_to(deep) / 0.6))
		for i in n:
			var p := from.lerp(deep, float(i) / (n - 1)) + Vector3(-out.z, 0, out.x) * (0.35 if i % 2 else -0.35)
			prints.append(TeachFx.mark(side, "paw", p + Vector3.UP * 0.09, atan2(-out.x, -out.z), 1.45, pm))
		var foe := Node3D.new(); side.add_child(foe); foe.position = from; foe.rotation.y = atan2(-out.x, -out.z)
		var m := TeachFx.model(foe, "creatures", "enemy_rock_lizard", Vector3.ZERO, 1.5); TeachFx.ghost(m, Color(1.0, 0.55, 0.4, 0.7)); TeachFx.play(m, ["run", "walk", "idle"])
		side.set_meta("from", from); side.set_meta("to", to); side.set_meta("prints", prints); side.set_meta("foe", foe); side.set_meta("lag", lag); lag += 0.3
	return o

# ---------------- đầu đêm: liếc ra các cổng ----------------
func _phase(p: int) -> void:
	if p != DayCycle.P.NIGHT or not on() or not Story.has(): return
	var dirs: Array = []
	for g: Dictionary in Tribe.night_def():
		if not dirs.has(g.dir): dirs.append(g.dir)
	var each := minf(LOOK, 2.1 / maxf(1.0, dirs.size())); var l: Array = []
	var pile := {}
	for b: Dictionary in Story.boons():
		if String(b.id) == "pile": pile[String(b.dir)] = true
	var i := 0
	for d: String in dirs.slice(0, 2):
		var g: Dictionary = tw.gates().get(d, {})
		if g.is_empty(): continue
		var gp := ZoneBuilder.v3(g.p) * tw._w
		l.append([each, tw.BACK + gp * 0.75])
		_gate_show.call_deferred(gp, pile.has(d), each * i); i += 1
	if not bool(Story.rule("weak_fire", false)): _peek(l)  # ngày đầu máy quay đã tự giữ cả hero lẫn cổng (TurtleWorld._night_cam)

func _gate_show(gp: Vector3, piled: bool, wait: float) -> void:
	var o := _node("cong_dem_" + ("da" if piled else "ho")); var out := Vector3(signf(gp.x), 0, 0) if absf(gp.x) > 1.0 else Vector3(0, 0, 1)
	var at_ := tw.BACK + gp
	var t := o.create_tween(); t.tween_interval(wait + 0.15)
	if piled:  # đống đá nảy nhẹ: chỗ này đã chặn
		var c := at_ - out * 1.8
		var l: Array = []
		for i in 5:
			var s := TeachFx.stone(o, 0.55, "wall" if i % 2 else "wall2"); s.position = c + Vector3(0, 0.6, (i - 2) * 0.8); l.append(s)
		t.tween_callback(func() -> void:
			TeachFx.ping(tw, c + Vector3.UP); tw.vfx.ring(c, 2.6, Color("#ffd35a"))
			for s: Node3D in l:
				var h := s.create_tween(); h.tween_property(s, "position:y", 1.5, 0.16).set_ease(Tween.EASE_OUT); h.tween_property(s, "position:y", 0.45, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT))
		t.tween_interval(0.9)
	elif bool(Story.rule("weak_fire", false)):  # ngày đầu: vòng đỏ nhấp ở cổng, không bóng đen che màn
		var c := at_ - out * 0.6
		for i in 3: t.tween_callback(func() -> void: tw.vfx.ring(c, 2.2, Color("#ff5a3a"), false, 0.5); Audio.sfx("canh_bao_bo", 0.4)); t.tween_interval(0.55)
	else:  # cổng hở: bóng con to lướt vào
		var foe := Node3D.new(); o.add_child(foe); foe.position = at_ + out * 4.0; foe.rotation.y = atan2(-out.x, -out.z); foe.visible = false
		var m := TeachFx.model(foe, "creatures", "enemy_wild_boar", Vector3.ZERO, 2.3); TeachFx.ghost(m, Color(0.08, 0.02, 0.1, 0.8)); TeachFx.play(m, ["run", "walk", "idle"])
		t.tween_callback(func() -> void: foe.visible = true; Audio.sfx("canh_bao_bo", 0.6); tw.shake(0.2))
		t.tween_property(foe, "position", at_ - out * 0.6, 0.85).set_trans(Tween.TRANS_SINE)
		t.tween_interval(0.35)
	t.tween_callback(o.queue_free)

# ---------------- máy quay ----------------
func _peek(l: Array) -> void:
	looks = l.duplicate(); _look_t = 0.0; _aim(Vector3.INF)
	if not looks.is_empty(): _look_t = float(looks[0][0]); _aim(looks[0][1])

func _aim(v: Vector3) -> void:
	look = v
	if "night_look" in tw: tw.set("night_look", v)

func _camera(dt: float) -> void:
	if looks.is_empty(): return
	if tw.player.move_input.length() > 0.1: looks.clear(); _aim(Vector3.INF); return  # chạm cần là thôi ngay
	_look_t -= dt
	if _look_t > 0.0: return
	looks.pop_front()
	if looks.is_empty(): _aim(Vector3.INF)
	else: _look_t = float(looks[0][0]); _aim(looks[0][1])

# ---------------- đồ mang về ----------------
func _home(c: Dictionary) -> void:
	if not on() or tw.at != "back": return
	if int(c.get("stone", 0)) > 0: _stones_to_pile.call_deferred(mini(10, int(c.stone)))  # đợi làng dựng lại đống đá
	if int(c.get("wood", 0)) > 0: _wood_to_plot(mini(8, int(c.wood)))

func _stones_to_pile(n: int) -> void:
	if tw._pile.is_empty(): return
	var o := _node("da_ve"); var end: Vector3 = tw._pile.p
	var hid: Array = []  # giấu đống đá thật tới khi đá bay tới nơi
	if tw._props and is_instance_valid(tw._props):
		for q: Node in tw._props.get_children():
			if q is MeshInstance3D and (q as Node3D).global_position.distance_to(end) < 3.2: (q as Node3D).visible = false; hid.append(q)
	var from := tw.player.global_position + Vector3.UP * 1.5
	for i in n:
		var s := TeachFx.stone(o, 0.6, "wall" if i % 2 else "wall2")
		var to := end + Vector3((i % 2) * 0.6 - 0.3, 0.3, (i - n * 0.5) * 0.45)
		var t := TeachFx.arc(s, from, to, 3.6, 0.75, i * 0.09)
		t.tween_callback(func() -> void:
			tw.vfx.burst(to, Color("#c9b48e"), 7, 3.0); Audio.sfx("do_go", 0.4, 0.1))
	var done := o.create_tween(); done.tween_interval(n * 0.09 + 0.8)
	done.tween_callback(func() -> void:
		for q: Variant in hid:
			if is_instance_valid(q): q.visible = true
		tw.vfx.ring(end, 3.0, Color("#ffd35a")); o.queue_free())

func _wood_to_plot(n: int) -> void:
	var id := ""
	for q: String in ["tower", "bench", "fence", "store"]:
		if tw.has_plot(q) and Tribe.shown(q) and not Tribe.full(q) and not _plot(q).is_empty(): id = q; break
	if id == "": return
	var o := _node("go_ve"); var end := tw.plot_pos(id) + Vector3.UP * 0.3; var from := tw.player.global_position + Vector3.UP * 1.5
	for i in n:
		var s := MeshInstance3D.new(); s.mesh = Carry.mesh("wood"); s.material_override = Carry.mat(); o.add_child(s); s.scale = Vector3.ONE * 2.2
		var t := TeachFx.arc(s, from, end + Vector3(sin(i * 2.4) * 0.5, i * 0.05, cos(i * 2.4) * 0.5), 3.0, 0.7, i * 0.08)
		t.tween_callback(func() -> void:
			tw.vfx.ring(end, 1.2, Color("#ffd35a"), false, 0.3); Audio.sfx("do_go", 0.35, 0.1))
	var done := o.create_tween(); done.tween_interval(n * 0.08 + 1.6); done.tween_callback(o.queue_free)
