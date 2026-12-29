class_name HuntPoi
extends Node3D
## Khung mục tiêu của ngày trên bản đồ săn (dấu chân, mạch, đầu đàn, rương). Mọi công tắc trong poi.json đang tắt nên plan() luôn trả {}; nội dung thuộc B4.3.2.3 và .4.
signal done(kind: String, id: String)  # xong một mục tiêu, phát đúng một lần
var tw: TurtleWorld
var q: Dictionary = {}

## {} hoặc {"kind": trail|chest|vein|alpha, "id", "pos": [x, z], "guards": [...], "icon"}. Hàm thuần: xem trước ở màn chọn đường phải ra đúng như lúc xuống đất.
static func plan(_def: Dictionary, _day: int, _route: String) -> Dictionary: return {}
func setup(world: TurtleWorld, _b: TurtleZones, plan_: Dictionary) -> void: tw = world; q = plan_
func tick(_dt: float, _hero: Vector3) -> void: pass
func targets() -> Array: return []  # [{"p": Vector3, "icon": String, "done": bool}] cho mũi tên chỉ đường và test
func on_board(_carried: bool) -> void: pass  # lên lưng; carried = bị chim cõng về (trễ, gục): không nhận thú
func on_late() -> void: pass
