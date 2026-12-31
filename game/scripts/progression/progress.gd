extends Node
## Nguồn sự thật của kinh tế và tiến trình. UI chỉ đọc và gọi hàm ở đây, không tự sửa số.
signal wallet_changed
signal xp_changed
signal level_up(level: int)
signal weapons_changed
signal stats_changed
signal quest_changed
signal quest_done(q: Dictionary)
signal toast(text: String, icon: String)
signal loot(icon: String, big: String, small: String, color: Color)  # nhặt được đồ, chỉ chế độ Lưng Rùa
signal save_problem(source: String)

var store: SaveStore = SaveStore.new()
var s: Dictionary = SaveStore.fresh()
var pending_levels: int = 0
var last_back: int = 0  # số Vỏ Sò vừa hoàn khi mua hay rèn, để màn đang mở ghi lại (không lưu)
var load_source: String = "new"
var mode: String = "classic":
	set(v): mode = v; Data.set_mode(v == "rua")
# "classic": Primal Hero bản cũ, "rua": Làng Trên Lưng Rùa. Mỗi chế độ một file lưu.
var riding: bool = false  # đang cưỡi lợn đi săn
var _snap: Dictionary = {}  # chế độ rùa chỉ ghi trạng thái lúc sáng gần nhất. Đây là mốc đã nằm trên đĩa (hoặc vừa nạp lên), chỉ _put đổi được
var _wait: Dictionary = {}  # mốc sáng chưa ghi được, chờ lần ghi sau; trống là không nợ gì

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func set_mode(m: String) -> void:
	if m != mode:
		mode = m; store = SaveStore.new("user://save_rua.json" if m == "rua" else "user://save.json")

func load_game() -> void:
	var r := store.load_save()
	s = r.data
	if r.source == "new" and mode == "rua": B4x.begin(s)  # chưa từng có bản lưu: lượt chơi mới theo lịch mới
	_auto_equip(); _backfill(); load_source = r.source; pending_levels = int(s.rua.get("lv_wait", 0)) if mode == "rua" else 0; _snap = s.duplicate(true); _wait = {}
	if load_source in ["backup", "partial", "reset"]:
		save_problem.emit(load_source)

func new_game() -> void:
	var keep: Dictionary = s.settings.duplicate(); var who: Dictionary = s.profile.duplicate()  # tên và ảnh là của người chơi, chơi lại vẫn giữ
	var hero: String = s.hero
	s = SaveStore.fresh(); B4x.begin(s); s.settings = keep; s.profile = who; s.hero = hero; pending_levels = 0; _wait = s.duplicate(true)
	save()

func save() -> bool:
	if Data.error != "": return false  # file dữ liệu của game hỏng thì bản lưu nạp lên không tin được: không ghi
	if mode == "rua" and not _mark().is_empty(): return _put(_mark().duplicate())
	return store.save(s)
func _mark() -> Dictionary: return _snap if _wait.is_empty() else _wait  # mốc sáng mới nhất, đã ghi hay còn chờ
func _put(d: Dictionary) -> bool:  # ghi một mốc sáng; ghi xong mới coi là mốc trên đĩa, hỏng thì _snap và _wait giữ nguyên
	d.settings = s.settings.duplicate(); d.profile = s.profile.duplicate()
	if Data.error != "" or not store.save(d): return false
	_snap = d; _wait = {}; return true

func commit() -> bool:  # chốt buổi sáng: từ đây tắt máy mở lại sẽ về đúng lúc này
	if mode == "rua": s.rua["lv_wait"] = pending_levels  # ghi giữa ngày lúc đang chờ chọn nâng cấp: mở lại vẫn còn lượt
	_herd_in(); _wait = s.duplicate(true)
	var ok := save()
	if not ok: toast.emit("Chưa ghi được bản lưu, đừng tắt game", "warn")  # bản cũ trên đĩa vẫn còn nguyên
	return ok

func _herd_in() -> void:  # dấu chân tắt: con nào vừa đủ điều kiện thì vào đàn cùng mốc này. herd_new để new_mounts báo đúng một lần
	if mode != "rua": return
	if not bool(Data.poi.on.trail):
		for id: String in Tribe.mounts():
			if not s.mounts.has(id): s.mounts[id] = 1; s.rua.get_or_add("herd_new", []).append(id)
	if s.mounts.has(s.rua.trail): s.rua.trail = ""  # con đang theo dấu mà đã có thì thôi theo

func _notification(w: int) -> void:
	if w == NOTIFICATION_APPLICATION_PAUSED or w == NOTIFICATION_WM_GO_BACK_REQUEST or w == NOTIFICATION_WM_CLOSE_REQUEST:
		if load_source != "new" or s.stats.kills > 0:
			save()

# --- chỉ số ---
func up(id: String) -> float: return float(s.upgrades.get(id, 0)) * float(Data.prog.upgrades[id].add)
func max_hp() -> int: return int(Data.prog.hp_base) + int(Data.prog.hp_per_level) * (int(s.level) - 1) + int(up("hp")) + int(gear_sum("hp")) + (Tribe.home_hp() if mode == "rua" else 0) + (roundi(int(s.level) * float(Data.prog.hp_per_level) * 0.3 + int(Data.prog.hp_base) * 0.3) if mode == "rua" and Tribe.hunter() == "gam" else 0)
func pace(k: String) -> float: return float(Data.turtle.pace[k]) if mode == "rua" else 1.0  # nhịp riêng của chế độ Lưng Rùa, bản cũ giữ nguyên
func move_speed() -> float: return float(Data.prog.move_speed) * (1.0 + up("speed") + gear_sum("speed")) * pace("run") * ({"meo": 1.12, "veo": 1.18}.get(Tribe.hunter(), 1.0) if mode == "rua" else 1.0) * (mount_stat("speed") if riding else 1.0)
func armor() -> float: return up("armor") + gear_sum("armor") + (mount_stat("armor") if riding else 0.0)
func crit() -> float: return float(Data.weapons.crit_chance) + up("crit") + gear_sum("crit")
func pickup_radius() -> float: return float(Data.prog.pickup_radius) * pace("magnet") + up("magnet") + gear_sum("magnet")
func main_weapon() -> String:  # món ở ô chính; ô chính để trống thì lấy món đang mang đầu tiên
	return String(s.load.stone) if s.load.stone != "" else (String(s.equipped[0]) if not s.equipped.is_empty() else "")
func skill_id() -> String:  # kỹ năng chủ động đi theo vũ khí ở ô chính
	if mode != "rua": return String(s.skill)
	var w := main_weapon(); return String(Data.weapons.fam[w if Data.is_fam(w) else "sling"].skill)  # chưa cầm gì thì tính như Ná
func skill_def() -> Dictionary: return Data.skills.items[skill_id()] if mode == "rua" else Data.prog.skill
func skill_lv(id: String = "") -> int:
	if mode != "rua": return 1
	if id == "": id = skill_id()
	return maxi(int(s.skills.get(id, 0)), 1 if skill_owner(id) != "" else 0)  # có vũ khí là có sẵn kỹ năng cấp 1
func skill_owner(id: String) -> String:  # loại vũ khí đang có mang kỹ năng này, "" nếu chưa có
	for w: String in Data.weapons.fam_order:
		if s.weapons.has(w) and Data.weapons.fam[w].skill == id: return w
	return ""
func skill_mult() -> float: return (1.0 + up("dmg") + gear_sum("dmg")) * (1.0 + float(Data.skills.per) * (skill_lv() - 1))
func skill_cd() -> float: return float(skill_def().cooldown) * (1.0 - up("skill")) * (1.0 - float(Data.skills.cd_per) * (skill_lv() - 1))
# --- bậc và cấp: s.weapons[loại], s.gear[ô] là tổng số cấp 1..80, cứ 10 cấp là một bậc. Vũ khí và trang bị chung luật này ---
func rule() -> Dictionary: return Data.weapons.fam_rule
func _bag(id: String) -> Dictionary: return s.gear if Data.is_gear(id) else s.weapons
func tier(id: String) -> int: return clampi((int(_bag(id).get(id, 1)) - 1) / int(rule().step) + 1, 1, 8)
func sub_lv(id: String) -> int: return (int(_bag(id).get(id, 1)) - 1) % int(rule().step) + 1
func fam_k(lv: int) -> float:  # sức mạnh của tổng số cấp: mỗi cấp +2,5%, lên bậc thì hơn món cấp 10 cũ 10%
	var n := int(rule().step); var t := (lv - 1) / n; return (1.0 + float(rule().per_level) * ((lv - 1) % n)) * pow((1.0 + float(rule().per_level) * (n - 1)) * float(rule().evolve), t)
func tier_open() -> int:  # bậc cao nhất được lên, theo các trùm đã hạ
	var f: Dictionary = s.rua.flags; var t := 1
	for q: Array in rule().gate:
		if not f.has(q[0]): break
		t += 1
	return t
func at_edge(id: String) -> bool: return (Data.is_fam(id) or Data.is_gear(id)) and _bag(id).has(id) and sub_lv(id) == int(rule().step) and tier(id) < 8  # đủ cấp 10, bước kế là tiến hoá
func evolve_wait(id: String) -> String:  # tên con phải hạ trước khi tiến hoá, "" nếu được phép rồi
	return "" if tier(id) < tier_open() else String(rule().gate[tier(id) - 1][1])
func loved(id: String) -> bool: return Data.is_fam(id) and id == main_weapon() and Data.weapon(id).hero == Tribe.hunter()  # hero cầm đúng loại hợp mình ở ô chính
func weapon_mult(id: String) -> float:
	var g := 1.0 + up("dmg") + gear_sum("dmg")  # một nhóm cộng duy nhất: nâng cấp, đồ, rồi cả bàn chế tạo, lò rèn, dân (không nhân hai nhóm với nhau)
	if not Data.is_fam(id): return CombatMath.weapon_mult(int(s.weapons.get(id, 1)), float(Data.weapons.per_level)) * (g + (Tribe.weapon_bonus() - 1.0 if mode == "rua" else 0.0))
	return fam_k(int(s.weapons.get(id, 1))) * (g + Tribe.weapon_bonus() - 1.0) * (float(rule().love) if loved(id) else 1.0)
func weapon_cd(id: String) -> float: return float(Data.weapon(id).cooldown) * (float(rule().side_cd) if Data.is_fam(id) and id != main_weapon() else 1.0) / (1.0 + up("rate") + gear_sum("rate")) / pace("rate")
func weapon_radius(id: String) -> float: return float(Data.weapon(id).radius) * (1.0 + up("area"))
func weapon_model(id: String) -> String:
	return String(Data.weapon(id).model) + ("_lv5" if not Data.weapon(id).has("one") and int(s.weapons.get(id, 1)) >= int(Data.weapons.model_level) else "")

func weapon_shot(id: String) -> String: return String(Data.weapon(id).get("shot", weapon_model(id)))  # thứ bay ra: mũi tên, phi tiêu, hay chính món đó

# --- XP ---
func xp_need() -> int: return CombatMath.xp_need(int(s.level), float(Data.prog.xp_base), float(Data.prog.xp_pow))

func add_xp(n: int) -> void:
	s.xp += maxi(0, n)
	while s.xp >= xp_need():
		s.xp -= xp_need(); s.level += 1; pending_levels += 1
		var w: String = Data.prog.unlock_weapon.get(str(s.level), "")
		if w != "" and mode != "rua":  # chế độ rùa: bom lửa lấy từ bàn chế tạo
			grant_weapon(w)
		level_up.emit(s.level)
	xp_changed.emit()

func upgrade_choices(rng: RandomNumberGenerator) -> Array[String]:
	var pool: Array[String] = []
	for k: String in Data.prog.upgrades:
		var u: Dictionary = Data.prog.upgrades[k]
		if int(s.upgrades.get(k, 0)) < int(u.max) and (mode == "rua" or not u.has("needs") or s.weapons.has(u.needs)):  # Lưng Rùa: "Nổ rộng" nới tầm nổ mọi vũ khí, không đợi bom lửa
			pool.append(k)
	var out: Array[String] = []
	while out.size() < 3 and pool.size() > 0:
		out.append(pool.pop_at(rng.randi() % pool.size()))
	return out

func spare_levels() -> void:  # lên cấp mà hết thứ để chọn: Lưng Rùa đổi thành Vỏ Sò
	var n := pending_levels * int(Data.shop.earn.get("spare_level", 0)) if mode == "rua" else 0
	pending_levels = 0
	if n > 0: add_item("gold", n); toast.emit("Đã đủ mọi nét: +%d Vỏ Sò" % n, Data.RES_ICON.gold); save()

func choose_upgrade(id: String) -> bool:
	if pending_levels <= 0 or int(s.upgrades.get(id, 0)) >= int(Data.prog.upgrades[id].max):
		return false
	pending_levels -= 1
	s.upgrades[id] = int(s.upgrades.get(id, 0)) + 1
	stats_changed.emit(); save()
	return true

# --- ví ---
func have(id: String) -> int: return int(s.wallet.get(id, 0))

func add_item(id: String, n: int) -> void:
	if n <= 0 or not s.wallet.has(id):
		return
	s.wallet[id] += n
	wallet_changed.emit()
	event("collect", id, n)

func can_pay(cost: Dictionary) -> bool:
	for k: String in cost:
		if have(k) < int(cost[k]):
			return false
	return true

func pay(cost: Dictionary) -> bool:  # kiểm tra đủ hết rồi mới trừ
	if not can_pay(cost):
		return false
	for k: String in cost:
		s.wallet[k] -= int(cost[k])
	wallet_changed.emit()
	return true

## Giao dịch thưởng một lần: cùng mã thì chỉ lần đầu thành công, lưu chung với mở khóa.
func claim_once(tx: String, reward: Dictionary, unlock: Array = []) -> bool:
	if s.claimed.has(tx):
		return false
	s.claimed[tx] = true
	for k: String in reward:
		s.wallet[k] = have(k) + int(reward[k])
	for u: String in unlock:
		s.unlocks[u] = true
	wallet_changed.emit(); save()
	return true

# --- vũ khí ---
func grant_weapon(id: String) -> bool:
	if s.weapons.has(id) or (mode == "rua" and Data.is_fam(id) and not weapon_open(id)):  # mọi nguồn đều qua đây, chưa tới mốc thì không trao
		return false
	s.weapons[id] = 1
	if mode == "rua":
		if Data.is_fam(id): s.weapons[id] = (maxi(1, tier_open() - 1) - 1) * int(rule().step) + 1  # loại nhặt được muộn vào thẳng bậc thấp hơn bậc đang mở một bậc
		_carry(id, true); s.news = int(s.news) + 1; loot.emit(Data.weapon(id).icon, "Vũ khí mới: %s" % Data.weapon(id).name, Data.weapon(id).desc, Color("#ffd35a")); weapons_changed.emit()
		return true
	_auto_equip()
	toast.emit("Tự trang bị: %s" % Data.weapon(id).name, Data.weapon(id).icon)
	weapons_changed.emit()
	return true

# --- mốc nhận vũ khí (B2, fam_rule.unlock): chỉ quyết định được NHẬN THÊM hay chưa, món đang có thì giữ nguyên ---
func weapon_open(id: String) -> bool:
	var q: Dictionary = rule().unlock.get(id, {})
	return s.rua.flags.has(q.flag) if q.has("flag") else int(s.rua.day) >= int(q.get("day", 1))
func weapon_need(id: String) -> String: return String(rule().unlock.get(id, {}).get("need", ""))
func kind_name(id: String) -> String: return String(Data.weapons.fam[id].name)  # tên loại, không theo bậc
func next_weapon() -> String:  # loại kế tiếp chưa có theo thứ tự mốc, "" nếu đủ cả
	for id: String in rule().unlock:
		if not s.weapons.has(id): return id
	return ""
func ready_weapon() -> String:  # loại đã tới mốc mà chưa có: thứ kế tiếp rương, cửa hàng sẽ cho
	for id: String in Data.weapons.fam_order:
		if not s.weapons.has(id) and weapon_open(id): return id
	return ""
func weapon_gain_text() -> String:  # cửa hàng, lái buôn, lò: mua "Vũ khí" bây giờ thì được gì
	var id := ready_weapon(); var nx := next_weapon()
	if id != "": return "Nhận %s" % kind_name(id)
	return "Ra 1 Lõi Thú" if nx == "" else "Ra 1 Lõi Thú. %s: %s" % [kind_name(nx), weapon_need(nx)]
func unlock_weapons() -> void:  # tới mốc là chắc chắn nhận, không trông vào may rủi
	for id: String in rule().unlock:
		var q: Dictionary = rule().unlock[id]
		if q.has("sure") and Tribe.lv("bench") == 0 and int(s.rua.day) < int(q.sure): continue
		grant_weapon(id)

## Có vũ khí nào là trang bị vũ khí đó, người chơi không phải xếp ô.
func _auto_equip() -> void:
	if mode == "rua":
		_fit()
		return
	s.equipped = SaveStore.auto_equipped(s.weapons)

# --- chế độ Lưng Rùa: một ô chính ("stone") và hai ô phụ ("b1", "b2"), món nào cũng lắp được ô nào ---
const SLOTS := ["stone", "b1", "b2"]
func _fit() -> void:  # sửa ô mang theo cho hợp lệ rồi chép sang danh sách tự đánh
	var l: Dictionary = s.load; var seen := {}
	for k: String in SLOTS:
		var id := String(l.get(k, ""))
		if not s.weapons.has(id) or seen.has(id): l[k] = ""
		else: seen[id] = true
	var rest: Array = s.weapons.keys().filter(func(q: String) -> bool: return not seen.has(q) and not s.pick.has("no:" + q)); rest.sort_custom(func(a: String, b: String) -> bool: return weapon_rank(a) > weapon_rank(b))
	for k: String in SLOTS:  # ô còn trống mà có món chưa mang thì lấp vào
		if l[k] == "" and not _off(k) and not rest.is_empty(): l[k] = rest.pop_front()
	s.equipped = SLOTS.map(func(k: String) -> String: return l[k]).filter(func(q: String) -> bool: return q != "")

func _carry(id: String, auto: bool = false) -> void:  # mang món này vào ô trống, hết ô thì thay món phụ yếu nhất. auto: chừa ô người chơi đã tự chọn
	if s.load.values().has(id): _fit(); return
	for k: String in SLOTS:
		if s.load[k] == "" and not (auto and _off(k)): s.load[k] = id; _fit(); return
	var free: Array = ["b1", "b2"].filter(func(k: String) -> bool: return not s.pick.has(k) and s.load[k] != "")
	if free.is_empty():
		if not auto: s.load["b2"] = id
		_fit(); return
	free.sort_custom(func(a: String, b: String) -> bool: return weapon_rank(s.load[a]) < weapon_rank(s.load[b]))
	if not auto or weapon_rank(s.load[free[0]]) < weapon_rank(id): s.load[free[0]] = id
	_fit()
func _off(k: String) -> bool: return s.pick.has(k) and s.pick[k] == ""  # người chơi đã tháo ô này: để trống cho tới khi tự mang lại
func uncarry(id: String) -> void:  # tháo vũ khí đang mang
	for k: String in s.load:
		if s.load[k] == id: s.load[k] = ""; s.pick[k] = ""; s.pick["no:" + id] = ""  # nhớ món đã tháo, để nó không tự nhảy sang ô trống khác
	_fit(); weapons_changed.emit()
func carry(id: String) -> void:
	if not s.weapons.has(id): return
	s.pick.erase("no:" + id); _carry(id)
	for k: String in s.load:
		if s.load[k] == id: s.pick[k] = id
	weapons_changed.emit()
func carry_at(slot: String, id: String) -> void:  # đặt đúng ô người chơi đang chọn; món đang ở ô kia thì đổi chỗ
	if not s.weapons.has(id) or not slot in SLOTS: return
	for k: String in SLOTS:
		if k != slot and s.load[k] == id: s.load[k] = s.load[slot]; s.pick.erase(k)
	s.pick.erase("no:" + id); s.load[slot] = id; s.pick[slot] = id; _fit(); weapons_changed.emit()

# --- tiến hoá: đủ cấp 10 thì lên bậc sau, về cấp 1, đổi hình và hiệu ứng ---
func evolve_cost(id: String) -> Dictionary:  # vũ khí tốn Lõi Thú; trang bị tốn gỗ đá, không tranh Lõi với vũ khí
	var t := tier(id); var g: Dictionary = Data.gear.rule
	return {"gold": int(g.cost[t]), "wood": int(g.mat[t - 1]), "stone": int(g.mat[t - 1])} if Data.is_gear(id) else {"gold": int(rule().cost[t]) * 3, "core": int(rule().core[t - 1])}
func evolve(id: String) -> bool:
	if not at_edge(id) or evolve_wait(id) != "" or not pay(evolve_cost(id)): return false
	_bag(id)[id] = int(_bag(id)[id]) + 1; weapons_changed.emit(); stats_changed.emit(); Services.track("evolve", {"id": id, "tier": tier(id)}); Tasks.add("up", 1); save(); return true
func open_gate() -> void:  # sáng ra thấy có bậc mới mở: báo tên bậc và cho đủ Lõi Thú để một món lên bậc đó
	var f: Dictionary = s.rua.flags; var was := int(f.get("gate", 1)); var now_ := tier_open(); var n := 0
	for t in range(was, now_): n += int(rule().core[t - 1])
	if now_ <= was: return
	f["gate"] = now_; var q: Dictionary = Data.weapons.fam_set[now_ - 1]; add_item("core", n); loot.emit("evolve", "Mở đồ bậc %d: %s" % [now_, q.name], "+%d Lõi Thú, đủ để một vũ khí tiến hoá" % n, Color(q.color))
func give_core(n: int) -> void:
	add_item("core", n); loot.emit("core", "+%d Lõi Thú" % n, "Vũ khí đủ cấp 10 thì dùng để tiến hoá", Color("#ff9ad0"))

func loot_weapon() -> String:  # loại đã tới mốc mà chưa có; chưa tới mốc hay đủ cả thì ra Lõi Thú
	for id: String in Data.weapons.fam_order:
		if grant_weapon(id): return id
	give_core(1); return "core"

func gear_pick() -> String:  # ô nên nhận đồ kế tiếp: ô chưa có món trước, rồi tới món thấp cấp nhất trong bậc của nó; "" nếu món nào cũng đang chờ tiến hoá
	var l: Array = Data.gear.slots.keys(); l.shuffle(); var best := ""; var low := int(rule().step)
	for id: String in l:
		if not s.gear.has(id): return id
		if sub_lv(id) < low: low = sub_lv(id); best = id
	return best
func gear_room(id: String) -> bool: return not s.gear.has(id) or sub_lv(id) < int(rule().step)  # ô còn nhận được cấp, không đang chờ tiến hoá
func gear_slot(day: int) -> String:  # chọn thuần cho rương lối R: ô chưa có món trước, rồi ô thấp cấp nhất trong bậc, hoà thì xoay theo ngày; "" khi hết
	var l: Array = Data.gear.slots.keys(); var best := ""; var low := 1 << 30
	for i in l.size():
		var id: String = l[posmod(day + i, l.size())]
		var v := 0 if not s.gear.has(id) else sub_lv(id)
		if gear_room(id) and v < low: low = v; best = id
	return best
func gear_add(st: Dictionary, id: String, n: int) -> int:  # cộng n cấp vào bản lưu st, không vượt cấp 10 của bậc; trả số cấp dư
	var step := int(rule().step); var room := step - 1
	if st.gear.has(id): room = step - 1 - (int(st.gear[id]) - 1) % step
	else: st.gear[id] = (maxi(1, tier_open() - 1) - 1) * step + 1; n -= 1  # món mới vào thẳng bậc thấp hơn bậc đang mở một bậc, như vũ khí
	st.gear[id] = int(st.gear[id]) + mini(n, room); return maxi(0, n - room)
func give_gear(id: String, n: int = 1) -> int:  # nhặt được món cho ô id, đáng n cấp
	var had: bool = s.gear.has(id); var was := sub_lv(id); var left := gear_add(s, id, n); var d := Data.gear_item(id); s.news = int(s.news) + 1; stats_changed.emit()
	loot.emit(d.icon, ("%s lên cấp %d" % [d.name, sub_lv(id)] if sub_lv(id) > was else String(d.name)) if had else "%s · Bậc %d" % [d.name, tier(id)], "Đủ cấp 10, tiến hoá được rồi" if at_edge(id) else gear_desc(id) + (" · ô này đang tháo" if worn(id) == "" else ""), Color(Data.weapons.fam_set[tier(id) - 1].color)); return left
func gear_back(id: String, n: int) -> int:  # cấp dư đổi ra Vỏ Sò, bằng nửa giá nâng
	return ceili(n * float(Data.gear.rule.cost[(tier(id) if id != "" else tier_open()) - 1]) * 0.5)
# Đã trả bằng gì đó thì phần hoàn không được quá số đó (cap < 0: nhận không mất gì nên không trần), để không có vòng mua rồi hoàn mà lời.
func gear_back_max(id: String, n: int, cap: int) -> int: return gear_back(id, n) if cap < 0 else mini(gear_back(id, n), cap)
func paid_worth(cost: Dictionary) -> int: return int(cost.get("gold", 0)) + int(cost.get("gem", 0)) * int(Data.shop.swap.gold) / int(Data.shop.swap.gem)  # Ngọc quy theo tỉ giá đổi
func mat_worth(cost: Dictionary) -> int:  # gỗ đá quy ra Vỏ Sò theo chỗ bán rẻ nhất: hàng đổi hằng ngày hay gói của lái buôn
	var w := 0.0
	for k: String in cost:
		var r := float(Data.shop.deal[k].gold) / float(Data.shop.deal[k].n)
		for q: Dictionary in Data.turtle.events.items.trader.offers:
			if q.k == "pack": r = minf(r, float(q.gold) / (2.0 * float(q.n)))
		w += int(cost[k]) * r
	return floori(w)

func loot_gear(least: int = 1, back: bool = true, cap: int = -1) -> String:  # đồ rơi: +1, +2 hay +3 cấp theo may rủi và theo ngày. Cả bốn món đều chờ tiến hoá thì đổi ra Vỏ Sò (back = false: người gọi trả thứ khác thay); cấp dư của món nhận được luôn đổi ra Vỏ Sò, tối đa cap
	var t := gear_roll(least)
	var id := gear_pick(); var left := give_gear(id, t) if id != "" else t
	if left > 0 and (back or id != ""):
		var n := gear_back_max(id, left, cap); reward({"gold": n})
		if cap >= 0: last_back = n; toast.emit("Cấp dư đổi ra %d Vỏ Sò" % n, Data.RES_ICON.gold)  # mua hay rèn thì báo rõ; đồ rơi thì như cũ
	return id

func gear_roll(least: int = 1) -> int:  # một lượt đồ đáng mấy cấp: +1, +2 hay +3 theo may rủi và theo ngày
	var day := int(s.rua.day); var r := randf(); var t := 3 if r < clampf(0.02 * day - 0.02, 0.0, 0.20) else (2 if r < clampf(0.10 + 0.07 * day, 0.0, 0.60) else 1); return maxi(t, least)

func can_forge() -> bool: return true  # đồ đã tối đa thì rèn ra Lõi Thú, nên lò lúc nào cũng còn việc
func forge() -> String:  # ra trang bị từ +2 cấp trở lên; cứ ba lần có một lần ra vũ khí
	var f: Dictionary = Data.buildings.forge; var w := int(s.rua.get("forged", 0)) % int(f.weapon_every) == 0; var got := loot_weapon() if w else loot_gear(int(f.least), false, mat_worth(Tribe.forge_price(int(s.rua.get("forged", 0)) - 1)))  # hoàn cấp dư không quá giá gỗ đá của lượt rèn này
	return got if got != "" else loot_weapon()

func skill_buy(id: String) -> bool:  # 1 điểm: mở kỹ năng mới hoặc nâng một cấp
	if int(s.sp) <= 0 or skill_lv(id) == 0 or skill_lv(id) >= int(Data.skills.max): return false  # chưa có vũ khí thì chưa nâng được
	s.sp = int(s.sp) - 1; s.skills[id] = skill_lv(id) + 1; stats_changed.emit()
	return true

func skin_open(id: String) -> bool:
	var d: Dictionary = Data.skins.items[id]
	if d.has("gem"): return s.own.has(id)
	return int(s.rua.nights) >= int(d.get("nights", 0)) and int(s.rua.day) >= int(d.get("day", 0)) and (not d.has("flag") or s.rua.flags.has(d.flag))
func skin_pick(id: String) -> void:
	if skin_open(id): s.skin = id; stats_changed.emit()
func new_skins() -> void:  # báo skin vừa mở
	for id: String in Data.skins.items:
		if id != "base" and skin_open(id) and not s.seen.has("skin:" + id):
			s.seen["skin:" + id] = true; s.news = int(s.news) + 1; loot.emit("hero", "Skin mới: %s" % Data.skins.items[id].name, "Vào Nhân vật để mặc", Color(Data.skins.items[id].color))

func upgrade_cost(id: String) -> Dictionary:  # cấp n→n+1 = n lần giá seed của GDD
	var n := int(s.weapons.get(id, 1))
	return {"gold": int(Data.prog.weapon_upgrade.gold) * n, "stone": int(Data.prog.weapon_upgrade.stone) * n}

func upgrade_cap() -> int: return int(Data.prog.bench_cap[clampi(int(s.bench), 0, 1)])

func upgrade_weapon(id: String) -> bool:
	if not s.weapons.has(id) or int(s.weapons[id]) >= upgrade_cap() or not pay(upgrade_cost(id)):
		return false
	s.weapons[id] = int(s.weapons[id]) + 1
	weapons_changed.emit(); event("upgrade", id, 1); save()
	return true

func craft(id: String) -> bool:
	var r: Dictionary = Data.prog.recipes[id]
	if (r.kind == "weapon" and s.weapons.has(id)) or (r.kind == "bench" and int(s.bench) >= 1) or not pay(r.cost):
		return false
	if r.kind == "weapon":
		grant_weapon(id)
	else:
		s.bench = 1
		weapons_changed.emit()
	event("craft", id, 1); save()
	return true

## Đứng cạnh lều hoặc bàn chế tạo là tự rèn: trả về việc nên làm kế tiếp mà ví đang đủ, {} nếu chưa có gì.
## Mở làng rồi thì để dành cho bàn chế tạo trước, tránh nâng lặt vặt làm cạn vàng.
func next_forge() -> Dictionary:
	if s.unlocks.village and int(s.bench) == 0:
		return {"kind": "bench", "id": "bench"} if can_pay(Data.prog.recipes.bench.cost) else {}
	var low := "pebble"
	for id: String in s.equipped:
		if int(s.weapons[id]) < int(s.weapons[low]):
			low = id
	var up_ok := int(s.weapons[low]) < upgrade_cap() and can_pay(upgrade_cost(low))
	if quest().get("type", "") == "upgrade":
		return {"kind": "upgrade", "id": low} if up_ok else {}
	for id: String in Data.prog.recipes:
		if Data.prog.recipes[id].kind == "weapon" and not s.weapons.has(id) and can_pay(Data.prog.recipes[id].cost):
			return {"kind": "weapon", "id": id}
	return {"kind": "upgrade", "id": low} if up_ok else {}

func auto_forge() -> bool:
	var f := next_forge()
	if f.is_empty():
		return false
	if f.kind != "upgrade":
		if not craft(f.id):
			return false
		if f.kind == "bench":
			toast.emit("Đã nâng bàn chế tạo, rèn được vũ khí cấp 5 trở lên", "hammer")
		return true
	if not upgrade_weapon(f.id):
		return false
	toast.emit("Tự nâng: %s lên cấp %d" % [Data.weapon(f.id).name, int(s.weapons[f.id])], Data.weapon(f.id).icon)
	return true

# --- giáp, bùa: có là tự mặc món tốt nhất ---
func worn(slot: String) -> String:
	var best := ""
	if mode == "rua": return slot if s.gear.has(slot) and not s.pick.has(slot) else ""  # mỗi ô một món; s.pick[ô] = "" là người chơi đã tháo
	for id: String in s.gear:
		var d := Data.gear_item(id)
		if d.slot == slot and (best == "" or int(d.tier) > int(Data.gear_item(best).tier)):
			best = id
	return best

func gear_sum(k: String) -> float:
	var t := 0.0
	for slot: String in (Data.gear.slots.keys() if mode == "rua" else ["armor", "charm"]):
		var id := worn(slot)
		if id != "":
			t += gear_val(id, k, int(s.gear[id])) if Data.is_gear(id) else float(Data.gear_item(id).get(k, 0.0)) * gear_k(id)
	return t

func gear_val(id: String, k: String, lv: int) -> float:  # chỉ số của ô ở tổng cấp lv: đi từ số đầu tới số cuối, một lần tiến hoá đáng bằng mấy cấp
	var q: Variant = Data.gear.rua[id].stats.get(k); var r: Dictionary = Data.gear.rule; var n := int(rule().step); var h := int(r.hop) - 1
	return lerpf(q[0], q[1], pow(float(lv - 1 + h * ((lv - 1) / n)) / (8 * n - 1 + h * 7), float(r.bend))) if q != null else 0.0
func gear_k(id: String) -> float: return 1.0 + float(Data.gear.per) * (maxi(1, int(s.gear.get(id, 1))) - 1)
func gear_desc(id: String) -> String:
	var d := Data.gear_item(id); var o: Array[String] = []
	for q: Array in [["armor", "+%d giáp", 1], ["hp", "+%d máu", 1], ["crit", "+%d%% chí mạng", 100], ["dmg", "+%d%% sát thương", 100], ["rate", "+%d%% tốc độ đánh", 100], ["speed", "+%d%% chạy nhanh", 100]]:
		if Data.is_gear(id):
			if gear_val(id, q[0], int(s.gear.get(id, 1))) > 0.0: o.append(String(q[1]) % roundi(gear_val(id, q[0], int(s.gear.get(id, 1))) * int(q[2])))
		elif d.has(q[0]):
			o.append(String(q[1]) % roundi(float(d[q[0]]) * int(q[2]) * gear_k(id)))
	return ", ".join(o)

func next_gear(source: String) -> String:  # món đầu tiên của nguồn này mà chưa có
	for id: String in Data.gear.sources.get(source, []):
		if not s.gear.has(id):
			return id
	return ""

func grant_gear(id: String) -> bool:
	if id == "" or s.gear.has(id):
		return false
	s.gear[id] = 1; stats_changed.emit(); save()
	toast.emit("Tự mặc: %s (%s)" % [Data.gear.items[id].name, gear_desc(id)], Data.gear.items[id].icon)
	return true

func _backfill() -> void:  # bản lưu cũ đã mở rương, hạ elite/boss trước khi có trang bị
	for q: Array in [["chest:forest_1", "fur_skirt"], ["quest:q_elite", "tooth_charm"], ["boss:stonehorn_king", "stone_mail"]]:
		if s.claimed.has(q[0]):
			s.gear[q[1]] = 1
	if int(s.stats.kills) > 0:
		s.tutorial = 2

# --- nhiệm vụ ---
func quest() -> Dictionary:
	var i := int(s.quests.index)
	return Data.quests.chain[i] if i < Data.quests.chain.size() else {}

func event(type: String, target: String, n: int) -> void:
	var q := quest()
	if mode == "rua" or q.is_empty() or q.type != type or (q.target != "any" and q.target != target):
		return
	s.quests.count = mini(int(q.count), int(s.quests.count) + n)
	if int(s.quests.count) >= int(q.count):
		s.quests.index += 1; s.quests.count = 0
		claim_once("quest:" + String(q.id), q.reward)
		quest_done.emit(q)
	quest_changed.emit()

# --- chế độ Lưng Rùa: Vỏ Sò (gold) để nâng cấp, Ngọc Rùa (gem) cho đồ trang trí và rương ---
func reward(q: Dictionary) -> void:
	for k: String in q:
		if s.wallet.has(k): s.wallet[k] = have(k) + int(q[k])
	wallet_changed.emit()

func settle(cost: Dictionary, own: Array = []) -> bool:  # việc mua bán bằng Ngọc phải còn nguyên dù tắt máy giữa ngày: ghi thêm vào mốc sáng. false là cần ghi mà không ghi được, khi đó chưa đổi gì
	if _mark().is_empty(): return true
	for k: String in cost:
		if int(_mark().wallet.get(k, 0)) < int(cost[k]): return true  # trả bằng Ngọc vừa nhận trong ngày: món và Ngọc cùng ghi khi sang sáng, kẻo tắt app là còn món mà lại nhận Ngọc lần nữa
	var d := _mark().duplicate(true)
	for k: String in cost: d.wallet[k] = int(d.wallet.get(k, 0)) - int(cost[k])
	for id: String in own: d.own[id] = true
	return _put(d)

func up_of(kind: String, id: String) -> Array:  # [cấp đang có, cấp cao nhất]
	match kind:
		"weapon": return [sub_lv(id) if s.weapons.has(id) else 0, int(rule().step)] if Data.is_fam(id) else [int(s.weapons.get(id, 0)), int(Data.weapons.max_level)]
		"gear": return [sub_lv(id) if s.gear.has(id) else 0, int(rule().step)]
		"mount": return [mount_lv() if mount_owned(id) else 0, int(Data.mounts.max)]  # cấp chung cả đàn
		"tgear": return [int(s.tgear.get(id, 0)), tg_max()]
	return [0, 0]
func up_cost(kind: String, id: String) -> Dictionary:  # giá lên cấp kế; {} nếu chưa có món hoặc đã tối đa
	var l := up_of(kind, id)
	if int(l[0]) == 0 or int(l[0]) >= int(l[1]): return {}
	var c := int(Data.shop.cost.get(kind, 0)) * int(l[0])
	match kind:
		"weapon": if Data.is_fam(id): c = int(rule().cost[tier(id) - 1])
		"gear": c = int(Data.gear.rule.cost[tier(id) - 1])
		"tgear": return {"gold": c, "stone": 10 * int(l[0])}
	return {"gold": c}
func can_up(kind: String, id: String) -> bool:
	if kind in ["weapon", "gear"] and at_edge(id): return evolve_wait(id) == "" and can_pay(evolve_cost(id))
	var c := up_cost(kind, id); return not c.is_empty() and can_pay(c)
func level_item(kind: String, id: String) -> bool:
	var c := up_cost(kind, id)
	if c.is_empty() or not pay(c): return false
	var d: Dictionary = {"weapon": s.weapons, "gear": s.gear, "mount": s.mounts, "tgear": s.tgear}[kind]
	if kind == "mount": var lv := mount_lv() + 1; id = mount_id() if mount_id() != "" else id; d[id] = lv  # ghi vào con đang cưỡi, cấp riêng của các con khác giữ nguyên
	else: d[id] = int(d[id]) + 1
	if kind == "weapon": weapons_changed.emit()
	else: stats_changed.emit()
	Services.track("upgrade", {"kind": kind, "id": id, "lv": d[id]}); Tasks.add("up", 1)
	return true

func wear(slot: String) -> void: s.pick.erase(slot); stats_changed.emit()  # mặc lại món đã tháo
func unwear(slot: String) -> void: s.pick[slot] = ""; stats_changed.emit()  # tháo ra, ô để trống cho tới khi tự mặc lại
func weapon_rank(id: String) -> float:  # sát thương mỗi giây khi ở ô chính, đánh lan tính thêm; chỉ để so món này với món kia
	var d := Data.weapon(id); return float(d.base_damage) / float(d.cooldown) * (1.0 + 0.35 * float(d.radius)) / 25.0 * (fam_k(int(s.weapons.get(id, 1))) if Data.is_fam(id) else weapon_mult(id))
func best_all() -> void:  # "Mặc tốt nhất": bỏ mọi lựa chọn tay, lấy món mạnh nhất từng ô
	s.pick = {}; s.load = {"stone": "", "b1": "", "b2": ""}; _fit()
	if not Tribe.mounts().is_empty(): s.mount = best_mount(); s.rua.mount_pick = false
	weapons_changed.emit(); stats_changed.emit()

func avatar_id() -> String: return String(s.profile.avatar) if s.profile.avatar != "" else (Tribe.hunter() if mode == "rua" else String(s.hero))  # chưa chọn thì theo người đang đi săn
func avatar_tex() -> String:  # gói thứ hai chưa về thì tạm dùng ảnh người đi săn
	return "art/ava_" + String(s.profile.avatar) if s.profile.avatar != "" and Late.full else "art/head_" + (Tribe.hunter() if mode == "rua" else String(s.hero))

func hero_dps() -> float:  # sát thương mỗi giây thật của các món đang mang, một mục tiêu cộng phần đánh lan, đã tính chí mạng
	var o := 0.0
	for id: String in s.equipped: o += float(Data.weapon(id).base_damage) * weapon_mult(id) / weapon_cd(id) * (1.0 + 0.35 * weapon_radius(id))
	return o * (1.0 + minf(1.0, crit()) * (float(Data.weapons.crit_mult) - 1.0))
func skill_dps() -> float:  # một lần tung chia cho thời gian hồi
	var id := skill_id(); var owner_ := skill_owner(id)
	if owner_ == "": return 0.0
	var d: Dictionary = Data.skills.items[id]; var shots := int(d.count) + int((skill_lv() - 1) * float(d.get("more", 0.0)))
	var hit_sum := float(d.damage) + float(d.chip) * shots if d.has("chip") else float(d.damage) * shots
	return hit_sum * skill_mult() * fam_k(int(s.weapons[owner_])) / skill_cd()
func toughness() -> float: return max_hp() * (1.0 + (up("armor") + gear_sum("armor")) / 100.0) * (1.0 + up("speed") + gear_sum("speed"))  # sát thương thô chịu được, chạy nhanh thì né được nhiều hơn; không tính thú
func power() -> int:  # lực chiến của riêng hero, theo đúng công thức đánh thật; phòng thủ làng tính riêng ở village_dps, village_hp
	if mode != "rua":
		var o := max_hp() * 0.8 + armor() * 6.0 + crit() * 200.0 + (move_speed() - 4.0) * 20.0 + 40.0 * skill_mult()
		for id: String in s.equipped: o += 24.0 * weapon_rank(id) * (1.0 + up("rate") + gear_sum("rate"))
		return roundi(o)
	return roundi((hero_dps() + skill_dps()) * POW_DPS + toughness() * POW_HP)
const POW_DPS := 2.0
const POW_HP := 0.5
func village_dps() -> int:  # chòi, đài, tháp và đồ trên lưng cự thú, tính trên một mục tiêu
	var o := Tribe.tower_dps()
	for q: Array in [["spire", Tribe.bolt()], ["bronze", Tribe.fire()]]:
		if int(q[1][1]) > 0: o += float(q[1][0]) / float(Tribe.bld(q[0]).every)
	for id: String in Data.tgear.items:
		var d: Dictionary = Data.tgear.items[id]
		if tg_on(id) and d.has("dmg") and d.has("every"): o += float(d.dmg) * tg_k(id) / float(d.every)
	return roundi(o)
func village_hp() -> int: return Tribe.fence_hp() + tent_hp()

# --- thú cưỡi ---
func mount_owned(id: String) -> bool: return s.mounts.has(id) or Tribe.mount_open(id)
func tame(id: String) -> bool:  # nơi duy nhất nhận thú bắt bằng dấu chân. Đàn, dấu đã bắt, ví, huy hiệu đổi trong một lượt nên cùng xuống đĩa ở mốc sáng, không ghi giữa ngày
	if not bool(Data.poi.on.trail) or not Data.mounts.items.has(id) or not Tribe.by_trail(id) or not Tribe.mount_cond(id) or mount_owned(id): return false
	var cur := mount_id(); s.mounts[id] = 1; s.news = int(s.news) + 1; s.seen["new:" + id] = true
	if s.mount != "off" and not s.rua.mount_pick and _faster(id, cur): s.mount = id  # chưa từng chọn tay thì theo luật nhanh hơn, như new_mounts
	if not id in s.rua.tamed: s.rua.tamed.append(id); _tame_pay(id)  # đã có trong tamed thì đã thưởng rồi
	stats_changed.emit(); return true
func _tame_pay(id: String) -> void:  # MD-25: thú chở đồ về, thêm Lõi ở các mốc số con đã bắt bằng dấu chân (số trong mounts.json)
	var q: Dictionary = Data.mounts.tame; var d: Dictionary = Data.mounts.items[id]; var n: int = s.rua.tamed.size(); var core := int(q.core) if float(n) in q.core_at else 0
	reward({"wood": int(q.wood), "stone": int(q.stone), "core": core})
	loot.emit(d.icon, "Thuần được %s" % d.name, "Chở về +%d gỗ, +%d đá" % [int(q.wood), int(q.stone)] + ("" if core == 0 else ", +%d Lõi Thú (đủ %d con)" % [core, n]), UiKit.tier_hue(UiKit.WP + int(d.tier)))
func route_pay(kind: String) -> Array:  # thưởng lối R, A đúng một lần mỗi ngày; trả danh sách hình cho bay về hero (chỉ hình, đồ đã cộng ở đây)
	var t := Tribe.today()
	if not kind in ["R", "A"] or Tribe.goal_claimed(t) or Tribe.kind_of(String(s.rua.route)) != kind: return []  # chỉ lối đang đi
	s.rua["today"] = t.duplicate(true); s.rua.today["paid"] = true; s.rua["goal_paid"] = Tribe.day()  # ghi cùng ảnh chụp sáng kế, không thêm điểm ghi
	var G: Dictionary = Data.poi.goal[kind]; var o: Array = []
	if kind == "A":
		give_core(int(G.core))
		for i in int(G.core): o.append("core")
		return o
	for i in int(G.gear):  # hai lượt trang bị vào ô đã ghi; ô đầy (mua trong ngày) thì ô khác còn chỗ, hết thì đổi Vỏ Sò
		var id := String(t.slot); if id == "" or not gear_room(id): id = gear_slot(int(t.day))
		var n := gear_roll(); var left := give_gear(id, n) if id != "" else n
		if left > 0:
			var back := gear_back(id, left); reward({"gold": back}); toast.emit("Cấp dư đổi ra %d Vỏ Sò" % back, Data.RES_ICON.gold)
		if id != "": o.append(id)
	reward({"gold": int(G.gold)}); toast.emit("Mở rương: +%d Vỏ Sò" % int(G.gold), "chest")
	return o
func trail_set(id: String) -> bool:  # chọn con để theo dấu (phải đủ điều kiện), có hiệu lực từ sáng hôm sau
	if not Data.mounts.items.has(id) or not Tribe.by_trail(id) or not Tribe.mount_cond(id) or mount_owned(id): return false
	trail_dawn()  # hôm nay chưa chốt (vừa bật công tắc giữa ngày) thì chốt trước, kẻo đổi ngay hôm nay
	s.rua.trail = id; return true
func trail_next() -> String:  # con đang theo dấu; chưa chọn thì con đầu tiên đủ điều kiện mà chưa có; "" khi công tắc tắt hoặc hết con
	if not bool(Data.poi.on.trail): return ""
	if s.rua.trail != "" and not mount_owned(s.rua.trail) and Tribe.mount_cond(s.rua.trail): return s.rua.trail
	for id: String in Data.mounts.items:
		if Tribe.by_trail(id) and Tribe.mount_cond(id) and not s.mounts.has(id): return id
	return ""
func trail_today() -> String:  # con để lại dấu hôm nay, dùng chung cho thẻ chọn đường và bản đồ; "" là hôm nay không có. Đổi con giữa ngày thì sáng mai mới tính
	if not bool(Data.poi.on.trail): return ""
	var t: Variant = s.rua.get("trail_on"); var id: String = String(t.id) if t is Dictionary and int(t.get("day", 0)) == Tribe.day() else trail_next()
	return "" if id == "" or mount_owned(id) else id
func trail_dawn() -> void:  # gọi mỗi sáng trước khi ghi mốc: chốt con của ngày. Mở lại đúng sáng đó thì giữ con đã chốt
	if not bool(Data.poi.on.trail): s.rua.erase("trail_on"); return
	var t: Variant = s.rua.get("trail_on")
	if not t is Dictionary or int(t.get("day", 0)) != Tribe.day(): s.rua["trail_on"] = {"day": Tribe.day(), "id": trail_next()}
func mount_id() -> String:
	if s.mount == "off": return ""  # đã cho thú nghỉ, đi bộ
	var l := Tribe.mounts(); return String(s.mount) if s.mount in l else best_mount()
func mount_lv() -> int:  # cấp thú dùng chung cả đàn: cấp cao nhất đang có. Cấp riêng từng con vẫn nằm nguyên trong bản lưu
	var l := 1
	for id: String in s.mounts: l = maxi(l, int(s.mounts[id]))
	return mini(l, int(Data.mounts.max))
func ride(id: String) -> void: s.mount = id; s.rua.mount_pick = true; stats_changed.emit()  # người chơi tự chọn, "off" là cho nghỉ: từ đó game không tự đổi nữa
func mount_stat(k: String) -> float:
	var id := mount_id()
	if id == "": return 1.0 if k == "speed" else 0.0
	var m: Dictionary = Data.mounts.items[id]; var l := mount_lv() - 1
	match k:
		"speed": return float(m.speed) + float(Data.mounts.speed_per) * l + mount_rush
		"dmg": return (float(m.dmg) + float(m.per) * int(s.level)) * (1.0 + float(Data.mounts.dmg_per) * l)
		"armor": return float(m.armor) * (1.0 + float(Data.mounts.dmg_per) * l)
	return float(m[k])
var mount_rush: float = 0.0  # phần chạy nhanh thêm trong chốc lát do lợi thế của thú, xem MountPerk
func mount_perk() -> String: var id := mount_id(); return String(Data.mounts.items[id].get("perk", {}).get("k", "")) if id != "" else ""
func mount_tier(id: String) -> int: return int(Data.mounts.items[id].tier) if Data.mounts.items.has(id) else 0
func _faster(a: String, b: String) -> bool:  # chạy nhanh hơn, bằng nhau thì bậc cao hơn
	if b == "" or not Data.mounts.items.has(b): return true
	var x := float(Data.mounts.items[a].speed); var y := float(Data.mounts.items[b].speed); return x > y + 0.0001 or absf(x - y) <= 0.0001 and mount_tier(a) > mount_tier(b)
func best_mount() -> String:  # con chạy nhanh nhất
	var b := ""
	for id: String in Tribe.mounts():
		if _faster(id, b): b = id
	return b
func new_mounts() -> void:  # báo thú vừa mở. Chưa từng chọn tay thì con chạy nhanh hơn được cưỡi luôn; đã chọn con nào hay cho nghỉ thì giữ nguyên
	var was: Array = s.rua.get("herd_new", []); s.rua.erase("herd_new")  # con đã vào đàn lúc chuyển bản lưu cũ hay lúc ghi giữa ngày, chưa báo
	var l: Array = Tribe.mounts().filter(func(id: String) -> bool: return not s.mounts.has(id) or id in was)
	if l.is_empty(): return
	for id: String in l:
		if not s.mounts.has(id): s.mounts[id] = 1
		s.news = int(s.news) + 1; s.seen["new:" + id] = true
		if s.mount != "off" and not s.rua.mount_pick and _faster(id, String(s.mount)): s.mount = id
	var top_: String = l[-1]; var d: Dictionary = Data.mounts.items[top_]; var c := UiKit.tier_hue(UiKit.WP + int(d.tier))
	if l.size() <= 2:
		for id: String in l: loot.emit(Data.mounts.items[id].icon, "Thú cưỡi mới: %s" % Data.mounts.items[id].name, Data.mounts.items[id].desc, UiKit.tier_hue(UiKit.WP + mount_tier(id)))
	else: loot.emit(d.icon, "%d thú cưỡi mới" % l.size(), "%s và %d con khác đang chờ trong màn Nhân vật" % [d.name, l.size() - 1], c)

# --- trang bị của cự thú ---
func tg_max() -> int: return int(Data.tgear.cap[Tribe.here() - 1])  # trần theo vùng, không hạ cấp đã nâng
func tg_open(id: String) -> bool:
	var d: Dictionary = Data.tgear.items[id]
	return Tribe.on("turtle_fight") and Tribe.bal() >= int(d.get("day", 0)) and (not d.has("flag") or s.rua.flags.has(d.flag)) and (not d.has("c2") or Tribe.c2() >= int(d.c2))
func tg_make(id: String) -> bool:  # chế món mới, có là gắn luôn nếu ô còn trống
	if s.tgear.has(id) or not tg_open(id) or not pay(Data.tgear.items[id].cost): return false
	s.tgear[id] = 1; var sl: String = Data.tgear.items[id].slot
	if s.tworn[sl] == "" or int(Data.tgear.items[s.tworn[sl]].tier) < int(Data.tgear.items[id].tier): s.tworn[sl] = id
	stats_changed.emit(); return true
func new_tgear() -> void:  # sáng nào mở món mới cho cự thú thì báo, nhiều nhất hai thẻ
	if HudGate.young(): return  # màn Cự thú chưa mở: để dành, mở rồi mới báo
	var n := 0
	for id: String in Data.tgear.items:
		if not tg_open(id) or s.seen.has("tg:" + id): continue
		s.seen["tg:" + id] = true; n += 1
		if n <= 2 and not s.tgear.has(id): loot.emit(Data.tgear.items[id].icon, "Đồ cho cự thú: %s" % Data.tgear.items[id].name, "Chế trong màn Cự thú", Color(Data.weapons.fam_set[int(Data.tgear.items[id].tier) - 1].color))
func tg_ready() -> int:  # số món chế được ngay bây giờ
	return Data.tgear.items.keys().filter(func(id: String) -> bool: return not s.tgear.has(id) and tg_open(id) and can_pay(Data.tgear.items[id].cost)).size()
func tg_wear(id: String) -> void:
	if s.tgear.has(id): s.tworn[Data.tgear.items[id].slot] = id; stats_changed.emit()
func tg_off(id: String) -> void: s.tworn[Data.tgear.items[id].slot] = ""; stats_changed.emit()
func tg_on(id: String) -> bool: return s.tgear.has(id) and s.tworn[Data.tgear.items[id].slot] == id
func tg_k(id: String) -> float: return 1.0 + float(Data.tgear.per) * (maxi(1, int(s.tgear.get(id, 1))) - 1)
func tg_text(id: String, lv: int = 0) -> String:  # con số của món này ở cấp đang có
	var d: Dictionary = Data.tgear.items[id]; var k := tg_k(id) if lv == 0 else 1.0 + float(Data.tgear.per) * (lv - 1); var o: Array[String] = []
	if d.has("dmg"): o.append("%d sát thương" % roundi(float(d.dmg) * k))
	if d.has("part"): o.append("mất %d%% máu khi leo lên" % roundi(float(d.part) * k * 100.0))
	if d.has("tent"): o.append("lều +%d%% máu, leo chậm hơn %d%%" % [roundi(float(d.tent) * k * 100.0), roundi((float(d.climb) - 1.0) * 100.0)])
	if d.has("every"): o.append("cứ %s giây một lần" % UiKit.dec(float(d.every)))
	return ", ".join(o)
func tent_hp() -> int: return roundi(int(Data.buildings.tent_hp) * (1.0 + (float(Data.tgear.items.shell_plate.tent) * tg_k("shell_plate") if tg_on("shell_plate") else 0.0)) * Tribe.tough() * Tribe.heart_k())

# --- cửa hàng ---
func deals() -> Array:  # 5 món của ngày, cùng một ngày thì luôn ra cùng danh sách
	var r := RandomNumberGenerator.new(); r.seed = int(s.rua.day) * 7919 + 13; var o: Array = [{"k": "wood"}, {"k": "stone"}]; var D: Dictionary = Data.shop.deal; var ids: Array = Data.gear.slots.keys()
	o.append({"k": "gear2" if int(s.rua.day) >= 4 else "gear1", "id": ids[r.randi() % ids.size()]})
	o.append({"k": "weapon"} if r.randf() < 0.5 else {"k": "sp"}); ids.erase(o[2].id); o.append({"k": "gear3", "id": ids[r.randi() % ids.size()]} if r.randf() < 0.5 else {"k": "pack"})
	for q: Dictionary in o:
		q["cost"] = {}
		if D[q.k].has("off"): q.cost["gold"] = maxi(0 if s.gear.has(q.id) else int(D[q.k].new), roundi(float(D[q.k].off) * int(D[q.k].n) * int(Data.gear.rule.cost[tier(q.id) - 1])))  # giá theo bậc của món, rẻ hơn tự nâng
		for c: String in ["gold", "gem"]:
			if D[q.k].has(c): q.cost[c] = int(D[q.k][c])
	return o
func _shop() -> Dictionary:
	if int(s.shop.day) != int(s.rua.day): s.shop.day = int(s.rua.day); s.shop.got = []; s.shop.box = {}
	return s.shop
func deal_sold(i: int) -> bool: return i in _shop().got
func deal_full(q: Dictionary) -> bool:  # mua về cũng không dùng được thì không cho mua
	return q.has("id") and s.gear.has(q.id) and sub_lv(q.id) >= int(rule().step)
func deal_back(q: Dictionary) -> int:  # mua món trang bị này thì được hoàn bao nhiêu Vỏ Sò, để ghi sẵn lên thẻ
	var step := int(rule().step); var n := int(Data.shop.deal[q.k].n); var left := maxi(0, n - (step - sub_lv(q.id)) if s.gear.has(q.id) else n - step)
	return gear_back_max(q.id, left, paid_worth(q.cost)) if left > 0 else 0
func buy_deal(i: int) -> bool:
	last_back = 0
	var q: Dictionary = deals()[i]
	if deal_sold(i) or deal_full(q) or not pay(q.cost): return false
	s.shop.got.append(i)
	match String(q.k):
		"wood", "stone": reward({q.k: int(Data.shop.deal[q.k].n)})
		"pack": reward({"gold": int(Data.shop.deal.pack.n)})
		"sp": s.sp = int(s.sp) + 1; stats_changed.emit()
		"weapon": loot_weapon()
		_:
			var left := give_gear(q.id, int(Data.shop.deal[q.k].n))
			if left > 0: last_back = gear_back_max(q.id, left, paid_worth(q.cost)); reward({"gold": last_back}); toast.emit("Cấp dư đổi ra %d Vỏ Sò" % last_back, Data.RES_ICON.gold)
	Services.track("shop", {"item": q.k}); return true
func swap_gem() -> bool:  # đổi Ngọc ra Vỏ Sò, lúc nào cũng đổi được
	var q: Dictionary = Data.shop.swap
	if not pay({"gem": int(q.gem)}): return false
	reward({"gold": int(q.gold)}); return true
func gift_ready() -> bool: return int(s.shop.get("gift", 0)) != int(s.rua.day)
func gift_now() -> Dictionary: return Data.shop.gift[int(s.shop.get("gifts", 0)) % Data.shop.gift.size()]
func take_gift() -> Dictionary:
	if not gift_ready(): return {}
	var g := gift_now(); s.shop.gift = int(s.rua.day); s.shop.gifts = int(s.shop.get("gifts", 0)) + 1; reward(g); return g

func chest_left(kind: String) -> bool:  # hôm nay còn mua được không; rương thưởng không tính
	var c: Dictionary = Data.shop.chests[kind]; return not c.has("day_max") or int((_shop().get("box", {}) as Dictionary).get(kind, 0)) < int(c.day_max)
func open_chest(kind: String, free: bool = false) -> Array:  # trả danh sách món; tỉ lệ đúng như bảng in trên màn
	var c: Dictionary = Data.shop.chests[kind]; var o: Array = []
	var cost := {"gold": int(c.gold)} if c.has("gold") else {"gem": int(c.gem)}
	if not free and (not chest_left(kind) or not pay(cost)): return o
	if not free: var bx: Dictionary = _shop().get_or_add("box", {}); bx[kind] = int(bx.get(kind, 0)) + 1
	var cap := -1 if free else paid_worth(cost)  # trần hoàn cho cả lần mở này
	for i in int(c.n):
		var r := randf(); var t := 1
		while t < 3 and r >= float(c.rates[t - 1]): r -= float(c.rates[t - 1]); t += 1
		var up_n := int(c.lv[t - 1]); var id := gear_pick()
		if id == "": var n := gear_back_max("", up_n, cap); cap -= n if cap >= 0 else 0; reward({"gold": n}); o.append({"icon": "shell", "name": "%d Vỏ Sò" % n, "sub": "Đồ chờ tiến hoá", "tier": t}); continue
		var had: bool = s.gear.has(id); var left := gear_add(s, id, up_n); var d := Data.gear_item(id); var sub_ := ("Lên cấp %d" if had else "Món mới, cấp %d") % sub_lv(id)
		if left > 0: var back := gear_back_max(id, left, cap); cap -= back if cap >= 0 else 0; reward({"gold": back}); sub_ += "\n+%d Vỏ Sò" % back
		o.append({"icon": d.icon, "name": d.name, "sub": sub_, "tier": t})
	s.news = int(s.news) + o.size(); stats_changed.emit(); Services.track("chest", {"kind": kind}); return o

const NOT_SAVED := "Chưa ghi được bản lưu nên chưa mua, Ngọc còn nguyên"
func look_cost(id: String) -> int: return int(Data.skins.items[id].gem) if Data.skins.items.has(id) else int(Data.shop.looks[id].gem)
func buy_look(id: String) -> bool:
	var c := {"gem": look_cost(id)}
	if s.own.has(id) or not can_pay(c): return false
	if not settle(c, [id]): return false  # đủ Ngọc mà vẫn false là không ghi được bản lưu: màn đang mở báo NOT_SAVED
	pay(c); s.own[id] = true; Services.track("shop", {"item": id}); return true
func set_look(kind: String, id: String) -> void:  # "" là kiểu gốc
	if kind == "skin": skin_pick("base" if id == "" else id); return
	if id == "" or s.own.has(id): s.look[kind] = id; stats_changed.emit()

func pack_done(id: String) -> bool: return id in s.buys
func buy_pack(q: Dictionary) -> bool:  # nhận gói sau khi cổng thanh toán báo xong: ghi cả vào bản lưu buổi sáng để không mất
	if not bool(Data.shop.sell) or q.get("once", false) and pack_done(q.id): return false
	var item := gear_pick() if q.has("gear") else ""; var d := _mark().duplicate(true)
	for st: Dictionary in ([s, d] if not d.is_empty() else [s]):
		for k: String in q.give: st.wallet[k] = int(st.wallet.get(k, 0)) + int(q.give[k])
		st.buys.append(q.id)
		if item != "": st.wallet["gold"] = int(st.wallet.get("gold", 0)) + gear_back(item, gear_add(st, item, int(q.gear)))
		elif q.has("gear"): st.wallet["gold"] = int(st.wallet.get("gold", 0)) + gear_back("", int(q.gear))
	if item != "": loot.emit(Data.gear_item(item).icon, "%s · Cấp %d" % [Data.gear_item(item).name, sub_lv(item)], gear_desc(item), Color(Data.weapons.fam_set[tier(item) - 1].color))
	wallet_changed.emit(); stats_changed.emit()
	if not (save() if d.is_empty() else _put(d)):  # tiền đã trả thì vẫn giao, giữ mốc này để ghi bù
		_wait = d; toast.emit("Chưa ghi được bản lưu, đừng tắt game", "warn")
	return true

func night_pay() -> Dictionary:  # thưởng giữ được một đêm, thêm Ngọc ở các mốc ngày
	var e: Dictionary = Data.shop.earn; var d := int(s.rua.day); var o := {"gold": int(e.night) + int(e.night_day) * (mini(d, int(e.night_cap)) if Tribe.econ() else d)}; var g := int(e.mile.get(str(d), int(e.mile_gem) if d > 13 and d % int(e.mile_every) == 0 else 0)); var k := "mile:%d" % d
	if g > 0 and not s.seen.has(k): s.seen[k] = true; o["gem"] = g
	reward(o); return o
