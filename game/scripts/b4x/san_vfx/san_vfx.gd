class_name SanVfx
extends RefCounted
## Cổng vào hai phòng thử hiệu ứng: ?vfxshow=1 (bày từng hiệu ứng) và ?vfxsan=1 (sân giao tranh).
## Máy bàn: -- vfxshow=1 | vfxsan=1. Thêm kich=<bài> quay=<giây> ra=<thư mục> để chạy không người.
## Cả hai chạy trên bản lưu riêng user://vfx_san.json, dựng mới mỗi lần mở: không đọc, không ghi bản lưu thật.
const SAVE := "user://vfx_san.json"

static func arg(k: String) -> String:
	for q: String in OS.get_cmdline_user_args():
		var z := q.split("=")
		if z[0] == k: return z[1] if z.size() > 1 else "1"
	if OS.has_feature("web"):
		var v: Variant = JavaScriptBridge.eval("new URLSearchParams(location.search).get('%s')||''" % k)
		return String(v) if v != null else ""
	return ""

static func on() -> bool: return arg("vfxshow") == "1" or arg("vfxsan") == "1"

static func open(tree: SceneTree) -> void:  # gọi từ màn mở game trước khi nạp bản lưu
	own_save(); Late.start(tree)
	WaitScreen.open.call_deferred(tree, "res://scripts/b4x/san_vfx/%s.tscn" % ("show" if arg("vfxshow") == "1" else "san"))

static func own_save() -> void:
	Progress.set_mode("rua"); Progress.store = SaveStore.new(SAVE); Progress.s = SaveStore.fresh(); B4x.begin(Progress.s)
	var s: Dictionary = Progress.s
	s.tutorial = 2; s.stats.kills = 9; s.claimed["tip:dodge"] = true; s.rua.day = 3; s.level = 4; s.rua.build["bench"] = {"lv": 1, "paid": {}, "broken": false}; s.weapons["spear"] = 1; Progress._fit()
	for f: String in ["tip:dusk", "tip:night", "tip:give", "tip:down", "tip:chop", "tip:teal", "tip:red", "tip:bell"]: s.rua.flags[f] = true

static func btn(text: String, cb: Callable, c: Color = UiKit.MOSS, size: int = 30, h: float = 96.0) -> Button:
	var b := UiKit.button(text, cb, c); b.custom_minimum_size = Vector2(0, h); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; b.add_theme_font_size_override("font_size", size); b.clip_text = true; return b

static func particles(root: Node) -> int:  # hạt đang hiện: MultiMesh cộng hạt GPU/CPU
	var n := 0
	for o: Node in root.find_children("*", "GeometryInstance3D", true, false):
		if not (o as Node3D).is_visible_in_tree(): continue
		if o is MultiMeshInstance3D and (o as MultiMeshInstance3D).multimesh:
			var m := (o as MultiMeshInstance3D).multimesh; n += m.instance_count if m.visible_instance_count < 0 else m.visible_instance_count
		elif o is GPUParticles3D and (o as GPUParticles3D).emitting: n += (o as GPUParticles3D).amount
		elif o is CPUParticles3D and (o as CPUParticles3D).emitting: n += (o as CPUParticles3D).amount
	return n
