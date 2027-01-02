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
static var _go: float = 0.0     # Vệt độc: đã chạy liền chừng này giây
static var _dung: float = 0.0   # khựng chưa tới DUNG giây thì vẫn tính là chạy liền
static var _rai: float = 0.0    # còn chừng này giây nữa thì rải vũng kế
const DUNG := 0.12

static func kind() -> String:
	if not B4x.on("traits"): return ""
	return String({"sling": "run", "spear": "still"}.get(Progress.main_weapon(), ""))

## Kiểu đánh đang dùng của món ở ô chính: "" là gốc. Kiểu đổi CÁCH đánh, sức đánh mỗi giây giữ gần như cũ.
static func style() -> String:
	if not B4x.on("variant"): return ""
	var w := Progress.main_weapon()
	if w == "sling" and kind() != "run": return ""
	return trial if trial != "" and trial in Side.kinds(w) else Side.worn(w)
static func _q() -> Dictionary: return Side.kind(Progress.main_weapon(), style())
static func num(k: String, d: float = 0.0) -> float: return float(_q().get(k, d))  # số của kiểu đang dùng
static func drop() -> bool:  # Vệt độc: tới lượt rải một vũng sau chân (hỏi xong là tính lại từ đầu)
	if style() != "vet" or _go < num("run") or _rai > 0.0: return false
	_rai = num("every"); return true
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
	return style() == "nap" and not moving and loaded() >= 1 or style() == "doi" and moving and orbit() > 0 or style() in ["xau", "quy", "ep"] or style() == "chong" and not moving and _still >= STILL_NEED
static func gap() -> float: return float(_q().get("gap", 0.1))

## Ná có thẻ Đà chạy thì chung một vạch: vạch đầy đúng lúc phát to sẵn sàng, không có hai vạch chồng nhau.
static func k() -> float:
	match kind():
		"run": return _sac / float(_q().max) if style() == "nap" else 1.0 if _big else clampf(_run / _run_need(), 0.0, 1.0)
		"still": return clampf(_still / STILL_NEED, 0.0, 1.0)
	return 0.0

static func _run_need() -> float: return float(Traits.def("da_chay").sec) if Traits.on("da_chay") else RUN_NEED

static func reset() -> void: _still = 0.0; _run = 0.0; _big = false; _sac = 0.0; _go = 0.0; _rai = 0.0; _dung = 0.0

static func step(moving: bool, dt: float) -> void:
	_still = 0.0 if moving else _still + dt
	_run = minf(_run + dt, _run_need()) if moving else maxf(0.0, _run - dt * 4.0)  # khựng một chớp khi đổi hướng thì không mất đà
	if Traits.on("da_chay") and _run >= _run_need(): _big = true
	_dung = 0.0 if moving else _dung + dt; _rai = maxf(0.0, _rai - dt)
	_go = _go + dt if moving else (_go if _dung < DUNG else 0.0)
	if style() != "nap": _sac = 0.0
	elif moving: _sac = minf(_sac + dt / maxf(0.05, float(_q().per) * Progress.weapon_cd(Progress.main_weapon())), float(_q().max))

static func rate(id: String, moving: bool) -> float:
	if style() == "doi" and not moving and id == Progress.main_weapon(): return float(_q().still)
	if style() == "xau" and id == Progress.main_weapon(): return num("rate", 1.0) * (RUN_RATE if moving and kind() == "run" else 1.0)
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
