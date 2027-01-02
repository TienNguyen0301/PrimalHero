class_name KitParts
extends RefCounted
## Mảnh ghép chung của màn Nhân vật: dấu bậc, vạch 10 cấp, thang 8 bậc. Vũ khí và trang bị dùng y một bộ nên nhìn đâu cũng đọc như nhau.
const STEP := 10
const TIERS := 8

static func hue(t: int) -> Color: return UiKit.tier_hue(UiKit.WP + t)

## Viên đá khắc số bậc, nền mang màu bậc.
class Chip extends Control:
	var t: int = 1
	func _init(tier: int, s: float) -> void: t = tier; size = Vector2(s, s); custom_minimum_size = size; mouse_filter = Control.MOUSE_FILTER_IGNORE; name = "bac"
	func _draw() -> void:
		var c := size * 0.5; var r := size.x * 0.5
		for q: Array in [[1.0, UiKit.INK], [0.82, KitParts.hue(t)], [0.60, KitParts.hue(t).darkened(0.35)]]: var k: float = r * q[0]; draw_colored_polygon(PackedVector2Array([c + Vector2(0, -k), c + Vector2(k, 0), c + Vector2(0, k), c + Vector2(-k, 0)]), q[1])
		var f := UiKit.bold; var fs := int(size.x * 0.44); var w := f.get_string_size(str(t), HORIZONTAL_ALIGNMENT_LEFT, -1, fs); draw_string_outline(f, Vector2(c.x - w.x * 0.5, c.y + fs * 0.36), str(t), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 6, UiKit.INK); draw_string(f, Vector2(c.x - w.x * 0.5, c.y + fs * 0.36), str(t), HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)

## Vạch chia nấc: mười nấc cấp của một bậc, hoặc năm nấc cấp kỹ năng. Đầy là lên được bậc sau.
class Notch extends Control:
	var n: int; var k: int; var col: Color
	func _init(all: int, on: int, c: Color, h: float = 16.0) -> void: n = all; k = on; col = c; custom_minimum_size = Vector2(0, h); size_flags_horizontal = Control.SIZE_EXPAND_FILL; size_flags_vertical = Control.SIZE_SHRINK_CENTER; mouse_filter = Control.MOUSE_FILTER_IGNORE; name = "nac"
	func _draw() -> void:
		var g := 5.0; var w := (size.x - g * (n - 1)) / n
		for i in n: draw_style_box(UiKit.box(col if i < k else Color(1, 1, 1, 0.13), int(minf(size.y * 0.5, 7.0)), 0, UiKit.CREAM, 0), Rect2(i * (w + g), 0, w, size.y))

## Hình kỹ năng trong vòng tròn: tròn là kỹ năng, vuông là món đồ.
class Orb extends Control:
	var col: Color
	func _init(ic: Texture2D, s: float, c: Color, own: bool = true) -> void:
		col = c; custom_minimum_size = Vector2(s, s); size = custom_minimum_size; size_flags_vertical = Control.SIZE_SHRINK_CENTER; mouse_filter = Control.MOUSE_FILTER_IGNORE; var i := UiKit.icon("lock", s * 0.66); i.texture = ic; i.position = Vector2(s, s) * 0.17; i.size = Vector2(s, s) * 0.66; add_child(i)
		if not own: i.modulate = Color(0.30, 0.36, 0.34)
	func _draw() -> void: var c := size * 0.5; draw_circle(c, size.x * 0.5, UiKit.INK, true, -1.0, true); draw_circle(c, size.x * 0.46, UiKit.INK.lerp(col, 0.30), true, -1.0, true); draw_arc(c, size.x * 0.47, 0.0, TAU, 48, col, 4.0, true)

## Thang tám bậc: bậc đã qua sáng, bậc đang có viền đậm, bậc kế thấy hình mờ, xa hơn chỉ thấy bóng.
## Bên dưới luôn đặt hai dòng cạnh nhau: bậc đang có, và bậc kế (hoặc bậc vừa chạm), để thấy ngay lên bậc thì được gì.
class Ladder extends VBoxContainer:
	var id: String; var t: int; var own: bool; var cells: Array[Button] = []; var rows: VBoxContainer; var wide: float
	func _init(item: String, tier: int, has_: bool, w: float) -> void:
		id = item; t = tier; own = has_; name = "thang_bac"; mouse_filter = Control.MOUSE_FILTER_IGNORE; add_theme_constant_override("separation", 10)
		var r := HBoxContainer.new(); r.add_theme_constant_override("separation", 8); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(r); var s := (w - 8.0 * 7.0) / 8.0
		for i in range(1, 9):
			var b := Button.new(); b.focus_mode = Control.FOCUS_NONE; b.custom_minimum_size = Vector2(s, s + 40.0); b.name = "bac_%d" % i; r.add_child(b); cells.append(b); var ic := UiKit.icon("lock", s * 0.8); ic.texture = Data.icon(KitParts.at(id, i).icon); ic.position = Vector2(s * 0.1, s * 0.07); ic.size = Vector2(s, s) * 0.8; b.add_child(ic)
			var got := i <= t; ic.modulate = Color.WHITE if got else (Color(0.62, 0.66, 0.64) if own and i == t + 1 else Color(0.0, 0.0, 0.0, 0.55))
			var c := Chip.new(i, 46.0); c.position = Vector2((s - 46.0) * 0.5, s - 14.0); b.add_child(c)
			if not got: c.modulate = Color(0.55, 0.58, 0.56)
			b.pressed.connect(func() -> void: Audio.sfx("ui_bam", 0.6); look(i))
		wide = w; var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(UiKit.INK, 22, 0, UiKit.CREAM, 14)); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(p); rows = UiKit.col(6); p.add_child(rows); look(mini(t + 1, 8) if own else 1)
	func _line(i: int, now: bool) -> void:
		var r := UiKit.row(12); rows.add_child(r); var c := Chip.new(i, 52.0); c.size_flags_vertical = Control.SIZE_SHRINK_CENTER; r.add_child(c); var g := KitParts.gift(id, i, now)
		r.add_child(UiKit.one(KitParts.at(id, i).name + ":", 30, 290.0, KitParts.hue(i).lightened(0.25), UiKit.bold, false)); var used := minf(290.0, UiKit.bold.get_string_size(KitParts.at(id, i).name + ":", HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x)
		r.add_child(UiKit.one(g, 30, wide - 28.0 - 52.0 - 24.0 - used - 8.0, UiKit.CREAM if now else UiKit.SOFT, UiKit.semi, false))
	func look(i: int) -> void:
		for q in rows.get_children(): rows.remove_child(q); q.queue_free()
		if own: _line(t, true)
		if not own or i != t: _line(i, false)
		for j in cells.size():
			var c := KitParts.hue(j + 1); var mine := own and j + 1 == t; var on := j + 1 == i; var bx := UiKit.box(UiKit.INK.lerp(c, 0.42 if mine else (0.20 if own and j + 1 <= t or on else 0.05)), 18, 5 if mine else (3 if on else 0), c if mine else UiKit.SOFT, 0)
			for k: String in ["normal", "hover", "pressed"]: cells[j].add_theme_stylebox_override(k, bx)

static func at(id: String, t: int) -> Dictionary: return Data.gear_at(id, t) if Data.is_gear(id) else Data.fam_at(id, t)
static func base_text(d: Dictionary) -> String: return String(d.desc).split(". ")[0]
## Bậc này hơn gì: vũ khí là phép riêng của bậc, trang bị là chỉ số (bậc đang có lấy số hiện tại, bậc khác lấy số ở cấp đầu bậc).
static func gift(id: String, t: int, now: bool = false) -> String:
	if Data.is_gear(id):
		var l: Array[String] = []
		for q: Array in KitScreen.STAT:
			if not Data.gear.rua[id].stats.has(q[0]): continue
			var x := Progress.gear_val(id, q[0], int(Progress.s.gear[id]) if now else (t - 1) * STEP + 1)
			if x > 0.0: l.append("%s +%s" % [q[1], KitScreen._num(q, x)])
		return ", ".join(l)
	var a := String(Data.fam_at(id, t).desc).split(". "); return a[1] if a.size() > 1 else a[0]

## Ô một con số: hình, số, tên ngắn. Dùng cho thẻ món.
static func stat(ic: String, val: String, nm: String, c: Color = UiKit.CREAM, w: float = 300.0) -> PanelContainer:
	var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", UiKit.box(UiKit.INK, 22, 0, UiKit.CREAM, 12)); p.size_flags_horizontal = Control.SIZE_EXPAND_FILL; p.mouse_filter = Control.MOUSE_FILTER_IGNORE; var r := UiKit.row(12); p.add_child(r); r.add_child(UiKit.icon(ic, 62))
	var v := UiKit.col(-4); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; v.alignment = BoxContainer.ALIGNMENT_CENTER; r.add_child(v); v.add_child(UiKit.one(val, 38, w, c, UiKit.bold, false)); v.add_child(UiKit.one(nm, 27, w, UiKit.SOFT, UiKit.semi, false)); return p
