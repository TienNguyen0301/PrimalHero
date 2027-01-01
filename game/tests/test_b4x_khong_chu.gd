extends "res://tests/bot_b4x.gd"
## Kiểm logic "chơi là hiểu". Chỉ kiểm được luật máy đo được; KHÔNG chứng minh game vui hay dễ hiểu (xem docs/b4x/THU_KHONG_CHU.md).
## Không tham số: kiểm tĩnh (chữ còn sót trong mã, dữ liệu chuyện, công tắc).
## ngay=1|2|3: bot chơi một ngày với khongchu=1, quét chữ trên màn, đếm màn che. ngay=N chu=1: cùng ngày đó, có chữ.
const CHU_TOI_DA := 4        # số chữ trong một bong bóng
const NUT_TOI_DA := 3        # "nhãn nút ngắn"
const THU_MUC := ["res://scripts/b4x"]
const FILE_THEM := ["res://scripts/turtle/turtle_hud.gd", "res://scripts/turtle/turtle_world.gd", "res://scripts/turtle/turtle_main.gd", "res://scripts/turtle/turtle_coach.gd", "res://scripts/turtle/turtle_talk.gd", "res://scripts/turtle/turtle_guide.gd", "res://scripts/turtle/night_screen.gd", "res://scripts/turtle/side_rail.gd", "res://scripts/turtle/hunt_poi.gd", "res://scripts/turtle/site.gd", "res://scripts/ui/story_hud.gd", "res://scripts/ui/hud.gd", "res://scripts/ui/coach.gd"]
var n: int = 0
var fails: int = 0
var ngay: int = 0
var chu: bool = false
var sot: Dictionary = {}      # "file | chữ" -> số lần thấy
var man: Array = []           # [tên màn, giây mở, đang đánh, cần]
var che: float = 0.0
var dung_la: float = 0.0      # game dừng mà không có màn nào
var _cur: int = 0       # mã của màn đang mở (màn đã đóng bị huỷ nên không giữ tham chiếu)
var _cur_ten: String = ""
var _quet: float = 0.0
var _truoc: Array = [false, 0.0]
var _thu_c: bool = false
var _het_luc: float = -1.0
var _buoc_thieu: Array = []
var _buoc_co: int = 0
var _mau_so: RegEx
var _xong_bao: bool = false

func ok(c: bool, s: String) -> void:
	n += 1; fails += 0 if c else 1; print(("  DAT  " if c else "  HONG  ") + s)

func _ready() -> void:
	for q in OS.get_cmdline_user_args():
		var k := q.split("=")
		if k.size() == 2: a[k[0]] = k[1]
	ngay = int(a.get("ngay", "0")); chu = a.get("chu", "0") == "1"
	if ngay == 0:
		set_process(false); set_physics_process(false); _tinh(); _ket(); return
	NoRead.force("khongchu", not chu)
	a["tu"] = str(ngay); a["quay"] = "1"; a["kieu"] = "lam"; a["seed"] = str(ngay * 10 + int(chu))
	super()
	tw.story_step.connect(_soi_buoc)
	print("B4X_KHONG_CHU ngày %d, %s chữ" % [ngay, "có" if chu else "không"])

func _ket() -> void:
	print("B4X_KHONG_CHU: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

# ---------------- chạy một ngày ----------------
func _soi_buoc(s: Dictionary, _i: int, _n: int) -> void:
	if s.is_empty() or Tribe.day() != ngay: return
	var pic: Array = tw.goal_now().get("pic", []); _buoc_co += 1
	if pic.is_empty() and s.type != "scene" or not pic.all(_co_icon): _buoc_thieu.append("%s %s" % [s.id, pic])

func _goal(w: World, p: Player) -> Vector3:  # có khoảnh khắc đang chờ thì dừng tay như người chơi thật, để nó được mở
	if (g as TurtleMain)._due != "" and not tw.in_fight(): return p.global_position
	return super(w, p)

func _physics_process(dt: float) -> void:
	if _xong_bao: return
	if g and g.open == null and tw and tw.player:
		_truoc = [tw.in_fight(), tw.player.move_input.length()]
		if not _thu_c and t > 8.0 and not tw._busy and (g as TurtleMain)._due == "": _thu_khoanh_khac()
	super(dt)
	if _het_luc > 0.0 and t >= _het_luc: _bao()

func _thu_khoanh_khac() -> void:  # ép một khoảnh khắc đúng lúc đang giữ cần, rồi đúng lúc đang đánh: đều không được mở
	var keys: Array = (Story.day().get("moment", {}) as Dictionary).keys()
	if keys.is_empty(): return
	_thu_c = true; var m := g as TurtleMain; var p := tw.player; var can := p.move_input; var ft := tw._fight_t; var bong: Dictionary = m.bub.q; var cho: Array = m.bub._line.duplicate()
	NoRead.force("khongchu", false)
	m._due = keys[0]; m._due_t = 0.0; p.move_input = Vector2(1, 0); tw._fight_t = 0.0
	for i in 2: m._moment(0.5)
	ok(m.open == null and m._due == keys[0], "đang giữ cần thì khoảnh khắc không mở"); _dong()
	m._due = keys[0]; m._due_t = 0.0; p.move_input = Vector2.ZERO; tw._fight_t = 1.0
	for i in 2: m._moment(0.5)
	ok(m.open == null and m._due == keys[0], "đang đánh thì khoảnh khắc không mở"); _dong()
	m._due = ""; m._due_t = 0.0; m.bub.q = bong; m.bub._line = cho; p.move_input = can; tw._fight_t = ft; NoRead.force("khongchu", not chu)
func _dong() -> void:
	if g.open: g.open.close()

func _process(d: float) -> void:
	super(d)
	if _xong_bao or g == null or not is_instance_valid(g) or tw == null: return
	var s := g.open; var id := 0 if s == null else s.get_instance_id()
	if id != _cur:
		if _cur_ten == "night_screen.gd" and s == null and _het_luc < 0.0: _het_luc = t + 6.0  # còn đợi xem sáng mai có gì che nữa
		_cur = id; _quet = 0.4; _cur_ten = "" if s == null else (s.get_script() as Script).resource_path.get_file()
		if s != null: man.append([_cur_ten, t, _truoc[0], _truoc[1]])
	if s != null: che += d
	elif get_tree().paused: dung_la += d
	_quet += d
	if _quet >= 0.5: _quet = 0.0; _quet_chu(get_tree().root, 1.0)

func _so_hop(s: String) -> bool:  # số, đồng hồ, quãng đường, "Cấp 3"
	if _mau_so == null: _mau_so = RegEx.new(); _mau_so.compile("^([\\d\\s.,:/+%×x\\-–!?]*(k|m|s)?|\\p{L}{1,4} \\d+( m)?)$")
	return _mau_so.search(s) != null

func _quet_chu(o: Node, alpha: float) -> void:
	if o is CanvasItem:
		if not (o as CanvasItem).visible: return
		alpha *= (o as CanvasItem).modulate.a
	elif o is CanvasLayer and not (o as CanvasLayer).visible: return
	elif o is Node3D and not (o as Node3D).visible: return
	var s := ""
	if o is Label: s = (o as Label).text
	elif o is Button: s = (o as Button).text
	elif o is RichTextLabel: s = (o as RichTextLabel).get_parsed_text()
	elif o is Label3D: s = (o as Label3D).text
	s = s.strip_edges()
	if s != "" and alpha > 0.05 and not _so_hop(s):
		var nut := false; var q := o; var chu_nha := ""
		while q:
			if q is Button: nut = true
			var sc: Script = q.get_script()
			if chu_nha == "" and sc != null and q != self: chu_nha = sc.resource_path.get_file()
			q = q.get_parent()
		if not (nut and s.split(" ", false).size() <= NUT_TOI_DA):
			var k := "%s | %s" % [chu_nha, s.replace("\n", " ").left(70)]; sot[k] = int(sot.get(k, 0)) + 1
	for c in o.get_children(): _quet_chu(c, alpha)

func _het() -> void: _bao()
func _end(_win: bool, why: String) -> void:
	ok(false, "bot không đi hết được ngày: " + why); _bao()

func _bao() -> void:
	if _xong_bao: return
	_xong_bao = true; finished = true
	var thoai := man.filter(func(q: Array) -> bool: return q[0] == "turtle_talk.gd")
	print("  màn che trong ngày: %d, tổng %.1f giây (bot chạm sau 2–4,5 giây mỗi màn)" % [man.size(), che])
	for q: Array in man: print("    t=%.0f %s%s" % [q[1], q[0], " (lúc đang đánh)" if q[2] else ""])
	ok(dung_la < 1.0, "game không dừng khi chẳng có màn nào (%.1f giây)" % dung_la)
	if chu:
		ok(thoai.size() <= 1, "có chữ: nhiều nhất một lần dừng vì lời thoại trong ngày (đếm %d)" % thoai.size())
		ok(thoai.size() >= 1, "có chữ: khoảnh khắc của ngày có mở (để chắc phép đếm có tác dụng)")
	else:
		ok(thoai.is_empty(), "không chữ: không lần nào dừng vì lời thoại (đếm %d)" % thoai.size())
		print("  chữ thấy trên màn (%d chỗ):" % sot.size())
		for k: String in sot: print("    " + k)
		ok(sot.is_empty(), "không chữ: không Label/Button/RichText nào hiện chữ ngoài phần thiết yếu")
	ok(thoai.all(func(q: Array) -> bool: return not q[2] and q[3] < 0.1), "lời thoại không mở lúc đang đánh hay đang giữ cần")
	ok(_thu_c, "đã ép thử mở khoảnh khắc lúc giữ cần và lúc đánh")
	ok(_buoc_co > 0 and _buoc_thieu.is_empty(), "mỗi bước đã đi qua (%d) đều có hình ở ô việc %s" % [_buoc_co, _buoc_thieu])
	var ban := ""
	for f in DirAccess.get_files_at("user://"): if f.begins_with("botb4x_lam_%s." % a.seed): ban += FileAccess.get_file_as_string("user://" + f)
	ok(ban != "" and not ban.contains("khongchu") and not ban.contains("khongtieng"), "công tắc thử không ghi vào bản lưu")
	_ket()

# ---------------- kiểm tĩnh ----------------
func _co_icon(k: String) -> bool: return ResourceLoader.exists("res://assets/ui/icons2/%s.png" % k)

func _tinh() -> void:
	NoRead.reset(); ok(not NoRead.on() and not NoRead.mute() and NoRead.t("a") == "a", "mặc định: công tắc tắt (chạy không kèm khongchu=1)")
	var am := AudioServer.is_bus_mute(0); NoRead.force("khongtieng", true); ok(NoRead.mute() and AudioServer.is_bus_mute(0), "khongtieng=1 tắt bus âm thanh chính"); NoRead.reset(); AudioServer.set_bus_mute(0, am)
	NoRead.force("khongchu", true); ok(NoRead.on() and NoRead.t("a") == "", "khongchu=1: NoRead.t trả rỗng"); NoRead.reset()
	_du_lieu(); _chu_trong_ma()

func _du_lieu() -> void:
	var goi := {}  # khoá được mã gọi thẳng bằng tên
	for f: String in _cac_file():
		var src := FileAccess.get_file_as_string(f); var re := RegEx.new(); re.compile("\"([a-z0-9_]+)\"")
		for m in re.search_all(src): goi[m.get_string(1)] = true
	var tong := 0
	for d in [1, 2, 3]:
		var D := Story.day(d); var mo: Dictionary = D.get("moment", {}); var P: Dictionary = D.get("pics", {}); var steps: Array = D.get("steps", [])
		ok(steps.size() >= 1 and steps.size() <= 6, "ngày %d: %d bước (nhiều nhất 6)" % [d, steps.size()])
		ok(mo.size() <= 1, "ngày %d: %d khoảnh khắc dừng game (nhiều nhất 1)" % [d, mo.size()]); tong += mo.size()
		var thieu: Array = []; var dung := {}
		for s: Dictionary in steps:
			for k: String in ["pic", "pic_tay"]:
				if (k == "pic" and s.type != "scene" and (s.get(k, []) as Array).is_empty()) or not (s.get(k, []) as Array).all(_co_icon): thieu.append("%s.%s" % [s.id, k])
			for k: String in s:
				if k == "say" or k.begins_with("say_") or k == "pass_say":
					var v := String(s[k]); dung[v] = true
					if not mo.has(v) and not P.has(v): thieu.append("%s.%s -> không có khoá '%s'" % [s.id, k, v])
		ok(thieu.is_empty(), "ngày %d: bước nào cũng có hình và khoá lời khớp %s" % [d, thieu])
		var mo_coi: Array = (mo.keys() + P.keys()).filter(func(k: String) -> bool: return not dung.has(k) and not goi.has(k))
		ok(mo_coi.is_empty(), "ngày %d: không khoá moment/pics mồ côi %s" % [d, mo_coi])
		ok((["night"] if d == 1 else ["morning", "night"]).all(func(k: String) -> bool: return P.has(k)), "ngày %d: có hình cho buổi sáng (từ ngày 2) và đầu đêm" % d)
		var xau: Array = []
		for k: String in P:
			var q: Dictionary = P[k]; var chu_ := String(q.get("text", "")).split(" ", false).size()
			if chu_ > CHU_TOI_DA: xau.append("%s: %d chữ" % [k, chu_])
			if (q.get("pics", []) as Array).is_empty() or not (q.pics as Array).all(_co_icon): xau.append("%s: thiếu hình %s" % [k, q.get("pics", [])])
		ok(xau.is_empty(), "ngày %d: bong bóng có hình, chữ nhiều nhất %d %s" % [d, CHU_TOI_DA, xau])
	ok(tong <= 3, "ba ngày: %d khoảnh khắc (nhiều nhất 3)" % tong)

func _cac_file() -> Array:
	var l: Array = []
	for d: String in THU_MUC:
		for f in DirAccess.get_files_at(d): if f.ends_with(".gd") and f not in ["no_read.gd", "unlock_screen.gd"]: l.append(d + "/" + f)
	return l + FILE_THEM.filter(func(f: String) -> bool: return FileAccess.file_exists(f))

func _than(f: String, ten: String) -> String:  # thân một hàm
	var src := FileAccess.get_file_as_string(f); var i := src.find("func %s(" % ten)
	if i < 0: return ""
	var j := src.find("\nfunc ", i + 5); var k := src.find("\nstatic func ", i + 5)
	if j < 0 or k >= 0 and k < j: j = k
	return src.substr(i, (j if j > 0 else src.length()) - i)

## Mọi chỗ đưa chữ lên màn (vẽ tay, Label, thông báo) trong các file ba ngày đầu mà chưa qua NoRead.t().
## Soát theo dòng nên có thể báo thừa: chỗ nào đúng là thiết yếu thì ghi "# chu-thiet-yeu" cuối dòng.
func _chu_trong_ma() -> void:
	var say := "NoRead" in _than("res://scripts/b4x/notice_queue.gd", "say")
	var toast := say or "NoRead" in _than("res://scripts/turtle/turtle_hud.gd", "toast")
	var banner := say or "NoRead" in _than("res://scripts/turtle/turtle_hud.gd", "_banner")
	var ve := RegEx.new(); ve.compile("draw_string(_outline)?\\(|draw_multiline_string|\\b_text\\(|UiKit\\.(label|one)\\(|\\.text = |Notice\\.say\\(|\\b(toast|hint|banner)(\\.emit)?\\(")
	var lit := RegEx.new(); lit.compile("\"((?:[^\"\\\\]|\\\\.)*)\"")
	var la := RegEx.new(); la.compile("[^\\x00-\\x7F]|[A-Za-z]{2,} [A-Za-z]{2,}|^[A-Z][a-z]{2,}")
	var theo: Dictionary = {}; var tong := 0; var re_so := RegEx.new(); re_so.compile("UiKit\\.label\\(\"\\d*\",")  # nhãn tạo sẵn để trống hay số
	for f: String in _cac_file():
		var src := FileAccess.get_file_as_string(f); var bien: Array = []; var re := RegEx.new(); re.compile("(\\w+)\\s*:?=\\s*NoRead\\.t\\(")
		for m in re.search_all(src): bien.append(m.get_string(1))
		var ham := ""; var i := 0
		for dong in src.split("\n"):
			i += 1; var s := dong.strip_edges()
			if s.begins_with("func ") or s.begins_with("static func "): ham = s.get_slice("func ", 1).get_slice("(", 0)
			if s.begins_with("#") or s.begins_with("signal ") or "NoRead." in dong or "chu-thiet-yeu" in dong: continue
			var ma := dong.get_slice("  #", 0).strip_edges(); var v := ve.search(ma)
			if v == null or ham in ["_text", "_txt"]: continue
			if ma.begins_with("func ") and ma.ends_with(":") or re_so.search(ma) != null: continue
			var goi := v.get_string()
			if toast and ("toast" in goi or "hint" in goi) or banner and "banner" in goi or say and "Notice.say" in goi: continue
			var co_chu := lit.search_all(ma).any(func(m: RegExMatch) -> bool:
				var x := m.get_string(1); return not x.begins_with("#") and not x.begins_with("res://") and la.search(x.replace("%d", "").replace("%s", "").replace(" m", "")) != null)
			var boc := bien.any(func(b: String) -> bool: var r := RegEx.new(); r.compile("\\b%s\\b" % b); return r.search(ma) != null)
			if not co_chu and (boc or "str(" in ma or "%d" in ma or "_short(" in ma): continue
			var ten := f.trim_prefix("res://scripts/")
			if not theo.has(ten): theo[ten] = []
			theo[ten].append("%4d %s %s" % [i, "chữ " if co_chu else "biến", ma.substr(maxi(0, v.get_start() - 20), 110)]); tong += 1
	print("  CHỮ CÒN SÓT trong mã (chữ = câu viết sẵn; biến = chữ lấy từ biến hay dữ liệu, cần soát):")
	for ten: String in theo:
		print("   %s: %d" % [ten, theo[ten].size()])
		for q: String in theo[ten]: print("     " + q)
	ok(tong == 0, "không còn chỗ đưa chữ lên màn chưa bọc NoRead.t (còn %d chỗ ở %d file)" % [tong, theo.size()])
