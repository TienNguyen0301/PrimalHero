extends "res://tests/test_rua.gd"
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://repro3_b41.json"; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
	for won: int in [3, 4, 5]:
		Progress.s = SaveStore.fresh(); var f: Dictionary = Progress.s.rua.flags
		var G: Array = Progress.rule().gate
		for k in mini(won + 1, G.size()): f[G[k][0]] = true
		for id: String in Data.gear.slots: Progress.s.gear[id] = 10
		Progress.s.wallet.gold = 1000
		var t := Progress.tier_open()
		for i in 500: Progress.open_chest("wood")
		print("== hạ %d trùm, bậc mở %d, 4 món đang cấp 10 chờ tiến hoá: 500 rương gỗ, Vỏ Sò 1000 -> %d (%s cấp 10)" % [won, t, Progress.have("gold"), "vẫn" if Progress.s.gear.values().all(func(v: Variant) -> bool: return int(v) == 10) else "không còn"])
	get_tree().quit(0)
