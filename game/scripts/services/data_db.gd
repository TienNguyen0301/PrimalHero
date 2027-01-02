extends Node
## Bảng dữ liệu chỉ đọc (JSON có version). Không đặt thông số trong scene hay UI.
var weapons: Dictionary
var statuses: Dictionary
var enemies: Dictionary
var loot: Dictionary
var quests: Dictionary
var prog: Dictionary
var areas: Dictionary
var gear: Dictionary
var turtle: Dictionary
var buildings: Dictionary
var nights: Dictionary
var unlocks: Dictionary
var skills: Dictionary
var skins: Dictionary
var mounts: Dictionary
var tgear: Dictionary
var map: Dictionary
var shop: Dictionary
var beasts: Dictionary
var poi: Dictionary      # mục tiêu trên bản đồ săn, công tắc từng loại (B4.3)
var layouts: Dictionary  # bố cục bản đồ săn mới (B4.3)
var b4x: Dictionary      # công tắc, hành trình, chuyện từng ngày, thẻ nét của chương 1 làm lại
var journey: Dictionary
var story: Dictionary
var traits: Dictionary
var side: Dictionary     # chuyến phụ buổi sáng và kiểu đánh
var error: String = ""

var RES_NAME := {"gold": "Vàng", "stone": "Đá", "wood": "Gỗ", "bone": "Xương", "gem": "Ngọc", "heart": "Tim", "heart_stone": "Đá Tim", "core": "Lõi Thú"}
var RES_ICON := {"gold": "coin", "stone": "stone", "wood": "wood", "bone": "bone", "gem": "gem", "heart": "heart", "xp": "xp", "heart_stone": "gem", "core": "core"}
const HEROES := {"roc": "Róc", "bup": "Bụp", "veo": "Vèo", "meo": "Mèo", "gam": "Gầm"}

var rua: bool = false  # đang ở chế độ Lưng Rùa
func set_mode(on: bool) -> void:  # chế độ Lưng Rùa: hai ô ví cũ thành Vỏ Sò (kiếm trong game) và Ngọc Rùa (mua hoặc thưởng)
	rua = on; RES_NAME.gold = "Vỏ Sò" if rua else "Vàng"; RES_NAME.gem = "Ngọc Rùa" if rua else "Ngọc"; RES_ICON.gold = "shell" if rua else "coin"; RES_ICON.gem = "tgem" if rua else "gem"

func _ready() -> void:
	load_all()

func load_all() -> bool:
	error = ""
	weapons = _read("weapons"); statuses = _read("statuses"); enemies = _read("enemies"); loot = _read("loot")
	quests = _read("quests"); prog = _read("progression"); areas = _read("areas"); gear = _read("gear")
	turtle = _read("turtle"); map = _read("map"); buildings = _read("buildings"); nights = _read("nights"); unlocks = _read("unlocks"); skills = _read("skills"); skins = _read("skins"); mounts = _read("mounts"); tgear = _read("tgear"); shop = _read("shop"); poi = _read("poi"); layouts = _read("layouts"); beasts = _read("beasts"); b4x = _read("b4x"); journey = _read("journey"); story = _read("story"); traits = _read("traits")
	side = _read("side")
	for n in range(2, 6):  # mỗi chương sau một file
		if FileAccess.file_exists("res://data/story_%d.json" % n): (story.days as Dictionary).merge(_read("story_%d" % n).get("days", {}))
	return error == ""

func _read(n: String) -> Dictionary:
	var f := FileAccess.open("res://data/%s.json" % n, FileAccess.READ)
	if f == null:
		error = "Thiếu file dữ liệu %s" % n
		return {}
	var v: Variant = JSON.parse_string(f.get_as_text())
	if not v is Dictionary or int((v as Dictionary).get("version", 0)) != 1:
		error = "File dữ liệu %s hỏng" % n
		return {}
	return v

func weapon(id: String) -> Dictionary: return fam_at(id, Progress.tier(id)) if weapons.fam.has(id) else (weapons.items[id] if weapons.items.has(id) else weapons.rua[id])  # loại vũ khí thì lấy đúng bậc đang có
func has_weapon(id: String) -> bool: return weapons.fam.has(id) or weapons.items.has(id) or weapons.rua.has(id)
func is_fam(id: String) -> bool: return weapons.fam.has(id)
var _fam: Dictionary = {}
func fam_at(id: String, t: int) -> Dictionary:  # số gốc của loại cộng phần riêng của bậc t (1..8)
	var k := "%s:%d" % [id, t]
	if not _fam.has(k): var o: Dictionary = (weapons.fam[id] as Dictionary).duplicate(); var f: String = o.name; o.merge(o.tiers[t - 1], true); o.erase("tiers"); o["fam"] = f; _fam[k] = o
	return _fam[k]
func is_stone(id: String) -> bool: return id != "" and weapon(id).kind == "stone"
func is_gear(id: String) -> bool: return gear.rua.has(id)  # ô trang bị của chế độ Lưng Rùa: hat, body, boots, neck
func gear_item(id: String) -> Dictionary: return gear_at(id, Progress.tier(id)) if is_gear(id) else gear.items.get(id, {})
func gear_at(id: String, t: int) -> Dictionary:  # hình và tên của ô đó ở bậc t (1..8)
	var k := "g:%s:%d" % [id, t]
	if not _fam.has(k): var o: Dictionary = (gear.rua[id] as Dictionary).duplicate(); o.merge(o.tiers[t - 1], true); o.erase("tiers"); _fam[k] = o
	return _fam[k]
func enemy(id: String) -> Dictionary: return enemies.items[id]
var _icons: Dictionary = {}  # giữ tham chiếu, vẽ trực tiếp trên canvas cần texture còn sống

func icon(n: String) -> Texture2D:
	if not _icons.has(n):
		_icons[n] = load("res://assets/ui/icons2/%s.png" % n)
	return _icons[n]

func tex(p: String) -> Texture2D:  # p = "kit/frame", "art/face_roc"
	if not _icons.has(p):
		_icons[p] = load("res://assets/ui/%s.png" % p)
	return _icons[p]

var _models: Dictionary = {}  # giữ model đã nạp tới sáng hôm sau, để quái, đạn hiện lại không phải đọc file lần nữa
func model(kind: String, id: String) -> PackedScene:
	var k := kind + "/" + id
	if not _models.has(k): _models[k] = load("res://assets/models/%s.glb" % k)
	return _models[k]
func trim() -> void: _models.clear()  # model còn đứng trong cảnh vẫn sống, chỉ bỏ những thứ hết dùng
