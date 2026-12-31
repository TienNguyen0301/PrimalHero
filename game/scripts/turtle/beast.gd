class_name Beast
extends RefCounted
## Cự thú đang chở làng. "turtle" là Cụ Rùa, giữ nguyên cách bố trí cũ; năm con còn lại lấy bố trí riêng trong data/beasts.json.
## Hạ trùm mỗi vùng thì gặp và mở một con.
const OPEN := {"mammoth": "won", "pangolin": "won2", "triceratops": "won3", "dragon": "won4", "deer": "won5"}  # con nào mở khi hạ trùm vùng nào
const BOSS := {"mammoth": 1, "pangolin": 2, "triceratops": 3, "dragon": 4, "deer": 5}
const LAY_COST := 50  # Vỏ Sò cho một lần đổi chỗ nhà, sáng đầu trên lưng con mới thì miễn phí

static func id() -> String:
	var b := String(Tribe.d().get("beast", "turtle"))
	return b if b != "turtle" and owned(b) and Late.full else "turtle"
static func owned(b: String) -> bool: return b == "turtle" or Data.beasts.items.has(b) and Tribe.d().flags.has(OPEN[b])
static func pending() -> String:  # con đã mở mà chưa gặp, con cũ hơn gặp trước
	for b: String in Data.beasts.order:
		if b != "turtle" and owned(b) and not Tribe.d().flags.has("met:" + b): return b
	return ""
static func meet(b: String) -> void:  # đưa Đá Tim xong: cả làng dọn sang con này, sáng đầu được đổi chỗ nhà miễn phí
	Tribe.d().flags["met:" + b] = true; Tribe.d()["beast"] = b; Tribe.d()["lay_free"] = b
static func next() -> String:  # con sẽ gặp ở cuối vùng đang đi
	for b: String in Data.beasts.order:
		if not owned(b): return b
	return ""
static func how(b: String) -> String: return "Hạ %s để mở" % Data.turtle.stages[int(BOSS[b]) - 1].boss
static func room(b: String, id: String) -> bool:  # lưng con này có ô cho nhà đó không
	return (Tribe.bld(id).get("open", "") not in (["won3", "won4", "gam"] if Tribe.stage() >= 2 else ["ch2", "won2", "won3", "won4", "gam"])) if b == "turtle" else of(b).plots.has(id)
static func fits(b: String) -> Array[String]:  # những nhà đã xây mà lưng con này không có ô: cất tạm, công dụng vẫn giữ
	var o: Array[String] = []
	for q: Dictionary in Data.buildings.plots:
		if Tribe.lv(q.id) > 0 and not room(b, q.id): o.append(String(Tribe.bld(q.id).name))
	return o

# --- chỗ đặt nhà trên lưng ---
static func lay(b: String) -> Dictionary: return (Tribe.d().get("lay", {}) as Dictionary).get(b, {})
static func seat(b: String, id: String) -> Array:  # nhà id đang đứng ở ô nào trên lưng con b
	var p: Dictionary = of(b).plots; var k: String = lay(b).get(id, id); return p.get(k, p.get(id, of(b).fire))
static func swap(b: String, x: String, y: String) -> void:
	if x == y or x == "fence" or y == "fence": return
	var all: Dictionary = Tribe.d().get("lay", {}); var l: Dictionary = all.get(b, {}); var a: String = l.get(x, x); l[x] = l.get(y, y); l[y] = a; all[b] = l; Tribe.d()["lay"] = all
static func free_lay() -> bool: return Tribe.d().get("lay_free", "") == id() and id() != "turtle"

# --- nét riêng lúc giữ làng ---
static func climb_k() -> float: return float(def().get("climb", 1.0))      # quái leo lâu hơn
static func reach_k() -> float: return float(def().get("reach", 1.0))      # chòi bắn xa hơn
static func dusk() -> float: return float(Data.turtle.dusk_sec) + float(def().get("dusk", 0.0))
static func day_more() -> float: return float(def().get("day", 0.0))
static func of(b: String) -> Dictionary: return Data.beasts.items.get(b, {})
static func def() -> Dictionary: return of(id())
static func title(b: String) -> String: return String(of(b).get("name", "Cụ Rùa"))
static func short(b: String) -> String: return String(of(b).get("short", "Cụ Rùa"))

static func word() -> String: return "rùa" if id() == "turtle" else "cự thú"  # gọi trong câu nhắc

static func half_w(d: Dictionary, z: float, pad: float) -> float:  # nửa bề rộng đi được của sàn ở độ sâu z
	var rx := float(d.rim[0]) - pad; var rz := float(d.rim[1]) - pad; var p := float(d.pow)
	return rx * pow(maxf(0.0, 1.0 - pow(minf(1.0, absf(z) / rz), p)), 1.0 / p)
static func hold(d: Dictionary, x: float, z: float, pad: float) -> Vector2:  # kéo một điểm về trong mép sàn
	var rz := float(d.rim[1]) - pad; var q := clampf(z, -rz * 0.985, rz * 0.985); var w := half_w(d, q, pad)
	return Vector2(clampf(x, -w, w), q)
static func ring(d: Dictionary, n: int) -> PackedVector2Array:  # các điểm cách đều quanh mép sàn
	var c := Curve2D.new(); var p := 2.0 / float(d.pow)
	for i in 145:
		var a := TAU * i / 144.0; c.add_point(Vector2(signf(cos(a)) * pow(absf(cos(a)), p) * float(d.rim[0]), signf(sin(a)) * pow(absf(sin(a)), p) * float(d.rim[1])))
	var o := PackedVector2Array(); var l := c.get_baked_length()
	for i in n: o.append(c.sample_baked(l * i / n))
	return o
