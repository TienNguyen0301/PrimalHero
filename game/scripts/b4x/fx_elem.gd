class_name FxElem
extends RefCounted
## NỔ LỬA, BĂNG, ĐỘC, SÉT theo chuẩn ba tầng (VFX_COMBAT_3D_MIN): một hình chính cỡ r, hai bốn hình vừa, rồi hạt mịn. Chỉ hình: sát thương, tiếng, rung ở nơi gọi.
## Giữa vùng phải còn thấy quái: khói tối và bụi chỉ ở mép, chừa chỗ hero. r luôn là bán kính tác dụng thật.
const LUA := Color(1.0, 0.56, 0.18)
const THAN := Color("#4a3a34")          # khói dầu, than
const BANG := Color("#8fdcff")
const SUONG := Color("#d3ecf6")
const DOC := Color("#9ae02c")
const KHI := Color("#86b53a")           # thân khói độc: xanh ô liu, không dạ quang
const SET := Color("#c9b4ff")           # quầng sét tím nhạt, lõi trắng

static func _h(w: Node3D) -> Vector3: return FxStrike._hero(w)

## Nổ lửa. 0 ms lõi, vành lửa, đất tối · 20 ms vệt, mảnh · 50 ms khói than cuộn ra mép · 80 ms bụi · tàn bay lâu nhất.
static func no(w: Node3D, p: Vector3, r: float, gon: bool = false) -> void:
	var f := FxFine.of(w); var im := FxImpact.of(w); var g := Vector3(p.x, 0.0, p.z); var k := 0.85 if gon else 1.0; var now: float = f.gio
	if gon and now - f.no_cuoi < 0.11:  # hai vụ sát nhau: vụ sau chỉ là một cú bùng nhỏ
		f.crown(g, r * 0.6, 0.28, 0.9, 0.9, LUA); f.sparks(g + Vector3.UP * 0.4, FxTier.count(8), r * 3.6, 0.07, 0.4, LUA); return
	f.no_cuoi = now
	# MỘT: lõi cháy trong vành lửa dựng cao
	f.shade(g, r * 1.15, 1.10, 0.62, Color("#1f1410")); f.flare(g + Vector3.UP * 0.55, r * 1.05, 0.11, 1.15, LUA, 0.0, false, 0.0); f.crown(g, r * 0.92, 0.46 * k, 1.05, 1.1, LUA); f.crown(g, r * 0.58, 0.34 * k, 1.55, 1.0, Color(1.0, 0.72, 0.30), 0.015)
	f.ground_light(g, r * 1.15, 0.55, 0.9, Color(1.0, 0.44, 0.12)); f.lamp(g + Vector3.UP * 1.3, r * 1.05, 0.12, 0.45)
	# HAI: lưỡi lửa cuốn, vệt phóng, nứt nóng, khói than lăn ra mép
	f.crack(g, r * 0.72, 1.5, 1.2, Color(1.0, 0.46, 0.12)); f.streaks(g + Vector3.UP * 0.4, Vector3.ZERO, FxTier.count(8 if gon else 10), r * 9.5, 0.19, 0.21, LUA); f.ribbons(g, FxTier.count(4), 0.5, r * 1.05, Vector2(0.2, 1.1), 0.42, 0.36, LUA, 1.0, 0.6, 0.02)
	f.dust(g + Vector3.UP * 0.35, r * 0.30, FxTier.count(6), r * 1.5, r * 0.44, 0.62 * k, 0.46, 1.0, THAN, 1.5, 0.035, Vector3.INF); f.dust(g, r * 0.72, FxTier.count(8 if gon else 12), r * 1.1, r * 0.36, 0.85 * k, 0.40, 0.75, Color("#6d5a4e"), 0.7, 0.07, _h(w))
	# BA
	f.sparks(g + Vector3.UP * 0.5, FxTier.count(24 if gon else 36), r * 4.2, 0.080, 0.62, LUA, Vector2(0.15, 1.25), Vector3.ZERO, 0.5, 0.01); f.embers(g, r * 0.8, FxTier.count(16 if gon else 26), 1.5, LUA, 0.85, 0.060, 0.08)
	FxBlast._kho(w).after(0.02, func() -> void: im.debris("da", g + Vector3.UP * 0.4, Vector3.ZERO, 7, r * 3.0, r * 0.14, 1.1, 1.0, 1.25, true, Color("#5b4a42")); im.debris("dat", g + Vector3.UP * 0.25, Vector3.ZERO, 10, r * 3.2, r * 0.07, 0.8, 1.0, 1.0))

## Bùng băng: chùm gai 3D mọc từ giữa, gai mép ngả ra ngoài, sương lạnh là là, rồi vỡ thành mảnh.
static func bang(w: Node3D, p: Vector3, r: float) -> void:
	var f := FxFine.of(w); var im := FxImpact.of(w); var g := Vector3(p.x, 0.0, p.z); var n := FxTier.count(7); var a0 := randf() * TAU
	# MỘT: cụm gai
	f.shade(g, r * 1.05, 1.0, 0.50, Color("#16384f")); f.ice(g, Vector3(0.10, 1.0, -0.12), r * 0.98, r * 0.34, 0.66); f.ice(g + Vector3(r * 0.20, 0, 0.1), Vector3(0.42, 1.0, 0.10), r * 0.70, r * 0.26, 0.62, BANG, 0.015); f.ice(g + Vector3(-r * 0.20, 0, 0.05), Vector3(-0.46, 1.0, 0.05), r * 0.62, r * 0.25, 0.64, BANG, 0.02)
	for i in n:
		var a := a0 + TAU * (i + randf_range(-0.2, 0.2)) / n; var h := Vector3(cos(a), 0, sin(a)); f.ice(g + h * r * randf_range(0.48, 0.70), (Vector3.UP + h * randf_range(0.5, 1.0)).normalized(), r * randf_range(0.26, 0.46), r * randf_range(0.11, 0.18), randf_range(0.46, 0.62), BANG, 0.02 + 0.05 * randf())
	f.flare(g + Vector3.UP * r * 0.35, r * 0.85, 0.11, 0.95, BANG, 0.0, false, 0.0); f.ground_light(g, r * 1.1, 0.70, 0.9, BANG)
	# HAI: hơi lạnh đẩy ra, sương thấp, mảnh băng
	f.haze(g, r, 0.42, 0.95, SUONG, Color("#5fa8cc")); f.streaks(g + Vector3.UP * 0.3, Vector3.ZERO, FxTier.count(6), r * 8.0, 0.14, 0.18, BANG); f.dust(g, r * 0.62, FxTier.count(10), r * 0.75, r * 0.34, 0.95, 0.34, 0.0, SUONG, 0.12, 0.05, _h(w))
	FxBlast._kho(w).after(0.50, func() -> void: im.debris("da", g + Vector3.UP * r * 0.35, Vector3.ZERO, 20, r * 2.1, r * 0.11, 0.85, 1.0, 1.0, false, Color("#b9ecff")); f.sparks(g + Vector3.UP * r * 0.35, FxTier.count(14), r * 2.2, 0.060, 0.60, BANG, Vector2(0.1, 1.2)); f.dust(g, r * 0.35, FxTier.count(6), r * 1.1, r * 0.34, 0.60, 0.38, 0.0, SUONG, 0.2, 0.0, _h(w)); f.haze(g, r * 0.9, 0.34, 0.8, SUONG, Color("#5fa8cc")))
	# BA: bụi tuyết lấp lánh
	f.sparks(g + Vector3.UP * 0.4, FxTier.count(18), r * 3.2, 0.060, 0.50, BANG, Vector2(0.2, 1.2)); f.motes(g + Vector3.UP * 0.5, r * 0.5, FxTier.count(8), 1.1, SUONG, 0.07, 0.6, 0.10)

## Vỡ bọc độc: dịch đặc toé thấp thành vành, khói ô liu dày phồng lên rồi lăn sát đất ra mép, bọt khí nổi. Khói không dày tới mức che mất quái.
static func doc(w: Node3D, p: Vector3, r: float) -> void:
	var f := FxFine.of(w); var im := FxImpact.of(w); var g := Vector3(p.x, 0.0, p.z); var hero := _h(w)
	# MỘT: khối khói phồng lên từ một lõi sáng
	f.shade(g, r * 1.05, 1.5, 0.58, Color("#22330e")); f.flare(g + Vector3.UP * 0.45, r * 0.80, 0.12, 0.85, DOC, 0.0, false, 0.2); f.dust(g + Vector3.UP * 0.25, r * 0.12, FxTier.count(5), r * 0.75, r * 0.50, 1.00, 0.62, 0.0, Color("#a9cf48"), 0.75, 0.0)
	# HAI: dịch toé thấp, khói lăn ra mép, giọt đặc rơi cong
	f.crown(g, r * 0.82, 0.34, 0.34, 0.85, Color("#a8d838"), 0.0, Vector3.UP, 0.0); f.dust(g, r * 0.58, FxTier.count(10), r * 0.85, r * 0.42, 1.30, 0.52, 0.0, KHI, 0.30, 0.04, hero)
	im.debris("da", g + Vector3.UP * 0.4, Vector3.ZERO, 12, r * 2.3, r * 0.085, 0.7, 1.0, 1.3, false, Color("#9ccc3e")); f.ground_light(g, r * 1.05, 0.90, 0.65, DOC)
	# BA: bọt khí
	f.sparks(g + Vector3.UP * 0.4, FxTier.count(12), r * 2.6, 0.065, 0.50, DOC, Vector2(0.3, 1.25)); f.embers(g, r * 0.85, FxTier.count(20), 1.8, DOC, 0.45, 0.085, 0.08)

## Tia sét a→b: đường gãy nhiều khúc, ba lớp quầng mềm → thân → lõi, nhánh phụ cụt; chớp lại lần hai khác dáng.
static func set_(w: Node3D, a: Vector3, b: Vector3) -> void:
	_tia(w, a, b); FxBlast._kho(w).after(0.06, _tia.bind(w, a, b)); var f := FxFine.of(w); f.flare(b, 0.85, 0.12, 1.0, SET, 0.0, false, 0.5); f.sparks(b, FxTier.count(9), 7.0, 0.050, 0.30, SET, Vector2(0.0, 1.0)); f.ground_light(Vector3(b.x, 0, b.z), 1.1, 0.24, 0.7, SET)
static func _tia(w: Node3D, a: Vector3, b: Vector3, k: float = 1.0) -> void:
	var v: Vfx = w.get("vfx"); var d := b - a; var l := d.length(); var n := clampi(ceili(l / 0.42), 4, 12); var cong := minf(0.42, 0.10 + 0.07 * l); var q := a
	for i in range(1, n + 1):
		var u := float(i) / n; var t := a.lerp(b, u) + Vector3(randfn(0, 1), randfn(0, 0.6), randfn(0, 1)) * cong * 0.55 * sin(PI * u); _khuc(v, q, t, k * (1.0 - 0.25 * u))
		if i < n and randf() < 0.30:
			var e := t + (d.normalized() + Vector3(randfn(0, 0.9), randfn(0, 0.4), randfn(0, 0.9))).normalized() * l * randf_range(0.10, 0.22); var m := t.lerp(e, 0.5) + Vector3(randfn(0, 0.07), 0, randfn(0, 0.07)); _khuc(v, t, m, k * 0.50); _khuc(v, m, e, k * 0.30)
		q = t
static func _khuc(v: Vfx, a: Vector3, b: Vector3, k: float) -> void:
	var d := b - a; var l := d.length(); if l < 0.02: return
	var o := (a + b) * 0.5; var e := d.normalized() * 0.001; v.line(o, e, l * 1.35, 0.55 * k, 0.15, Color(0.55, 0.42, 1.0, 0.30)); v.line(o, e, l * 1.10, 0.20 * k, 0.17, Color(0.80, 0.74, 1.0, 0.85)); v.line(o, e, l * 1.06, 0.085 * k, 0.20, Color(1.0, 0.99, 0.96, 1.0))

## Nguyên tố của vũ khí bậc 3 đến 6 chạm vào con vật: nhỏ gọn quanh chỗ trúng, chồng lên đòn thường chứ không thay nó.
static func cham(w: Node3D, at: Vector3, kind: String, lon: bool) -> void:
	var f := FxFine.of(w); var r := 1.05 if lon else 0.80; var g := Vector3(at.x, 0.0, at.z)
	match kind:
		"icehit":  # gai băng bung quanh chỗ trúng
			f.flare(at, r * 1.05, 0.11, 0.95, BANG, 0.0, false, 0.6); var a0 := randf() * TAU
			for i in FxTier.count(6): var a := a0 + TAU * i / 6.0; var h := Vector3(cos(a), randf_range(0.15, 0.9), sin(a)).normalized(); f.ice(at + h * 0.10, h, r * randf_range(0.45, 0.80), r * randf_range(0.15, 0.22), randf_range(0.26, 0.38), BANG, 0.01 * i)
			f.dust(at - Vector3.UP * 0.2, 0.15, 4, 0.9, r * 0.50, 0.55, 0.30, 0.0, SUONG, 0.05, 0.02); f.sparks(at, FxTier.count(10), 5.5, 0.055, 0.42, BANG, Vector2(0.1, 1.1)); FxImpact.of(w).debris("da", at, Vector3.ZERO, 5, 3.8, 0.13, 0.7, 1.0, 0.9, false, Color("#b9ecff"))
		"lava":  # lửa bám, khói than mỏng
			f.flare(at, r * 1.10, 0.12, 1.1, LUA, 0.0, false, 0.5); f.crown(at - Vector3.UP * 0.35, r * 0.95, 0.38, 1.25, 1.05, LUA); f.dust(at, 0.15, 4, 1.0, r * 0.55, 0.60, 0.36, 1.0, THAN, 1.3, 0.05)
			f.sparks(at, FxTier.count(14), 6.0, 0.065, 0.48, LUA, Vector2(0.1, 1.2)); f.embers(at, 0.4, FxTier.count(10), 1.1, LUA, 0.8, 0.055, 0.04); f.ground_light(g, r * 1.3, 0.35, 0.6, LUA)
		_:  # sét chạy quanh thân
			f.flare(at, r * 1.25, 0.12, 1.15, SET, 0.0, false, 0.6); f.ground_light(g, r * 1.4, 0.26, 0.8, SET); var a1 := randf() * TAU
			for i in 4: var a := a1 + TAU * (i + randf() * 0.4) / 4.0; _tia(w, at, at + Vector3(cos(a), randf_range(-0.35, 0.45), sin(a)) * r * randf_range(0.85, 1.35), 0.72)
			f.sparks(at, FxTier.count(16), 8.5, 0.055, 0.34, SET, Vector2(0.0, 1.1)); f.motes(at, r * 0.5, FxTier.count(5), 0.35, SET, 0.13, 2.0)

## Con vật bị đóng băng: chùm gai mọc quanh chân ôm lấy thân, đứng đúng bằng thời gian đóng rồi vỡ.
static func dong(w: Node3D, p: Vector3, r: float, cao: float, sec: float) -> void:
	var f := FxFine.of(w); var g := Vector3(p.x, 0.0, p.z); var a0 := randf() * TAU; var n := 9
	for i in n:
		var a := a0 + TAU * (i + randf_range(-0.2, 0.2)) / n; var h := Vector3(cos(a), 0, sin(a)); f.ice(g + h * r * randf_range(0.90, 1.15), (Vector3.UP + h * randf_range(0.10, 0.50)).normalized(), cao * randf_range(0.60, 1.15), r * randf_range(0.48, 0.74), sec / 0.86, BANG, 0.03 * randf())
	f.flare(g + Vector3.UP * cao * 0.5, r * 1.5, 0.11, 0.8, BANG, 0.0, false, 0.3); f.dust(g, r * 0.9, FxTier.count(5), 0.6, r * 0.7, 0.8, 0.34, 0.0, SUONG, 0.1, 0.02); f.ground_light(g, r * 1.8, 0.6, 0.6, BANG)
static func vo(w: Node3D, p: Vector3, r: float) -> void:
	FxImpact.of(w).debris("da", p, Vector3.ZERO, 9, 4.2, r * 0.20, 0.7, 1.0, 1.0, false, Color("#b9ecff")); FxFine.of(w).sparks(p, FxTier.count(10), 5.0, 0.055, 0.45, BANG, Vector2(0.1, 1.1)); FxFine.of(w).dust(p, r * 0.5, 3, 0.9, r * 0.7, 0.5, 0.32, 0.0, SUONG, 0.1)
## Cháy, ngấm độc trên thân: gọi mười lần mỗi giây cho từng con, nên mỗi lần chỉ một hai hạt.
static func am(w: Node3D, p: Vector3, r: float, mid: float, chay: bool) -> void:
	var f := FxFine.of(w); var a := randf() * TAU; var q := p + Vector3(cos(a), 0, sin(a)) * r * randf_range(0.3, 0.9) + Vector3.UP * mid * randf_range(0.7, 1.3)
	if chay:
		if randf() < 0.55: f.embers(q, 0.15, 1, 0.8, LUA, 0.9, 0.065)
		if randf() < 0.34: f.crown(Vector3(q.x, p.y + mid * 1.35 + 0.15, q.z + 0.15), r * randf_range(0.36, 0.55), 0.42, 2.3, 1.0, LUA)
	elif randf() < 0.45: f.embers(q, 0.15, 1, 0.9, DOC, 0.45, 0.070)
