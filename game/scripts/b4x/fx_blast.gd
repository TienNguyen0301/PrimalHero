class_name FxBlast
extends RefCounted
## Vụ nổ và bụi va chạm, mỗi cái nhiều lớp dựng từ kho dùng chung (FxSheet, FxImpact). Không đẻ node, trừ một đèn và hai vết đất dùng lại.
static func _kho(w: Node3D) -> FxBlastPool:
	if w.has_meta("fx_blast") and is_instance_valid(w.get_meta("fx_blast")): return w.get_meta("fx_blast")
	var o := FxBlastPool.new(); w.add_child(o); w.set_meta("fx_blast", o); return o

## r: bán kính vùng nổ trên đất (m). Thứ tự: chớp → cầu lửa → lửa nứt trong khói → khói rách thành lưỡi liềm → vết cháy.
## gon: bản dùng giữa trận, nhỏ và tan nhanh hơn để không che quái; hai vụ sát nhau thì vụ sau chỉ còn bụi.
static var _last: int = -9999
static func explode(w: Node3D, p: Vector3, r: float, gon: bool = false) -> void:
	var now := Time.get_ticks_msec(); var kho := _kho(w); var g := Vector3(p.x, 0.0, p.z)
	if gon and now - _last < 110: poof(w, g, r * 1.5, 0.42); kho.sparks(g + Vector3.UP * r * 0.5, r, FxTier.count(6)); return
	_last = now; var s := FxSheet.of(w); var im := FxImpact.of(w); var co := r * (2.0 if gon else 2.35); var song := 0.66 if gon else 1.0
	kho.flash(g + Vector3.UP * r * 0.5, r); kho.scorch(g, r * 0.95)
	s.puff("bui", g + Vector3.UP * co * 0.12, Vector3.ZERO, co * 1.30, song * 0.75, Color(0.90, 0.80, 0.72), {"wait": 0.03, "ease": 0.72, "hot": 0.0, "spin": 0.0, "rise": 0.0})
	s.puff("no", g + Vector3.UP * co * 0.16, Vector3.UP * r * 0.15, co, song, Color.WHITE, {"ease": 0.80, "drag": 1.5, "spin": 0.0, "rise": 0.0, "rot": randf_range(-0.10, 0.10)})
	im.debris("da", g + Vector3.UP * 0.4, Vector3.ZERO, FxTier.count(10), r * 4.2, r * 0.21, 1.3, 1.0, 1.05); im.debris("dat", g + Vector3.UP * 0.3, Vector3.ZERO, FxTier.count(9), r * 3.2, r * 0.15, 1.0, 1.0, 1.0)
	kho.sparks(g + Vector3.UP * r * 0.5, r, FxTier.count(16))

## Bụi khi vật nặng nện đất. dir ZERO là toả tròn; có hướng thì đá văng về phía đó. tint: màu đất nơi đó.
static func dust(w: Node3D, p: Vector3, r: float, dir: Vector3 = Vector3.ZERO, tint: Color = Color.WHITE, life: float = 0.66) -> void:
	if FxStrike.on():
		var f := FxFine.of(w); var q := Vector3(p.x, 0.0, p.z); var c := Color(FxFine.DUST * tint, 1.0); var i2 := FxImpact.of(w)
		f.shade(q, r * 1.1, 0.6, 0.40); f.shock(q, r, 0.42, 0.6, Color(0.95, 0.82, 0.60), Color(0.66, 0.46, 0.28)); f.dust(q, r * 0.75, FxTier.count(int(7 + r * 3.0)), 2.2, clampf(r * 0.42, 0.45, 1.1), life, 0.36, 0.0, c, 0.3, 0.03, FxStrike._hero(w), dir * 2.0)
		i2.debris("tang", q + Vector3.UP * 0.15, dir, 6, r * 3.2, r * 0.17, 0.9, 0.7, 0.95, true); i2.debris("dat", q + Vector3.UP * 0.12, dir, 8, r * 3.6, r * 0.10, 0.7, 0.8, 0.8); return
	var im := FxImpact.of(w); var g := Vector3(p.x, 0.0, p.z); _kho(w).dent(g, r * 0.55)
	if r <= 1.6: poof(w, g, r * 2.6, life, dir * r * 0.9, tint)
	else: _kho(w).wave(g, r, 0.5, tint); _rim(w, g, r, tint)  # vùng rộng: sóng nằm dưới chân, bụi chỉ ở mép
	im.debris("da", g + Vector3.UP * 0.15, dir, FxTier.count(6), r * 3.6, r * 0.20, 0.9, 0.7, 0.95); im.debris("dat", g + Vector3.UP * 0.12, dir, FxTier.count(8), r * 3.8, r * 0.13, 0.7, 0.8, 0.8)

## Một cụm bụi, không đá không vết đất: chân bước, quái nhỏ bật đi, chỗ xác rơi. co: bề ngang (m).
static func poof(w: Node3D, p: Vector3, co: float, life: float = 0.45, v: Vector3 = Vector3.ZERO, tint: Color = Color.WHITE) -> void:
	if FxStrike.on(): FxFine.of(w).dust(p, co * 0.16, 6, 1.0, co * 0.34, life * 1.2, 0.34 * tint.a, 0.0, Color(FxFine.DUST * tint, 1.0), 0.35, 0.0, Vector3.INF, v); return
	co *= randf_range(0.94, 1.06); FxSheet.of(w).puff("bui", p + Vector3.UP * co * 0.12 + v * 0.1, v, co, life * randf_range(0.94, 1.08), tint, {"ease": 0.70, "hot": 0.0, "spin": 0.0, "rise": 0.0, "drag": 4.0, "rot": randf_range(-0.2, 0.2)})

## Vành bụi thấp ở MÉP vùng đánh, toả ra ngoài. Chừa chỗ hero đứng: không bao giờ phủ lên người chơi.
static func _rim(w: Node3D, g: Vector3, r: float, tint: Color = Color.WHITE) -> void:
	var n := FxTier.count(7); var a0 := randf() * TAU; var hero: Node3D = w.get("player") if w.get("player") is Node3D else null
	for i in n:
		var a := a0 + TAU * (i + randf_range(-0.25, 0.25)) / n; var o := Vector3(cos(a), 0, sin(a)); var at := g + o * r * 0.98
		if hero and Vector2(at.x - hero.global_position.x, at.z - hero.global_position.z).length() < 1.5: continue
		poof(w, at, r * randf_range(0.30, 0.46), randf_range(0.34, 0.46), o * r * 0.75, Color(tint, 0.88))

## Cú nện của vật nặng (kỹ năng). Chia bậc theo GIỜ và theo ĐỘ CAO, lớp sau nhường lớp trước:
##   0 ms    hình chính: vật nặng đứng trong hõm, sao sáng trên đất. Không lớp nào khác.
##   33 ms   đất nứt, đá to bật lên (ít, chậm, cao)
##   66 ms   vụn nhỏ (nhiều, nhanh, thấp)
##   100 ms  bụi, chỉ ở mép vùng đánh
## nut: hàm vẽ vết nứt của nơi gọi.
static func slam(w: Node3D, p: Vector3, r: float, nut: Callable = Callable()) -> void:
	var kho := _kho(w); var im := FxImpact.of(w); var g := Vector3(p.x, 0.0, p.z)
	kho.wave(g, r, 0.52); kho.dent(g, r * 0.40)
	kho.after(0.033, func() -> void:
		if nut.is_valid(): nut.call()
		im.debris("da", g + Vector3.UP * 0.3, Vector3.ZERO, 5, r * 1.5, r * 0.15, 1.1, 1.0, 1.55))
	kho.after(0.066, func() -> void: im.debris("dat", g + Vector3.UP * 0.2, Vector3.ZERO, 12, r * 3.0, r * 0.07, 0.8, 1.0, 0.75))
	kho.after(0.100, func() -> void: _rim(w, g, r))

## Vật nặng vỡ vụn tại chỗ sau khi đã đứng đủ lâu cho mắt kịp thấy.
static func crumble(w: Node3D, p: Vector3, r: float) -> void:
	var g := Vector3(p.x, 0.0, p.z); FxImpact.of(w).debris("da", g + Vector3.UP * r * 0.6, Vector3.ZERO, 9, r * 2.2, r * 0.42, 0.8, 1.0, 0.8); poof(w, g, r * 1.9, 0.34, Vector3.ZERO, Color(1, 1, 1, 0.9))
