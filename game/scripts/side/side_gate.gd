class_name SideGate
extends Node3D
## Cổng đá trên lưng thú: lối vào chuyến phụ. Chỉ nhô lên buổi sáng; một ngày trước khi mở thì đã đứng đó, còn bị đá chặn. Không có khối chắn nên không đổi đường đi của quái đêm.
const RISE := 0.7
var tw: TurtleWorld
var _body: Node3D
var _seal: Node3D
var _lit: Node3D
var _up: float = 0.0
var _here: String = "?"   # đang đặt theo con thú nào
var _open: bool = false
var _t: float = 0.0
var _look: float = 0.0
var ok: bool = true       # đã bước ra xa rồi mới tính lần bước vào kế tiếp

func setup(t: TurtleWorld) -> void: tw = t; name = "side_gate"; visible = false
static func place(w: TurtleWorld) -> Vector3:  # chỗ trống đã chọn sẵn cho từng con; Cụ Rùa thì tìm lúc chạy vì ô đất đổi theo cỡ mai
	var g: Dictionary = Data.side.get("gate", {})
	if g.has(w._bid): return ZoneBuilder.v3(g[w._bid])
	var best := Vector3(-3.0, 0, -5.0); var bd := -1.0; var obs: Array = [w.spot("tent", Vector3(0, 0, -7.6)), w.bell_l, w.exit_l(), Vector3(0, 0, -1.3)]
	for q: Dictionary in w._plots: obs.append(w.plot_pos(q.id) - TurtleWorld.BACK)
	for i in range(-5, 6):
		for j in range(-8, 9):
			var p := Vector3(i * w._w, 0, j * w._w)
			if Vector2(p.x / 5.9, p.z / 8.6).length() > 0.78 * w._w: continue
			var d := 99.0
			for o: Vector3 in obs: d = minf(d, Vector2(o.x - p.x, o.z - p.z).length())
			if d > bd: bd = d; best = p
	return best
static func out(w: TurtleWorld) -> Vector3: return place(w) + Vector3(0, 0, 1.9)

func _build() -> void:
	_body = Node3D.new(); add_child(_body); var m: Node3D = Data.model("env", "env_gate_keystone").instantiate(); _body.add_child(m); m.scale = Vector3.ONE * 0.62; Toon.apply(m, false, 1.0)
	_lit = Node3D.new(); _body.add_child(_lit); StoryDay._halo(_lit, Color(0.42, 1.0, 0.92, 0.75), 2.6, Vector3(0, 1.0, -0.1), false)
	_seal = Node3D.new(); _body.add_child(_seal)
	for q: Array in [[-0.45, 0.0, 0.34], [0.42, 0.1, 0.30], [0.0, -0.05, 0.36], [-0.1, 0.75, 0.28]]:
		var b: Node3D = Data.model("env", "env_boulder_moss").instantiate(); _seal.add_child(b); b.position = Vector3(q[0], q[1], 0.05); b.rotation.y = q[0] * 5.0; b.scale = Vector3.ONE * float(q[2]); Toon.apply(b, false, 0.8)

func _process(dt: float) -> void:
	if tw == null or tw.player == null: return
	var want: bool = tw.at == "back" and not tw.awake and tw.cyc.phase == DayCycle.P.MORNING and Side.shown()
	if want and _here != tw._bid:
		_here = tw._bid; global_position = TurtleWorld.BACK + place(tw); _up = 0.0; _t = 0.0
		if _body == null: _build()
	if not want and _up <= 0.0: visible = false; _t = 0.0; return
	_t += dt; var rise := want and (_t > 0.8 or tw.trip != null)
	if rise and _up == 0.0 and not tw._busy: Audio.sfx("rua_buoc", 0.5); FxFine.of(tw).dust(global_position, 1.1, 10, 1.6, 1.1, 0.8, 0.42)
	_up = clampf(_up + dt / RISE * (1.0 if rise else -1.0), 0.0, 1.0); visible = true; position.y = TurtleWorld.BACK.y - 3.4 * pow(1.0 - _up, 2.0)
	if _up < 1.0 or not want: return
	var go := Side.wait("gieng") == ""; var f: Dictionary = Tribe.d().flags
	if go and not f.has("side_open"):  # lần đầu mở: máy liếc tới, đá chặn vỡ ra, sáng lên
		_look += dt
		if _look < 0.3 or tw._busy: _state(false); return
		if tw.night_look == Vector3.INF and _look < 2.4: tw.night_look = global_position + Vector3(0, 0, 1.0)
		if _look < 1.0: return
		f["side_open"] = true; _state(true); _boom()
		get_tree().create_timer(1.6, false).timeout.connect(func() -> void: tw.night_look = Vector3.INF)
	_state(go); _lit.scale = Vector3.ONE * (1.0 + 0.08 * sin(_t * 2.4))
	var d := Vector2(tw.player.global_position.x - global_position.x, tw.player.global_position.z - global_position.z).length()
	if d > 2.3: ok = true
	if ok and d < 1.15 and not tw._busy and tw.hold_t <= 0.0: ok = false; tw.ask_side.emit()
func _state(go: bool) -> void: _open = go; _seal.visible = not go; _lit.visible = go
func _boom() -> void:
	FxImpact.of(tw).debris("tang", global_position + Vector3(0, 0.8, 0.3), Vector3(0, 0, 2.0), 9, 4.5, 0.30, 1.0, 1.2, 0.8, true); FxFine.of(tw).dust(global_position + Vector3(0, 0, 0.4), 1.2, 12, 2.2, 1.2, 0.9, 0.45); FxFine.of(tw).motes(global_position + Vector3(0, 0.6, 0), 1.0, 12, 1.2, Color(0.55, 1.0, 0.92)); tw.shake(0.3); Audio.sfx("vo_da", 1.0); Audio.sfx("jingle_mo_khoa", 0.8); Audio.buzz(40)
