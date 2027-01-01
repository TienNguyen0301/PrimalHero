class_name FxHit
extends RefCounted
## Đòn đánh THƯỜNG theo chuẩn ba tầng (VFX_COMBAT_3D_MIN): một hình chính có hướng, hai ba hình vừa, rồi hạt mịn. Chỉ hình: tiếng, khựng, rung, hất vẫn ở FxLayer.
## Nhẹ hơn kỹ năng hẳn một bậc: đòn thường không nứt đất, không sóng; đòn mạnh mới có. Ná nảy NGƯỢC về người bắn, Lao xuyên TỚI ra sau lưng con vật.
const DA := Color(1.0, 0.74, 0.36)      # tia đá đập đá: hổ phách
const BUI := Color(0.96, 0.84, 0.62)    # bụi đá sáng: thân của đòn thường, không phải lửa
const NGA := Color(1.0, 0.83, 0.54)     # lao thường xé gió
const GO := Color(1.0, 0.64, 0.26)      # lao xé gió: cam gỗ
const THEP := Color(0.80, 0.86, 0.98)   # bật khỏi vật cứng: xám lạnh, không có nhiệt
const LUC := Color(1.0, 0.60, 0.22)     # lực nén của đòn mạnh

# ---------- rời tay ----------
static func shot(w: Node3D, spear: bool, from: Vector3, d: Vector3, strong: bool) -> void:
	var f := FxFine.of(w); var chan := Vector3(from.x, 0.0, from.z) - d * 0.5
	f.flare(from + d * 0.25, (0.85 if strong else 0.42) * (1.15 if spear else 1.0), 0.11, 0.85 if strong else 0.55, GO if spear else DA, 0.0, false, 0.3)
	f.streaks(from, d, 3 if strong else 2, 11.0, 0.085, 0.13, GO if spear else DA, 0.16)
	if spear or strong: f.dust(chan, 0.15, 6 if strong else 3, 1.5, 0.85 if strong else 0.65, 0.48, 0.36, 0.0, FxFine.DUST, 0.25, 0.0, Vector3.INF, -d * 1.6)
	if strong: f.sparks(from, FxTier.count(8), 5.0, 0.055, 0.28, LUC, Vector2(0.1, 0.9), -d, 0.6)

# ---------- đang bay: gọi mỗi khung, khoa: mã riêng của viên đang bay ----------
static func fly(w: Node3D, spear: bool, p: Vector3, d: Vector3, da_bay: float, strong: bool, khoa: int) -> void:
	var f := FxFine.of(w)
	if spear: f.tail(p - d * 0.15, -d * minf(3.6 if strong else 2.5, da_bay + 0.3), 0.50 if strong else 0.32, 1.0 if strong else 0.72, LUC if strong else NGA, khoa, 0.9 if strong else 0.15)
	else: f.tail(p, -d * minf(2.5 if strong else 1.25, da_bay + 0.2), 0.62 if strong else 0.34, 1.0 if strong else 0.62, LUC if strong else BUI, khoa, 0.9 if strong else 0.0)
	if strong and randf() < 0.7: f.embers(p, 0.10, 1, 0.5, LUC, 0.3, 0.045)

# ---------- Ná trúng ----------
## at: mặt con vật phía đạn tới. d: hướng đạn. guc: cú này hạ gục quái nhỏ, phần còn lại để burst() kể.
static func sling(w: Node3D, at: Vector3, d: Vector3, strong: bool, crit: bool, guc: bool) -> void:
	var f := FxFine.of(w); var im := FxImpact.of(w); var g := Vector3(at.x, 0.0, at.z); var ra := (Vector3.UP * 0.15 - d).normalized()  # miệng vành toé quay về người bắn, gần nằm ngang: ngửa lên thì nhìn thẳng vào lòng, thành hình bánh vòng
	if guc and not strong:
		f.flare(at, 0.85, 0.09, 0.9, DA, 0.0, false, 0.6); f.sparks(at, FxTier.count(6), 6.0, 0.06, 0.28, DA, Vector2(0.1, 0.8), d, 0.5); return
	var r := 1.40 if strong else (1.12 if crit else 0.86)  # đòn thường phủ cỡ 1,5-2% màn: dưới mức đó thì giữa trận không ai thấy
	# MỘT: vành toé nghiêng, ôm một lõi cháy
	f.flare(at, r * 1.25, 0.14 if strong or crit else 0.12, 1.2, DA, 0.0, false, 0.6)
	f.crown(at - ra * r * 0.15, r, 0.32 if strong else 0.26, 0.55, 1.15, LUC if strong else (DA if crit else BUI), 0.0, ra, 0.9 if strong else (0.65 if crit else 0.20))
	f.dust(at - ra * 0.1, 0.05, 3, 0.9, r * 0.75, 0.34, 0.40, 0.35, FxFine.DUST, 0.3, 0.03, Vector3.INF, -d * 1.5)  # bụi đá lấp lòng vành khi lõi vừa tắt
	# HAI: đá thật bật ra, vài vệt lực
	im.debris("da", at, -d, 7 if strong else 5, 5.4 if strong else 4.8, 0.30 if strong else 0.26, 0.75, 0.85, 0.75, true)
	f.streaks(at, d if strong else -d, FxTier.count(6 if strong else 4), 15.0 if strong else 11.0, 0.16 if strong else 0.13, 0.18, DA, 0.42 if strong else 0.75)
	if crit and not strong: f.ribbons(at - Vector3.UP * 0.2, 2, 0.15, 0.95, Vector2(0.1, 0.45), 0.26, 0.17, DA, 0.8, 0.5)
	# BA: tia, chút bụi đá
	f.sparks(at, FxTier.count(20 if strong else (16 if crit else 12)), 8.0 if strong else 6.6, 0.068 if strong else 0.062, 0.44 if strong else 0.38, DA, Vector2(0.05, 1.1), -d, 0.9)
	f.dust(Vector3(at.x, at.y * 0.55, at.z) - d * 0.15, 0.12, 5, 1.5, 0.72, 0.46, 0.38, 0.1, FxFine.DUST, 0.5, 0.02)
	if strong:  # đà chạy dồn vào: lực lan xuống đất
		f.shade(g, 1.7, 0.45, 0.45); f.haze(g, 2.1, 0.32, 0.55, Color(1.0, 0.80, 0.50), Color(0.72, 0.46, 0.24), 0.01); f.ground_light(g, 1.7, 0.30, 0.55, LUC)
		im.debris("dat", g + Vector3.UP * 0.15, d, 8, 5.0, 0.13, 0.7, 0.8, 0.8); f.dust(g, 1.35, FxTier.count(9), 2.4, 0.72, 0.5, 0.32, 0.2, FxFine.DUST, 0.3, 0.05, _hero(w)); f.embers(at, 0.5, FxTier.count(8), 0.8, DA, 0.6, 0.05, 0.05)

# ---------- Lao trúng ----------
## vao: chỗ mũi vào, cao hơn lưng. r: nửa thân con vật.
static func spear(w: Node3D, vao: Vector3, d: Vector3, r: float, strong: bool, crit: bool, chinh: bool = true) -> void:
	var f := FxFine.of(w); var im := FxImpact.of(w); var ra := vao + d * (r * 1.7 + 0.35); var g := Vector3(ra.x, 0.0, ra.z)
	if not chinh:  # con đứng cạnh chỉ sượt: một cú toé nhỏ, mắt vẫn dồn vào con bị xuyên
		f.flare(vao, 0.55, 0.08, 0.8, GO, 0.0, false, 0.5); f.sparks(vao, FxTier.count(6), 5.5, 0.05, 0.28, GO, Vector2(0.1, 0.9), d, 0.6); im.debris("go", vao, d, 2, 4.5, 0.15, 0.6, 0.6, 0.6); return
	# MỘT: ngọn lao lực xuyên trọn con vật, ló mũi ở phía sau
	f.lance(ra + d * (1.5 if strong else 0.8), d, 5.2 if strong else 3.5, 0.66 if strong else 0.42, 0.24 if strong else 0.18, LUC if strong else NGA, 1.15, 0.85 if strong else 0.2)
	f.flare(vao, 1.35 if strong else (1.2 if crit else 1.0), 0.13, 1.15, GO, 0.0, false, 0.5)
	# HAI: dăm gỗ và vệt phụt ra SAU LƯNG
	im.debris("go", ra, d, 7 if strong else 4, 7.0, 0.26 if strong else 0.20, 0.75, 0.30, 0.45)
	f.streaks(ra - d * 0.3, d, FxTier.count(7 if strong else 4), 17.0 if strong else 13.0, 0.14 if strong else 0.10, 0.17, GO, 0.22)
	f.crown(vao, 1.05 if strong else (0.95 if crit else 0.78), 0.28 if strong else 0.24, 0.6, 1.05, GO if strong or crit else BUI, 0.0, (Vector3.UP * 0.25 + d).normalized(), 0.7 if strong or crit else 0.25)
	# BA
	f.sparks(ra, FxTier.count(18 if strong else 9), 8.0, 0.058, 0.36, GO, Vector2(0.05, 0.75), d, 0.35)
	f.dust(g, 0.1, 5 if strong else 3, 1.0, 0.80 if strong else 0.62, 0.50, 0.36, 0.0, FxFine.DUST, 0.25, 0.03, Vector3.INF, d * 2.2)
	if strong:  # đất cày dọc hướng ném
		f.shade(g, 1.6, 0.5, 0.45); f.crack(g + d * 0.5, 1.5, 1.1, 0.85, LUC); im.debris("dat", g + Vector3.UP * 0.1, d, 10, 6.5, 0.14, 0.8, 0.35, 0.7)
		for i in 4: f.dust(g + d * (0.5 + i * 0.6), 0.12, 2, 0.8, 0.55 + 0.08 * i, 0.5, 0.30, 0.0, FxFine.DUST, 0.3, 0.02 * i, Vector3.INF, d * 1.4)
## Lao trượt, cắm xuống đất.
static func stick(w: Node3D, p: Vector3, d: Vector3, strong: bool) -> void:
	var f := FxFine.of(w); var g := Vector3(p.x, 0.0, p.z); FxImpact.of(w).debris("dat", g + Vector3.UP * 0.1, d, 9 if strong else 5, 4.6 if strong else 3.4, 0.16 if strong else 0.12, 0.75, 0.6, 0.9)
	f.dust(g, 0.12, 6 if strong else 4, 1.5, 0.66 if strong else 0.48, 0.5, 0.32, 0.0, FxFine.DUST, 0.25, 0.0, Vector3.INF, d * 0.9)
	if strong: f.shade(g, 1.2, 0.5, 0.4); f.crack(g, 1.2, 1.4, 0.5, LUC); f.sparks(g + Vector3.UP * 0.15, FxTier.count(10), 5.0, 0.055, 0.34, GO, Vector2(0.2, 1.1), d, 0.8)
## Kỹ năng Rừng lao: một cây cắm từ trên trời xuống.
static func javelin(w: Node3D, p: Vector3, r: float) -> void:
	var f := FxFine.of(w); var g := Vector3(p.x, 0.0, p.z); var im := FxImpact.of(w)
	f.shade(g, 1.35, 0.5, 0.5); f.lance(g + Vector3.UP * 0.5, Vector3.DOWN, 4.2, 0.50, 0.18, NGA, 1.1, 0.4); f.flare(g + Vector3.UP * 1.1, 1.15, 0.10, 1.0, GO, 0.0, false, 0.7); f.crown(g, 1.0, 0.30, 0.65, 1.0, LUC)
	f.haze(g, maxf(r, 1.2), 0.32, 0.8, Color(1.0, 0.80, 0.46), Color(0.82, 0.42, 0.16), 0.01); f.crack(g, 1.15, 1.0, 0.9, LUC)
	im.debris("dat", g + Vector3.UP * 0.12, Vector3.ZERO, 7, 4.6, 0.15, 0.75, 1.0, 1.0); f.sparks(g + Vector3.UP * 0.25, FxTier.count(12), 6.5, 0.06, 0.38, GO, Vector2(0.2, 1.2))
	f.dust(g, 0.6, 5, 1.8, 0.55, 0.45, 0.28, 0.1, FxFine.DUST, 0.3, 0.05, _hero(w))

# ---------- Cung, Nỏ, Boomerang, Ống thổi ----------
## Bốn hướng lực khác nhau: Cung là MŨI KIM xuyên qua, không bụi · Nỏ là CÚ HÚC đẩy cả khối tới trước · Boomerang là VẾT CHÉM ngang · Ống thổi là HƠI ĐỘC vỡ ra.
## c: màu vệt của bậc đang cầm, bậc 1 là màu đất.
static func _mau(c: Color) -> Color: return BUI.lerp(c, 0.55)
static func shot4(w: Node3D, id: String, from: Vector3, d: Vector3, strong: bool, c: Color) -> void:
	var f := FxFine.of(w); var chan := Vector3(from.x, 0.0, from.z) - d * 0.5; var m := _mau(c); var k := 1.35 if strong else 1.0
	match id:
		"bow": f.flare(from + d * 0.35, 0.42 * k, 0.09, 0.7, m, 0.0, false, 0.3); f.streaks(from, d, 3, 13.0, 0.070, 0.12, m, 0.10)
		"xbow":  # dây nỏ nặng: giật lùi, bụi đạp sau gót
			f.flare(from + d * 0.45, 0.80 * k, 0.11, 0.95, LUC, 0.0, false, 0.3); f.crown(from + d * 0.25, 0.42 * k, 0.18, 0.9, 0.9, GO, 0.0, d, 0.5); f.streaks(from, d, 4, 13.0, 0.11, 0.14, GO, 0.20)
			f.dust(chan, 0.2, 5, 1.4, 0.72 * k, 0.50, 0.36, 0.0, FxFine.DUST, 0.25, 0.0, Vector3.INF, -d * 2.2); f.sparks(from, FxTier.count(6), 5.0, 0.050, 0.26, GO, Vector2(0.1, 0.9), -d, 0.7)
		"rang": f.streaks(from, d.cross(Vector3.UP), 3, 9.0, 0.085, 0.14, m, 0.35); f.dust(chan, 0.15, 3, 1.2, 0.55 * k, 0.42, 0.32, 0.0, FxFine.DUST, 0.25, 0.0, Vector3.INF, -d * 1.2)
		"blow": f.dust(from + d * 0.5, 0.05, 3, 0.5, 0.34 * k, 0.40, 0.42, 0.0, Color("#dfe6c4"), 0.25, 0.0, Vector3.INF, d * 3.6); f.streaks(from + d * 0.3, d, 2, 9.0, 0.060, 0.12, FxElem.DOC, 0.14)
	if strong: f.sparks(from, FxTier.count(8), 5.0, 0.055, 0.28, LUC, Vector2(0.1, 0.9), -d, 0.6)

## goc: góc xoay của boomerang (rad).
static func fly4(w: Node3D, id: String, p: Vector3, d: Vector3, da_bay: float, goc: float, strong: bool, khoa: int, c: Color) -> void:
	var f := FxFine.of(w); var m := _mau(c); var k := 1.3 if strong else 1.0
	match id:
		"bow": f.tail(p - d * 0.2, -d * minf(2.3 * k, da_bay + 0.3), 0.23 * k, 1.0, LUC if strong else m, khoa, 0.8 if strong else 0.0)
		"xbow": f.tail(p, -d * minf(2.1 * k, da_bay + 0.3), 0.46 * k, 0.95, LUC if strong else GO.lerp(c, 0.4), khoa, 0.85 if strong else 0.35)
		"rang":  # hai đầu cánh kéo hai dải gió xoắn vào nhau
			for i in 2: var o := Vector3(cos(goc + PI * i), 0.0, sin(goc + PI * i)) * 0.42; var t := Vector3(-o.z, 0.0, o.x).normalized(); f.tail(p + o, (t * 0.75 - d * 0.55) * minf(1.15, da_bay + 0.2), 0.20 * k, 0.85, LUC if strong else m, khoa * 2 + i, 0.6 if strong else 0.0)
		"blow": f.tail(p, -d * minf(1.25, da_bay + 0.2), 0.15 * k, 0.9, FxElem.DOC.lerp(c, 0.25), khoa, 0.0)
		_: f.tail(p, -d * minf(1.1, da_bay + 0.2), 0.28, 0.6, m, khoa, 0.0)
	if strong and randf() < 0.5: f.embers(p, 0.10, 1, 0.5, LUC, 0.3, 0.045)

## at: mặt con vật phía đạn tới. r: nửa thân. chinh: con nhận đòn chính, con cạnh chỉ bị sượt.
static func hit4(w: Node3D, id: String, at: Vector3, d: Vector3, r: float, strong: bool, crit: bool, chinh: bool, c: Color) -> void:
	var f := FxFine.of(w); var im := FxImpact.of(w); var g := Vector3(at.x, 0.0, at.z); var m := LUC if strong else _mau(c); var k := 1.45 if strong else (1.25 if crit else 1.0); var nong := 0.85 if strong else (0.6 if crit else 0.1)
	if not chinh:
		f.flare(at, 0.55, 0.08, 0.8, m, 0.0, false, 0.5); f.sparks(at, FxTier.count(6), 5.5, 0.050, 0.28, m, Vector2(0.1, 0.9), d, 0.6); return
	match id:
		"xbow":  # MỘT: nón lực loe tới trước · HAI: dăm, đất, bụi bị đẩy đi cả mét · BA: tia
			f.flare(at, 1.25 * k, 0.13, 1.2, GO, 0.0, false, 0.6); f.crown(at - d * 0.1, 1.05 * k, 0.30, 0.95, 1.1, LUC if strong or crit else GO.lerp(BUI, 0.4), 0.0, (d + Vector3.UP * 0.55).normalized(), maxf(0.35, nong)); f.lance(at + d * (r * 1.5 + 0.6), d, 2.4 * k, 0.58 * k, 0.17, GO, 1.05, 0.6)
			im.debris("go", at + d * r, d, 5, 7.0, 0.22, 0.75, 0.35, 0.5); im.debris("dat", g + d * r + Vector3.UP * 0.15, d, 8, 6.2, 0.13, 0.75, 0.45, 0.7); f.streaks(at, d, FxTier.count(6), 16.0, 0.14, 0.17, GO, 0.32)
			for i in 3: f.dust(g + d * (r + 0.3 + i * 0.5), 0.15, 2, 0.8, (0.60 + 0.1 * i) * k, 0.52, 0.34, 0.0, FxFine.DUST, 0.3, 0.02 * i, Vector3.INF, d * 2.6)
			f.sparks(at + d * r, FxTier.count(14), 8.0, 0.062, 0.38, GO, Vector2(0.05, 0.8), d, 0.45)
			if strong: f.shade(g, 1.5, 0.5, 0.45); f.crack(g + d * 0.5, 1.3, 1.1, 0.8, LUC)
		"rang":  # MỘT: lưỡi gió quét ngang · HAI: vệt sang hai bên, mảnh xương · BA: tia
			var s := d.cross(Vector3.UP) * (1.0 if randf() < 0.5 else -1.0)
			f.flare(at, 0.80 * k, 0.11, 1.05, m, 0.0, false, 0.6); f.lance(at + s * 1.25 * k, s, 2.6 * k, 0.26 * k, 0.16, m, 1.1, nong); f.lance(at - s * 1.0 * k - d * 0.18, -s, 1.5 * k, 0.17 * k, 0.14, m, 0.9, nong)
			f.crown(at - Vector3.UP * 0.1, 0.80 * k, 0.24, 0.22, 0.9, m, 0.0, (Vector3.UP - d * 0.35).normalized(), nong); f.streaks(at, s, FxTier.count(4), 13.0, 0.11, 0.15, m, 0.25); im.debris("xuong", at, s, 3, 5.4, 0.17, 0.7, 0.45, 0.7)
			f.sparks(at, FxTier.count(10), 7.0, 0.056, 0.34, m, Vector2(0.05, 0.9), s, 0.55); f.dust(g, 0.1, 3, 1.0, 0.55 * k, 0.44, 0.32, 0.0, FxFine.DUST, 0.3, 0.02, Vector3.INF, s * 1.6)
		"blow":  # kim cắm nhẹ; hơi độc quanh đó do FxElem.doc kể
			f.flare(at, 0.62 * k, 0.10, 1.0, FxElem.DOC, 0.0, false, 0.6); f.sparks(at, FxTier.count(8), 5.5, 0.052, 0.32, FxElem.DOC, Vector2(0.1, 1.0), -d, 0.7); f.streaks(at, d, 2, 10.0, 0.08, 0.12, FxElem.DOC, 0.2)
		_:  # cung. MỘT: mũi kim ló ra sau lưng · HAI: vệt xuyên chụm, dăm mảnh · BA: tia
			f.flare(at, 0.98 * k, 0.12, 1.15, m, 0.0, false, 0.6); f.lance(at + d * (r * 1.7 + 0.7) + Vector3.UP * 0.35, d, 3.2 * k, 0.36 * k, 0.20, m, 1.2, nong); f.crown(at - Vector3.UP * 0.15, 0.74 * k, 0.26, 1.15, 1.1, m, 0.0, (Vector3.UP - d * 0.35).normalized(), nong)
			f.streaks(at + d * r * 1.3, d, FxTier.count(4), 16.0, 0.095, 0.15, m, 0.13); im.debris("go", at + d * r * 1.3, d, 3, 6.0, 0.15, 0.6, 0.3, 0.45); f.sparks(at + d * r * 1.3, FxTier.count(9), 8.0, 0.054, 0.32, m, Vector2(0.05, 0.6), d, 0.28)
			if strong: f.dust(g + d * r, 0.15, 5, 1.2, 0.70, 0.50, 0.34, 0.0, FxFine.DUST, 0.3, 0.03, Vector3.INF, d * 2.0)
## Tên, phi tiêu của kỹ năng cắm xuống đất.
static func arrow_ground(w: Node3D, p: Vector3, c: Color, lon: bool) -> void:
	var f := FxFine.of(w); var g := Vector3(p.x, 0.0, p.z); var m := _mau(c)
	f.flare(g + Vector3.UP * 0.3, 0.75 if lon else 0.45, 0.10, 0.9, m, 0.0, false, 0.4); f.dust(g, 0.1, 4 if lon else 2, 1.1, 0.50 if lon else 0.36, 0.42, 0.32); FxImpact.of(w).debris("dat", g + Vector3.UP * 0.1, Vector3.ZERO, 4 if lon else 2, 3.4, 0.10, 0.6, 1.0, 1.0)
	if lon: f.crown(g, 0.62, 0.26, 0.7, 0.95, m, 0.0, Vector3.UP, 0.2); f.sparks(g + Vector3.UP * 0.2, FxTier.count(8), 5.5, 0.052, 0.32, m, Vector2(0.2, 1.2))

# ---------- không ăn thua ----------
## Đánh vào giáp đá, vật quá cứng: bật lại, lạnh, ngắn. back: hướng về người đánh.
static func clank(w: Node3D, at: Vector3, back: Vector3, vien: bool) -> void:
	var f := FxFine.of(w); var im := FxImpact.of(w)
	f.flare(at, 0.85, 0.09, 1.0, THEP, 0.0, false, 0.8); f.crown(at, 0.50, 0.16, 0.5, 0.9, THEP, 0.0, (back + Vector3.UP * 0.6).normalized(), 0.0); f.sparks(at, FxTier.count(12), 7.0, 0.058, 0.30, THEP, Vector2(0.15, 1.0), back, 0.8); f.streaks(at, back, 3, 10.0, 0.085, 0.14, THEP, 0.7)
	if vien: im.debris("da", at, back, 1, 6.4, 0.36, 0.9, 0.12, 0.85, true)  # chính viên sỏi văng ngược
	im.debris("giap" if not vien else "da", at, back, 4, 4.2, 0.17 if vien else 0.24, 0.7, 0.7, 0.8)
static func rock_break(w: Node3D, p: Vector3, mid: float, r: float) -> void:  # giáp đá vỡ: từ giờ đánh đau được
	var f := FxFine.of(w); var g := Vector3(p.x, 0.0, p.z); var at := p + Vector3.UP * mid; var im := FxImpact.of(w)
	f.shade(g, r * 2.6, 0.5, 0.5); f.flare(at, r * 2.3, 0.12, 1.15, DA, 0.0, false, 0.4); f.crown(at - Vector3.UP * 0.3, r * 1.9, 0.34, 0.6, 1.0, LUC); f.haze(g, r * 2.6, 0.36, 0.55, Color(1.0, 0.80, 0.46), Color(0.82, 0.42, 0.16), 0.02)
	im.debris("giap", at, Vector3.ZERO, 9, 6.0, 0.46, 1.1, 1.0, 1.0); im.debris("da", at, Vector3.ZERO, 9, 5.0, 0.22, 1.0, 1.0, 1.1, true)
	f.sparks(at, FxTier.count(22), 8.0, 0.065, 0.45); f.dust(g, r * 1.5, FxTier.count(9), 2.6, r * 1.1, 0.6, 0.34, 0.2, FxFine.DUST, 0.3, 0.06, _hero(w))
static func crash(w: Node3D, p: Vector3, d: Vector3) -> void:  # con húc đâm sầm vào vật cứng: đá phụt ngược, bụi toé hai bên
	var f := FxFine.of(w); var g := Vector3(p.x, 0.0, p.z); var at := g + Vector3.UP * 0.7; var im := FxImpact.of(w); var s := d.cross(Vector3.UP)
	f.shade(g, 2.0, 0.6, 0.5); f.flare(at, 1.7, 0.12, 1.15, DA, 0.0, false, 0.5); f.crown(at - Vector3.UP * 0.3, 1.5, 0.34, 0.6, 1.0, LUC, 0.0, (Vector3.UP - d * 0.8).normalized()); f.haze(g, 2.3, 0.36, 0.5, Color(1.0, 0.80, 0.46), Color(0.82, 0.42, 0.16), 0.02); f.crack(g, 1.5, 1.2, 0.6, LUC)
	im.debris("da", at, -d, 10, 6.4, 0.34, 1.2, 0.8, 0.8, true); im.debris("dat", g + Vector3.UP * 0.2, -d, 10, 6.0, 0.16, 0.9, 1.0, 0.8); f.sparks(at, FxTier.count(18), 7.5, 0.065, 0.45, DA, Vector2(0.1, 1.0), -d, 0.9)
	for k: float in [1.0, -1.0]: f.dust(g + s * k * 0.6, 0.25, 5, 1.2, 0.95, 0.65, 0.36, 0.1, FxFine.DUST, 0.35, 0.04, Vector3.INF, s * k * 3.0 - d)

# ---------- gục ----------
static func burst(w: Node3D, p: Vector3, d: Vector3) -> void:  # quái nhỏ bật đi: một chùm xương, đất phụt theo hướng văng
	var f := FxFine.of(w); var im := FxImpact.of(w)
	f.flare(p, 1.05, 0.10, 0.95, DA, 0.0, false, 0.5); f.streaks(p, d, FxTier.count(5), 13.0, 0.13, 0.18, DA, 0.30)
	im.debris("xuong", p, d, 6, 6.6, 0.34, 0.9, 0.45, 0.6, true); im.debris("dat", p, d, 5, 5.4, 0.17, 0.8, 0.5, 0.6)
	f.sparks(p, FxTier.count(12), 7.0, 0.06, 0.40, DA, Vector2(0.05, 0.8), d, 0.5); f.dust(p - Vector3.UP * 0.3, 0.2, 5, 1.0, 0.72, 0.50, 0.34, 0.1, FxFine.DUST, 0.4, 0.02, Vector3.INF, d * 3.2)
static func fall(w: Node3D, p: Vector3, r: float) -> void:  # xác quái nhỏ chạm đất
	var f := FxFine.of(w); f.dust(p, r * 0.7, 6, 1.5, r * 1.3, 0.50, 0.32); f.shade(p, r * 1.5, 0.7, 0.30); FxImpact.of(w).debris("dat", p + Vector3.UP * 0.1, Vector3.ZERO, 4, 2.6, 0.12, 0.6, 1.0, 0.8)
static func big_kill(w: Node3D, p: Vector3, mid: float, r: float) -> void:  # con to gục: cao trào của cả trận nhỏ
	var f := FxFine.of(w); var at := p + Vector3.UP * mid; var g := Vector3(p.x, 0.0, p.z)
	f.shade(g, r * 3.0, 0.7, 0.32); f.flare(at, r * 3.0, 0.16, 1.2, DA, 0.0, false, 0.4); f.crown(at - Vector3.UP * mid * 0.6, r * 2.2, 0.42, 0.62, 1.0, LUC); f.dust(g, r * 0.7, FxTier.count(10), 2.2, r * 1.05, 0.65, 0.36, 0.35, FxFine.DUST, 0.35, 0.04, _hero(w)); f.haze(g, r * 3.6, 0.46, 0.8, Color(1.0, 0.80, 0.46), Color(0.82, 0.42, 0.16), 0.02)
	f.streaks(at, Vector3.ZERO, FxTier.count(9), 17.0, 0.18, 0.22, DA); f.sparks(at, FxTier.count(30), 9.5, 0.075, 0.6); f.ribbons(g, 3, 0.4, r * 2.8, Vector2(0.2, 0.7), 0.36, 0.26, LUC, 0.9, 0.6, 0.02); f.embers(g, r * 2.0, FxTier.count(16), 1.3, DA, 0.7, 0.055, 0.08)
static func big_fall(w: Node3D, p: Vector3, r: float) -> void:  # xác to đổ xuống, vỡ tứ phía
	var f := FxFine.of(w); var im := FxImpact.of(w); f.shade(p, r * 2.6, 0.9, 0.5); f.haze(p, r * 3.2, 0.45, 0.7, Color(0.95, 0.80, 0.56), Color(0.66, 0.44, 0.24)); f.crack(p, r * 2.2, 1.6, 0.35, LUC)
	im.debris("xuong", p + Vector3.UP * 0.5, Vector3.ZERO, 12, 6.0, 0.44, 1.5, 1.0, 1.0, true); im.debris("tang", p + Vector3.UP * 0.3, Vector3.ZERO, 10, 5.0, 0.26, 1.2, 1.0, 1.0)
	f.dust(p, r * 1.6, FxTier.count(12), 3.0, r * 1.25, 0.75, 0.38, 0.0, FxFine.DUST, 0.35, 0.04, _hero(w)); f.embers(p, r * 1.5, FxTier.count(10), 1.2)

static func _hero(w: Node3D) -> Vector3: return FxStrike._hero(w)
