class_name TurtleGuide
extends Guide
## Hai mũi tên: vàng chỉ việc nên làm, xanh ngọc luôn chỉ về đuôi rùa kèm số mét và đổi đỏ khi giờ còn lại chỉ vừa đủ chạy về.
## B4X ba ngày đầu: mỗi lúc chỉ MỘT mũi tên dưới chân (xanh chỉ thế chỗ vàng khi việc là về làng hoặc sắp hết giờ), kèm vệt sáng chạy trên đất theo đường đi thật.
const TEAL := Color("#37d0c2")
const HOT := Color("#ff4a36")
const GOLD := Color("#ffd56a")
const HOME_1 := 1.2     # đường về rùa: chỉ tới khi đã trong tầm bước lên (2,3 m, lúc rùa đang bước thì hẹp hơn), không để hở khoảng nào
const NEAR_1 := 3.0     # còn xa đích hơn chừng này thì mũi tên vàng vẫn còn, kể cả đích đã nằm trong màn
const TRAIL := 7.5      # vệt dẫn đường dài chừng này mét
const GAP := 0.80       # khoảng giữa hai vạch sáng
var homing: bool = false        # đang dẫn về rùa: mũi tên xanh thay chỗ mũi tên vàng
var _hlane: PackedVector3Array  # đường về đuôi rùa, đã kéo thẳng
var _trail: MeshInstance3D
var _vat: StandardMaterial3D
var _bmat: StandardMaterial3D   # như vệt nhưng không bị vật che
var _tmesh: ImmediateMesh
var _tway: PackedVector3Array   # đoạn đường đã làm mượt để rải vạch
var _ta: float = 0.0            # độ hiện của vệt
var _ba: float = 0.0            # độ hiện của quầng sáng ở đích
var beacon := Vector3.INF       # chỗ quầng sáng đang đứng, INF là không có
var red: bool = false
var home_m: float = 0.0
var _home: Node3D
var _hm: StandardMaterial3D
var _hlab: Label3D
var _hyaw: float = PI
var _hnext: Vector3
var _ht: float = 0.0

func _ready() -> void:
	super(); half = 50.0; org = Vector3(8, 0, 5)
	_home = Node3D.new(); add_child(_home); var pts := PackedVector2Array([Vector2(0, 0.62), Vector2(0.50, 0.02), Vector2(0.20, 0.02), Vector2(0.20, -0.42), Vector2(-0.20, -0.42), Vector2(-0.20, 0.02), Vector2(-0.50, 0.02)])
	_flat(_home, pts, 0.10, Color("#0d2a27"), 0.0, 3); _flat(_home, pts, 0.0, TEAL, 0.01, 4); _hm = _mats[-1]
	_hlab = _lab.duplicate(); add_child(_hlab)
	var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.55, 1.0]); g.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.75), Color(1, 1, 1, 0.0)])
	var tex := GradientTexture2D.new(); tex.gradient = g; tex.fill = GradientTexture2D.FILL_RADIAL; tex.fill_from = Vector2(0.5, 0.5); tex.fill_to = Vector2(1.0, 0.5); tex.width = 32; tex.height = 32
	var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.albedo_texture = tex; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_fog = true
	_bmat = m.duplicate(); _bmat.no_depth_test = true; _bmat.render_priority = 1
	_tmesh = ImmediateMesh.new(); _trail = MeshInstance3D.new(); _trail.name = "trail"; _trail.mesh = _tmesh; _trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_trail)
	_vat = m

func build() -> void:  # làng nhỏ thì lưới dò đường cũng nhỏ
	half = 50.0 if (world as TurtleWorld).at == "hunt" else (ceilf(15.0 * Tribe.wide()) if (world as TurtleWorld)._bd.is_empty() else ceilf(float((world as TurtleWorld)._bd.rim[1]) + 4.0)); super()

# Thân rùa không nằm trong lưới dò đường vì rùa còn bước đi: coi như một khối chữ nhật, đường nào cắt qua thì vòng theo góc thân.
func _body() -> Rect2:
	var tw := world as TurtleWorld
	if tw.at != "hunt" or tw.shell == null: return Rect2()
	var c := tw.shell.mid(); var h := tw.shell.half() + Vector2(0.2, 0.2); return Rect2(c.x - h.x, c.z - h.y - _dz(), h.x * 2.0, h.y * 2.0)

static func cuts(r: Rect2, a: Vector3, b: Vector3) -> bool:  # đoạn a-b có đi qua khối không
	if r.size == Vector2.ZERO: return false
	var p := Vector2(a.x, a.z); var d := Vector2(b.x, b.z) - p; var t0 := 0.0; var t1 := 1.0
	for k in 2:
		if absf(d[k]) < 0.0001:
			if p[k] <= r.position[k] or p[k] >= r.end[k]: return false
		else:
			var u := (r.position[k] - p[k]) / d[k]; var v := (r.end[k] - p[k]) / d[k]; t0 = maxf(t0, minf(u, v)); t1 = minf(t1, maxf(u, v))
	return t1 - t0 > 0.001

## Hero ở sát thân rùa vẫn có thể nằm trong khối chữ nhật (thân thật bầu dục, góc khối là chỗ trống): đẩy điểm đầu ra phía nào đi thẳng tới đích được,
## ưu tiên đuôi hay đầu cùng phía; không được thì ra sườn.
func _out(r: Rect2, a: Vector3, b: Vector3) -> Vector3:
	if r.size == Vector2.ZERO or not r.has_point(Vector2(a.x, a.z)): return a
	var doc := Vector3(a.x, 0, r.end.y + 0.05 if a.z > r.get_center().y else r.position.y - 0.05)
	return doc if not cuts(r, doc, b) else Vector3(r.end.x + 0.05 if a.x > r.get_center().x else r.position.x - 0.05, 0, a.z)

## Chỗ cầu thang sẽ đứng: Cụ đang bước tới đón thì dẫn tới nơi Cụ sẽ nằm, khỏi chỉ đường cũ rồi đổi ý giữa chừng. Lại gần rồi thì theo cầu thang thật.
func _dz() -> float:
	var tw := world as TurtleWorld; var dz := tw.come_left()
	return 0.0 if dz <= 0.0 or world.player.seen().distance_to(tw.shell.tail()) < 9.0 else dz
func _tail() -> Vector3: return (world as TurtleWorld).shell.tail() - Vector3(0, 0, _dz())

func _clear(a: Vector3, b: Vector3) -> bool: var r := _body(); return not cuts(r, _out(r, a, b), b) and super(a, b)

func way_to(a: Vector3, b: Vector3) -> PackedVector3Array:
	var r := _body(); var a0 := _out(r, a, b)
	if not cuts(r, a0, b): return path(a, b)
	var best: Array = []; var bd := 1e9; var g := r.grow(1.0)
	for x: float in [g.position.x, g.end.x]:
		var truoc := Vector3(x, 0, g.position.y); var sau := Vector3(x, 0, g.end.y)
		for w: Array in [[sau], [truoc], [truoc, sau], [sau, truoc]]:
			var l := 0.0; var q := a0; var hong := false
			for k: Vector3 in w + [b]: hong = hong or cuts(r, q, k); l += q.distance_to(k); q = k
			if not hong and l < bd: bd = l; best = w
	var o := PackedVector3Array(); var q := a0
	for k: Vector3 in best + [b]: o.append_array(path(q, k)); q = k
	return o

func pick() -> Dictionary:
	var tw := world as TurtleWorld; var p := world.player.global_position
	if tw.at == "back":
		if B4x.on("story") and tw.has_method("home_goal"):  # việc trên lưng do chuyện đặt, cả ban đêm (mang lửa vào bếp, dựng chòi, ra cổng, chặn quái)
			var h: Dictionary = tw.call("home_goal")
			if h.has("p"):
				var o := h.duplicate(); o["text"] = String(h.get("word", "")); return o
			# Ngày 1 bản mới: việc trên lưng chỉ do chuyện đặt. Hết việc thì không chỉ đâu cả, trời tự tối, không dẫn tới chuông.
			if HudGate.lite() and tw.cyc.phase != DayCycle.P.NIGHT and not (Story.rule("free", {}) as Dictionary).is_empty(): return {}
		if tw.cyc.phase == DayCycle.P.NIGHT:  # chỉ quái gần nhất khi quanh hero không có con nào
			var best: Enemy = null; var bd := 1e9
			for e in world.enemies:
				if not e.health.dead and e.flat_dist(p) < bd: bd = e.flat_dist(p); best = e
			var foe := best as NightEnemy; var at := foe.top - foe.out * 1.2 if foe and foe.hidden_now else (best.global_position if best else p)  # đang leo thì đứng đợi ở trong mép, ngoài mép không có lối
			return {"p": at * Vector3(1, 0, 1), "e": best} if best and bd > 5.5 and not best.def.get("boss", false) else {}
		if Tribe.goi_today("goi_ban") and Tribe.broken("bench") and Tribe.affordable("bench"):  # sáng vừa nhắc sửa bàn mà đủ đồ: hôm đó chỉ bàn trước, không khoá gì
			return {"p": tw.plot_pos("bench"), "plot": "bench", "text": "Sửa %s" % String(Tribe.bld("bench").name).to_lower()}
		var fix := _gan(func(id: String) -> bool: return id in Tribe.THIET_YEU and Tribe.broken(id))  # thiết yếu hỏng mà đủ đồ: chỉ vào đó trước việc xây, nâng
		if fix != "":
			return {"p": tw.plot_pos(fix), "plot": fix, "text": "Sửa %s" % String(Tribe.bld(fix).name).to_lower()}
		if Tribe.stage() >= 2:  # từ vùng 2 không ép thứ tự xây: chỉ ô mới mở hoặc đang hỏng gần nhất mà đủ đồ, việc nâng cấp để người chơi tự chọn
			var near := _gan(func(id: String) -> bool: return Tribe.lv(id) == 0 or Tribe.broken(id))
			if near != "": return {"p": tw.plot_pos(near), "plot": near, "text": ("Sửa %s" if Tribe.broken(near) else "Xây %s") % String(Tribe.bld(near).name).to_lower()}
		else:
			for id: String in ["home", "lumber", "quarry", "tower", "fence", "store", "pen", "kitchen", "spire", "bench"] if Tribe.lv("bench") >= 3 else ["bench", "tower", "fence", "store", "home", "pen", "lumber", "quarry", "kitchen", "spire"]:
				if tw.has_plot(id) and Tribe.shown(id) and not Tribe.full(id) and Tribe.affordable(id):
					return {"p": tw.plot_pos(id), "plot": id, "text": "Rèn đồ mới" if Tribe.forging(id) else ("Sửa %s" if Tribe.broken(id) else ("Xây %s" if Tribe.lv(id) == 0 else "Nâng %s")) % String(Tribe.bld(id).name).to_lower()}
		if tw.cyc.phase == DayCycle.P.DAY and tw.story and tw.story.done():  # B4X: xong chuyện hôm nay thì chỉ tới chuông vào đêm. Chỉ ra cổng thì ngoài kia mũi tên lại gọi về, thành chạy ra chạy vào
			return {"p": tw.BACK + tw.bell_l, "text": "Rung chuông vào đêm"}
		return {"p": tw.exit_pos(), "text": "Xuống đất săn đồ"}
	if tw.cyc.phase == DayCycle.P.DUSK:
		return {}
	if tw.story and not tw.story.done():  # ngày có chuyện: mũi tên theo bước đang làm
		if tw.bag_n() >= Tribe.cap() and String(tw.story.now().type) == "gather":  # B4X: chỉ thẳng về đuôi rùa, không đọc chữ vẫn biết đi đâu
			return {"p": tw.shell.tail(), "text": "Bao đầy! Về %s cất đồ" % Beast.word()} if tw.shell else {"text": "Bao đầy! Về %s cất đồ" % Beast.word()}
		return tw.story.aim()
	if tw.poi:  # thú, rương, đầu đàn không chiếm chỗ trong bao, nên đi trước cả câu nhắc bao đầy (mạch thì tự nhường)
		var a := tw.poi.aim()
		if not a.is_empty(): return a
	var g := tw.goal_now()
	if tw.bag_n() >= Tribe.cap() and not (g.get("type", "") in ["heart", "rescue"]):  # Đá Tim và cứu người không cần chỗ trong bao
		return {"text": "Bao đầy! Về %s cất đồ" % Beast.word()}
	if g.is_empty():
		return {"text": tw.def.get("after", "")}
	match String(g.type):
		"kill": return _enemy(g.target)
		"gather": return tw.nearest_node(g.target, p)
		"rescue": return {"p": tw.cage_pos()} if _alive(Tribe.guard()) == null else _enemy(Tribe.guard())
		"chest", "heart", "trader", "ruin": return {"p": tw.special_pos(g.type)}
		"poi": return {"text": tw.def.get("after", "")}  # hết mục tiêu để chỉ (đã hỏng hoặc đi mất): chỉ còn lời nhắc
	return {}

func _on_screen(p: Vector3) -> bool:
	var cam := world.cam; var v := cam.get_viewport().get_visible_rect().size
	if cam.is_position_behind(p): return false
	var q := cam.unproject_position(p)
	return q.x > v.x * 0.06 and q.x < v.x * 0.94 and q.y > v.y * 0.14 and q.y < v.y * 0.80

func _gan(loc: Callable) -> String:  # ô gần hero nhất hợp điều kiện mà đủ đồ, "" nếu không có
	var tw := world as TurtleWorld; var near := ""; var md := 1e9
	for q: Dictionary in tw._plots:
		var id: String = q.id
		if loc.call(id) and Tribe.affordable(id):
			var m := tw.plot_pos(id).distance_to(world.player.global_position) - (1.5 if id == String(goal.get("plot", "")) else 0.0)  # đang chỉ ô nào thì giữ ô đó, đỡ nhảy qua lại khi hai ô cách đều
			if m < md: md = m; near = id
	return near

func _enemy(kind: String) -> Dictionary:  # hết quái cần hạ thì chỉ sang gỗ đá gần nhất trong lúc chờ bầy mới, không chỉ vào chính hero
	var r := super("" if kind == "any" else kind)
	return r if r.has("e") else (world as TurtleWorld).nearest_node("any", world.player.global_position)

func _alive(kind: String) -> Enemy:
	for e in world.enemies:
		if e.kind == kind and not e.health.dead:
			return e
	return null

func _process(dt: float) -> void:
	var hw := _home.visible; super(dt); _point(dt, hw)
	if (world as TurtleWorld).hold_t > 0.0 or world.get_node_or_null("dawn") != null: _arrow.visible = false; _mark.visible = false; _ring.visible = false; _lab.visible = false  # đang ngắm Cụ mở mắt: không mũi tên, không vòng đích

func _point(dt: float, hw: bool) -> void:  # chỉnh mũi tên cho chế độ Lưng Rùa, rồi mũi tên về rùa
	var tw := world as TurtleWorld
	var show := tw.at == "hunt" and tw.shell != null and world.player != null and not world.player.health.dead
	_home.visible = show; _hlab.visible = show
	var one := B4x.on("story") and HudGate.young()
	if tw.at == "back" and not one and (dist < 3.4 or (tw.pad_id != "" and (not B4x.on("story") or String(goal.get("plot", "")) == tw.pad_id))): _arrow.visible = false  # gần tới thì mũi tên trên đích là đủ
	if tw.at == "back": _lab.visible = false  # làng nhỏ, không cần số mét
	if goal.has("plot") and _mark.visible: _mark.visible = Vector2(goal.p.x - world.player.global_position.x, goal.p.z - world.player.global_position.z).length() > 1.3  # vào ô rồi thì thôi chỉ
	var small := 0.68 if tw.at == "back" else 1.0; _arrow.scale = Vector3.ONE * small; _mark.scale = Vector3.ONE * small  # làng nhỏ, mũi tên cũng nhỏ
	if goal.has("plot"): _ring.visible = false  # ô xây tự có vành sáng
	if tw.at == "hunt" and _mark.visible and goal.has("p") and tw.hinted(goal.p): _mark.visible = false  # trên cây, đá đã có icon thì thôi mũi tên
	if not show:
		red = false; homing = false
		if one: _one(dt)
		else: _ta = 0.0; _ba = 0.0; beacon = Vector3.INF; _tmesh.clear_surfaces()
		return
	var p := world.player.seen(); var t := _tail(); _ht -= dt
	if _ht <= 0.0:
		_ht = 0.3; _hlane = plan(p, t, _hlane); home_m = lane_len(p, _hlane); red = tw.slack(home_m) < 4.0
	if _hlane.is_empty(): _hlane = PackedVector3Array([t * Vector3(1, 0, 1)])
	_hlane = trim(p, _hlane); _hlane[-1] = t * Vector3(1, 0, 1); _hnext = along(p, _hlane, LOOK)  # rùa còn đang bước thì đích đi theo
	var d := _hnext - p; _hyaw = turn(_hyaw, atan2(d.x, d.z), dt, not hw); var f := Vector3(sin(_hyaw), 0, cos(_hyaw)); var beat := sin(Time.get_ticks_msec() * (0.014 if red else 0.005)); var k := 1.25 if red else 0.9
	var same := not one and _arrow.visible and absf(angle_difference(_hyaw, _yaw)) < 0.6  # trùng hướng với mũi tên vàng thì đẩy ra xa hơn
	var rad := (3.3 if f.z < -0.5 else 2.3) + (1.5 if same else 0.0) + beat * 0.12; rad = minf(rad, 2.25 / maxf(0.01, absf(f.x)))  # không để chạm mép màn hình dọc
	_home.global_position = p + f * rad + Vector3(0, 0.09, 1.1 if same and absf(f.x) > 0.75 else 0.0); _home.rotation.y = _hyaw; _home.scale = Vector3.ONE * k; _hm.albedo_color = HOT if red else TEAL
	_hlab.global_position = _home.global_position + Vector3(0, 0.2, -1.15 if f.z < -0.5 else 1.15); _hlab.global_position.x = clampf(_hlab.global_position.x, p.x - 1.7, p.x + 1.7); _hlab.text = "%s%d m" % [NoRead.t(("Rùa" if tw._bd.is_empty() else String(tw._bd.short)) + " "), roundi(home_m)]; _hlab.modulate = Color("#ffb3a6") if red else Color("#c9fff8")
	if one: _one(dt)
	else: _ta = 0.0; _ba = 0.0; beacon = Vector3.INF; _tmesh.clear_surfaces()

## Chỗ sắp phải bước tới theo mũi tên đang hiện, INF là không có (cho bàn tay dạy kéo cần).
func way() -> Vector3:
	if homing: return _hnext
	return next if goal.has("p") else Vector3.INF

## B4X ba ngày đầu: chỉ một mũi tên dưới chân, dấu trên đích tắt khi đang đánh, vệt sáng theo đường đi thật.
func _one(dt: float) -> void:
	var tw := world as TurtleWorld; var pl := world.player; var p := pl.seen(); var hunt := tw.at == "hunt" and tw.shell != null and not pl.health.dead
	var has := goal.has("p"); var to := Vector2(goal.p.x - p.x, goal.p.z - p.z).length() if has else 0.0
	homing = hunt and (red or tw.cyc.phase == DayCycle.P.DUSK or (tw.story != null and tw.story.done()) or (tw.bag_n() >= Tribe.cap() and (not has or tw.story == null or String(tw.story.now().get("type", "")) == "gather")) or (tw.story != null and String(tw.story.now().get("type", "")) == "home") or (has and goal.p.distance_to(tw.shell.tail()) < 2.5))
	var on := has and not homing and to > (4.5 if tw.at == "back" else NEAR_1) and not (tw.at == "back" and tw.pad_id != "" and String(goal.get("plot", "")) == tw.pad_id)
	_arrow.visible = on; _lab.visible = on and hunt and to > 5.0
	_home.visible = homing and home_m > HOME_1; _hlab.visible = _home.visible
	var fight := pl.combat.target != null
	if homing or fight: _mark.visible = false; _ring.visible = false  # đang đánh: đừng che con quái và thanh máu
	var col := HOT if homing and red else (TEAL.lightened(0.25) if homing else GOLD); ring_tint(col)
	if homing and not fight:  # về làng: một vòng sáng to ở đúng chân cầu thang đuôi rùa
		var beat := sin(Time.get_ticks_msec() * 0.006); _ring.visible = true; _ring.global_position = tw.shell.tail() * Vector3(1, 0, 1) + Vector3.UP * 0.08; _ring.scale = Vector3.ONE * 1.5 if _ring is FxMark else Vector3(1.9 + beat * 0.18, 0.2, 1.9 + beat * 0.18)
	var e: Enemy = goal.get("e")
	if e and not e.health.dead and e.flat_dist(p) < 6.0: _mark.visible = false  # tới gần con quái rồi thì chính nó là đích
	# Mỗi lúc một mũi tên: còn mũi tên dưới chân thì đích chỉ đánh dấu bằng vành và cột sáng.
	if _arrow.visible or _home.visible: _mark.visible = false
	var night := tw.at == "back" and tw.cyc.phase == DayCycle.P.NIGHT
	var show := (_arrow.visible or _home.visible) and not fight and not night
	_ta = move_toward(_ta, 1.0 if show and (has or homing) else 0.0, dt * (4.0 if show else 8.0))
	# Quầng sáng đứng tại đích, còn nguyên khi mũi tên đã tắt lúc sát đích. Không đặt lên con quái đang đánh, không đặt trong đêm.
	var lit := (homing or has) and not night and not (e and not e.health.dead and (fight or e.flat_dist(p) < 6.0))
	if lit: beacon = (tw.shell.tail() if homing else goal.p) * Vector3(1, 0, 1)
	_ba = move_toward(_ba, (0.45 if fight else 1.0) if lit else 0.0, dt * 4.0)
	_tmesh.clear_surfaces()
	if _ta <= 0.01 and _ba <= 0.01: beacon = Vector3.INF; return
	if _ta > 0.01:
		_tway = _smooth(p, _hlane if homing else lane)
		_tmesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _vat); _dab(p, Vector3.RIGHT, 0.001, 0.001, Color(0, 0, 0, 0))  # lưới không được rỗng
		_draw_way(p.y + 0.07, col); _tmesh.surface_end()
	if _ba > 0.01: _tmesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _bmat); _draw_beacon(col); _tmesh.surface_end()  # cột sáng xuyên qua tán cây: đích không bị che mất

## Quầng trên đất và cột sáng mảnh: tấm đứng quay mặt về máy quay (máy quay không xoay ngang).
func _draw_beacon(col: Color) -> void:
	var t := Time.get_ticks_msec() * 0.001; var beat := 0.5 + 0.5 * sin(t * 3.2); var c := beacon + Vector3.UP * 0.05
	if not (_ring is FxMark and _ring.visible): _dab(c, Vector3.RIGHT, 1.45 + 0.12 * beat, 1.45 + 0.12 * beat, Color(col, (0.34 + 0.12 * beat) * _ba))
	_card(c + Vector3.UP * 2.6, 0.70 + 0.06 * beat, 3.4, Color(col, 0.50 * _ba))
	_card(c + Vector3.UP * 2.3, 0.24, 2.8, Color(col.lerp(Color.WHITE, 0.75), (0.55 + 0.2 * beat) * _ba))
	for i in 4:  # đốm sáng bay lên, cho thấy đây là chỗ sống chứ không phải vệt sơn
		var k := fmod(t * 0.45 + i * 0.25, 1.0); _card(c + Vector3(sin(i * 2.4 + t) * 0.5, 0.2 + k * 2.8, cos(i * 1.7) * 0.4), 0.11, 0.11, Color(col.lerp(Color.WHITE, 0.6), sin(k * PI) * _ba))

func _card(c: Vector3, half_w: float, half_h: float, col: Color) -> void:
	var s := Vector3.RIGHT * half_w; var u := Vector3.UP * half_h
	var q := [c - s - u, c + s - u, c + s + u, c - s + u]; var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for i: int in [0, 1, 2, 0, 2, 3]: _tmesh.surface_set_color(col); _tmesh.surface_set_uv(uv[i]); _tmesh.surface_add_vertex(q[i])

## Rải điểm cách nửa mét dọc đường đã kéo thẳng, bo mềm các góc.
func _smooth(p: Vector3, l: PackedVector3Array) -> PackedVector3Array:
	var o := PackedVector3Array([Vector3(p.x, 0, p.z)]); var all := lane_len(p, l); var m := 0.5
	while m < minf(all, TRAIL + 2.0): o.append(along(p, l, m)); m += 0.5
	o.append(along(p, l, m))
	for pass_ in 3:
		var q := o.duplicate()
		for i in range(1, o.size() - 1): q[i] = (o[i - 1] + o[i] * 2.0 + o[i + 1]) * 0.25
		o = q
	return o

## Một lưới tam giác duy nhất: mỗi vạch là một đốm bầu dục mềm trên quầng tối, trôi dần về phía đích, mờ ở hai đầu.
func _draw_way(y: float, col: Color) -> void:
	var total := 0.0
	for i in range(1, _tway.size()): total += _tway[i - 1].distance_to(_tway[i])
	var far := minf(TRAIL, total - 0.5); var t := Time.get_ticks_msec() * 0.001; var d := 0.9 + fmod(t * 1.5, GAP)
	if far <= d: return
	var seg := 1; var run := 0.0
	while d < far:
		while seg < _tway.size() - 1 and run + _tway[seg - 1].distance_to(_tway[seg]) < d: run += _tway[seg - 1].distance_to(_tway[seg]); seg += 1
		var a := _tway[seg - 1]; var b := _tway[seg]; var len_ := maxf(0.001, a.distance_to(b)); var f := (b - a) / len_; var c := a + f * clampf(d - run, 0.0, len_); c.y = y
		var k := _ta * clampf((d - 0.9) / 0.6, 0.0, 1.0) * clampf((TRAIL + 0.4 - d) / 2.8, 0.0, 1.0) * clampf((far - d) / 0.5, 0.0, 1.0)
		var wave := 0.5 + 0.5 * sin(d * 1.9 - t * 7.0)  # nhịp sáng chạy dọc vệt về phía đích
		_dab(c, f, 0.40, 0.27, Color(0.12, 0.07, 0.02, 0.55 * k))
		_dab(c + Vector3.UP * 0.01, f, 0.31 + 0.06 * wave, 0.18 + 0.04 * wave, Color(col.lerp(Color.WHITE, 0.25 + 0.45 * wave), k * (0.85 + 0.15 * wave)))
		d += GAP

func _dab(c: Vector3, f: Vector3, long: float, wide: float, col: Color) -> void:
	var s := Vector3(f.z, 0, -f.x) * wide; var l := f * long
	var q := [c - l - s, c + l - s, c + l + s, c - l + s]; var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for i: int in [0, 1, 2, 0, 2, 3]: _tmesh.surface_set_color(col); _tmesh.surface_set_uv(uv[i]); _tmesh.surface_add_vertex(q[i])
