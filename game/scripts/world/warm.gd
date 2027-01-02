class_name Warm
extends RefCounted
## Làm nóng trước lúc màn hình còn đen: hiện mỗi loại hiệu ứng một lần dưới mặt đất để trình duyệt dịch xong shader, nạp sẵn model sắp dùng.
## Không có bước này thì lần đầu mỗi thứ xuất hiện giữa trận, game đứng 0,2 tới vài giây.
static var _fx: bool = false
static var _keep: Array = []  # giữ shader suốt phiên: thả ra là lần sau trình duyệt phải dịch lại từ đầu

static func models(kinds: Array) -> void:  # nạp model quái sắp gặp, giữ trong Data tới sáng hôm sau
	for k: Variant in kinds:
		var d: Dictionary = Data.enemies.items.get(k, {})
		if d.has("model"): Data.model("creatures", d.model)

static func reveal(w: Node, k0: float = 0.80, k1: float = 0.90) -> void:  # cảnh đã dựng nhưng chưa vẽ: mỗi khung hình cho hiện thêm sáu kiểu vật liệu
	if DisplayServer.get_name() == "headless": return
	var g: Dictionary = {}
	for o: GeometryInstance3D in w.find_children("*", "GeometryInstance3D", true, false):
		if o.layers == 0 or not o.is_visible_in_tree(): continue
		var m: Material = o.material_override
		if m == null and o is MeshInstance3D and o.mesh and o.mesh.get_surface_count() > 0: m = o.get_active_material(0)
		var k := "%s|%s|%s" % [o.get_class(), (m as ShaderMaterial).shader.get_rid() if m is ShaderMaterial and m.shader else ("std" if m else "none"), o is MeshInstance3D and o.skin != null]
		if not g.has(k): g[k] = []
		g[k].append([o, o.layers]); o.layers = 0
	var i := 0
	for k: String in g:
		for q: Array in g[k]:
			if is_instance_valid(q[0]): q[0].layers = q[1]
		i += 1; WaitScreen.at(lerpf(k0, k1, float(i) / g.size()))
		if i % 6 == 0 or i == g.size(): await w.get_tree().process_frame

static func effects(w: World) -> void:  # mỗi lần mở game chỉ cần một lượt
	if _fx or DisplayServer.get_name() == "headless": return
	_fx = true; Flip.busy = true; var v := w.vfx; var p := w.player.global_position + Vector3.DOWN * 5.0; var bin := Node3D.new(); w.add_child(bin); bin.global_position = p
	var t := Telegraph.new(); bin.add_child(t)
	var c := Cloud.new(); c.world = w; c.r = 1.0; c.set_physics_process(false); bin.add_child(c); c.global_position = p
	var hb := EnemyBar.new(); bin.add_child(hb); hb.setup(Health.new(), false); hb._q.visible = true; hb.set_status(true, true)
	var sh: Array = [Site.cut_shader(), TurtleZones._glow_sh()]
	for n: String in ["toon", "toon_fade", "ground", "rua_ground", "rua_river", "rua_pad"] + (["frost", "frost_ground", "frost_puff"] if B4x.on("story") else []): sh.append(load("res://assets/shaders/%s.gdshader" % n))
	_keep = sh
	if B4x.on("vfx2"): sh.append_array([FxFire.sh("min_dau"), FxFire.sh("min_dom")])
	if B4x.on("side") and B4x.cal(): sh.append(LightVault.sh())
	for s: Shader in sh: var m := ShaderMaterial.new(); m.shader = s; _put(bin, m)
	_put(bin, Carry.mat()); _put(bin, Spirit.mat())
	var pk := Pickup.new(); pk.world = w; bin.add_child(pk); pk._spr.texture = Data.icon("wood"); pk.set_process(false)
	var ic := Sprite3D.new(); ic.texture = Data.icon("wood"); ic.render_priority = 3; ic.rotation_degrees.x = -90; bin.add_child(ic)
	for bb: bool in [true, false]:
		var l := Label3D.new(); l.font = UiKit.bold; l.text = "0123456789!m"; l.outline_size = 16; l.rotation_degrees.x = -90; l.no_depth_test = bb; l.billboard = BaseMaterial3D.BILLBOARD_ENABLED if bb else BaseMaterial3D.BILLBOARD_DISABLED; bin.add_child(l)
	for id: String in Progress.s.equipped: var o: Node3D = Data.model("weapons", Progress.weapon_shot(id)).instantiate(); bin.add_child(o); Toon.apply(o, false, 0.9)
	var lamp := OmniLight3D.new(); lamp.omni_range = 9.0; lamp.light_energy = 0.01; bin.add_child(lamp); var others := w.find_children("*", "OmniLight3D", true, false).filter(func(o: OmniLight3D) -> bool: return o.visible and o != lamp)
	for lit: bool in [true, false]:  # vật ở gần đèn và vật không có đèn là hai bản shader khác nhau
		lamp.visible = lit
		for o: OmniLight3D in others: o.visible = lit
		t.circle(p, 1.0, 9.0); t.position.y = p.y
		if WaitScreen.now: await reveal(bin, 0.90 if lit else 0.96, 0.93 if lit else 0.97)
		var acts: Array[Callable] = [func() -> void: v.play("hit", p, 1.0, true), func() -> void: v.play("dust", p, 1.0), func() -> void: v.quake(p, 1.0), func() -> void: v.explosion(p, 1.0), func() -> void: v.reaction(p, 1.0), func() -> void: v.frost(p, 1.0), func() -> void: v.toxic(p, 1.0), func() -> void: v.splash(p, 1.0), func() -> void: v.flash(p, 1.0, Color.WHITE), func() -> void: v.sparks(p, Color.WHITE, 3, 1.0), func() -> void: v.trail(p, p + Vector3.ONE, Color.WHITE, 0.1), func() -> void: v.ember(p), func() -> void: v.number(p, 1, Color.WHITE), func() -> void: v._ball(p, 1.0, Color.WHITE, Color.GRAY, 0.2)]
		for f in acts:
			f.call()
			if WaitScreen.now and acts.find(f) % 6 == 5: await w.get_tree().process_frame
		if Juice.on():  # dấu thẻ (ảnh không che), vết đất, thế đang tích, vòng choáng, lao cắm
			var fx := FxLayer.of(w); fx.trait_mark("dung_vung", p); fx.scar(p, 1.0, Color.WHITE, 5.0, 0.3); fx.warm(p); fx.ready_fx().feed(w.player, "run", 1.0); fx.stick(p, Vector3.BACK, Progress.weapon_shot("spear"), 0.3, 0.3, false); fx.dust(p, Vector3.ZERO, 0.5, 0.5, Color.WHITE)
			var sm := MultiMeshInstance3D.new(); sm.multimesh = MultiMesh.new(); sm.multimesh.transform_format = MultiMesh.TRANSFORM_3D; sm.multimesh.use_colors = true; sm.multimesh.mesh = FxStun.star_mesh(v._gm.mesh.surface_get_material(0)); sm.multimesh.instance_count = 1; bin.add_child(sm)
			var tex := GradientTexture2D.new()
			for m: StandardMaterial3D in [TeachFx.mat(Color.WHITE), TeachFx.mat(Color.WHITE, tex)] if B4x.on("story") else []:  # bóng mờ và dấu trên đất của các cảnh dạy
				if m.albedo_texture: m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_ALWAYS
				var o := MeshInstance3D.new(); o.mesh = BoxMesh.new(); o.material_override = m; bin.add_child(o)
			if B4x.on("story"):  # khe tường sáng, dấu chân: phẳng màu, không bóng, không trong suốt
				var flat := StandardMaterial3D.new(); flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _put(bin, flat)
			fx.position.y = -5.0; for q: Sprite3D in fx._marks: q.global_position = p
		v.number(p, 123, Color.WHITE)
		for i in 3: await w.get_tree().process_frame
		if not is_instance_valid(w): Flip.busy = false; return
	if B4x.on("vfx2"):  # khói và vật lửa chưa nằm trong các lượt trên; xong thì bỏ kho đã vẽ thử, trận sẽ mở kho mới
		FxSheet.of(w).puff("khoi", p, Vector3.ZERO, 1.0, 0.1); FxBonfire.make(bin, p)
		var ff := FxFine.of(w); ff.burst(p, 1.0); ff.charge(p, 1.0, 0.2); ff.crown(p, 1.0); ff.tail(p, Vector3.UP * 2.0, 1.0); ff.zone(p, 1.0, 0.2); ff.shock(p, 1.0); ff.crack(p, 1.0); ff.dust(p, 0.5, 2, 1.0, 0.5)  # bộ hạt mịn: mỗi shader min_* một lượt
		for i in 3: await w.get_tree().process_frame
		if not is_instance_valid(w): Flip.busy = false; return
		for n: String in ["fx_sheet", "fx_blast", "fx_impact", "fx_fine"]:
			if w.has_meta(n): (w.get_meta(n) as Node).queue_free(); w.remove_meta(n)
	if w.has_meta("fx_layer"): (w.get_meta("fx_layer") as Node).queue_free(); w.remove_meta("fx_layer")
	Flip.busy = false; bin.queue_free(); v.nums.clear()  # số vẽ thử còn sống 0,7 giây, không bỏ thì lọt ra màn chơi
	for o: OmniLight3D in others: o.visible = true
	for n: Node3D in v._rings + v._balls + v._stars + v._embers + v._flips: n.visible = false

static func _put(bin: Node3D, m: Material) -> void:  # một bản lẻ và một bản vẽ gộp
	var o := MeshInstance3D.new(); o.mesh = BoxMesh.new(); o.material_override = m; bin.add_child(o)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = o.mesh; mm.instance_count = 1; var q := MultiMeshInstance3D.new(); q.multimesh = mm; q.material_override = m; bin.add_child(q)
