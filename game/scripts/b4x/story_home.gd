class_name StoryHome
extends Node3D
## Việc của ngày 5 tới 7 trên lưng Cụ (chủ: Level). Con của mặt lưng, dựng lại cùng _story_back().
##   Máy bắn đá (ngày 5): nằm cạnh lều từ sáng, mang đá tảng về đứng cạnh thì lắp; không có đá thì vẫn lắp, đêm ấy im.
##   Cọc đá (từ ngày 6): con húc đâm trúng thì choáng. Lợn không làm mòn, trùm đâm POST_HP lần thì cọc đổ.
##   Con non (chọn ở ngày 6): đứng cạnh một nhịp thì nó gọi, trùm khựng lại nhìn. Mỗi đêm CALLS lần.
## Hai nhánh ngang nhau: cọc thứ hai cho đúng POST_HP lần khựng, con non cho đúng CALLS lần.
const POST_HP := 2
const CALLS := 2
const CALL_CD := 12.0
const STUN := 3.0
const POSTS := [Vector3(-2.2, 0, 5.3), Vector3(2.1, 0, 5.0)]
const CUB := Vector3(1.75, 0, 0.5)
const RIG := Vector3(3.5, 0, -1.6)     # ô Kho: chương 1 chưa bày nên còn trống
var tw: TurtleWorld
var posts: Array = []      # [{p, n, body, hp}]
var cub: Node3D
var _cub_ap: AnimationPlayer
var _ic: Sprite3D
var calls: int = 0
var _cd: float = 0.0
var _t: float = 0.0        # đã đứng cạnh bao lâu
var rig: Node3D
var ring: StoryActs.HoldRing
var _busy: bool = false

static func two() -> bool: return Tribe.day() >= 6 and Story.flag("tru_da")
static func has_cub() -> bool: return Tribe.day() >= 6 and Story.flag("con_non")
static func want_rig() -> bool: return Tribe.day() == 5 and Story.flag("thoat_hem") and String(Progress.s.tworn.back) == ""
static func rig_seen() -> bool: return Tribe.day() == 5 and String(Progress.s.tworn.back) == ""
static func silent() -> bool: return Tribe.day() == 5 and not Story.flag("da_tang")  # chưa có đá thì máy đứng im đêm nay

func setup(t: TurtleWorld) -> void:
	tw = t; name = "story_home"; ring = StoryActs.HoldRing.new(); add_child(ring)
	if rig_seen(): _make_rig()
	if Tribe.day() >= 6 and Tribe.day() <= Tribe.last():
		_make_post(0)
		if two(): _make_post(1)
	if has_cub(): _make_cub()

# ---------------- cọc ----------------
func _make_post(i: int) -> void:
	var p: Vector3 = POSTS[i] * tw._w; var n := Node3D.new(); add_child(n); n.position = p
	if i == 0:  # Bụp xếp từ đá mang ở hẻm về: ba khối chồng, buộc dây, chân cọc gỗ
		for k in 3: Terrain._box(n, Terrain._mat("wall" if k % 2 else "wall2"), Vector3(1.05 - k * 0.14, 0.72, 1.0 - k * 0.14), Vector3(0, 0.36 + k * 0.7, 0), 0.35 * k, 0.04 * (1 - k), true)
		for k in 2: Terrain._box(n, Terrain._mat("wood"), Vector3(1.10 - k * 0.12, 0.12, 1.06 - k * 0.12), Vector3(0, 0.70 + k * 0.7, 0), 0.35 * k + 0.17)
		for a in 4: Terrain._box(n, Terrain._mat("wood"), Vector3(0.16, 1.0, 0.16), Vector3(cos(a * PI * 0.5 + 0.8) * 0.72, 0.40, sin(a * PI * 0.5 + 0.8) * 0.72), a * 0.8, 0.3 if a % 2 else -0.3)
	else:
		var m: Node3D = Data.model("env", "env_ley_pillar").instantiate(); n.add_child(m); m.scale = Vector3.ONE * 0.86; Toon.apply(m, false, 1.0)
	posts.append({"p": TurtleWorld.BACK + p, "n": n, "body": _body(p), "hp": POST_HP, "i": i})
func _body(p: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new(); b.collision_layer = 1; b.collision_mask = 0; var c := CollisionShape3D.new(); var s := CylinderShape3D.new(); s.radius = 0.62; s.height = 2.5; c.shape = s; c.position.y = 1.25; b.add_child(c); add_child(b); b.position = p; return b
func solids() -> Array: return posts.map(func(q: Dictionary) -> Array: return [q.p, Vector3(1.3, 2.5, 0), 0.0])
func post_on(from: Vector3, d: Vector3, l: float, w: float) -> Dictionary:  # cọc đầu tiên nằm trên đường lao; {} là không có
	var best := {}; var bd := l
	for q: Dictionary in posts:
		var o: Vector3 = q.p - from; o.y = 0.0; var along := o.dot(d)
		if along > 0.5 and along < bd and (o - d * along).length() < w: bd = along; best = q
	return best
func hit_post(q: Dictionary, big: bool) -> void:  # big: trùm đâm, cọc mòn một nấc
	var n: Node3D = q.n; var at: Vector3 = q.p
	var t := n.create_tween()
	for a: float in [0.14, -0.10, 0.06, 0.0]: t.tween_property(n, "rotation:x", a, 0.06)
	FxImpact.of(tw).debris("tang", at + Vector3.UP * 1.1, Vector3.ZERO, 12 if big else 6, 5.0, 0.42, 1.0, 1.0, 0.8, true); FxFine.of(tw).dust(at, 0.9, 10 if big else 5, 2.4, 1.3, 0.7, 0.42)
	if not big: return
	q.hp = int(q.hp) - 1
	if int(q.hp) > 0: n.scale = Vector3(1.0, 0.84, 1.0); return
	posts.erase(q); q.body.queue_free(); FxHit.big_fall(tw, at, 1.2); n.queue_free(); tw._resolid()

# ---------------- con non ----------------
func _make_cub() -> void:
	cub = Node3D.new(); add_child(cub); cub.position = CUB * tw._w; var m: Node3D = Data.model("creatures", "con_non").instantiate(); cub.add_child(m); m.scale = Vector3.ONE * 0.95; Toon.apply(m, false, 0.9); cub.rotation.y = 0.3; _cub_ap = StoryActs._play(m, "idle", 1.0)
	_ic = Sprite3D.new(); _ic.texture = Data.icon("heart"); _ic.billboard = BaseMaterial3D.BILLBOARD_ENABLED; _ic.no_depth_test = true; _ic.render_priority = 6; _ic.pixel_size = 1.1 / maxf(1.0, _ic.texture.get_width()); cub.add_child(_ic); _ic.position.y = 2.1; _ic.visible = false
func cub_ready() -> bool: return is_instance_valid(cub) and calls < CALLS and _cd <= 0.0 and _live_boss() != null and not _live_boss().staggered()
func _live_boss() -> NightBoss:
	var b: Variant = tw.boss
	return b if b is NightBoss and is_instance_valid(b) and not (b as NightBoss).health.dead and not (b as NightBoss).hidden_now else null
func _call() -> void:
	calls += 1; _cd = CALL_CD; var b := _live_boss(); var at := cub.global_position
	Audio.sfx("pet_khi_keu", 1.0, 0.4); FxFine.of(tw).flare(at + Vector3.UP * 1.3, 1.5, 0.3, 0.9, Color(1.0, 0.74, 0.42)); FxFine.of(tw).motes(at + Vector3.UP, 0.8, 8, 0.8)
	var t := cub.create_tween(); t.tween_property(cub, "position:y", 0.55, 0.14).set_ease(Tween.EASE_OUT); t.tween_property(cub, "position:y", 0.0, 0.16).set_ease(Tween.EASE_IN)
	b.hush(at, STUN)

# ---------------- máy bắn đá ----------------
func _make_rig() -> void:
	rig = Node3D.new(); add_child(rig); rig.position = RIG * tw._w; var m: Node3D = Data.model("env", "tg_catapult").instantiate(); rig.add_child(m); m.scale = Vector3.ONE * 0.62; m.rotation.y = PI * 0.85; Toon.apply(m, false, 0.9, true, Color(0.82, 0.80, 0.84))
	var q := Sprite3D.new(); q.name = "can"; q.texture = Data.icon("stone"); q.billboard = BaseMaterial3D.BILLBOARD_ENABLED; q.no_depth_test = true; q.render_priority = 6; q.pixel_size = 1.2 / maxf(1.0, q.texture.get_width()); q.modulate = Color(0.35, 0.37, 0.42, 0.9); rig.add_child(q); q.position.y = 3.1  # còn thiếu đá: hình tối, có đá thì sáng lên
func _install() -> void:
	_busy = true; ring.off(); var has_rock := Story.flag("da_tang"); var at := rig.global_position; Story.mark("may_ban"); Audio.sfx("chat_go", 1.0); (rig.get_node("can") as Sprite3D).visible = false
	if has_rock:  # đá tảng bay từ lưng hero vào gàu
		var r: Node3D = Data.model("weapons", "wp_stone_boulder").instantiate(); tw.add_child(r); Toon.apply(r); var from := tw.player.global_position + Vector3.UP * 2.0; r.scale = Vector3.ONE * 1.3
		var t := r.create_tween(); t.tween_method(func(k: float) -> void: r.global_position = from.lerp(at + Vector3.UP * 1.6, k) + Vector3.UP * sin(k * PI) * 1.5, 0.0, 1.0, 0.45); t.tween_callback(r.queue_free)
	var w := create_tween(); w.tween_interval(0.45)
	w.tween_callback(func() -> void: tw.shake(0.25); Audio.sfx("vo_da", 0.9); Audio.buzz(40); FxFine.of(tw).dust(at, 1.0, 10, 2.0, 1.2, 0.7, 0.4); FxFine.of(tw).flare(at + Vector3.UP * 1.2, 1.6, 0.2, 0.9))
	var to := Vector3(0, 0.5, -10.0 * tw._w); var b := rig.position  # rồi cả máy nhảy về chỗ sau lều
	w.tween_method(func(k: float) -> void: rig.position = b.lerp(to, k) + Vector3.UP * sin(k * PI) * 3.0; rig.scale = Vector3.ONE * lerpf(1.0, 2.0, k), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE)
	w.tween_callback(func() -> void:
		Progress.s.tgear["back_catapult"] = maxi(1, int(Progress.s.tgear.get("back_catapult", 0))); Progress.s.tworn["back"] = "back_catapult"; rig.queue_free(); rig = null; tw.dress_turtle(); tw.shake(0.35); Audio.sfx("rua_buoc", 0.8); Audio.sfx("jingle_mo_khoa", 0.9); FxFine.of(tw).dust(TurtleWorld.BACK + to, 1.8, 14, 2.6, 1.5, 0.9, 0.42); tw.ride.gaze(tw.player.global_position, 2.0); _busy = false
		if has_rock: _demo_shot())
func _demo_shot() -> void:  # bắn thử một viên ra xa: thấy ngay máy làm gì
	var p := tw._free_proj()
	if p == null or tw.arms.weapon == null: return
	var from := tw.arms._shoot_from(); var to := TurtleWorld.BACK + Vector3(-9.0, -5.0, 3.0); tw.arms._aim = atan2(to.x - from.x, to.z - from.z); tw.arms.weapon.rotation.y = tw.arms._aim; tw.arms._punch()
	p.from_enemy = false; p.ally = true; p.hot = true; p.power = 0.0; p.fire("", "wp_stone_boulder", from, to, 12.0, 2.6, null); Audio.sfx("nem_vut", 1.0)

# ---------------- mỗi nhịp ----------------
func _physics_process(dt: float) -> void:
	if tw == null or tw.at != "back" or tw.player == null: return
	var p := tw.player.global_position; _cd = maxf(0.0, _cd - dt)
	if rig and want_rig() and not _busy and tw.cyc.phase == DayCycle.P.DAY:
		var can: Sprite3D = rig.get_node("can"); can.modulate = Color.WHITE if Story.flag("da_tang") else can.modulate; can.scale = Vector3.ONE * (1.0 + 0.1 * sin(Time.get_ticks_msec() * 0.006))
		if _stand(rig.global_position, 2.5, 0.7, p, dt, 1.7): _install()
	elif is_instance_valid(cub):
		var go := cub_ready(); _ic.visible = go; _ic.position.y = 2.1 + 0.12 * sin(Time.get_ticks_msec() * 0.006)
		var d := (_live_boss().global_position if _live_boss() else p) - cub.global_position; cub.rotation.y = lerp_angle(cub.rotation.y, atan2(d.x, d.z), 1.0 - exp(-4.0 * dt))
		if not go: _t = 0.0; ring.off()
		elif _stand(cub.global_position, 1.9, 0.7, p, dt, 1.4): _call()
func _stand(at: Vector3, r: float, sec: float, p: Vector3, dt: float, size: float) -> bool:
	if StoryActs._flat(p, at) > r: _t = 0.0; ring.off(); return false
	_t += dt; ring.put(at, size, clampf(_t / sec, 0.0, 1.0))
	if _t < sec: return false
	_t = 0.0; ring.off(); return true

func refill() -> void:  # vào đêm: cọc và con non trở lại đủ
	calls = 0; _cd = 0.0
	for q: Dictionary in posts.duplicate(): q.body.queue_free(); q.n.queue_free()
	posts.clear()
	if Tribe.day() >= 6:
		_make_post(0)
		if two(): _make_post(1)
	tw._resolid()

## Việc trên lưng lúc này: {} thì để luật chung lo.
func goal() -> Dictionary:
	if ring.visible: return {"word": "Lắp máy" if tw.cyc.phase == DayCycle.P.DAY else "Tới con non", "pic": ["tg_catapult" if tw.cyc.phase == DayCycle.P.DAY else "heart"]}  # đang giữ chân: ô việc còn, mũi tên cất
	if tw.cyc.phase == DayCycle.P.DAY: return {"p": rig.global_position + Vector3(-1.5, 0, 0.8), "word": "Lắp máy", "pic": ["tg_catapult"]} if rig and want_rig() else {}
	if tw.cyc.phase != DayCycle.P.NIGHT: return {}
	var e: Enemy = _live_boss()
	if e == null:
		for q: Variant in tw.enemies:
			if is_instance_valid(q) and not q.health.dead and not q.hidden_now and q.def.ai == "charge" and (e == null or q.flat_dist(tw.player.global_position) < e.flat_dist(tw.player.global_position)): e = q
	if e == null: return {}
	if e.staggered(): return {"p": e.global_position, "word": "Đánh!", "pic": ["hit"]}
	if e is NightBoss and cub_ready() and (posts.is_empty() or calls * 2 < (POST_HP - int(posts[0].hp)) + 1 and e.health.hp < e.health.max_hp * 0.8): return {"p": cub.global_position + Vector3(0, 0, 1.0), "word": "Tới con non", "pic": ["heart"]}
	if posts.is_empty(): return {"p": e.global_position, "word": "Đánh!", "pic": ["hit"]}
	var best: Dictionary = posts[0]
	for q: Dictionary in posts:
		if StoryActs._flat(q.p, e.global_position) < StoryActs._flat(best.p, e.global_position): best = q
	var d: Vector3 = best.p - e.global_position; d.y = 0.0
	return {"p": tw.inside(best.p + d.normalized() * 1.9), "word": "Nhử vào cọc", "pic": ["mt_boar" if not e is NightBoss else "boss"]}
