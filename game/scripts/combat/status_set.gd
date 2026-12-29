class_name StatusSet
extends RefCounted
## Trạng thái nguyên tố trên một mục tiêu. Thứ tự: hit → kiểm tra trạng thái cũ → phản ứng → áp trạng thái mới.
var defs: Dictionary
var left: Dictionary = {}
var _tick: Dictionary = {}
var _lock: float = 0.0
var _luc: Dictionary = {}  # trạng thái -> {lực ngấm: còn mấy giây}. Mỗi nguồn giữ lực và thời gian của riêng mình, không cộng dồn
var power: float:  # lực mạnh nhất đang ngấm, chỉ để đọc
	get: return left.keys().reduce(func(o: float, st: String) -> float: return maxf(o, strength(st)), 1.0)

func _init(d: Dictionary) -> void:
	defs = d

func has(id: String) -> bool: return left.has(id)
func strength(id: String) -> float: return float(_luc[id].keys().max()) if _luc.has(id) and not _luc[id].is_empty() else 1.0  # nguồn mạnh nhất còn hiệu lực của trạng thái này

## k: lực ngấm của nguồn gây ra (vũ khí của hero truyền hệ số sát thương của nó; chòi, bẫy, cự thú để 1).
## Trả về phản ứng {id, damage, radius} hoặc {} nếu không có.
func apply(element: String, k: float = 1.0) -> Dictionary:
	var out: Dictionary = {}
	if element == "":
		return out
	for q: String in defs.reactions:
		var pair := q.split("+")
		if element == pair[1] and left.has(pair[0]) and _lock <= 0.0:
			var r: Dictionary = defs.reactions[q]
			left.erase(r.consume); _luc.erase(r.consume)
			_lock = defs.reaction_lock
			out = {"id": q, "damage": int(r.damage), "radius": float(r.radius)}
	var st := "burn" if element == "fire" else element
	if defs.items.has(st):
		if not left.has(st):
			_tick[st] = 0.0
		left[st] = float(defs.items[st].duration)  # áp lại chỉ làm mới, không cộng dồn
		if not _luc.has(st): _luc[st] = {}
		_luc[st][k] = left[st]
	return out

## Trả về tổng sát thương tick trong dt.
func step(dt: float) -> int:
	var dmg := 0
	_lock = maxf(0.0, _lock - dt)
	for k: String in left:  # cháy, độc
		var b: Dictionary = defs.items[k]
		if float(b.tick_interval) <= 0.0:
			continue
		_tick[k] = float(_tick.get(k, 0.0)) + minf(dt, float(left[k]))
		while _tick[k] >= float(b.tick_interval) - 0.0001:
			_tick[k] -= float(b.tick_interval)
			dmg += roundi(float(b.tick_damage) * strength(k))
	for k: String in left.keys():
		left[k] -= dt
		for q: float in _luc.get(k, {}).keys():
			_luc[k][q] -= dt
			if _luc[k][q] <= 0.0001: _luc[k].erase(q)
		if left[k] <= 0.0001:
			left.erase(k); _luc.erase(k)
	return dmg

func slow() -> float:
	var s := 0.0
	for k: String in left:
		s = maxf(s, float(defs.items[k].slow_pct))
	return 1.0 - s

func clear() -> void:
	left.clear(); _tick.clear(); _luc.clear()
