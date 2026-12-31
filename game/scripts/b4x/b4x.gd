class_name B4x
extends RefCounted
## Công tắc của bản làm lại chương 1. Mọi thứ mới đều phải hỏi B4x.on(...) trước: bản lưu cũ (không có rua.cal) luôn nhận false.
const CAL := 2

static func open() -> bool: return bool((Data.b4x.get("on", {}) as Dictionary).get("cal", false))  # lượt chơi MỚI có dùng lịch mới không
static func cal() -> bool: return Progress.mode == "rua" and int(Tribe.d().get("cal", 0)) == CAL  # bản lưu đang chơi thuộc lịch mới
static func on(k: String) -> bool: return cal() and bool((Data.b4x.get("on", {}) as Dictionary).get(k, false))
static func stop() -> int: return int(Data.b4x.get("stop", 0)) if on("story") else 0  # bản thử dừng sau đêm này, 0 = không dừng
static func begin(d: Dictionary) -> void:  # đóng dấu lịch mới lên một bản lưu vừa tạo
	if open(): d.rua["cal"] = CAL; d.rua["story"] = {"flags": {}}; d.rua["traits"] = {"own": [], "on": []}
