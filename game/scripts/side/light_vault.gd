class_name LightVault
extends Node3D
## Hầm Pha Lê (chuyến "ham"): trụ pha lê bắn một tia sáng, tia luôn nhìn theo chỗ mình đứng. Chạy quanh trụ là lái tia: chiếu vào mắt đá thì cửa mở,
## quét qua bọ thì bọ cháy. Không nút, không chữ: cần lái đang cầm chính là tay xoay đèn.
## Hai bước "act": eye {eyes: [mã], foes}: chiếu đủ các mắt; hold {at, sec, waves, last}: giữ trụ giữa phòng, lái tia đón từng đợt, cuối cùng là bọ chúa.
const REACH := 7.5      # đứng trong chừng này thì tia theo mình
const LONG := 15.0
const TURN := 3.4       # tia xoay nhanh chừng này rad một giây
const LOCK := 1.1       # chiếu vào mắt đá chừng này giây thì mở
const SNAP := 0.38      # lệch dưới chừng này rad thì tia tự ngậm vào mắt đá
const WIDE := 0.55
const BURN := 0.20      # mỗi nhịp đốt một phần năm giây
const SEAR := 0.075     # phần máu mất mỗi nhịp; con to ăn ít hơn
const BIG := 0.006
const C := Color(0.42, 1.0, 0.92)
var run: SideRun
var tw: TurtleWorld
var clean: bool = false
var lamps: Dictionary = {}  # mã trụ -> {p, n, on, yaw, len, beam, pool}
var eyes: Dictionary = {}   # mã mắt -> {p, n, k, halo, open}
var _t: float = 0.0
var _w: int = 0
var _burn: float = 0.0
var _queen: Enemy
var _sent: bool = false

func setup(r: SideRun) -> void:
	run = r; tw = r.tw; name = "ham"
	for k: String in run.q.lamps:
		var q: Dictionary = run.q.lamps[k]; lamps[k] = _lamp(StoryDay._v(q.p), not q.has("need"))
	for k: String in run.q.eyes:
		var q: Dictionary = run.q.eyes[k]; eyes[k] = _eye(StoryDay._v(q.p), float(q.get("yaw", 0)))
	tw.story_done.connect(func(s: String) -> void:
		for k: String in run.q.lamps: if String(run.q.lamps[k].get("need", "")) == s: _light(k))

func _put(id: String, at: Node3D, p: Vector3, sc: float, yaw: float = 0.0, lum: float = 1.0) -> Node3D:
	var m: Node3D = Data.model("env", id).instantiate(); at.add_child(m); m.position = p; m.scale = Vector3.ONE * sc; m.rotation.y = yaw; Toon.apply(m, false, lum); return m
func _lamp(p: Vector3, on: bool) -> Dictionary:
	var n := Node3D.new(); add_child(n); n.position = p; _put("env_checkpoint", n, Vector3.ZERO, 0.75, 0.0, 0.9)
	var g := Node3D.new(); n.add_child(g); g.position.y = 1.55; _put("env_quartz", g, Vector3(0, -0.55, 0), 0.62, 0.3, 1.8); g.visible = on
	var h := StoryDay._halo(n, Color(C, 0.7), 3.6, Vector3(0, 1.5, 0), false); h.visible = on
	var b := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(1, 1); q.center_offset = Vector3(0, 0, 0.5); b.mesh = q; var m := ShaderMaterial.new(); m.shader = sh(); b.material_override = m; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; b.visible = false; add_child(b); b.position = p + Vector3.UP * 1.15
	var pool := MeshInstance3D.new(); var q2 := PlaneMesh.new(); q2.size = Vector2(1, 1); q2.center_offset = Vector3(0, 0, 0.5); pool.mesh = q2; var m2 := ShaderMaterial.new(); m2.shader = sh(); m2.set_shader_parameter("soft", 1.0); pool.material_override = m2; pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pool.visible = false; add_child(pool); pool.position = p + Vector3.UP * 0.06
	tw.zone_wall(p, 0.95)
	return {"p": p, "gem": g, "halo": h, "on": on, "yaw": 0.0, "len": 0.0, "k": 0.0, "beam": b, "pool": pool}
func _eye(p: Vector3, yaw: float) -> Dictionary:
	var n := Node3D.new(); add_child(n); n.position = p; n.rotation.y = deg_to_rad(yaw); _put("env_monolith", n, Vector3(0, 0, -0.25), 0.62, 0.0, 0.95); var g := _put("env_quartz", n, Vector3(0, 0.95, 0.25), 0.42, 0.5, 0.5)
	var h := StoryDay._halo(n, Color(1.0, 0.82, 0.42, 0.35), 1.9, Vector3(0, 1.3, 0.4), false); return {"p": p, "n": n, "gem": g, "k": 0.0, "halo": h, "open": false}
func _light(k: String) -> void:
	var l: Dictionary = lamps[k]; l["on"] = true; l.gem.visible = true; l.halo.visible = true; FxFine.of(tw).flare(l.p + Vector3.UP * 1.5, 2.6, 0.35, 1.0, C); FxFine.of(tw).motes(l.p + Vector3.UP * 1.2, 1.2, 16, 1.0, C); Audio.sfx("jingle_mo_khoa", 0.8); _dawn()
func _dawn() -> void:  # thêm một nguồn sáng: cả hầm sáng lên một nấc
	var a: float = tw._env.ambient_light_energy; create_tween().tween_property(tw._env, "ambient_light_energy", a + 0.10, 0.8)

static var _sh: Shader
static func sh() -> Shader:  # tia: lõi sáng, hai bên loãng dần, bụi trôi dọc tia; "soft": vệt hắt xuống đất, không có lõi
	if _sh == null:
		_sh = Shader.new(); _sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;
uniform vec4 c : source_color = vec4(0.42, 1.0, 0.92, 1.0); uniform float k = 1.0; uniform float len = 10.0; uniform float soft = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float x = abs(UV.x - 0.5) * 2.0; float z = UV.y * len; float a = n(vec2(UV.x * 5.0, z * 0.9 - TIME * 3.2)) * 0.6 + n(vec2(UV.x * 11.0 + 3.0, z * 2.1 - TIME * 5.5)) * 0.4;
	float ends = smoothstep(0.0, 0.06, UV.y) * (1.0 - smoothstep(0.93, 1.0, UV.y) * (1.0 - soft * 0.4));
	float side = pow(1.0 - clamp(x, 0.0, 1.0), 1.8); float core = exp(-pow(x * (3.6 + 2.6 * a), 2.0)) * (0.55 + 0.45 * a) * (1.0 - 0.45 * UV.y);
	vec3 col = mix(c.rgb * side * (0.16 + 0.44 * a), c.rgb * side * 0.30, soft) + mix(vec3(0.9, 1.0, 0.98), c.rgb, 0.25) * core * 0.95 * (1.0 - soft);
	ALBEDO = col * k * ends; ALPHA = 1.0;
}"""
	return _sh

func goal(s: Dictionary, g: Dictionary) -> void:
	if String(s.do) == "eye": g.n = (s.eyes as Array).size(); g.have = (s.eyes as Array).filter(func(k: String) -> bool: return eyes[k].open).size()
	elif not _sent: g.n = int(s.sec); g.have = mini(int(s.sec), int(_t))
func _next(s: Dictionary) -> String:
	for k: String in s.eyes: if not eyes[k].open: return k
	return ""
func stand(k: String) -> Vector3:  # chỗ đứng cho tia chiếu đúng mắt này: giữa trụ và mắt
	var e: Dictionary = eyes[k]; var l: Dictionary = lamps[String(run.q.eyes[k].lamp)]; var d: Vector3 = e.p - l.p; return l.p + d.normalized() * 3.0
func aim(s: Dictionary, p: Vector3) -> Dictionary:
	if String(s.do) == "eye":
		var k := _next(s); return {} if k == "" else {"p": stand(k)}
	var at := StoryDay._v(s.at)
	if StoryLate._flat(p, at) > float(s.r): return {"p": at + Vector3(0, 0, 2.4)}
	var e := tw.story.acts._foe_near(p, 12.0) as Enemy; return {"p": e.global_position, "e": e} if e else ({"p": at + Vector3(0, 0, 2.4)} if StoryLate._flat(p, at) > 4.0 else {})

func step(s: Dictionary, p: Vector3, dt: float) -> bool:
	match String(s.do):
		"eye":
			if _t == 0.0 and s.has("foes") and p.distance_to(stand(_next(s))) < 5.0: _t = 0.01; _send(s.foes)
			elif _t > 0.0: _t += dt
			if _next(s) != "": return false
			_t = 0.0; return true
		"hold": return _hold(s, p, dt)
	return true
func _send(w: Array) -> void:  # [[loài], [x, z]] từng tốp
	for g: Array in w:
		var c := StoryDay._v(g[1])
		for i in (g[0] as Array).size(): tw.story._spawn(String(g[0][i]), tw.inside(c + Vector3((i % 3) * 1.2 - 1.2, 0, (i / 3) * 1.2)))
	Audio.sfx("canh_bao_bo", 0.8)
func _hold(s: Dictionary, p: Vector3, dt: float) -> bool:
	if not _sent:
		if StoryLate._flat(p, StoryDay._v(s.at)) > float(s.r): return false
		_t += dt
		while _w < s.waves.size() and _t >= float(s.waves[_w][0]): _send([[s.waves[_w][1], s.waves[_w][2]]]); _w += 1
		if _t < float(s.sec): return false
		_sent = true; _queen = tw.story._spawn(String(s.last), StoryDay._v(s.last_at)); tw.rumble.emit(0.6); tw.shake(0.4); Audio.sfx("canh_bao_bo", 1.0); s["word"] = s.word2; s["text"] = s.word2; s["pic"] = s.pic2; tw.story_step.emit(s, tw.story.idx, tw.story.steps.size()); return false
	if is_instance_valid(_queen) and not _queen.health.dead: return false
	return not tw.enemies.any(func(e: Enemy) -> bool: return is_instance_valid(e) and not e.health.dead and StoryLate._flat(e.global_position, StoryDay._v(s.at)) < 13.0)  # con lạc lại ở phòng trước không giữ chân người chơi

func tick(dt: float, p: Vector3) -> void:
	_burn -= dt; var bite := _burn <= 0.0
	if bite: _burn = BURN
	var t := Time.get_ticks_msec() * 0.001; var near := ""
	for k: String in lamps: if lamps[k].on and StoryLate._flat(p, lamps[k].p) < REACH and (near == "" or StoryLate._flat(p, lamps[k].p) < StoryLate._flat(p, lamps[near].p)): near = k
	for k: String in lamps:
		var l: Dictionary = lamps[k]; l.gem.rotation.y += dt * 0.8; l.gem.position.y = 1.55 + 0.06 * sin(t * 2.0); l["k"] = move_toward(float(l.k), 1.0 if k == near else 0.0, dt * 3.5)
		var b: MeshInstance3D = l.beam; b.visible = l.k > 0.01; l.pool.visible = b.visible
		if not b.visible: continue
		var d := (p - (l.p as Vector3)) * Vector3(1, 0, 1)
		if d.length() > 0.3 and k == near: l["yaw"] = rotate_toward(float(l.yaw), _assist(k, atan2(d.x, d.z)), TURN * dt)
		var dir := Vector3(sin(l.yaw), 0, cos(l.yaw)); var far := tw.beam_len(l.p + dir * 0.9, dir, LONG) + 0.9; l["len"] = lerpf(float(l.len), far, 1.0 - exp(-18.0 * dt)) if far > l.len else far
		for q: Array in [[b, 1.5, 1.0], [l.pool, 3.0, 0.9]]:
			var o: MeshInstance3D = q[0]; o.rotation.y = l.yaw; o.scale = Vector3(float(q[1]) * (0.94 + 0.06 * sin(t * 13.0)), 1.0, float(l.len)); var m := o.material_override as ShaderMaterial; m.set_shader_parameter("k", float(l.k) * float(q[2])); m.set_shader_parameter("len", float(l.len))
		var tip: Vector3 = l.p + dir * float(l.len)
		if Engine.get_physics_frames() % 7 == 0: FxFine.of(tw).motes(l.p + dir * randf() * float(l.len) + Vector3.UP * 1.1, 0.25, 1, 0.8, C, 0.10)
		if Engine.get_physics_frames() % 5 == 0: FxFine.of(tw).ground_light(tip * Vector3(1, 0, 1), 1.3, 0.2, 0.5 * float(l.k), C)
		if l.k > 0.6: _shine(l, dir, dt, bite)
	for k: String in eyes:
		var e: Dictionary = eyes[k]; var h: Sprite3D = e.halo
		if e.open: h.modulate = Color(C, 0.75 + 0.15 * sin(t * 2.0)); h.scale = Vector3.ONE * 1.5
		else: h.modulate = Color(1.0, 0.82, 0.42, 0.3 + 0.12 * sin(t * 3.0) + 0.55 * float(e.k)); h.scale = Vector3.ONE * (1.0 + 1.1 * float(e.k))
func _assist(k: String, yaw: float) -> float:  # đứng gần đúng hướng một mắt chưa mở thì tia tự ngậm vào mắt ấy, khỏi nhích từng chút
	for i: String in eyes:
		if eyes[i].open or String(run.q.eyes[i].lamp) != k: continue
		var v: Vector3 = eyes[i].p - lamps[k].p; var a := atan2(v.x, v.z)
		if absf(angle_difference(yaw, a)) < SNAP or StoryLate._flat(tw.player.global_position, stand(i)) < 1.7: return a  # đứng trên vết sáng dưới đất là tia trúng
	return yaw
func _off(l: Dictionary, dir: Vector3, at: Vector3) -> Vector2:  # [dọc tia, lệch ngang]
	var v: Vector3 = (at - (l.p as Vector3)) * Vector3(1, 0, 1); var a := v.dot(dir); return Vector2(a, (v - dir * a).length())
func _shine(l: Dictionary, dir: Vector3, dt: float, bite: bool) -> void:
	for k: String in eyes:
		var e: Dictionary = eyes[k]
		if e.open: continue
		var q := _off(l, dir, e.p); var hit := q.x > 0.0 and q.x < float(l.len) + 2.0 and q.y < 0.95
		if hit and e.k == 0.0: Audio.sfx("ui_bam", 0.6)
		e["k"] = clampf(float(e.k) + (dt / LOCK if hit else -dt * 0.8), 0.0, 1.0)
		if e.k >= 1.0: _open(k)
	if not bite: return
	for e: Enemy in tw.enemies.duplicate():
		if not is_instance_valid(e) or e.health.dead or e.hidden_now: continue
		var q := _off(l, dir, e.global_position)
		if q.x < 0.0 or q.x > float(l.len) + 0.4 or q.y > WIDE + float(e.def.radius) * 0.7: continue
		var big: bool = e.def.get("elite", false); if e.rock > 0: e.peel(0.8)
		e.health.hit(maxf(1.0, e.health.max_hp * (BIG if big else SEAR)) + e.health.armor, 1.0, 1.0, false, "", "skill"); FxFine.of(tw).embers(e.global_position + Vector3.UP * e.mid, 0.35, 3, 0.7, C, 0.9, 0.06)
func _open(k: String) -> void:
	var e: Dictionary = eyes[k]; e["open"] = true; var g := tw.terrain.find(String(run.q.eyes[k].get("gate", "")))
	FxFine.of(tw).flare(e.p + Vector3.UP * 1.3, 2.2, 0.3, 1.0, C); FxFine.of(tw).motes(e.p + Vector3.UP * 1.2, 0.8, 12, 0.9, C); Audio.sfx("jingle_mo_khoa", 0.9); Audio.buzz(30)
	if not g.is_empty(): tw.terrain._open_gate(g); tw.shake(0.3); Audio.sfx("vo_da", 0.9)
	_dawn()
