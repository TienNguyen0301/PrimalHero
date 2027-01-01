## Phương pháp 1: lửa thuần shader nhiễu, không ảnh vẽ sẵn (bản đầu, giữ làm mốc so).
static func make(parent: Node3D, p: Vector3) -> Node3D:
	var f := FxFire.make(parent, p, 2.1); return f
