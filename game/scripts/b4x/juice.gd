class_name Juice
extends RefCounted
## Lớp cảm giác đòn. Chiến đấu chỉ gọi các hàm này, không tự vẽ; VFX chỉ sửa ruột các hàm này, không đổi luật.
## Mọi hàm phải im lặng khi B4x.on("juice") tắt hoặc chạy không màn hình.
## Màu theo mục 3 của thiết kế VFX: lõi ngà, viền ngọc hoặc hổ phách, không bao giờ đỏ (đỏ là của vùng báo đòn địch).
static var khong_man: bool = false  # test chạy không màn hình vẫn muốn dựng hiệu ứng thật để đếm node
static func on() -> bool: return B4x.on("juice") and (khong_man or DisplayServer.get_name() != "headless")

static func _fx(w: World) -> FxLayer: return FxLayer.of(w) if on() and is_instance_valid(w) else null
static func _foe(e: Enemy) -> FxLayer: return _fx(e.world) if is_instance_valid(e) else null

static func ready(p: Player, kind: String, k: float) -> void:  # đang tích thế: kind "run" (Ná) hay "still" (Lao), k 0..1; gọi mỗi khung hình
	if k <= 0.01 or kind == "" or not is_instance_valid(p): return
	var f := _fx(p.world)
	if f: f.ready_fx().feed(p, kind, clampf(k, 0.0, 1.0))
static func glint(p: Player) -> void:
	var f := _fx(p.world) if is_instance_valid(p) else null
	if f and p._held: f.world.vfx.flash(p._held.muzzle(), 0.75, FxLayer.JADE, 0.18, FxLayer.IVORY); f.snd("nhat_soi", 0.6, 0.8)
static var san: World  # sân hero đang đứng: ping() chỉ có toạ độ (CombatController và FxLayer ghi vào)
static func ping(p: Vector3) -> void:  # sỏi nảy khỏi vật quá cứng: tia trắng, vành xám, viên sỏi văng ngược
	var f := _fx(san) if is_instance_valid(san) else null
	if f: f.ping(p)
static func shot(w: World, id: String, from: Vector3, to: Vector3, strong: bool) -> void:  # lúc đạn rời tay
	var f := _fx(w)
	if f: f.shot(id, from, to, strong)
static func style_shot(w: World, from: Vector3, to: Vector3, left: int) -> void:  # phát của kiểu đánh: loé vàng ở tay, tiếng cao dần theo viên
	var f := _fx(w)
	if f: f.style_shot(from, to, left)
static func kind_shot(w: World, mode: String, from: Vector3, to: Vector3) -> void:  # loé ở tay của kiểu đánh (KindFx vẽ)
	var f := _fx(w)
	if f: KindFx.shot(f, mode, from, ((to - from) * Vector3(1, 0, 1)).normalized())
static func thread(w: World, a: Vector3, b: Vector3) -> void:
	var f := _fx(w)
	if f: KindFx.thread(f, a, b)
static func bead(e: Enemy, dir: Vector3, i: int) -> void:
	var f := _foe(e)
	if f: KindFx.bead(f, e.global_position + Vector3.UP * e.mid, dir, i)
static func orbit(w: World, p: Vector3, tang: Vector3, key: int) -> void:
	var f := _fx(w)
	if f: KindFx.orbit(f, p, tang, key)
static func plant(w: World, p: Vector3, r: float, sec: float) -> void:
	var f := _fx(w)
	if f: KindFx.plant(f, p, r, sec)
static func trap_idle(w: World, p: Vector3, r: float) -> void:
	var f := _fx(w)
	if f: KindFx.idle(f, p, r)
static func sprung(e: Enemy) -> void:
	var f := _foe(e)
	if f: calm(e); e.squash(Vector3.BACK); KindFx.sprung(f, e.global_position + Vector3.UP * e.mid, e.global_position * Vector3(1, 0, 1))
static func puddle(w: World, p: Vector3, r: float, sec: float) -> void:
	var f := _fx(w)
	if f: KindFx.puddle(f, p, r, sec)
static func slam(w: World, at: Vector3, dir: Vector3) -> void:
	var f := _fx(w)
	if f: KindFx.slam(f, at, dir)
static func hit(e: Enemy, id: String, p: Vector3, dir: Vector3, strong: bool, crit: bool) -> void:  # đòn thường trúng
	var f := _foe(e)
	if f: calm(e); f.hit(e, id, p, dir, strong, crit)
static func stun(e: Enemy, sec: float) -> void:  # con này vừa choáng chừng này giây
	var f := _foe(e)
	if f and sec > 0.0 and not e.health.dead: calm(e); FxStun.put(e, sec)
static func chip(e: Enemy, p: Vector3) -> void:  # đánh vào giáp đá: chỉ mẻ
	var f := _foe(e)
	if f: calm(e); f.chip(e, p)
static func rock_break(e: Enemy) -> void:  # giáp đá vỡ
	var f := _foe(e)
	if f: f.rock_break(e)
static func crash(e: Enemy, p: Vector3) -> void:  # con húc đâm vào vật cứng
	var f := _foe(e)
	if f: f.crash(e, p)
static func skill(w: World, sid: String, p: Vector3, r: float) -> void:  # kỹ năng chạm đất
	var f := _fx(w)
	if f: f.land(sid, p, r)
static func trait_fx(w: World, id: String, p: Vector3) -> void:  # thẻ nét vừa phát huy
	var f := _fx(w)
	if f: f.trait_mark(id, p)
static func armor(e: Enemy) -> void:  # con đang mang giáp đá: vành khiên xám quanh chân, vỡ giáp là mất
	if not on() or not is_instance_valid(e) or e.has_meta("fx_armor"): return
	var f := _foe(e)
	if f: f.armor_ring(e)
static func stomp(e: Enemy) -> void:  # con to đặt chân: bụi và đất nứt nhẹ
	var f := _foe(e)
	if f: f.stomp(e)
static func paw(e: Enemy) -> void:  # lợn cào đất lấy đà
	var f := _foe(e)
	if f: f.paw(e)
static func death(e: Enemy) -> void:
	var f := _foe(e)
	if f: f.death(e)
static func burst(e: Enemy) -> void:  # quái nhỏ bật khỏi chỗ sau nhịp khựng
	var f := _foe(e)
	if f: f.burst(e)
static func charge_hint(e: Enemy) -> void:  # đường lao đâm vào vật cứng: viền vàng
	var f := _foe(e)
	if f: f.charge_hint(e)
static func shatter(e: Enemy) -> void:  # xác chạm đất: vỡ thành bụi, đá, xương
	var f := _foe(e)
	if f: f.shatter(e)
static func jolt(e: Enemy, from: Vector3, sec: float, back: float) -> void:  # kỹ năng nện trúng: đứng hình rồi giật ra xa tâm
	if on() and is_instance_valid(e): e.freeze(sec, e.global_position - from, back)
static func own(id: String) -> bool: return on() and (id == "sling" or id == "spear")  # hai món đã có hình, tiếng riêng do lớp này lo
static func sound(w: World, n: String, vol: float, pitch: float) -> void:  # tiếng sẵn có, đổi cao độ
	var f := _fx(w)
	if f: f.snd(n, vol, pitch)

static func calm(e: Enemy) -> void:  # chớp trúng đòn ngà ấm và nhẹ hơn: đứng giữa bầy vẫn thấy hình con vật, không thành mảng trắng
	if not on() or not is_instance_valid(e) or e.has_meta("fx_calm"): return
	e.set_meta("fx_calm", true)
	for m: ShaderMaterial in e._mats: m.set_shader_parameter("flash_col", Color("#ffd9a0")); m.set_shader_parameter("flash_k", 0.45)
