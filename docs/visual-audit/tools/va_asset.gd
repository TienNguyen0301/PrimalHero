extends Node
## Audit hình ảnh: render từng model bằng đúng shader và ánh sáng của game. phan=model|nguoi|nha|dong|hang out=<thư mục> [loc=<tiền tố>]
## Góc g = góc máy gameplay (chúc 42 độ), q = 3/4, f = trước, s = bên, b = sau.
const GOC := {"g": [42.0, 35.0], "q": [12.0, 35.0], "f": [5.0, 0.0], "s": [5.0, 90.0], "b": [12.0, 215.0]}
var a := {}
var v: SubViewport
var cam: Camera3D
var piv: Node3D
var meta := {}
func _ready() -> void:
	for q in OS.get_cmdline_user_args(): var k := q.split("="); a[k[0]] = k[1]
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://va.json"); Progress.s = SaveStore.fresh(); DirAccess.make_dir_recursive_absolute(a.out)
	v = SubViewport.new(); v.own_world_3d = true; v.transparent_bg = true; v.msaa_3d = Viewport.MSAA_4X; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(v)
	var we := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0, 0, 0, 0); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color("#b9c9d8"); e.ambient_light_energy = 0.42; we.environment = e; v.add_child(we)
	var li := DirectionalLight3D.new(); li.rotation_degrees = Vector3(-52, -38, 0); li.light_color = Color("#fff0d6"); li.light_energy = 1.12; v.add_child(li)
	cam = Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.far = 400.0; v.add_child(cam); cam.current = true; piv = Node3D.new(); v.add_child(piv)
	await call("_" + String(a.phan)); var f := FileAccess.open("%s/meta_%s.json" % [a.out, a.phan], FileAccess.WRITE); f.store_string(JSON.stringify(meta, " ")); f.close(); print("XONG ", a.phan, " ", meta.size()); get_tree().quit()
func _clear() -> void:
	for c in piv.get_children(): c.queue_free()
	await get_tree().process_frame
func _box(n: Node3D) -> AABB:
	var o := AABB(); var dau := true
	for m in Toon.meshes(n):
		if not m.is_visible_in_tree() or m.mesh == null: continue
		var b: AABB = (piv.global_transform.affine_inverse() * m.global_transform) * m.mesh.get_aabb()
		if m.skin != null and m.get_parent() is Skeleton3D: b = (piv.global_transform.affine_inverse() * (m.get_parent() as Node3D).global_transform) * _skin_box(m)
		o = b if dau else o.merge(b); dau = false
	return o
func _skin_box(m: MeshInstance3D) -> AABB:  # hộp theo tư thế nghỉ; lưới có da thì gốc toạ độ theo khung xương
	return m.mesh.get_aabb()
func _ban(ten: String, goc: String, b: AABB, w: int = 512, h: int = 512, k: float = 1.12) -> void:
	v.size = Vector2i(w, h); var g: Array = GOC[goc]; var c := b.get_center(); var r := maxf(b.size.length(), 0.05)
	cam.rotation_degrees = Vector3(-g[0], g[1], 0); cam.position = c + cam.transform.basis.z * (r * 2.0 + 5.0); cam.near = 0.05; cam.far = r * 4.0 + 20.0
	var mi := Vector2(1e9, 1e9); var ma := -mi
	for i in 8: var p := cam.transform.affine_inverse() * b.get_endpoint(i); mi = mi.min(Vector2(p.x, p.y)); ma = ma.max(Vector2(p.x, p.y))
	var s := ma - mi; cam.position += cam.transform.basis.x * (mi.x + ma.x) * 0.5 + cam.transform.basis.y * (mi.y + ma.y) * 0.5; cam.size = maxf(s.y, s.x * h / float(w)) * k
	for i in 2: await get_tree().process_frame
	await RenderingServer.frame_post_draw; v.get_texture().get_image().save_png("%s/%s_%s.png" % [a.out, ten, goc])
func _info(n: Node3D, b: AABB) -> Dictionary:
	var t := 0; var tex := []; var ap := Toon.anim(n); var an := {}
	for m in Toon.meshes(n):
		for i in m.mesh.get_surface_count():
			var ar := m.mesh.surface_get_arrays(i); t += (ar[Mesh.ARRAY_INDEX].size() if ar[Mesh.ARRAY_INDEX] else ar[Mesh.ARRAY_VERTEX].size()) / 3
			var mt := m.mesh.surface_get_material(i) as BaseMaterial3D
			if mt and mt.albedo_texture: tex.append("%dx%d" % [mt.albedo_texture.get_width(), mt.albedo_texture.get_height()])
			elif mt: tex.append("khong anh")
	if ap: for q in ap.get_animation_list(): an[String(q)] = snappedf(ap.get_animation(q).length, 0.01)
	return {"size": [snappedf(b.size.x, 0.01), snappedf(b.size.y, 0.01), snappedf(b.size.z, 0.01)], "tris": t, "tex": tex, "anim": an}
func _pose(n: Node3D) -> void:
	var ap := Toon.anim(n)
	if ap: for k: String in ["Idle", "idle"]: if ap.has_animation(k): ap.play(k); ap.seek(0.2, true); ap.pause(); break
func _model() -> void:
	for kind: String in ["weapons", "gear", "creatures", "heroes", "env"]:
		for f in ResourceLoader.list_directory("res://assets/models/" + kind):
			if not f.ends_with(".glb"): continue
			var id := f.get_basename()
			if a.has("loc") and not id.begins_with(a.loc): continue
			await _clear(); var n: Node3D = (load("res://assets/models/%s/%s" % [kind, f]) as PackedScene).instantiate(); piv.add_child(n); var mt: Dictionary
			mt = _info(n, _box(n)); var ms := Toon.apply(n, true, 0.9)
			if kind in ["weapons", "gear", "heroes"] or id.begins_with("mount"): Toon.calm(ms)
			_pose(n); await get_tree().process_frame; var b := _box(n); mt["kind"] = kind; meta[id] = mt
			for g: String in (GOC.keys() if kind in ["creatures", "heroes", "gear"] else ["g", "q", "f", "b"]): await _ban(id, g, b)
			Data.trim()
func _bo(skin: String, gear: Dictionary, wp: String, lv: int, h: String = "roc") -> Node3D:
	Progress.s.gear = gear; Progress.s.skin = skin
	if wp != "": Progress.s.weapons = {wp: lv}; Progress.s.load = {"stone": wp, "b1": "", "b2": ""}; Progress._fit()
	var m: Node3D = Data.model("heroes", "hero_" + h).instantiate(); piv.add_child(m); var mats := Toon.calm(Toon.apply(m, true)); var base := [mats[0].get_shader_parameter("tex"), mats[0].get_shader_parameter("glow")]; var own: Array[ShaderMaterial] = mats.duplicate()
	Dress.gear(m, Dress.ids() if not gear.is_empty() else [], mats, h)
	if h == "roc": Dress.skin(own, skin, base)
	var ap := Toon.anim(m); ap.play("Idle"); ap.seek(0.2, true); return m
func _nguoi() -> void:
	var bx := AABB(Vector3(-1.0, -0.05, -0.9), Vector3(2.0, 2.3, 1.8))
	for t in range(1, 9):
		for g: String in ["f", "q", "b", "g"]: await _clear(); _bo("base", {"hat": t * 10 - 4, "body": t * 10 - 4, "boots": t * 10 - 4, "neck": t * 10 - 4}, "", 0); await get_tree().process_frame; await _ban("mac_bo_%d" % t, g, bx, 384, 448, 1.0)
	for id: String in Data.skins.items: await _clear(); _bo(id, {}, "", 0); await _ban("skin_" + id, "q", bx, 384, 448, 1.0); await _ban("skin_" + id, "f", bx, 384, 448, 1.0)
	for h: String in Data.HEROES: await _clear(); _bo("base", {"hat": 6, "body": 6, "boots": 6, "neck": 6}, "", 0, h); await _ban("mac_hero_" + h, "q", AABB(Vector3(-1.2, -0.05, -0.9), Vector3(2.4, 2.9, 1.8)), 384, 448, 1.0)
	for w: String in Data.weapons.fam_order:
		for t in range(1, 9):
			await _clear(); var m := _bo("base", {}, w, t * 10 - 4); var held := Held.rig(m); held.carry(Progress.s.equipped.slice(0, 1)); held.demo = 0.0
			for i in 4: await get_tree().process_frame
			await _ban("cam_%s_%d" % [w, t], "q", bx, 384, 448, 1.0); held.demo = 1.7; for i in 16: await get_tree().process_frame
			await _ban("gio_%s_%d" % [w, t], "q", bx, 384, 448, 1.0)
	meta["ok"] = 1
func _nha() -> void:
	for id: String in Data.buildings.items:
		var b := AABB()
		for l in [5, 1, 2, 3, 4]:
			await _clear(); var n := TurtleZones.house(piv, id, l, Vector3.ZERO, 0.0); await get_tree().process_frame; var q := _box(n); b = q if l == 5 else b; meta["%s_%d" % [id, l]] = {"size": [snappedf(q.size.x, 0.01), snappedf(q.size.y, 0.01), snappedf(q.size.z, 0.01)], "model": Tribe.bld(id).models[l - 1]}
			await _ban("nha_%s_%d" % [id, l], "g", b, 448, 448, 1.05)
func _hang() -> void:  # cỡ thật trong trận, đứng cạnh Róc
	var ds: Array = [["_roc", "", 1.0]]; for k: String in Data.enemies.items: ds.append([k, Data.enemies.items[k].model, float(Data.enemies.items[k].get("scale", 1.0))])
	for q: Array in ds:
		await _clear(); var n: Node3D
		if q[0] == "_roc": n = _bo("base", {}, "", 0)
		else: n = Data.model("creatures", q[1]).instantiate(); piv.add_child(n); Toon.apply(n, true, 0.9); n.scale = Vector3.ONE * q[2]; _pose(n)
		await get_tree().process_frame; var b := _box(n); meta[q[0]] = {"h": snappedf(b.size.y, 0.01), "w": snappedf(b.size.x, 0.01), "l": snappedf(b.size.z, 0.01)}
		var big := b.size.length() > 6.0; await _ban("co_" + q[0], "g", AABB(Vector3(-4.0, 0, -4.0), Vector3(8, 6.4, 8)) if big else AABB(Vector3(-2, 0, -2), Vector3(4, 3.2, 4)), 512, 512, 1.0)
func _dong() -> void:  # dải hoạt ảnh: mỗi clip 6 khung
	for f in ResourceLoader.list_directory("res://assets/models/creatures"):
		if not f.ends_with(".glb"): continue
		var id := f.get_basename(); if a.has("loc") and not id.begins_with(a.loc): continue
		await _clear(); var n: Node3D = (load("res://assets/models/creatures/" + f) as PackedScene).instantiate(); piv.add_child(n); Toon.apply(n, true, 0.9); var ap := Toon.anim(n)
		if ap == null: meta[id] = []; continue
		_pose(n); await get_tree().process_frame; var b := _box(n).grow(_box(n).size.length() * 0.10); var l := []
		for k in ap.get_animation_list():
			if k == "RESET": continue
			l.append(String(k)); ap.play(k); ap.pause()
			for i in 6: ap.seek(ap.get_animation(k).length * (i + 0.5) / 6.0, true); await _ban("dong_%s-%s_%d" % [id, String(k).replace("/", "."), i], "g", b, 224, 224, 1.0)
		meta[id] = l; Data.trim()
