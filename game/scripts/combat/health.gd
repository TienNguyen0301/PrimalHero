class_name Health
extends Node
## Máu + giáp + trạng thái. Chết chỉ phát tín hiệu một lần.
signal damaged(amount: int, crit: bool, kind: String)
signal died
signal changed
signal reacted(info: Dictionary)
signal warded
signal chipped  # đòn thường bị giáp đá cản

var max_hp: int = 1
var hp: int = 1
var armor: float = 0.0
var dead: bool = false
var immune: bool = false
var status: StatusSet
var tough: bool = false   # trùm: không bị đóng băng, chỉ chậm lại
var venom: bool = false   # lúc chết đang dính độc
var ward: bool = false   # được đỡ hộ đúng một đòn kế tiếp
var guard: float = 1.0    # khiên đá: nhân sát thương nhận vào
var plate: float = 1.0   # giáp đá của quái: đòn thường (không phải kỹ năng) chỉ còn chừng này
var hold: bool = false   # quái giáp đá chưa kịp húc lần nào: đòn thường không hạ được
var spare: int = 0       # không tụt dưới mức này (chuyến săn: con thú không chết, phần cuối do chuyến diễn)
var stun_k: float = 1.0  # đang choáng thì ăn đòn đau hơn

func setup(m: int, a: float) -> void:
	max_hp = m; hp = m; armor = a; dead = false
	status = StatusSet.new(Data.statuses)

func hit(base: float, upg: float, skill: float, crit: bool, element: String = "", kind: String = "hit", ngam: float = 1.0) -> void:  # ngam: lực cháy, độc của nguồn gây ra
	if dead or immune:
		return
	if ward: ward = false; warded.emit(); return
	var n := CombatMath.final_damage(base, upg * (float(Data.weapons.crit_mult) if crit else 1.0), skill, armor)
	if status.has("freeze"): n = roundi(n * 1.35)  # đang đóng băng thì giòn
	if guard < 1.0: n = maxi(1, roundi(n * guard))
	_lose(n, crit, kind)
	if dead:
		return
	var r := status.apply("ice" if tough and element == "freeze" else element, ngam)
	if not r.is_empty():
		reacted.emit(r)

func reaction_hit(dmg: int) -> void:  # sát thương phản ứng: không chí mạng, không kích hoạt dây chuyền
	if not dead and not immune:
		_lose(CombatMath.final_damage(dmg, 1.0, 1.0, armor), false, "react")

func heal(n: int) -> void:
	if not dead:
		hp = mini(max_hp, hp + n); changed.emit()

func _lose(n: int, crit: bool, kind: String) -> void:
	if stun_k != 1.0 and kind != "burn": n = roundi(n * stun_k)
	if plate != 1.0 and kind != "skill":
		n = maxi(1, roundi(n * plate))
		if hold: n = mini(n, hp - 1)
		chipped.emit()
		if n <= 0: return
	if spare > 0:
		n = mini(n, hp - spare)
		if n <= 0: return
	hp = maxi(0, hp - n)
	damaged.emit(n, crit, kind); changed.emit()
	if hp == 0 and not dead:
		dead = true; venom = status.has("poison"); status.clear(); died.emit()

func _physics_process(dt: float) -> void:
	if dead or status == null:
		return
	var t := status.step(dt)
	if t > 0:
		_lose(t, false, "burn")
