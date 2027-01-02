class_name KindFx
extends RefCounted
## Hình và tiếng của năm kiểu đánh mới. Chiến đấu gọi qua Juice (im khi tắt juice hay không màn hình); ở đây chỉ vẽ, không đổi luật.
## Mỗi khoảnh khắc: một hình chính, vài hình vừa, rồi hạt mịn (FxFine).
const VANG := Color(1.0, 0.80, 0.36)
const CAM := Color(1.0, 0.58, 0.18)
const DOC := Color("#a8e040")

static func shot(f: FxLayer, mode: String, from: Vector3, d: Vector3) -> void:  # lúc rời tay
	var w := FxFine.of(f.world)
	match mode:
		"xau": f.snd("ban_cung", 0.85, 1.35); w.flare(from + d * 0.35, 1.0, 0.12, 1.1, VANG, 0.0, false, 0.4); w.lance(from + d * 2.0, d, 2.6, 0.22, 0.18, VANG, 1.2, 0.3); f.kick(-d, 0.07)
		"quy": f.snd("vut_lon", 0.6, 1.15); w.flare(from, 1.1, 0.14, 1.0, VANG, 0.0, false, 0.4); w.dust(from * Vector3(1, 0, 1), 0.6, 6, 2.4, 0.6, 0.45, 0.30)
		"ep": f.snd("ban_no", 0.9, 0.8); w.flare(from + d * 0.4, 1.1, 0.12, 1.2, CAM, 0.0, false, 0.4); w.lance(from + d * 1.6, d, 2.2, 0.46, 0.15, CAM, 1.1, 0.7); f.kick(-d, 0.13)

static func thread(f: FxLayer, a: Vector3, b: Vector3) -> void:  # Tên xâu: một sợi sáng xỏ qua cả hàng, thấy ngay mấy con đã nằm trên một đường
	var w := FxFine.of(f.world); var d := (b - a).normalized(); var l := a.distance_to(b)
	var up := Vector3.UP * 0.45  # đi cao hơn lưng con vật, không bị thân che mất
	w.lance(b + up, d, l + 1.2, 0.62, 0.45, CAM, 1.35, 0.8); w.lance(b + up, d, l + 0.8, 0.22, 0.52, Color(1.0, 0.95, 0.78), 1.6, 0.15)
	for i in 5: w.shade((a.lerp(b, i / 4.0)) * Vector3(1, 0, 1), 0.55, 0.40, 0.34); w.sparks(a.lerp(b, i / 4.0) + up, FxTier.count(4), 3.0, 0.060, 0.45, VANG, Vector2(0.2, 1.2), d, 0.8)
	f.snd("vut_lon", 0.5, 1.6); f.shake(0.07)

static func bead(f: FxLayer, at: Vector3, d: Vector3, i: int) -> void:  # con thứ i trên xâu (1..3): càng về sau loé càng to, tiếng càng cao
	var w := FxFine.of(f.world); var k := 1.0 + 0.28 * i
	w.flare(at + Vector3.UP * 0.4, 1.05 * k, 0.20, 1.25, VANG, 0.0, false, 0.8); w.crown(at, 0.55 * k, 0.28, 0.9, 1.0, CAM, 0.0, (d + Vector3.UP * 0.6).normalized(), 0.6); w.streaks(at, d, FxTier.count(3 + i), 13.0, 0.10 * k, 0.16, VANG, 0.22); w.sparks(at, FxTier.count(5 + 3 * i), 5.5 + i, 0.055, 0.34, VANG, Vector2(0.1, 1.0), d, 0.6)
	w.ground_light(at * Vector3(1, 0, 1), 0.8 * k, 0.24, 0.6, VANG); f.snd("da_trung_nguoi", 0.55, 1.0 + 0.18 * i)

static func orbit(f: FxLayer, p: Vector3, tang: Vector3, key: int) -> void:  # Xoáy quanh: đuôi gió dài bám theo món đang quay (gọi mỗi khung)
	var w := FxFine.of(f.world)
	w.tail(p, -tang * 2.2, 0.42, 1.15, CAM.lerp(VANG, 0.5), 7000 + key % 500, 0.75)
	if Engine.get_physics_frames() % 2 == 0: w.lance(p, tang, 1.7, 0.46, 0.34, CAM, 1.3, 0.75)  # mỗi dư ảnh tắt sau 0,34 giây: nối lại thành cung, thấy cả đường quay
	if Engine.get_physics_frames() % 3 == 0:
		w.embers(p, 0.25, 2, 0.55, VANG, 0.4, 0.06); w.ground_light(p * Vector3(1, 0, 1), 0.85, 0.18, 0.55, VANG)
		w.dust(p * Vector3(1, 0, 1), 0.1, 1, 0.4, 0.55, 0.40, 0.26)

static func plant(f: FxLayer, p: Vector3, r: float, sec: float) -> void:  # Lao chông: lúc cắm, đất nứt nóng đúng bằng vùng bẫy
	var w := FxFine.of(f.world); w.crack(p, r * 1.35, sec, 0.9, CAM); w.flare(p + Vector3.UP * 0.5, 1.2, 0.18, 1.1, CAM, 0.0, false, 0.4); w.dust(p, 0.5, 6, 1.8, 0.7, 0.55, 0.36); f.snd("chat_go", 0.7, 0.7)

static func idle(f: FxLayer, p: Vector3, r: float) -> void:  # bẫy đang chờ: tàn bay lên thưa, để khỏi lẫn với lao trượt
	var w := FxFine.of(f.world); w.embers(p + Vector3.UP * 0.1, r * 0.7, 2, 0.8, CAM, 0.9, 0.065); w.ground_light(p, r * 1.15, 0.42, 0.40, CAM)

static func sprung(f: FxLayer, at: Vector3, ground: Vector3) -> void:  # quái giẫm vào: một ngọn lực đâm từ đất lên
	var w := FxFine.of(f.world)
	w.lance(at + Vector3.UP * 0.9, Vector3.UP, 2.0, 0.40, 0.22, CAM, 1.3, 0.7); w.flare(at, 1.15, 0.15, 1.2, VANG, 0.0, false, 0.6); w.crown(ground, 0.9, 0.30, 0.75, 1.0, CAM)
	w.sparks(at, FxTier.count(12), 6.5, 0.062, 0.40, VANG, Vector2(0.5, 1.35)); w.dust(ground, 0.35, 4, 1.4, 0.65, 0.45, 0.34); f.snd("chat_go", 0.8, 1.15); f.snd("dap_da", 0.35, 1.2)

static func puddle(f: FxLayer, p: Vector3, r: float, sec: float) -> void:  # Vệt độc: vũng vừa rải; khói do Cloud lo, đây là nền sáng và bọt
	var w := FxFine.of(f.world)
	w.shade(p, r * 1.25, sec, 0.40, Color("#16240a")); w.ground_light(p, r * 1.15, sec, 0.55, DOC); w.flare(p + Vector3.UP * 0.35, 0.8, 0.18, 0.9, DOC, 0.0, false, 0.3)
	w.dust(p, 0.15, 5, 0.9, r * 0.62, sec * 0.8, 0.55, 0.0, Color("#86b832"), 0.35); w.embers(p + Vector3.UP * 0.1, r * 0.75, FxTier.count(12), sec * 0.8, DOC, 0.5, 0.085)
	f.snd("no_doc", 0.35, 1.5)

static func slam(f: FxLayer, at: Vector3, d: Vector3) -> void:  # Tên ép: con bị đóng vào đá
	FxHit.crash(f.world, at * Vector3(1, 0, 1), d)
	var w := FxFine.of(f.world); var q := at * Vector3(1, 0, 1) + Vector3.UP * 0.9
	w.flare(q, 1.7, 0.18, 1.3, VANG, 0.0, false, 0.8); w.crown(q, 1.0, 0.32, 0.6, 1.1, CAM, 0.0, (-d + Vector3.UP * 0.3).normalized(), 0.4); w.sparks(q, FxTier.count(14), 7.0, 0.065, 0.42, VANG, Vector2(0.1, 1.1), -d, 0.7)
	var da := at * Vector3(1, 0, 1) + d * 0.55  # chỗ lưng quái đập vào đá: bụi đá xám dựng lên hai bên, đất nứt
	w.dust(da + Vector3.UP * 0.4, 0.5, 10, 3.2, 0.95, 0.8, 0.62, 0.0, Color(0.52, 0.50, 0.48), 0.9); w.crack(da, 1.25, 1.1, 0.5, CAM); w.ground_light(da, 1.6, 0.25, 0.7, VANG)
	f.snd("vo_da", 0.7, 1.15); f.shake(0.14)
