class_name TurtleGuide
extends Guide
## Hai mũi tên: vàng chỉ việc nên làm, xanh ngọc luôn chỉ về đuôi rùa kèm số mét và đổi đỏ khi giờ còn lại chỉ vừa đủ chạy về.
const TEAL := Color("#37d0c2")
const HOT := Color("#ff4a36")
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

func build() -> void:  # làng nhỏ thì lưới dò đường cũng nhỏ
	half = 50.0 if (world as TurtleWorld).at == "hunt" else (ceilf(15.0 * Tribe.wide()) if (world as TurtleWorld)._bd.is_empty() else ceilf(float((world as TurtleWorld)._bd.rim[1]) + 4.0)); super()

func pick() -> Dictionary:
	var tw := world as TurtleWorld; var p := world.player.global_position
	if tw.at == "back":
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
	super(dt); var tw := world as TurtleWorld; var show := tw.at == "hunt" and tw.shell != null and world.player != null and not world.player.health.dead
	_home.visible = show; _hlab.visible = show
	if tw.at == "back" and (dist < 3.4 or (tw.pad_id != "" and (not B4x.on("story") or String(goal.get("plot", "")) == tw.pad_id))): _arrow.visible = false  # gần tới thì mũi tên trên đích là đủ
	if tw.at == "back": _lab.visible = false  # làng nhỏ, không cần số mét
	if B4x.on("story") and HudGate.young() and _mark.visible and goal.has("p"):  # B4X ba ngày đầu: chỉ một mũi tên vàng. Đích còn trong màn thì dấu trên đích, ngoài màn mới có mũi tên dưới chân
		var me := world.player.seen(); var to := Vector2(goal.p.x - me.x, goal.p.z - me.z); var go := Vector2(next.x - me.x, next.z - me.z)
		var bend := to.length() > 2.5 and go.length() > 0.5 and absf(go.angle_to(to)) > 0.45  # đường tới đích phải vòng: đích ở ngay trước mắt vẫn cần mũi tên chỉ lối
		var seen := _on_screen(_mark.global_position) and not bend; _mark.visible = seen; _arrow.visible = _arrow.visible and not seen; _lab.visible = _lab.visible and not seen
	if B4x.on("story") and HudGate.young() and show and _arrow.visible and not red and home_m < 14.0: _home.visible = false; _hlab.visible = false  # còn quanh rùa thì chỉ một mũi tên: việc đang làm
	if goal.has("plot") and _mark.visible: _mark.visible = Vector2(goal.p.x - world.player.global_position.x, goal.p.z - world.player.global_position.z).length() > 1.3  # vào ô rồi thì thôi chỉ
	var small := 0.68 if tw.at == "back" else 1.0; _arrow.scale = Vector3.ONE * small; _mark.scale = Vector3.ONE * small  # làng nhỏ, mũi tên cũng nhỏ
	if goal.has("plot"): _ring.visible = false  # ô xây tự có vành sáng
	if tw.at == "hunt" and _mark.visible and goal.has("p") and tw.hinted(goal.p): _mark.visible = false  # trên cây, đá đã có icon thì thôi mũi tên
	if not show:
		red = false
		return
	var p := world.player.seen(); var t := tw.shell.tail(); _ht -= dt
	if _ht <= 0.0:
		_ht = 0.35; var c := tw.shell.mid(); var h := tw.shell.half(); var goto := t; var extra := 0.0
		if p.z < c.z + h.y * 0.8 and absf(p.x - c.x) < h.x + 4.0:  # đang ở ngang thân rùa: vòng ra sau rồi mới tới đuôi
			goto = Vector3(c.x + (h.x + 1.2) * (1.0 if p.x > c.x else -1.0), 0, c.z + h.y); extra = goto.distance_to(t)
		var r := path(p, goto); _hnext = ahead(p, r) if r.size() > 4 else goto
		home_m = extra + maxf(Vector2(goto.x - p.x, goto.z - p.z).length(), r.size() * CELL if r.size() > 12 else 0.0); red = tw.slack(home_m) < 4.0
	var d := _hnext - p; _hyaw = lerp_angle(_hyaw, atan2(d.x, d.z), 1.0 - exp(-9.0 * dt)); var f := Vector3(sin(_hyaw), 0, cos(_hyaw)); var beat := sin(Time.get_ticks_msec() * (0.014 if red else 0.005)); var k := 1.25 if red else 0.9
	var same := _arrow.visible and absf(angle_difference(_hyaw, _yaw)) < 0.6  # trùng hướng với mũi tên vàng thì đẩy ra xa hơn
	var rad := (3.3 if f.z < -0.5 else 2.3) + (1.5 if same else 0.0) + beat * 0.12; rad = minf(rad, 2.25 / maxf(0.01, absf(f.x)))  # không để chạm mép màn hình dọc
	_home.global_position = p + f * rad + Vector3(0, 0.09, 1.1 if same and absf(f.x) > 0.75 else 0.0); _home.rotation.y = _hyaw; _home.scale = Vector3.ONE * k; _hm.albedo_color = HOT if red else TEAL
	_hlab.global_position = _home.global_position + Vector3(0, 0.2, -1.15 if f.z < -0.5 else 1.15); _hlab.global_position.x = clampf(_hlab.global_position.x, p.x - 1.7, p.x + 1.7); _hlab.text = "%s%d m" % [NoRead.t(("Rùa" if tw._bd.is_empty() else String(tw._bd.short)) + " "), roundi(home_m)]; _hlab.modulate = Color("#ffb3a6") if red else Color("#c9fff8")
