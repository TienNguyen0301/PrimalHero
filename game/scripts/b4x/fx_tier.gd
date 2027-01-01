class_name FxTier
extends RefCounted
## Phân cấp chất lượng hiệu ứng: 0 gọn, 1 vừa, 2 đủ. Chỉ bớt thứ phụ (mảnh vụn, khói, tàn); hình chính của đòn và vùng nguy hiểm không bao giờ bớt.
## Tự hạ khi máy vẽ chậm hơn 24 khung/giây suốt 3 giây, không tự nâng lại giữa trận để hình khỏi nhảy. ?vfx=0|1|2 để ép khi kiểm thử.
static var level: int = 2
static var forced: bool = false
static var _slow: float = 0.0
static func start() -> void:  # theo mức đồ hoạ sẵn có của game: Cao là đủ, Vừa là vừa
	if not forced: level = 2 if int(Progress.s.settings.quality) >= 2 else 1
static func force(l: int) -> void: level = clampi(l, 0, 2); forced = true
static func count(n: int) -> int: return n if level == 2 or n <= 2 else maxi(2, int(ceil(n * (0.65 if level == 1 else 0.4))))
static func smoke() -> bool: return level > 0
static func watch(dt: float) -> void:  # dt là thời gian thật của một khung vẽ
	if forced or level == 0 or dt > 0.5: return
	_slow = _slow + dt if dt > 1.0 / 24.0 else maxf(0.0, _slow - dt * 2.0)
	if _slow > 3.0: level -= 1; _slow = 0.0
