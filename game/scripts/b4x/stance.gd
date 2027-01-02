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
static var trial: String = ""    # kiểu đánh vừa nhặt trong chuyến phụ, dùng thử ngay; hết chuyến là bỏ
static var _sac: float = 0.0      # Sỏi nạp: số viên đang bay quanh người
static var _xa: bool = false      # đang xả loạt
static var _big: bool = false  # thẻ Đà chạy đã tích đủ, chờ phát kế

static func kind() -> String:
	if not B4x.on("traits"): return ""
	return String({"sling": "run", "spear": "still"}.get(Progress.main_weapon(), ""))

## Kiểu đánh đang dùng của món ở ô chính: "" là gốc. Kiểu đổi CÁCH đánh, sức đánh mỗi giây giữ gần như cũ.
static func style() -> String:
	if kind() != "run" or not B4x.on("variant"): return ""
	return trial if trial != "" else Side.worn(Progress.main_weapon())
static func _q() -> Dictionary: return Side.kind("sling", style())
static func loaded() -> int: return floori(_sac + 0.001)
static func orbit() -> int:  # số viên sỏi bay quanh người
	match style():
		"nap": return loaded()
		"doi": return 2 if _run >= float(_q().sec) else 0  # đúng lúc phát kế bắn đôi thật, kể cả khi thẻ Đà chạy kéo dài vạch
	return 0
## Sỏi nạp: đang chạy thì giữ lại, nạp dần; đứng lại mới bắn, xả hết số đã nạp rồi bắn nhịp thường.
static func holding(id: String, moving: bool) -> bool: return moving and style() == "nap" and id == Progress.main_weapon()
static func burst(id: String) -> bool: return style() == "nap" and id == Progress.main_weapon() and loaded() >= 1
static func special(moving: bool) -> bool:  # phát kế của món chính là phát của kiểu đánh
	return style() == "nap" and not moving and loaded() >= 1 or style() == "doi" and moving and orbit() > 0
static func gap() -> float: return float(_q().get("gap", 0.1))

## Ná có thẻ Đà chạy thì chung một vạch: vạch đầy đúng lúc phát to sẵn sàng, không có hai vạch chồng nhau.
static func k() -> float:
	match kind():
		"run": return _sac / float(_q().max) if style() == "nap" else 1.0 if _big else clampf(_run / _run_need(), 0.0, 1.0)
		"still": return clampf(_still / STILL_NEED, 0.0, 1.0)
	return 0.0

static func _run_need() -> float: return float(Traits.def("da_chay").sec) if Traits.on("da_chay") else RUN_NEED

static func reset() -> void: _still = 0.0; _run = 0.0; _big = false; _sac = 0.0

static func step(moving: bool, dt: float) -> void:
	_still = 0.0 if moving else _still + dt
	_run = minf(_run + dt, _run_need()) if moving else maxf(0.0, _run - dt * 4.0)  # khựng một chớp khi đổi hướng thì không mất đà
	if Traits.on("da_chay") and _run >= _run_need(): _big = true
	if style() != "nap": _sac = 0.0
	elif moving: _sac = minf(_sac + dt / maxf(0.05, float(_q().per) * Progress.weapon_cd(Progress.main_weapon())), float(_q().max))

static func rate(id: String, moving: bool) -> float:
	if style() == "doi" and not moving and id == Progress.main_weapon(): return float(_q().still)
	return RUN_RATE if moving and kind() == "run" and id == Progress.main_weapon() else 1.0

## Lấy phần thưởng cho phát đang rời tay ở ô chính, rồi tích lại từ đầu. Ném nặng và Đà chạy không nhân chồng lên nhau.
static func take(id: String, moving: bool) -> Dictionary:
	if not B4x.on("traits") or id != Progress.main_weapon(): return {}
	var o := {}
	if kind() == "still" and not moving and _still >= STILL_NEED: o = {"mult": HEAVY, "pin": PIN, "heavy": true}; _still = 0.0
	if burst(id): _sac -= 1.0; o["style"] = true
	var two := style() == "doi" and moving and _run >= float(_q().sec)
	if _big and Traits.on("da_chay"): o["mult"] = maxf(float(o.get("mult", 1.0)), float(Traits.def("da_chay").mult)); o["dash"] = true; _big = false; _run = 0.0
	if two: o["pair"] = float(_q().k)  # hai viên, mỗi viên nhẹ hơn: nhân vào phần đã có
	return o
