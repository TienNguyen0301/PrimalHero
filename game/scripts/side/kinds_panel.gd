class_name KindsPanel
extends VBoxContainer
## Chọn kiểu đánh: một hàng hình các vũ khí đang có, rồi các thẻ kiểu của món đang xem, mỗi thẻ một cảnh nhỏ diễn đúng kiểu đó.
## SideScreen chỉ đặt panel này vào; món đang xem nhớ ở meta của màn nên rebuild không nhảy đi chỗ khác.
var screen: SideScreen
var weapon: String = ""
var bare: bool = false  # màn kết quả: chỉ thẻ, không hàng vũ khí

func _init(s: SideScreen, result: bool = false) -> void:
	screen = s; bare = result; name = "chon"; add_theme_constant_override("separation", 14)
	var have := weapons()
	weapon = String(s.get_meta("kw", ""))
	if weapon == "" and not s.r.is_empty():  # vừa ra khỏi chuyến: mở đúng món vừa được kiểu mới
		for v: String in (s.r.get("got", []) as Array):
			if Side.weapon_of(v) in have: weapon = Side.weapon_of(v); break
	if not weapon in have: weapon = Progress.main_weapon() if Progress.main_weapon() in have else "sling"
	if not bare and have.size() > 1: _row(have)
	_cards()

static func weapons() -> Array:  # các loại đang có và có kiểu để chọn, theo thứ tự bộ vũ khí
	return (Data.weapons.fam_order as Array).filter(func(w: String) -> bool: return Progress.s.weapons.has(w) and not Side.kinds(w).is_empty())

func _row(have: Array) -> void:
	var h := UiKit.row(12); h.name = "vukhi"; h.alignment = BoxContainer.ALIGNMENT_CENTER; add_child(h)
	for w: String in have:
		var b := UiKit.card_button(w == weapon, look.bind(w), 128); b.name = "w_" + w; b.custom_minimum_size.x = 136; h.add_child(b)
		var i := UiKit.icon(String(Data.weapon(w).icon), 104); i.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); i.offset_left = 14; i.offset_right = -14; i.offset_top = 10; i.offset_bottom = -14; b.add_child(i)

func look(w: String) -> void: screen.set_meta("kw", w); screen.rebuild()

static func key(v: String) -> Array:  # [hình, tối đa ba từ] nói kiểu này mở bằng gì
	return SideScreen.KEY[v] if SideScreen.KEY.has(v) else Side.kind(Side.weapon_of(v), v).get("key", ["map", "Chuyến sau"])

func _cards() -> void:
	var l := Side.kinds(weapon); var h := UiKit.row(16); h.name = "kieu"; add_child(h); var wear := Side.worn(weapon); var wide := 270.0 if l.size() > 2 else 390.0
	for v: String in l:
		var q := Side.kind(weapon, v); var own := Side.has(v); var on: bool = v == (wear if wear != "" else "goc"); var b := UiKit.card_button(on, use.bind(v), 430); b.name = "k_" + v; b.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(b)
		var c := UiKit.col(4); c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); c.offset_left = 12; c.offset_right = -12; c.offset_top = 12; c.offset_bottom = -12; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; b.add_child(c)
		var st := KindStage.new(v, weapon); st.name = "stage"; st.custom_minimum_size = Vector2(0, 210); st.size_flags_horizontal = Control.SIZE_EXPAND_FILL; st.modulate = Color.WHITE if own else Color(0.62, 0.66, 0.66); c.add_child(st)
		c.add_child(UiKit.one(String(q.name), 42, wide, UiKit.CREAM, UiKit.title))
		if own: c.add_child(UiKit.one("Đang dùng" if on else String(q.say), 32, wide, UiKit.AMBER if on else UiKit.SOFT, UiKit.bold)); continue
		var k := UiKit.row(8); k.alignment = BoxContainer.ALIGNMENT_CENTER; k.add_child(UiKit.icon("lock", 44)); k.add_child(UiKit.icon(String(key(v)[0]), 44)); c.add_child(k)
		if Side.need(v) > 0: var n := UiKit.label("%d/%d" % [Side.done(v), Side.need(v)], 36, UiKit.AMBER, UiKit.title); n.name = "viec"; k.add_child(n)
		c.add_child(UiKit.one(String(key(v)[1]), 32, wide, UiKit.SOFT, UiKit.bold))

func use(v: String) -> void:  # chạm là đổi, món khác đang cầm thì cầm món của kiểu này lên
	var w := Side.weapon_of(v) if v != "goc" else weapon
	if not Side.has(v):
		screen.warn(("Còn %d: %s" % [Side.need(v) - Side.done(v), String(key(v)[1]).to_lower()]) if Side.need(v) > 0 else "Chưa có: %s" % key(v)[1], find_child("k_" + v, true, false)); return
	if not Progress.s.weapons.has(w): return
	screen.set_meta("kw", w); Side.wear(w, v)
	if Progress.main_weapon() != w: Progress.carry_at("stone", w)
	Stance.reset(); Progress.commit(); Audio.sfx("ui_mua"); screen.rebuild()

## Cảnh nhỏ diễn kiểu đánh: cùng bộ khung với cảnh của thẻ nét. Tia, loé, khói lấy từ FxFine như trong trận.
class KindStage extends TraitScreen.TraitStage:
	var w: String = "sling"
	var _r: Node3D
	var _last: float = 0.0
	var _u: float = 0.0
	const SHOT := {"sling": "wp_pebble", "spear": "wp_spear_1", "bow": "pr_arrow_1", "xbow": "pr_arrow_1", "rang": "wp_rang_1", "blow": "wp_blow_1"}
	func _init(v: String = "", wp: String = "sling") -> void:
		super(v); w = wp
	func _held_weapon() -> void:
		var d := Data.weapon(w); var side := "hand_l" if w in ["sling", "bow"] else "hand_r"
		var sk: Skeleton3D = hero.find_children("*", "Skeleton3D", true, false)[0]; var a := BoneAttachment3D.new(); sk.add_child(a); a.bone_name = side
		var o: Node3D = Data.model("weapons", String(d.model)).instantiate(); a.add_child(o); o.transform = Held._rest(w); Toon.calm(Toon.apply(o, false, 0.7, false)); fx.held = o
	func _shot_thing(sc: float) -> Node3D:
		var s := Node3D.new(); vp.add_child(s); var m: Node3D = Data.model("weapons", String(Data.weapon(w).get("shot", Data.weapon(w).model))).instantiate(); s.add_child(m); Toon.apply(m, false, 0.7, false)  # đạn nằm trong thư mục vũ khí, kể cả pr_*
		var b := UnlockScreen._bounds(m); var big := maxf(0.001, maxf(b.size.x, maxf(b.size.y, b.size.z))); s.scale = Vector3.ONE * (sc / big); s.set_meta("big", big)
		if w in ["spear", "bow", "xbow"]: s.rotation.z = -PI * 0.5
		return s
	func _build() -> void:
		_held_weapon(); cam.fov = 17.0; _r = Node3D.new(); vp.add_child(_r); fx.s = []
		var n := 4 if id == "nap" else 2 if id == "doi" else 1
		for i in n: (fx.s as Array).append(_thing("wp_pebble", 0.34) if w == "sling" else _shot_thing({"spear": 1.5, "bow": 1.0, "xbow": 1.2, "rang": 0.75, "blow": 0.55}[w]))
		var boars := 3 if id in ["xau", "chong", "quy", "vet"] else 2 if id in ["doi"] or w in ["bow", "rang"] else 1
		for i in boars: _foe("enemy_wild_boar", 0.46 if id == "xau" else 0.52 if boars > 2 else 0.58)
		if id == "chong": fx.plant = _shot_thing(1.4)
		if w == "xbow": fx.rock = _thing("env_boulder_moss", 1.25 if id == "ep" else 0.9)
		if id == "vet": fx.pud = [_pud(), _pud(), _pud()]
	func _pud() -> Node3D:  # vũng độc trong cảnh nhỏ: vài khối khói dẹt chồng nhau, không phải đĩa phẳng
		var n := Node3D.new(); vp.add_child(n)
		for q: Array in [[Vector3(0, 0, 0), 0.44, 0.42], [Vector3(0.26, 0.04, 0.14), 0.28, 0.34], [Vector3(-0.24, 0.02, -0.12), 0.30, 0.34], [Vector3(0.05, 0.14, -0.1), 0.2, 0.3]]:
			var b := _ball(Color(0.55, 0.86, 0.16, q[2])); vp.remove_child(b); n.add_child(b); b.position = q[0]; b.scale = Vector3(q[1], q[1] * 0.45, q[1])
		return n
	func _hit_at(key_: String, p: Vector3, when: float, r: float = 0.8, c: Color = KindFx.VANG, d: Vector3 = Vector3.RIGHT) -> void:  # mỗi mốc một lần trong vòng lặp
		if _last < when and _u >= when and is_inside_tree():
			var f := FxFine.of(_r); f.flare(p, r, 0.20, 1.2, c, 0.0, false, 0.6); f.sparks(p, 10, 4.5, 0.06, 0.36, c, Vector2(0.1, 1.1), d, 0.7)
	func _lance(p: Vector3, d: Vector3, long_: float, when: float) -> void:
		if _last < when and _u >= when and is_inside_tree(): FxFine.of(_r).lance(p, d, long_, 0.26, 0.4, KindFx.VANG, 1.3, 0.5)
	func _beat(u: float) -> void:
		_last = _u if u >= _u else -1.0; _u = u
		var s: Array = fx.s; var left := -FACE; var f: float
		for o: Node3D in s: o.visible = false
		var tay := hero.position + Vector3(0.3, 1.2, 0)
		match id:
			"goc": _goc(u, s, left, tay)
			"doi":  # chạy, hai viên bay quanh người rồi mỗi viên vào một con
				_put(hero, lerpf(-1.3, -0.55, u / LOOP), FACE); _play(hero, "Run"); f = fmod(u, 1.3) / 1.3; var spots := [Vector3(1.05, 0.6, -0.8), Vector3(1.2, 0.6, 0.8)]
				for i in 2:
					if f < 0.55: _orb(s[i], i, 2)
					else: _fly(s[i], hero.position + Vector3(0.3, 1.2, 0), spots[i], (f - 0.55) / 0.25)
					_put(foes[i], spots[i].x + 0.1, left, spots[i].z); _play(foes[i], "hit" if f > 0.78 else "idle")
			"nap":  # chạy thì sỏi tụ dần quanh người, đứng lại là xả
				var run := u < 1.5; _put(hero, lerpf(-1.35, -0.5, minf(u / 1.5, 1.0)), FACE); _play(hero, "Run" if run else "Attack"); _put(foes[0], 1.2 + clampf((u - 1.75) * 0.5, 0.0, 0.35), left); _play(foes[0], "hit" if u > 1.75 and u < 2.3 else "idle")
				for i in 4:
					if run or u < 1.55 + i * 0.13:
						if u > 0.25 + i * 0.32: _orb(s[i], i, 4)
					else: _fly(s[i], hero.position + Vector3(0.3, 1.2, 0), Vector3(1.15, 0.7, 0), (u - 1.55 - i * 0.13) / 0.24)
			"chong":  # đứng ném, lao cắm lại; ba con chạy ngang qua, con nào giẫm là ăn một nhát
				_put(hero, -1.6, FACE); _play(hero, "Throw" if u < 0.7 else "Idle"); var spot := Vector3(0.3, 0.0, 0.1)
				_fly(s[0], Vector3(-1.2, 1.3, 0), spot + Vector3.UP * 0.5, (u - 0.2) / 0.35, 0.8)
				var down := u >= 0.55; var p: Node3D = fx.plant; p.visible = down; p.position = spot + Vector3(-0.15, 0.6, 0); p.rotation.z = -PI * 0.72
				_hit_at("c", spot + Vector3.UP * 0.2, 0.55, 1.0, KindFx.CAM)
				if down and _last < 0.55 and is_inside_tree(): FxFine.of(_r).crack(spot, 1.0, 2.0, 0.9, KindFx.CAM)
				for i in 3:
					var t0 := 0.7 + i * 0.42; var x := lerpf(2.5, -0.5, clampf((u - t0) / 1.2, 0.0, 1.0)); _put(foes[i], x, left, -0.45 + i * 0.45); var trung := u >= t0 + 0.88
					_play(foes[i], "hit" if trung and u < t0 + 1.15 else "run"); _hit_at("f%d" % i, Vector3(x, 0.55, -0.45 + i * 0.45), t0 + 0.88, 0.8, KindFx.CAM, Vector3.UP)
			"xau":  # ba con đứng thẳng hàng, một mũi tên xỏ qua cả ba
				_put(hero, -1.9, FACE); _play(hero, "Attack" if u > 0.5 and u < 1.5 else "Idle"); var from := Vector3(-1.5, 0.75, 0)
				_fly(s[0], from, Vector3(2.9, 0.65, 0), (u - 0.9) / 0.5, 0.0); _lance(Vector3(2.5, 0.72, 0), Vector3.RIGHT, 3.6, 1.15)
				for i in 3:
					var x := 0.1 + i * 0.95; var t0 := 0.9 + 0.5 * (x + 1.5) / 4.4; _put(foes[i], x, left); _play(foes[i], "hit" if u >= t0 and u < t0 + 0.5 else "idle")
					_hit_at("f%d" % i, Vector3(x, 0.75, 0.3), t0, 0.6 + 0.25 * i)
			"quy":  # món quay quanh người, con đứng sát con nào cũng bị quét
				_put(hero, -0.1, FACE); _play(hero, "Attack" if u < 0.5 else "Idle"); var spots := [Vector3(1.25, 0, 0.1), Vector3(-1.55, 0, -0.1), Vector3(0.2, 0, -1.3)]
				var k := clampf((u - 0.4) / 1.5, 0.0, 1.0); var a := 0.9 + TAU * 1.25 * k; var o: Node3D = s[0]; o.visible = k > 0.0 and k < 1.0
				var rr := 1.35 * clampf(minf(k, 1.0 - k) / 0.14, 0.25, 1.0); o.position = hero.position + Vector3(cos(a) * rr, 0.85, sin(a) * rr); o.rotation = Vector3(-PI * 0.5, u * 24.0, 0)
				if o.visible and is_inside_tree(): FxFine.of(_r).tail(o.position, -Vector3(-sin(a), 0, cos(a)) * 1.5, 0.26, 1.1, KindFx.CAM, 31, 0.6)
				for i in 3:
					var p: Vector3 = spots[i]; var goc_ := atan2(p.z, p.x + 0.1); var t0 := 0.4 + 1.5 * fposmod(goc_ - 0.9, TAU) / (TAU * 1.25)
					_put(foes[i], p.x, left if p.x > -0.1 else FACE, p.z); _play(foes[i], "hit" if u >= t0 and u < t0 + 0.4 else "idle"); _hit_at("f%d" % i, p + Vector3.UP * 0.7, t0, 0.75)
			"vet":  # chạy một mạch, vũng rơi sau chân; lũ đuổi theo lội qua
				var x := lerpf(-1.7, 1.7, u / LOOP); _put(hero, x, FACE); _play(hero, "Run")
				for i in 3:
					var at := -1.6 + i * 1.05; var t0 := (at + 0.35 + 1.7) / 3.4 * LOOP; var p: Node3D = (fx.pud as Array)[i]; p.visible = u >= t0; p.position = Vector3(at, 0.12, 0.05); p.scale = Vector3.ONE * clampf((u - t0) / 0.25, 0.05, 1.0)
					_hit_at("p%d" % i, Vector3(at, 0.3, 0.1), t0, 0.7, KindFx.DOC, Vector3.UP)
					var fxx := x - 1.35 - i * 0.62; _put(foes[i], fxx, FACE, -0.35 + 0.35 * i); _play(foes[i], "run")
			"ep":  # con đứng trước tảng đá: tên hất nó đập vào, choáng
				_put(hero, -1.8, FACE); _play(hero, "Attack" if u > 0.4 and u < 1.3 else "Idle"); var rock: Node3D = fx.rock; rock.position = Vector3(2.0, 0.55, -0.1)
				_fly(s[0], Vector3(-1.4, 1.1, 0), Vector3(0.4, 0.8, 0), (u - 0.6) / 0.25, 0.05); var push := clampf((u - 0.85) / 0.14, 0.0, 1.0)
				_put(foes[0], 0.5 + push * 0.75, left); _play(foes[0], "idle" if u < 0.85 else "hit" if u < 2.2 else "idle")
				_hit_at("h", Vector3(0.4, 0.8, 0.3), 0.85, 0.7, KindFx.CAM); _hit_at("w", Vector3(1.55, 0.8, 0.4), 0.99, 1.4, KindFx.VANG, Vector3.LEFT)
	func _goc(u: float, s: Array, left: float, tay: Vector3) -> void:  # cách đánh gốc của từng món
		var f: float
		match w:
			"sling":  # vừa chạy vừa bắn từng viên
				_put(hero, lerpf(-1.35, -0.35, u / LOOP), FACE); _play(hero, "Run"); f = fmod(u, 0.65) / 0.65
				_fly(s[0], hero.position + Vector3(0.3, 1.2, 0), Vector3(1.15, 0.7, 0), f * 1.6); _put(foes[0], 1.25, left); _play(foes[0], "hit" if f > 0.62 else "idle")
			"spear":  # đứng lại mới ném, một nhát nặng
				_put(hero, -1.5, FACE); _play(hero, "Throw" if u > 0.6 and u < 1.4 else "Idle"); _fly(s[0], Vector3(-1.1, 1.3, 0), Vector3(1.1, 0.7, 0), (u - 0.9) / 0.35, 0.7)
				_put(foes[0], 1.25, left); _play(foes[0], "hit" if u >= 1.25 and u < 1.8 else "idle"); _hit_at("h", Vector3(1.0, 0.7, 0.3), 1.25, 1.2, KindFx.CAM)
			"bow", "xbow":  # cung xuyên một con; nỏ hất con trúng lùi ra
				_put(hero, -1.8, FACE); _play(hero, "Attack" if u > 0.5 and u < 1.5 else "Idle"); var far := Vector3(2.0 if w == "bow" else 0.6, 0.75, 0)
				_fly(s[0], Vector3(-1.4, 1.0, 0), far, (u - 0.9) / 0.4, 0.05)
				if w == "bow":
					for i in 2: _put(foes[i], 0.4 + i * 1.3, left); _play(foes[i], "hit" if u >= 1.1 + 0.18 * i and u < 1.8 else "idle"); _hit_at("h%d" % i, Vector3(0.4 + i * 1.3, 0.75, 0.3), 1.1 + 0.18 * i, 0.7 - 0.2 * i)
				else:
					(fx.rock as Node3D).position = Vector3(2.6, 0.45, -0.9); _put(foes[0], 0.6 + clampf((u - 1.3) / 0.2, 0.0, 1.0) * 0.6, left); _play(foes[0], "hit" if u >= 1.3 and u < 1.8 else "idle"); _hit_at("h", Vector3(0.4, 0.8, 0.3), 1.3, 0.8, KindFx.CAM)
			"rang":  # bay đi rồi quay về, trúng hai lượt
				_put(hero, -1.8, FACE); _play(hero, "Attack" if u > 0.3 and u < 0.9 else "Idle"); var out := u < 1.3; f = clampf((u - 0.5) / 0.8, 0.0, 1.0) if out else 1.0 - clampf((u - 1.3) / 0.8, 0.0, 1.0)
				var o: Node3D = s[0]; o.visible = u > 0.5 and u < 2.1; o.position = Vector3(-1.4, 1.0, 0).lerp(Vector3(1.4, 0.8, 0), f) + Vector3(0, 0, (1.0 if out else -1.0) * sin(f * PI) * 0.7); o.rotation = Vector3(-PI * 0.5, u * 24.0, 0)
				for i in 2: _put(foes[i], 1.4, left, -0.5 + i); _play(foes[i], "hit" if u >= 1.25 and u < 1.7 else "idle"); _hit_at("h%d" % i, Vector3(1.2, 0.7, -0.5 + i), 1.28, 0.7)
			"blow":  # phi tiêu nổ thành đám khói độc
				_put(hero, -1.7, FACE); _play(hero, "Attack" if u > 0.4 and u < 1.2 else "Idle"); _fly(s[0], Vector3(-1.3, 1.1, 0), Vector3(1.0, 0.7, 0), (u - 0.7) / 0.3, 0.2)
				_put(foes[0], 1.15, left); _play(foes[0], "hit" if u >= 1.0 and u < 1.6 else "idle"); _hit_at("h", Vector3(1.0, 0.7, 0.3), 1.0, 1.0, KindFx.DOC)
				if _last < 1.0 and u >= 1.0 and is_inside_tree(): FxFine.of(_r).dust(Vector3(1.1, 0.2, 0), 0.2, 6, 1.2, 0.9, 1.1, 0.6, 0.0, Color("#86b832"), 0.35)
	func _orb(o: Node3D, i: int, n: int) -> void:
		var a := t * 4.0 + TAU * i / n; o.visible = true; o.position = hero.position + Vector3(cos(a) * 0.62, 1.15, sin(a) * 0.5)
	func _over() -> void: pass
