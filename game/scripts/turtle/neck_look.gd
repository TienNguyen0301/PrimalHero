class_name NeckLook
extends SkeletonModifier3D
## Quay cổ và đầu Cụ Rùa về phía đang nhìn, cộng thêm vào hoạt ảnh.
var want: float = 0.0
var _now: float = 0.0
func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null: return
	_now = lerpf(_now, want, 0.05)
	for b: String in ["Neck", "Head"]:
		var i := sk.find_bone(b)
		if i >= 0:
			var g := sk.get_bone_global_pose(i); g.basis = Basis(Vector3.UP, _now * 0.5) * g.basis; sk.set_bone_global_pose(i, g)
