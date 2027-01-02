class_name StoryDay
extends Node3D
## Diễn chuyện của một ngày trên đất săn theo data/story.json (chủ: Level). Con của hunt nên hết ngày là mất theo.
## TurtleWorld gọi tick() mỗi nhịp vật lý lúc hero ở dưới đất. Mỗi bước là một dict trong "steps":
##   ambush {at: [chỗ bụi], r, kinds, spread}   lure {kind, n, rock, into, at, from: [chỗ lợn], r}
##   break {into, from, r}   reach {at, r, look}   gather {target, n}   kill {kind, rock, at, r}   pick {at, r, look}   scene {scene, at, near, flee}
##   rescue {who, kinds, at, r}: người bị vây đứng sẵn từ sáng, cứu lúc nào cũng tính.   lure "demo": [x, z] đá nhỏ con lợn húc hụt cho xem.
##   kill có thêm: "early" đứng sẵn từ đầu, "look_to" nhìn về đâu, "foe" chỉ số riêng của con này, "block" đá mốc húc vào thì choáng "stun" giây,
##   "kinds": cả tốp; "word2"/"pic2": chữ và hình sau khi con giáp đá hết giáp; "block" nhận nhiều mã đá.
##   cage, chase, smash, choice, heart: xem StoryActs.
##   "loot" {stone: n}: xong bước thì đá mốc vỡ, đồ bay vào bao. Bước nào cũng có "word" (chữ ngắn cho ô việc).
## Người được cứu: theo hero, hero đứng rảnh thì chạy trước vài mét theo đường tới việc kế và vẫy; ở trảng gỗ thì chặt cạnh (chỉ diễn).
## Việc ngoài chuỗi (người chạy theo, mảnh ấm trên lưng, đá lở, sỏi nảy, tường rơi vụn) chạy ở _actors, không chặn bước nào.
## "pass": [a, b, c]: hero đã ở phía a·x + b·z > c (đi lối khác tới nơi) thì bỏ qua bước, KHÔNG đặt cờ.
const MISSES := 3          # lợn húc hụt chừng này lần thì gỗ tự đổ, đá tự vỡ
const POINT := ["ambush", "rescue", "reach", "pick"]  # bước có chỗ đứng rõ: tới chỗ của bước sau thì các bước trước coi như đã bỏ qua
const SCENE := {"rumble": 2.4, "shadow": 3.6, "cry": 2.2, "open": 3.6}
const FLEE := 3.6          # đất rung kèm đàn thú chạy
const CHEST_NEAR := 12.0  # rương lộ ra ở bước gom mà gần chừng này thì mũi tên chỉ rương
const CHEST_WOOD := 5      # rương mở trong bước gom nhả thêm ngần này gỗ
const REVEAL := 1.2        # đá vừa nứt đôi: chừng này giây sau mới nhặt được, cho kịp nhìn
const SLIDE := 5.5         # đá lở dọc đường về
const WARN := 1.3          # vòng đỏ báo trước chừng này giây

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
var res: Dictionary = {}          # người bị vây: {s, n, ap, mark, foes, state: "vay"|"theo"|"ve", t}
var ember: Node3D                 # mảnh đá ấm: trong đá vỡ, rồi trên lưng hero
var _ember_t: float = -1.0        # >= 0: đã lộ ra chừng này giây
var slide: Dictionary = {}        # đá lở: {wait, t, next, marks, hits}
var _peb: float = 0.6             # nhịp ném sỏi thử vào tường
var _crumb: float = 0.0           # nhịp vụn rơi ở tường nứt
var _pre: Dictionary = {}          # mã bước -> con đứng sẵn từ đầu ("early")
var _idle: float = 0.0             # hero đứng rảnh bao lâu: đủ thì bạn chạy trước dẫn đường
var _chop_t: float = 0.0
var acts: StoryActs                # việc riêng của ngày 4 tới 7, null khi ngày này không có

func setup(t: TurtleWorld, ter: Terrain, z: TurtleZones) -> void:
	tw = t; terrain = ter; _rng.seed = 41; steps = (Story.day().get("steps", []) as Array).duplicate(true); name = "story"
	for s: Dictionary in steps: _prop(s, z)
	if Story.late(): acts = StoryLate.new(); add_child(acts); acts.setup(self, z)
	elif steps.any(func(s: Dictionary) -> bool: return String(s.type) in StoryActs.TYPES): acts = StoryActs.new(); add_child(acts); acts.setup(self, z)
	for s: Dictionary in steps:
		if String(s.type) == "kill" and s.get("early", false): _pre[s.id] = _foe(s, false)
	for q: Array in tw.def.get("tracks", []): _tracks({"at": [q[0], q[1]], "to": [q[2], q[3]], "size": q[4]}, z)  # vết móng rải thêm, to dần

func now() -> Dictionary: return steps[idx] if idx < steps.size() else {}
func done() -> bool: return idx >= steps.size()
func calm() -> bool: return done() or String(now().type) in ["reach", "trail", "see", "gather", "haul", "free", "stone", "brood", "lead"] and not tw.in_fight()  # chương sau: tốp quái thường vẫn tới, trừ lúc đang diễn việc gấp
static func _v(a: Array) -> Vector3: return Vector3(float(a[0]), 0, float(a[1]))
static func _spots(s: Dictionary, k: String = "at") -> Array:  # một điểm [x, z] hoặc nhiều điểm
	var a: Array = s.get(k, [])
	if a.is_empty(): return []
	return a.map(_v) if a[0] is Array else [_v(a)]
func _near(s: Dictionary, p: Vector3, r: float) -> bool: return _spots(s).any(func(q: Vector3) -> bool: return Vector2(p.x - q.x, p.z - q.z).length() < r)

# ---------------- cho HUD và mũi tên ----------------
func need() -> Dictionary:  # hết việc mà ô bày theo chuyện còn thiếu đồ (rơi mất vì về trễ, chưa đủ gỗ): {res, n, have}
	for id: String in Story.day().get("free", {}):
		if Tribe.lv(id) > 0 or not Tribe.shown(id): continue
		var left := Tribe.left(id)
		for k: String in left:
			var have := Progress.have(k) + int(tw.bag.get(k, 0))
			if have < int(left[k]): return {"res": k, "n": int(left[k]), "have": have}
	return {}

func goal() -> Dictionary:  # cùng dạng goals của ngày thường: {type, target, n, have, text}
	var s := now()
	if s.is_empty():
		var q := need()
		return {} if q.is_empty() or q.res != "wood" else {"type": "gather", "target": q.res, "n": q.n, "have": q.have, "text": "Chặt gỗ", "word": "Chặt gỗ", "pic": [q.res]}
	var o := {"type": "kill", "target": "any", "n": 1, "have": 0, "text": String(s.text_tay if s.has("text_tay") and not HudGate.armed() else s.get("text", "")), "pic": s.pic_tay if s.has("pic_tay") and not HudGate.armed() else s.get("pic", []), "word": String(s.get("word", ""))}  # chưa rèn được lao thì đừng bảo ném lao
	match String(s.type):
		"gather": o.type = "gather"; o.target = String(s.target); o.n = int(s.n); o.have = mini(int(s.n), _got(s))
		"rescue": o.type = "kill"; o.n = (s.kinds as Array).size(); o.have = o.n - _alive(res.get("foes", []))
		"reach": o.type = "reach"
		"pick": o.type = "pick"
		"scene": o.type = "scene"
		_:
			if acts and StoryLate.knows(String(s.type)): acts.goal(s, o)
	return o

func _got(s: Dictionary) -> int:  # "fill": tính cả đồ đã có ở kho và phần đã góp vào công trình ấy, khỏi bắt gom lại từ đầu
	var k := String(s.target)
	if not s.has("fill"): return int(gathered.get(k, 0))
	if Tribe.lv(String(s.fill)) > 0: return int(s.n)
	return int(s.n) - int(Tribe.left(String(s.fill)).get(k, 0)) + Progress.have(k) + int(tw.bag.get(k, 0))

func aim() -> Dictionary:  # chỗ mũi tên chỉ, cùng dạng TurtleGuide.pick()
	var s := now()
	if s.is_empty():
		var q := need()
		return {} if q.is_empty() else tw.nearest_node(String(q.res), tw.player.global_position)
	var p := tw.player.global_position; var e := _nearest(_st.get("foes", []), p)
	match String(s.type):
		"ambush":
			if e: return {"p": e.global_position, "e": e}
			return {"p": _closest(_spots(s), p)}
		"rescue":
			var f := _nearest(res.get("foes", []), p)
			return {"p": f.global_position, "e": f} if f else {"p": _v(s.at)}
		"scene": return {"p": _v(s.near)} if s.has("near") else {}
		"lure", "break":
			if _st.has("demo") and e == null: return {}
			var o := terrain.find(String(s.into)) if terrain else {}
			return {} if o.is_empty() else {"p": _stand(s, o)}  # đứng trước khối, để con húc và khối thẳng hàng
		"gather":
			if tw._special.has("chest"):  # gò vừa lộ rương: còn đó mà ở gần thì rủ người ta mở
				var c := tw.special_pos("chest")
				if Vector2(p.x - c.x, p.z - c.z).length() < CHEST_NEAR: return {"p": c}
			return tw.nearest_node(String(s.target), p)
		"kill":
			if e and e.rock > 0 and s.has("block"):  # còn giáp: chỉ tới chỗ đứng sau tảng đá gần nhất, không chỉ vào con thú
				var o := _block_near(s, p)
				if not o.is_empty(): var d: Vector3 = o.solid[0] - e.global_position; d.y = 0.0; return {"p": o.solid[0] + d.normalized() * (float(o.solid[1].x) * 0.5 + 1.0)}
			return {"p": e.global_position, "e": e} if e else {"p": _v(s.at)}
		"reach", "pick": return {"p": _v(s.at)}
	return acts.aim(s, p) if acts else {}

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
		_bare(e)
		e.def = e.def.duplicate(); e.def["aggro"] = 0.0; e.set_meta("retired", true)
		e.home = e.get_meta("from", e.global_position); e._roam = e.home
		if e.state != Enemy.St.ATTACK: e._go(Enemy.St.IDLE, 0.5)

func _bare(e: Enemy) -> void:  # giáp đá rơi hết
	if e.rock <= 0: return
	e.rock = 0; e.health.plate = 1.0; e.health.hold = false
	for r: Node3D in e._plates: r.queue_free()
	e._plates.clear(); tw.vfx.burst(e.global_position + Vector3.UP * e.mid, Color("#8d8a8e"), 12, 4.0)
static func _blocks(s: Dictionary) -> Array: return s.block if s.get("block") is Array else ([s.block] if s.has("block") else [])  # đá mốc của bước "kill": một mã hoặc nhiều mã
func _block_near(s: Dictionary, p: Vector3) -> Dictionary:  # tảng gần người chơi nhất; đã chỉ tảng nào thì giữ tới khi nó vỡ hoặc đã đi hẳn sang tảng khác, mũi tên không nhảy qua lại
	var best := {}; var keep := terrain.find(String(_st.get("moc", ""))) if terrain and _st.has("moc") else {}
	for id: String in _blocks(s):
		var o := terrain.find(id) if terrain else {}
		if not o.is_empty() and (best.is_empty() or terrain.dist(o, p) < terrain.dist(best, p)): best = o
	if not keep.is_empty() and terrain.dist(keep, p) < terrain.dist(best, p) + 5.0: return keep
	if not best.is_empty(): _st["moc"] = best.id
	return best

# ---------------- chạy chuỗi ----------------
func tick(dt: float, p: Vector3) -> void:
	if tw.player.health.dead: return
	_flush()
	_actors(dt, p)
	if done():
		_after(); return
	if _started != idx: _enter()
	if _skip(p): return
	_bushes(p)
	var s := now()
	match String(s.type):
		"ambush": _ambush(s, p)
		"rescue":
			if res.get("state", "vay") != "vay": idx += 1; tw.story_done.emit(String(s.id))  # đã cứu trước khi tới lượt
		"lure": _lure(s, p, dt)
		"break": _break(s, p, dt)
		"reach":
			if _near(s, p, float(s.get("r", 3.0))) or s.has("beyond") and _past(s.beyond, p): _finish()  # "beyond": sang tới phía ấy bằng lối nào cũng tính
		"gather":
			if _got(s) >= int(s.n): _finish()
		"kill": _kill(s, p, dt)
		"pick":
			if String(s.get("look", "")) == "ember": _pick_ember(s, p)
			elif _near(s, p, float(s.get("r", 1.8))):
				var m: Node3D = _marks.get(s.id)
				if m: tw.vfx.ring(m.position, 1.6, Color("#ffd35a")); tw.vfx.burst(m.position + Vector3.UP, Color("#fff0c8"), 16, 4.0); m.visible = false
				Audio.sfx("jingle_mo_khoa", 0.8); _finish()
		"scene": _scene(s, p, dt)
		_:
			if acts == null or acts.step(s, p, dt): _finish()

func _enter() -> void:
	_started = idx; _st = {}; misses = 0; tw.story_step.emit(now(), idx, steps.size())

func _reward(s: Dictionary) -> void:
	if s.get("learn", false): Progress.add_xp(maxi(0, Progress.xp_need() - int(Progress.s.xp)))  # nhịp thẻ nét: xong bước này là lên đúng một cấp
	if s.has("mark"): Story.mark(String(s.mark))
	if s.has("say"): _say(String(s.say))

func _finish() -> void:  # bước làm xong: đặt cờ, nói câu của bước, sang bước kế
	var s := now(); _retire(_st.get("foes", []))
	_reward(s)
	if String(s.type) == "lure" and terrain and String(terrain.find(String(s.into)).get("type", "")) == "boulder": _split(String(s.into))
	if s.has("slide"): slide = {"wait": 0.0, "len": float(s.slide)}
	if s.has("loot"): _blow(s)
	idx += 1; tw.story_done.emit(String(s.id))
	if done(): tw.story_step.emit({}, idx, steps.size())

func _jump(to: int) -> void:  # bỏ qua: không cờ, không lời
	_retire(_st.get("foes", [])); look = Vector3.INF; idx = to
	if done(): tw.story_step.emit({}, idx, steps.size())

func _skip(p: Vector3) -> bool:
	var s := now()
	if String(s.type) == "rescue" and idx + 1 < steps.size() and steps[idx + 1].type == "lure" and terrain:  # không cứu mà đi thẳng tới tảng đá: chuyện đi tiếp, người vẫn chờ
		var q: Dictionary = steps[idx + 1]; var o := terrain.find(String(q.into))
		if not o.is_empty() and Vector2(p.x - o.solid[0].x, p.z - o.solid[0].z).length() < float(q.get("r", 11.0)) - 4.0: _jump(idx + 1); return true
	if s.has("pass") and _past(s.pass, p):
		if s.has("pass_say"): _say(String(s.pass_say))
		_jump(idx + 1); return true
	if String(s.type) == "ambush" and _st.has("foes"): return false  # đang đánh ổ phục kích thì làm cho xong
	for j in range(idx + 1, steps.size()):
		var q: Dictionary = steps[j]
		if String(q.type) in POINT and String(q.get("look", "")) != "ember" and _near(q, p, float(q.get("r", 3.0))):  # mảnh ấm chỉ có sau khi đá nứt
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
	if _extra or l.is_empty() or tw.in_fight() or tw.cyc.phase != DayCycle.P.DAY or tw.cyc.rest() < 25.0: return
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
			elif steps.any(func(q: Dictionary) -> bool: return id in _blocks(q)): _ram(id, e)

func _push_log(id: String) -> void:  # gỗ mục cần hai cú: cú đầu nghiêng và nứt, cú hai mới đổ
	var k := terrain.hit_log(id)
	if k == 2: _opened("lure", id)
	elif k == 1:
		var s := now()
		if s.has("say_hit"): _say(String(s.say_hit))

func _walk_to_bridge() -> void:  # cầu vừa hạ: Cụ ngẩng đầu, rống một tiếng rồi bước lại phía cầu
	if tw.shell == null or not is_instance_valid(tw.shell): return
	var z := float(tw.def.get("bridge_z", 10.0)); tw.def["halt_z"] = z; tw.def["end_z"] = minf(float(tw.def.get("end_z", z)), z); tw._halted = true
	tw.shell.gaze(Vector3(2, 0, -2), 4.0); tw.shell.act("call"); Audio.sfx("rua_buoc", 1.0, 0.0); tw.shake(0.2)
	tw.vfx.ring(tw.shell.mid() * Vector3(1, 0, 1), 5.0, Color("#9fe8d0"))

func on_strong_hit(p: Vector3, r: float) -> void:  # Combat gọi khi lao nặng, Sỏi khổng lồ chạm đất hay tường
	if terrain == null: return
	var id := terrain.strong_hit(p, r)
	if id != "": _opened("break", id)

func on_light_hit(p: Vector3) -> void:  # lao thường chạm tường nứt: nứt dần, ba cú thì vỡ
	if terrain == null: return
	var r := terrain.chip(p)
	if int(r[0]) == 2: _opened("break", String(r[1]))

func _opened(type: String, id: String) -> void:  # tường vỡ, cầu hạ thật: đặt cờ dù đang ở bước nào, rồi xong bước ấy
	if type == "lure": _walk_to_bridge()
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
		var r := float(s.get("r", 11.0)); var far := Vector2(p.x - o.solid[0].x, p.z - o.solid[0].z).length()
		if s.has("demo"):  # cho xem trước: chỉ diễn khi hero đã tới gần chỗ diễn
			if far > r - 4.0 and not _near({"at": s.demo}, p, 7.0): return
		elif far > r: return
		var foes: Array = []
		for i in int(s.get("n", 1)): foes.append(_spawn(kind, from[i % from.size()], int(s.get("rock", 1))))
		Audio.sfx("canh_bao_bo", 0.8); _st["foes"] = foes; _st["was"] = {}; _st["t"] = 0.0
		if s.has("say_start"): _say(String(s.say_start))
		if s.has("demo") and not foes.is_empty():
			var e: Enemy = foes[0]; e.set_physics_process(false); var d := _v(s.demo); var back := (e.global_position - d).normalized()
			_st["demo"] = {"e": e, "t": 0.0, "from": e.global_position, "to": d + back * (float(e.def.radius) + 0.75), "rock": d}
		return
	if _st.has("demo"):
		_demo(dt); return
	var was: Dictionary = _st.was
	for e: Variant in (_st.foes as Array).duplicate():
		if not is_instance_valid(e) or (e as Enemy).health.dead:  # bị giết trước khi húc vào: cả tốp hết mới tính một lần hụt
			(_st.foes as Array).erase(e)
			if (_st.foes as Array).is_empty(): misses += 1
			continue
		var q: Enemy = e; var id := q.get_instance_id()
		if was.get(id, -1) == Enemy.St.ATTACK and q.state != Enemy.St.ATTACK and int(_st.get("hit", 0)) != id: misses += 1
		was[id] = q.state
		if q.state == Enemy.St.IDLE and q.flat_dist(p) < 12.0: q.home = p; q.alert()  # lỡ chạy xa quá mà quay về: hero lại gần thì đuổi tiếp
	if misses >= MISSES:  # hụt đủ ba lần: không để kẹt, nhưng phải thấy lý do. Con lợn gồng rồi lao thẳng vào khối
		var e := _nearest(_st.foes, o.solid[0])
		if e == null: e = _spawn(kind, _fresh(from, p), int(s.get("rock", 1))); (_st.foes as Array).append(e)
		e.set_physics_process(false); var at := e.global_position; var c: Vector3 = o.solid[0]; c.y = at.y
		_st["demo"] = {"e": e, "t": 0.0, "from": at, "to": c + (at - c).normalized() * (_half(o, at - c) + float(e.def.radius)), "rock": c, "last": o.id}
		return
	if _alive(_st.foes) == 0:
		_st["t"] = float(_st.t) + dt
		if float(_st.t) > 1.5: _st["t"] = 0.0; (_st.foes as Array).append(_spawn(kind, _fresh(from, p), int(s.get("rock", 1))))

static func _half(o: Dictionary, d: Vector3) -> float:  # nửa bề dày của khối theo hướng d
	var z: Vector3 = o.solid[1]
	if z.z == 0.0: return z.x * 0.5
	d = d.normalized().rotated(Vector3.UP, -float(o.solid[2])); return minf(z.x * 0.5 / maxf(absf(d.x), 0.01), z.z * 0.5 / maxf(absf(d.z), 0.01))

func _smash(into: String, e: Enemy) -> void:  # cú lao cuối trúng khối: gỗ đổ, đá nứt đôi
	e.give_rock(0); _st["hit"] = e.get_instance_id()
	if String(terrain.find(into).get("type", "")) == "log":
		if terrain.drop_log(into): _opened("lure", into)
	else:
		terrain.shatter(into); _finish()

func _demo(dt: float) -> void:  # cú húc hụt đầu tiên: gồng, lao vào đá nhỏ, choáng. Xem là hiểu "húc vào vật cứng thì nó choáng"
	var d: Dictionary = _st.demo; var v: Variant = d.e
	if not is_instance_valid(v) or (v as Enemy).health.dead: _st.erase("demo"); return
	var e: Enemy = v; var t: float = float(d.t) + dt; var from: Vector3 = d.from; var to: Vector3 = d.to; d["t"] = t
	e._yaw = atan2(to.x - from.x, to.z - from.z); e._model.rotation.y = e._yaw
	if t < 0.8:  # gồng: dậm chân, bụi sau móng, vạch đỏ chỉ đường lao
		if not d.has("warn"): d["warn"] = true; e.play("idle", 2.0); tw.vfx.fall_mark(to, 1.0, Color("#ff5a2a"), 0.8); Audio.sfx("canh_bao_bo", 0.6)
		e.global_position = from + Vector3(sin(t * 50.0) * 0.06, 0, 0)
		if Engine.get_physics_frames() % 10 == 0: tw.vfx.burst(from - (to - from).normalized(), Color("#d8c8a0"), 6, 2.5)
		return
	var run := maxf(0.55, from.distance_to(to) / 17.0)
	if t < 0.8 + run:
		e.play("run", 1.6); e.global_position = from.lerp(to, (t - 0.8) / run)
		if Engine.get_physics_frames() % 4 == 0: tw.vfx.burst(e.global_position, Color("#d8c8a0"), 4, 2.0)
		return
	e.global_position = to; e.set_physics_process(true); _st.erase("demo")
	var at: Vector3 = d.rock; Juice.crash(e, at.lerp(to, 0.5) + Vector3.UP * 0.8); e.stagger(2.6)
	tw.vfx.burst(at + Vector3.UP * 0.8, Color("#e8dcc4"), 20, 5.0); tw.vfx.ring(at, 1.6, Color("#e8dcc4")); tw.shake(0.3); Audio.sfx("vo_da", 0.9); Audio.buzz(40)
	if d.has("last"): _smash(String(d.last), e)
	if d.has("cage"): acts.open_cage((to - from).normalized()); _bare(e)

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
		if s.has("say_start"): _say(String(s.say_tay if s.has("say_tay") and not HudGate.armed() else s.say_start))
	if not s.has("from") or far > r or HudGate.armed() and not _st.has("foes"): return  # có lao thì tự ném, không gọi lợn chen vào
	var foes: Array = _st.get("foes", [])
	_st["t"] = float(_st.get("t", -4.0)) + dt  # để viên sỏi nảy vài lần đã, rồi mới có con lợn
	if _alive(foes) == 0 and float(_st.t) > 3.0 and int(_st.get("sent", 0)) < MISSES:  # con lợn cho người chưa rèn được lao
		_st["t"] = 0.0; _st["sent"] = int(_st.get("sent", 0)) + 1; _st["foes"] = [_spawn(String(s.get("kind", "wild_boar")), _v(s.from), int(s.get("rock", 1)))]

func _kill(s: Dictionary, p: Vector3, dt: float) -> void:
	if not _st.has("foes"):
		if _pre.has(s.id):  # con đã đứng sẵn: gục từ trước (đánh sớm) thì bước xong ngay
			_st["foes"] = [_pre[s.id]]
		else:
			if not _near(s, p, float(s.get("r", 12.0))): return
			if s.has("kinds"):  # cả tốp, toả quanh chỗ đó
				var l: Array = s.kinds; var at := _spots(s); _st["foes"] = []
				for i in l.size(): var a := TAU * i / l.size() + 0.4; (_st.foes as Array).append(_spawn(String(l[i]), at[i % at.size()] + Vector3(cos(a), 0, sin(a)) * float(s.get("spread", 2.6))))
			else: _st["foes"] = [_foe(s, true)]
			Audio.sfx("canh_bao_bo", 0.9); tw.shake(0.15)
	elif _st.has("demo"): _demo(dt)
	elif _alive(_st.foes) == 0: _finish()
	elif s.has("word2"): _armored(s, p)

## Con giáp đá: húc trúng đá thì rơi từng lớp giáp; hết giáp thì ô việc đổi chữ. Húc hụt MISSES lần thì tự nó đâm sầm vào lồng, giáp rơi sạch.
func _armored(s: Dictionary, p: Vector3) -> void:
	var e := _nearest(_st.foes, p)
	if e == null: return
	if e.rock <= 0:
		if not _st.has("bare"): _st["bare"] = true; s["word"] = s.word2; s["text"] = s.word2; s["pic"] = s.get("pic2", s.pic); tw.story_step.emit(s, idx, steps.size())
		return
	if e.state == Enemy.St.IDLE and e.flat_dist(p) < 15.0: e.home = p; e.alert()  # đứng đúng chỗ mũi tên chỉ thì nó phải tới, không đứng nhìn nhau
	var id := e.get_instance_id(); var was := int(_st.get("was", -1)); _st["was"] = e.state
	if was == Enemy.St.ATTACK and e.state != Enemy.St.ATTACK:
		if int(_st.get("hit", 0)) == id: _st["hit"] = 0; misses = 0
		else: misses += 1
	if misses < MISSES or e.state == Enemy.St.ATTACK or acts == null or not is_instance_valid(tw._cage): return
	e.set_physics_process(false); var at := e.global_position; var c: Vector3 = tw._cage.global_position; c.y = at.y
	_st["demo"] = {"e": e, "t": 0.0, "from": at, "to": c + (at - c).normalized() * (1.6 + float(e.def.radius)), "rock": c, "cage": true}

func _foe(s: Dictionary, wake: bool) -> Enemy:  # con của bước "kill": chỉ số riêng của con này, không đụng bảng chung
	var e := _spawn(String(s.kind), _v(s.at), int(s.get("rock", 0)), false)
	if s.has("foe"):
		var f: Dictionary = s.foe; e.def = e.def.duplicate(); e.def.merge(f, true)
		if f.has("hp"): e.health.max_hp = int(f.hp); e.health.hp = e.health.max_hp; e.health.changed.emit()
		if f.has("scale"): e._base = float(f.scale); e._model.scale = Vector3.ONE * e._base; e.mid *= 1.3; e._bar.position.y *= 1.3
	if s.has("look_to"):
		var d := _v(s.look_to) - _v(s.at); e._yaw = atan2(d.x, d.z); e._model.rotation.y = e._yaw
	if s.get("block") is Array: e.set_meta("ram", true)
	if wake: e.alert()
	return e

func _ram(id: String, e: Enemy) -> void:  # lao trúng đá mốc: đá nứt thêm, con thú choáng lâu (phần thưởng cho ai né khéo)
	var k := 0
	for q: Dictionary in steps:
		if id in _blocks(q): e.stagger(float(q.get("stun", 3.0))); _st["hit"] = e.get_instance_id()
	if terrain.has_method("hit_boulder"): k = int(terrain.call("hit_boulder", id))
	else: terrain.shatter(id)
	if k == 2: tw.vfx.ring(e.global_position, 3.0, Color("#ff9a3a"))

func _blow(s: Dictionary) -> void:  # đá mốc vỡ tung: mở lối, lộ cục lửa, đá văng vào bao. Bao đầy cũng không mất phần này
	var id := String(s.block) if s.get("block") is String else ""; var at := _v(s.at)
	if terrain and id != "":
		var o := terrain.find(id)
		if not o.is_empty(): at = o.solid[0]; terrain.shatter(id)
		if not terrain.has_method("hit_boulder") and not terrain.find(id).is_empty(): terrain.split(id)  # chưa có hàm vỡ của phần Bản đồ: nứt đôi cho lộ lối vào
	tw.vfx.burst(at + Vector3.UP, Color("#ffb048"), 30, 7.0); tw.vfx.ring(at, 4.5, Color("#ff9a3a")); tw.shake(0.45); Audio.sfx("vo_da", 1.0)
	if ember and is_instance_valid(ember) and _ember_t < 0.0: ember.visible = true; _ember_t = 0.0
	for k: String in s.loot:
		var n := int(s.loot[k]); tw.bag[k] = int(tw.bag.get(k, 0)) + n; tw.count("gather", k, n); tw.bag_changed.emit()
		for i in n:
			var r := TeachFx.stone(self, 0.5, "wall" if i % 2 else "wall2"); var from := at + Vector3(_rng.randf_range(-1.5, 1.5), 1.2, _rng.randf_range(-1.5, 1.5)); var out := at + Vector3(cos(i * 2.4) * 3.0, 0.2, sin(i * 2.4) * 3.0)
			r.position = from
			var t := r.create_tween(); t.tween_method(func(u: float) -> void: r.position = from.lerp(out, u) + Vector3.UP * sin(u * PI) * 2.0, 0.0, 1.0, 0.45)
			t.tween_interval(0.25 + i * 0.05)
			t.tween_method(func(u: float) -> void: r.position = out.lerp(tw.player.global_position + Vector3.UP * 1.2, u) + Vector3.UP * sin(u * PI) * 1.5, 0.0, 1.0, 0.35)
			t.tween_callback(func() -> void: Audio.note("gop_da", i, 0.7, 62); r.queue_free())

# ---------------- cảnh ----------------
func _scene(s: Dictionary, p: Vector3, dt: float) -> void:
	var k := String(s.scene)
	if not _st.has("t"):
		if tw.in_fight() or not _says.is_empty(): return
		if s.has("near") and tw.cyc.rest() > 25.0 and Vector2(p.x - float(s.near[0]), p.z - float(s.near[1])).length() > float(s.near[2]): return  # tới gần mới diễn; sắp hết ngày thì diễn luôn
		_st["t"] = 0.0; _st["beat"] = 0
	var t: float = float(_st.t) + dt; _st["t"] = t
	match k:
		"rumble":
			_rumble(t, p)
			if s.get("flee", false): _stampede(t - 0.5, p)
		"shadow": _shadow(s, t)
		"cry": _cry(s, t, p)
		"open": _open_road(s, t, p)
	if t >= (FLEE if s.get("flee", false) else float(SCENE.get(k, 1.0))):
		look = Vector3.INF; _finish()

func _open_road(s: Dictionary, t: float, p: Vector3) -> void:  # nhổ sừng ra thì cả vách chuyển mình: cắt sang đường cái, đống đá chắn mũi Cụ sập, Cụ gầm rồi bước lên
	if _beat(0): tw.shake(0.45); tw.rumble.emit(0.8); Audio.sfx("da_roi", 1.0); Audio.buzz(70); FxFine.of(tw).dust(p, 1.2, 10, 2.2, 1.6, 0.9, 0.4)
	if t >= 0.7 and _beat(1): look = _v(s.at); tw._snap_cam()
	if t >= 1.25 and _beat(2): terrain.open_pile(String(s.into))
	if t >= 2.1 and _beat(3): Story.mark(String(s.mark))  # từ đây Cụ tự đứng dậy, gầm và bước (TurtleWorld._greet)
	if t >= float(SCENE.open) - 0.05 and _beat(4): look = Vector3.INF; tw._snap_cam()

func _beat(n: int) -> bool:  # việc thứ n của cảnh, mỗi việc một lần
	if int(_st.beat) > n: return false
	_st["beat"] = n + 1; return true

func _stampede(t: float, p: Vector3) -> void:  # đàn thú nhỏ chạy tán loạn ngang qua hero: chỉ để nhìn, không đánh được
	for w in 3:
		if t < w * 0.55 or int(_st.get("wave", 0)) > w: continue
		_st["wave"] = w + 1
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
	if t >= 2.6 and not _st.has("prints"):  # thứ to tướng đã đi về phía bắc: dấu chân in lại, bụi còn bốc
		_st["prints"] = true; _tracks({"at": [p.x + 2.4, p.z - 0.5], "to": [p.x + 0.5, p.z - 14.0], "size": 1.9}, null)
		for i in 4: tw.vfx.burst(Vector3(p.x + 2.2 - i * 0.4, 0.3, p.z - 1.0 - i * 2.6), Color("#d8c8a0"), 12, 3.5)
		Audio.sfx("rua_buoc", 1.0, 0.0); tw.shake(0.3)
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
	if _beat(0): m.visible = true; look = at + Vector3(0, 0, float(s.get("back", 8.0)))
	if t >= 1.2 and _beat(1):
		Audio.sfx("boss_xuat_hien", 1.0, 0.0); tw.shake(0.45); Audio.buzz(80); tw.rumble.emit(0.7); FxImpact.of(tw).debris("tang", at + Vector3(0, 1.6, 1.6), Vector3.BACK, 7, 3.4, 0.34, 1.1, 0.9, 0.7, true); tw.vfx.dust(at + Vector3(0, 0, 2.4), 2.4, 2)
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
	if String(s.type) == "rescue": _make_rescue(s, z)
	if s.has("demo"): z.keep(_v(s.demo), 1.8)
	match str(s.get("look", "")):
		"track": _tracks(s, z)
		"ember": _make_ember(_v(s.at)); z.keep(_v(s.at), 4.0)
		"horn": _marks[s.id] = horn(self, _v(s.at), 1.7); z.keep(_v(s.at), 2.5)
		"bag":
			_marks[s.id] = _bag(_v(s.at)); z.keep(_v(s.at), 2.0)
			if s.has("trail"): _paws((s.trail as Array).map(_v), z)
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
		if z: z.keep(c, 0.8)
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

# ---------------- việc ngoài chuỗi ----------------
func _actors(dt: float, p: Vector3) -> void:
	if res.get("state", "") == "ve" and Tribe.lv("tower") == 0: _follow_again()  # về giữa chừng rồi xuống lại: bạn đi cùng tiếp
	if not res.is_empty(): _rescue(dt, p)
	if _ember_t >= 0.0 and is_instance_valid(ember) and ember.get_parent() == self:
		_ember_t += dt; ember.position.y = 0.55 + sin(_ember_t * 3.0) * 0.08; ember.scale = Vector3.ONE * (1.0 + 0.07 * sin(_ember_t * 6.0))
		if Engine.get_physics_frames() % 20 == 0: tw.vfx.burst(ember.position + Vector3.UP * 0.4, Color("#ffb048"), 3, 1.5)
	if terrain: _walls(dt, p)
	if acts: acts.tick(dt, p)
	if not slide.is_empty(): _slide(dt, p)

func on_board() -> void:  # TurtleWorld gọi khi hero lên lưng: đồ mang theo ở dưới này thôi, trên lưng do Hành trình diễn
	if acts: acts.on_board()
	if is_instance_valid(ember) and ember.get_parent() != self: ember.queue_free(); ember = null
	if res.get("state", "") == "theo": res.n.queue_free(); res.state = "ve"; res.erase("n")
	for q: Array in slide.get("marks", []): q[2].queue_free()
	slide = {}

func _exit_tree() -> void:
	if is_instance_valid(ember) and ember.get_parent() != self: ember.queue_free()

# --- cứu người ---
func _make_rescue(s: Dictionary, z: TurtleZones) -> void:
	var at := _v(s.at); z.keep(at, 3.5)
	var n := Node3D.new(); add_child(n); n.position = at; n.add_to_group("noi:dan")
	var m: Node3D = Data.model("creatures", "npc_villager_" + String(s.get("who", "a"))).instantiate(); n.add_child(m); m.scale = Vector3.ONE * 1.1; Toon.calm(Toon.apply(m, true, 0.8))
	var ap := Toon.anim(m); Toon.loops(ap, ["idle", "walk", "run"]); ap.play("idle")
	if s.get("axe", true): axe(m)
	for q: Array in [[Vector3(-0.9, 0.0, -0.55), 0.3, 0.55], [Vector3(-0.75, 0.32, -0.6), 0.55, 0.45], [Vector3(0.95, 0.0, -0.4), -0.9, 0.45]]:  # bó gỗ người ấy đang gom
		var log_: Node3D = Data.model("env", "env_hollow_log").instantiate(); add_child(log_); Toon.apply(log_, false, 0.8, false, Color(1.1, 0.95, 0.8)); log_.position = at + q[0]; log_.rotation.y = q[1]; log_.scale = Vector3.ONE * float(q[2])
	var mark := Sprite3D.new(); mark.texture = Data.icon("warn"); mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED; mark.no_depth_test = true; mark.render_priority = 6; mark.pixel_size = 0.9 / maxf(1.0, mark.texture.get_width()); mark.position.y = 2.7; n.add_child(mark)
	var foes: Array = []
	var l: Array = s.kinds
	for i in l.size():
		var e := tw.spawn(l[i], at + Vector3(cos(i * TAU / l.size()), 0, sin(i * TAU / l.size())) * 2.3); e.set_meta("from", e.position); e.set_physics_process(false); foes.append(e)
	res = {"s": s, "n": n, "m": m, "ap": ap, "mark": mark, "foes": foes, "state": "vay", "t": 0.0}

static func axe(m: Node3D) -> void:  # người được cứu cầm rìu: gắn vào tay phải
	for sk: Skeleton3D in m.find_children("*", "Skeleton3D", true, false):
		if sk.find_bone("HandR") < 0: continue
		var b := BoneAttachment3D.new(); b.bone_name = "HandR"; sk.add_child(b)
		var a: Node3D = Data.model("weapons", "wp_tool_axe").instantiate(); b.add_child(a); Toon.apply(a, false, 0.9, false); a.position = Vector3(0, 0.18, 0.02); a.scale = Vector3.ONE * 0.9

func _follow_again() -> void:
	var s: Dictionary = res.s; var n := Node3D.new(); add_child(n); n.position = tw.player.global_position + Vector3(1.4, 0, 0.6); n.add_to_group("noi:dan")
	var m: Node3D = Data.model("creatures", "npc_villager_" + String(s.get("who", "a"))).instantiate(); n.add_child(m); m.scale = Vector3.ONE * 1.1; Toon.calm(Toon.apply(m, true, 0.8)); axe(m)
	var ap := Toon.anim(m); Toon.loops(ap, ["idle", "walk", "run"]); ap.play("idle")
	res.merge({"n": n, "m": m, "ap": ap, "state": "theo", "t": 5.0}, true)

func _rescue(dt: float, p: Vector3) -> void:
	var n: Variant = res.get("n"); res.t = float(res.get("t", 0.0)) + dt; var t: float = res.t
	if not is_instance_valid(n): return
	var who: Node3D = n; var m: Node3D = res.m; var ap: AnimationPlayer = res.ap
	var to := p - who.position; to.y = 0.0; var d := to.length()
	match String(res.state):
		"vay":
			var foes: Array = res.foes
			if _alive(foes) == 0: _saved(who); return
			if not res.has("awake"):
				res.mark.position.y = 2.7 + absf(sin(t * 5.0)) * 0.3
				m.position.y = absf(sin(t * 8.0)) * 0.35 if d < 16.0 and fmod(t, 2.0) < 1.0 else 0.0  # thấy hero thì nhảy lên vẫy
				m.scale = Vector3(1.1, 0.95 + sin(t * 17.0) * 0.04, 1.1)  # run lẩy bẩy
				m.rotation.y = atan2(to.x, to.z)
				for i in foes.size():
					var v: Variant = foes[i]
					if not is_instance_valid(v) or v.health.dead: continue
					var e: Enemy = v; var a := t * 0.9 + i * TAU / foes.size(); var r := 2.3 - maxf(0.0, sin(t * 2.2 + i * 2.1)) * 0.9  # vòng quanh, thỉnh thoảng chồm vào
					e.global_position = who.position + Vector3(cos(a), 0, sin(a)) * r; e._yaw = atan2(-sin(a), cos(a)); e._model.rotation.y = e._yaw; e.play("walk", 1.4)
				if d < float(res.s.get("r", 6.5)) or foes.any(func(v: Variant) -> bool: return not is_instance_valid(v) or v.health.dead or v.health.hp < v.health.max_hp):
					res["awake"] = true; Audio.sfx("canh_bao_bo", 0.8)
					for v: Variant in foes:
						if is_instance_valid(v) and not v.health.dead: v.set_physics_process(true); v.home = p; v.alert()
		"theo": _friend(dt, p, who, m, ap, to, d, t)

## Bạn dẫn đường: chạy trước vài mét, dừng đợi, ngoái lại vẫy; ở trảng gỗ thì đứng đúng cây kế cần tới và chặt (chỉ diễn); đang đánh nhau thì lùi theo sau.
func _friend(dt: float, p: Vector3, who: Node3D, m: Node3D, ap: AnimationPlayer, to: Vector3, d: float, t: float) -> void:
	var fight := tw.in_fight() or tw.enemies.any(func(e: Enemy) -> bool: return not e.health.dead and e.state != Enemy.St.IDLE and e.flat_dist(p) < 10.0)
	var dest := Vector3.INF; var face := p; var wave := false; var chop := false; var s := now()
	if not fight and not s.is_empty() and String(s.type) == "gather" and s.has("grove") and Vector2(p.x - float(s.grove[0]), p.z - float(s.grove[1])).length() < 9.0:
		var tree := _tree_for(p)
		if tree != Vector3.INF: dest = tree + (p - tree).normalized().rotated(Vector3.UP, 1.3) * 1.25; face = tree; chop = true
	if dest == Vector3.INF and not fight and t > 1.5:
		var a := aim()
		if a.has("p") and p.distance_to(a.p) > 6.0:
			var r := tw.guide.path(p, a.p); var far := 0.0; var q := p
			for i in r.size():
				var step := q.distance_to(r[i]); far += step; q = r[i]
				if far >= 4.5: break
			dest = q if far > 2.0 else p + (a.p - p).normalized() * 4.5; dest.y = 0.0; wave = true
	if dest == Vector3.INF:  # theo sau
		if d > 12.0: who.position = p - to.normalized() * 2.0
		var v_ := 0.0 if d < 1.8 or t < 1.2 else minf(7.0, (d - 1.6) * 3.0)
		who.position += to.normalized() * v_ * dt
		m.position.y = absf(sin(t * 9.0)) * 0.4 if t < 1.6 else 0.0
		m.rotation.y = lerp_angle(m.rotation.y, atan2(to.x, to.z), 0.2)
		_clip(ap, "run" if v_ > 0.5 else "idle")
		return
	var go := dest - who.position; go.y = 0.0
	if go.length() > 0.25:
		who.position += go.normalized() * minf(go.length(), 6.5 * dt); m.rotation.y = lerp_angle(m.rotation.y, atan2(go.x, go.z), 0.3); m.position.y = 0.0; _clip(ap, "run")
		return
	var f := face - who.position; m.rotation.y = lerp_angle(m.rotation.y, atan2(f.x, f.z), 0.25)
	if chop:
		_chop_t -= dt; _clip(ap, "attack")
		if _chop_t <= 0.0: _chop_t = 0.75; ap.stop(); ap.play("attack", 0.05, 1.3); tw.vfx.burst((who.position + face) * 0.5 + Vector3.UP * 0.9, Color("#d9a866"), 5, 2.5); Audio.sfx("chat_go", 0.35, 0.1)
	elif wave:  # quay lại vẫy: nhảy hai cái, vung tay
		var k := fmod(t, 2.2)
		m.position.y = absf(sin(k * 7.0)) * 0.45 if k < 0.9 else 0.0
		_idle = k
		_clip(ap, "attack" if k < 0.9 else "idle")

static func _clip(ap: AnimationPlayer, c: String) -> void:
	if ap.current_animation != c: ap.play(c, 0.15)

func _tree_for(p: Vector3) -> Vector3:  # cây thứ hai gần hero: bạn chặt cây bên cạnh, không giành cây của mình
	var l: Array = tw._nodes.filter(func(n: Dictionary) -> bool: return n.kind == "wood" and int(n.left) > 0 and p.distance_to(n.p) < 8.0)
	if l.is_empty(): return Vector3.INF
	l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return p.distance_squared_to(a.p) < p.distance_squared_to(b.p))
	return l[mini(1, l.size() - 1)].p

func _saved(who: Node3D) -> void:  # hạ hết: mừng, chạy theo, lên lưng cùng
	res.state = "theo"; res.t = 0.0; res.mark.queue_free(); res.m.scale = Vector3.ONE * 1.1
	tw.vfx.ring(who.position, 2.0, Color("#ffd35a")); tw.vfx.burst(who.position + Vector3.UP * 1.4, Color("#ff7a9a"), 18, 4.0); Audio.sfx("jingle_mo_khoa", 0.8)
	var s: Dictionary = res.s; var i := steps.find(s)
	if i < 0: return
	if i == idx: _finish()
	else: _reward(s)

# --- mảnh đá ấm ---
func _make_ember(p: Vector3) -> void:
	ember = Node3D.new(); add_child(ember); ember.position = p + Vector3.UP * 0.55; ember.visible = false
	var m: Node3D = Data.model("env", "env_heart_stone").instantiate(); ember.add_child(m); m.scale = Vector3.ONE * 0.55; m.position.y = -0.3
	Toon.apply(m, false, 0.9, true, Color(1.9, 0.95, 0.45))
	_halo(ember, Color(1.0, 0.55, 0.12, 0.85), 2.8, Vector3(0, 0.15, 0), false)
	_halo(ember, Color(1.0, 0.82, 0.4, 0.55), 1.1, Vector3(0, 0.2, 0), true)

func _split(id: String) -> void:
	var c: Vector3 = terrain.find(id).solid[0]
	terrain.split(id)
	if not is_instance_valid(ember) or _ember_t >= 0.0: return
	ember.visible = true; _ember_t = 0.0; tw.vfx.ring(c, 3.0, Color("#ff9a3a")); tw.vfx.burst(c + Vector3.UP, Color("#ffb048"), 24, 5.0); Audio.sfx("jingle_mo_khoa", 0.6)

func _pick_ember(s: Dictionary, p: Vector3) -> void:
	if _ember_t < 0.0:  # không có địa hình để vỡ (công tắc tắt) thì mảnh ấm nằm sẵn đó
		ember.visible = true; _ember_t = REVEAL
	if _ember_t < REVEAL or not _near(s, p, float(s.get("r", 2.0))): return
	var from := ember.global_position; var e := ember; var to: Node3D = tw.player._model
	remove_child(e); to.add_child(e); e.global_position = from
	var t := e.create_tween(); t.tween_property(e, "position", Vector3(0, 2.45, -0.35), 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN_OUT); t.parallel().tween_property(e, "scale", Vector3.ONE * 0.45, 0.55)
	for h: Sprite3D in e.find_children("*", "Sprite3D", false, false): h.no_depth_test = false; h.modulate.a *= 0.75  # trên lưng thì không che người
	tw.vfx.ring(p, 1.8, Color("#ff9a3a")); Audio.sfx("jingle_mo_khoa", 0.9); Audio.buzz(30); _finish()

# --- tường nứt: rơi vụn, sỏi nảy, hốc bí mật ---
func _walls(dt: float, p: Vector3) -> void:
	_crumb -= dt; _peb -= dt
	var near: Dictionary = {}; var best := 99.0
	for o: Dictionary in terrain.blocks:
		if o.type != "wall": continue
		var d := terrain.dist(o, p)
		if d < best: best = d; near = o
		if _crumb <= 0.0 and d < 14.0:
			var half: float = o.solid[1].x * 0.45; var ax := Vector3.RIGHT.rotated(Vector3.UP, float(o.solid[2]))
			tw.vfx.burst((o.solid[0] as Vector3) + ax * _rng.randf_range(-half, half) + Vector3(0, 1.4, 0.8), Color("#d8c08c"), 3, 1.2)
	if _crumb <= 0.0: _crumb = 0.7
	if near.is_empty() or best > 6.0 or tw.enemies.any(func(e: Enemy) -> bool: return not e.health.dead and e.state != Enemy.St.IDLE and e.flat_dist(p) < 6.0): return
	if not HudGate.armed():
		if _peb <= 0.0: _peb = 1.5; _pebble(near, p)
		return
	var c: Variant = tw.player.combat  # có lao mà chưa tới việc phá tường (hốc bí mật): đứng yên thì vẫn ném được vào vách nứt
	if String(now().get("into", "")) == String(near.id) or best > 5.0 or Stance.kind() != "still" or c._wind >= 0.0 or float(c.cd.get(Progress.main_weapon(), 9.0)) > 0.0: return
	var at: Vector3 = (near.solid[0] as Vector3) + Vector3(0, 0, 0.2)
	c._wall = at; c._free = true; tw.player.face(at); c._begin(Progress.main_weapon(), null)

func _pebble(o: Dictionary, p: Vector3) -> void:  # viên sỏi bay tới rồi nảy ra: thứ này sỏi không ăn thua
	var c: Vector3 = o.solid[0]; var half: float = o.solid[1].x * 0.35; var ax := Vector3.RIGHT.rotated(Vector3.UP, float(o.solid[2]))
	var at := c + ax * clampf((p - c).dot(ax), -half, half); var n := p - at; n.y = 0.0; n = n.normalized()
	at += n * 0.85 + Vector3.UP * 0.9
	var m: Node3D = Data.model("env", "env_rock_small").instantiate(); add_child(m); Toon.apply(m, false, 0.9, false); m.scale = Vector3.ONE * 0.28; m.position = p + Vector3.UP * 1.1
	tw.player.face(at); Audio.sfx("nem_vut", 0.5)
	var t := m.create_tween(); t.tween_property(m, "position", at, 0.22)
	t.tween_callback(func() -> void: _ping(at))
	t.tween_property(m, "position", at + n * 0.9 + Vector3.UP * 0.6, 0.18); t.tween_property(m, "position", at + n * 1.8 - Vector3.UP * 0.8, 0.22); t.tween_callback(m.queue_free)

func _ping(at: Vector3) -> void:
	var sc: Script = Juice
	if sc.get_script_method_list().any(func(q: Dictionary) -> bool: return q.name == "ping"): sc.call("ping", at)
	else: tw.vfx.burst(at, Color.WHITE, 8, 4.0)
	Audio.sfx("chat_go", 0.6)

# --- đá lở dọc đường về ---
func _slide(dt: float, p: Vector3) -> void:
	if slide.has("wait"):  # chờ khoảnh khắc mảnh sừng mở rồi đóng đã
		var mn: Node = tw.get_parent(); var busy: bool = not _says.is_empty() or mn != null and "_due" in mn and (mn._due != "" or mn.open != null)
		slide.wait = 0.0 if busy else float(slide.wait) + dt
		if float(slide.wait) < 0.8: return
		slide.erase("wait"); slide.merge({"t": 0.0, "next": 0.0, "n": 0, "marks": [], "hits": 0})
		tw.rumble.emit(1.0); tw.shake(0.55); Audio.sfx("da_roi", 1.0); Audio.sfx("rua_buoc", 1.0, 0.0); Audio.buzz(90)
	slide.t = float(slide.t) + dt; slide.next = float(slide.next) - dt
	if float(slide.t) < float(slide.len) and float(slide.next) <= 0.0:
		slide.next = 0.45; var n: int = slide.n; slide.n = n + 1
		var home := tw.shell.tail() - p; home.y = 0.0; var d := home.normalized() if home.length() > 1.0 else Vector3.BACK; var side := Vector3(-d.z, 0, d.x)
		if n % 2 == 0: _rock_mark(p)  # đúng chỗ đang đứng: đứng ì là trúng, chạy là thoát
		else:  # hai bên đường về, không bao giờ bít lối: chạy theo đường là lọt giữa
			var way := tw.guide.path(p, tw.shell.tail() + Vector3(-1.0, 0, 2.0)); var q := p + d * _rng.randf_range(3.0, 6.0) + side * (2.7 if n % 4 == 1 else -2.7)
			if range(maxi(0, way.size() - 1)).all(func(i: int) -> bool: return _to_seg(q, way[i], way[i + 1]) > 2.0): _rock_mark(q)
		tw.shake(0.12)
	for q: Array in (slide.marks as Array).duplicate():
		q[1] -= dt
		var rock: Node3D = q[2]; rock.position.y = 0.3 + 7.0 * clampf(q[1] / WARN, 0.0, 1.0)
		if q[1] > 0.0: continue
		slide.marks.erase(q); var at: Vector3 = q[0]
		tw.vfx.burst(at + Vector3.UP * 0.3, Color("#8d8a8e"), 14, 5.0); tw.vfx.burst(at, Color("#d8c8a0"), 8, 3.0); tw.vfx.ring(at, 1.4, Color("#c2a476")); Audio.sfx("da_roi", 0.45); tw.shake(0.1)
		var tn := rock.create_tween(); tn.tween_interval(1.6); tn.tween_property(rock, "scale", Vector3.ZERO, 0.4); tn.tween_callback(rock.queue_free)
		var pl := tw.player
		if Vector2(pl.global_position.x - at.x, pl.global_position.z - at.z).length() < 1.3 and not pl.health.immune and pl.health.hp > 1:
			slide.hits += 1; pl.health.hit(minf(pl.health.max_hp * 0.07, pl.health.hp - 1), 1.0, 1.0, false)  # đau nhẹ, không bao giờ chết vì nó
	if float(slide.t) >= float(slide.len) and (slide.marks as Array).is_empty(): slide = {}

static func _to_seg(q: Vector3, a: Vector3, b: Vector3) -> float:  # khoảng cách trên mặt đất từ q tới đoạn a-b
	var ab := Vector2(b.x - a.x, b.z - a.z); var aq := Vector2(q.x - a.x, q.z - a.z)
	return (aq - ab * clampf(aq.dot(ab) / maxf(0.001, ab.length_squared()), 0.0, 1.0)).length()

func _rock_mark(at: Vector3) -> void:
	var m: Node3D = Data.model("env", "env_rock_small").instantiate(); add_child(m); Toon.apply(m, false, 0.9, false); m.position = at + Vector3.UP * 7.3; m.scale = Vector3.ONE * _rng.randf_range(0.9, 1.3); m.rotation.y = _rng.randf() * TAU
	tw.vfx.fall_mark(at, 1.3, Color("#ff3b24"), WARN); slide.marks.append([at, WARN, m])

# --- dấu chân nhỏ tới cái túi ---
func _paws(pts: Array, z: TurtleZones) -> void:  # hai bàn chân trẻ con so le, đi thành hàng theo lối lên gờ đá
	var m := StandardMaterial3D.new(); m.albedo_color = Color(0.22, 0.11, 0.05, 0.75); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var k := 0
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]; var b: Vector3 = pts[i + 1]; var d := (b - a).normalized(); var side := Vector3(-d.z, 0, d.x); var u := 0.0
		while u < a.distance_to(b):
			var c := a + d * u + side * (0.22 if k % 2 else -0.22) + Vector3.UP * 0.05
			for q: Array in [[Vector3.ZERO, 0.17, 0.12], [d * 0.24, 0.09, 0.11]]:  # gót và mũi
				var o: Vector3 = c + q[0]
				for j in 8:
					st.add_vertex(o)
					for ang: float in [TAU * j / 8.0, TAU * (j + 1) / 8.0]: st.add_vertex(o + d * cos(ang) * float(q[1]) + side * sin(ang) * float(q[2]))
			if z and k % 2 == 0: z.keep(c, 0.6)
			u += 0.75; k += 1
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
