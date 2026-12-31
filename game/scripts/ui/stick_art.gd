class_name StickArt
extends Control
## Hình người que đá tự chuyển động, vẽ trong khung 260×200: cho thấy thẻ nét đổi cách đánh ra sao, không cần đọc dài.
const W := 260.0
const H := 200.0
const HERO := Color("#f2e3c2")
const STONE := Color("#c9c1b4")
const FOE := Color("#d8705a")
var kind: String = ""
var t: float = 0.0

func _init(k: String = "", s: float = H) -> void:
	kind = k; mouse_filter = Control.MOUSE_FILTER_IGNORE; custom_minimum_size = Vector2(W, H) * s / H; process_mode = Node.PROCESS_MODE_ALWAYS
func _process(dt: float) -> void:
	t += dt
	if is_visible_in_tree(): queue_redraw()

func _man(p: Vector2, run: float = -1.0, c: Color = HERO, arm: float = 0.3) -> void:  # p = chân; run >= 0 thì đang chạy
	var s := sin(run * 14.0) if run >= 0.0 else 0.0; var lean := 8.0 if run >= 0.0 else 0.0
	var hip := p + Vector2(0, -34); var neck := hip + Vector2(lean, -34)
	for q: float in [-1.0, 1.0]: draw_polyline(PackedVector2Array([hip, hip + Vector2(q * 9.0 + q * s * 14.0, 17), p + Vector2(q * 13.0 + q * s * 22.0, -maxf(0.0, q * s) * 8.0)]), c, 8.0, true)
	draw_line(hip, neck, c, 9.0, true); draw_circle(neck + Vector2(lean * 0.3, -15), 14.0, c)
	draw_line(neck + Vector2(0, 8), neck + Vector2.from_angle(arm) * 30.0 + Vector2(0, 8), c, 7.0, true)
	draw_line(neck + Vector2(0, 8), neck + Vector2(-18 - s * 8.0, 30), c, 7.0, true)
func _foe(p: Vector2, r: float, a: float = 1.0, stun: bool = false) -> void:
	var c := Color(FOE, a); draw_circle(p + Vector2(0, -r), r, c)
	for q: float in [-1.0, 1.0]: draw_colored_polygon(PackedVector2Array([p + Vector2(q * r * 0.3, -r * 1.85), p + Vector2(q * r * 1.05, -r * 2.35), p + Vector2(q * r * 0.8, -r * 1.5)]), Color(STONE, a))
	for q: float in [-1.0, 1.0]: draw_circle(p + Vector2(q * r * 0.35 - r * 0.2, -r * 1.15), r * 0.13, Color(0.1, 0.07, 0.05, a))
	if stun:
		for i in 3: _star(p + Vector2(cos(t * 6.0 + i * 2.1) * r, -r * 2.5 + sin(t * 6.0 + i * 2.1) * 5.0), 8.0, Color("#ffe27a", a))
func _star(p: Vector2, r: float, c: Color) -> void:
	var l := PackedVector2Array()
	for i in 10: l.append(p + Vector2.from_angle(i * TAU / 10.0 - PI / 2) * (r if i % 2 == 0 else r * 0.45))
	draw_colored_polygon(l, c)
func _rock(p: Vector2, r: float) -> void:
	draw_circle(p, r, STONE); draw_circle(p + Vector2(-r * 0.3, -r * 0.3), r * 0.35, Color.WHITE.lerp(STONE, 0.4))
func _ring(p: Vector2, r: float, c: Color, w: float = 6.0) -> void:
	if r > 0.0: draw_arc(p, r, 0, TAU, 40, c, w, true)

func _draw() -> void:
	var z := minf(size.x / W, size.y / H); draw_set_transform((size - Vector2(W, H) * z) * 0.5, 0.0, Vector2(z, z))
	draw_line(Vector2(8, 176), Vector2(252, 176), Color(1, 1, 1, 0.14), 6.0, true)
	var u := fmod(t, 2.4)
	match kind:
		"da_chay", "sling_run":  # chạy một đoạn: viên đá to lên rồi bắn
			var x := lerpf(30.0, 108.0, minf(u / 1.5, 1.0))
			for i in 3: draw_line(Vector2(x - 34 - i * 7, 110 + i * 18), Vector2(x - 56 - i * 9, 110 + i * 18), Color(1, 1, 1, 0.35 if u < 1.5 else 0.0), 5.0, true)
			_man(Vector2(x, 176), t, HERO, -0.2)
			var big := kind == "da_chay"; var hit := u > 1.95; _foe(Vector2(222, 176), 26.0, 1.0, false)
			if u < 1.5: _rock(Vector2(x + 30, 100), lerpf(7.0, 17.0 if big else 9.0, u / 1.5))
			elif not hit: _rock(Vector2(x + 30, 100).lerp(Vector2(218, 148), (u - 1.5) / 0.45), 17.0 if big else 9.0)
			else: _star(Vector2(216, 140), (44.0 if big else 26.0) * (1.0 - (u - 1.95) / 0.45), Color("#ffd35a"))
		"spear_still":  # đứng lại, gồng, ném mạnh
			_man(Vector2(50, 176), -1.0, HERO, lerpf(-2.6, 0.2, clampf((u - 1.3) / 0.2, 0.0, 1.0)))
			_foe(Vector2(218, 176), 28.0, 1.0, u > 1.7)
			if u < 1.3: _ring(Vector2(50, 176), lerpf(44.0, 20.0, u / 1.3), Color(UiKit.AMBER, u / 1.3))
			var from := Vector2(70, 82); var at_ := from.lerp(Vector2(214, 146), clampf((u - 1.4) / 0.3, 0.0, 1.0)); var dir := (Vector2(214, 146) - from).normalized()
			draw_line(at_ - dir * 46.0, at_, Color("#b98a52"), 8.0, true); draw_colored_polygon(PackedVector2Array([at_ + dir * 18.0, at_ + dir.orthogonal() * 9.0, at_ - dir.orthogonal() * 9.0]), STONE)
			if u > 1.7: _star(Vector2(196, 126), 40.0 * maxf(0.0, 1.0 - (u - 1.7) / 0.4), Color("#ffd35a"))
		"dung_vung":
			_man(Vector2(92, 176)); var on := clampf(u / 1.0, 0.0, 1.0); draw_arc(Vector2(92, 118), 66.0, -1.2, 1.2, 24, Color("#7ee0d2", on), 12.0, true)
			var x := 232.0 - (u - 1.0) * 150.0 if u > 1.0 and u < 1.5 else (232.0 if u <= 1.0 else 157.0 + (u - 1.5) * 90.0); _foe(Vector2(x, 176), 25.0, 1.0, u >= 1.5)
			if u >= 1.5 and u < 1.9: _star(Vector2(150, 118), 34.0 * (1.0 - (u - 1.5) / 0.4), Color("#bff6ee"))
		"no_xac":
			_man(Vector2(32, 176), -1.0, HERO, -0.2)
			if u < 1.0: _rock(Vector2(56, 100).lerp(Vector2(140, 150), u), 9.0); _foe(Vector2(142, 176), 24.0)
			var boom := u >= 1.0; var k := clampf((u - 1.0) / 0.45, 0.0, 1.0)
			_foe(Vector2(92 + 114 + (k * 16.0 if boom else 0.0), 176), 20.0, 1.0 - k * 0.7)
			_foe(Vector2(92 - (k * 10.0 if boom else 0.0), 176), 18.0, 1.0 - k * 0.7)
			if boom and u < 1.8: draw_circle(Vector2(142, 150), 76.0 * k, Color(1.0, 0.6, 0.2, 0.5 * (1.0 - (u - 1.0) / 0.8))); _ring(Vector2(142, 150), 76.0 * k, Color(1.0, 0.82, 0.3, 1.0 - (u - 1.0) / 0.8), 8.0)
		"choang_lan":
			_man(Vector2(30, 176), -1.0, HERO, -0.2); var down := u > 0.9
			if not down: _foe(Vector2(122, 176), 26.0, 1.0, true); _rock(Vector2(54, 100).lerp(Vector2(116, 146), u / 0.9), 10.0)
			else: _foe(Vector2(122, 176), 26.0, maxf(0.0, 1.0 - (u - 0.9) / 0.4))
			_foe(Vector2(208, 176), 24.0, 1.0, u > 1.3)
			if down and u < 1.5: _ring(Vector2(122, 150), 110.0 * (u - 0.9) / 0.6, Color("#ffe27a", 1.0 - (u - 0.9) / 0.6))
		"ne_sat":
			draw_set_transform((size - Vector2(W, H) * z) * 0.5 + Vector2(146, 176) * z, 0.0, Vector2(z, z * 0.32)); draw_circle(Vector2.ZERO, 66.0, Color(0.9, 0.25, 0.2, 0.55 if u < 1.2 else 0.0)); _ring(Vector2.ZERO, 66.0 * minf(u / 1.2, 1.0), Color(1, 0.4, 0.3, 1.0 if u < 1.2 else 0.0)); draw_set_transform((size - Vector2(W, H) * z) * 0.5, 0.0, Vector2(z, z))
			var out := clampf((u - 1.0) / 0.22, 0.0, 1.0); _man(Vector2(146 - out * 112.0, 176), t if u > 1.0 and u < 1.25 else -1.0)
			if u >= 1.2 and u < 1.5: _star(Vector2(146, 150), 56.0 * (1.0 - (u - 1.2) / 0.3), Color("#ff7a50"))
			var c := Vector2(214, 62); draw_circle(c, 30.0, Color("#24352e")); draw_texture_rect(Data.icon("cooldown"), Rect2(c - Vector2(24, 24), Vector2(48, 48)), false)
			if u > 1.25: draw_arc(c, 34.0, -PI / 2, -PI / 2 + TAU * clampf((u - 1.25) / 0.5, 0.0, 1.0), 32, Color("#8ef06a"), 8.0, true)
		"vet_do":
			_man(Vector2(70, 176), t if u < 1.8 else -1.0); var n := 0
			for i in 3:
				var at_ := Vector2(120 + i * 30, 158); var k := clampf((u - 0.4 - i * 0.4) / 0.3, 0.0, 1.0)
				if k < 1.0: draw_texture_rect(Data.icon("wood" if i % 2 == 0 else "stone"), Rect2(at_.lerp(Vector2(76, 110), k) - Vector2(17, 17), Vector2(34, 34)), false)
				else: n += 1
			var c := Vector2(212, 62); draw_circle(c, 30.0, Color("#24352e")); draw_texture_rect(Data.icon("cooldown"), Rect2(c - Vector2(24, 24), Vector2(48, 48)), false); draw_arc(c, 34.0, -PI / 2, -PI / 2 + TAU * n / 3.0, 32, Color("#8ef06a"), 8.0, true)
		"pha_don":
			_man(Vector2(40, 176), -1.0, HERO, lerpf(-2.6, 0.1, clampf((u - 0.9) / 0.2, 0.0, 1.0)))
			var hit := u > 1.25; _foe(Vector2(200, 176), 30.0, 1.0, hit)
			if not hit:  # con đang gồng: dấu than đỏ
				draw_line(Vector2(200, 66), Vector2(200, 90), Color("#ff6a4a"), 10.0, true); draw_circle(Vector2(200, 104), 6.0, Color("#ff6a4a"))
			var at_ := Vector2(62, 84).lerp(Vector2(192, 142), clampf((u - 1.0) / 0.25, 0.0, 1.0)); var dir := Vector2(130, 58).normalized()
			if u > 0.4: draw_line(at_ - dir * 42.0, at_, Color("#b98a52"), 8.0, true); draw_colored_polygon(PackedVector2Array([at_ + dir * 16.0, at_ + dir.orthogonal() * 8.0, at_ - dir.orthogonal() * 8.0]), STONE)
			if hit and u < 1.9:
				var a := 1.0 - (u - 1.25) / 0.65; draw_circle(Vector2(192, 142), 50.0 * (1.0 - a) + 16.0, Color(1.0, 0.62, 0.2, 0.55 * a))
				for q: float in [-1.0, 1.0]: draw_line(Vector2(178, 70 - q * 14), Vector2(222, 70 + q * 14), Color(1, 0.95, 0.8, a), 9.0, true)
		"giu_leu":
			var tent := Vector2(66, 176); draw_colored_polygon(PackedVector2Array([tent + Vector2(-48, 0), tent + Vector2(0, -90), tent + Vector2(48, 0)]), Color("#a9713f")); draw_colored_polygon(PackedVector2Array([tent + Vector2(-16, 0), tent + Vector2(0, -44), tent + Vector2(16, 0)]), Color("#3a2517"))
			draw_set_transform((size - Vector2(W, H) * z) * 0.5 + Vector2(100, 172) * z, 0.0, Vector2(z, z * 0.3)); _ring(Vector2.ZERO, 96.0 + 4.0 * sin(t * 4.0), Color("#ffd35a", 0.85), 10.0); draw_set_transform((size - Vector2(W, H) * z) * 0.5, 0.0, Vector2(z, z))
			draw_circle(Vector2(142, 130), 42.0 + 4.0 * sin(t * 6.0), Color(1.0, 0.75, 0.25, 0.26)); _man(Vector2(142, 176), -1.0, HERO, -0.1)
			var k := fmod(t, 1.2) / 1.2; _rock(Vector2(166, 100).lerp(Vector2(214, 148), minf(k / 0.6, 1.0)), 14.0); _foe(Vector2(224, 176), 24.0, 1.0, k > 0.6)
