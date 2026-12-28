class_name CombatMath
extends RefCounted
## Công thức thuần, không phụ thuộc scene, để chạy test và mô phỏng TTK.

static func final_damage(base: float, upgrade: float, skill: float, armor: float) -> int:
	return maxi(1, roundi(base * upgrade * skill * 100.0 / (100.0 + maxf(0.0, armor))))

static func weapon_mult(level: int, per_level: float) -> float:
	return 1.0 + per_level * float(maxi(1, level) - 1)

static func xp_need(level: int, base: float, power: float) -> int:
	return roundi(base * pow(float(level), power))
