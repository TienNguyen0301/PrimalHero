class_name Dress
extends RefCounted
## Mặc đồ và skin lên model hero. Model trang bị dựng sẵn đúng chỗ trên người lúc đứng yên, ở đây chỉ gắn vào xương.
const BONE := {"hat": ["Head"], "body": ["Spine2"], "boots": ["LeftLeg", "RightLeg"], "neck": ["Spine2"]}
## Đồ đo theo người Róc. Hero khác: đưa món về đúng xương của họ rồi co giãn [cỡ, dời] cho vừa.
const FIT := {
	"bup": {"hat": [Vector3(1, 1, 1), Vector3.ZERO], "body": [Vector3(0.8, 0.8, 0.8), Vector3.ZERO], "boots": [Vector3(0.95, 0.95, 0.95), Vector3.ZERO], "neck": [Vector3(0.8, 0.8, 0.8), Vector3.ZERO]},
	"meo": {"hat": [Vector3(1, 1, 1), Vector3.ZERO], "body": [Vector3(0.85, 0.85, 0.85), Vector3.ZERO], "boots": [Vector3(0.95, 0.95, 0.95), Vector3.ZERO], "neck": [Vector3(0.85, 0.85, 0.85), Vector3.ZERO]},
	"veo": {"hat": [Vector3(1, 1, 1), Vector3.ZERO], "body": [Vector3(0.75, 0.75, 0.75), Vector3.ZERO], "boots": [Vector3(0.9, 0.95, 0.9), Vector3(0, -0.02, 0)], "neck": [Vector3(0.75, 0.75, 0.75), Vector3.ZERO]},
	"gam": {"hat": [Vector3(1.12, 1.12, 1.12), Vector3(0, 0.05, 0)], "body": [Vector3(1.5, 1.4, 1.5), Vector3.ZERO], "boots": [Vector3(1.4, 1.2, 1.4), Vector3(0, 0.06, 0)], "neck": [Vector3(1.5, 1.4, 1.5), Vector3.ZERO]}}
const ROC := {"Head": Vector3(0.03, 1.32, 0), "Spine2": Vector3(0, 1.04, 0), "LeftLeg": Vector3(0.15, 0.40, 0.01), "RightLeg": Vector3(-0.15, 0.40, 0.01)}  # chỗ các xương của Róc lúc đứng yên
const FOOT := Vector3(0.16, 0.26, -0.005)

static func key() -> String: return "%s|%s" % [Progress.s.skin, ",".join(ids().map(func(q: String) -> String: return Data.gear_item(q).model))]
static func ids() -> Array: return Data.gear.slots.keys().map(func(q: String) -> String: return Progress.worn(q)).filter(func(q: String) -> bool: return q != "")

static func gear(model: Node3D, list: Array, mats: Array[ShaderMaterial], h: String = "roc") -> Array[Node]:
	var out: Array[Node] = []; var sk: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]; var rel := Transform3D.IDENTITY; var n: Node = sk
	while n != model: rel = (n as Node3D).transform * rel; n = n.get_parent()
	if h == "roc": _bare(sk, list.any(func(q: String) -> bool: return Data.gear_item(q).slot == "body"))
	for id: String in list:
		var d: Dictionary = Data.gear_item(id)
		for b: String in BONE[d.slot]:
			var i := sk.find_bone(b)
			if i < 0: continue
			var a := BoneAttachment3D.new(); sk.add_child(a); a.bone_name = b; var o: Node3D = Data.model("gear", d.model).instantiate(); a.add_child(o); var t := Transform3D.IDENTITY
			if d.slot == "boots": t = Transform3D(Basis.from_scale(Vector3(-1 if b.begins_with("R") else 1, 1, 1)), Vector3(-FOOT.x if b.begins_with("R") else FOOT.x, FOOT.y, FOOT.z))
			if FIT.has(h): var f: Array = FIT[h][d.slot]; var c: Vector3 = (rel * sk.get_bone_global_rest(i)).origin; t = Transform3D(Basis.from_scale(f[0]), c + f[1] * Vector3(-1 if b.begins_with("R") else 1, 1, 1)) * Transform3D(Basis.IDENTITY, -ROC[b]) * t
			o.transform = (rel * sk.get_bone_global_rest(i)).affine_inverse() * t; mats.append_array(Toon.calm(Toon.apply(o, true, 0.9))); out.append(a)
	return out

## Mặc giáp thì cất miếng vai gắn liền trên người (nó đâm xuyên giáp), cởi ra thì trả lại lưới gốc.
static var _cut: Dictionary = {}
static func _bare(sk: Skeleton3D, on: bool) -> void:
	for c in sk.get_children():
		var mi := c as MeshInstance3D
		if mi == null or mi.skin == null: continue
		if not mi.has_meta("full"): mi.set_meta("full", mi.mesh)
		var full: Mesh = mi.get_meta("full")
		if on and not _cut.has(full): _cut[full] = _no_pad(sk, mi, full)
		var want: Mesh = _cut[full] if on else full
		if mi.mesh != want:
			var mat := mi.get_surface_override_material(0); mi.mesh = want; mi.set_surface_override_material(0, mat)

static func _no_pad(sk: Skeleton3D, mi: MeshInstance3D, full: Mesh) -> Mesh:
	var a := full.surface_get_arrays(0); var vx: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var bn: PackedInt32Array = a[Mesh.ARRAY_BONES]; var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]; var src: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var nv := vx.size(); var k := bn.size() / nv
	var key := {}; var par := PackedInt32Array(); par.resize(nv)  # gom tam giác thành từng mảnh rời theo vị trí đỉnh
	for i in nv:
		var q := vx[i].snapped(Vector3.ONE * 0.0002); par[i] = key.get_or_add(q, i)
	var root := func(i: int) -> int:
		while par[i] != i: par[i] = par[par[i]]; i = par[i]
		return i
	for i in range(0, src.size(), 3):
		var r: int = root.call(src[i]); par[root.call(src[i + 1])] = r; par[root.call(src[i + 2])] = r
	var bad := {}; var hi := {}; var bb := full.get_aabb()
	for i in nv:
		var best := i * k
		for j in k:
			if w[i * k + j] > w[best]: best = i * k + j
		var n := String(mi.skin.get_bind_name(bn[best])); if n == "": n = sk.get_bone_name(mi.skin.get_bind_bone(bn[best]))
		var r: int = root.call(i); hi[r] = maxf(hi.get(r, -INF), vx[i].y)
		if n != "RightShoulder" and n != "RightArm": bad[r] = true
	var ix := PackedInt32Array(); var lim := bb.position.y + bb.size.y * 0.70  # miếng vai nhô quá 70% chiều cao, cánh tay thì không
	for i in range(0, src.size(), 3):
		var r: int = root.call(src[i])
		if bad.has(r) or hi[r] < lim: ix.append(src[i]); ix.append(src[i + 1]); ix.append(src[i + 2])
	a[Mesh.ARRAY_INDEX] = ix; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if k == 8 else 0); m.surface_set_material(0, full.surface_get_material(0)); return m

static func skin(mats: Array[ShaderMaterial], id: String, base: Array) -> void:  # base: [tex, glow] gốc
	for m in mats:
		m.set_shader_parameter("tex", base[0] if id == "base" else load("res://assets/models/heroes/skins/roc_%s_albedo.jpg" % id)); m.set_shader_parameter("glow", base[1] if id == "base" else load("res://assets/models/heroes/skins/roc_%s_glow.jpg" % id))
