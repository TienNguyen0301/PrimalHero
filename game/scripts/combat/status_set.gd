class_name StatusSet
extends RefCounted
## Trạng thái nguyên tố trên một mục tiêu. Thứ tự: hit → kiểm tra trạng thái cũ → phản ứng → áp trạng thái mới.
var defs: Dictionary
var left: Dictionary = {}
var _tick: Dictionary = {}
var _lock: float = 0.0
var power: float = 1.0  # cháy, độc của vũ khí cấp cao ngấm mạnh hơn

func _init(d: Dictionary) -> void:
	defs = d

func has(id: String) -> bool: return left.has(id)

## Trả về phản ứng {id, damage, radius} hoặc {} nếu không có.
func apply(element: String) -> Dictionary:
	var out: Dictionary = {}
	if element == "":
		return out
	for k: String in defs.reactions:
		var pair := k.split("+")
		if element == pair[1] and left.has(pair[0]) and _lock <= 0.0:
			var r: Dictionary = defs.reactions[k]
			left.erase(r.consume)
			_lock = defs.reaction_lock
			out = {"id": k, "damage": int(r.damage), "radius": float(r.radius)}
	var st := "burn" if element == "fire" else element
	if defs.items.has(st):
		if not left.has(st):
			_tick[st] = 0.0
		left[st] = float(defs.items[st].duration)  # áp lại chỉ làm mới, không cộng dồn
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
			dmg += roundi(float(b.tick_damage) * power)
	for k: String in left.keys():
		left[k] -= dt
		if left[k] <= 0.0001:
			left.erase(k)
	return dmg

func slow() -> float:
	var s := 0.0
	for k: String in left:
		s = maxf(s, float(defs.items[k].slow_pct))
	return 1.0 - s

func clear() -> void:
	left.clear(); _tick.clear(); power = 1.0
