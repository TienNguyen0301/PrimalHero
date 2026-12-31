extends "res://tests/test_rua.gd"
## Đồ dùng chung của hai test Level: mở một ngày chuyện của chương 1 trên lịch mới.
func ngay(d: int, b: Dictionary = {}, fl: Dictionary = {}) -> void:
	pre = {"cal": 2, "story": {"flags": fl.duplicate()}, "traits": {"own": [], "on": []}}
	await fresh(d, b); tw.leave(); await sec(0.8); await shut()
	p.health.immune = true
func dat(q: Vector3) -> void:  # đưa hero tới chỗ q rồi cho chuyện chạy vài nhịp
	p.global_position = q * Vector3(1, 0, 1); p.reset_physics_interpolation(); await sec(0.15)
func v(a: Array) -> Vector3: return Vector3(float(a[0]), 0, float(a[1]))
func buoc() -> String: return String(tw.story.now().get("id", ""))
func xong_noi() -> void:
	while m.open: await shut()
func diet() -> void:  # hạ hết quái đang có
	for e in tw.enemies.duplicate():
		if is_instance_valid(e) and not e.health.dead: e.health.hold = false; e.health.plate = 1.0; e.health.hit(99999, 1.0, 1.0, false)
	await sec(0.1)
func foes() -> Array: return tw.story._st.get("foes", []).filter(func(e: Variant) -> bool: return is_instance_valid(e) and not e.health.dead)
func canh(t: float = 4.0) -> void:  # chờ cảnh chạy xong (đóng thoại nếu có)
	for i in int(t / 0.25):
		await sec(0.25)
		if m.open: await shut()
func dem_node(n_: Node) -> int:
	var s := 1
	for c in n_.get_children(): s += dem_node(c)
	return s
func het(ten: String) -> void:
	print("%s: %d test, %d hỏng" % [ten, n, fails]); get_tree().quit(1 if fails else 0)
func bat_dau(ten: String) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://%s.json" % ten; Progress.store = SaveStore.new(SV); DirAccess.remove_absolute(ProjectSettings.globalize_path(SV))
