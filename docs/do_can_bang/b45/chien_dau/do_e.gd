extends "res://tests/do_dem.gd"
## Đêm đo của Agent E: thêm vào tham số do_dem
## thu=<cự thú> · heat=0.07 (sườn nóng Ba Sừng) · lua=cu (lửa công trình ăn theo hero như trước D1)
## nights=<file> · cap=sling:51,bow:51 (tổng cấp từng món) · mon=sling (chỉ mang món này) · sua=sling.6.chain:2;blow.8.radius:2.4 (vá weapons trong bộ nhớ)
static func patch(spec: String) -> void:
	for p: String in spec.split(";", false):
		var kv := p.split(":"); var q := kv[0].split("."); Data.weapons.fam[q[0]].tiers[int(q[1]) - 1][q[2]] = float(kv[1]) if q[2] == "radius" else int(kv[1])
	Data._fam.clear()

func _doi(o: Dictionary) -> void:
	for p: String in String(a.get("cap", "")).split(",", false):
		var k := p.split(":"); o.weapons[k[0]] = int(k[1])

func _ready() -> void:
	for q in OS.get_cmdline_user_args():
		var k := q.split("="); a[k[0]] = "=".join(k.slice(1))
	if a.has("sua"): patch(a.sua)
	if a.has("nights"): Data.nights = JSON.parse_string(FileAccess.get_file_as_string(a.nights))  # MD-27: bản nights.json thử, không đụng file game
	Beast.force = a.get("thu", ""); BeastPower.heat_k = float(a.get("heat", "0.09")); BeastPower.dealt = 0; StatusSet.lua_cu = a.get("lua", "") == "cu"
	var cu_sua: String = a.get("sua", "")
	super()
	if a.has("sua"): a["sua"] = cu_sua

func _static() -> Dictionary:  # đúng lúc đêm bắt đầu (sáng ra game đã trao món theo mốc)
	_doi(Progress.s)
	if a.has("mon"):
		var w: String = a.mon; Progress.s.weapons = {w: Progress.s.weapons.get(w, 1)}; Progress.s.load = {"stone": w, "b1": "", "b2": ""}; Progress.s.equipped = [w]; Progress.s.pick = {}; tw.player._refresh()
	var out := super()
	out.merge({"thu": Beast.id(), "caps": Progress.s.equipped.map(func(i: String) -> String: return "%s:%d" % [i, int(Progress.s.weapons[i])])})
	return out

func _finish(win: bool) -> void:
	stat["beast_dmg"] = BeastPower.dealt
	super(win)
