class_name HuntMap
extends RefCounted
## Bố cục bản đồ săn của B4.3: bốn khung đường làm tay, mỗi khung hai biến thể (rặng cây đá chắn, chỗ đặt mục tiêu) và có thể lật bắc nam. Bảng ngày ở layouts.json.
## Hàm thuần theo ngày và lối, KHÔNG gọi số ngẫu nhiên chung vì màn chọn đường gọi để xem trước. Chỉ đổi hình đường và chỗ đặt: loại mỏ, số món, quái, thưởng lấy nguyên từ bố cục cũ.
const STEP := 1.5  # hai mỏ liền nhau trong rặng: khít tới mức không lách qua được, muốn qua thì chặt hoặc đi vòng

static func code(day: int, route: String) -> String:  # mã khung của một lối: "C2'" = khung C, biến thể 2, lật; "" = bố cục cũ
	var L: Dictionary = Data.layouts; var at := Tribe.bal() + day - Tribe.day(); var late := day - at; var k := ""
	if not L.has("days"): return ""
	if Tribe.stage() == 6 or Tribe.stage() == 1 and Tribe.done() and not Tribe.want_rescue():  # vùng tự do: xoay vòng
		var q: Array = L.free[posmod(day, L.free.size())]; k = q[1] if route == "danger" else q[0]; late = 0
	else:
		if Tribe.stage() == 1 and Tribe.done(): at = 4  # lỡ chưa cứu Bụp: vẫn là Trảng Tê Giác
		var e: Dictionary = L.days.get(str(at), {}); k = e.get("danger", e.get("safe", "")) if route == "danger" else e.get("safe", "")
	if k == "" or not bool(L.on.get(k[0], false)): return ""
	return k if late % 2 == 0 else k[0] + ("2" if k[1] == "1" else "1") + k.substr(2)  # kẹt lại một ngày kịch bản (chưa hạ được trùm) thì đổi biến thể để hai ngày liền không y hệt

static func base(day: int, route: String) -> Dictionary:  # {} = giữ bố cục cũ
	if day == Tribe.day() and not Story.frame().is_empty(): return Story.frame()  # B4X: chương có chuyện dùng khung của chuyện
	var k := code(day, route)
	if k == "": return {}
	var F: Dictionary = Data.layouts.frames[k[0]]; var v: Dictionary = F["var"][k[1]]; var o := {"map": k, "lat": k.ends_with("'"), "paths": F.paths.duplicate(true), "clusters": F.clusters.duplicate(true), "nodes": F.nodes.duplicate(true), "ridges": [], "spots": {"goal": v.goal.duplicate(), "cage": v.cage.duplicate(), "nest": F.nest.duplicate()}}
	o.clusters.append(v.lead.duplicate())
	var left := 0.0; var last: Array = []
	for r: Array in v.ridges:
		var l: Array = []
		if r[1][0] != last: left = 0.0  # nối tiếp rặng trước thì giữ đều khoảng cách, không để hai mỏ chồng nhau
		last = r[1][-1]
		for i in range(1, r[1].size()):
			var a := Vector2(r[1][i - 1][0], r[1][i - 1][1]); var b := Vector2(r[1][i][0], r[1][i][1]); var n := a.distance_to(b); var t := left
			while t <= n: var p := a.lerp(b, t / n); l.append([snappedf(p.x, 0.01), snappedf(p.y, 0.01)]); t += STEP
			left = t - n
		o.ridges.append([r[0], l])
	return o

static func lay(o: Dictionary, b: Dictionary) -> Dictionary:  # đặt đồ, quái của bố cục cũ vào khung mới: số món từng mỏ, số cụm, quái từng cụm không đổi
	o = o.duplicate(true)
	if b.is_empty(): return o
	for k: String in ["map", "lat", "paths", "ridges", "spots"]: o[k] = b[k]
	var n: int = o.clusters.size()
	for i in n: o.clusters[i].center = b.clusters[-1 if i == n - 1 else i]  # cụm cuối luôn canh mục tiêu
	for k: String in ["wood", "stone"]:
		var at: Array = b.nodes.filter(func(q: Array) -> bool: return q[0] == k); var i := 0
		for q: Array in o.nodes:
			if q[0] == k: q[1] = at[i][1]; q[2] = at[i][2]; i += 1
	for k: String in ["heart", "chest", "cage"]: if o.has(k): o[k] = spot(o, k, o[k])
	if Tribe.want_rescue(): o["cage"] = spot(o, "cage", [])
	return o
static func spot(o: Dictionary, k: String, old: Array) -> Array:  # chỗ đặt lồng, Đá Tim, rương, ổ; Đá Tim và rương không bao giờ cùng ngày nên chung một chỗ
	return (o.spots["goal" if k in ["heart", "chest"] else k] as Array).duplicate() if o.has("spots") else old

static func flip(o: Dictionary, old: bool) -> void:  # lật bắc nam, chạy sau khi đã đặt xong mọi thứ; bố cục cũ thì theo cờ cũ
	if not bool(o.get("lat", old)): return
	o["flip"] = true
	for l: Array in o.paths:
		for q: Array in l: q[1] = -float(q[1])
	for c: Dictionary in o.clusters: c.center[1] = -float(c.center[1])
	for q: Array in o.nodes: q[2] = -float(q[2])
	for r: Array in o.get("ridges", []):
		for q: Array in r[1]: q[1] = -float(q[1])
	for k: String in ["cage", "heart", "chest", "nest"]:
		if o.has(k): o[k] = [o[k][0], -float(o[k][1])]

static func place(day: int, route: String) -> String:  # tên nơi của lối dữ, "" = tên cũ
	return String((Data.layouts.get("days", {}) as Dictionary).get(str(Tribe.bal() + day - Tribe.day()), {}).get("name", "")) if route == "danger" and code(day, route) != "" else ""
