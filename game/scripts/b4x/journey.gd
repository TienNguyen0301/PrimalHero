class_name Journey
extends RefCounted
## Hành trình: đang ở đâu, đã qua đâu, sắp tới đâu. Chỉ đọc data/journey.json và tiến độ trong Tribe, không giữ số ngày cứng nào trong mã.
static func now() -> Dictionary:  # hành trình đang đi; bản lưu ghi rua.journey, trống là hành trình đầu
	var id := String(Tribe.d().get("journey", "")); var l: Array = Data.journey.get("journeys", [])
	for j: Dictionary in l:
		if j.id == id: return j
	return l[0] if not l.is_empty() else {}
static func lens() -> Array: return (now().get("chapters", []) as Array).map(func(c: Dictionary) -> int: return int(c.days))
static func chapter(n: int = 0) -> Dictionary:  # n đếm từ 1; bỏ trống = chương đang ở
	var l: Array = now().get("chapters", []); return l[clampi(n if n > 0 else Tribe.here(), 1, l.size()) - 1]
static func next_chapter() -> Dictionary:
	var l: Array = now().get("chapters", []); return l[Tribe.here()] if Tribe.here() < l.size() else {}
static func at() -> int: return clampi(Tribe.c(), 1, int(chapter().days))  # ngày thứ mấy của chương
static func stops() -> Array: return chapter().get("stops", [])
static func stop(d: int = 0) -> Dictionary:  # nơi dừng của ngày d trong chương; bỏ trống = hôm nay. {} khi chương chưa khai nơi dừng
	var k := d if d > 0 else at()
	for s: Dictionary in stops():
		if int(s.day) == k: return s
	return {}
static func next() -> Dictionary: return stop(at() + 1) if at() < int(chapter().days) else {}
static func state(s: Dictionary) -> String: return "past" if int(s.day) < at() else ("here" if int(s.day) == at() else "ahead")
