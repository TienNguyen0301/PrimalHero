extends "res://tests/test_b41.gd"
## Test B4.3.2.0, phần bản đồ săn: 45 ngày × mọi lối × sự kiện × 6 cự thú. Mọi mỏ, rương, lồng, Đá Tim, ổ, quầy đi tới được và về đuôi cự thú được cả lúc sáng lẫn lúc chuông reo.
## Tách song song theo cự thú: tham số đầu là mã cự thú (trống = cả sáu). Cờ "vet" in thêm dấu vết từng bản đồ để so hai bản code.
const NGAY := [0, 1, 6, 14, 26, 41]  # ngày đầu của từng vùng, theo Tribe.LENS
var it_mo := 999
const MUC_TIEU := 700  # ngưỡng thiết kế, không bao giờ nới. Dòng REGRESSION xanh không có nghĩa là đạt mục tiêu này
const MOC := {"turtle": [472, 649, 714, 720, 728], "mammoth": [466, 643, 708, 714, 722], "pangolin": [466, 643, 708, 714, 722], "triceratops": [466, 643, 708, 714, 722], "dragon": [466, 643, 708, 714, 722], "deer": [466, 643, 708, 714, 722]}  # nhiều node nhất từng vùng 1–5 (gồm ngày có sự kiện, không kể quái), đo trên 1d8cb6c trước khi tối ưu
var vung_node: Array[int] = [0, 0, 0, 0, 0, 0]
var ca_quai := 0  # đếm cả quái và dân, để biết mức cao nhất
var so := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; var ar := OS.get_cmdline_user_args(); var con: String = ar[0] if ar.size() > 0 else ""; SV = "user://test_b43_map_%s.json" % con; Progress.store = SaveStore.new(SV); _xoa(); var t0 := Time.get_ticks_msec()
	for b: String in Data.beasts.items if con == "" else [con]:
		it_mo = 999; vung_node.fill(0); ca_quai = 0; so = 0; var bad: Array = []
		for v in range(1, 6): await _vung_(v, b, "vet" in ar, bad)
		for x: String in bad.slice(0, 30): print("  LOI ", x)
		ok(bad.is_empty() and so >= 45, "%s: %d bản đồ, mọi chỗ tới và về được (%d lỗi)" % [b, so, bad.size()])
		for v in range(1, 6): ok(vung_node[v] < MUC_TIEU, "MỤC TIÊU %d node, %s vùng %d: %d, %s" % [MUC_TIEU, b, v, vung_node[v], "ĐẠT" if vung_node[v] < MUC_TIEU else "CHƯA ĐẠT"])
		for v in range(1, 6): ok(vung_node[v] <= int(MOC[b][v - 1]), "REGRESSION %s vùng %d: %d node, mốc 1d8cb6c là %d" % [b, v, vung_node[v], int(MOC[b][v - 1])])
		print("  SO   %s: ít mỏ nhất %d, nhiều node nhất kể cả quái %d, từng vùng %s" % [b, it_mo, ca_quai, vung_node.slice(1)])
	print("B43_MAP: %d test, %d hỏng (%d giây)" % [n, fails, (Time.get_ticks_msec() - t0) / 1000]); get_tree().quit(1 if fails else 0)

func _vung_(v: int, b: String, vet: bool, bad: Array) -> void:
	if v == 1: await fresh(1, {"bench": 1}, [], 100, 100)
	else: await land(v, 1)
	get_tree().paused = false; tw._bid = b; tw._bd = Beast.of(b); tw.set_physics_process(false)
	for c in range(1, int(Tribe.LENS[v - 1]) + 1):
		_ngay_(v, c); var d := Tribe.d()
		if Tribe.day() != int(NGAY[v]) + c - 1 or Tribe.stage() != v or Tribe.c() != c: bad.append("vùng %d ngày %d: dựng sai trạng thái (%d, %d)" % [v, c, Tribe.stage(), Tribe.c()]); continue
		for r: String in ["safe", "danger"] if Tribe.needs_route() else [""]:
			for e: String in ["", "trader", "ruin", "ash"] if r != "" and v > 1 else [""]:
				d["route"] = r; d.erase("event")
				if e != "": d["event"] = {"day": Tribe.day(), "kind": e, "got": []}
				await _mot(v, c, r, e, vet, bad)

func _ngay_(v: int, c: int) -> void:  # đặt đúng trạng thái cốt truyện của ngày c trong vùng v
	var d := Tribe.d(); d.day = int(NGAY[v]) + c - 1; d.erase("prep"); d.erase("event")
	for q: int in Tribe.SAVED:  # đúng ngày cứu người thì còn lồng, hôm sau người đã về
		if q == v: d.flags.erase(Tribe.SAVED[q][0]); if c > int(Tribe.SAVED[q][1]): d.flags[Tribe.SAVED[q][0]] = true
	if v == 1: d.flags.erase("bup"); if c > 4: d.flags["bup"] = true
	d.flags.erase(Tribe.heart_flag()); d.flags.erase("nest")

func _mot(v: int, c: int, r: String, e: String, vet: bool, bad: Array) -> void:
	var ten := "ngày %d (vùng %d.%d) %s %s" % [Tribe.day(), v, c, r, e]; var a := JSON.stringify(Tribe.day_def())
	if a != JSON.stringify(Tribe.day_def()) or r != "" and a != JSON.stringify(Tribe.route_def(r)): bad.append(ten + ": gọi hai lần ra khác nhau, hoặc màn chọn đường báo khác lúc xuống đất")
	if vet: print("  VET %s %s" % [ten, a.md5_text()])
	tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw.at = "hunt"; tw.solids = tw._hsol; tw.guide.org = Vector3(8, 0, 5); tw.guide.build(); so += 1
	var tail := tw.shell.tail() + Vector3(-1.0, 0, 2.9); var dich: Array = []
	for q in tw._nodes: dich.append([q.kind, q.p, 1.9])
	for k: String in tw._special: dich.append([k, tw.special_pos(k), 2.0])
	if tw._cage: dich.append(["lồng", tw.cage_pos(), 2.6])
	for k: String in ["chest", "trader", "ruin"]: if tw.def.has(k) and not tw._special.has(k): bad.append("%s: thiếu %s" % [ten, k])
	if Tribe.want_heart() and not tw._special.has("heart") or Tribe.want_nest() and not tw._special.has("nest") or Tribe.want_rescue() and tw._cage == null: bad.append(ten + ": thiếu Đá Tim, ổ hoặc lồng")
	it_mo = mini(it_mo, tw._nodes.size()); ca_quai = maxi(ca_quai, tw.hunt.find_children("*", "", true, false).size()); tw._clear_enemies(); await get_tree().process_frame; vung_node[v] = maxi(vung_node[v], tw.hunt.find_children("*", "", true, false).size())
	var het := tail - Vector3(0, 0, float(Data.turtle.speed_day) * (float(tw.def.sec) + Beast.day_more()))  # đuôi cự thú lúc chuông reo
	for q: Array in dich:
		var di := tw.guide.path(tail, q[1]); if di.is_empty() or _xa(di[-1], q[1]) > float(q[2]): bad.append("%s: không tới được %s %s (còn cách %.1f)" % [ten, q[0], q[1], _xa(di[-1], q[1]) if not di.is_empty() else -1.0]); continue
		var ve_ := tw.guide.path(q[1], het); if ve_.is_empty() or _xa(ve_[-1], het) > 2.5: bad.append("%s: từ %s %s không về được đuôi cự thú lúc chuông" % [ten, q[0], q[1]])
func _xa(a: Vector3, b: Vector3) -> float: return Vector2(a.x - b.x, a.z - b.z).length()
