class_name Ally
extends Node3D
## Bạn canh đêm từ vùng 4: ba quái con, Gùm, hoặc hai người tị nạn. Quái con và Gùm lao vào đánh gần, dân đứng gần lều ném đá. Không ai đánh trúng được họ.
var tw: TurtleWorld
var kind: String = "cub"
var post: Vector3        # chỗ đứng khi không có quái, tính theo gốc lưng
var ap: AnimationPlayer
var hits: int = 0
var _t: float = 1.0
var _foe: Enemy

static func make(w: TurtleWorld, k: String, i: int, p: Vector3) -> Ally:
	var a := Ally.new(); a.tw = w; a.kind = k; a.post = p; w.back.add_child(a); a.position = p; var m: Node3D
	match k:
		"cub": m = Data.model("creatures", ["enemy_crystal_beetle", "enemy_rock_lizard", "enemy_crystal_beetle"][i % 3]).instantiate(); m.scale = Vector3.ONE * [0.46, 0.52, 0.40][i % 3]
		"gum": m = Data.model("creatures", "boss_gum").instantiate(); m.scale = Vector3.ONE * 0.52
		_: m = Data.model("creatures", ["npc_villager_a", "npc_villager_b"][i % 2]).instantiate()
	a.add_child(m); Toon.apply(m, false, 0.9); a.ap = Toon.anim(m); Toon.loops(a.ap, ["idle", "Idle", "run", "walk", "Walk"]); a._play(["idle", "Idle"])
	w.vfx.burst(TurtleWorld.BACK + p + Vector3.UP * 0.5, Color("#a7e06a"), 8, 3.0); return a
func _play(l: Array, sp: float = 1.0) -> void:
	for n: String in l:
		if ap.has_animation(n):
			if ap.current_animation != n: ap.play(n, 0.12, sp)
			return
func _physics_process(dt: float) -> void:
	if tw.at != "back": return
	_t -= dt; var S: Dictionary = Data.turtle.allies[kind]
	if not is_instance_valid(_foe) or _foe.health.dead or _foe.hidden_now or Engine.get_physics_frames() % 30 == get_index() % 30: _foe = _pick()
	var goal := TurtleWorld.BACK + post; var reach := 0.5
	if _foe: goal = _foe.global_position if kind != "folk" else global_position; reach = float(_foe.def.radius) + (1.3 if kind == "gum" else 0.8)
	var v := goal - global_position; v.y = 0.0
	if v.length() > reach and _t < 1.1:
		var q := tw.inside(global_position + v.normalized() * minf((3.0 if kind == "gum" else 3.8) * dt, v.length())); global_position = Vector3(q.x, 0, q.z); rotation.y = lerp_angle(rotation.y, atan2(v.x, v.z), 1.0 - exp(-9.0 * dt)); _play(["run", "Walk", "walk"], 1.3); return
	if _foe == null: _play(["idle", "Idle"]); return
	var f := _foe.global_position - global_position; rotation.y = lerp_angle(rotation.y, atan2(f.x, f.z), 0.2)
	if _t > 0.0:
		if _t < float(S.every) - 0.6: _play(["idle", "Idle"])
		return
	_t = float(S.every); hits += 1; ap.stop(); _play(["attack", "Attack", "throw", "Throw", "talk"], 1.6); var e := _foe; var dmg := float(S.dmg) * Tribe.heart_k()
	if kind == "folk":
		var pr := tw._free_proj()
		if pr: pr.from_enemy = false; pr.ally = true; pr.hot = false; pr.power = dmg; pr.fire("", "wp_pebble", global_position + Vector3.UP * 1.3, e.global_position + Vector3.UP * e.mid, 15.0, 0.7, e); Audio.sfx("nem_vut", 0.3)
		return
	var who := e.get_instance_id(); get_tree().create_timer(0.3, false).timeout.connect(_bite.bind(who, dmg))
func _bite(who: int, dmg: float) -> void:
	var e := instance_from_id(who) as Enemy
	if e == null or e.health.dead or not is_inside_tree(): return
	tw.vfx.impact(e.global_position + Vector3.UP * e.mid, kind == "gum"); e.health.hit(dmg, 1.0, 1.0, false, "", "skill"); e.knock(global_position, 0.8 if kind == "gum" else 0.3)
	if kind == "gum": tw.shake(0.1); Audio.sfx("bom_no", 0.4); for z: Enemy in tw.enemies_in(e.global_position, 2.2).filter(func(q: Enemy) -> bool: return q != e): z.health.hit(dmg * 0.5, 1.0, 1.0, false, "", "skill")
func _pick() -> Enemy:
	var b: Enemy = null; var bd := 99.0
	for e in tw.enemies:
		if is_instance_valid(e) and not e.health.dead and not e.hidden_now:
			var q := e.flat_dist(global_position)
			if q < bd: bd = q; b = e
	return b
