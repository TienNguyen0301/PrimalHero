class_name HudGate
extends RefCounted
## HUD mọc dần (chủ: UI). Ba ngày đầu, và mọi ngày có chuyện của chương 1, chỉ hiện thứ người chơi đã chạm tới; qua ba ngày, hoặc công tắc tắt, thì y như cũ.
## Cờ "ui:*" nằm trong rua.flags, xuống đĩa cùng mốc sáng: mở lại game không mất nút nào đã mọc.
const DAYS := 3

static func young() -> bool: return B4x.on("hud") and Tribe.stage() == 1 and (Tribe.day() <= DAYS or Story.has())
static func first() -> bool: return young() and Tribe.day() == 1  # ngày 1 bản mới: màn gần như trống, chỉ chuyện của hôm nay
static func lite() -> bool: return young() and bool(Story.rule("lite", Tribe.day() == 1))  # ngày chuyện kiểu mới (1 tới 3): không đồng hồ cho tới lúc gấp, không bản đồ, không chuông
static func seen(k: String) -> bool: return Tribe.d().flags.has("ui:" + k)
static func see(k: String) -> void: Tribe.d().flags["ui:" + k] = true
static func spear() -> bool: return Progress.s.weapons.has("spear")
static func armed() -> bool: return Progress.main_weapon() == "spear"  # đang cầm lao trên tay: có mà cất đi thì cũng như chưa có
static func built() -> bool: return Data.buildings.items.keys().any(func(id: String) -> bool: return Tribe.lv(id) > 0)
static func tab(n: String) -> bool:  # tab ở thanh dưới; các lối khác ngoài Cài đặt ẩn suốt ba ngày
	if not young(): return true
	if first(): return false  # ngày 1 không có thanh đáy: không Bản đồ, không màn có thứ chưa xây được
	if lite() and n != "hero": return false  # không mở nơi chưa tới, không mở màn có thứ chưa xây được
	match n:
		"hero": return spear() and (seen("lao") or Tribe.day() > 2)
		"journey": return seen("map") or Tribe.day() > 1 or not B4x.on("journey")
		"village": return built()
	return false
static func res(i: int) -> bool: return not young() or i >= 2 and seen("res%d" % i)  # 0 Vỏ Sò, 1 Ngọc, 2 gỗ, 3 đá
static func slots() -> bool: return not young() or spear()  # ba ô vũ khí quanh vòng kỹ năng hiện khi có món thứ hai
