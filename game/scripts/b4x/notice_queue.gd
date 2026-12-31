class_name Notice
extends RefCounted
## Một hàng đợi cho mọi thông báo: im khi đang đánh, mỗi lúc một khối (chủ: UI).
static func say(_kind: String, _title: String, _text: String = "", _icon: String = "info", _prio: int = 1) -> void: pass
