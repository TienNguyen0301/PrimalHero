class_name Stance
extends RefCounted
## Thế đánh theo món ở ô chính: Ná thưởng khi chạy, Lao thưởng khi đứng lại (chủ: Combat).
const RUN_NEED := 1.0    # Ná chạy chừng này giây thì vạch thế đầy
const STILL_NEED := 0.6  # Lao đứng chừng này giây thì phát kế là ném nặng
const RUN_RATE := 1.25   # Ná đang chạy bắn nhanh hơn chừng này
const HEAVY := 2.0       # ném nặng đau gấp đôi
const PIN := 1.0         # ném nặng ghim chân chừng này giây
static var _still: float = 0.0
static var _run: float = 0.0
static var _big: bool = false  # thẻ Đà chạy đã tích đủ, chờ phát kế

static func kind() -> String:
	if not B4x.on("traits"): return ""
	return String({"sling": "run", "spear": "still"}.get(Progress.main_weapon(), ""))

## Ná có thẻ Đà chạy thì chung một vạch: vạch đầy đúng lúc phát to sẵn sàng, không có hai vạch chồng nhau.
static func k() -> float:
	match kind():
		"run": return 1.0 if _big else clampf(_run / _run_need(), 0.0, 1.0)
		"still": return clampf(_still / STILL_NEED, 0.0, 1.0)
	return 0.0

static func _run_need() -> float: return float(Traits.def("da_chay").sec) if Traits.on("da_chay") else RUN_NEED

static func reset() -> void: _still = 0.0; _run = 0.0; _big = false

static func step(moving: bool, dt: float) -> void:
	_still = 0.0 if moving else _still + dt
	_run = minf(_run + dt, _run_need()) if moving else maxf(0.0, _run - dt * 4.0)  # khựng một chớp khi đổi hướng thì không mất đà
	if Traits.on("da_chay") and _run >= _run_need(): _big = true

static func rate(id: String, moving: bool) -> float: return RUN_RATE if moving and kind() == "run" and id == Progress.main_weapon() else 1.0

## Lấy phần thưởng cho phát đang rời tay ở ô chính, rồi tích lại từ đầu. Ném nặng và Đà chạy không nhân chồng lên nhau.
static func take(id: String, moving: bool) -> Dictionary:
	if not B4x.on("traits") or id != Progress.main_weapon(): return {}
	var o := {}
	if kind() == "still" and not moving and _still >= STILL_NEED: o = {"mult": HEAVY, "pin": PIN, "heavy": true}; _still = 0.0
	if _big and Traits.on("da_chay"): o["mult"] = maxf(float(o.get("mult", 1.0)), float(Traits.def("da_chay").mult)); o["dash"] = true; _big = false; _run = 0.0
	return o
