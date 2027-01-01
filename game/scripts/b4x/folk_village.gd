class_name FolkVillage
extends Node3D
## Dân làng trên lưng Cụ Rùa trong ngày có chuyện (chủ: Journey): sưởi quanh lửa và run khi lạnh, người được cứu (cờ cuu_dan) có mặt từ đó,
## reo khi hero mang đồ về, đêm nép sau lều. Không có khối chặn nên không cản hero.
const FIRE := Vector3(0.0, 0.0, -1.3)
const CHIEF := Vector3(-2.9, 0.0, -4.7)     # cạnh lều, phía đầu Cụ: ném sỏi ra đường được, ở trong khung
const SIT := Vector3(1.15, 0.0, -0.75)      # người vẫn sưởi bên lửa
const SAVED := Vector3(-1.2, 0.0, -0.55)    # người được cứu
const HIDE := [Vector3(2.0, 0.0, -6.7), Vector3(-2.0, 0.0, -6.7)]
const HUDDLE := [Vector3(-1.3, 0.0, -2.1), Vector3(0.95, 0.0, -2.35)]  # ngày chuyện bếp yếu: thêm hai người co ro quanh lửa cho thấy cả làng đang lạnh
var extra: Array[Dictionary] = []
var _climb: float = -1.0     # người được cứu đang leo lên chòi (giây), -1 chưa
var _shots: int = 0
var tw: TurtleWorld
var mood: BeastMood
var chief: Node3D
var folk: Array[Dictionary] = []   # {n, ap, icon, post, saved}
var cheer_t: float = 0.0
var _t: float = 0.0

func setup(t: TurtleWorld, m: BeastMood) -> void:
	tw = t; mood = m; name = "folk_village"
	for c in tw.back.get_children():
		if "npc_chief_guide" in String(c.scene_file_path): chief = c; chief.add_to_group("noi:chief")  # trưởng làng cạnh lều: bong bóng hiện trên đầu cụ
	if chief and tw._bd.is_empty() and Tribe.wide() <= 1.0: _move_chief()
	_add("npc_villager_b", SIT, false)
	if bool(Story.rule("weak_fire", false)):
		for i in HUDDLE.size():
			var n: Node3D = Data.model("creatures", "npc_villager_b" if i == 0 else "npc_villager_a").instantiate(); add_child(n); n.position = HUDDLE[i]; n.scale = Vector3.ONE * 0.82; Toon.calm(Toon.apply(n, true))
			var ap := Toon.anim(n); Toon.loops(ap, ["idle"]); ap.play("idle"); ap.seek(0.4 + i * 0.9); extra.append({"n": n, "ap": ap})
	if Story.flag("cuu_dan"): _add("npc_villager_a", SAVED, true)

func _move_chief() -> void:  # dời cụ cùng khối chặn của cụ (zones dựng cả hai ở chỗ cũ), khỏi để lại vật cản vô hình
	var old := chief.position; var d := CHIEF - old; chief.position = CHIEF
	for c in tw.back.get_children():
		if c is StaticBody3D and (c as Node3D).position.distance_to(old) < 0.05: (c as Node3D).position += d
	for l: Array in [tw._bsol0, tw._bsol]:
		for q: Array in l:
			if (q[0] as Vector3).distance_to(old) < 0.05 or (q[0] as Vector3).distance_to(TurtleWorld.BACK + old) < 0.05: q[0] += d

func _add(id: String, post: Vector3, saved: bool) -> void:
	var n: Node3D = Data.model("creatures", id).instantiate(); add_child(n); n.position = post; n.scale = Vector3.ONE * 0.95; Toon.calm(Toon.apply(n, true))
	var ap := Toon.anim(n); Toon.loops(ap, ["idle", "walk"]); ap.play("idle"); ap.seek(folk.size() * 0.7)
	var s := Sprite3D.new(); s.billboard = BaseMaterial3D.BILLBOARD_ENABLED; s.shaded = false; s.no_depth_test = true; s.pixel_size = 0.0036; s.visible = false; add_child(s)
	folk.append({"n": n, "ap": ap, "icon": s, "post": post, "saved": saved})
	if saved: n.add_to_group("noi:dan"); StoryDay.axe(n)

func saved_here() -> bool: return folk.any(func(q: Dictionary) -> bool: return q.saved)
func cheer() -> void: cheer_t = 2.4
func night() -> bool: return tw.cyc.phase == DayCycle.P.NIGHT

func _extras(dt: float, cold: float) -> void:  # lửa leo lét: ngồi thu mình, run; lửa về thì bật dậy reo; đêm nép sau lều
	for i in extra.size():
		var q := extra[i]; var n: Node3D = q.n; var ap: AnimationPlayer = q.ap
		var lit := Story.flag("manh_am"); var goal: Vector3 = HIDE[i] + Vector3(0.9 * (1 - 2 * i), 0, 0.3) if night() else HUDDLE[i]
		var d := goal - Vector3(n.position.x, 0, n.position.z); var walking := d.length() > 0.12
		if walking: n.position += d.normalized() * minf(d.length(), 2.6 * dt); n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), 0.2)
		else:
			var f := FIRE - n.position
			if cheer_t > 0.0: f = Vector3(0, 0, 1)
			n.rotation.y = lerp_angle(n.rotation.y, atan2(f.x, f.z), 1.0 - exp(-6.0 * dt))
		var sit := not lit and not walking and cheer_t <= 0.0
		var body := n.get_child(0) as Node3D
		body.scale.y = move_toward(body.scale.y, 0.62 if sit else 1.0, dt * 2.0); body.rotation.x = move_toward(body.rotation.x, 0.28 if sit else 0.0, dt * 2.0)
		body.position = Vector3(sin(_t * 41.0 + i * 2.0) * 0.035 if sit and fmod(_t + i * 1.7, 2.4) < 1.4 else 0.0, absf(sin(_t * 9.0 + i * 2.3)) * 0.42 if cheer_t > 0.0 and not night() else 0.0, 0.0)
		var want := "walk" if walking else "idle"
		if ap.current_animation != want: ap.play(want, 0.2)

func _at_plot(dt: float, q: Dictionary) -> bool:  # ô chòi vừa bày: chạy tới đứng cạnh, ngoái nhìn hero, vẫy gọi
	if night() or Tribe.lv("tower") > 0 or not tw.has_plot("tower") or not Tribe.shown("tower"): return false
	var n: Node3D = q.n; var ap: AnimationPlayer = q.ap; (q.icon as Sprite3D).visible = false
	var at_ := tw.plot_pos("tower") - TurtleWorld.BACK + Vector3(1.5, 0, -0.9); var d := at_ - n.position; d.y = 0.0
	if d.length() > 0.15:
		n.position += d.normalized() * minf(d.length(), 3.4 * dt); n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), 0.25)
		if ap.current_animation != "run": ap.play("run", 0.2)
		return true
	var f := tw.player.global_position - n.global_position; n.rotation.y = lerp_angle(n.rotation.y, atan2(f.x, f.z), 0.12)
	var k := fmod(_t, 2.2); n.get_child(0).position.y = absf(sin(k * 7.0)) * 0.45 if k < 0.9 else 0.0
	var act := "attack" if k < 0.9 else "idle"
	if ap.current_animation != act: ap.play(act, 0.15)
	return true

func _on_tower(dt: float, q: Dictionary) -> bool:  # chòi dựng rồi: người được cứu leo lên đứng gác, đêm chỉ tay về phía quái, vung tay theo mỗi phát
	if tw.tower == null or not is_instance_valid(tw.tower) or Tribe.lv("tower") == 0 or Tribe.worker("tower") != "": _climb = -1.0; return false
	var n: Node3D = q.n; var ap: AnimationPlayer = q.ap; var s: Sprite3D = q.icon
	var deck := float(Tribe.bld("tower").deck[Tribe.lv("tower") - 1]) * 0.8 * TurtleZones.grow(Tribe.lv("tower")) + 0.05
	var base := tw.tower.position; var foot := base + Vector3(0.95, 0, 0.35); var top := base + Vector3(0, deck, 0)
	n.get_child(0).position = Vector3.ZERO; (n.get_child(0) as Node3D).rotation.x = 0.0; s.visible = false
	var flat := Vector3(foot.x - n.position.x, 0, foot.z - n.position.z)
	if _climb < 0.0:
		if flat.length() > 0.15:  # đi tới chân chòi
			n.position += flat.normalized() * minf(flat.length(), 3.4 * dt); n.rotation.y = lerp_angle(n.rotation.y, atan2(flat.x, flat.z), 0.25)
			if ap.current_animation != "run": ap.play("run", 0.2)
			return true
		_climb = 0.0; Audio.sfx("nem_vut", 0.5)
	if _climb < 0.7:  # leo: nhảy cung lên sàn
		_climb += dt; var k := clampf(_climb / 0.7, 0.0, 1.0); n.position = foot.lerp(top, k) + Vector3.UP * sin(k * PI) * 0.9
		if k >= 1.0: _climb = 1.0; tw.vfx.ring(TurtleWorld.BACK + top, 1.4, Color("#ffd35a")); Audio.sfx("jingle_mo_khoa", 0.6)
		return true
	n.position = top
	var face := Vector3(0, 0, 1); var act := "idle"
	if tw.night_warn > 0.0: face = Vector3(-1, 0, 0.15); act = "idle"
	if night():
		face = Vector3(-1, 0, 0.15)  # phía tây
		var e: Enemy = tw._tower_last
		for q2: Enemy in tw.enemies:  # có con mò vào lối chòi không với tới: ngoái về phía nó mà gọi
			if is_instance_valid(q2) and q2.has_meta("blind") and not q2.health.dead and not q2.hidden_now: e = q2; break
		if is_instance_valid(e) and not e.health.dead: face = e.global_position - (TurtleWorld.BACK + top); face.y = 0.0
		if tw.shots != _shots: _shots = tw.shots; ap.stop(); ap.play("attack", 0.05, 1.6)
		act = "attack" if ap.current_animation == "attack" and ap.is_playing() else ("attack" if fmod(_t, 2.6) < 0.5 else "idle")
	elif cheer_t > 0.0: n.position.y += absf(sin(_t * 9.0)) * 0.3; act = "attack"
	n.rotation.y = lerp_angle(n.rotation.y, atan2(face.x, face.z), 1.0 - exp(-8.0 * dt))
	if ap.current_animation != act or not ap.is_playing(): ap.play(act, 0.15)
	return true

func tick(dt: float, cold: float) -> void:
	visible = true; _t += dt; cheer_t = maxf(0.0, cheer_t - dt)
	if not saved_here() and Story.flag("cuu_dan") and tw.at == "back": _add("npc_villager_a", SAVED, true); cheer()  # vừa đưa người được cứu về tới làng
	_extras(dt, cold)
	if chief:
		var ap := Toon.anim(chief); var a := "talk" if cheer_t > 0.0 else "idle"
		if ap.current_animation != a: ap.play(a, 0.2)
	for i in folk.size():
		var q := folk[i]; var n: Node3D = q.n; var ap: AnimationPlayer = q.ap; var s: Sprite3D = q.icon
		if q.saved and (_on_tower(dt, q) or _at_plot(dt, q)): continue
		var goal: Vector3 = HIDE[i % 2] if night() else q.post
		var d := goal - Vector3(n.position.x, 0.0, n.position.z); var walking := d.length() > 0.12
		if walking:
			n.position += d.normalized() * minf(d.length(), 2.6 * dt); n.rotation.y = lerp_angle(n.rotation.y, atan2(d.x, d.z), 1.0 - exp(-12.0 * dt))
		else:
			var f := (Vector3(0, 0, 1) if night() or cheer_t > 0.0 else FIRE - n.position)
			n.rotation.y = lerp_angle(n.rotation.y, atan2(f.x, f.z), 1.0 - exp(-6.0 * dt))
		var want := "walk" if walking else "idle"
		if ap.current_animation != want: ap.play(want, 0.2)
		var shake_ := clampf((cold - 0.3) * 1.6, 0.0, 1.0) * (1.0 if fmod(_t + i * 1.3, 3.0) < 1.6 else 0.25)  # run từng cơn
		var hop := absf(sin(_t * 9.0 + i * 1.7)) * 0.42 if cheer_t > 0.0 and not night() else 0.0
		n.get_child(0).position = Vector3(sin(_t * 41.0 + i) * 0.035 * shake_, hop, 0.0)
		(n.get_child(0) as Node3D).rotation.x = 0.16 * shake_ if not walking and cheer_t <= 0.0 else 0.0  # co ro
		var icon := "heart" if cheer_t > 0.0 else ("ice" if cold > 0.55 and not walking and fmod(_t + i * 3.5, 7.0) < 1.8 else "")
		s.visible = icon != "" and not night()
		if s.visible: s.texture = Data.icon(icon); s.position = n.position + Vector3(0, 1.9 + hop, 0)
