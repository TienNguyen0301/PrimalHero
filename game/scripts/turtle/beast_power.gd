class_name BeastPower
extends Node
## Mỗi cự thú giữ làng một kiểu, tự động suốt đêm: Ma Mút rùng mình, Tê Tê dựng tường băng, Ba Sừng sườn nóng, Rồng gai hút sét, Hươu rễ vá rào. Cụ Rùa dùng trang bị (TurtleArms).
var tw: TurtleWorld
var t: float = 6.0
var used: bool = false  # Hươu đã dựng lại rào đêm nay
var n: int = 0          # số lần đã ra tay, để test đếm

const PCT_CAP := 0.35  # mọi nguồn "mất % máu tối đa" (nét riêng cự thú, vòng chân gai) cộng lại không quá mức này
const PCT_WIN := 10.0  # trong một khung 10 giây, tính từ lần đầu con quái bị trúng nguồn %
static func pct_room(e: Enemy, now: float) -> int:  # con này còn được mất bao nhiêu máu vì nguồn %
	if not e.has_meta("pct") or now - float(e.get_meta("pct")[0]) >= PCT_WIN: e.set_meta("pct", [now, 0])
	return maxi(0, int(e.health.max_hp * PCT_CAP) - int(e.get_meta("pct")[1]))
static func pct_took(e: Enemy, n: int) -> void:  # ghi lại máu đã mất thật, sau pct_room
	var q: Array = e.get_meta("pct"); q[1] = int(q[1]) + maxi(0, n)

func ready_night() -> void: t = 5.0; used = false; n = 0
func _climbers() -> Array: return tw.enemies.filter(func(e: Enemy) -> bool: return e is NightEnemy and not e.health.dead and e.climbing())
func _live() -> Array: return tw.enemies.filter(func(e: Enemy) -> bool: return is_instance_valid(e) and not e.health.dead and not e.hidden_now)
func _part(e: Enemy, k: float, el: String = "") -> void:  # mất một phần máu tối đa, không tính giáp
	var want := minf(e.health.max_hp * k, pct_room(e, tw.night_t)); var before := e.health.hp
	if want >= 1.0: e.health.reaction_hit(roundi(want * (1.0 + e.health.armor / 100.0))); pct_took(e, before - e.health.hp)
	if el != "" and not e.health.dead: e.health.status.apply(el)

func tick(dt: float) -> void:
	if tw._bd.is_empty(): return
	t -= dt
	if t > 0.0: return
	match tw._bid:
		"mammoth": t = 11.0 if _shake() else 0.4
		"pangolin": t = 9.0 if _wall() else 0.5
		"triceratops": t = 0.5; _heat()
		"dragon": t = 4.0 if _thunder() else 0.4
		"deer": t = 2.0; _roots()

func _shake() -> bool:  # hai con trở lên đang leo thì rùng mình cho rơi
	var l := _climbers()
	if l.size() < 2: return false
	n += 1; tw.ride.act("call"); tw.shake(0.4); Audio.sfx("rua_buoc", 1.0); Audio.buzz(35); tw.vfx.ring(TurtleWorld.BACK, 9.0, Color("#d8c8a0"))
	for e: NightEnemy in l: e.slip(); _part(e, 0.22)
	return true

func _wall() -> bool:  # cổng đông nhất: vảy pha lê mọc lên, quái đứng đó đóng băng
	var l := _live(); var best := ""; var bn := 1
	for g: String in tw.gates():
		var c := l.filter(func(e: Enemy) -> bool: return e is NightEnemy and e.gate == g and e.flat_dist(TurtleWorld.BACK + e.top) < 5.0).size()
		if c > bn: bn = c; best = g
	if best == "": return false
	n += 1; tw.ride.act("call"); var o := TurtleWorld.BACK + ZoneBuilder.v3(tw.gates()[best].p) * Vector3(0.8, 0, 1); tw.vfx.frost(o, 2.6); tw.vfx.ring(o, 5.0, Color("#9fe8ff")); tw.shake(0.15); Audio.sfx("bom_no", 0.6)
	for e: Enemy in l:
		if e is NightEnemy and e.gate == best and e.flat_dist(TurtleWorld.BACK + e.top) < 5.0: _part(e, 0.10, "freeze"); tw.vfx.burst(e.global_position + Vector3.UP * e.mid, Color("#c8f4ff"), 8, 4.0)
	return true

func _heat() -> void:  # sườn nóng: đang leo thì bỏng liên tục
	for e: NightEnemy in _climbers():
		n += 1; _part(e, 0.09); tw.vfx.ember(e.global_position + Vector3.UP * 0.8)
		if not e.health.dead: e.health.status.apply("burn")

func _thunder() -> bool:  # gai lưng hút sét rồi giật ba con đang leo
	var l := _climbers()
	if l.is_empty(): return false
	n += 1; Audio.sfx("set_danh", 0.7); tw.shake(0.12); l.shuffle()
	for e: NightEnemy in l.slice(0, 3):
		var p := e.global_position + Vector3.UP * 0.7; tw.vfx.lightning(Vector3(p.x * 0.7, 6.5, p.z), p, Color("#8fd8ff")); _part(e, 0.45)
	return true

func _roots() -> void:  # rễ vá rào và lều; rào vỡ thì dựng lại nửa máu, mỗi đêm một lần
	var hp: Array = [tw.tent.health]
	if not tw.fences.is_empty(): hp.append(tw.fences[0].health)
	elif not used and Tribe.works("fence") > 0 and t < 99.0:
		used = true; n += 1; tw._built.fence.key = "x"; tw._show_built(); tw.fences[0].health.hp = tw.fences[0].health.max_hp / 2; tw.vfx.ring(TurtleWorld.BACK, 9.0, Color("#7ff0a0")); tw.hint.emit("Rễ cây dựng lại rào!"); Audio.sfx("xay_xong", 0.7); return
	for h: Health in hp:
		if h.hp < h.max_hp: n += 1; h.heal(maxi(1, roundi(h.max_hp * 0.018)))
	if tw.tent.health.hp < tw.tent.health.max_hp: tw.vfx.burst(tw.tent.global_position + Vector3.UP * 0.4, Color("#7ff0a0"), 6, 2.5)
