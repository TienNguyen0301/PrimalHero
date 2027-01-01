class_name FxBlast
extends RefCounted
## Vụ nổ và bụi va chạm, mỗi cái nhiều lớp dựng từ kho dùng chung (FxSheet, FxImpact). Không đẻ node, trừ một đèn và hai vết đất dùng lại.
static func _kho(w: Node3D) -> FxBlastPool:
	if w.has_meta("fx_blast") and is_instance_valid(w.get_meta("fx_blast")): return w.get_meta("fx_blast")
	var o := FxBlastPool.new(); w.add_child(o); w.set_meta("fx_blast", o); return o

## r: bán kính vùng nổ trên đất (m). Thứ tự: chớp → cầu lửa → lửa lẫn khói → khói rách → vết cháy.
static func explode(w: Node3D, p: Vector3, r: float, style: int = 1) -> void:
	var s := FxSheet.of(w); var im := FxImpact.of(w); var kho := _kho(w); var g := Vector3(p.x, 0.0, p.z); var up := g + Vector3.UP * r * 0.50
	kho.flash(up, r); kho.scorch(g, r * 0.85)
	s.puff("no_%d" % style, up, Vector3.UP * r * 0.20, r * 3.0, 1.10, Color.WHITE, {"f0": 0.0, "f1": 31.0, "ease": 0.72, "grow": 0.92, "drag": 1.5, "rise": 0.0, "spin": 0.0, "rot": randf_range(-0.12, 0.12)})
	s.puff("bui_%d" % style, g + Vector3.UP * 0.1, Vector3.ZERO, r * 3.1, 0.85, Color(0.92, 0.86, 0.80, 0.75), {"wait": 0.04, "ease": 0.7, "hot": 0.0, "spin": 0.0, "rot": randf_range(-0.2, 0.2), "rise": 0.0})
	im.debris("da", g + Vector3.UP * 0.4, Vector3.ZERO, 11, r * 3.6, r * 0.13, 1.3, 1.0, 1.05); im.debris("dat", g + Vector3.UP * 0.3, Vector3.ZERO, 9, r * 2.6, r * 0.10, 1.0, 1.0, 1.0)
	kho.sparks(up, r, FxTier.count(16))

## Bụi khi vật nặng nện đất. dir ZERO là toả tròn; có hướng thì đá văng về phía đó.
static func dust(w: Node3D, p: Vector3, r: float, style: int = 1, dir: Vector3 = Vector3.ZERO) -> void:
	var s := FxSheet.of(w); var im := FxImpact.of(w); var g := Vector3(p.x, 0.0, p.z); _kho(w).dent(g, r * 0.55)
	s.puff("bui_%d" % style, g + Vector3.UP * 0.1, Vector3.ZERO, r * 2.9 * randf_range(0.95, 1.08), 0.72 * randf_range(0.92, 1.1), Color.WHITE, {"ease": 0.66, "spin": 0.0, "rot": randf_range(-0.22, 0.22), "rise": 0.0, "grow": 0.94})
	im.debris("da", g + Vector3.UP * 0.15, dir, 5, r * 3.0, r * 0.13, 0.9, 0.7, 0.95); im.debris("dat", g + Vector3.UP * 0.12, dir, 7, r * 3.4, r * 0.085, 0.7, 0.8, 0.8)
