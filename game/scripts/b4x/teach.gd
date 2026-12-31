class_name Teach
extends Node3D
## Dạy cơ chế bằng cảnh trong thế giới: thấy vấn đề → thử → nhận công cụ → dùng → thấy kết quả. Không chữ (chủ: Visual Tutorial).
var tw: TurtleWorld
func setup(t: TurtleWorld) -> void: tw = t; name = "teach"

## Vừa dựng xong công trình hay vừa có lao ("bench", "fence", "store", "spear"): diễn ngay tại chỗ, không mở màn che game.
func made(_id: String) -> void: pass
