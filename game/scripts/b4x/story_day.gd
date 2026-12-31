class_name StoryDay
extends Node3D
## Diễn chuyện của một ngày trên đất săn theo data/story.json (chủ: Level). Con của hunt nên hết ngày là mất theo.
## TurtleWorld gọi tick() mỗi nhịp vật lý lúc hero ở dưới đất. Mỗi bước là một dict trong "steps":
##   ambush {at: [chỗ bụi], r, kinds, spread}   lure {kind, n, rock, into, at, from: [chỗ lợn], r}
##   break {into, from, r}   reach {at, r, look}   gather {target, n}   kill {kind, rock, at, r}   pick {at, r, look}   scene {scene, at}
## "pass": [a, b, c]: hero đã ở phía a·x + b·z > c (đi lối khác tới nơi) thì bỏ qua bước, KHÔNG đặt cờ.
const MISSES := 3          # lợn húc hụt chừng này lần thì gỗ tự đổ, đá tự vỡ
const POINT := ["ambush", "reach", "pick"]  # bước có chỗ đứng rõ: tới chỗ của bước sau thì các bước trước coi như đã bỏ qua
const SCENE := {"rumble": 2.4, "shadow": 3.6, "cry": 2.2, "stampede": 3.4}

var tw: TurtleWorld
var terrain: Terrain
var steps: Array = []
var idx: int = 0
var gathered: Dictionary = {}
var misses: int = 0
var look: Vector3 = Vector3.INF   # cảnh đang dẫn máy quay tới đâu
var _st: Dictionary = {}          # tạm của bước đang làm
var _says: Array = []             # thoại chờ hết đánh mới mở
var _bush: Dictionary = {}        # mã bước -> các cụm bụi
var _marks: Dictionary = {}       # mã bước -> hình (mảnh sừng, bóng thú, dấu kêu cứu)
var _started: int = -1
var _extra: bool = false
var _rng := RandomNumberGenerator.new()

func setup(t: TurtleWorld, ter: Terrain, z: TurtleZones) -> void:
	tw = t; terrain = ter; _rng.seed = 41; steps = (Story.day().get("steps", []) as Array).duplicate(true); name = "story"
	for s: Dictionary in steps: _prop(s, z)
	for q: Array in tw.def.get("tracks", []): _tracks({"at": [q[0], q[1]], "to": [q[2], q[3]], "size": q[4]}, z)  # vết móng rải thêm, to dần

func now() -> Dictionary: return steps[idx] if idx < steps.size() else {}
func done() -> bool: return idx >= steps.size()
static func _v(a: Array) -> Vector3: return Vector3(float(a[0]), 0, float(a[1]))
static func _spots(s: Dictionary, k: String = "at") -> Array:  # một điểm [x, z] hoặc nhiều điểm
	var a: Array = s.get(k, [])
	if a.is_empty(): return []
	return a.map(_v) if a[0] is Array else [_v(a)]
func _near(s: Dictionary, p: Vector3, r: float) -> bool: return _spots(s).any(func(q: Vector3) -> bool: return Vector2(p.x - q.x, p.z - q.z).length() < r)

# ---------------- cho HUD và mũi tên ----------------
func goal() -> Dictionary:  # cùng dạng goals của ngày thường: {type, target, n, have, text}
	var s := now()
	if s.is_empty(): return {}
	var o := {"type": "kill", "target": "any", "n": 1, "have": 0, "text": String(s.text_tay if s.has("text_tay") and not HudGate.spear() else s.get("text", "")), "pic": s.pic_tay if s.has("pic_tay") and not HudGate.spear() else s.get("pic", [])}  # chưa rèn được lao thì đừng bảo ném lao
	match String(s.type):
		"gather": o.type = "gather"; o.target = String(s.target); o.n = int(s.n); o.have = mini(int(s.n), int(gathered.get(s.target, 0)))
		"reach": o.type = "reach"
		"pick": o.type = "pick"
		"scene": o.type = "scene"
	return o

func aim() -> Dictionary:  # chỗ mũi tên chỉ, cùng dạng TurtleGuide.pick()
	var s := now()
	if s.is_empty(): return {}
	var p := tw.player.global_position; var e := _nearest(_st.get("foes", []), p)
	match String(s.type):
		"ambush":
			if e: return {"p": e.global_position, "e": e}
			return {"p": _closest(_spots(s), p)}
		"lure", "break":
			var o := terrain.find(String(s.into)) if terrain else {}
			return {} if o.is_empty() else {"p": _stand(s, o)}  # đứng trước khối, để con húc và khối thẳng hàng
		"gather": return tw.nearest_node(String(s.target), p)
		"kill": return {"p": e.global_position, "e": e} if e else {"p": _v(s.at)}
		"reach", "pick": return {"p": _v(s.at)}
	return {}

func _stand(s: Dictionary, o: Dictionary) -> Vector3:  # chỗ đứng dụ húc: sát khối, phía con thú lao tới
	var c: Vector3 = o.solid[0]; var e := _nearest(_st.get("foes", []), tw.player.global_position)
	var from: Vector3 = e.global_position if e else _spots(s, "from")[0]
	var d := from - c; d.y = 0.0
	if o.solid[1].z != 0.0:  # tường: đứng thẳng trước mặt tường
		var n := Vector3.BACK.rotated(Vector3.UP, float(o.solid[2]))
		return c + n * (1.0 if n.dot(d) > 0.0 else -1.0) * (float(o.solid[1].z) * 0.5 + 1.0)
	if o.type == "log": d = -_v(o.def.get("fall", [0, -1]))  # gỗ: đứng ở bờ, phía ngược hướng đổ
	return c + d.normalized() * (float(o.solid[1].x) * 0.5 + 0.9)

static func _closest(l: Array, p: Vector3) -> Vector3:
	var best: Vector3 = l[0]
	for q: Vector3 in l:
		if q.distance_to(p) < best.distance_to(p): best = q
	return best
static func _nearest(l: Array, p: Vector3) -> Enemy:
	var best: Enemy = null
	for q: Variant in l:
		if is_instance_valid(q) and not (q as Enemy).health.dead and (best == null or (q as Enemy).flat_dist(p) < best.flat_dist(p)): best = q
	return best
static func _alive(l: Array) -> int:
	return l.filter(func(q: Variant) -> bool: return is_instance_valid(q) and not (q as Enemy).health.dead).size()

## Quái của bước đã xong hay bị bỏ qua: rơi giáp đá, quay về chỗ cũ, không bám theo mãi.
func _retire(l: Array) -> void:
	for q: Variant in l:
		if not is_instance_valid(q) or (q as Enemy).health.dead: continue
		var e: Enemy = q
		if e.rock > 0:
			e.rock = 0; e.health.plate = 1.0; e.health.hold = false
			for r: Node3D in e._plates: r.queue_free()
			e._plates.clear(); tw.vfx.burst(e.global_position + Vector3.UP * e.mid, Color("#8d8a8e"), 12, 4.0)
		e.def = e.def.duplicate(); e.def["aggro"] = 0.0; e.set_meta("retired", true)
		e.home = e.get_meta("from", e.global_position); e._roam = e.home
		if e.state != Enemy.St.ATTACK: e._go(Enemy.St.IDLE, 0.5)

# ---------------- chạy chuỗi ----------------
func tick(dt: float, p: Vector3) -> void:
	if tw.player.health.dead: return
	_flush()
	if done():
		_after(); return
	if _started != idx: _enter()
	if _skip(p): return
	_bushes(p)
	var s := now()
	match String(s.type):
		"ambush": _ambush(s, p)
		"lure": _lure(s, p, dt)
		"break": _break(s, p, dt)
		"reach":
			if _near(s, p, float(s.get("r", 3.0))) or s.has("beyond") and _past(s.beyond, p): _finish()  # "beyond": sang tới phía ấy bằng lối nào cũng tính
		"gather":
			if int(gathered.get(s.target, 0)) >= int(s.n): _finish()
		"kill": _kill(s, p)
		"pick":
			if _near(s, p, float(s.get("r", 1.8))):
				var m: Node3D = _marks.get(s.id)
				if m: tw.vfx.ring(m.position, 1.6, Color("#ffd35a")); tw.vfx.burst(m.position + Vector3.UP, Color("#fff0c8"), 16, 4.0); m.visible = false
				Audio.sfx("jingle_mo_khoa", 0.8); _finish()
		"scene": _scene(s, p, dt)

func _enter() -> void:
	_started = idx; _st = {}; misses = 0; tw.story_step.emit(now(), idx, steps.size())

func _finish() -> void:  # bước làm xong: đặt cờ, nói câu của bước, sang bước kế
	var s := now(); _retire(_st.get("foes", []))
	if s.get("learn", false): Progress.add_xp(maxi(0, Progress.xp_need() - int(Progress.s.xp)))  # nhịp thẻ nét: xong bước này là lên đúng một cấp
	if s.has("mark"): Story.mark(String(s.mark))
	if s.has("say"): _say(String(s.say))
	idx += 1; tw.story_done.emit(String(s.id))
	if done(): tw.story_step.emit({}, idx, steps.size())

func _jump(to: int) -> void:  # bỏ qua: không cờ, không lời
	_retire(_st.get("foes", [])); look = Vector3.INF; idx = to
	if done(): tw.story_step.emit({}, idx, steps.size())

func _skip(p: Vector3) -> bool:
	var s := now()
	if s.has("pass") and _past(s.pass, p):
		if s.has("pass_say"): _say(String(s.pass_say))
		_jump(idx + 1); return true
	if String(s.type) == "ambush" and _st.has("foes"): return false  # đang đánh ổ phục kích thì làm cho xong
	for j in range(idx + 1, steps.size()):
		var q: Dictionary = steps[j]
		if String(q.type) in POINT and _near(q, p, float(q.get("r", 3.0))):
			_jump(j); return true
	return false

static func _past(l: Array, p: Vector3) -> bool: return float(l[0]) * p.x + float(l[1]) * p.z > float(l[2])
func _say(k: String) -> void:
	if not Story.moment(k).is_empty() or not Story.pic(k).is_empty(): _says.append(k)
func _flush() -> void:  # không mở thoại giữa lúc đang đánh
	if _says.is_empty() or tw.in_fight(): return
	tw.tell(_says.pop_front())

func _after() -> void:  # hết việc: nhiều nhất một tốp nhỏ, nếu dữ liệu bảo
	var l: Array = tw.def.get("extra", [])
	if _extra or l.is_empty() or tw.in_fight() or tw.cyc.phase != DayCycle.P.DAY or tw.cyc.left < 25.0: return
	var o := tw._spot_near(tw.player.global_position)
	if o == Vector3.INF: return
	_extra = true
	for i in l.size(): tw._come(l[i], o + Vector3((i % 2) * 1.3, 0, (i / 2) * 1.3))

# ---------------- quái của chuyện ----------------
func _spawn(kind: String, p: Vector3, rock: int = 0, wake: bool = true) -> Enemy:
	var e := tw.spawn(kind, p); e.set_meta("from", p)
	if rock > 0: e.give_rock(rock)
	tw.vfx.burst(p + Vector3.UP * 0.4, Color("#d8c8a0"), 10, 4.0)
	if wake: e.home = tw.player.global_position; e.alert()
	return e

## TurtleWorld.spawn() gọi cho mọi con trên đất săn: con nào húc vào tường, gỗ, đá thì chuyện biết.
func watch(e: Enemy) -> void: e.crashed.connect(_on_crash.bind(e))

func _on_crash(col: Object, p: Vector3, e: Enemy) -> void:
	if terrain == null: return
	var o := terrain.by_body(col)
	if o.is_empty():  # không biết đụng gì: xét theo chỗ đụng, khối trong tầm thân nó
		for q: Dictionary in terrain.blocks:
			if q.type in ["wall", "log", "boulder"] and terrain.dist(q, p) < float(e.def.radius) + 0.5: o = q; break
	if o.is_empty(): return
	var s := now(); var mine: bool = not s.is_empty() and String(s.type) in ["lure", "break"] and String(s.get("into", "")) == o.id
	if mine: _st["hit"] = e.get_instance_id()
	var id: String = o.id
	match String(o.type):
		"wall":
			if terrain.break_wall(id): _opened("break", id)
		"log":
			_push_log(id)
		"boulder":
			if mine: _finish()

func _push_log(id: String) -> void:  # gỗ mục cần hai cú: cú đầu nghiêng và nứt, cú hai mới đổ
	var k := terrain.hit_log(id)
	if k == 2: _opened("lure", id)
	elif k == 1:
		var s := now()
		if s.has("say_hit"): _say(String(s.say_hit))

func on_strong_hit(p: Vector3, r: float) -> void:  # Combat gọi khi lao nặng, Sỏi khổng lồ chạm đất hay tường
	if terrain == null: return
	var id := terrain.strong_hit(p, r)
	if id != "": _opened("break", id)

func _opened(type: String, id: String) -> void:  # tường vỡ, cầu hạ thật: đặt cờ dù đang ở bước nào, rồi xong bước ấy
	for i in steps.size():
		var q: Dictionary = steps[i]
		if String(q.type) != type or String(q.get("into", "")) != id: continue
		if i == idx: _finish()
		else:
			if q.has("mark"): Story.mark(String(q.mark))
			if q.has("say"): _say(String(q.say))
			steps.remove_at(i)  # bước ấy không còn gì để làm
			if i < idx: idx -= 1; _started = idx
		return

# ---------------- từng kiểu bước ----------------
func _ambush(s: Dictionary, p: Vector3) -> void:
	if not _st.has("foes"):
		if not _near(s, p, float(s.get("r", 6.0))): return
		var at := _spots(s); var l: Array = s.kinds; var foes: Array = []
		if not s.get("spread", false) and at.size() > 1: at = [_closest(at, p)]
		for i in l.size():
			var b: Vector3 = at[i % at.size()]; var o := Vector3(cos(i * 2.4), 0, sin(i * 2.4)) * (0.9 if l.size() > at.size() else 0.3)
			var e := _spawn(l[i], b + o); foes.append(e); _leap(e)
		for b: Vector3 in at: tw.vfx.burst(b + Vector3.UP * 0.8, Color("#8fbf4a"), 18, 5.0)
		Audio.sfx("canh_bao_bo", 0.8); tw.shake(0.12); _st["foes"] = foes
	elif _alive(_st.foes) == 0: _finish()

func _leap(e: Enemy) -> void:  # nhảy bật ra khỏi bụi
	var m: Node3D = e._model
	if m == null: return
	var t := m.create_tween(); t.tween_property(m, "position:y", 1.1, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT); t.tween_property(m, "position:y", 0.0, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

func _lure(s: Dictionary, p: Vector3, dt: float) -> void:
	var o := terrain.find(String(s.into))
	if o.is_empty(): _finish(); return  # khối đã đổ từ trước
	var from := _spots(s, "from"); var kind := String(s.kind)
	if not _st.has("foes"):
		if Vector2(p.x - o.solid[0].x, p.z - o.solid[0].z).length() > float(s.get("r", 11.0)): return
		var foes: Array = []
		for i in int(s.get("n", 1)): foes.append(_spawn(kind, from[i % from.size()], int(s.get("rock", 1))))
		Audio.sfx("canh_bao_bo", 0.8); _st["foes"] = foes; _st["was"] = {}; _st["t"] = 0.0
		if s.has("say_start"): _say(String(s.say_start))
		return
	var was: Dictionary = _st.was
	for e: Variant in (_st.foes as Array).duplicate():
		if not is_instance_valid(e) or (e as Enemy).health.dead:  # bị giết trước khi húc vào: tính một lần hụt
			(_st.foes as Array).erase(e); misses += 1
			continue
		var q: Enemy = e; var id := q.get_instance_id()
		if was.get(id, -1) == Enemy.St.ATTACK and q.state != Enemy.St.ATTACK and int(_st.get("hit", 0)) != id: misses += 1
		was[id] = q.state
		if q.state == Enemy.St.IDLE and q.flat_dist(p) < 12.0: q.home = p; q.alert()  # lỡ chạy xa quá mà quay về: hero lại gần thì đuổi tiếp
	if misses >= MISSES:
		var into: String = o.id
		if o.type == "log":
			if terrain.drop_log(into): _opened("lure", into)  # hụt đủ ba lần: gỗ tự đổ hẳn
		else:
			terrain.shatter(into)
			for q: Variant in _st.foes:
				if is_instance_valid(q) and not q.health.dead: q.give_rock(0); q.stagger(2.0)
			_finish()
		return
	if _alive(_st.foes) == 0:
		_st["t"] = float(_st.t) + dt
		if float(_st.t) > 1.5: _st["t"] = 0.0; (_st.foes as Array).append(_spawn(kind, _fresh(from, p), int(s.get("rock", 1))))

static func _fresh(from: Array, p: Vector3) -> Vector3:  # con mới chạy ra từ chỗ xa hero nhất
	var best: Vector3 = from[0]
	for q: Vector3 in from:
		if q.distance_to(p) > best.distance_to(p): best = q
	return best

func _break(s: Dictionary, p: Vector3, dt: float) -> void:
	var o := terrain.find(String(s.into))
	if o.is_empty(): _finish(); return
	var far := Vector2(p.x - o.solid[0].x, p.z - o.solid[0].z).length(); var r := float(s.get("r", 12.0))
	if not _st.has("told") and far < r - 2.0:
		_st["told"] = true
		if s.has("say_start"): _say(String(s.say_tay if s.has("say_tay") and not HudGate.spear() else s.say_start))
	if not s.has("from") or far > r: return
	var foes: Array = _st.get("foes", [])
	_st["t"] = float(_st.get("t", 2.0)) + dt
	if _alive(foes) == 0 and float(_st.t) > 3.0 and int(_st.get("sent", 0)) < MISSES:  # con lợn cho người chưa rèn được lao
		_st["t"] = 0.0; _st["sent"] = int(_st.get("sent", 0)) + 1; _st["foes"] = [_spawn(String(s.get("kind", "wild_boar")), _v(s.from), int(s.get("rock", 1)))]

func _kill(s: Dictionary, p: Vector3) -> void:
	if not _st.has("foes"):
		if not _near(s, p, float(s.get("r", 12.0))): return
		var e := _spawn(String(s.kind), _v(s.at), int(s.get("rock", 0)), false); _st["foes"] = [e]
		Audio.sfx("canh_bao_bo", 0.9); tw.shake(0.15)
	elif _alive(_st.foes) == 0: _finish()

# ---------------- cảnh ----------------
func _scene(s: Dictionary, p: Vector3, dt: float) -> void:
	var k := String(s.scene)
	if not _st.has("t"):
		if tw.in_fight() or not _says.is_empty(): return
		_st["t"] = 0.0; _st["beat"] = 0
	var t: float = float(_st.t) + dt; _st["t"] = t
	match k:
		"rumble": _rumble(t, p)
		"shadow": _shadow(s, t)
		"cry": _cry(s, t, p)
		"stampede": _stampede(t, p)
	if t >= float(SCENE.get(k, 1.0)):
		look = Vector3.INF; _finish()

func _beat(n: int) -> bool:  # việc thứ n của cảnh, mỗi việc một lần
	if int(_st.beat) > n: return false
	_st["beat"] = n + 1; return true

func _stampede(t: float, p: Vector3) -> void:  # đàn thú nhỏ chạy tán loạn ngang qua hero: chỉ để nhìn, không đánh được
	for w in 3:
		if t < w * 0.55 or not _beat(w): continue
		Audio.sfx("canh_bao_bo", 0.7); tw.shake(0.12)
		if w == 0: _birds(p)
		for i in 5:
			var n := Node3D.new(); add_child(n); var m: Node3D = Data.model("creatures", "enemy_wild_monkey" if (i + w) % 3 == 0 else "enemy_rock_lizard").instantiate(); n.add_child(m); Toon.apply(m, false, 0.9, false); n.scale = Vector3.ONE * _rng.randf_range(0.55, 0.8)
			var a := p + Vector3(9.0 + _rng.randf_range(0, 3), 0, -5.5 + i * 2.1 + _rng.randf_range(-0.5, 0.5)); var b := a + Vector3(-20.0, 0, _rng.randf_range(-1.0, 3.0))
			n.position = a; m.rotation.y = atan2(b.x - a.x, b.z - a.z)
			var ap := Toon.anim(m)
			if ap and ap.has_animation("run"): Toon.loops(ap, ["run"]); ap.play("run"); ap.speed_scale = 1.7
			var tn := n.create_tween(); tn.tween_interval(i * 0.07); tn.tween_property(n, "position", b, _rng.randf_range(1.8, 2.3)); tn.tween_callback(n.queue_free)

func _rumble(t: float, p: Vector3) -> void:  # đất rung, chim bay, bụi đá từ sườn xa: chưa thấy gì
	if _beat(0): tw.rumble.emit(0.5); tw.shake(0.3); Audio.sfx("rua_buoc", 1.0, 0.0); Audio.buzz(60); _birds(p)
	if t >= 0.7 and _beat(1):
		tw.rumble.emit(0.8); tw.shake(0.45); Audio.sfx("da_roi", 1.0); Audio.sfx("rua_buoc", 1.0, 0.0); Audio.buzz(90)
		for i in 7: tw.vfx.burst(p + Vector3(-5.0 + i * 1.6, 0.3, -8.0 - (i % 3)), Color("#8d8a8e"), 12, 5.0)
	if t >= 1.5 and _beat(2):
		tw.rumble.emit(1.0); tw.shake(0.5); Audio.sfx("da_roi", 0.8); Audio.sfx("rua_buoc", 1.0, 0.0)
		for i in 5: var a: Vector3 = p + Vector3(_rng.randf_range(-4, 4), 0.1, _rng.randf_range(-6, 2)); tw.vfx.burst(a, Color("#e8dcc4"), 8, 3.0)

func _birds(p: Vector3) -> void:
	for i in 6:
		var b := Node3D.new(); add_child(b); var m: Node3D = Data.model("creatures", "bird_carrier").instantiate(); b.add_child(m); Toon.apply(m, false, 0.8, false); b.scale = Vector3.ONE * 0.28
		var a := p + Vector3(_rng.randf_range(-4, 3), 0.6, _rng.randf_range(-8, -3)); b.position = a; var to := a + Vector3(_rng.randf_range(3, 9), _rng.randf_range(7, 10), _rng.randf_range(2, 8)); m.rotation.y = atan2(to.x - a.x, to.z - a.z)
		var ap := Toon.anim(m)
		if ap: Toon.loops(ap, ["fly"]); ap.play("fly"); ap.speed_scale = 1.6
		var tn := b.create_tween(); tn.tween_interval(i * 0.09); tn.tween_property(b, "position", to, 1.5).set_trans(Tween.TRANS_SINE); tn.tween_callback(b.queue_free)

func _shadow(s: Dictionary, t: float) -> void:  # bóng thú có sừng đứng xa trên gờ: máy quay lướt tới, mắt và hoa văn ngọc sáng một nhịp, nó rống rồi quay đi
	var m: Node3D = _marks.get(s.id)
	if m == null: return
	var at := Vector3(m.position.x, 0, m.position.z)
	if _beat(0): m.visible = true; look = at + Vector3(0, 0, float(s.get("back", 8.0))); tw.vfx.ring(at + Vector3(0, 0, 2.2), 2.5, Color("#3a2a44"))
	if t >= 1.2 and _beat(1):
		Audio.sfx("boss_xuat_hien", 1.0, 0.0); tw.shake(0.45); Audio.buzz(80); tw.rumble.emit(0.7); tw.vfx.ring(at + Vector3(0, 0, 2.2), 6.0, Color("#ff7a4a"))
		var tn := m.create_tween(); tn.tween_method(func(k: float) -> void: _lit(m, k), 0.0, 1.0, 0.3); tn.tween_interval(0.5); tn.tween_method(func(k: float) -> void: _lit(m, k), 1.0, 0.15, 0.4)
		var ap: AnimationPlayer = m.get_meta("ap")
		if ap and ap.has_animation("stomp"): ap.play("stomp", 0.15)
	if t >= 2.4 and _beat(2):
		look = Vector3.INF; _lit(m, 0.0)
		var tn := m.create_tween(); tn.tween_property(m.get_meta("model"), "rotation:y", PI, 0.45).set_trans(Tween.TRANS_SINE); tn.tween_property(m, "position", m.position + Vector3(0, -3.6, -5.0), 1.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN); tn.tween_callback(func() -> void: m.visible = false)
		var ap: AnimationPlayer = m.get_meta("ap")
		if ap and ap.has_animation("walk"): Toon.loops(ap, ["walk"]); ap.play("walk", 0.2)

static func _lit(m: Node3D, k: float) -> void:  # k 0..1: mắt và hoa văn ngọc sáng lên
	for q: ShaderMaterial in m.get_meta("mats"): q.set_shader_parameter("glow_k", lerpf(1.0, 5.0, k))
	for q: Sprite3D in m.get_meta("eyes"): q.modulate.a = k

static func _halo(parent: Node3D, col: Color, size: float, p: Vector3, over: bool) -> Sprite3D:  # quầng sáng tròn: nền ngược sáng sau lưng, hoặc đốm mắt
	var g := GradientTexture2D.new(); g.width = 64; g.height = 64; g.fill = GradientTexture2D.FILL_RADIAL; g.fill_from = Vector2(0.5, 0.5); g.fill_to = Vector2(0.5, 0.0)
	var gr := Gradient.new(); gr.set_color(0, col); gr.set_color(1, Color(col, 0.0)); g.gradient = gr
	var o := Sprite3D.new(); o.texture = g; o.billboard = BaseMaterial3D.BILLBOARD_ENABLED; o.pixel_size = size / 64.0; o.position = p; o.no_depth_test = over; o.render_priority = 5 if over else -1; parent.add_child(o); return o

func _cry(s: Dictionary, t: float, p: Vector3) -> void:  # tiếng kêu cứu: dấu chỉ hướng nhấp nháy về phía đó
	var to := _v(s.at) - p; to.y = 0.0; var d := to.normalized()
	var m: Node3D = _marks.get(s.id)
	if m: m.visible = true; m.position = p + Vector3(clampf(d.x * 4.0, -3.8, 3.8), 2.0, clampf(d.z * 4.0, -6.0, 5.0)) + d * sin(t * 9.0) * 0.25
	for i in 3:
		if t >= i * 0.6 and _beat(i):
			Audio.sfx("pet_khi_keu", 1.0, 0.25); Audio.sfx("chat_go", 0.7); tw.vfx.ring(p + d * (3.5 + i * 1.5), 0.8 + i * 0.5, Color("#ffd35a"))
	if t >= float(SCENE.cry) - 0.05 and m: m.visible = false

# ---------------- đồ trên đất ----------------
func _bushes(p: Vector3) -> void:  # bụi của ổ phục kích rung khi hero lại gần: báo trước, không cần chữ
	var s := now(); var live: bool = String(s.type) == "ambush" and not _st.has("foes")
	var k := Time.get_ticks_msec() * 0.001
	for id: String in _bush:
		for b: Node3D in _bush[id]:
			var on: bool = live and id == String(s.id) and Vector2(p.x - b.position.x, p.z - b.position.z).length() < 13.0
			b.rotation.z = sin(k * 31.0) * 0.14 if on else 0.0; b.rotation.x = sin(k * 23.0) * 0.08 if on else 0.0
			if on and Engine.get_physics_frames() % 24 == 0: tw.vfx.burst(b.position + Vector3.UP, Color("#8fbf4a"), 4, 2.5)

func _prop(s: Dictionary, z: TurtleZones) -> void:
	if String(s.type) == "ambush":
		var l: Array = []
		for p: Vector3 in _spots(s):
			var o := Node3D.new(); add_child(o); o.position = p; l.append(o)
			for q: Array in [["env_fern_cluster", Vector3.ZERO, 1.55], ["env_bush_berries", Vector3(0.9, 0, -0.5), 1.0], ["env_fern_cluster", Vector3(-0.9, 0, 0.3), 1.1]]:
				var n: Node3D = Data.model("env", q[0]).instantiate(); o.add_child(n); n.position = q[1]; n.scale = Vector3.ONE * float(q[2]); n.rotation.y = _rng.randf() * TAU; Toon.apply(n, false, 0.8, true, Color(0.92, 1.08, 0.82))
			z.keep(p, 2.2)
		_bush[String(s.id)] = l
	match String(s.get("look", "")):
		"track": _tracks(s, z)
		"horn": _marks[s.id] = horn(self, _v(s.at), 1.7); z.keep(_v(s.at), 2.5)
		"bag": _marks[s.id] = _bag(_v(s.at)); z.keep(_v(s.at), 2.0)
		"broken": _broken_trees(_v(s.at), z)
	if String(s.get("scene", "")) == "shadow": _marks[s.id] = _beast(s)
	if String(s.get("scene", "")) == "cry":
		var m := Sprite3D.new(); m.texture = Data.icon("warn"); m.billboard = BaseMaterial3D.BILLBOARD_ENABLED; m.no_depth_test = true; m.render_priority = 6; m.pixel_size = 1.5 / maxf(1.0, m.texture.get_width()); m.visible = false; add_child(m); _marks[s.id] = m

func _bag(p: Vector3) -> Node3D:  # túi vải đỏ của Bụp bỏ lại, lông chim cắm trên nắp
	var o := Node3D.new(); add_child(o); o.position = p
	var body := SphereMesh.new(); body.radius = 0.45; body.height = 0.7; body.radial_segments = 10; body.rings = 5
	var red := Toon.make(null, 0.0); red.set_shader_parameter("tex", Terrain._tex(Color("#d8503c"), 0.04, 0.07))
	Terrain._mesh(o, body, red, true).position = Vector3(0, 0.3, 0)
	Terrain._box(o, Terrain._mat("wood_end"), Vector3(0.55, 0.14, 0.4), Vector3(0, 0.62, 0), 0.3)
	Terrain._box(o, Terrain._mat("wood"), Vector3(0.95, 0.07, 0.1), Vector3(0.3, 0.08, 0.4), -0.6)
	Terrain._box(o, Terrain._mat("wall"), Vector3(0.14, 0.7, 0.04), Vector3(-0.18, 0.95, 0), 0.4, 0.45)
	_halo(o, Color(1.0, 0.85, 0.35, 0.55), 2.6, Vector3(0, 0.45, 0), false)
	return o

func _broken_trees(p: Vector3, z: TurtleZones) -> void:  # cây đổ rạp một hàng: có thứ rất to vừa đi qua
	for i in 4:
		var n: Node3D = Data.model("env", "env_hollow_log").instantiate(); add_child(n); Toon.apply(n, false, 0.8, true, Color(1.05, 0.95, 0.85))
		var q := p + Vector3(-3.0 + i * 1.9, 0.0, -2.2 - (i % 2) * 1.1); n.position = q; n.rotation.y = 1.1 + i * 0.25; n.scale = Vector3(1.25, 0.8, 0.8); z.keep(q, 2.0)
		var leaf: Node3D = Data.model("env", "env_fern_cluster").instantiate(); add_child(leaf); Toon.apply(leaf, false, 0.8, false); leaf.position = q + Vector3(1.6, 0, -0.6); leaf.scale = Vector3.ONE * 1.3

func _tracks(s: Dictionary, z: TurtleZones) -> void:  # vết móng to in xuống đất, hai ngón, đi thành hàng tới chỗ kế
	var at := _v(s.at); var to := _v(s.to); var d := (to - at).normalized(); var side := Vector3(-d.z, 0, d.x); var sc := float(s.get("size", 1.0))
	var m := StandardMaterial3D.new(); m.albedo_color = Color(0.17, 0.10, 0.06, 0.58); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var c := at + d * (i * 1.9 * sc - 1.0) + side * (0.55 * sc if i % 2 else -0.55 * sc) + Vector3.UP * 0.035
		for toe: float in [-1.0, 1.0]:  # hai ngón móng chụm mũi
			var o := c + side * toe * 0.27 * sc
			for k in 10:
				st.add_vertex(o)
				for a: float in [TAU * k / 10.0, TAU * (k + 1) / 10.0]:
					var tip := maxf(0.0, cos(a))
					st.add_vertex(o + d * cos(a) * (0.46 + 0.22 * tip * tip * tip) * sc + side * (sin(a) * 0.21 * sc * (1.0 - 0.6 * tip) - toe * tip * 0.14 * sc))  # mũi móng nhọn, quặp vào nhau
		z.keep(c, 0.8)
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)

static func horn(parent: Node3D, p: Vector3, sc: float) -> Node3D:  # mảnh sừng mẻ: sừng cong màu ngà, gãy lởm chởm ở gốc
	var o := Node3D.new(); parent.add_child(o); o.position = p
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings: Array = []
	for i in 9:
		var k := i / 8.0; var c := Vector3(sin(k * 1.9) * 1.15 - 0.6, 0.30 + k * k * 1.25, 0.0) * sc; var r := 0.36 * (1.0 - k * 0.92) * sc
		var tang := Vector3(cos(k * 1.9) * 2.2, k * 2.5, 0.0).normalized(); var u := tang.cross(Vector3.BACK).normalized(); var v := u.cross(tang)
		var l: Array = []
		for j in 7:
			var a := TAU * j / 7.0
			l.append(c + (u * cos(a) + v * sin(a)) * r * (1.0 + (0.16 if i % 2 == 0 else 0.0)) + (tang * (0.16 if j % 2 else -0.08) * sc if i == 0 else Vector3.ZERO))
		rings.append(l)
	for i in 8:
		for j in 7:
			var a: Vector3 = rings[i][j]; var b: Vector3 = rings[i][(j + 1) % 7]; var c: Vector3 = rings[i + 1][(j + 1) % 7]; var e: Vector3 = rings[i + 1][j]
			for q: Array in [[a, c, b], [a, e, c]]:
				for w: Vector3 in q: st.set_uv(Vector2(j / 7.0, i / 8.0)); st.add_vertex(w)
	for j in 7:  # mặt gãy
		for w: Vector3 in [Vector3(-0.6, 0.30, 0.0) * sc, rings[0][j], rings[0][(j + 1) % 7]]: st.set_uv(Vector2(0.5, 0.5)); st.add_vertex(w)
	st.generate_normals()
	var m := Toon.make(null, 0.0); m.set_shader_parameter("tex", Terrain._tex(Color("#eadfbe"), 0.10, 0.04))
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m; o.add_child(mi)
	return o

func _beast(s: Dictionary) -> Node3D:  # bóng Vua Sừng Đá: model trùm sẵn có, tô tối, ngả người ra sau cho máy quay từ trên nhìn vẫn thấy đứng thẳng
	var o := Node3D.new(); add_child(o); o.position = Vector3(float(s.at[0]), float(s.get("y", 2.4)), float(s.at[1]))
	_halo(o, Color(1.0, 0.62, 0.30, 0.75), 9.0, Vector3(0, 1.6, -2.2), false)
	var tilt := Node3D.new(); o.add_child(tilt); tilt.rotation.x = -float(s.get("lean", 0.5))
	var d := Data.enemy("stonehorn_king"); var m: Node3D = Data.model("creatures", d.model).instantiate(); tilt.add_child(m); m.scale = Vector3.ONE * float(d.get("scale", 1.0)) * float(s.get("sc", 0.7))
	var mats: Array = Toon.apply(m, true, 0.0)
	for q: ShaderMaterial in mats: q.set_shader_parameter("tint", Color(0.10, 0.08, 0.15)); q.set_shader_parameter("rim", 1.1); q.set_shader_parameter("glow_k", 1.0)
	var ap := Toon.anim(m)
	if ap: Toon.loops(ap, ["idle"]); ap.play("idle")
	var eyes: Array = []
	for x: float in [-1.0, 1.0]:
		var at := Vector3(x * float(s.get("eye_x", 0.28)), float(s.get("eye_y", 2.0)), float(s.get("eye_z", 0.9))) * float(s.get("sc", 0.7)) / 0.7
		var e := _halo(tilt, Color(0.45, 1.0, 0.9, 1.0), 0.6, at, true); e.modulate.a = 0.0; eyes.append(e)
	o.set_meta("model", m); o.set_meta("ap", ap); o.set_meta("mats", mats); o.set_meta("eyes", eyes); o.visible = bool(s.get("shown", true))
	return o
