class_name StoryLate
extends StoryActs
## Việc của chương 2 tới 5 (ngày 8 tới 45), khai trong data/story_2..5.json. Vẫn một ngón: đi tới, đứng cạnh một nhịp, hạ quái, dẫn người.
##   see    {at, r, look, sec}: tới nơi, máy quay lướt sang chỗ "look" một nhịp rồi về.
##   trail  {pts, look: "beetle"|"sign", ic, sfx, foes: {"1": [loài]}}: lần theo dấu; tới dấu này thì lộ dấu sau. Con bọ thì chạy trước.
##   escort {who: [model], path, foes: {"1": [loài]}, sp}: người đi theo đường, chỉ bước khi mình ở gần và quanh họ không có quái. Không ai chết được.
##   haul   {at, to, m, foes}: đứng cạnh thì vác lên lưng, mang tới nơi đứng một nhịp thì đặt xuống.
##   guard  {at, r, sec, look: "bell"|"fire", waves: [[giây, [loài], [x, z]]]}: đứng trong vòng thì việc mới chạy; ra ngoài là dừng, không tụt.
##   nests  {o: [...], kinds}: lại gần ổ nào thì bầy ở ổ ấy thức; hạ hết rồi đứng cạnh một nhịp là dập tắt.
##   flee   {from, to, cx, half, look: "bats"|"ash"|"quake"|"lava", k, out}: chạy trước thứ đuổi phía sau. Bị kịp thì hất lên trước, không chết.
##   cross  {lanes: [[z, hướng]], beyond}: đàn thú chạy ngang theo nhịp, báo trước bằng bụi và dải đất rung; lựa lúc mà qua.
##   lead   {from: [...], to, m, r}: tới gần con nào thì con ấy đi theo; dẫn đủ tới nơi.
##   fork   {a: {at, m, k, ic, flag}, b: {...}}: chọn một trong hai, đứng cạnh một nhịp. Không mũi tên nào đẩy về một phía.
##   act    {do}: việc riêng của một chuyến phụ, do SideRun.act diễn (săn thú, hầm pha lê).
##   free, stone, brood: cứu người trong lồng, lấy Đá Tim, gặp ổ con non của chính trò chơi; ở đây chỉ dẫn đường và chờ xong.
## "props" của ngày: vật bày cảnh; "buddy": người đi săn cùng.
const TANG := 2.9  # bán kính tảng đá đuổi
const KINDS := ["see", "trail", "escort", "haul", "guard", "nests", "flee", "cross", "lead", "fork", "free", "stone", "brood", "act"]
const HURT := 0.07
var o: Dictionary = {}        # mã bước -> đồ diễn của bước
var cam_t: float = 0.0
var pals: Array = []          # bạn và thú đang theo hero: {n, ap, off}
var _pal_t: float = 1.0
var _sway: Array = []

static func knows(t: String) -> bool: return t in TYPES or t in KINDS

func setup(s: StoryDay, z: TurtleZones) -> void:
	super(s, z)
	for q: Dictionary in Story.day().get("props", []):
		if Story.ok(String(q.get("if", ""))): prop(q, z)
	for q: Dictionary in s.steps:
		match String(q.type):
			"trail": _make_trail(q, z)
			"escort": _make_escort(q)
			"haul": _make_haul(q, z)
			"guard": _make_guard(q, z)
			"nests": _make_nests(q, z)
			"lead": _make_lead(q)
			"fork": _make_fork(q, z)
			"cross": o[q.id] = {"t": 0.0, "runs": []}
	if Story.day().has("buddy"): _buddy.call_deferred(String(Story.day().buddy))

# ---------------- đồ bày cảnh ----------------
static func _clip(ap: AnimationPlayer, clip: String, sp: float = 1.0) -> void:  # người dùng Idle/Run, thú dùng idle/run
	if ap == null: return
	for k: String in [clip, clip.capitalize(), "walk" if clip == "run" else clip]:
		if ap.has_animation(k):
			if ap.current_animation != k: Toon.loops(ap, [k]); ap.play(k, 0.15, sp)
			return
func prop(q: Dictionary, z: TurtleZones) -> Node3D:
	var p := _v(q.p); var sc := float(q.get("s", 1.0)); p.y = float(q.get("y", 0.0)); var yaw := deg_to_rad(float(q.get("yaw", 0)))
	if q.has("mural"): return mural(p, yaw, q.mural, sc, z)
	var c := Color(String(q.get("tint", "#ffffff"))); var n := _model(self, String(q.get("k", "env")), String(q.m), p, sc, yaw, c, float(q.get("glow", 0.8)), q.has("anim"))
	n.rotation.z = deg_to_rad(float(q.get("roll", 0))); n.rotation.x = deg_to_rad(float(q.get("pitch", 0)))
	if q.has("anim"):
		var ap := Toon.anim(n); _clip(ap, String(q.anim), float(q.get("sp", 1.0)))
		if ap: ap.seek(_rng.randf() * 1.5)
	if q.has("solid"): z.wall(p * Vector3(1, 0, 1), Vector3(float(q.solid) * 2.0, 2.5, 0), 0.0)
	z.keep(p, float(q.get("keep", 1.6)))
	if q.has("halo"): var h: Array = q.halo; _sway.append(StoryDay._halo(self, Color(String(h[0])), float(h[1]), p + Vector3.UP * float(h[2]), false))
	return n

static var _carve_sh: Shader
## Bích hoạ: phiến đá dựng, hình khắc phát sáng dịu. pics: [[icon, x, y, cỡ], ...]
func mural(p: Vector3, yaw: float, pics: Array, sc: float, z: TurtleZones) -> Node3D:
	var n := Node3D.new(); add_child(n); n.position = p; n.rotation.y = yaw; n.scale = Vector3.ONE * sc
	Terrain._box(n, Terrain._mat("wall2"), Vector3(5.6, 3.0, 0.7), Vector3(0, 1.35, 0), 0.0, 0.0, true); Terrain._box(n, Terrain._mat("cliff"), Vector3(6.2, 0.5, 1.1), Vector3(0, 0.2, 0.05), 0.0, 0.0, true)
	for x: float in [-2.9, 2.9]: _model(n, "env", "env_rock_wall", Vector3(x, 0, 0.1), 0.62, x)
	if _carve_sh == null:
		_carve_sh = Shader.new(); _carve_sh.code = """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
uniform sampler2D tex : source_color, filter_linear_mipmap; uniform vec4 c : source_color = vec4(0.45, 1.0, 0.92, 1.0); uniform float k = 1.0;
void fragment() { vec4 t = texture(tex, UV); float l = dot(t.rgb, vec3(0.3, 0.6, 0.1)); ALBEDO = mix(c.rgb * 0.35, c.rgb, smoothstep(0.15, 0.85, l)); ALPHA = t.a * (0.45 + 0.5 * k) * c.a; }"""
	for q: Array in pics:
		var m := ShaderMaterial.new(); m.shader = _carve_sh; m.set_shader_parameter("tex", Data.icon(String(q[0]))); var pm := QuadMesh.new(); pm.size = Vector2.ONE * float(q[3])
		if q.size() > 4: m.set_shader_parameter("c", Color(String(q[4])))
		var mi := Terrain._mesh(n, pm, m, false); mi.position = Vector3(float(q[1]), float(q[2]), 0.37)
	z.wall(p, Vector3(5.8 * sc, 2.5, 1.0), yaw); z.keep(p, 3.6)
	return n

# ---------------- khung chung ----------------
func _foes(s: Dictionary, k: String, at: Vector3, spread: float = 5.0) -> void:  # quái của nhịp k trong "foes", kéo tới từ hai bên
	var d: Dictionary = s.get("foes", {})
	if not d.has(k): return
	var l: Array = d[k]; var mine: Array = o[s.id].get("foes", []); o[s.id]["foes"] = mine
	for i in l.size():
		var a := 0.5 + TAU * i / l.size(); var q := tw.inside(at + Vector3(cos(a), 0, sin(a) * 0.8) * spread)
		for t in 6:
			if ter == null or not ter.inside(q, 0.8): break
			a += 0.9; q = tw.inside(at + Vector3(cos(a), 0, sin(a) * 0.8) * (spread - t * 0.5))
		mine.append(sd._spawn(String(l[i]), q))
	Audio.sfx("canh_bao_bo", 0.8); tw.shake(0.12)
func _foe_near(at: Vector3, r: float) -> Enemy:
	var best: Enemy = null; var bd := r
	for e: Enemy in tw.enemies:
		if not is_instance_valid(e) or e.health.dead or e.state == Enemy.St.IDLE: continue
		var d := e.flat_dist(at)
		if d < bd: bd = d; best = e
	return best
func _left(s: Dictionary) -> Enemy: return StoryDay._nearest(o[s.id].get("foes", []), tw.player.global_position)
func _walk(n: Node3D, ap: AnimationPlayer, to: Vector3, sp: float, dt: float) -> bool:  # true: tới nơi
	var d := to - n.position; d.y = 0.0
	if d.length() < 0.25: _clip(ap, "idle"); return true
	n.position += d.normalized() * minf(sp * dt, d.length()); n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), 1.0 - exp(-9.0 * dt)); _clip(ap, "run", clampf(sp / 3.6, 0.7, 1.6)); return false
func _who(id: String, p: Vector3, sc: float = 1.0) -> Dictionary:
	var k := "heroes" if id.begins_with("hero_") else "creatures"; var n := _model(self, k, id, p, sc, 0.0, Color.WHITE, 0.8, true); var ap := Toon.anim(n); _clip(ap, "idle"); return {"n": n, "ap": ap}

func goal(s: Dictionary, g: Dictionary) -> void:
	if String(s.type) in TYPES: super(s, g); return
	var q: Dictionary = o.get(s.id, {}); g.type = String(s.type)
	match String(s.type):
		"act": if tw.trip and tw.trip.act: tw.trip.act.goal(s, g)
		"trail": g.n = (s.pts as Array).size(); g.have = int(q.get("i", 0))
		"guard": g.n = int(s.sec); g.have = mini(int(s.sec), int(q.get("t", 0.0)))
		"nests": g.n = (q.l as Array).size(); g.have = (q.l as Array).filter(func(c: Dictionary) -> bool: return c.st == 3).size()
		"lead": g.n = (q.l as Array).size(); g.have = (q.l as Array).filter(func(c: Dictionary) -> bool: return c.on).size()

func aim(s: Dictionary, p: Vector3) -> Dictionary:
	if String(s.type) in TYPES: return super(s, p)
	if not _h.is_empty() or cam_t > 0.0: return {}
	var q: Dictionary = o.get(s.id, {})
	match String(s.type):
		"act": return tw.trip.act.aim(s, p) if tw.trip and tw.trip.act else {}
		"see": return {"p": _v(s.at)}
		"trail": return {"p": (q.n as Node3D).position * Vector3(1, 0, 1)} if String(s.look) == "beetle" and is_instance_valid(q.n) else {"p": _v(s.pts[mini(int(q.i), s.pts.size() - 1)])}
		"escort":
			var w: Node3D = q.l[0].n; var e := _foe_near(w.position, 9.0)
			if e: return {"p": e.global_position, "e": e}
			return {"p": w.position} if _flat(p, w.position) > 6.0 else {"p": q.path[mini(int(q.i), q.path.size() - 1)]}
		"haul": return {"p": _v(s.to if q.on else s.at)}
		"guard":
			if _flat(p, _v(s.at)) > float(s.r): return {"p": _v(s.at)}
			var e := _foe_near(_v(s.at), float(s.r) + 5.0); return {"p": e.global_position, "e": e} if e else {}
		"nests":
			var best := Vector3.INF
			for c: Dictionary in q.l:
				if c.st == 1:
					var e := StoryDay._nearest(c.foes, p)
					if e: return {"p": e.global_position, "e": e}
				if c.st < 3 and (best == Vector3.INF or _flat(c.p, p) < _flat(best, p)): best = c.p
			return {"p": best} if best != Vector3.INF else {}
		"flee": return {"p": _v(s.out) if not run.is_empty() else Vector3(float(s.cx), 0, float(s.from) + signf(float(s.to) - float(s.from)) * 2.0)}
		"cross": return {"p": _v(s.out)}
		"lead":
			var c := _next(q, p); return {"p": c.n.position} if not c.is_empty() else {"p": _v(s.to)}
		"free":
			var g := StoryDay._nearest(tw.enemies.filter(func(e: Enemy) -> bool: return is_instance_valid(e) and e.kind == Tribe.guard()), p)
			return {"p": g.global_position, "e": g} if g else {"p": tw.cage_pos()}
		"stone": return {"p": tw.special_pos("heart")} if tw._special.has("heart") else {}
		"brood": return {"p": tw.special_pos("nest")} if tw._special.has("nest") else {}
	return {}

func step(s: Dictionary, p: Vector3, dt: float) -> bool:
	if String(s.type) in TYPES: return super(s, p, dt)
	match String(s.type):
		"act": return tw.trip == null or tw.trip.act == null or tw.trip.act.step(s, p, dt)
		"see": return _see(s, p, dt)
		"trail": return _trail(s, p)
		"escort": return _escort(s, p, dt)
		"haul": return _haul(s, p, dt)
		"guard": return _guard(s, p, dt)
		"nests": return _nests(s, p, dt)
		"flee": return _flee(s, p, dt)
		"cross": return _cross(s, p, dt)
		"lead": return _lead(s, p)
		"fork": return _fork(s, p, dt)
		"free": return not is_instance_valid(tw._cage)
		"stone": return tw.carry_heart or not Tribe.want_heart()
		"brood": return Tribe.d().flags.has("nest") or not tw._special.has("nest")
	return true

func tick(dt: float, p: Vector3) -> void:
	super(dt, p)
	var t := Time.get_ticks_msec() * 0.001
	for i in _sway.size(): (_sway[i] as Sprite3D).modulate.a = 0.55 + 0.25 * sin(t * 1.7 + i)
	for i in pals.size():
		var q: Dictionary = pals[i]
		if not is_instance_valid(q.n): continue
		var at: Vector3 = p + q.off; var d := _flat(q.n.position, at)
		if _flat(q.n.position, p) > 16.0: q.n.position = at
		elif d > 1.6 or q.go: q["go"] = not _walk(q.n, q.ap, at, 7.0 if d > 4.0 else 4.6, dt)
		else: _clip(q.ap, "idle")
	_pal_throw(dt)
	for k: String in o:
		if o[k].has("idle"): (o[k].idle as Callable).call(dt, t)

# ---------------- người đi cùng ----------------
func _buddy(who: String) -> void:
	var q := _who("hero_" + who, tw.player.global_position + Vector3(1.4, 0, 1.2)); q["off"] = Vector3(1.4, 0, 1.3); q["go"] = false; q["arm"] = true; pals.append(q)
func _pal_throw(dt: float) -> void:  # bạn thấy quái gần là ném, không cần ai bảo; đòn nhẹ như Bụp ở ngày 4
	_pal_t -= dt
	if _pal_t > 0.0: return
	for q: Dictionary in pals:
		if not q.has("arm") or not is_instance_valid(q.n): continue
		var e := _foe_near(q.n.position, 9.0)
		if e == null: continue
		var pr := tw._free_proj()
		if pr == null: return
		var at: Vector3 = q.n.position + Vector3.UP * 1.2; _pal_t = 1.5; var d: Vector3 = e.global_position - at; q.n.rotation.y = atan2(d.x, d.z)
		if q.ap and q.ap.has_animation("Throw"): q.ap.play("Throw", 0.05, 1.7)
		pr.from_enemy = false; pr.ally = true; pr.hot = false; pr.power = 12.0 * (1.0 + Tribe.stage()); pr.fire("", "wp_pebble", at, e.global_position + Vector3.UP * e.mid, 15.0, 0.8, e); Audio.sfx("nem_vut", 0.4)

# ---------------- ngắm ----------------
func _see(s: Dictionary, p: Vector3, dt: float) -> bool:
	if cam_t <= 0.0:
		if _flat(p, _v(s.at)) > float(s.get("r", 3.0)) or _foe_near(p, 8.0) != null: return false
		cam_t = float(s.get("sec", 2.4)); Audio.sfx(String(s.get("sfx", "jingle_mo_khoa")), 0.6)
		if s.has("pic_say"): sd._say(String(s.pic_say))
		if s.has("dim"): _dim(float(s.dim), 1.6)
		if s.get("quake", false): tw.rumble.emit(0.7); tw.shake(0.35); Audio.sfx("rua_buoc", 1.0, 0.0)
	sd.look = _v(s.look) if s.has("look") else Vector3.INF
	cam_t -= dt
	if cam_t > 0.0: return false
	cam_t = 0.0; sd.look = Vector3.INF; return true

# ---------------- lần dấu ----------------
func _make_trail(s: Dictionary, z: TurtleZones) -> void:
	var q := {"i": 0, "marks": [], "n": null, "go": false}; o[s.id] = q
	for a: Array in s.pts: z.keep(_v(a), 2.0)
	if String(s.look) == "beetle":  # con bọ tha mảnh sáng trên lưng
		var b := _who("enemy_crystal_beetle", _v(s.pts[0]), 0.62); q["n"] = b.n; q["ap"] = b.ap
		var g := _model(b.n, "env", "env_quartz", Vector3(0, 1.5, 0), 0.55, 0.4, Color.WHITE, 1.6); g.rotation.z = 0.3; StoryDay._halo(b.n, Color(0.45, 1.0, 0.95, 0.9), 3.0, Vector3(0, 1.9, 0), false)
	else:
		for i in s.pts.size():
			var at := _v(s.pts[i]); var m := Node3D.new(); add_child(m); m.position = at; m.visible = i == 0
			if s.has("m"): _model(m, String(s.get("k", "env")), String(s.m), Vector3.ZERO, float(s.get("s", 0.8)), i * 1.9)
			StoryDay._halo(m, Color(1.0, 0.80, 0.42, 0.55), 2.6, Vector3(0, 0.5, 0), false); var ic := _mark(String(s.get("ic", "warn")), Vector3.ZERO, 1.0); ic.reparent(m, false); ic.position = Vector3(0, 2.3, 0); (q.marks as Array).append(m)
	q["idle"] = func(_dt: float, t: float) -> void:
		for m: Node3D in q.marks:
			if is_instance_valid(m) and m.visible: m.get_child(m.get_child_count() - 1).position.y = 2.3 + sin(t * 3.0) * 0.12
func _trail(s: Dictionary, p: Vector3) -> bool:
	var q: Dictionary = o[s.id]; var pts: Array = s.pts
	if String(s.look) == "beetle":
		if q.go or _flat(p, q.n.position) > float(s.get("r", 4.6)): return q.i >= pts.size()
		_foes(s, str(q.i), q.n.position); q["i"] = int(q.i) + 1
		if int(q.i) >= pts.size(): _vanish(q.n); return true
		var to := _v(pts[q.i]); var n: Node3D = q.n; var from := n.position; n.rotation.y = atan2(to.x - from.x, to.z - from.z); q["go"] = true; _clip(q.ap, "run", 1.9); Audio.sfx("canh_bao_bo", 0.4)
		var t := n.create_tween(); t.tween_method(func(k: float) -> void:
			n.position = from.lerp(to, k)
			if Engine.get_physics_frames() % 5 == 0: FxFine.of(tw).motes(n.position + Vector3.UP * 0.9, 0.3, 2, 0.5, Color(0.42, 1.0, 0.92)), 0.0, 1.0, from.distance_to(to) / 7.5)
		t.tween_callback(func() -> void: q["go"] = false; _clip(q.ap, "idle"))
		return false
	if _flat(p, _v(pts[q.i])) > float(s.get("r", 2.6)): return false
	var at := _v(pts[q.i]); FxFine.of(tw).flare(at + Vector3.UP * 0.6, 1.5, 0.25, 0.9, WARM); FxFine.of(tw).motes(at + Vector3.UP * 0.5, 0.9, 8, 0.8, WARM); Audio.sfx(String(s.get("sfx", "ui_bam")), 0.8); Audio.note("gop_da", int(q.i) * 2, 0.8, 62); tw.shake(0.1)
	(q.marks[q.i] as Node3D).visible = false; _foes(s, str(q.i), at); q["i"] = int(q.i) + 1
	if int(q.i) >= pts.size(): return true
	(q.marks[q.i] as Node3D).visible = true; return false
func _vanish(n: Node3D) -> void:
	if not is_instance_valid(n): return
	FxFine.of(tw).dust(n.position, 0.8, 8, 1.6, 1.0, 0.6, 0.4); var t := n.create_tween(); t.tween_property(n, "scale", Vector3.ONE * 0.05, 0.3); t.tween_callback(n.queue_free)

# ---------------- hộ tống ----------------
func _make_escort(s: Dictionary) -> void:
	var l: Array = []; var path: Array = (s.path as Array).map(_v)
	for i in (s.who as Array).size():
		var off := Vector3((i % 2) * 1.1 - 0.5 * float(s.who.size() > 1), 0, (i / 2) * 1.2 + (i % 2) * 0.5); var w := _who(String(s.who[i]), path[0] + off, float(s.get("s", 1.0))); w["off"] = off; l.append(w)
	var q := {"l": l, "path": path, "i": 1, "scared": false}; o[s.id] = q; q["sign"] = _mark("warn", path[0] + Vector3.UP * 3.0, 1.1); q.sign.visible = false
func _escort(s: Dictionary, p: Vector3, dt: float) -> bool:
	var q: Dictionary = o[s.id]; var head: Node3D = q.l[0].n; var path: Array = q.path; var e := _foe_near(head.position, 7.5); var near := _flat(p, head.position) < float(s.get("near", 8.0))
	var stop := e != null or not near
	q.sign.visible = e != null; q.sign.position = head.position + Vector3.UP * 3.0
	if stop:
		for w: Dictionary in q.l: _clip(w.ap, "idle"); w.n.scale.y = lerpf(w.n.scale.y, w.n.scale.x * (0.84 if e else 1.0), 0.15)  # sợ thì co người lại
		if not near and e == null: var d := p - head.position; head.rotation.y = lerp_angle(head.rotation.y, atan2(d.x, d.z), 0.1)
		return false
	var to: Vector3 = path[q.i]; var done_ := _walk(head, q.l[0].ap, to, float(s.get("sp", 3.4)), dt); head.scale.y = head.scale.x
	for i in range(1, q.l.size()):
		var w: Dictionary = q.l[i]; w.n.scale.y = w.n.scale.x; _walk(w.n, w.ap, head.position + (w.off as Vector3) - Vector3(sin(head.rotation.y), 0, cos(head.rotation.y)) * (0.9 + 0.7 * i), float(s.get("sp", 3.4)) * 1.25, dt)
	if done_:
		_foes(s, str(q.i), head.position); q["i"] = int(q.i) + 1
		if int(q.i) >= path.size():
			q.sign.visible = false
			for w: Dictionary in q.l:
				if w.ap and w.ap.has_animation("Celebrate"): w.ap.play("Celebrate", 0.1)
				tw.vfx.burst(w.n.position + Vector3.UP * 1.6, Color("#ffd35a"), 8, 3.0)
			if s.get("join", false):
				for i in q.l.size(): var w: Dictionary = q.l[i]; w["off"] = Vector3(-1.3 + i * 1.3, 0, 1.6); w["go"] = false; pals.append(w)
			Audio.sfx("jingle_mo_khoa", 0.8); return true
	return false

# ---------------- mang đồ ----------------
func _make_haul(s: Dictionary, z: TurtleZones) -> void:
	var at := _v(s.at); z.keep(at, 2.2); z.keep(_v(s.to), 2.6); var q := {"on": false}; o[s.id] = q
	q["n"] = _model(self, String(s.get("k", "env")), String(s.m), at, float(s.get("s", 1.0)), 0.3, Color.WHITE, 1.2); q["halo"] = StoryDay._halo(self, Color(1.0, 0.82, 0.42, 0.6), 3.2, at + Vector3.UP * 0.6, false)
	q["spot"] = StoryDay._halo(self, Color(0.45, 1.0, 0.92, 0.55), 3.0, _v(s.to) + Vector3.UP * 0.4, false); q.spot.visible = false
	if s.has("base"): prop({"p": s.to, "m": s.base, "s": float(s.get("base_s", 1.0)), "y": float(s.get("base_y", 0.0)), "keep": 2.6}, z)
func _haul(s: Dictionary, p: Vector3, dt: float) -> bool:
	var q: Dictionary = o[s.id]; var id := "haul:" + String(s.id)
	if not q.on:
		if not _hold(id, _v(s.at), 2.3, float(s.get("sec", 0.9)), p, dt, 1.6): return false
		q["on"] = true; q.halo.visible = false; q.spot.visible = true; carry(q.n, float(s.get("back", 0.6)), 2.0); FxFine.of(tw).dust(_v(s.at), 0.8, 8, 1.4, 1.0, 0.6, 0.4); _foes(s, "go", p, 7.0); return false
	if not _hold(id, _v(s.to), 2.4, 0.8, p, dt, 1.6): return false
	q.spot.visible = false; var n: Node3D = q.n; load_ = null
	if is_instance_valid(n):
		n.reparent(self, true); var t := n.create_tween(); t.set_parallel(true); t.tween_property(n, "position", _v(s.to) + Vector3.UP * float(s.get("put_y", 0.0)), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN); t.tween_property(n, "scale", Vector3.ONE * float(s.get("put_s", s.get("s", 1.0))), 0.35); t.tween_property(n, "rotation", Vector3(0, 0.2, 0), 0.35)
	tw.shake(0.25); Audio.sfx("vo_da", 0.6); Audio.sfx("jingle_mo_khoa", 0.8); FxFine.of(tw).flare(_v(s.to) + Vector3.UP, 2.0, 0.3, 1.0, TEAL); return true

# ---------------- giữ một chỗ ----------------
func _make_guard(s: Dictionary, z: TurtleZones) -> void:
	var at := _v(s.at); z.keep(at, 4.2); var q := {"t": 0.0, "w": 0, "in": false}; o[s.id] = q; var bell := String(s.look) == "bell"
	if bell:
		var f := Node3D.new(); add_child(f); f.position = at
		for x: float in [-1.5, 1.5]: Terrain._box(f, Terrain._mat("wood"), Vector3(0.28, 3.4, 0.28), Vector3(x, 1.7, 0), 0.0, 0.0, true)
		Terrain._box(f, Terrain._mat("wood"), Vector3(3.6, 0.28, 0.34), Vector3(0, 3.35, 0), 0.0, 0.0, true); q["bell"] = _model(f, "env", "env_bell", Vector3(0, 1.5, 0), 0.9)
	elif String(s.look) == "cage":  # thú con bị nhốt: đứng cạnh phá lồng, quái kéo tới ngăn
		q["cage"] = _model(self, "env", "env_cage", at, 0.95); q["pet"] = _who("mount_goat", at, 0.6)
	else:
		q["fire"] = _model(self, "env", "env_brazier", at, 1.0, 0.0, Color.WHITE, 1.2)
	z.wall(at, Vector3(1.3, 2.5, 0), 0.0); q["halo"] = StoryDay._halo(self, Color(1.0, 0.72, 0.34, 0.5), 4.0, at + Vector3.UP * 1.4, false)
	q["idle"] = func(dt: float, t: float) -> void:
		var k := clampf(float(q.t) / float(s.sec), 0.0, 1.0); (q.halo as Sprite3D).scale = Vector3.ONE * (0.6 + 1.5 * k); (q.halo as Sprite3D).modulate.a = (0.25 + 0.5 * k) * (0.9 + 0.1 * sin(t * 5.0))
		if q.has("bell") and q.get("in", false): (q.bell as Node3D).rotation.z = sin(t * 6.0) * 0.28 * (0.4 + 0.6 * k)
		if q.has("cage") and is_instance_valid(q.cage): (q.cage as Node3D).rotation.z = sin(t * 22.0) * 0.03 * k if q.get("in", false) else 0.0; _clip((q.pet as Dictionary).ap, "run" if q.get("in", false) else "idle")
		if q.has("fire") and _rng.randf() < dt * (3.0 + 10.0 * k): FxFine.of(tw).embers(at + Vector3.UP * 1.3, 0.5 + 0.4 * k, 2, 1.8 + k, WARM, 0.6)
func _guard(s: Dictionary, p: Vector3, dt: float) -> bool:
	var q: Dictionary = o[s.id]; var at := _v(s.at); var inn := _flat(p, at) <= float(s.r); q["in"] = inn
	if not inn:
		if ring.visible: ring.off()
		return false
	var was := int(q.t); q["t"] = float(q.t) + dt; ring.put(at, 2.2, clampf(float(q.t) / float(s.sec), 0.0, 1.0))
	if int(q.t) != was and int(q.t) % 3 == 0: Audio.sfx("chuong" if q.has("bell") else "chat_go", 0.55 if q.has("bell") else 0.3)
	var w: Array = s.waves
	while int(q.w) < w.size() and float(q.t) >= float(w[q.w][0]):
		var g: Array = w[q.w]; q["w"] = int(q.w) + 1
		for i in (g[1] as Array).size(): sd._spawn(String(g[1][i]), tw.inside(_v(g[2]) + Vector3((i % 3) * 1.3 - 1.3, 0, (i / 3) * 1.3)))
		Audio.sfx("canh_bao_bo", 0.8)
	if float(q.t) < float(s.sec): return false
	if q.has("cage"): (q.cage as Node3D).queue_free(); q.erase("cage"); FxImpact.of(tw).debris("go", at + Vector3.UP, Vector3.ZERO, 10, 4.5, 0.35, 1.0, 1.2, 0.9, true); tw._unblock(at)
	ring.off(); FxFine.of(tw).flare(at + Vector3.UP * 2.0, 3.2, 0.4, 1.0, WARM); tw.shake(0.3); Audio.sfx("jingle_mo_khoa", 1.0); Audio.sfx("chuong" if q.has("bell") else "jingle_mo_khoa", 0.8); return true

# ---------------- phá ổ ----------------
func _make_nests(s: Dictionary, z: TurtleZones) -> void:
	var l: Array = []; var hot := String(s.get("look", "than")) == "than"; var c := Color(1.0, 0.5, 0.18, 0.75) if hot else Color(0.45, 1.0, 0.95, 0.7)
	for a: Array in s.o:
		var p := _v(a); var n := Node3D.new(); add_child(n); n.position = p; z.keep(p, 3.2)
		for i in 7: var g := TAU * i / 7.0; _model(n, "env", "env_obsidian" if hot and i % 2 else "env_rock_small", Vector3(cos(g) * 1.35, -0.1, sin(g) * 1.2), 0.55 if hot and i % 2 else 0.75, g * 2.0)
		_model(n, "env", "env_ember_fern" if hot else "env_quartz", Vector3.ZERO, 1.0, 0.0, Color.WHITE, 1.5); l.append({"p": p, "n": n, "st": 0, "foes": [], "halo": StoryDay._halo(n, c, 4.2, Vector3(0, 0.7, 0), false)})
	o[s.id] = {"l": l, "idle": func(dt: float, t: float) -> void:
		for q: Dictionary in l:
			if q.st < 3: (q.halo as Sprite3D).modulate.a = 0.5 + 0.3 * sin(t * (6.0 if q.st == 1 else 2.2)); if hot and _rng.randf() < dt * 2.0: FxFine.of(tw).embers(q.p + Vector3.UP * 0.5, 0.7, 2, 1.5, WARM, 0.5)}
func _nests(s: Dictionary, p: Vector3, dt: float) -> bool:
	var left := 0
	for i in o[s.id].l.size():
		var q: Dictionary = o[s.id].l[i]
		match int(q.st):
			0:
				if _flat(p, q.p) < float(s.get("r", 5.5)):
					q["st"] = 1; var k: Array = s.kinds
					for j in k.size(): var a := TAU * j / k.size() + 0.6; q.foes.append(sd._spawn(String(k[j]), q.p + Vector3(cos(a), 0, sin(a)) * 1.9))
					Audio.sfx("canh_bao_bo", 0.9); tw.shake(0.2); FxFine.of(tw).dust(q.p, 1.2, 12, 2.2, 1.4, 0.8, 0.45)
			1:
				if StoryDay._alive(q.foes) == 0: q["st"] = 2
			2:
				if _hold("nest%d" % i, q.p, 2.4, 0.8, p, dt, 1.9):
					q["st"] = 3; q.halo.visible = false; FxImpact.of(tw).debris("tang", q.p + Vector3.UP * 0.5, Vector3.ZERO, 12, 6.0, 0.5, 1.2, 1.0, 0.9, true); FxFine.of(tw).dust(q.p, 1.4, 14, 2.6, 1.6, 0.9, 0.45); tw.shake(0.4); Audio.sfx("vo_da", 1.0); Audio.buzz(40)
					var n: Node3D = q.n; var t := n.create_tween(); t.tween_property(n, "scale", Vector3(1.1, 0.12, 1.1), 0.22); Audio.note("gop_da", i * 3, 1.0, 62)
		if q.st < 3: left += 1
	return left == 0

# ---------------- chạy trước thứ đuổi sau lưng ----------------
func _flee(s: Dictionary, p: Vector3, dt: float) -> bool:
	var a := float(s.from); var b := float(s.to); var dir := signf(b - a); var cx := float(s.cx); var half := float(s.half)
	if run.is_empty():
		if absf(p.x - cx) > half or (p.z - a) * dir < 1.0 or (p.z - b) * dir > -4.0: return false
		run = {"z": a - dir * 5.0, "t": 0.0, "stun": 0.0, "hits": 0, "l": [], "row": a}; _front(s, cx, half); tw.rumble.emit(0.8); tw.shake(0.5); Audio.sfx("da_roi", 0.9); Audio.buzz(80); cam_t = 0.0
		if s.has("pic_say"): sd._say(String(s.pic_say))
	run["t"] = float(run.t) + dt; run["stun"] = maxf(0.0, float(run.stun) - dt); var z: float = run.z; var gap := (p.z - z) * dir
	if float(run.t) < 1.2: sd.look = Vector3(cx, 0, lerpf(p.z, z, 0.6))  # ngó lại một nhịp: cho thấy thứ gì đang tới
	else: sd.look = Vector3(p.x, 0, p.z - dir * 1.8) if String(s.look) == "tang" else Vector3.INF  # đá đuổi: lùi máy để luôn thấy nó sau lưng
	if float(run.stun) <= 0.0 and float(run.t) > 0.9:
		z += dir * Progress.move_speed() * float(s.get("k", 0.8)) * dt * (1.3 if gap > 12.0 else 1.0)
		if (z - (p.z - dir * 0.9)) * dir > 0.0 and absf(p.x - cx) < half + 1.0: z = p.z - dir * 1.0; run["z"] = z; _swept(p, dir, cx)
	z = minf(z, b) if dir > 0.0 else maxf(z, b); run["z"] = z; _front_move(s, z, dir, dt)
	if (p.z - b) * dir < 0.0: return false
	sd.look = Vector3.INF; tw.shake(0.5); Audio.sfx("vo_da", 0.9); Audio.sfx("jingle_mo_khoa", 0.8); _front_end(s); return true
func _swept(p: Vector3, dir: float, cx: float) -> void:
	run["hits"] = int(run.hits) + 1; run["stun"] = 1.4; var pl := tw.player
	if pl.health.hp > 1: pl.health.hit(minf(pl.health.max_hp * HURT, pl.health.hp - 1), 1.0, 1.0, false)
	var to := Vector3(lerpf(p.x, cx, 0.5), 0, p.z + dir * 3.8); var t := pl.create_tween(); t.tween_method(func(k: float) -> void: var q := p.lerp(to, k); pl.global_position = Vector3(q.x, 0, q.z), 0.0, 1.0, 0.28)
	tw.shake(0.45); Audio.sfx("bom_no", 0.7); Audio.buzz(60); FxFine.of(tw).dust(p, 1.0, 12, 3.0, 1.4, 0.7, 0.45)
func _front(s: Dictionary, cx: float, half: float) -> void:
	match String(s.look):
		"bats":
			for i in 12: var w := _who("enemy_cave_bat", Vector3(cx, 2.0, float(run.z)), 0.8 + 0.2 * (i % 3)); _clip(w.ap, "run", 1.8); w["a"] = i * 2.4; run.l.append(w)
		"lava":
			var m := MeshInstance3D.new(); var pm := BoxMesh.new(); pm.size = Vector3(half * 2.0 + 1.0, 0.5, 46.0); m.mesh = pm; var sm := ShaderMaterial.new(); sm.shader = lava(); m.material_override = sm; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); run["lava"] = m
			for i in 6: run.l.append({"n": _model(self, "env", "env_obsidian", Vector3(cx - half + 1.0 + i * (half * 2.0 - 2.0) / 5.0, 0, float(run.z)), 0.8 + 0.3 * (i % 2), i * 1.3)})
		"tang":  # một tảng đá tròn to gần kín hẻm
			var n := Node3D.new(); add_child(n); var m := _model(n, "env", "env_boulder_moss", Vector3(0, -TANG, 0), TANG * 0.93, 0.0, Color(1.06, 1.0, 0.94), 0.8); m.position.y = -TANG; n.position = Vector3(cx, TANG, float(run.z)); run.l.append({"n": n}); run["cr"] = (s.get("crush", []) as Array).duplicate()
			FxFine.of(tw).dust(Vector3(cx, 0, float(run.z)), 2.4, 16, 3.0, 2.0, 1.0, 0.45)
		"quake", "ash":
			_fill = MultiMesh.new(); _fill.transform_format = MultiMesh.TRANSFORM_3D; var src := Terrain.merged(self, "env_boulder_moss", [Transform3D.IDENTITY], true, Color(0.62, 0.56, 0.58)); var mi: MeshInstance3D = src[0]; _fill.mesh = mi.mesh; _fill.instance_count = 96; _fill.visible_instance_count = 0
			var g := MultiMeshInstance3D.new(); g.multimesh = _fill; g.material_override = mi.material_override if mi.material_override else mi.get_surface_override_material(0); add_child(g); g.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 30, 120)); mi.queue_free()
func _front_move(s: Dictionary, z: float, dir: float, dt: float) -> void:
	var cx := float(s.cx); var half := float(s.half); var t: float = run.t; var f := FxFine.of(tw); var fr := Engine.get_physics_frames()
	match String(s.look):
		"bats":
			for w: Dictionary in run.l:
				var a: float = float(w.a) + t * 3.2; w.n.position = Vector3(cx + cos(a) * half * 0.8, 1.6 + sin(a * 1.7) * 0.9, z - dir * (1.2 + sin(a * 0.9) * 1.6)); w.n.rotation.y = 0.0 if dir > 0.0 else PI
			if fr % 24 == 0: Audio.sfx("canh_bao_bo", 0.35, 0.3)
		"lava":
			(run.lava as MeshInstance3D).position = Vector3(cx, 0.12 + 0.05 * sin(t * 3.0), z - dir * 23.0)
			for i in run.l.size(): var n: Node3D = run.l[i].n; n.position.z = z - dir * (0.4 + 0.5 * absf(sin(t * 1.3 + i))); n.position.y = -0.35 + 0.18 * sin(t * 2.0 + i * 1.7)
			if fr % 7 == 0: f.embers(Vector3(cx + _rng.randf_range(-half, half), 0.5, z), 0.8, 3, 2.4, WARM, 0.7)
			if fr % 22 == 0: f.dust(Vector3(cx + _rng.randf_range(-half, half), 0.2, z), 0.9, 4, 1.4, 1.6, 0.9, 0.35); Audio.sfx("da_roi", 0.25, 0.2)
		"tang":
			var n: Node3D = run.l[0].n; var was := n.position.z; n.position.z = z - dir * TANG * 0.8; n.position.y = TANG + 0.12 * absf(sin(z * 1.1)); n.rotate_x((n.position.z - was) / TANG); n.position.x = cx + 0.18 * sin(z * 0.7)
			for id: String in (run.cr as Array).duplicate():  # đá chắn lối bị nghiền nát khi nó lăn qua
				var b := sd.terrain.find(id)
				if b.is_empty(): run.cr.erase(id)
				elif (z - float(b.solid[0].z)) * dir > -0.9: run.cr.erase(id); FxImpact.of(tw).debris("tang", b.solid[0] + Vector3.UP, Vector3(0, 1.0, dir * 3.0), 10, 6.0, 0.42, 1.1, 1.2, 1.0, true); sd.terrain.shatter(id); tw.shake(0.35); Audio.sfx("vo_da", 0.9, 0.1)
			if fr % 5 == 0: f.dust(Vector3(cx + _rng.randf_range(-half, half) * 0.8, 0, z - dir * 1.5), 0.9, 4, 1.8, 1.6, 0.8, 0.42)
			if fr % 14 == 0: tw.shake(0.07); Audio.sfx("rua_buoc", 0.45, 0.15)
		_:
			while (z - float(run.row)) * dir > 1.3:
				run["row"] = float(run.row) + dir * 1.35
				for x: float in [-0.75, 0.0, 0.75]: _drop(Vector3(cx + x * half + _rng.randf_range(-0.7, 0.7), 0, float(run.row) - dir * 1.5), _rng.randf_range(0.7, 1.1))
				if String(s.look) == "ash": f.embers(Vector3(cx, 2.0, float(run.row)), half, 8, 1.2, WARM, 0.8)
			if fr % 20 == 0: f.dust(Vector3(cx + _rng.randf_range(-half, half), 0, z), 1.3, 6, 1.8, 1.7, 0.9, 0.42); tw.shake(0.08)
			if _rng.randf() < dt * 2.0: FxImpact.of(tw).debris("da", Vector3(cx + signf(_rng.randf() - 0.5) * half, 2.2, tw.player.global_position.z + dir * _rng.randf_range(-1.0, 6.0)), Vector3.ZERO, 4, 2.5, 0.28, 0.9, 0.8, 0.3)
func _front_end(s: Dictionary) -> void:
	for w: Dictionary in run.l:
		if not is_instance_valid(w.n) or String(s.look) != "bats": continue
		var n: Node3D = w.n; var t := n.create_tween(); t.tween_property(n, "position", n.position + Vector3(_rng.randf_range(-8, 8), 14.0, _rng.randf_range(-6, 6)), 1.2); t.tween_callback(n.queue_free)
	var z := float(run.z)
	if String(s.look) == "tang": FxImpact.of(tw).debris("tang", Vector3(float(s.cx), 1.6, z), Vector3(0, 1.0, 2.0), 14, 6.0, 0.45, 1.2, 1.4, 1.0, true); FxFine.of(tw).dust(Vector3(float(s.cx), 0, z), 2.2, 18, 3.4, 2.0, 1.1, 0.45)
	if String(s.look) != "bats": _block(Vector3(float(s.cx), 0, z - signf(float(s.to) - float(s.from)) * 1.0), Vector3(float(s.half) * 2.0, 2.5, 1.6))
static var _lava_sh: Shader
static func lava() -> Shader:  # mặt dung nham: vảy nguội sẫm trôi trên nền đỏ cam
	if _lava_sh == null:
		_lava_sh = Shader.new(); _lava_sh.code = """shader_type spatial;
render_mode unshaded, shadows_disabled;
varying vec3 w;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() { vec2 p = w.xz * 0.55 + vec2(0.0, TIME * 0.18); float a = n(p + n(p * 1.7) * 1.3) * 0.65 + n(p * 2.6) * 0.35; float c = smoothstep(0.42, 0.62, a);
	vec3 hot = mix(vec3(1.0, 0.33, 0.06), vec3(1.0, 0.78, 0.28), smoothstep(0.36, 0.12, a)); ALBEDO = mix(hot, vec3(0.16, 0.07, 0.07), c); }"""
	return _lava_sh

# ---------------- băng qua đàn thú đang chạy ----------------
func _cross(s: Dictionary, p: Vector3, dt: float) -> bool:
	var q: Dictionary = o[s.id]
	if s.has("beyond") and StoryDay._past(s.beyond, p):
		for r: Dictionary in q.runs: for n: Dictionary in r.l: if is_instance_valid(n.n): n.n.queue_free()
		q["runs"] = []; return true
	q["t"] = float(q.t) + dt; var lanes: Array = s.lanes; var every := float(s.get("every", 5.0))
	for i in lanes.size():
		if absf(p.z - float(lanes[i][0])) > 15.0: continue
		var at := float(q.t) + i * every * 0.37; var k := int(at / every)
		if int(q.get("k%d" % i, -1)) == k: continue
		q["k%d" % i] = k; var z := float(lanes[i][0]); var dir := float(lanes[i][1]); var l: Array = []
		for j in int(s.get("n", 5)): var w := _who(String((s.m as Array)[j % s.m.size()]), Vector3(-dir * 29.0 - dir * j * 2.1, 0, z + ((j % 3) - 1) * 1.0), 0.8 + 0.1 * (j % 2)); w.n.rotation.y = PI * 0.5 * dir; w.n.visible = false; l.append(w)
		var strip := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(54.0, 3.6); strip.mesh = pm; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(1.0, 0.30, 0.14, 0.0); strip.material_override = m; strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(strip); strip.position = Vector3(0, 0.06, z)
		(q.runs as Array).append({"l": l, "t": 0.0, "z": z, "dir": dir, "strip": strip, "hit": false}); Audio.sfx("rua_buoc", 0.5)
	for r: Dictionary in (q.runs as Array).duplicate():
		r["t"] = float(r.t) + dt; var t: float = r.t; var m: StandardMaterial3D = r.strip.material_override; m.albedo_color.a = 0.26 * clampf(t / 0.4, 0.0, 1.0) * clampf((3.9 - t) / 0.5, 0.0, 1.0)
		if t < 1.3:
			if Engine.get_physics_frames() % 8 == 0: FxFine.of(tw).dust(Vector3(p.x + _rng.randf_range(-6, 6), 0, r.z), 0.7, 3, 1.0, 0.9, 0.5, 0.35)
			continue
		var alive := false
		for n: Dictionary in r.l:
			if not is_instance_valid(n.n): continue
			n.n.visible = true; _clip(n.ap, "run", 1.7); n.n.position.x += float(r.dir) * 17.0 * dt; alive = true
			if Engine.get_physics_frames() % 9 == 0 and absf(n.n.position.x - p.x) < 12.0: FxFine.of(tw).dust(n.n.position, 0.5, 2, 1.0, 0.8, 0.5, 0.35)
			if not r.hit and Vector2(n.n.position.x - p.x, n.n.position.z - p.z).length() < 1.35: r["hit"] = true; _bumped(p, signf(p.z - float(r.z)) if absf(p.z - float(r.z)) > 0.1 else 1.0)
			if absf(n.n.position.x) > 42.0: n.n.queue_free()
		if not alive: r.strip.queue_free(); q.runs.erase(r)
	return false
func _bumped(p: Vector3, side: float) -> void:  # bị đàn thú hất ra mép: đau nhẹ, không chết
	var pl := tw.player
	if pl.health.hp > 1: pl.health.hit(minf(pl.health.max_hp * HURT, pl.health.hp - 1), 1.0, 1.0, false)
	var to := Vector3(p.x, 0, p.z + side * 2.6); var t := pl.create_tween(); t.tween_method(func(k: float) -> void: var q := p.lerp(to, k); pl.global_position = Vector3(q.x, 0, q.z), 0.0, 1.0, 0.22); tw.shake(0.4); Audio.sfx("bom_no", 0.6); Audio.buzz(50)

# ---------------- dẫn thú ----------------
func _make_lead(s: Dictionary) -> void:
	var l: Array = []; var ms: Array = s.m
	for i in (s.from as Array).size(): var w := _who(String(ms[i % ms.size()]), _v(s.from[i]), float(s.get("s", 0.85))); w["on"] = false; w["ic"] = _mark("heart", _v(s.from[i]) + Vector3.UP * 2.6, 0.9); w.n.rotation.y = i * 2.0; l.append(w)
	var q := {"l": l}; o[s.id] = q
	q["idle"] = func(_dt: float, t: float) -> void: for w: Dictionary in l: w.ic.visible = not w.on and is_instance_valid(w.n); w.ic.position.y = 2.6 + sin(t * 3.0) * 0.12
func _next(q: Dictionary, p: Vector3) -> Dictionary:
	var best := {}
	for w: Dictionary in q.l:
		if not w.on and (best.is_empty() or _flat(w.n.position, p) < _flat(best.n.position, p)): best = w
	return best
func _lead(s: Dictionary, p: Vector3) -> bool:
	var q: Dictionary = o[s.id]
	for i in q.l.size():
		var w: Dictionary = q.l[i]
		if w.on or _flat(p, w.n.position) > 3.0: continue
		w["on"] = true; w["go"] = false; w["off"] = Vector3(-1.5 + (i % 3) * 1.5, 0, 1.7 + (i / 3) * 1.4); pals.append(w); Audio.sfx("pet_khi_keu", 0.6, 0.35); tw.vfx.burst(w.n.position + Vector3.UP * 1.5, Color("#ff9a8a"), 8, 3.0); _foes(s, str(i), w.n.position, 6.5)
	if not _next(q, p).is_empty() or _flat(p, _v(s.to)) > float(s.get("r", 3.6)): return false
	if s.get("stay", true):
		for i in q.l.size(): var w: Dictionary = q.l[i]; w["off"] = Vector3.ZERO; pals.erase(w); var a: float = TAU * i / q.l.size(); var at := _v(s.to) + Vector3(cos(a), 0, sin(a)) * 1.9; var t: Tween = w.n.create_tween(); t.tween_property(w.n, "position", at, 0.7); t.tween_callback(func() -> void: _clip(w.ap, "idle"))
	Audio.sfx("jingle_mo_khoa", 0.9); return true

# ---------------- ngã rẽ ----------------
func _make_fork(s: Dictionary, z: TurtleZones) -> void:
	var q := {}; o[s.id] = q
	for k: String in ["a", "b"]:
		var d: Dictionary = s[k]; var at := _v(d.at); z.keep(at, 3.2); var n := Node3D.new(); add_child(n); n.position = at
		for i in (d.m as Array).size():
			var m: Array = d.m[i]; var w := _model(n, String(m[0]), String(m[1]), Vector3(float(m[2]), 0, float(m[3])), float(m[4]), i * 0.9, Color.WHITE, 1.0, String(m[0]) != "env")
			if String(m[0]) != "env": _clip(Toon.anim(w), "idle")
		q[k] = {"at": at, "n": n, "halo": StoryDay._halo(self, Color(String(d.get("c", "#ffc070")), 0.5), 3.8, at + Vector3.UP * 0.6, false), "ic": _mark(String(d.ic), at + Vector3.UP * 3.4, 1.5), "flag": String(d.flag)}
	q["idle"] = func(_dt: float, t: float) -> void: for k: String in ["a", "b"]: q[k].ic.position.y = 3.4 + sin(t * 3.0 + (0.0 if k == "a" else 1.5)) * 0.12
func _fork(s: Dictionary, p: Vector3, dt: float) -> bool:
	var q: Dictionary = o[s.id]
	if q.has("end"): q["end"] = float(q.end) - dt; return float(q.end) <= 0.0
	for k: String in ["a", "b"]:
		if not _hold("fork:" + k, q[k].at, 2.5, 0.9, p, dt, 1.8): continue
		var other: Dictionary = q["b" if k == "a" else "a"]; Story.mark(q[k].flag); q["end"] = 1.4
		for c: String in ["a", "b"]: q[c].halo.visible = false; q[c].ic.visible = false
		FxFine.of(tw).flare((q[k].at as Vector3) + Vector3.UP, 2.2, 0.3, 1.0, WARM); tw.vfx.burst((q[k].at as Vector3) + Vector3.UP * 1.5, Color("#ffd35a"), 14, 4.0); Audio.sfx("jingle_mo_khoa", 0.9)
		var n: Node3D = other.n; var end := String(s["b" if k == "a" else "a"].get("end", "sink")); FxFine.of(tw).dust(n.position, 1.4, 12, 2.0, 1.4, 0.9, 0.42); var t := n.create_tween(); t.tween_property(n, "position", n.position + (Vector3(0, -3.2, 0) if end == "sink" else Vector3(-9, 0, -9)), 1.2); t.tween_callback(n.queue_free); Audio.sfx("vo_da", 0.6)
		if String(s[k].get("say", "")) != "": sd._say(String(s[k].say))
		return false
	return false
