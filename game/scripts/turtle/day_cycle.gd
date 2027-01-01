class_name DayCycle
extends Node
## Đồng hồ ngày/đêm. Chỉ đếm giờ và báo; việc gì xảy ra ở mỗi pha do TurtleWorld quyết.
signal changed(p: int)
signal timeout(p: int)
enum P { MORNING, DAY, DUSK, NIGHT }
var phase: int = P.MORNING
var left: float = 0.0
var total: float = 0.0  # 0 = pha không giới hạn giờ
var went: float = 0.0

func rest() -> float: return left if total > 0.0 else INF  # còn bao nhiêu giây; pha không giới hạn thì không bao giờ "sắp hết"

func start(p: int, sec: float = 0.0) -> void:
	phase = p; left = sec; total = sec; went = 0.0; changed.emit(p)

func _physics_process(dt: float) -> void:
	went += dt
	if total <= 0.0 or left <= 0.0:
		return
	left -= dt
	if left <= 0.0:
		left = 0.0; timeout.emit(phase)
