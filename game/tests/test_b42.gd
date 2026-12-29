extends "res://tests/test_b41.gd"
## Test B4.2: trả bằng gì thì cấp dư hoàn không quá số đó (rương, cửa hàng, lò rèn, lái buôn), lượt chuẩn bị giữ nguyên sự kiện.
## Chỉ dùng hàm đã có từ B4.1 để chạy được cả trên code cũ; số mong đợi tự tính lại ở đây.

var bao: Array = []  # các dòng báo nổi trên màn

func _ready() -> void:
	Progress.toast.connect(func(t: String, _i: String) -> void: bao.append(t))
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://test_b42.json"; Progress.store = SaveStore.new(SV); _xoa()
	Data.shop.chests.wood.erase("day_max")  # thử công thức hoàn với nhiều rương liên tiếp; hạn 1 rương mỗi ngày thử ở test_b43_exploit
	_ruong_go(); _ruong_ngoc(); _cua_hang(); _lo_ren(); _lai_buon()
	await _su_kien(); await _man_hang()
	print("B42: %d test, %d hỏng" % [n, fails]); get_tree().quit(1 if fails else 0)

func o() -> Array: return Data.gear.slots.keys()
func gia(t: int) -> int: return int(Data.gear.rule.cost[t - 1])  # giá nâng một cấp ở bậc t
func bac_cua(lv: int) -> int: return (lv - 1) / 10 + 1
func hoan(t: int, du: int) -> int: return ceili(du * gia(t) * 0.5)  # công thức hoàn đang có, chưa trần
func dat(t: int, lv: Array, gold: int = 100000, gem: int = 100000) -> void:  # bậc mở = t, bốn món ở các cấp lv
	Progress.s = SaveStore.fresh(); var G: Array = Progress.rule().gate
	for k in t - 1: Progress.s.rua.flags[G[k][0]] = true
	for i in 4: Progress.s.gear[o()[i]] = lv[i]
	Progress.s.wallet.gold = gold; Progress.s.wallet.gem = gem; Progress.s.wallet.wood = 100000; Progress.s.wallet.stone = 100000
func tong() -> int: return o().reduce(func(a: int, id: String) -> int: return a + int(Progress.s.gear[id]), 0)
func trang_thai(t: int) -> Dictionary:
	var c := 10 * t
	return {"4 đầy bậc 1": [10, 10, 10, 10], "4 đầy bậc đang mở": [c, c, c, c], "1 gần đầy": [c - 1, c, c, c], "2 gần đầy": [c - 2, c - 1, c, c], "3 gần đầy": [c - 1, c - 1, c - 2, c]}

# ---------------- rương gỗ ----------------
func _ruong_go() -> void:
	var c: Dictionary = Data.shop.chests.wood
	ok(int(c.gold) == 30 and int(c.n) == 1 and c.rates == [0.7, 0.25, 0.05] and c.lv == [3.0, 5.0, 9.0], "giá, tỉ lệ, số cấp rương gỗ giữ nguyên")
	for t in range(1, 9):
		var cao := 0; var loi := 0; var sai := 0; var bat_dau := 100000; var cuoi := bat_dau
		for ten: String in trang_thai(t):
			dat(t, trang_thai(t)[ten], bat_dau)
			for i in 80:  # mở liên tiếp
				var g := Progress.have("gold"); var lv0: Array = o().map(func(id: String) -> int: return int(Progress.s.gear[id]))
				var r := Progress.open_chest("wood"); var back := Progress.have("gold") - g + 30; cao = maxi(cao, back)
				if Progress.have("gold") > g: loi += 1
				var up := int(c.lv[int(r[0].tier) - 1]); var bac := t; var them := 0
				for k in 4:
					var d := int(Progress.s.gear[o()[k]]) - int(lv0[k])
					if d > 0: them = d; bac = bac_cua(int(lv0[k]))
				var moi := mini(hoan(bac, up - them), 30)
				if back != moi: sai += 1
			cuoi = maxi(cuoi, Progress.have("gold"))
		ok(cao <= 30 and loi == 0 and cuoi <= bat_dau, "bậc %d: hoàn cao nhất %d ≤ 30, không lần mở nào lời (%d lần lời)" % [t, cao, loi])
		ok(sai == 0, "bậc %d: số hoàn đúng công thức cũ có trần 30 (%d lần lệch)" % [t, sai])
	dat(8, [80, 80, 80, 80], 1000)
	for i in 500: Progress.open_chest("wood")
	ok(Progress.have("gold") <= 1000, "bậc 8, bốn món đầy, 500 rương liên tiếp: 1000 → %d Vỏ Sò" % Progress.have("gold"))
	dat(8, [80, 80, 80, 80], 0); var r := Progress.open_chest("wood", true)
	ok(Progress.have("gold") == hoan(8, int(c.lv[int(r[0].tier) - 1])), "rương miễn phí không trả Vỏ Sò: hoàn như cũ (%d)" % Progress.have("gold"))

# ---------------- rương Ngọc ----------------
func _ruong_ngoc() -> void:
	var c: Dictionary = Data.shop.chests.crystal; var tran := int(c.gem) * int(Data.shop.swap.gold) / int(Data.shop.swap.gem)
	ok(int(c.gem) == 30 and int(c.n) == 3 and c.lv == [3.0, 5.0, 9.0] and tran == 360, "rương Ngọc giữ nguyên; 30 Ngọc đổi được %d Vỏ Sò" % tran)
	for t in range(1, 9):
		var cao := 0; var sai := 0
		for ten: String in trang_thai(t):
			dat(t, trang_thai(t)[ten], 0)
			for i in 40:
				var g := Progress.have("gold"); var gem := Progress.have("gem"); var full := tong() == 40 * t; var r := Progress.open_chest("crystal"); var back := Progress.have("gold") - g; cao = maxi(cao, back)
				if gem - Progress.have("gem") != 30: sai += 1
				if full:
					var m := 0
					for q: Dictionary in r: m += hoan(t, int(c.lv[int(q.tier) - 1]))
					if back != mini(m, tran): sai += 1
		ok(cao <= tran and sai == 0, "rương Ngọc bậc %d: hoàn cao nhất %d, không bị ép theo trần 30 (%d lần lệch)" % [t, cao, sai])
	dat(8, [80, 80, 80, 80], 0); seed(5); var cao8 := 0
	for i in 200: var g := Progress.have("gold"); Progress.open_chest("crystal"); cao8 = maxi(cao8, Progress.have("gold") - g)
	ok(cao8 > 200, "bậc 8 đầy: rương Ngọc vẫn hoàn theo cấp như cũ (tới %d)" % cao8)

# ---------------- cửa hàng ----------------
func ngay_co(k: String) -> int:  # ngày đầu tiên cửa hàng bày món loại k
	for d in range(1, 200):
		Progress.s.rua.day = d
		for q: Dictionary in Progress.deals():
			if q.k == k: return d
	return 0
func chi_so(k: String) -> int:
	var l := Progress.deals()
	for i in l.size():
		if l[i].k == k: return i
	return -1

func _cua_hang() -> void:
	var rate := int(Data.shop.swap.gold) / int(Data.shop.swap.gem)
	for k: String in ["gear1", "gear2", "gear3"]:
		var up := int(Data.shop.deal[k].n); var sai: Array = []; var loi := 0
		for t in range(1, 9):
			for sub in range(1, 10):
				dat(t, [10 * t - 5, 10 * t - 5, 10 * t - 5, 10 * t - 5]); var day := ngay_co(k); var i := chi_so(k); var id: String = Progress.deals()[i].id
				Progress.s.gear[id] = 10 * (t - 1) + sub; var q: Dictionary = Progress.deals()[i]
				var vang := int(q.cost.get("gold", 0)); var tra := vang + int(q.cost.get("gem", 0)) * rate; var g := Progress.have("gold")
				if not Progress.buy_deal(i): sai.append("b%d c%d không mua được" % [t, sub]); continue
				var back := Progress.have("gold") - g + vang; var moi := mini(hoan(t, maxi(0, up - (10 - sub))), tra)
				if back != moi or int(Progress.s.gear[id]) != 10 * (t - 1) + mini(10, sub + up): sai.append("b%d c%d: %d/%d" % [t, sub, back, moi])
				if vang > 0 and Progress.have("gold") >= g: loi += 1
			dat(t, [10 * t, 10 * t, 10 * t, 10 * t]); ngay_co(k); var j := chi_so(k); var vi0 := Progress.have("gold")
			if Progress.buy_deal(j) or Progress.have("gold") != vi0: sai.append("b%d cấp 10 vẫn bán" % t)
		ok(sai.is_empty(), "%s mọi bậc, cấp 1–10: hoàn đúng phần dư, không quá giá đã trả %s" % [k, sai.slice(0, 4)])
		ok(loi == 0, "%s: mua bằng Vỏ Sò không lần nào lời (%d)" % [k, loi])
	dat(3, [25, 25, 25, 25]); var day2 := ngay_co("gear2"); var i2 := chi_so("gear2"); var moi_id: String = Progress.deals()[i2].id; Progress.s.gear.erase(moi_id); var q2: Dictionary = Progress.deals()[i2]; var g2 := Progress.have("gold")
	ok(Progress.buy_deal(i2) and Progress.have("gold") == g2 - int(q2.cost.gold), "món mới tinh: không có cấp dư, không hoàn")

# ---------------- lò rèn ----------------
func gia_re_nhat(k: String) -> float:  # Vỏ Sò rẻ nhất mua được một gỗ (hoặc đá): cửa hàng hằng ngày hay quầy lái buôn
	var r := float(Data.shop.deal[k].gold) / float(Data.shop.deal[k].n)
	for q: Dictionary in Data.turtle.events.items.trader.offers:
		if q.k == "pack": r = minf(r, float(q.gold) / (2.0 * float(q.n)))
	return r

func _lo_ren() -> void:
	var sai: Array = []; var co := 0; var cao := 0
	for t in range(1, 9):
		for lan: int in [1, 2, 4, 31]:  # lượt rèn không chia hết cho 3 là ra trang bị
			for i in 30:
				dat(t, [10 * t - 1, 10 * t, 10 * t, 10 * t], 0); Progress.s.rua.forged = lan - 1; var p := Tribe.forge_price(); Progress.s.rua.forged = lan
				var worth := floori(int(p.wood) * gia_re_nhat("wood") + int(p.stone) * gia_re_nhat("stone")); var id := Progress.forge(); var back := Progress.have("gold"); cao = maxi(cao, back)
				if back > 0 and not "Cấp dư đổi ra %d Vỏ Sò" % back in bao: sai.append("không báo %d" % back)
				bao.clear()
				if id != o()[0] or back > worth or not back in [mini(hoan(t, 1), worth), mini(hoan(t, 2), worth)]: sai.append("b%d lần %d: %d (trần %d)" % [t, lan, back, worth])
				if back > 0: co += 1
	ok(sai.is_empty(), "lò rèn: cấp dư hoàn đúng, không quá giá vật liệu rẻ nhất %s" % [sai.slice(0, 4)])
	ok(co == 8 * 4 * 30, "lò rèn: lần nào dư cấp cũng được hoàn (%d/960, cao nhất %d)" % [co, cao])
	dat(8, [80, 80, 80, 80], 0); var ra := 0
	for k in range(1, 30): Progress.s.rua.forged = k; var id := Progress.forge(); ra += 1 if id == "core" or Data.has_weapon(id) else 0
	ok(ra == 29 and Progress.have("gold") == 0, "bốn món đầy: lò ra vũ khí hoặc Lõi Thú như cũ, không hoàn thêm (%d, %d)" % [ra, Progress.have("gold")])

# ---------------- lái buôn ----------------
func _lai_buon() -> void:
	var T: Variant = load("res://scripts/turtle/trader_screen.gd"); var gia_ := 0
	for q: Dictionary in Data.turtle.events.items.trader.offers:
		if q.k == "gear": gia_ = int(q.gold)
	for ten: String in trang_thai(8):
		dat(8, trang_thai(8)[ten], 1000); Progress.s.rua.event = {"day": Tribe.day(), "kind": "trader", "got": []}; bao.clear()
		var ok_: bool = T.buy("gear"); ok(ok_ and Progress.have("gold") <= 1000, "lái buôn bậc 8 (%s): giá %d, hoàn không quá giá (còn %d/1000)" % [ten, gia_, Progress.have("gold")])
		var ve_ := Progress.have("gold") - 1000 + gia_; ok(ve_ > 0 and "Cấp dư đổi ra %d Vỏ Sò" % ve_ in bao, "lái buôn (%s): báo rõ hoàn %d" % [ten, ve_])

# ---------------- chuẩn bị thêm giữ nguyên sự kiện ----------------
func chuan(v: Variant) -> String: return JSON.stringify(JSON.parse_string(JSON.stringify(v)))  # số nguyên và số thực sau khi đọc lại so như nhau
func su_kien() -> String: var r: Dictionary = Progress.s.rua; return chuan([r.get("event"), r.get("ev_bag"), r.get("ev_next"), r.get("eve"), Progress.s.shop, r.day])
func chup() -> String: return chuan([su_kien(), Progress.s.rua.get("mis"), Progress.s.wallet])

func _su_kien() -> void:
	for v in [1, 2, 3, 4]:
		await ngay_trum(v); ok(not Tribe.needs_route() and Tribe.event() == "", "vùng %d ngày trùm: không tới lượt sự kiện mới" % v)
	for co_sk: bool in [false, true]:
		await ngay_trum(2); var day := Tribe.day(); await lay_tim(); await vao_dem(); await thua_dem()
		if co_sk: Tribe.d()["event"] = {"day": day, "kind": "trader", "got": ["sp"]}
		Tribe.d()["ev_bag"] = ["ash", "moon"]; Tribe.d()["ev_next"] = day; Tribe.d()["eve"] = {"base": 0, "got": [0]}
		Progress.take_gift(); Progress.deals(); Progress.s.shop.got = [0, 1]; Tasks.add("gather", 7); Progress.commit()
		var truoc := chup(); var dau := su_kien(); var lech: Array = []
		for i in 3:
			bam("Chuẩn bị thêm"); await ve(1.0)
			if chup() != truoc: lech.append("chuẩn bị %d" % (i + 1))
			await mo_lai(); await shut()
			if chup() != truoc: lech.append("mở lại %d" % (i + 1))
			tw.ring_bell(); await ve(3.0); await thua_dem(); truoc = chup()  # đánh nhau thì ví và việc "hạ quái" đổi, so tiếp từ đây
		if su_kien() != dau: lech.append("sau ba đêm")
		ok(lech.is_empty(), "chuẩn bị thêm ba lần, mở lại ba lần (%s): sự kiện, quà, cửa hàng, nhiệm vụ giữ nguyên %s" % ["có sự kiện" if co_sk else "không sự kiện", lech])

# ---------------- màn cửa hàng ----------------
func chu() -> String: return " | ".join(m.open.find_children("*", "Label", true, false).map(func(l: Label) -> String: return l.text))

func _man_hang() -> void:
	await ngay_trum(3); Progress.s.wallet.gold = 1000; Progress.s.wallet.gem = 100
	var day := ngay_co("gear2"); var i := chi_so("gear2"); var id: String = Progress.deals()[i].id; var t := Progress.tier(id) if Progress.s.gear.has(id) else 3
	Progress.s.gear[id] = 10 * (t - 1) + 9; var du := mini(hoan(t, 4), int(Progress.deals()[i].cost.gold))
	m.show_screen("shop"); await sec(0.4); var s := chu()
	ok("Cấp 10, hoàn %d Vỏ Sò" % du in s, "thẻ hàng ghi rõ lên cấp 10 và hoàn %d Vỏ Sò" % du)
	var nut := m.open.find_child("doi_%d" % i, true, false) as Button
	if nut: nut.pressed.emit()
	await sec(0.3); s = chu()
	ok("Hoàn %d Vỏ Sò" % du in s and not "Cấp 10, hoàn" in s, "mua xong thẻ ghi đúng số đã hoàn %d, không tính lại" % du)
	ShopScreen.sub = "chest"; (m.open as ShopScreen).rebuild(); await sec(0.3)
	ok("không quá giá đã trả" in chu(), "ghi chú rương: cấp dư hoàn không quá giá đã trả"); ShopScreen.sub = "day"
	await shut()
	for k: String in Data.gear.slots: Progress.s.gear[k] = 10
	Tribe.d()["event"] = {"day": Tribe.day(), "kind": "trader", "got": []}
	var lb: Variant = load("res://scripts/turtle/trader_screen.gd").new(); m._show(lb); await sec(0.4)
	var g := Progress.have("gold"); (lb.find_child("mua_gear", true, false) as Button).pressed.emit(); await sec(0.3)
	var ve_ := Progress.have("gold") - g + 60
	ok(ve_ > 0 and "Đã nhận, hoàn %d Vỏ Sò" % ve_ in chu(), "lái buôn: thẻ ghi rõ đã hoàn %d" % ve_)
	await shut()
