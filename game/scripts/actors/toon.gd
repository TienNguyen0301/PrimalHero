class_name Toon
extends RefCounted
## Đổi vật liệu GLB sang shader toon chung; vật tĩnh dùng chung vật liệu để gộp lượt vẽ, sinh vật có bản riêng để chớp trắng.
static var _shared: Dictionary = {}
static var _shader: Shader = preload("res://assets/shaders/toon.gdshader")

static func make(src: BaseMaterial3D, glow_k: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _shader
	if src:
		m.set_shader_parameter("tex", src.albedo_texture)
		if src.emission_enabled and src.emission_texture:
			m.set_shader_parameter("glow", src.emission_texture)
	m.set_shader_parameter("glow_k", glow_k)
	return m

static func calm(mats: Array[ShaderMaterial], k: float = 1.0) -> Array[ShaderMaterial]:  # hạ sáng cho hero, đồ mặc, thú cưỡi: đứng dưới nắng vẫn đúng màu da thuộc, xương, lông như bản vẽ
	for m in mats: m.set_shader_parameter("out_k", Vector3(0.90, 0.87, 0.85) * k)
	return mats

static func meshes(n: Node, out: Array[MeshInstance3D] = []) -> Array[MeshInstance3D]:
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		meshes(c, out)
	return out

static func apply(root: Node, unique: bool = false, glow_k: float = 0.7, shadow: bool = true, k: Color = Color.WHITE) -> Array[ShaderMaterial]:  # k: nhân màu, vật liệu dùng chung theo từng k
	var mats: Array[ShaderMaterial] = []
	for mi in meshes(root):
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i) as BaseMaterial3D
			var m: ShaderMaterial
			if unique:
				m = make(src, glow_k)
			else:
				var id: Variant = src.get_instance_id() if src else 0
				if k != Color.WHITE: id = [id, k]
				if not _shared.has(id):
					_shared[id] = make(src, glow_k); _shared[id].set_shader_parameter("out_k", Vector3(k.r, k.g, k.b))
				m = _shared[id]
			mi.set_surface_override_material(i, m); mats.append(m)
	return mats

static func anim(root: Node) -> AnimationPlayer:
	var a := root.find_children("*", "AnimationPlayer", true, false)
	return a[0] if a.size() > 0 else null

static func loops(ap: AnimationPlayer, names: Array[String]) -> void:
	for n in names:
		if ap and ap.has_animation(n):
			ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR
