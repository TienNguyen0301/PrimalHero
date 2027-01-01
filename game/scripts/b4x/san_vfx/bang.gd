class_name VfxBang
extends RefCounted
## BẢNG HIỆU ỨNG của phòng bày. Thêm hiệu ứng mới = thêm MỘT dòng: [tên, nhóm, [tên biến thể], dài (giây), giữ nguyên?, func(r, v)].
## r là phòng (VfxShow): r.w sân (World), r.bia() quái bia đứng tại gốc; v là số biến thể từ 0. Giữ nguyên = true: dựng một lần và sống mãi; false: gọi lại khi tự lặp.
const GOC := Vector3.ZERO
const UP := Vector3.UP

static func all() -> Array:
	return [
		["Lửa trại", "Lửa", ["bán thực", "vẽ tay", "khối dày"], 4.0, true, func(r: VfxShow, v: int) -> void: FxBonfire.make(r.w, GOC, v + 1)],
		["Lửa trại yếu/mạnh", "Lửa", ["tàn than", "vừa", "bùng"], 4.0, true, func(r: VfxShow, v: int) -> void: FxBonfire.make(r.w, GOC, 1).k = [0.0, 0.7, 1.6][v]],
		["Lửa đuốc/đống", "Lửa", ["đuốc", "đống nhỏ", "đống lớn"], 4.0, true, func(r: VfxShow, v: int) -> void: FxFire.make(r.w, GOC + UP * (1.1 if v == 0 else 0.05), [0.6, 1.2, 2.2][v], v > 0)],
		["Nổ", "Nổ, bụi", ["1", "2", "3"], 2.4, false, func(r: VfxShow, v: int) -> void: FxBlast.explode(r.w, GOC, 1.8, v + 1)],
		["Bụi nện đất", "Nổ, bụi", ["toả tròn", "hướng phải", "kiểu 3"], 1.6, false, func(r: VfxShow, v: int) -> void: FxBlast.dust(r.w, GOC, 1.4, [1, 1, 3][v], Vector3.RIGHT if v == 1 else Vector3.ZERO)],
		["Khói bốc", "Nổ, bụi", ["thưa", "vừa", "dày"], 2.8, false, func(r: VfxShow, v: int) -> void: for i in [1, 3, 7][v]: FxSheet.of(r.w).puff("khoi", GOC + UP * (0.5 + 0.2 * i), UP * 0.8, 1.8, 2.6, Color(1, 1, 1, 0.7))],
		["Chùm bụi", "Nổ, bụi", ["bui_1", "bui_2", "bui_3"], 1.4, false, func(r: VfxShow, v: int) -> void: FxSheet.of(r.w).burst("bui_%d" % (v + 1), GOC + UP * 0.15, Vector3.ZERO, 7, 3.0, 1.1, 0.8, Color.WHITE)],
		["Mảnh đá/đất", "Mảnh", ["đá", "đất", "đá có hướng"], 1.6, false, func(r: VfxShow, v: int) -> void: FxImpact.of(r.w).debris(["da", "dat", "da"][v], GOC + UP * 0.5, Vector3.RIGHT if v == 2 else Vector3.ZERO, 16, 5.0, 0.28, 1.4)],
		["Mảnh gỗ/xương/giáp", "Mảnh", ["gỗ", "xương", "giáp"], 1.6, false, func(r: VfxShow, v: int) -> void: FxImpact.of(r.w).debris(["go", "xuong", "giap"][v], GOC + UP * 0.6, Vector3.ZERO, 14, 5.0, 0.35, 1.4)],
		["Vết toé và vệt khí", "Mảnh", ["toé", "vệt", "cả hai"], 0.6, false, func(r: VfxShow, v: int) -> void:
			if v != 1: FxImpact.of(r.w).splat(GOC + UP, Vector3(1, 0.4, 0), 2.0, Color("#ffd98f"))
			if v != 0: FxImpact.of(r.w).streak(7, GOC + Vector3(-2, 1, 0), GOC + Vector3(2, 1, 0), 0.3, Color("#fff4dc"))],
		["Ná bay", "Vũ khí", ["bậc 1", "bậc 4", "bậc 8"], 1.6, false, func(r: VfxShow, v: int) -> void: r.ban("sling", [1, 31, 71][v], false)],
		["Lao bay và cắm đất", "Vũ khí", ["bậc 1", "bậc 4", "bậc 8"], 2.4, false, func(r: VfxShow, v: int) -> void: r.ban("spear", [1, 31, 71][v], false)],
		["Ná trúng", "Vũ khí", ["thường", "đà chạy", "chí mạng"], 1.4, false, func(r: VfxShow, v: int) -> void: var e := r.bia("wild_boar"); Juice.hit(e, "sling", GOC + UP, Vector3.RIGHT, v == 1, v == 2)],
		["Lao trúng và găm", "Vũ khí", ["thường", "nặng", "chí mạng"], 1.8, false, func(r: VfxShow, v: int) -> void: var e := r.bia("wild_boar"); Juice.hit(e, "spear", GOC + UP, Vector3.RIGHT, v == 1, v == 2)],
		["Vũ khí khác trúng", "Vũ khí", ["thường", "mạnh", "chí mạng"], 1.4, false, func(r: VfxShow, v: int) -> void: var e := r.bia("wild_boar"); Juice.hit(e, "bow", GOC + UP, Vector3.RIGHT, v == 1, v == 2)],
		["Giáp đá", "Quái", ["mẻ", "vỡ", "cạch"], 1.8, false, func(r: VfxShow, v: int) -> void:
			var e := r.bia("wild_boar", true, 2)
			if v == 0: Juice.chip(e, GOC + UP)
			elif v == 1: Juice.rock_break(e)
			else: Juice.ping(GOC + UP)],
		["Sao choáng", "Quái", ["lợn", "tê giác", "thằn lằn"], 3.0, true, func(r: VfxShow, v: int) -> void: var e := r.bia(["wild_boar", "stone_rhino", "rock_lizard"][v]); Juice.stun(e, 999.0)],
		["Vành giáp quanh chân", "Quái", ["lợn", "tê giác", "thằn lằn"], 3.0, true, func(r: VfxShow, v: int) -> void: var e := r.bia(["wild_boar", "stone_rhino", "rock_lizard"][v]); Juice.armor(e)],
		["Quái gục", "Quái", ["bật đi", "gục", "vỡ xác"], 1.8, false, func(r: VfxShow, v: int) -> void:
			var e := r.bia("rock_lizard", v != 2)
			if v == 0: Juice.burst(e)
			elif v == 1: Juice.death(e)
			else: Juice.shatter(e)],
		["Húc, cào, dậm", "Quái", ["đâm vật cứng", "cào đất", "dậm chân"], 1.4, false, func(r: VfxShow, v: int) -> void:
			var e := r.bia("wild_boar")
			if v == 0: Juice.crash(e, GOC + UP * 0.8)
			elif v == 1: Juice.paw(e)
			else: Juice.stomp(e)],
		["Kỹ năng chạm đất", "Kỹ năng", ["Sỏi khổng lồ", "Rừng lao", "khác"], 2.8, false, func(r: VfxShow, v: int) -> void: Juice.skill(r.w, ["boulder", "javelins", "rain"][v], GOC, [3.2, 1.2, 3.2][v])],
		["Nổ lửa / phản ứng", "Eteru", ["nổ", "dầu bén lửa", "đá lửa rơi"], 2.0, false, func(r: VfxShow, v: int) -> void:
			if v == 0: r.w.vfx.explosion(GOC, 2.0)
			elif v == 1: r.w.vfx.reaction(GOC, 2.0)
			else: r.w.vfx.rock_hit(GOC, 2.0)],
		["Băng / độc / sét", "Eteru", ["băng", "độc", "sét"], 2.0, false, func(r: VfxShow, v: int) -> void:
			if v == 0: r.w.vfx.frost(GOC, 2.0)
			elif v == 1: r.w.vfx.toxic(GOC, 2.0)
			else: r.w.vfx.lightning(GOC + Vector3(-2, 2.5, 0), GOC + Vector3(1.5, 0.5, 0), Color("#ffd93a"))],
		["Đất nứt / vòng / gai", "Eteru", ["nứt", "vòng lan", "gai đá"], 1.6, false, func(r: VfxShow, v: int) -> void:
			if v == 0: r.w.vfx.quake(GOC, 2.0)
			elif v == 1: r.w.vfx.ring(GOC, 2.4, Color("#37d0c2"))
			else: r.w.vfx.spikes(GOC, 1.6)],
	]
