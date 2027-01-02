class_name RouteMap
extends RefCounted
## Hình học của bản đồ 45 ngày: mỗi chặng một khung cảnh, đường đi và chỗ đứng từng ngày. Màn Bản đồ và công cụ vẽ cảnh (tests/ve_ban_do.gd) dùng chung nên nút luôn nằm đúng trên đường.
static func data() -> Dictionary: return Data.map
static func seg(k: int) -> Dictionary:  # ngày đầu, ngày trùm, ngày cứu người của chặng; lịch mới dời ngày trùm nên phải tính theo Tribe.lens
	var s: Dictionary = Data.turtle.stages[k]
	if not B4x.cal(): return s
	var l: Array = Tribe.lens(); var o := s.duplicate(); var a := 1
	for i in k: a += int(l[i])
	o["from"] = a; o["to"] = a + int(l[k]) - 1; o["mid"] = [4, 11, 21, 35, 0][k]; return o
static func region(k: int) -> Dictionary: return data().regions[k] if k < 4 else data().goal  # 4 = Đất Xanh
static func curve(k: int) -> Curve2D:
	var c := Curve2D.new(); c.bake_interval = 6.0; var p: Array = region(k).pts
	for i in p.size():
		var a := Vector2(p[maxi(0, i - 1)][0], p[maxi(0, i - 1)][1]); var b := Vector2(p[mini(p.size() - 1, i + 1)][0], p[mini(p.size() - 1, i + 1)][1]); var t := (b - a) * 0.19; c.add_point(Vector2(p[i][0], p[i][1]), -t, t)
	return c
static func days(k: int) -> PackedVector2Array:  # chỗ từng ngày trong khung của chặng, ngày đầu ở dưới, trùm ở trên
	var s: Dictionary = seg(k); var n := int(s.to) - int(s.from) + 1; var c := curve(k); var l := c.get_baked_length(); var o := PackedVector2Array()
	for i in n: o.append(c.sample_baked(lerpf(66.0, l - 128.0, float(i) / (n - 1))))
	return o
static func stage_of(d: int) -> int:
	for k in 5:
		if d <= int(seg(k).to): return k
	return 4
static var zoom: float = 1.0  # phóng cả bản đồ quanh trục giữa để một chặng luôn chiếm 7 phần khung nhìn
static func tall(k: int) -> float: return float(region(k).h) * zoom
static func place(k: int, p: Vector2) -> Vector2: return Vector2((p.x - 500.0) * zoom + 500.0, p.y * zoom + top(k))
static func top(k: int) -> float:  # mép trên của khung chặng k trên cả tấm bản đồ, Đất Xanh nằm trên cùng
	var y := 0.0
	for q in range(4, k, -1): y += tall(q)
	return y
static func height() -> float: return top(0) + tall(0)
static func spot(d: int) -> Vector2:  # chỗ của ngày d trên cả tấm bản đồ
	var k := stage_of(d); return place(k, days(k)[d - int(seg(k).from)])
