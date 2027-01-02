extends "res://tests/bot_b4x.gd"
## Bot chơi chuyến Giếng Đá bằng cần lái, có mất máu thật: đo giờ, số lần trúng đá lăn, gục, kẹt. KHÔNG chứng minh vui.
## tu=<ngày> kieu=lam|mo [kin=1: đi lấy rương kín] [lan=số chuyến] [dung=goc|doi|nap: đang mang kiểu nào]
var _vao := false
var _chuyen := 0
var _g0 := 0.0
var _mau := 9999
var _soi_t := -1
func _ready() -> void:
	super(); tw.side_over.connect(func(r: Dictionary) -> void:
		_chuyen += 1; print("GIENG chuyen %d: %s %.0f giây, sao %d%d%d, máu thấp nhất %d/%d, lấy %s, lưu %s" % [_chuyen, "QUA" if r.win else "GỤC", r.time, int(r.stars) & 1, (int(r.stars) >> 1) & 1, (int(r.stars) >> 2) & 1, _mau, tw.player.health.max_hp, r.got, Side.rec("gieng")]); _vao = false; _mau = 9999
		if _chuyen >= int(a.get("lan", "1")): finished = true; print("KET THUC DAT"); get_tree().quit(0))
	tw.zone_changed.connect(func(_z: String) -> void: if tw.trip and not _vao: _vao = true; _g0 = t; _d0 = t; print("   vào giếng, %d node dưới đất, %d khối" % [tw.hunt.find_children("*", "", true, false).size(), tw.terrain.blocks.size()]))
func _process(d: float) -> void:
	super(d)
	if tw == null or not is_instance_valid(tw) or tw.player == null or finished: return
	if tw.trip:
		if a.has("soi") and int(t) != _soi_t and int(t) % 5 == 0:
			_soi_t = int(t)
			for e: Enemy in tw.enemies: print("SOI chua ", e.kind, " st=", e.state, " hp=", e.health.hp, "/", e.health.max_hp, " rock=", e.rock, " vt=", e.global_position.snapped(Vector3.ONE * 0.1), " an=", e.hidden_now, " ng=", tw.player.global_position.snapped(Vector3.ONE * 0.1))
		_mau = mini(_mau, tw.player.health.hp)
		if a.has("luoi") and not _in and tw.story.idx == 1 and t - _g0 > 8.0: _in = true; _luoi()
		if t - _g0 > 420.0: print("QUA 420 GIAY o buoc ", tw.story.now().get("id", "")); print("KET THUC HONG"); finished = true; get_tree().quit(1)
	elif not _vao and g.open == null and tw.at == "back" and not tw._busy and t > 0.5:
		if a.has("dung"): Side.own(a.dung); Side.wear("sling", a.dung)
		tw.side_enter(a.get("chuyen", "gieng"))
var _in := false
func _luoi() -> void:  # in lưới tìm đường: # là chặn
	var gd := tw.guide as TurtleGuide
	for q: Array in tw.solids: if absf(q[0].z - 31.0) < 3.0 and absf(q[0].x) < 9.0: print("LUOI khoi ", q)
	for o: Dictionary in tw.terrain.blocks: if o.type in ["rubble", "boulder"]: print("LUOI o ", o.type, " ", o.solid)
	for z in range(44, -31, -1):
		var l := ""
		for x in range(-10, 19): l += "#" if gd._grid.is_point_solid(gd._cell(Vector3(x, 0, z))) else "."
		print("LUOI %4d %s" % [z, l])
func _goal(w: World, p: Player) -> Vector3:
	if tw.trip and a.has("kin") and is_instance_valid(tw.trip._chest) and tw.story.idx == 2:  # ổ đã dập: vào phòng kín
		var pos := p.global_position; rush = true; var gd := tw.guide as TurtleGuide; var wall := tw.terrain.find("tuong_kin")
		var to := Vector3(12.5, 0, 12.6) if wall.is_empty() else Vector3(12.5, 0, 18.6)  # đứng trước tường cho lợn húc
		if pos.distance_to(to) < 0.5: return pos
		var r := gd.path(pos, to); return gd.ahead(pos, r) if r.size() > 2 else to
	if tw.trip == null or tw.trip.ended or tw.story == null or tw.story.done(): return p.global_position
	return super(w, p)
func _screen() -> void:
	if g.open is SideScreen: g.open.close(); return
	super()
