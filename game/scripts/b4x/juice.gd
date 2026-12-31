class_name Juice
extends RefCounted
## Lớp cảm giác đòn. Chiến đấu chỉ gọi các hàm này, không tự vẽ; VFX chỉ sửa ruột các hàm này, không đổi luật.
## Mọi hàm phải im lặng khi B4x.on("juice") tắt hoặc chạy không màn hình.
static func on() -> bool: return B4x.on("juice")
static func ready(_p: Player, _kind: String, _k: float) -> void: pass       # đang tích thế: kind "run" (Ná) hay "still" (Lao), k 0..1; gọi mỗi khung hình
static func shot(_w: World, _id: String, _from: Vector3, _to: Vector3, _strong: bool) -> void: pass  # lúc đạn rời tay
static func hit(_e: Enemy, _id: String, _p: Vector3, _dir: Vector3, _strong: bool, _crit: bool) -> void: pass  # đòn thường trúng
static func stun(_e: Enemy, _sec: float) -> void: pass                       # con này vừa choáng chừng này giây
static func chip(_e: Enemy, _p: Vector3) -> void: pass                      # đánh vào giáp đá: chỉ mẻ
static func rock_break(_e: Enemy) -> void: pass                             # giáp đá vỡ
static func crash(_e: Enemy, _p: Vector3) -> void: pass                     # con húc đâm vào vật cứng
static func skill(_w: World, _sid: String, _p: Vector3, _r: float) -> void: pass  # kỹ năng chạm đất
static func trait_fx(_w: World, _id: String, _p: Vector3) -> void: pass     # thẻ nét vừa phát huy
static func death(_e: Enemy) -> void: pass
