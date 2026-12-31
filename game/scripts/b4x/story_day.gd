class_name StoryDay
extends Node3D
## Diễn chuyện của một ngày trên đất săn theo data/story.json (chủ: Level). Con của hunt nên hết ngày là mất theo.
var tw: TurtleWorld
var idx: int = 0
func now() -> Dictionary: return {}
func aim() -> Dictionary: return {}  # chỗ mũi tên chỉ, cùng dạng TurtleGuide.pick()
func on_strong_hit(_p: Vector3, _r: float) -> void: pass  # đòn mạnh chạm đất hay tường
