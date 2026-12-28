class_name BeastTry
extends RefCounted
## Chỉ dùng cho test và chụp ảnh: dựng làng mẫu ở sáng ngày trùm của từng vùng. Không có trong bản game.
const START := [1, 6, 14, 26, 41]
const LV := [10, 26, 46, 66, 76]  # tổng cấp vũ khí hợp với đêm trùm từng vùng

static func make(n: int) -> Dictionary:  # bản lưu ở sáng ngày trùm vùng n, làng và đồ hợp với lúc đó
	var o := SaveStore.fresh(); var r: Dictionary = o.rua; var f: Dictionary = r.flags; o.tutorial = 2; o.claimed["tip:dodge"] = true; r.day = int(START[n - 1]) + int(Tribe.LENS[n - 1]) - 1; r.nights = r.day - 1; o.level = [7, 13, 20, 28, 31][n - 1]; o.sp = 6
	for k: String in ["give", "down", "bell", "night", "dusk", "chop", "teal", "red"]: f["tip:" + k] = true
	f["bup"] = true
	for k in range(1, n):
		f[Tribe.won_flag(k)] = true; r["ch%d" % (k + 1)] = START[k]; f["ch%d" % (k + 1)] = true; f["heart" if k == 1 else "heart%d" % k] = true
		if Tribe.SAVED.has(k): f[Tribe.SAVED[k][0]] = true
	if n < 5: f["heart" if n == 1 else "heart%d" % n] = true
	if Tribe.SAVED.has(n): f[Tribe.SAVED[n][0]] = true
	if n >= 2: f["nest"] = "keep"
	if n >= 4: f["gum"] = "keep"
	for b: String in Beast.OPEN:
		if int(Beast.BOSS[b]) < n: f["met:" + b] = true; r["beast"] = b
	var up: int = [2, 4, 5, 5, 5][n - 1]
	for id: String in Data.buildings.order:
		if not Data.buildings.items[id].has("open") or f.has(Data.buildings.items[id].open): r.build[id] = {"lv": up if n < 4 or id not in ["forge", "brick", "bronze", "heart"] else 3 + int(n == 5), "paid": {}, "broken": false}
	for id: String in Data.weapons.fam_order.slice(0, [3, 6, 6, 6, 6][n - 1]): o.weapons[id] = LV[n - 1]
	o.load = {"stone": "sling", "b1": "spear", "b2": "bow"}; f["gate"] = [1, 3, 5, 7, 8][n - 1]
	for q: String in Data.skins.items: o.seen["skin:" + q] = true  # khỏi báo dồn lúc mới nhảy tới
	for q: String in Data.tgear.items: o.seen["tg:" + q] = true
	o.wallet.merge({"wood": 200, "stone": 200, "gold": 500, "gem": 20}, true); return o
