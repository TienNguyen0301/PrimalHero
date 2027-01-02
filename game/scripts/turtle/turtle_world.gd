class_name TurtleWorld
extends World
## Chế độ Làng Trên Lưng Rùa. Vùng săn ở gốc tọa độ, lưng rùa ở BACK; cả hai cùng tồn tại trong ngày nên lên rùa cất đồ rồi xuống lại, rừng vẫn y nguyên.
const BACK := Vector3(0, 0, 200)
const EXIT := Vector3(0, 0, 7.9)
const PAD := 1.08  # nửa cạnh ô xây
const REARRANGE := "Dọn làng chỉ làm được buổi sáng, trước khi xuống đất"
signal bag_changed
signal say(lines: Array, then: Callable)
signal sky_shift(from: String, to: String, sec: float)  # sang buổi khác: màn chính vẽ trời chuyển
signal banner(big: String, small: String)
signal ask_route
signal night_done(win: bool, boss: bool)
signal lost_items(n: int, why: String)
signal chapter_done
signal nest_found
signal trader_found             # tới quầy lái buôn
signal ask_hunter
signal meet_beast(b: String)   # đã mở con mới mà chưa gặp: bản lưu cũ, hoặc tắt game giữa chừng
signal story_step(step: Dictionary, idx: int, total: int)  # B4X: bước mới của chuyện hôm nay, {} khi hết việc
signal story_done(id: String)
signal bubble(q: Dictionary)   # B4X: lời bằng hình trên đầu nhân vật, tự tắt
signal moment(k: String)       # B4X: khoảnh khắc kể chuyện, màn chính chờ lúc rảnh tay mới mở
signal rumble(k: float)        # đất rung
signal back_home(carried: Dictionary)  # B4X: vừa lên lưng, mang gì về: {ember, npc, stone, wood, horn}
var night_look: Vector3 = Vector3.INF  # B4X: máy quay ở làng liếc tới đâu (Visual Tutorial gán); chạm cần là thôi
signal ask_lay                 # sáng đầu trên lưng con mới: mời đổi chỗ nhà miễn phí
var cyc: DayCycle
var bag: Dictionary = {"wood": 0, "stone": 0}
var at: String = "back"
var def: Dictionary = {}
var hunt: Node3D
var back: Node3D
var shell: Turtle   # rùa nhìn từ dưới đất
var ride: Turtle    # rùa dưới chân khi ở trên lưng
var tent: Struct
var bell: Node3D
var tower: Struct
var fences: Array[Struct] = []
var carry_heart: bool = false
var _brought: Dictionary = {}  # thứ đã khoe với làng hôm nay (mảnh ấm, người cứu, sừng): mỗi thứ một lần
var goal_n: Dictionary = {}
var waves: Array = []
var night_t: float = 0.0
var bup: Node3D                # người đang bị nhốt hoặc đang chạy theo hero dưới đất
var folk: Dictionary = {}      # người đã cứu, đứng trong làng: mã -> {n, ap}
var near_who: String = ""
var _who: String = ""
var dropped: int = 0               # số món rơi hôm nay vì về trễ, xem quảng cáo thì nhặt lại
var _drop_of: Dictionary = {}
var work: Array[Dictionary] = []   # chỗ dân làng khai thác hôm nay
var crew: Array[Worker] = []
var crew_got: Dictionary = {"wood": 0, "stone": 0}
var hearth: Node3D
var bell_l: Vector3 = Vector3(2.7, 0, -4.0)
var _babies: Array[Node3D] = []
var _bd: Dictionary = {}           # bố trí của cự thú đang chở làng, trống = Cụ Rùa
var _bid: String = "turtle"
var _w: float = 1.0                # lưng rùa đang rộng mấy lần
var _lamp: OmniLight3D             # đèn quanh hero khi ở trong hang
var _bolt_t: float = 0.0
var _regen_t: float = 0.0
var _ram: Dictionary = {}
var pay: Dictionary = {}            # thưởng của đêm vừa giữ được
var power: BeastPower               # cách giữ làng riêng của con đang chở
var allies: Array[Ally] = []        # quái con, Gùm, dân tị nạn canh đêm cùng
var hazard: Hazard                  # than rơi, đất nứt ở vùng nóng
var arms: TurtleArms               # trang bị của Cụ Rùa, chỉ đánh ban đêm
var _nodes: Array[Dictionary] = []
var _plots: Array[Dictionary] = []
var _built: Dictionary = {}
var _fires: Array[OmniLight3D] = []
var _hsol: Array = []
var _bsol0: Array = []  # vật cản cố định trên lưng rùa, chưa tính nhà và rào
var _bsol: Array = []
var _hfade: Array[Node3D] = []
var _bfade: Array[Node3D] = []
var _cage: Node3D
var _special: Dictionary = {}
var _leave_ok: bool = false
var _off: bool = false      # đã rời hẳn đuôi rùa từ lúc xuống
var _off_t: float = 0.0
var _road: ShaderMaterial
var _roll: Array[Node3D] = []
var _scroll: float = 0.0
var _give_t: float = 0.0
var _in_t: float = 0.0
var lock_id: String = ""  # đang đứng trên ô còn khoá
var pad_id: String = ""  # ô hero đang đứng
var carry: Carry
var _tower_t: float = 0.0
var _bup_yaw: float = 0.0
var _bup_ap: AnimationPlayer
var _light_tw: Tween
var _full_t: float = 0.0
var _down_t: float = 0.0
var _warned: bool = false
var _pack_t: float = 0.0
var _alpha: bool = false
var combo: int = 0      # hạ liên tiếp, đứt sau 2,6 giây
var combo_t: float = 0.0

func _ready() -> void:
	super(); cyc = DayCycle.new(); add_child(cyc); cyc.timeout.connect(_timeout); cam.far = 120.0; _env.fog_depth_begin = 24.0; _env.fog_depth_end = 50.0
func _make_guide() -> Guide: return TurtleGuide.new()

# ---------------- túi đồ ----------------
func bag_n() -> int: return int(bag.wood) + int(bag.stone)
func can_gain(id: String) -> bool:
	if not id in ["wood", "stone"] or bag_n() < Tribe.cap():
		return true
	Tribe.d().flags["goi_bao"] = Tribe.day()  # phải bỏ lại đồ: sáng mai có thể nhắc nâng Kho
	if _full_t <= 0.0:
		_full_t = 6.0; hint.emit("Bao đầy rồi, về %s cất đồ" % Beast.word()); Audio.sfx("tui_day", 0.8, 0.0)
	return false
func gain(id: String, n: int) -> void:
	if id == "heart_stone":
		carry_heart = true; count("heart", "heart", 1); bag_changed.emit()
		return
	if id == "gold": Progress.add_item("gold", n)
	if bag.has(id):
		bag[id] = int(bag[id]) + mini(n, Tribe.cap() - bag_n()); count("gather", id, n); bag_changed.emit()

func count(type: String, target: String, n: int) -> void:  # việc trong ngày
	if story and type == "gather": story.gathered[target] = int(story.gathered.get(target, 0)) + n
	if type in ["kill", "gather"]: Tasks.add(type, n)
	for k in def.get("goals", []).size():
		var g: Dictionary = def.goals[k]
		if g.type == type and (g.target == target or g.target == "any"):
			var was := int(goal_n.get(k, 0)); goal_n[k] = mini(int(g.n), was + n)
			var key := "%s:%s" % [g.type, g.target]
			if was < int(g.n) and int(goal_n[k]) >= int(g.n) and not def.has("prep") and not key in Tribe.goals_got():  # đã trả và đã ghi trong ngày thì mở lại không trả nữa
				Tribe.got_goal(key); Progress.reward({"gold": int(Data.shop.earn.goal)})
				if story == null: Progress.toast.emit("Xong: %s, +%d Vỏ Sò" % [g.text, int(Data.shop.earn.goal)], "check"); Audio.sfx("jingle_mo_khoa", 0.6)  # ngày có chuyện: vẫn trả, chỉ không chen chữ vào trận

func goal_now() -> Dictionary:
	if story: return story.goal()  # ngày có chuyện: việc đang làm là bước của chuyện, goals của bản đồ chỉ để trả thưởng
	for k in def.get("goals", []).size():
		var g: Dictionary = def.goals[k]
		if int(goal_n.get(k, 0)) >= int(g.n) or (g.type == "rescue" and not Tribe.want_rescue()) or (g.type == "heart" and not Tribe.want_heart()):
			continue
		var o := g.duplicate(); o["have"] = int(goal_n.get(k, 0)); return o
	return {}

# ---------------- dựng vùng ----------------
func begin() -> void:  # vào game: luôn bắt đầu từ buổi sáng
	Progress.riding = false; _make_back(); _lamp = OmniLight3D.new(); add_child(_lamp); _lamp.omni_range = 9.5; _lamp.light_color = Color("#f2e0d2"); _lamp.light_energy = 0.0; _lamp.omni_attenuation = 0.9; _lamp.visible = false
	Story.side = {}; Story._tam = {"flags": {}}; Stance.trial = ""  # cảnh trước bị bỏ giữa chuyến phụ (chơi lại từ đầu): không mang gì sang
	player = Player.new(); player.setup(self, "roc"); player.position = BACK + spot("mid", Vector3(0, 0, 4.6)); add_child(player); player.died.connect(_on_player_died); player.health.warded.connect(func() -> void: if perk: perk.warded()); player.health.damaged.connect(func(_n: int, _c: bool, _k: String) -> void: _hurt_at = _clock); carry = Carry.new(); carry.world = self; player._model.add_child(carry)
	at = "back"; zone = "back"; dress_turtle()
	var won := Tribe.prep_state() == "won"  # tắt game ngay sau khi hạ trùm: diễn lại đoạn chuyển vùng, không đánh lại
	if won: _met = true
	_show_built(); morning(true, won)
	if won: chapter_done.emit.call_deferred()

func _make_back() -> void:  # dựng lại cả mặt lưng: lúc vào game và khi lưng rùa rộng ra
	ham = {}; _aside = ""  # nhà cũ bị xoá theo mặt lưng: búa còn trong tay (thắng trùm, sang vùng mới) thì buông ở đây. Đồ đã góp nằm trong bản lưu, không mất
	if back: remove_child(back); back.queue_free()
	_bid = Beast.id(); _bd = Beast.of(_bid); _gb = {}
	for g: String in _bd.get("gates", {}): _gb[g] = {"p": _bd.gates[g], "fence": _bd.fence[g]}
	_props = null; _wake = null; _pile = {}; _under_g = null
	_w = Tribe.wide() if _bd.is_empty() else 1.0; _fires.clear(); _bsol.clear(); _bfade.clear(); _plots.clear(); _built.clear(); _roll.clear(); fences.clear(); folk.clear(); _babies.clear(); tower = null; tent = null; bup = null
	back = Node3D.new(); add_child(back); back.position = BACK; root = back; solids = _bsol; _fades = _bfade
	ride = Turtle.new(); ride.bd = _bd; back.add_child(ride); ride.scale = Vector3.ONE * _w; ride.position = Vector3(-ride.deck.position.x, -_high(), -ride.deck.position.z); ride.speed = 0.5
	if _bd.is_empty(): TurtleZones.surface(ride.deck, 0, Vector2(13.4, 19.0))
	arms = TurtleArms.new(); arms.tw = self; back.add_child(arms); power = BeastPower.new(); power.tw = self; back.add_child(power); allies.clear()
	var b := TurtleZones.new(self, back); (b.back() if _bd.is_empty() else b.beast(_bd)); _bfade.append_array(b.fades); _bsol0 = _bsol.map(func(s: Array) -> Array: return [s[0] + BACK, s[1], s[2]]); _under(b); _make_plots()

func _high() -> float: return Turtle.TOP * _w if _bd.is_empty() else float(_bd.top) + Turtle.GAP  # sàn cao hơn mặt đất bao nhiêu
func spot(k: String, d: Vector3) -> Vector3: return d if _bd.is_empty() else ZoneBuilder.v3(_bd[k])  # chỗ quen thuộc trên lưng: d là chỗ của Cụ Rùa
func gates() -> Dictionary: return Data.nights.gates if _bd.is_empty() else _gb
var _gb: Dictionary = {}
func has_plot(id: String) -> bool: return _plots.any(func(q: Dictionary) -> bool: return q.id == id)
func swap_beast(id: String) -> void:  # cả làng dọn sang con khác, công trình và kho giữ nguyên
	if id == _bid or not Beast.owned(id): return
	if _busy or not can_rearrange(): hint.emit(REARRANGE); return
	_busy = true; fade_request.emit(func() -> void:
		Tribe.d()["beast"] = id
		_move_in(); Progress.commit(); _busy = false
		var no := Beast.fits(id)
		banner.emit(Beast.title(id), "Cả làng đã dọn sang" if no.is_empty() else "Thiếu ô: %s cất tạm, công dụng vẫn giữ" % ", ".join(no)))
func relay() -> void:  # vừa đổi chỗ nhà
	if can_rearrange(): _move_in(); Progress.commit()
func can_rearrange() -> bool: return at == "back" and cyc.phase == DayCycle.P.MORNING  # ghi bản lưu giữa ngày là mở lại được bản đồ săn mới
func _settle() -> void:  # vừa tới lưng con mới: máy quay ngắm lâu hơn, sáng nay đổi chỗ nhà miễn phí
	if String(Tribe.d().get("lay_free", "")) == "": return
	if not Tribe.d().has("lay_day"): Tribe.d()["lay_day"] = Tribe.day(); _over = 4.5; ask_lay.emit()
	elif int(Tribe.d().lay_day) != Tribe.day(): Tribe.d().erase("lay_free"); Tribe.d().erase("lay_day")
func _allies() -> void:  # dựng lại nhóm canh đêm
	for a in allies:
		if is_instance_valid(a): a.queue_free()
	allies.clear(); var l := Tribe.allies(); var g := spot("guard", Vector3(0, 0, -2.6)); var inn := spot("inn", Vector3(0, 0, 5.0))
	for i in l.size(): allies.append(Ally.make(self, l[i], i, inn + Vector3(1.5, 0, -0.3) if l[i] == "gum" else g + [Vector3(-1.5, 0, 0.9), Vector3(1.5, 0, 0.9), Vector3(0, 0, 1.7)][i % 3]))
	for c in _babies: c.visible = not l.has("cub")
func _move_in() -> void:  # dựng làng trên lưng con đang chọn
	ham = {}; _aside = ""; pad_id = ""; lock_id = ""; var hp := tent.health.hp; _make_back(); dress_turtle(); tent.health.hp = hp; tent.health.changed.emit(); player.global_position = BACK + spot("mid", Vector3(0, 0, 2.2)); player.combat.cancel(); _leave_ok = false; near_spot = ""; spot_changed.emit(""); _show_built(); guide.build(); _snap_cam(true)

func dress_turtle() -> void:  # đổi trang bị, mai hay kiểu lều thì thấy ngay
	arms.dress(); var c := Color(Data.shop.looks[Progress.s.look.tent].tint) if Progress.s.look.tent != "" else Color.WHITE
	for m in _tent_m: m.set_shader_parameter("tint", c)
	if shell: TurtleArms.wear(shell)
	if player.mount: player.set_mount(false); player.set_mount(true)
var _tent_m: Array[ShaderMaterial] = []

func _under(b: TurtleZones) -> void:  # mặt đất và cây trôi về phía sau: rùa vẫn đang đi
	var g := Node3D.new(); back.add_child(g); g.position.y = -_high(); _under_g = g; var cv := Tribe.stage() == 2; var ld := land_look(); var ids: Array = ["env_crystal_tree", "env_monolith", "env_quartz"] if cv else (ld.get("sides", []) if not ld.get("sides", []).is_empty() else TurtleZones.TREES); var tn := Color(0.62, 0.60, 0.85) if cv else (Color(ld.tint[0], ld.tint[1], ld.tint[2]) if ld.has("tint") else Color(0.76, 0.78, 0.80)); _road = TurtleZones.surface(g, 1, Vector2(90, 110) if _bd.is_empty() else Vector2(130, 230))
	if cv:
		ld = {"ground": Data.turtle.themes.cave}
	if ld.has("ground"):
		for k: String in ["g1", "g2", "d1", "d2"]: _road.set_shader_parameter(k, Color(ld.ground[k]))
	for i in 16:
		var s := -1.0 if i % 2 == 0 else 1.0; var n: Node3D = Data.model("env", ids[i % 3] if i % 5 < 4 else "env_boulder_moss").instantiate(); back.add_child(n); Toon.apply(n, false, 0.8, false, tn)
		n.position = Vector3(s * (b.rng.randf_range(12.5, 23.0) * (1.08 if _w > 1.0 else 1.0) + (0.0 if _bd.is_empty() else float(_bd.half[0]) - 7.0)), -_high(), -34.0 + i * 3.625); n.rotation.y = b.rng.randf() * TAU; n.scale = Vector3.ONE * b.rng.randf_range(1.0, 1.35); _roll.append(n)

func land_look() -> Dictionary: return Tribe.land(Tribe.here()) if Tribe.stage() >= 3 else {}  # màu đất, cây đá và sương quanh cự thú ở vùng đang đi
func set_tent(n: Node3D) -> void:
	_tent_m = Toon.calm(Toon.apply(n, true), 0.76)
	var h := Health.new(); n.add_child(h); h.setup(Progress.tent_hp(), 0.0); tent = Struct.new(); n.add_sibling(tent); tent.position = n.position; tent.body = n; tent.setup("tent", h, 2.1); h.died.connect(func() -> void: end_night(false))
	h.damaged.connect(func(k: int, _c: bool, _s: String) -> void: vfx.number(tent.global_position + Vector3(0, 2.6, 1.6), k, Color("#ff9a7a"), true); _tent_hit())
var _tent_at: float = -9.0
var _tent_tw: Tween
func _tent_hit() -> void:  # ngày chuyện: lều rung, mảnh cọc và da lều rơi, không chỉ tụt thanh máu
	if not Story.has() or tent == null or not is_instance_valid(tent.body) or _clock - _tent_at < 0.35: return
	_tent_at = _clock
	var n: Node3D = tent.body; var base := tent.position
	if _tent_tw and _tent_tw.is_valid(): _tent_tw.kill()
	_tent_tw = n.create_tween()
	for k: float in [1.0, -0.8, 0.55, -0.3, 0.0]:
		_tent_tw.tween_property(n, "position:x", base.x + 0.22 * k, 0.05); _tent_tw.parallel().tween_property(n, "rotation:z", 0.06 * k, 0.05)
	var top := tent.global_position + Vector3(randf_range(-1.0, 1.0), 2.0, 1.4)
	vfx.burst(top, Color("#c9733a"), 9, 4.0); vfx.burst(top + Vector3.DOWN, Color("#e8dcc4"), 5, 3.0); Audio.sfx("do_go", 0.6, 0.12); shake(0.08)
	for i in 3:  # mảnh gỗ văng ra rồi nằm lại một lúc
		var o := Terrain._box(back, Terrain._mat("wood"), Vector3(0.12, 0.12, randf_range(0.35, 0.65)), top - BACK, randf() * TAU, randf_range(-0.6, 0.6))
		var from := o.position; var to := Vector3(from.x + randf_range(-1.4, 1.4), 0.08, from.z + randf_range(0.3, 1.5))
		var t := o.create_tween(); t.tween_method(func(u: float) -> void: o.position = from.lerp(to, u) + Vector3.UP * sin(u * PI) * 1.1; o.rotation.x = u * 7.0, 0.0, 1.0, 0.45)
		t.tween_interval(2.5); t.tween_callback(o.queue_free)

func add_fire(p: Vector3, r: float) -> void:
	var o := OmniLight3D.new(); back.add_child(o); o.position = p; o.omni_range = r; o.light_color = Color("#ffcf96"); o.light_energy = 0.0; _fires.append(o)

var _lits: Array[ShaderMaterial] = []  # vật liệu chung của cây đá khai thác được
func _glint() -> void:  # viền nắng phập phồng chậm; mỏ trong khung hình đều có icon, đang chặt thì ẩn cho thoáng
	var k := 0.62 + 0.30 * sin(Time.get_ticks_msec() * 0.0032)
	for m in _lits: m.set_shader_parameter("rim", k)
	if _tick % 8 != 0: return
	var p := player.global_position; var full := bag_n() >= Tribe.cap()
	for n in _nodes: (n.n as Harvest).hint(int(n.left) > 0 and not full and n != _wk and Vector2(p.x - n.p.x, p.z - n.p.z).length() < 18.0)
func hinted(p: Vector3) -> bool: return _nodes.any(func(n: Dictionary) -> bool: return (n.n as Harvest).tip != null and (n.n as Harvest).tip.visible and Vector2(n.p.x - p.x, n.p.z - p.z).length() < 0.3)
func _stair() -> void:  # cầu thang ở đuôi Cụ: bậc gỗ, cột sáng, vòng vàng dưới chân. Đây là đích "về làng"
	var o := Node3D.new(); o.name = "cau_thang"; hunt.add_child(o); o.position = shell.tail(); o.position.y = 0.0; _steps_n = o; _coming = false
	for i in 5: Terrain._box(o, Terrain._mat("wood"), Vector3(2.2, 0.22, 0.6), Vector3(0, 0.15 + i * 0.42, -0.2 - i * 0.55), 0.0, 0.0, true)
	for s: float in [-1.35, 1.35]:
		Terrain._box(o, Terrain._mat("wood"), Vector3(0.22, 1.5, 0.22), Vector3(s, 0.75, 0.1), 0.0, 0.0, true)
		StoryDay._halo(o, Color(1.0, 0.75, 0.25, 0.9), 0.9, Vector3(s, 1.75, 0.1), false)
	for i in 4: StoryDay._halo(o, Color(1.0, 0.85, 0.4, 0.28 - i * 0.05), 2.4, Vector3(0, 1.2 + i * 1.6, 0.0), false)
	var q := PlaneMesh.new(); q.size = Vector2(6.0, 6.0); var g := MeshInstance3D.new(); g.mesh = q; var m := ShaderMaterial.new(); m.shader = TurtleZones._glow_sh(); m.set_shader_parameter("c", Color("#ffd35a")); g.material_override = m; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.add_child(g); g.position = Vector3(0, 0.07, 1.0)

func add_node(kind: String, n: Node3D, amount: int) -> void:
	for m: ShaderMaterial in (n as Harvest).mark():
		if not m in _lits: _lits.append(m)
	_nodes.append({"kind": kind, "n": n, "p": n.position, "left": 3 + int(amount >= 9) - int(amount <= 4), "hits": 3 + int(amount >= 9) - int(amount <= 4), "amount": amount, "t": 0.0, "w": -1.0})

func _doze(on: bool) -> void:  # đang đi săn thì làng trên lưng (cách 200 m) ngừng vẽ và ngừng hoạt ảnh
	if back == null: return
	back.visible = not on
	for a: AnimationPlayer in back.find_children("*", "AnimationPlayer", true, false): a.active = not on

func _build_hunt() -> void:
	def = Tribe.prep_def(Tribe.day_def()) if Tribe.prepping() else Tribe.day_def(); goal_n = {}; _nodes.clear(); _clusters.clear(); _special.clear(); _hsol = []; carry_heart = false; bag = {"wood": 0, "stone": 0}
	_pack_t = 5.0; _alpha = false; combo = 0; work.clear(); crew_got = {"wood": 0, "stone": 0}; dropped = 0; _drop_of.clear(); _wk = {}; _wait_t = 0.0; hunt = Node3D.new(); add_child(hunt); root = hunt; solids = _hsol; terrain = null; var b := TurtleZones.new(self, hunt); b.hunt(def); _hfade = b.fades
	_begin_story(b)
	shell = Turtle.new(); shell.bd = _bd; shell.world = self; shell.scale = Vector3.ONE * float(_bd.get("hunt", Data.turtle.model_scale)); hunt.add_child(shell); hazard = null; TurtleArms.wear(shell); shell.position = Vector3(float(def.get("lane_x", Data.turtle.lane_x)), 0, float(def.get("start_z", Data.turtle.start_z))); shell.speed = float(Data.turtle.speed_day); smooth(shell); shell.reset_physics_interpolation()
	if _bd.is_empty(): TurtleZones.surface(shell.deck, 0, Vector2(13.4, 19.0))
	var t: Node3D = Data.model("env", "env_chief_tent").instantiate(); shell.deck.add_child(t); t.position = spot("tent", Vector3(0, 0, -5.4)); t.scale = Vector3.ONE * 0.85; Toon.apply(t)
	var hs := Node3D.new(); shell.deck.add_child(hs); hs.scale = Vector3.ONE / _w
	for q: Dictionary in _plots:
		if q.id != "fence" and Tribe.lv(q.id) > 0:
			TurtleZones.house(hs, q.id, Tribe.lv(q.id), q.lp, float(q.yaw))
	for c: Dictionary in def.clusters:
		if c.enemies.has("stone_rhino") and not Tribe.want_rescue(): continue
		var cl := {"once": true, "c": ZoneBuilder.v3(c.center), "r": float(c.radius), "list": c.enemies, "alive": [], "t": 0.0}; _clusters.append(cl); _spawn_cluster(cl)
	if Tribe.want_rescue() and (story == null or Story.late()):
		var at_ := ZoneBuilder.v3(def.get("cage", [-21, -9])); _cage = b.put("env_cage", at_, 0.0, 1.0, 0.9); _make_bup(hunt, at_, Tribe.captive())
		if not def.has("cage") or Tribe.captive() != "bup": spawn(Tribe.guard(), at_ + Vector3(3.5, 0, 2.0 if at_.z < 0.0 else -2.0))
	if Story.has() and String(Story.rule("travel", "")) == "rest": _stair()
	if def.has("chest"): _special["chest"] = b.put("env_chest", ZoneBuilder.v3(def.chest), -0.6, 0.85, 0.7)
	if def.has("heart") and Tribe.want_heart(): _special["heart"] = b.put("env_heart_stone", ZoneBuilder.v3(def.heart), 0.0, 1.0, 0.7)
	if def.has("nest") and Tribe.want_nest(): _special["nest"] = _nest(hunt, ZoneBuilder.v3(def.nest))
	if def.has("trader"): _special["trader"] = _trader(b, ZoneBuilder.v3(def.trader))
	if def.has("ruin"): _special["ruin"] = _ruin(b, ZoneBuilder.v3(def.ruin))
	if not def.has("prep"):
		for i in Tribe.crew().size(): _hire(i)
	if not (def.get("hazard", {}) as Dictionary).is_empty(): hazard = Hazard.new(); hazard.tw = self; hazard.d = def.hazard; hunt.add_child(hazard)
	var pl: Dictionary = {} if def.has("prep") or story and not Story.late() else HuntPoi.plan(def, Tribe.day(), String(Tribe.d().route))  # lượt chuẩn bị đánh trùm không có mục tiêu
	if not pl.is_empty(): poi = HuntPoi.new(); hunt.add_child(poi); poi.done.connect(func(k: String, _id: String) -> void: count("poi", k, 1)); poi.setup(self, b, pl)
var story: StoryDay  # B4X: chuyện của ngày đang diễn, null khi không có
var terrain: Terrain  # khối chắn khai trong chuyện (vách, suối, tường nứt); null khi bản đồ không khai
var _fight_t: float = 0.0
var _banked: Dictionary = {}  # đồ đã mang về kho hôm nay
func in_fight() -> bool: return at == "back" and cyc.phase == DayCycle.P.NIGHT or _fight_t > 0.0 or _fighting()  # còn giữ thêm một giây sau khi hết quái
const QUIET := 6.0       # ngần này giây không ai đánh trúng ai thì không còn là đang đánh
var _clock: float = 0.0
var _hurt_at: float = -99.0
func _fighting() -> bool:  # quái đuổi mà không tới được (bên kia nước), hay đuổi hoài không chạm ai, thì không tính
	var fight := false; var p := player.global_position
	for e in enemies:
		if not is_instance_valid(e) or e.health.dead or e.state == Enemy.St.IDLE or e.flat_dist(p) >= 12.0:
			if is_instance_valid(e): e.remove_meta("met")
			continue
		if not e.has_meta("met"): e.set_meta("met", _clock)
		if _clock - _hurt_at < QUIET or not e.has_meta("retired") and not _wet(e.global_position, p) and (_clock - float(e.get_meta("met")) < QUIET or _clock - float(e.get_meta("hit", -99.0)) < QUIET): fight = true
	return fight
func _wet(a: Vector3, b: Vector3) -> bool:  # giữa hai chỗ có nước sâu: quái thường không lội qua được
	if terrain == null: return false
	for i in range(1, ceili(a.distance_to(b) / 0.7)):
		var q := a.lerp(b, float(i) / ceili(a.distance_to(b) / 0.7))
		for o: Dictionary in terrain.blocks:
			if o.type == "water" and terrain.dist(o, q) <= 0.0: return true
	return false
func _begin_story(b: TurtleZones) -> void:
	_banked = {}; _fight_t = 0.0; _halted = false; story = null
	if terrain: player.collision_mask |= Terrain.WATER
	if not def.get("story", false): return
	if not Story.late(): def["sec"] = int(Story.day().get("sec", 100))
	def["after"] = String(Story.day().get("after", def.get("after", "")))
	if def.has("prep"): return
	story = StoryDay.new(); hunt.add_child(story)
	story.setup(self, terrain, b)
	if terrain == null: story.steps = story.steps.filter(func(q: Dictionary) -> bool: return q.type not in ["lure", "break"])  # tắt công tắc địa hình: bỏ việc cần khối chắn
func spawn(kind: String, p: Vector3) -> Enemy:
	var e := super(kind, p)
	if hunt and root == hunt:
		if terrain: e.solid |= Terrain.WATER; e.collision_mask |= Terrain.WATER  # quái thường không lội được nước sâu
		if story: story.watch(e)
	e.health.damaged.connect(func(_n: int, _c: bool, _k: String) -> void: e.set_meta("hit", _clock))
	return e
func _bank() -> void:  # cất đồ: mang về đủ chừng nào thì có lợi cho đêm nay
	var q: Dictionary = def.get("bank", {})
	for k: String in bag: _banked[k] = int(_banked.get(k, 0)) + int(bag[k])
	if not q.is_empty() and int(_banked.get(q.res, 0)) >= int(q.n): Story.mark(String(q.mark))
var poi: HuntPoi  # mục tiêu của ngày trên bản đồ săn, null khi không có

func _person(parent: Node3D, p: Vector3, who: String) -> Dictionary:
	var o := Node3D.new(); parent.add_child(o); o.position = p; var m: Node3D = Data.model("heroes", "hero_" + who).instantiate(); o.add_child(m); Toon.calm(Toon.apply(m, true)); var ap := Toon.anim(m); Toon.loops(ap, ["Idle", "Run"]); ap.play("Idle"); return {"n": o, "ap": ap}
func _make_bup(parent: Node3D, p: Vector3, who: String = "bup") -> void:
	if bup and is_instance_valid(bup): bup.queue_free()
	var q := _person(parent, p, who); bup = q.n; _bup_ap = q.ap
	if parent == hunt: smooth(bup)

func _trader(b: TurtleZones, p: Vector3) -> Node3D:  # quầy hàng một ngày và ông lái buôn đứng trước quầy
	b.put("cur_stall", p + Vector3(0, 0, -1.5), 0.0, 1.0, 1.0); var o := Node3D.new(); hunt.add_child(o); o.position = p; var m: Node3D = Data.model("creatures", "npc_villager_b").instantiate(); o.add_child(m); m.position = Vector3(1.5, 0, -0.5); b.wall(p + m.position, Vector3(0.8, 2, 0), 0.0); Toon.calm(Toon.apply(m, true))
	for a: AnimationPlayer in m.find_children("*", "AnimationPlayer", true, false):
		for n: String in a.get_animation_list():
			if n.to_lower().contains("idle"): Toon.loops(a, [n]); a.play(n); break
	return o
func _ruin(b: TurtleZones, p: Vector3) -> Node3D:  # làng bỏ hoang: lều đổ, rào gãy, rương cổ ở giữa
	for q: Array in [["env_chief_tent", Vector3(-2.7, -0.35, -1.6), 0.5, 0.62, 1.1, 0.30], ["env_storage_hut", Vector3(2.8, -0.25, -1.4), -0.7, 0.75, 1.0, -0.26], ["env_fence", Vector3(-2.6, -0.15, 1.8), 0.9, 0.9, 0.0, 0.35], ["env_burnt_trunk", Vector3(2.6, 0, 2.0), 0.3, 0.7, 0.4, 0.0]]:
		var n := b.put(q[0], p + q[1], q[2], q[3], q[4]); n.rotation.z = q[5]
	return b.put("env_chest", p, 0.0, 0.9, 0.7)
func _nest(parent: Node3D, p: Vector3) -> Node3D:  # ổ quái con bị bỏ lại
	var o := Node3D.new(); parent.add_child(o); o.position = p
	for i in 6: var r: Node3D = Data.model("env", "env_rock_small").instantiate(); o.add_child(r); Toon.apply(r); r.position = Vector3(cos(i * TAU / 6), 0, sin(i * TAU / 6)) * 1.15; r.scale = Vector3.ONE * 0.7
	for i in 3: _cub(o, Vector3(cos(i * TAU / 3), 0, sin(i * TAU / 3)) * 0.5, i)
	return o
func _cub(parent: Node3D, p: Vector3, i: int) -> Node3D:  # quái con: hai bọ, một thằn lằn
	var c: Node3D = Data.model("creatures", ["enemy_crystal_beetle", "enemy_rock_lizard", "enemy_crystal_beetle"][i % 3]).instantiate(); parent.add_child(c); c.position = p; c.rotation.y = i * 2.1; c.scale = Vector3.ONE * [0.36, 0.42, 0.30][i % 3]; Toon.apply(c, false, 0.9); var ap := Toon.anim(c); Toon.loops(ap, ["idle", "walk"]); ap.play("idle"); ap.seek(i * 0.5); return c
func keep_nest(ok: bool) -> void:  # cho quái con lên rùa hay đuổi đi
	Tribe.d().flags["nest"] = "keep" if ok else "chase"; Services.track("nest", {"keep": ok}); var n: Variant = _special.get("nest"); _special.erase("nest")
	if is_instance_valid(n): vfx.ring(n.position, 2.4, Color("#7ff0a0") if ok else Color("#ff8a66")); vfx.burst(n.position + Vector3.UP * 0.5, Color("#e8dcc4"), 14, 4.0); _unblock(n.position); n.queue_free()
	Audio.sfx("jingle_mo_khoa" if ok else "canh_bao_bo", 0.8); Progress.toast.emit("Ba quái con theo về làng" if ok else "Lũ quái con chạy vào bóng tối", "paw")

# ---------------- dân tự đi khai thác ----------------
func _hire(i: int) -> void:
	var c := Worker.new(); c.tw = self; c.job = Tribe.crew()[i]; c.idx = i; hunt.add_child(c); c.position = shell.tail() + Vector3(-1.6 - i * 0.6, 0, 1.0 + (i % 2) * 0.8); smooth(c); c.reset_physics_interpolation(); crew.append(c)
func crew_give(k: String, n: int, p: Vector3) -> void:
	Progress.s.wallet[k] = Progress.have(k) + n; crew_got[k] = int(crew_got[k]) + n; Progress.wallet_changed.emit()
	if at == "hunt" and p.distance_to(player.global_position) < 16.0: vfx.number(p + Vector3.UP * 1.9, n, Color("#e9b06a") if k == "wood" else Color("#cfc2f0"), false)
func crew_double() -> void:  # xem quảng cáo cuối ngày
	if not Tribe.ad_on("double"): return
	for k: String in crew_got: Progress.s.wallet[k] = Progress.have(k) + int(crew_got[k])
	Progress.wallet_changed.emit(); crew_got = {"wood": 0, "stone": 0}
func _crew(dt: float) -> void:
	if hunt == null or cyc.phase not in [DayCycle.P.DAY, DayCycle.P.DUSK]: return
	for c in crew:
		if is_instance_valid(c): c.tick(dt, cyc.phase == DayCycle.P.DUSK)

# ---------------- ô đất và công trình ----------------
func _make_plots() -> void:
	for q: Dictionary in Data.buildings.plots:
		if (_w <= 1.0 and Tribe.bld(q.id).get("open", "") in ["ch2", "won2"] or Tribe.bld(q.id).get("open", "") in ["won3", "won4", "gam"]) if _bd.is_empty() else not _bd.plots.has(q.id): continue  # lưng chưa rộng thì chưa có chỗ
		var lp := ZoneBuilder.v3((Data.buildings.wide.plots.get(q.id, q.p) if _w > 1.0 else q.p) if _bd.is_empty() else Beast.seat(_bid, q.id)); var n := Node3D.new(); back.add_child(n); n.position = lp
		var r := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2.ONE * PAD * 2.0 * 1.18; r.mesh = pm; r.scale = Vector3(1, 1, 1) * (1.0 if _w <= 1.0 else 1.08); r.position.y = 0.06; var m := ShaderMaterial.new(); m.shader = load("res://assets/shaders/rua_pad.gdshader"); r.material_override = m; r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(r)
		var cost: Array = []  # tối đa hai cặp số + hình, in nằm trên mặt ô
		for i in 2:
			var ic := Sprite3D.new(); ic.render_priority = 3; r.add_child(ic); ic.rotation_degrees.x = -90; ic.scale.y = 1.12; cost.append([_flat_text(r), ic])
		var st := Site.new(); st.world = self; st.id = q.id; back.add_child(st)
		_plots.append({"id": q.id, "site": st, "n": n, "ring": r, "mat": m, "lp": lp, "yaw": float(Tribe.bld(q.id).yaw) if _bd.is_empty() else absf(float(Tribe.bld(q.id).yaw)) * -signf(lp.x), "cost": cost, "o": 0.0, "ic": Vector3.ZERO})
func _flat_text(r: Node3D) -> Label3D:
	var l := Label3D.new(); l.font = UiKit.bold; l.font_size = 96; l.pixel_size = 0.0066; l.outline_size = 22; l.outline_modulate = Color("#10181a"); l.render_priority = 3; l.outline_render_priority = 2; r.add_child(l); l.rotation_degrees.x = -90; l.scale.y = 1.15
	return l

func plot_pos(id: String) -> Vector3:
	for q in _plots:
		if q.id == id: return BACK + stand(q)
	return BACK
func stand(q: Dictionary) -> Vector3:  # chỗ đứng cạnh công trình, lệch vào giữa làng để nhà không che ô
	if q.id == "fence" or (Tribe.lv(q.id) == 0 and (q.id != "spire" or not _bd.is_empty())): return q.lp
	return q.lp + side(q)
func side(q: Dictionary) -> Vector3:  # từ tâm nhà ra chỗ đứng
	var o: Array = Tribe.bld(q.id).stand
	return Vector3(o[0], 0, o[1]) if _bd.is_empty() or absf(q.lp.x) < 0.5 and absf(float(o[0])) < 0.1 else (Vector3(0, 0, 2.05) if absf(q.lp.x) < 0.5 else Vector3(-signf(q.lp.x) * maxf(1.65, absf(float(o[0]))), 0, minf(0.6, float(o[1]))))
func exit_l() -> Vector3: return spot("exit", EXIT * _w)
func exit_pos() -> Vector3: return BACK + exit_l()
func cage_pos() -> Vector3: return _cage.global_position if is_instance_valid(_cage) else Vector3.ZERO
func special_pos(k: String) -> Vector3: return _special[k].global_position if _special.has(k) and is_instance_valid(_special[k]) else player.global_position

func _show_built() -> void:  # dựng lại phần nhìn cho khớp trạng thái làng
	for q in _plots:
		var id: String = q.id
		if Tribe.locked(id):  # chưa mở: ổ khoá và điều kiện in ngay trên ô
			q.ring.visible = cyc.phase != DayCycle.P.NIGHT; q.ring.position = Vector3(0, 0.06, 0) + stand(q) - q.lp; _pad(q, "lock", 0.0, false, SMALL); q.o = 0.0; _fold(q)
			continue
		var key := "%d%s" % [Tribe.lv(id), "h" if Tribe.broken(id) else ""]
		if _built.get(id, {}).get("key", "") != key: _place(q, key)
		q.ring.visible = Tribe.shown(id) and not Tribe.full(id) and cyc.phase != DayCycle.P.NIGHT; q.ring.position = Vector3(0, 0.06, 0) + stand(q) - q.lp; _plot_look(q); _site(q)
	_place_bup(); _resolid(); _story_back()

func names() -> Array:  # [chỗ nóc nhà, tên, cấp, hỏng] của mọi nhà đã xây, để giao diện viết tên trên đầu công trình
	var o: Array = []
	if at != "back" or _busy or cyc.phase == DayCycle.P.NIGHT: return o
	if tent and is_instance_valid(tent.body) and not HudGate.young():  # ba ngày đầu không viết tên lều: nhãn lọt lên trên hình kể chuyện
		if _tent_of != tent.body: _tent_of = tent.body; _tent_h = _roof(tent.body)
		o.append([tent.global_position + Vector3.UP * _tent_h, "Lều trưởng", 0, false])
	for q in _plots:
		var h: float = _built.get(q.id, {}).get("roof", 0.0)
		if h <= 0.0: continue
		var p: Vector3 = q.lp
		if q.id == "fence":
			for f in fences:
				if is_instance_valid(f) and f.id == "fence:S": p = f.position; break
		o.append([BACK + p + Vector3.UP * h, String(Tribe.bld(q.id).name), Tribe.lv(q.id), Tribe.broken(q.id)])
	return o
var _tent_of: Node3D
var _tent_h: float = 0.0
func _roof(n: Node3D) -> float:  # nóc nhà cao bao nhiêu so với mặt lưng
	var y := 0.0; var l: Array = n.find_children("*", "MeshInstance3D", true, false)
	if n is MeshInstance3D: l.append(n)
	for m: MeshInstance3D in l: y = maxf(y, (m.global_transform * m.get_aabb()).end.y - BACK.y)
	return y

func _resolid() -> void:  # bản đồ tìm đường trên lưng rùa: tính cả nhà đã xây và rào hai hông
	_bsol.assign(_bsol0)
	for q in _plots:
		if q.id != "fence" and Tribe.lv(q.id) > 0: _bsol.append([BACK + q.lp, Vector3(float(Tribe.bld(q.id).col) * 2, 2.5, 0), 0.0])
	for f in fences:
		if is_instance_valid(f) and f.id != "fence:S": _bsol.append([f.global_position, Vector3(2.5 * _w, 2.0, 0.4), f.rotation.y])
	if home and is_instance_valid(home): _bsol.append_array(home.solids())
	if at == "back": guide.build()

func _pad(q: Dictionary, ic: String, prog: float, ok: bool, at_: Vector3) -> void:
	var m: ShaderMaterial = q.mat; m.set_shader_parameter("icon", Data.icon(ic)); q.ic = at_; m.set_shader_parameter("prog", prog); m.set_shader_parameter("dim", 0.0 if ok else 1.0); m.set_shader_parameter("glow", 1.0 if ok else 0.0); m.set_shader_parameter("rim", Color("#ffd35a") if ok else (Color("#ff8a66") if Tribe.broken(q.id) else Color("#b9c2ba")))

## Ô xây gọn (24/12/2026): đứng xa chỉ là một ô nhỏ có hình việc cần làm; hero lại gần thì ô nở ra và mới hiện giá.
const SMALL := Vector3(0, 0, 0.72)
func _fold(q: Dictionary) -> void:
	var o: float = smoothstep(0.0, 1.0, q.o); var r: Node3D = q.ring; r.scale = Vector3.ONE * lerpf(0.44, 0.74, o) * (1.0 if _w <= 1.0 else 1.06); q.mat.set_shader_parameter("ic", SMALL.lerp(q.ic, o))
	for c: Array in q.cost:
		var on: bool = o > 0.55 and c[0].text != "" and not Tribe.locked(q.id); c[0].visible = on; c[1].visible = on
func open_pads() -> Array:  # vị trí các ô đang nở ra hiện giá
	return _plots.filter(func(q: Dictionary) -> bool: return q.o > 0.5 and q.ring.visible).map(func(q: Dictionary) -> Vector3: return q.ring.global_position)
func _pads(dt: float, p: Vector3) -> void:  # p tính theo gốc lưng rùa
	for q in _plots:
		if not q.ring.visible: continue
		var d := maxf(absf(p.x - stand(q).x), absf(p.z - stand(q).z)); var want := 1.0 if d < (2.3 if q.o < 0.5 else 2.7) and not Tribe.locked(q.id) else 0.0
		if q.o != want: q.o = move_toward(q.o, want, dt * 6.0); _fold(q)
func _plot_look(q: Dictionary) -> void:  # hình ở giữa nói việc: búa = sửa, mũi tên lên = nâng, áo giáp = rèn đồ, hình công trình = xây mới
	var id: String = q.id; var n := Tribe.need(id); var all := 0; var got := 0
	for k: String in n: all += int(n[k]); got += mini(int(n[k]), int(Tribe.st(id).paid.get(k, 0)))
	var ok := Tribe.affordable(id); _pad(q, "hammer" if Tribe.broken(id) else ("g_armor" if Tribe.forging(id) else (String(Tribe.bld(id).icon) if Tribe.lv(id) == 0 or id == "fence" else "up")), float(got) / maxi(1, all), ok, Vector3(0, -0.34, 0.50))
	var l := Tribe.left(id); var ks: Array = l.keys(); var two := Tribe.need(id).size() > 1; var sc := 0.66 if two else 0.76
	for i in 2:  # một loại: số nằm dưới hình; hai loại: hình bên trái, hai dòng số bên phải
		var t: Label3D = q.cost[i][0]; var c: Sprite3D = q.cost[i][1]
		if i >= ks.size(): t.text = ""; continue  # chu-thiet-yeu: ô này chỉ có số
		var w := UiKit.bold.get_string_size(str(l[ks[i]]), HORIZONTAL_ALIGNMENT_LEFT, -1, 96).x * 0.0066 * sc; var x := (0.42 if two else 0.0) - (w + 0.54 * sc) * 0.5; var z := (0.0 if ks.size() < 2 else (-0.40 if i == 0 else 0.40)) if two else PAD * 0.52
		t.text = str(l[ks[i]]); t.scale = Vector3(sc, sc * 1.15, 1); t.position = Vector3(x + w * 0.5, 0.012, z); t.modulate = Color.WHITE if Progress.have(ks[i]) >= int(l[ks[i]]) else Color("#ffb39b"); c.texture = Data.icon(Data.RES_ICON[ks[i]]); c.pixel_size = 0.52 * sc / c.texture.get_width(); c.modulate.a = 1.0 if ok else 0.8; c.position = Vector3(x + w + 0.29 * sc, 0.012, z)
	if two: q.ic = Vector3(-0.50, 0, 0.36)
	_fold(q)

func _site(q: Dictionary) -> void:  # góp dở thì công trường đứng đó tới khi đủ; ban đêm cất đi
	var s: Site = q.site; var n := Tribe.need(q.id); var all := 0; var got := 0
	for k: String in n: all += int(n[k]); got += mini(int(n[k]), int(Tribe.st(q.id).paid.get(k, 0)))
	if s.then.is_valid(): return
	if Tribe.forging(q.id): s.clear(); return
	if got == 0 or cyc.phase == DayCycle.P.NIGHT: s.clear(); return
	s.start(q); s.goal = float(got) / maxi(1, all) * 0.92
func show_main(id: String, on: bool) -> void:
	for n: Variant in _built.get(id, {}).get("nodes", []):
		if is_instance_valid(n) and n is Struct and n.body: n.body.visible = on
	var m: Variant = _built.get(id, {}).get("main")
	if is_instance_valid(m): m.visible = on

func _repad() -> void:  # kho vừa đổi: ô khác có thể hết hoặc đủ đồ
	for q in _plots:
		if q.ring.visible and not Tribe.locked(q.id): _plot_look(q)

func _place(q: Dictionary, key: String) -> void:
	if q.id == "spire" and hearth and _bd.is_empty(): hearth.visible = Tribe.lv("spire") == 0  # đài pha lê mọc lên từ đống lửa giữa làng
	var id: String = q.id; var old: Dictionary = _built.get(id, {})
	for n: Variant in old.get("nodes", []):
		if is_instance_valid(n): n.queue_free()
	var nodes: Array = []; var lv := Tribe.lv(id); var b := Tribe.bld(id); _built[id] = {"key": key, "nodes": nodes, "main": null}
	if id == "fence": fences.clear()
	if id == "tower": tower = null
	if lv == 0: return
	if id == "fence":
		if Tribe.broken(id): return
		var h := Health.new(); back.add_child(h); nodes.append(h); h.setup(Tribe.fence_hp(), 0.0); h.died.connect(_fence_down)
		for g: String in gates():
			for f: Array in gates()[g].fence:
				var s := Struct.new(); back.add_child(s); s.position = Vector3(f[0], 0, f[1]) * _w; s.rotation.y = deg_to_rad(float(f[2])); s.setup("fence:" + g, h, 0.35, 1.2 * _w); s.body = TurtleZones.house(s, id, lv, Vector3.ZERO, 0.0); s.body.scale.x *= _w; nodes.append(s); fences.append(s)
				var bd := StaticBody3D.new(); bd.collision_layer = 8 | (1 if g != "S" else 0); bd.collision_mask = 0; var cs := CollisionShape3D.new(); var bx := BoxShape3D.new(); bx.size = Vector3(2.5 * _w, 2.0, 0.4); cs.shape = bx; cs.position.y = 1.0; bd.add_child(cs); s.add_child(bd)
		_built[id].roof = 1.3 * _w
		return
	var n := TurtleZones.house(back, id, lv, q.lp, float(q.yaw)); nodes.append(n); _built[id].main = n
	_built[id].roof = _roof(n)
	if Tribe.broken(id):  # hỏng: nghiêng, xám đi
		n.rotation.z = 0.16; n.position.y = -0.25
		for m in Toon.apply(n, true, 0.1): m.set_shader_parameter("tint", Color(0.55, 0.52, 0.50))
	var bd := StaticBody3D.new(); bd.collision_layer = 1; bd.collision_mask = 0; var cs := CollisionShape3D.new(); var cy := CylinderShape3D.new(); cy.radius = float(b.col); cy.height = 2.5; cs.shape = cy; cs.position.y = 1.25; bd.add_child(cs); back.add_child(bd); bd.position = q.lp; nodes.append(bd)
	if id == "tower":
		var h := Health.new(); back.add_child(h); nodes.append(h); h.setup(9999, 0.0); tower = Struct.new(); back.add_child(tower); tower.position = q.lp; tower.setup("tower", h, 0.9); nodes.append(tower)

func _fence_down() -> void:
	for f in fences:
		vfx.burst(f.global_position + Vector3.UP * 0.6, Color("#9a6a40"), 16, 5.0); f.queue_free()
	fences.clear(); _resolid(); Audio.sfx("rao_vo", 0.9); shake(0.25); hint.emit("Rào vỡ rồi! Giữ lấy lều!")
	if _built.has("fence"): _built.fence.key = "x"

func _place_bup() -> void:
	var who := Tribe.people(); who.append("roc"); var rest := 0
	for k: String in folk.keys():
		if not k in who or k == Tribe.hunter() or not is_instance_valid(folk[k].n):
			if is_instance_valid(folk[k].n): folk[k].n.queue_free()
			folk.erase(k)
	for k: String in who:
		if k == Tribe.hunter() or not Data.turtle.heroes.has(k) and not Data.buildings.villagers.has(k): continue
		if not folk.has(k): folk[k] = _person(back, Vector3.ZERO, k)
		var n: Node3D = folk[k].n; var j := Tribe.job_of(k); n.position = Vector3(0.1, 0, 0.35) if _w <= 1.0 and _bd.is_empty() else [Vector3(_bd.folk[rest % 3][0], 0, _bd.folk[rest % 3][2])][0] if not _bd.is_empty() else [Vector3(-1.9, 0, 1.5), Vector3(1.9, 0, 1.5), Vector3(-1.9, 0, 3.0)][rest % 3]; n.position.x += 0.9 * (rest / 3); n.rotation.y = 0.0; rest += 1
		for q in _plots:
			if q.id == j and j != "":
				n.position = q.lp + (Vector3(0, float(Tribe.bld("tower").deck[Tribe.lv("tower") - 1]) * 0.8 * TurtleZones.grow(Tribe.lv("tower")) + 0.05, 0) if j == "tower" and not Tribe.broken(j) and Tribe.lv(j) > 0 else Vector3(1.3 if q.lp.x < 0.0 else -1.3, 0, 1.3))
	for c in _babies:
		if is_instance_valid(c): c.queue_free()
	_babies.clear()
	if Tribe.d().flags.get("nest") is String and Tribe.d().flags.nest == "keep":
		for i in 3: _babies.append(_cub(back, [Vector3(2.9, 0, 5.6), Vector3(3.3, 0, 8.4), Vector3(-1.2, 0, 7.6)][i] if _bd.is_empty() else spot("inn", Vector3.ZERO) + Vector3([1.6, -1.7, -1.2][i], 0, [1.9, 1.7, 0.2][i]), i))

func structs() -> Array[Struct]:
	var o: Array[Struct] = [tent]
	for f in fences:
		if is_instance_valid(f) and not f.health.dead: o.append(f)
	return o
func stone_blocked(a: Vector3, b: Vector3) -> bool: return at != "back" and super(a, b)
func wall_stop(a: Vector3, b: Vector3) -> Vector3: return b if at == "back" else super(a, b)
func can_throw(a: Vector3, b: Vector3) -> bool: return at == "back" or super(a, b)  # trên lưng rùa ném vòng qua rào và nhà, khỏi đứng nhìn

func fence_at(g: String, p: Vector3) -> Struct:
	var best: Struct = null
	for f in fences:
		if is_instance_valid(f) and f.id == "fence:" + g and not f.health.dead and (best == null or f.closest(p).distance_to(p) < best.closest(p).distance_to(p)): best = f
	return best

# ---------------- pha trong ngày ----------------
func morning(first: bool = false, quiet: bool = false) -> void:  # quiet: mở lại sau khi hạ trùm, chưa sang ngày
	awake = false; halt = false; _sit = -1.0  # cảnh sáng đã xong: hết cờ này thì việc trên lưng mới được chỉ
	at = "back"; zone = "back"; _drop_hunt(); root = back; _doze(false); solids = _bsol; _fades = _bfade; tent.health.dead = false; tent.health.hp = tent.health.max_hp; tent.health.changed.emit()
	if not first: Tasks.close_day(); Tribe.d().day = Tribe.day() + 1; Tribe.d().erase("prep")
	night_look = Vector3.INF; _brought = {}
	var prep := Tribe.prepping()
	if prep: Tribe.set_prep("prep")
	if not first: Data.trim()
	var into := 0 if quiet else Tribe.enter_land()
	if into >= 2 or _bid != Beast.id() or _bd.is_empty() and not is_equal_approx(_w, Tribe.wide()): _make_back(); dress_turtle(); tent.health.dead = false; tent.health.hp = tent.health.max_hp
	if into > 0:  # quà vào vùng mới: vừa đủ dựng ngay nhà mới để thấy khác từ ngày đầu
		var gf: Dictionary = Tribe.land(into).gift; Progress.s.wallet.wood = Progress.have("wood") + int(gf.wood); Progress.s.wallet.stone = Progress.have("stone") + int(gf.stone); Progress.wallet_changed.emit()
		Progress.loot.emit("village", "Tới %s" % Data.turtle.stages[into - 1].name, "Dân làng góp %d gỗ, %d đá để dựng thêm nhà" % [int(gf.wood), int(gf.stone)], Color("#ffd35a"))
	if Tribe.d().has("came"): Progress.loot.emit("hero", "%s đã về làng" % Data.buildings.villagers[Tribe.d().came].name, "Trùm thua rồi nên tự chạy thoát được", Color("#ffd35a")); Tribe.d().erase("came")
	if not quiet: _morning_gift()
	_allies(); _settle()
	player.set_mount(false); _set_hunter()
	if not first: player.global_position = BACK + spot("mid", Vector3(0, 0, 2.2)); player.combat.cancel()  # ngày mới đứng giữa làng, không kẹt sau rào vừa dựng lại
	Tribe.roll_event(); _met_trader = false
	if not quiet: Progress.open_gate(); Progress.unlock_weapons()  # thưởng mở bậc để dành đúng sáng hôm sau
	Tribe.d().route = ""; Progress.s.hp = -1; player.health.dead = false; player.health.hp = player.health.max_hp; player.health.changed.emit()
	if _built.has("fence"): _built.fence.key = "x"
	Progress.new_skins(); Progress.new_mounts(); Progress.new_tgear(); Progress.trail_dawn()
	if Tribe.done() and not Tribe.d().flags.has("plots2"): Tribe.d().flags["plots2"] = true; Progress.loot.emit("village", "Mở thêm 2 ô đất", "Dựng được Lều dân và Chuồng thú", Color("#ffd35a"))
	if not first:
		for i in int(Tribe.gifts()[0]): Progress.loot_gear(int(Tribe.gifts()[1]))  # thú tha đồ về
		if Tribe.d().flags.get("nest") is String and Tribe.d().flags.nest == "keep":
			var g: Dictionary = Data.turtle.nest.keep; Progress.s.wallet.wood = Progress.have("wood") + int(g.wood); Progress.s.wallet.stone = Progress.have("stone") + int(g.stone); Progress.loot.emit("paw", "Quái con tha đồ về", "+%d gỗ, +%d đá" % [int(g.wood), int(g.stone)], Color("#a7e06a"))
	var gift: Dictionary = Story.rule("folk_gift", {})  # người mình cứu hôm qua chặt sẵn gỗ: bù cho vừa đủ dựng món ấy, không dư
	if not first and not gift.is_empty() and Story.flag(String(gift["if"])):
		var left := Tribe.left(String(gift.id))
		for k: String in left: Progress.s.wallet[k] = maxi(Progress.have(k), int(left[k]))
	Tribe.set_today()  # sau mọi quà sáng: ô rương và loại mạch tính theo kho thật lúc chốt mốc
	var talk: Array = [] if quiet else (_goi_talk() if prep else _morning_talk())  # trước mốc ghi: cờ "đã nói" xuống đĩa cùng buổi sáng nên mở lại không nói lại
	_show_built(); Progress.commit(); cyc.start(DayCycle.P.MORNING); mood("morning"); Audio.music("bgm_trai"); guide.org = BACK; guide.build(); _leave_ok = false; _snap_cam(true); zone_changed.emit("back"); bag_changed.emit()
	banner.emit("Ngày %d" % Tribe.day(), "Chuẩn bị đánh %s" % Tribe.boss_name() if prep else String((Story.rule("banner", {}) as Dictionary).get("morning", "Sáng: xây làng, rồi xuống đất")))
	if prep: hint.emit("Đồ chỉ được lưu khi mang về %s. Tới chuông để đánh sớm" % Beast.word())
	if prep and not talk.is_empty(): say.emit(talk, Callable())
	if prep or quiet: return
	Services.track("day_start", {"day": Tribe.day()})
	if not talk.is_empty(): say.emit(talk, Callable())

func _morning_talk() -> Array:  # lời thoại sáng nay: chuyện của ngày, rồi bài học lần đầu. Mỗi bài đúng một lần (cờ tip:*), không dải chữ hướng dẫn
	var K: Dictionary = Data.turtle.talk; var f: Dictionary = Tribe.d().flags; var o: Array = []
	if Story.has():  # ngày có chuyện: khoảnh khắc mở đầu đúng một lần, còn lại nói bằng hình
		if Tribe.day() == 1 and not f.has("tip:story_open"): f["tip:story_open"] = true; tell.call_deferred("open")
		tell.call_deferred("morning"); return o
	if Story.late() and not Story.pic("morning").is_empty(): tell.call_deferred("morning")
	var key := "m%d" % Tribe.day()
	if Tribe.day() > Tribe.last() and not Tribe.done(): key = "noheart"
	if Tribe.stage() == 2:
		var c := Tribe.c2(); key = "c%d" % c
		if c == 3 and Tribe.works("pen") == 0 or c == 6 and Tribe.people().is_empty(): key += "no"
		if c > Tribe.LAST2: key = "noheart2" if Tribe.want_heart() else ""
	elif Tribe.stage() > 2:
		var v := Tribe.stage(); key = {3: "d%d", 4: "e%d_4", 5: "g%d", 6: "g%d"}[v] % (Tribe.c() if v < 6 else (9 if not Tribe.d().flags.has("tip:g9") else 0))
		if v == 6: Tribe.d().flags["tip:g9"] = true
		elif v < 5 and Tribe.c() > Tribe.span(): key = "noheart%d" % v if Tribe.want_heart() else ""
	if key == "m3" and Tribe.econ(): key = "m3_loi"  # câu cũ nói lối dữ có rương và nhiều đồ hơn, chỉ đúng với luật cũ
	if K.has(key) and not (Story.late() and not key.begins_with("noheart")) and not (key in ["m3", "m3_loi"] and f.has("tip:duong")): o.append_array(K[key])
	if key in ["m3", "m3_loi"]: f["tip:duong"] = true
	var nen := o.size(); var lap := key.begins_with("noheart") or key == "g3" and f.has("tip:g3")  # câu lặp lại mỗi sáng khi còn kẹt
	if key == "g3": f["tip:g3"] = true
	var kinds: Array = (Tribe.today().get("kinds", {}) as Dictionary).values() if Tribe.econ() else (["D"] if Tribe.needs_route() and Progress.trail_today() != "" else [])
	for k: String in ["D", "M", "R", "A"]:  # lần đầu gặp mỗi loại mục tiêu: vì sao nên chọn nó. Cờ giữ số ngày để huy hiệu trên thẻ biết là hôm nay
		if k in kinds and not f.has("tip:loi_" + k): f["tip:loi_" + k] = Tribe.day(); if not Story.late(): o.append_array(K["loi_" + k])
	if Story.late(): return o  # lịch mới: không câu dạy nào chắn màn buổi sáng, nút và ô đã có dấu báo
	var bag_: Array = Progress.s.weapons.keys() + Progress.s.gear.keys(); var first := {"sp": int(Progress.s.sp) > 0, "tienhoa": Tribe.works("bench") > 0 and bag_.any(func(q: String) -> bool: return Progress.at_edge(q) and Progress.evolve_wait(q) == ""), "lo": Tribe.forging("bench"), "doi": Data.beasts.items.keys().any(Beast.owned)}
	for k: String in first:  # hệ khác mở dần: mỗi sáng nhiều nhất một câu, nhường ngày có bài học về đường
		if o.size() < 3 and first[k] and not f.has("tip:" + k) and Tribe.day() > 3: f["tip:" + k] = true; o.append_array(K["tip_" + k]); break
	if o.is_empty() or lap and o.size() == nen: o.append_array(_goi_talk())  # nhường chuyện và bài học; câu lặp lại vì đang kẹt thì không tính
	return o

func _goi_talk() -> Array:  # gợi ý nâng Kho, sửa bàn (B4.5); cũng hiện lúc thua trùm rồi chuẩn bị thêm
	var q := Tribe.goi()
	if q == "": return []
	Tribe.goi_note(q); return Data.turtle.talk[q].duplicate()

func leave() -> void:  # xuống đất
	if _busy or cyc.phase not in [DayCycle.P.MORNING, DayCycle.P.DAY]: return
	if cyc.phase == DayCycle.P.MORNING and Tribe.on("swap") and Tribe.hunters().size() > 1 and not Tribe.d().has("hunter"):  # lần đầu được đổi người thì hỏi, về sau giữ lựa chọn cũ
		player.global_position = BACK + spot("inn", Vector3(0, 0, 5.8)); _leave_ok = false; ask_hunter.emit()
		return
	if cyc.phase == DayCycle.P.MORNING and Tribe.needs_route() and Tribe.d().route == "":
		player.global_position = BACK + spot("inn", Vector3(0, 0, 5.8)); _leave_ok = false; ask_route.emit()
		return
	if not Late.full: _leave_ok = false; WaitScreen.hold(get_tree(), leave); return  # mạng chậm: chờ nốt gói thứ hai rồi mới xuống
	_busy = true; Audio.sfx("nem_vut", 0.6)
	fade_request.emit(func() -> void:
		Late.flush()
		var new_day := cyc.phase == DayCycle.P.MORNING
		if cyc.phase == DayCycle.P.NIGHT or not new_day and hunt == null: _busy = false; return  # hết ngày đúng lúc đang bước xuống: ở lại giữ đêm
		if new_day: _build_hunt(); Warm.models(Tribe.night_def().map(func(g: Dictionary) -> String: return g.kind))  # quái đêm nay cũng nạp luôn lúc màn hình đang đen
		at = "hunt"; zone = "hunt"; root = hunt; _doze(true); solids = _hsol; _fades = _hfade; guide.org = Vector3(8, 0, 5); guide.build()
		player.global_position = shell.tail() + Vector3(-1.0, 0, 2.9); player.combat.cancel(); player.set_mount(Tribe.mounted()); _leave_ok = true; _off = false; _off_t = 0.0; _snap_cam(); mood("day"); Audio.music("bgm_rung"); zone_changed.emit("hunt")
		if new_day: cyc.start(DayCycle.P.DAY, float(def.sec) + Beast.day_more() if float(def.sec) > 0.0 else 0.0); _warned = false; banner.emit(def.name, String((Story.rule("banner", {}) as Dictionary).get("hunt", "Gom đồ rồi về trước khi chuông reo")))
		_busy = false)

func board(carried: bool = false) -> void:  # lên rùa, cất đồ
	if _busy: return
	_busy = true
	if not carried: Audio.sfx("jingle_mo_khoa", 0.7)
	fade_request.emit(func() -> void:
		var night := cyc.phase == DayCycle.P.DUSK  # xem buổi lúc đã lên tới nơi: chuông có thể reo đúng lúc màn hình đang tối
		var n := bag_n(); at = "back"; zone = "back"; root = back; solids = _bsol; _fades = _bfade; _doze(false); guide.org = BACK; guide.build(); player.global_position = BACK + spot("inn", Vector3(0, 0, 5.0)); player.combat.cancel(); player.set_mount(false); _leave_ok = false
		if perk: perk.off()
		if player.health.dead: player.health.dead = false; player.revive(player.global_position); player.health.hp = roundi(player.health.max_hp * 0.6)
		else: player.health.heal(9999)
		if carry_heart: Tribe.d().flags[Tribe.heart_flag()] = true; carry_heart = false
		if bup and is_instance_valid(bup) and bup.get_parent() == hunt and _following(): Tribe.d().flags[Tribe.captive()] = true; bup.queue_free(); bup = null; Progress.unlock_weapons()
		if Story.has() and Tribe.flag_bup(): Tribe.d().jobs["bup"] = "tower"  # ngày chuyện: về là leo thẳng lên chòi, khỏi mở màn phân việc
		if poi: poi.on_board(carried)
		if story: _bank(); story.on_board()
		var home := _homecoming() if Story.has() else {}
		for k: String in bag: Progress.s.wallet[k] = Progress.have(k) + int(bag[k])
		if n > 0: _fly_in(n); Audio.sfx("do_tui", 0.9, 0.03)
		bag = {"wood": 0, "stone": 0}; Progress.wallet_changed.emit(); bag_changed.emit(); _show_built(); _snap_cam(); _busy = false; zone_changed.emit("back")
		if not home.is_empty(): back_home.emit(home)
		if night: begin_night()
		else:
			if Tribe.boss_due():  # Đá Tim đã về kho: từ đây tắt game không bỏ qua được trùm
				if Tribe.prep_state() == "": Tribe.set_prep("wait")
				Progress.commit()
			mood("day"); Audio.music("bgm_trai")
			if Tribe.on("villager") and not Tribe.people().is_empty() and not Tribe.d().flags.has("seen_job"): hint.emit("%s đã về làng!" % Data.buildings.villagers[Tribe.people()[-1]].name))

func _homecoming() -> Dictionary:  # đồ trong bao lúc này, và những thứ có chuyện chưa khoe
	var o := {"wood": int(bag.wood), "stone": int(bag.stone)}
	for q: Array in [["ember", "manh_am"], ["npc", "cuu_dan"], ["horn", "manh_sung"]]:
		o[q[0]] = Story.flag(q[1]) and not _brought.has(q[1])
		if o[q[0]]: _brought[q[1]] = true
	return o

func _fly_in(n: int) -> void:
	if not Story.rule("banner", {}).is_empty(): return  # ngày chuyện nói ít chữ: đồ bay vào kho là đủ thấy
	Progress.toast.emit("Cất vào kho %d món" % n + ("" if Tribe.boss_due() else ". Lưu khi sang sáng"), "crate")  # ngày thường chỉ ghi đĩa buổi sáng

func _timeout(p: int) -> void:
	match p:
		DayCycle.P.DAY:
			Audio.sfx("chuong", 1.0, 0.0); ride.act("call")
			if at == "back": begin_night(2.0); return
			cyc.start(DayCycle.P.DUSK, Beast.dusk()); shell.act("call"); shell.speed = float(Data.turtle.speed_dusk); mood("dusk"); shake(0.2); banner.emit("Hoàng hôn!", Beast.word().capitalize() + " đi rồi, chạy tới đuôi!"); Audio.music("bgm_boss")
			if Tribe.ad_ok("wait") and Tribe.day() > 1: near_spot = "wait"; spot_changed.emit("wait")
		DayCycle.P.DUSK: late("Trễ mất rồi!")

# ---------------- chuyến phụ buổi sáng (SideRun): không có Cụ, không đồ rơi, không đồng hồ; về lưng là vẫn buổi sáng ấy ----------------
signal side_over(r: Dictionary)  # {id, win, time, stars, got, best, new}
signal ask_side  # bước vào cổng đá
var trip: SideRun
func zone_wall(p: Vector3, r: float) -> void: _hz.wall(p, Vector3(r, 2.5, 0), 0.0)
func beam_len(p: Vector3, d: Vector3, l: float) -> float:  # tia sáng: chạm vách mới dừng, xuyên qua quái và người
	_q.from = p + Vector3.UP * 0.7; _q.to = _q.from + d * l; var r := get_world_3d().direct_space_state.intersect_ray(_q); return l if r.is_empty() else _q.from.distance_to(r.position)
var _hz: TurtleZones
func side_out() -> Vector3: return SideGate.out(self)
func side_enter(id: String) -> void:
	if _busy or at != "back" or cyc.phase != DayCycle.P.MORNING or not Side.on() or Side.wait(id) != "": return
	if not Late.full: WaitScreen.hold(get_tree(), side_enter.bind(id)); return
	_busy = true; Audio.sfx("rua_buoc", 0.8)
	fade_request.emit(func() -> void:
		Late.flush(); _build_side(id); at = "hunt"; zone = "side"; root = hunt; _doze(true); solids = _hsol; _fades = _hfade; guide.org = Vector3(0, 0, 6); guide.build()
		player.global_position = StoryDay._v(Side.def(id).start); player.combat.cancel(); player.set_mount(false); player.health.heal(9999); player.move_input = Vector2.ZERO; near_spot = ""; spot_changed.emit(""); pad_id = ""
		_snap_cam(); mood("day"); Audio.music("bgm_rung"); zone_changed.emit("hunt"); _busy = false)
func _build_side(id: String) -> void:
	_drop_hunt(); var q := Side.def(id); Story.side = q; Story._tam = {"flags": {}}; def = SideRun.build_def(q); goal_n = {}; _hsol = []; _special.clear(); carry_heart = false; bag = {"wood": 0, "stone": 0}; combo = 0; hazard = null; _steps_n = null
	hunt = Node3D.new(); add_child(hunt); root = hunt; solids = _hsol; terrain = null; shell = null; var b := TurtleZones.new(self, hunt); b.hunt(def); _hfade = b.fades
	_hz = b; _begin_story(b); trip = SideRun.new(); hunt.add_child(trip); trip.setup(self, id, b); story.tick(0.0, player.global_position)
func _siding(dt: float) -> void:
	var p := player.global_position
	if player.health.dead: return
	if Tribe.regen() > 0:
		_regen_t -= dt
		if _regen_t <= 0.0: _regen_t = 1.0; player.health.heal(Tribe.regen())
	if player.mount: _riding(dt, p)
	story.tick(dt, p)
	if trip: trip.tick(dt, player.global_position)
func _side_kill(e: Enemy) -> void:  # hạ quái trong chuyến phụ: đủ hình, đủ tim, không kinh nghiệm, không đồ, không tính nhiệm vụ ngày
	enemies.erase(e); vfx.burst(e.global_position + Vector3.UP * 0.5, Color("#d8c8a0"), 12, 4.5); vfx.sparks(e.global_position + Vector3.UP * 0.7, Color("#ffe08a"), 10, 8.5, 0.12); enemy_died.emit(e.kind); combo = combo + 1 if combo_t > 0.0 else 1; combo_t = 2.6
	_shake = maxf(_shake, 0.32 if e.def.get("elite", false) else 0.14); Audio.sfx("bom_no", 0.35, 0.15)
	if e.def.get("elite", false) or randf() < 0.2: drop("heart", 1, e.global_position)
func side_end(r: Dictionary) -> void:  # ra khỏi giếng, gục, hay bỏ giữa chừng: đều về cổng đá, đầy máu, buổi sáng còn nguyên
	if trip == null or _busy: return
	_busy = true; player.combat.cancel(); player.move_input = Vector2.ZERO; var id := String(r.id); var had := Side.stars(id); var was := float(Side.rec(id).get("best", 0.0))
	fade_request.emit(func() -> void:
		trip.give_back(); trip = null; Story.side = {}; Story._tam = {"flags": {}}; _drop_hunt(); at = "back"; zone = "back"; root = back; solids = _bsol; _fades = _bfade; _doze(false); guide.org = BACK; guide.build(); def = {}; combo = 0
		if player.health.dead: player.health.dead = false; player.revive(BACK + side_out())
		player.global_position = BACK + side_out(); player.health.heal(9999); player.combat.cancel(); _leave_ok = false; Stance.reset()
		if r.win: Side.record(id, r); Progress.commit()
		r["new"] = int(r.stars) & ~had; r["was"] = was; r["first"] = r.win and had & 1 == 0
		_snap_cam(); mood("morning"); Audio.music("bgm_trai"); zone_changed.emit("back"); bag_changed.emit(); _busy = false; side_over.emit(r))
func side_quit() -> void: if trip: trip.fail()

func late(why: String) -> void:  # chim cõng về, rơi 30% đồ của chuyến đó
	if _busy or at != "hunt": return
	_busy = true; near_spot = ""; spot_changed.emit(""); var had := bag.duplicate(); var n := Tribe.lose(bag); dropped += n
	for k: String in had: _drop_of[k] = int(_drop_of.get(k, 0)) + int(had[k]) - int(bag[k])
	if poi: poi.on_late()
	Tribe.d().late = int(Tribe.d().late) + 1; lost_items.emit(n, why); Services.track("late", {"day": Tribe.day(), "lost": n}); bag_changed.emit(); player.move_input = Vector2.ZERO; player.health.immune = true
	var bird := Node3D.new(); add_child(bird); var m: Node3D = Data.model("creatures", "bird_carrier").instantiate(); bird.add_child(m); Toon.apply(m); var ap := Toon.anim(m); Toon.loops(ap, ["fly"]); ap.play("fly"); m.rotation.y = PI
	var p := player.global_position; bird.global_position = p + Vector3(-7, 7, 6); Audio.sfx("chim", 0.9); player.set_physics_process(false)
	var tw := create_tween(); tw.tween_property(bird, "global_position", p + Vector3(0, 2.3, 0), 0.7).set_trans(Tween.TRANS_SINE); tw.set_parallel(true); tw.tween_property(bird, "global_position", p + Vector3(3, 9, -9), 1.0).set_delay(0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN); tw.tween_property(player, "global_position", p + Vector3(3, 6.7, -9), 1.0).set_delay(0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(func() -> void: bird.queue_free(); player.set_physics_process(true); player.health.immune = false; _busy = false; board(true))

func wait_more() -> void:  # xem quảng cáo lúc hoàng hôn: rùa đứng chờ thêm
	near_spot = ""; spot_changed.emit("")
	if cyc.phase == DayCycle.P.DUSK and at == "hunt": var s := float(Data.turtle.ads.wait); cyc.left += s; cyc.total += s; _wait_t = s
var _wait_t: float = 0.0
func pick_lost() -> void:
	for k: String in _drop_of: Progress.s.wallet[k] = Progress.have(k) + int(_drop_of[k])
	dropped = 0; _drop_of.clear(); Progress.wallet_changed.emit()

func slack(m: float) -> float:  # còn dư mấy giây nếu bắt đầu chạy về ngay bây giờ
	if cyc.phase == DayCycle.P.DAY and cyc.total <= 0.0: return INF  # ngày không giới hạn giờ: không bao giờ trễ
	var day := cyc.left if cyc.phase == DayCycle.P.DAY else 0.0; var all := day + (Beast.dusk() if cyc.phase == DayCycle.P.DAY else cyc.left); var v := Progress.move_speed() * 0.92; var t := 0.0; var gap := m
	while gap > 1.5 and t < 60.0:
		t += 0.5; gap -= (v - (float(Data.turtle.speed_dusk) if t > day else float(Data.turtle.speed_day))) * 0.5
	return all - t

func ring_bell() -> void:  # xong việc trên lưng rùa thì gọi đêm tới luôn, khỏi chờ
	Tribe.d().flags["tip:bell"] = true
	if at != "back" or _busy: return
	if cyc.phase == DayCycle.P.DAY: cyc.left = 0.01; cyc.total = maxf(cyc.total, 0.01)  # ngày không giới hạn vẫn phải hết khi gọi đêm
	elif cyc.phase == DayCycle.P.MORNING and Tribe.prepping():
		Late.flush(); Warm.models(Tribe.night_def().map(func(g: Dictionary) -> String: return g.kind))  # đánh sớm thì không qua leave(), phải nạp quái đêm ở đây
		begin_night(2.0)

# ---------------- đêm ----------------
func begin_night(wait: float = 0.0) -> void:
	_drop_hunt(); _boss_down = false; awake = false; warn_off(false); hold_t = 0.0; cine = {}
	if Tribe.boss_due():  # đêm trùm: ghi mốc khi vào đêm, tắt game là quay lại sáng cùng ngày, trùm vẫn còn
		Tribe.set_prep("fight")
		if int(Tribe.d().prep.lost) > 0: Tribe.d().prep.s = "retry"
		Progress.commit()
	arms.ready_night(); power.ready_night()
	if BossHome.want() and not (home and is_instance_valid(home)): home = BossHome.new(); back.add_child(home); home.setup(self)  # đêm trùm chương sau: thứ để quật ngã nó
	if home and is_instance_valid(home): home.refill()
	if StoryHome.silent(): arms._t["back"] = INF
	siege_lost = false; player.health.heal(9999); night_t = -2.5 - wait; waves.clear(); boss = null; near_spot = ""; spot_changed.emit("")
	for g: Dictionary in Tribe.night_def():
		for i in int(g.n): waves.append({"t": float(g.t) + i * float(g.gap), "kind": g.kind, "dir": g.dir, "i": i, "big": float(g.get("big", 1.0)), "blind": bool(g.get("blind", false)), "atk": float(g.get("atk", 0.0))})
	waves.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.t < b.t)
	cyc.start(DayCycle.P.NIGHT, 0.0 if Tribe.boss_night() else float(Data.nights.dawn) - night_t); mood("night"); Audio.music("bgm_boss"); Audio.sfx("dem_toi", 0.8); _show_built(); banner.emit("Đêm %d" % Tribe.day(), Tribe.boss_name() + " đang tới!" if Tribe.boss_night() else ("Đêm %d trong ba đêm cuối" % Tribe.siege_n() if Tribe.siege() else ("Trăng đỏ! Quái đông hơn, thưởng gấp đôi" if Tribe.event() == "moon" else String((Story.rule("banner", {}) as Dictionary).get("night", "Giữ Lều trưởng tới sáng"))))); Services.track("night_start", {"day": Tribe.day()})
	if Story.has(): _night_talk()
	elif Tribe.day() == 1: say.emit(Data.turtle.talk.e1, Callable())
	elif Tribe.boss_night(): say.emit(Data.turtle.talk["boss" if Tribe.stage() == 1 else "boss%d" % Tribe.here()], Callable())

const BUILD := {"tower": "Dựng chòi", "bench": "Dựng bàn", "fence": "Dựng rào"}
## Đích trong làng ngày chuyện (hợp đồng mục 5): ra cổng, cục lửa đang bay vào bếp, dựng chòi, đi lấy đồ còn thiếu. {} là không có gì phải chỉ.
func home_goal() -> Dictionary:
	if is_instance_valid(home) and home is BossHome and at == "back" and not _busy and cyc.phase == DayCycle.P.NIGHT: return home.goal()
	if not Story.has() or at != "back" or _busy: return {}
	if awake or get_node_or_null("dawn") != null: return {}  # sáng đã thắng đêm (cảnh sáng, màn hết bản thử): không còn việc gì để chỉ
	if home and is_instance_valid(home) and (cyc.phase == DayCycle.P.NIGHT or story != null and story.done()):
		var q := home.goal()
		if not q.is_empty(): return q
	if cyc.phase == DayCycle.P.NIGHT: return _night_goal()
	if cyc.phase not in [DayCycle.P.MORNING, DayCycle.P.DAY]: return {}
	var free: Dictionary = Story.rule("free", {})
	if free.is_empty(): return {}  # ngày không bày ô theo chuyện thì giữ luật chỉ đường cũ
	var bm: Node = get_node_or_null("beast_mood")
	if bm and bm.scene_t >= 0.0: return {"p": BACK + BeastMood.SPOT, "word": "Lửa về!", "pic": ["fire"]}
	if Tribe.prepping() and cyc.phase == DayCycle.P.MORNING: return {"p": gate_mark(String(Story.rule("hold", "S"))), "word": "Đêm tới!", "pic": ["warn"]}
	var out := {"p": exit_pos(), "word": "Đi tiếp" if story else String((Story.day().steps[0] as Dictionary).get("word", "")), "pic": ["go_village"]}
	var lit := free.values().all(func(k: Variant) -> bool: return Story.ok(String(k)))
	if not lit and (story == null or not story.done()): return out
	for id: String in free:
		if Tribe.lv(id) > 0 or not Story.ok(String(free[id])): continue
		if Tribe.affordable(id): return {"p": plot_pos(id), "word": BUILD.get(id, "Dựng nhà"), "pic": [String(Tribe.bld(id).icon)]}
		if story != null and not story.done(): return out  # còn việc ngoài kia, xong rồi mới tính chuyện thiếu đồ
		var k := String(Tribe.left(id).keys()[0])
		return {"p": exit_pos(), "word": "Cần gỗ" if k == "wood" else "Cần đá", "pic": [k]}
	if story == null or not story.done(): return out
	var auto: Dictionary = Story.rule("night_auto", {})
	if not auto.is_empty() and (String(auto.after) == "ve" or Tribe.lv(String(auto.after)) > 0) and (night_warn > 0.0 or Tribe.day() > 1):  # ngày 1 chỉ khi đang báo đêm (thẻ đã chọn xong); ngày 2, 3 về tới làng là chỉ luôn, không để khoảng trống; trời sắp tự tối: đích là cổng hở cạnh đó, không phải chuông
		var g := String(Story.rule("hold", "W"))
		return {"p": gate_mark(g), "word": "Đêm tới!", "pic": ["warn"]}
	return {}

## Chỗ đứng đợi ở một cổng. Cổng nam nằm ngay cầu thang xuống đất: đích phải lùi vào trong làng, nếu không đi theo mũi tên là lỡ chân xuống đất.
func gate_mark(g: String) -> Vector3:
	if g == "S": return exit_pos() - Vector3(-0.1, 0, 3.0)
	return BACK + ZoneBuilder.v3(gates()[g].p) * _w + Vector3(1.6 if g == "W" else -1.6, 0, 0)

## Đêm: chỉ con gần lều nhất mà chòi chưa với tới (hoặc con to), để người chơi có việc chạy tới chặn. Chòi lo phần xa.
func _night_goal() -> Dictionary:
	if (Story.rule("free", {}) as Dictionary).is_empty() or tent == null: return {}
	var best: Enemy = null; var bd := 999.0
	for e in enemies:
		if not is_instance_valid(e) or e.health.dead or e.hidden_now: continue
		var d: float = e.flat_dist(tent.global_position) - (6.0 if e is NightEnemy and (e as NightEnemy).big else 0.0) - (30.0 if e.has_meta("blind") else 0.0)
		if d < bd: bd = d; best = e
	var g := String(Story.rule("hold", "W"))
	if best == null: return {"p": gate_mark(g), "word": "Chặn ở đây!", "pic": ["warn"]}
	return {"p": best.global_position, "word": "Chặn!", "pic": ["warn"]}

## Máy quay đêm ngày chuyện: kéo về phía tây vừa đủ để thấy cổng và chòi mà hero vẫn ở trong khung.
func _night_cam(c: Vector3) -> Vector3:
	var hero := player.global_position; var gx := BACK.x - 3.0
	var x := clampf(lerpf(hero.x, gx, 0.45), hero.x - 3.6, hero.x + 3.6)
	var z := clampf(lerpf(hero.z, BACK.z + 0.8, 0.35), hero.z - 2.5, hero.z + 2.5)
	if enemies.any(func(e: Enemy) -> bool: return is_instance_valid(e) and e.has_meta("blind") and not e.health.dead): x = hero.x + 3.6  # có con ở lối phía đông: ngó sang, hero vẫn trong khung
	return Vector3(clampf(x, BACK.x - 3.5, BACK.x + 3.0), c.y, z)

var _tent_clear: bool = false
func _tent_fade() -> void:  # hero đứng khuất sau lều thì lều chấm lưới cho thấy
	if tent == null or not is_instance_valid(tent.body): return
	var d := player.global_position - tent.global_position
	var hide_ := Story.has() and at == "back" and d.z < 0.4 and d.z > -5.0 and absf(d.x) < 2.8
	if hide_ == _tent_clear: return
	_tent_clear = hide_
	for m: GeometryInstance3D in tent.body.find_children("*", "GeometryInstance3D", true, false): m.transparency = 0.65 if hide_ else 0.0

func _night_talk() -> void:  # đêm của ngày chuyện: việc đã làm được ban ngày thì lời cũng khác
	for q: Array in [["chan_cong", "night_pile"], ["cau", "night_bridge"], ["cuu_bup", "night_bup"], ["da_tang", "night_may"], ["con_non", "night_con"], ["tru_da", "night_tru"]]:
		if Story.flag(q[0]) and not Story.pic(q[1]).is_empty(): tell(q[1]); return
	tell("night")

func tell(k: String) -> void:  # một lời của chuyện hôm nay: khoảnh khắc thì chờ rảnh tay, còn lại là bong bóng hình
	if not Story.moment(k).is_empty(): moment.emit(k)
	elif not Story.pic(k).is_empty(): bubble.emit(Story.pic(k))
func speaker(who: String) -> Node3D:  # ai đang nói đứng ở đâu; phần Hành trình thêm nhân vật vào nhóm "noi:<tên>"
	var n := get_tree().get_first_node_in_group("noi:" + who) as Node3D
	if n: return n
	return {"chief": tent, "turtle": ride if at == "back" else shell}.get(who, player)

func _spawn_wave(q: Dictionary) -> void:
	var g: Dictionary = gates()[q.dir]; var p := ZoneBuilder.v3(g.p) * _w; var n := Vector3(signf(p.x), 0, 0) if absf(p.x) > 1.0 else Vector3(0, 0, 1); var side := Vector3(n.z, 0, -n.x) * ((int(q.i) % 3) - 1) * 1.3
	if Data.enemy(q.kind).get("boss", false):
		var b := NightBoss.new(); b.setup(q.kind, self, Vector3.ZERO); b.setup_gate(p + Vector3(0, 0, -0.4), n); back.add_child(b); enemies.append(b); boss = b; Audio.sfx("boss_xuat_hien")
		return
	var e := NightEnemy.new(); e.setup(q.kind, self, Vector3.ZERO); e.setup_gate(q.dir, p + side, n); back.add_child(e); enemies.append(e); e.crashed.connect(_on_post.bind(e)); Audio.sfx("canh_bao_bo", 0.4)
	if q.get("blind", false):  # ngày chuyện: lối chòi không với tới, người chơi phải ra chặn
		e.set_meta("blind", true); (e as NightEnemy).route([BACK + Vector3(4.0, 0, 0.7), BACK + Vector3(1.9, 0, -2.4)]); vfx.ring(BACK + p + side, 1.8, Color("#ff5a3a"), false, 0.8)
	if float(q.get("atk", 0.0)) > 0.0: e.def = e.def.duplicate(); e.def.attack = float(q.atk)
	if float(q.get("big", 1.0)) > 1.0:  # B4X: con to của đợt này, lì đòn và to xác hơn. Khai từng đợt trong story.json, không phải luật chung
		e.health.max_hp = roundi(e.health.max_hp * float(q.big)); e.health.hp = e.health.max_hp; e._model.scale *= 1.3

func _night(dt: float) -> void:
	night_t += dt
	if not _pile.is_empty(): _slow_pile()
	_hurry(dt)
	while not waves.is_empty() and night_t >= float(waves[0].t): _spawn_wave(waves.pop_front())
	if Tribe.tower_dps() > 0.0 and tower:
		_tower_t -= dt
		if _tower_t <= 0.0: _tower_fire()
	_spire(dt); _bronze(dt); arms.tick(dt); power.tick(dt)
	if HudGate.lite(): _no_stragglers(dt)
	if player.health.dead:
		_down_t += dt
		if _down_t > 6.0: _down_t = 0.0; player.revive(BACK + spot("guard", Vector3(0, 0, -2.6))); player.health.hp = roundi(player.health.max_hp * 0.5); player.health.changed.emit(); vfx.ring(player.global_position, 2.4, Color("#37d0c2"))
	if boss:
		return
	if waves.is_empty() and enemies.is_empty(): end_night(true)
	elif cyc.left <= 0.0 and cyc.total > 0.0:  # trời sáng: con nào còn thì bỏ chạy
		waves.clear()
		for e in enemies:
			if e is NightEnemy: e.dawn()

func _on_post(_c: Object, p: Vector3, _e: Enemy) -> void:  # con húc đêm đâm trúng cọc đá
	if home == null or not is_instance_valid(home): return
	for q: Dictionary in home.posts:
		if StoryActs._flat(q.p, p) < 2.2: home.hit_post(q, false); return

var _quiet: float = 0.0
func _hurry(dt: float) -> void:  # đêm 2, 3: dọn sạch đợt này rồi thì đợt sau tới luôn, không bắt đứng chờ. Số quái và máu giữ nguyên
	if waves.is_empty() or Tribe.day() < 2 or not Story.has() or Story.rule("dawn") == null or not enemies.is_empty(): _quiet = 0.0; return
	if night_t < 0.0: return
	_quiet += dt
	if _quiet > 1.0: night_t = maxf(night_t, float(waves[0].t) - 2.0)

var _stall: float = 0.0
var _stall_hp: int = 0
func _no_stragglers(dt: float) -> void:  # hết đợt mà con cuối kẹt ngoài góc, không ai đụng tới: đưa về cạnh lều
	if not waves.is_empty() or enemies.is_empty(): _stall = 0.0; return
	var hp := tent.health.hp
	for e in enemies:
		if is_instance_valid(e): hp += e.health.hp
	if hp != _stall_hp: _stall_hp = hp; _stall = 0.0; return
	_stall += dt
	if _stall < 8.0: return
	_stall = 0.0
	for e in enemies:
		if e is NightEnemy and not e.health.dead and not (e as NightEnemy).climbing() and e.flat_dist(tent.global_position) > 4.0:
			vfx.burst(e.global_position + Vector3.UP * 0.4, Color("#d8c8a0"), 10, 4.0); e.global_position = tent.global_position + Vector3(-2.6, 0, 2.4); e.reset_physics_interpolation(); vfx.ring(e.global_position, 2.0, Color("#ff5a3a"))

func _bronze(dt: float) -> void:  # Tháp đồng: đầu thú phun lửa, trúng nhiều con và để lại bỏng
	var f := Tribe.fire(); _fire_t -= dt
	if int(f[1]) == 0 or _fire_t > 0.0: return
	var src := BACK + Vector3(0, 2.9, 0) + (Vector3(0, 0, -1.3) if _bd.is_empty() else ZoneBuilder.v3(Beast.seat(_bid, "bronze"))); var l := enemies.filter(func(e: Enemy) -> bool: return not e.health.dead and not e.hidden_now and e.flat_dist(src) < float(Tribe.bld("bronze").range))
	if l.is_empty(): _fire_t = 0.3; return
	_fire_t = float(Tribe.bld("bronze").every); l.sort_custom(func(x: Enemy, y: Enemy) -> bool: return x.flat_dist(tent.global_position) < y.flat_dist(tent.global_position)); var c: Vector3 = l[0].global_position; Audio.sfx("ti_lua", 0.7); vfx.play("lava", c, 2.2)
	for i in 9: var a := src.lerp(c + Vector3.UP * 0.6, i / 9.0); vfx.trail(a, src.lerp(c + Vector3.UP * 0.6, (i + 1) / 9.0), Color(1.0, 0.55 + 0.04 * i, 0.15, 0.9), 0.25 + 0.10 * i)
	l.sort_custom(func(x: Enemy, y: Enemy) -> bool: return x.flat_dist(c) < y.flat_dist(c))
	for e: Enemy in l.slice(0, int(f[1])):
		if e.flat_dist(c) < 3.2: e.health.hit(float(f[0]), 1.0, 1.0, false, "fire", "skill"); vfx.ember(e.global_position + Vector3.UP * 0.6)
var _fire_t: float = 0.0
func _spire(dt: float) -> void:  # đài pha lê: sét đánh con gần nhất rồi lan
	var b := Tribe.bolt(); _bolt_t -= dt
	if int(b[1]) == 0 or _bolt_t > 0.0: return
	var src := BACK + Vector3(0, 2.6, 0) + (Vector3(0, 0, -1.3) if _bd.is_empty() else ZoneBuilder.v3(Beast.seat(_bid, "spire"))); var left := enemies.filter(func(e: Enemy) -> bool: return not e.health.dead and not e.hidden_now and e.flat_dist(src) < 9.0); var from := src
	if left.is_empty(): return
	_bolt_t = float(Tribe.bld("spire").every); Audio.sfx("da_trung_nguoi", 0.5)
	for i in int(b[1]):
		if left.is_empty(): break
		left.sort_custom(func(x: Enemy, y: Enemy) -> bool: return x.flat_dist(from) < y.flat_dist(from)); var e: Enemy = left.pop_front(); var to := e.global_position + Vector3.UP * e.mid
		for k in 5: var a := from.lerp(to, k / 5.0) + (Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.28 if k > 0 else Vector3.ZERO); var z := from.lerp(to, (k + 1) / 5.0); vfx.trail(a, z, Color(0.78, 0.55, 1.0, 0.95), 0.34); vfx.trail(a, z, Color(1, 1, 1, 0.95), 0.14)
		e.health.hit(float(b[0]), 1.0, 1.0, false, "", "skill"); vfx.impact(to, false); from = to

func _tower_fire(second: bool = false) -> void:
	var from := tower.global_position + Vector3.UP * (float(Tribe.bld("tower").deck[Tribe.works("tower") - 1]) * 0.8 * TurtleZones.grow(Tribe.works("tower")) + 1.2); var best: Enemy = null; var bd := float(Tribe.bld("tower").range) * Beast.reach_k()
	for e in enemies:
		if second and e == _tower_last and enemies.size() > 1: continue
		if not e.health.dead and not e.hidden_now and not e.has_meta("blind") and e.flat_dist(tower.global_position) < bd: bd = e.flat_dist(tower.global_position); best = e
	var p := _free_proj()
	if best == null or p == null: return
	_tower_last = best; var two := Tribe.works("tower") >= 5; shots += 1
	if Story.has(): vfx.flash(from, 0.9, Color("#ffd35a"), 0.16); vfx.sparks(from, Color("#ffe08a"), 6, 5.0, 0.09)  # ngày chuyện: thấy rõ viên đá từ chòi bay ra
	_tower_t = float(Tribe.bld("tower").every); p.from_enemy = false; p.ally = true; p.hot = Tribe.works("tower") >= 3; p.power = Tribe.tower_dps() * _tower_t * (0.5 if two else 1.0); p.fire("", "wp_fire_bomb" if p.hot else "wp_pebble", from, best.global_position + Vector3.UP * best.mid, 15.0, 0.8, best); Audio.sfx("nem_vut", 0.35)
	var man := Tribe.worker("tower")
	if folk.has(man) and is_instance_valid(folk[man].n):
		folk[man].ap.play("Throw", 0.08, 1.5); folk[man].ap.queue("Idle"); var d: Vector3 = best.global_position - folk[man].n.global_position; folk[man].n.rotation.y = atan2(d.x, d.z)
	if two and not second: _tower_fire(true)
var _tower_last: Enemy
var shots: int = 0  # số phát chòi đã bắn, để người gác trên chòi vung tay theo

func enemy_impact(p: Vector3, dmg: float, r: float) -> void:
	if at != "back": return
	for s in structs():
		if s.closest(p).distance_to(p) < r * 0.8 or Vector2(s.closest(p).x - p.x, s.closest(p).z - p.z).length() < r * 0.5: s.health.hit(dmg, 1.0, 1.0, false)

func end_night(win: bool) -> void:
	if cyc.phase != DayCycle.P.NIGHT: return
	if _boss_down and Tribe.boss_night(): win = true  # trùm đã gục, kể cả trùm cuối, thì lều sập sau đó không tính thua
	var bn := Tribe.boss_night(); cyc.start(DayCycle.P.MORNING); waves.clear(); _down_t = 0.0; Tribe.d().nights = int(Tribe.d().nights) + (1 if win else 0); Progress.s.sp = int(Progress.s.sp) + (1 if win else 0); Services.track("night_end", {"day": Tribe.day(), "win": win})
	for e in enemies.duplicate():
		if is_instance_valid(e) and not e.health.dead:
			if e is NightEnemy and not win: e.dawn()
			else: enemies.erase(e); e.queue_free()
	boss = null
	for t in _tele: t.stop()
	if player.health.dead: player.revive(player.global_position)
	player.health.heal(9999)
	pay = Progress.night_pay() if win else {}
	if win and Tribe.event() == "moon":  # đêm trăng đỏ: thưởng gấp đôi, thêm Ngọc và một món trang bị
		var e := Tribe.ev(); var more := {"gold": roundi(int(pay.gold) * (float(e.gold) - 1.0)), "gem": int(e.gem)}; Progress.reward(more); Progress.loot_gear(2)
		for k: String in more: pay[k] = int(pay.get(k, 0)) + int(more[k])
	if win and bn:
		pay["gem"] = int(pay.get("gem", 0)) + int(Data.shop.earn.boss_gem); Progress.reward({"gem": int(Data.shop.earn.boss_gem)}); Tribe.won(); Tribe.d()["won_gift"] = Progress.loot_weapon(); Audio.sfx("jingle_thang")
		Tribe.set_prep("won"); Progress.commit(); chapter_done.emit()
		return
	if not win and Tribe.siege(): Tribe.siege_back(); siege_lost = true; bn = false  # ba đêm liền ở Đất Xanh: sập lều thì làng vẫn nguyên, giữ lại từ đêm đầu
	elif not win and not bn: Tribe.wreck()
	elif not win: Tribe.set_prep("lost"); Tribe.d().prep.lost += 1; Progress.commit()
	warn_off(); _show_built(); Audio.sfx("jingle_thang" if win else "jingle_thua"); mood("morning"); night_done.emit(win, bn)

var siege_lost: bool = false
var _boss_down: bool = false  # trùm đêm nay đã gục, đang chờ 2,6 giây mới kết đêm
func retry_boss() -> void:  # thua đêm trùm: đánh lại đúng đêm đó, làng giữ nguyên
	tent.health.dead = false; tent.health.hp = tent.health.max_hp; tent.health.changed.emit(); _clear_enemies()
	if _built.has("fence"): _built.fence.key = "x"
	player.global_position = BACK + spot("guard", Vector3(0, 0, -2.6)); begin_night()

func prepare() -> void:  # thua trùm, chọn chuẩn bị thêm: về sáng cùng ngày, không sang ngày, không trao gì thêm
	if Tribe.prep_state() != "lost": return
	Tribe.set_prep("prep"); Tribe.d().prep.n = int(Tribe.d().prep.n) + 1; _clear_enemies(); morning(true)
	player.global_position = BACK + spot("mid", Vector3(0, 0, 2.2)); player.combat.cancel(); _snap_cam(true)

func _clear_enemies() -> void:
	for e in enemies:
		if is_instance_valid(e): e.queue_free()
	enemies.clear()
	for p in _proj: p.stop()
	for t in _tele: t.stop()

func _drop_hunt() -> void:
	_clear_enemies(); _clusters.clear(); _nodes.clear(); _wk = {}; poi = null
	for p in _pick: p.active = false; p.visible = false
	if hunt:
		if bup and is_instance_valid(bup) and bup.get_parent() == hunt: bup = null
		crew.clear(); work.clear(); hunt.queue_free(); hunt = null; shell = null; _hfade = []; story = null; terrain = null

# ---------------- vòng lặp ----------------
func _physics_process(dt: float) -> void:
	if player == null: return
	if hold_t > 0.0:  # tw chạy trước hero trong cùng nhịp (cha trước con): xoá cần ở đây là hero đứng yên
		hold_t = maxf(0.0, hold_t - dt) if at == "back" and cyc.phase != DayCycle.P.NIGHT else 0.0; player.move_input = Vector2.ZERO
	_full_t = maxf(0.0, _full_t - dt); combo_t = maxf(0.0, combo_t - dt)
	if shell: shell.position.z -= shell.speed * dt
	if shell and story: _turtle_stop()
	_clock += dt
	if _fighting(): _fight_t = 1.0
	else: _fight_t = maxf(0.0, _fight_t - dt)
	if _busy: return
	_tick += 1; _crew(dt)
	if _wait_t > 0.0 and shell and cyc.phase == DayCycle.P.DUSK: _wait_t -= dt; shell.speed = 0.0 if _wait_t > 0.0 else float(Data.turtle.speed_dusk)
	if trip and at == "hunt": _siding(dt)
	elif at == "hunt": _hunting(dt); _glint()
	else: _on_back(dt)
	if _tick % 6 == 0: _fade_blockers()

func _hunting(dt: float) -> void:
	var p := player.global_position; var c := shell.mid(); var h := shell.half(); var o := Vector2((p.x - c.x) / h.x, (p.z - c.z) / h.y)
	if o.length() < 1.0:  # không ai chui qua người rùa
		var e := o.normalized() if o.length() > 0.01 else Vector2(0, 1); player.global_position = Vector3(c.x + e.x * h.x, 0, c.z + e.y * h.y)
	shell.fade(p.z < c.z + 2.0 and p.z > c.z - (24.0 if _bd.is_empty() else h.y + 11.0) and absf(p.x - c.x) < h.x + 1.0)
	var t := shell.tail(); var d := Vector2(p.x - t.x, p.z - t.z).length()
	if player.health.dead: return
	_off_t += dt
	if _bd.has("lift") and _off and not _lifting:  # chạm vòi Ma Mút hay cổ Rồng: được nhấc lên lưng
		var hd := head_pos()
		if Vector2(p.x - hd.x, p.z - hd.z).length() < 2.5: _lift(hd); return
	var wide := Story.has() and String(Story.rule("travel", "")) == "rest"  # chân cầu thang rộng rãi: chạm là lên, đụng vào nửa sau của Cụ cũng lên
	if d > 5.0 or _off_t > 4.0 and not wide: _off = true  # vừa xuống mà đi ngang đuôi rùa thì không bị kéo lên lại, trừ khi chạm hẳn vào đuôi; ngày chuyện thì phải thật sự rời chân cầu thang, đứng ngắm không bị kéo ngược lên
	if d < ((3.4 if wide else 2.3) if _off else 1.2) or (_off and absf(p.x - t.x) < (3.4 if wide else 1.5) and p.z < t.z + 0.5 and p.z > c.z) or (wide and _off and o.length() < 1.04 and p.z > c.z and absf(p.x - t.x) < h.x * 0.55 and player.move_input.y < -0.85): board(); return  # đi thẳng vào đuôi Cụ mới tính, đi sượt thì không
	if cyc.phase == DayCycle.P.DAY and cyc.rest() < 12.0 and not _warned: _warned = true; hint.emit("Sắp hoàng hôn rồi!"); Audio.sfx("chuong", 0.35, 0.0)
	_packs(dt, p); _riding(dt, p)
	if Tribe.regen() > 0:
		_regen_t -= dt
		if _regen_t <= 0.0: _regen_t = 1.0; player.health.heal(Tribe.regen())
	_work(dt, p)
	_specials(p)
	if poi: poi.tick(dt, p)
	if story: story.tick(dt, p)
	if bup and is_instance_valid(bup) and bup.get_parent() == hunt: _bup_follow(dt)

var bup_busy: float = 0.0  # Bụp đang làm động tác riêng (ném, mừng): bước chạy theo không đè lên
var _lifting: bool = false
func head_pos() -> Vector3: return shell.global_position - Vector3(0, 0, (float(_bd.front) + 1.0) * shell.scale.x)  # chỗ đầu vòi hoặc mõm chạm đất
func _lift(hd: Vector3) -> void:
	_lifting = true; _busy = true; player.combat.cancel(); player.move_input = Vector2.ZERO; player.health.immune = true; player.set_physics_process(false); shell.act("call"); vfx.ring(player.global_position, 2.0, Color("#ffd35a")); Audio.sfx("nem_vut", 0.7)
	var top := shell.global_position + Vector3(0, float(_bd.top) * shell.scale.x + 0.5, 0); var from := player.global_position; var mid := hd.lerp(top, 0.35) + Vector3.UP * 7.0
	var tw := create_tween(); tw.tween_method(func(k: float) -> void: player.global_position = from.lerp(mid, k).lerp(mid.lerp(top, k), k), 0.0, 1.0, 0.85).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func() -> void: player.set_physics_process(true); player.health.immune = false; _lifting = false; _busy = false; board())
var perk: MountPerk
func _riding(dt: float, p: Vector3) -> void:  # thú húc: chạy trúng là văng
	if perk == null: perk = MountPerk.new(self)
	for k: int in _ram.keys():
		_ram[k] = float(_ram[k]) - dt
		if float(_ram[k]) <= 0.0: _ram.erase(k)
	perk.step(dt, p)
	if player.mount == null or player.velocity.length() < 2.4: return
	for e in enemies_in(p, Progress.mount_stat("reach")):
		if _ram.has(e.get_instance_id()) or e.hidden_now: continue
		_ram[e.get_instance_id()] = Progress.mount_stat("cd"); perk.ram(e, p); shake(0.08); Audio.sfx("bom_no", 0.3, 0.2); Audio.buzz(15)

const SWING := 0.16  # giây từ lúc vung tới lúc lưỡi chạm
var _wk: Dictionary = {}  # cây hoặc tảng đá đang chặt
func _work(dt: float, p: Vector3) -> void:  # đứng cạnh là tự chặt: mỗi lúc một chỗ, vung rồi mới trúng
	var near := func(n: Dictionary) -> float: return Vector2(p.x - n.p.x, p.z - n.p.z).length()
	if not _wk.is_empty() and (int(_wk.left) <= 0 or near.call(_wk) > 2.1): _wk.w = -1.0; _wk = {}
	if _wk.is_empty():
		var bd := 1.9
		for n in _nodes:
			if int(n.left) > 0 and near.call(n) < bd: bd = near.call(n); _wk = n
		if _wk.is_empty(): return
	_wk.t = maxf(0.0, float(_wk.t) - dt)
	if float(_wk.w) >= 0.0:
		_wk.w = float(_wk.w) - dt
		if float(_wk.w) < 0.0: _chop(_wk)
	elif float(_wk.t) <= 0.0 and can_gain(_wk.kind): _wk.t = Progress.pace("chop"); _wk.w = SWING; player.work(_wk.kind, _wk.p)

func _chop(n: Dictionary) -> void:  # một nhát trúng: mỗi nhát văng ra một món, nhát cuối cây đổ hay đá vỡ mới ra hết phần còn lại
	n.left = int(n.left) - 1; n.w = -1.0; var last := int(n.left) <= 0; var give := int(n.amount) if last else mini(1, int(n.amount)); n.amount = int(n.amount) - give; var from := player.global_position; var wood: bool = n.kind == "wood"; var d: Vector3 = n.p - from; d.y = 0.0; d = d.normalized() if d.length() > 0.05 else Vector3.FORWARD
	(n.n as Harvest).hit(from, int(n.left), int(n.hits)); shake(0.05); Audio.buzz(12); Audio.sfx("chat_go" if wood else "dap_da", 0.9)
	if not last: drop(n.kind, give, n.p - d * 0.3); return
	give += Tribe.mine_more(); _unblock(n.p); Audio.sfx("do_go" if wood else "vo_da", 0.9)
	if not wood: _spill(n.kind, give, n.p, Vector3.ZERO); return
	var tw := (n.n as Node).create_tween(); tw.tween_interval(Harvest.FALL); tw.tween_callback(_spill.bind(n.kind, give, n.p, d * float(n.n.scale.x)))

func _spill(kind: String, n: int, p: Vector3, along: Vector3) -> void:  # gỗ bật ra dọc thân cây vừa đổ, đá bật ra quanh chỗ vỡ
	for i in n: drop(kind, 1, inside(p + along * (0.7 + minf(2.0, n * 0.4) * (i + 0.5) / n)), 5.0 if n <= 3 else 0.0)  # cây nhỏ: đứng yên cũng hút đủ, khỏi phải bước tới từng khúc

func _unblock(p: Vector3) -> void:  # đồ đã lấy hết thì gỡ luôn khối chặn vô hình của nó, để đi, ném và tìm đường xuyên qua được
	for i in range(_hsol.size() - 1, -1, -1):
		if _hsol[i][1].z == 0.0 and Vector2(_hsol[i][0].x - p.x, _hsol[i][0].z - p.z).length() < 0.05: _hsol.remove_at(i)
	for c in hunt.get_children():
		if c is StaticBody3D and Vector2(c.position.x - p.x, c.position.z - p.z).length() < 0.05: c.queue_free()
	var ch := hunt.get_node_or_null("chung")
	if ch:
		for c: Node3D in ch.get_children():
			if Vector2(c.position.x - p.x, c.position.z - p.z).length() < 0.05: c.queue_free()
	if at == "hunt": guide.open(p)

func _packs(dt: float, p: Vector3) -> void:  # quái kéo tới theo tốp để lúc nào cũng có cái đánh; giữa ngày có con đầu đàn
	if cyc.phase != DayCycle.P.DAY or story and not (Story.late() and story.calm()): return  # ngày có chuyện: đạo diễn là chuyện, không chen tốp quái hay đầu đàn
	var near := 0
	for e in enemies:
		if not e.health.dead and e.flat_dist(p) < 15.0: near += 1
	_pack_t -= dt
	if _pack_t <= 0.0 and near < int(Data.turtle.pace.pack_near) and cyc.left > 8.0:
		var o := _spot_near(p); _pack_t = 1.5
		if o != Vector3.INF:
			var ps: Array = Tribe.land(Tribe.here()).packs if Tribe.stage() >= 2 else Data.turtle.packs; _pack_t = float(Data.turtle.pace.pack_every); var list: Array = ps[mini(randi_range(maxi(0, mini(Tribe.day(), 5) - 3), mini(Tribe.day(), 5) - 1), ps.size() - 1)] if Tribe.stage() == 1 else ps[randi() % mini(ps.size(), 1 + Tribe.c())]
			for i in list.size(): _come(list[i], o + Vector3((i % 2) * 1.3, 0, (i / 2) * 1.3))
	var al: Dictionary = Data.turtle.alpha
	if not _alpha and Tribe.day() >= int(al.from) and _cage == null and cyc.left < cyc.total * (1.0 - float(al.at)) and cyc.left > 15.0:
		var o := _spot_near(p)
		if o != Vector3.INF: _alpha = true; _come(al.kind, o); banner.emit("Lợn đầu đàn!", "Hạ nó để lấy nhiều gỗ đá"); Audio.sfx("canh_bao_bo"); shake(0.15)
func _come(kind: String, p: Vector3) -> void:
	var e := spawn(kind, inside(p)); e.home = player.global_position; vfx.burst(e.global_position, Color("#d8c8a0"), 8, 3.5); e.alert()
func _spot_near(p: Vector3) -> Vector3:  # ngoài khung hình, tới được hero, không trong người rùa
	var c := shell.mid(); var h := shell.half()
	for i in 14:
		var a := randf() * TAU; var q := p + Vector3(cos(a), 0, sin(a)) * randf_range(8.5, 12.0)
		if q.x < -27 or q.x > 43 or q.z < -27 or q.z > 28 or sees(q) or Vector2((q.x - c.x) / (h.x + 1.5), (q.z - c.z) / (h.y + 1.5)).length() < 1.0 or not clear_line(p, q) or terrain and terrain.inside(q, 1.0): continue
		return q
	return Vector3.INF

func nearest_node(kind: String, p: Vector3) -> Dictionary:
	var bp := {}; var bd := 1e9
	for n in _nodes:
		if int(n.left) > 0 and (kind == "any" or n.kind == kind):
			var d := p.distance_to(n.p) - float(n.amount) * 0.8  # đống to đáng đi xa hơn
			if d < bd: bd = d; bp = {"p": n.p}
	return bp

func _specials(p: Vector3) -> void:
	for k: String in _special.keys():
		var n: Node3D = _special[k]
		var far := Vector2(p.x - n.position.x, p.z - n.position.z).length()
		if k == "trader":  # mỗi lần tới gần chỉ mở một lần, đi xa rồi quay lại mới mở nữa
			if far > 4.5: _met_trader = false
			elif far < 2.3 and not _met_trader and player.move_input.length() < 0.9 or far < 1.5 and not _met_trader: _met_trader = true; count("trader", "trader", 1); trader_found.emit()
			continue
		if far > 2.0: continue
		if k == "nest":
			if _full_t <= 0.0: _full_t = 5.0; nest_found.emit()
			continue
		_special.erase(k); vfx.ring(n.position, 2.4, Color("#37d0c2") if k == "heart" else Color("#E4B15B"))
		if k == "heart":
			Audio.sfx("jingle_mo_khoa"); drop("heart_stone", 1, n.position, 30.0); n.visible = false; _unblock(n.position); Progress.toast.emit("Tìm thấy Đá Tim! Mang về lều giữ cho chắc", "gem")
		else:
			for c in n.find_children("*", "Node3D", true, false):
				if String(c.name).to_lower().contains("lid"): _lid_open(c)
			if k == "chest" and Tribe.kind_of(String(Tribe.d().route)) == "R":  # rương của lối R: đồ vào ô đã ghi trên thẻ, không gỗ đá, không vũ khí, không Lõi
				for id: String in Progress.route_pay("R"): drop(id, 1, n.position, 30.0)
				count("chest", "chest", 1); Audio.sfx("jingle_mo_khoa", 0.8); continue
			for id: String in Data.turtle.chest:
				for i in int(Data.turtle.chest[id]): drop(id, 1, n.position, 6.0)
			if k == "chest" and story and String(story.now().get("type", "")) == "gather":  # ngày chuyện, đang gom gỗ: rương của gò đá có thêm gỗ
				for i in StoryDay.CHEST_WOOD: drop("wood", 1, n.position, 6.0)
			if k == "ruin":  # rương cổ: trang bị, Vỏ Sò và Ngọc
				var e := Tribe.ev(); _loot(n.position, 2, false); count("ruin", "ruin", 1); Audio.sfx("jingle_mo_khoa", 0.8); var pr := {"gold": int(e.gold), "gem": int(e.gem)}
				Progress.reward(pr); Progress.toast.emit("Rương cổ: +%d Vỏ Sò, +%d Ngọc" % [int(e.gold), int(e.gem)], "ev_ruin"); continue
			_loot(n.position, 1); count("chest", "chest", 1); Audio.sfx("jingle_mo_khoa", 0.8); Progress.reward({"gold": int(Data.shop.earn.chest)}); Progress.toast.emit("Mở rương: +12 gỗ, +12 đá, +%d Vỏ Sò" % int(Data.shop.earn.chest), "chest")

var _met_trader: bool = false
func _following() -> bool: return not is_instance_valid(_cage)
func _bup_follow(dt: float) -> void:
	var to := player.global_position - bup.global_position; to.y = 0; bup_busy = maxf(0.0, bup_busy - dt)
	if not _following():
		bup.rotation.y = lerp_angle(bup.rotation.y, atan2(to.x, to.z), 0.1)
		if not Story.has() and to.length() < 2.6 and (guide as TurtleGuide)._alive(Tribe.guard()) == null:
			vfx.burst(_cage.global_position + Vector3.UP, Color("#9a6a40"), 24, 6.0); Audio.sfx("bom_no", 0.6); _unblock(_cage.position); _cage.queue_free(); _cage = null; count("rescue", Tribe.captive(), 1); _bup_ap.play("Celebrate")
			if not Story.late(): say.emit(Data.turtle.talk["rescue" if Tribe.captive() == "bup" else "rescue_" + Tribe.captive()], Callable())
		return
	if bup_busy > 0.0: return
	if to.length() > 14.0: bup.global_position = player.global_position + Vector3(1.0, 0, 3.0)
	if to.length() > 1.9:
		bup.global_position += to.normalized() * minf((7.5 if to.length() > 4.0 else 4.6) * dt, to.length() - 1.8); bup.rotation.y = lerp_angle(bup.rotation.y, atan2(to.x, to.z), 1.0 - exp(-10.0 * dt))
		if _bup_ap.current_animation != "Run": _bup_ap.play("Run", 0.12)
	elif _bup_ap.current_animation != "Idle": _bup_ap.play("Idle", 0.2)

func _on_back(dt: float) -> void:
	if _bid != Beast.id() and cyc.phase == DayCycle.P.MORNING and not _busy: _move_in(); _allies(); _settle(); return  # gói dữ liệu thứ hai vừa về: chuyển sang con đã lưu
	if cyc.phase == DayCycle.P.NIGHT: pad_id = ""; _night(dt); return
	if Late.full and not _met and cyc.phase == DayCycle.P.MORNING and Beast.pending() != "": _met = true; meet_beast.emit(Beast.pending()); return
	if cyc.phase == DayCycle.P.DUSK: begin_night(); return  # đang ở trên lưng thì hoàng hôn là vào đêm luôn
	_unstick(dt); var p := player.global_position - BACK; var e := p.distance_to(exit_l())
	if e > 2.6: _leave_ok = true
	if _leave_ok and e < 1.5: leave(); return
	var near := ""
	if p.distance_to(bell_l) < 2.2 and (cyc.phase == DayCycle.P.DAY or cyc.phase == DayCycle.P.MORNING and Tribe.prepping()): near = "bell"
	else:
		var bd := 1.9
		if Tribe.on("evolve") and Tribe.works("bench") > 0 and p.distance_to(plot_pos("bench") - BACK) < bd: bd = p.distance_to(plot_pos("bench") - BACK); near = "evolve"
		for k: String in (folk if Tribe.on("villager") else {}):
			var fp: Vector3 = folk[k].n.position; var fd := p.distance_to(Vector3(fp.x, 0, fp.z))
			if fd < bd and (k != "roc" or Tribe.on("swap")): bd = fd; near = "villager"; near_who = k
	if near != near_spot or near == "villager" and near_who != _who: near_spot = near; _who = near_who; spot_changed.emit(near)
	_give(dt, p); _hammer(dt, p)

var _met: bool = false
func _give(dt: float, p: Vector3) -> void:  # đứng trong ô nửa giây thì gỗ, đá tự bay vào từng món
	var on: Dictionary = {}; lock_id = ""
	for q in _plots:
		if Tribe.locked(q.id) and q.ring.visible and maxf(absf(p.x - stand(q).x), absf(p.z - stand(q).z)) < PAD + 0.5: lock_id = q.id
		if Tribe.shown(q.id) and not Tribe.full(q.id) and (maxf(absf(p.x - stand(q).x), absf(p.z - stand(q).z)) < PAD + 0.1 or q.id == _aside): on = q
	pad_id = on.get("id", ""); _pads(dt, p)
	if on.is_empty(): _in_t = 0.0; return
	_in_t += dt; _give_t -= dt
	if _in_t < 0.5 or _give_t > 0.0: return
	_give_t = Progress.pace("give") * (0.4 if _in_t > 1.3 else 1.0); var id: String = on.id; var was := Tribe.broken(id)
	if Tribe.can_give(id) != "" and not Tribe.forging(id): on.site.start(on)
	var r := Tribe.give(id)
	if r == "":
		if _full_t <= 0.0:
			_full_t = 4.0; var o: Array[String] = []; var l := Tribe.left(id)
			for k: String in l: o.append("%d %s" % [int(l[k]), String(Data.RES_NAME[k]).to_lower()])
			hint.emit("Còn thiếu %s" % " và ".join(o))
		return
	ham = on; _ham_t = 0.4
	if r == "forged": _forged(on); return
	if r != "done": carry.fly(r, BACK + stand(on) + Vector3.UP * 0.1); _repad(); _site(on); Audio.note("gop_go" if r == "wood" else "gop_da", int(on.site.goal * 10.0), 0.85, 62); return
	_in_t = -0.8; _aside = ""; on.site.finish(_raised.bind(on, was)); _show_built(); guide.build(); show_main(id, false)
	if (Story.rule("free", {}) as Dictionary).has(id): Story.mark("dung_" + id)  # việc của chuyện: đã dựng, để tổng kết đêm kể lại
	if not loose(player.global_position): player.global_position = clear_spot(on)  # nhà vừa mọc chắn mất lối: đưa hero ra chỗ trống gần nhất đi được về giữa làng
	Services.track("build", {"id": id, "lv": Tribe.lv(id)}); Tasks.add("build", 1)

const BEAT := 0.36  # giây mỗi nhát búa
var ham: Dictionary = {}     # ô mà hero đang cầm búa gõ
var _ham_t: float = 0.0      # vừa bỏ đồ vào thì còn gõ thêm chừng này giây
var _beat: float = 0.0
var _bang: float = -1.0      # giây tới lúc búa chạm
var _aside: String = ""      # ô đất trống: hero đã bước ra mép để dựng, vẫn tính là đứng trong ô cho tới khi đi chỗ khác
func _hammer(dt: float, p: Vector3) -> void:  # góp đồ xây, nâng, sửa hay rèn: hero cầm búa gõ tới khi xong
	_ham_t -= dt; _beat -= dt
	if _bang >= 0.0:
		_bang -= dt
		if _bang < 0.0: var c := player.hand_pos(); vfx.burst(c, Color("#d9b98a"), 5, 2.6); vfx.sparks(c, Color("#ffe08a"), 6, 5.0, 0.07); Audio.sfx("bua", 0.85, 0.05); Audio.buzz(10); shake(0.04)
	if player.move_input.length() > 0.1 or (_aside != "" and (_built.is_empty() or p.distance_to(plot_pos(_aside) - BACK) > 3.4)): _aside = ""; return
	if ham.is_empty(): return
	var s: Site = ham.site; var id: String = ham.id; var lp: Vector3 = ham.lp; var r := float(Tribe.bld(id).col)
	if _ham_t <= 0.0 and not (s.live and (s.then.is_valid() or s.cur < s.goal)): ham = {}; return
	if id != "fence" and s.live and Tribe.lv(id) == 0 and stand(ham) == lp and (p.distance_to(lp) < r + 0.68 or _aside == id and p.distance_to(_aside_p) > 0.06):
		if _aside != id: _aside = id; _aside_p = clear_spot(ham) - BACK
		player.global_position = BACK + p.move_toward(_aside_p, 7.0 * dt)
	if maxf(absf(p.x - stand(ham).x), absf(p.z - stand(ham).z)) > PAD + 0.15 and (id == "fence" or p.distance_to(lp) > r + 1.6): return
	if _beat > 0.0: return
	var aim := lp
	if id == "fence":  # quay ra đoạn rào gần nhất
		var bd := 1e9
		for f: Array in s._spots:
			if p.distance_to(f[0]) < bd: bd = p.distance_to(f[0]); aim = f[0]
	_beat = BEAT; _bang = SWING; player.work("build", BACK + aim)

## Chống kẹt (28/12/2026): chỗ đứng dựng nhà phải còn lối về giữa làng khi nhà đã mọc lên.
var _aside_p: Vector3        # chỗ đứng dựng nhà, tính theo gốc lưng
var _stuck: float = 0.0      # giây đẩy cần mà không nhích được
var _was: Vector3
func _mid() -> Vector3: return BACK + spot("mid", Vector3(0, 0, 2.2))
func loose(p: Vector3) -> bool:  # từ đây đi bộ về giữa làng được không
	var c := guide._cell(p)
	for i in range(-1, 2):
		for j in range(-1, 2):
			if _way(c + Vector2i(i, j)): return true
	return false
func _way(c: Vector2i) -> bool:  # tìm từ phía ô cần xét: hốc kín nhỏ thì dừng ngay, không quét cả lưng
	if not guide._grid.is_in_boundsv(c) or guide._grid.is_point_solid(c): return false
	var m: Array = guide._frees(guide._cell(_mid())); return not m.is_empty() and not guide._grid.get_id_path(c, m[0]).is_empty()
func clear_spot(q: Dictionary) -> Vector3:  # chỗ trống sát nhà, gần hero nhất, đi được về giữa làng, không nằm trên ô xây nào để khỏi góp đồ ngoài ý
	var r := float(Tribe.bld(q.id).col) if q.id != "fence" else 0.6; var c: Vector3 = BACK + q.lp; var p := player.global_position; var l: Array = []; guide._block([c, Vector3(r * 2.0, 2.5, 0), 0.0]); var best := _mid()
	for k: float in [0.80, 1.15, 1.6]:
		for i in 20:
			var o := c + Vector3(cos(TAU * i / 20.0), 0, sin(TAU * i / 20.0)) * (r + k); var d := p.distance_to(o) + k * 0.5
			for z in _plots:
				if z.id == "fence" or not z.ring.visible and z.id != q.id: continue
				var at_: Vector3 = BACK + z.lp + (side(z) if z.id == q.id or stand(z) != z.lp else Vector3.ZERO)
				if maxf(absf(o.x - at_.x), absf(o.z - at_.z)) < PAD + 0.15: d += 6.0
			l.append([d, o])
	l.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0]); var no: Dictionary = {}  # gần trước, gặp chỗ đi được thì dừng; mỗi ô chỉ dò một lần
	for x: Array in l:
		var g := guide._cell(x[1])
		if no.has(g): continue
		if _way(g): best = x[1]; break
		no[g] = true
	guide.build(); return best
func _unstick(dt: float) -> void:  # lỡ lọt vào hốc kín vì lý do nào khác: đẩy cần một giây không nhích thì được đưa ra
	var p := player.global_position; _stuck = _stuck + dt if player.move_input.length() > 0.5 and p.distance_to(_was) < 0.4 else 0.0
	if _stuck == 0.0: _was = p
	elif _stuck > 1.0:
		_stuck = 0.0; _was = p
		if not loose(p): player.global_position = _mid(); player.reset_physics_interpolation()

func _forged(q: Dictionary) -> void:  # rèn xong: món đồ bật ra khỏi bàn, giá lần sau hiện ngay
	_in_t = -0.9; var c: Vector3 = BACK + q.lp; var id := Progress.forge()
	if id != "": drop(id, 1, c + Vector3.UP * 0.8, 30.0)
	vfx.forge(c); Audio.sfx("ren_xong", 1.0, 0.0); shake(0.14); Audio.buzz(30); _show_built(); guide.build(); Services.track("forge", {"n": Tribe.d().forged, "id": id})

func _raised(q: Dictionary, was: bool) -> void:  # nhà vừa xong: nảy lên, vòng sáng, cột tia, tên cấp mới
	var id: String = q.id; var b := Tribe.bld(id); var c: Vector3 = BACK + (q.lp if id != "fence" else Vector3(0, 0, 1.0)); var lv := Tribe.lv(id)
	vfx.ring(c, 2.6 if id != "fence" else 7.5, Color("#ffd35a")); vfx.ring(c, 1.6, Color.WHITE, false, 0.3); vfx.burst(c + Vector3.UP, Color("#ffd35a"), 14 + lv * 4, 6.5); vfx.burst(c + Vector3.UP * 0.3, Color("#e8dcc4"), 12, 4.0); Audio.sfx("xay_xong", 1.0, 0.0); shake(0.16 + lv * 0.04); Audio.buzz(45)
	for i in 10 + lv * 4:
		var a := TAU * i / (10 + lv * 4); vfx.line(c + Vector3(cos(a) * 1.3, randf_range(0.0, 0.8), sin(a) * 1.3), Vector3.UP * randf_range(5.0, 9.0), 1.1, 0.12, randf_range(0.35, 0.65), Color("#ffe08a") if i % 3 else Color("#7ff0e4"))
	var ms: Array = [_built[id].main] if _built.get(id, {}).get("main") else []
	for f in fences:
		if id == "fence" and is_instance_valid(f) and f.body: ms.append(f.body)
	for m: Node3D in ms:
		var s := m.scale; m.scale = s * Vector3(1.22, 0.70, 1.22); var tw := create_tween(); tw.tween_property(m, "scale", s * Vector3(0.90, 1.18, 0.90), 0.12).set_trans(Tween.TRANS_SINE); tw.tween_property(m, "scale", s, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if id == "pen" and not was: Progress.new_mounts()  # chuồng lên cấp thì nhận thú ngay, không đợi sáng mai
	if id == "bench" and not was and lv > 1: Progress.give_core(1)  # bàn chế tạo lên cấp thì làm ra một Lõi Thú
	banner.emit(("Đã sửa %s" % String(b.name).to_lower()) if was else ("%s · Cấp %d" % [b.name, lv]), String(b.desc[lv - 1]))

# ---------------- luật thay cho bản cũ ----------------
func _spread(e: Enemy) -> void:  # nội tại Ống thổi: con dính độc chết thì độc lây sang con bên
	if not e.health.venom or not Progress.s.equipped.has("blow"): return
	var g := enemies_in(e.global_position, float(Data.weapon("blow").passive.r))
	for o in g: o.health.status.apply("poison", Progress.weapon_mult("blow"))
	if not g.is_empty(): vfx.toxic(e.global_position, 1.4)
func on_enemy_died(e: Enemy) -> void:
	_spread(e)
	if trip: _side_kill(e); return
	enemies.erase(e); Progress.s.stats.kills += 1; vfx.burst(e.global_position + Vector3.UP * 0.5, Color("#d8c8a0"), 12, 4.5); enemy_died.emit(e.kind); count("kill", e.kind, 1); combo = combo + 1 if combo_t > 0.0 else 1; combo_t = 2.6; Tasks.add("combo", combo, true); vfx.sparks(e.global_position + Vector3.UP * 0.7, Color("#ffe08a"), 10, 8.5, 0.12); var rung := 0.07 if not e.def.get("elite", false) else 0.3
	if B4x.on("juice"): _shake = maxf(_shake, rung)  # lượt mới: hạ cả bầy thì rung một nhịp gọn, không cộng dồn
	else: shake(rung)
	if poi and poi.on_died(e):  # đầu đàn lớn của lối A: chỉ 2 Lõi và kinh nghiệm, không qua _loot và bảng đồ rơi
		for id: String in Progress.route_pay("A"): drop(id, 1, e.global_position, 30.0)
		drop("xp", int(Data.turtle.tables[e.kind].xp), e.global_position); return
	match e.kind:
		"boar_alpha": _loot(e.global_position, 1)
		"stone_rhino", "beetle_queen", "raptor_chief", "basalt_king": _loot(e.global_position, 2)
		_:
			if e == boss: _loot(e.global_position, 3)
			elif randf() < float(Data.gear.kill_p): _loot(e.global_position, 1, false)
	var t: Dictionary = Data.turtle.tables[e.kind]; drop("xp", int(t.xp), e.global_position)
	if at == "hunt":  # quái đêm chỉ cho kinh nghiệm
		for k: String in ["wood", "stone"]:
			for i in int(t.get(k, 0)): drop(k, 1, e.global_position)
	drop("gold", int(t.get("gold", 0)), e.global_position, 0.0 if at == "hunt" else 40.0)
	if randf() < float(Data.turtle.heart_p) or e.def.get("elite", false): drop("heart", 1, e.global_position)
	if e == boss: _boss_down = true; Audio.sfx("boss_ha"); shake(0.5); _slow_kill(); boss = null; waves.clear(); get_tree().create_timer(2.6, false).timeout.connect(func() -> void: end_night(true))

func _slow_kill() -> void:  # chỉ khi hạ trùm: chậm lại một nhịp rồi nhanh dần về bình thường. Quái thường không quay chậm
	Engine.time_scale = 0.22; var t := create_tween().set_ignore_time_scale().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS); t.tween_interval(0.8); t.tween_method(func(k: float) -> void: Engine.time_scale = k, 0.22, 1.0, 0.5)
func _exit_tree() -> void: Engine.time_scale = 1.0

func _loot(p: Vector3, least: int, wp: bool = true) -> void:  # món được cấp ngay, hình chỉ bay về hero cho vui mắt
	for id: String in [Progress.loot_weapon() if wp else "", Progress.loot_gear(least)]:
		if id != "": drop(id, 1, p, 30.0); vfx.ring(p, 1.8, Color("#ffd35a"))

func drop(id: String, n: int, p: Vector3, reach: float = 0.0) -> void:
	for q in _pick:
		if not q.active: q.drop(id, n, p, reach); return
	if id == "xp": Progress.add_xp(n)
	else: gain(id, n)

func inside(p: Vector3) -> Vector3:
	if at == "hunt": return Vector3(clampf(p.x, -29.0, 45.0), p.y, clampf(p.z, -29.0, 45.0))
	if not _bd.is_empty(): var q := Beast.hold(_bd, p.x, p.z - BACK.z, 0.75); return Vector3(q.x, p.y, BACK.z + q.y)
	var o := Vector2(p.x / 5.9, (p.z - BACK.z) / 8.6).limit_length(_w) 
	return Vector3(o.x * 5.9, p.y, BACK.z + o.y * 8.6)

func _on_player_died() -> void:
	if trip: get_tree().create_timer(1.1, false).timeout.connect(func() -> void: if trip: trip.fail()); return
	Progress.s.stats.deaths += 1; _down_t = 0.0
	if at == "hunt": get_tree().create_timer(1.3, false).timeout.connect(func() -> void: late("Róc gục rồi!"))
	else: hint.emit("Róc gục! 6 giây nữa dậy lại, giữ lều nhé")

func respawn() -> void: pass
func brood(e: Enemy, kind_: String, p: Vector3) -> void:
	if at == "hunt": super(e, kind_, inside(p))

func _set_hunter() -> void:  # thay người đi săn, giữ nguyên cột đồ trên lưng
	if player.hero == Tribe.hunter(): return
	carry.get_parent().remove_child(carry); player.set_hero(Tribe.hunter()); player._model.add_child(carry); vfx.ring(player.global_position, 1.8, Color("#ffd35a"))
func pick_hunter(id: String) -> void:
	Tribe.d()["hunter"] = id; _set_hunter(); _place_bup(); Progress.stats_changed.emit()

# ---------------- máy quay và ánh sáng ----------------
func _night_view() -> bool: return at == "back" and cyc.phase == DayCycle.P.NIGHT
func _glimpse() -> bool: return at == "back" and _over > 0.0 and cyc.phase != DayCycle.P.NIGHT  # còn lại thì ngày hay đêm trên lưng đều một góc gần
func _cam_goal() -> Vector3:
	var c := player.global_position; c.y = 0.0; var a := deg_to_rad(_pitch)
	if _glimpse(): c = BACK + Vector3(c.x * 0.10, 0, -1.3)  # đầu ngày lướt qua cả con rùa rồi sà xuống hero
	elif at == "back": c.x *= (0.66 if _w <= 1.0 else 0.74) if _bd.is_empty() else float(_bd.cam[2])
	if story and at == "hunt" and story.look != Vector3.INF: c = story.look  # cảnh chuyện dẫn máy quay đi một nhịp
	if at == "back" and cine.has("look"): return (cine.look as Vector3) + Basis(Vector3.UP, deg_to_rad(float(cine.get("yaw", 0.0)))) * Vector3(0, sin(a), cos(a)) * _dist
	if at == "back" and night_look != Vector3.INF: c = night_look; c.y = 0.0
	elif at == "back" and cyc.phase == DayCycle.P.NIGHT and bool(Story.rule("weak_fire", false)): c = _night_cam(c)
	if _night_view() and boss and is_instance_valid(boss): c += (boss.global_position - c).limit_length(8.0) * 0.35; c.y = 0.0
	return c + Vector3(0, 0.6, -0.7) + Vector3(0, sin(a), cos(a)) * _dist
func _far() -> float:  # khoảng cách máy quay
	if cine.has("dist") and at == "back": return float(cine.dist)
	if at != "back": return 18.6 if cyc.phase != DayCycle.P.DUSK else 20.2
	if not _bd.is_empty(): return float(_bd.cam[1]) if _glimpse() else float(_bd.cam[0]) * (1.06 if boss and is_instance_valid(boss) else 1.0)
	if not _glimpse(): return (17.6 if _w <= 1.0 else 18.8) if not (boss and is_instance_valid(boss)) else 18.6 * (1.0 if _w <= 1.0 else 1.08)
	return 36.0 * (1.0 if _w <= 1.0 else 1.14)
var _dist: float = 18.6
var hold_t: float = 0.0       # còn mấy giây cảnh giữ tay: hero đứng yên, cần bị bỏ qua; tự hết, không có đường nào khoá mãi
const HOLD_MAX := 2.5
func hold(sec: float) -> void: hold_t = minf(sec, HOLD_MAX)
var cine: Dictionary = {}    # cảnh ngắn đặt máy: {look, pitch, dist}; cầm cần là thôi, trừ khi có "hold" (bên đặt tự trả)
var _over: float = 0.0  # còn mấy giây nhìn trọn con rùa lúc đầu ngày
var _pitch: float = 44.0
func _process(dt: float) -> void:
	if player == null: return
	if night_look != Vector3.INF and player.move_input.length() > 0.1: night_look = Vector3.INF  # người chơi cầm cần: trả máy quay ngay
	if not cine.is_empty() and not cine.get("hold", false) and hold_t <= 0.0 and player.move_input.length() > 0.1: cine = {}
	_over = maxf(0.0, _over - dt) if Vector2(player.velocity.x, player.velocity.z).length() < 0.5 else 0.0; _pitch = lerpf(_pitch, _tilt(), 1.0 - exp(-2.5 * dt)); _dist = lerpf(_dist, _far(), 1.0 - exp(-2.5 * dt)); player.set_rim(1.0 if _glimpse() else 0.0); cam.rotation_degrees.x = -_pitch
	cam.rotation.y = lerp_angle(cam.rotation.y, deg_to_rad(float(cine.get("yaw", 0.0))), 1.0 - exp(-2.5 * dt))
	super(dt); _govern(dt)
	if _lamp.visible: _lamp.position = player.seen() + Vector3(0, 2.7, 0.6)
	if at != "back" or _road == null: return
	var v := _travel(dt, 0.9 if cyc.phase != DayCycle.P.DAY else 0.5); ride.speed = v; _scroll += v * dt; _road.set_shader_parameter("scroll", _scroll)
	if _wake and cyc.phase == DayCycle.P.MORNING: _wake.position.z = minf(2.5, _wake.position.z + v * dt * 0.25)
	for n in _roll:
		n.position.z += v * dt
		if n.position.z > 24.0: n.position.z -= 58.0
	if _tick % 20 == 0: _gaze()
	for i in _fires.size(): _fires[i].light_energy = _fire_k * (1.0 + 0.10 * sin(Time.get_ticks_msec() * 0.011 + i * 2.0) + 0.06 * sin(Time.get_ticks_msec() * 0.027))
var _fire_k: float = 0.0
func _gaze() -> void:  # đêm Cụ Rùa ngó theo con gần đầu nhất, ngày thì ngó quanh
	var best: Enemy = null; var h := BACK + Vector3(0, 0, -12)
	for e in enemies:
		if is_instance_valid(e) and not e.health.dead and (best == null or e.flat_dist(h) < best.flat_dist(h)): best = e
	ride.gaze(best.global_position if best else BACK + Vector3(sin(Time.get_ticks_msec() * 0.00035) * 14.0, 0, -22))
func _tilt() -> float: return float(cine.pitch) if cine.has("pitch") and at == "back" else 59.0 if at != "back" else ((42.0 if _bd.is_empty() else 55.0) if _glimpse() else 57.0)  # góc cúi: càng lớn càng nhìn từ trên cao
func snap_cine() -> void:  # cắt máy: đặt thẳng vào khung đang đòi, không lướt
	_pitch = _tilt(); _dist = _far(); cam.rotation = Vector3(-deg_to_rad(_pitch), deg_to_rad(float(cine.get("yaw", 0.0))), 0); cam.position = _cam_goal()
func _snap_cam(show_turtle := false) -> void: _over = 1.2 if show_turtle else 0.0; _pitch = _tilt(); _dist = _far(); cam.rotation_degrees.x = -_pitch; cam.position = _cam_goal()

const MOODS := {  # nắng, độ sáng, màu nền, độ sáng nền, sương, góc nắng, lửa
	"morning": ["#f7e6d2", 0.76, "#aab4d0", 0.32, "#c8c79c", -40.0, 0.5], "day": ["#fbead2", 0.82, "#a8b8cc", 0.31, "#9fbf8a", -52.0, 0.0],
	"dusk": ["#f5935a", 0.88, "#b08aa8", 0.40, "#e08a5a", -24.0, 0.6], "night": ["#9db6f5", 0.60, "#5f74b0", 0.50, "#26355c", -58.0, 1.25]}
func mood(n: String) -> void:
	var m: Array = MOODS[n].duplicate(); var th: Dictionary = Data.turtle.themes.get(def.get("theme", "forest"), {}) if at == "hunt" else {}
	if n == "day" and th.has("sun"): m[0] = th.sun; m[4] = th.fog
	var cv: bool = th.get("kit", "") == "cave"; _lamp.visible = cv
	if cv: m[1] = float(th.energy) * (1.0 if n == "day" else 1.25); m[2] = th.amb; m[3] = th.amb_e; m[4] = th.fog; _lamp.light_energy = 1.15
	if at != "hunt" and land_look().has("fog"): m[4] = land_look().fog if n != "night" else land_look().fogn
	if at != "hunt" and Tribe.stage() == 2: m[4] = "#2b2350" if n != "night" else "#1b1a3c"  # trong hang thì quanh rùa tối, trên lưng vẫn sáng
	var red := Tribe.event() == "moon" and n == "night" and at != "hunt"; var ashy: bool = at == "hunt" and def.get("fog", false)
	if red: m[0] = "#e59a92"; m[1] = 0.56; m[2] = "#74506e"; m[4] = "#3a1a28"
	if ashy: m[0] = "#e8b392"; m[1] = float(m[1]) * 0.86; m[4] = "#6b5f5a"
	var high := at != "hunt" and n != "night"; var fb := 20.0 if cv else (48.0 if high else (24.0 if at != "hunt" else 29.0)); var fe := 38.0 if cv else (120.0 if high else (50.0 if at != "hunt" else 55.0)); var far := 120.0 if high else 64.0
	if ashy: fb = 17.0; fe = 40.0
	var was := _mood_n; _mood_n = n; var shift := was != "" and was != n; var t: float = {"dusk": 2.4, "night": 3.0, "morning": 2.6}.get(n, 1.8) if shift else 1.6
	if shift: sky_shift.emit(was, n, t)
	if _light_tw: _light_tw.kill()
	var yaw := 34.0 if n == "night" else -38.0; var flip := shift and not is_equal_approx(yaw, _light.rotation_degrees.y)  # đổi mặt trời với mặt trăng: nguồn sáng cũ hạ thấp rồi tắt, nguồn mới lên từ phía kia
	var f := [_light.light_color, _light.light_energy, _env.ambient_light_color, _env.ambient_light_energy, _env.fog_light_color, _light.rotation_degrees.x, _fire_k, _light.rotation_degrees.y]; var g := [Color(m[0]), float(m[1]), Color(m[2]), float(m[3]), Color(m[4]), float(m[5]), float(m[6]), yaw]
	if shift: f.append_array([_env.fog_depth_begin, _env.fog_depth_end]); cam.far = maxf(cam.far, far)
	else: f.append_array([fb, fe]); cam.far = far
	g.append_array([fb, fe])
	_light_tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS); _light_tw.tween_method(_relight.bind(f, g, flip, cv), 0.0, 1.0, t); _light_tw.tween_callback(func() -> void: cam.far = far)

var _mood_n: String = ""
const MID := {true: [Color("#ff9a78"), Color("#8f76ac"), Color("#9a6488")], false: [Color("#ffc890"), Color("#b4a4b8"), Color("#d0a878")]}  # màu giữa chừng: tím hồng khi đổi ngày đêm, vàng ấm khi ngả chiều
func _relight(k: float, f: Array, g: Array, flip: bool, cv: bool) -> void:  # đổi ánh sáng liền mạch, bóng đổ quét theo mặt trời
	var s := smoothstep(0.0, 1.0, k); var mid: Array = MID[flip]; var hump := sin(s * PI) * (0.65 if flip else 0.3); var col := func(i: int, q: int) -> Color: return (f[i] as Color).lerp(g[i], s).lerp(mid[q], 0.0 if cv else hump)
	_light.light_color = col.call(0, 0); _env.ambient_light_color = col.call(2, 1); var fog: Color = col.call(4, 2); _env.fog_light_color = fog; _env.background_color = fog.darkened(0.25); _env.ambient_light_energy = lerpf(f[3], g[3], s); _fire_k = lerpf(f[6], g[6], s); _env.fog_depth_begin = lerpf(f[8], g[8], s); _env.fog_depth_end = lerpf(f[9], g[9], s)
	if not flip: _light.light_energy = lerpf(f[1], g[1], s); _light.rotation_degrees = Vector3(lerpf(f[5], g[5], s), lerpf(f[7], g[7], s), 0)
	elif k < 0.42: var a := smoothstep(0.0, 0.42, k); _light.light_energy = f[1] * (1.0 - a * 0.92); _light.rotation_degrees = Vector3(lerpf(f[5], -17.0, a), f[7] + (16.0 if f[7] > 0.0 else -16.0) * a, 0)
	else: var a := smoothstep(0.42, 1.0, k); _light.light_energy = lerpf(f[1] * 0.08, g[1], a); _light.rotation_degrees = Vector3(lerpf(-17.0, g[5], a), g[7] + (16.0 if g[7] > 0.0 else -16.0) * (1.0 - a), 0)
func _morning_gift() -> void:  # sáng sau đêm trùm: báo món lấy được
	if Tribe.d().get("won_gift", "") != "": Progress.loot.emit("trophy", "Chiến lợi phẩm: %s" % (Data.weapon(Tribe.d().won_gift).name if Data.has_weapon(Tribe.d().won_gift) else Data.RES_NAME.get(Tribe.d().won_gift, "")), "Lấy từ hang trùm, đã vào túi", Color("#ffd35a"))
	Tribe.d().erase("won_gift")

# ---------------- B4X: cự thú có hồn ----------------
var _under_g: Node3D        # mặt đất dưới bụng rùa, xoay khi Cụ đổi hướng
var _turned: float = 0.0
var _beat_at: int = -1
var _halted: bool = false
const TURN := 0.55          # rad Cụ Rùa rẽ sáng ngày "turn"
signal night_soon(sec: float)  # Giao diện vẽ "Đêm tới!" theo tín hiệu này
var night_warn: float = 0.0   # còn đang báo đêm: số giây đã qua
var _warn: Node3D
var _warn_n: int = 0
## Báo đêm bằng hình: trời ngả cam, đuốc làng bật lần lượt, phía tây sẫm đi, người gác quay về tây.
func warn_night(dt: float, sec: float) -> void:
	if night_warn == 0.0:
		mood("dusk"); night_soon.emit(sec); Audio.sfx("chuong", 0.6, 0.0); _warn_n = 0
		_warn = Node3D.new(); back.add_child(_warn)
		var q := PlaneMesh.new(); q.size = Vector2(18.0, 34.0); var sh := MeshInstance3D.new(); sh.name = "tay"; sh.mesh = q; sh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _warn.add_child(sh); sh.position = Vector3(-8.5, 0.5, 0)
		var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.albedo_color = Color(0.05, 0.02, 0.15, 0.0); sh.material_override = m
		var soft := GradientTexture2D.new(); soft.width = 128; soft.height = 128; soft.fill = GradientTexture2D.FILL_RADIAL; soft.fill_from = Vector2(0.5, 0.5); soft.fill_to = Vector2(0.5, 0.0)
		var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.35, 0.65, 0.85, 1.0]); g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.4), Color(1, 1, 1, 0.12), Color(1, 1, 1, 0.0)]); soft.gradient = g; m.albedo_texture = soft
	night_warn += maxf(dt, 0.001)
	var west: MeshInstance3D = _warn.get_node("tay"); (west.material_override as StandardMaterial3D).albedo_color.a = 0.7 * clampf(night_warn / (sec * 0.7), 0.0, 1.0)
	var spots := [Vector3(-2.2, 0, -3.6), Vector3(2.4, 0, -2.6), Vector3(3.4, 0, 3.4), Vector3(-1.6, 0, 5.6), Vector3(-5.0, 0, 2.8), Vector3(-5.0, 0, -1.4)]
	if _warn_n < spots.size() and night_warn > 0.6 + _warn_n * (sec - 2.0) / spots.size():  # đuốc bật từ trong ra, cuối cùng tới cổng tây
		var p: Vector3 = spots[_warn_n] * _w; _warn_n += 1
		Terrain._box(_warn, Terrain._mat("wood"), Vector3(0.14, 1.1, 0.14), p + Vector3.UP * 0.55)
		StoryDay._halo(_warn, Color(1.0, 0.55, 0.12, 0.95), 1.1, p + Vector3.UP * 1.3, false); StoryDay._halo(_warn, Color(1.0, 0.9, 0.5, 0.95), 0.45, p + Vector3.UP * 1.35, false)
		vfx.burst(BACK + p + Vector3.UP * 1.3, Color("#ffb048"), 8, 2.5); Audio.note("nhat_xp", _warn_n, 0.8, 60)

func warn_off(all: bool = true) -> void:
	night_warn = 0.0
	if _warn == null or not is_instance_valid(_warn): return
	var west := _warn.get_node_or_null("tay")
	if west: west.queue_free()
	if all: _warn.queue_free(); _warn = null

var awake: bool = false        # sáng đã thắng đêm: Cụ mở mắt, đứng dậy, bước đi (StoryDawn bật)
var told: bool = false         # cảnh sáng vừa đề tên nơi kế: HUD khỏi báo lại (HUD đọc xong thì tắt)
var halt: bool = false         # đang đi thì đá chắn trước mũi: đứng lại (StoryDawn bật)
var _sit: float = -1.0         # 1 là Cụ đang nằm nghỉ: đất dưới bụng cao lên, không trôi
func _rest(dt: float) -> float:  # Cụ Rùa nằm nghỉ vì lạnh; trả hệ số đi 0..1
	var want := 1.0 if Story.has() and String(Story.day().get("travel", "")) == "rest" and not awake else 0.0
	_sit = want if _sit < 0.0 else move_toward(_sit, want, dt * 0.55)
	if _under_g:
		var y := -_high() + SIT_H * _sit
		if _under_g.position.y != y:
			var dy := y - _under_g.position.y; _under_g.position.y = y
			for n in _roll: n.position.y += dy
	return 1.0 - _sit
const SIT_H := 2.2
func _travel(dt: float, v: float) -> float:  # tốc độ Cụ đi sáng nay theo chuyện: chậm rồi nghỉ, đi rồi dừng hẳn, hoặc rẽ
	if ride.model: ride.model.rotation.z = 0.0
	var go := _rest(dt)
	if Story.has() and String(Story.day().get("travel", "")) == "rest": return 1.7 * go if awake and not halt else 0.0
	if not Story.has() or cyc.phase != DayCycle.P.MORNING: _beat_at = -1; return v
	var t := cyc.went
	match String(Story.day().get("travel", "")):
		"slow":  # mệt: chậm dần, đứng một nhịp, rồi lại đi
			if t > 6.0 and _beat_at < 0: _beat_at = 0; _feet_dust(); ride.gaze(BACK + Vector3(6, 0, -12), 2.5)
			return 0.9 * (1.0 - smoothstep(2.5, 6.0, t)) + 0.55 * smoothstep(9.0, 11.5, t)
		"stop":  # đá chắn lối: chậm lại, dừng hẳn, cúi đầu
			if t > 6.5 and _beat_at < 0: _beat_at = 0; _feet_dust(); ride.act("eat"); shake(0.15); Audio.sfx("rua_buoc", 1.0, 0.0)
			return 0.9 * (1.0 - smoothstep(3.0, 6.5, t))
		"turn":  # men theo bờ: cảnh hai bên trôi chéo, thân nghiêng nhẹ
			if t < 1.0: _turned = 0.0
			var want := TURN * smoothstep(2.0, 9.0, t); var d := want - _turned; _turned = want
			if d > 0.0 and _under_g:
				_under_g.rotation.y += d
				for n in _roll: var p := Vector3(n.position.x, 0, n.position.z).rotated(Vector3.UP, d); n.position.x = p.x; n.position.z = p.z
			if ride.model: ride.model.rotation.z = 0.014 * sin(PI * clampf((t - 2.0) / 7.0, 0.0, 1.0))
			return 0.7
	return v
func _feet_dust() -> void:
	for x: float in [-6.0, 6.0]:
		for z: float in [-5.0, 5.0]: vfx.burst(BACK + Vector3(x * _w, -_high() + 0.3, z * _w), Color("#d8c8a0"), 14, 4.0)
func _turtle_stop() -> void:  # trên đất: Cụ dừng ở chỗ hợp chuyện; hoàng hôn vẫn đi nhưng không quá mốc (đá chắn, mép suối)
	if Story.has() and String(Story.rule("travel", "")) == "rest": _greet(); return  # ngày chuyện Cụ nằm nghỉ: dưới đất cũng không tự trôi, về lúc nào Cụ vẫn ở đó
	var halt := float(def.get("halt_z", -999.0)); var end := float(def.get("end_z", -999.0))
	if cyc.phase == DayCycle.P.DAY and halt > -900.0:
		var left := shell.position.z - halt
		if left <= 0.0:
			shell.position.z = halt; shell.speed = 0.0
			if not _halted: _halted = true; shell.gaze(shell.position + Vector3(-6, 0, -10), 3.0); vfx.burst(shell.position + Vector3(-4, 0.3, -5), Color("#d8c8a0"), 14, 4.0); vfx.burst(shell.position + Vector3(-4, 0.3, 4), Color("#d8c8a0"), 14, 4.0); Audio.sfx("rua_buoc", 0.8)
		else: shell.speed = float(Data.turtle.speed_day) * clampf(left / 3.0, 0.3, 1.0)
	elif cyc.phase == DayCycle.P.DUSK and shell.position.z <= end: shell.position.z = end; shell.speed = 0.0

const COME_V := 2.5
var _steps_n: Node3D   # cầu thang, đi theo đuôi
var _coming: bool = false
func come_left() -> float:  # Cụ còn phải bước chừng nào nữa mới tới chỗ đón; 0 là không đi
	var to := float(Story.rule("come", -999.0)) if Story.has() else -999.0
	return maxf(0.0, shell.position.z - to) if to > -900.0 and at == "hunt" and shell and String(Story.rule("travel", "")) == "rest" and Story.flag(String(Story.rule("come_on", "manh_am"))) else 0.0
func _greet() -> void:  # vừa lấy được lửa: Cụ đứng dậy, gầm, bước tới đón ở cửa lối tắt rồi nằm lại
	var to := float(Story.rule("come", -999.0))
	if to < -900.0 or not Story.flag(String(Story.rule("come_on", "manh_am"))) or shell.position.z <= to: shell.speed = 0.0; _coming = false
	else:
		if not _coming:
			_coming = true; shell.act("call"); shake(0.35); Audio.sfx("boss_xuat_hien", 0.7, 0.0); Audio.sfx("rua_buoc", 1.0, 0.0); shell.gaze(player.global_position, 3.0)
			for x: float in [-5.0, 5.0]:
				for z: float in [-5.0, 5.0]: vfx.burst(shell.position + Vector3(x, 0.3, z), Color("#d8c8a0"), 12, 4.0)
		shell.speed = COME_V * clampf((shell.position.z - to) / 2.0, 0.35, 1.0)
	if _steps_n and is_instance_valid(_steps_n): _steps_n.position = shell.tail() * Vector3(1, 0, 1)

# ---------------- B4X: việc ban ngày hiện lên lưng rùa ----------------
var _props: Node3D
var home: StoryHome         # cọc, con non, máy bắn đá của ngày 5 tới 7; null khi không có chuyện
var _wake: Node3D           # con suối đã ở lại phía sau, hoặc đang men bên sườn
var _pile: Dictionary = {}  # đống đá chặn cổng: {p, r, slow, dir}
func _story_back() -> void:
	if _props and is_instance_valid(_props): _props.queue_free()
	if is_instance_valid(home) and home is BossHome:
		if BossHome.want(): return
		home.queue_free()
	_props = null; _wake = null; _pile = {}; home = null
	if not Story.on() or back == null: return
	_props = Node3D.new(); back.add_child(_props)
	if Story.flag("manh_sung"):  # mảnh sừng bày cạnh lều
		StoryDay.horn(_props, spot("tent", Vector3(0, 0, -5.4)) + Vector3(2.0, 0.05, 2.3), 0.8)
	for q: Dictionary in Story.boons():
		if String(q.id) == "pile": _make_pile(String(q.dir), float(q.slow))
	home = StoryHome.new(); _props.add_child(home); home.setup(self); _resolid()
	if Tribe.day() == 3: _make_wake(-20.0, Story.flag("cau"))
	elif Tribe.day() == 4 and Story.flag("cau"): _make_wake(14.5, true)
func _make_pile(dir: String, slow: float) -> void:
	var g: Dictionary = gates().get(dir, {})
	if g.is_empty(): return
	var at_ := ZoneBuilder.v3(g.p) * _w; var inward := -signf(at_.x) if absf(at_.x) > 1.0 else 0.0
	var c := at_ + Vector3(inward * 1.8, 0, 0); _pile = {"p": BACK + c, "r": 2.7, "slow": slow, "dir": dir}
	var r := RandomNumberGenerator.new(); r.seed = 5
	for i in 12:  # đá mới đập từ mỏ, khối vuông vàng nhạt: khác hẳn đá cuội quanh mép lưng
		var up := i >= 8; var big := r.randf_range(0.5, 0.72)
		var at2 := c + (Vector3(r.randf_range(-0.2, 0.2), 0.62, (i - 9.5) * 0.9) if up else Vector3((i % 2) * 0.62 - 0.3 + r.randf_range(-0.1, 0.1), big * 0.4, -1.95 + i * 0.55))
		Terrain._box(_props, Terrain._mat("wall" if i % 3 else "wall2"), Vector3(big, big * 0.8, big), at2, r.randf() * TAU, r.randf_range(-0.2, 0.2), i < 8)
	for k in 4:  # cọc vót nhọn chĩa ra ngoài cổng
		var cm := CylinderMesh.new(); cm.bottom_radius = 0.13; cm.top_radius = 0.01; cm.height = 1.5; cm.radial_segments = 6; cm.rings = 1
		var stake := Terrain._mesh(_props, cm, Terrain._mat("wood"), true); stake.position = c + Vector3(-inward * 0.75, 0.45, -1.7 + k * 1.15); stake.rotation.z = inward * 0.95
func _slow_pile() -> void:  # quái đi qua đống đá thì chậm lại, ra khỏi thì như cũ
	for e in enemies:
		if not e is NightEnemy or e.health.dead or (e as NightEnemy).climbing(): continue
		var on: bool = (e as NightEnemy).gate == _pile.dir and e.flat_dist(_pile.p) < float(_pile.r)
		var k: float = float(_pile.slow) if on else 1.0
		if on and (e as NightEnemy).drag == 1.0: vfx.burst(e.global_position + Vector3.UP * 0.2, Color("#c9b48e"), 7, 2.5)
		(e as NightEnemy).drag = k
func _make_wake(z: float, bridge: bool) -> void:  # suối sâu nhìn từ trên lưng: ngày 3 chắn ngay trước mũi, sáng ngày 4 đã nằm sau đuôi
	_wake = Node3D.new(); _props.add_child(_wake); _wake.position.y = -_high() + 0.05
	var a := Vector3(-45, 0, z); var b := Vector3(45, 0, z)
	Terrain._mesh(_wake, Terrain._ribbon(a, b, 6.0, 0.02), Terrain.water_mat(true), false)
	if not bridge: return
	for s: float in [-1.0, 1.0]:  # hai thân gỗ vừa làm cầu
		var n: Node3D = Data.model("env", "env_hollow_log").instantiate(); _wake.add_child(n); Toon.apply(n, false, 0.8, false, Color(1.12, 1.0, 0.86)); n.position = Vector3(s * 1.4 - 2.0, 0.05, z); n.rotation.y = PI * 0.5; n.scale = Vector3(2.6, 1.0, 1.0)
