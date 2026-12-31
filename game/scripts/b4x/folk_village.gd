class_name FolkVillage
extends Node3D
## Dân làng trên lưng Cụ Rùa trong ngày có chuyện (chủ: Journey): sưởi quanh lửa và run khi lạnh, người được cứu (cờ cuu_dan) có mặt từ đó,
## reo khi hero mang đồ về, đêm nép sau lều. Không có khối chặn nên không cản hero.
const FIRE := Vector3(0.0, 0.0, -1.3)
const CHIEF := Vector3(-2.9, 0.0, -4.7)     # cạnh lều, phía đầu Cụ: ném sỏi ra đường được, ở trong khung
const SIT := Vector3(1.15, 0.0, -0.75)      # người vẫn sưởi bên lửa
const SAVED := Vector3(-1.2, 0.0, -0.55)    # người được cứu
const HIDE := [Vector3(2.0, 0.0, -6.7), Vector3(-2.0, 0.0, -6.7)]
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

func saved_here() -> bool: return folk.any(func(q: Dictionary) -> bool: return q.saved)
func cheer() -> void: cheer_t = 2.4
func night() -> bool: return tw.cyc.phase == DayCycle.P.NIGHT

func tick(dt: float, cold: float) -> void:
	visible = true; _t += dt; cheer_t = maxf(0.0, cheer_t - dt)
	if not saved_here() and Story.flag("cuu_dan") and tw.at == "back": _add("npc_villager_a", SAVED, true); cheer()  # vừa đưa người được cứu về tới làng
	if chief:
		var ap := Toon.anim(chief); var a := "talk" if cheer_t > 0.0 else "idle"
		if ap.current_animation != a: ap.play(a, 0.2)
	for i in folk.size():
		var q := folk[i]; var n: Node3D = q.n; var ap: AnimationPlayer = q.ap; var s: Sprite3D = q.icon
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
