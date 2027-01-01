class_name FxStrike
extends RefCounted
## Dàn dựng đòn đánh từ bộ hạt mịn FxFine. mode: 0 bản flipbook cartoon (đối chứng) · 1 chỉ hạt mịn · 2 lai (hạt + dải + shader đất + vật 3D). Chỉ hình, không đụng giờ trúng và sát thương.
static var mode: int = 2
static func on() -> bool: return mode > 0 and B4x.on("vfx2")
static func _hero(w: Node3D) -> Vector3: return (w.get("player") as Node3D).global_position if w.get("player") is Node3D else Vector3.INF

## Ba tầng hình cho vùng đánh bán kính r: MỘT hình chính cỡ r (vương miện, lõi, đuôi lao) · HAI hình vừa cỡ r/3 (sóng, dải, vệt, nứt, đá) · BA chi tiết cỡ r/20 (tia, hạt, tàn).
## Đá nặng bắt đầu bay: năng lượng tụ về đỉnh đường bay, đúng lúc đá khựng ở đó thì đầy. dinh: đỉnh, bay: tổng giờ bay.
static func heavy_rise(w: Node3D, from: Vector3, dinh: Vector3, r: float, bay: float) -> void:
	var f := FxFine.of(w); f.flare(from, 0.9, 0.14, 0.9); f.sparks(from, FxTier.count(10), 5.0, 0.07, 0.30, FxFine.GOLD, Vector2(0.2, 1.3)); f.dust(Vector3(from.x, 0, from.z), 0.3, 4, 1.6, 0.55, 0.4, 0.34)
	if mode == 2: f.charge(dinh, r * 0.62, bay * 0.66, FxFine.GOLD, 26)
	else: f.motes(dinh, r * 0.3, FxTier.count(8), bay * 0.5, FxFine.GOLD, 0.16, 2.0, bay * 0.2)
## Đá rơi, gọi mỗi khung: đuôi sáng ôm vật và vuốt ngược lên. roi 0..1
static func heavy_fall(w: Node3D, p: Vector3, roi: float, dt: float) -> void:
	var f := FxFine.of(w)
	if mode == 2: f.tail(p, Vector3.UP * (3.4 + 6.0 * roi), lerpf(1.5, 1.95, roi), minf(1.0, 0.35 + roi * 2.2))
	for i in (2 if mode == 2 else 4): f.streaks(p + Vector3(randfn(0, 0.5), randf_range(0.0, 0.8), randfn(0, 0.3)), Vector3.ZERO, 1, 0.4, 0.06, 0.30, FxFine.GOLD, 0.2, randf() * dt)

static func heavy_hit(w: Node3D, p: Vector3, r: float) -> void:
	var f := FxFine.of(w); var g := Vector3(p.x, 0.0, p.z); var im := FxImpact.of(w); var hero := _hero(w); var A := FxFine.GOLD
	if mode == 2:
		# MỘT: lõi cháy và vương miện, trên một nền đất tối
		f.shade(g, r * 1.15, 0.75, 0.55); f.flare(g + Vector3.UP * 0.5, r * 0.95, 0.10, 1.0, Color(1.0, 0.64, 0.24), 0.0, false, 0.0); f.crown(g, r * 0.95, 0.46, 0.62, 1.0, Color(1.0, 0.68, 0.27)); f.ground_light(g, r * 1.05, 0.50, 0.85, Color(1.0, 0.50, 0.16)); f.lamp(g + Vector3.UP * 1.4, r * 1.05, 0.09, 0.3)
		# HAI: sóng, nứt nóng, vệt lớn, dải cuốn
		f.shock(g, r, 0.44, 1.0, Color(1.0, 0.80, 0.46), Color(0.88, 0.40, 0.14), 0.02); f.crack(g, r * 0.70, 1.25, 1.15, Color(1.0, 0.52, 0.15)); f.ribbons(g, FxTier.count(3), 0.9, r * 1.12, Vector2(0.15, 0.55), 0.36, 0.34, Color(1.0, 0.66, 0.26), 0.9, 0.6, 0.03)
		f.streaks(g + Vector3.UP * 0.35, Vector3.ZERO, FxTier.count(8), r * 10.0, 0.20, 0.22, A)
		# BA: chi tiết
		f.sparks(g + Vector3.UP * 0.4, FxTier.count(34), r * 3.6, 0.085, 0.60, A, Vector2(0.15, 1.15), Vector3.ZERO, 0.5, 0.02)
	else:
		f.streaks(g + Vector3.UP * 0.30, Vector3.ZERO, FxTier.count(22), r * 11.0, 0.15, 0.20, A); f.sparks(g + Vector3.UP * 0.35, FxTier.count(44), r * 4.2, 0.075, 0.55, A, Vector2(0.08, 1.05), Vector3.ZERO, 0.5, 0.01); f.motes(g + Vector3.UP * 0.4, r * 0.35, FxTier.count(14), 0.5, A, 0.22, 0.8)
	# 33–66 ms: vật chất
	FxBlast._kho(w).after(0.033, func() -> void: im.debris("tang", g + Vector3.UP * 0.5, Vector3.ZERO, 8, r * 1.9, r * 0.17, 1.05, 1.0, 1.5, mode == 2); im.debris("dat", g + Vector3.UP * 0.2, Vector3.ZERO, 12, r * 2.6, r * 0.055, 0.8, 1.0, 0.9))
	# 80 ms: bụi mỏng, chỉ ở mép; rồi tàn bay lên lâu nhất
	f.dust(g, r * 0.78, FxTier.count(16), 2.6, r * 0.38, 0.70, 0.42, 0.55 if mode == 2 else 0.2, FxFine.DUST, 0.35, 0.08, hero)
	f.embers(g, r * 0.75, FxTier.count(26), 1.5, A, 0.60, 0.055, 0.10)
## Vật nặng vỡ sau khi đã đứng đủ lâu.
static func heavy_break(w: Node3D, p: Vector3, r: float) -> void:
	var f := FxFine.of(w); var g := Vector3(p.x, 0.0, p.z); FxImpact.of(w).debris("tang", g + Vector3.UP * r * 0.6, Vector3.ZERO, 8, r * 4.6, r * 0.95, 0.80, 1.0, 1.0, mode == 2)
	f.sparks(g + Vector3.UP * r * 0.6, FxTier.count(16), 5.0, 0.06, 0.4); f.dust(g, r * 0.25, 6, 1.5, r * 0.85, 0.5, 0.34)
