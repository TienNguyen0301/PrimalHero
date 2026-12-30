extends "res://tests/test_b43_map.gd"
## Đồ nghề chung của test B4.3.2.4 và công cụ chụp ảnh chuẩn của code .3.
## Chạy cảnh này trên cây code a4db891 (.3) thì ghi res://tests/b4324_anh_3.json: md5 của day_def, route_def, HuntPoi.plan mọi ngày × lối × sự kiện.
## Vì phải biên dịch được trên .3 nên file này chỉ gọi hàm đã có ở .3.
const ANH := "res://tests/b4324_anh_3.json"
var _v := 0  # vùng đang dựng, 6 = vùng tự do sau trùm cuối

func _mo(tag: String) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://%s.json" % tag; Progress.store = SaveStore.new(SV); _xoa()

func cong_tac(trail: bool, vein: bool, alpha: bool, chest: bool) -> void:
	Data.poi.on.trail = trail; Data.poi.on.vein = vein; Data.poi.on.alpha = alpha; Data.poi.on.chest = chest
func bat() -> void: cong_tac(true, true, true, true)
func tat() -> void: cong_tac(false, false, false, false)

func vung_cua(sd: int) -> int:
	var o := 1
	for v in range(2, 6):
		if sd >= int(NGAY[v]): o = v
	return o

func shut() -> void:  # hạ hàng loạt quái làm lên cấp: còn lượt chọn thì màn chọn cứ mở lại mãi
	Progress.pending_levels = 0; await super()

func dat(sd: int) -> void:  # buổi sáng ở bước kịch bản sd (1..45; từ 46 là vùng tự do), đồ và đàn thú trống, chuồng cấp 3
	var v := 6 if sd > 45 else vung_cua(sd)
	if v != _v:
		if v == 1: await fresh(1, {"bench": 1}, [], 100, 100)
		else: await land(mini(v, 5), 1)
		get_tree().paused = false; tw.set_physics_process(false); _v = v
	if v == 6: Tribe.d().flags["won5"] = true; Tribe.d().day = sd
	else: _ngay_(v, sd - int(NGAY[v]) + 1)
	lam_sach()

func lam_sach() -> void:
	var d := Tribe.d(); d.build["pen"] = {"lv": 3, "paid": {}, "broken": false}; d["route"] = "safe"; d["today"] = {}
	for k: String in ["event", "trail_on", "haul", "prep", "goal_paid", "goal_got"]: d.erase(k)
	d["trail"] = ""; d["tamed"] = []; Progress.s.gear = {}; Progress.s.mounts = {}; Progress.trail_dawn()

func su_kien(e: String) -> void:
	Tribe.d().erase("event")
	if e != "": Tribe.d()["event"] = {"day": Tribe.day(), "kind": e, "got": []}

func loi_cua_ngay() -> Array: return ["safe", "danger"] if Tribe.needs_route() else [""]
func sk_cua_ngay() -> Array:  # sự kiện có thể gặp: ngày hai lối ở vùng 2–4
	return ["", "trader", "ruin", "ash"] if Tribe.needs_route() and _v >= 2 and _v <= 4 else [""]

func bam_md5(o: Variant) -> String: return JSON.stringify(o).md5_text()
func dinh_danh(r: String) -> Array:  # [day_def, route_def, plan khi trail bật]
	Tribe.d()["route"] = r; var o := Tribe.day_def(); var o2 := Tribe.route_def(r) if r != "" else {}
	return [bam_md5(o), bam_md5(o2) if r != "" else "", bam_md5(HuntPoi.plan(o, Tribe.day(), r))]

func ds_buoc() -> Array: return range(1, 58)  # 45 ngày kịch bản và 12 ngày tự do (hai vòng chu kỳ)

func _ready() -> void:
	_mo("b4324_anh"); cong_tac(false, false, false, false); var o := {}
	for sd: int in ds_buoc():
		await dat(sd); Data.poi.on.trail = true; lam_sach()
		for r: String in loi_cua_ngay():
			for e: String in sk_cua_ngay():
				su_kien(e); o["%d|%s|%s" % [sd, r, e]] = dinh_danh(r)
		Data.poi.on.trail = false
	var f := FileAccess.open(ANH, FileAccess.WRITE); f.store_string(JSON.stringify(o, "\t", true)); f.close()
	print("B4324_ANH: %d bản đồ -> %s" % [o.size(), ANH]); get_tree().quit()
