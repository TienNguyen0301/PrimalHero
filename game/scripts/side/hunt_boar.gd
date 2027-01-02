class_name HuntBoar
extends Node3D
## Săn Heo Đá Già (chuyến "heo"): lần dấu tới ổ, dụ nó húc đá cho nứt giáp, nó phá vách chạy thì Lợn Gai của mình tới chở đuổi theo mà húc vỡ nốt giáp,
## rồi đối đầu ở ổ. Khác Giếng Đá: con thú chạy, mình đuổi. Không giết: còn một máu thì nó cúi đầu chịu thua.
## Bốn bước "act" trong data/side.json gọi vào đây theo khoá "do": den, chase, last. Số đo của con thú ở enemies.json "old_boar".
const WAKE := 5.0       # đi sát tới chừng này thì nó thức luôn, khỏi cần mồi
const EAT := 2.6        # nó mải ăn mồi: lúc ấy mình nép ra sau đá
const PLATES := 4
const TIRED := 42.0     # dụ hoài không trúng đá thì nó cũng tự chạy, chuyện không kẹt
const NEAR := 11.0      # bỏ xa hơn chừng này thì nó chậm lại chờ
const REST := 1.25      # hai cú húc vỡ giáp cách nhau ít nhất chừng này
const PUFF := [4.2, 1.3] # chạy chừng này giây thì hụt hơi chừng này giây: lúc ấy là lúc áp vào húc
const KICK := 2.3       # cứ chừng này giây nó hất đá lại phía sau
var run: SideRun
var tw: TurtleWorld
var e: Enemy
var clean: bool = false  # giáp vỡ hết trước khi về tới ổ
var _t: float = 0.0
var _was: int = -1
var _combo: int = 0
var _hit: bool = false
var _bang: bool = false
var _asleep: bool = true
var _eating: float = EAT
var _i: int = 0
var _flinch: float = 0.0
var _peel: float = 0.0
var _kick: float = 0.0
var _call: float = -1.0
var _pal: Node3D
var _from := Vector3.ZERO
var _kids: bool = false
var _bow: float = -1.0

func setup(r: SideRun) -> void:
	run = r; tw = r.tw; name = "san"; var s := _step("o"); e = tw.spawn("old_boar", StoryDay._v(s.at)); e.give_rock(PLATES); e.set_meta("ram", true); e.health.spare = 1
	e.def = e.def.duplicate(); e._yaw = 0.35; e._model.rotation.y = e._yaw; _still(true); e.crashed.connect(func(_c: Object, _p: Vector3) -> void: _bang = true)
	for m: ShaderMaterial in e._mats: m.set_shader_parameter("tint", Color(0.80, 0.82, 0.90))  # lông bạc: con già
func dbg() -> String: return "heo %s giáp %d máu %d mốc %d" % [e.global_position.snappedf(0.1), e.rock, e.health.hp, _i] if is_instance_valid(e) else ""
func _step(k: String) -> Dictionary:
	for s: Dictionary in run.q.steps: if s.id == k: return s
	return {}
func _open(k: String) -> void:
	var g := tw.terrain.find(k)
	if not g.is_empty(): tw.terrain._open_gate(g)
func _still(on: bool) -> void:
	e.set_physics_process(not on)
	if on: e.velocity = Vector3.ZERO

func goal(s: Dictionary, g: Dictionary) -> void:
	if String(s.do) == "chase": g.n = PLATES; g.have = PLATES - e.rock
func aim(s: Dictionary, p: Vector3) -> Dictionary:
	if not is_instance_valid(e) or _bow >= 0.0: return {}
	if e.rock > 0 and String(s.do) != "chase" and tw.player.mount == null:  # chưa có thú thì chỉ chỗ đứng sau đá, không chỉ vào nó
		var o := tw.story._block_near(s, p)
		if not o.is_empty(): var d: Vector3 = o.solid[0] - e.global_position; d.y = 0.0; return {"p": o.solid[0] + d.normalized() * (float(o.solid[1].x) * 0.5 + 1.0)}
	return {"p": e.global_position, "e": e}

func step(s: Dictionary, p: Vector3, dt: float) -> bool:
	if not is_instance_valid(e): return true
	_t += dt; var ok := false
	match String(s.do):
		"den": ok = _den(p)
		"chase": ok = _chase(s, p, dt)
		"last": ok = _last(p, dt)
	if ok: _t = 0.0
	return ok
func tick(dt: float, _p: Vector3) -> void:
	if not is_instance_valid(e): return
	_peel = maxf(0.0, _peel - dt); _flinch = maxf(0.0, _flinch - dt)
	if _asleep: e.hidden_now = true
	if _asleep and run.step_id() != "o": e._model.scale = Vector3(1.0, 0.90 + 0.035 * sin(Time.get_ticks_msec() * 0.0021), 1.0) * e._base
	if _asleep: return
	if tw.player in e._hits and e.state == Enemy.St.ATTACK:
		if not _hit: _hit = true; run.hits += 1
	elif e.state != Enemy.St.ATTACK: _hit = false
	_again()
	_was = e.state

# ---------------- ở ổ: ngủ, thức, dụ húc đá ----------------
func _den(p: Vector3) -> bool:
	if _asleep:
		_eat(p); return false
	if _eating > 0.0: return false
	return (e.rock < PLATES or _t > TIRED) and not e.staggered() and e.state != Enemy.St.ATTACK
func _eat(p: Vector3) -> void:  # ngửi thấy mồi: mở mắt, lon ton lại ăn, ăn xong mới thấy mình
	var s := _step("moi"); var b := StoryDay._v(s.to); var d := b - e.global_position; d.y = 0.0; e._model.scale = Vector3.ONE * e._base
	if _t < 0.7 and e.flat_dist(p) > WAKE: return
	if d.length() > 1.7 and e.flat_dist(p) > WAKE * 0.5: e.global_position += d.normalized() * 2.6 * get_physics_process_delta_time(); e._yaw = lerp_angle(e._yaw, atan2(d.x, d.z), 0.15); e._model.rotation.y = e._yaw; e.play("run", 0.8); _eating = EAT; return
	_eating -= get_physics_process_delta_time(); e.play("idle", 1.6); e._model.rotation.x = 0.16 + 0.07 * sin(_t * 9.0)
	if _eating > 0.0 and e.flat_dist(p) > 2.6: return
	_eating = 0.0; e._model.rotation.x = 0.0; var m: Node3D = (tw.story.acts.o.get("moi", {}) as Dictionary).get("n")
	if is_instance_valid(m): m.visible = false; FxImpact.of(tw).debris("la", b + Vector3.UP * 0.6, Vector3.ZERO, 8, 3.0, 0.25, 0.8, 1.0, 0.5)
	_wake(p)
func _wake(p: Vector3) -> void:
	_asleep = false; _t = 0.0; e.hidden_now = false; _still(false); e.home = p; e.alert(); tw.rumble.emit(0.5); tw.shake(0.4); Audio.sfx("canh_bao_bo", 1.0); Audio.sfx("rua_buoc", 0.9); FxFine.of(tw).dust(e.global_position, 1.8, 16, 2.6, 1.6, 0.9, 0.5)

# ---------------- đuổi ----------------
func peel() -> bool:  # Lợn Gai húc trúng khi đang đuổi: rơi một lớp giáp
	if e.rock <= 0 or _peel > 0.0 or _asleep: return false
	_peel = REST; _flinch = 1.5; e.peel(0.0 if not e.is_physics_processing() else 1.2); tw.shake(0.3); Audio.buzz(40); return true
func _chase(s: Dictionary, p: Vector3, dt: float) -> bool:
	var l: Array = s.path
	if _call < 0.0:  # nó phá vách mà chạy; Lợn Gai chạy vào từ lối mình đã vào
		_asleep = false; e.hidden_now = false; e._model.rotation.x = 0.0; _call = 0.0; _i = 0; _kick = KICK; _still(true); e.state = Enemy.St.CHASE; e._go(Enemy.St.CHASE, 99.0)
		_open(String(s.wall))
		tw.shake(0.5); Audio.sfx("vo_da", 1.0); Audio.sfx("canh_bao_bo", 0.9); e.health.spare = roundi(e.health.max_hp * 0.8)  # đang chạy thì đòn thường chỉ làm xước, phần chính để dành cho lúc đối đầu
		_pal = Mounts.make("boar"); add_child(_pal); _from = StoryDay._v(s.pal); _pal.position = _from; StoryLate._clip(Toon.anim(_pal), "run", 1.5)
	if tw.player.mount == null:
		_call += dt; var k := clampf((_call - 0.3) / 1.1, 0.0, 1.0)
		if is_instance_valid(_pal):
			_pal.position = _from.lerp(p, k); _pal.rotation.y = atan2(p.x - _from.x, p.z - _from.z)
			if Engine.get_physics_frames() % 5 == 0: FxFine.of(tw).dust(_pal.position, 0.5, 3, 1.2, 0.8, 0.5, 0.4)
		if k >= 1.0:
			if is_instance_valid(_pal): _pal.queue_free()
			tw.player.set_mount(true); Audio.sfx("jingle_mo_khoa", 0.8); FxFine.of(tw).motes(p + Vector3.UP * 0.6, 0.8, 10, 0.8, Color(1.0, 0.86, 0.5)); Audio.buzz(30)
	var at := e.global_position; var to := StoryDay._v(l[_i]); var d := to - at; d.y = 0.0; var gap := e.flat_dist(p)
	var sp := Progress.move_speed() * (1.30 if tw.player.mount == null else 1.0) * 0.92
	if _flinch > 1.0: sp *= 0.45
	elif _flinch > 0.0 or e.rock == 0: sp *= 1.3
	elif tw.player.mount and fmod(_t, PUFF[0] + PUFF[1]) > PUFF[0]:
		sp *= 0.5
		if Engine.get_physics_frames() % 9 == 0: FxFine.of(tw).dust(at + Vector3(sin(e._yaw), 0.0, cos(e._yaw)) * 1.5 + Vector3.UP * 0.9, 0.35, 4, 0.8, 0.7, 0.5, 0.5)  # thở phì phò
	elif gap > NEAR: sp *= clampf(1.0 - (gap - NEAR) / 8.0, 0.0, 1.0)
	if tw.player.mount == null and _i >= 2: sp = 0.0  # ra khỏi vách thì chờ mình lên lưng thú đã
	if sp > 0.1:
		at += d.normalized() * minf(sp * dt, d.length()); e.global_position = at; var yaw := atan2(d.x, d.z); e._yaw = lerp_angle(e._yaw, yaw, 1.0 - exp(-9.0 * dt)); e._model.rotation.y = e._yaw; e.play("run", clampf(sp / 3.4, 1.0, 2.2))
		if Engine.get_physics_frames() % 4 == 0: FxFine.of(tw).dust(at - d.normalized() * 1.2, 0.8, 4, 1.8, 1.0, 0.6, 0.45)
	else: e._yaw = lerp_angle(e._yaw, atan2(p.x - at.x, p.z - at.z), 1.0 - exp(-5.0 * dt)); e._model.rotation.y = e._yaw; e.play("idle", 2.0)
	if tw.player.mount and gap < 2.5 and tw.player.velocity.length() > 2.4 and peel(): Audio.sfx("bom_no", 0.5)  # thân nó to: mõm lợn mình chạm mông nó là trúng
	_kick -= dt
	if _kick <= 0.0 and tw.player.mount and gap < 13.0 and gap > 2.5 and e.rock > 0:  # chân sau hất đá lại: lách sang bên
		_kick = KICK; var v := tw.player.velocity * Vector3(1, 0, 1); var aim_ := tw.inside(p + v * 0.85); tw.telegraph(e).circle(aim_, 1.25, 0.9); tw.throw_enemy(at + Vector3.UP * 0.6, aim_, float(e.def.attack) * 0.5, 1.25); Audio.sfx("nem_vut", 0.6); FxImpact.of(tw).debris("da", at + Vector3.UP * 0.4, (aim_ - at).normalized() * 3.0, 6, 3.6, 0.24, 0.8, 1.0, 0.5)
	if d.length() > 0.5: return false
	_i += 1
	for g: Array in s.get("doors", []):
		if int(g[0]) == _i: _open(String(g[1])); tw.shake(0.4); Audio.sfx("vo_da", 1.0)
	if e.rock == 0 and _i < l.size() and _i % int(s.lap) == int(s.home): _i = l.size()  # giáp hết rồi thì về thẳng ổ, không chạy thêm vòng nữa
	if _i < l.size(): return false
	_i = l.size() - 1
	if gap > 9.0: return false
	clean = e.rock == 0; e.health.spare = 1; _still(false); e.home = e.global_position; e.def["windup"] = 0.9; e._go(Enemy.St.CHASE, 0.8); tw.rumble.emit(0.4); Audio.sfx("canh_bao_bo", 1.0); tw.shake(0.3); return true

# ---------------- đối đầu ở ổ ----------------
func _mounted(p: Vector3) -> void:  # vào thẳng đoạn cuối (bỏ qua đoạn đuổi) vẫn có thú và con heo đã thức
	if _asleep: _wake(p)
	if tw.player.mount == null: tw.player.set_mount(true)
func _again() -> void:  # húc hụt thì quay đầu húc liền, mệt mới nghỉ; đâm vào đá thì choáng, không húc tiếp
	if not e.is_physics_processing() or e.state != Enemy.St.RECOVER or _was != Enemy.St.ATTACK: return
	var most := 1 if run.step_id() == "o" else (3 if e.health.hp < e.health.max_hp * 0.45 else 2)
	_combo += 1
	if _bang or _combo >= most: _combo = 0; _bang = false; e.def["windup"] = 0.9; return
	var to := tw.player.global_position - e.global_position; to.y = 0.0; e.def["windup"] = 0.5; e._begin(tw.player, to, to.length()); Audio.sfx("canh_bao_bo", 0.6)
func _last(p: Vector3, dt: float) -> bool:
	if _bow >= 0.0: return _yield(p, dt)
	_mounted(p)
	if e.state == Enemy.St.IDLE: e.home = p; e.alert()
	if not _kids and e.health.hp < e.health.max_hp * 0.55:
		_kids = true; var c := StoryDay._v(_step("o").at)
		for x: float in [-7.5, 7.5]: tw.story._spawn("wild_boar", tw.inside(c + Vector3(x, 0, 5.5)))
		Audio.sfx("canh_bao_bo", 1.0); tw.shake(0.2)
	if e.health.hp > maxi(1, roundi(e.health.max_hp * 0.03)): return false
	_bow = 0.0; _still(true); e.health.immune = true; e.hidden_now = true; tw.player.combat.cancel(); e._go(Enemy.St.CHASE, 99.0); e._stagger = 0.0
	for t in tw._tele: if t.owner_id == e.get_instance_id(): t.stop()
	for o: Enemy in tw.enemies.duplicate(): if o != e and is_instance_valid(o) and not o.health.dead: o.health.hit(99999.0, 1.0, 1.0, false, "", "skill")
	var s := tw.story.now(); s["word"] = "Nó chịu thua"; s["text"] = "Nó chịu thua"; s["pic"] = ["heart"]; tw.story_step.emit(s, tw.story.idx, tw.story.steps.size())
	e.play("idle", 0.7); tw.player.health.immune = true; Audio.sfx("rua_buoc", 0.7); FxFine.of(tw).dust(e.global_position, 1.6, 14, 2.0, 1.4, 1.0, 0.45); return false
func _yield(p: Vector3, dt: float) -> bool:  # cúi đầu: gục mõm xuống, bụi vàng bay lên, hai con chạm nhau
	var was := _bow; _bow += dt; var k := smoothstep(0.0, 0.9, _bow) * (1.0 - smoothstep(2.3, 2.9, _bow)); e._yaw = lerp_angle(e._yaw, atan2(p.x - e.global_position.x, p.z - e.global_position.z), 1.0 - exp(-6.0 * dt)); e._model.rotation = Vector3(0.52 * k, e._yaw, 0); e._model.position.y = -0.16 * k
	tw.story.look = (e.global_position + p) * 0.5 if _bow < 2.8 else Vector3.INF
	if was < 1.0 and _bow >= 1.0:
		var m := (e.global_position + p) * 0.5 + Vector3.UP * 1.2; FxFine.of(tw).flare(m, 2.8, 0.4, 1.0, Color(1.0, 0.82, 0.42)); FxFine.of(tw).motes(m, 1.8, 26, 1.4, Color(1.0, 0.86, 0.5)); Audio.sfx("jingle_mo_khoa", 1.0); Audio.buzz(50)
		if not Side.bond("boar"): tw.banner.emit("Lợn Gai mạnh hơn!", "Húc vỡ giáp đá")
	if _bow < 3.4: return false
	tw.player.health.immune = false; return true
func _exit_tree() -> void:
	if tw and is_instance_valid(tw) and tw.player and _bow >= 0.0: tw.player.health.immune = false
