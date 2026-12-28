class_name SitPose
extends SkeletonModifier3D
## Dáng ngồi cưỡi: bẻ hai đùi ra trước và sang bên, gập gối ôm bụng thú, thân hơi ngả theo nhịp chạy. Tay vẫn theo hoạt ảnh nên ném bình thường.
const LEG := [["LeftUpLeg", "LeftLeg", "LeftFoot", 1.0], ["RightUpLeg", "RightLeg", "RightFoot", -1.0]]
var lean: float = 0.0
var drop: float = 0.0  # hông đứng cao hơn yên bấy nhiêu, theo đơn vị của model
var _b: Array = []
var _hip: int = -1
var _spine: int = -1

static func put(model: Node3D) -> SitPose:
	var sk: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]; var s := SitPose.new(); s.active = false; sk.add_child(s); var rel := Transform3D.IDENTITY; var n: Node = sk
	while n != model: rel = (n as Node3D).transform * rel; n = n.get_parent()
	for q: Array in LEG: s._b.append([sk.find_bone(q[0]), sk.find_bone(q[1]), sk.find_bone(q[2]), q[3]])
	s._hip = sk.find_bone("Hips"); s._spine = sk.find_bone("Spine"); s._rel = rel.basis.inverse()
	var up: Vector3 = (rel * sk.get_bone_global_rest(s._b[0][0])).origin; s.drop = up.y - 0.10; return s
var _rel: Basis

func _aim(sk: Skeleton3D, b: int, c: int, dir: Vector3) -> void:  # quay xương b cho khớp con c nằm theo hướng dir (hướng trong model)
	if b < 0 or c < 0: return
	var g := sk.get_bone_global_pose(b); var now := (sk.get_bone_global_pose(c).origin - g.origin).normalized(); var to := (_rel * dir).normalized(); var ax := now.cross(to)
	if ax.length() < 0.0001: return
	g.basis = Basis(ax.normalized(), now.angle_to(to)) * g.basis; sk.set_bone_global_pose(b, g)

func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null: return
	if _spine >= 0 and lean > 0.001:
		var g := sk.get_bone_global_pose(_spine); g.basis = Basis((_rel * Vector3.RIGHT).normalized(), lean) * g.basis; sk.set_bone_global_pose(_spine, g)
	for q: Array in _b:
		_aim(sk, q[0], q[1], Vector3(0.80 * float(q[3]), -0.34, 0.62)); _aim(sk, q[1], q[2], Vector3(0.10 * float(q[3]), -1.0, -0.22 - lean * 0.6))
