class_name NoRead
extends RefCounted
## Chế độ thử "không đọc": tắt mọi lời thoại, chữ hướng dẫn, tên, câu mô tả; chỉ giữ số, hình và nhãn nút (chủ: QA).
## Bật: máy bàn thêm "-- khongchu=1"; web thêm ?khongchu=1 vào địa chỉ. khongtieng=1 tắt luôn âm thanh. Không ghi vào bản lưu.
static var _k: Dictionary = {}
static func _has(k: String) -> bool:
	if not _k.has(k):
		var on := OS.get_cmdline_user_args().has(k + "=1")
		if not on and OS.has_feature("web"): on = int(JavaScriptBridge.eval("new URLSearchParams(location.search).get('%s')|0" % k)) == 1
		_k[k] = on
	return _k[k]
static func on() -> bool: return _has("khongchu")
static func mute() -> bool:
	var m := _has("khongtieng")
	if m: AudioServer.set_bus_mute(0, true)  # tắt cả bus chính, mọi tiếng và nhạc; chỉ trong phiên này, cài đặt âm lượng trong bản lưu giữ nguyên
	return m
static func force(k: String, v: bool) -> void: _k[k] = v  # cho test
static func reset() -> void: _k.clear()  # cho test: đọc lại từ dòng lệnh / địa chỉ web
static func t(s: String) -> String: return "" if on() else s  # bọc mọi câu chữ không thiết yếu của ba ngày đầu
