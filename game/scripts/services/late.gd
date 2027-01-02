class_name Late
extends Node
## Những thứ chưa cần lúc vào làng thì làm sau: mã các màn phủ, ảnh hiệu ứng, và trên web là gói dữ liệu thứ hai (trang tải kéo ngầm).
## Nạp từng món lúc hero đứng yên; còn sót thì nạp nốt khi màn hình tối lúc xuống đất. Màn nào mở sớm hơn thì tự nạp ngay lúc mở.
const SCREENS := ["ui/confirm_screen", "ui/settings_screen", "ui/profile_screen", "ui/kit_screen", "turtle/shop_screen", "turtle/turtle_screen", "turtle/village_screen", "turtle/journey_screen", "turtle/villager_screen", "turtle/night_screen", "turtle/lay_screen", "side/side_screen", "ui/level_up_screen", "ui/result_screen", "turtle/route_screen", "turtle/nest_screen", "turtle/hunter_screen", "turtle/chapter_screen", "turtle/tasks_screen", "turtle/offer_screen", "turtle/evolve_screen", "turtle/trader_screen", "b4x/journey_map_screen", "b4x/trait_screen", "b4x/unlock_screen"]
const SHEETS := ["dust", "boulder", "bomb", "slam", "lava", "icehit", "thunder", "ice", "toxic", "react", "meteor", "spikes"]
const PACK := "/tmp/them.pck"  # trang tải chép gói thứ hai vào đây
static var full: bool = true  # đã có đủ dữ liệu; bản máy tính luôn đủ
static var me: Late
static var _keep: Array = []
var world: Node  # không ghi kiểu World ở đây: file này nạp lúc khởi động, nhắc tới là kéo cả mã thế giới vào dịch một cục
var _todo: Array[String] = []
var _t: float = 0.0

static func make(p: String) -> Variant: return (load("res://scripts/%s.gd" % p) as GDScript).new()

static func start(tree: SceneTree) -> void:  # gọi một lần lúc mở game
	if me: return
	me = Late.new(); me.process_mode = Node.PROCESS_MODE_ALWAYS; me.name = "Late"; tree.root.add_child.call_deferred(me)
	if OS.has_feature("web") and int(JavaScriptBridge.eval("window.goiThem|0")) == 1: full = false
static func got() -> float: return 1.0 if full else float(JavaScriptBridge.eval("window.goiTai||0"))
static func fresh() -> bool: return Tribe.day() == 1 and int(Progress.s.level) == 1 and int(Progress.s.xp) == 0  # làng mới tinh: gói đầu là đủ

static func watch(w: Node, sheets: Array) -> void:  # vào làng rồi: bắt đầu nạp dần
	if me == null or me.world != null and is_instance_valid(me.world): return
	me.world = w; me._todo.clear()
	for s: String in SHEETS + sheets: me._todo.append("res://assets/vfx/eteru/%s.webp" % s)
	for s: String in SCREENS: me._todo.append("res://scripts/%s.gd" % s)

static func flush() -> void:
	if me == null: return
	while not me._todo.is_empty(): me._one()

func _one() -> void:
	var p: String = _todo.pop_front()
	if p.ends_with(".webp"): load("res://scripts/world/flip.gd").warm([p.get_file().get_basename()])
	elif not ResourceLoader.has_cached(p) and ResourceLoader.exists(p): _keep.append(load(p))

func _process(dt: float) -> void:
	_t += dt
	if _t < 0.15: return
	_t = 0.0
	if not full:
		if int(JavaScriptBridge.eval("window.goiXong|0")) == 1:
			full = ProjectSettings.load_resource_pack(PACK); print("Gói thứ hai: %s sau %d ms" % ["xong" if full else "HỎNG", Time.get_ticks_msec()])
			if not full: JavaScriptBridge.eval("window.goiXong=0;window.taiThem&&taiThem()")
		return
	if _todo.is_empty() or WaitScreen.now or world == null or not is_instance_valid(world) or world.player == null: return
	if get_tree().paused or world.player.velocity.length_squared() < 0.1: _one()
