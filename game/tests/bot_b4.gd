extends "res://tests/bot_rua.gd"
## Bot cổng .8: bốn kiểu chơi (A thám hiểm, B thợ săn, C xây dựng, D thuần thú) chơi bằng luật thật từ ngày 1 tới 55.
## Không quảng cáo, không cửa hàng, không quà ngày, không chỉnh số kinh tế. Thua quá 5 lần liền ở một đêm thì dừng và ghi nguyên nhân.
## Tham số: who=A|B|C|D seed=7 from=1 to=55 [ck=<thư mục tuyệt đối>] [on=all|trail|off] [day_real=900] [day_game=2400]
## from>1 nạp <ck>/<who>_<seed>_d<from>.json do lượt trước ghi ở sáng ngày đó.
const THUA_LIEN := 5
const SUA_TRUOC := ["fence", "tower", "spire", "bronze", "bench"]  # nhà hỏng: phòng thủ sửa trước, kẻo gỗ cạn vào nhà khác rồi đêm sau thua tiếp
## loai: thứ tự loại mục tiêu; lui: lối khi ngày chưa có loại (công tắc tắt); xay: [nhà, cấp] dồn trước; vk: vũ khí ưa; thu: thú ưa; cu: cự thú ưa; dan: việc dân làng
const KIEU := {
	"A": {"ten": "thám hiểm", "loai": ["R", "D", "M", "A"], "lui": "danger", "xay": [["bench", 1], ["store", 3], ["bench", 3], ["pen", 3]], "vk": ["rang", "bow"], "thu": ["phoenix", "lizard", "zebra"], "cu": ["triceratops"], "dan": {"bup": "tower", "meo": "pen", "veo": "store", "gam": "fence"}},
	"B": {"ten": "thợ săn", "loai": ["A", "D", "R", "M"], "lui": "danger", "xay": [["bench", 5], ["forge", 3], ["kitchen", 3]], "vk": ["spear", "xbow"], "thu": ["jaguar", "nghe", "rhino"], "cu": ["mammoth", "pangolin"], "dan": {"bup": "tower", "meo": "pen", "veo": "store", "gam": "fence"}},
	"C": {"ten": "xây dựng", "loai": ["M", "R", "D", "A"], "lui": "danger", "xay": [["bench", 1], ["home", 5], ["lumber", 5], ["quarry", 5], ["fence", 5], ["spire", 5]], "vk": ["sling", "blow"], "thu": ["goat", "skullbird", "ankylo"], "cu": [], "dan": {"bup": "lumber", "meo": "quarry", "veo": "store", "gam": "fence"}},
	"D": {"ten": "thuần thú", "loai": ["D", "A", "R", "M"], "lui": "safe", "xay": [["bench", 1], ["pen", 3], ["bench", 3], ["fence", 3]], "vk": ["bow", "blow"], "thu": [], "cu": ["triceratops"], "dan": {"bup": "tower", "meo": "pen", "veo": "store", "gam": "fence"}},
}

var kieu := "A"
var cfg: Dictionary = {}
var tribe_sc: Script
var tag := ""
var ck_dir := ""
var den := 55
var cur_day := 0
var rec: Dictionary = {}
var streak: Dictionary = {}
var dai_nhat := 0
var chon_n: Dictionary = {}
var cho_sang := -1
var day_t0 := 0.0
var day_ms := 0
var ms0 := 0
var poi_ref: HuntPoi
var had_chest := false
var bo_dau := 0.0
var bo_ngay := 0
var dich_cu := Vector3.INF
var khoa := ""
var khoa_t := 0.0
var _r: PackedVector3Array
var _r_to := Vector3.INF
var _r_at := 0
var co_today := false
var co_kind := false
var doi_con := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); a[k[0]] = k[1]
	kieu = String(a.get("who", "A")); assert(KIEU.has(kieu)); cfg = KIEU[kieu]
	a["who"] = "thuong"; a["mode"] = "play"; a["max"] = "100000000"; a["log"] = "1000000000"
	tribe_sc = load("res://scripts/turtle/tribe.gd")
	for m: Dictionary in tribe_sc.get_script_method_list():
		if m.name == "today": co_today = true
		if m.name == "kind_of": co_kind = true
	var sw: String = a.get("on", "all")
	for k: String in ["trail", "vein", "alpha", "chest"]: Data.poi.on[k] = sw == "all" or sw == "trail" and k == "trail"
	den = int(a.get("to", "55")); var tu := int(a.get("from", "1")); tag = "%s_%s" % [kieu, a.get("seed", "7")]; a.erase("from")
	ck_dir = String(a.get("ck", ProjectSettings.globalize_path("user://ck"))); DirAccess.make_dir_recursive_absolute(ck_dir)
	Progress.mode = "rua"; Progress.store = SaveStore.new("user://b4_%s.json" % tag); Progress.load_source = "new"
	if tu > 1:
		var f := FileAccess.get_file_as_string("%s/%s_d%d.json" % [ck_dir, tag, tu]); var d: Variant = JSON.parse_string(f) if f != "" else null
		if not d is Dictionary: print("BOT LỖI không có bản lưu chia đoạn ngày %d của %s ở %s" % [tu, tag, ck_dir]); get_tree().quit(2); return
		Progress.s = SaveStore.validate(d.s); Progress._auto_equip(); streak = d.streak; dai_nhat = int(d.dai)
	else:
		Progress.s = SaveStore.fresh(); Progress.s.hero = "roc"
	Progress.s.settings.music = 0.0; Progress.s.settings.sfx = 0.0; seed(int(a.get("seed", "7")) * 1000 + tu)
	ms0 = Time.get_ticks_msec(); day_ms = ms0
	print("BOT bắt đầu kiểu=%s (%s) seed=%s từ=%d tới=%d công tắc=%s econ_today=%s" % [kieu, cfg.ten, a.get("seed", "7"), tu, den, sw, co_today])
	_start(); set_physics_process(true)
	tw.night_done.connect(_on_night)
	tw.chapter_done.connect(func() -> void: streak.clear(); _chup(true))
	_new_day()

# ---------------- interface .4, lui được khi chưa có ----------------
func _today() -> Dictionary:
	if not co_today: return {}
	var d: Variant = tribe_sc.call("today")
	return d if d is Dictionary else {}
func _kind_of(route: String) -> String: return String(tribe_sc.call("kind_of", route)) if co_kind else ""

func _chon_loi() -> String:
	var k: Dictionary = _today().get("kinds", {}); var best := ""; var bd := 99
	for r: String in ["safe", "danger"]:
		var i: int = (cfg.loai as Array).find(String(k.get(r, "")))
		if i >= 0 and i < bd: bd = i; best = r
	if best != "": return best
	if kieu == "D" and Progress.trail_today() == "": return "safe"
	return String(cfg.lui)

# ---------------- sổ từng ngày ----------------
func _new_day() -> void:
	cur_day = Tribe.day(); day_t0 = t; day_ms = Time.get_ticks_msec()
	rec = {"ngay": cur_day, "kb": Tribe.script_day(), "vung": Tribe.stage(), "cap_loai": {}, "chon": "", "loai": "", "xong": false, "thua": 0, "dem": 0, "tre": 0}
	rec["late0"] = late_n; had_chest = false; bo_ngay = 0; dich_cu = Vector3.INF
	_sang()

func _sang() -> void:  # việc buổi sáng như người chơi bấm trong màn: thú, dân làng
	for id: String in cfg.thu:
		if Progress.mount_owned(id) and id in Tribe.mounts():
			if Progress.mount_id() != id: Progress.ride(id)
			break
	for w: String in cfg.dan:
		if Tribe.d().flags.has(w) and Tribe.job_of(w) == "": Tribe.assign(w, String(cfg.dan[w]))

func _chup(win: bool) -> void:
	var cap := 0
	for v: Variant in Progress.s.gear.values(): cap += int(v)
	var bac := 0
	for id: String in Progress.s.weapons: bac = maxi(bac, Progress.tier(id))
	var mw := Progress.main_weapon()
	rec.merge({"go": Progress.have("wood"), "da": Progress.have("stone"), "so": Progress.have("gold"), "loi": Progress.have("core"), "do": cap, "vk_bac": bac, "vk_chinh": "%s %d.%d" % [mw, Progress.tier(mw), Progress.sub_lv(mw)] if mw != "" else "", "thu": Tribe.mounts().size(), "cap": int(Progress.s.level), "luc": Progress.power(), "lang": _lang(), "thang": win}, true)

func _on_night(win: bool, bn: bool) -> void:
	_chup(win); rec.dem += 1
	var key := "siege" if tw.siege_lost else ("boss%d" % Tribe.stage() if bn else "day%d" % Tribe.day())
	if win: streak.clear(); return
	rec.thua += 1; streak[key] = int(streak.get(key, 0)) + 1; dai_nhat = maxi(dai_nhat, int(streak[key]))
	if int(streak[key]) > THUA_LIEN:
		print("BOT DỪNG thua %d lần liền ở %s: ngày %d (kịch bản %d, vùng %d), kho %s, Vỏ Sò %d, Lõi %d, làng %s, vũ khí %s, trang bị %s, cấp %d, lực %d" % [streak[key], key, Tribe.day(), Tribe.script_day(), Tribe.stage(), _vi(), Progress.have("gold"), Progress.have("core"), _lang(), Progress.s.weapons, Progress.s.gear, Progress.s.level, Progress.power()])
		xong_bot(false, "thua hơn %d lần liền ở %s" % [THUA_LIEN, key])

func _ghi_ngay() -> void:
	rec["giay"] = int(t - day_t0); rec["may"] = snappedf((Time.get_ticks_msec() - day_ms) / 1000.0, 0.1); rec.tre = late_n - int(rec.late0); rec.erase("late0")
	if not rec.has("go"): _chup(true)
	if rec.loai != "": chon_n[rec.loai] = int(chon_n.get(rec.loai, 0)) + 1
	print("NGAY " + JSON.stringify(rec))

func _ghi_ck() -> void:
	var s := JSON.stringify({"s": Progress.s, "streak": streak, "dai": dai_nhat})
	var f := FileAccess.open("%s/%s_d%d.json" % [ck_dir, tag, Tribe.day()], FileAccess.WRITE); f.store_string(s); f.close()

func xong_bot(win: bool, why: String) -> void:
	if finished: return
	finished = true
	if rec.has("go") and not win: _ghi_ngay()
	print("TONG " + JSON.stringify({"kieu": kieu, "seed": a.get("seed", "7"), "dat": win, "vi_sao": why, "ngay_cuoi": Tribe.day(), "vung": Tribe.stage(), "thua_tong": lose_n, "chuoi_thua_dai_nhat": dai_nhat, "chon": chon_n, "tre": late_n, "guc": Progress.s.stats.deaths, "giay_game": int(t), "giay_may": int((Time.get_ticks_msec() - ms0) / 1000.0)}))
	print("BOT KẾT THÚC %s: %s" % ["ĐẠT" if win else "HỎNG", why])
	Engine.time_scale = 1.0
	for k: String in Data.poi.on: Data.poi.on[k] = false
	get_tree().quit(0 if win else 1)

# ---------------- vòng kiểm ----------------
func _process(d: float) -> void:
	super(d)
	if finished or tw == null or not is_instance_valid(tw): return
	if tw.cyc.phase == DayCycle.P.NIGHT: tw.ham = {}; cho_sang = Tribe.day()  # né lỗi có sẵn: đang gõ búa mà thắng trùm
	if cho_sang >= 0 and (Tribe.day() != cho_sang or tw.cyc.phase == DayCycle.P.NIGHT): cho_sang = -1 if Tribe.day() != cho_sang else cho_sang
	if cho_sang >= 0 and Tribe.prep_state() == "prep": cho_sang = -1  # thua trùm rồi chọn chuẩn bị thêm: về sáng CÙNG ngày, không có ngày mới để chờ
	_theo_doi()
	if Tribe.day() != cur_day and not tw._busy and tw.cyc.phase == DayCycle.P.MORNING:
		cho_sang = -1; _ghi_ngay(); _ghi_ck()
		if Tribe.day() > den: xong_bot(true, "tới hết ngày %d" % den); return
		_new_day()
	var kk := "%d %d %s %s %s" % [Tribe.day(), tw.cyc.phase, tw.at, g.open.get_script().resource_path if g.open else "", Tribe.prep_state()]
	if kk != khoa: khoa = kk; khoa_t = t
	elif t - khoa_t > 900.0: _treo("đứng nguyên một trạng thái 900 giây game")
	if t - day_t0 > float(a.get("day_game", "2400")): _treo("một ngày quá %s giây game" % a.get("day_game", "2400"))
	if (Time.get_ticks_msec() - day_ms) / 1000.0 > float(a.get("day_real", "900")): _treo("một ngày quá %s giây máy" % a.get("day_real", "900"))

func _treo(why: String) -> void:
	print("BOT TREO %s: ngày %d pha %d ở %s, màn %s, vị trí %s, chỉ dẫn %s, kho %s, làng %s" % [why, Tribe.day(), tw.cyc.phase, tw.at, g.open.get_script().resource_path if g.open else "-", tw.player.global_position.snappedf(0.1), tw.guide.goal.get("text", ""), _vi(), _lang()])
	xong_bot(false, why)

func _theo_doi() -> void:  # ghi loại đã đi và mục tiêu đã xong chưa
	if tw.at != "hunt" or tw.def.is_empty() or tw.def.has("prep"): return
	var r := String(Tribe.d().route)
	if rec.chon == "":
		rec.chon = r if Tribe.needs_route() else "một lối"
		rec.cap_loai = _today().get("kinds", {})
		var k := _kind_of(r)
		rec.loai = k if k != "" else ("" if not Tribe.needs_route() else ("trail" if tw.poi and String(tw.poi.q.get("kind", "")) == "trail" else r))
	if tw.poi and tw.poi != poi_ref:
		poi_ref = tw.poi
		poi_ref.done.connect(func(_k: String, _i: String) -> void: rec.xong = true)
	var k2 := _kind_of(r)
	if tw._special.has("chest"): had_chest = true
	elif had_chest and k2 in ["R", ""] and rec.loai != "trail": rec.xong = true
	if k2 == "M":
		for i in tw.def.get("goals", []).size():
			var gl: Dictionary = tw.def.goals[i]
			if i == tw.def.goals.size() - 1 and int(tw.goal_n.get(i, 0)) >= int(gl.n): rec.xong = true

# ---------------- tiêu và xây ----------------
func _spend() -> void:  # không quà ngày, không cửa hàng. Vũ khí ưa nâng trước, rồi món rẻ nhất
	var g0 := Progress.have("gold")
	for id: String in Data.tgear.items:
		if Progress.tg_open(id): Progress.tg_make(id)
	tw.dress_turtle()
	for id: String in cfg.vk:
		if Progress.s.weapons.has(id): Progress.carry_at("stone", id); break
	var go := true
	while go:
		go = false; var best: Array = []; var bv := 1 << 60
		for q: Array in Progress.s.equipped.map(func(i: String) -> Array: return ["weapon", i]) + Data.gear.slots.keys().map(func(i: String) -> Array: return ["gear", Progress.worn(i)]) + Progress.s.tworn.values().map(func(i: String) -> Array: return ["tgear", i]) + [["mount", Progress.mount_id()]]:
			if q[1] == "" or not Progress.can_up(q[0], q[1]): continue
			var v := _gia(q) / (4 if q[1] in cfg.vk else 1)
			if v < bv: bv = v; best = q
		if not best.is_empty():
			var g1 := Progress.have("gold"); var ok := (Progress.evolve(best[1]) if best[0] in ["weapon", "gear"] and Progress.at_edge(best[1]) else Progress.level_item(best[0], best[1])); spent[best[0]] += g1 - Progress.have("gold"); go = ok
	paid += g0 - Progress.have("gold")

func _viec_xay() -> String:  # ô nên bỏ đồ vào: sửa nhà hỏng, rồi danh sách dồn trước của kiểu, rồi thứ tự chung (bot_rua._o_xay)
	for id: String in SUA_TRUOC + Data.buildings.order.filter(func(q: String) -> bool: return not q in SUA_TRUOC):
		if Tribe.broken(id) and tw.has_plot(id) and Tribe.shown(id) and Tribe.can_give(id) != "": return id
	for q: Array in cfg.xay:
		var id: String = q[0]
		if tw.has_plot(id) and Tribe.shown(id) and Tribe.lv(id) < mini(int(q[1]), Tribe.max_lv()) and Tribe.can_give(id) != "": return id
	return _o_xay()

# ---------------- đi ----------------
func _di(pos: Vector3, q: Vector3) -> Vector3:  # đường đi nhớ lại mỗi 12 khung, đỡ dò đường mỗi khung
	_r_at -= 1
	if _r_at <= 0 or q.distance_to(_r_to) > 0.6: _r_at = 12; _r_to = q; _r = tw.guide.path(pos, q)
	return tw.guide.ahead(pos, _r) if _r.size() > 2 else q

func _dich() -> Vector3:  # chỗ mục tiêu của ngày; INF = không có việc riêng, đi theo mũi tên
	var k := _kind_of(String(Tribe.d().route))
	if tw.poi and k != "M":
		var am := tw.poi.aim()
		if am.has("p"): return am.p
		var ds: Array = tw.poi.targets().filter(func(q: Dictionary) -> bool: return not bool(q.get("done", false)))
		if not ds.is_empty(): return ds[0].p
	if k == "R" and tw._special.has("chest"): return tw.special_pos("chest")
	if k == "M" and tw.bag_n() < Tribe.cap() and not rec.xong:
		var mat := String(_today().get("mat", "wood")); var n := tw.nearest_node(mat, tw.player.global_position)
		if n.has("p"): return n.p
	return Vector3.INF

func _goal(w: World, p: Player) -> Vector3:
	var pos := p.global_position; var ph := tw.cyc.phase
	if tw.at == "back":
		rush = false
		if ph == DayCycle.P.NIGHT: return super(w, p)
		if cho_sang >= 0: return pos
		if Tribe.day() != cur_day: return pos
		if ph == DayCycle.P.MORNING and doi_con != cur_day and not Beast.free_lay():
			for b: String in cfg.cu:
				if Beast.owned(b):
					if Beast.id() != b and tw.can_rearrange(): doi_con = cur_day; tw.swap_beast(b); return pos
					break
		var id := _viec_xay()
		if id != "": return _di(pos, tw.plot_pos(id)) if pos.distance_to(tw.plot_pos(id)) > 0.6 else pos
		if ph == DayCycle.P.DAY and tw.cyc.left < 45.0:
			if tw.near_spot == "bell": g.show_screen("bell")
			return _di(pos, TurtleWorld.BACK + Vector3(1.4, 0, -3.0))
		return _di(pos, tw.exit_pos())
	var gd := tw.guide as TurtleGuide
	if ph == DayCycle.P.DAY and not gd.red and bo_ngay != cur_day:
		var d := _dich()
		if d != Vector3.INF:
			rush = false
			if d.distance_to(dich_cu) > 1.5: dich_cu = d; bo_dau = 0.0
			bo_dau += get_physics_process_delta_time()
			if bo_dau <= 75.0: return _di(pos, d)
			bo_ngay = cur_day; print("BOT ngày %d: bỏ mục tiêu, 75 giây không xong đích %s (cách %.1f m)" % [cur_day, d.snappedf(0.1), pos.distance_to(d)])
	return super(w, p)

func _screen() -> void:
	var s := g.open
	if s is RouteScreen: s.close(); s.on_pick.call(_chon_loi())
	elif s is ChapterScreen: s._go()
	elif s is VillagerScreen: s.close()
	elif s is HunterScreen: s.close(); s.on_pick.call("roc")
	elif s is NestScreen: s.close(); s.on_pick.call(true)
	elif s is NightScreen:
		s.close(); var boss_thua: bool = s.boss and not s.win
		if boss_thua and int(streak.get("boss%d" % Tribe.stage(), 0)) % 3 == 2: s.on_prep.call()  # thua hai lần thì về sáng gom thêm rồi đánh
		else: s.on_next.call()
	elif s is LevelUpScreen: s._pick(s.ids[0])
	elif s is TurtleTalk: s.next()
	else: s.close()
